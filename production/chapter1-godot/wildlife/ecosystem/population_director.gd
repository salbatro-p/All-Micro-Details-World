extends RefCounted
## Bounded population director for the opt-in field encounter, not campaign release.
const MAX_INDIVIDUALS:=4
const CELL:=12.0
const CAPTURE_DISTANCE:=0.82
var cells: Dictionary={}
var active_count:=0
var captured_count:=0
func rebuild(agents: Array[CharacterBody3D]) -> void:
	cells.clear()
	active_count=0
	for actor in agents:
		if not is_instance_valid(actor) or not actor.initialized or actor.failed or actor.captured: continue
		var key:=cell_at(actor.global_position)
		if not cells.has(key): cells[key]=[]
		cells[key].append(actor)
		active_count+=1

static func cell_at(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

func nearby(p: Vector3, radius: float) -> Array[CharacterBody3D]:
	var result: Array[CharacterBody3D]=[]
	var key:=cell_at(p)
	var rings:=ceili(radius/CELL)
	for x in range(-rings,rings+1):
		for z in range(-rings,rings+1):
			for actor in cells.get(key+Vector2i(x,z),[]):
				if is_instance_valid(actor) and not actor.captured and actor.global_position.distance_to(p)<=radius: result.append(actor)
	return result

static func compatible(predator: Dictionary, prey: Dictionary) -> bool:
	return str(prey.get("id","")) in predator.get("prey_ids",[]) and predator.get("family","")=="predator"

static func capture_allowed(state: String,hunger: float,stamina: float,distance: float,clear: bool,contact: bool) -> bool:
	return state=="chase" and hunger>=0.65 and stamina>0.12 and distance<=CAPTURE_DISTANCE and clear and contact
