extends SceneTree
const Build=preload("res://construction/build_ledger.gd")
const Site=preload("res://campaign/stone_relay.gd")
var game: Node3D
var failed:=0
var checks:=0
var capture:=false
var seed:=54321

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,detail: String) -> void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL relay: ",detail)

func wait_ticks(n: int) -> void:
	for i in range(n):
		await physics_frame

func start() -> void:
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.lock_input=true
	if seed!=54321:
		game.state.start(seed)
		game.state.intro_complete=true
		game.load_world()
	await wait_ticks(35)

func pose(at: Vector2) -> void:
	game.player.position=Vector3(at.x,game.ground(at.x,at.y)+.03,at.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.avatar.rotation.y=0
	game.yaw.rotation.y=0
	game.pitch.rotation.x=-.24
	game.refresh_window()
	await wait_ticks(12)
	for i in range(9):
		await physics_frame
		game.step_traversal(Vector2.ZERO,false,false,false,1.0/60.0)

func walk(to: Vector2,n: int=165) -> bool:
	for i in range(n):
		await physics_frame
		var diff:=to-Vector2(game.player.position.x,game.player.position.z)
		if diff.length()<.14:
			return true
		game.step_traversal(diff.normalized()*minf(1.0,diff.length()*4.0),false,false,false,1.0/60.0)
	return false

func screenshot(name: String) -> void:
	if capture:
		game._refresh_ui()
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_jpg("res://build/"+name+".jpg",.91)==OK,"saved rendered "+name)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--relay-seed="):
			seed=int(arg.trim_prefix("--relay-seed="))
	capture=DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	await start()
	var station: Node3D=game.stone_relay
	check(station.visible and station.crate.visible,"relay exists in default campaign")
	await pose(Site.ENTRY)
	check(station.prompt(game.player.position).contains("east walkway"),"approach names both routes")
	var legacy:=Vector3(Site.LANDING.x,game.ground(Site.LANDING.x,Site.LANDING.y)+.05,Site.LANDING.y)
	check(station.safe_resume(legacy).y>=station.top,"legacy checkpoint under new platform moves above solid geometry")
	await screenshot("stone-relay-approach")
	check(not await walk(Site.LANDING,90) and not station.at_cache(game.player.position),"front wall blocks walking straight to cache when there is no ramp")
	game.handle_key(KEY_E)
	check(game.state.count("stone")==0 and not station.taken(),"cannot collect from below")
	await pose(Site.ENTRY)
	game.state.world().buildings.bench=true
	game.state.add("wood",3)
	game.state.add("stone",1)
	game.handle_key(KEY_B)
	game.handle_key(KEY_3)
	var recipe: Dictionary=game.builder.target()
	check(recipe.kind=="ramp" and Build.origin(recipe).x==Site.PAD.x and Build.origin(recipe).z==Site.PAD.y,"standard aim chooses the marked footing")
	check(game.builder.check(recipe)=="","standard placement valid: "+game.builder.check(recipe))
	var wrong:=Build.entry("wall",recipe.x,recipe.z,recipe.y,0)
	check(game.builder.check(wrong).contains("relay"),"future building cannot block the designated relay route")
	game.handle_key(KEY_E)
	var id:=Build.key(recipe.x,recipe.z,recipe.y)
	check(Build.existing(game.state).has(id) and game.state.count("wood")==0 and game.state.count("stone")==0,"standard placement uses real materials and stores the ramp")
	game.handle_key(KEY_B)
	await screenshot("stone-relay-ramp")
	check(await walk(Site.LANDING) and station.at_cache(game.player.position),"normal movement climbs the player-built ramp onto the real ledge")
	print("relay landing ",game.player.position," top ",station.top," ramp ",Build.origin(recipe))
	await screenshot("stone-relay-cache")
	game.handle_key(KEY_E)
	check(station.taken() and not station.crate.visible and game.state.count("wood")==4 and game.state.count("stone")==3,"cache grants exact single-use reward")
	game.handle_key(KEY_E)
	check(game.state.count("wood")==4 and game.state.count("stone")==3,"repeated interaction cannot duplicate supplies")
	var payload: Dictionary=game.state.snapshot()
	var copy:=preload("res://state.gd").new()
	check(copy.restore(JSON.parse_string(JSON.stringify(payload))) and copy.world().removed.has(Site.CACHE_ID) and Build.existing(copy).has(id),"existing save validation accepts both state records")
	game.load_world()
	await wait_ticks(35)
	check(game.stone_relay.taken() and not game.stone_relay.crate.visible and game.builder.bodies.has(id),"world reload restores claimed cache and built ramp")
	game.queue_free()
	await process_frame
	await start()
	station=game.stone_relay
	await pose(Vector2(16.30,Site.SIDE_END.y))
	game.yaw.rotation.y=PI*.5
	game.avatar.rotation.y=PI*.5
	var side_result:=await walk(Site.LANDING,205)
	print("east exit ",game.player.position," low ",station.low," top ",station.top)
	check(side_result and station.at_cache(game.player.position),"longer east walkway reaches cache through normal movement")
	await screenshot("stone-relay-east-walkway")
	var btn:=InputEventJoypadButton.new()
	btn.pressed=true
	btn.button_index=JOY_BUTTON_X
	game._unhandled_input(btn)
	check(not game.state.world().buildings.has("bench") and Build.existing(game.state).is_empty() and station.taken() and game.state.count("stone")==3,"fallback route and controller pickup work before bench unlock")
	print("WILDHAVEN STONE RELAY: %d checks, %d failures" % [checks,failed])
	quit(1 if failed else 0)
