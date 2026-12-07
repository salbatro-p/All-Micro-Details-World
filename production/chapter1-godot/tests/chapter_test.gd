extends SceneTree
const P = preload("res://presentation/preferences.gd")
const B = preload("res://presentation/input_bindings.gd")
const Book = preload("res://asag.gd")
const D = preload("res://dependency.gd")
const Sound = preload("res://presentation/soundscape.gd")
const S = preload("res://state.gd")
const I = preload("res://industry.gd")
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

func field_take(game: Node3D,i: int) -> void:
	var e: Array=game.STARTER[i]
	game.player.position=Vector3(e[0],game.ground(e[0],e[1])+.04,e[1])
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	for n in range(4):
		await physics_frame
	var swings:=3 if game.fieldcraft.kind(i)!="" else 1
	for strike in range(swings):
		game.handle_key(KEY_E)
		for frame in range(29):
			game.fieldcraft.tick(1.0/60.0,false)
			await physics_frame

func run() -> void:
	check(I.produced(10,80,120,100) == 40, "reference factory: energy limits output to 40")
	check(I.produced(10,80,0,100) == 0 and I.produced(10,0,120,100) == 0 and I.produced(10,80,120,0) == 0, "no energy, material or storage means no production")
	var batch := I.new_state(0)
	batch.merge({"ore":80,"energy":120,"enabled":true},true)
	var single := batch.duplicate(true)
	I.advance(batch,100)
	for tick in range(1,101):
		I.advance(single,tick)
	check(batch == single and batch.ore == 40 and batch.energy == 0, "batch equals per-tick reference and conserves stock")
	I.advance(batch,100)
	check(batch == single, "same cursor cannot duplicate factory output")
	check(D.audit(D.GRAPH).valid and D.closure(D.GRAPH).has("beacon"),"native recipe graph validates and reaches beacon")
	check(not D.audit({"a":[["b"]],"b":[["a"]]}).valid and not D.audit({"a":[["missing"]]}).valid, "reject circular and missing prerequisites")
	check(D.satisfied("goal",{"goal":[["a","b"],["c"]]},{"c":true}) and not D.satisfied("goal",{"goal":[["a","b"],["c"]]},{"a":true}),"AND/OR supports alternative completed groups")
	var ohm := Book.ohm(12,100)
	check(ohm.milliamps == 120.0 and is_equal_approx(ohm.watts,1.44),"ideal resistor fixture")
	check(Book.ohm(12,0).is_empty() and Book.ohm(25,100).is_empty(),"reject invalid resistor conditions")
	var composition := Book.composition(100)
	check(is_equal_approx(composition.silicon,46.74) and is_equal_approx(composition.oxygen,53.26),"quartz composition fixture")
	var motor := Book.motor(2,30,80)
	check(motor.output_w == 60.0 and motor.efficiency == 0.75 and Book.motor(2,30,10).is_empty(),"motor power and efficiency fixture")
	var audio := Sound.foot(true)
	check(audio.data.size() == 2400 and audio.mix_rate == 8000 and audio.loop_mode == AudioStreamWAV.LOOP_DISABLED, "bounded native footstep PCM")
	# Batching must match earned one-tick survival, including the depletion boundary.
	for fixture: Array in [[0,1,100,100],[0,100,1,100],[23,100,1,25],[34,1,1,36],[12,0,100,100],[0,0,0,3600],[999999950,2,1,100]]:
		var batched := S.new()
		var stepped := S.new()
		batched.start(54321)
		stepped.start(54321)
		batched.advance(0)
		for clock in [batched,stepped]:
			clock.tick = int(fixture[0])
			clock.world().cursor = clock.tick
			clock.world().factory.reference_tick = clock.tick
			clock.food = int(fixture[1])
			clock.water = int(fixture[2])
		batched.advance(int(fixture[3]))
		for step in range(int(fixture[3])):
			stepped.advance(1)
		check(batched.food == stepped.food and batched.water == stepped.water and batched.health == stepped.health and batched.tick == stepped.tick,"survival batch equals single earned ticks: %s" % str(fixture))
	var a := S.new()
	var b := S.new()
	a.start(54321)
	b.start(54321)
	var book := Book.new()
	check(book.entries.size() == 17 and Book.CATEGORIES.size() == 12,"17 starting index entries across 12 categories")
	check(book.find_entries("quartz","Materials").size() == 1 and book.find_entries("quartz","Energy").is_empty(),"combined search and filter")
	for i in range(8):
		for j in range(3):
			check(not book.page(a,"MIN_QUARTZ",i,j).is_empty(),"one data source renders all quartz tabs and depths")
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
	var branches: Dictionary = book.page(a,"MIN_QUARTZ",7,2).evidence
	check("verified" in branches["quartz.glass"] and branches["quartz.piezo"] == ["theoretical"], "distinct quartz property evidence")
	check(not book.page(a,"gateway",0,2).locked.is_empty() and book.page(a,"gateway",0,2).extra.is_empty(),"validation crossing does not disclose final ASAG page")
	check(a.plant(), "bounded farm")
	check(a.craft("kiln"), "native kiln craft")
	check(a.industry_action("feed") and a.industry_action("charge") and a.industry_action("authorize"), "finite stock and explicit production authority")
	check(a.cross() and a.world().cursor == a.tick, "world unlocked at current tick")
	check(a.worlds.overworld.farm.harvest == 0, "no spontaneous yield")
	a.advance(80)
	check(a.worlds.overworld.factory.ready == 5 and a.worlds.overworld.factory.ore == 0 and a.worlds.overworld.factory.energy == 0,"native factory advances offscreen only with stock")
	check(a.worlds.overworld.farm.harvest == 2 and a.worlds.overworld.farm.water == 0, "inactive world grows only valid crop")
	check(a.worlds.overworld.cursor == a.tick and a.world().cursor == a.tick, "shared earned clock")
	check(a.cross() and a.height(20,-10,"overworld") == a.baseline(20,-10,"overworld")-1.0, "return with terrain delta")
	check(a.industry_action("unload") and a.count("ceramic") == 5 and not a.industry_action("unload"),"factory output collected once")
	check(not a.collect("wood","wood",25), "renewable not ready")
	a.advance(80)
	check(a.collect("wood","wood",25) and not a.collect("wood","wood",25), "regeneration and repeat protection")
	check(not a.collect("q","quartz",4), "ore remains finite")
	var carve_first := a.carve(Vector3i(9,3,5),false)
	check(carve_first > 0, "volume brush carves actual solid samples")
	check(a.carve(Vector3i(9,3,5),false) == 0, "same brush cannot duplicate ore")
	var count_before_fill := a.count("stone")
	check(a.carve(Vector3i(9,3,5),true) == carve_first and a.count("stone") == count_before_fill-carve_first, "refill exact samples and matching costs")
	check(a.carve(Vector3i(7,3,0),false) == 0, "volume brush respects protected footprint")
	check(a.carve(Vector3i(9,3,5),false) > 0,"volume edit committed for restart")
	var legacy := a.snapshot()
	legacy.version = 1
	for w in legacy.worlds.values():
		w.erase("volume")
		w.erase("factory")
		w.buildings.erase("kiln")
	check(b.restore(JSON.parse_string(JSON.stringify(legacy))) and b.world().volume.is_empty(), "migrate v1 saved JSON without inventing terrain")
	b.start(99)
	var snapshot := a.snapshot()
	snapshot.worlds.overworld.terrain["10:10"] = 99
	check(not b.restore(snapshot) and b.seed_value == 99, "reject invalid snapshot without partial apply")
	var store := Save.new()
	store.folder = "user://qa-checkpoint-%d" % Time.get_ticks_usec()
	check(store.save_data(a), "first verified slot")
	a.advance(20)
	check(store.save_data(a), "second verified slot")
	var reopened := Save.new()
	reopened.folder = store.folder
	check(reopened.load_data(b) and b.tick == a.tick, "load latest complete checkpoint")
	OS.delay_msec(45)
	check(b.tick == a.tick, "wall time does not change snapshot")
	var second := a.tick
	a.advance(5)
	check(store.save_data(a), "overwrite only alternate slot on third checkpoint")
	var bad := FileAccess.open(store.folder.path_join("slot0.json"),FileAccess.WRITE)
	bad.store_string(JSON.stringify({"bad":true}))
	bad.close()
	check(reopened.load_data(b) and b.tick == second, "corrupt latest checkpoint fallback")
	check(b.worlds.overworld.terrain.has("20:-10"), "edited sample survives checkpoint")
	check(not b.world().volume.is_empty(),"sparse 3D edit survives checkpoint")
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
	var ridge: Node3D = game.shore_art
	game.build_markers()
	check(ridge == game.shore_art and ridge.get_parent() == game.scene_world,"authored shore landmark is persistent across resource redraws")
	check(game.avatar.arms.size() == 2 and game.avatar.legs.size() == 2, "articulated avatar has both paired joints")
	game.avatar.animate(0.2,1.0,true)
	check(game.avatar.locomotion > 0.0 and game.avatar.arms[0].rotation.x != game.avatar.arms[1].rotation.x, "procedural walk counter-swings paired joints")
	check(game.hud.visible and game.hud.meters.size() == 3, "separate mission HUD and survival meters")
	check(game.state.bag.is_empty(), "empty starter inventory")
	for i in [11,12,13]:
		await field_take(game,i)
	game.handle_key(KEY_1)
	await field_take(game,0)
	game.handle_key(KEY_3)
	game.handle_key(KEY_I)
	var tool_button: Button=game.shell.actions.get("craft-hammer")
	if is_instance_valid(tool_button):
		tool_button.pressed.emit()
	game.resume_game()
	for i in [1,2,3,4,5,6,7,8]:
		await field_take(game,i)
	for key in [KEY_2,KEY_4,KEY_J,KEY_T,KEY_J,KEY_5]:
		game.handle_key(key)
	check(game.state.world().buildings.has("beacon"), "scene action route builds beacon with collected materials")
	check(not game.asag.visible and game.state.knowledge.has("optics_tested"), "in-scene ASAG toggle and experiment")
	game.handle_key(KEY_J)
	game.asag.search.text = "Quartz"
	game.asag.refresh_index()
	check(not game.hud.visible, "notebook suppresses HUD overlap")
	check(game.asag.entries.item_count > 0 and game.asag.body.text.contains("SiO₂"),"scene journal search builds a real data page")
	game.asag.volts.value = 10
	check(game.asag.lab.text.contains("100.0 mA"),"numeric spinbox recalculates ideal result")
	check(game.asag.entries.get_item_icon(0)!=null and game.asag.result_count.text.contains("topics"),"atlas results use illustrated real topics")
	game.asag.set_lab_open(true)
	check(game.asag.lab_panel.visible,"lab opens without modifying knowledge")
	game.asag.set_lab_open(false)
	check(not game.asag.lab_panel.visible,"lab can be collapsed for reading")
	game.asag.search.text="no-matching-topic-xyz"
	game.asag.search.text_changed.emit(game.asag.search.text)
	check(game.asag.entries.item_count==0 and game.asag.topic_title.text=="No matching topics","empty search clears stale topic display")
	game.asag.search.text="Quartz"
	game.asag.search.text_changed.emit(game.asag.search.text)
	check(game.asag.topic_title.text.contains("Quartz"),"search restores real topic heading")
	game.handle_key(KEY_J)
	game.player.position = Vector3(18,game.ground(18,10),10)
	game.handle_key(KEY_G)
	check(game.state.occupied == "far_shore", "scene transition and one detailed scene")
	game.handle_key(KEY_G)
	check(game.state.occupied == "overworld" and game.state.world().buildings.has("beacon"), "scene returns with original state")
	var track := Vector2i.ZERO
	for z in range(-112,112):
		var high := true
		for x in range(28,37):
			if game.ground(x,z) < 5.5:
				high = false
				break
		if high:
			track = Vector2i(32,z)
			break
	check(track != Vector2i.ZERO,"seam fixture with hill overhead")
	var moved := 0
	for x in range(28,37):
		moved += game.state.carve(Vector3i(x,3,track.y),false)
	check(moved>0,"volume solid removed across a chunk boundary")
	game.player.position = Vector3(30,1.4,track.y)
	game.refresh_window()
	game.render_edits(32,track.y)
	for i in range(35):
		await physics_frame
	check(game.chunks.has(Vector2i(1,floori(track.y/16.0))) and game.chunks.has(Vector2i(2,floori(track.y/16.0))),"both volumetric chunk meshes resident")
	check(game.player.is_on_floor() and game.player.position.y < 3.0, "avatar settles on internal cavity floor, not terrain surface")
	game.player.position = Vector3(30,1.95,track.y)
	game.player.velocity = Vector3.ZERO
	game.lock_input = true
	await physics_frame
	var before_x: float = game.player.position.x
	game.player.move_and_collide(Vector3(3.8,0.0,0.0))
	check(game.player.position.x - before_x > 3.2, "native capsule crosses internal tunnel seam")
	game.lock_input = false
	var dry := Vector2i.ZERO
	for x in range(64,177,16):
		for z in range(64,177,16):
			if game.ground(x,z) > 1.5:
				dry = Vector2i(x,z)
				break
		if dry != Vector2i.ZERO:
			break
	check(dry != Vector2i.ZERO, "dry remote fixture for the seed")
	game.player.position = Vector3(dry.x,game.ground(dry.x,dry.y)+0.2,dry.y)
	game.refresh_window()
	for i in range(33):
		await physics_frame
	check(game.chunks.size() <= 25 and not game.chunks.has(Vector2i(0,0)), "far move evicts initial chunks")
	var intro = load("res://main.tscn").instantiate()
	root.add_child(intro)
	intro.start_intro()
	for i in range(30):
		await physics_frame
	check(intro.inside_shelter and intro.player.is_on_floor(),"local 3D opening room and collision")
	check(intro.state.tick == 0,"shelter passage grants no simulation time")
	intro.handle_key(KEY_J)
	intro.asag.hide()
	check(intro.hud.visible,"closing notebook restores HUD in shelter")
	intro.player.position = Vector3(2.65,-15.0,-2.4)
	intro.handle_key(KEY_E)
	check(intro.inside_shelter and not intro.state.intro_complete,"cannot leave before story beat")
	intro.player.position = Vector3(-2.4,-15.0,-1.7)
	intro.handle_key(KEY_E)
	intro.player.position = Vector3(2.65,-15.0,-2.4)
	intro.handle_key(KEY_E)
	check(not intro.inside_shelter and intro.state.intro_complete,"read shelf then leave, no human NPCs")
	var settings := P.new()
	settings.path = "user://qa-prefs-%d.cfg" % Time.get_ticks_usec()
	settings.update("field_of_view",115)
	settings.update("look_speed",-4)
	settings.update("hud_scale",1.2)
	settings.update("invert_y",true)
	check(settings.values.field_of_view == 90.0 and settings.values.look_speed == 0.4,"camera options validate supported bounds")
	check(not settings.valid_profile("../legacy") and settings.valid_profile(settings.new_id()),"save profile identifier cannot escape folder")
	settings.active_profile = settings.new_id()
	check(settings.folder(settings.active_profile) != settings.folder("legacy"),"new expeditions use isolated save dirs")
	check(settings.write(),"settings can be written separately")
	var reopened_settings := P.new()
	reopened_settings.path = settings.path
	reopened_settings.read()
	check(is_equal_approx(reopened_settings.values.hud_scale,1.2) and reopened_settings.values.invert_y,"settings survive reload")
	DirAccess.remove_absolute(settings.path)
	intro.show_shell("title")
	intro.expedition_started = false
	await process_frame
	check(intro.shell.visible and intro.shell.current == "title" and not intro.hud.visible,"title replaces HUD")
	var freeze: int = intro.state.tick
	for i in range(74):
		await physics_frame
	check(freeze == intro.state.tick,"title never consumes earned world time")
	intro.shell.actions.settings.pressed.emit()
	await process_frame
	check(intro.shell.current == "settings","wired Settings action opens real settings page")
	intro.shell.preference.emit("field_of_view",79.0)
	intro.shell.preference.emit("reduced_motion",true)
	check(intro.camera.fov == 79.0 and intro.shell.motion_reduced,"settings are applied live")
	intro.shell.actions.back.pressed.emit()
	await process_frame
	check(intro.shell.current == "title","settings Back returns to the correct shell")
	intro.shell.actions.new.pressed.emit()
	await process_frame
	check(not intro.shell.visible and intro.inside_shelter and intro.hud.visible,"New expedition enters shelter from real title button")
	intro.player.position = Vector3(-2.4,-15.0,-1.7)
	intro._refresh_ui()
	check(intro.hud.action_panel.visible and intro.hud.action_label.text.contains("Inspect"),"proximity gives an actual contextual prompt")
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	check(intro.shell.visible and intro.shell.current == "pause","Escape opens pause from game")
	esc.pressed = false
	Input.parse_input_event(esc)
	intro.shell.actions.resume.pressed.emit()
	await process_frame
	check(not intro.shell.visible and intro.hud.visible,"Resume restores gameplay and HUD")
	check(InputMap.action_get_events("wild_look_up").size() == 1 and B.key_from_pad(JOY_BUTTON_X) == KEY_E,"gamepad look and interact mappings installed")
	intro.handle_key(KEY_I)
	check(intro.shell.visible and intro.shell.current == "kit" and intro.shell.actions.has("craft-axe"),"field kit builds actions from recipe state")
	intro.shell.actions["craft-axe"].pressed.emit()
	check(intro.shell.badge.text=="Leave the shelter before crafting." and not intro.state.world().buildings.has("axe"),"field kit explains the shelter restriction without granting an axe")
	intro.shell.actions.resume.pressed.emit()
	print("WILDHAVEN: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
