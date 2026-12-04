extends Node3D
## Optional fixed restoration above the ground path. All deck visuals share real geometry dimensions.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const Build=preload("res://construction/build_ledger.gd")
const State=preload("res://state.gd")
const RECORD:="headland_span_installed"
const COST:={"wood":4,"fiber":1}
const AX:=32.3
const BX:=38.3
const WEST:=28.75
const EAST:=43.25
const Z:=4.0
const WIDTH:=1.88
# Existing lower route coordinates from the native traversal fixture.
const LOWER_ENTRY:=Vector2(33.12,6.95)
const LOWER_EXIT:=Vector2(40.8,6.95)
var game: Node3D
var live:=false
var height:=0.0
var west_y:=0.0
var east_y:=0.0
var status: Label3D
var hanger: Node3D
var floor_body: StaticBody3D

func base(x: float,z: float) -> float:
	var ix:=floori(x)
	var iz:=floori(z)
	var u:=x-ix
	var v:=z-iz
	var a: float=game.state.baseline(ix,iz,"overworld")
	var b: float=game.state.baseline(ix+1,iz,"overworld")
	var c: float=game.state.baseline(ix,iz+1,"overworld")
	var d: float=game.state.baseline(ix+1,iz+1,"overworld")
	return a+u*(b-a)+v*(c-a) if u+v<=1.0 else d+(1.0-u)*(c-d)+(1.0-v)*(b-d)

func setup(host: Node3D) -> void:
	game=host
	name="ShoreFootbridge"
	west_y=base(WEST,Z)-.10
	east_y=base(EAST,Z)-.10
	height=maxf(west_y,east_y)+.96
	for x in range(32,40):
		for z in range(3,6):
			height=maxf(height,base(x,z)+1.21)
	if height-west_y>2.13 or height-east_y>3.50:
		return
	for r: Dictionary in Build.existing(game.state).values():
		var o:=Build.origin(r)
		if o.x>=WEST-1.65 and o.x<=EAST+1.65 and absf(o.z-Z)<2.55:
			return
	var checkpoint: Array=game.state.world().position
	if not installed() and float(checkpoint[0])>WEST+.45 and float(checkpoint[0])<EAST-.45 and absf(float(checkpoint[2])-Z)<1.17:
		return
	live=true
	var banks:=Solid.body(self,"StoneApproaches")
	slope(banks,WEST,AX,west_y,height)
	slope(banks,BX,EAST,height,east_y)
	for x in [AX-.52,BX+.52]:
		var soil: float=minf(base(x,Z)-.3,height-.65)
		piece(banks,Vector3(x,(height+soil)*.5-.19,Z),Vector3(.63,height-soil-.38,1.60),"#4b5f61")
		for side: float in [-1.,1.]:
			piece(banks,Vector3(x,height+.47,Z+side*.85),Vector3(.24,.93,.27),"#5b6d69")
			Art.box(banks,Vector3(x,height+.96,Z+side*.85),Vector3(.28,.05,.31),"#d7ab74")
	status=Label3D.new()
	add_child(status)
	status.position=Vector3(AX-.69,height+1.42,Z+.93)
	status.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	status.font_size=36
	status.outline_size=8
	status.pixel_size=.0045
	status.modulate=Color("#f4deb6")
	status.visibility_range_end=13.0
	hanger=Node3D.new()
	hanger.name="SpanPreview"
	add_child(hanger)
	var mt:=StandardMaterial3D.new()
	mt.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.albedo_color=Color(.37,.72,.66,.23)
	var ghost:=Art.box(hanger,Vector3((AX+BX)*.5,height-.10,Z),Vector3(BX-AX,.19,WIDTH),"#66a799")
	ghost.material_override=mt
	ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side: float in [-1.,1.]:
		var rail:=Art.box(hanger,Vector3((AX+BX)*.5,height+.45,Z+side*.88),Vector3(BX-AX,.035,.045),"#66a799")
		rail.material_override=mt
		rail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if installed():
		build_deck()
	update_sign()

func slope(body: StaticBody3D,a: float,b: float,ya: float,yb: float) -> void:
	var angle:=atan2(yb-ya,b-a)
	var dims:=Vector3(Vector2(b-a,yb-ya).length()+.04,.25,WIDTH)
	var center:=Vector3((a+b)*.5,(ya+yb)*.5,Z)-Vector3(-sin(angle),cos(angle),0)*.125
	var c:=Solid.box(body,center,dims)
	c.rotation.z=angle
	var m:=Art.box(body,center,dims,"#647d75")
	m.rotation.z=angle
	for k in range(1,8):
		var f:=k/8.0
		var strip:=Art.box(body,Vector3(lerpf(a,b,f),lerpf(ya,yb,f)+.009,Z),Vector3(.036,.02,WIDTH*.92),"#a4a78a")
		strip.rotation.z=angle

func piece(body: StaticBody3D,at: Vector3,dimensions: Vector3,tint: String) -> void:
	Solid.box(body,at,dimensions)
	Art.box(body,at,dimensions,tint)

func installed() -> bool:
	return game.state.world().removed.get(RECORD,0)==State.MAX_SAFE_TICK+1

func in_range(feet: Vector3) -> bool:
	return live and absf(feet.y-height)<.62 and absf(feet.z-Z)<1.12 and feet.x>AX-1.60 and feet.x<AX-.04

# Session-only bearing. Do not send a player already taking the detour back uphill.
static func lower_route_target(here:Vector2) -> Dictionary:
	if here.x<AX-.6 or here.x>=BX or here.y<Z+1.55 or here.y>9.4:
		return {}
	var at:Vector2=LOWER_ENTRY if here.x<LOWER_ENTRY.x-.45 else LOWER_EXIT
	return {"title":"Lower trail • far bank","at":at}

func prompt(pad: bool) -> String:
	if installed():
		return "Footbridge open  |  Walk across"
	return "%s  ·  Lay bridge  |  4 wood + 1 fiber" % ("X" if pad else "Right click / E")

func update_sign() -> void:
	status.text="LANTERN CROSSING" if installed() else "SPAN OUT  /  LOWER PATH OPEN"

func repair(feet: Vector3) -> String:
	if not in_range(feet) or installed():
		return ""
	# An active construction or terrain edit cannot race this restoration.
	if game.terrain_job!=null:
		return "Wait for the ground work to finish."
	if not game.state.spend(COST):
		return "Bridge needs 4 wood + 1 fiber. The lower path is free."
	game.state.world().removed[RECORD]=State.MAX_SAFE_TICK+1
	build_deck()
	update_sign()
	return "Bridge built  ·  4 wood and 1 fiber used. Walk across."

func _process(_delta: float) -> void:
	if live and is_instance_valid(hanger):
		hanger.visible=not installed() and not game.shell.visible and in_range(game.player.position)

func build_deck() -> void:
	if is_instance_valid(floor_body):
		return
	floor_body=Solid.body(self,"RepairedSpanDeck")
	Solid.box(floor_body,Vector3((AX+BX)*.5,height-.102,Z),Vector3(BX-AX+.036,.204,WIDTH))
	var finishes:=["#b78051","#956341","#a97548","#bd9161"]
	for k in range(18):
		var x:=lerpf(AX,BX,(k+.5)/18.0)
		Art.box(floor_body,Vector3(x,height-.10,Z),Vector3((BX-AX)/18.-.014,.20,WIDTH),finishes[k%4])
	for side: float in [-1.,1.]:
		for x: float in [AX+.33,(AX+BX)*.5,BX-.33]:
			Art.box(floor_body,Vector3(x,height+.34,Z+side*.85),Vector3(.14,.75,.14),"#594c3c")
		piece(floor_body,Vector3((AX+BX)*.5,height+.52,Z+side*.85),Vector3(BX-AX,.125,.13),"#8c6949")

