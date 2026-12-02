extends SceneTree
## Captures only the Godot viewport, not the desktop.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A real display renderer is required")
		quit(1)
		return
	root.size = Vector2i(1280,720)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start_intro()
	for i in range(18):
		await physics_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	shot.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	var ok := shot.save_jpg("res://build/windows-opening.jpg",0.82) == OK
	game.player.position = Vector3(-2.4,-15.0,-1.7)
	game.handle_key(KEY_E)
	game.player.position = Vector3(2.65,-15.0,-2.4)
	game.handle_key(KEY_E)
	for i in range(28):
		await physics_frame
	await RenderingServer.frame_post_draw
	shot = root.get_texture().get_image()
	shot.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	ok = (shot.save_jpg("res://build/windows-overworld.jpg",0.82) == OK) and ok
	game.handle_key(KEY_J)
	await RenderingServer.frame_post_draw
	shot = root.get_texture().get_image()
	shot.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	ok = (shot.save_jpg("res://build/windows-asag.jpg",0.82) == OK) and ok
	print("Viewport captures: ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)
