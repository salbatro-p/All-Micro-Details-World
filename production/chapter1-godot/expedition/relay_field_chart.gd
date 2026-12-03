extends RefCounted
## Confirmed notes and an optional compass pin; does not mutate progression.
const Survey=preload("res://expedition/wind_survey.gd")
const CACHE_ID:="first_shore_stone_relay"
const Garden=preload("res://campaign/camp_garden.gd")

static func known(state: RefCounted) -> bool:
	return state.occupied=="overworld" and state.world().removed.has(CACHE_ID)

static func can_pin(state: RefCounted,course: String) -> bool:
	if not known(state):
		return false
	var work: Dictionary=state.world().get("field_survey",{})
	if work.get("returned",false):
		return course=="water" or (course=="garden" and state.world().buildings.has("camp"))
	return course in ["ridge","wind"] or (course=="survey" and (work.get("read",false) or not str(work.get("route","")).is_empty()))

static func waypoint(state: RefCounted,course: String,here: Vector2) -> Dictionary:
	if not can_pin(state,course):
		return {}
	var work: Dictionary=state.world().get("field_survey",{})
	if course=="garden":
		return {"title":"Camp berry bed","at":Garden.SITE}
	if course=="water":
		return {"title":"Survey cistern","at":Survey.STATION}
	if work.get("read",false):
		return {"title":"Survey: field station","at":Survey.STATION}
	if not work.get("started",false):
		return {"title":"Wind Survey station","at":Survey.STATION}
	if not str(work.get("route","")).is_empty():
		return {"title":"Survey: glass gauge","at":Survey.GAUGE}
	if course=="wind":
		return {"title":"Wind Cut: handline","at":Survey.HANDLINE} if here.x>Survey.HANDLINE.x-1.5 and not work.get("line",false) else {"title":"Wind Cut: bearing","at":Survey.CUT}
	return {"title":"Sheltered ridge: teal stakes","at":Survey.SAFE_TRACE[1]} if here.x>-13.0 or here.y>-10.5 else {"title":"Sheltered ridge: bearing","at":Survey.RIDGE}
