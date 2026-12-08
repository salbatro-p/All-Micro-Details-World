extends RefCounted
static func visit(node: Node3D, parent_transform: Transform3D, points: Array[Vector3]) -> void:
	var t: Transform3D=parent_transform*node.transform
	if node is MeshInstance3D and node.mesh!=null:
		var b: AABB=node.mesh.get_aabb()
		for i: int in range(8): points.append(t*b.get_endpoint(i))
	for child: Node in node.get_children():
		if child is Node3D: visit(child,t,points)
static func measure(node: Node3D) -> AABB:
	var points: Array[Vector3]=[]
	visit(node,Transform3D.IDENTITY,points)
	if points.is_empty(): return AABB()
	var b:=AABB(points[0],Vector3.ZERO)
	for pt: Vector3 in points: b=b.expand(pt)
	return b
