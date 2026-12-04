extends Node3D
## A fixed non-weapon viewing station and an optional coastline discovery.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const Build=preload("res://construction/build_ledger.gd")
const OBS:=Vector2(41.0,12.5)
const ENTRY:=Vector2(69.0,12.5)
const SAMPLE:=Vector2(54.0,10.0)
const SAMPLE_ID:=14
const DRIFT:=Vector2(-.52,-.64)
const SHELTER_ROUTE:=[Vector2(44,8),Vector2(50,7.3),Vector2(54,8.2),Vector2(59,8.7),Vector2(66,10)]
const WIND_ROUTE:=[Vector2(44,12.5),Vector2(48,12.5),Vector2(52,12.5),Vector2(59,12.5),Vector2(66,12.5)]
var game: Node3D
var scope: Camera3D
var ribbons: Array[Node3D]=[]
var distant: Vector3
var ridge_signal: Label3D

static func compatible(state: RefCounted) -> bool:
	for spot: Vector2 in [OBS,ENTRY,SAMPLE]:
		if state.baseline(roundi(spot.x),roundi(spot.y),"overworld")<.44:
			return false
	var p: Array=state.world().position
	var saved:=Vector2(float(p[0]),float(p[2]))
	for new_solid: Vector2 in [OBS+Vector2(.44,0),ENTRY+Vector2(0,-1.29),ENTRY+Vector2(0,1.29),SAMPLE]:
		if new_solid.distance_to(saved)<(.48 if new_solid.x<45.0 else .94):
			return false
	for r: Dictionary in Build.existing(state).values():
		var center:=Build.origin(r)
		for spot: Vector2 in [OBS,ENTRY,SAMPLE]:
			if spot.distance_to(Vector2(center.x,center.z))<3.1:
				return false
	return true

func ground(spot: Vector2) -> Vector3:
	return Vector3(spot.x,game.ground(spot.x,spot.y),spot.y)

func setup(host: Node3D) -> void:
	game=host
	name="QuartzLookout"
	var stand:=ground(OBS)+Vector3(.44,0,0)
	var bracket:=Solid.body(self,"EyeStand")
	beam(bracket,stand+Vector3.UP*.36,Vector3(.42,.72,.56),"#536f68")
	for a: float in [-1.,1.]:
		Art.tube(self,stand+Vector3(0,.08,a*.33),stand+Vector3.UP*1.44,.033,"#876146")
	Art.tube(self,stand+Vector3(0,1.44,0),stand+Vector3(0,1.98,0),.044,"#c19c66")
	Art.tube(self,stand+Vector3(-.23,1.98,0),stand+Vector3(.29,1.98,0),.114,"#705e43")
	Art.tube(self,stand+Vector3(.265,1.98,0),stand+Vector3(.315,1.98,0),.132,"#5faaa1")
	place_sign("SHORE LOOKOUT",stand+Vector3(0,1.31,-.67),Color("#e0c891"))
	route_post(Vector2(43.1,8.85),"LOWER PATH","SHELTERED","#a0dfc9")
	route_post(Vector2(43.9,13.42),"RIDGE PATH","EXPOSED TO WIND","#f3c588")
	for point: Vector2 in SHELTER_ROUTE:
		marker(point+Vector2(0,.83),"#69a892",false)
	for point: Vector2 in WIND_ROUTE:
		marker(point-Vector2(0,.85),"#c49252",true)
	marker(SAMPLE+Vector2(0,1.24),"#b4dad2",false)

	var wall:=Solid.body(self,"WeatheredInlet")
	var base:=ground(ENTRY)
	# Two staggered slates shelter a real open corridor. The central opening has no gate.
	for side: float in [-1.,1.]:
		var wall_z:=ENTRY.y+side*1.29
		var at:=Vector2(ENTRY.x,wall_z)
		var y:float=game.ground(at.x,at.y)
		beam(wall,Vector3(at.x,y+.82,at.y),Vector3(1.28,1.72,1.49),"#58646c")
		beam(wall,Vector3(at.x+.62,y+.33,at.y+side*.35),Vector3(1.46,.77,1.55),"#465759")
		Art.box(wall,Vector3(at.x-.66,y+1.25,at.y-side*.49),Vector3(.06,.22,.34),"#c8a870")
	var y: float=maxf(game.ground(ENTRY.x,ENTRY.y-1.29),game.ground(ENTRY.x,ENTRY.y+1.29))
	beam(wall,Vector3(ENTRY.x,y+1.95,ENTRY.y),Vector3(1.32,.28,3.92),"#647777")
	Art.box(wall,base+Vector3(-.685,1.88,0),Vector3(.064,.13,.68),"#7cc3b4")
	var history:=ground(ENTRY+Vector2(1.36,.88))
	Art.box(self,history+Vector3.UP*.42,Vector3(.64,.77,.49),"#696f61")
	for k in range(5):
		Art.box(self,history+Vector3(-.327,.45+sin(k*1.27)*.055,-.19+k*.084),Vector3(.026,.028,.10),"#d2b78b")
	distant=base+Vector3(0,1.27,0)
	scope=Camera3D.new()
	scope.name="ShoreOpticalCamera"
	add_child(scope)
	scope.global_position=stand+Vector3(.39,1.98,0)
	scope.look_at(distant)
	scope.near=.08
	scope.far=170.

func beam(body: StaticBody3D,p: Vector3,d: Vector3,tone: String) -> void:
	Solid.box(body,p,d)
	Art.box(body,p,d,tone)

func place_sign(value: String,p: Vector3,tone: Color) -> void:
	var tip:=Label3D.new()
	tip.text=value
	tip.position=p
	tip.modulate=tone
	tip.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tip.pixel_size=.0045
	tip.font_size=32
	tip.outline_size=7
	tip.visibility_range_end=11.
	add_child(tip)

func route_post(spot: Vector2, title: String, detail: String, tone: String) -> void:
	var base:=ground(spot)
	var frame:=base+Vector3.UP*1.12
	Art.tube(self,base,frame,.058,"#605447")
	Art.box(self,frame,Vector3(.14,.52,1.53),"#253c36")
	Art.box(self,frame+Vector3(-.074,.21,0),Vector3(.025,.046,1.43),tone)
	place_sign(title,frame+Vector3(-.13,.05,0),Color(tone))
	var note:=Label3D.new()
	note.text=detail
	note.position=frame+Vector3(-.13,-.118,0)
	note.modulate=Color("#e1e0c9")
	note.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	note.pixel_size=.003
	note.font_size=29
	note.outline_size=7
	note.visibility_range_end=11.
	add_child(note)
	if title=="RIDGE PATH": ridge_signal=note

func marker(p: Vector2,tone: String, flag: bool) -> void:
	var a:=ground(p)
	Art.tube(self,a,a+Vector3.UP*.80,.043,"#61736b")
	if not flag:
		Art.box(self,a+Vector3.UP*.79,Vector3(.21,.093,.19),tone)
		return
	var pivot:=Node3D.new()
	add_child(pivot)
	pivot.position=a+Vector3.UP*.80
	Art.box(pivot,Vector3(.15,0,0),Vector3(.29,.20,.027),tone)
	ribbons.append(pivot)

# Ribbon meshes extend along local +X. Align to the actual horizontal drift.
static func ribbon_heading() -> float:
	return atan2(-DRIFT.y,DRIFT.x)

func signal_wind(time: float) -> void:
	var strength:float=phase(time)
	var reduced:bool=bool(game.prefs.values.reduced_motion)
	for r in ribbons:
		# Weak wind droops, strong wind straightens; reduced motion removes flutter.
		r.rotation.y=ribbon_heading()+(0.0 if reduced else sin(time*3.1)*(.05+.11*strength))
		r.rotation.z=lerpf(-.83,-.10,strength)+(0.0 if reduced else sin(time*4.3)*(.035+.075*strength))
	if is_instance_valid(ridge_signal):
		var value:String="STRONG WIND / EXPOSED" if strength>=.55 else "LIGHT WIND / EXPOSED"
		if ridge_signal.text!=value: ridge_signal.text=value
		ridge_signal.modulate=Color("#f3c588") if strength>=.55 else Color("#e1e0c9")

func phase(time: float) -> float:
	return smoothstep(.39,.89,sin(time*.77)*.5+.5)

static func exposed(feet:Vector3) -> bool:
	return feet.x>=44.0 and feet.x<=58.0 and feet.z>=11.27 and feet.z<=13.64

func breeze(feet: Vector3,time: float) -> Vector2:
	if not exposed(feet): return Vector2.ZERO
	return DRIFT*phase(time)

func wind_reading(feet:Vector3,time:float) -> String:
	# No prediction beyond the existing local drift model.
	if feet.x<43.0 or feet.x>59.0 or feet.z<6.5 or feet.z>14.5: return ""
	if exposed(feet):
		return "Ridge · wind pushes sideways. Take the lower trail for shelter." if phase(time)>=.55 else "Ridge · light wind. Watch the ribbons for stronger wind."
	return "Lower trail · outside the ridge's wind drift." if feet.z<11.27 else ""

func near(p: Vector2,at: Vector3,limit: float) -> bool:
	return Vector2(at.x,at.z).distance_to(p)<limit and absf(at.y-game.ground(p.x,p.y))<1.18

func at_observation(feet: Vector3) -> bool:
	return near(OBS,feet,1.42)

func at_marker(feet: Vector3) -> bool:
	return near(ENTRY+Vector2(1.36,.88),feet,1.17)

func view(zoom: bool) -> void:
	scope.fov=23.0 if zoom else 61.0
	scope.make_current()

