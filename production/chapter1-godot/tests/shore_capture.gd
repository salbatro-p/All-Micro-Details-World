extends SceneTree
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int) -> void:
	for i in range(frames):
		await physics_frame

func save_view(name_of_view: String) -> bool:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	return image.save_jpg("res://build/windows-"+name_of_view+".jpg",0.83)==OK

func place(x: float, y: float, z: float, angle: float) -> void:
	game.player.position = Vector3(x,y,z)
	game.player.velocity = Vector3.ZERO
	game.yaw.rotation.y = angle
	game.avatar.rotation.y = angle
	game.refresh_window()

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	root.size = Vector2i(1280,720)
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	place(18.0,game.ground(18.0,7.1)+0.08,7.1,PI)
	await settle(28)
	game._refresh_ui()
	var ok := await save_view("solid-gateway")
	place(-40.0,-0.79,-40.0,PI*0.25)
	await settle(34)
	# Advance the real water handler a few frames so its air HUD and wake are live.
	for i in range(19):
		await physics_frame
		game.step_traversal(Vector2(0,1),false,false,false,1.0/60.0)
	game._refresh_ui()
	ok = (await save_view("live-ocean")) and ok
	print("WILDHAVEN v07 GPU captures: ", "OK" if ok else "FAILED")
	quit(0 if ok else 1)
