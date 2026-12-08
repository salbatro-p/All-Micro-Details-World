extends RefCounted
## Curved, serrated, vertex-painted leaves; one batched mesh per specimen.
const Wind=preload("res://presentation/foliage.gdshader")
static var material: ShaderMaterial

static func emit(st: SurfaceTool, p: Vector3, tint: Color, uv: Vector2) -> void:
	st.set_color(tint)
	st.set_uv(uv)
	st.add_vertex(p)

static func blade(st: SurfaceTool, base: Vector3, tip: Vector3, width: float, color: Color, serration: float) -> void:
	var axis := tip-base
	if axis.length_squared()<0.0001: return
	var side := axis.cross(Vector3.UP).normalized()
	if side.length_squared()<0.001: side=Vector3.RIGHT
	var left: Array[Vector3]=[]
	var right: Array[Vector3]=[]
	var middle: Array[Vector3]=[]
	for i: int in range(9):
		var t:=float(i)/8.0
		var w:=pow(sin(t*PI),0.82)*width*(1.0-serration*float(i%2))
		var center:=base+axis*t+Vector3.UP*sin(t*PI)*width*.30
		middle.append(center)
		left.append(center-side*w-Vector3.UP*w*.24)
		right.append(center+side*w-Vector3.UP*w*.24)
	for i: int in range(8):
		var shade:=color.darkened(.12*(1.0-float(i)/8.0))
		var vein:=shade.lightened(.10)
		emit(st,middle[i],vein,Vector2(.5,float(i)/8.0))
		emit(st,left[i],shade,Vector2(0,float(i)/8.0))
		emit(st,left[i+1],shade,Vector2(0,float(i+1)/8.0))
		emit(st,middle[i],vein,Vector2(.5,float(i)/8.0))
		emit(st,left[i+1],shade,Vector2(0,float(i+1)/8.0))
		emit(st,middle[i+1],vein,Vector2(.5,float(i+1)/8.0))
		emit(st,middle[i],vein,Vector2(.5,float(i)/8.0))
		emit(st,middle[i+1],vein,Vector2(.5,float(i+1)/8.0))
		emit(st,right[i+1],shade,Vector2(1,float(i+1)/8.0))
		emit(st,middle[i],vein,Vector2(.5,float(i)/8.0))
		emit(st,right[i+1],shade,Vector2(1,float(i+1)/8.0))
		emit(st,right[i],shade,Vector2(1,float(i)/8.0))

static func finish(st: SurfaceTool, parent: Node3D) -> void:
	st.generate_normals()
	var mesh:=st.commit()
	if mesh==null:return
	if material==null:
		material=ShaderMaterial.new()
		material.shader=Wind
		material.set_shader_parameter("wind",.035)
	var m:=MeshInstance3D.new()
	m.mesh=mesh
	m.material_override=material
	m.extra_cull_margin=.3
	parent.add_child(m)
