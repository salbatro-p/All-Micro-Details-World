extends RefCounted
## Bounded, world-local immutable resource cache. Never retains scene nodes or saved state.
## All canonical terrain edits and world loads invalidate both caches before rebuild.
const MESH_LIMIT:=49
const DEPTH_LIMIT:=4
var meshes: Dictionary={}
var depth_textures: Dictionary={}
# One extra CPU depth image (81x81 RG8, 13,122 bytes), never read back from GPU.
var last_depth_image: Image
var last_depth_origin:=Vector2i.ZERO
var depth_reused_samples:=0
var depth_evaluated_samples:=0
var mesh_hits:=0
var mesh_misses:=0
var depth_hits:=0
var depth_misses:=0
var generation:=0
var mesh_build_us:=0
var depth_build_us:=0
var attach_us:=0
var attach_count:=0

func invalidate() -> void:
	meshes.clear()
	depth_textures.clear()
	last_depth_image=null
	last_depth_origin=Vector2i.ZERO
	generation+=1

func counters() -> Dictionary:
	return {"mesh_hits":mesh_hits,"mesh_misses":mesh_misses,"depth_hits":depth_hits,"depth_misses":depth_misses,"mesh_build_us":mesh_build_us,"depth_build_us":depth_build_us,"attach_us":attach_us,"attach_count":attach_count,"depth_reused_samples":depth_reused_samples,"depth_evaluated_samples":depth_evaluated_samples}

static func touch(cache: Dictionary,id: Vector2i) -> Variant:
	var value: Variant=cache[id]
	cache.erase(id)
	cache[id]=value
	return value

static func put(cache: Dictionary,id: Vector2i,value: Resource,limit: int) -> void:
	cache.erase(id)
	cache[id]=value
	while cache.size()>limit:
		cache.erase(cache.keys()[0])

func find_mesh(id: Vector2i) -> ArrayMesh:
	if meshes.has(id):
		mesh_hits+=1
		return touch(meshes,id) as ArrayMesh
	mesh_misses+=1
	return null

func remember_mesh(id: Vector2i,mesh: ArrayMesh) -> void:
	put(meshes,id,mesh,MESH_LIMIT)

func find_depth(id: Vector2i) -> ImageTexture:
	if depth_textures.has(id):
		depth_hits+=1
		return touch(depth_textures,id) as ImageTexture
	depth_misses+=1
	return null

func remember_depth(id: Vector2i,texture: ImageTexture) -> void:
	put(depth_textures,id,texture,DEPTH_LIMIT)
