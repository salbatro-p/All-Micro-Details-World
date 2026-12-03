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

static func arch_note(has_lens:bool,optics_tested:bool,has_beacon:bool) -> String:
	if not has_lens:
		return "The arch is sealed. Quartz and a crafted lens offer a lead; the coast remains open to explore."
	if not optics_tested:
		return "The arch is sealed. Test your lens with one spare quartz in ASAG (J)."
	if not has_beacon:
		return "Optics evidence recorded. The Field Kit (I) shows the beacon requirements."
	return "The arch is sealed. Inspect the Field Kit and your current progress."
