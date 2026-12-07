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
	# Controller-accessible supply actions use the same amounts and costs as hotkeys.
	game.state.food = 91
	game.state.water = 60
	game.state.add("berries",2)
	game.state.add("water",2)
	game.show_shell("kit")
	var eat: Button=game.shell.actions.get("kit-eat")
	var drink: Button=game.shell.actions.get("kit-drink")
	check(is_instance_valid(eat) and not eat.disabled and eat.icon != null,"illustrated eat action available in field kit")
	check(is_instance_valid(drink) and not drink.disabled and drink.icon != null,"illustrated drink action available in field kit")
	check(game.shell.supply_actions.is_ancestor_of(drink) and not game.shell.kit_scrolls["survivor"].is_ancestor_of(drink),"drink stays pinned above survivor scroll")
	check(drink.get_theme_constant("icon_max_width")==28 and drink.expand_icon and drink.autowrap_mode==TextServer.AUTOWRAP_OFF,"drink uses bounded icon and one-line label")
	var berries_before: int=game.state.count("berries")
	var water_before: int=game.state.count("water")
	if is_instance_valid(eat):
		eat.pressed.emit()
	check(game.state.food == 100 and game.state.count("berries")==berries_before-1,"eat caps food and spends exactly one berry")
	var full_eat: Button=game.shell.actions.get("kit-eat")
	check(is_instance_valid(full_eat) and full_eat.disabled,"full food disables eat action")
	game.route_menu("kit-eat")
	check(game.state.count("berries")==berries_before-1,"repeated full food request spends nothing")
	drink=game.shell.actions.get("kit-drink")
	if is_instance_valid(drink):
		drink.pressed.emit()
	check(game.state.water==95 and game.state.count("water")==water_before-1,"drink restores 35 and spends one water")
	game.route_menu("kit-drink")
	check(game.state.water==100 and game.state.count("water")==water_before-2,"second drink caps at full")
	game.route_menu("kit-drink")
	check(game.state.count("water")==water_before-2,"full hydration spends nothing")
	for i in range(5): await process_frame
	check(game.shell.kit_selected=="water" and root.gui_get_focus_owner()==game.shell.actions.get("stock-water"),"capped hydration preserves supply focus in current pack")
	game.show_shell("opening-routes")
	for i in range(5): await process_frame
	check(game.shell.route_grid.get_child_count()==4,"all four optional routes share a comparison grid")
	print("WILDHAVEN PLAYER PASS v24: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
