extends RefCounted
## CPU-only edit preparation. Live game state and all engine-side mesh/physics resources stay on main.
const State=preload("res://state.gd")
const Volume=preload("res://volume.gd")
const HeightMesh=preload("res://physics/height_mesh.gd")

var thread:=Thread.new()
var at: Vector3i
var fill: bool
var epoch: int
var seed_value: int
var occupied: String
var base_terrain: Dictionary
var base_volume: Dictionary
var base_receipts:Dictionary
var base_buildings:Dictionary
# Main owns these fields only after the worker has been joined.
var mesh_data: Dictionary={}
var volume_ids: Dictionary={}
var pending_ids: Array[Vector2i]=[]
var density: RefCounted

func start(source: RefCounted,center: Vector3i,backfill: bool,width: int,world_epoch: int) -> bool:
	at=center
	fill=backfill
	epoch=world_epoch
	seed_value=source.seed_value
	occupied=source.occupied
	var world: Dictionary=source.world()
	base_terrain=world.terrain.duplicate()
	base_volume=world.volume.duplicate()
	base_receipts=world.get("geology_receipts",{}).duplicate()
	base_buildings=world.buildings.duplicate()
	var draft:=State.new()
	draft.seed_value=seed_value
	draft.occupied=occupied
	draft.bag=source.bag.duplicate()
	draft.knowledge=source.knowledge.duplicate()
	draft.worlds[occupied]=world.duplicate(true)
	var affected: Dictionary={}
	var changed:=draft.carve(at,fill,affected)
	if changed==0 or affected.size()<2:
		return false
	Volume.prepare_cases()
	return thread.start(_cook.bind(draft,affected,width),Thread.PRIORITY_LOW)==OK

static func _cook(draft: RefCounted,affected: Dictionary,width: int) -> Dictionary:
	var volume_ids: Dictionary=draft.volume_chunks()
	var output: Dictionary={}
	for id: Vector2i in affected:
		output[id]=Volume.build_arrays(draft,id*width,width) if volume_ids.has(id) else HeightMesh.build_arrays(draft,id*width,width)
	return {"meshes":output,"volume_ids":volume_ids,"draft":draft}

func matches(source: RefCounted,world_epoch: int) -> bool:
	return epoch==world_epoch and seed_value==source.seed_value and occupied==source.occupied and base_volume==source.world().volume and base_terrain==source.world().terrain and base_receipts==source.world().get("geology_receipts",{}) and base_buildings==source.world().buildings
