extends SceneTree
const Climb=preload("res://traversal/mountain_climb.gd")
var failures:Array[String]=[]
func check(ok:bool,label:String)->void:
	if not ok:failures.append(label)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var c:=Climb.new()
	var n:=Vector3(0.0,.5,.8660254)
	check(Climb.usable_normal(n),"60 degree slope")
	check(not Climb.usable_normal(Vector3.UP),"flat ground")
	check(not Climb.usable_normal(Vector3.FORWARD),"vertical wall")
	check(not Climb.usable_normal(Vector3(0,-.5,.8660254)),"overhang")
	check(Climb.facing_face(n,Vector2(0,-1)),"uphill intent")
	check(not Climb.facing_face(n,Vector2(0,1)),"downhill rejected")
	var along:=Climb.tangent(n,Vector2(0,-1))
	check(absf(along.dot(n))<.0001 and along.y>.7,"uphill tangent")
	check(Climb.motion_kind(along)=="up","uphill class")
	check(Climb.motion_kind(-along)=="down","downhill class")
	check(Climb.motion_kind(Vector3.RIGHT)=="traverse","lateral class")
	check(Climb.attached_probe_aim(n).is_equal_approx(Vector2(0,-1)),"inward probe independent of intent")
	c.grip=0.0
	c.exhausted=true
	c.recover(8.0,false,false)
	check(c.grip==0.0 and c.exhausted,"no airborne recovery")
	c.recover(8.0,true,true)
	check(c.grip==0.0,"no held recovery")
	c.recover(3.0,true,false)
	check(c.grip>=.35 and not c.exhausted,"ground recovery")
	c.reset()
	var world:=Node3D.new()
	root.add_child(world)
	var slope:=StaticBody3D.new()
	slope.collision_layer=32
	slope.add_to_group("wild_mountain_terrain")
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(8,1,16)
	shape.shape=box
	slope.add_child(shape)
	world.add_child(slope)
	slope.rotation.x=PI/3.0
	slope.position=Vector3(0,20,0)-n*.5
	var body:=CharacterBody3D.new()
	body.collision_mask=32
	var cap:=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.radius=.31
	capsule.height=1.72
	cap.shape=capsule
	cap.position.y=.86
	body.add_child(cap)
	world.add_child(body)
	body.position=Vector3(0,18.7,.9)
	await physics_frame
	await physics_frame
	var hit:=c.probe(body,Vector2(0,-1))
	check(not hit.is_empty(),"real steep terrain probes")
	var y:=body.position.y
	var consumed:=c.step(body,Vector2(0,-1),true,true,1.0/60.0)
	check(consumed and body.position.y>y,"collision-authoritative ascent")
	check(c.grip<1.0,"grip drain")
	# An already attached player may descend without facing away from the rock.
	if c.active:
		var before_down:=body.position.y
		var down:=c.step(body,Vector2(0,1),true,true,1.0/60.0)
		check(down and c.direction=="down" and body.position.y<before_down,"controlled descent")
	else:check(false,"ascent retained attachment for descent fixture")
	check(not c.step(body,Vector2(0,-1),false,true,1.0/60.0) and not c.active,"release")
	check(body.velocity.y<=0.0,"release removes powered ascent")
	check(not c.step(body,Vector2(0,-1),true,false,1.0/60.0),"restricted context")
	slope.remove_from_group("wild_mountain_terrain")
	check(c.probe(body,Vector2(0,-1)).is_empty(),"nonterrain rejected")
	world.queue_free()
	print("MOUNTAIN_CLIMB failures=",failures)
	quit(0 if failures.is_empty() else 1)
