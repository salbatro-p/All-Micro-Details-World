extends RefCounted
## Sagittal two-link leg solve with short world-space stance anchors for the stand-in rig.
const U := 0.423
const L := 0.414
var supported: Array[bool]=[false,false]
var anchors: Array[Vector3]=[Vector3.ZERO,Vector3.ZERO]
var had_ground := false
var contact_serial:=0
var contact_point:=Vector3.ZERO

func reset() -> void:
	supported=[false,false]
	had_ground=false

func solve(root: Node3D,hip: Node3D,knee: Node3D,boot: Node3D,i: int,phase: float,speed: float,grounded: bool) -> void:
	var q:=fposmod(phase+float(i)*PI,TAU)/TAU
	var duty:=lerpf(0.57,0.35,smoothstep(0.52,0.96,speed))
	var planted:=grounded and q<duty
	var reach:= (0.32-q*0.64/duty) if q<duty else lerpf(-0.32,0.32,smoothstep(duty,1.0,q))
	var lift:=0.0 if planted else sin((q-duty)/(1.0-duty)*PI)*0.16
	reach*=clampf(speed/0.45,0.0,1.0)
	lift*=clampf(speed/0.45,0.0,1.0)
	if not grounded:
		lift=0.12
	var probe_target:=root.to_global(Vector3(hip.position.x,0.0,-reach))
	if planted and (not supported[i] or not had_ground or anchors[i].distance_to(probe_target)>0.78):
		var ray:=PhysicsRayQueryParameters3D.create(probe_target+Vector3.UP*0.50,probe_target-Vector3.UP*0.60,1)
		var hit:=root.get_world_3d().direct_space_state.intersect_ray(ray)
		anchors[i]=hit.position if hit.has("position") else probe_target
		# A sound event requires a new stance and a real walkable surface.
		if (not supported[i] or not had_ground) and speed>.06 and not hit.is_empty() and hit.normal.y>.64:
			contact_serial+=1
			contact_point=hit.position
	if planted:
		probe_target=anchors[i]
	elif supported[i]:
		anchors[i]=probe_target
	supported[i]=planted
	if i==1:
		had_ground=grounded
	var local:=root.to_local(probe_target)
	var forward:=clampf(-local.z,-0.47,0.47)
	var drop:=clampf(hip.position.y-local.y-0.064-lift,0.28,U+L-0.005)
	var distance:=clampf(Vector2(drop,forward).length(),0.33,U+L-0.006)
	var angle:=acos(clampf((U*U+distance*distance-L*L)/(2.0*U*distance),-1.0,1.0))
	var bend:=PI-acos(clampf((U*U+L*L-distance*distance)/(2.0*U*L),-1.0,1.0))
	hip.rotation.x=atan2(forward,drop)+angle
	knee.rotation.x=-bend
	boot.rotation.x=-hip.rotation.x-knee.rotation.x
