extends RefCounted
## Optional guidance only. No rewards, save fields or clock changes.
static func route(course:String,has_food:bool,has_water:bool,bridge_missing:bool,has_camp:bool=false,planted:bool=false,harvest_ready:bool=false) -> Array:
	match course:
		"food":
			if harvest_ready and has_camp: return ["Collect your harvest","Return to the berry bed and collect the ripe crop."]
			if planted and has_camp: return ["Let the berry bed grow","Explore nearby while the watered crop grows in gameplay time."]
			if not has_food or not has_water: return ["Find food & water","Forage berries and collect water."]
			if not has_camp: return ["Establish a camp","Use the Field Kit (I) to build camp before planting."]
			return ["Plant your first crop","Tend the berry bed near camp."]
		"coast":
			return ["Explore the coast","Repair the crossing or take the lower path." if bridge_missing else "Follow the coast to a viewpoint. Look for old shore marks."]
	return ["",""]

## Only guide the player to missing consumables; show regrowth rather than a dead pin.
static func food_target(state:RefCounted,here:Vector2,supplies:Array,indices:Array) -> Dictionary:
	var best:Dictionary={}
	var waiting:Dictionary={}
	var distance:float=INF
	var remaining:int=2147483647
	for i:int in indices:
		if i<0 or i>=supplies.size(): continue
		var row:Array=supplies[i]
		if str(row[2]) not in ["berries","water"] or state.count(row[2])>0: continue
		var at:=Vector2(row[0],row[1])
		var expiry:int=int(state.world().removed.get("starter-%d"%i,-1))
		if state.tick>=expiry and here.distance_to(at)<distance:
			distance=here.distance_to(at)
			best={"title":"Forage "+str(row[2]),"at":at}
		elif expiry>state.tick and expiry<=state.MAX_SAFE_TICK and expiry-state.tick<remaining:
			remaining=expiry-state.tick
			waiting={"title":"%s regrows in %ds"%[str(row[2]).capitalize(),remaining],"at":at}
	return best if not best.is_empty() else waiting

## A bridge is a shortcut, not a required waypoint after reaching the far bank.
static func crossing_ahead(here:Vector2,live:bool,installed:bool,far_edge:float) -> bool:
	return live and not installed and here.x<far_edge

static func arch_note(has_lens:bool,optics_tested:bool,has_beacon:bool) -> String:
	if not has_lens:
		return "The arch is sealed. Quartz and a crafted lens offer a lead; the coast remains open to explore."
	if not optics_tested:
		return "The arch is sealed. Open ASAG (J) to read the optics guide; run the test (T) with one spare quartz."
	if not has_beacon:
		return "Optics evidence recorded. The Field Kit (I) shows the beacon requirements."
	return "The arch is sealed. Inspect the Field Kit and your current progress."
