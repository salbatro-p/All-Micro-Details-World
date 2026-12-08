extends SceneTree
const Kit=preload("res://art/p02/kit.gd")
var failures:=0
func check(ok:bool,label:String)->void:
	print("P02_CHECK ",label," ","PASS" if ok else "FAIL")
	if not ok:failures+=1
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var manifest:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/p02/manifest.json"))
	var seen:Dictionary={}
	for asset:Dictionary in manifest.assets:
		var id:String=asset.id
		var bounds:AABB
		for level in range(3):
			var mesh:=Kit.combined(id,level)
			check(mesh!=null,id+" level "+str(level)+" import")
			if mesh==null:continue
			if level==0:bounds=mesh.get_aabb()
			else:check(mesh.get_aabb().position.distance_to(bounds.position)<.005 and mesh.get_aabb().size.distance_to(bounds.size)<.005,id+" matched LOD bounds")
			for surface in range(mesh.get_surface_count()):
				var material:=mesh.surface_get_material(surface)
				check(material is StandardMaterial3D,id+" shared material type")
				if material==null:continue
				var key:String=material.resource_path
				check(key.begins_with("res://art/p02/materials/"),id+" external shared material")
				if seen.has(key):check(seen[key]==material,id+" shared material identity")
				seen[key]=material
				var arrays:=mesh.surface_get_arrays(surface)
				check(not arrays[Mesh.ARRAY_NORMAL].is_empty() and not arrays[Mesh.ARRAY_TEX_UV].is_empty(),id+" normal and UV")
		var packed:=load("res://art/p02/scenes/"+id+".tscn") as PackedScene
		check(packed!=null,id+" scene wrapper")
		if packed!=null:
			var node:=packed.instantiate()
			root.add_child(node)
			await process_frame
			check(node.get_node_or_null("P02_"+id)!=null,id+" rendered hierarchy")
			node.queue_free()
			await process_frame
	# Candidate world material must preserve PBR textures, but use the clearance shader on leaf sections.
	for id in ["oak_crown","pine_crown"]:
		for level in range(3):
			var mesh:=Kit.runtime_mesh(id,level)
			check(mesh!=null,id+" runtime mesh")
			if mesh==null:continue
			var found_leaf:=false
			for i in range(mesh.get_surface_count()):
				var mat:=mesh.surface_get_material(i)
				if mat is ShaderMaterial:
					found_leaf=true
					check(mat.shader==Kit.Clearance and mat.get_shader_parameter("base_map")!=null and mat.get_shader_parameter("normal_map")!=null,id+" textured clearance material")
			check(found_leaf,id+" has clearance-enabled foliage")
	print("P02_NATIVE_IMPORT failures=",failures," shared materials=",seen.size())
	quit(1 if failures else 0)
