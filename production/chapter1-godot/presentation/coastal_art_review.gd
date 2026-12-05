extends RefCounted
## Original coastal mesh and material pack, private look-development only.
## Exact bytes; normal private owner play accepts only v1.1. QA retains isolated namespaces.
const KIT_BYTES:=241556
const KIT_SHA:="4a5e7542099b541eb2436871ca2253775cc8ea4d18c7784f454c5bdbade27982"
const KIT_V11_BYTES:=708888
const KIT_V11_SHA:="dd04ec4de53ac7cd73e98a702f2a740817591c38441ab89a5343f25ae28565d5"
const NAMES:=["Bark","Broadleaf","Cedar","Grass","Fern","Shale","Ashlar"]
const MAPS:={
	"moss_albedo":[255769,"c1d24d7325cdceedfdd048d29117ef5c9b3abaab3fdc26227f0804ca26ab841e"],
	"moss_normal":[430958,"77979cb184bb6b177c7e146085ac86db1c1b5ca00678a6ddec021ed27fb33530"],
	"moss_roughness":[65252,"76dc635fa9e95bf456507ed30f44ca8bc55bbb96938a0d510845fd0f4cfa4cce"],
	"soil_albedo":[238316,"2a09d3d36859936c8f1f0a13b9f55eae0d58ded9d0545ed4a07e808f6c434eb0"],
	"soil_normal":[431969,"1eb8b90e7dc00c7b086ddba005bc4d516f0573234ecbee8677621073410d9117"],
	"soil_roughness":[66860,"a942ff79930e6c269792afaca7ea5a50f6eefad89b4209fb5aede6df43680723"],
	"stone_albedo":[233619,"cf99899e104b5f5aa067b12e4bb6be3bef5d77c527a4a1c1779f92a21c336173"],
	"stone_normal":[430191,"b76e37be2c21b869b262bb05cdd58817de4647a5d504c9159817f50449552e61"],
	"stone_roughness":[65989,"208738bebbf2877bf8bfb8a6b6b8f8571d00b0821bb94ff2b35ed4ebeab3520c"]
}
const BATCH_ASSET:={"GroveBark":"Bark","GroveBroadleaf":"Broadleaf","GroveCedar":"Cedar","GroveGroundCover":"Grass","CoastalFerns":"Fern","CoastalShale":"Shale"}
const NEAR_RANGE:=34.0
static var enabled:=false
static var version:="v1.0"
static var near_range:=34.0
static var attempted:=false
static var reason:="default art"
static var meshes:Dictionary={}
static var textures:Dictionary={}
static var material_cache:Dictionary={}
static var surface_shader:Shader

static func authorized() -> bool:
	var project:String=ProjectSettings.get_setting("application/config/name","")
	return project.begins_with("WILDHAVEN-ENV-REVIEW-") or (project=="WILDHAVEN – Chapter I" and main_requested())

static func main_requested() -> bool:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--environment-main-asset="): return true
	return false

static func verified(path:String,size:int,digest:String) -> PackedByteArray:
	var f:=FileAccess.open(path,FileAccess.READ)
	if f==null: return PackedByteArray()
	if f.get_length()!=size:
		f.close()
		return PackedByteArray()
	var data:=f.get_buffer(size)
	f.close()
	var hash:=HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256)!=OK or hash.update(data)!=OK: return PackedByteArray()
	return data if data.size()==size and hash.finish().hex_encode()==digest else PackedByteArray()

static func fail(message:String) -> bool:
	reason=message
	meshes.clear()
	textures.clear()
	material_cache.clear()
	enabled=false
	return false

static func load_requested() -> bool:
	if attempted: return enabled
	attempted=true
	if not authorized(): return false
	var path:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--environment-review-asset="): path=arg.trim_prefix("--environment-review-asset=")
		if arg.begins_with("--environment-main-asset="): path=arg.trim_prefix("--environment-main-asset=")
	if path.is_empty() or not path.is_absolute_path() or path.get_extension().to_lower()!="glb":
		return fail("explicit absolute private GLB required")
	var bytes:=verified(path,KIT_V11_BYTES,KIT_V11_SHA)
	var expected_names:Array=NAMES.duplicate()
	if not bytes.is_empty():
		version="v1.1"
		near_range=24.0
		expected_names.append("Bloom")
	else:
		if main_requested(): return fail("main requires exact v1.1 kit")
		bytes=verified(path,KIT_BYTES,KIT_SHA)
	if bytes.is_empty(): return fail("kit digest/size mismatch")
	for key:String in MAPS:
		var spec:Array=MAPS[key]
		var png:=verified(path.get_base_dir().path_join(key+".png"),spec[0],spec[1])
		if png.is_empty(): return fail("map digest/size mismatch: "+key)
		var image:=Image.new()
		if image.load_png_from_buffer(png)!=OK or image.get_width()!=512 or image.get_height()!=512:
			return fail("invalid map: "+key)
		image.generate_mipmaps(key.ends_with("_normal"))
		textures[key]=ImageTexture.create_from_image(image)
	var document:=GLTFDocument.new()
	var state:=GLTFState.new()
	if document.append_from_buffer(bytes,"",state)!=OK: return fail("GLB import failed")
	var root:=document.generate_scene(state)
	if not root is Node3D:
		if is_instance_valid(root): root.free()
		return fail("invalid root")
	var found:=root.find_children("*","MeshInstance3D",true,false)
	if found.size()!=expected_names.size():
		root.free()
		return fail("wrong number of mesh assets")
	for item in found:
		var node:=item as MeshInstance3D
		var name_value:=String(node.name)
		if not name_value in expected_names or meshes.has(name_value) or node.mesh==null or node.mesh.get_surface_count()!=1 or not node.transform.is_equal_approx(Transform3D.IDENTITY):
			root.free()
			return fail("unrecognized mesh: "+name_value)
		var arrays:=node.mesh.surface_get_arrays(0)
		var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var colors:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
		if verts.is_empty() or verts.size()!=colors.size():
			root.free()
			return fail("missing vertex palette: "+name_value)
		meshes[name_value]=node.mesh
	root.free()
	for name_value in expected_names:
		if not meshes.has(name_value): return fail("missing "+name_value)
	enabled=true
	reason="verified "+version+" kit + 9 maps; private owner development" if main_requested() else "verified "+version+" kit + 9 maps; private review only"
	print("COAST ART REVIEW: ",reason)
	return true

static func apply_material(mat:ShaderMaterial) -> void:
	if not enabled: return
	if surface_shader==null:
		surface_shader=load("res://presentation/coastal_review_surface.gdshader") as Shader
	if surface_shader==null: return
	if mat.shader!=surface_shader:
		var saved:Dictionary={}
		for key:String in ["tint","brush_scale","worn","metal","rough","vertex_palette","geological","object_space_brush","ruin_masonry","camera_clearance","first_shore","headland_trail","lookout_trails"]:
			var value:Variant=mat.get_shader_parameter(key)
			if value!=null: saved[key]=value
		mat.shader=surface_shader
		for key:String in saved:
			mat.set_shader_parameter(key,saved[key])
	for key:String in textures:
		mat.set_shader_parameter("review_"+key,textures[key])
	mat.set_shader_parameter("review_materials",true)
	mat.set_shader_parameter("review_finish",version=="v1.1")

static func asset_material(original:Material,id:String) -> Material:
	if not enabled or not original is ShaderMaterial: return original
	# Foliage already consumes vertex COLOR. For bark/shale use the authored palette.
	if not id in ["GroveBark","CoastalShale"]: return original
	if not material_cache.has(id):
		var result:=original.duplicate() as ShaderMaterial
		apply_material(result)
		result.set_shader_parameter("review_asset_palette",true)
		if id=="CoastalShale":
			result.set_shader_parameter("review_stone_surface",true)
		if id=="GroveBark" and version=="v1.1":
			result.set_shader_parameter("review_bark",true)
		material_cache[id]=result
	return material_cache[id]
