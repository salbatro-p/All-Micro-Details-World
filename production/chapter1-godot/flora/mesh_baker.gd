extends RefCounted
const Wind=preload("res://presentation/foliage.gdshader")
static var cache: Dictionary={}
static var foliage_material: ShaderMaterial
static var solid_material: StandardMaterial3D
const MAX_CACHE:=96

static func materials_ready() -> void:
	if solid_material==null:
		solid_material=StandardMaterial3D.new()
		solid_material.vertex_color_use_as_albedo=true
		solid_material.roughness=.78
	if foliage_material==null:
		foliage_material=ShaderMaterial.new()
		foliage_material.shader=Wind
		foliage_material.set_shader_parameter("wind",.035)

static func bake(root: Node3D) -> ArrayMesh:
	materials_ready()
	var solid:=SurfaceTool.new()
	var leaves:=SurfaceTool.new()
	solid.begin(Mesh.PRIMITIVE_TRIANGLES)
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	var counts: Array[int]=[0,0]
	for node: Node in root.get_children():
		if not node is MeshInstance3D: continue
		var m: MeshInstance3D=node
		if m.mesh==null: continue
		var leafy: bool=m.material_override is ShaderMaterial and m.material_override.shader==Wind
		var target: SurfaceTool=leaves if leafy else solid
		var tint:=Color.WHITE
		if not leafy and m.material_override is ShaderMaterial:
			var v: Variant=m.material_override.get_shader_parameter("tint")
			if v is Color: tint=v
		for surf: int in range(m.mesh.get_surface_count()):
			var a: Array=m.mesh.surface_get_arrays(surf)
			var vertices: PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array=a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL]!=null else PackedVector3Array()
			var colors: PackedColorArray=a[Mesh.ARRAY_COLOR] if a[Mesh.ARRAY_COLOR]!=null else PackedColorArray()
			var uvs: PackedVector2Array=a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV]!=null else PackedVector2Array()
			var indices: PackedInt32Array=a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			var total: int=indices.size() if not indices.is_empty() else vertices.size()
			var normal_basis:=m.transform.basis.inverse().transposed()
			for i: int in range(0,total-2,3):
				var ia: int=indices[i] if not indices.is_empty() else i
				var ib: int=indices[i+1] if not indices.is_empty() else i+1
				var ic: int=indices[i+2] if not indices.is_empty() else i+2
				var x:=m.transform*vertices[ia]
				var y:=m.transform*vertices[ib]
				var z:=m.transform*vertices[ic]
				if (y-x).cross(z-x).length_squared()<.00000000001: continue
				for index: int in [ia,ib,ic]:
					target.set_color(colors[index]*tint if colors.size()==vertices.size() else tint)
					target.set_normal((normal_basis*normals[index]).normalized() if normals.size()==vertices.size() else Vector3.UP)
					target.set_uv(uvs[index] if uvs.size()==vertices.size() else Vector2.ZERO)
					target.add_vertex(m.transform*vertices[index])
				counts[1 if leafy else 0]+=3
	var mesh:=ArrayMesh.new()
	if counts[0]>0:
		solid.set_material(solid_material)
		solid.index()
		solid.commit(mesh)
	if counts[1]>0:
		leaves.set_material(foliage_material)
		leaves.index()
		leaves.commit(mesh)
	return mesh

static func remember(key: String, mesh: ArrayMesh) -> void:
	if cache.size()>=MAX_CACHE and not cache.has(key):
		cache.erase(cache.keys()[0])
	cache[key]=mesh

static func instance_batch(parent: Node3D, mesh: Mesh, transforms: Array[Transform3D]) -> MultiMeshInstance3D:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=transforms.size()
	for i: int in range(transforms.size()): mm.set_instance_transform(i,transforms[i])
	var node:=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.extra_cull_margin=.4
	parent.add_child(node)
	return node
