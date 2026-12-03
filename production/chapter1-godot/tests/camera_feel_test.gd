extends SceneTree
const Boom=preload("res://presentation/boom_recovery.gd")
var checks:int=0
var failures:int=0
func check(ok:bool,why:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+why)
func _initialize() -> void:
	var r:=Boom.new()
	check(is_equal_approx(r.step(5.6,.016),5.6),"first safe distance")
	check(is_equal_approx(r.step(.8,.016),.8),"obstruction retracts immediately")
	check(r.step(5.6,.016)>.8 and r.shown<5.6,"extension eases")
	check(is_equal_approx(r.step(5.6,.016,true),5.6),"reduced motion respects cap without easing")
	check(is_equal_approx(Boom.shoulder_step(.73,.24,.016),.24),"same-side obstruction retracts immediately")
	check(is_equal_approx(Boom.shoulder_step(-.73,-.24,.016),-.24),"negative shoulder retracts immediately")
	check(is_equal_approx(Boom.shoulder_step(.73,0.0,.016),0.0),"blocked destination returns to center immediately")
	var offset:float=Boom.shoulder_step(.15,-.73,.016)
	check(offset>=-.73 and offset<=.15,"side swap remains inside both swept caps")
	check(is_equal_approx(Boom.shoulder_step(.1,-.5,.016,true),-.5),"reduced motion side swap")
	var dt30:float=0.0
	var dt120:float=0.0
	for i in range(15): dt30=Boom.shoulder_step(dt30,.73,1.0/30.0)
	for i in range(60): dt120=Boom.shoulder_step(dt120,.73,1.0/120.0)
	check(absf(dt30-dt120)<.0001,"extension is frame-rate independent")
	check(Boom.recenter_weight(15.5,.016,false)>0.0 and Boom.recenter_weight(15.5,.016,false)<1.0,"normal recenter eases")
	check(Boom.recenter_weight(15.5,.016,true)==1.0,"reduced motion recenter snaps")
	check(Boom.recenter_weight(15.5,-.016,false)==0.0,"negative time cannot reverse easing")
	print("CAMERA FEEL: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
