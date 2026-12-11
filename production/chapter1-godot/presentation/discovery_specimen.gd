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
# Specimen-specific proportions and surface behavior: x/y/z, relief, layering.
const PROFILES={
	"copper_ore":[Vector3(1.10,.73,.88),.27,.12],
	"iron_ore":[Vector3(.94,.79,1.04),.20,.08],
	"tin_ore":[Vector3(1.06,.68,.92),.19,.15],
	"bauxite":[Vector3(1.08,.68,.98),.17,.06],
	"coal":[Vector3(1.12,.58,.93),.24,.76],
	"sulfur":[Vector3(.95,.68,1.05),.23,.05],
	"limestone":[Vector3(1.16,.60,.98),.13,.88],
	"clay":[Vector3(1.08,.52,1.0),.09,.52],
	"quartz":[Vector3(.98,.40,.86),.18,.06],
	"stone":[Vector3(1.0,.70,.94),.21,.18]
}
const Botany=preload("res://flora/specimen.gd")
const StudioMaterials=preload("res://presentation/discovery_studio_materials.gd")
var accents:Node3D
var view:SubViewport
var stage:Node3D
var pivot:Node3D
var specimen:MeshInstance3D
var current_id:=""
var botanical:Botany
var camera:Camera3D
var plinth:MeshInstance3D
var rim_band:MeshInstance3D
var field_diorama:Node3D
const FieldStage=preload("res://presentation/discovery_field_stage.gd")
var dragging:=false
var fit_radius:=1.65
var zoom_factor:=1.0
var orbit_pitch:=19.0
var orbit_yaw:=42.0
var default_target:=Vector3(0,.05,0)
const MIN_ZOOM:=.85
const MAX_ZOOM:=2.4

func build()->void:
	if is_instance_valid(view):return
	stretch=true
	custom_minimum_size.y=210
	view=SubViewport.new()
	view.own_world_3d=true
	view.transparent_bg=false
	view.size=Vector2i(640,360)
	view.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	view.msaa_3d=Viewport.MSAA_2X
	add_child(view)
	stage=Node3D.new()
	view.add_child(stage)
	var env:=WorldEnvironment.new()
	var lighting:=Environment.new()
	lighting.background_mode=Environment.BG_COLOR
	lighting.background_color=Color("#20363b")
	lighting.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	lighting.ambient_light_color=Color("#c0d5cb")
	lighting.ambient_light_energy=.42
	var sky_mat:=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("#405c71")
	sky_mat.sky_horizon_color=Color("#c6b69a")
	sky_mat.ground_bottom_color=Color("#182729")
	sky_mat.ground_horizon_color=Color("#66766e")
	var studio_sky:=Sky.new()
	studio_sky.sky_material=sky_mat
	lighting.sky=studio_sky
	# Keep the engine default reflection source; unsupported enum broke native import.
	lighting.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.environment=lighting
	stage.add_child(env)
	var key:=DirectionalLight3D.new()
	key.light_color=Color("#ffe0b0")
	key.light_energy=1.95
	key.rotation_degrees=Vector3(-43,-38,0)
	key.shadow_enabled=true
	stage.add_child(key)
	var rim:=DirectionalLight3D.new()
	rim.light_color=Color("#a5d8dc")
	rim.light_energy=1.05
	rim.rotation_degrees=Vector3(-25,125,0)
	stage.add_child(rim)
	var fill:=DirectionalLight3D.new()
	fill.light_color=Color("#91b7c4")
	fill.light_energy=.28
	fill.rotation_degrees=Vector3(-12,-145,0)
	stage.add_child(fill)
	pivot=Node3D.new()
	stage.add_child(pivot)
	pivot.rotation_degrees=Vector3(-8,28,0)
	specimen=MeshInstance3D.new()
	pivot.add_child(specimen)
	accents=Node3D.new()
	pivot.add_child(accents)
	plinth=MeshInstance3D.new()
	var pedestal:=CylinderMesh.new()
	pedestal.top_radius=1.46
	pedestal.bottom_radius=1.53
	pedestal.height=.16
	pedestal.radial_segments=64
	plinth.mesh=pedestal
	plinth.position.y=-.97
	var pedestal_material:=StandardMaterial3D.new()
	pedestal_material.albedo_color=Color("#293638")
	pedestal_material.roughness=.91
	plinth.material_override=pedestal_material
	stage.add_child(plinth)
	rim_band=MeshInstance3D.new()
	var band:=CylinderMesh.new()
	band.top_radius=1.52
	band.bottom_radius=1.52
	band.height=.025
	band.radial_segments=64
	rim_band.mesh=band
	rim_band.position.y=-1.015
	var bronze:=StandardMaterial3D.new()
	bronze.albedo_color=Color("#a28b59")
	bronze.metallic=.5
	bronze.roughness=.48
	rim_band.material_override=bronze
	stage.add_child(rim_band)
	field_diorama=FieldStage.build()
	stage.add_child(field_diorama)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	camera.size=3.45
	stage.add_child(camera)
	camera.position=Vector3(3.8,2.1,4.2)
	camera.look_at(Vector3(0,.05,0))
	camera.current=true
	botanical=Botany.new()
	pivot.add_child(botanical)
	botanical.hide()
	resized.connect(update_camera)
	mouse_exited.connect(func()->void:dragging=false)

static func supports(id:String)->bool:
	return COLORS.has(id)

func show_plant(definition:Dictionary)->void:
	build()
	show()
	var id:String=str(definition.id)+"_produce"
	if current_id==id:return
	current_id=id
	pivot.rotation_degrees=Vector3(0,28,0)
	specimen.hide()
	# Release old rock surface references before loading the botanical pair.
	specimen.material_override=null
	for child:Node in accents.get_children():
		accents.remove_child(child)
		child.queue_free()
	accents.hide()
	plinth.hide()
	rim_band.hide()
	field_diorama.hide()
	botanical.show()
	botanical.position=Vector3(0,-.65,0)
	botanical.show_species(definition,4)
	StudioMaterials.dress_botanical(botanical.geometry,str(definition.id))
	var bounds:=AABB()
	var have_bounds:=false
	for child:Node in botanical.geometry.get_children():
		if child is MeshInstance3D and child.mesh!=null:
			var local:AABB=child.transform*child.get_aabb()
			bounds=bounds.merge(local) if have_bounds else local
			have_bounds=true
	if have_bounds:
		botanical.position=-bounds.get_center()
		fit_radius=maxf(.1,bounds.size.length()*.5)
	else:
		fit_radius=1.65
	default_target=Vector3.ZERO
	reset_view()

func show_item(id:String)->void:
	if not supports(id):
		hide()
		return
	build()
	show()
	if current_id==id:return
	current_id=id
	pivot.rotation_degrees=Vector3(-8,28,0)
	botanical.hide()
	# Remove per-instance surface overrides from the hidden plant, not its cached mesh.
	if is_instance_valid(botanical.geometry):
		for child:Node in botanical.geometry.get_children():
			if child is MeshInstance3D and child.mesh!=null:
				for surface:int in range(child.mesh.get_surface_count()):child.set_surface_override_material(surface,null)
	specimen.show()
	accents.show()
	plinth.hide()
	rim_band.hide()
	field_diorama.show()
	default_target=Vector3(0,.05,0)
	for child:Node in accents.get_children():
		accents.remove_child(child)
		child.queue_free()
	var profile:Array=PROFILES[id]
	var proportions:Vector3=profile[0]
	var relief:float=profile[1]
	var strata:float=profile[2]
	var sphere:=SphereMesh.new()
	sphere.radius=1.0
	sphere.height=2.0
	sphere.radial_segments=96
	sphere.rings=48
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
		var facets:=maxf(absf(p.dot(Vector3(.86,.31,.40).normalized())),maxf(absf(p.dot(Vector3(-.23,.88,.42).normalized())),absf(p.dot(Vector3(.45,-.26,.85).normalized()))))
		var radius:=1.0+low*relief+grain*.055
		radius*=lerpf(1.0,minf(1.24,.94/maxf(.65,facets)),.45 if id!="clay" else .15)
		var shaped:=p*radius*proportions
		shaped.y+=sin(p.x*13.0+p.z*6.0)*strata*.065
		points[i]=shaped
		normals[i]=(normals[i]/proportions).normalized()
		var tint:Color=palette[0].lerp(palette[1],smoothstep(-.15,.48,low))
		tint=tint.lerp(palette[2],smoothstep(.80,.99,vein)*.65)
		var tone:=clampf(grain*.18,-.18,.18)
		colors[i]=tint.lightened(tone) if tone>=0.0 else tint.darkened(-tone)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	# Recompute normals after displacement, instead of lighting an old sphere.
	var builder:=SurfaceTool.new()
	builder.create_from_arrays(arrays,Mesh.PRIMITIVE_TRIANGLES)
	builder.generate_normals()
	specimen.mesh=builder.commit()
	specimen.material_override=StudioMaterials.mineral(id,strata)
	add_detail(id)
	# Include crystal tips and the display base in a conservative orbit-safe frame.
	var bounds:=mesh_bounds(pivot,Transform3D.IDENTITY)
	fit_radius=maxf(1.65,maxf(bounds.position.length(),bounds.end.length()))
	# The diagonal of the absolute-extents box bounds every rotated corner.
	var extents:=Vector3(maxf(absf(bounds.position.x),absf(bounds.end.x)),maxf(absf(bounds.position.y),absf(bounds.end.y)),maxf(absf(bounds.position.z),absf(bounds.end.z)))
	fit_radius=maxf(fit_radius,extents.length())
	field_diorama.position.y=bounds.position.y-.14
	reset_view()

func mesh_bounds(node:Node3D,relative:Transform3D)->AABB:
	var bounds:=AABB()
	var valid:=false
	if node is MeshInstance3D and node.mesh!=null and node.visible:
		bounds=relative*node.get_aabb()
		valid=true
	for child:Node in node.get_children():
		if child is Node3D and child.visible:
			var sub:=mesh_bounds(child,relative*child.transform)
			if sub.size.length_squared()>0.0:
				bounds=bounds.merge(sub) if valid else sub
				valid=true
	return bounds

func update_camera()->void:
	if not is_instance_valid(camera):return
	var aspect:=maxf(.25,size.x/maxf(1.0,size.y))
	camera.size=2.0*fit_radius*1.12/maxf(.25,minf(1.0,aspect))/zoom_factor
	var pitch:=deg_to_rad(orbit_pitch)
	var yaw:=deg_to_rad(orbit_yaw)
	var direction:=Vector3(cos(pitch)*sin(yaw),sin(pitch),cos(pitch)*cos(yaw))
	var distance:=maxf(6.0,fit_radius*4.0)
	camera.position=default_target+direction*distance
	camera.far=maxf(100.0,distance+fit_radius*4.0)
	camera.look_at(default_target)

func zoom_by(multiplier:float)->void:
	zoom_factor=clampf(zoom_factor*multiplier,MIN_ZOOM,MAX_ZOOM)
	update_camera()

func tilt_by(degrees:float)->void:
	orbit_pitch=clampf(orbit_pitch+degrees,-12.0,68.0)
	update_camera()

func reset_view()->void:
	zoom_factor=1.0
	orbit_pitch=19.0
	orbit_yaw=42.0
	if is_instance_valid(pivot):pivot.rotation_degrees=Vector3(0,28,0)
	update_camera()

func crystal(at:Vector3,height:float,width:float,tilt:Vector3,tone:Color,roughness:float)->void:
	var root:=Node3D.new()
	root.position=at
	root.rotation_degrees=tilt
	accents.add_child(root)
	var material:=StudioMaterials.accent(current_id,tone,roughness,true)
	var body:=CylinderMesh.new()
	body.top_radius=width
	body.bottom_radius=width*.94
	body.height=height*.72
	body.radial_segments=6
	var prism:=MeshInstance3D.new()
	prism.mesh=body
	prism.position.y=height*.36
	prism.material_override=material
	root.add_child(prism)
	var tip:=CylinderMesh.new()
	tip.bottom_radius=width
	tip.top_radius=0.0
	tip.height=height*.28
	tip.radial_segments=6
	var point:=MeshInstance3D.new()
	point.mesh=tip
	point.position.y=height*.86
	point.material_override=material
	root.add_child(point)

func nodule(at:Vector3,scale_value:Vector3,tone:Color)->void:
	var instance:=MeshInstance3D.new()
	var shape:=SphereMesh.new()
	shape.radius=1.0
	shape.height=2.0
	shape.radial_segments=12
	shape.rings=8
	instance.mesh=shape
	instance.position=at
	instance.scale=scale_value
	instance.material_override=StudioMaterials.accent(current_id,tone,.91,false)
	accents.add_child(instance)

func add_detail(id:String)->void:
	if id=="quartz":
		crystal(Vector3(-.28,.23,.12),.96,.18,Vector3(8,18,20),Color("#e0e5dd"),.24)
		crystal(Vector3(.12,.30,-.10),1.24,.22,Vector3(-9,42,-12),Color("#cad9d7"),.28)
		crystal(Vector3(.52,.18,.12),.65,.14,Vector3(16,10,-28),Color("#e4e5d9"),.30)
		crystal(Vector3(-.53,.12,-.14),.48,.13,Vector3(-19,33,31),Color("#bbcfcf"),.33)
		crystal(Vector3(.01,.26,.43),.46,.12,Vector3(23,11,8),Color("#f0e7d4"),.28)
	elif id=="sulfur":
		for i:int in range(7):
			var a:=float(i)*2.399963
			crystal(Vector3(cos(a)*.44,.42,sin(a)*.43),.23+.09*float(i%3),.10,Vector3(18*cos(a),float(i)*29.0,22*sin(a)),Color("#d9bd40").lightened(float(i%3)*.10),.43)
	elif id=="bauxite":
		for i:int in range(18):
			var a:=float(i)*2.399963
			var radius:=.69*sqrt(float(i)/18.0)
			var size_value:=.075+.025*float(i%3)
			nodule(Vector3(cos(a)*radius,.48-.23*radius,sin(a)*radius),Vector3(size_value,size_value*.80,size_value),Color("#a45f42").lightened(float(i%4)*.08))
	elif id=="tin_ore":
		for i:int in range(4):
			var a:=float(i)*1.85
			crystal(Vector3(cos(a)*.38,.42,sin(a)*.34),.22+.04*float(i),.095,Vector3(24*cos(a),45*float(i),24*sin(a)),Color("#594841").lightened(.10*float(i)),.36)

func rotate_by(degrees:float)->void:
	if is_instance_valid(pivot):pivot.rotate_y(deg_to_rad(degrees))

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed
		accept_event()
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		zoom_by(1.12 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.12)
		accept_event()
	elif event is InputEventMouseMotion and dragging:
		rotate_by(event.relative.x*.55)
		tilt_by(event.relative.y*.30)
		accept_event()
