extends SceneTree
const Probe=preload("res://tests/dig_stage_probe.gd")
const Site=preload("res://tests/coast_site.gd")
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

func apply(x: int,z: int,fill: bool=false, elevation: int=999) -> bool:
	var y:=roundi(game.ground(x,z)) if elevation==999 else elevation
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
	row.site_wet=game.water_at(Site.WET_POINT)
	row.site_surging=game.coastal.current(Site.WET_POINT).length()>0.1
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
	pose(-60,-5)
	await after_frames(145)
	condition(game.chunks.size()==25 and game.integrated,"initial chunks streamed and real campaign started")
	game.state.world().buildings.axe=true
	condition(await apply(Site.BASIN.x,Site.BASIN.z,false,Site.BASIN.y),"basin dig accepted")
	condition(not game.water_at(Site.WET_POINT) and game.coastal.density(Site.WET_POINT)<0,"dug basin starts dry")
	var coastal_begin:=rows.size()
	for i in range(12):
		condition(await apply(Site.CUT.x,Site.CUT.z,false,Site.CUT.y),"inlet cut accepted")
		condition(rows.back().site_wet and rows.back().site_surging and int(rows.back().water_cells)>0,"water and inlet current reach basin")
		condition(await apply(Site.CUT.x,Site.CUT.z,true,Site.CUT.y),"inlet refill accepted")
		condition(not rows.back().site_wet and not rows.back().site_surging,"sealed inlet drains basin")
	var corner_start:=rows.size()
	pose(21,22)
	await after_frames(95)
	for i in range(12):
		condition(await apply(16,31,false),"four-chunk dig accepted")
		condition(int(rows.back().chunks)==4,"dig rebuilds four chunks")
		condition(await apply(16,31,true),"four-chunk fill accepted")
		condition(int(rows.back().chunks)==4,"fill rebuilds four chunks")
	var output: Dictionary={"tag":tag,"engine":Engine.get_version_info().string,"coast_start":coastal_begin,"corner_start":corner_start,"summary":{},"operations":rows,"errors":failed}
	for f in ["total_ms","water_ms","chunks_ms","install_ms","misc_ms","next_render_ms"]:
		output.summary[f]=stats(f)
	var out:=FileAccess.open("res://build/"+tag+".json",FileAccess.WRITE)
	out.store_string(JSON.stringify(output))
	out.close()
	print("WILDHAVEN DIG STAGES "+JSON.stringify(output.summary)+" errors="+str(failed))
	quit(1 if failed else 0)


