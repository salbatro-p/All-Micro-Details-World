extends SceneTree
const Tide = preload("res://physics/ocean_motion.gd")
const State = preload("res://state.gd")
const DT := 1.0/60.0
var game: Node3D
var total := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,message: String) -> void:
	total += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",message)

func position_at(where: Vector3) -> void:
	game.player.position = where
	game.player.velocity = Vector3.ZERO
	game.player.force_update_transform()
	game.tide.reset()
	game.motion.reset()
	game.refresh_window()

func frames(count: int,wish: Vector2,up: bool,down: bool) -> void:
	for i in range(count):
		await physics_frame
		game.step_traversal(wish,false,up,down,DT)

func run() -> void:
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	position_at(Vector3(-40,-0.65,-40))
	for i in range(33):
		await physics_frame
	check(game.ground(-40,-40)<-2.9,"actual generated seabed under the deep spot")
	check(Tide.classify(-3.0,0.45,false) == Tide.Zone.DRY and Tide.classify(-0.32,-0.22,false) == Tide.Zone.WADE,"dry and wading zones depend on surface and the actual floor")
	check(Tide.classify(-15.0,-15.0,true) == Tide.Zone.DRY,"underground prologue does not flood from its Y coordinate")
	await frames(108,Vector2.ZERO,false,true)
	var deepest: float = game.player.position.y
	var low_air: float = game.state.breath
	check(game.tide.zone==Tide.Zone.SWIM and deepest<-1.55,"live CharacterBody dives below the visible sea")
	check(low_air<96.0 and Tide.wet_eye(deepest),"air drains only with the head underwater")
	var health: int = game.state.health
	game.state.breath = 0.0
	await frames(72,Vector2.ZERO,false,true)
	check(game.state.health < health and game.player.position.y < -1.5,"depleted air damages without teleporting the diver")
	await frames(98,Vector2.ZERO,true,false)
	var surfaced: float = game.player.position.y
	check(surfaced > -0.54 and game.state.breath>12.0,"ascend input resurfaces and restores air")
	var initial := game.player.position.z as float
	await frames(90,Vector2(0,1),false,false)
	var dist: float = game.player.position.z-initial
	check(dist>2.35 and dist<4.45,"native swimming moves horizontally at the bounded cap")
	check(game.avatar.rotation.x < -0.65,"active swim animation tilts body out of the standing pose")
	var dry := Tide.swim_velocity(Vector3.ZERO,Vector2.ZERO,-1.0,0.0,-2.9,DT)
	check(dry.y>0.0,"release naturally rises instead of staying at arbitrary depth")
	var floating := game.loose_props.items.trail_crate as RigidBody3D
	var sinking := game.loose_props.items.drift_stone as RigidBody3D
	game.loose_props.freeze_state(false)
	floating.position = Vector3(-41,-0.9,-40)
	sinking.position = Vector3(-39,-0.9,-40)
	for body in [floating,sinking]:
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.sleeping = false
	for i in range(45):
		await physics_frame
		game.loose_props.apply_tide(game)
	check(floating.position.y>-0.6 and sinking.position.y<-1.3,"native crate floats upward while the stone sinks under the same sea level")
	game.loose_props.freeze_state(true)

	position_at(Vector3(-54,-0.62,-22))
	for i in range(34):
		await physics_frame
	var seen_wade := false
	var seen_dry := false
	for i in range(415):
		await physics_frame
		game.step_traversal(Vector2(0,1),false,false,false,DT)
		seen_wade = seen_wade or game.tide.zone == Tide.Zone.WADE
		seen_dry = seen_dry or game.tide.zone == Tide.Zone.DRY
	check(seen_wade and seen_dry and game.player.position.z > -11.0,"a real generated coast supports swim-to-wade-to-walk without teleport")
	var record: Dictionary = game.state.snapshot()
	record.breath = 42.5
	var restored := State.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(record))) and restored.breath==42.5,"air persists in checkpoint version six")
	record.version = 5
	record.erase("breath")
	check(restored.restore(record) and restored.breath==100.0,"older saves migrate with full breath")
	record.breath = -1
	check(not restored.restore(record),"invalid air value is rejected")
	print("OCEAN native dive_y=%.3f air=%.1f surfaced_y=%.3f swim_1_5s_m=%.3f float_y=%.3f stone_y=%.3f shore_z=%.3f" % [
		deepest,low_air,surfaced,dist,floating.position.y,sinking.position.y,game.player.position.z])
	print("WILDHAVEN OCEAN: %d checks, %d failures" % [total,failures])
	quit(1 if failures else 0)
