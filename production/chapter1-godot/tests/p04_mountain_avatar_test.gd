extends SceneTree
## Exact private skinned Anfa on a native collision slope. Not a full game route.
const Climb=preload("res://traversal/mountain_climb.gd")
const Avatar=preload("res://presentation/anfa.gd")
const Motion=preload("res://presentation/anfa_p04_motion.gd")
const DT:=1.0/60.0
var body:CharacterBody3D
var avatar:Node3D
var climb:=Climb.new()
var checks:=0
var failures:=0
var samples:=0
var visible_samples:=0
var rejected:Dictionary={}
var max_plant_drift:=0.0
var max_step:=0.0
var prior:Array[Dictionary]=[{}, {}, {}, {}]
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize()->void:
	call_deferred("run")
func phase(label:String,aim:Vector2,frames:int)->void:
	var active_frames:=0
	var shown:=0
	var start:=body.global_position
	for i in range(frames):
		await physics_frame
		var before:=body.global_position
		var consumed:=climb.step(body,aim,true,true,DT)
		max_step=maxf(max_step,body.global_position.distance_to(before))
		if not consumed or not climb.active:continue
		active_frames+=1
		var inward:=Climb.attached_probe_aim(climb.normal)
		avatar.rotation.y=atan2(-inward.x,-inward.y)
		avatar.animate(DT,.28,false,false)
		avatar.pose_mountain(climb.cycle)
		avatar.axe_model.hide()
		avatar.hammer_model.hide()
		avatar.p04_context({"climbing":true,"climb_normal":climb.normal,"climb_point":climb.contact_point,"climb_phase":climb.cycle,"climb_direction":climb.direction,"climb_travel":climb.travel,"vertical":body.velocity.y})
		var authority:=body.global_transform
		var velocity:=body.velocity
		avatar.sync_production_review(DT,.28,false,false,false,true)
		check(body.global_transform.is_equal_approx(authority) and body.velocity.is_equal_approx(velocity),"visual IK preserves controller "+label)
		var review=avatar.production_review
		if i>=12:
			samples+=1
			if review.displayed:
				shown+=1
				visible_samples+=1
				var result:Dictionary=review.climb_ik.last_result
				check(int(result.get("supports",0))>=2,"two measured planted contacts "+label)
				for row:Dictionary in result.get("limbs",[]):
					var slot:int=row.slot
					var old:Dictionary=prior[slot]
					if bool(row.planted) and bool(old.get("planted",false)):
						var drift:float=Vector3(row.point).distance_to(Vector3(old.point))
						max_plant_drift=maxf(max_plant_drift,drift)
						check(drift<.001,"fixed world anchor "+label)
					prior[slot]=row.duplicate()
					if row.planted:
						check(float(row.gap)>=-.003 and float(row.gap)<=.012 and float(row.anchor_error)<=.04,"actual hand/sole sample bounds "+label)
			else:
				rejected[review.reason]=int(rejected.get(review.reason,0))+1
				prior=[{}, {}, {}, {}]
	check(active_frames>=frames-2,"sustained physics attachment "+label)
	check(shown==frames-12,"no visual fallback after warmup "+label)
	var displacement:=body.global_position-start
	if label=="up":check(displacement.y>.15,"climbed")
	elif label=="down":check(displacement.y<-.10,"descended")
	else:check(absf(displacement.x)>.15,"traversed")
func run()->void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--qa-campaign" in OS.get_cmdline_user_args():
		printerr("isolated QA campaign required")
		quit(2)
		return
	var slope:=StaticBody3D.new()
	slope.collision_layer=33
	slope.add_to_group("wild_mountain_terrain")
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(10,1,20)
	shape.shape=box
	slope.add_child(shape)
	root.add_child(slope)
	var normal:=Vector3(0,.5,.8660254)
	slope.rotation.x=PI/3.0
	slope.position=Vector3(0,24,0)-normal*.5
	body=CharacterBody3D.new()
	body.collision_layer=2
	body.collision_mask=33
	var cap:=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.32
	capsule.height=1.8
	cap.shape=capsule
	cap.position.y=.90
	body.add_child(cap)
	root.add_child(body)
	body.position=Vector3(0,22.7,.9)
	avatar=Avatar.new()
	body.add_child(avatar)
	await physics_frame
	await physics_frame
	if not is_instance_valid(avatar.production_review) or not avatar.production_review.loaded:
		check(false,"exact private rig must load")
		quit(1)
		return
	var review=avatar.production_review
	for name_value:String in Motion.SPEC:
		var clip_name:="P04/"+name_value
		check(review.player.has_animation(clip_name),"all authored clips imported "+name_value)
		if not review.player.has_animation(clip_name):continue
		var animation:Animation=review.player.get_animation(clip_name)
		var covered:Dictionary={}
		for track in range(animation.get_track_count()):
			if animation.track_get_type(track)!=Animation.TYPE_ROTATION_3D:continue
			var bone:=String(animation.track_get_path(track)).get_slice(":",1).trim_suffix("_2")
			covered[bone]=animation.track_get_key_count(track)
		for bone:String in Motion.SPEC[name_value]["keys"]:
			check(int(covered.get(bone,0))==5,"authored rotation track "+name_value+"/"+bone)
	await phase("up",Vector2(0,-1),90)
	await phase("traverse",Vector2(1,0),60)
	await phase("down",Vector2(0,1),60)
	climb.step(body,Vector2(0,-1),false,true,DT)
	check(not climb.active and body.velocity.y<=0.0,"release")
	check(max_step<.08,"bounded physical movement")
	print("P04 MOUNTAIN AVATAR ",JSON.stringify({"checks":checks,"failures":failures,"visible_samples":visible_samples,"samples":samples,"max_plant_drift_m":max_plant_drift,"max_step_m":max_step,"fallbacks":rejected}))
	quit(1 if failures else 0)
