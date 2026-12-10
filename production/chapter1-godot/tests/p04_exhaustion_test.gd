extends SceneTree
## Native gameplay recovery fixture. Controlled test setup only, isolated campaign.
const DT:=1.0/60.0
var game:Node3D
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize()->void:
	call_deferred("run")
func wait_frames(n:int)->void:
	for i in range(n):await physics_frame
func run()->void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		quit(2)
		return
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.lock_input=true
	for i in range(90):
		await physics_frame
		game.step_traversal(Vector2.ZERO,false,false,false,DT)
	check(game.player.is_on_floor() and not game.inside_shelter,"actual stable ground")
	game.step_traversal(Vector2.ZERO,false,false,true,DT)
	check(game.contact.ducked and is_equal_approx(game.body_collider.shape.height,1.04),"actual short capsule")
	game.step_traversal(Vector2.ZERO,false,false,false,DT)
	check(not game.contact.ducked and is_equal_approx(game.body_collider.shape.height,1.8),"actual stand clearance")
	game.state.add("berries",2)
	game.state.add("water",2)
	var berries:int=game.state.count("berries")
	var water:int=game.state.count("water")
	game.state.health=0
	check(game.begin_exhaustion() and game.exhaustion_phase=="Collapse","ground exhaustion starts staged collapse")
	check(game.state.health==0 and game.state.count("berries")==berries and game.state.count("water")==water,"no early recovery cost")
	check(not game.save_pose_clear(),"no save during collapse")
	var states:Dictionary={}
	for i in range(150):
		await physics_frame
		states[game.exhaustion_phase]=true
	check(states.has("Unconscious") and states.has("RecoverRise"),"real unconscious and rise phases observed")
	check(game.exhaustion_phase.is_empty() and game.state.health>0,"transition terminates with recovered health")
	check(game.state.count("berries")==berries-1 and game.state.count("water")==water-1,"exactly one recovery transaction")
	check(game.save_pose_clear(),"ordinary save eligibility restored")
	await wait_frames(60)
	check(game.state.count("berries")==berries-1 and game.state.count("water")==water-1,"no repeated recovery cost")
	print("P04 EXHAUSTION ",JSON.stringify({"checks":checks,"failures":failures,"states":states.keys()}))
	quit(1 if failures else 0)
