extends SceneTree
## Deferred native structural gate, not a substitute for visual art review.
const Finish=preload("res://fauna_atlas/finish/finish.gd")
const LOD=preload("res://fauna_atlas/finish/lod_build.gd")
var failures: Array[String]=[]
var reports: Array[Dictionary]=[]
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://fauna_atlas/catalog.json"))
	if not parsed is Dictionary:
		push_error("Fauna catalog unreadable")
		quit(1)
		return
	var check_lods: bool="--bake-lods" in OS.get_cmdline_user_args()
	var expected:=0
	for s: Dictionary in parsed.get("species",[]):
		var path:=str(s.art.get("hero_asset",""))
		if path.is_empty(): continue
		expected+=1
		var id:=str(s.id)
		var p:=Finish.profile(id)
		if p.is_empty() or str(p.get("source_asset",""))!=path:
			failures.append(id+": profile")
			continue
		var packed: PackedScene=load(path) as PackedScene
		if packed==null:
			failures.append(id+": scene import")
			continue
		var actor:=packed.instantiate()
		root.add_child(actor)
		var meshes:=Finish.apply(actor,id,true)
		if meshes<1: failures.append(id+": material")
		var animators: Array[Node]=actor.find_children("*","AnimationPlayer",true,false)
		var clips:=0
		for n: Node in animators:
			var player:=n as AnimationPlayer
			clips+=Finish.prepare_motion(player)
			for name: StringName in player.get_animation_list():
				if str(name).to_lower()=="reset": continue
				Finish.play(player,name,id)
				player.advance(0.0)
				var clip:=player.get_animation(name)
				player.seek(clip.length*0.50,true)
				player.advance(0.0)
				player.stop()
		if clips==0: failures.append(id+": no clips")
		var lod: Dictionary={}
		if check_lods:
			lod=LOD.apply_preview(actor)
			if lod.has("error"): failures.append(id+": LOD "+str(lod.error))
		reports.append({"id":id,"meshes":meshes,"clips":clips,"profile_status":p.get("status"),"lod":lod,"visual_status":"NOT VERIFIED"})
		root.remove_child(actor)
		actor.free()
	var report={"expected":expected,"processed":reports.size(),"failures":failures,"results":reports,"visual_status":"NOT VERIFIED","lod_generation_requested":check_lods}
	var file:=FileAccess.open("user://wildhaven_fauna_finish_native.json",FileAccess.WRITE)
	if file!=null: file.store_string(JSON.stringify(report,"  "))
	print("WH_FAUNA_FINISH ",JSON.stringify({"expected":expected,"processed":reports.size(),"failures":failures,"lod_generation_requested":check_lods}))
	quit(0 if failures.is_empty() and reports.size()==expected else 1)
