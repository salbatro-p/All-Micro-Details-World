extends SceneTree
const Bridge=preload("res://campaign/shore_span.gd")
const State=preload("res://state.gd")
var game: Node3D
var s: Node3D
var checks:=0
var failures:=0
var capture:=false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,reason: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+reason)

func wait_physics(n: int) -> void:
	for i in n:
		await physics_frame

func move_toward_x(x: float, max_frames: int=330) -> bool:
	return await move_to(Vector2(x,Bridge.Z),max_frames)

func move_to(end: Vector2, max_frames: int=330) -> bool:
	for i in max_frames:
		await physics_frame
		var current:=Vector2(game.player.position.x,game.player.position.z)
		var diff:=end-current
		if diff.length()<.20:
			return true
		game.step_traversal(diff.normalized()*minf(1.,diff.length()*5.),false,false,false,1./60.)
		game.refresh_window()
	printerr("Movement stuck: ",game.player.position)
	return false

func pose(x: float,y: float) -> void:
	game.player.position=Vector3(x,y,Bridge.Z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.motion.reset()
	game.yaw.rotation.y=-PI*.5
	game.avatar.rotation.y=-PI*.5
	game.pitch.rotation.x=-.18
	game.refresh_window()
	await wait_physics(24)

func photo(file: String) -> void:
	if capture:
		game._refresh_ui()
		await wait_physics(5)
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		frame.resize(880,495,Image.INTERPOLATE_LANCZOS)
		check(frame.save_jpg("res://build/"+file+".jpg",.8)==OK,"captured "+file)

func right_click() -> void:
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_RIGHT
	event.pressed=true
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func collect_at(i:int) -> void:
	# Travel is not under test during this supply setup. Use the ordinary gathering action.
	var at: Vector3=game.resource_foot(i)
	game.player.position=at+Vector3(0,.14,.66)
	game.player.force_update_transform()
	await wait_physics(9)
	game.handle_key(KEY_E)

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
	await wait_physics(40)
	s=game.shore_span
	if not is_instance_valid(s) or not s.live:
		if is_instance_valid(s):
			print("Bridge levels ",s.west_y," / ",s.east_y," / ",s.height," save ",game.state.world().position)
		check(false,"authored crossing loads")
		quit(1)
		return
	await pose(Bridge.WEST-.20,game.ground(Bridge.WEST-.20,Bridge.Z)+.08)
	check(await move_toward_x(Bridge.AX-.62) and s.in_range(game.player.position),"native player walks from the end of the Lantern trail to the repair mark")
	check(not s.installed() and not is_instance_valid(s.floor_body),"preview is not a collider")
	check(Bridge.lower_route_target(Vector2(28.75,4)).is_empty(),"upper approach retains bridge choice")
	check(Bridge.lower_route_target(Vector2(32.0,6.95)).get("at")==Bridge.LOWER_ENTRY,"detour entry points along lower path")
	check(Bridge.lower_route_target(Vector2(35,6.95)).get("at")==Bridge.LOWER_EXIT,"detour bearing points ahead rather than back to bridge")
	check(Bridge.lower_route_target(Vector2(39,6.95)).is_empty(),"far bank clears detour bearing")
	game.handle_key(KEY_E)
	check(not s.installed() and game.state.count("wood")==0 and game.message.contains("lower path"),"repair refuses insufficient stock without charging")
	await photo("span-before")
	var midpoint:float=(Bridge.AX+Bridge.BX)*.5
	var dropped:=await move_toward_x(Bridge.AX+.82)
	for n in 20:
		await physics_frame
		game.step_traversal(Vector2.ZERO,false,false,false,1./60.)
	check(dropped and game.player.position.y<s.height-.52,"without the bridge the player drops off the upper route")
	var low_route:=await move_to(Vector2(33.12,6.95))
	low_route=low_route and await move_to(Vector2(40.8,6.95))
	check(low_route,"the lower path remains physically open")
	if low_route:
		game.opening_course="coast"
		var pin:Dictionary=game.opening_waypoint(Vector2(35,6.95))
		check(pin.get("at")==Bridge.LOWER_EXIT,"selected coastal course respects lower detour")
		game.opening_course=""
	await collect_at(11)
	await collect_at(13)
	check(game.state.count("wood")==4 and game.state.count("fiber")==3,"driftwood and reeds supply the real repair ingredients")
	await pose(Bridge.WEST-.20,game.ground(Bridge.WEST-.20,Bridge.Z)+.08)
	check(await move_toward_x(Bridge.AX-.62),"return to the same bank")
	game.lock_input=false
	right_click()
	await wait_physics(2)
	game.lock_input=true
	check(s.installed() and game.state.count("wood")==0 and game.state.count("fiber")==2,"right-click installs the deck and charges actual cost once")
	check(is_instance_valid(s.floor_body) and not s.hanger.visible,"preview becomes a real solid deck")
	await photo("span-after")
	check(await move_toward_x(midpoint) and absf(game.player.position.y-s.height)<.24,"real player collision holds the body above the gap")
	check(await move_toward_x(Bridge.BX+.45) and game.player.position.y>s.height-.30,"upper crossing reaches the far approach")
	var copy:=State.new()
	check(copy.restore(JSON.parse_string(JSON.stringify(game.state.snapshot()))) and copy.world().removed.has(Bridge.RECORD),"bridge flag survives validated checkpoint data")
	game.load_world()
	await wait_physics(40)
	s=game.shore_span
	check(is_instance_valid(s) and s.installed() and is_instance_valid(s.floor_body),"world reentry rebuilds collision with no extra cost")
	check(not game.is_gateway_open() and game.state.world().buildings.is_empty(),"no gateway progress or other quest state granted")
	print("WILDHAVEN SHORE SPAN: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

