extends RefCounted
## Decorative specimen stage only. Original low-cost geometry, not a world location.
static func material(tint:Color,rough:float=.88)->StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=tint
	m.roughness=rough
	return m
static func add_mesh(parent:Node3D,mesh:Mesh,at:Vector3,scale_value:Vector3,mat:Material)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.position=at
	n.scale=scale_value
	n.material_override=mat
	parent.add_child(n)
	return n
static func build()->Node3D:
	var root:=Node3D.new()
	root.name="FieldDiorama"
	var slab:=CylinderMesh.new()
	slab.top_radius=1.65
	slab.bottom_radius=1.72
	slab.radial_segments=12
	slab.height=.20
	add_mesh(root,slab,Vector3(0,-.12,0),Vector3(1.0,1.0,.86),material(Color("#4a4940")))
	var stone:=SphereMesh.new()
	stone.radial_segments=7
	stone.rings=4
	var moss:=material(Color("#59623a"))
	var earth:=material(Color("#6b614c"))
	var rock:=material(Color("#77736a"))
	var rng:=RandomNumberGenerator.new()
	rng.seed=90173
	for i:int in range(32):
		var a:=float(i)*2.399963
		var radius:=rng.randf_range(1.18,1.60)
		var p:=Vector3(cos(a)*radius,-.02,sin(a)*radius*.83)
		var size_value:=rng.randf_range(.07,.25)
		var chip:=add_mesh(root,stone,p,Vector3(size_value,.06+size_value*.22,size_value*.8),rock if i%3==0 else earth)
		chip.rotation.y=a
		if i%2==0:add_mesh(root,stone,p+Vector3.UP*.045,Vector3(size_value*.75,.035,size_value*.53),moss)
	var grass:=CylinderMesh.new()
	grass.bottom_radius=.012
	grass.top_radius=.001
	grass.height=.22
	grass.radial_segments=4
	var grass_mat:=material(Color("#8e9651"))
	for i:int in range(22):
		var a:=float(i)*2.399963
		var radius:=1.36+float(i%4)*.052
		var at:=Vector3(cos(a)*radius,.12,sin(a)*radius*.83)
		var blade:=add_mesh(root,grass,at,Vector3(1.0,.65+float(i%5)*.16,1.0),grass_mat)
		blade.rotation_degrees=Vector3(19*cos(a),0,22*sin(a))
	return root
