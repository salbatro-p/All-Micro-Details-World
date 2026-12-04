extends SceneTree
const Chapter=preload("res://main.tscn")
const Build=preload("res://construction/build_ledger.gd")
const DT:=1.0/60.0
var game: Node3D
var checks:=0
var failures:=0
var capture:=false
var slot:=""
var reading:=false

func _initialize() -> void:
	call_deferred("run")

func ok(value: bool,why: String) -> void:
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL ",why)

func wait_frames(count: int) -> void:
	for i in range(count):
		await physics_frame

func open_project() -> void:
	game=Chapter.instantiate()
	game.qa_campaign_folder="user://qa-main-campaign-"+slot
	root.add_child(game)
	await wait_frames(28)

func click(id: String) -> bool:
	var button: Button=game.shell.actions.get(id)
	if not is_instance_valid(button) or button.disabled:
		return false
	button.pressed.emit()
	return true

func walk(points: Array[Vector2]) -> bool:
	for target in points:
		var reached:=false
		for i in range(565):
			await physics_frame
			var here:=Vector2(game.player.position.x,game.player.position.z)
			var to:=target-here
			if to.length()<.18:
				reached=true
				break
			game.step_traversal(to.normalized()*minf(1.0,to.length()*3.1),false,false,false,DT)
			game.refresh_window()
		if not reached:
			printerr("Walk stalled ",game.player.position," toward ",target)
			return false
	return true

func face(yaw: float) -> void:
	game.yaw.rotation.y=yaw
	game.avatar.rotation.y=yaw
	game.pitch.rotation.x=-.28

# Keep the real reach/occlusion and input handlers; explicitly aim before use.
func aim_resource(index: int) -> bool:
	await wait_frames(12)
	game.camera.look_at(game.resource_contact(index))
	var choice: Dictionary=game.interaction_choice(game.aimed_resource())
	return game.resource_reachable(index) and game.aimed_resource()==index and choice.get("kind")=="resource" and int(choice.get("index",-1))==index

func evidence(name: String) -> void:
	if not capture:
		return
	await wait_frames(10)
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	image.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	ok(image.save_jpg("res://build/"+name+".jpg",.90)==OK,"actual renderer frame "+name)

func writer() -> void:
	ok(game.shell.current=="title" and game.shell.visible and not game.profile_has_save,"fresh run starts at the real main.tscn campaign title")
	await evidence("campaign-main-title")
	ok(click("new") and game.story_playing() and not game.hud.visible,"New expedition starts skippable intro, not the journal gate")
	game.screen_story.advance(8.0)
	ok(game.state.tick==0 and not game.state.intro_complete and game.screen_story.copy.text.contains("ten years"),"cutscene tells the ten-year story without advancing simulation")
	await evidence("campaign-first-light-opening")
	game.screen_story.advance(30.0)
	ok(not game.story_playing() and game.state.intro_complete and game.expedition_started and game.hud.visible and not game.inside_shelter,"natural handoff opens the real playing campaign")
	game.lock_input=true
	await wait_frames(35)
	ok(game.state.occupied=="overworld" and game.state.bag.is_empty() and game.chunks.size()==25,"real streamed island, no supplies granted by fixture")
	await evidence("campaign-first-shore")
	game.step_traversal(Vector2.ZERO,false,false,true,DT)
	ok(game.contact.ducked and is_equal_approx(game.body_collider.shape.height,1.04),"same campaign's Ctrl/RB contact code crouches the real body")
	game.step_traversal(Vector2.ZERO,false,false,false,DT)
	ok(not game.contact.ducked and is_equal_approx(game.body_collider.shape.height,1.8),"returns to exact existing campaign capsule when clear")
	game.handle_key(KEY_V)
	await wait_frames(24)
	ok(game.camera_shoulder.position.x<-.25,"production shoulder switch is active")
	game.handle_key(KEY_V)
	await wait_frames(24)
	ok(await walk([Vector2(-1.10,-3.70)]),"walk to driftwood on actual island")
	ok(await aim_resource(11),"camera and normal interaction target loose driftwood")
	game.handle_key(KEY_E)
	ok(game.state.count("wood")==4,"E physically picks up loose timber")
	ok(await walk([Vector2(3.0,-2.10)]),"walk to flint")
	ok(await aim_resource(12),"camera and normal interaction target loose flint")
	game.handle_key(KEY_E)
	ok(game.state.count("stone")==6,"E physically picks up loose stone")
	ok(await walk([Vector2(1.0,.42),Vector2(0.0,2.70)]),"walk to reeds")
	ok(await aim_resource(13),"camera and normal interaction target reed fiber")
	game.handle_key(KEY_E)
	ok(game.state.count("fiber")==3,"E physically picks up fibre")
	game.handle_key(KEY_I)
	ok(game.shell.current=="kit" and click("craft-axe"),"actual Field Kit button assembles the axe")
	ok(game.state.world().buildings.has("axe") and game.state.count("wood")==2 and game.state.count("stone")==4,"recipe pays genuine gathered stock")
	game.resume_game()
	# Leave room for walk()'s .18m stopping tolerance inside the 1.36m bark reach.
	ok(await walk([Vector2(3.05,3.0)]),"walk to standing tree")
	face(-PI*.5)
	ok(game.fieldcraft.axe_in_reach(0),"standing timber is within actual axe bark reach")
	for i in range(3):
		ok(await aim_resource(0),"camera selects standing timber before contact "+str(i+1))
		game.handle_key(KEY_E)
		for n in range(33):
			game.fieldcraft.tick(DT,false)
			game.avatar.animate(DT,0.0,true,false)
			await physics_frame
	ok(game.state.count("wood")==8 and game.state.world().removed.has("starter-0"),"three real tool impacts remove standing wood")
	game.handle_key(KEY_I)
	ok(click("craft-bench") and game.state.world().buildings.has("bench"),"actual bench craft unlocks field construction")
	game.resume_game()
	ok(await walk([Vector2(1.1,4.8),Vector2(-3.3,5.2),Vector2(-8.55,5.1),Vector2(-12.2,4.0),Vector2(-17.38,4.0),Vector2(-17.38,-2.0)]),"walk from the gather site to a stable west-coast build site")
	face(-PI*.5)
	await wait_frames(27)
	game.handle_key(KEY_B)
	ok(game.builder.active,"normal build-mode input after crafting a bench")
	game.builder.tick(.1)
	var chosen: Dictionary=game.builder.target()
	ok(game.builder.check(chosen)=="","actual build site valid: "+game.builder.check(chosen))
	var id:=Build.key(chosen.x,chosen.z,chosen.y)
	game.handle_key(KEY_E)
	var made: Dictionary=Build.existing(game.state)
	ok(made.size()==1 and made.has(id) and game.state.count("wood")==2,"E places a solid deck and pays for it once")
	game.handle_key(KEY_B)
	await evidence("campaign-built-deck")
	game.show_shell("pause")
	ok(click("save") and game.shell.badge.text=="Checkpoint saved." and game.save_store.revision==1,"real pause Save writes verified slot")
	ok(click("title") and game.shell.current=="title" and game.save_store.revision==2,"Save and return to title leaves second valid disk revision")
	ok(click("quit"),"normal Quit exits campaign in writer process")

func reader() -> void:
	ok(game.shell.visible and game.shell.current=="title" and game.profile_has_save and game.save_store.revision==2,"independent new Godot process discovers the actual checkpoint")
	ok(click("continue") and game.expedition_started and not game.inside_shelter and not game.story_playing(),"Continue skips story and enters same island")
	game.lock_input=true
	await wait_frames(42)
	ok(game.state.seed_value==54321 and game.state.intro_complete,"same seed and completed opening")
	ok(game.state.count("wood")==2 and game.state.count("stone")==2 and game.state.count("fiber")==2,"reload preserves leftover stock exactly")
	ok(game.state.world().buildings.has("axe") and game.state.world().buildings.has("bench") and game.state.world().removed.has("starter-0"),"reload restores tool, bench and depletion")
	var made: Dictionary=Build.existing(game.state)
	ok(made.size()==1,"reload has exactly one saved construction, not a duplicated object")
	if made.size()==1:
		var id: String=made.keys()[0]
		var pos:=Build.origin(made[id])
		ok(game.builder.bodies.has(id),"construction rehydrated to a world body")
		var q:=PhysicsRayQueryParameters3D.create(pos+Vector3.UP*2.0,pos-Vector3.UP,1|32)
		var hit: Dictionary=game.get_world_3d().direct_space_state.intersect_ray(q)
		ok(not hit.is_empty() and hit.collider.get_meta("construction_id","")==id,"restored deck physically blocks the terrain ray")
	ok(game.player.position.distance_to(Vector3(-17.38,game.ground(-17.38,-2.0),-2.0))<.8,"Continue restores the saved build-site position")
	face(-PI*.5)
	await evidence("campaign-continue-restored")
	game.show_shell("pause")
	ok(click("save") and game.save_store.revision==3,"saving again overwrites only the alternating QA slot after reload")
	ok(game.shell.badge.text=="Checkpoint saved.","third checkpoint validates its real Windows readback")

func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--campaign-slot="):
			slot=a.trim_prefix("--campaign-slot=")
	if slot.length()!=12 or not slot.is_valid_hex_number(false) or "--qa-fresh" not in OS.get_cmdline_user_args() or "--qa-campaign" not in OS.get_cmdline_user_args():
		printerr("Integration QA requires a unique 12-digit hex slot and QA flags.")
		quit(2)
		return
	reading="--campaign-read" in OS.get_cmdline_user_args()
	capture="--campaign-render" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	await open_project()
	if reading:
		await reader()
	else:
		await writer()
	print("WILDHAVEN MAIN CAMPAIGN %s: %d checks, %d failures" % ["CONTINUE" if reading else "NEW/SAVE",checks,failures])
	quit(1 if failures else 0)
