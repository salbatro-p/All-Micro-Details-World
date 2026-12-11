extends SceneTree
const Stream=preload("res://wildlife/ecosystem/wildlife_stream.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Cues=preload("res://wildlife/ecosystem/review_cues.gd")
var fail:=0
func check(ok: bool,label: String) -> void:
	if not ok:
		fail+=1
		printerr("FAIL: ",label)
func _initialize() -> void:
	var defs=Core.new()
	var seen: Dictionary={}
	for z in range(-15,16):
		for x in range(-15,16):
			var key:=Vector2i(x,z)
			var id:=Stream.plan(54321,key,false)
			check(id==Stream.plan(54321,key,false),"repeatable cell")
			check(id.is_empty() or defs.definitions.has(id),"known profile")
			if not id.is_empty(): seen[id]=true
			var wet:=Stream.plan(54321,key,true)
			check(wet in ["","lutra_lutra"],"water candidate gate")
	check(seen.size()==5,"five dry/air candidates")
	check(Stream.cell_at(Vector3(-.1,0,-.1))==Vector2i(-1,-1),"negative cell")
	check(Stream.MAX_AGENTS==8 and Stream.MAX_RECORDS==256,"bounded stream")
	for f in ["herbivore","defensive","predator","bird","aquatic"]:
		var cue:=Cues.cue(f)
		check(cue!=null and cue.data.size()>0,"review cue")
		check(cue==Cues.cue(f),"cached audio")
	print("P05 stream rules failures: ",fail)
	quit(1 if fail else 0)
