extends Node3D
## Original botanical art: curved leaf blades, layered painterly surfaces and species variation.
const Art=preload("res://presentation/art.gd")
const Leaf=preload("res://flora/leaf_mesh.gd")
var materials: Dictionary = {}
var geometry: Node3D
var last_key := ""

func material(c: Color) -> Material:
	if not materials.has(c):
		materials[c] = Art.surface(c,15.0,.19,0.0)
	return materials[c]

func ellipsoid(parent: Node3D, at: Vector3, extent: Vector3, c: Color, angle: float = 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.scale = extent
	n.position = at
	n.rotation.y = angle
	n.material_override = material(c)
	parent.add_child(n)

func branch(parent: Node3D, a: Vector3, b: Vector3, width: float, c: Color) -> void:
	var diff := b - a
	if diff.length() < 0.001:
		return
	var mesh := CylinderMesh.new()
	mesh.height = diff.length()
	mesh.top_radius = width * 0.55
	mesh.bottom_radius = width
	mesh.radial_segments = 8
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = (a + b) * 0.5
	n.quaternion = Quaternion(Vector3.UP, diff.normalized())
	n.material_override = material(c)
	parent.add_child(n)

func show_species(d: Dictionary, stage: int) -> void:
	var key := "%s:%d" % [d.id, stage]
	if key == last_key:
		return
	last_key = key
	if is_instance_valid(geometry):
		remove_child(geometry)
		geometry.queue_free()
	geometry = Node3D.new()
	add_child(geometry)
	var soil := Color("#493c35")
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(str(d.id))
	var green := Color("#648858").lerp(Color("#9bb56b"),rng.randf_range(.05,.46))
	var accent := Color(d.accent)
	var bark := Color("#75614d")
	ellipsoid(geometry, Vector3(0,-0.1,0), Vector3(1.5,0.22,1.5), soil)
	if stage < 0:
		return
	if stage == 0:
		ellipsoid(geometry, Vector3(0,0.06,0), Vector3(0.10,0.07,0.13), accent)
		return
	var growth: float = [0.0, 0.34, 0.63, 0.85, 1.0][clampi(stage,0,4)]
	var form: String = d.form
	var height := 0.85 * growth
	if form in ["broadleaf","birch","conifer","palm"]:
		height = 2.0 * growth
	elif form in ["rosette","root","vine"]:
		height = 0.34 * growth
	var ready := stage == 4
	if form == "conifer":
		branch(geometry,Vector3.ZERO,Vector3.UP*height,0.07*growth,bark)
		for i: int in range(5):
			var y := height * (0.28 + float(i)*0.15)
			var cone := CylinderMesh.new()
			cone.height = height*0.4
			cone.bottom_radius = (0.52 - float(i)*0.08)*growth
			cone.top_radius = 0.0
			cone.radial_segments = 10
			var n := MeshInstance3D.new()
			n.mesh = cone
			n.position.y = y
			n.material_override = material(green.darkened(float(i)*0.05))
			geometry.add_child(n)
		return
	if form in ["broadleaf","birch","palm"]:
		branch(geometry,Vector3.ZERO,Vector3.UP*height,0.09*growth,Color("#d9c9aa") if form=="birch" else bark)
		for i: int in range(7):
			var theta := float(i)*2.39996
			var tip := Vector3(cos(theta)*0.57,height*(0.69+0.04*float(i)),sin(theta)*0.57)
			branch(geometry,Vector3.UP*height*0.48,tip,0.035*growth,bark)
			ellipsoid(geometry,tip,Vector3(0.8,0.12,0.25)*growth if form=="palm" else Vector3(0.65,0.46,0.63)*growth,green.lightened(float(i%3)*0.08),theta)
			if ready and d.category=="orchard":
				ellipsoid(geometry,tip-Vector3.UP*0.17,Vector3(0.16,0.18,0.16),accent)
		return
	var leaves:=SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 10 if stage >= 3 else 5
	for i: int in range(count):
		var theta := float(i)*2.39996
		var spread := 0.38*growth
		var tip := Vector3(cos(theta)*spread,height*(0.65+float(i%3)*0.12),sin(theta)*spread)
		if form in ["grass","allium","fern"]:
			tip.y = height*(0.95+float(i%3)*0.15)
			spread *= 0.5
		branch(geometry,Vector3.ZERO,tip,0.016*growth,green.darkened(0.14))
		var leaf := Vector3(0.42,0.07,0.19)*growth
		if form in ["grass","allium","fern"]:
			leaf = Vector3(0.07,0.47,0.11)*growth
		elif form == "rosette":
			leaf = Vector3(0.48,0.12,0.30)*growth
		for j: int in range(3 if stage>=3 else 2):
			var yaw:=theta+float(j-1)*.64
			var end:=tip+Vector3(cos(yaw)*leaf.x,leaf.y*.5,sin(yaw)*leaf.x)
			if form in ["grass","allium","fern"]:
				end=tip+Vector3(cos(yaw)*.16,leaf.y,sin(yaw)*.16)
			Leaf.blade(leaves,tip,end,maxf(.025,leaf.z*.48),green.lightened(float((i+j)%3)*.08),.22 if form in ["root","herb","fern"] else .04)
		if ready and form in ["fruiting","pod","shrub","vine","grass","flowerhead"]:
			var fruit_size := Vector3(0.16,0.16,0.16)
			if form=="pod":
				fruit_size=Vector3(0.10,0.30,0.09)
			elif form=="vine":
				fruit_size=Vector3(0.33,0.23,0.28)
				tip.y=0.13
			elif form=="flowerhead":
				fruit_size=Vector3(0.34,0.22,0.34)
			ellipsoid(geometry,tip+Vector3.UP*0.07,fruit_size,accent,theta)
	Leaf.finish(leaves,geometry)
	if ready and form in ["root","allium"]:
		ellipsoid(geometry,Vector3(0,0.13,0),Vector3(0.29,0.34,0.29),accent)
