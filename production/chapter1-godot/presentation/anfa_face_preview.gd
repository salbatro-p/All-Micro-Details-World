extends Node3D
## Original fictional face/hand candidate. Pure presentation, opt-in until native review.
const Art=preload("res://presentation/art.gd")
const SIDES:=40
# y, half-width, half-depth, center z. More samples around jaw, nose, brow.
const RINGS:Array=[[-.180,.044,.046,-.008],[-.158,.072,.074,-.013],[-.135,.093,.090,-.010],[-.112,.109,.106,-.005],[-.090,.118,.115,0.0],[-.067,.124,.122,.001],[-.044,.128,.125,.003],[-.020,.129,.126,.005],[.005,.131,.126,.006],[.027,.132,.126,.006],[.048,.130,.126,.007],[.069,.125,.122,.009],[.092,.117,.115,.011],[.117,.105,.103,.014],[.140,.086,.087,.015],[.161,.060,.063,.016],[.177,.029,.037,.017]]
const SHAPES:Array[String]=["BrowFocus","JawEffort","CheekTension"]
static var face_cache:ArrayMesh
var face:MeshInstance3D
var face_root:Node3D
var lids:Array[MeshInstance3D]=[]
var lid_base_scales:Array[Vector3]=[]
var eyes:Array[Node3D]=[]
var brows:Array[Node3D]=[]
var hands:Array[Node3D]=[]
var fingers:Array=[]
var old_parts:Array[Node3D]=[]
var active_preview:=false
var preview_parts:Array[Node3D]=[]
var clock:=0.0
var focus:=0.0
var effort_mix:=0.0
var breath_mix:=0.0
var grips:Array[float]=[0.0,0.0]

static func bump(x:float,y:float,cx:float,cy:float,sx:float,sy:float) -> float:
	return exp(-pow((x-cx)/sx,2.0)-pow((y-cy)/sy,2.0))

static func sculpt(row:Array,i:int) -> Vector3:
	var a:=TAU*float(i%SIDES)/SIDES
	var x:float=sin(a)*float(row[1])
	var y:float=row[0]
	var z:float=-cos(a)*float(row[2])+float(row[3])
	var front:=smoothstep(.30,.85,cos(a))
	var nose:=.037*bump(x,y,0.0,-.018,.026,.037)+.017*bump(x,y,0.0,.035,.020,.045)
	var cheek:=.011*bump(absf(x),y,.080,-.045,.035,.041)
	var socket:=.012*bump(absf(x),y,.055,.025,.030,.024)
	var brow:=.010*bump(absf(x),y,.052,.060,.052,.021)
	var mouth:=.009*bump(x,y,0.0,-.081,.055,.019)
	return Vector3(x,y,z-front*(nose+cheek+brow+mouth-socket))

static func morph(p:Vector3,id:int) -> Vector3:
	var front:=smoothstep(.035,.100,-p.z)
	match id:
		0: p.y-=.012*front*bump(absf(p.x),p.y,.051,.058,.044,.025)
		1: p.y-=.015*front*bump(p.x,p.y,0.0,-.128,.088,.040)
		2: p.z-=.009*front*bump(absf(p.x),p.y,.074,-.052,.036,.036)
	return p

static func push_tri(indices:PackedInt32Array,verts:PackedVector3Array,a:int,b:int,c:int,outward:Vector3) -> void:
	if (verts[c]-verts[a]).cross(verts[b]-verts[a]).dot(outward)<0.0:
		indices.append_array(PackedInt32Array([a,c,b]))
	else:
		indices.append_array(PackedInt32Array([a,b,c]))

static func normals_for(verts:PackedVector3Array,indices:PackedInt32Array) -> PackedVector3Array:
	var normals:=PackedVector3Array()
	normals.resize(verts.size())
	for j in range(0,indices.size(),3):
		var a:int=indices[j]
		var b:int=indices[j+1]
		var c:int=indices[j+2]
		var normal:Vector3=(verts[c]-verts[a]).cross(verts[b]-verts[a])
		normals[a]+=normal
		normals[b]+=normal
		normals[c]+=normal
	for j in range(normals.size()):
		normals[j]=normals[j].normalized()
	return normals

static func sculpted_face() -> ArrayMesh:
	if face_cache!=null: return face_cache
	var verts:=PackedVector3Array()
	for row in RINGS:
		for i in range(SIDES): verts.append(sculpt(row,i))
	var bottom:int=verts.size()
	verts.append(Vector3(0,RINGS[0][0],RINGS[0][3]))
	var top:int=verts.size()
	verts.append(Vector3(0,RINGS[-1][0],RINGS[-1][3]))
	var indices:=PackedInt32Array()
	for layer in range(RINGS.size()-1):
		for i in range(SIDES):
			var j:int=(i+1)%SIDES
			var a:int=layer*SIDES+i
			var b:int=layer*SIDES+j
			var c:int=(layer+1)*SIDES+j
			var d:int=(layer+1)*SIDES+i
			var angle:=TAU*(float(i)+.5)/SIDES
			var outward:=Vector3(sin(angle),0,-cos(angle))
			push_tri(indices,verts,a,b,c,outward)
			push_tri(indices,verts,a,c,d,outward)
	for i in range(SIDES):
		push_tri(indices,verts,bottom,i,(i+1)%SIDES,Vector3.DOWN)
		push_tri(indices,verts,top,(RINGS.size()-1)*SIDES+i,(RINGS.size()-1)*SIDES+(i+1)%SIDES,Vector3.UP)
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_NORMAL]=normals_for(verts,indices)
	arrays[Mesh.ARRAY_INDEX]=indices
	var shapes:Array[Array]=[]
	var mesh:=ArrayMesh.new()
	mesh.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for id in range(SHAPES.size()):
		mesh.add_blend_shape(SHAPES[id])
		var target:=PackedVector3Array()
		for p in verts: target.append(morph(p,id))
		var shape:Array=[]
		shape.resize(Mesh.ARRAY_MAX)
		shape[Mesh.ARRAY_VERTEX]=target
		shape[Mesh.ARRAY_NORMAL]=normals_for(target,indices)
		shapes.append(shape)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,shapes)
	face_cache=mesh
	return mesh

func pivot(parent:Node3D,label:String,at:Vector3) -> Node3D:
	var node:=Node3D.new()
	node.name=label
	node.position=at
	parent.add_child(node)
	return node

func build(avatar:Node3D) -> void:
	name="AnfaFacePreview"
	# Save old visible face parts except the established hair.
	for child in avatar.head_art.get_children():
		if child is MeshInstance3D and child.name!="Hair":
			old_parts.append(child)
	face_root=pivot(avatar.head_art,"FacePreview",Vector3.ZERO)
	preview_parts.append(face_root)
	face=Art.attach(face_root,sculpted_face(),Vector3.ZERO,Vector3.ONE,Art.character_surface(Color("#a87955"),18.0))
	for side:float in [-1.0,1.0]:
		Art.sphere(face_root,Vector3(side*.128,.007,.013),Vector3(.046,.081,.054),"#9c6e50")
		var eye:=pivot(face_root,"Eye",Vector3(side*.055,.025,-.113))
		eyes.append(eye)
		Art.sphere(eye,Vector3.ZERO,Vector3(.044,.018,.029),"#ddd4bc")
		Art.sphere(eye,Vector3(0,0,-.014),Vector3(.016,.016,.009),"#3d4035")
		var lid:=Art.sphere(eye,Vector3(0,0,-.019),Vector3(.049,.023,.010),"#9e7153")
		lids.append(lid)
		lid_base_scales.append(lid.scale)
		lid.hide()
		var brow:=pivot(face_root,"Brow",Vector3(side*.054,.056,-.125))
		brows.append(brow)
		Art.tube(brow,Vector3(-.026,0,0),Vector3(.026,.003,0),.0065,"#332f29",0)
		Art.tube(face_root,Vector3(side*.010,-.067,-.128),Vector3(side*.038,-.075,-.125),.007,"#493a32",0)
	Art.sphere(face_root,Vector3(0,-.121,-.062),Vector3(.172,.092,.135),"#493a32",true)
	Art.tube(face_root,Vector3(-.034,-.090,-.122),Vector3(.034,-.090,-.122),.003,"#694534",0)
	for i in range(2):
		var forearm:Node3D=avatar.forearms[i]
		for child in forearm.get_children():
			if child is MeshInstance3D and absf(child.position.y+avatar.LOWER_ARM)<.001:
				old_parts.append(child)
		var hand:=pivot(forearm,"HandPreview",Vector3.DOWN*avatar.LOWER_ARM)
		hands.append(hand)
		preview_parts.append(hand)
		Art.sphere(hand,Vector3(0,-.012,.009),Vector3(.089,.090,.045),"#a47657")
		var digits:Array=[]
		for finger in range(5):
			var thumb:bool=finger==4
			var side:float=-1.0 if i==0 else 1.0
			var x:float=side*(-.031+float(finger)*.020) if not thumb else -side*.042
			var start:=Vector3(x,-.044 if not thumb else -.010,.008)
			var first:=pivot(hand,"Digit",start)
			if thumb: first.rotation.z=-side*.72
			var length_value:float=[.027,.030,.028,.023,.022][finger]
			var segments:Array[Node3D]=[]
			var current:=first
			for segment in range(3):
				var length:float=length_value*[1.0,.72,.55][segment]
				Art.sphere(current,Vector3.DOWN*length*.5,Vector3(.017 if thumb else .015,length+.005,.018),"#a87955")
				segments.append(current)
				if segment<2: current=pivot(current,"Joint",Vector3.DOWN*length)
			digits.append(segments)
		fingers.append(digits)
	set_active(true)

func set_active(active:bool) -> void:
	active_preview=active
	for p in old_parts: p.visible=not active
	for p in preview_parts: p.visible=active

static func blink_at(t:float) -> float:
	var phase:=fposmod(t,4.7)
	return smoothstep(4.35,4.43,phase)*(1.0-smoothstep(4.43,4.59,phase))

func update_pose(avatar:Node3D,delta:float,effort:float,careful:bool,swimming:bool) -> void:
	if not active_preview: return
	var dt:=clampf(delta,0.0,.10)
	clock+=dt
	var task:bool=avatar.harvest_motion>0.0
	focus=move_toward(focus,1.0 if careful or task or swimming else .15,dt*4.0)
	effort_mix=move_toward(effort_mix,clampf(effort,0.0,1.0),dt*3.0)
	breath_mix=move_toward(breath_mix,.0 if swimming else effort_mix,dt*2.0)
	var blink:=blink_at(clock)
	face.set_blend_shape_value(0,.40*focus)
	face.set_blend_shape_value(1,.24*breath_mix*(.5+.5*sin(clock*5.0)))
	face.set_blend_shape_value(2,.25*focus)
	for i in range(2):
		lids[i].visible=blink>.05
		lids[i].scale=Vector3(lid_base_scales[i].x,lid_base_scales[i].y*maxf(.05,blink),lid_base_scales[i].z)
		brows[i].rotation.z=(1.0 if i==0 else -1.0)*focus*.16
		var tool:Node3D=null
		if not swimming:
			if avatar.axe_model.visible and avatar.axe_hand==i: tool=avatar.axe_model
			elif avatar.hammer_model.visible and i==1: tool=avatar.hammer_model
		var goal:float=.92 if is_instance_valid(tool) else (.12 if swimming else .24+.18*effort_mix)
		grips[i]=move_toward(grips[i],goal,dt*7.0)
		var hand:Node3D=hands[i]
		var target:=Basis.IDENTITY
		if is_instance_valid(tool):
			var side:float=-1.0 if i==0 else 1.0
			target=(hand.get_parent() as Node3D).global_basis.inverse()*tool.global_basis*Basis(Vector3.BACK,side*PI*.5)
		hand.basis=hand.basis.slerp(target,minf(1.0,dt*10.0)).orthonormalized()
		for digit in fingers[i]:
			for j in range(3):
				var segment:Node3D=digit[j]
				segment.rotation.x=grips[i]*[.85,1.10,.78][j]
