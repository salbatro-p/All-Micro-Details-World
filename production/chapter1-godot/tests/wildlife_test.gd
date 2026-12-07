extends SceneTree
const Animal = preload("res://wildlife/woodland_animal.gd")
const Tracks = preload("res://wildlife/track_ledger.gd")
const Solid = preload("res://physics/world_solids.gd")
const State = preload("res://state.gd")
const DT := 1.0/60.0
var game: Node3D
var total := 0
var fail := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	total+=1
	if not ok:
		fail+=1
		printerr("FAIL: ",why)

func settle(n: int) -> void:
	for i in range(n):
		await physics_frame

func place(at: Vector2) -> void:
	var height: float = game.ground(at.x,at.y)
	game.player.position=Vector3(at.x,height+0.045,at.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.refresh_window()

func drive(animal: CharacterBody3D,count: int,quiet: bool,sprint: bool,speed: float) -> void:
	for j in range(count):
		await physics_frame
		animal.advance(DT,game.player,quiet,sprint,speed)

func run() -> void:
	check(Animal.observation_window(Vector3.ZERO,Vector3(3.41,0,0)) and Animal.observation_window(Vector3.ZERO,Vector3(10.49,0,0)),"observation accepts positions just inside both boundaries")
	check(not Animal.observation_window(Vector3.ZERO,Vector3(3.39,0,0)) and not Animal.observation_window(Vector3.ZERO,Vector3(10.51,0,0)),"observation rejects too near or far")
	check(not Animal.observation_window(Vector3.ZERO,Vector3(5,2.36,0)),"observation rejects different level")
	check(Animal.threat_rank(Animal.Mood.CHARGE)>Animal.threat_rank(Animal.Mood.WARN) and Animal.threat_rank(Animal.Mood.WARN)>Animal.threat_rank(Animal.Mood.FLEE),"danger outranks fleeing")
	check(is_equal_approx(Animal.hearing_range(false,true,6.1,true),10.5),"unobstructed sprint retains original audible range")
	check(is_equal_approx(Animal.hearing_range(false,false,2.0,true),4.2),"unobstructed walk retains original audible range")
	check(Animal.hearing_range(false,true,6.1,false)>0.0 and Animal.hearing_range(false,true,6.1,false)<5.0,"cover attenuates sprint without making it silent")
	check(Animal.hearing_range(true,true,6.1,true)==0.0 and Animal.hearing_range(false,false,.2,true)==0.0,"quiet and stationary movement do not trigger footstep hearing")
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	var boar: CharacterBody3D=game.fauna[0]
	var deer: CharacterBody3D=game.fauna[1]
	check(boar.name=="ShoreBoar" and deer.name=="RidgeDeer","both species spawn in the real first world")
	check(boar.body.knees.size()==4 and deer.body.hooves.size()==4,"both have articulated leg chains, not block bodies")
	check(boar.body.ears.size()==2 and deer.body.ears.size()==2 and is_instance_valid(deer.body.tail),"both animals have animated listening and escape cues")
	place(Animal.START_BOAR+Vector2(4.0,0))
	await settle(31)
	await drive(boar,106,true,false,0.0)
	check(boar.ready_observe() and boar.mood==Animal.Mood.FORAGE,"quiet line-of-sight observation becomes available without aggression")
	var near_position:Vector3=game.player.position
	game.player.position=boar.position+Vector3(20,0,0)
	game.player.force_update_transform()
	check(not boar.ready_observe() and boar.observe().is_empty(),"stale observation cannot be claimed from far away")
	game.player.position=near_position
	game.player.force_update_transform()
	var before_obs:Dictionary=game.state.bag.duplicate(true)
	game.handle_key(KEY_E)
	check(game.state.bag==before_obs,"wildlife note does not grant items")
	check(Tracks.seen(game.state,"shore_boar") and not boar.ready_observe(),"real interact records one nonduplicable boar observation")
	var old: Dictionary = game.state.snapshot()
	var fresh := State.new()
	check(fresh.restore(JSON.parse_string(JSON.stringify(old))) and Tracks.seen(fresh,"shore_boar"),"observation survives native checkpoint validation roundtrip")
	old.worlds.overworld.animal_tracks.shore_boar=27
	check(not fresh.restore(JSON.parse_string(JSON.stringify(old))),"checkpoint rejects malformed wildlife observation")

	var distance: Vector2=Vector2(boar.position.x,boar.position.z)
	place(distance+Vector2(3.15,0))
	await settle(3)
	var seen_warn := false
	var warning_ticks := 0
	var hit := false
	var before: int = game.state.health
	for i in range(245):
		await physics_frame
		boar.advance(DT,game.player,false,true,6.1)
		if boar.mood==Animal.Mood.WARN:
			seen_warn=true
			warning_ticks+=1
		if game.state.health<before:
			hit=true
			break
	check(seen_warn and warning_ticks>=68,"threat telegraphs for more than one second before a contact hit")
	check(hit and game.state.health==before-16,"boar causes one actual collision-based hit")
	await drive(boar,55,false,false,0.0)
	check(game.state.health==before-16,"recovery prevents repeated hits")
	check(boar.body.neck.rotation.x is float and is_finite(boar.body.knees[0].rotation.x),"warning and recovery animate finite joint poses")

	var next: Vector2=Vector2(boar.position.x,boar.position.z)
	place(next+Vector2(3.8,0.0))
	var divider := Solid.body(game.scene_world,"WildlifeLineOfSightFixture")
	Solid.box(divider,boar.position+Vector3(1.9,1.16,0.0),Vector3(0.25,3.10,4.6))
	await settle(3)
	boar.signal_state(Animal.Mood.FORAGE)
	boar.awareness=0.0
	var hv: int=game.state.health
	await drive(boar,106,true,false,0.0)
	check(not boar.ready_observe() and game.state.health==hv,"grounded blind side cannot award an observation or deal contact damage through a wall")
	# A visible warning must be abortable by breaking line of sight before charge.
	boar.signal_state(Animal.Mood.WARN,1.22)
	await drive(boar,1,false,false,0.0)
	check(boar.mood==Animal.Mood.RECOVER and game.state.health==hv,"solid cover before charge cancels the attack without damage")
	divider.queue_free()
	await settle(5)

	place(Animal.START_DEER+Vector2(4.0,0.0))
	await settle(30)
	await drive(deer,103,true,false,0.0)
	check(deer.ready_observe(),"deer offers a quiet observation too")
	game.handle_key(KEY_E)
	check(Tracks.seen(game.state,"ridge_deer"),"deer note is independent of boar")
	var deer_before: Vector3=deer.position
	var flee := false
	hv=game.state.health
	for i in range(130):
		await physics_frame
		deer.advance(DT,game.player,false,true,6.1)
		flee=flee or deer.mood==Animal.Mood.FLEE
	check(flee and deer.position.distance_to(deer_before)>1.0 and game.state.health==hv,"deer retreats physically rather than charging or touching health")
	game.show_shell("kit")
	check(game.shell.actions.has("wildlife"),"wildlife notebook is reachable from Field Kit")
	game.shell.actions.wildlife.pressed.emit()
	check(game.shell.current=="wildlife" and contains_text(game.shell.wildlife_cards.get("shore_boar"),"lowers its head") and contains_text(game.shell.wildlife_cards.get("ridge_deer"),"sprint"),"if both notes are earned they can be revisited")
	game.resume_game()
	var pause_origin: Vector3=deer.position
	game.lock_input=false
	game.show_shell("pause")
	await settle(45)
	check(deer.position.distance_to(pause_origin)<0.005,"pause freezes detailed wildlife")
	print("WILDHAVEN WILDLIFE: %d checks, %d failures; warning_ticks=%d" % [total,fail,warning_ticks])
	quit(1 if fail else 0)

# Inspect the current named card descendants, not obsolete direct-child positions.
func contains_text(node: Node, fragment: String) -> bool:
	if not is_instance_valid(node):
		return false
	if node is Label and node.text.contains(fragment):
		return true
	for child in node.get_children():
		if contains_text(child,fragment):
			return true
	return false
