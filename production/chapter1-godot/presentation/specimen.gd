extends PanelContainer
## A native 3D mineral card; no reference or external image bytes.
const Look = preload("res://presentation/palette.gd")
var spin: Node3D
var sample_view: SubViewport
var is_reduced := false

func _ready() -> void:
	custom_minimum_size.x = 224
	add_theme_stylebox_override("panel",Look.panel(Color("#14242d"),Look.EDGE,5,11))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",4)
	add_child(stack)
	Look.label(stack,"FIELD SPECIMEN",13,Look.MINT)
	var preview := SubViewportContainer.new()
	preview.stretch = true
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.custom_minimum_size = Vector2(188,170)
	stack.add_child(preview)
	sample_view = SubViewport.new()
	sample_view.own_world_3d = true
	sample_view.transparent_bg = true
	sample_view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	preview.add_child(sample_view)
	var stage := Node3D.new()
	sample_view.add_child(stage)
	spin = Node3D.new()
	stage.add_child(spin)
	spin.rotation.y = 0.45
	for i in range(5):
		var base := MeshInstance3D.new()
		base.mesh = crystal(0.27 + (i%2)*0.075,0.75 + i*0.083)
		var stone := StandardMaterial3D.new()
		stone.albedo_color = [Color("#89bbb1"),Color("#add3c8"),Color("#78a7a7"),Color("#c2d6c6"),Color("#689ca1")][i]
		stone.roughness = 0.26 + i*0.035
		stone.metallic = 0.22
		stone.rim_enabled = true
		stone.rim = 0.45
		stone.cull_mode = BaseMaterial3D.CULL_DISABLED
		base.material_override = stone
		base.position = Vector3(cos(i*1.64)*0.33,-0.47 + (i%2)*0.05,sin(i*1.64)*0.29)
		base.rotation = Vector3(-0.22*sin(float(i)),i*0.34,0.27*cos(float(i)))
		spin.add_child(base)
	var rig := Camera3D.new()
	rig.projection = Camera3D.PROJECTION_ORTHOGONAL
	rig.size = 2.05
	stage.add_child(rig)
	rig.position = Vector3(1.3,0.8,3.4)
	rig.look_at(Vector3(0,0.16,0))
	rig.make_current()
	light(stage,Vector3(-1.65,2.0,2),Color("#ffd69d"),2.35)
	light(stage,Vector3(1.6,0.7,-1.4),Color("#90e1dc"),1.75)
	Look.label(stack,"QUARTZ  /  SiO₂",16,Look.PAPER)
	Look.label(stack,"Visual model · not an assay",12,Look.MUTED)

func _process(delta: float) -> void:
	if is_visible_in_tree() and not is_reduced:
		spin.rotate_y(delta*0.34)

func light(root: Node3D,at: Vector3,tone: Color,power: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tone
	lamp.light_energy = power
	lamp.omni_range = 6
	root.add_child(lamp)

func crystal(radius: float, height: float) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_smooth_group(-1)
	var tip := Vector3(radius*0.16,height+radius*0.75,-radius*0.10)
	for side in range(6):
		var a := float(side)*TAU/6.0
		var b := float(side+1)*TAU/6.0
		var start := Vector3(cos(a)*radius,0,sin(a)*radius)
		var end := Vector3(cos(b)*radius,0,sin(b)*radius)
		var high_a := start+Vector3(0,height,0)
		var high_b := end+Vector3(0,height,0)
		for point in [start,high_a,end,end,high_a,high_b,high_a,tip,high_b,Vector3.ZERO,start,end]:
			mesh.add_vertex(point)
	mesh.generate_normals()
	return mesh.commit()
