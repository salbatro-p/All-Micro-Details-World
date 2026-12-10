extends SceneTree
const Rules = preload("res://settlement/works_ledger.gd")
const State = preload("res://state.gd")
const Asag = preload("res://asag.gd")
const Survey = preload("res://expedition/survey_ledger.gd")
const Checkpoint = preload("res://checkpoint.gd")
var game: Node3D
var pass_count := 0
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,what: String) -> void:
	pass_count+=1
	if not ok:
		failed+=1
		printerr("FAIL: ",what)

func place(x: float,z: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+0.08,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.refresh_window()

func settle(n: int) -> void:
	for i in range(n):
		await physics_frame

func move_to(x:float,z:float) -> bool:
	for i in range(280):
		await physics_frame
		var delta := Vector2(x-game.player.position.x,z-game.player.position.z)
		if game.works_view.near(game.player.position):
			return true
		game.step_traversal(delta.normalized(),false,false,false,1.0/60.0)
	return false

func approach_resource(index:int) -> bool:
	var r: Array=game.STARTER[index]
	for offset:Vector2 in [Vector2(-.9,0),Vector2(0,.9),Vector2(.9,0),Vector2(0,-.9)]:
		place(float(r[0])+offset.x,float(r[1])+offset.y)
		game.yaw.rotation.y=atan2(offset.x,offset.y)
		game.pitch.rotation.x=-.23
		await settle(12)
		game.camera.look_at(game.resource_contact(index))
		if game.resource_reachable(index) and game.aimed_resource()==index:
			return true
	return false

func collect_by_interact(index: int) -> void:
	var kind:String=game.fieldcraft.kind(index)
	# Quartz takes two impacts; timber and stone take three. A third E after
	# depletion tests a different interaction, not another accepted quarry hit.
	var swings:int=int(game.fieldcraft.HARD[kind][1]) if not kind.is_empty() else 1
	for strike in range(swings):
		# The production capsule can slide off a slope between strikes. This
		# progression fixture must re-establish a legal approach, not hit through it.
		check(await approach_resource(index),"a legal visible approach exists for resource "+str(index))
		game.camera.look_at(game.resource_contact(index))
		check(game.resource_reachable(index) and game.aimed_resource()==index,"intended resource visible and reachable: "+str(index))
		game.handle_key(KEY_E)
		for frame in range(29):
			game.fieldcraft.tick(1.0/60.0,false)
			await physics_frame

func ui_button(id: String) -> bool:
	var b: Button=game.shell.actions.get(id)
	if b==null or b.disabled:
		return false
	b.pressed.emit()
	return true

func run() -> void:
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.start_intro()
	await settle(6)
	game.player.position=Vector3(-2.4,-15.0,-1.7)
	game.handle_key(KEY_E)
	game.player.position=Vector3(2.65,-15.0,-2.4)
	game.handle_key(KEY_E)
	check(not game.inside_shelter and game.state.intro_complete,"actual book and hatch interactions start the expedition")
	await settle(32)
	check(Rules.place_status(game.state,"rotor").contains("workbench"),"foundation mechanics cannot bypass earlier progression")
	for index in [11,12,13]:
		await collect_by_interact(index)
	game.handle_key(KEY_1)
	await collect_by_interact(0)
	game.handle_key(KEY_3)
	game.handle_key(KEY_I)
	check(ui_button("craft-hammer"),"real Field Kit crafts the stone hammer")
	game.resume_game()
	for index in [1,2,3,4,5,6,7,8,9,10]:
		await collect_by_interact(index)
	for key in [KEY_4,KEY_T,KEY_5,KEY_6]:
		game.handle_key(key)
	check(game.state.world().buildings.has("bench") and game.state.world().buildings.has("beacon") and game.state.world().buildings.has("kiln") and game.state.knowledge.get("optics_tested",false),"earned gathers, crafting and manual experiment make real prerequisites")
	var gate: Node3D=game.gateway_collision
	var before_stone: int=game.state.count("stone")
	place(7.0,-8.0)
	game.avatar.rotation.y=0.0
	game.handle_key(KEY_X)
	check(game.state.count("stone")>before_stone,"native digging provides extra kiln ore and construction stone")
	check(game.gateway_collision==gate and gate.get_parent()==game.scene_world,"terrain edits no longer allocate duplicate solid arch frames")
	game.state.advance(160)
	game.build_markers()
	await collect_by_interact(0)
	check(game.state.count("wood")>=10,"earned-world regrowth supplies later builds after depletion")
	place(4.0,1.0)
	for key in [KEY_7,KEY_8,KEY_9]:
		game.handle_key(key)
	game.state.advance(11)
	game.handle_key(KEY_0)
	check(game.state.count("ceramic")>=3,"real kiln actions yield the ceramics used by pump and buffer")

	place(-3.1,2.9)
	check(not game.works_view.near(game.player.position) and await move_to(Rules.STATION.x,Rules.STATION.y),"production capsule reaches works without a fixture wall or soft lock")
	game.camera.look_at(game.player.position+Vector3.UP*12)
	check(game.interaction_choice(game.aimed_resource()).get("kind")=="works","normal E resolves the intended works console")
	game.handle_key(KEY_E)
	check(game.shell.current=="works","console opens foundations using normal interact")
	check(ui_button("works-install-rotor") and ui_button("works-install-pump") and ui_button("works-install-bed"),"actual UI installs rotor, pump and bed")
	var e:=Rules.record(game.state)
	check(e.built.has("rotor") and e.built.has("pump") and e.built.has("bed") and not e.built.has("accumulator"),"direct route remains buildable without an optional buffer")
	check(game.works_view.kit.has_node("Works_pump") and game.works_view.kit.has_node("Works_bed"),"installed modules create native colliders")
	check(Rules.network_valid(e.built,Rules.DIRECT) and not Rules.network_valid(e.built,[["rotor","bed"]]),"typed circuit rejects a power-to-water mismatch")
	check(ui_button("works-ops") and ui_button("works-enable"),"real Operations menu starts the valid network")
	await settle(4)
	check(game.shell.works_return.is_visible_in_tree() and not game.shell.scroller.is_ancestor_of(game.shell.works_return),"production return is fixed outside scrolling content")
	check(game.shell.works_values.get("flow",-1)==e.flow and game.shell.works_values.get("source",-1)==e.source,"production dashboard reports authoritative values")
	check(game.shell.works_return.get_global_rect().end.y<=root.get_visible_rect().end.y,"return is within logical viewport")
	game.state.advance(16)
	check(e.flow==0 and e.produce==0,"dry intake cannot produce water or food")
	for n in range(3):
		ui_button("works-water")
	ui_button("works-seed")
	check(game.state.count("water")==1 and e.seeds==1,"manual supply and seed withdraw actual stuff from pack")
	game.state.advance(34)
	check(e.flow>=8 and e.produce==3 and e.crop==0,"earned ticks turn bounded source, wind and seed into one crop")
	check(Rules.goal_label(9,8)=="9 · goal met (8)" and Rules.goal_label(3,8)=="3 · goal 8","cumulative progress is not shown as capacity overflow")
	check(Rules.objective(e)[0]=="Harvest ready","world guidance points to actual ripe produce")
	var guidance_before: Dictionary=game.state.snapshot()
	Rules.objective(e)
	check(game.state.snapshot()==guidance_before,"production guidance is read-only")
	ui_button("works-harvest")
	var inventory: int=game.state.count("berries")
	ui_button("works-harvest")
	check(e.harvests==1 and game.state.count("berries")==inventory and Rules.qualified(e),"harvest pays once and qualifies actual commissioning")
	check(Rules.objective(e)[0]=="File the foundation trial","earned flow and harvest unlock filing guidance")
	check(Rules.objective(e,false)[0]=="Raise the beacon","qualified works without beacon still guide to required blueprint")
	# Isolated ledger regression: harvest at 6, then advance the pump with no seed.
	var early: Dictionary=Rules.EMPTY.duplicate(true)
	early.built={"rotor":true,"pump":true,"bed":true}
	early.enabled=true
	early.flow=6
	early.harvests=1
	early.source=3
	early.seeds=0
	early.cursor=15
	var early_before: Dictionary=early.duplicate(true)
	check(Rules.objective(early)[0]=="Complete the pump cycles" and Rules.objective(early)[1].contains("2 pump cycles") and not Rules.status(early).contains("Add a berry seed"),"harvest at six asks for two remaining pump cycles rather than another seed")
	check(early==early_before,"early-harvest guidance is read-only")
	var dry: Dictionary=early.duplicate(true)
	dry.source=0
	check(Rules.objective(dry)[0]=="Refill the intake" and Rules.objective(dry)[1].contains("2 pump cycles"),"early harvest with dry intake requests only required water")
	var fed: Dictionary=dry.duplicate(true)
	fed.intake=true
	check(Rules.objective(fed)[0]=="Complete the pump cycles","connected cistern avoids unnecessary packed water request")
	Rules.advance(fed,16,{"returned":true,"next_water":16})
	check(fed.flow==7 and fed.seeds==0,"earned cistern feed supplies a remaining cycle without second seed")
	var extra: Dictionary=early.duplicate(true)
	extra.produce=3
	check(Rules.objective(extra)[0]=="Complete the pump cycles","optional extra harvest cannot override remaining required pump cycles")
	var full: Dictionary=early.duplicate(true)
	full.irrigation=Rules.NUMERIC.irrigation
	check(Rules.objective(full)[0]=="Free irrigation capacity","full irrigation explains why another planting is actually necessary")
	Rules.advance(early,16,{})
	check(early.flow==7 and early.seeds==0 and Rules.objective(early)[1].contains("1 pump cycle"),"one remaining pump cycle uses singular guidance and no second seed")
	Rules.advance(early,17,{})
	check(early.flow==8 and early.seeds==0 and Rules.objective(early)[0]=="File the foundation trial","eight pump cycles and existing harvest satisfy the trial")
	Rules.advance(early,18,{})
	check(early.flow==9 and early.seeds==0 and Rules.objective(early)[0]=="File the foundation trial","nine cycles retain completed guidance without a seed")
	check(Rules.objective(early,false)[0]=="Raise the beacon","early harvest still cannot bypass beacon prerequisite")

	check(ui_button("works-page") and ui_button("works-install-accumulator") and ui_button("works-ops") and ui_button("works-route"),"optional buffered route can be built and switched in the UI")
	check(e.buffered and Rules.network_valid(e.built,Rules.BUFFERED) and not Rules.network_valid(e.built,[["rotor","accumulator"],["accumulator","rotor"]]),"buffer chain is valid; cycle/backfeed is rejected")
	game.state.advance(7)
	check(e.stored>0 and e.stored<=10,"working accumulator charges but cannot exceed capacity")
	game.resume_game()

	place(18.0,9.35)
	game.camera.look_at(game.player.position+Vector3.UP*12)
	game.handle_key(KEY_E)
	check(game.shell.current=="foundation-finale" and e.filed and game.state.occupied=="overworld","real arch interaction grants the trial end screen without jumping chapters")
	check(game.shell.finale_values.get("flow",-1)==e.flow and game.shell.finale_values.get("harvests",-1)==e.harvests and game.shell.finale_values.get("filed",false),"finale shows actual filed trial evidence")
	check(game.shell.works_return.is_visible_in_tree() and not game.shell.scroller.is_ancestor_of(game.shell.works_return),"finale continuation is fixed")
	var book:=Asag.new()
	check(book.entries.has("gateway") and not str(book.page(game.state,"gateway",0,0).locked).is_empty(),"prototype capstone is not the final advanced ASAG page")
	var snap: Dictionary=game.state.snapshot()
	var fresh:=State.new()
	check(fresh.restore(JSON.parse_string(JSON.stringify(snap))) and Rules.record(fresh).filed and Rules.record(fresh).buffered,"real checkpoint validation retains capstone, inventory and network")
	var bad:Dictionary=snap.duplicate(true)
	bad.worlds.overworld.island_works.flow=1
	check(not fresh.restore(bad),"corruption cannot manufacture proof from an unqualified stay")
	bad=snap.duplicate(true)
	bad.worlds.overworld.island_works.stored=999
	check(not fresh.restore(bad),"invalid accumulator stock is rejected")
	var old:Dictionary=snap.duplicate(true)
	old.worlds.overworld.erase("island_works")
	check(fresh.restore(old) and Rules.read(fresh).is_empty(),"older save remains compatible without free progress")

	var game_a:=State.new()
	game_a.start(54321)
	game_a.world().buildings.beacon=true
	var w:=Rules.record(game_a)
	w.built={"rotor":true,"pump":true,"bed":true,"accumulator":true}
	w.enabled=true
	w.buffered=true
	w.intake=true
	w.seeds=2
	var field:=Survey.record(game_a)
	field.started=true
	field.route="ridge"
	field.read=true
	field.returned=true
	field.next_water=0
	var game_b:=State.new()
	check(game_b.restore(game_a.snapshot()),"valid buffered fixture checkpoints")
	check(game_a.cross(),"legacy validation crossing still available without granting canonical completion")
	game_a.advance(152)
	for i in range(152):
		game_b.advance(1)
	check(Rules.record(game_a)==Rules.record(game_b),"absent-world production equals detailed-side one-tick accounting")
	check(Survey.record(game_a).next_water==Survey.record(game_b).next_water and Survey.record(game_a).next_water==261,"shared cistern replenishes once per 130 earned ticks, not twice")
	game_b.advance(0)
	check(Rules.record(game_a).cursor==game_a.tick and Rules.record(game_b).cursor==game_b.tick,"settlement and PMWS cursors remain synchronized")
	print("WILDHAVEN FOUNDATION: %d checks, %d failures | real flow=%d harvests=%d" % [pass_count,failed,e.flow,e.harvests])
	quit(1 if failed else 0)
