extends RefCounted
## Dedicated private traversal review. No motor, collision or save authority.
const GRIP=preload("res://presentation/anfa_p03_grip_fit.gd")
const HEIGHT:=1.04
const PEN_LIMIT:=-.003
var surfaces:Array[Dictionary]=[]
var result:Dictionary={}
func bind(review:Node3D)->bool:
	surfaces.clear()
	var rig:Skeleton3D=review.skeleton
	for node in review.imported.find_children("*","MeshInstance3D",true,false):
		var mesh:=node as MeshInstance3D
		if mesh.mesh==null or mesh.skin==null:return false
		var skin:Skin=mesh.skin
		var strain:bool=String(mesh.name).begins_with("Trouser") or String(mesh.name).begins_with("Sleeve") or String(mesh.name).begins_with("Cuff")
		for s in range(mesh.mesh.get_surface_count()):
			var data:=mesh.mesh.surface_get_arrays(s)
			var v:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
			var weights:PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
			var bones:PackedInt32Array=data[Mesh.ARRAY_BONES]
			var triangles:PackedInt32Array=data[Mesh.ARRAY_INDEX]
			if v.is_empty() or weights.size()!=v.size()*4 or bones.size()!=weights.size():return false
			var palette:Dictionary={}
			for k in range(bones.size()):
				if weights[k]<=0.0:continue
				var i:=bones[k]
				if i<0 or i>=skin.get_bind_count():return false
				if palette.has(i):continue
				var bone:=skin.get_bind_bone(i)
				if bone<0:bone=rig.find_bone(skin.get_bind_name(i))
				if bone<0:return false
				palette[i]={"bone":bone,"rest":skin.get_bind_pose(i)}
			if strain and (triangles.is_empty() or triangles.size()%3!=0):return false
			surfaces.append({"name":String(mesh.name),"vertices":v,"weights":weights,"bones":bones,"palette":palette,"triangles":triangles,"strain":strain})
	return not surfaces.is_empty()

func evaluate(review:Node3D,body:CharacterBody3D,mode:String)->bool:
	var rig:Skeleton3D=review.skeleton
	var low:=INF
	var high:=-INF
	var compression:=0
	var stretch:=0
	var count:=0
	for row:Dictionary in surfaces:
		var palette:Dictionary={}
		for binding:int in row.palette:
			var b:Dictionary=row.palette[binding]
			palette[binding]=rig.get_bone_global_pose(b.bone)*b.rest
		var v:PackedVector3Array=row.vertices
		var moved:=PackedVector3Array()
		moved.resize(v.size())
		for i in range(v.size()):
			var point:=Vector3.ZERO
			for j in range(4):
				var k:=i*4+j
				if row.weights[k]>0.0:
					var transform:Transform3D=palette[row.bones[k]]
					point+=(transform*v[i])*row.weights[k]
			if not point.is_finite():return false
			moved[i]=body.to_local(rig.to_global(point))
			low=minf(low,moved[i].y)
			high=maxf(high,moved[i].y)
			count+=1
		if not row.strain:continue
		var tris:PackedInt32Array=row.triangles
		for k in range(0,tris.size(),3):
			var a:=tris[k]
			var b:=tris[k+1]
			var c:=tris[k+2]
			if mini(a,mini(b,c))<0 or maxi(a,maxi(b,c))>=v.size():return false
			var area0:float=(v[b]-v[a]).cross(v[c]-v[a]).length()
			var area:float=(moved[b]-moved[a]).cross(moved[c]-moved[a]).length()
			if area0>1e-12 and area/area0<.10:compression+=1
			for edge:Vector2i in [Vector2i(a,b),Vector2i(b,c),Vector2i(c,a)]:
				var length:float=v[edge.x].distance_to(v[edge.y])
				if length>1e-8 and moved[edge.x].distance_to(moved[edge.y])/length>2.0:stretch+=1
	result={"mode":mode,"vertices":count,"min_y":low,"max_y":high,"compression":compression,"stretch":stretch}
	if count==0 or compression>0 or stretch>0:return false
	# Height bound relative to body origin; this is not full environment collision.
	if mode=="duck" and (high>HEIGHT or low<PEN_LIMIT):return false
	if mode=="exhaustion" and (high>1.80 or low<PEN_LIMIT):return false
	return true

func floor_fit(review:Node3D,avatar:Node3D,body:CharacterBody3D,fraction:float)->bool:
	var rig:Skeleton3D=review.skeleton
	var inv:=rig.global_transform.affine_inverse()
	var id:int=review.ids["Pelvis"]
	var p:Transform3D=review.pose_at(id)
	p.origin.y=lerpf(.90,.443,fraction)
	p.basis=Basis(Vector3.RIGHT,deg_to_rad(-65.0*fraction))
	rig.set_bone_global_pose(id,p)
	rig.force_update_all_bone_transforms()
	for i in range(2):
		var side:="NegX" if i==0 else "PosX"
		var boot:Node3D=avatar.boots[i]
		var ground:=PhysicsRayQueryParameters3D.create(boot.global_position+Vector3.UP*.5,boot.global_position-Vector3.UP*.6,body.collision_mask,[body.get_rid()])
		var hit:=body.get_world_3d().direct_space_state.intersect_ray(ground)
		if hit.is_empty() or hit.normal.y<.64:return false
		var normal:Vector3=hit.normal
		var point:Vector3=hit.position
		var target:Vector3=inv*(point+normal*.133)
		var pole:Vector3=inv*(avatar.legs[i].global_position-avatar.global_basis.z*.6)
		var basis_value:Basis=(inv.basis*boot.global_basis).orthonormalized()
		var a:int=review.ids["Thigh_"+side]
		var b:int=review.ids["Shin_"+side]
		var c:int=review.ids["Foot_"+side]
		rig.reset_bone_pose(review.ids["Toe_"+side])
		for n in range(4):
			if review.solve_limb(a,b,c,target,pole,basis_value)>.010:return false
			var low:Vector3=review.lowest_sole(i,point,normal)
			if not low.is_finite():return false
			var gap:float=(low-point).dot(normal)
			if gap>=PEN_LIMIT and gap<=.010:break
			target+=inv.basis*normal*clampf(.003-gap,-.12,.12)
		var final_gap:float=(review.lowest_sole(i,point,normal)-point).dot(normal)
		if not is_finite(final_gap) or final_gap<PEN_LIMIT or final_gap>.010:return false
	return true

func ledge_fit(review:Node3D,avatar:Node3D,body:CharacterBody3D,holds:Array)->bool:
	if holds.size()!=2:return false
	var rig:Skeleton3D=review.skeleton
	var inv:=rig.global_transform.affine_inverse()
	for i in range(2):
		var hold:Dictionary=holds[i]
		var object:Variant=hold.get("collider")
		if not is_instance_valid(object) or not object.is_in_group("wild_mantle"):return false
		var point:Vector3=hold.point
		var normal:Vector3=hold.normal
		var ray:=PhysicsRayQueryParameters3D.create(point+normal*.12,point-normal*.12,body.collision_mask,[body.get_rid()])
		var hit:=body.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() or hit.collider!=object or Vector3(hit.position).distance_to(point)>.012:return false
		var side:="NegX" if i==0 else "PosX"
		var forward:Vector3=(-avatar.global_basis.z).slide(normal).normalized()
		var basis_value:Basis=review.climb_ik.contact_basis(review,side,i,normal,forward,true)
		if absf(basis_value.determinant()-1.0)>.01:return false
		var a:int=review.ids["UpperArm_"+side]
		var b:int=review.ids["Forearm_"+side]
		var c:int=review.ids["Hand_"+side]
		for digit in GRIP.DIGITS:rig.reset_bone_pose(review.ids[digit+"_"+side])
		rig.force_update_all_bone_transforms()
		var target:Vector3=inv*(point+normal*.05)
		var pole:Vector3=inv*(avatar.arms[i].global_position+normal*.25+avatar.global_basis.z*.15)
		for n in range(4):
			if review.solve_limb(a,b,c,target,pole,basis_value)>.010:return false
			var patch:Dictionary=review.climb_ik.measure_patch(review,i,point,normal)
			if patch.is_empty():return false
			var center:Vector3=patch.center
			target+=inv.basis*((point+normal*.004-center).limit_length(.13))
		var last:Dictionary=review.climb_ik.measure_patch(review,i,point,normal)
		if last.is_empty():return false
		if float(last.minimum)<PEN_LIMIT or float(last.minimum)>.012 or (Vector3(last.center)-point).slide(normal).length()>.04:return false
		var angle:float=review.pose_at(b).basis.get_rotation_quaternion().angle_to(review.pose_at(c).basis.get_rotation_quaternion())
		if angle>1.20:return false
	return true

func solve(review:Node3D,avatar:Node3D,context:Dictionary,mode:String)->bool:
	result={"mode":mode,"reason":"contact fit rejected"}
	var body:=avatar.get_parent() as CharacterBody3D
	if body==null or surfaces.is_empty():return false
	if mode=="duck":
		if not floor_fit(review,avatar,body,1.0):return false
	elif mode=="exhaustion":
		if not floor_fit(review,avatar,body,float(context.get("exhaustion_fraction",1.0))):return false
	elif mode=="mantle":
		if str(context.get("mantle",""))!="MantleOver":
			if not ledge_fit(review,avatar,body,context.get("mantle_holds",[])):return false
	else:return false
	return evaluate(review,body,mode)
