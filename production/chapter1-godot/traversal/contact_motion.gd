extends RefCounted
## Foot-relative capsule and low ledge ascent. No collision masks or body teleports during traversal.
const RADIUS:=.31
const STAND:=1.72
const CROUCH:=1.04
const MAX_REACH:=.79
const MIN_RISE:=.56
const MAX_RISE:=1.12
var stand_height:=STAND
var ducked:=false
var wanted:=false
var blocked_stand:=false
var path: Array[Vector3]=[]
var destination:=Vector3.ZERO
var mantle_start:=Vector3.ZERO
var mantle_lift:=Vector3.ZERO
var mantle_holds:Array[Dictionary]=[]
var completed:=0
var aborted:=0
var height_shape: CapsuleShape3D
var cam_shape: SphereShape3D

func _init() -> void:
	height_shape=CapsuleShape3D.new()
	height_shape.radius=RADIUS
	height_shape.height=STAND
	cam_shape=SphereShape3D.new()
	cam_shape.radius=.145

func reset(collider: CollisionShape3D) -> void:
	path.clear()
	mantle_holds.clear()
	wanted=false
	ducked=false
	blocked_stand=false
	apply_shape(collider,stand_height)

func apply_shape(collider: CollisionShape3D,height: float) -> void:
	var cap: CapsuleShape3D=collider.shape
	cap.height=height
	collider.position.y=height*.5

func query(body: CharacterBody3D,shape: Shape3D,center: Vector3) -> PhysicsShapeQueryParameters3D:
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=shape
	q.transform=Transform3D(Basis.IDENTITY,center)
	q.collision_mask=body.collision_mask
	q.exclude=[body.get_rid()]
	return q

func shift_pose(body: CharacterBody3D,collider: CollisionShape3D) -> void:
	if not path.is_empty():
		return
	blocked_stand=false
	if ducked==wanted:
		return
	if wanted:
		ducked=true
		apply_shape(collider,CROUCH)
		return
	if can_stand(body):
		ducked=false
		apply_shape(collider,stand_height)
	else:
		blocked_stand=true

func can_stand(body: CharacterBody3D) -> bool:
	var probe:=query(body,height_shape,body.global_position+Vector3.UP*(stand_height*.5+.045))
	return body.get_world_3d().direct_space_state.intersect_shape(probe,1).is_empty()

func ray(body: CharacterBody3D,from: Vector3,to: Vector3) -> Dictionary:
	var q:=PhysicsRayQueryParameters3D.create(from,to,body.collision_mask,[body.get_rid()])
	return body.get_world_3d().direct_space_state.intersect_ray(q)

func mantle_plan(body: CharacterBody3D,forward: Vector3) -> Array[Vector3]:
	var empty: Array[Vector3]=[]
	if not body.is_on_floor() or ducked or not path.is_empty():
		return empty
	var dir:=Vector3(forward.x,0,forward.z).normalized()
	if dir.length_squared()<.8:
		return empty
	var origin:=body.global_position
	var front:=ray(body,origin+Vector3.UP*.49,origin+Vector3.UP*.49+dir*MAX_REACH)
	var object: Variant=front.get("collider")
	if not (object is StaticBody3D and object.is_in_group("wild_mantle")):
		return empty
	var face: Vector3=front.normal
	if dir.dot(face)>-.79:
		return empty
	var contact: Vector3=front.position
	var landing: Vector3=Vector3(contact.x,origin.y,contact.z)+dir*.47
	var top:=ray(body,landing+Vector3.UP*(MAX_RISE+.15),landing+Vector3.UP*MIN_RISE)
	if top.get("collider")!=object or top.normal.y<.88:
		return empty
	var elevation: float=top.position.y-origin.y
	if elevation<MIN_RISE or elevation>MAX_RISE:
		return empty
	var lift:=origin+Vector3.UP*(elevation+.073)
	var end:=Vector3(landing.x,lift.y,landing.z)
	var step_y:=Vector3.UP*(elevation+.073)
	if body.test_move(body.global_transform,step_y,null,.001):
		return empty
	if body.test_move(body.global_transform.translated(step_y),end-lift,null,.001):
		return empty
	var down:=KinematicCollision3D.new()
	var above:=body.global_transform.translated(end-origin)
	if not body.test_move(above,Vector3.DOWN*.19,down,.001) or down.get_collider()!=object or down.get_normal().y<.88:
		return empty
	return [lift,end]

func begin(body: CharacterBody3D,forward: Vector3) -> bool:
	var result:=mantle_plan(body,forward)
	if result.is_empty():
		return false
	path=result
	mantle_start=body.global_position
	mantle_lift=result[0]
	destination=result.back()
	mantle_holds.clear()
	var dir:=Vector3(forward.x,0.,forward.z).normalized()
	var front:=ray(body,mantle_start+Vector3.UP*.49,mantle_start+Vector3.UP*.49+dir*MAX_REACH)
	if not front.is_empty():
		var across:=dir.cross(Vector3.UP).normalized()
		for side:float in [-1.0,1.0]:
			var edge:Vector3=front.position+dir*.11+across*side*.19
			var top_y:=mantle_lift.y-.073
			var probe:=Vector3(edge.x,top_y,edge.z)
			var top:=ray(body,probe+Vector3.UP*.20,probe-Vector3.UP*.15)
			if not top.is_empty() and top.collider==front.collider and top.normal.y>=.88:
				mantle_holds.append({"point":top.position,"normal":top.normal,"collider":top.collider})
	if mantle_holds.size()!=2:mantle_holds.clear()
	body.velocity=Vector3.ZERO
	return true

func visual_phase(body:CharacterBody3D)->String:
	if path.size()==2:
		return "MantleReach" if body.global_position.y-mantle_start.y<.13 else "MantleLift"
	if path.size()==1:return "MantleOver"
	return ""

func step(body: CharacterBody3D,delta: float) -> bool:
	if path.is_empty():
		return false
	var diff: Vector3=path[0]-body.global_position
	var motion:=diff.limit_length(minf(delta,.05)*(2.75 if path.size()==2 else 3.05))
	if body.move_and_collide(motion,false,.001)!=null:
		path.clear()
		mantle_holds.clear()
		aborted+=1
		body.velocity=Vector3.ZERO
		return true
	if body.global_position.distance_to(path[0])<.009:
		path.pop_front()
		if path.is_empty():
			mantle_holds.clear()
			completed+=1
			body.velocity=Vector3.DOWN*.36
	return true

func shoulder_limit(body: CharacterBody3D,origin: Vector3,offset: Vector3) -> float:
	var q:=query(body,cam_shape,origin)
	var room:=body.get_world_3d().direct_space_state
	if not room.intersect_shape(q,1).is_empty():
		return 0.0
	q.motion=offset
	var fractions:=room.cast_motion(q)
	return maxf(0.0,fractions[0]-.055) if fractions.size()==2 and fractions[0]<.999 else 1.0
