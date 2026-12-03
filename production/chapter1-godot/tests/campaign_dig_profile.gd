extends SceneTree
const Probe=preload("res://tests/dig_stage_probe.gd")
const Checkpoint=preload("res://checkpoint.gd")
var game: Node3D
var tag:="dig_before_a"
var failed:=0
var preceding:=0
var frames: Array[float]=[]
var rows: Array[Dictionary]=[]

func _initialize() -> void:
	call_deferred("run")

func after_frames(n: int) -> void:
	for i in range(n):
		await process_frame

func pose(x: float,z: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+.19,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=2.14
	game.pitch.rotation.x=-.29
	game.refresh_window()

func condition(value: bool,detail: String) -> void:
	if not value:
		failed+=1
		printerr("INVALID FIXTURE: ",detail)

func apply(x: int,z: int,fill: bool=false) -> bool:
	var y:=roundi(game.ground(x,z))
	var dirty: Dictionary={}
	if game.state.carve(Vector3i(x,y,z),fill,dirty)<=0:
		return false
	preceding=Time.get_ticks_usec()
	game.render_edits(x,z,dirty)
	await process_frame
	var frame_ms:=float(Time.get_ticks_usec()-preceding)*.001
	var row: Dictionary=game.per_edit.back()
	row.next_render_ms=frame_ms
	row.fill=fill
	rows.append(row)
	await after_frames(7)
	return true

func stats(key: String) -> Dictionary:
	var nums: Array[float]=[]
	for r in rows:
		nums.append(float(r[key]))
	nums.sort()
	if nums.is_empty():
		return {}
	return {"n":nums.size(),"p50":nums[ceili(nums.size()*.5)-1],"p95":nums[ceili(nums.size()*.95)-1],"max":nums.back()}

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dig-tag="):
			tag=arg.trim_prefix("--dig-tag=")
	if not tag.is_valid_identifier() or DisplayServer.get_name()=="headless" or not "--qa-campaign" in OS.get_cmdline_user_args() or not "--qa-fresh" in OS.get_cmdline_user_args():
		quit(2)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	game.set_script(Probe)
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	game.lock_input=true
	pose(18,-14)
	await after_frames(145)
	condition(game.chunks.size()==25 and game.integrated,"initial chunks streamed and real campaign started")
	game.state.world().buildings.axe=true
	for z in [-15,-18,-20, -11]:
		for x in [13,16,19,22,25]:
			await apply(x,z)
	condition(rows.size()>=18,"real dry/seam digs accepted")
	pose(21,22)
	await after_frames(95)
	var coastal_begin:=rows.size()
	for z in [19,23,27,31]:
		for x in [13,16,19,22,25,28]:
			await apply(x,z)
	condition(rows.size()>=coastal_begin+12,"farther slope and coastal digs accepted")
	condition(rows.any(func(r: Dictionary): return int(r.chunks)>1),"mixed single and cross-chunk edits")
	var output: Dictionary={"tag":tag,"engine":Engine.get_version_info().string,"coast_start":coastal_begin,"summary":{},"operations":rows,"errors":failed}
	for f in ["total_ms","water_ms","chunks_ms","install_ms","misc_ms","next_render_ms"]:
		output.summary[f]=stats(f)
	var out:=FileAccess.open("res://build/"+tag+".json",FileAccess.WRITE)
	out.store_string(JSON.stringify(output))
	out.close()
	print("WILDHAVEN DIG STAGES "+JSON.stringify(output.summary)+" errors="+str(failed))
	quit(1 if failed else 0)
