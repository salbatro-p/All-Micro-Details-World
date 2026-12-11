extends RefCounted
## P08 native, cached, material-separated art meshes. Physics is authored independently
## by p08_geometry; ornamental geometry stays within or close to that footprint.
const Data=preload("res://construction/build_ledger.gd")
const Geo=preload("res://construction/p08_geometry.gd")
const PALETTE={"wood":Color("#9c7954"),"endgrain":Color("#6b5038"),"stone":Color("#96978b"),"mortar":Color("#575b55"),"ceramic":Color("#aec2b6"),"metal":Color("#657b7b"),"brass":Color("#ae8950"),"glass":Color("#70b0b8"),"soil":Color("#624d37"),"dark":Color("#37494a")}
static var material_cache:Dictionary={}
static var mesh_cache:Dictionary={}
static func material(key:String)->StandardMaterial3D:
	if material_cache.has(key):return material_cache[key]
	var m:=StandardMaterial3D.new()
	m.albedo_color=PALETTE[key]
	m.roughness=.88
	if key in ["metal","brass"]:
		m.metallic=.55
		m.roughness=.49
	elif key=="ceramic":m.roughness=.58
	elif key=="glass":
		m.roughness=.25
		m.metallic=.12
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a=.48
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
	else:m.roughness=.91
	if key in ["wood","endgrain","stone","ceramic","soil","metal"]:
		var image:=Image.create(128,128,false,Image.FORMAT_RGB8)
		for y:int in range(128):
			for x:int in range(128):
				var u:=float(x)/128.0*TAU
				var v:=float(y)/128.0*TAU
				var grit:=sin(u*31.0+v*17.0)*cos(u*19.0-v*23.0)
				var value:=.85+.08*grit
				if key in ["wood","endgrain"]:
					value=.81+.13*sin(u*13.0+sin(v*2.0)*.7)+.055*grit
					if key=="endgrain":value=.83+.12*cos(sqrt(pow(sin(u*.5),2)+pow(sin(v*.5),2))*35.0)+.03*grit
				elif key=="stone":value=.80+.12*sin(u*5.0+sin(v*4.0))*cos(v*7.0)+.07*grit
				elif key=="ceramic":value=.93+.035*sin(u*8.0)*cos(v*7.0)+.025*grit
				elif key=="metal":value=.86+.055*sin(v*40.0)+.03*grit
				value=clampf(value,.45,1.0)
				image.set_pixel(x,y,Color(value,value,value))
		image.generate_mipmaps()
		m.albedo_texture=ImageTexture.create_from_image(image)
		m.uv1_triplanar=true
		m.uv1_scale=Vector3(2,2,2)
	material_cache[key]=m
	return m
static func add_box(groups:Dictionary,key:String,p:Vector3,size:Vector3)->void:
	if not groups.has(key):groups[key]=[]
	var box:=BoxMesh.new()
	box.size=size
	groups[key].append([box,Transform3D(Basis.IDENTITY,p)])
static func add_cylinder(groups:Dictionary,key:String,p:Vector3,radius:float,height:float,axis:Vector3=Vector3.UP)->void:
	if not groups.has(key):groups[key]=[]
	var mesh:=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=height
	mesh.radial_segments=16
	mesh.rings=0
	groups[key].append([mesh,Transform3D(Basis(Quaternion(Vector3.UP,axis.normalized())),p)])
static func timber(groups:Dictionary,p:Vector3,size:Vector3,vertical:bool)->void:
	add_box(groups,"endgrain",p,size*.98)
	var n:=maxi(2,roundi((size.x if vertical else size.z)/.24))
	for i:int in range(n):
		var t:=(float(i)+.5)/float(n)-.5
		if vertical:
			add_box(groups,"wood",p+Vector3(t*size.x,0,.012),Vector3(size.x/n-.012,size.y*.98,size.z*.92))
		else:
			add_box(groups,"wood",p+Vector3(0,.012,t*size.z),Vector3(size.x*.98,size.y*.94,size.z/n-.012))
static func masonry(groups:Dictionary,key:String,p:Vector3,size:Vector3,vertical:bool)->void:
	add_box(groups,"mortar",p,size*.98)
	var nx:=maxi(1,roundi(size.x/.49))
	var ny:=maxi(1,roundi(size.y/.24)) if vertical else 1
	var nz:=1 if vertical else maxi(1,roundi(size.z/.49))
	for y:int in range(ny):
		for z:int in range(nz):
			for x:int in range(nx):
				var at:=p+Vector3((float(x)+.5)*size.x/nx-size.x*.5,(float(y)+.5)*size.y/ny-size.y*.5,(float(z)+.5)*size.z/nz-size.z*.5)
				add_box(groups,key,at,Vector3(size.x/nx-.015,size.y/ny-.012,size.z/nz-.015))
static func build(kind:String,opened:bool=false)->ArrayMesh:
	var cache_key:=kind+(":open" if opened else ":closed")
	if mesh_cache.has(cache_key):return mesh_cache[cache_key]
	var groups:Dictionary={}
	var f:=Data.family(kind)
	var parts:=Geo.parts(kind,opened)
	var base:="stone" if kind.begins_with("stone_") or kind=="foundation" else ("ceramic" if kind.begins_with("ceramic_") else "wood")
	match f:
		"foundation","floor","roof","panel","column","fence","stairs":
			for part:Array in parts:
				var p:Vector3=part[0]
				var size:Vector3=part[1]
				if base=="wood" and f in ["floor","roof","panel","stairs"]:timber(groups,p,size,f=="panel")
				elif base!="wood" and f in ["foundation","floor","roof","panel"]:masonry(groups,base,p,size,f=="panel")
				else:add_box(groups,base,p,size)
				if f=="column":
					for h:float in [.14,1.86]:add_box(groups,"endgrain" if base=="wood" else "mortar",Vector3(0,h,0),Vector3(.35,.13,.35))
			if f=="panel":
				for y:float in [.15,1.78]:add_box(groups,"endgrain" if base=="wood" else "mortar",Vector3(0,y,-.79),Vector3(1.96,.12,.04))
		"door","window":
			for i:int in range(parts.size()):
				var p:Vector3=parts[i][0]
				var size:Vector3=parts[i][1]
				if f=="window" and i==4:
					add_box(groups,"glass",p,size)
					add_box(groups,"endgrain",p,Vector3(.055,size.y,.065))
					add_box(groups,"endgrain",p,Vector3(size.x,.055,.065))
				elif f=="door" and i==3:
					if not opened:timber(groups,p,size,true)
					else:add_box(groups,"wood",p,size)
					var handle:=p+Vector3(0,0,.42) if opened else p+Vector3(.48,0,.065)
					add_box(groups,"brass",handle,Vector3(.09,.055,.09))
				else:add_box(groups,"endgrain",p,size)
		"chest":
			for part:Array in parts:timber(groups,part[0],part[1],false)
			for x:float in [-.42,.42]:
				add_box(groups,"metal",Vector3(x,.43,.413),Vector3(.095,.76,.025))
				add_box(groups,"metal",Vector3(x,.89,0),Vector3(.095,.025,.86))
			add_box(groups,"brass",Vector3(0,.66,.43),Vector3(.13,.16,.035))
		"tank":
			add_cylinder(groups,"ceramic",Vector3(0,.625,0),.56,1.23)
			for y:float in [.10,.62,1.14]:add_cylinder(groups,"metal",Vector3(0,y,0),.575,.075)
			add_cylinder(groups,"brass",Vector3(0,1.25,0),.14,.08)
			add_box(groups,"dark",Vector3(0,.65,.56),Vector3(.12,.75,.035))
			add_box(groups,"glass",Vector3(0,.65,.585),Vector3(.07,.63,.02))
		"drive","pump","processor":
			add_box(groups,"stone",Vector3(0,.2,0),Vector3(1.5,.4,1.4))
			add_box(groups,"metal",Vector3(0,.75,0),Vector3(1.11,.65,1.06))
			for x:float in [-.45,.45]:
				add_cylinder(groups,"brass",Vector3(x,.8,.54),.065,.05,Vector3.BACK)
			if f=="drive":
				add_cylinder(groups,"metal",Vector3(0,.86,.42),.37,.24,Vector3.BACK)
				add_cylinder(groups,"brass",Vector3(0,.86,.55),.23,.05,Vector3.BACK)
				add_cylinder(groups,"dark",Vector3(0,.86,.59),.13,.035,Vector3.BACK)
			elif f=="pump":
				add_cylinder(groups,"metal",Vector3(0,.8,0),.39,.9,Vector3.RIGHT)
				for x:float in [-.48,.48]:add_cylinder(groups,"brass",Vector3(x,.8,0),.27,.11,Vector3.RIGHT)
				add_cylinder(groups,"metal",Vector3(0,1.16,0),.13,.18)
			else:
				add_box(groups,"dark",Vector3(0,.70,.54),Vector3(.68,.38,.07))
				add_box(groups,"ceramic",Vector3(0,.70,.59),Vector3(.53,.26,.03))
				for x:float in [-.32,-.16,0.,.16,.32]:add_box(groups,"metal",Vector3(x,.7,.62),Vector3(.035,.25,.025))
		"grow":
			add_box(groups,"endgrain",Vector3(0,.16,0),Vector3(1.7,.32,1.7))
			add_box(groups,"soil",Vector3(0,.35,0),Vector3(1.52,.1,1.52))
			for x:float in [-.81,.81]:
				add_box(groups,"wood",Vector3(x,.33,0),Vector3(.08,.14,1.7))
				add_box(groups,"wood",Vector3(0,.33,x),Vector3(1.62,.14,.08))
		_:
			for part:Array in parts:add_box(groups,base,part[0],part[1])
	var result:=ArrayMesh.new()
	for key:String in groups:
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part:Array in groups[key]:surface.append_from(part[0],0,part[1])
		surface.set_material(material(key))
		surface.commit(result)
	mesh_cache[cache_key]=result
	return result
static func install(parent:Node3D,kind:String,opened:bool=false)->MeshInstance3D:
	var visual:=MeshInstance3D.new()
	visual.name="P08Art"
	visual.mesh=build(kind,opened)
	parent.add_child(visual)
	return visual
