extends SceneTree
## Playtest-only entry point. These shortcuts are not available in normal saves.
class ReviewControls extends Node:
	var game: Node3D

	func _input(event: InputEvent) -> void:
		if not is_instance_valid(game) or not event is InputEventKey or not event.pressed or event.echo:
			return
		var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if key == KEY_F8 or key == KEY_F9:
			preview(key)
			get_viewport().set_input_as_handled()

	func preview(key: int) -> void:
		game.asag.hide()
		game.state.intro_complete = true
		game.state.occupied = "overworld"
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
	root.title = "WILDHAVEN - Solid World v07 Playtest (no saves)"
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
		print("WILDHAVEN v07 live shortcut input: F8=",gate," F9=",sea)
		quit(0 if gate and sea else 1)
