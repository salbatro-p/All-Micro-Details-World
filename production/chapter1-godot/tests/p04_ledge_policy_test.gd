extends SceneTree
## Native capsule/ledge policy fixture: actual colliders, no authored clip approval.
const Contact=preload("res://traversal/contact_motion.gd")
const DT:=1.0/60.0
var failures:=0
var checks:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func solid(center:Vector3,size:Vector3,tagged:bool=false)->StaticBody3D:
	var body:=StaticBody3D.new()
	body.collision_layer=1
	body.position=center
	if tagged:body.add_to_group("wild_mantle")
	var c:=CollisionShape3D.new()
	var s:=BoxShape3D.new()
	s.size=size
	c.shape=s
	body.add_child(c)
	root.add_child(body)
	return body
func _initialize()->void:
	call_deferred("run")
func run()->void:
	solid(Vector3(0,-.1,0),Vector3(10,.2,10))
	var body:=CharacterBody3D.new()
	body.collision_layer=2
	body.collision_mask=1
	var cap:=CollisionShape3D.new()
	var shape:=CapsuleShape3D.new()
	shape.radius=.32
	shape.height=1.8
	cap.shape=shape
	cap.position.y=.9
	body.add_child(cap)
	root.add_child(body)
	body.position.y=.05
	var c:=Contact.new()
	c.stand_height=1.8
	c.height_shape.radius=.32
	c.height_shape.height=1.8
	for i in range(12):
		await physics_frame
		body.velocity=Vector3.DOWN*.5
		body.move_and_slide()
	check(body.is_on_floor(),"stable starting floor")
	c.wanted=true
	c.shift_pose(body,cap)
	check(c.ducked and is_equal_approx(shape.height,1.04),"short capsule")
	var ceiling:=solid(Vector3(0,1.36,0),Vector3(2,.30,2))
	await physics_frame
	await physics_frame
	c.wanted=false
	c.shift_pose(body,cap)
	check(c.ducked and c.blocked_stand,"ceiling prevents standing")
	ceiling.queue_free()
	await physics_frame
	await physics_frame
	c.shift_pose(body,cap)
	check(not c.ducked and is_equal_approx(shape.height,1.8),"stand after clearance")
	var rock:=solid(Vector3(0,.40,-1.15),Vector3(2,.80,1.0),true)
	await physics_frame
	await physics_frame
	var began:=c.begin(body,Vector3.FORWARD)
	check(began,"actual ledge plan accepted")
	if began:
		check(c.mantle_holds.size()==2,"two physical ledge top anchors")
		for hold:Dictionary in c.mantle_holds:
			check(hold.collider==rock and absf(Vector3(hold.point).y-.80)<.012,"same ledge surface")
		var phases:Dictionary={}
		var maximum:=0.0
		for i in range(90):
			await physics_frame
			if c.path.is_empty():break
			phases[c.visual_phase(body)]=true
			var before:=body.position
			c.step(body,DT)
			maximum=maxf(maximum,body.position.distance_to(before))
		check(c.completed==1 and c.aborted==0,"physical ledge ascent completed")
		check(phases.has("MantleReach") and phases.has("MantleLift") and phases.has("MantleOver"),"actual path stages")
		check(maximum<.06,"bounded continuous movement")
		check(c.mantle_holds.is_empty(),"released anchors")
	print("P04 LEDGE ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(1 if failures else 0)
