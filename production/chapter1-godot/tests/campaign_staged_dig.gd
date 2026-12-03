extends SceneTree
const Probe=preload("res://tests/dig_stage_probe.gd")
const Site=preload("res://tests/coast_site.gd")
var game: Node3D
var tag:="terrain_worker"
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
	var at:=Vector3i(x,y,z)
	var original_volume: Dictionary=game.state.world().volume.duplicate()
	var original_stone: int=game.state.count("stone")
	var snapshots: Dictionary=game.chunks.duplicate()
	preceding=Time.get_ticks_usec()
	if not game.request_terrain_edit(at,fill):
		return false
	var queued: bool=game.terrain_job!=null
	if queued:
		condition(original_volume==game.state.world().volume and original_stone==game.state.count("stone"),"no live terrain or inventory mutation while pending")
		condition(snapshots==game.chunks and not game.request_save(),"old chunks remain live during preparation; pending checkpoint rejected")
	var wait_ms:=0.0
	var max_interval:=0.0
	var last:=preceding
	var staged_peak:=0
	var kept_old:=true
	for i in range(600):
		await process_frame
		var now:=Time.get_ticks_usec()
		var interval:=float(now-last)*.001
		last=now
		max_interval=maxf(max_interval,interval)
		if not game.staged_chunks.is_empty():
			staged_peak=maxi(staged_peak,game.staged_chunks.size())
			kept_old=kept_old and snapshots==game.chunks and original_stone==game.state.count("stone")
			for node: MeshInstance3D in game.staged_chunks.values():
				kept_old=kept_old and not node.is_inside_tree()
		if game.terrain_job==null:
			wait_ms=float(now-preceding)*.001
			break
	condition(wait_ms>0.0,"edit completed within bounded wait")
	if wait_ms<=0.0 or original_volume==game.state.world().volume:
		return false
	var changed:=0
	var geometry: Dictionary={}
	var solid_foliage: Dictionary={}
	for id in snapshots:
		if snapshots[id]!=game.chunks[id]:
			changed+=1
			var node: MeshInstance3D=game.chunks[id]
			var key:="%d,%d" % [id.x,id.y]
			geometry[key]=hash(node.mesh.surface_get_arrays(0))
			solid_foliage[key]=decoration_signatures(node)
			condition(node.mesh.get_surface_count()==1 and node.get_children().any(func(n: Node): return n is StaticBody3D and (n.collision_layer&32)!=0),"changed chunk has mesh and terrain collider")
	var row: Dictionary=game.per_edit.back()
	row.chunks=changed
	row.geometry=geometry
	row.solid_foliage=solid_foliage
	row.staged_peak=staged_peak
	condition(kept_old,"active collider and inventory stay old while replacement chunks are off-tree")
	row.queued=queued
	row.next_render_ms=max_interval
	row.edit_response_ms=wait_ms
	row.fill=fill
	row.site_wet=game.water_at(Site.WET_POINT)
	row.site_surging=game.coastal.current(Site.WET_POINT).length()>0.1
	rows.append(row)
	await after_frames(7)
	return true

func decoration_signatures(node: MeshInstance3D) -> int:
	var values: Array=[]
	for child in node.get_children():
		if child is MultiMeshInstance3D:
			for i in range(child.multimesh.instance_count):
				values.append(child.multimesh.get_instance_transform(i))
				if child.multimesh.use_colors:
					values.append(child.multimesh.get_instance_color(i))
		elif child is StaticBody3D:
			for shape in child.get_children():
				if shape is CollisionShape3D:
					values.append(shape.transform)
					if shape.shape is ConcavePolygonShape3D:
						values.append(hash(shape.shape.get_faces()))
	return hash(values)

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
	if not tag.is_valid_identifier() or not "--qa-campaign" in OS.get_cmdline_user_args() or not "--qa-fresh" in OS.get_cmdline_user_args():
		quit(2)
		return
	if DisplayServer.get_name()!="headless":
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
	for f in ["total_ms","water_ms","chunks_ms","install_ms","misc_ms","next_render_ms","edit_response_ms"]:
		output.summary[f]=stats(f)
	var out:=FileAccess.open("res://build/"+tag+".json",FileAccess.WRITE)
	out.store_string(JSON.stringify(output))
	out.close()
	print("WILDHAVEN DIG STAGES "+JSON.stringify(output.summary)+" errors="+str(failed))
	quit(1 if failed else 0)
