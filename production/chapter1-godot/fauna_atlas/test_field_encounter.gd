extends SceneTree
const Encounters=preload("res://fauna_atlas/field_encounter.gd")
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
func _initialize() -> void:
	var a:=Encounters.new()
	var failures: Array[String]=[]
	if a.ids.size()!=Roster.PLAYABLE_COUNT or a.profiles.size()!=291: failures.append("catalog coverage")
	if a.matching("").size()!=Roster.PLAYABLE_COUNT: failures.append("all playable selectable")
	for id in Roster.EXCLUDED:
		if a.ids.has(id) or a.matching(id).has(id): failures.append("excluded selection "+id)
	for id in Roster.PREDATORY_FLYERS+Roster.NON_PREDATORY_EXCEPTIONS:
		if not a.ids.has(id): failures.append("missing retained flyer "+id)
	if not "panthera_leo" in a.matching("Panthera leo"): failures.append("scientific search")
	if not "panthera_leo" in a.matching("أسد"): failures.append("Arabic search")
	var counts: Dictionary={}
	for id: String in a.ids:
		if counts.has(id): failures.append("duplicate "+id)
		counts[id]=true
		if not a.habitat_mode(id) in ["land","water","air"]: failures.append("medium "+id)
		var d: Dictionary=a.atlas.species[id]
		if d.release.enabled: failures.append("campaign release gate changed "+id)
		if not a.profiles.has(id): failures.append("missing fallback "+id)
	if a.active_id!="": failures.append("unexpected default encounter")
	a.free()
	print("FIELD_ENCOUNTER catalog coverage failures=",failures)
	quit(0 if failures.is_empty() else 1)
