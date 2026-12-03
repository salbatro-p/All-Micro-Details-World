extends "res://tests/tidal_basin_v18_test.gd"
const Open=preload("res://frontier/open_coast.gd")

func restart() -> void:
	game=preload("res://frontier/open_coast.tscn").instantiate()
	root.add_child(game)
	game.lock=true
	await settle(9)

func press(copy: String) -> bool:
	for child in game.choices.get_children():
		if child is Button and child.text==copy and not child.disabled:
			child.pressed.emit()
			return true
	return false

func capture(id: String,yaw: float=0.,p: float=-.19) -> void:
	if not render:
		return
	if game.phase==Open.Phase.PLAY:
		game.yaw.rotation.y=yaw
		game.avatar.rotation.y=yaw
		game.pitch.rotation.x=p
		game.update_hud()
	await settle(20)
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	if id=="v22-open-coast-first-control":
		var darkest:=1.0
		var lightest:=0.0
		for iy in range(4,15):
			for ix in range(4,15):
				var lum:=frame.get_pixel(ix*58,iy*32).get_luminance()
				darkest=minf(darkest,lum)
				lightest=maxf(lightest,lum)
		ok(lightest-darkest>.12,"outdoor handoff frame is not a clipped uniform surface")
	ok(frame.save_jpg("res://build/"+id+".jpg",.92)==OK,"captured actual render "+id)

func run() -> void:
	render=DisplayServer.get_name()!="headless" and "--gpu-frontier" in OS.get_cmdline_user_args()
	if render:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	await restart()
	ok(game.phase==Open.Phase.TITLE and game.menu_page.visible and not game.hud.visible,"title menu is the real entry point")
	ok(game.saves.stem.ends_with("open-coast-v22"),"distinct checkpoint namespace")
	await capture("v22-open-coast-title")
	ok(press("Settings") and game.phase==Open.Phase.SETTINGS,"real Settings button opens from title")
	var sliders: Array[HSlider]=[]
	for item in game.choices.get_children():
		if item is HSlider:
			sliders.append(item)
	ok(sliders.size()==2,"volume and look controls are actual sliders")
	sliders[0].value=.38
	sliders[1].value=1.6
	ok(is_equal_approx(game.volume,.4) and is_equal_approx(game.look_multiplier(),1.6),"slider signals apply the settings")
	ok(press("Back") and game.phase==Open.Phase.TITLE,"settings returns to title")
	ok(press("New expedition") and game.phase==Open.Phase.STORY,"New expedition begins camera story")
	game.story_clock=8.0
	game.stage_story()
	ok(not game.hud.visible and not game.avatar.visible and game.story_label.text.contains("ten years"),"cinematic carries story without gameplay instruction")
	await capture("v22-open-coast-prologue")
	var start: Vector3=game.player.position
	Input.action_press("wild_forward")
	await settle(20)
	Input.action_release("wild_forward")
	ok(game.player.position==start and game.book.s.clock==0,"no player movement or earned world time during cinematic")
	game.story_clock=Open.INTRO_END
	game._physics_process(DT)
	ok(game.phase==Open.Phase.PLAY and game.player.position==Open.OUTSIDE and game.camera.current,"natural cinematic end gives control at the exit")
	ok(game.shelter.hatch.position.y>2.6 and game.near_action()=="","initial control does not require a book or door action")
	ok(game.hud_area.visible and not game.main_label.get_parent().get_parent().visible,"neutral exploration HUD, no orchard assignment")
	await capture("v22-open-coast-first-control")
	game.pause_menu()
	ok(press("Settings") and game.phase==Open.Phase.SETTINGS,"pause has real settings access")
	ok(press("Back") and game.phase==Open.Phase.PAUSE,"return from settings preserves the paused state")
	ok(press("Resume") and game.phase==Open.Phase.PLAY,"resume returns to live controls")
	game.begin_story()
	game.skip_button.pressed.emit()
	ok(game.phase==Open.Phase.PLAY and game.player.position==Open.OUTSIDE,"skip converges on the same playable spawn")
	ok(await route([Vector2(.24,26.4),Vector2(.45,19.55)]),"walk out and reach the trail fork")
	await use("fork")
	ok(game.feedback.text.contains("West") and not game.basin_engaged,"sign presents choices without assigning the orchard")
	ok(await route([Vector2(-12.2,19.45),Vector2(-17.2,19.3),Vector2(-25.8,13.3),Vector2(-34.4,7.7),Vector2(-41.0,3.5)]),"real capsule climbs the west ridge without completing orchard")
	await use("ridge")
	ok(game.visited.get("ridge")==true and game.player.position.y>3.25 and game.book.s.spent==0,"ridge is physical elevation and independent of irrigation")
	await capture("v22-open-coast-ridge",-1.22,-.25)
	ok(await route([Vector2(-30.1,10.5),Vector2(-17.6,19.4),Vector2(.50,19.52),Vector2(17.4,19.6),Vector2(26.9,15.4),Vector2(42.0,12.3)]),"walk from ridge to east cove without loading or teleport")
	await use("cove")
	ok(game.visited.get("cove")==true and not game.book.s.harvest,"cove can be explored without doing orchard")
	tick_to(2)
	var low: float=game.depth_at(Vector3(36.5,-.30,1.5),game.water.position.y)
	tick_to(13)
	var high: float=game.depth_at(Vector3(36.5,-.30,1.5),game.water.position.y)
	ok(low<.02 and high>.35 and is_equal_approx(game.coast.cove_water.position.y,game.coast.cove_level),"actual wade depth tracks the same drawn tide")
	ok(game.depth_at(game.player.position,game.water.position.y)<.01,"marked high route is dry while the lower pool floods")
	game.use("cove")
	await capture("v22-open-coast-cove",.29,-.27)
	ok(game.book.s.cuts==0 and game.book.s.pump==0 and not game.basin_engaged,"exploration leaves optional orchard untouched")
	var saved:=preload("res://basin/pilot_save.gd").new()
	saved.stem="user://qa-open-coast-%d"%Time.get_ticks_usec()
	ok(saved.write(game.book) and saved.latest().world==game.book.s,"QA slot write verifies same basin state")
	game.saves=saved
	game.show_title()
	ok(press("Continue from coast trailhead") and game.player.position==Open.FORK,"Continue loads a real save directly to the trailhead")
	print("WILDHAVEN OPEN COAST: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
