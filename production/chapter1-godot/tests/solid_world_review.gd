extends SceneTree
## Playtest-only entry point. These shortcuts are not available in normal saves.
const Site = preload("res://tests/coast_site.gd")
class ReviewControls extends Node:
	var game: Node3D

	func _input(event: InputEvent) -> void:
		if not is_instance_valid(game) or not event is InputEventKey or not event.pressed or event.echo:
			return
		var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if key in [KEY_F1,KEY_F2,KEY_F3,KEY_F4,KEY_F6,KEY_F7,KEY_F8,KEY_F9,KEY_F10,KEY_F11,KEY_F12]:
			preview(key)
			get_viewport().set_input_as_handled()

	func preview(key: int) -> void:
		game.asag.hide()
		game.state.intro_complete = true
		game.state.occupied = "overworld"
		if key==KEY_F1:
			game.state.start(54321)
			game.state.intro_complete=true
			game.state.world().position=[0.0,game.ground(0,0)+.08,0.0]
			game.load_world()
			game.yaw.rotation.y=.52
			game.pitch.rotation.x=-.26
			game.resume_game()
			game.set_message("F1 first tool trial | Follow the loose supplies. E to pick up; LMB or RT to work.")
			return
		if key==KEY_F12:
			var at := Vector2(-4.2,-12.8)
			game.state.world().position=[at.x,game.ground(at.x,at.y)+.08,at.y]
			game.load_world()
			game.yaw.rotation.y=.94
			game.pitch.rotation.x=-.12
			game.avatar.rotation.y=.94
			game.resume_game()
			game.set_message("Split Ridge | A natural stone landmark above the Survey coast.")
			return
		if key==KEY_F3:
			var at := Vector2(-8.9,-6.62)
			game.state.world().buildings.merge({"axe":true,"bench":true},true)
			for item: String in ["wood","stone","fiber"]:
				game.state.add(item,maxi(0,12-game.state.count(item)))
			var ledger = preload("res://expedition/survey_ledger.gd")
			for action: String in ["start","ridge","read","return"]:
				ledger.act(game.state,action)
			game.state.world().position=[at.x,game.ground(at.x,at.y)+0.08,at.y]
			game.load_world()
			game.yaw.rotation.y=1.44
			game.pitch.rotation.x=-0.14
			game.resume_game()
			game.set_message("F3 calibration test | E at the field station; then pick a build solution.")
			return
		if key==KEY_F4:
			var at := Vector2(-17.38,-2.0)
			game.state.world().buildings.merge({"axe":true,"bench":true},true)
			for item: String in ["wood","stone","fiber"]:
				game.state.add(item,maxi(0,18-game.state.count(item)))
			game.state.world().position=[at.x,game.ground(at.x,at.y)+0.08,at.y]
			game.load_world()
			game.yaw.rotation.y=-PI/2.0
			game.pitch.rotation.x=-0.43
			game.avatar.rotation.y=-PI/2.0
			game.resume_game()
			game.builder.toggle()
			game.set_message("F4 build fixture | E place, R turn, Q height, 1–3 pieces, B exit.")
			return
		if key==KEY_F2:
			var start := Vector2(-1.70,5.05)
			game.state.world().buildings.merge({"axe":true,"bench":true,"lens":true,"kiln":true,"beacon":true},true)
			game.state.knowledge.optics_tested=true
			game.state.knowledge.quartz_observed=true
			for item: String in ["wood","stone","fiber","ceramic","water","berries"]:
				game.state.add(item,maxi(0,12-game.state.count(item)))
			game.state.world().position=[start.x,game.ground(start.x,start.y)+0.10,start.y]
			game.load_world()
			game.yaw.rotation.y=1.51
			game.avatar.rotation.y=1.51
			game.pitch.rotation.x=-0.19
			game.resume_game()
			game.set_message("F2 test supplies loaded. E opens the Foundation Works console.")
			return
		if key==KEY_F6:
			var start := Vector2(9.0,-9.8)
			game.state.world().position = [start.x,game.ground(start.x,start.y)+0.08,start.y]
			game.load_world()
			game.yaw.rotation.y=-1.54
			game.pitch.rotation.x=-0.13
			game.avatar.rotation.y=-1.54
			game.resume_game()
			game.set_message("Wildlife trial | Hold Ctrl / RB to observe. Avoid sprinting into the boar.")
			return
		if key==KEY_F7:
			var start := Vector2(-8.1,-6.5)
			game.state.world().position = [start.x,game.ground(start.x,start.y)+0.08,start.y]
			game.load_world()
			game.yaw.rotation.y=1.44
			game.pitch.rotation.x=-0.14
			game.avatar.rotation.y=1.44
			game.resume_game()
			game.set_message("F7 playtest: approach the teal station, then use Interact.")
			return
		if key in [KEY_F10,KEY_F11,KEY_F12]:
			var start := Vector2(-62.4,-5.45)
			game.state.world().position = [start.x,game.ground(start.x,start.y)+0.1,start.y]
			game.load_world()
			Site.dig_basin(game)
			var flooded: bool = game.water_at(Site.WET_POINT)
			if (key==KEY_F11) != flooded:
				Site.channel(game,key==KEY_F10)
			game.yaw.rotation.y = -0.71
			game.pitch.rotation.x = -0.49
			game.avatar.rotation.y = -0.71
			game.resume_game()
			game.set_message("SEA TRIAL | Dry basin (F10) / open inlet (F11) | No saves")
			return
		var x := 18.0 if key == KEY_F8 else -54.0
		var z := 7.0 if key == KEY_F8 else -22.0
		game.state.world().position = [x,game.ground(x,z)+0.08 if key==KEY_F8 else -0.61,z]
		game.load_world()
		game.yaw.rotation.y = PI
		game.avatar.rotation.y = PI
		game.resume_game()

func _initialize() -> void:
	call_deferred("run")

func emit_key(key: int, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = down
	Input.parse_input_event(event)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-menu" in OS.get_cmdline_user_args():
		printerr("Use --qa-fresh --qa-menu. This entry point never uses production saves.")
		quit(1)
		return
	var game: Node3D = preload("res://main.tscn").instantiate()
	root.add_child(game)
	var controls := ReviewControls.new()
	controls.game = game
	root.add_child(controls)
	root.title = "WILDHAVEN - Contact v17 Playtest (no saves)"
	if "--qa-tour-test" in OS.get_cmdline_user_args():
		await process_frame
		emit_key(KEY_F8,true)
		await process_frame
		emit_key(KEY_F8,false)
		var gate: bool = not game.shell.visible and game.player.position.x > 17.0 and not game.is_gateway_open()
		emit_key(KEY_F9,true)
		await process_frame
		emit_key(KEY_F9,false)
		var sea: bool = game.player.position.x < -52.0 and game.player.position.y < 0.1
		emit_key(KEY_F10,true)
		await process_frame
		emit_key(KEY_F10,false)
		var dry: bool = game.player.position.x < -59.0 and not game.water_at(Site.WET_POINT)
		emit_key(KEY_F11,true)
		await process_frame
		emit_key(KEY_F11,false)
		var wet: bool = game.water_at(Site.WET_POINT)
		emit_key(KEY_F10,true)
		await process_frame
		emit_key(KEY_F10,false)
		var sealed: bool = not game.water_at(Site.WET_POINT)
		emit_key(KEY_F7,true)
		await process_frame
		emit_key(KEY_F7,false)
		var survey: bool = is_instance_valid(game.field_survey) and game.player.position.x < -7.0 and game.player.position.x > -9.0 and game.player.position.z < -6.0
		emit_key(KEY_F6,true)
		await process_frame
		emit_key(KEY_F6,false)
		var fauna: bool = game.fauna.size()==2 and game.player.position.x>8.0 and game.player.position.x<10.0
		emit_key(KEY_F2,true)
		await process_frame
		emit_key(KEY_F2,false)
		var works: bool = is_instance_valid(game.works_view) and game.works_view.near(game.player.position) and game.state.count("ceramic")==12
		emit_key(KEY_F3,true)
		await process_frame
		emit_key(KEY_F3,false)
		var job: bool=game.field_survey.calibration.prompt(game.player.position).contains("calibration")
		emit_key(KEY_F4,true)
		await process_frame
		emit_key(KEY_F4,false)
		var construction: bool = is_instance_valid(game.builder) and game.builder.active and game.state.count("wood")>=18
		emit_key(KEY_F1,true)
		await process_frame
		emit_key(KEY_F1,false)
		var early: bool=not game.inside_shelter and game.state.count("wood")==0 and not game.state.world().buildings.has("axe")
		emit_key(KEY_F12,true)
		await process_frame
		emit_key(KEY_F12,false)
		var ridge: bool=game.shore_art.has_node("SplitRidgeStone") and game.player.position.z<-12.0
		print("WILDHAVEN v17 live keys: F12=",ridge," F1=",early," F3=",job," F4=",construction," F2=",works," F6=",fauna," F7=",survey," F8=",gate," F9=",sea," F10=",dry," F11=",wet," replug=",sealed)
		quit(0 if ridge and early and job and construction and works and fauna and survey and gate and sea and dry and wet and sealed else 1)

