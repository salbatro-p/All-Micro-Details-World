extends SceneTree
const State = preload("res://state.gd")
const Solid = preload("res://physics/world_solids.gd")
var total := 0
var fail := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	total+=1
	if not ok:
		fail+=1
		printerr("FAIL: ",why)

func run() -> void:
	var game: Node3D = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	for i in range(27):
		await physics_frame
	var y: float = game.ground(4,3)
	var take := Vector3(3.0,game.ground(3,3),3.0)
	game.player.position=take
	check(game.near_resource()==0,"normal nearby tree is targetable through its own trunk")
	game.player.position=Vector3(4,y-2.25,3)
	game.handle_key(KEY_E)
	check(game.near_resource()<0 and game.state.count("wood")==0,"vertical offset alone cannot harvest through ground")
	game.player.position=take
	var blocker := Solid.body(game.scene_world,"GatherOcclusionTest")
	Solid.box(blocker,Vector3(3.63,y+0.72,3.0),Vector3(0.14,3.2,2.0))
	for i in range(3):
		await physics_frame
	game.handle_key(KEY_E)
	check(game.near_resource()<0 and game.state.count("wood")==0,"Godot static blocker prevents Interact through the wall")
	blocker.queue_free()
	for i in range(3):
		await physics_frame
	game.handle_key(KEY_E)
	check(game.state.count("wood")==0 and game.message.contains("Field axe"),"mature timber offers a clear tool prerequisite")
	game.state.world().buildings.axe=true
	for strike in range(3):
		game.handle_key(KEY_E)
		for frame in range(29):
			game.fieldcraft.tick(1.0/60.0,false)
			await physics_frame
	check(game.state.count("wood")==6,"three connected axe impacts harvest timber once")
	game.handle_key(KEY_E)
	check(game.state.count("wood")==6,"resource cannot be duplicated by repeated Interact")
	var state := State.new()
	state.start(1)
	check(state.craft_status("axe").contains("2 wood") and state.craft_status("axe").contains("1 fiber"),"material shortage displays exact remaining counts")
	check(state.craft_status("lens").contains("workbench") and state.craft_status("lens").contains("quartz sample"),"prerequisites diagnose the actual recipe graph")
	state.add("wood",2)
	state.add("stone",2)
	state.add("fiber",1)
	check(state.craft_status("axe").is_empty() and state.craft("axe") and state.craft_status("axe")=="Already built.","craft status matches actual transaction before and after")
	print("WILDHAVEN INTERACTION: %d checks, %d failures" % [total,fail])
	quit(1 if fail else 0)
