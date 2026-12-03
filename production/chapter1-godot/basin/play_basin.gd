extends Node3D
const Ledger=preload("res://basin/water_ledger.gd")
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const Motor=preload("res://physics/player_motion.gd")
const Avatar=preload("res://presentation/anfa.gd")
const Bindings=preload("res://presentation/input_bindings.gd")
const Recovery=preload("res://presentation/boom_recovery.gd")
const Landmarks=preload("res://basin/route_landmarks.gd")
const GroundInk=preload("res://basin/bank_ink.gdshader")
const Rainworks=preload("res://basin/rainworks.gd")
const Pattern := {
	"cut0":[-5.0,-4.6,0.02],"cut1":[-5.0,-.85,-.18],"cut2":[-5.0,3.15,0.02],
	"seal":[-6.40,2.63,.02],"pump0":[5.0,-4.05,.02],"pump1":[5.0,2.72,.02],"pump2":[5.0,5.25,.02],
	"source":[0.0,-9.7,.02],"tank":[-.15,4.55,.02],"harvest":[-.45,6.85,.02],
	"overlook":[.15,-14.5,.02],"sign":[-.15,10.2,.02],
	"rain_key":[3.38,-12.55,.02],"rain_valve":[-6.89,6.81,.02]
}
const CAPTIONS := {"cut0":"Open the spring plug","cut1":"Clear the middle plug","cut2":"Open the orchard plug",
	"seal":"Line the leaking joint (2 wood, 2 stone)","pump0":"Fit intake (3 wood, 2 stone)",
	"pump1":"Build high span (2 wood, 1 stone)","pump2":"Connect outlet (1 wood, 1 stone)",
	"source":"Draw up to two spring units","tank":"Pour bucket into orchard tank","harvest":"Pack orchard fruit",
	"overlook":"Scout beyond the inlet","sign":"Read the wet stone marks",
	"rain_key":"Recover the notched brass handle","rain_valve":"Inspect the old rainworks"}
const START := Vector3(.25,.08,12.05)
var saves:=preload("res://basin/pilot_save.gd").new()
var book:=Ledger.new()
var move:=Motor.new()
var recover:=Recovery.new()
var player: CharacterBody3D
var avatar: Node3D
var yaw: Node3D
var pitch: Node3D
var boom: SpringArm3D
var probe: Node3D
var camera: Camera3D
var world: Node3D
var water: MeshInstance3D
var cistern: MeshInstance3D
var waterline: Node3D
var watermat: ShaderMaterial
var plugs: Array[Node3D]=[]
var plug_bodies: Array[StaticBody3D]=[]
var bridges: Node3D
var bridge_body: StaticBody3D
var pump_model: Node3D
var rotor: Node3D
var pipe: Node3D
var segments: Array[Node3D]=[]
var leak: Node3D
var liner: Node3D
var orchard: Node3D
var orchard_sprouts: Node3D
var dry_tree: Node3D
var tags: Dictionary={}
var main_label: Label
var detail: Label
var action_label: Label
var action_box: PanelContainer
var feedback: Label
var controls: Label
var elapsed:=0.0
var landmarks: Node3D
var rainworks: Node3D
var show_survey:=false
var notice_clock:=0.0

var paused:=false
var lock:=false
var pad:=false

var last_clock:=-1
var last_tide:=0.0
var pump_body: StaticBody3D

func _ready() -> void:
	get_window().title="WILDHAVEN - Tidal Basin v20 Rainworks"
	saves.stem="user://wildhaven-tidal-basin-v20"
	Bindings.install()
	apply_lighting()
	make_world()
	make_player()
	make_ui()
	refresh_basin()
	message("Anfa • The orchard is dry.",6.0)
	
func apply_lighting() -> void:
	var e:=Environment.new()
	e.background_mode=Environment.BG_SKY
	var sky:=Sky.new()
	var painted:=ShaderMaterial.new()
	painted.shader=preload("res://presentation/first_light_sky.gdshader")
	sky.sky_material=painted
	e.sky=sky
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#b9c9d7")
	e.ambient_light_energy=.59
	e.fog_enabled=true
	e.fog_density=.006
	e.fog_sky_affect=.09
	e.fog_light_color=Color("#b3c8ba")
	var w:=WorldEnvironment.new()
	w.environment=e
	add_child(w)
	var sunlight:=DirectionalLight3D.new()
	sunlight.rotation_degrees=Vector3(-36,-56,0)
	sunlight.light_color=Color("#ffce9f")
	sunlight.light_energy=1.22
	sunlight.shadow_enabled=true
	add_child(sunlight)

func solid(id: String,at: Vector3,size: Vector3,tint: String) -> StaticBody3D:
	var mesh:=Art.box(world,at,size,tint)
	if id in ["NorthBank","SouthBank","TidalBed","LowWestFord","EastFootpath","BasaltRim"]:
		var grain:=ShaderMaterial.new()
		grain.shader=GroundInk
		grain.set_shader_parameter("tone",Color(tint))
		grain.set_shader_parameter("salt",1.0 if id in ["TidalBed","LowWestFord"] else 0.0)
		mesh.material_override=grain
	var b:=Solid.body(world,id)
	Solid.box(b,at,size)
	return b

func edge(at: Vector3,size: Vector3,col: String) -> void:
	Art.box(world,at,size,col)
	
func target(id: String) -> Vector3:
	var p: Array=Pattern[id]
	return Vector3(p[0],p[2],p[1])

func label_at(p: Vector3,copy: String,tone: Color,limit: float=22.0) -> Label3D:
	var l:=Label3D.new()
	l.position=p
	l.text=copy
	l.font_size=31
	l.outline_size=8
	l.pixel_size=.0051
	l.modulate=tone
	l.visibility_range_end=limit
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	world.add_child(l)
	return l

func marker(site: String,copy: String,color: Color) -> void:
	var p:=target(site)+Vector3(.60,0,.12)
	edge(p+Vector3.UP*.09,Vector3(.45,.17,.32),"#51565a")
	Art.tube(world,p+Vector3.UP*.11,p+Vector3.UP*.78,.033,"#8b7352")
	Art.box(world,p+Vector3.UP*.78,Vector3(.21,.12,.065),color.to_html())
	tags[site]=label_at(p+Vector3.UP*1.12,copy,color,13.0)

func pool(root: Node3D,p: Vector3,size: Vector2,mat: Material) -> MeshInstance3D:
	var mesh:=PlaneMesh.new()
	mesh.size=size
	return Art.attach(root,mesh,p,Vector3.ONE,mat)

func make_world() -> void:
	world=Node3D.new()
	add_child(world)
	solid("NorthBank",Vector3(0,-.40,-9.525),Vector3(29,.80,15.05),"#596c57")
	solid("SouthBank",Vector3(0,-.40,11.30),Vector3(29,.80,18.60),"#746e60")
	solid("TidalBed",Vector3(0,-.73,0),Vector3(29,.50,4.05),"#555a60")
	solid("LowWestFord",Vector3(-5,-.43,0),Vector3(2.30,.40,4.40),"#72746b")
	solid("EastFootpath",Vector3(10.3,-.23,0),Vector3(2.04,.89,4.60),"#8c8870")
	for x in [-14.2,14.2]:
		solid("BasaltRim",Vector3(x,.40,-.1),Vector3(.61,1.30,28.5),"#515c63")
	var rim_z:=south_rim()
	for z in [-16.66,rim_z]:
		solid("EndRim",Vector3(0,.38,z),Vector3(28.4,.42,.62),"#616459")
	for n in range(12):
		var z:=1.2+n*.98
		var x:=8.05+sin(n*.18)*.82
		Art.sphere(world,Vector3(x,.041,z),Vector3(.27,.084,.22),"#bdae8d",true)
	# Broad silhouettes outside the small playable basin; camera does not stare into a void.
	for i in range(6):
		var h:=5.0+4.1*sin(i*2.2+.62)
		Art.sphere(world,Vector3(-26.0+i*10.2,-.8,-29.0-2.0*sin(i)),Vector3(18.5,h+8.0,13.3),["#4f6d6b","#5f7975","#647f78"][i%3],true).rotation.y=i*.45
	var bay:=StandardMaterial3D.new()
	bay.albedo_color=Color("#486970")
	bay.roughness=.42
	var sea:=pool(world,Vector3(0,-1.42,-12),Vector2(112,97),bay)
	sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side: float in [-1.0,1.0]:
		for i in range(25):
			var x:=side*(9.2+3.8*absf(sin(i*.83)))
			var z:=i*1.53-17.0
			if absf(z)<2.85:
				continue
			var h:=.43+.26*absf(sin(i*2.0))
			var p:=Vector3(x,0,z)
			Art.sphere(world,p+Vector3.UP*.12,Vector3(h*1.37,.31,h),"#597266",true)
			if i%4==0:
				Art.sphere(world,p+Vector3.UP*.94,Vector3(1.78,2.15,1.6),"#596867",true).rotation.y=i*.37
	for n in range(24):
		var x:=-11.9+n*1.01
		if absf(x+5)<1.64 or absf(x-5)<1.55 or absf(x-10.1)<1.24:
			continue
		for j in range(3):
			var root:=Vector3(x+j*.11,0.,(1.94+.12*j)*(1.0 if n%2==0 else -1.0))
			Art.tube(world,root,root+Vector3(.085*float(j-1),.35+.095*sin(n*.9+j),.07),.012,"#92926b")
	for x in [-13.0,13.1]:
		for i in range(7):
			var z:=i*4.25-13.3
			if absf(z)<2.5:
				continue
			Art.sphere(world,Vector3(x,.77,z),Vector3(1.6,2.05,1.50),"#5c696b",true).rotation.y=i*.81
	for n in range(6):
		var p:=Vector3(-10.7+sin(n*2.6)*1.19,0.,-12.9+n*1.3)
		Art.tube(world,p,p+Vector3(.15,2.60,0),.15,"#715946")
		Art.sphere(world,p+Vector3(.15,2.65,0),Vector3(1.8,2.5,1.77),"#456d59",true)
	# Three sculpted basalt spillway markers read as a single landmark, not collectible clutter.
	for i in range(3):
		var x: float=[-3.1,.2,3.4][i]
		var h: float=[2.65,3.15,2.30][i]
		solid("OverlookStone",Vector3(x,h*.5,-15.7),Vector3(1.55,h,1.65),"#737377")
		edge(Vector3(x,.76,-14.84),Vector3(1.56,.052,.025),"#d0ac74")
		label_at(Vector3(x,2.5+(i%2)*.18,-14.84),"",Color.WHITE)
	var post:=Art.tube(world,Vector3(0,0,-10.9),Vector3(0,1.37,-10.9),.17,"#73958a")
	post.rotation.y=.29
	Art.emissive(world,Vector3(0,1.40,-10.9),Vector3(.58,.035,.46),Color("#579eab"))
	solid("OrchardCistern",Vector3(-.15,.23,3.66),Vector3(1.48,.46,1.14),"#505d64")
	var tray:=StandardMaterial3D.new()
	tray.albedo_color=Color("#61bed7")
	tray.roughness=.26
	cistern=pool(world,Vector3(-.15,.46,3.66),Vector2(1.26,.90),tray)
	orchard=Node3D.new()
	orchard_sprouts=Node3D.new()
	world.add_child(orchard_sprouts)
	dry_tree=Node3D.new()
	world.add_child(orchard)
	world.add_child(dry_tree)
	for n in range(4):
		var x:=-2.5+n*1.56
		var base:=Vector3(x,0,7.82)
		Art.box(world,base+Vector3(0,.09,0),Vector3(1.02,.18,1.60),"#524336")
		Art.tube(world,base,base+Vector3(.06,1.21,0),.055,"#74604d")
		for branch in [-1.0,1.0]:
			Art.tube(world,base+Vector3(.02,.68,0),base+Vector3(branch*.46,1.42,.11),.028,"#806147")
			Art.tube(dry_tree,base+Vector3(branch*.26,1.14,.06),base+Vector3(branch*.51,1.36,-.17),.014,"#977e55")
			for i in range(3):
				var leaf:=Art.sphere(orchard_sprouts,base+Vector3(branch*(.13+i*.11),.82+i*.15,.07),Vector3(.25,.16,.19),"#70946a",true)
				leaf.rotation.z=branch*.40
			Art.sphere(orchard,base+Vector3(branch*.30,1.25,.04),Vector3(.77,.73,.76),"#487c53",true)
		Art.sphere(orchard,base+Vector3(0,1.48,-.11),Vector3(.74,.67,.66),"#659568",true)
		for j in range(3):
			var a:=j*TAU/3.0+n
			Art.sphere(orchard,base+Vector3(cos(a)*.37,1.08,sin(a)*.34),Vector3(.13,.14,.13),"#d89c5a")
	watermat=ShaderMaterial.new()
	watermat.shader=preload("res://basin/tidal_surface.gdshader")
	water=pool(world,Vector3(0,-.35,0),Vector2(28.0,3.96),watermat)
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stream:=StandardMaterial3D.new()
	stream.albedo_color=Color("#7ccee0")
	stream.roughness=.24
	waterline=Node3D.new()
	world.add_child(waterline)
	pool(waterline,Vector3(-5,.055,-4.4),Vector2(.51,4.65),stream)
	pool(waterline,Vector3(-5,-.16,-.02),Vector2(.51,4.2),stream)
	pool(waterline,Vector3(-5,.055,2.85),Vector2(.51,1.90),stream)
	pool(waterline,Vector3(-2.81,.054,3.68),Vector2(4.22,.50),stream)
	for id in range(3):
		var p:=target("cut%d"%id)
		var group:=Node3D.new()
		group.name="Cut_%d"%id
		world.add_child(group)
		var gate:=Solid.body(group,"DriftPlug")
		var obstruction:=p+Vector3(0,.25,-.36)
		Art.box(group,obstruction,Vector3(1.42,.55,.37),"#838071").rotation.z=.05
		Solid.box(gate,obstruction,Vector3(1.42,.55,.37))
		plugs.append(group)
		plug_bodies.append(gate)
		var flow:=Node3D.new()
		world.add_child(flow)
		Art.box(flow,p+Vector3(0,.045,-.36),Vector3(.63,.082,1.84),"#3f6e73")
		for x in [-.38,.38]:
			Art.box(flow,p+Vector3(x,.12,-.36),Vector3(.10,.20,1.89),"#88785d")
		segments.append(flow)
	liner=Node3D.new()
	world.add_child(liner)
	for x in [-.37,.37]:
		Art.box(liner,Vector3(-5+x,.07,-.19),Vector3(.16,.15,2.96),"#697c80")
	leak=Node3D.new()
	world.add_child(leak)
	pool(leak,Vector3(-5.84,.04,1.70),Vector2(1.21,2.08),stream)
	pump_model=Node3D.new()
	world.add_child(pump_model)
	var motor:=Vector3(5.4,.57,-4.65)
	Art.box(pump_model,motor,Vector3(.82,1.14,.72),"#467876")
	pump_body=Solid.body(pump_model,"WindPumpIntake")
	Solid.box(pump_body,motor,Vector3(.82,1.14,.72))
	Art.tube(pump_model,motor,motor+Vector3.UP*1.57,.063,"#806b53")
	rotor=Node3D.new()
	rotor.position=motor+Vector3.UP*1.51+Vector3.BACK*.18
	pump_model.add_child(rotor)
	for i in range(4):
		var side:=Vector3(cos(i*PI*.5),sin(i*PI*.5),0)
		Art.tube(rotor,Vector3.ZERO,side*.73,.055,"#c5a16e")
	bridges=Node3D.new()
	world.add_child(bridges)
	bridge_body=Solid.body(bridges,"HighPumpSpan")
	Solid.box(bridge_body,Vector3(5,.051,0),Vector3(2.08,.30,4.72))
	for i in range(9):
		Art.box(bridges,Vector3(5,.024,-2.17+i*.53),Vector3(2.08,.27,.51),"#ae885f")
	pipe=Node3D.new()
	world.add_child(pipe)
	Art.tube(pipe,Vector3(5.81,.43,-4.7),Vector3(5.81,.43,4.93),.072,"#6fadb0",.38)
	Art.tube(pipe,Vector3(5.81,.43,4.93),Vector3(.05,.56,3.74),.072,"#6fadb0",.38)
	solid("WetStoneBriefing",Vector3(-.87,.27,9.73),Vector3(.60,.56,.66),"#5a6965")
	for n in range(3):
		Art.box(world,Vector3(-.87,.13+n*.14,10.066),Vector3(.44,.023,.018),"#b99e69").rotation.z=.03*n
	label_at(Vector3(-.87,.90,9.74),"TIDE MARKS",Color("#d2d7bf"),12.0)
	var jade:=Color("#b9e6d4")
	var amber:=Color("#f6cf93")
	marker("cut0","SPRING PLUG",jade)
	marker("cut1","LOW FORD",jade)
	marker("cut2","ORCHARD INLET",jade)
	marker("seal","SEEP JOINT",Color("#eaaa78"))
	marker("pump0","WIND INTAKE",amber)
	marker("pump1","HIGH BYPASS",amber)
	marker("pump2","OUTLET",amber)
	marker("source","FRESH SPRING",jade)
	marker("tank","ORCHARD TANK",jade)
	marker("harvest","ORCHARD",amber)
	label_at(Vector3(.1,1.55,-14.9),"OVERLOOK",Color("#f5deab"),14.0)
	frame_coast()
	landmarks=Landmarks.new()
	world.add_child(landmarks)
	rainworks=Rainworks.new()
	world.add_child(rainworks)

func frame_coast() -> void:
	# Off-route silhouettes frame the working basin without adding invisible walls.
	var forest:=Node3D.new()
	forest.name="CedarEdges"
	world.add_child(forest)
	for point: Vector3 in [Vector3(-4.55,0,10.47),Vector3(-9.66,0,9.73),Vector3(-10.21,0,6.38),Vector3(12.30,0,-4.44),Vector3(12.75,0,-8.80),Vector3(-10.04,0,-5.6)]:
		var h:=3.1+.73*absf(sin(point.x+point.z))
		var trunk:=Solid.body(forest,"WeatheredCedar")
		Solid.box(trunk,point+Vector3.UP*h*.33,Vector3(.24,h*.66,.25))
		Art.tube(forest,point,point+Vector3(.39,h*.97,0),.13,"#594e49")
		for layer in range(4):
			var t:=float(layer)/3.0
			var drift:=Vector3(t*.59,(.46+t*.45)*h,sin(t*4.0)*.26)
			var r:=lerpf(1.54,.72,t)
			var canopy:=Art.sphere(forest,point+drift,Vector3(r*1.23,r*.90,r),["#3c6260","#47736b","#547e6d","#7d9876"][layer],true)
			canopy.rotation.z=.17+t*.20
		for i in range(3):
			var rock:=Art.sphere(forest,point+Vector3(.35*sin(i*3.0),.17,.46*cos(i*2.0)),Vector3(.46,.38,.71),"#6d7461",true)
			rock.rotation.y=i*.71
	for side: float in [-1.0,1.0]:
		for i in range(19):
			var z:=-13.0+float(i)*1.52
			if absf(z)<2.56:
				continue
			var x:=side*(12.5+.31*sin(i*2.04))
			var p:=Vector3(x,.13,z)
			var tuft:=Art.sphere(forest,p,Vector3(.54,.39,.57),"#536b64" if i%3 else "#a29b70",true)
			tuft.rotation.y=i*.31
			for j in range(3):
				var root:=p+Vector3(.09*j,-.13,0)
				Art.tube(forest,root,root+Vector3(.16+j*.055,.31+.08*j,.11),.013,"#b3a77b")
	# Far ruined sea wall: strong negative-space window beyond the climb, not a usable gate.
	for side: float in [-1.0,1.0]:
		var lean:=Art.box(forest,Vector3(2.75*side,2.06,-19.2),Vector3(1.75,5.12,2.0),"#566b6a")
		lean.rotation.z=side*.08
		for layer in range(3):
			Art.box(forest,Vector3(2.76*side,.22+float(layer)*1.16,-18.05),Vector3(1.48,.115,.21),"#877c62")
		var buttress:=Art.sphere(forest,Vector3(4.38*side,.79,-19.1),Vector3(3.0,3.28,2.21),"#667d75",true)
		buttress.rotation.y=.3*side
	var crown:=Art.box(forest,Vector3(-.12,4.59,-19.18),Vector3(7.24,.79,2.04),"#526360")
	crown.rotation.z=.033
	Art.box(forest,Vector3(-.19,5.10,-19.19),Vector3(7.50,.31,2.15),"#788673")
	for i in range(7):
		var x:=-6.4+2.2*i
		var p:=Vector3(x,-.24,-22.0)
		Art.sphere(forest,p,Vector3(3.40,2.36+(i%3)*.32,2.25),"#496762",true)

func south_rim() -> float:
	return 20.30

func initial_position() -> Vector3:
	return START

func look_multiplier() -> float:
	return 1.0

func movement_deadzone() -> float:
	return .16

func camera_deadzone() -> float:
	return .14

func drive_player(direction: Vector2,sprint: bool,held: bool,dt: float,pace: float,push: Vector2) -> void:
	move.simulate(player,direction,sprint,held,dt,pace,push)

func pose_player(dt: float,v: Vector3) -> void:
	avatar.animate(dt,Vector2(v.x,v.z).length()/Motor.RUN,player.is_on_floor(),false)

func make_player() -> void:
	player=CharacterBody3D.new()
	player.collision_layer=2
	player.collision_mask=1
	player.position=initial_position()
	add_child(player)
	move.configure(player)
	var s:=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.31
	capsule.height=1.72
	s.position.y=.86
	s.shape=capsule
	player.add_child(s)
	avatar=Avatar.new()
	player.add_child(avatar)
	yaw=Node3D.new()
	yaw.position.y=1.50
	player.add_child(yaw)
	pitch=Node3D.new()
	pitch.position.x=.58
	pitch.rotation.x=-.23
	yaw.add_child(pitch)
	boom=SpringArm3D.new()
	boom.spring_length=5.32
	boom.collision_mask=1
	boom.margin=.12
	var radius:=SphereShape3D.new()
	radius.radius=.15
	boom.shape=radius
	boom.add_excluded_object(player.get_rid())
	pitch.add_child(boom)
	probe=Node3D.new()
	boom.add_child(probe)
	camera=Camera3D.new()
	camera.fov=62.0
	pitch.add_child(camera)
	camera.make_current()

func tag(parent: Control,copy: String,font: int,col: Color) -> Label:
	var l:=Label.new()
	l.text=copy
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",col)
	parent.add_child(l)
	return l

func panel(parent: Control,anchor: Vector4,rect: Vector4) -> PanelContainer:
	var p:=PanelContainer.new()
	parent.add_child(p)
	p.anchor_left=anchor.x
	p.anchor_top=anchor.y
	p.anchor_right=anchor.z
	p.anchor_bottom=anchor.w
	p.offset_left=rect.x
	p.offset_top=rect.y
	p.offset_right=rect.z
	p.offset_bottom=rect.w
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#16242ce8")
	style.border_color=Color("#687c76")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,12)
	p.add_theme_stylebox_override("panel",style)
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return p

func make_ui() -> void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var page:=Control.new()
	layer.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var box:=panel(page,Vector4.ZERO,Vector4(24,24,475,109))
	var stack:=VBoxContainer.new()
	box.add_child(stack)
	tag(stack,"W I L D H A V E N    /    T I D A L  B A S I N",14,Color("#8ad5b7"))
	stack.add_theme_constant_override("separation",6)
	main_label=tag(stack,"",24,Color("#f4eee0"))
	detail=tag(stack,"",14,Color("#c8d6ce"))
	feedback=tag(stack,"",14,Color("#efd8a9"))
	feedback.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	feedback.custom_minimum_size.x=405
	feedback.hide()
	action_box=panel(page,Vector4(.5,.5,.5,.5),Vector4(-202,102,202,146))
	action_label=tag(action_box,"",17,Color("#f5eddf"))
	action_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	action_box.hide()
	var base:=panel(page,Vector4(1,1,1,1),Vector4(-444,-70,-25,-24))
	controls=tag(base,"WASD / Left stick Move  •  E / X Use  •  Esc Pause  •  F2 Retry",13,Color("#dedcce"))
	controls.text="Move  WASD  /  Use  E or X  /  Readings  F3 or Y  /  Pause  Esc"
	controls.tooltip_text="F2 restarts. F5 saves this pilot only; F9 loads it. No campaign files are used."

func available(id: String) -> bool:
	var s:=book.s
	match id:
		"rain_key":
			return not s.rain_key
		"cut0","cut1","cut2":
			return s.cuts==int(id.right(1))
		"pump0","pump1","pump2":
			return s.pump==int(id.right(1))
		"seal":
			return s.cuts==3 and not s.lined
		"tank":
			return s.carry>0
		"source":
			return s.carry<2
		"harvest":
			return not s.harvest
		"overlook":
			return not s.scouted
	return true

func near_action() -> String:
	var best:=""
	var range_limit:=1.45
	for id: String in Pattern:
		if not available(id):
			continue
		var p:=target(id)
		if absf(p.y-player.position.y)>.95:
			continue
		var dist:=Vector2(p.x-player.position.x,p.z-player.position.z).length()
		if dist>=range_limit:
			continue
		var ray:=PhysicsRayQueryParameters3D.create(player.position+Vector3.UP*1.0,p+Vector3.UP*.77,1)
		if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		range_limit=dist
		best=id
	return best

func message(copy: String,duration: float=7.0) -> void:
	feedback.text=copy
	feedback.show()
	notice_clock=duration

func use(id: String) -> void:
	if id=="sign":
		message("Pale cairns mark a dry route. Three brass notches link the hillside rain valve to a repair shelf across the inlet.",10.0)
	elif id!="":
		message(book.act(id,last_tide))
		update_model()

func update_model() -> void:
	var s:=book.s
	rainworks.sync(s.rain,s.rain_key,s.rain_open,book.rain_flow)
	for i in range(3):
		plugs[i].visible=s.cuts<=i
		plug_bodies[i].collision_layer=1 if plugs[i].visible else 0
		segments[i].visible=s.cuts>i
	bridges.visible=s.pump>=2
	bridge_body.collision_layer=1 if bridges.visible else 0
	pump_model.visible=s.pump>=1
	pump_body.collision_layer=1 if pump_model.visible else 0
	pipe.visible=s.pump>=3
	liner.visible=s.lined
	orchard.visible=s.spent>=Ledger.TARGET
	orchard_sprouts.visible=s.spent>=3 and not orchard.visible
	dry_tree.visible=not orchard.visible and not orchard_sprouts.visible
	cistern.visible=s.tank>0
	cistern.position.y=.40+float(s.tank)*.012
	for id in tags:
		var close: bool=player.position.distance_squared_to(target(id))<36.0
		tags[id].visible=close and available(id) and (id!="seal" or s.leak>0 or last_tide>Ledger.FORD_CUTOFF)
	main_label.text=("Overlook reached" if s.scouted else ("Take fruit to the overlook" if s.harvest else ("Pack the orchard fruit" if s.spent>=Ledger.TARGET else "Revive the orchard")))
	var warning: String="   •   West joint leaking" if leak.visible else ""
	var status: String="Fruit packed" if s.harvest else ("Orchard %d/%d" % [s.spent,Ledger.TARGET])
	detail.text="%s%s" % [status,warning]
	if show_survey:
		var tide_name: String="Ford covered" if last_tide>Ledger.FORD_CUTOFF else "Ford exposed"
		var wind_name: String="Wind" if Ledger.wind(s.clock) else "Lull"
		detail.text+="\n%s / %s\nWood %d  •  Stone %d  •  Bucket %d/2\nSpring %d  •  Tank %d/7  •  Spilled %d" % [tide_name,wind_name,s.wood,s.stone,s.carry,s.spring,s.tank,s.leak]
		detail.text+="\nHill reserve %d/8" % s.rain

func depth_at(p: Vector3,t: float) -> float:
	if absf(p.z)>1.96 or absf(p.x)>13.7:
		return 0.0
	return maxf(0.0,t-p.y)

func _process(delta: float) -> void:
	if is_instance_valid(probe):
		camera.position.z=recover.step(maxf(0.0,probe.position.z),delta)

func _physics_process(dt: float) -> void:
	if paused or lock:
		return
	notice_clock=maxf(0.0,notice_clock-dt)
	if notice_clock==0.0:
		feedback.hide()
	var m:=Input.get_vector("wild_left","wild_right","wild_forward","wild_back",movement_deadzone())
	var view:=Bindings.look_curve(Input.get_vector("wild_look_left","wild_look_right","wild_look_up","wild_look_down",camera_deadzone()))
	if view.length_squared()>.0004:
		pad=true
		yaw.rotate_y(-view.x*dt*2.8*look_multiplier())
		pitch.rotation.x=clampf(pitch.rotation.x-view.y*dt*2.4*look_multiplier(),-1.05,.31)
	var h:=yaw.global_basis * Vector3(m.x,0,m.y)
	if h.length_squared()>.04:
		avatar.rotation.y=lerp_angle(avatar.rotation.y,atan2(-h.x,-h.z),1.0-exp(-19.0*dt))
	var surface: float=water.position.y
	var wet:=depth_at(player.position,surface)
	var traction:=lerpf(1.0,.48,clampf(wet/.20,0,1))
	var push:=Vector2(.37,0) if wet>.13 else Vector2.ZERO
	drive_player(Vector2(h.x,h.z),Input.is_action_pressed("wild_sprint") and wet<.07,Input.is_action_pressed("wild_jump"),dt,traction,push)
	pose_player(dt,player.get_real_velocity())
	if player.position.y < -3:
		player.position=initial_position()
		player.velocity=Vector3.ZERO
		move.reset()
	elapsed+=dt
	while elapsed>=1:
		elapsed-=1.0
		book.advance()
	tick_visual(float(book.s.clock)+elapsed,dt)
	for site in tags:
		tags[site].visible=player.position.distance_squared_to(target(site))<36.0 and available(site) and (site!="seal" or book.s.leak>0 or last_tide>Ledger.FORD_CUTOFF)
	var id:=near_action()
	action_box.visible=id!=""
	if id!="":
		var caption: String=caption_for(id)
		if id=="rain_valve" and book.s.rain_key:
			caption="Check empty reserve" if book.s.rain==0 else ("Close rain valve" if book.s.rain_open else "Open rain valve")
		action_label.text=("X  " if pad else "E  ")+caption

func refresh_basin() -> void:
	last_clock=-1
	tick_visual(float(book.s.clock)+elapsed,0.0)

func tick_visual(t: float,dt: float) -> void:
	last_tide=Ledger.tide(t)
	water.position.y=-.38+.43*last_tide
	watermat.set_shader_parameter("basin_time",t)
	watermat.set_shader_parameter("tide",last_tide)
	landmarks.sample(water.position.y,Ledger.wind(int(t)),last_tide>Ledger.FORD_CUTOFF,t)
	waterline.visible=book.s.mode=="gravity" and (book.s.lined or last_tide<=Ledger.FORD_CUTOFF) and book.s.spring>0
	leak.visible=book.s.mode=="gravity" and not book.s.lined and last_tide>Ledger.FORD_CUTOFF and book.s.spring>0
	if pump_model.visible and Ledger.wind(int(t)):
		rotor.rotate_z(dt*4.4)
	if last_clock!=int(t):
		last_clock=int(t)
		update_model()

func caption_for(id: String) -> String:
	return CAPTIONS[id]

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not lock and is_instance_valid(feedback):
		paused=true
		rainworks.pause_audio(true)
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		message("Paused while away. Esc resumes.")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		pad=false
		handle(event.physical_keycode if event.physical_keycode else event.keycode)
	if event is InputEventJoypadButton and event.pressed:
		pad=true
		handle(KEY_F3 if event.button_index==JOY_BUTTON_Y else Bindings.key_from_pad(event.button_index))
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not paused and DisplayServer.get_name()!="headless":
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and not paused:
		pad=false
		yaw.rotate_y(-event.relative.x*.003*look_multiplier())
		pitch.rotation.x=clampf(pitch.rotation.x-event.relative.y*.003*look_multiplier(),-1.05,.31)

func handle(key: int) -> void:
	if key==KEY_ESCAPE:
		paused=not paused
		rainworks.pause_audio(paused)
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
		message("Paused. Esc resumes." if paused else "Back at the basin.")
	elif key==KEY_F3:
		show_survey=not show_survey
		update_model()
	elif key==KEY_F2:
		book=Ledger.new()
		move.reset()
		player.position=initial_position()
		player.velocity=Vector3.ZERO
		elapsed=0.0
		paused=false
		rainworks.pause_audio(false)
		yaw.rotation.y=0
		pitch.rotation.x=-.23
		recover.reset()
		refresh_basin()
		message("New pilot run. Fresh water and construction stock reset.")
	elif key==KEY_F5 and not "--basin-qa" in OS.get_cmdline_user_args():
		message("Saved this basin only. The Chapter I save is unchanged." if saves.write(book) else "Checkpoint could not be verified; prior valid checkpoint is unchanged.")
	elif key==KEY_F9 and not "--basin-qa" in OS.get_cmdline_user_args():
		var candidate:=saves.latest()
		if not candidate.is_empty() and book.restore(candidate.world):
			elapsed=0.0
			player.position=START
			player.velocity=Vector3.ZERO
			move.reset()
			recover.reset()
			refresh_basin()
			message("Basin checkpoint restored at the orchard approach.")
		else:
			message("No valid basin checkpoint. Current basin is unchanged.")
	elif not paused and key==KEY_E:
		use(near_action())
	elif not paused and key==KEY_SPACE:
		move.request_jump()
