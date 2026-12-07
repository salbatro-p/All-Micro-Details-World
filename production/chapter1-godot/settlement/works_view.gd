extends Node3D
## Visible fixed foundations and a state-derived typed circuit, no hidden duplicate machinery.
const Rules = preload("res://settlement/works_ledger.gd")
const Art = preload("res://presentation/art.gd")
const Solid = preload("res://physics/world_solids.gd")
var game: Node3D
var kit: Node3D
var blades: Node3D
var indicators: Node3D
var sprout: Node3D
var station_label: Label3D
var crop_signature:=-1
var rotor_speed := 0.0

func setup(host: Node3D) -> void:
	game=host
	name="FirstShoreWorks"
	var station:=point(Rules.STATION)+Vector3(0,0,-0.59)
	Art.box(self,station+Vector3.UP*0.53,Vector3(1.06,0.14,0.54),"#574941",0.37)
	Art.box(self,station+Vector3.UP*0.26,Vector3(0.88,0.52,0.47),"#3d5c5b",0.48)
	Art.emissive(self,station+Vector3.UP*0.625,Vector3(0.67,0.04,0.23),Color("#a8baa0"))
	var stand:=Solid.body(self,"WorksStation")
	Solid.box(stand,station+Vector3.UP*0.29,Vector3(1.02,0.59,0.54))
	station_label=label_at(station+Vector3.UP*.99,"WORKS",Color("#9bdcae"))
	for i in range(4):
		var p:=point(Rules.SITES[i+1])
		Art.box(self,p+Vector3.UP*0.035,Vector3(1.27,0.11,1.18),"#586c69",0.54)
		for side in [-1.0,1.0]:
			Art.box(self,p+Vector3(side*0.46,0.095,0),Vector3(0.045,0.022,0.81),"#94a679",0.1)
	refresh()

func point(p: Vector2) -> Vector3:
	return Vector3(p.x,game.ground(p.x,p.y),p.y)

func label_at(p: Vector3,caption: String,tone: Color) -> Label3D:
	var l:=Label3D.new()
	l.position=p
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size=26
	l.outline_size=5
	l.pixel_size=0.0045
	l.visibility_range_end=8.0
	l.modulate=tone
	l.text=caption
	add_child(l)
	return l

func p_for(key: String) -> Vector3:
	return point(Rules.SITES[Rules.MODULES.find(key)+1])

func refresh() -> void:
	if is_instance_valid(kit):
		remove_child(kit)
		kit.queue_free()
	kit=Node3D.new()
	add_child(kit)
	blades=null
	indicators=null
	sprout=null
	crop_signature=-1
	var e:=Rules.read(game.state)
	for key: String in e.get("built",{}):
		var at:=p_for(key)
		var wall:=Solid.body(kit,"Works_"+key)
		match key:
			"rotor":
				Art.tube(kit,at,at+Vector3.UP*2.07,0.105,"#635746",0.35)
				Solid.box(wall,at+Vector3.UP*0.92,Vector3(0.25,1.84,0.25))
				Art.sphere(kit,at+Vector3.UP*1.92,Vector3(0.43,0.33,0.39),"#768981",true)
				blades=Node3D.new()
				blades.position=at+Vector3(0,1.93,-0.25)
				kit.add_child(blades)
				for i in range(4):
					var arm:=Node3D.new()
					arm.rotation.z=TAU*float(i)/4.0
					blades.add_child(arm)
					Art.box(arm,Vector3(0,0.56,0),Vector3(0.195,0.96,0.065),"#d0b77d",0.25)
					Art.box(arm,Vector3(-0.09,0.71,0.014),Vector3(0.097,0.49,0.052),"#6d9b88",0.17)
			"accumulator":
				Art.box(kit,at+Vector3.UP*0.30,Vector3(0.79,0.66,0.64),"#435e63",0.46)
				Solid.box(wall,at+Vector3.UP*0.30,Vector3(0.79,0.66,0.64))
				for z in [-0.18,0.0,0.18]:
					Art.emissive(kit,at+Vector3(0.412,0.34,z),Vector3(0.026,0.20,0.058),Color("#99b779"))
			"pump":
				Art.tube(kit,at+Vector3(0,0.19,0),at+Vector3(0,0.77,0),0.34,"#506e71",0.58)
				Art.tube(kit,at+Vector3(-0.28,0.57,0.0),at+Vector3(0.44,0.57,0),0.095,"#b18b51",0.44)
				Solid.box(wall,at+Vector3.UP*0.34,Vector3(0.75,0.68,0.74))
				indicators=Node3D.new()
				kit.add_child(indicators)
				Art.emissive(indicators,at+Vector3.UP*0.80,Vector3(0.23,0.05,0.18),Color("#9bf2d1"))
			"bed":
				Art.box(kit,at+Vector3.UP*0.18,Vector3(1.15,0.36,0.94),"#69503d")
				Art.box(kit,at+Vector3.UP*0.38,Vector3(1.00,0.044,0.76),"#3a3830")
				Solid.box(wall,at+Vector3.UP*0.19,Vector3(1.15,0.38,0.94))
				sprout=Node3D.new()
				kit.add_child(sprout)
				for x in [-0.24,0.24]:
					for z in [-0.23,0.0,0.23]:
						Art.sphere(sprout,at+Vector3(x,0.54,z),Vector3(0.19,0.31,0.20),"#829b56",true)
	for edge: Array in Rules.links(e.get("buffered",false)):
		if not e.get("built",{}).has(edge[0]) or not e.get("built",{}).has(edge[1]):
			continue
		var a:=p_for(edge[0])+Vector3.UP*0.20
		var b:=p_for(edge[1])+Vector3.UP*0.20
		Art.tube(kit,a,b,0.048,"#6dbeb0" if edge[0]=="pump" else "#c4a568",0.49)
	update_world(0.0)

func update_world(dt: float) -> void:
	var e:=Rules.read(game.state)
	var active: bool=e.get("enabled",false)
	if is_instance_valid(blades):
		rotor_speed=move_toward(rotor_speed,(2.1 if game.state.tick%12>=4 else 0.68) if active else 0.05,dt*6.7)
		blades.rotate_z(dt*rotor_speed)
	if is_instance_valid(indicators):
		indicators.visible=active and e.get("source",0)>0
	if is_instance_valid(sprout):
		var stage: int=6 if int(e.get("produce",0))>0 else int(e.get("crop",0))
		if crop_signature!=stage:
			crop_signature=stage
			sprout.visible=stage>0
			var growth:=.22+.78*float(stage)/6.
			var base:=p_for("bed")
			# Scale leaves locally, keeping their bases near the soil rather than
			# scaling the grow bed, collider or the world origin.
			for leaf: Node3D in sprout.get_children():
				leaf.scale=Vector3(growth,growth,growth)
				leaf.position.y=base.y+.38+.16*growth
	if is_instance_valid(station_label):
		var caption: String="WORKS · HARVEST" if int(e.get("produce",0))>0 else ("WORKS · ACTIVE" if active else "WORKS")
		if station_label.text!=caption:
			station_label.text=caption

func near(feet: Vector3) -> bool:
	return Vector2(feet.x,feet.z).distance_to(Rules.STATION)<=1.66 and absf(feet.y-point(Rules.STATION).y)<1.30
