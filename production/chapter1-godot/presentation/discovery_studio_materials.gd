extends RefCounted
## Isolated studio surface library. Individual 4K authored maps plus shared 2K detail.
const Rock=preload("res://presentation/discovery_specimen_surface.gdshader")
const Plant=preload("res://presentation/discovery_botanical_surface.gdshader")
const GRAIN=preload("res://presentation/discovery_materials/micrograin_2k.tres")
const STRUCTURE=preload("res://presentation/discovery_materials/structure_2k.tres")
const Foliage=preload("res://presentation/foliage.gdshader")
# roughness, metal, relief, scale, vein amount, vein tint, pores, crystal response
const MINERALS={
	"copper_ore":[.64,.35,.020,1.1,.49,Color("#568e71"),.16,.16],
	"iron_ore":[.71,.18,.022,1.4,.32,Color("#a85d3e"),.21,.08],
	"tin_ore":[.49,.42,.014,1.35,.22,Color("#a6a09a"),.10,.38],
	"bauxite":[.91,.0,.028,1.8,.08,Color("#bd825e"),.28,.0],
	"coal":[.43,.0,.014,1.6,.08,Color("#42474a"),.08,.32],
	"sulfur":[.64,.0,.016,1.2,.20,Color("#e4cb60"),.12,.30],
	"limestone":[.87,.0,.024,1.2,.11,Color("#d3c9b2"),.26,.0],
	"clay":[.94,.0,.012,1.4,.13,Color("#bb9175"),.19,.0],
	"quartz":[.70,.0,.016,1.0,.12,Color("#d6e1da"),.11,.20],
	"stone":[.82,.0,.024,1.35,.17,Color("#a4a79b"),.24,.0]
}
# roughness, wax, vein prominence, solid fiber, leaf relief
const BOTANICAL={
	"wheat":[.69,.12,.48,.64,.003],
	"flax":[.68,.13,.42,.55,.003],
	"nettle":[.86,.03,.80,.48,.006],
	"garlic":[.63,.19,.34,.42,.003],
	"sage":[.91,.02,.58,.67,.006],
	"willow":[.66,.16,.47,.81,.004],
	"cork_oak":[.78,.10,.68,.95,.006],
	"barley":[.72,.09,.50,.70,.003],
	"lentil":[.68,.13,.52,.47,.004],
	"potato":[.81,.06,.66,.65,.005],
	"thyme":[.83,.06,.50,.63,.004],
	"peppermint":[.72,.15,.82,.52,.005],
	"rosemary":[.62,.23,.31,.78,.003],
	"lavender":[.89,.03,.43,.70,.005],
	"bamboo":[.59,.20,.38,.90,.003],
	"reed":[.73,.09,.46,.85,.004],
	"cotton":[.87,.03,.74,.80,.006]
}
const PAINT_DIR="res://presentation/discovery_materials/painted_4k/"
# Keep only the most recently requested pair here. A visible model may retain its own pair.
static var paint_id:=""
static var paint_pair:Array[Texture2D]=[]

static func paint_paths(id:String)->Array[String]:
	return [PAINT_DIR+id+"_albedo.svg",PAINT_DIR+id+"_hrm.svg"]

static func paint_for(id:String)->Array[Texture2D]:
	if id==paint_id and paint_pair.size()==2:return paint_pair
	var pair:Array[Texture2D]=[]
	for path:String in paint_paths(id):
		if not ResourceLoader.exists(path,"Texture2D"):return []
		var tex:=load(path) as Texture2D
		if tex==null or tex.get_width()!=4096 or tex.get_height()!=4096:return []
		pair.append(tex)
	paint_id=id
	paint_pair=pair
	return pair

static func release_paint_cache()->void:
	paint_pair=[]
	paint_id=""

static func bind_maps(m:ShaderMaterial,id:String)->void:
	m.set_shader_parameter("grain_map",GRAIN)
	m.set_shader_parameter("structure_map",STRUCTURE)
	var pair:=paint_for(id)
	m.set_shader_parameter("has_painted",pair.size()==2)
	m.set_shader_parameter("paint_color",pair[0] if pair.size()==2 else GRAIN)
	m.set_shader_parameter("paint_data",pair[1] if pair.size()==2 else STRUCTURE)

static func mineral(id:String,strata:float)->ShaderMaterial:
	var p:Array=MINERALS.get(id,MINERALS["stone"])
	var m:=ShaderMaterial.new()
	m.shader=Rock
	bind_maps(m,id)
	for i:int in range(8):
		var key:String=["material_roughness","mineral_metal","relief_strength","mineral_scale","vein_strength","vein_tint","pore_strength","crystal_strength"][i]
		m.set_shader_parameter(key,p[i])
	m.set_shader_parameter("layer_strength",strata)
	return m

static func accent(id:String,tone:Color,roughness:float,crystalline:bool)->ShaderMaterial:
	var m:=mineral(id,0.0)
	m.set_shader_parameter("vertex_palette",false)
	m.set_shader_parameter("paint_weight",.14 if crystalline else .45)
	m.set_shader_parameter("base_tint",tone)
	m.set_shader_parameter("material_roughness",roughness)
	m.set_shader_parameter("vein_strength",.025 if crystalline else .08)
	m.set_shader_parameter("relief_strength",.002 if crystalline else .012)
	m.set_shader_parameter("crystal_strength",.65 if crystalline else .0)
	m.set_shader_parameter("pore_strength",.02 if crystalline else .24)
	return m

static func botanical(id:String,leaf:bool)->ShaderMaterial:
	var p:Array=BOTANICAL.get(id,[.76,.09,.5,.5,.004])
	var m:=ShaderMaterial.new()
	m.shader=Plant
	bind_maps(m,id)
	m.set_shader_parameter("leaf_surface",leaf)
	m.set_shader_parameter("base_roughness",p[0] if leaf else maxf(.72,float(p[0])))
	m.set_shader_parameter("wax",p[1])
	m.set_shader_parameter("vein_strength",p[2])
	m.set_shader_parameter("fiber_strength",p[3])
	m.set_shader_parameter("relief_strength",p[4] if leaf else .009)
	return m

# Per-instance overrides only. Never edit the cached flora mesh or world materials.
static func dress_botanical(root:Node3D,id:String)->void:
	for node:Node in root.get_children():
		if not node is MeshInstance3D:continue
		var model:MeshInstance3D=node
		if model.mesh==null:continue
		for surface:int in range(model.mesh.get_surface_count()):
			var old:Material=model.mesh.surface_get_material(surface)
			var leaf:bool=old is ShaderMaterial and old.shader==Foliage
			model.set_surface_override_material(surface,botanical(id,leaf))
