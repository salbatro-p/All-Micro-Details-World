extends RefCounted
const Art = preload("res://presentation/art.gd")
const Solid = preload("res://physics/world_solids.gd")
const Y := -15.0
const SPAWN := Vector3(0,Y+0.18,1.3)
const BOOKS := Vector2(-2.4,-1.7)
const DOOR := Vector2(2.65,-2.4)

static func build(game: Node3D, root: Node3D) -> void:
	var stone := "#343f49"
	var frame := "#202f37"
	var rust := "#725440"
	var paper := ["#74958d","#964f38","#a08a57","#4a657a","#ab9b80","#775669"]
	make(game,root,Vector3(0,Y-0.16,0),Vector3(8,0.32,7),stone)
	make(game,root,Vector3(0,Y+3.2,0),Vector3(8,0.3,7),"#29343b")
	for s in [-1.0,1.0]:
		make(game,root,Vector3(4*s,Y+1.5,0),Vector3(0.3,3.3,7),stone)
		make(game,root,Vector3(0,Y+1.5,3.5*s),Vector3(8,3.3,0.3),stone)
		for i in range(5):
			Art.box(root,Vector3(s*3.821,Y+1.54,-2.8+i*1.4),Vector3(0.09,2.65,1.31),"#3b4750")
			Art.box(root,Vector3(s*3.73,Y+2.91,-2.8+i*1.4),Vector3(0.27,0.28,0.19),frame,0.31)
	for x in range(5):
		for z in range(5):
			Art.box(root,Vector3(-3.18+x*1.59,Y+0.005,-2.8+z*1.4),Vector3(1.565,0.022,1.376),["#384246","#404b4c","#35424a"][(x*3+z*2)%3])
	for x in range(7):
		Art.box(root,Vector3(-3.38+x*1.11,Y+2.94,0),Vector3(0.095,0.31,6.66),frame,0.25)
	Art.tube(root,Vector3(-3.53,Y+2.56,-3.08),Vector3(3.57,Y+2.56,-3.08),0.122,"#6b5843",0.34)
	Art.tube(root,Vector3(3.57,Y+0.18,-3.08),Vector3(3.57,Y+2.56,-3.08),0.122,"#6b5843",0.34)
	for x in [-2.9,-0.98,1.20,3.35]:
		Art.tube(root,Vector3(x-0.045,Y+2.56,-3.08),Vector3(x+0.045,Y+2.56,-3.08),0.158,"#987451",0.57)
	for z in [-2.3,0.6,2.3]:
		Art.tube(root,Vector3(-3.56,Y+2.35,z),Vector3(-3.56,Y+2.35,z+0.82),0.057,"#586d6e",0.45)
	# Furniture footprints protect the dresser/books and furnishings above narrow trims.
	var blocking := Solid.body(root,"ShelterFurnishings")
	Solid.box(blocking,Vector3(-2.40,Y+1.08,-2.58),Vector3(2.12,2.16,0.66))
	Solid.box(blocking,Vector3(-2.67,Y+0.37,1.66),Vector3(1.27,0.74,2.21))
	Solid.box(blocking,Vector3(2.33,Y+0.34,1.82),Vector3(1.69,0.68,0.62))
	# Cabinet, books and low-grade provisions.
	Art.box(root,Vector3(-2.40,Y+1.09,-2.74),Vector3(2.14,2.17,0.19),"#463b32")
	for s in [-1.0,1.0]:
		Art.box(root,Vector3(-2.4+s*1.03,Y+1.06,-2.50),Vector3(0.12,2.12,0.61),rust)
	for shelf in range(4):
		var level := Y+0.19+shelf*0.54
		make(game,root,Vector3(-2.4,level,-2.54),Vector3(2.12,0.10,0.56),rust)
		Art.box(root,Vector3(-2.4,level,-2.235),Vector3(2.14,0.065,0.071),"#978060")
		for i in range(10):
			if (i+shelf*3)%8 == 0:
				continue
			var high := 0.23+float((i*13+shelf*7)%21)/100
			var pos := Vector3(-3.30+i*0.19,level+high*0.5+0.05,-2.48)
			var item := Art.box(root,pos,Vector3(0.146,high,0.29),paper[(i+shelf)%paper.size()])
			item.rotation.z = (i%4-1)*0.039
			Art.box(root,pos+Vector3(0,0.016,0.148),Vector3(0.104,0.019,0.012),"#b09667")
	# Bunk, rolled blanket, workbench, jars and conduit.
	make(game,root,Vector3(-2.67,Y+0.36,1.66),Vector3(1.31,0.24,2.26),frame)
	for i in range(3):
		Art.sphere(root,Vector3(-2.67,Y+0.51,0.95+i*0.36),Vector3(1.21,0.19,0.62),"#556e6d")
	Art.sphere(root,Vector3(-2.67,Y+0.615,2.39),Vector3(0.84,0.22,0.49),"#b39d80")
	make(game,root,Vector3(2.33,Y+0.65,1.82),Vector3(1.71,0.12,0.64),rust)
	for i in range(5):
		var pos := Vector3(1.67+i*0.28,Y+0.84,1.82+(i%2)*0.10)
		Art.sphere(root,pos,Vector3(0.21,0.27,0.21),paper[(i+2)%paper.size()])
		Art.tube(root,pos+Vector3(0,0.101,0),pos+Vector3(0,0.15,0),0.071,"#86734f",0.25)
	# Heavy bulkhead; gold/teal landmarks provide in-world navigation.
	make(game,root,Vector3(DOOR.x,Y+1.06,-3.27),Vector3(1.26,2.13,0.17),"#315351")
	for d in [-1.0,1.0]:
		Art.box(root,Vector3(DOOR.x+0.70*d,Y+1.06,-3.18),Vector3(0.18,2.20,0.27),"#273a3e",0.58)
	Art.box(root,Vector3(DOOR.x,Y+2.19,-3.18),Vector3(1.60,0.24,0.26),"#725d41",0.42)
	for rib in range(4):
		Art.box(root,Vector3(DOOR.x,Y+0.43+rib*0.39,-3.161),Vector3(1.14,0.033,0.05),"#71928b",0.45)
	Art.tube(root,Vector3(DOOR.x-0.41,Y+0.96,-3.08),Vector3(DOOR.x-0.20,Y+0.96,-3.08),0.032,"#b9975a",0.63)
	Art.emissive(root,Vector3(DOOR.x+0.24,Y+1.66,-3.146),Vector3(0.12,0.043,0.020),Color("#6ceac3"))
	Art.emissive(root,Vector3(-2.4,Y+2.29,-2.50),Vector3(1.30,0.037,0.079),Color("#e5ad60"))
	Art.emissive(root,Vector3(DOOR.x,Y+2.31,-3.13),Vector3(0.60,0.05,0.11),Color("#73bcbb"))
	light(root,Vector3(-2.30,Y+2.25,-2.06),Color("#ffad5b"),3.6,5.5,true)
	light(root,Vector3(2.50,Y+2.23,-2.19),Color("#6dbcc4"),2.4,5.5,true)
	light(root,Vector3(-0.45,Y+2.5,1.53),Color("#f4c396"),1.23,6.9,false)

static func light(root: Node3D,at: Vector3,tint: Color,power: float,radius: float,shadows: bool) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tint
	lamp.light_energy = power
	lamp.omni_range = radius
	lamp.shadow_enabled = shadows
	root.add_child(lamp)

static func make(game: Node3D,root: Node3D,at: Vector3,size: Vector3,tint: String) -> void:
	var object: MeshInstance3D = game.block(root,at,size,Color(tint))
	object.material_override = Art.surface(Color(tint),5.0,0.43)
	object.create_trimesh_collision()
