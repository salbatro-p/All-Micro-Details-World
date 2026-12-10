extends SubViewportContainer
## Isolated, rotatable illustrative mineral specimen. No scene or physics mutation.
const COLORS={
	"copper_ore":[Color("#635c50"),Color("#398772"),Color("#9e7651")],
	"iron_ore":[Color("#514b48"),Color("#a75239"),Color("#726663")],
	"tin_ore":[Color("#69655a"),Color("#52433b"),Color("#b1a7a0")],
	"bauxite":[Color("#8c5943"),Color("#c68a64"),Color("#d4ad85")],
	"coal":[Color("#292b2e"),Color("#50535a"),Color("#77777a")],
	"sulfur":[Color("#6f6455"),Color("#d2b539"),Color("#f1dc78")],
	"limestone":[Color("#777b73"),Color("#b8b39f"),Color("#dfd8bb")],
	"clay":[Color("#89674f"),Color("#b27e5e"),Color("#cf9d7e")],
	"quartz":[Color("#777b7f"),Color("#d2dedc"),Color("#f5f0dc")],
	"stone":[Color("#636967"),Color("#92918a"),Color("#b1aba0")]
}
var view:SubViewport
var stage:Node3D
var pivot:Node3D
var specimen:MeshInstance3D
var current_id:=""
var dragging:=false

func build()->void:
	if is_instance_valid(view):return
	stretch=true
	custom_minimum_size.y=210
	view=SubViewport.new()
	view.own_world_3d=true
	view.transparent_bg=true
	view.size=Vector2i(640,360)
	view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	add_child(view)
	stage=Node3D.new()
	view.add_child(stage)
	var env:=WorldEnvironment.new()
	var lighting:=Environment.new()
	lighting.background_mode=Environment.BG_COLOR
	lighting.background_color=Color("#162426")
	lighting.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	lighting.ambient_light_color=Color("#c0d5cb")
	lighting.ambient_light_energy=.55
	env.environment=lighting
	stage.add_child(env)
	var key:=DirectionalLight3D.new()
	key.light_color=Color("#ffe0b0")
	key.light_energy=1.7
	key.rotation_degrees=Vector3(-43,-38,0)
	stage.add_child(key)
	var rim:=DirectionalLight3D.new()
	rim.light_color=Color("#a5d8dc")
	rim.light_energy=.85
	rim.rotation_degrees=Vector3(-25,125,0)
	stage.add_child(rim)
	pivot=Node3D.new()
	stage.add_child(pivot)
	pivot.rotation_degrees=Vector3(-8,28,0)
	specimen=MeshInstance3D.new()
	pivot.add_child(specimen)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.9
	stage.add_child(camera)
	camera.position=Vector3(3.8,2.1,4.2)
	camera.look_at(Vector3(0,.05,0))
	camera.current=true

static func supports(id:String)->bool:
	return COLORS.has(id)

func show_item(id:String)->void:
	if not supports(id):
		hide()
		return
	build()
	show()
	if current_id==id:return
	current_id=id
	pivot.rotation_degrees=Vector3(-8,28,0)
	var sphere:=SphereMesh.new()
	sphere.radius=1.0
	sphere.height=2.0
	sphere.radial_segments=48
	sphere.rings=24
	var arrays:Array=sphere.get_mesh_arrays()
	var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var colors:=PackedColorArray()
	colors.resize(points.size())
	var palette:Array=COLORS[id]
	var seed_phase:=float(absi(id.hash())%4096)*.011
	var noise:=FastNoiseLite.new()
	noise.seed=absi(id.hash())%2147483647
	noise.frequency=2.8
	for i:int in range(points.size()):
		var p:=points[i]
		var low:=noise.get_noise_3dv(p*1.6)
		var grain:=noise.get_noise_3dv(p*8.0)
		var vein:=sin(p.x*12.0+p.y*5.4+sin(p.z*6.0+seed_phase)*2.0)
		var radius:=1.0+low*.25+grain*.08
		points[i]=p*radius*Vector3(1.10,.73,.90)
		normals[i]=(normals[i]/Vector3(1.10,.73,.90)).normalized()
		var tint:Color=palette[0].lerp(palette[1],smoothstep(-.15,.48,low))
		tint=tint.lerp(palette[2],smoothstep(.80,.99,vein)*.65)
		colors[i]=tint.lightened(clampf(grain*.18,-.18,.18))
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.roughness=.74
	material.metallic=.06 if id in ["copper_ore","iron_ore","tin_ore"] else 0.0
	specimen.mesh=mesh
	specimen.material_override=material

func rotate_by(degrees:float)->void:
	if is_instance_valid(pivot):pivot.rotate_y(deg_to_rad(degrees))

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		rotate_by(event.relative.x*.65)
		accept_event()
