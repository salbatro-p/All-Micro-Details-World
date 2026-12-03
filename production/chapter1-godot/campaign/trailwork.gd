extends RefCounted
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const LOW:=Vector2(-.88,-5.78)
const SILL:=Vector2(-4.38,-3.98)

static func stone(body: StaticBody3D,at: Vector3,dims: Vector3,tone: String) -> void:
	Solid.box(body,at,dims)
	Art.box(body,at,dims,tone)

static func place(game: Node3D,parent: Node3D) -> void:
	var cover:=Solid.body(parent,"CollapsedTrailLintel")
	var y: float=maxf(game.ground(LOW.x,LOW.y-.85),game.ground(LOW.x,LOW.y+.85))
	stone(cover,Vector3(LOW.x,y+1.36,LOW.y),Vector3(1.98,.29,1.54),"#586d68")
	for dx: float in [-.93,.93]:
		var x: float=LOW.x+dx
		var foot: float=game.ground(x,LOW.y)-.05
		var h: float=y+1.28-foot
		stone(cover,Vector3(x,foot+h*.5,LOW.y),Vector3(.30,h,1.5),"#5e6b67")
		Art.box(cover,Vector3(x,y+.96,LOW.y-.765),Vector3(.27,.045,.032),"#c4a67a")
	var ledge:=Solid.body(parent,"WeatheredTrailSill")
	ledge.add_to_group("wild_mantle")
	var base: float=game.ground(SILL.x,SILL.y-.59)
	var under: float=minf(base-.15,game.ground(SILL.x,SILL.y+.56)-.1)
	var top: float=base+.86
	stone(ledge,Vector3(SILL.x,(top+under)*.5,SILL.y),Vector3(1.63,top-under,1.17),"#667c70")
	Art.box(ledge,Vector3(SILL.x,top-.050,SILL.y-.59),Vector3(1.5,.079,.046),"#bba77b")
