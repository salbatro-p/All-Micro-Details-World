extends SceneTree
const Survey = preload("res://expedition/wind_survey.gd")
const Rules = preload("res://expedition/survey_ledger.gd")
const Data = preload("res://construction/build_ledger.gd")
const State = preload("res://state.gd")
const DT := 1.0/60.0
var game: Node3D
var total:=0
var errors:=0
var capture:=false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,text: String) -> void:
	total+=1
	if not ok:
		errors+=1
		printerr("FAIL: ",text)

func wait_steps(n: int) -> void:
	for i in range(n):
		await physics_frame

func pose(x: float,z: float,angle: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+.09,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=angle
	game.avatar.rotation.y=angle
	game.refresh_window()
	game.builder.refresh_window(true)
	await wait_steps(28)

func setup_run() -> void:
	if is_instance_valid(game):
		root.remove_child(game)
		game.queue_free()
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.state.world().buildings.merge({"axe":true,"bench":true})
	game.state.add("wood",8)
	game.state.add("fiber",3)
	game.state.add("stone",3)
	await pose(Survey.STATION.x,Survey.STATION.y,0.0)
	check(game.field_survey.calibration.prompt(game.player.position)=="","job does not skip the original expedition")
	check(game.field_survey.calibration.post_bodies[0].collision_layer==0,"hidden instruments do not leave invisible colliders")
	for action: String in ["start","ridge","read","return"]:
		Rules.act(game.state,action)
	game.field_survey.sync()
	game.handle_key(KEY_E)
	check(Rules.record(game.state).has("calibration") and game.field_survey.calibration.flags.visible,"field station opens the genuine post-Survey construction job")
	check(game.field_survey.calibration.post_bodies[0].collision_layer==1,"visible instrument post has a real collision body")

func snapshot() -> Dictionary:
	return JSON.parse_string(JSON.stringify(game.state.snapshot()))

func finish(method: String) -> void:
	var work: Dictionary=Rules.record(game.state).calibration
	print("CALIBRATION method expected=",method," actual=",work," position=",game.player.position," mode=",game.field_survey.calibration.mode," message=",game.message)
	check(work.method==method and not work.filed,"field reading is recorded; no remote turn-in")
	await pose(Survey.STATION.x,Survey.STATION.y,0.0)
	var before: int=game.state.count("fiber")
	game.handle_key(KEY_E)
	check(work.filed and game.state.count("fiber")==before+2,"normal station interaction files and gives finite offcuts")
	game.handle_key(KEY_E)
	check(game.state.count("fiber")==before+2,"repeated interaction cannot duplicate reward")
	var loaded:=State.new()
	check(loaded.restore(snapshot()) and Rules.record(loaded).calibration.method==method and Rules.record(loaded).calibration.filed and Data.existing(loaded).size()==1,"JSON checkpoint readback retains route and one native construction record")
	var invalid:=snapshot()
	invalid.worlds.overworld.field_survey.calibration.method=""
	check(not loaded.restore(invalid),"filing without evidence fails checkpoint validation")
	invalid=snapshot()
	invalid.worlds.overworld.field_survey.calibration.method="poked-by-cheat"
	check(not loaded.restore(invalid),"unknown mode fails checkpoint validation")
	invalid=snapshot()
	invalid.worlds.overworld.field_survey.erase("calibration")
	check(loaded.restore(invalid) and not Rules.record(loaded).has("calibration"),"pre-v15 checkpoints load without migration overhead")

func shot(id: String,facing: float) -> void:
	if not capture:
		return
	game.yaw.rotation.y=facing
	game.pitch.rotation.x=-.23
	for i in range(12):
		await physics_frame
	game._refresh_ui()
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	check(frame.save_jpg("res://build/"+id+".jpg",.9)==OK,"GPU frame saved: "+id)

func run() -> void:
	capture="--capture-v15" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	await setup_run()
	await pose(-14.0,-.48,0)
	game.handle_key(KEY_E)
	check(game.field_survey.calibration.mode=="" and game.message.contains("ramp"),"bare ground cannot certify the high sight")
	await pose(-17.38,0,-PI/2.0)
	game.handle_key(KEY_B)
	game.builder.select(2)
	var r: Dictionary=game.builder.target()
	check(game.builder.check(r)=="","player-facing ramp preview is buildable: "+game.builder.check(r))
	game.handle_key(KEY_E)
	game.handle_key(KEY_B)
	check(Data.existing(game.state).size()==1 and game.state.count("stone")==2 and game.state.count("wood")==5,"Interact builds native ramp for correct cost")
	await pose(-14.0,1.72,0)
	for i in range(62):
		await physics_frame
		var z: float=game.player.position.z
		game.step_traversal(Vector2(0,-clampf((z+.53)*1.37,0.0,1.0)),false,false,false,DT)
	check(game.field_survey.calibration.supported(game.player.position),"normal walk reaches actual ramp collider")
	game.handle_key(KEY_E)
	check(game.field_survey.calibration.mode=="high","Interact arms high-sight reading on raised support")
	for i in range(60):
		await physics_frame
		game.step_traversal(Vector2.ZERO,false,false,false,DT)
	await shot("v15-elevated-sight",.48)
	await finish("high")

	await setup_run()
	await pose(-17.4,-10.21,0)
	Rules.record(game.state).line=true
	game.handle_key(KEY_E)
	check(game.field_survey.calibration.mode=="" and game.message.contains("handline"),"handline and bare terrain do not trick windbreak meter")
	Rules.record(game.state).line=false
	await pose(-21.38,-10,-PI/2.0)
	game.handle_key(KEY_B)
	game.builder.select(1)
	r=game.builder.target()
	check(game.builder.check(r)=="","screen approach accepts actual selected wall: "+game.builder.check(r))
	game.handle_key(KEY_E)
	game.handle_key(KEY_B)
	check(Data.existing(game.state).size()==1 and game.state.count("fiber")==2 and game.state.count("wood")==5,"normal build pays for one screen")
	await pose(-17.4,-10.21,0)
	check(game.field_survey.screen_cover(game.player.position),"real screen intercepts both sampling rays")
	game.handle_key(KEY_E)
	check(game.field_survey.calibration.mode=="screen","Interact arms screen reading")
	game._refresh_ui()
	check(game.hud.objective.text=="Test the windbreak" and not game.hud.bearing.visible,"active instrument keeps its task in focus without an unrelated quartz bearing")
	var here: Vector3=game.player.position
	for i in range(60):
		game.field_survey.wind_force(here,6.0,DT)
	check(Rules.record(game.state).calibration.method=="","a calm reading cannot certify the screen")
	game.field_survey.wind_force(here,11.0,.40)
	game.field_survey.wind_force(here+Vector3.BACK*2.0,11.4,.1)
	check(game.field_survey.calibration.mode=="" and Rules.record(game.state).calibration.method=="","leaving cover cancels in-flight sample")
	game.handle_key(KEY_E)
	game.state.advance(11)
	for i in range(22):
		await physics_frame
		game.task_elapsed=float(i)*DT
		game.step_traversal(Vector2.ZERO,false,false,false,DT)
		game.field_survey.tick_visual(float(game.state.tick)+game.task_elapsed)
	check(not game.field_survey.signal_label.visible,"duplicate overhead warnings make room for instrument HUD during the sample")
	await shot("v15-windbreak-sampling",1.22)
	for i in range(22,60):
		await physics_frame
		game.task_elapsed=float(i)*DT
		game.step_traversal(Vector2.ZERO,false,false,false,DT)
	check(game.state.health==100,"standing behind built screen protects during actual motion and gust timing")
	game.field_survey.tick_visual(12.0)
	check(game.field_survey.signal_label.visible,"world warnings return when the sample ends")
	await finish("screen")
	print("WILDHAVEN CALIBRATION V15: %d checks, %d failures" % [total,errors])
	quit(1 if errors else 0)
