extends SceneTree
const Botanical=preload("res://presentation/botanical_canopy.gd")
const Weather=preload("res://presentation/coastal_weather.gd")
const Grove=preload("res://presentation/grove.gd")
var checks:=0
var failures:=0
func _initialize() -> void:
	call_deferred("run")
func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func run() -> void:
	var Boundary=preload("res://tests/frame_boundary_probe.gd")
	var boundary=Boundary.new()
	boundary.on_process(100000)
	boundary.on_process(116667)
	boundary.on_process(166667)
	check(boundary.events.size()==1 and boundary.events[0].kind=="process_to_process" and boundary.events[0].elapsed_us==50000,"QA boundary probe retains only slow intervals")
	for i in range(300):
		boundary.record("fixture",200000+i*40000,40000)
	check(boundary.events.size()==Boundary.LIMIT and boundary.overflow>0,"QA boundary trace has bounded memory")
	boundary.reset()
	check(boundary.events.is_empty() and boundary.overflow==0,"QA boundaries reset between slices")
	var Distance=preload("res://presentation/distant_coast.gd")
	var State=preload("res://state.gd")
	var source:=State.new()
	source.start(54321)
	var saved:=JSON.stringify(source.snapshot())
	var left_mesh:ArrayMesh=Distance.build(source,Vector2i(3,-1))
	var right_mesh:ArrayMesh=Distance.build(source,Vector2i(4,-1))
	var left_arrays:Array=left_mesh.surface_get_arrays(0)
	var right_arrays:Array=right_mesh.surface_get_arrays(0)
	var exact_edge:=true
	var count_edge:=0
	for p:Vector3 in left_arrays[Mesh.ARRAY_VERTEX]:
		if is_equal_approx(p.x,64.0):
			count_edge+=1
			exact_edge=exact_edge and right_arrays[Mesh.ARRAY_VERTEX].has(p)
			exact_edge=exact_edge and is_equal_approx(p.y,source.height(p.x,p.z,source.occupied))
	check(exact_edge and count_edge==17,"distant tiles share exact detailed unit-sampled boundaries")
	check(left_arrays[Mesh.ARRAY_INDEX].size()==192,"bounded 64-triangle distant tile")
	check(Distance.DETAIL_RADIUS==preload("res://chapter.gd").RADIUS,"distant tiles exclude precisely the detailed collision window")
	check(JSON.stringify(source.snapshot())==saved,"distant presentation never changes persisted terrain")

	for evergreen in [false,true]:
		var near_mesh:=Botanical.mesh(evergreen)
		var far_mesh:=Botanical.mesh(evergreen,false)
		var near_arrays:=near_mesh.surface_get_arrays(0)
		var far_arrays:=far_mesh.surface_get_arrays(0)
		check(near_arrays[Mesh.ARRAY_INDEX].size()>far_arrays[Mesh.ARRAY_INDEX].size()*2,"far canopy has substantially fewer triangles")
		var valid:=true
		for v:Vector3 in near_arrays[Mesh.ARRAY_VERTEX]: valid=valid and v.is_finite()
		for normal:Vector3 in near_arrays[Mesh.ARRAY_NORMAL]: valid=valid and normal.is_finite() and absf(normal.length()-1.0)<.01
		check(valid,"finite botanical geometry and unit leaf normals")
		check(near_mesh==Botanical.mesh(evergreen),"mesh generation cached")
		check(near_arrays[Mesh.ARRAY_COLOR].size()==near_arrays[Mesh.ARRAY_VERTEX].size(),"every leaf has a material palette")
	check(Weather.climate(54321,0)==Vector3(0,0,1),"clear first handoff")
	check(Weather.climate(54321,330).y>.8,"earned gameplay time creates squall")
	check(Weather.climate(54321,720)==Weather.climate(54321,0),"climate deterministic period")
	var game:Node3D=load("res://main.tscn").instantiate()
	root.add_child(game)
	for i in range(8): await process_frame
	var grouped:=Distance.new()
	grouped.game=game
	grouped.install(Vector2i(4,4))
	grouped.install(Vector2i(5,4))
	grouped.rebuild_sector(Vector2i(1,1))
	check(grouped.tiles.size()==2 and grouped.sectors.size()==1,"adjacent distant tiles share one draw submission")
	var grouped_mesh:ArrayMesh=grouped.sectors[Vector2i(1,1)].mesh
	check(grouped_mesh.get_faces().size()==384,"batching preserves every distant triangle")
	check(is_equal_approx(grouped_mesh.get_aabb().size.x,32.0) and is_equal_approx(grouped_mesh.get_aabb().size.z,16.0),"batching preserves global terrain coordinates")
	check(grouped.find_children("*","CollisionObject3D",true,false).is_empty(),"distant batches remain visual only")
	grouped.free()
	game.set_process(false)
	game.set_physics_process(false)
	game.shell.hide()
	game.asag.hide()
	game.lock_input=false
	game.state.tick=330
	var before:=JSON.stringify(game.state.snapshot())
	game.coastal_weather.tick(.21)
	check(game.coastal_weather.wetness>.8,"outdoor wetness applied")
	check(float(game.terrain_material.get_shader_parameter("environment_wetness"))>.8,"terrain receives rain presentation")
	check(game.review_sun.light_energy<1.0,"overcast softens sun")
	check(JSON.stringify(game.state.snapshot())==before,"weather never mutates persisted gameplay state")
	game.shell.show()
	var sky:ShaderMaterial=game.world_environment.sky.sky_material
	var cloud:Vector2=sky.get_shader_parameter("cloud_offset")
	game.state.tick=550
	game.coastal_weather.tick(.21)
	check(sky.get_shader_parameter("cloud_offset")==cloud,"menu pauses atmospheric progression")
	game.shell.hide()
	game.under_camera=true
	game.coast_atmosphere(false,true)
	game.coastal_weather.tick(.21)
	check(game.coastal_weather.wetness==0.0 and is_equal_approx(game.world_environment.fog_density,.15),"underwater profile protected from weather")
	if game.coastal_weather.rain!=null: check(not game.coastal_weather.rain.visible,"no underwater rain")
	game.under_camera=false
	game.inside_shelter=true
	game.coast_atmosphere(true)
	game.coastal_weather.tick(.21)
	check(is_equal_approx(game.world_environment.ambient_light_energy,.13),"shelter lighting remains intact")
	game.inside_shelter=false
	game.coast_atmosphere(false)
	game.state.tick=330
	game.prefs.values.reduced_motion=true
	game.coastal_weather.tick(.21)
	if game.coastal_weather.rain!=null: check(not game.coastal_weather.rain.visible,"reduced motion hides precipitation")
	var aligned:=true
	var pairs:=0
	for chunk in game.chunks.values():
		for item in chunk.find_children("*_Detail","MultiMeshInstance3D",false,false):
			var original:MultiMeshInstance3D=chunk.get_node(String(item.name).trim_suffix("_Detail"))
			pairs+=1
			aligned=aligned and original.multimesh.custom_aabb==item.multimesh.custom_aabb
			aligned=aligned and original.multimesh.instance_count==item.multimesh.instance_count
			for i in range(original.multimesh.instance_count): aligned=aligned and original.multimesh.get_instance_transform(i)==item.multimesh.get_instance_transform(i)
	check(pairs>0 and aligned,"near/far foliage shares all transforms and culling bounds")
	print("WILDHAVEN ENVIRONMENT: ",checks," checks, ",failures," failures")
	if DisplayServer.get_name()!="headless": await RenderingServer.frame_post_draw
	game.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
