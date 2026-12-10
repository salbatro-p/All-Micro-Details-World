extends VBoxContainer
## A small isolated, on-demand 3D portrait using the same verified owner asset as gameplay.
## No gameplay body, shared world, physics or new save state.
const Avatar = preload("res://presentation/anfa.gd")
const Look = preload("res://presentation/palette.gd")
const Review = preload("res://presentation/anfa_production_review.gd")
var note: Label
const SIZE := Vector2i(480,360)
var viewport: SubViewport
var model: Node3D
var portrait_image: TextureRect
var angle := -0.27
var tool := ""
var owned_tools: Dictionary = {}

func setup(owned: Dictionary, active: String) -> void:
	name = "KitPortrait"
	owned_tools=owned.duplicate()
	tool = active if active in ["axe","hammer"] and owned.has(active) else ""
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel",Look.surface("panel",7))
	add_child(frame)
	var image := TextureRect.new()
	portrait_image=image
	image.custom_minimum_size = Vector2(0,220)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(image)
	viewport = SubViewport.new()
	viewport.name = "PortraitViewport"
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(viewport)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#122a32")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#b8d4dc")
	env.environment.ambient_light_energy = 0.65
	viewport.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38,-35,0)
	key.light_color = Color("#fce2bf")
	key.light_energy = 1.40
	viewport.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-25,155,0)
	rim.light_color = Color("#78c9d5")
	rim.light_energy = 1.12
	viewport.add_child(rim)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-14,58,0)
	fill.light_color = Color("#b8d5cc")
	fill.light_energy = .36
	viewport.add_child(fill)
	var pedestal := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.58
	disc.bottom_radius = 0.63
	disc.height = 0.06
	pedestal.mesh = disc
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("#34515a")
	finish.roughness = 0.85
	pedestal.material_override = finish
	pedestal.position.y = -0.045
	viewport.add_child(pedestal)
	# Small fixed stage in the isolated preview, never a gameplay collision object.
	var ring := MeshInstance3D.new()
	var trim := TorusMesh.new()
	trim.inner_radius = .55
	trim.outer_radius = .61
	ring.mesh = trim
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("#b7b48d")
	brass.metallic = .45
	brass.roughness = .48
	ring.material_override = brass
	ring.position.y = -.035
	viewport.add_child(ring)
	var avatar := Avatar.new()
	avatar.preview_only = true
	viewport.add_child(avatar)
	model = avatar
	model.rotation.y = angle
	avatar.carry(tool)
	avatar.animate(0.016,0.0,true)
	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.22
	camera.position = Vector3(0,1.16,-4.0)
	camera.look_at(Vector3(0,0.88,0),Vector3.UP)
	camera.current = true
	image.texture = viewport.get_texture()
	var controls := HBoxContainer.new()
	add_child(controls)
	for pair: Array in [["‹",-.45],["›",.45]]:
		var turn := Button.new()
		turn.text = pair[0]
		turn.tooltip_text = "Rotate character left" if pair[1]<0.0 else "Rotate character right"
		turn.custom_minimum_size = Vector2(42,30)
		turn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Look.button_style(turn)
		controls.add_child(turn)
		var step: float = pair[1]
		turn.pressed.connect(func() -> void: rotate_portrait(step))
	note = Look.label(self,"ANFA  /  STANDARD FIELD MODEL",11,Look.MUTED)
	# Show the latest model even when a tool is selected, in a neutral portrait.
	# Until native grip calibration passes, omit tools rather than showing a different face.
	if Review.p03_requested() and not Review.asset_argument().is_empty():
		if avatar.enable_production_review(Review.asset_argument()):
			avatar.carry("")
			avatar.production_review.show_candidate(true)
			note.text="ANFA  /  P03 PRIVATE PREVIEW (NEUTRAL)"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	visibility_changed.connect(request_frame)
	request_frame()

func set_compact(compact: bool) -> void:
	if is_instance_valid(portrait_image):
		portrait_image.custom_minimum_size.y=146. if compact else 220.

func preview_tool(id: String) -> void:
	if not is_instance_valid(model) or id not in ["axe","hammer"] or not owned_tools.has(id):
		return
	tool=id
	if is_instance_valid(model.production_review):
		model.carry("")
		model.production_review.show_candidate(true)
		note.text="ANFA  /  P03 PRIVATE PREVIEW (NEUTRAL)"
	else:
		model.carry(tool)
		model.animate(.016,0.,true)
		note.text="ANFA  /  STANDARD FIELD MODEL"
	request_frame()

func rotate_portrait(amount: float) -> void:
	if not is_instance_valid(model):
		return
	angle = wrapf(angle+amount,-PI,PI)
	model.rotation.y = angle
	request_frame()

func request_frame() -> void:
	if is_instance_valid(viewport) and is_visible_in_tree() and DisplayServer.get_name()!="headless":
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
