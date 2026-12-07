extends Node3D
## Bounded specific props. Dynamic state stored independently of terrain and resources.
const Tide = preload("res://physics/ocean_motion.gd")
const Art = preload("res://presentation/art.gd")
const SPECS := [
	["trail_crate",Vector2(5.6,0.8),6.0,Vector3(0.67,0.56,0.49)],
	["drift_stone",Vector2(6.8,4.2),19.0,Vector3(0.59,0.42,0.58)],
]
var items: Dictionary = {}
var rests: Dictionary = {}
var paused := false

func place(game: Node3D,saved: Dictionary) -> void:
	name = "LooseFieldObjects"
	for spec in SPECS:
		var id: String = spec[0]
		var coords: Vector2 = spec[1]
		var size_of_prop: Vector3 = spec[3]
		var object := RigidBody3D.new()
		object.name = id
		object.mass = spec[2]
		object.linear_damp = 0.46
		object.angular_damp = 1.8
		object.continuous_cd = true
		object.collision_layer = 4
		object.collision_mask = 5
		var surface := PhysicsMaterial.new()
		surface.friction = 0.32 if id=="trail_crate" else 0.79
		surface.bounce = 0.06 if id=="trail_crate" else 0.10
		object.physics_material_override = surface
		var shape := CollisionShape3D.new()
		if id=="trail_crate":
			var box := BoxShape3D.new()
			box.size = size_of_prop
			shape.shape = box
		else:
			var rough_shape := SphereShape3D.new()
			rough_shape.radius = 0.25
			shape.shape = rough_shape
		object.add_child(shape)
		var home := Vector3(coords.x, game.ground(coords.x,coords.y)+size_of_prop.y*0.5+0.12,coords.y)
		add_child(object)
		object.position = home
		rests[id] = home
		items[id] = object
		if id == "trail_crate":
			Art.box(object,Vector3.ZERO,size_of_prop,"#765940")
			for offset in [-0.25,0.25]:
				Art.box(object,Vector3(offset,0,0),Vector3(0.075,size_of_prop.y+0.017,size_of_prop.z+0.021),"#a1875a")
			Art.box(object,Vector3(0,0,size_of_prop.z*0.511),Vector3(0.57,0.033,0.011),"#463e38")
		else:
			Art.sphere(object,Vector3.ZERO,size_of_prop*1.17,"#647273",true)
		if saved.has(id):
			var parts: Array = saved[id]
			object.position = from_set(parts,0)
			object.rotation = from_set(parts,3)
			object.linear_velocity = from_set(parts,6)
			object.angular_velocity = from_set(parts,9)

func freeze_state(freeze: bool) -> void:
	if paused == freeze:
		return
	paused = freeze
	for object in items.values():
		# Disabled integration must not destroy momentum across a modal.
		var linear:Vector3 = object.linear_velocity
		var angular:Vector3 = object.angular_velocity
		if freeze:
			object.set_meta("paused_v",linear)
			object.set_meta("paused_w",angular)
		object.freeze = freeze
		if not freeze:
			object.linear_velocity = object.get_meta("paused_v",Vector3.ZERO)
			object.angular_velocity = object.get_meta("paused_w",Vector3.ZERO)
			if object.linear_velocity.length_squared()+object.angular_velocity.length_squared()>0.002:
				object.sleeping = false

func observe() -> Dictionary:
	var result := {}
	for key in items:
		var object: RigidBody3D = items[key]
		var v:Vector3 = object.get_meta("paused_v",Vector3.ZERO) if paused else object.linear_velocity
		var w:Vector3 = object.get_meta("paused_w",Vector3.ZERO) if paused else object.angular_velocity
		if object.position.distance_to(rests[key]) > 80.0:
			continue
		result[key] = flat(object.position)+flat(object.rotation)+flat(v.limit_length(45.0))+flat(w.limit_length(50.0))
	return result

func apply_tide(game: Node3D) -> void:
	if paused:
		return
	for id in items:
		var object: RigidBody3D = items[id]
		if object.position.y>Tide.SURFACE+0.28:
			continue
		var sample := object.position-Vector3.UP*0.21
		sample.y = minf(sample.y,Tide.SURFACE-0.01)
		if not game.water_at(sample):
			continue
		var depth := clampf((Tide.SURFACE-(object.position.y-0.26))/0.52,0.0,1.0)
		if depth > 0.0:
			var force := Vector3.UP*Tide.lift_force(object.mass,depth,id=="trail_crate")
			object.apply_central_force(force-(object.linear_velocity-game.coastal.current(sample))*(object.mass*1.20*depth))

func recover_outside() -> void:
	for key in items:
		var object: RigidBody3D = items[key]
		if object.position.y < -7.0 or object.position.distance_to(rests[key]) > 75.0:
			object.position = rests[key]
			object.rotation = Vector3.ZERO
			object.linear_velocity = Vector3.ZERO
			object.angular_velocity = Vector3.ZERO

# An intentional push is a physical impulse, not a transform write.
# Saved crate poses are preserved; players can move a displaced crate too.
func push_candidate(player: CharacterBody3D,forward: Vector3) -> RigidBody3D:
	var crate: RigidBody3D=items.get("trail_crate")
	if not is_instance_valid(crate) or crate.freeze or paused:
		return null
	var delta:=crate.global_position-player.global_position
	var planar:=Vector3(delta.x,0,delta.z)
	var facing:=Vector3(forward.x,0,forward.z).normalized()
	if planar.length()<.25 or planar.length()>1.55 or absf(delta.y)>.85 or planar.normalized().dot(facing)<.55:
		return null
	var ray:=PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*.38,crate.global_position,37,[player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.collider!=crate:
		return null
	return crate

func push_crate(player: CharacterBody3D,forward: Vector3) -> bool:
	var crate:=push_candidate(player,forward)
	if crate==null:
		return false
	var direction:=crate.global_position-player.global_position
	direction.y=0.
	direction=direction.normalized()
	# Limit repeat pushes along the direction; never teleport or erase collisions.
	var speed:=crate.linear_velocity.dot(direction)
	if speed>=1.35:
		return false
	crate.sleeping=false
	crate.apply_central_impulse(direction*crate.mass*minf(.95,1.35-speed))
	return true

static func flat(v: Vector3) -> Array:
	return [v.x,v.y,v.z]

static func from_set(numbers: Array,i: int) -> Vector3:
	return Vector3(float(numbers[i]),float(numbers[i+1]),float(numbers[i+2]))

static func transfer(player: CharacterBody3D, intent: Vector3, delta: float) -> void:
	var once := {}
	for i in range(player.get_slide_collision_count()):
		var hit := player.get_slide_collision(i)
		var body := hit.get_collider() as RigidBody3D
		if body == null or body.freeze or body.collision_layer != 4 or once.has(body):
			continue
		var direction := -hit.get_normal().slide(Vector3.UP).normalized()
		var relative := (intent-body.linear_velocity).dot(direction)
		if relative <= 0.2:
			continue
		var force := minf(74.0,relative*17.0)
		body.apply_central_impulse(direction*force*delta)
		once[body] = true
