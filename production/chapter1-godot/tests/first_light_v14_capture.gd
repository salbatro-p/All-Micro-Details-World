extends SceneTree
## Matched, identical sample cameras for visual comparison, v13 or v14.
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func shot(key: String,at: Vector2,facing: float,tilt: float) -> bool:
	game.player.position=Vector3(at.x,game.ground(at.x,at.y)+.085,at.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=facing
	game.avatar.rotation.y=facing
	game.pitch.rotation.x=tilt
	game.refresh_window()
	for i in range(38):
		await physics_frame
	game.message=""
	game._refresh_ui()
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	return frame.save_jpg("res://build/"+key+".jpg",.90)==OK

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.shell.hide()
	game.state.world().buildings.merge({"axe":true,"bench":true},true)
	var trail:=await shot("first-light-trail",Vector2(6.18,2.38),-2.08,-.28)
	var gate:=await shot("first-light-arch",Vector2(17.87,8.38),PI,-.18)
	var sky:=await shot("first-light-shore",Vector2(-13,1),1.16,-.06)
	print("WILDHAVEN First Light frames: ",trail," / ",gate," / ",sky)
	quit(0 if trail and gate and sky else 1)
