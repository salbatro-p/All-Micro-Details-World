extends SceneTree
const IK=preload("res://presentation/anfa_p04_climb_ik.gd")
const Mountain=preload("res://traversal/mountain_climb.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	# Verify diagonal support for the complete movement cycle.
	for i in range(360):
		var count:=0
		for slot in range(4):
			if IK.stance(TAU*float(i)/360.0,slot):count+=1
		check(count>=2,"diagonal support phase "+str(i))
	var slope:=StaticBody3D.new()
	slope.collision_layer=Mountain.TERRAIN_LAYER
	slope.add_to_group("wild_mountain_terrain")
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(8,1,12)
	shape.shape=box
	slope.add_child(shape)
	root.add_child(slope)
	var normal:=Vector3(0,.5,.8660254)
	slope.rotation.x=PI/3.0
	slope.position=Vector3(0,20,0)-normal*.5
	var body:=CharacterBody3D.new()
	root.add_child(body)
	body.position=Vector3(0,20,.3)
	await physics_frame
	await physics_frame
	var point:=Vector3(0,20,0)
	var hit:=IK.ray(body,point,normal)
	check(not hit.is_empty(),"real mountain surface anchor")
	if not hit.is_empty():
		check(Vector3(hit.position).distance_to(point)<.012,"anchor point matches surface")
	slope.remove_from_group("wild_mountain_terrain")
	check(IK.ray(body,point,normal).is_empty(),"nonterrain rejected")
	print("P04 MOUNTAIN CONTACT POLICY: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
