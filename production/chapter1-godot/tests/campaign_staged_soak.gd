extends "res://tests/campaign_staged_dig.gd"
const RUN_SECONDS:=65

func settle(x: float,z: float) -> void:
	pose(x,z)
	for i in range(5000):
		if game.wanted.is_empty():
			break
		await process_frame
	condition(game.chunks.size()==25 and game.wanted.is_empty(),"all terrain at the destination streams in")

func run() -> void:
	if DisplayServer.get_name()=="headless" or not "--qa-campaign" in OS.get_cmdline_user_args() or not "--qa-fresh" in OS.get_cmdline_user_args():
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
	game.state.world().buildings.axe=true
	await settle(-60,-5)
	condition(await apply(Site.BASIN.x,Site.BASIN.z,false,Site.BASIN.y),"basin prepared")
	var began:=Time.get_ticks_msec()
	var cycles:=0
	var max_staged:=0
	var min_nodes:=9223372036854775807
	var max_nodes:=0
	while failed==0 and Time.get_ticks_msec()-began<RUN_SECONDS*1000 and cycles<100:
		await settle(21,22)
		for i in range(4):
			condition(await apply(16,31,false),"four-chunk dig")
			condition(await apply(16,31,true),"four-chunk refill")
			condition(game.staged_chunks.is_empty() and game.terrain_job==null,"no pending nodes or jobs after each swap")
		await settle(-60,-5)
		for i in range(4):
			condition(await apply(Site.CUT.x,Site.CUT.z,false,Site.CUT.y),"ocean ingress")
			condition(game.water_at(Site.WET_POINT),"sea and basin reconnect")
			condition(await apply(Site.CUT.x,Site.CUT.z,true,Site.CUT.y),"ocean reseal")
			condition(not game.water_at(Site.WET_POINT),"isolated basin drains")
		await after_frames(12)
		var nodes:=get_node_count()
		min_nodes=mini(min_nodes,nodes)
		max_nodes=maxi(max_nodes,nodes)
		cycles+=1
	for row in rows:
		max_staged=maxi(max_staged,row.staged_peak)
	var elapsed:=float(Time.get_ticks_msec()-began)*0.001
	condition(elapsed>=RUN_SECONDS and cycles>=4 and rows.size()>=65 and max_staged==4,"full timed soak workload")
	var data={"seconds":elapsed,"cycles":cycles,"operations":rows.size(),"peak_staged":max_staged,"resident_chunks":game.chunks.size(),"node_count_same_coast_position_min":min_nodes,"node_count_same_coast_position_max":max_nodes,"worst_frame_summary":stats("next_render_ms"),"errors":failed}
	var output:=FileAccess.open("res://build/staged_soak.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(data))
	output.close()
	print("WILDHAVEN STAGED SOAK "+JSON.stringify(data))
	quit(1 if failed else 0)
