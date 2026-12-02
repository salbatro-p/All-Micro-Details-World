extends RefCounted
## Two instanced batches per terrain chunk; stable decorative scatter (not resources).
const Solid = preload("res://physics/world_solids.gd")
const Art = preload("res://presentation/art.gd")
static var bark_mesh: CylinderMesh
static var leaf_mesh: SphereMesh

static func visual_for(game: Node3D, chunk: Node3D, id: Vector2i, width: int) -> void:
	var seed_text := "%d/%s/%d/%d" % [game.state.seed_value,game.state.occupied,id.x,id.y]
	var random := RandomNumberGenerator.new()
	random.seed = seed_text.hash()
	if bark_mesh == null:
		bark_mesh = CylinderMesh.new()
		bark_mesh.radial_segments = 7
		bark_mesh.rings = 1
		bark_mesh.top_radius = 0.075
		bark_mesh.bottom_radius = 0.16
		bark_mesh.height = 1.85
		leaf_mesh = SphereMesh.new()
		leaf_mesh.radial_segments = 9
		leaf_mesh.rings = 5
	var stalks: Array[Transform3D] = []
	var crowns: Array[Transform3D] = []
	for index in range(13):
		var x := float(id.x*width)+random.randf_range(0.5,width-0.5)
		var z := float(id.y*width)+random.randf_range(0.5,width-0.5)
		var p := Vector2(x,z)
		var y: float = game.ground(x,z)
		if y < 0.87 or p.length()<10.8 or p.distance_to(Vector2(18,10))<4.9 or (p.x>8.0 and p.x<19.0 and absf(p.y-p.x*0.53)<2.65):
			continue
		if sin(x*0.11)*cos(z*0.12)<-0.65:
			continue
		var height := random.randf_range(0.82,2.0)
		var tilt := random.randf_range(-0.20,0.20)
		var base := Vector3(x,y,z)
		stalks.append(Transform3D(Basis(Vector3.RIGHT,tilt).scaled_local(Vector3(height*0.88,height,height*0.88)),base+Vector3(0,height*0.88,0)))
		for lobe in range(3):
			var heading := lobe*TAU/3.0+index*.35
			var depth := random.randf_range(.77,1.20)*height
			var where := base+Vector3(cos(heading)*height*.54,height*(1.53+lobe*.23),sin(heading)*height*.53)
			var wings := Vector3(depth*1.20,depth*0.91,depth*1.13)
			crowns.append(Transform3D(Basis(Vector3.UP,heading).scaled_local(wings),where))
	if not stalks.is_empty():
		var wood := Solid.body(chunk,"GroveTrunks")
		for tr in stalks:
			var axis := tr.basis.y * 0.925
			Solid.trunk(wood,tr.origin-axis,tr.origin+axis,0.137*tr.basis.x.length())
	batch(chunk,bark_mesh,stalks,Art.surface(Color("#62584e"),5.7,0.40))
	batch(chunk,leaf_mesh,crowns,Art.surface(Color("#3a6554"),3.5,0.42))

static func batch(root: Node3D, mesh: Mesh, entries: Array[Transform3D], mat: Material) -> void:
	if entries.is_empty():
		return
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = mesh
	m.instance_count = entries.size()
	for i in range(entries.size()):
		m.set_instance_transform(i,entries[i])
	var visual := MultiMeshInstance3D.new()
	visual.multimesh = m
	visual.material_override = mat
	root.add_child(visual)
