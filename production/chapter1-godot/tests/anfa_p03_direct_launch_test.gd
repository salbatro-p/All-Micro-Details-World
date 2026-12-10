extends SceneTree
## Native direct-launch smoke gate: no --anfa-review-asset or P03 owner-preview flag.
## Run with --qa-fresh --anfa-p03-direct-test --anfa-p03-test-zip=ABSOLUTE_ZIP in isolated project.
const Avatar=preload("res://presentation/anfa.gd")
const Asset=preload("res://presentation/anfa_p03_local_asset.gd")
const Portrait=preload("res://presentation/kit_portrait.gd")
var failures:=0
var checks:=0
func check(ok:bool,label:String) -> void:
	checks+=1
	print("P03 DIRECT ",label," ", "PASS" if ok else "FAIL")
	if not ok:failures+=1
func finish() -> void:
	print("P03 DIRECT: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	check(Asset.direct_allowed(),"isolated direct test requested")
	var path:=Asset.resolve()
	check(not path.is_empty() and Asset.exact_file(path,Asset.MODEL_SIZE,Asset.MODEL_SHA),"verified persistent local asset")
	if path.is_empty():
		finish()
		return
	check(Asset.resolve()==path,"same cached path")
	var stage:=Node3D.new()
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
	var a:=Avatar.new()
	stage.add_child(a)
	check(is_instance_valid(a.production_review),"automatic game avatar import")
	if not is_instance_valid(a.production_review):
		finish()
		return
	for i in range(60):
		await physics_frame
		a.animate(1.0/60.0,0.0,true)
		a.sync_production_review(1.0/60.0,0.0,true,false,false)
	check(a.production_review.displayed,"actual visible candidate at idle")
	for tool in ["axe","hammer"]:
		a.carry(tool)
		for i in range(60):
			await physics_frame
			a.animate(1.0/60.0,0.0,true)
			a.sync_production_review(1.0/60.0,0.0,true,false,false)
		check(a.production_review.displayed and a.production_review.grip_weight[1]>=.99,"direct equipped candidate holds "+tool+" with calibrated grip")
	a.carry("")
	for i in range(60):
		await physics_frame
		a.animate(1.0/60.0,0.0,true)
		a.sync_production_review(1.0/60.0,0.0,true,false,false)
	check(a.production_review.displayed,"new avatar returns after unequip")
	var portrait:=Portrait.new()
	root.add_child(portrait)
	portrait.setup({"axe":true},"axe")
	check(is_instance_valid(portrait.model.production_review) and portrait.model.production_review.displayed,"inventory uses same candidate even with selected tool")
	portrait.preview_tool("axe")
	check(portrait.model.production_review.displayed,"portrait retains identity")
	finish()
