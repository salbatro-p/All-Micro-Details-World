extends RefCounted
## Exact v0.10 local hand calibration; offline tested, native integration pending.
## Never modifies tool root, hit edge, player body or collision.
const DIGITS=["Index1","Index2","Index3","Middle1","Middle2","Middle3","Ring1","Ring2","Ring3","Little1","Little2","Little3","Thumb1","Thumb2","Thumb3"]
const PEN_LIMIT:=-.001
const TOUCH_LIMIT:=.003
const WRIST_LIMIT:=.21
const RADIUS:=.018
const SHAFT_RADIUS:=.016
const HALF_LENGTH:=.1025
const CENTERS=[Vector3(-0.028211694210767746,-0.04754858836531639,0.039631061255931854),Vector3(0.027396921068429947,-0.050928376615047455,-0.03966856002807617)]
const AXES=[Vector3(-0.7844187617301941,0.6188892722129822,-0.04078274592757225),Vector3(0.9965631365776062,0.04678434133529663,-0.06835896521806717)]
const ROTATIONS=[[Quaternion(-0.15088561,0.06083303,0,0.9866777),Quaternion(-0.23219067,0.10423629,0,0.96706892),Quaternion(-0.04369824,0.01961725,0,0.99885215),Quaternion(-0.21493303,0.09976317,0,0.97152),Quaternion(-0.29320413,0.14012953,0,0.94572462),Quaternion(-0.28016153,0.13389616,0,0.95056895),Quaternion(-0.24077646,0.12338166,0,0.96270643),Quaternion(-0.30478563,0.1525007,0,0.94013257),Quaternion(-0.22445782,0.11230836,0,0.96799045),Quaternion(-0.20580073,0.12100771,0,0.97108351),Quaternion(-0.30729411,0.16426643,0,0.93732965),Quaternion(-0.12749412,0.06815296,0,0.98949504),Quaternion(-0.02101102,-0.00357262,0,0.99977286),Quaternion(-0.53517743,0.03057862,0,0.84418604),Quaternion(-0.38528558,0.02201419,0,0.92253477)],[Quaternion(0.08004077,0.04667785,0,0.99569807),Quaternion(0.1831295,0.09749968,0,0.97824199),Quaternion(0.07217268,0.03842533,0,0.99665169),Quaternion(0.17485445,0.09028316,0,0.98044626),Quaternion(0.26494932,0.1330435,0,0.95503994),Quaternion(0.3072353,0.15427728,0,0.93904472),Quaternion(0.23587205,0.11036778,0,0.96549642),Quaternion(0.35832759,0.17188406,0,0.91763675),Quaternion(0.16289579,0.07813852,0,0.98354427),Quaternion(0.24353176,0.09717311,0,0.96501278),Quaternion(0.34161907,0.15267527,0,0.92735466),Quaternion(0.17514175,0.07827378,0,0.98142681),Quaternion(0,0,0,1),Quaternion(0.20145723,0.23124186,0,0.95180995),Quaternion(0.12484179,0.14329913,0,0.98177385)]]

static func gap(p:Vector3,c:Vector3,a:Vector3) -> float:
	var v:=p-c
	var h:=v.dot(a)
	var r:float=(v-a*h).length()
	var q:=Vector2(r-RADIUS,absf(h)-HALF_LENGTH)
	var finite:=Vector2(maxf(q.x,0),maxf(q.y,0)).length()+minf(maxf(q.x,q.y),0)
	# Conservative infinite shaft, including the part beyond the grip.
	return minf(finite,r-SHAFT_RADIUS)

static func measure(review:Node3D,index:int,center:Vector3,axis:Vector3) -> Dictionary:
	var hand:=review.imported.find_child("Hand"+("-1" if index==0 else "1"),true,false) as MeshInstance3D
	if hand==null or hand.skin==null or hand.mesh==null:return {}
	var skeleton:Skeleton3D=review.skeleton
	var binds:Array[Transform3D]=[]
	for i in range(hand.skin.get_bind_count()):
		var bone:=hand.skin.get_bind_bone(i)
		if bone<0:bone=skeleton.find_bone(hand.skin.get_bind_name(i))
		if bone<0:return {}
		binds.append(skeleton.get_bone_global_pose(bone)*hand.skin.get_bind_pose(i))
	var minimum:=INF
	var contact:Dictionary={}
	var samples:=0
	for surface in range(hand.mesh.get_surface_count()):
		var data:=hand.mesh.surface_get_arrays(surface)
		var verts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var weights:PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
		var bones:PackedInt32Array=data[Mesh.ARRAY_BONES]
		var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		if verts.is_empty() or weights.size()!=verts.size()*4 or bones.size()!=weights.size() or indices.is_empty() or indices.size()%3!=0:return {}
		var v:=PackedVector3Array()
		v.resize(verts.size())
		for i in range(verts.size()):
			var p:=Vector3.ZERO
			for j in range(4):
				var k:=i*4+j
				if bones[k]<0 or bones[k]>=binds.size():return {}
				p+=(binds[bones[k]]*verts[i])*weights[k]
			v[i]=p
			var g:=gap(p,center,axis)
			minimum=minf(minimum,g)
			# Count distinct vertices on grip cylinder, not repeated UV corners.
			var delta:=p-center
			var h:=delta.dot(axis)
			if absf(h)<=HALF_LENGTH and absf((delta-axis*h).length()-RADIUS)<=TOUCH_LIMIT:
				contact[p.snapped(Vector3.ONE*.0001)]=true
			samples+=1
		for k in range(0,indices.size(),3):
			if indices[k]<0 or indices[k]>=v.size() or indices[k+1]<0 or indices[k+1]>=v.size() or indices[k+2]<0 or indices[k+2]>=v.size():return {}
			var x:=v[indices[k]]
			var y:=v[indices[k+1]]
			var z:=v[indices[k+2]]
			for p:Vector3 in [(x+y)*.5,(y+z)*.5,(z+x)*.5,(x+y+z)/3.0]:
				minimum=minf(minimum,gap(p,center,axis))
				samples+=1
	return {"ok":samples>0 and contact.size()>=3 and is_finite(minimum) and minimum>=PEN_LIMIT,"minimum":minimum,"near":contact.size(),"samples":samples}

static func solve(review:Node3D,avatar:Node3D,tool:Node3D,index:int) -> Dictionary:
	var skeleton:Skeleton3D=review.skeleton
	var side:="NegX" if index==0 else "PosX"
	var grip:=tool.get_child(1) as MeshInstance3D
	if grip==null or not grip.mesh is CylinderMesh:return {}
	var inverse:=skeleton.global_transform.affine_inverse()
	var center:Vector3=inverse*grip.global_position
	var axis:Vector3=(inverse.basis*grip.global_basis.y).normalized()
	if axis.length_squared()<.99:return {}
	var clav_id:int=review.ids["Clavicle_"+side]
	var upper:int=review.ids["UpperArm_"+side]
	var lower:int=review.ids["Forearm_"+side]
	var hand:int=review.ids["Hand_"+side]
	var shoulder_target:Vector3=inverse*avatar.arms[index].global_position
	var clav:Transform3D=review.pose_at(clav_id)
	clav.origin+=(shoulder_target-review.point_at(upper)).limit_length(.09)
	skeleton.set_bone_global_pose(clav_id,clav)
	skeleton.force_update_all_bone_transforms()
	var shoulder:Vector3=review.point_at(upper)
	var original_elbow:Vector3=inverse*avatar.forearms[index].global_position
	var ref_basis:Basis=review.pose_at(lower).basis.orthonormalized()
	var l1:=skeleton.get_bone_rest(lower).origin.length()
	var l2:=skeleton.get_bone_rest(hand).origin.length()
	var rest_dir:=skeleton.get_bone_rest(hand).origin.normalized()
	var local_center:Vector3=CENTERS[index]
	var local_axis:Vector3=AXES[index].normalized()
	var best:Dictionary={}
	var best_cost:=INF
	# Candidate hand roll changes the wrist target. Choose an analytic elbow
	# on its fixed-length reach circle, then derive the least-wrist-bend forearm.
	for sign_value:float in [1.0,-1.0]:
		var wanted:=axis*sign_value
		var base:=Basis(Quaternion((ref_basis*local_axis).normalized(),wanted))*ref_basis
		for i in range(24):
			var roll:=TAU*float(i)/24.0
			var hb:Basis=(Basis(wanted,roll)*base).orthonormalized()
			var target:=center-hb*local_center
			var preferred:=target-hb*rest_dir*l2
			var sol:Dictionary=review.endpoint_solution(shoulder,target,preferred,l1,l2)
			if sol.is_empty() or float(sol.residual)>.00025:continue
			var middle:Vector3=sol.middle
			var end:Vector3=sol.end
			var direction:Vector3=(end-middle).normalized()
			var fb:Basis=(Basis(Quaternion((hb*rest_dir).normalized(),direction))*hb).orthonormalized()
			var wrist:=fb.get_rotation_quaternion().angle_to(hb.get_rotation_quaternion())
			var elbow_move:=middle.distance_to(original_elbow)
			var twist:=ref_basis.get_rotation_quaternion().angle_to(fb.get_rotation_quaternion())
			if wrist>WRIST_LIMIT or elbow_move>.20 or twist>1.6:continue
			var cost:=elbow_move*5.0+wrist*.4+twist*.1
			if cost<best_cost:
				best_cost=cost
				best={"middle":middle,"target":target,"hand":hb,"forearm":fb}
	if best.is_empty():return {}
	if not review.turn_toward(upper,lower,best.middle):return {}
	var actual_elbow:Vector3=review.point_at(lower)
	if actual_elbow.distance_to(best.middle)>.0005:return {}
	skeleton.set_bone_global_pose(lower,Transform3D(best.forearm,actual_elbow))
	skeleton.force_update_all_bone_transforms()
	var pose:Transform3D=review.pose_at(hand)
	pose.basis=best.hand
	skeleton.set_bone_global_pose(hand,pose)
	for i in range(DIGITS.size()):
		var bone:int=review.ids[DIGITS[i]+"_"+side]
		var q:Quaternion=ROTATIONS[index][i]
		skeleton.set_bone_pose_rotation(bone,q.normalized())
	skeleton.force_update_all_bone_transforms()
	var hp:Transform3D=review.pose_at(hand)
	var center_error:float=(hp*local_center).distance_to(center)
	var axis_error:float=acos(clampf(absf((hp.basis*local_axis).normalized().dot(axis)),0.0,1.0))
	var actual_forearm:Transform3D=review.pose_at(lower)
	var actual_wrist:float=actual_forearm.basis.get_rotation_quaternion().angle_to(hp.basis.get_rotation_quaternion())
	if center_error>.0005 or axis_error>.004 or actual_wrist>WRIST_LIMIT:return {}
	var result:=measure(review,index,center,axis)
	if result.is_empty() or not result.ok:return {}
	result["wrist"]=actual_wrist
	result["center_error"]=center_error
	return result
