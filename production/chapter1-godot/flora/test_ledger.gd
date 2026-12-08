extends SceneTree
const Ledger = preload("res://flora/ledger.gd")
var failures: Array[String] = []
func check(ok: bool, label: String) -> void:
	if not ok:
		failures.append(label)
func _initialize() -> void:
	var l := Ledger.new()
	check(l.definitions.size() == 92,"catalog count")
	for id: String in l.definitions:
		var d: Dictionary=l.definitions[id]
		var p: Dictionary=l.profiles[d.game.profile]
		var moisture: float=(float(p.moisture[0])+float(p.moisture[1]))*0.5
		check(l.plant(id,id),"plant "+id)
		check(not l.plant(id,id),"duplicate "+id)
		check(l.harvest(id).is_empty(),"premature harvest "+id)
		l.advance(1.0,float(p.optimum_c),0.0,1.0)
		# Wetland and terrestrial profiles all exclude zero moisture.
		check(float(l.plots[id].progress)==0.0,"drought "+id)
		l.advance(float(d.game.ticks_to_first_harvest),float(p.optimum_c),moisture,1.0)
		check(l.stage(id)==4,"maturity "+id)
		var receipt: Dictionary=l.harvest(id)
		check(int(receipt.get("quantity",0))==int(d.game.yield_units),"yield "+id)
		check(l.harvest(id).is_empty(),"duplicate harvest "+id)
		var saved: Dictionary=l.snapshot()
		var recovered:=Ledger.new()
		check(recovered.restore(JSON.parse_string(JSON.stringify(saved))),"round trip "+id)
		if int(d.game.regrowth_ticks)>0:
			check(recovered.stage(id)==3,"regrowth stage "+id)
		else:
			check(recovered.stage(id)==-1,"removed annual "+id)
		l.plots.clear()
	check(not l.plant("x","missing"),"unknown species")
	check(not l.restore({"schema":1,"plots":{"a":{"species":"radish","progress":999,"target":28,"harvests":0}}}),"corrupt save")
	print("FLORA_REVIEW failures=",failures)
	quit(0 if failures.is_empty() else 1)
