extends SceneTree
const Site = preload("res://tests/coast_site.gd")

func _initialize() -> void:
	call_deferred("run")

func capture(filename: String) -> bool:
	for i in range(24):
		await physics_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	return frame.save_jpg("res://build/"+filename+".jpg",0.86)==OK

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	root.size = Vector2i(1280,720)
	var game: Node3D = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	game.player.position = Vector3(-62.4,game.ground(-62.4,-5.45)+0.08,-5.45)
	game.yaw.rotation.y = -0.71
	game.pitch.rotation.x = -0.49
	game.avatar.rotation.y = -0.71
	game.refresh_window()
	for i in range(28):
		await physics_frame
	Site.dig_basin(game)
	game.set_message("COAST TRIAL | A sealed pit stays dry")
	var dry := await capture("v08-sealed-basin")
	Site.channel(game,false)
	game.set_message("COAST TRIAL | Open the inlet and the sea fills the cut")
	var wet := await capture("v08-open-inlet")
	print("WILDHAVEN v08 GPU evidence: dry=",dry," wet=",wet)
	quit(0 if dry and wet else 1)
