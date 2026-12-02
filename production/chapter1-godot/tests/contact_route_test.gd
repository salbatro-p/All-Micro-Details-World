extends SceneTree
const Room = preload("res://prologue.gd")
var game: Node3D
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",why)

func stop_at(start: Vector3,end: Vector3) -> String:
	var player: CharacterBody3D = game.player
	player.position = start
	player.velocity = Vector3.ZERO
	player.force_update_transform()
	var hit := player.move_and_collide(end-start)
	return "" if hit==null else str(hit.get_collider().name)

func cast_name(start: Vector3,end: Vector3) -> String:
	var query := PhysicsRayQueryParameters3D.create(start,end,1)
	var hit := game.get_world_3d().direct_space_state.intersect_ray(query)
	return "" if hit.is_empty() else str(hit.collider.name)

func run() -> void:
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input = true
	game.start_intro()
	for i in range(5):
		await physics_frame
	var y := Room.Y
	check(stop_at(Vector3(-2.4,y+0.03,-1.29),Vector3(-2.4,y+0.03,-2.67)) == "ShelterFurnishings","Anfa cannot walk through the books or their cabinet")
	check(cast_name(Vector3(-1.35,y+0.68,1.6),Vector3(-2.5,y+0.68,1.6)) == "ShelterFurnishings" and not stop_at(Vector3(-1.35,y+0.02,1.6),Vector3(-2.5,y+0.02,1.6)).is_empty(),"mattress edge is solid rather than a low invisible frame")
	check(cast_name(Vector3(2.3,y+0.35,0.75),Vector3(2.3,y+0.35,1.82)) == "ShelterFurnishings" and not stop_at(Vector3(2.3,y+0.02,0.75),Vector3(2.3,y+0.02,1.82)).is_empty(),"table below the worktop is not a walk-through prop")
	check(stop_at(Vector3(0,y+0.03,1.4),Vector3(0,y+0.03,-2.8))=="","clear center walking lane stays traversable")
	check(not game.water_at(Vector3(0,y+1.6,0)),"shelter below sea level has no ocean")
	game.player.position = Vector3(Room.DOOR.x,y+0.04,Room.DOOR.y)
	game.handle_key(KEY_E)
	check(game.inside_shelter and not game.read_shelf,"bulkhead still asks Anfa to visit the library first")
	game.player.position = Vector3(Room.BOOKS.x,y+0.04,Room.BOOKS.y+0.45)
	game.handle_key(KEY_E)
	check(game.read_shelf,"cabinet collider does not block the story interaction")
	game.player.position = Vector3(Room.DOOR.x,y+0.04,Room.DOOR.y)
	game.handle_key(KEY_E)
	check(not game.inside_shelter and game.state.intro_complete,"normal interaction leaves the physically solid shelter")
	for i in range(26):
		await physics_frame
	var open := stop_at(Vector3(-0.7,game.ground(-0.7,0)+0.15,0),Vector3(-0.7,game.ground(-0.7,0)+0.15,-2))
	check(open=="","first outdoor walking corridor is open after transition")
	print("WILDHAVEN CONTACT ROUTE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
