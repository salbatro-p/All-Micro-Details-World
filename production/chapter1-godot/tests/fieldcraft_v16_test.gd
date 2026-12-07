extends SceneTree
const Motor=preload("res://physics/player_motion.gd")
const Bindings=preload("res://presentation/input_bindings.gd")
const State=preload("res://state.gd")
const Solid=preload("res://physics/world_solids.gd")
const DT := 1.0/60.0
const Effects=preload("res://presentation/contact_effect_pool.gd")
const Gather=preload("res://fieldcraft/gather_actions.gd")
var game: Node3D
var tests:=0
var errors:=0
var capture:=false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,name: String) -> void:
	tests+=1
	if not ok:
		errors+=1
		printerr("FAIL: ",name)

func tick(n: int) -> void:
	for i in range(n):
		await physics_frame

func pose(x: float,z: float,yaw: float=0.0,pitch: float=-.22) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+.079,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.avatar.rotation.y=yaw
	game.yaw.rotation.y=yaw
	game.pitch.rotation.x=pitch
	game.refresh_window()
	await tick(29)

func interact() -> void:
	var e := InputEventKey.new()
	e.physical_keycode=KEY_E
	e.pressed=true
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	e=InputEventKey.new()
	e.physical_keycode=KEY_E
	e.pressed=false
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func held_mouse(value: bool) -> void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=value
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func held_trigger(value: float) -> void:
	var e:=InputEventJoypadMotion.new()
	e.device=0
	e.axis=JOY_AXIS_TRIGGER_RIGHT
	e.axis_value=value
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func aim_for(i: int) -> bool:
	for p in [-.13,-.21,-.29,-.37,-.45,-.53]:
		game.pitch.rotation.x=p
		await tick(4)
		if game.aimed_resource()==i:
			return true
	return false

func snap(file: String) -> void:
	if not capture:
		return
	game._refresh_ui()
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(1160,653,Image.INTERPOLATE_LANCZOS)
	check(frame.save_jpg("res://build/"+file+".jpg",.88)==OK,"visible frame "+file)

func verify_contact_presentation() -> void:
	var pool:=Effects.new()
	root.add_child(pool)
	check(pool.get_child_count()==6 and pool.slots.size()==6,"six bounded contact groups are prepared")
	var snapshot: Dictionary=game.state.snapshot()
	for i in range(25):
		pool.emit_hit(Vector3(i,2,0),"wood",Vector3.RIGHT,false)
	check(pool.active_count==2 and pool.get_child_count()==6 and pool.emitted==25,"repeated contact reuses groups without new nodes")
	var latest: MultiMeshInstance3D=pool.slots[0].visual
	check(latest.multimesh.visible_instance_count==12,"full impact uses bounded fragment count")
	pool.emit_hit(Vector3.ZERO,"quartz",Vector3.ZERO,true)
	var calm: MultiMeshInstance3D=pool.slots[4].visual
	check(calm.multimesh.visible_instance_count==3,"reduced motion keeps a restrained contact effect")
	pool.advance(.5)
	check(pool.active_count==0 and not pool.is_processing(),"completed effects stop all updates")
	pool.emit_hit(Vector3.ZERO,"stone",Vector3.ZERO,false)
	pool.clear()
	check(pool.active_count==0 and pool.get_child_count()==6,"world reset clears visuals without reallocating")
	check(game.state.snapshot()==snapshot,"visual contact inspection cannot mutate the world")
	for material: String in Effects.TYPES:
		var first:=Gather.make_impact(material,0)
		var second:=Gather.make_impact(material,1)
		check(first.data.size()==2320 and first.data!=second.data and first.data==Gather.make_impact(material,0).data,"deterministic distinct contact audio: "+material)
	pool.free()

func run() -> void:
	capture="--capture-v16" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	verify_contact_presentation()
	await tick(33)
	game._refresh_ui()
	check(game.hud.bearing.text.contains("Reed Fiber"),"first-tool compass selects the nearest available missing hand resource at spawn")
	check(not game.state.craft("hammer"),"hammer cannot skip the bench")
	await pose(-1.10,-3.7,PI*.5,-.34)
	interact()
	check(game.state.count("wood")==4 and game.state.world().removed.has("starter-11"),"one hand pickup yields loose driftwood, not a tree")
	interact()
	check(game.state.count("wood")==4,"repeat foraging cannot duplicate removed wood")
	await pose(3.0,-2.1)
	interact()
	check(game.state.count("stone")==6,"loose flint reduces early grind without mining a seam")
	await pose(0.0,3.0)
	interact()
	check(game.state.count("fiber")==3,"hand source supplies actual axe rope")
	await pose(2.72,3.0,-PI/2)
	check(await aim_for(0),"camera can select standing timber")
	check(game.fieldcraft.prompt(0,false).contains("Needs Field axe"),"wrong tool readable at target")
	check(not game.avatar.axe_model.visible and game.hud.tool_labels["axe"].text.contains("NOT CRAFTED"),"no fake owned or visible axe before crafting")
	await snap("field-tool-before")
	interact()
	check(game.fieldcraft.pending==-1 and game.state.count("wood")==4,"mature tree cannot be looted by hand")
	game.handle_key(KEY_1)
	check(game.state.world().buildings.has("axe") and game.state.count("wood")==2 and game.state.count("stone")==4,"craft consumes actual early resources")
	check(game.avatar.axe_model.visible and game.hud.tool_labels["axe"].text.contains("IN HAND"),"owned axe visible at rest and HUD agrees")
	await snap("field-tool-axe-ready")
	interact()
	for n in range(5):
		game.fieldcraft.tick(DT,false)
		game.avatar.animate(DT,0.0,true,false)
		await physics_frame
	check(game.fieldcraft.pending==0 and not game.fieldcraft.marks.has(0),"tool here winds up before the impact")
	check(game.avatar.axe_model.visible,"equipped tool is shown mid-swing")
	await snap("v17-chop-contact")
	var blocker:=Solid.body(game.scene_world,"HarvestLineBlock")
	var base:float=game.ground(3.3,3.0)
	Solid.box(blocker,Vector3(3.3,base+.78,3),Vector3(.13,1.6,1.1))
	await tick(3)
	game.fieldcraft.tick(.20,false)
	check(game.fieldcraft.pending==-1 and game.state.count("wood")==2 and not game.fieldcraft.marks.has(0),"a wall inserted at wind-up cancels contact")
	blocker.queue_free()
	await tick(4)
	game.lock_input=false
	held_mouse(true)
	await tick(19)
	check(game.state.count("wood")==2 and game.fieldcraft.marks.get(0,0)==1,"a partial chop marks the tree without granting wood")
	check(game.local_markers.has_node("HarvestTree_0/FreshCuts"),"a cut is drawn on the living tree")
	check(game.contact_marker.text=="1 / 3" and game.fieldcraft.impact_target==0,"confirmed contact advances the world cue on the right target")
	check(game.hud.harvest_count==1 and game.hud.harvest_required==3 and game.hud.harvest_resource=="wood","HUD uses committed strikes, not animation progress")
	await snap("harvest-first-cut")
	await tick(54)
	held_mouse(false)
	check(game.local_markers.has_node("HarvestStump_0/StumpSolid"),"the cut tree leaves a solid stump")
	check(game.hud.pickup_label.text=="+6 Wood  |  8 in pack" and game.hud.pickup_panel.visible,"success displays exact gain and true pack total")
	if capture:
		check(game.scene_world.has_node("FelledTreeVisual"),"the felled canopy is still visible after completion")
	await tick(18)
	await snap("harvest-fall-and-receipt")
	game.lock_input=true
	check(game.state.count("wood")==8 and game.state.world().removed.has("starter-0"),"normal held mouse input delivers exactly three axe contacts")
	check(not is_instance_valid(game.local_markers.get_node_or_null("ResourceTrunk_0")),"harvest removes the matching physical tree")
	interact()
	check(game.state.count("wood")==8,"the stump cannot grant the same wood twice")
	game.handle_key(KEY_3)
	game.handle_key(KEY_I)
	var hammer_button: Button=game.shell.actions.get("craft-hammer")
	check(is_instance_valid(hammer_button) and not hammer_button.disabled,"workshop opens a craftable hammer in Field Kit")
	if is_instance_valid(hammer_button):
		hammer_button.pressed.emit()
	game.resume_game()
	check(game.state.world().buildings.has("hammer") and game.state.count("wood")==2 and game.state.count("stone")==0,"stone hammer is paid for through live Kit")
	await pose(9.0,2.66,0.0,-.27)
	check(await aim_for(5),"native camera targets a known quartz vein")
	game._refresh_ui()
	check(game.avatar.hammer_model.visible and not game.avatar.axe_model.visible and game.hud.tool_labels["hammer"].text.contains("IN HAND"),"auto-equipped hammer at quartz without a new key or mixed visual")
	await snap("field-tool-hammer-ready")
	game.lock_input=false
	held_trigger(.13)
	await tick(19)
	check(game.fieldcraft.pending==-1 and game.state.count("quartz")==0,"trigger below its deadzone cannot start mining")
	check(game.contact_marker.text=="0 / 2" and game.avatar.hammer_model.visible,"the idle hammer and unstruck quartz cue remain visible")
	held_trigger(.88)
	await tick(19)
	check(game.state.count("quartz")==0 and int(game.fieldcraft.marks.get(5,0))==1,"first hammer hit leaves visible partial progress, not whole vein loot")
	await snap("v17-quartz-contact")
	await tick(35)
	held_trigger(0.0)
	game.lock_input=true
	check(game.state.count("quartz")==4 and game.state.knowledge.quartz_observed,"second normal controller trigger impact extracts quartz and records evidence")
	check(game.hud.pickup_label.text=="+4 Quartz  |  4 in pack","mining receipt agrees with quartz balance")
	game.update_preference("toggle_gather",true)
	await pose(-5.0,2.74,0.0)
	check(await aim_for(10),"native camera selects the west rock seam")
	game.lock_input=false
	held_mouse(true)
	await tick(2)
	held_mouse(false)
	await tick(19)
	check(game.fieldcraft.repeat_target==10 and int(game.fieldcraft.marks.get(10,0))==1 and game.fieldcraft.prompt(10,false).contains("Tap"),"toggle gather continues after releasing the button")
	held_mouse(true)
	await tick(2)
	held_mouse(false)
	await tick(40)
	game.lock_input=true
	check(game.fieldcraft.repeat_target==-1 and int(game.fieldcraft.marks.get(10,0))==1 and game.state.count("stone")==0,"second tap stops, without finishing the seam")
	game.update_preference("toggle_gather",false)
	var fresh:=State.new()
	check(fresh.restore(JSON.parse_string(JSON.stringify(game.state.snapshot()))) and fresh.world().buildings.has("hammer") and fresh.count("quartz")==4,"tools and harvested material survive actual serialized snapshot")
	var bad: Dictionary=game.state.snapshot()
	bad.worlds.overworld.buildings.erase("bench")
	check(not fresh.restore(bad),"checkpoint cannot manufacture a hammer without the workshop tier")
	var weak:=Bindings.look_curve(Vector2(.28,0.0))
	check(weak.length()<.20 and weak.length()>.05 and Bindings.look_curve(Vector2(1.0,0.0)).is_equal_approx(Vector2.RIGHT),"stick curve permits fine aim without taking away full-speed turning")
	var baseline_v:=Vector2.ZERO
	var current_v:=Vector2.ZERO
	var new_at:=0
	var old_at:=0
	for frame in range(1,36):
		baseline_v=baseline_v.move_toward(Vector2(RUN_SPEED(),0),14.5*DT)
		current_v=Motor.planar_velocity(current_v,Vector2.RIGHT,true,true,DT)
		if old_at==0 and baseline_v.length()>=.9*RUN_SPEED():
			old_at=frame
		if new_at==0 and current_v.length()>=.9*RUN_SPEED():
			new_at=frame
	check(new_at>0 and new_at<old_at,"sprint ramp-up reaches 90% speed sooner without changing top speed")
	print("FIELDCRAFT CONTROL: 90% sprint at ",old_at," -> ",new_at," frames at 60Hz (motor fixture)")
	print("WILDHAVEN FIELDCRAFT V16: %d checks, %d failures" % [tests,errors])
	quit(1 if errors else 0)

func RUN_SPEED() -> float:
	return Motor.RUN
