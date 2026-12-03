extends SceneTree
const State=preload("res://state.gd")
const Bearing=preload("res://expedition/field_bearing.gd")
var game:Node3D
var checks:int=0
var failures:int=0
func _initialize() -> void:
	call_deferred("run")
func check(ok:bool,why:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+why)
func run() -> void:
	if "--qa-fresh" not in OS.get_cmdline_user_args() or "--qa-campaign" in OS.get_cmdline_user_args():
		printerr("Run with -- --qa-fresh only to isolate saves.")
		quit(2)
		return
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	for i in range(30): await physics_frame
	# Real scene, resource line-of-sight and reach check, with deterministic selected ID.
	var p:=Vector3(4.10,game.ground(4.10,-2.02)+.08,-2.02)
	game.player.position=p
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.refresh_window()
	for i in range(10): await physics_frame
	var target:int=12 # loose flint; user report had a nearby fiber alternative
	check(game.resource_reachable(target),"flint reachable in reported neighborhood")
	if game.resource_reachable(target):
		var choice:Dictionary=game.interaction_choice(target)
		check(choice.get("kind")=="resource" and choice.get("index")==target,"explicit aim beats proximity choice")
		check(str(choice.get("text","")).contains("flint"),"prompt names the exact resource")
		var old_fiber:int=game.state.count("fiber")
		var old_stone:int=game.state.count("stone")
		game.execute_interaction(choice)
		check(game.state.count("stone")==old_stone+6 and game.state.count("fiber")==old_fiber,"action delivers displayed resource only")
		game.execute_interaction(choice)
		check(game.state.count("stone")==old_stone+6,"stale target cannot be collected twice")
	# Source-based compass fixture: early bench expenditure, wood renewal, finite stone.
	var s:=State.new()
	s.start(54321)
	s.world().removed["starter-11"]=160
	s.world().removed["starter-12"]=State.MAX_SAFE_TICK+1
	s.add("fiber",1)
	var flint: Dictionary=Bearing.target(s,Vector2.ZERO,Vector2(18,10),Vector2(9,1),game.STARTER)
	check(str(flint.get("title","")).to_lower().contains("flint"),"prefer available finite flint to waiting for driftwood")
	# Main added two alternate hand-flint sites. Exhaust them for the renewal case.
	s.world().removed["starter-15"]=State.MAX_SAFE_TICK+1
	s.world().removed["starter-16"]=State.MAX_SAFE_TICK+1
	var pin:Dictionary=Bearing.target(s,Vector2.ZERO,Vector2(18,10),Vector2(9,1),game.STARTER)
	check(str(pin.get("title","")).contains("160s"),"show earned-time wood renewal rather than a dead resource")
	s.advance(160)
	pin=Bearing.target(s,Vector2.ZERO,Vector2(18,10),Vector2(9,1),game.STARTER)
	check(str(pin.get("title","")).contains("Driftwood"),"renewal becomes selectable at its actual tick")
	check(s.count("wood")==0 and s.count("stone")==0,"compass never grants stock")
	game.handle_key(KEY_I)
	for i in range(8): await process_frame
	check(is_instance_valid(game.shell.stock_grid) and game.shell.stock_grid.get_child_count()==State.ITEMS.size(),"pack shows every item category")
	var axe:Button=game.shell.actions.get("craft-axe")
	check(is_instance_valid(axe) and axe.icon!=null and axe.text.contains("Need"),"recipe has a real illustration and readable shortage")
	print("WILDHAVEN PLAYER PASS v24: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
