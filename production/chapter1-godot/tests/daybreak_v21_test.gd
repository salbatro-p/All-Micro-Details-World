extends "res://tests/tidal_basin_v18_test.gd"

func restart() -> void:
	if is_instance_valid(game):
		root.remove_child(game)
		game.queue_free()
	game=preload("res://opening/daybreak.tscn").instantiate()
	root.add_child(game)
	game.lock=true
	await settle(8)

func frame(id: String,angle: float,pitch: float) -> void:
	if not render:
		return
	game.yaw.rotation.y=angle
	game.avatar.rotation.y=angle
	game.pitch.rotation.x=pitch
	await settle(16)
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	image.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	ok(image.save_jpg("res://build/"+id+".jpg",.91)==OK,"renderer frame "+id)

func gate_at(h: float) -> bool:
	var query:=PhysicsRayQueryParameters3D.create(Vector3(0,h,33.25),Vector3(0,h,30.82),1)
	var hit: Dictionary=game.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.get("collider")==game.stage_set.hatch

func run() -> void:
	render=DisplayServer.get_name()!="headless" and "--gpu-daybreak" in OS.get_cmdline_user_args()
	if render:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	await restart()
	ok(game.saves.stem.ends_with("daybreak-v21") and game.player.position.z>37.0,"new save namespace, player physically spawns underground")
	ok(game.intro_panel.visible and not game.main_label.get_parent().get_parent().visible,"opening objective before coast readouts")
	ok(gate_at(1.28),"closed hatch has solid native collision")
	await frame("v21-daybreak-shelter",.0,-.14)
	ok(await route([Vector2(-1.05,37.17)]),"walk to the book shelf")
	await use("journal")
	ok(game.intro_explainer.text.contains("Father") and not game.hatch_requested,"optional readable notes do not bypass the gate")
	await settle(3)
	ok(game.intro_panel.get_global_rect().end.y<=root.get_visible_rect().end.y,"wrapped notes remain inside the visible viewport")
	ok(await route([Vector2(.19,34.64),Vector2(1.02,33.21)]),"actual walk to the crank up the rising passage")
	await use("hatch")
	ok(game.hatch_requested and game.hatch_progress==0.0,"crank starts a timed lift")
	for i in range(25):
		game.sync_opening(DT)
		await physics_frame
	ok(gate_at(1.28) and game.stage_set.hatch.position.y>0.14,"mid-lift collider moves but still blocks at head height")
	for i in range(72):
		game.sync_opening(DT)
		await physics_frame
	ok(game.hatch_progress>=1.0 and not gate_at(1.28),"hatch finally clears capsule height")
	await frame("v21-daybreak-threshold",.0,-.085)
	var before: Vector3=game.player.position
	ok(await route([Vector2(.08,32.83),Vector2(.0,31.37),Vector2(.05,29.02),Vector2(.35,24.72),Vector2(.38,20.91)]),"capsule walks from underground all the way to the coast without any teleport")
	game.sync_opening(DT)
	ok(before.distance_to(game.player.position)>10.0 and game.emerged and not game.intro_panel.visible,"one continuous transition changes the active objective")
	await frame("v21-daybreak-coast",.0,-.14)
	ok(await route([Vector2(10.30,16.0),Vector2(10.3,3.10),Vector2(10.3,-3.10),Vector2(3.38,-12.55)]),"readable shore connects directly to the ruin")
	await use("rain_key")
	ok(await route([Vector2(0,-9.7)]),"walk to the spring")
	await use("source")
	ok(game.book.s.carry==2,"one local bucket earned")
	ok(await route([Vector2(10.3,-3.1),Vector2(10.3,3.1),Vector2(-.15,4.55)]),"physically return over the dry causeway")
	await use("tank")
	ok(await route([Vector2(-5.9,6.7),Vector2(-6.69,6.42)]),"approach the real rain valve")
	await use("rain_valve")
	tick_to(2)
	ok(game.rainworks.flowing.visible and game.book.s.rain<8,"first outdoor repair transfers finite water and is visible")
	await frame("v21-daybreak-first-water",1.15,-.31)
	tick_to(26)
	ok(game.book.s.spent==10 and game.orchard.visible and game.book.s.carry==0,"orchard visibly restored through same continuous playthrough")
	ok(await route([Vector2(-.45,6.85)]),"mature orchard is reachable")
	await use("harvest")
	ok(game.book.s.harvest,"physical E collects fruit only after irrigation")
	await frame("v21-daybreak-orchard",PI,-.18)
	ok(await route([Vector2(10.30,3.1),Vector2(10.30,-3.1),Vector2(.15,-14.5)]),"continue north to the overlook")
	await use("overlook")
	ok(game.book.s.scouted,"continuous opening reaches local finish")
	game.handle(KEY_F2)
	await settle(3)
	ok(game.intro_panel.visible and gate_at(1.28) and not game.emerged and game.book.s==Rules.DEFAULT,"restart closes hatch and restores entire opening without touching campaign")
	print("WILDHAVEN DAYBREAK: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
