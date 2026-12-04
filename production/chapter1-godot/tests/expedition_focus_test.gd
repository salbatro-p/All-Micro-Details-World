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
	var heading:float=Guide.opening_heading(Vector2.ZERO,Vector2(0,3),Vector2(18,10))
	var forward:=Vector2(-sin(heading),-cos(heading))
	check(forward.dot(Vector2(0,1))>.8 and forward.dot(Vector2(18,10).normalized())>.8,"opening heading balances nearby supplies and distant arch")
	var resource_rows:Array=[[0,3,"fiber",3,"reed fiber"],[18,10,"stone",1]]
	check(Guide.pin_matches_resource({"title":"Reed Fiber","at":Vector2(0,3)},resource_rows,0),"same local target avoids duplicate bearing")
	check(not Guide.pin_matches_resource({"title":"Arch","at":Vector2(18,10)},resource_rows,0),"unrelated landmark bearing stays")
	check(not Guide.pin_matches_resource({"title":"Fiber regrows in 5s","at":Vector2(0,3)},resource_rows,0),"renewal bearing stays")
	check(not Guide.pin_matches_resource({},resource_rows,-1),"invalid target never suppresses bearing")
	var state:=State.new()
	state.start(54321)
	var supplies:Array=[[10,0,"wood",4,"far driftwood"],[1,0,"stone",6,"near flint"]]
	var result:=Bearing.target(state,Vector2.ZERO,Vector2(18,10),Vector2(9,1),supplies)
	check(str(result.get("title","")).to_lower()=="near flint","nearest missing loose supply")
	check(state.count("wood")==0 and state.count("stone")==0,"guidance never grants stock")
	var forage:Array=[[0,7,"water",4],[3,7,"berries",4]]
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")=="Forage water","nearest missing food/water")
	state.add("water",1)
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")=="Forage berries","do not pin stocked water")
	state.collect("starter-1","berries",4)
	state.spend({"berries":4})
	check(str(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")).contains("160s"),"depleted berries show actual remaining time")
	state.advance(160)
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).get("title","")=="Forage berries","renewed bearing")
	state.add("berries",1)
	check(Guide.food_target(state,Vector2.ZERO,forage,[0,1]).is_empty(),"no pin to stocked supplies")
	var loose:Array=[[2,0,"wood",4,"driftwood"],[1,0,"stone",6,"loose flint"]]
	check(Guide.supply_target(state,Vector2.ZERO,loose,[0,1],State.RECIPES.camp).get("title","")=="Loose Flint","camp materials nearest missing")
	state.add("stone",2)
	check(Guide.supply_target(state,Vector2.ZERO,loose,[0,1],State.RECIPES.camp).get("title","")=="Driftwood","camp materials skip satisfied stone")
	state.add("wood",3)
	check(Guide.supply_target(state,Vector2.ZERO,loose,[0,1],State.RECIPES.camp).is_empty(),"camp materials ready")
	check(Guide.crossing_ahead(Vector2(25,4),true,false,38.3),"bridge offered from near bank")
	check(not Guide.crossing_ahead(Vector2(41,12),true,false,38.3),"lower route does not send player back")
	check(not Guide.crossing_ahead(Vector2(25,4),true,true,38.3),"repaired bridge no longer a task")
	check(not Guide.crossing_ahead(Vector2(25,4),false,false,38.3),"incompatible bridge not offered")
	var pick:AudioStreamWAV=Audio.reward_wave(false)
	var craft:AudioStreamWAV=Audio.reward_wave(true)
	check(pick.data.size()==2560 and craft.data.size()==5760,"bounded mono PCM")
	check(pick.loop_mode==AudioStreamWAV.LOOP_DISABLED and craft.loop_mode==AudioStreamWAV.LOOP_DISABLED,"one-shot feedback")
	print("EXPEDITION FOCUS: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
