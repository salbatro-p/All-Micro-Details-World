extends SceneTree
## Runs actual imported scenes and production spawn/motion adapter against a controlled
## physics fixture. This is not an open-world encounter or visual-quality certification.
const Stream=preload("res://wildlife/ecosystem/wildlife_stream.gd")
const Fixture=preload("res://wildlife/ecosystem/qa/runtime_fixture.gd")
const Hydro=preload("res://frontier/water_geography.gd")
const Land=preload("res://frontier/world_landforms.gd")
const LOD=preload("res://wildlife/ecosystem/authored_lod.gd")
var rows:Array[Dictionary]=[]
func _initialize()->void:
	call_deferred("run")
func arg(name:String,fallback:String)->String:
	for a:String in OS.get_cmdline_user_args():
		if a.begins_with(name+"="):return a.trim_prefix(name+"=")
	return fallback
func write_report(path:String,report:Dictionary)->void:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f==null:
		push_error("Cannot write "+path)
		return
	f.store_string(JSON.stringify(report,"\t"))
func run()->void:
	var host:=Fixture.new()
	root.add_child(host)
	host.state.start(54321)
	var stream:=Stream.new()
	host.add_child(stream)
	stream.host=host
	stream.full_catalog_mode=true
	var player:=CharacterBody3D.new()
	player.collision_layer=0
	player.collision_mask=0
	host.add_child(player)
	var ids:Array=stream.deployment.entries.keys()
	ids.sort()
	var shard_count:=clampi(int(arg("--shards","1")),1,32)
	var shard:=clampi(int(arg("--shard","0")),0,shard_count-1)
	var failed:=0
	for i:int in range(ids.size()):
		if i%shard_count!=shard:continue
		var id:=str(ids[i])
		var row:Dictionary=stream.deployment.entries[id]
		var wet:bool=row.medium=="water"
		var at:=Vector2(2000,14000)
		var floor_y:float=-110.0 if wet else 2.0
		if row.water_type=="fresh":
			var lake:Array=Hydro.LAKES[0]
			at=Vector2(float(lake[1]),float(lake[2]))
			floor_y=-float(lake[5])+.15
		host.configure(at,floor_y,wet)
		player.global_position=Vector3(at.x+25.0,0.0 if wet else floor_y,at.y)
		await physics_frame
		await physics_frame
		var key:=Vector2i((at/16.0).floor())
		var result:Dictionary={"id":id,"medium":row.medium,"water_type":row.water_type,"asset":row.asset,"status":"FAIL","errors":[],"fixture_only":true,"visual_review":"NOT_RUN"}
		var spawned:=stream._spawn(key,{"point":Vector3(at.x,floor_y,at.y),"wet":wet,"id":id})
		if not spawned:
			result.errors.append("spawn:"+stream.last_spawn_failure)
		else:
			var e:Dictionary=stream.entries[key]
			var body:CharacterBody3D=e.body
			var visual:Node3D=e.visual
			var anim:AnimationPlayer=e.animator
			result["clips"]=e.clips.keys()
			result["lod"]=visual.has_meta(LOD.METADATA)
			if anim==null or e.clips.is_empty():result.errors.append("no_animation_player_or_clips")
			var mode_clips:Array=["swim","cruise"] if wet else (["flight","fly","glide","cruise"] if row.medium=="air" else ["walk","run","crawl","slither","hop","climb"])
			if row.locomotion=="stationary":mode_clips=["idle"]
			var has_motion:=false
			for clip in mode_clips:
				if e.clips.has(clip):has_motion=true
			if not has_motion:result.errors.append("missing_medium_motion")
			if not e.clips.has("idle"):result.errors.append("missing_idle")
			var first:=body.global_position
			result["initial_body_y"]=first.y
			result["half_height"]=body.half_height
			stream.scan_left=9999.0
			for frame:int in range(24):
				await physics_frame
				stream.tick(host,1.0/60.0,player,true,0.0)
				if body.failed:break
			result["initialized"]=body.initialized
			result["visible"]=visual.visible
			result["position_finite"]=body.global_position.is_finite()
			result["displacement_m"]=body.global_position.distance_to(first)
			result["decision_count"]=body.decision_count
			result["floor_contact"]=body.is_on_floor()
			result["final_body_y"]=body.global_position.y
			result["physics_probes"]=body.probe_count
			result["active_clip"]=str(e.clip)
			if not body.initialized or body.failed or not visual.visible:result.errors.append("initialization_or_medium_failure")
			if not body.global_position.is_finite():result.errors.append("nonfinite_position")
			if body.decision_count<=0:result.errors.append("no_ai_decision")
			if str(e.clip).is_empty():result.errors.append("no_active_animation")
			stream._remove(key,false)
			await process_frame
		if result.errors.is_empty():result.status="PASS_FIXTURE"
		else:failed+=1
		rows.append(result)
		print("WILDLIFE_QA ",JSON.stringify(result))
	var expected:=0
	for i:int in range(256):
		if i%shard_count==shard:expected+=1
	var report:Dictionary={"schema":1,"godot":Engine.get_version_info(),"scope":"native flat fixture; not real-world or visual approval","roster":ids.size(),"shard":shard,"shards":shard_count,"expected":expected,"processed":rows.size(),"passed":rows.size()-failed,"failed":failed,"species":rows}
	write_report(arg("--report","user://wildlife-runtime-report.json"),report)
	print("WILDLIFE_QA_SUMMARY ",JSON.stringify({"expected":expected,"processed":rows.size(),"passed":rows.size()-failed,"failed":failed}))
	host.free()
	quit(0 if failed==0 and ids.size()==256 and rows.size()==expected else 1)
