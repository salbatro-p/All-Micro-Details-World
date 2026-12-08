extends RefCounted
## Native meshoptimizer LOD helper, preserving skin arrays and source mesh.
static func build(mesh: ArrayMesh) -> Dictionary:
	if mesh==null or mesh.get_blend_shape_count()!=0: return {"error":"unsupported mesh or blend shapes"}
	var importer:=ImporterMesh.new()
	for surface: int in range(mesh.get_surface_count()):
		var arrays:=mesh.surface_get_arrays(surface)
		if arrays[Mesh.ARRAY_VERTEX]==null or mesh.surface_get_primitive_type(surface)!=Mesh.PRIMITIVE_TRIANGLES: return {"error":"non-triangle mesh"}
		if arrays[Mesh.ARRAY_INDEX]==null: return {"error":"non-indexed mesh"}
		var format:=mesh.surface_get_format(surface)
		var flags:=format & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		importer.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},mesh.surface_get_material(surface),mesh.surface_get_name(surface),flags)
	importer.generate_lods(25.0,60.0,[])
	var stats: Array[Dictionary]=[]
	for surface: int in range(importer.get_surface_count()):
		var levels: Array[int]=[]
		var arrays:=importer.get_surface_arrays(surface)
		var full: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		for level: int in range(importer.get_surface_lod_count(surface)):
			var indices:=importer.get_surface_lod_indices(surface,level)
			if indices.size()%3!=0 or indices.size()>=full.size() or indices.is_empty(): return {"error":"invalid LOD indices"}
			for index: int in indices:
				if index<0 or index>=vertices.size(): return {"error":"invalid LOD vertex"}
			levels.append(int(indices.size()/3.0))
		if levels.is_empty(): return {"error":"no generated simplification"}
		stats.append({"full_triangles":int(full.size()/3.0),"lod_triangles":levels})
	var baked:=importer.get_mesh()
	if baked==null: return {"error":"no baked mesh"}
	# Compare skin data before replacing the instance's mesh.
	for surface: int in range(mesh.get_surface_count()):
		var original:=mesh.surface_get_arrays(surface)
		var after:=baked.surface_get_arrays(surface)
		if original[Mesh.ARRAY_BONES]!=after[Mesh.ARRAY_BONES] or original[Mesh.ARRAY_WEIGHTS]!=after[Mesh.ARRAY_WEIGHTS]:
			return {"error":"skin arrays changed"}
	return {"mesh":baked,"surfaces":stats}
static func apply_preview(actor: Node) -> Dictionary:
	var stack: Array[Node]=[actor]
	var report: Array[Dictionary]=[]
	var pending: Array[Dictionary]=[]
	while not stack.is_empty():
		var n: Node=stack.pop_back()
		if n is MeshInstance3D:
			var instance:=n as MeshInstance3D
			if instance.mesh is ArrayMesh:
				var result:=build(instance.mesh as ArrayMesh)
				if result.has("error"): return {"error":result.error,"node":str(instance.name)}
				pending.append({"instance":instance,"mesh":result.mesh})
				report.append({"node":str(instance.name),"surfaces":result.surfaces})
		for child: Node in n.get_children(): stack.append(child)
	if pending.is_empty(): return {"error":"no mesh"}
	for row: Dictionary in pending:
		var instance: MeshInstance3D=row.instance
		instance.mesh=row.mesh
	return {"meshes":report,"visual_status":"NOT VERIFIED"}
