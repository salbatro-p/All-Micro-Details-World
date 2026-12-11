extends RefCounted
## Additive future atlas: never consulted by Chapter I spawn code.
const PATH := "res://fauna_atlas/catalog.json"
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
var species: Dictionary = {}
func _init() -> void:
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not raw is Dictionary: return
	for row: Dictionary in raw.get("species",[]):
		species[str(row.id)]=row

func candidates(region: String, biome: String, extinct: bool=false) -> Array[String]:
	var result: Array[String]=[]
	for id: String in species:
		var d: Dictionary=species[id]
		if (d.extinction=="extinct_candidate")!=extinct: continue
		if region not in d.region_candidates and "global" not in d.region_candidates: continue
		if biome not in d.habitat_candidates: continue
		result.append(id)
	result.sort()
	return result

func can_spawn(id: String, chapter: int, region: String, biome: String, paleo_authorized: bool=false) -> bool:
	if chapter<=1 or not Roster.allows(id) or not species.has(id): return false
	var d: Dictionary=species[id]
	if not d.release.enabled or chapter<int(d.release.minimum_chapter): return false
	if d.taxonomy_review!="approved" or d.habitat_review!="approved": return false
	if d.art.status!="approved" or d.art.asset==null: return false
	if d.extinction=="extinct_candidate" and not paleo_authorized: return false
	return region in d.region_candidates and biome in d.habitat_candidates

func growth_stage(age_days: float, maturity_days: float) -> String:
	# Caller supplies game balance; never infer physical maturity from sexual maturity.
	if not is_finite(age_days) or not is_finite(maturity_days) or age_days<0.0 or maturity_days<=0.0: return "unknown"
	var f:=age_days/maturity_days
	if f<.1: return "newborn"
	if f<.5: return "juvenile"
	if f<1.0: return "subadult"
	return "adult"

func real_life_history(id: String) -> Dictionary:
	if not species.has(id): return {}
	var v: Variant=species[id].life_history
	return v.duplicate(true) if v is Dictionary else {}
