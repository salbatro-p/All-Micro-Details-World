extends SceneTree
const S = preload("res://state.gd")
const Save = preload("res://checkpoint.gd")
var failures := 0
var checks := 0

func check(ok: bool, title: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", title)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var a := S.new()
	var b := S.new()
	a.start(54321)
	b.start(54321)
	for p in [Vector2i(-17,-16),Vector2i(16,0),Vector2i(32,48),Vector2i(-517,280)]:
		check(a.baseline(p.x,p.y,"overworld") == b.baseline(p.x,p.y,"overworld"), "same seed at chunk edge")
	b.start(99)
	check(a.baseline(131,117,"overworld") != b.baseline(131,117,"overworld"), "different seeds")
	check(not a.cross(), "gateway cannot be used before construction")
	check(not a.edit(10,10,false), "tool needed")
	check(not a.craft("lens"), "locked without bench and evidence")
	check(a.collect("q","quartz",4) and not a.collect("q","quartz",4), "finite item can only be claimed once")
	check(a.knowledge.get("quartz_observed") and not a.knowledge.has("optics_tested"), "observation not experiment")
	for key in ["wood","stone","fiber","berries","water"]:
		check(a.collect(key,key,25), "collect %s" % key)
	check(a.craft("axe"), "axe")
	var initial := a.count("stone")
	check(not a.edit(7,0,false) and a.count("stone") == initial, "protected brush abort atomic")
	check(not a.edit(18,10,false), "gateway protected")
	var before := a.height(11,11,"overworld")
	check(a.edit(11,11,false), "dig")
	check(a.height(11,11,"overworld") == before-1.0 and a.count("stone") == initial+1, "dig withdrawal")
	check(a.edit(11,11,true) and a.height(11,11,"overworld") == before and a.count("stone") == initial, "backfill accounting")
	check(a.world().terrain.is_empty(), "zero deltas removed")
	check(a.edit(20,-10,false), "persistent terrain sample")
	check(a.craft("camp") and a.craft("bench") and a.craft("lens"), "construction order")
	check(not a.craft("beacon"), "beacon still locked")
	check(a.experiment_optics() and not a.experiment_optics(), "manual optics, not repeatable reward")
	check(a.craft("beacon"), "beacon")
	check(a.plant(), "bounded farm")
	check(a.cross() and a.world().cursor == a.tick, "world unlocked at current tick")
	check(a.worlds.overworld.farm.harvest == 0, "no spontaneous yield")
	a.advance(80)
	check(a.worlds.overworld.farm.harvest == 2 and a.worlds.overworld.farm.water == 0, "inactive world grows only valid crop")
	check(a.worlds.overworld.cursor == a.tick and a.world().cursor == a.tick, "shared earned clock")
	check(a.cross() and a.height(20,-10,"overworld") == a.baseline(20,-10,"overworld")-1.0, "return with terrain delta")
	check(not a.collect("wood","wood",25), "renewable not ready")
	a.advance(80)
	check(a.collect("wood","wood",25) and not a.collect("wood","wood",25), "regeneration and repeat protection")
	check(not a.collect("q","quartz",4), "ore remains finite")
	var snapshot := a.snapshot()
	snapshot.worlds.overworld.terrain["10:10"] = 99
	check(not b.restore(snapshot) and b.seed_value == 99, "reject invalid snapshot without partial apply")
	var store := Save.new()
	store.folder = "user://qa-checkpoint-%d" % Time.get_ticks_usec()
	check(store.save_data(a), "first verified slot")
	var first := a.tick
	a.advance(20)
	check(store.save_data(a), "second verified slot")
	var reopened := Save.new()
	reopened.folder = store.folder
	check(reopened.load_data(b) and b.tick == a.tick, "load latest complete checkpoint")
	OS.delay_msec(45)
	check(b.tick == a.tick, "wall time does not change snapshot")
	var bad := FileAccess.open(store.folder.path_join("slot1.json"),FileAccess.WRITE)
	bad.store_string(JSON.stringify({"bad":true}))
	bad.close()
	check(reopened.load_data(b) and b.tick == first, "corrupt latest checkpoint fallback")
	check(b.worlds.overworld.terrain.has("20:-10"), "edited sample survives checkpoint")
	for f in ["slot0.json","slot1.json"]:
		DirAccess.remove_absolute(store.folder.path_join(f))
	DirAccess.remove_absolute(store.folder)

	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for i in range(43):
		await physics_frame
	check(game.player is CharacterBody3D and game.player.is_on_floor(), "actual engine physics floor collision")
	check(game.chunks.size() == 25, "bounded streamed chunks")
	check(game.get_viewport().get_camera_3d() is Camera3D, "third person camera active")
	check(game.state.bag.is_empty(), "empty starter inventory")
	for i in [0,1,2,3,4,5,6,7,8]:
		var e: Array = game.STARTER[i]
		game.player.position = Vector3(e[0],game.ground(e[0],e[1]),e[1])
		game.handle_key(KEY_E)
	for key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_J,KEY_T,KEY_J,KEY_5]:
		game.handle_key(key)
	check(game.state.world().buildings.has("beacon"), "scene action route builds beacon with collected materials")
	check(not game.asag.visible and game.state.knowledge.has("optics_tested"), "in-scene ASAG toggle and experiment")
	game.player.position = Vector3(18,game.ground(18,10),10)
	game.handle_key(KEY_G)
	check(game.state.occupied == "far_shore", "scene transition and one detailed scene")
	game.handle_key(KEY_G)
	check(game.state.occupied == "overworld" and game.state.world().buildings.has("beacon"), "scene returns with original state")
	game.player.position = Vector3(90,game.ground(90,75)+0.2,75)
	game.refresh_window()
	for i in range(33):
		await physics_frame
	check(game.chunks.size() <= 25 and not game.chunks.has(Vector2i(0,0)), "far move evicts initial chunks")
	print("WILDHAVEN: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
