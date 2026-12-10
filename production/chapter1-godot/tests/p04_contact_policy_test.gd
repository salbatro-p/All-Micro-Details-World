extends SceneTree
const Gather=preload("res://fieldcraft/gather_actions.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize()->void:
	var p:=Vector3(1,1,1)
	check(Gather.contact_matches(p,p,"ResourceRock_5","ResourceRock_5"),"exact contact")
	check(not Gather.contact_matches(p+Vector3.RIGHT*.036,p,"ResourceRock_5","ResourceRock_5"),"reject miss beyond tolerance")
	check(not Gather.contact_matches(p,p,"ResourceRock_5","ResourceRock_10"),"reject wrong resource")
	check(not Gather.contact_matches(p,p,"ResourceRock_5","Wall"),"reject intervening wall")
	check(not Gather.contact_matches(Vector3.INF,p,"ResourceRock_5","ResourceRock_5"),"reject invalid pose")
	check(not Gather.contact_matches(p,p,"ResourceRock_5",""),"reject no collider")
	print("P04 CONTACT POLICY: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
