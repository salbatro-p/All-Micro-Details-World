extends SceneTree
const Core = preload("res://wildlife/ecosystem/decision_kernel.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ",label)
func _initialize() -> void:
	var c = Core.new()
	check(c.definitions.size()==291,"all 291 catalog-linked profiles")
	var families: Dictionary={}
	for d in c.definitions.values(): families[d.family]=true
	check(families.size()==5,"five behavioral families")
	if c.definitions.size()!=291:
		quit(1)
		return
	var deer: Dictionary = c.definitions.capreolus_capreolus
	var boar: Dictionary = c.definitions.sus_scrofa
	var fox: Dictionary = c.definitions.vulpes_vulpes
	check(Core.active_at(boar,23.0) and Core.active_at(boar,3.0) and not Core.active_at(boar,12.0),"overnight activity")
	check(not Core.perception(deer,8.0,1.0,false,0.0).detected,"wall blocks sight")
	check(Core.perception(deer,3.0,1.0,false,1.0).heard,"cover attenuates sound")
	var m := Core.fresh()
	check(Core.step(deer,m,{"detected":true,"threat":1.0,"distance":4.0},0.1)=="flee","herbivore escapes")
	m = Core.fresh()
	var env := {"detected":true,"threat":1.0,"provoked":true,"distance":3.0}
	check(Core.step(boar,m,env,0.1)=="watch","defense telegraphs")
	check(Core.step(boar,m,env,1.3)=="defend","defense follows warning")
	m = Core.fresh()
	m.hunger=0.9
	check(Core.step(fox,m,{"prey_visible":true,"prey_is_player":true},0.1)!="chase","no automatic player pursuit")
	check(Core.step(fox,m,{"prey_visible":true,"prey_in_range":true},0.1)=="stalk","hungry predator stalks")
	check(Core.step(fox,m,{"prey_visible":true,"prey_in_range":true},1.1)=="chase","stalk precedes chase")
	check(Core.interval(5.0)<Core.interval(120.0),"AI LOD rate")
	check(Core.steer(Vector3.ZERO,Vector3.FORWARD,func(_p): return false)==Vector3.ZERO,"blocked steering stops")
	check(not Core.note_unlocked({"identified":true}),"no undiscovered note")
	check(Core.note_unlocked({"identified":true,"direct_observation":true,"clear_observation_seconds":1.4}),"observed note")
	print("P05 decision kernel failures: ",failures)
	quit(1 if failures else 0)
