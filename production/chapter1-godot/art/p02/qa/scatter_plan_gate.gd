extends SceneTree
const Planner = preload("res://art/p02/scatter_plan.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	print("P02_SCATTER ",label," ","PASS" if ok else "FAIL")
	if not ok:
		failures += 1
func sample(p: Vector2) -> Dictionary:
	return {"valid":true,"height":p.x*0.02,"slope_deg":4.0,"moisture":0.6,"biome":"forest"}
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var variants: Array = [{"id":"fern","radius":0.38,"min_scale":0.7,"max_scale":1.3,"max_slope_deg":20.0,"biomes":["forest"]},{"id":"salt_grass","radius":0.25,"min_scale":0.9,"max_scale":1.2,"max_slope_deg":15.0}]
	var disks: Array = [{"center":Vector2(-4,3),"radius":2.0}]
	var routes: Array = [{"a":Vector2(0,-100),"b":Vector2(0,100),"half_width":1.4}]
	var full := Planner.plan(471,Vector2i(-5,-5),Vector2i(5,5),2.0,variants,sample,disks,routes)
	var same := Planner.plan(471,Vector2i(-5,-5),Vector2i(5,5),2.0,variants,sample,disks,routes)
	var changed := Planner.plan(472,Vector2i(-5,-5),Vector2i(5,5),2.0,variants,sample,disks,routes)
	check(not full.is_empty() and full == same,"repeatability")
	check(full != changed,"seed affects placements")
	var split := Planner.plan(471,Vector2i(-5,-5),Vector2i(0,5),2.0,variants,sample,disks,routes)
	split.append_array(Planner.plan(471,Vector2i(0,-5),Vector2i(5,5),2.0,variants,sample,disks,routes))
	var lookup: Dictionary = {}
	for a: Dictionary in split:
		lookup[a.cell] = a
	var match_all := full.size() == split.size()
	var clear := true
	var spacing := true
	for i in range(full.size()):
		var a: Dictionary = full[i]
		match_all = match_all and lookup.get(a.cell,{}) == a
		var p := Vector2(a.transform.origin.x,a.transform.origin.z)
		clear = clear and absf(p.x) >= 1.4+float(a.radius) and p.distance_to(Vector2(-4,3)) >= 2.0+float(a.radius)
		for j in range(i+1,full.size()):
			var b: Dictionary = full[j]
			var q := Vector2(b.transform.origin.x,b.transform.origin.z)
			spacing = spacing and p.distance_to(q) >= float(a.radius)+float(b.radius)
	check(match_all,"chunk partition independence")
	check(clear,"route and resource clearance")
	check(spacing,"no footprint overlap")
	var invalid := Planner.plan(471,Vector2i(-2,-2),Vector2i(2,2),2.0,[{"id":"too_large","radius":10.0}],sample)
	check(invalid.is_empty(),"oversize variants rejected")
	var impossible := Planner.plan(471,Vector2i(-2,-2),Vector2i(2,2),2.0,[{"id":"wet_only","radius":0.1,"min_moisture":0.9}],sample)
	check(impossible.is_empty(),"moisture filter")
	print("P02_SCATTER failures=",failures)
	quit(1 if failures else 0)
