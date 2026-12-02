extends SceneTree
const Site = preload("res://tests/coast_site.gd")
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func capture(id: String) -> bool:
	for i in range(28):
		await physics_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	return frame.save_jpg("res://build/"+id+".jpg",0.86)==OK

func place(x: float,z: float,yaw: float,pitch: float) -> void:
	game.player.position = Vector3(x,game.ground(x,z)+0.08,z)
	game.pitch.rotation.x = pitch
	game.yaw.rotation.y = yaw
	game.avatar.rotation.y = yaw
	game.refresh_window()

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	root.size = Vector2i(1280,720)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	game.set_process_unhandled_input(false)
	game.set_process_input(false)
	game.shell.hide()
	game.asag.hide()
	place(-62.4,-5.45,-0.71,-0.49)
	for i in range(28):
		await physics_frame
	Site.dig_basin(game)
	Site.channel(game,false)
	game.set_message("COAST TRIAL | Open the inlet and the sea fills the cut")
	var coast := await capture("v09-coast")
	place(3.2,-0.8,-2.05,-0.25)
	game.set_message("")
	var trail := await capture("v09-trail")
	place(19.3,6.7,2.88,-0.20)
	game.set_message("")
	var arch := await capture("v09-arch")
	game.start_intro()
	game.show_shell("title")
	var title := await capture("v09-title")
	print("WILDHAVEN v09 GPU captures: ",coast," ",trail," ",arch," ",title)
	quit(0 if coast and trail and arch and title else 1)
