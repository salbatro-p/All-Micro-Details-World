extends SceneTree
const Catalog=preload("res://discovery/catalog.gd")
const State=preload("res://state.gd")
const UI=preload("res://presentation/discovery_atlas.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var failures:Array[String]=[]
	var c:=Catalog.new()
	var state:=State.new()
	state.start(54321)
	if c.entries.size()!=808 or c.by_id.size()!=808 or c.eras.size()!=17:failures.append("catalog count")
	for part:int in [1,2]:
		for n:int in range(1,405):
			if not c.by_id.has("P%d-%d"%[part,n]):failures.append("missing source id")
	if c.matching("",-1,"all",state).size()!=808:failures.append("all filter")
	if c.matching("",-1,"owned",state).size()!=0:failures.append("invented stock")
	state.add("sulfur",3)
	if c.owned(c.by_id["P1-18"],state)!=3:failures.append("real inventory link")
	if c.matching("P1-18",-1,"owned",state).is_empty():failures.append("owned filter")
	var before:=state.snapshot()
	var ui:=UI.new()
	root.add_child(ui)
	ui.setup(state)
	if ui.visible_rows.size()!=20:failures.append("bounded rows")
	ui.query.text="P2-404"
	ui.refresh(true)
	if ui.visible_rows.size()!=1 or ui.visible_rows[0].id!="P2-404":failures.append("last reference reachable")
	if state.snapshot()!=before:failures.append("catalog mutated game state")
	ui.queue_free()
	print("DISCOVERY_CATALOG failures=",failures)
	quit(0 if failures.is_empty() else 1)
