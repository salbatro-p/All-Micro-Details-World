extends PanelContainer
## Original inspectable presentation meshes. Isolated from gameplay and persistence.
const Look = preload("res://presentation/palette.gd")
const SUPPORTED := ["wood","stone","quartz","axe","hammer","lens"]
var view: SubViewport
var model: Node3D
var image: TextureRect
var caption: Label
var selected := ""
var angle := -.35
var materials: Dictionary = {}

func _ready() -> void:
	add_theme_stylebox_override("panel",Look.surface("panel",8))
	var stack := VBoxContainer.new()
	add_child(stack)
	Look.label(stack,"MATERIAL STUDIO  /  3D INSPECTION",12,Look.MINT)
	image=TextureRect.new()
	image.custom_minimum_size.y=156
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	stack.add_child(image)
	view=SubViewport.new()
	view.size=Vector2i(448,336)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	image.texture=view.get_texture()
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#172e37")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#bbc7c0")
	env.environment.ambient_light_energy=.48
	view.add_child(env)
	for spec: Array in [[Vector3(-35,-40,0),Color("#ffe1b5"),1.45],[Vector3(-22,145,0),Color("#91d5de"),1.15],[Vector3(-18,60,0),Color("#c0d5c8"),.45]]:
		var lamp:=DirectionalLight3D.new()
		lamp.rotation_degrees=spec[0]
		lamp.light_color=spec[1]
		lamp.light_energy=spec[2]
		view.add_child(lamp)
	model=Node3D.new()
	view.add_child(model)
	var camera:=Camera3D.new()
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.8
	camera.position=Vector3(2.2,1.9,4.8)
	camera.look_at(Vector3(0,.72,0))
	camera.current=true
	var stage:=CylinderMesh.new()
	stage.top_radius=1.07
	stage.bottom_radius=1.12
	stage.height=.12
	part(view,stage,Vector3(0,-.08,0),Vector3.ZERO,"stage",Color("#38535b"),.1,.84)
	var ring:=TorusMesh.new()
	ring.inner_radius=1.01
	ring.outer_radius=1.045
	part(view,ring,Vector3(0,-.012,0),Vector3.ZERO,"brass",Color("#c6ab79"),.35,.44)
	var row:=HBoxContainer.new()
	stack.add_child(row)
	for delta: float in [-.48,.48]:
		var turn:=Button.new()
		turn.text="Rotate left" if delta<0. else "Rotate right"
		turn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		Look.button_style(turn)
		row.add_child(turn)
		turn.pressed.connect(func() -> void: rotate_item(delta))
	caption=Look.label(stack,"",12,Look.MUTED)
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	visibility_changed.connect(request_frame)

func part(parent: Node, mesh: Mesh, at: Vector3, rotation: Vector3, key: String, tone: Color, metal: float=0., rough: float=.8) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.position=at
	node.rotation_degrees=rotation
	if not materials.has(key):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=tone
		mat.metallic=metal
		mat.roughness=rough
		materials[key]=mat
	node.material_override=materials[key]
	parent.add_child(node)
	return node

func cylinder(at: Vector3, rotation: Vector3, top: float, bottom: float, length: float, key: String, tone: Color, sides: int=16) -> void:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=top
	mesh.bottom_radius=bottom
	mesh.height=length
	mesh.radial_segments=sides
	part(model,mesh,at,rotation,key,tone)

func box(at: Vector3, dims: Vector3, rotation: Vector3, key: String, tone: Color) -> void:
	var mesh:=BoxMesh.new()
	mesh.size=dims
	part(model,mesh,at,rotation,key,tone)

func crystal(at: Vector3, r: float, length: float, tilt: Vector3, index: int) -> void:
	var shaft:=CylinderMesh.new()
	shaft.top_radius=r*.9
	shaft.bottom_radius=r
	shaft.height=length
	shaft.radial_segments=6
	var node:=part(model,shaft,at,tilt,"quartz"+str(index),Color("#9dd5c9").darkened(float(index)*.08),.12,.25)
	var tip:=CylinderMesh.new()
	tip.top_radius=0.
	tip.bottom_radius=r*.9
	tip.height=r*.9
	tip.radial_segments=6
	part(node,tip,Vector3(0,length*.5+r*.45,0),Vector3.ZERO,"quartz"+str(index),Color("#9dd5c9").darkened(float(index)*.08),.12,.25)

func show_item(id: String) -> void:
	if id not in SUPPORTED or not is_instance_valid(model):
		return
	if selected==id:
		request_frame()
		return
	selected=id
	for child in model.get_children():
		model.remove_child(child)
		child.queue_free()
	angle=-.35
	model.rotation.y=angle
	match id:
		"wood":
			for i in range(3):
				var at:=Vector3((i-1)*.32,.23+float(i%2)*.22,0.)
				cylinder(at,Vector3(90,0,12.0*(i-1)),.19,.23,1.45,"bark",Color("#76503a"),12)
				cylinder(at+Vector3(0,0,.715),Vector3(90,0,12.0*(i-1)),.155,.155,.035,"endgrain",Color("#d7ad77"),16)
				cylinder(at+Vector3(0,0,.74),Vector3(90,0,12.0*(i-1)),.085,.085,.015,"heartwood",Color("#a7794e"),12)
		"stone":
			for i in range(3):
				var mesh:=SphereMesh.new()
				mesh.radius=.43 if i==0 else .27
				mesh.height=.65 if i==0 else .44
				mesh.radial_segments=7
				mesh.rings=3
				part(model,mesh,Vector3((i-1)*.48,.33,0),Vector3(12*i,29*i,8*i),"rock"+str(i),Color("#879c9c").darkened(i*.12),0.,.92)
		"quartz":
			cylinder(Vector3(0,.14,0),Vector3.ZERO,.62,.69,.28,"rock",Color("#65797b"),7)
			for i in range(5):
				var at:=Vector3(cos(i*1.9)*.33,.55+i*.035,sin(i*1.9)*.33)
				crystal(at,.18+i*.012,.55+i*.045,Vector3(12*cos(i*1.9),0,12*sin(i*1.9)),i)
		"axe","hammer":
			cylinder(Vector3(0,.72,0),Vector3(0,0,-12),.085,.10,1.4,"handle",Color("#a77b4e"))
			for i in range(7):
				cylinder(Vector3(.115,.25+i*.045,0),Vector3(0,0,-12),.112,.112,.032,"wrap",Color("#4b5549"))
			if id=="axe":
				box(Vector3(-.23,1.22,0),Vector3(.54,.34,.19),Vector3(0,0,-9),"stone",Color("#8d9e9d"))
				var bevel:=PrismMesh.new()
				bevel.size=Vector3(.36,.42,.19)
				part(model,bevel,Vector3(-.52,1.22,0),Vector3(0,0,90),"blade",Color("#c4d4ca"),.08,.52)
			else:
				var head:=CylinderMesh.new()
				head.top_radius=.24
				head.bottom_radius=.26
				head.height=.88
				head.radial_segments=7
				part(model,head,Vector3(0,1.22,0),Vector3(0,0,90),"stone",Color("#8d9e9d"),.02,.78)
			for i in range(4):
				cylinder(Vector3(-.07,1.05+i*.06,0),Vector3(0,0,-12),.15,.15,.043,"lash",Color("#bc9a66"))
		"lens":
			cylinder(Vector3(-.28,.46,0),Vector3(0,0,-36),.09,.105,.77,"handle",Color("#a77b4e"))
			var rim:=TorusMesh.new()
			rim.inner_radius=.48
			rim.outer_radius=.57
			part(model,rim,Vector3(0,1.05,0),Vector3(90,0,0),"brass",Color("#c6ab79"),.35,.44)
			var glass:=CylinderMesh.new()
			glass.top_radius=.485
			glass.bottom_radius=.485
			glass.height=.075
			glass.radial_segments=32
			part(model,glass,Vector3(0,1.05,0),Vector3(90,0,0),"glass",Color("#86c9c1"),.15,.18)
	caption.text=id.capitalize()+"  ·  stylized inspection model"
	request_frame()

func rotate_item(amount: float) -> void:
	if not is_instance_valid(model):
		return
	angle=wrapf(angle+amount,-PI,PI)
	model.rotation.y=angle
	request_frame()

func request_frame() -> void:
	if is_instance_valid(view) and is_visible_in_tree() and DisplayServer.get_name()!="headless":
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
