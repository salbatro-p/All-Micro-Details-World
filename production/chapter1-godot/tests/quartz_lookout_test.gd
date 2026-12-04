extends SceneTree
const Look=preload("res://campaign/quartz_lookout.gd")
const DT:=1.0/60.0
var game: Node3D
var site: Node3D
var checks:=0
var failures:=0
var render:=false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,detail: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+detail)

func ticks(n: int) -> void:
	for i in n:
		await physics_frame

func relocate(to: Vector2) -> void:
	game.player.position=Vector3(to.x,game.ground(to.x,to.y)+.10,to.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.motion.reset()
	game.refresh_window()
	await ticks(19)

func walk(to: Vector2) -> bool:
	for i in range(345):
		await physics_frame
		var here:=Vector2(game.player.position.x,game.player.position.z)
		var offset:=to-here
		if offset.length()<.22:
			return true
		game.step_traversal(offset.normalized()*minf(1.,offset.length()*4.5),false,false,false,DT)
		game.refresh_window()
	printerr("Stalled ",game.player.position," -> ",to)
	return false

func photo(file: String) -> void:
	if not render:
		return
	await ticks(10)
	await RenderingServer.frame_post_draw
	var p:=root.get_texture().get_image()
	p.resize(900,506,Image.INTERPOLATE_LANCZOS)
	check(p.save_jpg("res://build/"+file+".jpg",.80)==OK,"visible "+file)

func click(id: String) -> bool:
	var control: Button=game.shell.actions.get(id)
	if control==null or control.disabled:
		return false
	control.grab_focus()
	control.pressed.emit()
	return true

func supply(i: int) -> void:
	var at: Vector3=game.resource_foot(i)
	await relocate(Vector2(at.x,at.z+.60))
	game.camera.look_at(game.resource_contact(i))
	check(game.aimed_resource()==i and game.resource_reachable(i),"explicit visible loose supply "+str(i))
	game.handle_key(KEY_E)

func run() -> void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	render=DisplayServer.get_name()!="headless"
	if render:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.update_preference("exploration_hints",false)
	game.lock_input=true
	await ticks(40)
	site=game.quartz_lookout
	if not is_instance_valid(site):
		check(false,"Lookout loaded in normal Chapter I")
		quit(1)
		return
	await relocate(Vector2(40.05,12.5))
	check(site.at_observation(game.player.position),"near the physical survey mount")
	game.handle_key(KEY_E)
	check(game.shell.current=="shore-view" and site.scope.is_current() and not click("scope-lens"),"unaided view works and lens needs real craft")
	var original: Transform3D=site.scope.global_transform
	var wide: float=site.scope.fov
	var tick: int=game.state.tick
	var line:=PhysicsRayQueryParameters3D.create(site.scope.global_position,site.distant+Vector3(0,.22,0),1)
	line.exclude=[game.player.get_rid()]
	check(game.get_world_3d().direct_space_state.intersect_ray(line).is_empty(),"a line of sight crosses the trail to the opening")
	await photo("quartz-lookout-before")
	await ticks(95)
	check(game.state.tick==tick,"station freezes the world like other in-play panels")
	game.back_or_pause()
	check(game.camera.is_current() and not game.shell.visible,"leaving restores the normal game camera")
	var sheltered:=true
	for dest: Vector2 in [Vector2(43.5,9.1),Vector2(47.6,7.7),Vector2(52.3,7.1),Vector2(57,8),Vector2(62.2,9),Vector2(66.7,12.4),Vector2(70.05,12.6)]:
		if not await walk(dest):
			sheltered=false
			break
		if dest.is_equal_approx(Vector2(66.7,12.4)):
			game.yaw.rotation.y=-PI*.5
			game.avatar.rotation.y=-PI*.5
			game._refresh_ui()
			await photo("quartz-inlet-on-foot")
	check(sheltered and site.at_marker(game.player.position),"the lower route reaches the old mark without a lens")
	game.handle_key(KEY_E)
	check(game.message.contains("wave scratched") and not game.state.world().buildings.has("lens"),"the inscription is a world discovery, not a lens or quest gate")
	check(site.breeze(Vector3(48,0,8),2.0)==Vector2.ZERO and site.breeze(Vector3(48,0,12.5),2.0).length()>.5,"wind distinguishes the exposed ridge from shelter")
	check(site.wind_reading(Vector3(48,0,8),2.0).contains("outside"),"lower trail explains actual lack of drift")
	check(site.wind_reading(Vector3(48,0,12.5),2.0).contains("pushes sideways"),"strong wind reading matches actual drift")
	check(site.wind_reading(Vector3(48,0,12.5),6.0).contains("light wind"),"light wind reading")
	check(site.wind_reading(Vector3(0,0,0),2.0).is_empty(),"no distant wind hints")
	var heading:float=Look.ribbon_heading()
	var direction:=Vector2(cos(heading),-sin(heading))
	check(direction.dot(Look.DRIFT.normalized())>.999,"ribbon points along real drift")
	var previous_reduced:bool=game.prefs.values.reduced_motion
	game.prefs.values.reduced_motion=true
	site.signal_wind(2.0)
	var strong_angle:float=site.ribbons[0].rotation.z
	site.signal_wind(6.0)
	check(strong_angle>site.ribbons[0].rotation.z,"strong wind straightens ribbon even with reduced motion")
	check(is_equal_approx(site.ribbons[0].rotation.y,heading),"reduced motion removes directional flutter")
	game.prefs.values.reduced_motion=previous_reduced
	site.signal_wind(2.0)
	check(site.ridge_signal.text.contains("STRONG WIND"),"local sign matches strong drift")
	site.signal_wind(6.0)
	check(site.ridge_signal.text.contains("LIGHT WIND"),"local sign matches weak drift")
	await supply(11)
	await supply(12)
	game.player.position=Vector3(10,game.stone_relay.top+.02,-8.54)
	game.player.force_update_transform()
	await ticks(6)
	# A nearby resource under the old camera ray has priority over the relay.
	game.camera.look_at(game.player.position+Vector3.UP*12.0)
	check(game.interaction_choice(game.aimed_resource()).get("kind")=="relay","normal E resolves the salvage cache")
	game.handle_key(KEY_E)
	check(game.state.count("wood")==8 and game.state.count("stone")==9,"real salvage and loose materials supply workbench and hammer")
	game.handle_key(KEY_I)
	check(click("craft-bench") and click("craft-hammer"),"craft bench then hammer in the existing Field Kit")
	game.resume_game()
	await relocate(Vector2(40.05,12.5))
	var ridge:=await walk(Vector2(40.22,13.67)) and await walk(Vector2(44.4,12.57)) and await walk(Vector2(49.4,12.5)) and await walk(Vector2(54,12.5)) and await walk(Vector2(54,10.84))
	check(ridge and game.resource_reachable(Look.SAMPLE_ID),"the full exposed approach reaches the coastal quartz")
	game._refresh_ui()
	await photo("quartz-lookout-sample")
	for n in range(2):
		game.camera.look_at(game.resource_contact(Look.SAMPLE_ID))
		check(game.aimed_resource()==Look.SAMPLE_ID,"normal E selects actual quartz sample")
		game.handle_key(KEY_E)
		for i in range(29):
			game.fieldcraft.tick(DT,false)
			await physics_frame
	check(game.state.count("quartz")==4 and game.state.knowledge.get("quartz_observed",false),"actual two hammer impacts yield the real sample")
	var long_ridge:=await walk(Vector2(54,12.5)) and await walk(Vector2(59,12.5)) and await walk(Vector2(66.0,12.5)) and await walk(Vector2(70.05,12.6))
	check(long_ridge and site.at_marker(game.player.position),"the exposed route also reaches the open monument before any lens")
	await relocate(Vector2(2.75,1.2))
	game.handle_key(KEY_I)
	check(click("craft-lens") and game.state.world().buildings.has("lens") and game.state.count("quartz")==2 and game.state.count("wood")==0,"the camp Field Kit crafts the lens at its existing resource cost")
	game.resume_game()
	await relocate(Vector2(40.05,12.5))
	game.handle_key(KEY_E)
	check(click("scope-lens") and site.scope.fov<wide*.5 and site.scope.global_transform.is_equal_approx(original),"real optical zoom changes FOV from exactly the same point")
	await photo("quartz-lookout-after")
	check(click("scope-eye") and is_equal_approx(site.scope.fov,wide),"unaided preview remains available after crafting")
	check(not game.is_gateway_open() and not game.state.knowledge.has("optics_tested"),"viewing never advances the existing scientific experiment or the sealed arch")
	game.back_or_pause()
	print("WILDHAVEN QUARTZ LOOKOUT: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

