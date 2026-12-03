extends Node3D
## Readable from the south bank without seeing a waypoint or knowing the recipe.
const Art=preload("res://presentation/art.gd")
var float_tab: Node3D
var wind_ribbon: Node3D
var wet_mark: MeshInstance3D

func _ready() -> void:
	name="BasinRouteLandmarks"
	for side: float in [-1.0,1.0]:
		tide_post(Vector3(-6.37,0,side*2.11))
		tide_post(Vector3(-3.63,0,side*2.11))
		for i in range(6):
			var z:=side*(2.9+float(i)*.60)
			var x:=-5.0+sin(i*.83)*.18
			Art.sphere(self,Vector3(x,.042,z),Vector3(.40,.086,.28),"#b8a791",true)
	float_tab=Node3D.new()
	float_tab.position=Vector3(-5.98,-.38,1.94)
	add_child(float_tab)
	Art.tube(float_tab,Vector3(-.43,0,0),Vector3(.05,0,0),.046,"#61c6bd")
	wet_mark=Art.box(self,Vector3(-6.33,.30,2.17),Vector3(.24,.064,.035),"#88897e")

	# Two bare bridge sockets suggest a gap; no phantom bridge or collision is added.
	for z: float in [-2.36,2.36]:
		for x: float in [4.14,5.86]:
			Art.box(self,Vector3(x,.12,z),Vector3(.34,.24,.36),"#595356")
			Art.box(self,Vector3(x,.22,z),Vector3(.23,.05,.38),"#bd9667")
			Art.tube(self,Vector3(x,.10,z),Vector3(x,.67,z),.048,"#8e7259")
			Art.box(self,Vector3(x,.62,z),Vector3(.17,.077,.17),"#c7a774")
		Art.tube(self,Vector3(4.08,.45,z),Vector3(4.35,.45,z),.035,"#d5a861")
	var origin:=Vector3(6.52,0,2.94)
	Art.tube(self,origin,origin+Vector3.UP*2.62,.043,"#7f654e")
	wind_ribbon=Node3D.new()
	wind_ribbon.position=origin+Vector3.UP*2.57
	add_child(wind_ribbon)
	Art.box(wind_ribbon,Vector3(.40,0,0),Vector3(.80,.22,.045),"#c48455")
	Art.box(wind_ribbon,Vector3(.68,0,0),Vector3(.12,.22,.050),"#e7b477")

	# Lighter masonry continues over the existing bank path; marks don't rely on colour alone.
	for side: float in [-1.0,1.0]:
		for i in range(3):
			var z:=side*(3.02+float(i)*1.25)
			for j in range(3-i):
				Art.sphere(self,Vector3(11.48,.11+float(j)*.20,z),Vector3(.58-.085*j,.24,.47-.05*j),"#cbbaa0",true)
	for i in range(8):
		var z:=-1.79+float(i)*.51
		var x:=10.31+sin(float(i)*1.2)*.13
		var stone:=Art.box(self,Vector3(x,.222,z),Vector3(1.56,.023,.28),"#aba38a")
		stone.rotation.y=.09*sin(i*2.0)

func tide_post(base: Vector3) -> void:
	Art.sphere(self,base+Vector3.UP*.09,Vector3(.56,.20,.45),"#686663",true)
	Art.tube(self,base+Vector3.UP*.03,base+Vector3.UP*1.31,.095,"#56534b")
	for i in range(4):
		var h:=.27+float(i)*.19
		var width:=.31 if i%2==0 else .21
		Art.box(self,base+Vector3(0,h,.102),Vector3(width,.048,.031),"#cfb78c")
	Art.tube(self,base+Vector3.UP*1.26,base+Vector3.UP*1.35,.115,"#a58c69")

func sample(level: float,running: bool,blocked: bool,t: float) -> void:
	float_tab.position.y=level
	wet_mark.visible=blocked
	# Uses the same earned clock and wind schedule as the pump.
	wind_ribbon.rotation.z=(-.14+.09*sin(t*9.0)) if running else -1.12
	wind_ribbon.rotation.y=.23+.12*sin(t*4.2) if running else .18