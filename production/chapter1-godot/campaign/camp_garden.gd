extends Node3D
## A visible camp interface over the existing farm counters. No new clock or save fields.
const Art=preload("res://presentation/art.gd")
const Nursery=preload("res://flora/beds.gd")
var nursery: Node3D
const SITE:=Vector2(2.0,2.43)
const ACCESS:=1.31
var game: Node3D
var soil_y: float
var produce: Node3D
var last_stage: int=-1
var growth_sign:Label3D

func setup(host: Node3D) -> void:
	game=host
	soil_y=game.ground(SITE.x,SITE.y)
	var at:=Vector3(SITE.x,soil_y,SITE.y)
	var bed:=Art.box(self,at+Vector3(0,.075,0),Vector3(1.08,.15,.82),"#5b493d")
	bed.name="BerryBed"
	for x: float in [-.54,.54]:
		Art.box(self,at+Vector3(x,.072,0),Vector3(.075,.14,.90),"#9b7958")
	for z: float in [-.45,.45]:
		Art.box(self,at+Vector3(0,.072,z),Vector3(1.11,.14,.075),"#9b7958")
	produce=Node3D.new()
	produce.name="BerryFoliage"
	add_child(produce)
	growth_sign=Label3D.new()
	growth_sign.name="CropStatus"
	growth_sign.position=at+Vector3(0,.82,-.48)
	growth_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	growth_sign.font_size=32
	growth_sign.outline_size=8
	growth_sign.pixel_size=.004
	growth_sign.visibility_range_end=4.0
	growth_sign.modulate=Color("#f1dfb9")
	add_child(growth_sign)
	nursery=Nursery.new()
	add_child(nursery)
	nursery.setup(game)
	refresh()

func near(feet: Vector3) -> bool:
	return Vector2(feet.x,feet.z).distance_to(SITE)<ACCESS and absf(feet.y-soil_y)<.91

static func crop_stage(farm:Dictionary) -> int:
	return 2 if int(farm.harvest)>0 else (1 if int(farm.seeds)>0 and int(farm.water)>0 else 0)

static func crop_status(farm:Dictionary,tick:int) -> String:
	match crop_stage(farm):
		2: return "%d BERRIES READY"%int(farm.harvest)
		1: return "GROWING · %ds"%(20-posmod(tick,20))
	return "EMPTY BED"

func refresh() -> void:
	if is_instance_valid(nursery): nursery.refresh()
	var farm: Dictionary=game.state.world().farm
	var stage:int=crop_stage(farm)
	var copy:String=crop_status(farm,game.state.tick)
	if growth_sign.text!=copy: growth_sign.text=copy
	growth_sign.modulate=Color("#b4e9ac") if stage==2 else Color("#f1dfb9")
	if stage==last_stage:
		return
	last_stage=stage
	for c in produce.get_children():
		produce.remove_child(c)
		c.queue_free()
	if stage==0:
		return
	var at:=Vector3(SITE.x,soil_y+.17,SITE.y)
	for x: float in [-.31,0,.31]:
		for z: float in [-.18,.18]:
			var center:=at+Vector3(x,0,z)
			var height:=.33 if stage==2 else .11
			Art.tube(produce,center,center+Vector3.UP*height,.023,"#608655")
			for turn in range(3):
				var angle:=turn*TAU/3.0+x*3.7+z
				var side:=Vector3(cos(angle),.45,sin(angle))
				Art.sphere(produce,center+side*height*.54+Vector3.UP*height*.65,Vector3(.17,.085,.14) if stage==2 else Vector3(.12,.045,.10),"#6f9558",true)
				if stage==2:
					Art.sphere(produce,center+side*.12+Vector3.UP*.20,Vector3(.069,.070,.067),"#c15e50",true)

static func collect(state: RefCounted) -> int:
	var farm: Dictionary=state.world().farm
	var n:=int(farm.harvest)
	if n>0:
		state.add("berries",n)
		farm.harvest=0
	return n

static func drink(state: RefCounted) -> bool:
	if state.water>=100 or not state.spend({"water":1}):
		return false
	state.water=mini(100,state.water+35)
	return true
