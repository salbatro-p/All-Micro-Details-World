extends SceneTree
## Native opt-in review; deliberately fails when asset, import, or contacts are absent.
const Anfa=preload("res://presentation/anfa.gd")
const Review=preload("res://presentation/anfa_production_review.gd")
const DT:=1.0/60.0
var checks:=0
var failures:=0
var stage:Node3D
var a:Anfa
var b:Anfa
var review:Review
var sole_reference_ms:=0.0
var sole_cached_ms:=0.0

func _initialize() -> void:
	call_deferred("run")

func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)

func finish() -> void:
	print("ANFA SOLE CPU reference_ms=",sole_reference_ms," cached_ms=",sole_cached_ms," scope=40 exact full-surface evaluations, not GPU frame time")
	print("ANFA PRODUCTION REVIEW: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)

func parity() -> bool:
	if a.axe_edge_world().distance_to(b.axe_edge_world())>.0001: return false
	if a.hammer_model.global_position.distance_to(b.hammer_model.global_position)>.0001: return false
	for i in range(2):
		if a.boots[i].global_position.distance_to(b.boots[i].global_position)>.0001: return false
		if a.forearms[i].global_position.distance_to(b.forearms[i].global_position)>.0001: return false
	return true

func fixture_floor() -> void:
	stage=Node3D.new()
	root.add_child(stage)
	var floor_body:=StaticBody3D.new()
	floor_body.position.y=-.1
	floor_body.collision_layer=1
	stage.add_child(floor_body)
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(20,.2,20)
	shape.shape=box
	floor_body.add_child(shape)
	a=Anfa.new()
	b=Anfa.new()
	stage.add_child(a)
	stage.add_child(b)
	a.hide()

func reference_sole(i:int,origin:Vector3,normal:Vector3) -> Vector3:
	# Independent original evaluator: every bind and all four weights per vertex.
	var surface:Dictionary=review.sole_surfaces[i]
	var skin:Skin=surface.skin
	var palette:Array[Transform3D]=[]
	for j in range(skin.get_bind_count()):
		var bone:=skin.get_bind_bone(j)
		if bone<0: bone=review.skeleton.find_bone(skin.get_bind_name(j))
		palette.append(review.skeleton.get_bone_global_pose(bone)*skin.get_bind_pose(j))
	var lowest:=Vector3.ZERO
	var clearance:=INF
	for v in range(surface.vertices.size()):
		var point:=Vector3.ZERO
		for j in range(4):
			var index:=v*4+j
			point+=(palette[surface.bones[index]]*surface.vertices[v])*surface.weights[index]
		point=review.skeleton.to_global(point)
		var gap:float=(point-origin).dot(normal)
		if gap<clearance:
			clearance=gap
			lowest=point
	return lowest

func verify_sole_evaluator(label:String) -> void:
	var worst:=0.0
	for i in range(2):
		for normal:Vector3 in [Vector3.UP,Vector3(.2,1,.1).normalized()]:
			var origin:=Vector3(.5,-.2,.3)
			var start:=Time.get_ticks_usec()
			var before:=reference_sole(i,origin,normal)
			sole_reference_ms+=float(Time.get_ticks_usec()-start)*.001
			start=Time.get_ticks_usec()
			var after:=review.lowest_sole(i,origin,normal)
			sole_cached_ms+=float(Time.get_ticks_usec()-start)*.001
			worst=maxf(worst,absf((before-after).dot(normal)))
	check(worst<.000001,label+" exact sole clearance parity below one micrometre")

func motion(label:String,pace:float,grounded:bool,careful:bool,swim:bool,tool:String,side:float,frames:int) -> void:
	for avatar in [a,b]:
		avatar.cancel_harvest()
		avatar.carry(tool,side)
		if label.begins_with("Axe"):
			avatar.harvest_gesture("axe")
			avatar.axe_contact=Vector3(side*.22,1.04,-.65)
		elif label=="Hammer":
			avatar.harvest_gesture("hammer")
	var seen:=false
	var shown:=0
	var unchanged:=true
	var worst_foot:=0.0
	var worst_grip:=0.0
	var worst_wrist:=0.0
	var dropouts:=0
	for tick in range(frames):
		await physics_frame
		for avatar in [a,b]:
			if swim: avatar.animate_swim(DT,pace*2.75,true)
			else: avatar.animate(DT,pace,grounded,careful)
		b.sync_production_review(DT,pace,grounded,careful,swim)
		unchanged=unchanged and parity()
		if tick>=6 and not review.displayed: dropouts+=1
		var actual_state:bool=review.playback.get_current_node()==label
		seen=seen or actual_state
		if review.displayed and actual_state:
			shown+=1
			worst_foot=maxf(worst_foot,review.foot_error)
			worst_grip=maxf(worst_grip,review.grip_error)
			worst_wrist=maxf(worst_wrist,review.wrist_angle)
	check(unchanged,label+" authoritative transform parity")
	check(seen,label+" actual playback state")
	check(dropouts==0,label+" no fallback flicker after warmup")
	check(shown>0 and worst_foot<=Review.TOLERANCE and worst_grip<=Review.TOLERANCE and worst_wrist<=Review.WRIST_LIMIT+.03,label+" visible candidate contacts and bounded wrist")
	verify_sole_evaluator(label)
	print("ANFA REVIEW ",label," shown=",shown,"/",frames," foot=",worst_foot," grip=",worst_grip," wrist_degrees=",rad_to_deg(worst_wrist))

func run() -> void:
	check(Review.choose_state(.01,true,false,false,"",false,1,false,"Idle")=="Idle","idle")
	check(Review.choose_state(.5,true,true,false,"",false,1,false,"Walk")=="Sneak","sneak")
	check(Review.choose_state(.7,true,false,false,"",false,1,false,"Walk")=="Walk","walk upper hysteresis")
	check(Review.choose_state(.7,true,false,false,"",false,1,false,"Run")=="Run","run lower hysteresis")
	check(Review.choose_state(.9,false,false,false,"axe",true,1,false,"Run")=="JumpLand","airborne priority")
	check(Review.choose_state(.9,true,false,true,"axe",true,1,false,"Run")=="Swim","water priority")
	check(Review.choose_state(.2,true,false,false,"axe",true,0,false,"Idle")=="Axe_NegX","negative side")
	var solved:=Review.endpoint_solution(Vector3.ZERO,Vector3(.2,-.4,0),Vector3.FORWARD,.315,.345)
	var middle:Vector3=solved.get("middle",Vector3.ZERO)
	check(not solved.is_empty() and absf(middle.length()-.315)<.0001,"analytic upper length")
	var far:=Review.endpoint_solution(Vector3.ZERO,Vector3(1,0,0),Vector3.FORWARD,.315,.345)
	check(float(far.get("residual",0.0))>.34,"unreachable target reported")
	var path:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--anfa-review-test-asset="): path=arg.trim_prefix("--anfa-review-test-asset=")
	check(not path.is_empty() and Review.authorized(),"explicit private test asset required")
	if path.is_empty() or not Review.authorized():
		finish()
		return
	fixture_floor()
	await physics_frame
	check(not is_instance_valid(a.production_review),"baseline has no review")
	check(not b.enable_production_review(path+".missing") and not is_instance_valid(b.production_review),"missing asset safely refused")
	var ok:=b.enable_production_review(path)
	check(ok,"verified GLB imported")
	if not ok:
		finish()
		return
	review=b.production_review
	check(review.skeleton.get_bone_count()==61,"61 imported bones")
	check(review.tree.active and review.player.get_animation_list().size()>=10,"active tree and clips")
	check(review.original_meshes.size()>0 and not review.displayed,"old avatar visible until valid")
	await motion("Idle",0.0,true,false,false,"",1.0,48)
	for i in range(2):
		var sole_y:=review.lowest_sole(i).y
		check(sole_y>=-.003 and sole_y<=.010,"actual skinned sole on flat native collider "+str(i)+": "+str(sole_y))
	await motion("Walk",.45,true,false,false,"",1.0,90)
	await motion("WalkToRun",.9,true,false,false,"",1.0,100)
	await motion("Run",.9,true,false,false,"",1.0,100)
	await motion("Sneak",.25,true,true,false,"",1.0,90)
	await motion("JumpLand",.45,false,false,false,"",1.0,36)
	await motion("Axe_NegX",0.0,true,false,false,"axe",-1.0,24)
	await motion("Axe_PosX",0.0,true,false,false,"axe",1.0,24)
	await motion("Hammer",0.0,true,false,false,"hammer",1.0,24)
	await motion("Swim",1.0,false,false,true,"",1.0,90)
	b.sync_production_review(DT,0.0,true,false,false,true)
	check(not review.displayed and review.original_meshes[0].visible and review.tool_art[0].mesh.transform.is_equal_approx(review.tool_art[0].original),"unsupported state restores avatar and original tool art")
	check(parity(),"fallback never modifies authoritative joints")
	finish()
