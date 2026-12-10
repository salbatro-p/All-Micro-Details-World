extends SceneTree
## Actual historical QA fixture, not a user save. Only initial fixture setup
## assigns transforms; after restore all crate movement must come from physics.
const Solid=preload("res://physics/world_solids.gd")
const POSES: Dictionary={
	"drift_stone":[3.27088737487793,7.18243551254272,1.50893926620483,0.167825683951378,1.07764446735382,0.343942582607269,-0.000772458617575467,-0.000049814567319391,0.000063086583395489,0.000199257221538574,-0.00308983563445508,0.00344759062863886],
	"trail_crate":[2.68971180915833,7.12758350372314,1.54122233390808,-0.132178589701653,-0.0278411377221346,0.141715243458748,-0.000081413549196441,0.000026227235139231,-0.000007322589226532,0.000048159796276922,-0.000010137217394046,0.000040265302232002]
}
var game: Node3D
var checks:=0
var failures:=0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,why: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",why)

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame

func place(at: Vector2) -> void:
	game.player.position=Vector3(at.x,game.ground(at.x,at.y)+.08,at.y)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.motion.reset()
	game.refresh_window()

func aim(at: Vector3) -> void:
	var delta: Vector3=at-game.player.global_position
	game.yaw.rotation.y=atan2(-delta.x,-delta.z)
	game.pitch.rotation.x=-.28
	await frames(12)
	# Set view direction in the fixture, not the crate pose.
	game.camera.look_at(at)

func deep_static_overlap(crate: RigidBody3D) -> bool:
	var shape_node:=crate.get_child(0) as CollisionShape3D
	var shape:=BoxShape3D.new()
	shape.size=(shape_node.shape as BoxShape3D).size-Vector3.ONE*.045
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=shape_node.global_transform
	query.collision_mask=1
	query.exclude=[crate.get_rid(),game.player.get_rid()]
	return not game.get_world_3d().direct_space_state.intersect_shape(query,20).is_empty()

func run() -> void:
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.lock_input=true
	game.state.start(8063)
	game.start_intro()
	await frames(8)
	game.player.position=Vector3(-2.4,-15.0,-1.7)
	game.handle_key(KEY_E)
	game.player.position=Vector3(2.65,-15.0,-2.4)
	game.handle_key(KEY_E)
	await frames(70)
	check(not game.inside_shelter and game.state.seed_value==8063,"historical seed 8063")
	game.state.world().buildings.merge({"axe":true,"bench":true,"lens":true,"kiln":true,"beacon":true,"camp":true},true)
	game.state.knowledge.optics_tested=true
	game.state.knowledge.quartz_observed=true
	game.state.world().physics=POSES.duplicate(true)
	game.load_world()
	game.resume_game()
	var crate: RigidBody3D=game.loose_props.items.get("trail_crate")
	if not is_instance_valid(crate):
		check(false,"historical crate restored")
		print("WILDHAVEN P00: %d checks, %d failures"%[checks,failures])
		quit(1)
		return
	var saved:=Vector3(POSES.trail_crate[0],POSES.trail_crate[1],POSES.trail_crate[2])
	check(crate.global_position.distance_to(saved)<.055,"old pose not silently moved")
	var original_shape: Shape3D=crate.get_child(0).shape
	var layer: int=crate.collision_layer
	var mask: int=crate.collision_mask
	place(Vector2(2.495,2.093))
	game.lock_input=false
	game.synchronize_prop_pause()
	await frames(20)
	await aim(Vector3(2.,game.ground(2.,1.)+.27,1.))
	check(game.interaction_choice(game.aimed_resource()).get("kind")=="garden","garden aim retains garden priority")
	await aim(crate.global_position)
	check(game.aimed_push_crate() and game.interaction_choice(game.aimed_resource()).get("kind")=="push-crate","exact historical E target is crate rather than garden")
	var before: Vector3=crate.global_position
	var peak:=0.
	var overlap:=false
	# Test physical pushes only. Do not use the existing explicit pack/rebuild
	# recovery option as a substitute for passing the physical route gate.
	for attempt in range(4):
		if game.loose_props.jammed:
			break
		await aim(crate.global_position)
		if not game.aimed_push_crate():
			break
		game.handle_key(KEY_E)
		for i in range(50):
			await physics_frame
			peak=maxf(peak,crate.linear_velocity.length())
			overlap=overlap or deep_static_overlap(crate)
		if Vector2(crate.global_position.x-before.x,crate.global_position.z-before.z).length()>.45:
			break
	check(not game.shell.visible and peak>.1 and crate.global_position.distance_to(before)>.06,"E causes actual physical crate movement")
	check(not overlap and crate.get_child(0).shape==original_shape and crate.collision_layer==layer and crate.collision_mask==mask,"no sampled deep static penetration or collision replacement")
	# Reposition only the player to the documented route start. No crate reset.
	var start:=Vector2(2.49,2.65)
	var target:=Vector2(2.5,1.8)
	place(start)
	await frames(12)
	Input.action_press("wild_forward")
	for i in range(145):
		var direction:=target-Vector2(game.player.position.x,game.player.position.z)
		if direction.length()<.10:
			break
		game.yaw.rotation.y=atan2(-direction.x,-direction.y)
		await physics_frame
	Input.action_release("wild_forward")
	var remaining:=target.distance_to(Vector2(game.player.position.x,game.player.position.z))
	check(remaining<=.12,"historical workshop route actually opens after physical push")
	print("P00 route remaining_m=",remaining," crate_travel_m=",crate.global_position.distance_to(before)," peak_mps=",peak)
	print("WILDHAVEN P00: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
