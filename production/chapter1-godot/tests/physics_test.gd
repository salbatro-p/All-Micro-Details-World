extends SceneTree
const Motor = preload("res://physics/player_motion.gd")
const Props = preload("res://physics/loose_props.gd")
const State = preload("res://state.gd")
const DT := 1.0/60.0
var study: Node3D
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, title: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", title)

func shape(parent: Node3D,res: Shape3D) -> void:
	var col := CollisionShape3D.new()
	col.shape = res
	parent.add_child(col)

func fixed(at: Vector3, size: Vector3, incline: float = 0.0) -> StaticBody3D:
	var b := StaticBody3D.new()
	var block := BoxShape3D.new()
	block.size = size
	shape(b,block)
	b.position = at
	b.rotation.z = incline
	study.add_child(b)
	return b

func walker(at: Vector3) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.32
	shape(b,capsule)
	b.get_child(0).position.y = 0.9
	b.position = at
	b.collision_layer = 2
	b.collision_mask = 5
	study.add_child(b)
	return b

func free_mass(at: Vector3,mass: float) -> RigidBody3D:
	var p := RigidBody3D.new()
	p.mass = mass
	p.position = at
	p.collision_layer = 4
	p.collision_mask = 5
	var box := BoxShape3D.new()
	box.size = Vector3(0.66,0.58,0.46)
	shape(p,box)
	study.add_child(p)
	return p

func run() -> void:
	study = Node3D.new()
	root.add_child(study)
	fixed(Vector3(2,-0.25,0),Vector3(34,0.5,52))
	fixed(Vector3(3,0.090,5),Vector3(1.6,0.18,2.5))
	fixed(Vector3(3,0.46,8),Vector3(1.6,0.92,2.5))
	# 20° slope half buried at the start, then rises above the flat.
	fixed(Vector3(4,0.25,11),Vector3(5.9,0.34,2.5),deg_to_rad(20.0))
	fixed(Vector3(4,0.35,14.5),Vector3(3.5,0.40,2.4),deg_to_rad(54.0))
	# Elevated edge off to the side, not above the floor slab.
	fixed(Vector3(27,0.82,0),Vector3(5,0.42,4.5))
	var flat := walker(Vector3(0,0.18,0))
	var low := walker(Vector3(0,0.18,5))
	var high := walker(Vector3(0,0.18,8))
	var shallow := walker(Vector3(0,0.18,11))
	var steep := walker(Vector3(0,0.18,14.5))
	var edge := walker(Vector3(28.0,1.19,0))
	var push_walker := walker(Vector3(0,0.18,-5))
	var box := free_mass(Vector3(2.3,0.30,-5),6.0)
	var finish := PhysicsMaterial.new()
	finish.friction = 0.32
	box.physics_material_override = finish
	var light := free_mass(Vector3(0,8,-10),6.0)
	var heavy := free_mass(Vector3(0,8,-14),18.0)
	for mass_body in [light,heavy]:
		mass_body.gravity_scale = 0.0
		mass_body.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
		mass_body.linear_damp = 0.0
	var motors := []
	var walkers := [flat,low,high,shallow,steep,edge,push_walker]
	for player in walkers:
		var m := Motor.new()
		m.configure(player)
		motors.append(m)
	for i in range(38):
		await physics_frame
		for j in range(walkers.size()):
			motors[j].simulate(walkers[j],Vector2.ZERO,false,false,DT)
	check(flat.is_on_floor(),"actual flat-ground contact")
	var fps30 := Vector2.ZERO
	var fps120 := Vector2.ZERO
	for i in range(18):
		fps30 = Motor.planar_velocity(fps30,Vector2(1,1),true,true,1.0/30.0)
	for i in range(72):
		fps120 = Motor.planar_velocity(fps120,Vector2(1,1),true,true,1.0/120.0)
	check(fps30.is_equal_approx(fps120) and absf(fps120.length()-Motor.RUN)<0.002,"diagonal normalized; no integration speed advantage")
	var first := 0.0
	for i in range(60):
		await physics_frame
		motors[0].simulate(flat,Vector2.RIGHT,false,false,DT)
		if i==0:
			first = flat.velocity.x
	var walk_distance := flat.position.x
	check(first>0.18 and first<0.30,"first tick accelerates, no speed snap")
	check(absf(flat.velocity.x-Motor.WALK)<0.025 and walk_distance>3.0 and walk_distance<4.1,"walk reaches bounded 4.1 m/s")
	var stop_pos := flat.position.x
	for i in range(60):
		await physics_frame
		motors[0].simulate(flat,Vector2.ZERO,false,false,DT)
	var coast := flat.position.x-stop_pos
	check(coast > 0.34 and coast < 0.67 and absf(flat.velocity.x) < 0.03,"controlled braking and finite coast")
	var measure := flat.position.y
	var apex := measure
	var impact := 0.0
	motors[0].request_jump()
	for i in range(85):
		await physics_frame
		motors[0].simulate(flat,Vector2.ZERO,false,true,DT)
		apex = maxf(apex,flat.position.y)
		impact = maxf(impact,motors[0].last_landing_speed)
	var full_height := apex-measure
	check(full_height > 0.72 and full_height < 0.95 and flat.is_on_floor(),"held jump and stable landing")
	check(impact>3.5 and impact<4.7 and Motor.impact_damage(impact)==0,"normal jump reports impact without damage")
	motors[0].request_jump()
	var tap_apex := flat.position.y
	var tap_base := tap_apex
	for i in range(68):
		await physics_frame
		motors[0].simulate(flat,Vector2.ZERO,false,i==0,DT)
		tap_apex = maxf(tap_apex,flat.position.y)
	var tap_height := tap_apex - tap_base
	check(tap_height>0.15 and tap_height<full_height*0.57,"tap jump is lower than held jump")
	motors[0].request_jump()
	var buffered_second := false
	var queued := false
	for i in range(120):
		await physics_frame
		var was_falling := flat.velocity.y < -2.0 and not flat.is_on_floor()
		if not queued and i>20 and flat.position.y < tap_base+0.24 and was_falling:
			queued = true
			motors[0].request_jump()
		motors[0].simulate(flat,Vector2.ZERO,false,true,DT)
		if queued and motors[0].last_jump:
			buffered_second = true
	check(queued and buffered_second,"jump buffering at the next landing, not air jumping")
	var left_edge := false
	var used_edge := false
	for i in range(58):
		await physics_frame
		if not left_edge and not edge.is_on_floor():
			left_edge = true
			motors[5].request_jump()
		motors[5].simulate(edge,Vector2.RIGHT,false,true,DT)
		used_edge = used_edge or motors[5].last_jump
	check(left_edge and used_edge,"small coyote window works after leaving a platform")
	var climbed_step := false
	var max_shallow := 0.0
	var max_steep := 0.0
	var start_box := box.position.x
	for i in range(120):
		await physics_frame
		motors[1].simulate(low,Vector2.RIGHT,false,false,DT)
		motors[2].simulate(high,Vector2.RIGHT,false,false,DT)
		motors[3].simulate(shallow,Vector2.RIGHT,false,false,DT)
		motors[4].simulate(steep,Vector2.RIGHT,false,false,DT)
		motors[6].simulate(push_walker,Vector2.RIGHT,false,false,DT)
		Props.transfer(push_walker,Vector3.RIGHT*Motor.WALK,DT)
		climbed_step = climbed_step or motors[1].last_step
		max_shallow = maxf(max_shallow,shallow.position.y)
		max_steep = maxf(max_steep,steep.position.y)
	check(climbed_step and low.position.x > 4.3,"0.18 m step climbs via tested collision sweep")
	check(high.position.x < 2.05,"0.92 m wall cannot be climbed or traversed")
	check(max_shallow>0.86 and shallow.position.x>5.6,"20 degree slope is walkable")
	check(max_steep < 0.47 and steep.position.x < 4.5,"54 degree slope is not walkable")
	check(box.position.x > start_box+0.26,"actual collision transfers force into live crate")
	light.apply_central_impulse(Vector3(6,0,0))
	heavy.apply_central_impulse(Vector3(6,0,0))
	for i in range(6):
		await physics_frame
	var light_dv := light.linear_velocity.x
	var heavy_dv := heavy.linear_velocity.x
	check(absf(light_dv-1.0)<0.04 and absf(heavy_dv-1.0/3.0)<0.035,"equal impulse respects mass (1 m/s vs 0.333 m/s)")
	check(Motor.impact_damage(4.0)==0 and Motor.impact_damage(12.0)>10,"impact damage threshold and clamp")
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	for i in range(25):
		await physics_frame
	var moving: RigidBody3D = game.loose_props.items.trail_crate
	moving.linear_velocity = Vector3(0.7,0,0)
	game.show_shell("pause")
	var frozen_pos := moving.position
	var record: Dictionary = game.loose_props.observe()
	for i in range(24):
		await physics_frame
	check(moving.freeze and moving.position.distance_to(frozen_pos)<0.001,"Pause freezes rigid bodies, not just the player")
	check(is_equal_approx(float(record.trail_crate[6]),0.7),"Pause preserves pending velocity in snapshot")
	game.resume_game()
	check(not moving.freeze and is_equal_approx(moving.linear_velocity.x,0.7),"resume reactivates saved momentum")
	var previous: Vector3 = game.player.position
	game.player.position.x += 30.0
	game.synchronize_prop_pause()
	check(moving.freeze,"distant props suspend before terrain leaves streaming radius")
	game.player.position = previous
	game.synchronize_prop_pause()
	check(not moving.freeze,"returning to shore resumes dormant props")
	game.store_position()
	var v5: Dictionary = game.state.snapshot()
	var reloaded := State.new()
	check(reloaded.restore(JSON.parse_string(JSON.stringify(v5))) and reloaded.world().physics.has("trail_crate"),"prop state round-trips through new checkpoint schema")
	v5.version = 4
	for w in v5.worlds.values():
		w.erase("physics")
	check(reloaded.restore(v5) and reloaded.world().physics.is_empty(),"existing v4 saves migrate without prop assumptions")
	v5.version = 5
	v5.worlds.overworld.physics = {"untrusted":[0]}
	check(not reloaded.restore(v5),"unknown physics IDs rejected")
	print("MOTION speed=%.3f first_step=%.3f stop_m=%.3f held_jump_m=%.3f tap_jump_m=%.3f impact_ms=%.3f light_delta=%.3f heavy_delta=%.3f low_x=%.3f high_x=%.3f shallow_apex=%.3f steep_apex=%.3f crate_displacement=%.3f" % [
		Motor.WALK,first,coast,full_height,tap_height,impact,light_dv,heavy_dv,low.position.x,high.position.x,max_shallow,max_steep,box.position.x-start_box])
	print("WILDHAVEN PHYSICS: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
