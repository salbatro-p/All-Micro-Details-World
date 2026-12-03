extends Node3D
## A low opening and a raised sill provide two real ways through the old washhouse.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const LOW_X:=5.85
const RISE_X:=9.05
const MID_Z:=22.12
var beam: StaticBody3D
var sill: StaticBody3D
var cap_mesh: MeshInstance3D

func masonry(parent: Node3D,at: Vector3,size: Vector3,col: String) -> MeshInstance3D:
	var node:=Art.box(parent,at,size,col)
	if parent is StaticBody3D:
		Solid.box(parent,at,size)
	return node

func _ready() -> void:
	name="OldWashhouse"
	beam=Solid.body(self,"LowWashhouseRoof")
	masonry(beam,Vector3(LOW_X,1.42,MID_Z),Vector3(2.20,.38,2.66),"#65736d")
	for side: float in [-1.0,1.0]:
		var x:=LOW_X+side*1.22
		masonry(beam,Vector3(x,.69,MID_Z),Vector3(.47,1.38,2.72),"#536766")
		for i in range(3):
			Art.box(self,Vector3(x,.19+float(i)*.38,MID_Z+1.39),Vector3(.47,.043,.066),"#9a8865")
		Art.tube(self,Vector3(x,.0,MID_Z),Vector3(x,.77,MID_Z),.048,"#a29875")
	Art.box(self,Vector3(LOW_X,1.47,MID_Z+1.346),Vector3(1.42,.10,.033),"#a9956a")
	sill=Solid.body(self,"RaisedWashhouseSill")
	sill.add_to_group("wild_mantle")
	cap_mesh=masonry(sill,Vector3(RISE_X,.455,MID_Z),Vector3(1.94,.91,1.24),"#657b72")
	Art.box(self,Vector3(RISE_X,.884,MID_Z+.637),Vector3(1.82,.064,.065),"#c3aa80")
	for i in range(5):
		var x:=RISE_X+float(i-2)*.34
		Art.box(self,Vector3(x,.48+.09*sin(i*2.),MID_Z+.635),Vector3(.052,.35,.035),"#7d8a73")
	for i in range(7):
		var p:=Vector3(4.33+float(i)*1.31,.13,MID_Z-.31+.13*sin(i))
		if absf(p.x-LOW_X)<1.6 or absf(p.x-RISE_X)<1.17:
			continue
		var blocker:=Solid.body(self,"WashhouseSideRubble")
		masonry(blocker,p+Vector3.UP*.36,Vector3(.98,.98,1.31),"#68736b")
	for x: float in [LOW_X,RISE_X]:
		for i in range(4):
			var m:=Art.sphere(self,Vector3(x+.09*sin(i*2.),.041,MID_Z+1.93+i*.55),Vector3(.45,.09,.31),"#b4a184",true)
			m.rotation.y=.3*i
