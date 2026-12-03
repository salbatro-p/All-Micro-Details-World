extends RefCounted
## Optional guidance only. No rewards, save fields or clock changes.
static func route(course:String,has_food:bool,has_water:bool,bridge_missing:bool) -> Array:
	match course:
		"food":
			return ["Find food & water","Tend the berry bed near camp." if has_food and has_water else "Forage berries and collect water; return to the berry bed."]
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
