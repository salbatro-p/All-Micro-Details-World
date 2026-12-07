extends SceneTree
const Motion = preload("res://physics/player_motion.gd")
const Solid = preload("res://physics/world_solids.gd")
const Bindings = preload("res://presentation/input_bindings.gd")
const Shore=preload("res://presentation/first_shore.gd")
const Props=preload("res://physics/loose_props.gd")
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
	# Test exact authored footprint relative to the reported forward route.
	# A conservative 0.7m exclusion around its center accounts for rock box and capsule.
	var route_a:=Vector2(12,3.03)
	var route_b:=Vector2(7,-3.96)
	var old_rock:=Vector2(11,2.8)
	var new_rock: Vector2=Shore.RIDGE_ROCKS[1]
	check(old_rock.distance_to(Geometry2D.get_closest_point_to_segment(old_rock,route_a,route_b))<.85 and new_rock.distance_to(Geometry2D.get_closest_point_to_segment(new_rock,route_a,route_b))>1.2,"identified rock moves clear of original pinch corridor")
	check(Props.SPECS[0][1].distance_to(Vector2(3,1))>2.0,"default crate home leaves bench approach clear")
	var game: Node3D=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	for i in range(30):
		await physics_frame
	game.state.world().buildings.beacon=true
	game.build_gateway()
	var pos: Vector3=game.gateway_collision.position
	for y in [-3.05,3.05]:
		game.player.position=pos+Vector3(0,y,-0.8)
		game.handle_key(KEY_G)
		check(game.state.occupied=="overworld" and game.message.contains("ground level"),"G cannot switch worlds from inside or above terrain")
	var fill := Vector3i(-8,roundi(game.ground(-8,2)),2)
	game.player.position=Vector3(fill)
	game.player.force_update_transform()
	await physics_frame
	check(not game.can_backfill(fill),"native occupied capsule blocks backfill")
	game.player.position=Vector3(fill)+Vector3(0,0,4.0)
	game.player.force_update_transform()
	await physics_frame
	check(game.can_backfill(fill),"brush far from bodies allows backfill")
	check(Bindings.key_from_pad(JOY_BUTTON_LEFT_SHOULDER)==KEY_G and Bindings.key_from_pad(JOY_BUTTON_DPAD_LEFT)==KEY_X and Bindings.key_from_pad(JOY_BUTTON_DPAD_RIGHT)==KEY_C,"pad exposes formerly missing gateway and terrain actions")
	var math_correct := Motion.remove_clipped_drift(Vector3(0,0,0.4),Vector3.ZERO,Vector3(1.35,0,1.65))
	check(math_correct.length()<0.0001,"clipped side force does not inject reverse velocity")
	var wall := Solid.body(game.scene_world,"GustCollisionFixture")
	var wall_y: float=game.ground(3.4,-8.0)
	Solid.box(wall,Vector3(3.6,wall_y+0.86,-8.0),Vector3(0.21,2.36,4.5))
	game.player.position=Vector3(3.15,game.ground(3.15,-8.0)+0.08,-8.0)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	for i in range(15):
		await physics_frame
		game.motion.simulate(game.player,Vector2.ZERO,false,false,1.0/60.0)
	var near_wall_x: float=game.player.position.x
	var least_v := 0.0
	for i in range(30):
		await physics_frame
		game.motion.simulate(game.player,Vector2.ZERO,false,false,1.0/60.0,1.0,Vector2(1.35,0.0))
		least_v=minf(least_v,game.player.velocity.x)
	check(least_v>-0.08 and game.player.position.x>=near_wall_x-0.03 and game.player.position.x<3.35,"actual wall clips native drift without inducing reverse kick")
	game.player.position=pos+Vector3(0,0.16,-0.8)
	game.handle_key(KEY_G)
	check(game.state.occupied=="far_shore" and game.fauna.is_empty(),"valid ground still allows transfer and removes overworld fauna")
	print("WILDHAVEN SPATIAL INTEGRITY: %d checks, %d failures; wall_vmin=%.4f" % [total,fail,least_v])
	quit(1 if fail else 0)
