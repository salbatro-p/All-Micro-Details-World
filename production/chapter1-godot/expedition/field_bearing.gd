extends RefCounted
## A field compass points to known fixed work sites, never a route through terrain.
const Survey = preload("res://expedition/wind_survey.gd")
const Works = preload("res://settlement/works_ledger.gd")

static func target(state: RefCounted, here: Vector2, arch: Vector2, quartz: Vector2, supplies: Array=[]) -> Dictionary:
	if state.occupied != "overworld":
		return {"title":"Return arch","at":arch}
	var survey: Dictionary = state.world().get("field_survey",{})
	if survey.get("started",false) and not survey.get("returned",false) and here.distance_to(Survey.STATION)<27.0:
		if survey.read:
			return {"title":"Survey: field station","at":Survey.STATION}
		if not str(survey.route).is_empty():
			return {"title":"Survey: glass gauge","at":Survey.GAUGE}
		# Before a route is chosen, keep the normal objective and leave both options open.
	var calibration: Dictionary=survey.get("calibration",{})
	if not calibration.is_empty() and not calibration.filed and calibration.method!="" and here.distance_to(Survey.STATION)<21.0:
		return {"title":"Calibration: field station","at":Survey.STATION}
	var built: Dictionary = state.world().buildings
	if built.has("beacon"):
		var site: Dictionary = state.world().get("island_works",{})
		if site.get("filed",false):
			return {}
		if int(site.get("flow",0))>=8 and int(site.get("harvests",0))>=1:
			return {"title":"Stone arch","at":arch}
		return {"title":"Foundation Works","at":Works.STATION}
	if not built.has("axe"):
		for n in range(supplies.size()):
			var resource: Array = supplies[n]
			if resource.size()>4 and state.RECIPES.axe.has(resource[2]) and state.count(resource[2])<state.RECIPES.axe[resource[2]] and state.tick>=int(state.world().removed.get("starter-%d" % n,-1)):
				return {"title":str(resource[4]).capitalize(),"at":Vector2(resource[0],resource[1])}
	if not built.has("axe") or not built.has("hammer"):
		var goal:String="axe" if not built.has("axe") else ("bench" if not built.has("bench") else "hammer")
		var need:Dictionary=state.RECIPES[goal]
		var best:Dictionary={}
		var distance:float=INF
		var renew:Dictionary={}
		var remaining:int=2147483647
		for n in range(supplies.size()):
			var resource:Array=supplies[n]
			if resource.size()<=4 or not need.has(resource[2]) or state.count(resource[2])>=int(need[resource[2]]): continue
			var at:=Vector2(resource[0],resource[1])
			var expiry:int=int(state.world().removed.get("starter-%d"%n,-1))
			if state.tick>=expiry and here.distance_to(at)<distance:
				distance=here.distance_to(at)
				best={"title":str(resource[4]).capitalize(),"at":at}
			elif expiry>state.tick and expiry<=state.MAX_SAFE_TICK and expiry-state.tick<remaining:
				remaining=expiry-state.tick
				renew={"title":"%s regrows in %ds"%[resource[4],remaining],"at":at}
		if not best.is_empty(): return best
		if not renew.is_empty(): return renew
	if built.has("hammer") and not state.knowledge.get("quartz_observed",false):
		return {"title":"Quartz outcrop","at":quartz}
	return {}

static func reading(here: Vector2, facing: float, waypoint: Dictionary) -> String:
	if waypoint.is_empty():
		return ""
	var delta: Vector2 = waypoint.at-here
	var d := delta.length()
	var relative := wrapf(atan2(-delta.x,-delta.y)-facing,-PI,PI)
	var side := "AHEAD"
	if absf(relative)>deg_to_rad(150):
		side="BEHIND"
	elif absf(relative)>deg_to_rad(16):
		side="LEFT" if relative>0.0 else "RIGHT"
	if d<2.0:
		return "%s  /  NEARBY" % waypoint.title
	return "%s  /  %dm  %s" % [waypoint.title,ceili(d),side]
