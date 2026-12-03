extends RefCounted
## Fixed step CharacterBody motor. Distances are meter-scale; gains are gameplay tuning.
const GRAVITY := 9.81
const WALK := 4.1
const RUN := 6.15
const GROUND_ACCEL := 23.0
const GROUND_BRAKE := 25.0
const AIR_ACCEL := 5.0
const JUMP_VELOCITY := 4.0
const RELEASE_SPEED := 2.05
const BUFFER_SECONDS := 0.12
const COYOTE_SECONDS := 0.095
const WALKABLE_ANGLE := 0.7330382858 # 42 degrees
const MAX_STEP := 0.27
const FALL_LIMIT := 32.0
const IMPACT_DAMAGE_SPEED := 8.7
var queue := 0.0
var edge_time := 0.0
var armed := false
var jump_in_flight := false
var last_landing_speed := 0.0
var last_jump := false
var last_step := false

func configure(body: CharacterBody3D) -> void:
	body.floor_snap_length = 0.26
	body.floor_max_angle = WALKABLE_ANGLE
	body.floor_stop_on_slope = true
	body.floor_block_on_wall = true
	body.floor_constant_speed = true
	body.max_slides = 6

func reset() -> void:
	queue = 0.0
	edge_time = 0.0
	armed = false
	jump_in_flight = false
	last_landing_speed = 0.0
	last_jump = false
	last_step = false

func request_jump() -> void:
	queue = BUFFER_SECONDS

static func planar_velocity(current: Vector2,direction: Vector2,sprinting: bool,grounded: bool,delta: float,pace: float = 1.0) -> Vector2:
	var input := direction.limit_length()
	var target := input * (RUN if sprinting else WALK) * pace
	var rate := GROUND_ACCEL if grounded else AIR_ACCEL
	if input.length_squared()<0.00001:
		if not grounded:
			return current
		rate = GROUND_BRAKE
	elif grounded and (target.dot(current) < 0.0 or current.length_squared() > target.length_squared() + 0.03):
		rate = GROUND_BRAKE
	return current.move_toward(target,rate * delta)

static func impact_damage(down_speed: float) -> int:
	return clampi(roundi((down_speed-IMPACT_DAMAGE_SPEED)*6.0),0,58) if down_speed>IMPACT_DAMAGE_SPEED else 0

func simulate(body: CharacterBody3D,direction: Vector2,sprinting: bool,held_jump: bool,delta: float,pace: float = 1.0,external: Vector2 = Vector2.ZERO) -> void:
	var dt := minf(delta,0.05)
	var was_grounded := body.is_on_floor()
	last_landing_speed = 0.0
	last_jump = false
	last_step = false
	queue = maxf(0.0,queue-dt)
	if was_grounded:
		armed = true
		edge_time = COYOTE_SECONDS
	elif armed:
		edge_time = maxf(0.0,edge_time-dt)
	var horizontal := planar_velocity(Vector2(body.velocity.x,body.velocity.z),direction,sprinting,was_grounded,dt,pace)
	body.velocity.x = horizontal.x+external.x
	body.velocity.z = horizontal.y+external.y
	if armed and queue > 0.0 and (was_grounded or edge_time > 0.0):
		body.velocity.y = JUMP_VELOCITY
		queue = 0.0
		edge_time = 0.0
		armed = false
		jump_in_flight = true
		last_jump = true
	elif not was_grounded:
		if jump_in_flight and not held_jump and body.velocity.y > RELEASE_SPEED:
			body.velocity.y = RELEASE_SPEED
		body.velocity.y = maxf(-FALL_LIMIT,body.velocity.y-GRAVITY*dt)
	else:
		body.velocity.y = -0.15
	var intended := Vector3(horizontal.x,body.velocity.y,horizontal.y)
	var incoming := maxf(0.0,-body.velocity.y)
	if was_grounded and not last_jump and horizontal.length_squared()>0.04:
		last_step = raise_for_step(body,Vector3(horizontal.x,0.0,horizontal.y)*dt)
	body.move_and_slide()
	body.velocity=remove_clipped_drift(body.velocity,intended,Vector3(external.x,0.0,external.y))
	if body.is_on_floor():
		jump_in_flight = false
		if not was_grounded:
			last_landing_speed = incoming

static func remove_clipped_drift(actual: Vector3,intent: Vector3,external: Vector3) -> Vector3:
	# Recover only the environmental velocity which survived the collision.
	var remaining := actual
	for axis in range(3):
		var direction := signf(external[axis])
		var survived := clampf((actual[axis]-intent[axis])*direction,0.0,absf(external[axis]))
		remaining[axis] -= direction*survived
	return remaining

static func raise_for_step(body: CharacterBody3D,horizontal: Vector3) -> bool:
	var pose := body.global_transform
	var forward := horizontal.normalized()*maxf(horizontal.length(),0.155)
	var front := KinematicCollision3D.new()
	if not body.test_move(pose,forward,front,0.001):
		return false
	if front.get_collider() is RigidBody3D or front.get_normal().dot(Vector3.UP)>cos(WALKABLE_ANGLE):
		return false
	var raise_by := Vector3.UP * MAX_STEP
	if body.test_move(pose,raise_by,null,0.001):
		return false
	var raised := pose.translated(raise_by)
	if body.test_move(raised,forward,null,0.001):
		return false
	var landing := KinematicCollision3D.new()
	if not body.test_move(raised.translated(forward),Vector3.DOWN*(MAX_STEP+0.07),landing,0.001):
		return false
	if not landing.get_collider() is StaticBody3D or landing.get_normal().dot(Vector3.UP)<cos(WALKABLE_ANGLE):
		return false
	var rise := MAX_STEP + landing.get_travel().y
	if rise < 0.035 or rise > MAX_STEP+0.001:
		return false
	body.global_position.y += rise+0.005
	return true

