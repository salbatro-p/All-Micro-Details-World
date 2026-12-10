extends RefCounted
## Candidate four-limb rock contact layer. Render skeleton only; motor/collider never modified.
const Mountain=preload("res://traversal/mountain_climb.gd")
const Grip=preload("res://presentation/anfa_p03_grip_fit.gd")
const CONTACT_LOW:=-.003
const CONTACT_HIGH:=.012
const ANCHOR_TOL:=.04
const DUTY:=.70
const SWING_CLEARANCE:=.075
const PELVIS_CLEARANCE:=.38
const MAX_PELVIS_SHIFT:=.58
const FOOT_SEED:=-.24
const MAX_WRIST:=1.20
const MAX_ANKLE:=1.30
var anchors:Array[Dictionary]=[{}, {}, {}, {}]
var support_meshes:Array[Dictionary]=[]
var last_result:Dictionary={}
var last_phase:float=-1.0

func reset()->void:
	anchors=[{}, {}, {}, {}]
	last_result.clear()
	last_phase=-1.0

static func stance(phase:float,slot:int)->bool:
	var offset:=PI if slot==1 or slot==2 else 0.0
	return fposmod(phase+offset,TAU)/TAU<DUTY

static func valid_hit(hit:Dictionary,normal:Vector3)->bool:
	if hit.is_empty():return false
	var body:Variant=hit.get("collider")
	if not is_instance_valid(body) or not body is StaticBody3D:return false
	var n:Vector3=hit.get("normal",Vector3.ZERO)
	return body.is_in_group("wild_mountain_terrain") and Mountain.usable_normal(n) and n.dot(normal)>=.78

static func ray(body:CharacterBody3D,point:Vector3,normal:Vector3,span:float=.65)->Dictionary:
	var q:=PhysicsRayQueryParameters3D.create(point+normal*span,point-normal*span,Mountain.TERRAIN_LAYER,[body.get_rid()])
	var hit:=body.get_world_3d().direct_space_state.intersect_ray(q)
	return hit if valid_hit(hit,normal) else {}

# Cache actual hand skin arrays once, independently of the tool-grip geometry.
func bind(review:Node3D)->bool:
	support_meshes.clear()
	var rig:Skeleton3D=review.skeleton
	for mesh_name in ["Hand-1","Hand1","Sole-1","Sole1"]:
		var mesh:=review.imported.find_child(mesh_name,true,false) as MeshInstance3D
		if mesh==null or mesh.skin==null or mesh.mesh==null:return false
		var surfaces:Array[Dictionary]=[]
		for s in range(mesh.mesh.get_surface_count()):
			var a:=mesh.mesh.surface_get_arrays(s)
			var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var weights:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
			var indices:PackedInt32Array=a[Mesh.ARRAY_BONES]
			if vertices.is_empty() or weights.size()!=vertices.size()*4 or indices.size()!=weights.size():return false
			var active:Dictionary={}
			for k in range(indices.size()):
				if weights[k]<=0.0:continue
				var b:=indices[k]
				if b<0 or b>=mesh.skin.get_bind_count():return false
				if active.has(b):continue
				var id:=mesh.skin.get_bind_bone(b)
				if id<0:id=rig.find_bone(mesh.skin.get_bind_name(b))
				if id<0:return false
				active[b]={"bone":id,"rest":mesh.skin.get_bind_pose(b)}
			surfaces.append({"vertices":vertices,"weights":weights,"indices":indices,"active":active})
		support_meshes.append({"surfaces":surfaces})
	return support_meshes.size()==4

# Actual minimum plane gap plus stable 1.5mm contact patch.
func measure_patch(review:Node3D,slot:int,point:Vector3,normal:Vector3)->Dictionary:
	var rig:Skeleton3D=review.skeleton
	var positions:=PackedVector3Array()
	var minimum:=INF
	for surface:Dictionary in support_meshes[slot].surfaces:
		var palette:Dictionary={}
		for b:int in surface.active:
			var row:Dictionary=surface.active[b]
			palette[b]=rig.get_bone_global_pose(row.bone)*row.rest
		for i in range(surface.vertices.size()):
			var p:=Vector3.ZERO
			for j in range(4):
				var k:=i*4+j
				if surface.weights[k]>0.0:
					var transform:Transform3D=palette[surface.indices[k]]
					p+=(transform*surface.vertices[i])*surface.weights[k]
			p=rig.to_global(p)
			if not p.is_finite():return {}
			minimum=minf(minimum,normal.dot(p-point))
			positions.append(p)
	if positions.is_empty() or not is_finite(minimum):return {}
	var center:=Vector3.ZERO
	var count:=0
	for p in positions:
		if normal.dot(p-point)<=minimum+.0015:
			center+=p
			count+=1
	if count==0:return {}
	return {"center":center/float(count),"minimum":minimum,"samples":count}

static func contact_basis(review:Node3D,side:String,index:int,normal:Vector3,uphill:Vector3,hand:bool)->Basis:
	var rig:Skeleton3D=review.skeleton
	var inverse:=rig.global_basis.inverse()
	var n:Vector3=(inverse*normal).normalized()
	var u:Vector3=(inverse*uphill).slide(n).normalized()
	if not hand:return Basis(u.cross(n).normalized(),n,-u).orthonormalized()
	# Use actual finger rest direction and the inward component of the calibrated grip center.
	var finger_id:int=review.ids["Middle1_"+side]
	var finger:=rig.get_bone_rest(finger_id).origin.normalized()
	var center:Vector3=Grip.CENTERS[index]
	var palm:=center.slide(finger).normalized()
	if finger.length_squared()<.9 or palm.length_squared()<.9:return Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO)
	var local:=Basis(finger,palm,finger.cross(palm)).orthonormalized()
	var world:=Basis(u,-n,u.cross(-n)).orthonormalized()
	return (Basis(u.cross(n).normalized(),deg_to_rad(-18.0))*world*local.transposed()).orthonormalized()

func anchor(review:Node3D,body:CharacterBody3D,slot:int,seed:Vector3,normal:Vector3,planted:bool)->Dictionary:
	var previous:Dictionary=anchors[slot]
	if planted and not previous.is_empty():
		var point:Vector3=previous.point
		var old_normal:Vector3=previous.normal
		var still:=ray(body,point,old_normal,.09)
		# No retargeting/sliding a planted anchor if the terrain moved or disappeared.
		if still.is_empty() or Vector3(still.position).distance_to(point)>.012 or Vector3(still.normal).dot(normal)<.78:return {}
		return previous
	var hit:=ray(body,seed,normal)
	if hit.is_empty():return {}
	var result:Dictionary={"point":hit.position,"normal":hit.normal}
	anchors[slot]=result if planted else {}
	return result

# Solve the fixed-length joint circle while selecting a physically plausible
# elbow/knee plane and the minimum twist compatible with the contact basis.
func solve_chain(review:Node3D,a:int,b:int,c:int,target:Vector3,outward:Vector3,end_basis:Basis,surface:Vector3,normal:Vector3,hand:bool)->float:
	var rig:Skeleton3D=review.skeleton
	var l1:=rig.get_bone_rest(b).origin.length()
	var l2:=rig.get_bone_rest(c).origin.length()
	var rest_dir:=rig.get_bone_rest(c).origin.normalized()
	var start:Vector3=review.point_at(a)
	var preferred:=target-end_basis*rest_dir*l2
	var best:Dictionary={}
	var best_cost:=INF
	for mix_value:float in [0.0,.25,.5,.75,1.0]:
		var pole:=preferred.lerp(outward,mix_value)
		var sol:Dictionary=review.endpoint_solution(start,target,pole,l1,l2)
		if sol.is_empty() or float(sol.residual)>.010:continue
		var middle:Vector3=sol.middle
		var end:Vector3=sol.end
		var direction:Vector3=(end-middle).normalized()
		var basis_value:Basis=(Basis(Quaternion((end_basis*rest_dir).normalized(),direction))*end_basis).orthonormalized()
		var angle:=basis_value.get_rotation_quaternion().angle_to(end_basis.get_rotation_quaternion())
		var joint_clearance:float=(rig.to_global(middle)-surface).dot(normal)
		if joint_clearance<(.090 if hand else .065) or angle>(MAX_WRIST if hand else MAX_ANKLE):continue
		var cost:=angle*.4+middle.distance_to(outward)*.2
		if cost<best_cost:
			best_cost=cost
			best={"middle":middle,"basis":basis_value}
	if best.is_empty():return INF
	if not review.turn_toward(a,b,best.middle):return INF
	var joint_position:Vector3=review.point_at(b)
	if joint_position.distance_to(best.middle)>.001:return INF
	rig.set_bone_global_pose(b,Transform3D(best.basis,joint_position))
	rig.force_update_all_bone_transforms()
	var end_pose:Transform3D=review.pose_at(c)
	end_pose.basis=end_basis
	rig.set_bone_global_pose(c,end_pose)
	rig.force_update_all_bone_transforms()
	return review.point_at(c).distance_to(target)

func limb(review:Node3D,body:CharacterBody3D,slot:int,phase:float,normal:Vector3,uphill:Vector3,travel:Vector3)->Dictionary:
	var rig:Skeleton3D=review.skeleton
	var hand:=slot<2
	var index:=slot%2
	var side:="NegX" if index==0 else "PosX"
	var a:int=review.ids[("UpperArm_" if hand else "Thigh_")+side]
	var b:int=review.ids[("Forearm_" if hand else "Shin_")+side]
	var c:int=review.ids[("Hand_" if hand else "Foot_")+side]
	var start:Vector3=rig.to_global(review.point_at(a))
	var right:=uphill.cross(normal).normalized()
	var side_sign:float=-1.0 if index==0 else 1.0
	var q:=fposmod(phase+(PI if slot==1 or slot==2 else 0.0),TAU)/TAU
	var planted:=stance(phase,slot)
	var stride:=lerpf(-.13,.16,smoothstep(DUTY,1.0,q)) if not planted else .16
	var seed:=start+uphill*(.13 if hand else FOOT_SEED)+travel*stride+right*side_sign*.055
	var hold:=anchor(review,body,slot,seed,normal,planted)
	if hold.is_empty():return {}
	var surface:Vector3=hold.point
	var n:Vector3=hold.normal
	var up:=Vector3.UP.slide(n).normalized()
	var basis_value:=contact_basis(review,side,index,n,up,hand)
	if not basis_value.is_finite() or absf(basis_value.determinant()-1.0)>.01:return {}
	var clearance:float=.004 if planted else (.035+SWING_CLEARANCE*sin(PI*clampf((q-DUTY)/(1.0-DUTY),0.0,1.0)))
	var wanted:=surface+n*clearance
	var target:=rig.to_local(wanted+n*(.045 if hand else .13))
	var pole:Vector3=rig.to_local(start+normal*.23+right*side_sign*.20-uphill*.12)
	if hand:
		for digit in Grip.DIGITS:rig.reset_bone_pose(review.ids[digit+"_"+side])
	else:rig.reset_bone_pose(review.ids["Toe_"+side])
	rig.force_update_all_bone_transforms()
	var low:=Vector3.INF
	var gap:=INF
	var residual:=INF
	for i in range(4):
		residual=solve_chain(review,a,b,c,target,pole,basis_value,surface,n,hand)
		if not is_finite(residual):return {}
		var patch:=measure_patch(review,slot,surface,n)
		if patch.is_empty():return {}
		low=patch.center
		gap=float(patch.minimum)
		if not low.is_finite() or not is_finite(gap):return {}
		var error:=wanted-low
		if error.length()<.002:break
		if i<3:target+=rig.global_basis.inverse()*error.limit_length(.13)
	var lateral:float=(low-wanted).slide(n).length()
	if residual>.010 or lateral>ANCHOR_TOL:return {}
	if planted and (gap<CONTACT_LOW or gap>CONTACT_HIGH):return {}
	if not planted and gap<.02:return {}
	var actual:=ray(body,low,n,.12)
	if actual.is_empty() or (low-Vector3(actual.position)).dot(Vector3(actual.normal))<CONTACT_LOW:return {}
	# This compares actual bone bases; reject gross wrist bending, not the stricter
	# 12-degree tool-grip limit (open hand climbing is a distinct pose).
	var bend:float=review.pose_at(b).basis.get_rotation_quaternion().angle_to(review.pose_at(c).basis.get_rotation_quaternion())
	if bend>(MAX_WRIST if hand else MAX_ANKLE):return {}
	return {"slot":slot,"planted":planted,"gap":gap,"anchor_error":lateral,"residual":residual,"bend_rad":bend,"point":surface}

# Lean the render pelvis around the visual root; fit it outside the rock plane.
# The upright authoritative capsule, gameplay velocity and root transform are untouched.
func fit_pelvis(review:Node3D,normal:Vector3,uphill:Vector3,point:Vector3)->bool:
	var rig:Skeleton3D=review.skeleton
	var inverse:=rig.global_basis.inverse()
	var local_up:Vector3=(inverse*uphill).normalized()
	if local_up.length_squared()<.99:return false
	var lean:=Basis(Quaternion(Vector3.UP,local_up))
	var id:int=review.ids["Pelvis"]
	var original:Transform3D=review.pose_at(id)
	var pose:=original
	pose.origin=lean*original.origin
	var gap:float=(rig.to_global(pose.origin)-point).dot(normal)
	pose.origin+=inverse*normal*(PELVIS_CLEARANCE-gap)
	if pose.origin.distance_to(original.origin)>MAX_PELVIS_SHIFT:return false
	pose.basis=(lean*original.basis).orthonormalized()
	rig.set_bone_global_pose(id,pose)
	rig.force_update_all_bone_transforms()
	return true

func solve(review:Node3D,avatar:Node3D,context:Dictionary)->bool:
	last_result={}
	var body:=avatar.get_parent() as CharacterBody3D
	if body==null or support_meshes.size()!=4:return false
	var normal:Vector3=context.get("climb_normal",Vector3.ZERO)
	if not Mountain.usable_normal(normal):return false
	var phase:float=float(context.get("climb_phase",0.0))
	var uphill:=Vector3.UP.slide(normal).normalized()
	if uphill.length_squared()<.9:return false
	var travel:Vector3=context.get("climb_travel",uphill)
	travel=travel.slide(normal).normalized()
	if travel.length_squared()<.9:return false
	var point:Vector3=context.get("climb_point",Vector3.INF)
	if not point.is_finite() or not fit_pelvis(review,normal,uphill,point):
		last_result={"reason":"visual pelvis fit rejected"}
		return false
	# Preserve anchors only during uninterrupted attachment; a discontinuity
	# requires explicit acquisition, not a long-distance snap.
	if last_phase>=0.0 and fposmod(phase-last_phase,TAU)>1.20:reset()
	last_phase=phase
	var rows:Array[Dictionary]=[]
	var supports:=0
	for slot in range(4):
		var row:=limb(review,body,slot,phase,normal,uphill,travel)
		if row.is_empty():
			last_result={"reason":"limb contact or reach rejected","slot":slot}
			return false
		rows.append(row)
		if row.planted:supports+=1
	if supports<2:return false
	last_result={"supports":supports,"limbs":rows}
	return true
