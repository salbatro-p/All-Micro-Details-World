extends SceneTree
const Site = preload("res://tests/coast_site.gd")
const State = preload("res://state.gd")
const Tide = preload("res://physics/ocean_motion.gd")
var game: Node3D
var checks := 0
var fail := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	checks += 1
	if not ok:
		fail += 1
		printerr("FAIL: ",why)

func water_pixel(pos: Vector3) -> float:
	var at := Vector2i(floori(pos.x),floori(pos.z))
	return game.coastal.surface_mask(at-Vector2i(2,2)).get_pixel(2,2).r

func run() -> void:
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	game.player.position = Vector3(-60,1.2,-5)
	game.refresh_window()
	for i in range(28):
		await physics_frame
	check(game.water_at(Vector3(-60,-0.5,-18)),"real ocean stays wet")
	check(not game.water_at(Site.WET_POINT),"solid bank is not sea")
	var basin := Site.dig_basin(game)
	check(basin>0 and game.coastal.density(Site.WET_POINT)<0.0,"native brush creates a below-water-level pocket")
	check(not game.water_at(Site.WET_POINT) and water_pixel(Site.WET_POINT)<0.1,"isolated pocket stays both physically and visually dry")
	var wet_cut := Site.channel(game,false)
	check(wet_cut>0 and game.water_at(Site.WET_POINT),"excavating access lets the ocean reach the pocket")
	check(water_pixel(Site.WET_POINT)>0.9,"render mask agrees with flood reach")
	check(game.coastal.current(Site.WET_POINT).length()>0.1,"newly connected pocket receives a temporary inlet current")
	check(not game.water_at(Vector3(-56.5,-0.42,-7.5)),"adjacent undug bank is not classified as water")

	var saved: Dictionary = game.state.snapshot()
	var restored := State.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(saved))),"current checkpoint accepts coastal edit")
	var reloaded = preload("res://physics/coastal_flow.gd").new()
	reloaded.rebuild(restored,false)
	check(reloaded.contains(Site.WET_POINT) and reloaded.current(Site.WET_POINT)==Vector3.ZERO,"checkpoint rebuilds the flood without replaying a historical surge")
	game.coastal.age = 4.0
	check(game.coastal.current(Site.WET_POINT)==Vector3.ZERO,"inlet current settles in gameplay time")

	game.player.position = Vector3(-59.85,-0.72,-7.15)
	game.player.velocity = Vector3.ZERO
	game.player.force_update_transform()
	for i in range(8):
		await physics_frame
		game.step_traversal(Vector2.ZERO,false,false,false,1.0/60.0)
	check(game.tide.zone != Tide.Zone.DRY,"same production character enters wet movement in the flooded cut")
	check(game.player.velocity.is_finite(),"carved shoreline movement remains finite")
	var stone_before: int = game.state.count("stone")
	var sealed := Site.channel(game,true)
	check(sealed>=wet_cut and stone_before-game.state.count("stone")==sealed,"reblocking spends only the changed inlet solids")
	check(not game.water_at(Site.WET_POINT) and water_pixel(Site.WET_POINT)<0.1,"restored barrier disconnects and hides the sea in the pocket")
	check(game.water_at(Vector3(-60,-0.5,-18)),"reblocking does not drain the ocean")
	game.player.position = Vector3(-59.85,-0.72,-7.15)
	game.player.velocity = Vector3.ZERO
	game.player.force_update_transform()
	await physics_frame
	game.step_traversal(Vector2.ZERO,false,false,false,1.0/60.0)
	check(game.tide.zone == Tide.Zone.DRY,"drained pocket uses land physics below sea level")
	var dry := game.state.snapshot() as Dictionary
	check(restored.restore(JSON.parse_string(JSON.stringify(dry))),"plugged inlet survives save roundtrip")
	reloaded.rebuild(restored,false)
	check(not reloaded.contains(Site.WET_POINT),"dry pocket stays dry after reloading")
	print("COAST site basin=%d cut=%d refill=%d cells=%d" % [basin,wet_cut,sealed,game.coastal.domain.size()])
	print("WILDHAVEN COAST: %d checks, %d failures" % [checks,fail])
	quit(1 if fail else 0)
