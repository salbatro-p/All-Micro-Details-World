extends RefCounted
## Continuous variable-radius cross sections, painterly vertex colors. All dimensions in local metres.
const SkinShader=preload("res://fauna_atlas/creature_skin.gdshader")
static var materials: Dictionary={}
static var surface_kind:=0
static var quality:=1
static var cache: Dictionary={}
static func material(mark: String, dark: Color) -> ShaderMaterial:
	var patterns: Dictionary={"stripes":1,"spots":2,"rosettes":3,"patches":4}
	var pattern: int=int(patterns.get(mark,0))
	var skin: int=surface_kind
	if mark=="feathered": skin=2
	elif mark=="scales": skin=3
	var key:=str([skin,pattern,dark])
	if not materials.has(key):
		var m:=ShaderMaterial.new()
		m.shader=SkinShader
		m.set_shader_parameter("surface_kind",skin)
		m.set_shader_parameter("pattern_kind",pattern)
		m.set_shader_parameter("pigment_dark",dark)
		materials[key]=m
	return materials[key]

static func skin_for(kind: String) -> int:
	if kind in ["bird","dodo","ratite","penguin"]: return 2
	if kind in ["croc","snake","lizard","theropod","ceratopsian","stego","sauropod","hadrosaur","ankylosaur","prehistoric_quadruped","marine_reptile","fish","seahorse"]: return 3
	if kind in ["cetacean","shark","ray","eel","sirenian","frog","salamander","cephalopod","jelly"]: return 4
	if kind in ["arthropod","insect","arachnid","crustacean","myriapod","turtle","shell","armadillo"]: return 5
	if kind in ["butterfly","bat","pterosaur"]: return 6
	return 1

static func smooth_sections(sections: Array, steps: int) -> Array:
	if steps<=1 or sections.size()<3: return sections
	var result: Array=[]
	for i: int in range(sections.size()-1):
		var a: Array=sections[maxi(0,i-1)]
		var b: Array=sections[i]
		var c: Array=sections[i+1]
		var d: Array=sections[mini(sections.size()-1,i+2)]
		for j: int in range(steps):
			var t:=float(j)/float(steps)
			var pos: Vector3=b[0].cubic_interpolate(c[0],a[0],d[0],t)
			var rx: float=maxf(.000001,cubic_interpolate(float(b[1]),float(c[1]),float(a[1]),float(d[1]),t))
			var ry: float=maxf(.000001,cubic_interpolate(float(b[2]),float(c[2]),float(a[2]),float(d[2]),t))
			result.append([pos,rx,ry])
	result.append(sections[-1])
	return result

static func tint_at(base: Color, dark: Color, mark: String, u: float, v: float, pos: Vector3) -> Color:
	var c:=base.lerp(dark,.22*maxf(0.0,-sin(u*TAU)))
	var noise:=sin(v*37.1+sin(u*19.0)*2.2)*cos(u*TAU*7.0)
	c=c.lightened(.035*noise) if noise>0 else c.darkened(-.035*noise)
	match mark:
		"orca":
			c=dark if sin(u*TAU)<-.42 else base
		"countershade":
			c=c.lerp(dark,smoothstep(.1,.9,-sin(u*TAU))*.6)
		"scales","feathered":
			if sin(v*TAU*18.0+sin(u*TAU*11.0)*1.3)>.65: c=c.darkened(.12)
	return c

static func emit(st: SurfaceTool, pos: Vector3, color: Color, uv: Vector2, normal: Vector3) -> void:
	st.set_color(color)
	st.set_uv(uv)
	st.set_normal(normal)
	st.add_vertex(pos)

static func ring_mesh(sections: Array, base: Color, dark: Color, mark: String, sides: int=24) -> ArrayMesh:
	var key:=str([sections,base,dark,mark,sides,surface_kind,quality])
	if cache.has(key): return cache[key]
	var n: int=clampi(sides*(2 if quality==2 else 1),8,64) if quality>0 else maxi(8,sides/2)
	var rings: Array=smooth_sections(sections,3 if quality==2 else (2 if quality==1 else 1))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array=[]
	var normals: Array=[]
	for j: int in range(rings.size()):
		var s: Array=rings[j]
		var c: Vector3=s[0]
		var rx: float=s[1]
		var ry: float=s[2]
		var prev: Array=rings[maxi(0,j-1)]
		var next: Array=rings[mini(rings.size()-1,j+1)]
		var row: Array[Vector3]=[]
		var norm: Array[Vector3]=[]
		for i: int in range(n+1):
			var a:=float(i%n)*TAU/float(n)
			var cs:=cos(a)
			var sn:=sin(a)
			var p:=c+Vector3(cs*rx,sn*ry,0)
			row.append(p)
			var du:=Vector3(-sn*rx,cs*ry,0)
			var dv: Vector3=next[0]-prev[0]+Vector3(cs*(float(next[1])-float(prev[1])),sn*(float(next[2])-float(prev[2])),0)
			var normal:=du.cross(dv).normalized()
			norm.append(normal if normal.length_squared()>.1 else Vector3(cs,sn,0))
		rows.append(row)
		normals.append(norm)
	for j: int in range(rows.size()-1):
		for i: int in range(n):
			var k:=i+1
			# Godot uses clockwise front-face winding.
			for v: Vector2i in [Vector2i(i,j),Vector2i(k,j+1),Vector2i(k,j),Vector2i(i,j),Vector2i(i,j+1),Vector2i(k,j+1)]:
				var point: Vector3=rows[v.y][v.x]
				var u:=float(v.x)/float(n)
				var t:=float(v.y)/float(rows.size()-1)
				emit(st,point,tint_at(base,dark,mark,u,t,point),Vector2(u,t),normals[v.y][v.x])
	for j: int in [0,rows.size()-1]:
		var normal:=Vector3.FORWARD if j==0 else Vector3.BACK
		for i: int in range(n):
			var k:=i+1
			var order: Array=[rows[j][i],rows[j][k],rings[j][0]] if j==0 else [rows[j][k],rows[j][i],rings[j][0]]
			for point: Vector3 in order: emit(st,point,base,Vector2.ZERO,normal)
	st.index()
	var mesh:=st.commit()
	mesh.surface_set_material(0,material(mark,dark))
	if cache.size()>=384: cache.erase(cache.keys()[0])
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
	var tip:=maxf(.000001,width*.015)
	var n:=attach(parent,[[Vector3.ZERO,tip,tip],[Vector3(0,0,len*.35),width,.035*width+tip],[Vector3(0,0,len*.75),width*.45,.02*width+tip],[Vector3(0,0,len),tip,tip]],c,dark,"feathered",12)
	n.position=a
	n.quaternion=Quaternion(Vector3.FORWARD,-delta.normalized())
