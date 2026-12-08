extends RefCounted
## Bounded collision/visibility search near the workshop, not a fixed shoulder shift.
## Visual branches without physics proxies are not detectable by these rays.
var elapsed:=1.0
var chosen:=0.0
var last_sign:=0.0
var engaged:=false

func reset()->void:
	engaged=false
	elapsed=1.0

func visible_score(space:PhysicsDirectSpaceState3D,eye:Vector3,forward:Vector3,right:Vector3,up:Vector3,focus:Vector3,excluded:Array[RID],target_body:String,vertical_tan:float,aspect:float)->float:
	var d:=focus-eye
	var depth:=d.dot(forward)
	if depth<.1 or absf(d.dot(up))>depth*vertical_tan*.90 or absf(d.dot(right))>depth*vertical_tan*aspect*.90:return 0.
	var q:=PhysicsRayQueryParameters3D.create(eye,focus,5,excluded)
	q.hit_from_inside=true
	var hit:=space.intersect_ray(q)
	if hit.is_empty():return 1.
	var collider:Variant=hit.get("collider")
	if target_body!="" and is_instance_valid(collider) and collider is Node and str(collider.name)==target_body:return 1.
	var hit_position:Vector3=hit.position
	return 1. if hit_position.distance_to(focus)<.12 else 0.

func choose(game:Node3D,preferred:float,delta:float)->float:
	if game.inside_shelter or game.state.occupied!="overworld" or game.contact.ducked or not game.state.world().buildings.has("bench"):
		reset()
		return preferred
	var bench:=Vector3(3,game.ground(2,1)+.48,1)
	if game.player.global_position.distance_to(bench)>9.0:
		reset()
		return preferred
	elapsed+=delta
	var side:=signf(preferred)
	if engaged and elapsed<.12 and side==last_sign:return chosen
	elapsed=0.
	var pivot:Vector3=game.yaw.global_position
	var basis:Basis=game.pitch.global_basis
	var reach:float=game.boom.spring_length
	var space:=game.get_world_3d().direct_space_state
	var excluded:Array[RID]=[game.player.get_rid()]
	var aspect:=game.get_viewport().get_visible_rect().size.aspect()
	var vertical_tan:=tan(deg_to_rad(game.camera.fov*.5))
	var best_score:float=-INF
	var best_width:=preferred
	# Include the ordinary shoulder, near-center and wider candidates, preserving
	# the selected shoulder's side. Opposite shoulder is user-controlled.
	for raw:float in [preferred,side*.24,side*1.08,0.0]:
		var width:float=raw*game.contact.shoulder_limit(game.player,pivot,game.yaw.global_basis.x*raw)
		var start:Vector3=pivot+game.yaw.global_basis.x*width
		var query:=PhysicsShapeQueryParameters3D.new()
		query.shape=game.boom.shape
		query.transform=Transform3D(Basis.IDENTITY,start)
		query.collision_mask=5
		query.exclude=excluded
		if not space.intersect_shape(query,1).is_empty():continue
		query.motion=basis.z*reach
		var sweep:=space.cast_motion(query)
		if sweep.size()<2:continue
		var arm:=maxf(0.,reach*sweep[0]-game.boom.margin)
		if arm<.7:continue
		var eye:=start+basis.z*arm
		var score:=0.
		for y:float in [.65,1.15,1.65]:
			score+=2.*visible_score(space,eye,-basis.z,basis.x,basis.y,game.player.global_position+Vector3.UP*y,excluded,"",vertical_tan,aspect)
		for offset:Vector3 in [Vector3.ZERO,Vector3(-.35,.18,0),Vector3(.35,.18,0)]:
			score+=visible_score(space,eye,-basis.z,basis.x,basis.y,bench+offset,excluded,"BenchSolid",vertical_tan,aspect)
		score+=.6*arm/maxf(reach,.01)-.35*absf(raw-preferred)
		if engaged and side==last_sign and absf(raw-chosen)<.1:score+=.30
		if score>best_score:
			best_score=score
			best_width=raw
	chosen=best_width
	last_sign=side
	engaged=true
	return chosen
