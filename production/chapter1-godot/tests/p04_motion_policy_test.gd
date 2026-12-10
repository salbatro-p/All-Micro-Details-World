extends SceneTree
const Motion=preload("res://presentation/anfa_p04_motion.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize()->void:
	var m:=Motion.new()
	m.update_context({"vertical":2.0})
	check(m.select(.016,.3,false,false,false,false,0)=="P04_JumpRise","ascent")
	m.update_context({"vertical":-2.0})
	check(m.select(.016,.3,false,false,false,false,0)=="P04_Fall","fall")
	m.update_context({"landing_speed":4.0})
	check(m.select(.016,0,true,false,false,false,0)=="P04_Land","landing")
	m.event("Drink")
	check(m.select(.016,0,true,false,false,false,0)=="P04_Drink","successful drink")
	check(m.select(.016,.7,true,false,false,false,0)=="P04Locomotion","movement interrupts gesture")
	m.update_context({"diving":true})
	check(m.select(.016,.5,false,false,true,false,0)=="P04_Dive","dive")
	m.update_context({})
	check(m.select(.016,0,true,false,false,false,0)=="P04_SwimExit","exit water")
	check(m.select(.016,.2,true,false,false,true,0)=="","strike priority")
	m.update_context({"grade":.2})
	check(m.select(.016,.5,true,false,false,false,0)=="P04_Uphill","uphill")
	check(m.select(.016,.2,true,true,false,false,0)=="Sneak","sneak")
	check(Motion.SPEC.size()==27,"27 authored definitions")
	var climb:=Motion.new()
	climb.update_context({"climbing":true,"climb_direction":"up"})
	check(climb.select(.016,.25,false,false,false,false,0)=="P04_ClimbEnter","climb entry outranks fall")
	check(climb.select(.31,.25,false,false,false,false,0)=="P04_ClimbUp","attached ascent")
	climb.update_context({"climbing":true,"climb_direction":"down"})
	check(climb.select(.016,.2,false,false,false,false,0)=="P04_ClimbDown","attached descent")
	climb.update_context({"climbing":true,"climb_direction":"traverse"})
	check(climb.select(.016,.2,false,false,false,false,0)=="P04_ClimbTraverse","attached lateral motion")
	climb.update_context({"vertical":-1.0})
	check(climb.select(.016,.2,false,false,false,false,0)=="P04_Fall","lost contact falls, never climbs in air")
	print("P04 MOTION POLICY: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
