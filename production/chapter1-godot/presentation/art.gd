extends RefCounted
## Original procedural geometry, shaders and palettes. Art-only; no gameplay state.
const Paint = preload("res://presentation/painterly.gdshader")
const Water = preload("res://presentation/water.gdshader")
static var materials: Dictionary = {}
static var meshes: Dictionary = {}

# Authored lighting profiles. Always assign all fields so water cannot tint the next scene.
const FIRST_LIGHT_SUN:=Vector3(-29,-48,0)
static func atmosphere(env:Environment,room:bool,underwater:bool=false) -> void:
	env.fog_enabled=true
	if room:
		env.ambient_light_color=Color("#aebfd3")
		env.ambient_light_energy=.13
		env.fog_light_color=Color("#697c80")
		env.fog_density=.001
		env.fog_sky_affect=0.0
		env.fog_sun_scatter=0.0
		env.fog_aerial_perspective=0.0
	elif underwater:
		env.ambient_light_color=Color("#9bc4c9")
		env.ambient_light_energy=.62
		env.fog_light_color=Color("#3e8d90")
		env.fog_density=.15
		env.fog_sky_affect=1.0
		env.fog_sun_scatter=0.0
		env.fog_aerial_perspective=0.0
	else:
		env.ambient_light_color=Color("#a5bcd5")
		env.ambient_light_energy=.63
		env.fog_light_color=Color("#99b0b4")
		env.fog_density=.0065
		env.fog_sky_affect=.12
		env.fog_sun_scatter=.16
		env.fog_aerial_perspective=.14

static func surface(color: Color, size: float = 6.0, wear: float = 0.28, metal: float = 0.0) -> ShaderMaterial:
	var key := "%s/%f/%f/%f" % [color.to_html(),size,wear,metal]
	if not materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = Paint
		mat.set_shader_parameter("tint",color)
		mat.set_shader_parameter("brush_scale",size)
		mat.set_shader_parameter("worn",wear)
		mat.set_shader_parameter("metal",metal)
		materials[key] = mat
	return materials[key]

# Geological material is cached separately from cut masonry.
static func geology(color:Color) -> ShaderMaterial:
	var key: String="geology/"+color.to_html()
	if not materials.has(key):
		var mat:=surface(color,3.7,.23).duplicate() as ShaderMaterial
		mat.set_shader_parameter("geological",true)
		materials[key]=mat
	return materials[key]

static func masonry(color:Color) -> ShaderMaterial:
	var key:String="ruin-masonry/"+color.to_html()
	if not materials.has(key):
		var mat:=surface(color,3.7,.23).duplicate() as ShaderMaterial
		mat.set_shader_parameter("ruin_masonry",true)
		materials[key]=mat
	return materials[key]

# Two short chevrons on an existing face, local +Y is the pointing direction.
# Ornament only; never indicates a new power, quest or interaction.
static func ruin_motif(parent:Node3D,at:Vector3,orientation:Vector3,scale_value:float=1.0) -> Node3D:
	var root:=Node3D.new()
	root.name="RuinMotif"
	root.position=at
	root.rotation=orientation
	parent.add_child(root)
	for row in range(2):
		for side:float in [-1.0,1.0]:
			var bar:=box(root,Vector3(side*.047,(.047-float(row)*.085),0)*scale_value,Vector3(.122,.018,.013)*scale_value,"#c4a36d",.38)
			bar.rotation.z=-side*.62
			bar.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return root

static func canopy(color: Color) -> ShaderMaterial:
	var key:="close-camera-canopy/"+color.to_html()
	if not materials.has(key):
		var mat:=surface(color).duplicate() as ShaderMaterial
		mat.set_shader_parameter("camera_clearance",true)
		materials[key]=mat
	return materials[key]

static func start_material(terrain: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Paint if terrain else Water
	if terrain:
		mat.set_shader_parameter("vertex_palette",true)
		mat.set_shader_parameter("brush_scale",2.1)
		mat.set_shader_parameter("worn",0.37)
	return mat

static func attach(parent: Node3D, shape: Mesh, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = material
	part.position = at
	part.scale = size
	parent.add_child(part)
	return part

static func box(parent: Node3D, at: Vector3, size: Vector3, tint: String, metal: float = 0.0) -> MeshInstance3D:
	if not meshes.has("box"):
		meshes.box = BoxMesh.new()
	return attach(parent,meshes.box,at,size,surface(Color(tint),6.0,0.32,metal))

static func sphere(parent: Node3D, at: Vector3, size: Vector3, tint: String, faceted: bool = false) -> MeshInstance3D:
	var key := "stone" if faceted else "sphere"
	if not meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 8 if faceted else 18
		mesh.rings = 4 if faceted else 9
		meshes[key] = mesh
	return attach(parent,meshes[key],at,size,surface(Color(tint)))

static func tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, tint: String, metal: float = 0.2) -> MeshInstance3D:
	if not meshes.has("tube"):
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.5
		mesh.bottom_radius = 0.5
		mesh.height = 1.0
		mesh.radial_segments = 12
		mesh.rings = 1
		meshes.tube = mesh
	var offset := b-a
	var node := attach(parent,meshes.tube,(a+b)*0.5,Vector3.ONE,surface(Color(tint),7.0,0.24,metal))
	node.basis = Basis(Quaternion(Vector3.UP,offset.normalized())).scaled_local(Vector3(radius*2,offset.length(),radius*2))
	return node

static func emissive(parent: Node3D, at: Vector3, size: Vector3, tint: Color) -> void:
	var node := box(parent,at,size,tint.to_html())
	var light := StandardMaterial3D.new()
	light.albedo_color = tint
	light.emission_enabled = true
	light.emission = tint
	light.emission_energy_multiplier = 1.5
	node.material_override = light
