extends SceneTree
const Recovery=preload("res://presentation/boom_recovery.gd")
const Solid=preload("res://physics/world_solids.gd")
const Shore=preload("res://presentation/first_shore.gd")
var game: Node3D
var checks:=0
var errors:=0

func _initialize() -> void:
	call_deferred("run")

func ok(test: bool,label: String) -> void:
	checks+=1
	if not test:
		errors+=1
		printerr("FAIL: ",label)

func settle(n: int) -> void:
	for i in range(n):
		await physics_frame

func position_actor(at: Vector3,angle: float,tilt: float) -> void:
	game.player.position=at
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=angle
	game.avatar.rotation.y=angle
	game.pitch.rotation.x=tilt
	game.refresh_window()

func step_camera() -> float:
	return game.camera.position.z

func run() -> void:
	var filter:=Recovery.new()
	ok(is_equal_approx(filter.step(5.6,1.0/60.0),5.6),"first placement settles without old-scene lag")
	ok(is_equal_approx(filter.step(1.2,1.0/60.0),1.2),"near obstacle compresses without blending")
	var previous:=1.2
	var max_delta:=0.0
	for i in range(20):
		var next:=filter.step(5.6,1.0/60.0)
		max_delta=maxf(max_delta,next-previous)
		previous=next
	ok(previous>5.6-.23 and max_delta<.76,"clearance extends gradually to at least 95% in one third of a second")
	ok(is_equal_approx(filter.step(3.1,.01,true),3.1),"reduced-motion mode has no easing tail")
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	var visible_test: bool=DisplayServer.get_name()!="headless" and "--gpu-contact" in OS.get_cmdline_user_args()
	if visible_test:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	position_actor(Vector3(0,18,0),0.0,0.0)
	game.camera_return.reset()
	await settle(27)
	var clear: float=game.camera_mount.position.z
	ok(clear>4.9 and absf(clear-step_camera())<.11,"unobstructed native boom reaches scene length")
	var wall:=Solid.body(game.scene_world,"NativeCameraTestWall")
	Solid.box(wall,game.pitch.global_position+Vector3.BACK*2.40,Vector3(2,3,.28))
	await settle(5)
	var short: float=game.camera_mount.position.z
	ok(short<clear-1.7 and absf(short-step_camera())<.035,"real static wall immediately shortens displayed camera")
	wall.queue_free()
	var saw_easing:=false
	var exceeded:=false
	var began:=false
	var peak_delta:=0.0
	var frame_before:=short
	var delay:=0
	for i in range(33):
		await process_frame
		var cap: float=game.camera_mount.position.z
		var actual:=step_camera()
		peak_delta=maxf(peak_delta,actual-frame_before)
		frame_before=actual
		if cap>clear-.05:
			delay+=1
			if delay==1:
				began=actual<cap-.19
			saw_easing=saw_easing or actual<cap-.19
		exceeded=exceeded or actual>cap+.0001
	ok(began and saw_easing and not exceeded and peak_delta<.95,"swept camera extension eased in play and stayed inside the native cap")
	# Camera easing uses render delta; headless process and physics frame counts
	# are not a wall-time duration. Preserve the bound after an explicit interval.
	await create_timer(.60).timeout
	ok(step_camera()>=clear-.08,"camera recovers to full view after a short clear interval")
	var side:=Solid.body(game.scene_world,"NativeShoulderTestWall")
	Solid.box(side,game.yaw.global_position+Vector3.RIGHT*.48,Vector3(.12,1.8,2.0))
	await settle(5)
	ok(game.camera_shoulder.position.x<.30,"real side wall retracts shoulder before the camera enters it")
	side.queue_free()
	await settle(28)
	ok(game.camera_shoulder.position.x>.69,"native shoulder view recovers after side clearance")
	print("CONTACT V17 CAMERA: clear=",clear," blocked=",short," peak adjacent step=",peak_delta," final=",step_camera())
	var limestone: Vector2=Shore.SPLIT_RIDGE[0]
	var ground_y: float=game.ground(limestone.x,limestone.y)
	var space:=game.get_world_3d().direct_space_state
	var line:=PhysicsRayQueryParameters3D.create(Vector3(limestone.x,ground_y+6,limestone.y),Vector3(limestone.x,ground_y+.3,limestone.y),1)
	var hit:=space.intersect_ray(line)
	ok(not hit.is_empty() and str(hit.collider.name)=="SplitRidgeStone" and hit.position.y>ground_y+2.0,"visible landmark has native solid silhouette")
	var at:=Vector3(8.7,game.ground(8.7,2.66)+.08,2.66)
	position_actor(at,.055,-.25)
	game.state.world().buildings.merge({"axe":true,"bench":true,"hammer":true})
	await settle(22)
	game.camera.look_at(game.resource_contact(5))
	game._refresh_ui()
	var found:bool=game.aimed_resource()==5 and game.resource_reachable(5)
	ok(found and game.contact_marker.visible and game.contact_marker.global_position.is_equal_approx(game.resource_contact(5)+Vector3.UP*.43),"only the real aimed quartz gets the current mineral contact marker")
	var mineral: Node=game.local_markers.get_node_or_null("ResourceRock_5")
	ok(mineral is StaticBody3D and mineral.get_child_count()==2,"quartzes are distinguishable solid deposits, not intangible decoration")
	if visible_test:
		await shot("v17-vein-target")
		position_actor(Vector3(-4.2,game.ground(-4.2,-12.8)+.08,-12.8),.94,-.12)
		await settle(37)
		game._refresh_ui()
		await shot("v17-split-ridge")
	print("WILDHAVEN CONTACT V17: %d checks, %d failures" % [checks,errors])
	quit(1 if errors else 0)

func shot(id: String) -> void:
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	ok(frame.save_jpg("res://build/"+id+".jpg",.9)==OK,"visible "+id)
