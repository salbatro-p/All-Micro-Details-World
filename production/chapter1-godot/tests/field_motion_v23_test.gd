extends "res://tests/tidal_basin_v18_test.gd"
const Field=preload("res://traversal/field_motion.gd")
const Wash=preload("res://traversal/washhouse.gd")
const Solids=preload("res://physics/world_solids.gd")

func restart() -> void:
	game=preload("res://traversal/field_motion.tscn").instantiate()
	root.add_child(game)
	game.lock=true
	await settle(10)
	game.begin_story()
	game.finish_story()
	await settle(4)

func travel(point: Vector2,frames: int=425) -> bool:
	for i in range(frames):
		await physics_frame
		var delta:=point-Vector2(game.player.position.x,game.player.position.z)
		if delta.length()<.16:
			return true
		var drive:=delta.normalized()*minf(1.0,delta.length()*3.6)
		game.drive_player(drive,false,false,DT,1.0,Vector2.ZERO)
		game.pose_player(DT,game.player.get_real_velocity())
		game.update_contact_camera(DT)
	print("Travel stalled at ",game.player.position," toward ",point)
	return false

func steer(input: Vector2,frames: int) -> void:
	for i in range(frames):
		await physics_frame
		game.drive_player(input,false,false,DT,1.0,Vector2.ZERO)
		game.pose_player(DT,game.player.get_real_velocity())
		game.update_contact_camera(DT)

func run() -> void:
	render=DisplayServer.get_name()!="headless" and "--gpu-motion" in OS.get_cmdline_user_args()
	if render:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	await restart()
	ok(game.saves.stem.ends_with("field-motion-v23"),"v23 checkpoint namespace")
	ok(is_equal_approx(game.camera_deadzone(),.14),"standard deadzone at fresh start")
	game.open_settings(Field.Phase.PAUSE)
	var sliders: Array[HSlider]=[]
	for item in game.choices.get_children():
		if item is HSlider:
			sliders.append(item)
	ok(sliders.size()==3,"actual settings menu contains controller deadzone")
	sliders[2].value=.23
	ok(is_equal_approx(game.camera_deadzone(),.23),"configuration is routed to native analog look reading")
	game.close_settings()
	game.resume_play()
	ok(await travel(Vector2(1.4,26.4)) and await travel(Vector2(5.85,24.35)),"walk from actual exterior spawn to washhouse")
	await steer(Vector2(0,-1),85)
	ok(game.player.position.z>23.52 and not game.contact.ducked,"standing capsule cannot enter low roof")
	game.handle(KEY_C)
	await steer(Vector2(0,-1),34)
	ok(game.contact.ducked and game.shell.shape.height<1.06 and game.player.position.z<23.10,"crouch shrinks real collider and reaches under roof")
	game.handle(KEY_C)
	await steer(Vector2.ZERO,5)
	ok(game.contact.blocked_stand and game.contact.ducked and not game.contact.wanted,"attempting to stand under ceiling stays low")
	game.update_motion_note()
	await shot("v23-crouch-under-roof",0.0)
	ok(await travel(Vector2(Wash.LOW_X,19.68)) and not game.contact.ducked and is_equal_approx(game.shell.shape.height,1.72),"real crawl route exits and safely restores standing height")

	ok(await travel(Vector2(13.42,19.34)) and await travel(Vector2(13.42,24.05)) and await travel(Vector2(Wash.RISE_X,24.05)) and await travel(Vector2(Wash.RISE_X,23.21)),"circumnavigate to the raised sill")
	await steer(Vector2.ZERO,8)
	var plan: Array[Vector3]=game.contact.mantle_plan(game.player,Vector3.FORWARD)
	ok(plan.size()==2,"same solid shape supports a valid mantle plan")
	var cap:=Solids.body(game.world,"TransientTestHeadroom")
	Solids.box(cap,Vector3(Wash.RISE_X,2.20,22.51),Vector3(2.2,.40,2.12))
	await settle(4)
	ok(game.contact.mantle_plan(game.player,Vector3.FORWARD).is_empty(),"overhead roof rejects the mantle before movement")
	game.world.remove_child(cap)
	cap.queue_free()
	await settle(4)
	game.handle(KEY_SPACE)
	await steer(Vector2(0,-1),3)
	ok(not game.contact.path.is_empty() and game.player.position.y<.3,"jump input begins swept lift rather than teleporting")
	game.update_motion_note()
	await shot("v23-mantle-sill",.13)
	await steer(Vector2.ZERO,65)
	ok(game.contact.completed==1 and game.player.position.y>.88 and game.player.position.y<.97 and game.player.is_on_floor(),"mantle ends on actual solid top and lands grounded")
	ok(game.contact.mantle_plan(game.player,Vector3.FORWARD).is_empty(),"empty space cannot mantle again")

	ok(await travel(Vector2(9.05,19.66)) and await travel(Vector2(9.3,17.72)),"walk off raised sill to open coast")
	game.yaw.rotation.y=0.0
	game.handle(KEY_Q)
	for i in range(32):
		game.update_contact_camera(DT)
	ok(game.pitch.position.x<-.52,"switch moves camera to left shoulder")
	game.handle(KEY_X)
	for i in range(32):
		game.update_contact_camera(DT)
	ok(game.pitch.position.x>.52,"gamepad-equivalent action moves camera to right shoulder")
	var p: Vector3=game.yaw.global_position
	var limiter:=Solids.body(game.world,"TestShoulderObstacle")
	Solids.box(limiter,p+Vector3(.44,0,0),Vector3(.22,1.5,1.2))
	await settle(4)
	game.update_contact_camera(DT)
	ok(absf(game.pitch.position.x)<.24,"camera retracts instantly before the side wall")
	game.world.remove_child(limiter)
	limiter.queue_free()
	await settle(4)
	game.update_contact_camera(DT)
	ok(game.pitch.position.x<.46,"camera does not snap outward when clearance returns")
	for i in range(32):
		game.update_contact_camera(DT)
	ok(game.pitch.position.x>.52,"camera recovers after side obstruction")
	game.yaw.rotation.y=-.62
	game.avatar.rotation.y=.6
	game.handle(KEY_R)
	for i in range(26):
		game.update_contact_camera(DT)
	ok(absf(angle_difference(game.yaw.rotation.y,game.avatar.rotation.y))<.035,"on-request recenter puts camera behind avatar")
	print("WILDHAVEN FIELD MOTION: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
