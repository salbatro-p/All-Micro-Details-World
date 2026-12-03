extends SceneTree

var game: Node3D
var failures:=0
var checks:=0
var count_frames:=0
var render:=false
const Chapter=preload("res://chapter.gd")

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks+=1
	print(("PASS " if ok else "FAIL: ")+label)
	if not ok: failures+=1

func ticks(n:int) -> void:
	for i in n:
		await physics_frame

func clear_walk() -> void:
	for key: String in ["wild_left","wild_right","wild_forward","wild_back"]:
		Input.action_release(key)

func walk(to: Vector2) -> bool:
	for i in 460:
		await physics_frame
		count_frames+=1
		var p:=Vector2(game.player.position.x,game.player.position.z)
		var d:=to-p
		if d.length()<.24:
			clear_walk()
			return true
		var aim:=atan2(-d.x,-d.y)
		game.yaw.rotation.y=lerp_angle(game.yaw.rotation.y,aim,.20)
		var local:Vector3=game.yaw.global_basis.inverse() * Vector3(d.normalized().x,0,d.normalized().y)
		Input.action_press("wild_forward",maxf(0.,-local.z)*minf(1.,d.length()*3.5))
		Input.action_press("wild_back",maxf(0.,local.z)*minf(1.,d.length()*3.5))
		Input.action_press("wild_left",maxf(0.,-local.x)*minf(1.,d.length()*3.5))
		Input.action_press("wild_right",maxf(0.,local.x)*minf(1.,d.length()*3.5))
	clear_walk()
	printerr("STALLED ",game.player.position," -> ",to," water ",game.state.water)
	return false

func photo(file: String, yaw:float=99.0) -> void:
	if not render: return
	if yaw!=99.0: game.yaw.rotation.y=yaw
	await ticks(10)
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.resize(960,540,Image.INTERPOLATE_LANCZOS)
	check(img.save_jpg("res://build/"+file+".jpg",.84)==OK,"render "+file)

func route(points:Array) -> bool:
	for p:Vector2 in points:
		if not await walk(p): return false
	return true

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	var live:bool="--live-isolated" in args and OS.has_environment("WILDHAVEN_ISOLATED_REPLAY")
	if not live and (not "--qa-fresh" in args or not "--qa-campaign" in args):
		quit(2)
		return
	render=DisplayServer.get_name()!="headless"
	if render: DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	var ridge:bool="--ridge" in OS.get_cmdline_user_args()
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	if live:
		check(not game.is_test and game.state.seed_value in Chapter.FIRST_LIGHT_SEEDS,"normal New Expedition selected a verified coast")
	else:
		for arg: String in args:
			if arg.begins_with("--seed="):
				game.state.start(int(arg.trim_prefix("--seed=")))
	game.screen_story.finish()
	game.update_preference("exploration_hints",false)
	await ticks(45)
	var site:Node3D=game.quartz_lookout
	if not is_instance_valid(site):
		check(false,"Shore Lookout present")
		quit(1)
		return
	check(not game.hud.objective.visible,"automatic guidance off")
	var reached:=await route([Vector2(2.4,2.6),Vector2(6.8,3.3),Vector2(9,5.7),Vector2(14,3.4),Vector2(19,2.8),Vector2(23.3,3.15),Vector2(26.7,4),Vector2(28.1,4),Vector2(28.65,5.6),Vector2(31.0,6.95),Vector2(33.12,6.95),Vector2(40.8,6.95),Vector2(40.05,10.2),Vector2(40.05,12.5)])
	check(reached and site.at_observation(game.player.position),"opening to lookout continuously via free bridge bypass")
	if not reached:
		quit(1)
		return
	var tag:="ridge" if ridge else "shelter"
	await photo("shore-replay-"+tag+"-fork",-1.46)
	game.handle_key(KEY_E)
	check(game.shell.current=="shore-view" and game.shell.actions["scope-lens"].disabled,"view can be used with no lens")
	if render:
		await photo("shore-replay-"+tag+"-optics")
	game.back_or_pause()
	var path:=[Vector2(40.22,13.67),Vector2(44.4,12.57),Vector2(49.4,12.5),Vector2(54,12.5),Vector2(59,12.5),Vector2(66,12.5)] if ridge else [Vector2(43.5,9.1),Vector2(47.6,7.7),Vector2(52.3,7.1),Vector2(57,8),Vector2(62.2,9),Vector2(66.7,12.4)]
	check(await route(path),"continuous "+tag+" route to inlet")
	await photo("shore-replay-"+tag+"-entry",-1.57)
	check(await walk(Vector2(70.05,12.6)) and site.at_marker(game.player.position),"pass through open inlet to the mark without lens")
	game.handle_key(KEY_E)
	check(game.message.contains("wave scratched"),"inscription readable using existing interaction")
	check(game.state.world().buildings.is_empty() and not game.is_gateway_open(),"no quest, bridge, lens or tech dependency")
	print("SHORE REPLAY ",tag,": ",checks," checks, ",failures," failures, ",count_frames," movement frames")
	quit(1 if failures else 0)

