extends RefCounted
## Authored 3D opening room. Native materials; no private images or models.
const Y := -15.0
const SPAWN := Vector3(0,Y+0.18,1)
const BOOKS := Vector2(-2.4,-1.7)
const DOOR := Vector2(2.65,-2.4)

static func build(game: Node3D, root: Node3D) -> void:
	var concrete := Color("#4d5054")
	var timber := Color("#755340")
	var iron := Color("#596160")
	var palette: Array[Color] = [Color("#64827c"),Color("#88584d"),Color("#a38b5a"),Color("#50677e"),Color("#a89b82")]
	make(game,root,Vector3(0,Y-0.16,0),Vector3(8,0.32,7),concrete,true)
	make(game,root,Vector3(0,Y+3.2,0),Vector3(8,0.3,7),concrete,true)
	for d in [-1.0,1.0]:
		make(game,root,Vector3(4*d,Y+1.5,0),Vector3(0.3,3.3,7),concrete,true)
		make(game,root,Vector3(0,Y+1.5,3.5*d),Vector3(8,3.3,0.3),concrete,true)
	make(game,root,Vector3(-2.7,Y+0.37,1.7),Vector3(1.25,0.34,2.2),timber,true)
	make(game,root,Vector3(-2.7,Y+0.57,1.7),Vector3(1.15,0.13,2.05),Color("#567078"),false)
	make(game,root,Vector3(-2.7,Y+0.67,2.35),Vector3(0.8,0.15,0.45),Color("#b8a38c"),false)
	make(game,root,Vector3(-2.5,Y+1.07,-2.75),Vector3(2.0,2.1,0.22),timber,false)
	for shelf in range(3):
		var level := Y+0.37+shelf*0.62
		make(game,root,Vector3(-2.4,level,-2.54),Vector3(2.12,0.12,0.64),timber,true)
		for i in range(12):
			var size := 0.24+float((i*13+shelf*7)%19)/100.0
			make(game,root,Vector3(-3.34+i*0.164,level+size*0.5+0.06,-2.49),Vector3(0.12,size,0.29),palette[(i+shelf)%palette.size()],false)
	make(game,root,Vector3(1.6,Y+0.24,1.65),Vector3(1.1,0.48,0.8),timber,true)
	for i in range(4):
		make(game,root,Vector3(1.17+i*0.27,Y+0.63,1.65),Vector3(0.19,0.3,0.19),palette[i],false)
	make(game,root,Vector3(DOOR.x,Y+1.04,-3.30),Vector3(1.28,2.07,0.16),iron,true)
	make(game,root,Vector3(DOOR.x-0.43,Y+1.05,-3.17),Vector3(0.17,0.07,0.13),Color("#c5ad76"),false)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-1.2,Y+2.68,0.1)
	lamp.light_color = Color("#ffbd75")
	lamp.light_energy = 2.0
	lamp.omni_range = 8.8
	root.add_child(lamp)
	var marker := OmniLight3D.new()
	marker.position = Vector3(DOOR.x,Y+2.35,-2.9)
	marker.light_color = Color("#88bcc0")
	marker.light_energy = 0.7
	marker.omni_range = 3.0
	root.add_child(marker)

static func make(game: Node3D,root: Node3D,at: Vector3,size: Vector3,color: Color,solid: bool) -> void:
	var object: MeshInstance3D = game.block(root,at,size,color)
	if solid:
		object.create_trimesh_collision()
