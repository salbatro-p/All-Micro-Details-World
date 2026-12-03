extends Node3D
## Traversable heightfield wings around the preserved basin, not a backdrop.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const RIDGE:=Vector2(-41.0,3.5)
const COVE:=Vector2(42.0,12.3)
const POOL_CENTER:=Vector2(36.5,1.5)
const POOL_RADII:=Vector2(11.0,8.7)
var cove_water: MeshInstance3D
var ripples: ShaderMaterial
var cove_level:=-.32

func _ready() -> void:
	name="FrontierCoast"
	make_land(-55,-13)
	make_land(13,57)
	make_features()
	make_water()

func oval(p: Vector2) -> float:
	return ((p-POOL_CENTER)/POOL_RADII).length()

func height_at(x: float,z: float) -> float:
	if x<0:
		var u:=smoothstep(0.0,29.5,-x-14.0)
		return u*(3.72+.49*sin(z*.123)+.35*sin(x*.27+z*.19))
	var lift:=smoothstep(0.0,12.0,x-14.0)
	var y:=lift*(.29+.09*sin(z*.31)+.045*cos(x*.28+z*.1))
	return lerpf(-.30,y,smoothstep(.50,1.05,oval(Vector2(x,z))))

func make_land(x0: int,x1: int) -> void:
	var surf:=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(x0,x1,2):
		for z in range(-23,33,2):
			var a:=Vector2(x,z)
			var b:=Vector2(x+2,z)
			var c:=Vector2(x,z+2)
			var d:=Vector2(x+2,z+2)
			for p: Vector2 in [a,b,c,b,d,c]:
				var y:=height_at(p.x,p.y)
				var col:=Color("#607360") if p.x<0 else Color("#918770")
				var branch_line:=18.5-13.8*smoothstep(13.5,42.0,absf(p.x))
				if absf(p.y-branch_line)<1.55:
					col=col.lerp(Color("#a0957a"),.51)
				if p.x>0:
					col=col.lerp(Color("#687b74"),1.0-smoothstep(.66,1.14,oval(p)))
				col=col.darkened(.09+.06*sin(p.x*.81+p.y*.57))
				surf.set_color(col)
				var dx:=height_at(p.x+.12,p.y)-height_at(p.x-.12,p.y)
				var dz:=height_at(p.x,p.y+.12)-height_at(p.x,p.y-.12)
				surf.set_normal(Vector3(-dx,.24,-dz).normalized())
				surf.add_vertex(Vector3(p.x,y,p.y))
	var mesh:=surf.commit()
	var mat:=Art.start_material(true)
	var limb:=Art.attach(self,mesh,Vector3.ZERO,Vector3.ONE,mat)
	limb.name="RidgeGround" if x0<0 else "CoveGround"
	var body:=Solid.body(self,"RidgeSurface" if x0<0 else "CoveSurface")
	var c:=CollisionShape3D.new()
	var shape:=ConcavePolygonShape3D.new()
	shape.set_faces(mesh.get_faces())
	shape.backface_collision=true
	c.shape=shape
	body.add_child(c)

func get_point(x: float,z: float) -> Vector3:
	return Vector3(x,height_at(x,z),z)

func make_features() -> void:
	var cliffs:=Solid.body(self,"CoastLandmarkSolids")
	for side: float in [-1.0,1.0]:
		for j in range(11):
			var x:=side*(18.0+float(j)*3.2)
			var z:=-18.8+sin(j*.90)*1.94
			var p:=get_point(x,z)
			var h:=2.1+2.8*absf(sin(j*.77))
			var rock:=Art.sphere(self,p+Vector3.UP*h*.46,Vector3(4.0,h,4.1),["#556b64","#6a7773","#767a70"][j%3],true)
			rock.rotation.y=j*.62
			Solid.box(cliffs,p+Vector3.UP*h*.35,Vector3(2.46,h*.72,2.66))
		for j in range(10):
			var t:=float(j)/9.0
			var x:=side*(13.1+t*30.5)
			var z:=18.5-13.8*smoothstep(13.5,42.0,absf(x))+(2.7 if side<0 else 6.4)*sin(t*PI)
			var p:=get_point(x,z)+Vector3.UP*.035
			var step:=Art.sphere(self,p,Vector3(.52,.16,.37),"#b4ac8c",true)
			step.rotation.y=j*.4
	for i in range(18):
		var x:=-19.5-float(i%6)*5.3
		var z:=-11.8+float(i/6)*10.8+2.2*sin(i*2.0)
		if z>1.4 and z<16.0:
			continue
		var p:=get_point(x,z)
		var h:=2.2+.51*absf(sin(i*1.6))
		var tip:=p+Vector3(.32,h*.87,.1)
		Art.tube(self,p,tip,.12,"#695749")
		Solid.trunk(cliffs,p,tip,.1)
		for j in range(3):
			var f:=float(j)
			var l:=Art.sphere(self,p+Vector3(.13+f*.13,h*(.58+f*.153),.09),Vector3(1.73-f*.30,1.18-f*.10,1.71-f*.26),["#3b645b","#4b745e","#6f8c69"][j],true)
			l.rotation.y=.52*i
	for j in range(32):
		var a:=TAU*float(j)/32.0
		var p:=get_point(POOL_CENTER.x+cos(a)*11.0,POOL_CENTER.y+sin(a)*8.65)
		if absf(cos(a))<.24:
			continue
		for i in range(4):
			var a0:=p+Vector3(i*.11,0,.08*i)
			Art.tube(self,a0,a0+Vector3(.12+i*.06,.38+.09*i,.22),.018,"#a29d68")
	var ridge:=get_point(RIDGE.x,RIDGE.y)
	for i in range(3):
		var p:=ridge+Vector3(-.82-float(i)*.65,.37+float(i)*.16,-.96)
		Art.box(self,p,Vector3(.48,1.06+float(i)*.23,.54),"#71877a").rotation.z=.06*i
	Art.tube(self,ridge+Vector3(.30,.04,-.95),ridge+Vector3(.30,1.89,-.95),.085,"#826747")
	Art.box(self,ridge+Vector3(.60,1.72,-.95),Vector3(.58,.32,.06),"#ae8658")
	var cove:=get_point(COVE.x,COVE.y)
	Art.tube(self,cove+Vector3(.86,0,-.57),cove+Vector3(.86,1.49,-.57),.09,"#73604a")
	for j in range(4):
		Art.box(self,cove+Vector3(.86,.30+.24*j,-.45),Vector3(.37,.062,.052),"#c4ad7e")
	for i in range(8):
		var x:=-71.0+float(i)*20.0
		var p:=Vector3(x,-1.5,-38.0-4.5*sin(i))
		Art.sphere(self,p,Vector3(28.0,11.0+7.0*absf(cos(i*2.0)),16.0),["#567572","#667f76","#55726d"][i%3],true)

func make_water() -> void:
	var plane:=PlaneMesh.new()
	plane.size=POOL_RADII*2.0
	ripples=ShaderMaterial.new()
	ripples.shader=preload("res://basin/tidal_surface.gdshader")
	cove_water=Art.attach(self,plane,Vector3(POOL_CENTER.x,cove_level,POOL_CENTER.y),Vector3.ONE,ripples)
	cove_water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func apply_tide(tide: float,elapsed: float) -> void:
	cove_level=-.34+.44*tide
	cove_water.position.y=cove_level
	ripples.set_shader_parameter("basin_time",elapsed)
	ripples.set_shader_parameter("tide",tide)

func depth(p: Vector3) -> float:
	if oval(Vector2(p.x,p.z))>1.0:
		return 0.0
	return maxf(0.0,cove_level-p.y)
