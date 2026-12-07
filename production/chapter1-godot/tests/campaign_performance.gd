extends SceneTree
const Probe=preload("res://tests/campaign_perf_probe.gd")
const Checkpoint=preload("res://checkpoint.gd")
const State=preload("res://state.gd")
const MIB:=1048576.0
var game: Node3D
var first:=0
var old_frame:=0
var report: Dictionary={}
var frame_times: Array[float]=[]
var setup_times: Array[float]=[]
var gpu_times: Array[float]=[]
var draw: Array[float]=[]
var ram: Array[float]=[]
var vram: Array[float]=[]
var errors:=0
var stats_tag:="baseline"
var cache_before: Dictionary={}
var frame_boundary=preload("res://tests/frame_boundary_probe.gd").new()

func _initialize() -> void:
	call_deferred("run")

func percentile(source: Array[float],p: float) -> float:
	if source.is_empty():
		return -1.0
	var sorted:=source.duplicate()
	sorted.sort()
	return sorted[clampi(ceili(p*sorted.size())-1,0,sorted.size()-1)]

func stats(data: Array[float]) -> Dictionary:
	return {"n":data.size(),"p50":snappedf(percentile(data,.5),.001),"p95":snappedf(percentile(data,.95),.001),"p99":snappedf(percentile(data,.99),.001),"max":snappedf(percentile(data,1.),.001)}

func clear() -> void:
	frame_times.clear()
	setup_times.clear()
	gpu_times.clear()
	draw.clear()
	ram.clear()
	vram.clear()
	game.span_chunk.clear()
	game.span_attach.clear()
	game.span_edit.clear()
	cache_before=game.terrain_residency.counters()
	frame_boundary.reset()
	old_frame=Time.get_ticks_usec()

func wait_frames(n: int) -> void:
	for i in range(n):
		await process_frame

func at(x: float,z: float,angle: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+.18,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=angle
	game.avatar.rotation.y=angle
	game.pitch.rotation.x=-.21
	game.refresh_window()

func sample(i: int) -> void:
	var now:=Time.get_ticks_usec()
	frame_boundary.on_process(now)
	frame_times.append(float(now-old_frame)*.001)
	old_frame=now
	if i%12==0:
		setup_times.append(RenderingServer.get_frame_setup_time_cpu())
		var gpu:=RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
		if is_finite(gpu) and gpu>0.0:
			gpu_times.append(gpu)
		draw.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		ram.append(float(OS.get_static_memory_usage())/MIB)
		var memory:=Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
		if memory>0.0:
			vram.append(memory/MIB)

func slice(name: String) -> void:
	report[name]={"frame_ms":stats(frame_times),"render_setup_cpu_ms":stats(setup_times),"gpu_ms":stats(gpu_times),
		"draw_calls":stats(draw),"godot_static_mib":stats(ram),"renderer_memory_mib":stats(vram),
		"chunk_ms":stats(game.span_chunk),"install_collision_grove_ms":stats(game.span_attach),"edit_remesh_ms":stats(game.span_edit)}
	var after: Dictionary=game.terrain_residency.counters()
	var delta: Dictionary={}
	for key: String in after:
		delta[key]=after[key]-cache_before.get(key,0)
	report[name]["terrain_residency"]=delta
	report[name]["resident_meshes"]=game.terrain_residency.meshes.size()
	report[name]["resident_depth_textures"]=game.terrain_residency.depth_textures.size()
	report[name]["frame_boundary"]=frame_boundary.snapshot()
	print("WILDHAVEN PERFORMANCE "+name+" "+JSON.stringify(report[name]))

func check(v: bool,message: String) -> void:
	if not v:
		errors+=1
		printerr("INVALID FIXTURE: ",message)

func run() -> void:
	if DisplayServer.get_name()=="headless" or not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--profile-tag="):
			stats_tag=arg.trim_prefix("--profile-tag=")
	if not stats_tag.is_valid_identifier():
		quit(2)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.size=Vector2i(1280,720)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	frame_boundary.start()
	game=Probe.new()
	game.name="WildhavenChapterOne"
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	check(game.integrated and game.expedition_started,"started the integrated main campaign")
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	game.lock_input=true
	report.meta={"seed":game.state.seed_value,"engine":Engine.get_version_info().string,"size":[1280,720],"vsync":"off","tag":stats_tag,"renderer":RenderingServer.get_current_rendering_method()}
	report.initial_load_ms=stats(game.span_load)
	at(6.6,-8.1,-1.0)
	await wait_frames(155)
	clear()
	for i in range(430):
		await process_frame
		sample(i)
	slice("steady_forest")
	clear()
	for i in range(660):
		if i%42==0:
			var x: float=15.2 if (i/42)%2==0 else 16.8
			at(x,11.0,-.58)
		await process_frame
		sample(i)
	check(game.span_chunk.size()>=40,"crossing crosses chunk boundary repeatedly")
	slice("stream_churn")
	at(-17.38,-2.0,-PI*.5)
	await wait_frames(115)
	game.state.world().buildings.merge({"axe":true,"bench":true})
	game.state.add("wood",16)
	game.state.add("stone",6)
	clear()
	var accepted:=0
	for i in range(260):
		if i in [0,50,100,150,200]:
			var x:=13+int(i/50)*3
			var z:=-15
			var y:=roundi(game.ground(x,z))
			if game.state.carve(Vector3i(x,y,z),false)>0:
				game.render_edits(x,z)
				accepted+=1
		await process_frame
		sample(i)
	check(accepted>=3,"actual voxel digs, not rejected operations")
	report.digs_accepted=accepted
	slice("dig")
	at(-17.38,-2.0,-PI*.5)
	await wait_frames(70)
	clear()
	game.handle_key(KEY_B)
	game.builder.tick(.06)
	game.handle_key(KEY_E)
	for i in range(175):
		await process_frame
		sample(i)
	check(game.builder.bodies.size()==1,"actual legal built deck")
	slice("build")
	var store:=Checkpoint.new()
	store.folder="user://qa-campaign-prof-%d"%Time.get_ticks_usec()
	var target: Vector3=game.player.position
	game.store_position()
	check(store.save_data(game.state),"isolated benchmark save")
	var restored:=State.new()
	var read:=Time.get_ticks_usec()
	check(store.load_data(restored),"restore from isolated disk checkpoint")
	report.checkpoint_parse_ms=float(Time.get_ticks_usec()-read)*.001
	game.state=restored
	clear()
	game.load_world()
	for i in range(130):
		await process_frame
		sample(i)
	check(game.builder.bodies.size()==1 and game.player.position.distance_to(target)<.03,"continue scene has its deck and position")
	report.continue_world_ms=stats(game.span_load)
	slice("continue")
	frame_boundary.stop()
	report.errors=errors
	var out:=FileAccess.open("res://build/campaign-perf-"+stats_tag+".json",FileAccess.WRITE)
	out.store_string(JSON.stringify(report,"  "))
	out.close()
	print("WILDHAVEN PROFILE REPORT "+stats_tag+" errors="+str(errors))
	quit(1 if errors else 0)
