extends SceneTree
const Survey = preload("res://expedition/wind_survey.gd")
const Ledger = preload("res://expedition/survey_ledger.gd")
const State = preload("res://state.gd")
const DT := 1.0/60.0
var game: Node3D
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",why)

func settle(n: int) -> void:
	for i in range(n):
		await physics_frame

func start(seed: int) -> void:
	if is_instance_valid(game):
		root.remove_child(game)
		game.queue_free()
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.state.start(seed)
	game.state.world().position=[-8.4,game.ground(-8.4,-6.7)+0.09,-6.7]
	game.load_world()
	await settle(30)

var timed := false

func walk(at: Vector2) -> bool:
	for i in range(400):
		await physics_frame
		var p := Vector2(game.player.position.x,game.player.position.z)
		if p.distance_to(at)<0.55:
			return true
		game.step_traversal((at-p).normalized(),false,false,false,DT)
		if timed:
			game.task_elapsed += DT
	return false

func trace(points: Array) -> bool:
	for p: Vector2 in points:
		if not await walk(p):
			printerr("Unable to reach ",p," from ",game.player.position)
			return false
	return true

func record() -> Dictionary:
	return Ledger.record(game.state)

func use() -> void:
	game.handle_key(KEY_E)

func run() -> void:
	check(Survey.phase(6.9)==0 and Survey.phase(7.0)==1 and Survey.phase(9.95)==1 and Survey.phase(10.0)==2 and Survey.phase(13.6)==0,"three-second warning precedes the gust")
	for seed in [54321,28,117018]:
		await start(seed)
		var start_y: float = game.ground(Survey.STATION.x,Survey.STATION.y)
		check(game.field_survey.target_action(Vector3(Survey.STATION.x,start_y-2.0,Survey.STATION.y))=="","no station access underground")
		check(await walk(Survey.STATION),"native walk to station for seed %d" % seed)
		use()
		check(record().started and game.hud.survey_line.text.contains("ridge"),"Interact opens clear route choices")
		var before: int = game.state.count("water")
		check(await trace(Survey.SAFE_TRACE.slice(1,4)),"native walk follows outward ridge on seed %d" % seed)
		use()
		check(record().route=="ridge" and not record().line,"ridge records without spending resources")
		check(await trace(Survey.SAFE_TRACE.slice(4)),"ridge reaches the physical gauge on seed %d" % seed)
		use()
		check(record().read and not record().returned,"gauge records reading but does not grant reward remotely")
		var back: Array = Survey.SAFE_TRACE.duplicate()
		back.reverse()
		check(await trace(back.slice(1)),"native walk returns to station on seed %d" % seed)
		use()
		check(record().returned and game.state.count("water")==before+1 and game.state.health==100,"safe return unlocks cistern and grants once at full health")
		use()
		check(game.state.count("water")==before+1,"repeat station use does not duplicate water")

	await start(54321)
	var natural_at := game.field_survey.point(Survey.CUT) as Vector3
	game.field_survey.hazard_grace = 0.0
	check(game.field_survey.wind_force(natural_at,11.0,0.6).length()>2.0 and not record().started,"gust is a world hazard before the survey starts")
	check(await walk(Survey.STATION),"timed-shortcut run reaches station")
	use()
	check(await trace([Survey.HANDLINE]),"line-free runner reaches the trailhead")
	game.task_elapsed=14.0
	timed=true
	check(await trace(Survey.WIND_TRACE.slice(1,3)) and game.state.health==100,"native player times calm shortcut without crafting or taking damage")
	timed=false
	use()
	check(record().route=="wind" and not record().line,"timing gives same valid bearing without material costs")
	game.state.world().buildings.axe=true
	var anchor := Vector2i(Survey.GAUGE)
	var ground_y: int = floori(game.ground(anchor.x,anchor.y))
	check(game.state.carve(Vector3i(anchor.x,ground_y,anchor.y),false)==0 and not game.state.edit(anchor.x,anchor.y,false),"survey gauge support protected from both legacy and volume edits")
	check(game.state.carve(Vector3i(-12,floori(game.ground(-12,0)),0),false)>0,"ordinary terrain outside the narrow anchor stays editable")

	await start(54321)
	check(await walk(Survey.STATION),"second run reaches station")
	use()
	check(await trace([Survey.HANDLINE]),"native walk to exposed handline")
	use()
	check(not record().line and game.message.contains("2 wood"),"optional handline reports exact materials instead of blocking route")
	game.state.add("wood",2)
	game.state.add("fiber",1)
	use()
	check(record().line and game.field_survey.line_view.visible and game.state.count("wood")==0 and game.state.count("fiber")==0,"rigged handline has world mesh and spends actual stock once")
	use()
	check(record().line and game.state.count("wood")==0,"rechecking equipment never charges again")
	game.state.tick=10
	check(await trace(Survey.WIND_TRACE.slice(1,3)),"native character crosses exposed corridor during gust with line")
	use()
	check(record().route=="wind" and game.state.health==100,"protected cut reaches valid bearing and avoids harm")
	var wind_at := game.field_survey.point(Survey.CUT) as Vector3
	var calm := game.field_survey.wind_force(wind_at,8.0,1.0) as Vector2
	var protected := game.field_survey.wind_force(wind_at,11.0,1.0) as Vector2
	check(calm.is_zero_approx() and protected.length()<0.42,"warning never harms; handline reduces gust force")
	record().line=false
	var exposed := game.field_survey.wind_force(wind_at,11.0,1.0) as Vector2
	check(exposed.length()>2.0 and game.state.health==89,"standing in gust without line causes real displacement load and damage")
	game.field_survey.wind_force(wind_at,11.1,1.0)
	check(game.state.health==89,"one gust cannot charge damage repeatedly")
	var shelter := game.field_survey.point(Survey.RIDGE) as Vector3
	check(game.field_survey.wind_force(shelter,11.2,1.0).is_zero_approx(),"ridge outside the exposed zone remains unaffected")

	game.state.tick=0
	record().line=true
	check(await trace(Survey.WIND_TRACE.slice(3)),"native faster route reaches same gauge")
	use()
	var back: Array = Survey.WIND_TRACE.duplicate()
	back.reverse()
	back.append(Survey.STATION)
	check(await trace(back.slice(1)),"native faster route returns to same station")
	use()
	check(record().returned,"both routes finish the same survey")
	var saved := State.new()
	var snap: Dictionary = JSON.parse_string(JSON.stringify(game.state.snapshot()))
	check(saved.restore(snap) and Ledger.record(saved).returned and Ledger.record(saved).line and Ledger.record(saved).route=="wind","checkpoint readback preserves paid line, route, and claimed reward")
	var inventory: int = saved.count("water")
	check(Ledger.act(saved,"water").contains("collecting") and saved.count("water")==inventory,"reload cannot bypass cistern cooldown")
	saved.advance(Ledger.REFILL_TICKS)
	check(Ledger.act(saved,"water").contains("collected") and saved.count("water")==inventory+1,"only earned time enables subsequent refill")
	var invalid: Dictionary = snap.duplicate(true)
	invalid.worlds.overworld.field_survey.read=false
	check(not saved.restore(invalid),"impossible mission state rejected by validator")
	invalid = snap.duplicate(true)
	invalid.worlds.overworld.field_survey.next_water=9999
	check(not saved.restore(invalid),"unbounded checkpoint cooldown rejected")
	var old: Dictionary = snap.duplicate(true)
	old.worlds.overworld.erase("field_survey")
	check(saved.restore(old) and not Ledger.record(saved).started,"old-compatible save constructs empty optional survey")
	saved.world().buildings.beacon=true
	check(saved.cross() and Ledger.act(saved,"return")=="" and saved.cross(),"opposite world cannot mutate the field survey")
	print("WILDHAVEN WIND SURVEY: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

