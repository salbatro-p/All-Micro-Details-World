extends SceneTree
## Continuous input-driven smoke route; no teleport, inventory injection or artificial contacts.
## Actual native movie writer captures the same rendered world.
var game:Node3D
var frame_count:=0
var checks:=0
var failures:=0
var visible_frames:=0
var states:Dictionary={}
var contact_count:=0
var output:=""
var last_position:=Vector3.ZERO
var distance:=0.0
var max_step:=0.0
var started:=false
func check(ok:bool,label:String)->void:
	checks+=1
	print("P04 ROUTE ",label," ", "PASS" if ok else "FAIL")
	if not ok:failures+=1
func _initialize()->void:
	call_deferred("run")
func frame()->void:
	await physics_frame
	frame_count+=1
	var p:Vector3=game.player.global_position
	if started:
		var d:=p.distance_to(last_position)
		distance+=d
		max_step=maxf(max_step,d)
	last_position=p
	var review=game.avatar.production_review
	if is_instance_valid(review):
		if review.displayed:visible_frames+=1
		states[review.current]=int(states.get(review.current,0))+1
	contact_count=game.fieldcraft.contact_serial
func wait_frames(n:int)->void:
	for i in range(n):await frame()
func drive(action:String,n:int)->void:
	Input.action_press(action)
	await wait_frames(n)
	Input.action_release(action)
func approach(target:Vector2,stop:float)->bool:
	for i in range(600):
		var p:Vector3=game.player.global_position
		var offset:=target-Vector2(p.x,p.z)
		if offset.length()<=stop:
			Input.action_release("wild_forward")
			await wait_frames(15)
			return true
		game.yaw.rotation.y=atan2(-offset.x,-offset.y)
		Input.action_press("wild_forward")
		await frame()
	Input.action_release("wild_forward")
	return false
func finish()->void:
	for a in ["wild_forward","wild_back","wild_left","wild_right","wild_sprint","wild_jump","wild_dive","wild_gather"]:Input.action_release(a)
	var report:={"scope":"continuous input-driven opening route; camera aim assisted; not complete campaign or unaided play","checks":checks,"failures":failures,"physics_frames":frame_count,"simulation_seconds":frame_count/60.0,"distance_m":distance,"max_single_step_m":max_step,"p03_visible_frames":visible_frames,"states":states,"verified_strikes":contact_count}
	if not output.is_empty():
		var file:=FileAccess.open(output,FileAccess.WRITE)
		if file!=null:file.store_string(JSON.stringify(report,"\t"))
	print("P04 NATIVE ROUTE ",JSON.stringify(report))
	quit(1 if failures else 0)
func run()->void:
	if DisplayServer.get_name()=="headless" or not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		printerr("Native graphical isolated QA campaign required")
		quit(2)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--p04-report="):output=arg.trim_prefix("--p04-report=")
	if not output.is_absolute_path():
		quit(2)
		return
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	await wait_frames(120)
	started=true
	check(is_instance_valid(game.avatar.production_review),"P03 exact rig loaded")
	await wait_frames(120)
	await drive("wild_forward",45)
	Input.action_press("wild_sprint")
	await drive("wild_forward",45)
	Input.action_release("wild_sprint")
	await wait_frames(60)
	await drive("wild_back",45)
	game.handle_key(KEY_SPACE)
	await drive("wild_jump",20)
	await wait_frames(90)
	Input.action_press("wild_dive")
	await drive("wild_left",45)
	Input.action_release("wild_dive")
	await wait_frames(45)
	for index:int in [11,12,13]:
		var p:Vector3=game.resource_foot(index)
		var reached:=await approach(Vector2(p.x,p.z),1.0)
		check(reached and game.resource_reachable(index),"natural approach "+str(index))
		if reached and game.resource_reachable(index):
			var old:int=game.state.count(game.STARTER[index][2])
			game.execute_interaction({"kind":"resource","index":index})
			await wait_frames(60)
			check(game.state.count(game.STARTER[index][2])>old,"actual pickup "+str(index))
	game.handle_key(KEY_1)
	await wait_frames(90)
	check(game.state.world().buildings.has("axe"),"earned first axe from gathered ingredients")
	if game.state.world().buildings.has("axe"):
		var p:Vector3=game.resource_foot(0)
		var reached:=await approach(Vector2(p.x-1.05,p.z),.16)
		check(reached,"natural tree approach")
		if reached:
			game.yaw.rotation.y=-PI*.5
			game.pitch.rotation.x=-.18
			await wait_frames(30)
			var previous:int=game.fieldcraft.contact_serial
			var wood_before:int=game.state.count("wood")
			game.execute_interaction({"kind":"resource","index":0})
			await wait_frames(5)
			check(game.state.count("wood")==wood_before and game.fieldcraft.contact_serial==previous,"no early resource or contact")
			await wait_frames(70)
			check(game.fieldcraft.contact_serial>previous,"real verified axe contact")
			for i in range(2):
				game.execute_interaction({"kind":"resource","index":0})
				await wait_frames(65)
			check(game.state.count("wood")>wood_before,"wood after completed contacts")
	game.update_preference("reduced_motion",true)
	await drive("wild_back",45)
	await wait_frames(60)
	game.update_preference("reduced_motion",false)
	await wait_frames(120)
	check(visible_frames>0,"P03 visibly rendered in route")
	check(max_step<1.0,"no teleport or discontinuity during continuous route")
	finish()
