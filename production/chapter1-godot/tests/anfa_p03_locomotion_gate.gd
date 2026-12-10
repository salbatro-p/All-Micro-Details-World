extends "res://tests/anfa_production_review_test.gd"
## Only validates unequipped locomotion and the mandatory tool fallback.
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
	await motion("Swim",1.0,false,false,true,"",1.0,90)
	check(Review.P03_LOCOMOTION_FLAG in OS.get_cmdline_user_args(),"scoped locomotion flag required")
	for tool in ["axe","hammer"]:
		for avatar in [a,b]:
			avatar.carry(tool,1.0)
			avatar.animate(DT,0.0,true,false)
		b.sync_production_review(DT,0.0,true,false,false)
		check(not review.displayed and review.original_meshes[0].visible,"equipped tool safely restores fallback "+tool)
		check(parity(),"equipped fallback retains authoritative transforms "+tool)
	for avatar in [a,b]: avatar.carry("",1.0)
	await motion("Idle",0.0,true,false,false,"",1.0,48)
	b.sync_production_review(DT,0.0,true,false,false,true)
	check(not review.displayed and review.original_meshes[0].visible and review.tool_art[0].mesh.transform.is_equal_approx(review.tool_art[0].original),"unsupported state restores avatar and original tool art")
	check(parity(),"fallback never modifies authoritative joints")
	finish()
