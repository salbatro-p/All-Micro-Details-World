extends SceneTree
## Scripted native-input route coverage. No normal saves and no unaided-player claim.
const Chapter=preload("res://chapter.gd")
const CoastReview=preload("res://presentation/coastal_art_review.gd")
var game:Node3D
var seed_value:=54321
var checks:=0
var failures:=0
var movement_frames:=0
var evidence:=""
var samples:Array[float]=[]
var phase_frames:Dictionary={}
var states:Dictionary={}
var phase:="opening"
var previous:=0
var record:=false
var profile:="candidate"
var slow_frames:Array[Dictionary]=[]
var surface_contacts:Array[Dictionary]=[]

func _initialize() -> void:
	call_deferred("run")

func _process(_delta:float) -> bool:
	if record:
		var now:=Time.get_ticks_usec()
		var elapsed:=float(now-previous)/1000.0
		samples.append(elapsed)
		if elapsed>50.0:
			slow_frames.append({"ms":elapsed,"phase":phase,"position":[game.player.position.x,game.player.position.y,game.player.position.z],"chunks":game.chunks.size(),"process_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000.0,"physics_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0})
		if not phase_frames.has(phase): phase_frames[phase]=[]
		phase_frames[phase].append(elapsed)
		previous=now
		var r=game.avatar.production_review
		if is_instance_valid(r):
			var key:String=phase+"/"+r.current+("/shown" if r.displayed else "/fallback")
			states[key]=int(states.get(key,0))+1
	return false

func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL seed ",seed_value," ",label)

func ticks(n:int) -> void:
	for i in range(n): await physics_frame

func clear_input() -> void:
	for name in ["wild_left","wild_right","wild_forward","wild_back","wild_sprint","wild_jump","wild_dive"]: Input.action_release(name)

func walk(to:Vector2,sprint:bool=false) -> bool:
	for tick in range(600):
		await physics_frame
		movement_frames+=1
		var delta:Vector2=to-Vector2(game.player.position.x,game.player.position.z)
		if delta.length()<.18:
			clear_input()
			return true
		var direction:=delta.normalized()
		var aim:=atan2(-direction.x,-direction.y)
		game.yaw.rotation.y=lerp_angle(game.yaw.rotation.y,aim,.25)
		var local:Vector3=game.yaw.global_basis.inverse()*Vector3(direction.x,0,direction.y)
		var strength:=minf(1.0,delta.length()*3.1)
		Input.action_press("wild_forward",maxf(0.0,-local.z)*strength)
		Input.action_press("wild_back",maxf(0.0,local.z)*strength)
		Input.action_press("wild_left",maxf(0.0,-local.x)*strength)
		Input.action_press("wild_right",maxf(0.0,local.x)*strength)
		if sprint: Input.action_press("wild_sprint")
	clear_input()
	printerr("STALLED seed=",seed_value," pos=",game.player.position," target=",to)
	return false

func route(points:Array) -> bool:
	for p:Vector2 in points:
		if not await walk(p): return false
	return true

func key(code:int) -> void:
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.keycode=code
	event.pressed=true
	Input.parse_input_event(event)
	# Multiple physics catch-up ticks may occur before input/UI dispatch.
	# Observe render-loop turns before checking the resulting real menu.
	await process_frame
	await process_frame
	await ticks(2)
	event=event.duplicate()
	event.pressed=false
	Input.parse_input_event(event)
	await process_frame
	await process_frame
	await ticks(2)

func use_resource(index:int) -> bool:
	clear_input()
	await ticks(12)
	game.camera.look_at(game.resource_contact(index))
	var aimed:int=game.aimed_resource()
	check(aimed==index and game.resource_reachable(index),"visible reachable actual target "+str(index))
	if aimed!=index or not game.resource_reachable(index): return false
	await key(KEY_E)
	return true

func shot(label:String) -> void:
	var was_recording:=record
	record=false
	clear_input()
	await ticks(30)
	if profile=="candidate": measure_surfaces(label)
	if not evidence.is_empty() and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(evidence.path_join(str(seed_value)+"-"+profile+"-"+label+".png"))==OK,"capture "+label)
	previous=Time.get_ticks_usec()
	record=was_recording

func skin_points(mesh:MeshInstance3D) -> Array[Vector3]:
	var result:Array[Vector3]=[]
	var rig:Skeleton3D=game.avatar.production_review.skeleton
	var arrays:=mesh.mesh.surface_get_arrays(0)
	var transforms:Array[Transform3D]=[]
	for j in range(mesh.skin.get_bind_count()):
		var bone:=mesh.skin.get_bind_bone(j)
		if bone<0: bone=rig.find_bone(mesh.skin.get_bind_name(j))
		transforms.append(rig.get_bone_global_pose(bone)*mesh.skin.get_bind_pose(j))
	for v in range(arrays[Mesh.ARRAY_VERTEX].size()):
		var point:=Vector3.ZERO
		for j in range(4):
			var k:=v*4+j
			point+=(transforms[arrays[Mesh.ARRAY_BONES][k]]*arrays[Mesh.ARRAY_VERTEX][v])*arrays[Mesh.ARRAY_WEIGHTS][k]
		result.append(rig.to_global(point))
	return result

func measure_surfaces(label:String) -> void:
	var review=game.avatar.production_review
	if not is_instance_valid(review):
		check(false,"candidate required for surface measurement")
		return
	for side in ["-1","1"]:
		var mesh:MeshInstance3D=review.imported.find_child("Sole"+side,true,false)
		var minimum:=INF
		var hits:=0
		var points:=skin_points(mesh)
		for p:Vector3 in points:
			var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.45,p-Vector3.UP*.55,1)
			var hit:=game.get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty(): continue
			hits+=1
			minimum=minf(minimum,p.y-hit.position.y)
		surface_contacts.append({"checkpoint":label,"side":side,"minimum_all_vertices_gap_m":minimum,"hits":hits,"vertices":points.size(),"grounded":game.player.is_on_floor(),"wrist_degrees":rad_to_deg(review.wrist_angle),"palm_proxy_m":review.grip_error})
		check(hits==points.size() and minimum>=-.010 and minimum<=.010,label+" actual settled sole within 10mm on native terrain "+side)

func environment_checks() -> void:
	var requested:=false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--environment-review-asset=") or arg.begins_with("--environment-main-asset="): requested=true
	if not requested: return
	check(CoastReview.enabled and CoastReview.meshes.size()==(8 if CoastReview.version=="v1.1" else 7) and CoastReview.textures.size()==9,"exact environment kit and maps actually imported")
	check(game.terrain_material.get_shader_parameter("review_materials")==true,"private terrain shader enabled")
	var pairs:=0
	var aligned:=true
	for chunk:Node3D in game.chunks.values():
		for item in chunk.find_children("*_Review","MultiMeshInstance3D",false,false):
			var near_visual:=item as MultiMeshInstance3D
			var old_name:=String(near_visual.name).trim_suffix("_Review")
			var far_visual:=chunk.get_node_or_null(NodePath(old_name)) as MultiMeshInstance3D
			pairs+=1
			if far_visual==null or far_visual.multimesh.instance_count!=near_visual.multimesh.instance_count:
				aligned=false
				continue
			if far_visual.visibility_range_begin!=CoastReview.near_range or near_visual.visibility_range_end!=CoastReview.near_range:
				aligned=false
			if not far_visual.multimesh.custom_aabb.is_equal_approx(near_visual.multimesh.custom_aabb) or far_visual.multimesh.custom_aabb.size.length_squared()<=0.0:
				aligned=false
			for i in range(near_visual.multimesh.instance_count):
				if not near_visual.multimesh.get_instance_transform(i).is_equal_approx(far_visual.multimesh.get_instance_transform(i)):
					aligned=false
	check(pairs>0 and aligned,"private near/far batches retain identical seeded transforms, bounds and ranges")
	check((game.ocean.material_override as ShaderMaterial).get_shader_parameter("review_style")==true,"private water style actually enabled")
	print("COAST ART REVIEW PAIRS: ",pairs)

func finish() -> void:
	clear_input()
	record=false
	environment_checks()
	if profile=="candidate":
		check(not states.keys().any(func(k:String): return k.ends_with("/fallback")),"no candidate fallback flicker during recorded routes")
	var result:Dictionary={"seed":seed_value,"checks":checks,"failures":failures,"movement_frames":movement_frames,"states":states,"profile":profile,"scope":"scripted native input/physics routes, not unaided human acceptance","renderer":RenderingServer.get_current_rendering_method(),"viewport":[root.size.x,root.size.y],"slow_frames":slow_frames,"surface_contacts":surface_contacts}
	if not samples.is_empty():
		samples.sort()
		result.frame_ms={"n":samples.size(),"p50":samples[int(samples.size()*.5)],"p95":samples[int(samples.size()*.95)],"p99":samples[int(samples.size()*.99)],"max":samples[-1]}
	result.phase_frame_ms={}
	for name in phase_frames:
		var values:Array=phase_frames[name]
		values.sort()
		result.phase_frame_ms[name]={"n":values.size(),"p50":values[int(values.size()*.5)],"p95":values[int(values.size()*.95)],"max":values[-1]}
	if not evidence.is_empty():
		var f:=FileAccess.open(evidence.path_join(str(seed_value)+"-"+profile+".json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(result,"\t"))
	print("SEED PLAYTEST ",JSON.stringify(result))
	print("WILDHAVEN SEED PLAYTEST: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)

func run() -> void:
	if "--qa-fresh" not in OS.get_cmdline_user_args() or "--qa-campaign" not in OS.get_cmdline_user_args():
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="): seed_value=int(arg.trim_prefix("--seed="))
		if arg.begins_with("--seed-evidence="): evidence=arg.trim_prefix("--seed-evidence=")
		if arg=="--baseline-avatar": profile="baseline"
	if not seed_value in Chapter.FIRST_LIGHT_SEEDS:
		quit(2)
		return
	if not evidence.is_empty(): DirAccess.make_dir_recursive_absolute(evidence)
	if DisplayServer.get_name()!="headless":
		root.size=Vector2i(1920,1080)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.state.start(seed_value)
	game.screen_story.finish()
	game.set_process_input(false)
	# Native events still go through _unhandled_input; external mouse motion is ignored.
	await ticks(45)
	check(game.state.seed_value==seed_value and game.state.bag.is_empty(),"actual seed and empty first inventory")
	check(game.quartz_lookout!=null and game.shore_span!=null,"coastal alternatives present")
	if profile=="candidate":
		check(is_instance_valid(game.avatar.production_review) and game.avatar.production_review.loaded and game.avatar.production_review.displayed,"verified candidate actually displayed at handoff")
	else:
		check(not is_instance_valid(game.avatar.production_review),"baseline comparison uses only default avatar")
	check(game.hud.objective.visible,"hints on at first handoff")
	await shot("opening")
	previous=Time.get_ticks_usec()
	record=true
	phase="gather"
	check(await walk(Vector2(-1.1,-3.7)),"walk from spawn to driftwood")
	await use_resource(11)
	check(game.state.count("wood")==4,"real E driftwood pickup")
	check(await walk(Vector2(3,-2.1)),"walk to loose flint")
	await use_resource(12)
	check(game.state.count("stone")==6,"real E flint pickup")
	check(await route([Vector2(1,.42),Vector2(0,2.7)]),"walk to reed bed")
	await use_resource(13)
	check(game.state.count("fiber")==3,"real E reed pickup")
	await key(KEY_I)
	check(game.shell.visible and game.shell.current=="kit","native I event opens Field Kit before recipe inspection")
	if not game.shell.visible or game.shell.current!="kit":
		finish()
		return
	var button:Button=game.shell.actions.get("craft-axe")
	check(is_instance_valid(button) and not button.disabled,"real Field Kit permits paid axe recipe")
	if is_instance_valid(button) and not button.disabled: button.pressed.emit()
	check(game.state.world().buildings.has("axe") and game.state.count("wood")==2 and game.state.count("stone")==4,"axe uses exact gathered stock")
	game.resume_game()
	phase="axe"
	check(await walk(Vector2(3.05,3)),"walk to physical bark reach")
	for hit in range(3):
		# Wildlife/props may displace a real player between impacts. Re-approach
		# through the motor rather than assuming three stationary strikes.
		check(await walk(Vector2(3.05,3)),"re-approach bark for accepted impact "+str(hit+1))
		print("SEED AXE before ",hit," pos=",game.player.position," reach=",game.fieldcraft.axe_in_reach(0)," hp=",game.state.health)
		await use_resource(0)
		await ticks(40)
		print("SEED AXE after ",hit," marks=",game.fieldcraft.marks," wood=",game.state.count("wood")," notice=",game.message)
	check(game.state.world().removed.has("starter-0") and game.state.count("wood")==8,"three accepted impacts fell tree and give six wood")
	await shot("axe")
	await key(KEY_2)
	check(game.state.world().buildings.has("camp") and game.state.count("wood")==5 and game.state.count("stone")==2,"camp choice pays exact cost")
	if failures>0:
		finish()
		return
	phase="coast_lower"
	game.update_preference("exploration_hints",false)
	check(not game.hud.objective.visible,"hints off remains free exploration")
	var lower:=await route([Vector2(2.4,2.6),Vector2(6.8,3.3),Vector2(9,5.7),Vector2(14,3.4),Vector2(19,2.8),Vector2(23.3,3.15),Vector2(26.7,4),Vector2(28.1,4),Vector2(28.65,5.6),Vector2(31,6.95),Vector2(33.12,6.95),Vector2(40.8,6.95),Vector2(40.05,10.2),Vector2(40.05,12.5)])
	check(lower and game.quartz_lookout.at_observation(game.player.position),"continuous free lower coast route")
	if not lower:
		finish()
		return
	await shot("lookout")
	phase="coast_ridge"
	check(await route([Vector2(40.22,13.67),Vector2(44.4,12.57),Vector2(49.4,12.5),Vector2(54,12.5),Vector2(59,12.5),Vector2(66,12.5),Vector2(70.05,12.6)]),"continuous exposed ridge and inlet route")
	check(game.quartz_lookout.at_marker(game.player.position),"actual inlet mark reachable without lens")
	await shot("inlet")
	await key(KEY_V)
	await ticks(25)
	check(game.camera_shoulder.position.x<0,"left shoulder at actual inlet")
	await shot("inlet-left")
	await key(KEY_V)
	await ticks(25)
	check(game.camera_shoulder.position.x>0,"right shoulder at actual inlet")
	check(game.chunks.size()<=25 and game.state.health>0,"bounded resident chunks and living player after route")
	finish()
