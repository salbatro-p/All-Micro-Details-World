extends Node3D
## Original 3D set: walkable geometry, hand-authored volumes and shared material language.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const STONE:="#333e47"
const SILL:="#53626b"
const BRASS:="#a7824f"
var hatch: StaticBody3D
var crank: Node3D
var passage: StaticBody3D
var daylight: OmniLight3D

func _ready() -> void:
	name="DaybreakShelterSet"
	passage=Solid.body(self,"ShelterShell")
	build_ground()
	build_shelter()
	build_approach()

func block(at: Vector3,size: Vector3,col: String,body: StaticBody3D=null,tilt: float=0.0) -> MeshInstance3D:
	var m:=Art.box(self,at,size,col)
	m.rotation.x=tilt
	if body!=null:
		var collider:=Solid.box(body,at,size)
		collider.rotation.x=tilt
	return m

func build_ground() -> void:
	var soil:=block(Vector3(0,-.41,25.86),Vector3(27.6,.82,10.88),"#647360",passage)
	var terrain:=ShaderMaterial.new()
	terrain.shader=preload("res://basin/bank_ink.gdshader")
	terrain.set_shader_parameter("tone",Color("#62755e"))
	soil.material_override=terrain
	block(Vector3(0,-.738,39.90),Vector3(7.10,.306,5.96),"#46535b",passage)
	block(Vector3(0,-.437,34.08),Vector3(6.48,.30,5.88),"#475c61",passage,.10)
	for i in range(6):
		var z:=31.72+.91*i
		var y:=-.045-(z-31.72)*.10
		block(Vector3(0,y-.016,z),Vector3(2.92,.028,.053),"#778481",null,.10)
	for side: float in [-1.0,1.0]:
		for i in range(5):
			var z:=32.0+float(i)*1.7
			var y:=maxf(-.55,-(z-31.35)*.10)
			Art.box(self,Vector3(side*2.93,y+.045,z),Vector3(.093,.075,1.44),"#374a4d")
		block(Vector3(side*3.34,1.03,36.69),Vector3(.39,3.22,11.14),STONE,passage)
	block(Vector3(0,1.17,42.79),Vector3(7.10,3.5,.44),STONE,passage)
	block(Vector3(0,2.74,36.82),Vector3(7.05,.34,11.88),"#222d36",passage)

func build_shelter() -> void:
	# Wide doorway with a steel leaf recessed overhead as it rises.
	for side: float in [-1.0,1.0]:
		block(Vector3(side*2.37,1.13,32.09),Vector3(2.12,2.52,.48),STONE,passage)
		block(Vector3(side*1.32,1.03,32.39),Vector3(.19,2.50,.21),SILL,passage)
		Art.emissive(self,Vector3(side*1.21,1.04,32.51),Vector3(.043,.52,.043),Color("#9ed5c5"))
		for stage in range(6):
			var z:=33.01+stage*1.71
			block(Vector3(0,2.44,z),Vector3(6.39,.28,.21),"#374752")
			block(Vector3(side*3.08,1.11,z),Vector3(.16,2.54,.24),"#415764")
			block(Vector3(side*3.05,1.31,z),Vector3(.06,.095,1.56),"#8f7351")
	block(Vector3(0,2.51,32.09),Vector3(6.81,.50,.56),STONE,passage)
	# Raised steel parks inside an actual housing rather than showing above the roof.
	for z: float in [31.83,32.49]:
		block(Vector3(0,3.71,z),Vector3(2.97,2.58,.19),"#46535a",passage)
		Art.box(self,Vector3(0,4.58,z),Vector3(3.01,.085,.235),"#806d50",.32)
	for side: float in [-1.0,1.0]:
		block(Vector3(side*1.40,3.70,32.17),Vector3(.23,2.58,.75),"#536067",passage)
		Art.box(self,Vector3(side*1.46,3.22,32.16),Vector3(.25,.14,.79),"#646c64",.28)
	block(Vector3(0,5.03,32.16),Vector3(3.15,.20,.94),"#566463",passage)
	hatch=Solid.body(self,"OpeningSteelHatch")
	Solid.box(hatch,Vector3(0,1.035,32.14),Vector3(2.50,2.29,.22))
	Art.box(hatch,Vector3(0,1.035,32.14),Vector3(2.50,2.29,.22),"#40565e",.46)
	for i in range(5):
		Art.box(hatch,Vector3(0,.18+float(i)*.42,32.266),Vector3(2.45,.059,.05),"#779491",.58)
	Art.box(hatch,Vector3(.0,.21,32.283),Vector3(1.12,.28,.055),"#896c48",.35)
	crank=Node3D.new()
	crank.position=Vector3(1.44,.83,32.58)
	add_child(crank)
	Art.tube(crank,Vector3(0,0,-.19),Vector3.ZERO,.104,BRASS)
	for i in range(4):
		var a:=i*TAU*.25
		Art.tube(crank,Vector3.ZERO,Vector3(cos(a),sin(a),0)*.23,.027,"#c49858")
	Art.tube(crank,Vector3(.24,0,0),Vector3(.24,0,.15),.043,BRASS)
	Art.emissive(self,Vector3(.0,2.20,32.54),Vector3(1.16,.066,.059),Color("#a6dac2"))

	var wood:=Solid.body(self,"ShelfAndBench")
	block(Vector3(-2.56,.30,37.25),Vector3(.96,1.78,3.41),"#423a31",wood)
	for i in range(3):
		var y:=-.37+.52*i
		block(Vector3(-2.50,y,37.25),Vector3(1.14,.074,3.53),"#7b644a")
		for j in range(13):
			if (j+2*i)%6==0:
				continue
			var h:=.21+.18*absf(sin(float(j)*2.18+i))
			var z:=35.72+float(j)*.24
			var b:=Art.box(self,Vector3(-1.984,y+h*.5+.041,z),Vector3(.18,h,.164),["#8a9b90","#a69069","#796454","#748982","#ae8059","#5c7677"][j%6])
			b.rotation.x=.106*sin(.92*j)
			Art.box(self,Vector3(-1.889,y+.115,z),Vector3(.014,.024,.131),"#c4ad80")
	block(Vector3(-1.99,.60,37.05),Vector3(.28,.036,.47),"#d5be93").rotation.y=.18
	Art.emissive(self,Vector3(-1.98,1.32,37.14),Vector3(.040,.043,1.36),Color("#ffcb8f"))
	block(Vector3(2.37,-.206,38.77),Vector3(1.33,.72,1.64),"#493f35",wood)
	for i in range(7):
		var x:=1.99+float(i%3)*.27
		var z:=38.19+float(i/3)*.41
		var start:=Vector3(x,.17,z)
		Art.tube(self,start,start+Vector3.UP*.25,.101,["#66837b","#a17a52","#74794e"][i%3])
		Art.tube(self,start+Vector3.UP*.25,start+Vector3.UP*.287,.077,"#a59671")
	block(Vector3(2.26,-.26,41.0),Vector3(1.34,.61,1.25),"#3b4847",wood)
	Art.sphere(self,Vector3(2.29,.099,40.89),Vector3(1.18,.21,1.10),"#6b7b74",true)
	Art.tube(self,Vector3(2.91,2.08,36.1),Vector3(2.91,2.08,41.4),.065,"#725a4a")
	Art.tube(self,Vector3(2.91,2.08,36.1),Vector3(2.91,.23,36.1),.065,"#725a4a")

	light(Vector3(-1.58,1.40,36.85),Color("#ffb774"),2.35,4.85,true)
	light(Vector3(1.96,1.72,38.37),Color("#ffcc97"),1.42,4.2,false)
	light(Vector3(.18,2.19,34.48),Color("#86b6bd"),1.35,5.3,false)
	daylight=light(Vector3(-.25,1.84,31.20),Color("#c9eddf"),2.8,7.3,false)

func build_approach() -> void:
	# Solid outcrops frame the sky exit; the shallow side trails stay traversable.
	var cliffs:=Solid.body(self,"ShelterOutcrops")
	for side: float in [-1.0,1.0]:
		for i in range(6):
			var x:=side*(3.1+i*1.62)
			var z:=29.94+sin(float(i)*1.03)*1.73
			var y:=1.2+1.52*absf(sin(float(i)*.82+.78))
			var scale:=Vector3(3.18,2*y+.88,3.45)
			var rock:=Art.sphere(self,Vector3(x,y-.30,z),scale,["#5b6a6b","#546163","#637272"][i%3],true)
			rock.rotation.y=i*.39+side
			Solid.box(cliffs,Vector3(x,y*.58,z),Vector3(1.62,y*1.31,1.84))
			Art.sphere(self,Vector3(x+side*.33,.43,z-1.14),Vector3(1.68,1.09,1.40),"#565f53",true)
		for i in range(5):
			var z:=22.05+i*1.38
			var x:=side*(3.66+.38*sin(float(i)*1.58))
			var h:=2.24+.58*absf(cos(float(i)*1.3))
			var p:=Vector3(x,0,z)
			Art.tube(self,p,p+Vector3(.29,h*.85,0),.092,"#614c43")
			for step in range(3):
				var f:=float(step)
				Art.sphere(self,p+Vector3(.12+f*.17,h*.64+f*.31,0),Vector3(1.43-f*.24,.95-f*.12,1.33-f*.21),["#41665d","#59806a","#6d8c72"][step],true)
			Solid.trunk(cliffs,p,p+Vector3(.29,h*.85,0),.105)
		for k in range(26):
			var x:=side*(2.02+fposmod(k*1.189,3.04))
			var z:=21.1+fposmod(k*.843,8.1)
			var p:=Vector3(x,.025,z)
			for j in range(3):
				Art.tube(self,p+Vector3(.04*j,0,.02*j),p+Vector3(.05+j*.06,.20+.08*j,.035*j),.012,"#a8ab74")
	for i in range(11):
		var z:=30.70-float(i)*1.30
		var x:=.22+.53*sin(i*.58)
		var stone:=Art.sphere(self,Vector3(x,.035,z),Vector3(.80+.13*sin(i),.125,.48),"#938c73",true)
		stone.rotation.y=i*.58
	# The lit threshold points outwards towards the coast, not towards a UI arrow.
	Art.tube(self,Vector3(-1.33,.02,31.40),Vector3(-1.33,2.41,31.40),.13,"#647876")
	Art.tube(self,Vector3(1.33,.02,31.40),Vector3(1.33,2.41,31.40),.13,"#647876")
	Art.box(self,Vector3(0,2.41,31.41),Vector3(2.93,.25,.45),"#677572",.38)

func light(at: Vector3,tint: Color,energy: float,distance: float,shadow: bool) -> OmniLight3D:
	var lamp:=OmniLight3D.new()
	lamp.position=at
	lamp.light_color=tint
	lamp.light_energy=energy
	lamp.omni_range=distance
	lamp.shadow_enabled=shadow
	add_child(lamp)
	return lamp

func sample(progress: float) -> void:
	var k:=smoothstep(0.0,1.0,clampf(progress,0.0,1.0))
	hatch.position.y=k*2.73
	crank.rotation.z=TAU*k
	daylight.light_energy=lerpf(.34,2.36,k)
