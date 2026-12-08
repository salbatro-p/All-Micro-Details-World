extends SceneTree
const Atlas=preload("res://fauna_atlas/atlas.gd")
func _initialize() -> void:
	var a:=Atlas.new()
	var failures: Array[String]=[]
	if a.species.size()!=291: failures.append("count")
	for id: String in a.species:
		var d: Dictionary=a.species[id]
		if d.release.enabled or a.can_spawn(id,1,"africa","savanna",true) or a.can_spawn(id,99,"africa","savanna",true): failures.append("release "+id)
		if d.extinction=="extinct_candidate" and d.life_history!=null: failures.append("unsupported extinct life history "+id)
	if a.growth_stage(0,100)!="newborn" or a.growth_stage(50,100)!="subadult" or a.growth_stage(100,100)!="adult" or a.growth_stage(0,0)!="unknown": failures.append("growth")
	if "panthera_leo" not in a.candidates("africa","savanna"): failures.append("map index")
	print("FAUNA_ATLAS failures=",failures)
	quit(0 if failures.is_empty() else 1)
