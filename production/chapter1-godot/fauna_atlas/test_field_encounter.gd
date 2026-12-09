extends SceneTree
const Encounters=preload("res://fauna_atlas/field_encounter.gd")
func _initialize() -> void:
	var a:=Encounters.new()
	var failures: Array[String]=[]
	if a.ids.size()!=291 or a.profiles.size()!=291: failures.append("catalog coverage")
	if a.matching("").size()!=291: failures.append("all selectable")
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
