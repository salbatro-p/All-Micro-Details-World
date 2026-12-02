extends RefCounted
## World-solid shape helpers with meter dimensions; no mesh-scaled physics shapes.
static func body(parent: Node3D,id: String) -> StaticBody3D:
	var object := StaticBody3D.new()
	object.name = id
	object.collision_layer = 1
	object.collision_mask = 0
	parent.add_child(object)
	return object

static func box(object: StaticBody3D,at: Vector3,dimensions: Vector3) -> CollisionShape3D:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collider.shape = shape
	collider.position = at
	object.add_child(collider)
	return collider

static func trunk(object: StaticBody3D,a: Vector3,b: Vector3,radius: float) -> CollisionShape3D:
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = a.distance_to(b)
	collider.shape = shape
	collider.position = a.lerp(b,0.5)
	collider.basis = Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	object.add_child(collider)
	return collider
