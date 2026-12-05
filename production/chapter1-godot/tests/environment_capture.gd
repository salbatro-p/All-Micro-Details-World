extends SceneTree
var game:Node3D
var output:String
var seed_value:=54321
var rows:Array=[]
var weather:=false
func _initialize() -> void:
	call_deferred("run")
func frames(n:int) -> void:
	for i in range(n): await process_frame
func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args():
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence="): output=arg.trim_prefix("--evidence=")
		if arg.begins_with("--seed="): seed_value=int(arg.trim_prefix("--seed="))
		if arg=="--weather": weather=true
	if output.is_empty():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1920,1080)
	DisplayServer.window_set_size(root.size)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game=load("res://main.tscn").instantiate()
	game.qa_campaign_folder="user://environment-qa-capture"
	root.add_child(game)
	game.save_store.folder="user://environment-qa-capture"
	game.set_process_input(false)
	game.set_physics_process(false)
	game.state.start(seed_value)
	game.state.intro_complete=true
	game.load_world()
	game.shell.hide()
	game.hud.hide()
	game.camera.top_level=true
	game.set_process(false)
	if weather:
		game.state.tick=330
		game.coastal_weather.tick(.21)
	var views=[
		["opening",Vector3(-3,3.9,-6),Vector3(11,2,8)],
		["meadow",Vector3(-8,3.8,4),Vector3(-18,2,-12)],
		["arch",Vector3(10,4.4,3),Vector3(18,3.5,10)],
		["coast",Vector3(24,5.7,-1),Vector3(43,1,12)],
		["inlet",Vector3(59,6.0,17),Vector3(71,1,3)]]
	if "--single" in OS.get_cmdline_user_args(): views=views.slice(0,1)
	if "--landmarks" in OS.get_cmdline_user_args():
		views=[["limestone-arch",Vector3(26,5,20),Vector3(37,6,26)],["sea-stack",Vector3(47,5,42),Vector3(55,4,55)]]
	for view in views:
		game.player.position=Vector3(view[1].x,game.ground(view[1].x,view[1].z)+.2,view[1].z)
		game.refresh_window()
		while not game.wanted.is_empty(): game.create_chunk(game.wanted.pop_front())
		game.camera.global_position=Vector3(view[1].x,game.ground(view[1].x,view[1].z)+view[1].y,view[1].z)
		game.camera.look_at(Vector3(view[2].x,maxf(.15,game.ground(view[2].x,view[2].z))+view[2].y,view[2].z))
		if weather: game.coastal_weather.tick(.21)
		var horizon:Node=game.scene_world.get_node_or_null("DistantCoast")
		var warmup_start:=Time.get_ticks_usec()
		if horizon!=null:
			horizon.synchronize()
			var turns:=0
			while turns<2400:
				var ready:bool=horizon.settled() if horizon.has_method("settled") else horizon.pending.is_empty()
				if ready: break
				await process_frame
				turns+=1
			if turns>=2400:
				printerr("FAIL horizon warmup timeout")
				quit(1)
				return
		var warmup_ms:float=float(Time.get_ticks_usec()-warmup_start)/1000.
		await frames(90)
		var samples:Array[float]=[]
		var draws:Array[float]=[]
		var primitives:Array[float]=[]
		var previous:=Time.get_ticks_usec()
		for i in range(180):
			await process_frame
			var now:=Time.get_ticks_usec()
			samples.append(float(now-previous)/1000.)
			previous=now
			draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			primitives.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		samples.sort()
		draws.sort()
		primitives.sort()
		await RenderingServer.frame_post_draw
		var saved:=root.get_texture().get_image().save_png(output.path_join(str(seed_value)+"-"+view[0]+".png"))
		rows.append({"view":view[0],"capture_ok":saved==OK,"horizon_warmup_ms":warmup_ms,"frame_ms":{"n":samples.size(),"p50":samples[90],"p95":samples[171],"p99":samples[178]},"draw_calls":draws[90],"primitives":primitives[90],"chunks":game.chunks.size(),"collision_sha256":collision_signature(),"state_sha256":JSON.stringify(game.state.snapshot()).sha256_text()})
	var result={"seed":seed_value,"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name(),"viewport":[root.size.x,root.size.y],"scope":"fixed cameras, warmed real renderer; not traversal or shipping performance","views":rows}
	var file:=FileAccess.open(output.path_join(str(seed_value)+"-render.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"\t"))
	file.close()
	print("ENVIRONMENT CAPTURE ",JSON.stringify(result))
	game.free()
	quit()
func collision_signature() -> String:
	var values:Array[String]=[]
	for node in game.find_children("*","CollisionShape3D",true,false):
		# Dynamic loose props settle with real frame timing; compare static gameplay geometry.
		var owner_node:Node=node.get_parent()
		while owner_node!=null and not owner_node is CollisionObject3D: owner_node=owner_node.get_parent()
		if not owner_node is StaticBody3D: continue
		var properties:Dictionary={}
		for prop in node.shape.get_property_list():
			if prop.usage & PROPERTY_USAGE_STORAGE and not prop.name in ["resource_name","resource_local_to_scene","script"]:
				properties[prop.name]=var_to_str(node.shape.get(prop.name))
		values.append(node.shape.get_class()+var_to_str(node.global_transform)+JSON.stringify(properties))
	values.sort()
	return "\n".join(values).sha256_text()
