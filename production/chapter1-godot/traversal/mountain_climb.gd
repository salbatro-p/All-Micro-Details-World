extends RefCounted
## Collision-authoritative steep-slope scrambling. No teleport, wall clipping or free flight.
const TERRAIN_LAYER:=32
const MIN_ALTITUDE:=18.0
const MIN_NORMAL_Y:=0.30 # ~72.5 degrees; overhangs and vertical walls need future climbing gear.
const MAX_NORMAL_Y:=0.7431448 # 42 degrees, ordinary walking below this slope.
const REACH:=1.15
const SPEED:=1.9
const DESCENT_SPEED:=1.15
const TRAVERSE_SPEED:=1.35
# Shorter distance-driven steps retain planted targets inside actual P03 reach.
const CYCLE_PER_METER:=12.5
const GRIP_SECONDS:=22.0
const RECOVERY_SECONDS:=8.0
var grip:=1.0
var active:=false
var available:=false
var exhausted:=false
var normal:=Vector3.UP
var cycle:=0.0
var direction:="up"
var contact_point:=Vector3.ZERO
var travel:=Vector3.ZERO

func reset()->void:
	grip=1.0
	active=false
	available=false
	exhausted=false
	normal=Vector3.UP
	cycle=0.0
	direction="up"
	contact_point=Vector3.ZERO
	travel=Vector3.ZERO

static func usable_normal(n:Vector3)->bool:
	return n.is_finite() and n.y>=MIN_NORMAL_Y and n.y<MAX_NORMAL_Y

static func tangent(n:Vector3,aim:Vector2)->Vector3:
	var direction:=Vector3(aim.x,0.0,aim.y)
	var along:=direction-direction.dot(n)*n
	return along.normalized() if along.length_squared()>.0001 else Vector3.ZERO

static func facing_face(n:Vector3,aim:Vector2)->bool:
	var horizontal:=Vector2(n.x,n.z)
	return aim.length_squared()>.09 and horizontal.length_squared()>.04 and aim.normalized().dot(horizontal.normalized())<-.45

func probe(body:CharacterBody3D,aim:Vector2)->Dictionary:
	if body.global_position.y<MIN_ALTITUDE or aim.length_squared()<.09:return {}
	var dir:=Vector3(aim.x,0.0,aim.y).normalized()
	var room:=body.get_world_3d().direct_space_state
	var hits:Array[Dictionary]=[]
	for h:float in [.40,1.02]:
		var from:=body.global_position+Vector3.UP*h
		var q:=PhysicsRayQueryParameters3D.create(from,from+dir*REACH,TERRAIN_LAYER,[body.get_rid()])
		var hit:=room.intersect_ray(q)
		if hit.is_empty():return {}
		var object:Variant=hit.get("collider")
		if not (object is StaticBody3D and object.is_in_group("wild_mountain_terrain")):return {}
		var n:Vector3=hit.normal
		if not usable_normal(n) or not facing_face(n,aim):return {}
		hits.append(hit)
	var a:Vector3=hits[0].normal
	var b:Vector3=hits[1].normal
	if a.dot(b)<.78:return {}
	return {"normal":(a+b).normalized(),"point":hits[1].position}

func recover(dt:float,grounded:bool,held:bool)->void:
	if not held and grounded:
		grip=minf(1.0,grip+dt/RECOVERY_SECONDS)
		if grip>=.35:exhausted=false

func cancel()->void:
	active=false
	available=false

# Entry remains uphill only. Once attached, movement can follow the same rock
# face downhill or laterally; a fresh inward probe remains mandatory.
static func motion_kind(along:Vector3)->String:
	if along.y>.12:return "up"
	if along.y<-.12:return "down"
	return "traverse"

static func attached_probe_aim(n:Vector3)->Vector2:
	var inward:=Vector2(-n.x,-n.z)
	return inward.normalized() if inward.length_squared()>.04 else Vector2.ZERO

func release_velocity(body:CharacterBody3D,was_active:bool)->void:
	if was_active:body.velocity.y=minf(body.velocity.y,0.0)

func step(body:CharacterBody3D,aim:Vector2,held:bool,allowed:bool,dt:float)->bool:
	var delta:=clampf(dt,0.0,.05)
	var was_active:=active
	active=false
	available=false
	recover(delta,body.is_on_floor(),held)
	if not allowed:
		release_velocity(body,was_active)
		return false
	var probe_aim:=attached_probe_aim(normal) if was_active else aim
	var hit:=probe(body,probe_aim)
	available=not hit.is_empty()
	if not held or exhausted or grip<=0.0 or not available or aim.length_squared()<.09:
		release_velocity(body,was_active)
		return false
	if not was_active and not body.is_on_floor() and not body.is_on_wall() and body.velocity.y<-.8:return false
	var new_normal:Vector3=hit.normal
	if was_active and new_normal.dot(normal)<.78:
		release_velocity(body,was_active)
		return false
	normal=new_normal
	contact_point=hit.point
	var along:=tangent(normal,aim)
	direction=motion_kind(along)
	if along.length_squared()<.5 or (not was_active and direction!="up"):
		release_velocity(body,was_active)
		return false
	var speed:float=SPEED if direction=="up" else (DESCENT_SPEED if direction=="down" else TRAVERSE_SPEED)
	var intent:=along*speed*clampf(aim.length(),.35,1.0)
	var before:=body.global_position
	body.velocity=intent-normal*.24
	body.move_and_slide()
	var displacement:=body.global_position-before
	var after:=probe(body,attached_probe_aim(normal))
	grip=maxf(0.0,grip-delta/GRIP_SECONDS)
	if grip<=0.0:exhausted=true
	# Moving into an obstruction is not climbing. No powered motion after loss.
	active=displacement.dot(along)>.0001 and not after.is_empty() and not exhausted
	if active:
		var after_normal:Vector3=after.normal
		active=after_normal.dot(normal)>=.78
		if active:
			normal=after_normal
			contact_point=after.point
			travel=displacement.slide(normal).normalized()
			cycle=fposmod(cycle+displacement.length()*CYCLE_PER_METER,TAU)
	if not active:release_velocity(body,true)
	return true

func hint(pad:bool)->String:
	if active:return "%s | Grip %d%% · release to let go"%[{"up":"Climbing","down":"Climbing down","traverse":"Traversing"}[direction],roundi(grip*100.0)]
	if exhausted:return "Grip exhausted | Rest on stable ground"
	if available:return "Hold A + uphill | Grip %d%%"%roundi(grip*100.0) if pad else "Hold Space + uphill | Grip %d%%"%roundi(grip*100.0)
	return ""
