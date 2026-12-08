extends RefCounted
## Continuous variable-radius cross sections, painterly vertex colors. All dimensions in local metres.
static var mat: StandardMaterial3D
static var cache: Dictionary={}
static func material() -> StandardMaterial3D:
	if mat==null:
		mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.88
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	return mat

static func tint_at(base: Color, dark: Color, mark: String, u: float, v: float, pos: Vector3) -> Color:
	var c:=base.lerp(dark,.22*maxf(0.0,-sin(u*TAU)))
	var noise:=sin(v*37.1+sin(u*19.0)*2.2)*cos(u*TAU*7.0)
	c=c.lightened(.035*noise) if noise>0 else c.darkened(-.035*noise)
	match mark:
		"stripes":
			if sin(v*TAU*7.0+sin(u*TAU*3.0)*1.3)>.55: c=dark
		"spots","rosettes","patches":
			var a:=sin(u*TAU*8.0+sin(v*18.0))*sin(v*TAU*7.0)
			if a>.58: c=dark
			if mark=="rosettes" and a>.86: c=base.darkened(.12)
		"orca":
			c=dark if sin(u*TAU)<-.42 else base
		"countershade":
			c=c.lerp(dark,smoothstep(.1,.9,-sin(u*TAU))*.6)
		"scales","feathered":
			if sin(v*TAU*18.0+sin(u*TAU*11.0)*1.3)>.65: c=c.darkened(.12)
	return c

static func emit(st: SurfaceTool, pos: Vector3, color: Color, uv: Vector2) -> void:
	st.set_color(color)
	st.set_uv(uv)
	st.add_vertex(pos)

static func ring_mesh(sections: Array, base: Color, dark: Color, mark: String, sides: int=24) -> ArrayMesh:
	var key:=str([sections,base,dark,mark,sides])
	if cache.has(key): return cache[key]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array=[]
	for section: Array in sections:
		var center: Vector3=section[0]
		var rx: float=section[1]
		var ry: float=section[2]
		var row: Array[Vector3]=[]
		for i: int in range(sides):
			var a:=float(i)*TAU/float(sides)
			row.append(center+Vector3(cos(a)*rx,sin(a)*ry,0))
		rows.append(row)
	for j: int in range(rows.size()-1):
		for i: int in range(sides):
			var k: int=(i+1)%sides
			for vertex: Vector2i in [Vector2i(i,j),Vector2i(k,j),Vector2i(k,j+1),Vector2i(i,j),Vector2i(k,j+1),Vector2i(i,j+1)]:
				var point: Vector3=rows[vertex.y][vertex.x]
				var u:=float(vertex.x)/float(sides)
				var v:=float(vertex.y)/float(rows.size()-1)
				emit(st,point,tint_at(base,dark,mark,u,v,point),Vector2(u,v))
	# Tiny nonzero end rings; cap both ends.
	for j: int in [0,rows.size()-1]:
		for i: int in range(sides):
			var k: int=(i+1)%sides
			var order: Array=[rows[j][k],rows[j][i],sections[j][0]] if j==0 else [rows[j][i],rows[j][k],sections[j][0]]
			for point: Vector3 in order: emit(st,point,base,Vector2.ZERO)
	st.index()
	st.generate_normals()
	var mesh:=st.commit()
	mesh.surface_set_material(0,material())
	if cache.size()>256: cache.clear()
	cache[key]=mesh
	return mesh

static func attach(parent: Node3D, sections: Array, coat: Color, detail: Color, mark: String="plain", sides: int=24) -> MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=ring_mesh(sections,coat,detail,mark,sides)
	parent.add_child(n)
	return n

static func segment(parent: Node3D, a: Vector3, b: Vector3, radius: float, end_radius: float, c: Color, dark: Color, sides: int=16) -> MeshInstance3D:
	var delta:=b-a
	var length:=delta.length()
	var sections: Array=[[Vector3(0,0,0),radius,radius],[Vector3(0,0,length*.45),lerpf(radius,end_radius,.4),lerpf(radius,end_radius,.4)],[Vector3(0,0,length),end_radius,end_radius]]
	var n:=attach(parent,sections,c,dark,"plain",sides)
	n.position=a
	if length>.0001: n.quaternion=Quaternion(Vector3.FORWARD,-delta.normalized())
	return n

static func blade(parent: Node3D, a: Vector3, b: Vector3, width: float, c: Color, dark: Color) -> void:
	var delta:=b-a
	var len:=delta.length()
	if len<.001: return
	var n:=attach(parent,[[Vector3.ZERO,.006,.006],[Vector3(0,0,len*.35),width,.035*width+.006],[Vector3(0,0,len*.75),width*.45,.02*width+.004],[Vector3(0,0,len),.002,.002]],c,dark,"feathered",12)
	n.position=a
	n.quaternion=Quaternion(Vector3.FORWARD,-delta.normalized())
