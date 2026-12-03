extends SceneTree
## Native checks for contact pose and policy in the actual Chapter I scene.
const DT := 1.0/60.0
const AXIS := Vector3(.20,2.25,.20)
var game: Node3D
var checks:=0
var failures:=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",message)

func place(index: int, offset: Vector3) -> void:
	var p: Vector3=game.resource_foot(index)+offset
	game.player.position=Vector3(p.x,game.ground(p.x,p.z)+.079,p.z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=atan2(offset.x,offset.z)
	game.pitch.rotation.x=-.18
	game.avatar.cancel_harvest()
	game.fieldcraft.reset()
	game.refresh_window()
	for frame in range(5):
		await physics_frame

func run() -> void:
	var capture: bool="--capture-axe" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	for frame in range(30):
		await physics_frame
	game.state.world().buildings["axe"]=true
	var max_gap:=0.0
	for index: int in [0,1,9]:
		for offset: Vector3 in [Vector3.LEFT*1.31,Vector3.BACK*1.05]:
			await place(index,offset)
			check(game.resource_reachable(index),"LOS from test approach %d %s" % [index,offset])
			game.fieldcraft.request(index)
			check(game.fieldcraft.pending==index,"valid axe wind-up %d %s" % [index,offset])
			for n in range(8):
				game.fieldcraft.tick(DT,false)
				game.avatar.animate(DT,0.0,true,false)
			check(not game.fieldcraft.marks.has(index),"no damage before contact")
			game.fieldcraft.tick(DT,false)
			game.avatar.animate(DT,0.0,true,false)
			check(game.fieldcraft.marks.get(index,0)==1 and game.avatar.axe_model.visible,"real accepted hit and visible axe")
			var blade: Vector3=game.avatar.axe_edge_world()
			var foot: Vector3=game.resource_foot(index)
			var gap: float=blade.distance_to(game.fieldcraft.bark_contact(index))
			var radial: float=(blade-foot).slide(AXIS.normalized()).length()
			max_gap=maxf(max_gap,gap)
			check(gap<=.035 and absf(radial-.125)<=.035,"blade within 3.5 cm of actual bark: %.4f m at %d %s" % [gap,index,offset])
			check(is_equal_approx(game.avatar.forearms[1].position.length(),game.avatar.UPPER_ARM) and is_equal_approx(game.avatar.axe_model.position.length(),game.avatar.LOWER_ARM),"no stretching either arm segment")
			if capture and index==0 and offset.x<0.:
				game._refresh_ui()
				for frame in range(7):
					await physics_frame
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_jpg("res://.godot/axe-on-bark.jpg",.92)==OK,"save actual Windows impact frame")
			for n in range(25):
				game.fieldcraft.tick(DT,false)
				game.avatar.animate(DT,0.0,true,false)
			check(game.avatar.harvest_motion==0.0 and is_zero_approx(game.avatar.torso.position.z),"torso and arm settle after hit")
	await place(0,Vector3.LEFT*2.10)
	check(game.resource_reachable(0) and not game.fieldcraft.axe_in_reach(0),"the target can be announced outside physical chopping range")
	game.fieldcraft.request(0)
	check(game.fieldcraft.pending==-1 and not game.fieldcraft.marks.has(0),"no ghost chop from outside reach")
	await place(0,Vector3.LEFT*1.05)
	game.fieldcraft.request(0)
	check(game.fieldcraft.pending==0,"valid strike starts before cancellation")
	var exit_point: Vector3=game.resource_foot(0)+Vector3.LEFT*2.1
	game.player.position=Vector3(exit_point.x,game.ground(exit_point.x,exit_point.z)+.079,exit_point.z)
	game.player.force_update_transform()
	game.fieldcraft.tick(DT,false)
	check(game.fieldcraft.pending==-1 and game.avatar.harvest_motion==0.0 and not game.fieldcraft.marks.has(0),"stepping out cancels pose and hit")
	print("WILDHAVEN AXE CONTACT: %d checks, %d failures; max gap %.4f m" % [checks,failures,max_gap])
	quit(1 if failures else 0)
