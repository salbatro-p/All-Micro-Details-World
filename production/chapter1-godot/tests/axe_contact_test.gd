extends SceneTree
## Native checks for contact pose and policy in the actual Chapter I scene.
const DT := 1.0/60.0
const AXIS := Vector3(.20,2.25,.20)
var game: Node3D
var checks:=0
var failures:=0
var capture:=false
var strip: Image
var evidence_row:=false
const TILE:=Vector2i(640,360)

func capture_phase(side: float, phase: int) -> void:
	if not evidence_row:
		return
	game._refresh_ui()
	await RenderingServer.frame_post_draw
	var frame:=root.get_texture().get_image()
	frame.resize(TILE.x,TILE.y,Image.INTERPOLATE_LANCZOS)
	frame.convert(Image.FORMAT_RGB8)
	strip.blit_rect(frame,Rect2i(Vector2i.ZERO,TILE),Vector2i(phase*TILE.x,(0 if side<0. else 1)*TILE.y))

func screen_clearance(side: float) -> float:
	var eye: Vector3=game.avatar.torso.to_global(Vector3(0,.70,0))
	var edge: Vector3=game.avatar.axe_edge_world()
	return side*(game.camera.unproject_position(edge).x-game.camera.unproject_position(eye).x)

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
	capture="--capture-axe" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	if capture:
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
		root.size=Vector2i(1280,720)
		strip=Image.create_empty(TILE.x*3,TILE.y*2,false,Image.FORMAT_RGB8)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	if game.integrated:
		game.shell.actions["new"].pressed.emit()
		game.screen_story.finish()
	game.lock_input=true
	for frame in range(30):
		await physics_frame
	game.state.world().buildings["axe"]=true
	var max_gap:=0.0
	var min_wind:=INF
	var min_return:=INF
	for side: float in ([-1.0,1.0] if game.integrated else [1.0]):
		game.shoulder_sign=side
		for index: int in [0,1,9]:
			for offset: Vector3 in [Vector3.LEFT*1.31,Vector3.BACK*1.05]:
				await place(index,offset)
				for frame in range(20):
					await physics_frame
				evidence_row=capture and index==0 and offset.x<0
				check(game.resource_reachable(index),"LOS from test approach %d %s" % [index,offset])
				game.fieldcraft.request(index)
				check(game.fieldcraft.pending==index,"valid axe wind-up %d %s" % [index,offset])
				var hand:=0 if side<0. else 1
				check(game.avatar.axe_hand==hand and game.avatar.axe_model.get_parent()==game.avatar.forearms[hand],"axe uses the visible shoulder without duplicate tools")
				for n in range(8):
					game.fieldcraft.tick(DT,false)
					game.avatar.animate(DT,0.0,true,false)
					if n==4:
						if index==0:
							var width:=screen_clearance(side)
							min_wind=minf(min_wind,width)
							check(width>29.,"wind-up clears head to active side: %.1f px" % width)
						await capture_phase(side,0)
				check(not game.fieldcraft.marks.has(index),"no damage before contact")
				game.fieldcraft.tick(DT,false)
				game.avatar.animate(DT,0.0,true,false)
				check(game.fieldcraft.marks.get(index,0)==1 and game.avatar.axe_model.visible,"real accepted hit and visible axe")
				var blade: Vector3=game.avatar.axe_edge_world()
				var foot: Vector3=game.resource_foot(index)
				var gap: float=blade.distance_to(game.fieldcraft.bark_contact(index))
				var radial: float=(blade-foot).slide(AXIS.normalized()).length()
				max_gap=maxf(max_gap,gap)
				check(gap<=.035 and absf(radial-.125)<=.035,"blade within 3.5 cm of bark: %.4f m" % gap)
				check(is_equal_approx(game.avatar.forearms[hand].position.length(),game.avatar.UPPER_ARM) and is_equal_approx(game.avatar.axe_model.position.length(),game.avatar.LOWER_ARM),"no stretching either arm segment")
				await capture_phase(side,1)
				for n in range(25):
					game.fieldcraft.tick(DT,false)
					game.avatar.animate(DT,0.0,true,false)
					if n==6:
						if index==0:
							var width:=screen_clearance(side)
							min_return=minf(min_return,width)
							check(width>20.,"return clears head to active side: %.1f px" % width)
						await capture_phase(side,2)
				check(game.avatar.harvest_motion==0.0 and is_zero_approx(game.avatar.torso.position.z),"torso and arm settle after hit")
	print("AXE FRAMING: shortest wind-up %.1f px, return %.1f px" % [min_wind,min_return])
	if capture:
		check(strip.save_jpg("res://.godot/axe-motion-strip.jpg",.92)==OK,"saved real rendered wind-up, hit and recovery for both shoulders")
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
