extends SceneTree
## Real renderer / canonical-world diagnostic. Scripted setups, not an unaided player test.
var game:Node3D
var folder:String
var rows:Array=[]
var frames:Array[float]=[]
var started:int
var previous:int
var phase:=""
var stats:Dictionary={}

func _initialize() -> void:
	call_deferred("run")

func skin_points(mesh:MeshInstance3D) -> Array[Vector3]:
	var result:Array[Vector3]=[]
	var rig:Skeleton3D=game.avatar.production_review.skeleton
	var arrays:=mesh.mesh.surface_get_arrays(0)
	var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var bones:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
	var transforms:Array[Transform3D]=[]
	for j in range(mesh.skin.get_bind_count()):
		var bone:=mesh.skin.get_bind_bone(j)
		if bone<0: bone=rig.find_bone(mesh.skin.get_bind_name(j))
		transforms.append(rig.get_bone_global_pose(bone)*mesh.skin.get_bind_pose(j))
	for i in range(points.size()):
		var point:=Vector3.ZERO
		for j in range(4):
			point+=(transforms[bones[i*4+j]]*points[i])*weights[i*4+j]
		result.append(rig.to_global(point))
	return result

func measure() -> void:
	var r=game.avatar.production_review
	stats.samples+=1
	if r.displayed: stats.shown+=1
	if stats.last_shown!=r.displayed:
		stats.visibility_changes+=1
		stats.last_shown=r.displayed
	stats.max_foot_proxy_m=maxf(stats.max_foot_proxy_m,r.foot_error)
	stats.max_grip_proxy_m=maxf(stats.max_grip_proxy_m,r.grip_error)
	stats.reasons[r.reason]=int(stats.reasons.get(r.reason,0))+1
	stats.states[r.current]=int(stats.states.get(r.current,0))+1
	if stats.samples%30!=0 or not r.displayed: return
	for side in ["-1","1"]:
		var mesh=r.imported.find_child("Sole"+side,true,false) as MeshInstance3D
		if mesh==null: continue
		var lowest:=INF
		var lowest_point:=Vector3.ZERO
		for p in skin_points(mesh):
			if p.y<lowest:
				lowest=p.y
				lowest_point=p
		var ray:=PhysicsRayQueryParameters3D.create(lowest_point+Vector3.UP*.6,lowest_point-Vector3.UP*1.0,1)
		var hit:=game.get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty():
			var gap:float=lowest-hit.position.y
			stats.sole_min_m=minf(stats.sole_min_m,gap)
			stats.sole_max_m=maxf(stats.sole_max_m,gap)

func reset_stats(label:String) -> void:
	if not phase.is_empty():
		if not is_finite(stats.sole_min_m): stats.sole_min_m=null
		if not is_finite(stats.sole_max_m): stats.sole_max_m=null
		stats.label=phase
		rows.append(stats.duplicate(true))
		print("NATIVE PHASE ",JSON.stringify(stats))
	phase=label
	stats={"samples":0,"shown":0,"visibility_changes":0,"last_shown":game.avatar.production_review.displayed,"max_foot_proxy_m":0.0,"max_grip_proxy_m":0.0,"sole_min_m":INF,"sole_max_m":-INF,"reasons":{},"states":{}}

func shot(label:String) -> void:
	await RenderingServer.frame_post_draw
	var error:=root.get_texture().get_image().save_png(folder.path_join(label+".png"))
	print("NATIVE IMAGE ",label," status=",error)

func seconds(duration:float,collect:bool=true) -> void:
	var until:=Time.get_ticks_msec()+int(duration*1000)
	while Time.get_ticks_msec()<until:
		await process_frame
		var now:=Time.get_ticks_usec()
		if collect:
			frames.append(float(now-previous)/1000.0)
			measure()
		previous=now

func place(at:Vector2) -> void:
	game.player.position=Vector3(at.x,game.ground(at.x,at.y)+.08,at.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.avatar.feet.reset()
	game.avatar.cancel_harvest()
	game.fieldcraft.reset()
	game.refresh_window()
	await seconds(.6,false)

func drive(action:String,duration:float) -> void:
	Input.action_press(action)
	await seconds(duration)
	Input.action_release(action)

func run() -> void:
	if DisplayServer.get_name()=="headless" or "--qa-fresh" not in OS.get_cmdline_user_args() or "--qa-campaign" not in OS.get_cmdline_user_args():
		printerr("Real renderer and isolated QA campaign required")
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--anfa-native-evidence="): folder=arg.trim_prefix("--anfa-native-evidence=")
	if not folder.is_absolute_path():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	if not is_instance_valid(game.avatar.production_review) or not game.avatar.production_review.loaded:
		printerr("Private candidate did not load")
		quit(1)
		return
	previous=Time.get_ticks_usec()
	await seconds(4,false)
	started=Time.get_ticks_msec()
	reset_stats("opening_idle")
	await seconds(10)
	await shot("01-opening")
	reset_stats("walk")
	await drive("wild_forward",2)
	await shot("02-walk")
	await seconds(8)
	reset_stats("run_and_transition")
	Input.action_press("wild_sprint")
	await drive("wild_forward",2)
	Input.action_release("wild_sprint")
	await shot("03-run")
	await seconds(8)
	reset_stats("sneak")
	Input.action_press("wild_dive")
	await drive("wild_back",2)
	Input.action_release("wild_dive")
	await seconds(3)
	reset_stats("jump_and_landing")
	game.handle_key(KEY_SPACE)
	await drive("wild_jump",.25)
	await shot("04-jump")
	await seconds(3)
	await shot("05-landing")
	# First-tool loop uses actual resource/recipe actions at explicit reachable setups.
	reset_stats("first_tool_scripted_approaches")
	for index in [11,12,13]:
		var p:Vector3=game.resource_foot(index)
		await place(Vector2(p.x,p.z)+Vector2(-.8,0))
		game.execute_interaction({"kind":"resource","index":index})
		await seconds(2)
	game.handle_key(KEY_1)
	await seconds(2)
	await shot("06-first-tool")
	print("NATIVE FIRST TOOL owned=",game.state.world().buildings.has("axe")," wood=",game.state.count("wood")," stone=",game.state.count("stone")," fiber=",game.state.count("fiber"))
	# Keep tool contact fixtures explicit; not free resources in a normal save.
	game.state.world().buildings["axe"]=true
	game.state.world().buildings["hammer"]=true
	for side in [-1.0,1.0]:
		reset_stats("axe_left" if side<0 else "axe_right")
		game.shoulder_sign=side
		var p:Vector3=game.resource_foot(0)
		await place(Vector2(p.x-1.05,p.z))
		game.yaw.rotation.y=-PI*.5
		game.pitch.rotation.x=-.18
		await seconds(2)
		game.fieldcraft.request(0)
		await seconds(.15)
		print("NATIVE AXE EDGE gap_m=",game.avatar.axe_edge_world().distance_to(game.fieldcraft.bark_contact(0)))
		await shot("07-axe-left" if side<0 else "08-axe-right")
		await seconds(4)
	reset_stats("hammer")
	game.lock_input=true
	game.avatar.cancel_harvest()
	game.avatar.carry("hammer",1.0)
	game.avatar.harvest_gesture("hammer")
	for i in range(24):
		await physics_frame
		game.avatar.animate(1.0/60.0,0.0,true,false)
		game.avatar.sync_production_review(1.0/60.0,0.0,true,false,false)
		measure()
		if i==8: await shot("09-hammer")
	game.lock_input=false
	reset_stats("duck_mantle_fallback")
	game.avatar.sync_production_review(.016,0.0,true,false,false,true)
	await shot("10-unsupported-fallback")
	print("NATIVE UNSUPPORTED fallback=",not game.avatar.production_review.displayed)
	await place(Vector2.ZERO)
	await seconds(4)
	# Free locomotion at the opening, both shoulder settings, followed by coastline.
	for side in [-1.0,1.0]:
		reset_stats("camera_left" if side<0 else "camera_right")
		game.shoulder_sign=side
		await seconds(10)
		await shot("11-camera-left" if side<0 else "12-camera-right")
	reset_stats("front_art_review")
	game.yaw.rotation.y=game.avatar.rotation.y+PI
	await seconds(4)
	await shot("13-front-art")
	reset_stats("coast_swim")
	var wet:=Vector2.ZERO
	var found:=false
	for x in range(-35,36,3):
		for z in range(-35,36,3):
			if game.ground(x,z)<-1.2:
				wet=Vector2(x,z)
				found=true
				break
		if found: break
	if found:
		await place(wet)
		await drive("wild_forward",2)
		await shot("14-swim")
		await seconds(8)
	print("NATIVE SWIM water_fixture=",found," tide_zone=",game.tide.zone)
	await place(Vector2.ZERO)
	reset_stats("ten_minute_live_world_soak")
	while Time.get_ticks_msec()-started<600000:
		await seconds(10)
		print("NATIVE LIVE seconds=",(Time.get_ticks_msec()-started)/1000," shown=",game.avatar.production_review.displayed," reason=",game.avatar.production_review.reason)
	await shot("15-ten-minutes")
	reset_stats("")
	frames.sort()
	var report={"scope":"scripted real renderer / live canonical world; not unaided player or art approval","elapsed_seconds":(Time.get_ticks_msec()-started)/1000.0,"frame_samples":frames.size(),"frame_ms_p50":frames[int(frames.size()*.5)],"frame_ms_p95":frames[int(frames.size()*.95)],"frame_ms_max":frames[-1],"phases":rows}
	var file:=FileAccess.open(folder.path_join("native-playtest.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	print("NATIVE PLAYTEST REPORT ",JSON.stringify(report))
	quit()
