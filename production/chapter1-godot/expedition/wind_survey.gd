extends Node3D
## An optional authored field route. No campaign gates, human encounters, or new science unlocks.
const Store = preload("res://expedition/survey_ledger.gd")
const Calibration = preload("res://expedition/field_calibration.gd")
var calibration: Node3D
const Art = preload("res://presentation/art.gd")
const Solids = preload("res://physics/world_solids.gd")
const STATION := Vector2(-10,-7)
const HANDLINE := Vector2(-15,-8)
const RIDGE := Vector2(-22,-15)
const CUT := Vector2(-21,-8)
const GAUGE := Vector2(-29,-9)
const SAFE_TRACE := [STATION,Vector2(-14,-12),Vector2(-17.3,-14.3),RIDGE,Vector2(-25,-14.2),Vector2(-27.4,-11.8),GAUGE]
const WIND_TRACE := [HANDLINE,Vector2(-17,-8),CUT,Vector2(-25,-8.4),GAUGE]
const AMBER := Color("#c99045")
const TEAL := Color("#7bd0a8")
const PAPER := Color("#e9ddb6")
const CYCLE := 19.0
const WARNING := 7.0
const GUST := 10.0
const CLEAR := 13.5
var game: Node3D
var line_view: Node3D
var flag: Node3D
var water_cover: Node3D
var signal_label: Label3D
var ambient_signs: Array[Label3D] = []
var signs_quiet := false
var last_cycle_hit := -1
var exposed_for := 0.0
var hazard_grace := 1.2
var next_sound := -1
var sound: AudioStreamPlayer3D

func setup(host: Node3D) -> void:
	game = host
	name = "WindSurvey"
	var stand := point(STATION)+Vector3(0,0.0,-0.85)
	Art.box(self,stand+Vector3(0,0.66,0),Vector3(1.35,0.13,0.42),"#625044",0.47)
	Art.box(self,stand+Vector3(0,0.26,0),Vector3(1.10,0.55,0.34),"#3f514e",0.51)
	var base := Solids.body(self,"SurveyStation")
	Solids.box(base,stand+Vector3(0,0.32,0),Vector3(1.30,0.66,0.41))
	Art.emissive(self,stand+Vector3(0.33,0.77,0),Vector3(0.29,0.064,0.19),TEAL)
	label_sign(self,"FIELD STATION",stand+Vector3.UP*1.44,TEAL)

	for j in range(SAFE_TRACE.size()-1):
		var a: Vector2 = SAFE_TRACE[j]
		var b: Vector2 = SAFE_TRACE[j+1]
		var count := maxi(1,ceili(a.distance_to(b)/2.8))
		for i in range(count):
			var x := a.lerp(b,float(i)/float(count))
			var side := (b-a).normalized().orthogonal()*0.79
			stake(point(x+side),TEAL,false)
	for pos: Vector2 in WIND_TRACE:
		stake(point(pos+Vector2(0,0.78)),AMBER,true)
	pattern_sign(HANDLINE,"WIND CUT",AMBER)
	pattern_sign(RIDGE,"SHELTERED RIDGE",TEAL)

	flag = Node3D.new()
	add_child(flag)
	flag.position = point(HANDLINE+Vector2(0.2,0.9))+Vector3.UP*1.22
	Art.box(flag,Vector3(0.19,0,0),Vector3(0.40,0.28,0.038),"#b77b38",0.42)
	Art.tube(self,flag.position-Vector3.UP*1.23,flag.position+Vector3.UP*0.20,0.053,"#58706f",0.31)
	signal_label = label_sign(self,"WIND CLEAR",flag.position+Vector3.UP*0.48,PAPER)
	var tube := point(GAUGE)+Vector3(0,0.0,-0.85)
	Art.box(self,tube+Vector3.UP*0.23,Vector3(0.88,0.43,0.61),"#405758",0.52)
	Art.tube(self,tube+Vector3.UP*0.32,tube+Vector3.UP*1.52,0.15,"#9f9c77",0.22)
	Art.emissive(self,tube+Vector3.UP*0.93,Vector3(0.065,0.78,0.26),TEAL)
	var pedestal := Solids.body(self,"SurveyGauge")
	Solids.box(pedestal,tube+Vector3.UP*0.25,Vector3(0.82,0.48,0.57))
	label_sign(self,"GLASS GAUGE",tube+Vector3.UP*1.90,TEAL)

	line_view = Node3D.new()
	add_child(line_view)
	for i in range(6):
		var e := Vector2(-15.4-2.25*i,-7.42)
		var peg := point(e)
		Art.tube(line_view,peg,peg+Vector3.UP*0.82,0.055,"#817754",0.43)
		if i>0:
			beam(line_view,point(Vector2(e.x+2.25,e.y))+Vector3.UP*0.72,peg+Vector3.UP*0.72,0.029,"#d9bc76")
	water_cover = Node3D.new()
	add_child(water_cover)
	var cistern := point(STATION+Vector2(1.05,-0.7))
	Art.box(water_cover,cistern+Vector3.UP*0.22,Vector3(0.42,0.43,0.45),"#96a879",0.40)
	Art.emissive(water_cover,cistern+Vector3.UP*0.45,Vector3(0.32,0.023,0.34),Color("#48928a"))
	if DisplayServer.get_name()!="headless":
		sound=AudioStreamPlayer3D.new()
		sound.position=point(HANDLINE)+Vector3.UP*1.2
		sound.unit_size=12.0
		sound.max_distance=33.0
		sound.stream=warning_sound()
		add_child(sound)
	for child in get_children():
		if child is Label3D:
			ambient_signs.append(child)
	calibration=Calibration.new()
	add_child(calibration)
	calibration.setup(game,self)
	sync()

func point(p: Vector2) -> Vector3:
	return Vector3(p.x,game.ground(p.x,p.y),p.y)

func label_sign(root: Node3D,copy: String,p: Vector3,tone: Color) -> Label3D:
	var label := Label3D.new()
	label.position=p
	label.text=copy
	label.font_size=34
	label.outline_size=8
	label.modulate=tone
	label.pixel_size=0.0065
	label.visibility_range_end=32.0
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	return label

func pattern_sign(at: Vector2,copy: String,tone: Color) -> void:
	var p := point(at+Vector2(0,-0.93))
	stake(p,tone,true)
	label_sign(self,copy,p+Vector3.UP*1.12,tone)

func stake(p: Vector3,tone: Color,tall: bool) -> void:
	var h := 0.79 if tall else 0.32
	Art.tube(self,p,p+Vector3.UP*h,0.047,"#62584b",0.37)
	Art.emissive(self,p+Vector3.UP*(h-0.10),Vector3(0.10,0.15,0.10),tone)

func beam(root: Node3D,a: Vector3,b: Vector3,radius: float,color: String) -> void:
	Art.tube(root,a,b,radius,color,0.32)

func sync() -> void:
	if not is_instance_valid(line_view):
		return
	var d := Store.record(game.state)
	line_view.visible=d.line
	water_cover.visible=d.returned

func near(target: Vector2,feet: Vector3) -> bool:
	var distance := Vector2(feet.x,feet.z).distance_to(target)
	return distance<1.7 and absf(feet.y-point(target).y)<1.42

func target_action(feet: Vector3) -> String:
	if not is_instance_valid(game) or game.state.occupied!="overworld":
		return ""
	var d := Store.record(game.state)
	if near(STATION,feet):
		return "water" if d.returned else ("return" if d.read else ("brief" if d.started else "start"))
	if not d.started:
		return ""
	if near(HANDLINE,feet):
		return "line" if not d.line else "status"
	if not d.read and near(RIDGE,feet):
		return "ridge" if d.route!="ridge" else "bearing"
	if not d.read and near(CUT,feet):
		return "wind" if d.route!="wind" else "bearing"
	if not d.read and near(GAUGE,feet):
		return "read"
	return ""

func prompt(feet: Vector3) -> String:
	var planned: String=calibration.prompt(feet)
	if not planned.is_empty():
		return planned
	var action := target_action(feet)
	return str({"start":"Read field survey","brief":"Read route choices","line":"Rig handline (2 wood, 1 fiber)","status":"Check handline","ridge":"Record ridge bearing","wind":"Record Wind Cut bearing","bearing":"Check route bearing","read":"Read glass gauge","return":"Return readings to field station","water":"Check cistern"}.get(action,""))

func interact(feet: Vector3) -> String:
	var job: String=calibration.interact(feet)
	if not job.is_empty():
		return job
	var action := target_action(feet)
	if action=="brief":
		return "Teal: sheltered ridge. Amber: cross in a lull, rig a handline, or build a screen upwind."
	if action=="status":
		return "Handline is secure. Follow the amber posts to the glass gauge."
	if action=="bearing":
		return "Bearing already in the notebook. Follow the remaining stakes to the gauge."
	var msg := Store.act(game.state,action)
	sync()
	return msg

func objective(feet: Vector3) -> String:
	var current: String=calibration.objective(feet,float(game.state.tick)+game.task_elapsed)
	if not current.is_empty():
		return current
	var d := Store.record(game.state)
	if Vector2(feet.x,feet.z).distance_to(STATION)>27.0 or d.returned:
		return ""
	if not d.started:
		return "Optional: field survey at the teal station west of the refuge." if game.state.world().buildings.has("axe") or near(STATION,feet) else ""
	if d.read:
		return "Survey: take the gauge readings back to the field station."
	if d.route!="":
		return "Survey: follow your route to the glass gauge."
	return "Survey: teal sheltered ridge or amber Wind Cut."

static func phase(time: float) -> int:
	var t := fposmod(time,CYCLE)
	if t>=GUST and t<CLEAR:
		return 2
	if t>=WARNING and t<GUST:
		return 1
	return 0

func in_cut(feet: Vector3) -> bool:
	return feet.x<-16 and feet.x>-26.0 and absf(feet.z+8.0)<2.35 and absf(feet.y-point(Vector2(feet.x,feet.z)).y)<1.55

func screen_cover(feet: Vector3) -> bool:
	var upwind:=Vector3(-1.35,0.0,1.65).normalized()*2.25
	for height in [0.58,1.02]:
		var from: Vector3=feet+Vector3.UP*float(height)
		var q:=PhysicsRayQueryParameters3D.create(from,from+upwind,1)
		var hit:=get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() or hit.collider.get_meta("construction_kind","")!="wall":
			return false
	return true

func wind_force(feet: Vector3,time: float,dt: float) -> Vector2:
	calibration.update(feet,time,dt)
	var d := Store.record(game.state)
	var stage := phase(time)
	hazard_grace=maxf(0.0,hazard_grace-dt)
	if hazard_grace>0.0 or not in_cut(feet) or stage!=2:
		exposed_for=0.0
		return Vector2.ZERO
	if screen_cover(feet):
		exposed_for=0.0
		return Vector2(0.15,-0.12)
	if d.line:
		exposed_for=0.0
		return Vector2(0.30,-0.25)
	exposed_for += dt
	var sequence := floori(time/CYCLE)
	if exposed_for>=0.72 and last_cycle_hit!=sequence:
		last_cycle_hit=sequence
		game.state.health=maxi(0,game.state.health-11)
		game.hud.impact_feedback("Wind Cut  -11 HP")
	return Vector2(1.35,-1.65)

func tick_visual(time: float) -> void:
	calibration.animate(time)
	var quiet_signs: bool=calibration.mode!=""
	if signs_quiet!=quiet_signs:
		signs_quiet=quiet_signs
		for sign in ambient_signs:
			sign.visible=not signs_quiet
	var stage := phase(time)
	flag.rotation.z=sin(time*(4.8 if stage>0 else 1.4))*(0.52 if stage>0 else 0.13)
	flag.rotation.y=-0.75 if stage>0 else sin(time)*0.22
	var note: String = ["WIND CLEAR","GUST IN %ds" % ceili(GUST-fposmod(time,CYCLE)),"GUST | SHELTER OR LINE"][stage]
	if signal_label.text!=note:
		signal_label.text=note
	signal_label.modulate=[TEAL,AMBER,Color("#ffa36f")][stage]
	if is_instance_valid(sound) and stage==1 and next_sound!=floori(time/CYCLE):
		next_sound=floori(time/CYCLE)
		if not game.soundscape.muted and float(game.prefs.values.volume)>0.01:
			sound.volume_db=-11.0+linear_to_db(maxf(0.01,game.prefs.values.volume))
			sound.play()

static func warning_sound() -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(2800)
	for i in range(samples.size()):
		var t := float(i)/8000.0
		samples[i]=sin(t*TAU*(280.0+t*1150.0))*sin(PI*float(i)/samples.size())*0.36
	return preload("res://presentation/soundscape.gd").pcm(samples,false)

