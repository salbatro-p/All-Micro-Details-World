extends SceneTree
const Animal = preload("res://wildlife/woodland_animal.gd")
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func position_camera(at: Vector2,yaw: float) -> void:
	game.player.position=Vector3(at.x,game.ground(at.x,at.y)+0.05,at.y)
	game.player.force_update_transform()
	game.yaw.rotation.y=yaw
	game.avatar.rotation.y=yaw
	game.pitch.rotation.x=-0.12
	game.refresh_window()

func shot(label: String) -> bool:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	frame.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	return frame.save_jpg("res://build/"+label+".jpg",0.87)==OK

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
	game.shell.hide()
	position_camera(Animal.START_BOAR+Vector2(0.0,-3.75),PI)
	game.yaw.position.y=1.33
	game.boom.spring_length=3.25
	for i in range(34):
		await physics_frame
	var boar: CharacterBody3D=game.fauna[0]
	for frame in range(150):
		await physics_frame
		boar.advance(1.0/60.0,game.player,false,true,6.15)
		if boar.mood==Animal.Mood.WARN:
			break
	game._refresh_ui()
	var alert:=await shot("v11-boar-warning")
	position_camera(Animal.START_DEER+Vector2(-4.2,0.0),-1.56)
	for i in range(31):
		await physics_frame
	var deer: CharacterBody3D=game.fauna[1]
	game.quiet=true
	for i in range(103):
		await physics_frame
		deer.advance(1.0/60.0,game.player,true,false,0.0)
		game.avatar.animate(1.0/60.0,0.0,true,true)
	game._refresh_ui()
	var observation:=await shot("v11-ridge-observation")
	print("WILDHAVEN v11 GPU: warning=",alert," observation=",observation," cue=",boar.mood==Animal.Mood.WARN," note_ready=",deer.ready_observe())
	quit(0 if alert and observation and deer.ready_observe() else 1)
