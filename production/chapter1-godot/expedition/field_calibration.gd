extends Node3D
## Optional instrument task. It certifies a player-built solution through native contact/rays.
const Art = preload("res://presentation/art.gd")
const Solid = preload("res://physics/world_solids.gd")
var post_bodies: Array[StaticBody3D] = []
const Ledger = preload("res://expedition/survey_ledger.gd")
const ELEVATED := Vector2(-14.0,-0.48)
const CUT_SAMPLE := Vector2(-17.40,-10.21)
const DURATION := 0.90
const ELEVATED_CLEARANCE := 0.44
var survey: Node3D
var game: Node3D
var flags: Node3D
var spinner: Node3D
var instrument_state: Label3D

var mode := ""
var seconds := 0.0

func setup(host: Node3D, owner_survey: Node3D) -> void:
	game=host
	survey=owner_survey
	name="CalibrationSites"
	flags=Node3D.new()
	add_child(flags)
	post("HIGH SIGHT",ELEVATED+Vector2(1.63,-0.1),Color("#a4e2d8"))
	post("WIND LEE",CUT_SAMPLE+Vector2(0.82,0.30),Color("#e8b878"))
	mark(Vector2(-14,0),Vector2(1.25,1.03),"#5c9b8b")
	mark(CUT_SAMPLE,Vector2(.48,.48),"#b48753")
	var foot: Vector3=survey.point(CUT_SAMPLE+Vector2(.82,.30))
	spinner=Node3D.new()
	spinner.position=foot+Vector3.UP*1.17
	flags.add_child(spinner)
	Art.tube(flags,foot+Vector3.UP*.99,spinner.position,0.021,"#aa885e",.35)
	for i in range(3):
		var tip := Vector3(cos(i*TAU/3.0),0,sin(i*TAU/3.0))*.28
		Art.tube(spinner,Vector3.ZERO,tip,0.014,"#849b9b",.45)
		Art.sphere(spinner,tip,Vector3(.13,.07,.105),"#dcb66c")
	instrument_state=survey.label_sign(flags,"CALIBRATION",foot+Vector3.UP*1.05,Color("#f2d4a1"))
	instrument_state.font_size=24
	instrument_state.visibility_range_end=9.0
	update_flags()

func mark(at: Vector2,extent: Vector2,tint: String) -> void:
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]:
			var p: Vector3=survey.point(at+Vector2(x*extent.x,z*extent.y))
			Art.box(flags,p+Vector3.UP*.028,Vector3(.23,.042,.13),tint,.38)

func post(title: String,at: Vector2,tint: Color) -> void:
	var foot: Vector3=survey.point(at)
	Art.box(flags,foot+Vector3.UP*.15,Vector3(.54,.32,.48),"#425851",.32)
	var body:=Solid.body(flags,"CalibrationMarker")
	Solid.box(body,foot+Vector3.UP*.15,Vector3(.54,.32,.48))
	Solid.trunk(body,foot+Vector3.UP*.22,foot+Vector3.UP*1.02,.042)
	post_bodies.append(body)
	Art.tube(flags,foot+Vector3.UP*.22,foot+Vector3.UP*1.02,.042,"#83604a")
	Art.tube(flags,foot+Vector3(-.17,.95,0),foot+Vector3(.17,.95,0),.027,"#c39968")
	Art.emissive(flags,foot+Vector3.UP*1.03,Vector3(.19,.10,.10),tint)
	survey.label_sign(flags,title,foot+Vector3.UP*1.38,tint)

func data() -> Dictionary:
	return Ledger.record(game.state).get("calibration",{})

func update_flags() -> void:
	flags.visible=not data().is_empty()
	for body in post_bodies:
		body.collision_layer=1 if flags.visible else 0

func near_site(feet: Vector3,at: Vector2,radius: float) -> bool:
	var horizontal := Vector2(feet.x,feet.z)
	return horizontal.distance_to(at)<=radius and absf(feet.y-game.ground(feet.x,feet.z))<2.50

func supported(feet: Vector3) -> bool:
	if not game.player.is_on_floor() or feet.y-game.ground(feet.x,feet.z)<ELEVATED_CLEARANCE:
		return false
	var ray:=PhysicsRayQueryParameters3D.create(feet+Vector3.UP*.18,feet-Vector3.UP*.22,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.collider.get_meta("construction_kind","") in ["ramp","deck"]

func animate(time: float) -> void:
	if not flags.visible:
		return
	var gust: bool=survey.phase(time)==2
	var t: float=fposmod(time,survey.CYCLE)
	var extra := clampf(t-survey.GUST,0.0,survey.CLEAR-survey.GUST)
	spinner.rotation.y=fposmod(time*1.5+(floorf(time/survey.CYCLE)*(survey.CLEAR-survey.GUST)+extra)*8.0,TAU)
	var copy := "SAMPLING" if mode=="screen" and gust else ("GUST" if gust else "STANDBY")
	if instrument_state.text!=copy:
		instrument_state.text=copy
		instrument_state.modulate=Color("#abf0d4") if copy=="SAMPLING" else Color("#f2d4a1")

func update(feet: Vector3,time: float,dt: float) -> void:
	if mode=="":
		return
	var target := ELEVATED if mode=="high" else CUT_SAMPLE
	var spread := 1.10 if mode=="high" else .79
	if not near_site(feet,target,spread):
		clear_sample("Sample cancelled: return to the marked site.")
		return
	if mode=="high":
		if not supported(feet):
			clear_sample("Sight lost: keep both feet on the raised ramp or deck.")
			return
	elif not survey.screen_cover(feet):
		clear_sample("Wind reading lost: put a solid timber screen upwind.")
		return
	elif survey.phase(time)!=2:
		# A calm reading is not evidence of working cover.
		seconds=0.0
		return
	seconds+=dt
	if seconds+0.00001>=DURATION:
		var d := data()
		d.method=mode
		var result := "High sight measured." if mode=="high" else "Windbreak measured through a real gust."
		clear_sample(result+" Return to the field station.")

func clear_sample(message: String) -> void:
	mode=""
	seconds=0.0
	game.set_message(message)

func action(feet: Vector3) -> String:
	var d:=data()
	if survey.near(survey.STATION,feet):
		if d.is_empty() and Ledger.record(game.state).returned and game.state.world().buildings.has("bench"):
			return "brief"
		if not d.is_empty() and d.method!="" and not d.filed:
			return "file"
	if d.is_empty() or d.method!="" or mode!="":
		return ""
	if near_site(feet,ELEVATED,1.10):
		return "high"
	if near_site(feet,CUT_SAMPLE,.79):
		return "screen"
	return ""

func prompt(feet: Vector3) -> String:
	return {"brief":"Take the field calibration job","file":"File calibration and collect offcuts","high":"Measure the elevated sightline","screen":"Arm the windbreak instrument"}.get(action(feet),"")

func interact(feet: Vector3) -> String:
	var selected:=action(feet)
	match selected:
		"brief":
			Ledger.record(game.state).calibration={"method":"","filed":false}
			update_flags()
			return "Calibrate HIGH SIGHT on a built ramp, or WIND LEE behind a built screen during a gust."
		"file":
			var d:=data()
			d.filed=true
			game.state.add("wood",2)
			game.state.add("fiber",2)
			return "Field calibration filed: "+("elevated sightline" if d.method=="high" else "sheltered wind reading")+". Recovered 2 wood and 2 fiber."
		"high":
			if not supported(feet):
				return "Build a ramp or supported deck here. Measure from its high end."
			mode=selected
			seconds=0.0
			return "Keep position while the sight settles."
		"screen":
			if not survey.screen_cover(feet):
				return "Build a screen upwind (toward the south-west). A handline steadies Anfa but not this instrument."
			mode=selected
			seconds=0.0
			return "Stay behind the screen until a gust passes the reading mark."
	return ""

func focus_title(feet: Vector3) -> String:
	if mode=="high":
		return "Measure the high sight"
	if mode=="screen":
		return "Test the windbreak"
	var d:=data()
	if not d.is_empty() and not d.filed and d.method!="" and Vector2(feet.x,feet.z).distance_to(survey.STATION)<21.0:
		return "File the calibration"
	return ""

func objective(feet: Vector3,time: float) -> String:
	var d:=data()
	if d.is_empty() or d.filed or Vector2(feet.x,feet.z).distance_to(survey.STATION)>21.0:
		return ""
	if d.method!="":
		return "Calibration: bring the recorded result back to the field station."
	if mode=="screen" and survey.phase(time)!=2:
		var period: float=fposmod(time,survey.CYCLE)
		return "Windbreak: next gust in %ds. Stay at WIND LEE." % ceili(fposmod(survey.GUST-period,survey.CYCLE))
	if mode!="":
		return "Instrument settling: %d%%" % roundi(100.0*clampf(seconds/DURATION,0.0,1.0))
	return "Calibration: build a ramp at HIGH SIGHT or shelter WIND LEE with a screen."
