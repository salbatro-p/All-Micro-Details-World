extends RefCounted
## Deterministic optional field observations. No ASAG unlock keys or inventory rewards.
const SPECIES := ["shore_boar","ridge_deer"]
const NOTES := {
	"shore_boar":["Shore boar","It snorts and lowers its head before rushing. Move back or put solid terrain between you."],
	"ridge_deer":["Ridge deer","It leaves when it hears a sprint. Keep your distance and move quietly to observe."]
}

static func valid(value: Variant) -> bool:
	if not value is Dictionary or value.size()>SPECIES.size():
		return false
	for id in value:
		if id not in SPECIES or not value[id] is bool or not value[id]:
			return false
	return true

static func seen(state: RefCounted,id: String) -> bool:
	return state.world().get("animal_tracks",{}).get(id,false)

static func observe(state: RefCounted,id: String) -> bool:
	if state.occupied!="overworld" or id not in SPECIES or seen(state,id):
		return false
	var world: Dictionary = state.world()
	if not world.has("animal_tracks"):
		world.animal_tracks={}
	world.animal_tracks[id]=true
	return true
