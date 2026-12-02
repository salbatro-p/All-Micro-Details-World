extends SceneTree
const Rules = preload("res://settlement/works_ledger.gd")
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func capture(id: String) -> bool:
	for i in range(18):
		await physics_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	return frame.save_jpg("res://build/"+id+".jpg",0.88)==OK

func pose(x: float,z: float,yaw: float,pitch: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+0.08,z)
	game.player.force_update_transform()
	game.yaw.rotation.y=yaw
	game.avatar.rotation.y=yaw
	game.pitch.rotation.x=pitch
	game.refresh_window()

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	game.state.world().buildings.merge({"axe":true,"bench":true,"lens":true,"kiln":true,"beacon":true},true)
	game.state.knowledge.optics_tested=true
	game.state.knowledge.quartz_observed=true
	for item: String in ["wood","stone","fiber","ceramic","water","berries"]:
		game.state.add(item,12)
	game.build_markers()
	pose(-1.7,5.1,1.61,-0.22)
	game.handle_key(KEY_E)
	var compare:=await capture("v12-foundations")
	for key: String in Rules.MODULES:
		game.shell.actions["works-install-"+key].pressed.emit()
	game.shell.actions["works-ops"].pressed.emit()
	game.shell.actions["works-route"].pressed.emit()
	game.shell.actions["works-enable"].pressed.emit()
	for i in range(3):
		game.shell.actions["works-water"].pressed.emit()
	game.shell.actions["works-seed"].pressed.emit()
	game.resume_game()
	game.state.advance(32)
	pose(-1.28,5.35,2.38,-0.31)
	game.set_message("FOUNDATION WORKS | Wind rotor, buffered pump, irrigated crop")
	for i in range(75):
		await physics_frame
		game.works_view.update_world(1.0/60.0)
	var field:=await capture("v12-working-settlement")
	pose(-1.7,5.1,1.61,-0.22)
	game.show_shell("works-ops")
	game.shell.actions["works-harvest"].pressed.emit()
	game.resume_game()
	pose(18.0,9.08,PI,-0.2)
	game.handle_key(KEY_E)
	var end:=await capture("v12-trial-complete")
	var filed: bool=Rules.read(game.state).get("filed",false)
	print("WILDHAVEN v12 GPU forms: foundations=",compare," active works=",field," earned end=",end," filed=",filed)
	quit(0 if compare and field and end and filed else 1)
