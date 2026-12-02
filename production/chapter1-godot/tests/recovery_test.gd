extends SceneTree
const State = preload("res://state.gd")
var checks := 0
var fail := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	checks+=1
	if not ok:
		fail+=1
		printerr("FAIL: ",why)

func run() -> void:
	var game: Node3D = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	var state = game.state
	state.health = 1
	state.water = 0
	state.advance(12)
	check(state.health==0,"dehydration can now exhaust Anfa")
	state.add("water",3)
	state.add("berries",4)
	state.add("wood",7)
	var elapsed: int = state.tick
	game.player.position=Vector3(-40,-2,-40)
	check(game.recover_exhausted(),"exhausted Anfa returns to a refuge")
	check(game.player.position.x < -1.0 and game.player.position.x > -3.0 and game.player.velocity==Vector3.ZERO and state.health==32,"safe refuge restores only partial health and clears velocity")
	check(state.count("wood")==7 and state.count("water")==2 and state.count("berries")==3 and state.tick==elapsed,"recovery consumes supplies without duplication or free gameplay time")
	check(not game.recover_exhausted(),"recovery cannot repeat while player is conscious")
	state.world().buildings.camp=true
	state.health=0
	check(game.recover_exhausted() and state.health==48 and game.player.position.x>1.0,"building a camp provides a stronger recovery")
	var saved = State.new()
	check(saved.restore(JSON.parse_string(JSON.stringify(state.snapshot()))) and saved.health == 48 and saved.count("water")==1,"recovery output and exact supply loss survive checkpoint roundtrip")
	game.player.position=Vector3(-40,-2.2,-40)
	game.refresh_window()
	for i in range(28):
		await physics_frame
	state.health = 4
	state.breath = 0
	for i in range(75):
		await physics_frame
		game.step_traversal(Vector2.ZERO,false,false,true,1.0/60.0)
	check(state.health==0,"real swimming and oxygen handler can exhaust Anfa")
	game.lock_input=false
	for i in range(5):
		await physics_frame
	check(state.health>0 and game.player.position.x>1.0 and game.player.position.x<3.0,"normal game update applies one camp recovery after drowning")
	print("WILDHAVEN RECOVERY: %d checks, %d failures" % [checks,fail])
	quit(1 if fail else 0)
