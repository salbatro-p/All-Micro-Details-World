extends SceneTree
const T=preload("res://terrain.gd")
const G=preload("res://gameplay.gd")
var failures:int=0
var checks:int=0
func check(v:bool,msg:String) -> void:
	checks+=1
	if not v:
		failures+=1
		printerr(msg)
func _initialize() -> void:
	var t=T.new()
	t.configure(42)
	var g=G.new()
	check(g.configure(t,42),"data load")
	if not g.available:
		g.free()
		t.free()
		quit(1)
		return
	check(g.data.recipes.size()==16 and g.data.catalog.size()==17,"ported data")
	var pos:=Vector3(0,t.ground(0,0)+.9,0)
	check(not g.reasons("camp",pos).is_empty(),"no free craft")
	for seed_number in [0,1,42,12345,2147483647,-1]:
		t.configure(seed_number)
		g.seed_value=seed_number
		var types:Dictionary={}
		for x in range(-1,2):
			for z in range(-1,2):
				for r in g.sample_nodes(Vector2i(x,z)):
					if str(r.id).begins_with("starter-"):
						check(t.ground(r.x,r.z)>0,"dry starter")
						types[r.type]=true
		check(types.size()==14,"starter materials")
	t.configure(42)
	g.seed_value=42
	g.sync(pos,0,true)
	var target:Dictionary={}
	for r in g.landmarks.values():
		if r.type=="wood":
			target=r
			break
	check(not target.is_empty(),"wood located")
	if not target.is_empty():
		var p:=Vector3(target.x,t.ground(target.x,target.z)+.9,target.z)
		g.gather(p,0)
		check(g.amount("wood")>=int(target.qty),"gather")
		check(g.removed.has(target.id),"depletion record")
		check(not g.visible_node(target,0),"depleted")
		check(g.visible_node(target,360),"renewed")
	g.inventory={"wood":10,"stone":10,"fiber":5,"seed":5,"clay":10,"water":10,"quartz":2}
	check(g.craft("camp",pos)=="Built camp","camp")
	check(g.amount("wood")==7 and g.amount("stone")==7,"resource cost")
	check(g.craft("axe",pos)=="Built axe","axe")
	var farm_pos:=Vector3(8,t.ground(8,0)+.9,0)
	check(g.craft("farm",farm_pos)=="Built farm","farm")
	check(g.supply()=="Farm supplied.","supply")
	for i in range(12): g.step()
	check(g.farm.harvest==3,"farm output")
	g.harvest()
	check(g.amount("berries")==3 and g.farm.harvest==0,"harvest")
	check(g.verify_quartz().begins_with("Quartz observation"),"evidence")
	check(g.discovered.has("quartz.glass") and not g.discovered.has("quartz.piezo"),"independent")
	check(not g.reasons("gateway",pos).is_empty(),"native gateway blocked")
	var state:Dictionary=JSON.parse_string(JSON.stringify(g.serialize()))
	var g2=G.new()
	check(g2.configure(t,42),"second")
	check(g2.restore(state),"restore")
	check(g2.amount("berries")==3 and g2.built.has("farm"),"saved items")
	g2.free()
	g.free()
	t.free()
	print("Native gameplay checks: ",checks,"; failures: ",failures)
	quit(1 if failures>0 else 0)
