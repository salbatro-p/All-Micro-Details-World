extends RefCounted
## P02 staging candidate. Existing gameplay colliders remain authoritative.
const ROOT := "res://art/p02/"
static var scenes: Dictionary = {}
static var meshes: Dictionary = {}
static var materials: Dictionary = {}
static var render_meshes: Dictionary = {}
static var foliage_materials: Dictionary = {}
static var last_player_world := Vector3(0,-1000,0)
static var corridor_active := false
const Clearance = preload("res://art/p02/foliage_clearance.gdshader")

# Keep the imported StandardMaterial3D resources for the independent import gate.
# Only the world-rendered leaf surfaces get shared clearance-aware PBR materials.
static func update_camera_corridor(player_at:Vector3,enabled:bool) -> void:
	last_player_world=player_at
	corridor_active=enabled
	for mat in foliage_materials.values():
		mat.set_shader_parameter("player_world",player_at)
		mat.set_shader_parameter("corridor_enabled",enabled)

static func runtime_mesh(id:String,lod:int) -> ArrayMesh:
	var original:=combined(id,lod)
	if original==null or id not in ["oak_crown","pine_crown"]: return original
	var key:="%s_lod%d"%[id,lod]
	if render_meshes.has(key): return render_meshes[key] as ArrayMesh
	var mesh:=ArrayMesh.new()
	for i in range(original.get_surface_count()):
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,original.surface_get_arrays(i))
		var source:=original.surface_get_material(i) as StandardMaterial3D
		if source==null: continue
		var material:Material=source
		if source.resource_name in ["leaf","leafgold","pine"]:
			var name_value:=source.resource_name
			if not foliage_materials.has(name_value):
				var mat:=ShaderMaterial.new()
				mat.shader=Clearance
				mat.set_shader_parameter("base_map",source.albedo_texture)
				mat.set_shader_parameter("normal_map",source.normal_texture)
				mat.set_shader_parameter("orm_map",source.roughness_texture)
				mat.set_shader_parameter("player_world",last_player_world)
				mat.set_shader_parameter("corridor_enabled",corridor_active)
				foliage_materials[name_value]=mat
			material=foliage_materials[name_value] as Material
		mesh.surface_set_material(i,material)
	render_meshes[key]=mesh
	return mesh

static func shared_material(mi:MeshInstance3D,surface:int) -> Material:
	var original:=mi.mesh.surface_get_material(surface)
	var key:=String(original.resource_name) if original!=null else ""
	if not ResourceLoader.exists(ROOT+"materials/"+key+".tres"):
		key=String(mi.name)
	var path:=ROOT+"materials/"+key+".tres"
	if not ResourceLoader.exists(path): return original
	if not materials.has(key): materials[key]=load(path) as Material
	return materials[key] as Material

static func get_scene(id:String,lod:int) -> PackedScene:
	var key := "%s_lod%d" % [id,lod]
	if not scenes.has(key):
		var path := ROOT+key+".gltf"
		if not ResourceLoader.exists(path): return null
		scenes[key]=load(path) as PackedScene
	return scenes[key] as PackedScene

static func mesh_nodes(n:Node) -> Array[MeshInstance3D]:
	var result:Array[MeshInstance3D]=[]
	if n is MeshInstance3D: result.append(n as MeshInstance3D)
	for child in n.get_children(): result.append_array(mesh_nodes(child))
	return result

static func attach(parent:Node3D,id:String,at:Vector3,scale_factor:Vector3=Vector3.ONE,rotation_y:float=0.0) -> bool:
	var levels:Array[ArrayMesh]=[]
	for lod in range(3):
		var model:=runtime_mesh(id,lod)
		if model==null: return false
		levels.append(model)
	var holder:=Node3D.new()
	holder.name="P02_"+id
	parent.add_child(holder)
	holder.position=at
	holder.scale=scale_factor
	holder.rotation.y=rotation_y
	var common:=levels[0].get_aabb().merge(levels[1].get_aabb()).merge(levels[2].get_aabb())
	for lod in range(3):
		var visual:=MeshInstance3D.new()
		visual.name="LOD%d"%lod
		visual.mesh=levels[lod]
		visual.custom_aabb=common
		visual.visibility_range_begin=[0.0,18.0,34.0][lod]
		visual.visibility_range_end=[18.0,34.0,0.0][lod]
		# Fade modes are deliberately not required on Compatibility; stable geometry is the first gate.
		holder.add_child(visual)
	return true

static func combined(id:String,lod:int) -> ArrayMesh:
	var key:="%s_lod%d"%[id,lod]
	if meshes.has(key): return meshes[key] as ArrayMesh
	var packed:=get_scene(id,lod)
	if packed==null: return null
	var model:=packed.instantiate() as Node3D
	var merged:=ArrayMesh.new()
	for mi in mesh_nodes(model):
		# Generator exports identity transforms for all material sections.
		var tr:=mi.transform
		var ancestor:=mi.get_parent()
		while ancestor is Node3D and ancestor!=model:
			tr=(ancestor as Node3D).transform*tr
			ancestor=ancestor.get_parent()
		if not tr.is_equal_approx(Transform3D.IDENTITY) or mi.mesh==null:
			model.free()
			return null
		for surface in range(mi.mesh.get_surface_count()):
			merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,mi.mesh.surface_get_arrays(surface))
			merged.surface_set_material(merged.get_surface_count()-1,shared_material(mi,surface))
	model.free()
	if merged.get_surface_count()==0:return null
	meshes[key]=merged
	return merged

# Instanced secondary foliage: no new placement RNG, no new solids, no persistent state.
static func batch(parent:Node3D,id:String,asset:String,transforms:Array[Transform3D],factor:Vector3,tree:bool=false) -> bool:
	if transforms.is_empty(): return false
	var levels:Array[ArrayMesh]=[]
	for lod in [2,1]:
		var m:=runtime_mesh(asset,lod)
		if m==null:return false
		levels.append(m)
	var visuals:Array[MultiMeshInstance3D]=[]
	var common:=AABB()
	for i in range(2):
		var m:=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=levels[i]
		m.instance_count=transforms.size()
		for j in range(transforms.size()):
			var t:Transform3D=transforms[j]
			t.basis=t.basis.scaled_local(factor)
			m.set_instance_transform(j,t)
		var v:=MultiMeshInstance3D.new()
		v.name=id if i==0 else id+("_Detail" if tree else "_P02Near")
		v.multimesh=m
		v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if tree else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(v)
		common=m.get_aabb() if i==0 else common.merge(m.get_aabb())
		visuals.append(v)
	for v in visuals:v.multimesh.custom_aabb=common.grow(.25)
	var switch_distance:=24.0 if tree else 18.0
	visuals[0].visibility_range_begin=switch_distance
	visuals[0].visibility_range_end=0.0 if tree else 38.0
	visuals[1].visibility_range_end=switch_distance
	return true

# Single cheap mesh for high-density ground cover; original deterministic positions.
static func ground_batch(parent:Node3D,id:String,transforms:Array[Transform3D],factor:Vector3) -> bool:
	if transforms.is_empty(): return false
	var mesh:=combined("salt_grass",2)
	if mesh==null:return false
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.mesh=mesh
	m.instance_count=transforms.size()
	for i in range(transforms.size()):
		var t:=transforms[i]
		t.basis=t.basis.scaled_local(factor)
		m.set_instance_transform(i,t)
	var v:=MultiMeshInstance3D.new()
	v.name=id
	v.multimesh=m
	v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.visibility_range_end=38.0
	parent.add_child(v)
	m.custom_aabb=m.get_aabb().grow(.25)
	return true

# Original dynamic height/volume geometry, route palette and wetness are kept.
static func apply_terrain(mat:ShaderMaterial) -> bool:
	var shader:=load("res://presentation/coastal_review_surface.gdshader") as Shader
	if shader==null:return false
	var maps:Dictionary={}
	for material in ["moss","soil","stone"]:
		for channel in ["albedo","normal","roughness"]:
			var key:String=material+"_"+channel
			var path:=ROOT+"terrain_maps/"+key+".png"
			if not ResourceLoader.exists(path):return false
			maps[key]=load(path) as Texture2D
	var saved:Dictionary={}
	for key in ["tint","brush_scale","worn","metal","rough","vertex_palette","geological","object_space_brush","ruin_masonry","camera_clearance","first_shore","headland_trail","lookout_trails","environment_wetness"]:
		var value:Variant=mat.get_shader_parameter(key)
		if value!=null:saved[key]=value
	mat.shader=shader
	for key in saved:mat.set_shader_parameter(key,saved[key])
	for key in maps:mat.set_shader_parameter("review_"+key,maps[key])
	mat.set_shader_parameter("review_materials",true)
	mat.set_shader_parameter("review_finish",true)
	return true

# Existing rock/ruin collider centers, dimensions and rotations remain authoritative.
static func fit_visual(parent:Node3D,id:String,center:Vector3,dimensions:Vector3,rot:Vector3) -> bool:
	var m:=combined(id,0)
	if m==null:return false
	var bounds:=m.get_aabb()
	if bounds.size.x<=0.001 or bounds.size.y<=0.001 or bounds.size.z<=0.001:return false
	var scale_factor:=dimensions/bounds.size
	var origin:=center-Basis.from_euler(rot)*(bounds.get_center()*scale_factor)
	if not attach(parent,id,origin,scale_factor):return false
	var holder:=parent.get_child(parent.get_child_count()-1) as Node3D
	holder.rotation=rot
	return true

# The fire is an actual curved 3D mesh, not a glowing ball. Shared emission material.
static var fire_material:StandardMaterial3D
static func attach_fire(parent:Node3D,at:Vector3)->bool:
	if not attach(parent,"camp_flame",at,Vector3(.85,.88,.85)):return false
	if fire_material==null:
		fire_material=StandardMaterial3D.new()
		fire_material.albedo_color=Color("#f19a4b")
		fire_material.emission_enabled=true
		fire_material.emission=Color("#ff8f37")
		fire_material.emission_energy_multiplier=.65
		fire_material.roughness=.85
	var holder:=parent.get_child(parent.get_child_count()-1)
	for child in holder.get_children():
		if child is MeshInstance3D:
			child.material_override=fire_material
			child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true
