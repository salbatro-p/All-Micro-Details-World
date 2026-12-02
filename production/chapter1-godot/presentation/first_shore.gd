extends RefCounted
## An authored line of sight from shelter to the trial arch. Gameplay IDs are unchanged.
const Solid = preload("res://physics/world_solids.gd")
const Art = preload("res://presentation/art.gd")
const GUIDE := [Vector2(-1,0),Vector2(2,2),Vector2(6,2.6),Vector2(9,5.7),Vector2(13,7.4),Vector2(18,10)]
const ARC_POS := Vector2(18,10)
static var hill_colors := ["#4e6968","#4b6064","#61716a","#5c6f66","#566f68"]

static func art_for(game: Node3D,scene: Node3D) -> Node3D:
	var stage := Node3D.new()
	stage.name = "FirstShore_Art"
	scene.add_child(stage)
	for i in range(5):
		var a: Vector2 = GUIDE[i]
		var b: Vector2 = GUIDE[i+1]
		var across := (b-a).normalized().orthogonal()
		for j in range(3):
			var offset := (0.20 + j*0.29)
			var point := a.lerp(b,offset) + across*(1.34 if (i+j)%2==0 else -1.34)
			var depth: float = game.ground(point.x,point.y)
			var rock := Art.sphere(stage,Vector3(point.x,depth+0.06,point.y),Vector3(0.56+j*0.04,0.30,0.41),hill_colors[(i+j)%5],true)
			rock.rotation = Vector3(0.03*j,0.56*j+i,0.04*i)
	var ridge_rocks := Solid.body(stage,"RidgeBoulders")
	for pos in [Vector2(4.5,7.2),Vector2(11,2.8),Vector2(13,9.9),Vector2(16.0,10.7),Vector2(19.0,8.0)]:
		var y: float = game.ground(pos.x,pos.y)
		var rim := Art.sphere(stage,Vector3(pos.x,y+0.7,pos.y),Vector3(1.46,1.38,1.25),"#536661",true)
		rim.rotation = Vector3(0.17,pos.x,0.36)
		Solid.box(ridge_rocks,Vector3(pos.x,y+0.51,pos.y),Vector3(0.81,1.02,0.78))
		Art.sphere(stage,Vector3(pos.x-0.39,y+0.20,pos.y+0.2),Vector3(.89,.53,.94),"#6f8171",true)
	var root_y: float = game.ground(ARC_POS.x,ARC_POS.y)
	var origin := Vector3(ARC_POS.x,root_y,ARC_POS.y)
	for s in [-1.0,1.0]:
		Art.box(stage,origin+Vector3(s*1.01,0.14,0.0),Vector3(1.23,0.28,1.23),"#50666a")
		for step in range(5):
			var mark := Art.box(stage,origin+Vector3(s*(0.97-step*.027),0.46+0.36*step,0),Vector3(0.78-step*0.05,0.35,0.76),"#556b6d")
			mark.rotation.y = 0.035*(step%3-1)
		Art.box(stage,origin+Vector3(s*0.78,2.20,0),Vector3(0.60,0.31,0.70),"#6b7b78").rotation.z = s*0.31
		Art.box(stage,origin+Vector3(s*0.48,2.43,0),Vector3(0.62,0.26,0.71),"#7b8778").rotation.z = s*0.52
		Art.box(stage,origin+Vector3(s*1.07,1.30,0.39),Vector3(0.038,1.1,0.023),"#a08c65")
	Art.box(stage,origin+Vector3(0,2.62,0),Vector3(0.63,0.36,0.81),"#86938a")
	Art.box(stage,origin+Vector3(0,0.12,0.20),Vector3(1.45,0.24,1.67),"#596b6c")
	Art.box(stage,origin+Vector3(0,0.045,1.26),Vector3(1.72,0.09,0.67),"#596b6c")
	return stage
