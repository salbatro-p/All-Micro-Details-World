extends SceneTree
const Headland=preload("res://campaign/lantern_headland.gd")
const Build=preload("res://construction/build_ledger.gd")
var game: Node3D
var checks:=0
var failures:=0
var capture:=false

func _initialize() -> void:
	call_deferred("run")

func check(value: bool,name: String) -> void:
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL: ",name)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func follow(p: Vector2) -> bool:
	for frame in range(330):
		await physics_frame
		var here:=Vector2(game.player.position.x,game.player.position.z)
		var direction:=p-here
		if direction.length()<.27:
			return true
		game.step_traversal(direction.normalized()*minf(1.,direction.length()*5.),false,false,false,1./60.)
		game.refresh_window()
	printerr("Route blocked at ",game.player.position," for ",p)
	return false

func photo(s: String) -> void:
	if not capture:
		return
	game._refresh_ui()
	await frames(5)
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(800,450,Image.INTERPOLATE_LANCZOS)
	check(frame.save_jpg("res://build/"+s+".jpg",.79)==OK,"captured "+s)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	capture=DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.update_preference("exploration_hints",false)
	game.lock_input=true
	await frames(40)
	var landmark: Node3D=game.scene_world.get_node_or_null("LanternHeadland")
	if not is_instance_valid(landmark):
		check(false,"headland present in integrated world")
		quit(1)
		return
	game._refresh_ui()
	check(landmark.has_node("LanternStonework") and not game.hud.objective.visible,"the landmark is solid; automatic objectives are off")
	var top: Vector3=landmark.global_position+Vector3.UP*8.77
	var q:=PhysicsRayQueryParameters3D.create(game.camera.global_position,top,1)
	q.exclude=[game.player.get_rid()]
	var supply:Vector3=game.resource_contact(13)
	check(not game.camera.is_position_behind(supply) and root.get_visible_rect().has_point(game.camera.unproject_position(supply)),"current opening frames the nearby first-tool supply")
	check(game.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),"opening has an unobstructed ray to the lantern")
	await photo("headland-opening")
	var path: Array[Vector2]=[Vector2(2.4,2.6),Vector2(6.8,3.3),Vector2(9,5.7),Vector2(14,3.4),Vector2(19,2.8),Vector2(23.3,3.15),Headland.CENTER,Vector2(28.1,4)]
	for p in path:
		if not await follow(p):
			check(false,"native walk reaches trail points without teleporting")
			quit(1)
			return
		if p.is_equal_approx(Vector2(19,2.8)):
			game.yaw.rotation.y=-1.71
			game.avatar.rotation.y=-1.71
			game.pitch.rotation.x=.035
			await frames(12)
			check(not game.camera.is_position_behind(top) and root.get_visible_rect().has_point(game.camera.unproject_position(top)),"lantern is framed from its actual coastal approach")
			await photo("headland-approach")
	check(true,"native walk follows the whole visible branch and passes between the stone pillars")
	check(not game.is_gateway_open() and game.state.world().buildings.is_empty() and game.state.count("wood")==0,"no mission, tech unlock or item reward forced")
	game.yaw.rotation.y=-1.67
	game.avatar.rotation.y=-1.67
	await photo("headland-view")
	var saved: Array=game.state.world().position.duplicate()
	game.state.world().position=[Headland.CENTER.x, game.ground(Headland.CENTER.x,Headland.CENTER.y)+.1,Headland.CENTER.y]
	check(Headland.site_clear(game.state),"returning to a position between columns keeps the landmark")
	game.state.world().position=saved
	game.state.world().construction={"13:2:12":Build.entry("wall",13,2,12,0)}
	check(not Headland.site_clear(game.state),"legacy build near the site takes priority")
	print("WILDHAVEN HEADLAND: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

