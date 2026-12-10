extends SceneTree
const Kit=preload("res://art/p01/reference_kit.gd")
const P02=preload("res://art/p02/kit.gd")
var checks:=0
var failures:=0
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func triangles(mesh:Mesh)->int:
	var n:=0
	for surface in range(mesh.get_surface_count()):
		var a:=mesh.surface_get_arrays(surface)
		var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		n+=int(float(indices.size() if not indices.is_empty() else vertices.size())/3.)
		check(not a[Mesh.ARRAY_NORMAL].is_empty() and not a[Mesh.ARRAY_TEX_UV].is_empty(),"import retains UV and normal")
	return n
func run()->void:
	var rules:=Kit.standard()
	check(rules.references.size()==6 and rules.units=="metres","six source-traceable references")
	for row:Dictionary in rules.references:
		var previous:=2147483647
		for level in range(3):
			var n:=0
			if row.provider=="p02":
				var model:=P02.combined(row.id,level)
				check(model!=null,row.id+" imported")
				if model==null:continue
				n=triangles(model)
				check(n==int(row.lods[level].triangles),row.id+" declared triangles")
			else:
				var holder:=Kit.source_mesh(row.id,level)
				check(holder!=null,row.id+" imported")
				if holder==null:continue
				for visual:MeshInstance3D in holder.get_children():
					var expected:Array=Kit.parts(row.id,level).filter(func(p:Dictionary)->bool:return p.part==visual.name)
					check(expected.size()==1 and triangles(visual.mesh)==int(expected[0].triangles),row.id+" part geometry")
					var mat:=visual.material_override as StandardMaterial3D
					check(mat!=null and mat.albedo_texture!=null and mat.normal_texture!=null and mat.roughness_texture!=null and mat.ao_texture!=null,row.id+" shared PBR channels")
					n+=triangles(visual.mesh)
				holder.free()
			check(n>0 and n<previous,row.id+" descending LOD complexity")
			previous=n
	var gallery:=load("res://art/p01/reference_gallery.tscn") as PackedScene
	var review:=gallery.instantiate()
	root.add_child(review)
	await process_frame
	check(review.get_node_or_null("P01_field_axe/LOD0")!=null and review.get_node_or_null("P01_folded_canvas/LOD0")!=null,"actual 3D reference gallery")
	if "--p01-capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("res://build/p01-studio.png")==OK,"real studio capture")
	review.free()
	var game:Node3D=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	for i in range(30):await physics_frame
	var snap:Dictionary=game.state.snapshot()
	var stage:=Node3D.new()
	stage.name="P01_QA_Only"
	game.scene_world.add_child(stage)
	stage.position=Vector3(-5,game.ground(-5,-4)+.05,-4)
	check(Kit.lineup(stage)==6,"six assets attached to canonical game's world scene")
	check(game.state.snapshot()==snap,"review does not mutate persistence")
	if "--p01-capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		game.shell.hide()
		game.hud.hide()
		var cam:=Camera3D.new()
		stage.add_child(cam)
		cam.position=Vector3(0,7.5,11)
		cam.look_at(stage.global_position+Vector3(0,1.,2))
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.size=12
		cam.current=true
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
		check(root.get_texture().get_image().save_png("res://build/p01-world.png")==OK,"real world capture")
	stage.free()
	print("WILDHAVEN P01 ASSETS: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
