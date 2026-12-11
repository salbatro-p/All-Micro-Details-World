extends RefCounted
## Shared box geometry in local metres: visual, ghost and collision use same dimensions.
const Data=preload("res://construction/build_ledger.gd")
static func parts(kind:String,opened:bool=false)->Array:
	var f:=Data.family(kind)
	match f:
		"foundation","floor","roof":return [[Vector3(0,.125,0),Vector3(1.98,.25,1.98)]]
		"panel":return [[Vector3(0,.96,-.89),Vector3(1.98,1.92,.18)]]
		"column":return [[Vector3(0,1,0),Vector3(.32,2,.32)]]
		"door":
			var frame:Array=[[Vector3(-.83,1,-.89),Vector3(.30,2,.20)],[Vector3(.83,1,-.89),Vector3(.30,2,.20)],[Vector3(0,1.91,-.89),Vector3(1.36,.18,.20)]]
			frame.append([Vector3(-.63,.90,-.26),Vector3(.10,1.80,1.26)] if opened else [Vector3(0,.90,-.89),Vector3(1.26,1.80,.10)])
			return frame
		"window":return [[Vector3(-.72,1,-.89),Vector3(.54,2,.18)],[Vector3(.72,1,-.89),Vector3(.54,2,.18)],[Vector3(0,.36,-.89),Vector3(.90,.72,.18)],[Vector3(0,1.85,-.89),Vector3(.90,.30,.18)],[Vector3(0,1.21,-.89),Vector3(.90,.98,.04)]]
		"stairs":
			var steps:Array=[]
			for i:int in range(8):
				var rise:=float(i+1)*.125
				steps.append([Vector3(0,rise*.5,.875-float(i)*.25),Vector3(1.84,rise,.25)])
			return steps
		"fence":return [[Vector3(-.84,.60,-.89),Vector3(.16,1.2,.16)],[Vector3(.84,.60,-.89),Vector3(.16,1.2,.16)],[Vector3(0,.42,-.89),Vector3(1.84,.14,.12)],[Vector3(0,.91,-.89),Vector3(1.84,.14,.12)]]
		"chest":return [[Vector3(0,.39,0),Vector3(1.25,.78,.82)],[Vector3(0,.81,0),Vector3(1.31,.16,.88)]]
		"tank":return [[Vector3(0,.625,0),Vector3(1.15,1.25,1.15)]]
		"drive","pump","processor":return [[Vector3(0,.20,0),Vector3(1.5,.40,1.4)],[Vector3(0,.75,0),Vector3(1.15,.70,1.10)]]
		"grow":return [[Vector3(0,.20,0),Vector3(1.7,.4,1.7)]]
	return []
static func color(kind:String,index:int)->Color:
	if kind.begins_with("ceramic_") or kind=="tank":return Color("#9aafa7").darkened(float(index%3)*.08)
	if kind.begins_with("stone_") or kind in ["foundation","processor"]:return Color("#8e8d82").darkened(float(index%3)*.09)
	if kind=="window" and index==4:return Color("#81b7c0")
	return Color("#a17c51").darkened(float(index%3)*.10)
static func mesh(parent:Node3D,part:Array,tint:Material=null)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var form:=BoxMesh.new()
	form.size=part[1]
	node.mesh=form
	node.position=part[0]
	node.material_override=tint
	parent.add_child(node)
	return node
