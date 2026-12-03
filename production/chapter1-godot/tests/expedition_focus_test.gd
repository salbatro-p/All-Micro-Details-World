extends SceneTree
const Guide=preload("res://presentation/course_guide.gd")
const Bearing=preload("res://expedition/field_bearing.gd")
const State=preload("res://state.gd")
const Audio=preload("res://presentation/soundscape.gd")
var failures:=0
var checks:=0
func check(ok:bool,detail:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: "+detail)
func _initialize() -> void:
	check(Guide.route("food",false,false,false)[0]=="Find food & water","forage")
	check(Guide.route("food",true,true,false)[0]=="Establish a camp","no nonexistent garden")
	check(Guide.route("food",true,true,false,true)[0]=="Plant your first crop","plant")
	check(Guide.route("food",false,false,false,true,true)[0]=="Let the berry bed grow","growth")
	check(Guide.route("food",false,false,false,true,false,true)[0]=="Collect your harvest","harvest first")
	check(Guide.route("coast",false,false,true)[1].contains("lower path"),"both coast options")
	check(Guide.arch_note(false,false,false).contains("Quartz"),"early arch clue")
	check(Guide.arch_note(true,false,false).contains("ASAG"),"experiment clue")
	check(Guide.arch_note(true,true,false).contains("beacon"),"beacon clue")
	var state:=State.new()
	state.start(54321)
	var supplies:Array=[[10,0,"wood",4,"far driftwood"],[1,0,"stone",6,"near flint"]]
	var result:=Bearing.target(state,Vector2.ZERO,Vector2(18,10),Vector2(9,1),supplies)
	check(str(result.get("title","")).to_lower()=="near flint","nearest missing loose supply")
	check(state.count("wood")==0 and state.count("stone")==0,"guidance never grants stock")
	var pick:AudioStreamWAV=Audio.reward_wave(false)
	var craft:AudioStreamWAV=Audio.reward_wave(true)
	check(pick.data.size()==2560 and craft.data.size()==5760,"bounded mono PCM")
	check(pick.loop_mode==AudioStreamWAV.LOOP_DISABLED and craft.loop_mode==AudioStreamWAV.LOOP_DISABLED,"one-shot feedback")
	print("EXPEDITION FOCUS: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
