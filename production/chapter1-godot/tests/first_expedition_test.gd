extends SceneTree
const State=preload("res://state.gd")
var game:Node3D
var checks:int=0
var failures:int=0
func _initialize() -> void:
	call_deferred("run")
func check(v:bool,n:String) -> void:
	checks+=1
	if not v:
		failures+=1
		printerr("FAIL: "+n)
func run() -> void:
	if "--qa-fresh" not in OS.get_cmdline_user_args() or "--qa-campaign" not in OS.get_cmdline_user_args():
		quit(2)
		return
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.shell.actions["new"].pressed.emit()
	game.screen_story.finish()
	game.lock_input=true
	for i in range(35): await physics_frame
	game.pending_mantle=true
	game.recenter_time=.32
	game.motion.request_jump()
	game.handle_key(KEY_I)
	check(not game.pending_mantle and game.recenter_time==0.0 and game.motion.queue==0.0,"opening kit discards deferred controls")
	check(game.shell.actions.has("opening-routes"),"optional choice available outdoors")
	game.shell.actions["opening-routes"].pressed.emit()
	check(game.shell.actions.has("opening-tools") and game.shell.actions.has("opening-food") and game.shell.actions.has("opening-coast"),"three routes, no forced choice")
	game.shell.actions["opening-food"].pressed.emit()
	check(game.opening_course=="food" and not game.shell.visible,"food choice resumes the world")
	var point:Dictionary=game.opening_waypoint(Vector2.ZERO)
	check(point.get("title","").begins_with("Forage"),"real food/water target")
	check(game.hud.objective.text=="Find food & water","chosen forage route overrides tool objective")
	game.handle_key(KEY_I)
	game.shell.actions["opening-routes"].pressed.emit()
	game.shell.actions["opening-coast"].pressed.emit()
	check(game.opening_course=="coast" and not game.opening_waypoint(Vector2.ZERO).is_empty(),"coast target")
	check(game.hud.objective.text=="Explore the coast","coast route overrides tool objective")
	if is_instance_valid(game.quartz_lookout):
		var pin:Dictionary=game.opening_waypoint(Vector2(41,12.5))
		check(pin.get("at")==game.QuartzLookout.OBS,"lower route points to actual lookout rather than broken bridge")
		check(not game.finish_opening_course("food","wrong route"),"wrong course cannot clear coast")
		check(game.opening_course=="coast","wrong route leaves selection intact")
	game.handle_key(KEY_I)
	game.shell.actions["opening-routes"].pressed.emit()
	game.shell.actions["opening-free"].pressed.emit()
	check(game.opening_course.is_empty(),"clear custom route")
	check(game.hud.objective.text=="Make your first tool","clearing route restores guidance")
	for seed in game.FIRST_LIGHT_SEEDS:
		var s:=State.new()
		s.start(seed)
		for i in [15,16]:
			var row:Array=game.STARTER[i]
			check(s.baseline(row[0],row[1],"overworld")>1.0,"new flint on starter land")
		# Abstract supply ledger fixture; actual traversability tested below.
		s.collect("starter-12","stone",6)
		s.collect("starter-11","wood",4)
		check(s.craft("kiln"),"kiln first")
		s.collect("starter-15","stone",6)
		s.collect("starter-16","stone",4)
		check(not s.collect("starter-15","stone",6),"finite flint cannot duplicate")
		s.advance(160)
		s.collect("starter-11","wood",4)
		s.collect("starter-13","fiber",3)
		check(s.craft("axe"),"recover axe after kiln")
		s.collect("starter-0","wood",6)
		check(s.craft("bench") and s.craft("hammer"),"recover bench and hammer without free stone")
	for i in [15,16]:
		var f:Vector3=game.resource_foot(i)
		# Try several plausible approach directions, avoid asserting an invented fixed ray.
		var reachable:=false
		for dir in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			var q:Vector3=f+dir*1.15
			q.y=game.ground(q.x,q.z)+.08
			game.player.position=q
			game.player.force_update_transform()
			await physics_frame
			reachable=reachable or game.resource_reachable(i)
		check(reachable,"actual resource reachable in QA seed: "+str(i))
	# Native integration fixtures: set up resources/position deliberately; not an unaided playthrough.
	if is_instance_valid(game.quartz_lookout):
		game.opening_course="coast"
		game.player.position=Vector3(0,game.ground(0,0)+.08,0)
		game.player.force_update_transform()
		game.execute_interaction({"kind":"lookout"})
		check(game.opening_course=="coast","distant lookout cannot complete route")
		var obs:Vector2=game.QuartzLookout.OBS
		game.player.position=Vector3(obs.x,game.ground(obs.x,obs.y)+.08,obs.y)
		game.player.force_update_transform()
		var before_tick:int=game.state.tick
		var before_bag:Dictionary=game.state.bag.duplicate(true)
		game.execute_interaction({"kind":"lookout"})
		check(game.opening_course.is_empty() and game.shell.current=="shore-view","actual lookout interaction ends optional bearing")
		check(game.state.tick==before_tick and game.state.bag==before_bag,"lookout gives no free resources or time")
		game.resume_game()
	game.opening_course="food"
	game.state.add("wood",3)
	game.state.add("stone",2)
	check(game.state.craft("camp"),"camp fixture construction")
	game.build_markers()
	check(game.garden.growth_sign.text=="EMPTY BED","empty bed visual state")
	game.state.add("berries",1)
	game.state.add("water",1)
	var bed:Vector2=game.CampGarden.SITE
	game.player.position=Vector3(bed.x,game.ground(bed.x,bed.y)+.08,bed.y)
	game.player.force_update_transform()
	game.show_shell("camp-garden")
	game.camp_garden_action("garden-plant")
	check(game.state.count("berries")==0 and game.state.count("water")==0,"plant consumes actual seed and water")
	check(game.opening_course=="food" and game.opening_waypoint(bed).is_empty(),"growth no longer sends player to forage")
	check(game.garden.growth_sign.text.begins_with("GROWING"),"planted bed indicates earned-time growth")
	game.state.advance(20)
	game.garden.refresh()
	check(game.garden.growth_sign.text=="2 BERRIES READY","ripe crop sign matches ledger")
	game.show_shell("camp-garden")
	game.camp_garden_action("garden-harvest")
	check(game.state.count("berries")==2 and game.state.world().farm.harvest==0,"harvest actual crop")
	check(game.opening_course.is_empty(),"harvest clears optional route")
	check(game.garden.growth_sign.text=="EMPTY BED","harvest visual state resets")
	game.show_shell("camp-garden")
	game.camp_garden_action("garden-harvest")
	check(game.state.count("berries")==2,"no repeated harvest")
	# Presentation-only fixture; not an inventory grant or player playtest.
	game.hud.clear_gather_receipt()
	game.hud.gather_receipt("wood",2,2)
	game.hud.gather_receipt("wood",3,5)
	check(game.hud.pickup_label.text=="+5 Wood  |  5 in pack","consecutive receipts aggregate actual gains")
	game.hud.gather_receipt("stone",1,1)
	check(game.hud.pickup_label.text=="+1 Stone  |  1 in pack","different material starts a new receipt")
	game.hud.craft_receipt("axe")
	game.hud.hide()
	game.hud._process(4.0)
	check(game.hud.receipt_remaining==3.5 and game.hud.pickup_label.text=="Field axe ready","craft receipt survives hidden menu time")
	game.hud.show()
	game.hud._process(4.0)
	check(not game.hud.pickup_panel.visible,"receipt expires during visible gameplay")
	game.hud.clear_gather_receipt()
	check(game.hud.receipt_remaining==0.0 and game.hud.pickup_material.is_empty(),"world transition clears receipt state")
	print("FIRST EXPEDITION: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
