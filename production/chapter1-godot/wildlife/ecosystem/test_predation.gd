extends SceneTree
const Population=preload("res://wildlife/ecosystem/population_director.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
var fail:=0
func check(ok: bool,label: String) -> void:
	if not ok:
		fail+=1
		printerr("FAIL: ",label)
func _initialize() -> void:
	var c=Core.new()
	var fox: Dictionary=c.definitions.get("vulpes_vulpes",{})
	var rabbit: Dictionary=c.definitions.get("oryctolagus_cuniculus",{})
	var deer: Dictionary=c.definitions.get("capreolus_capreolus",{})
	check(not rabbit.is_empty(),"catalog rabbit profile")
	check(Population.compatible(fox,rabbit),"explicit prey relation")
	check(not Population.compatible(fox,deer),"no adult deer prey")
	check(not Population.capture_allowed("stalk",.8,.8,.5,true,true),"no capture while stalking")
	check(not Population.capture_allowed("chase",.8,.8,.5,false,true),"no capture through obstacle")
	check(not Population.capture_allowed("chase",.8,.8,.5,true,false),"contact required")
	check(not Population.capture_allowed("chase",.3,.8,.5,true,true),"sated predator")
	check(not Population.capture_allowed("chase",.8,.05,.5,true,true),"exhausted predator")
	check(Population.capture_allowed("chase",.8,.8,.5,true,true),"eligible contact")
	check(Population.cell_at(Vector3(-.1,0,-.1))==Vector2i(-1,-1),"negative cell")
	check(Population.MAX_INDIVIDUALS==4,"bounded population")
	var memory:=Core.fresh()
	memory.state="recover"
	check(Core.step(fox,memory,{},0.1)=="recover","recovery cannot immediately resume hunting")
	print("P05 predation rule failures: ",fail)
	quit(1 if fail else 0)
