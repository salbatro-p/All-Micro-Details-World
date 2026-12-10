extends "res://tests/anfa_production_review_test.gd"
## P03 strict sampled finite-cylinder grip gate; never changes controller.
const PEN_LIMIT := -0.001
const TOUCH_LIMIT := 0.003
func signed_gap(p:Vector3,center:Vector3,axis:Vector3,radius:float,half:float) -> float:
	var v:=p-center
	var along:=v.dot(axis)
	var q:=Vector2((v-axis*along).length()-radius,absf(along)-half)
	return Vector2(maxf(q.x,0),maxf(q.y,0)).length()+minf(maxf(q.x,q.y),0)
func grip_ok(tool:String) -> bool:
	var index:=b.axe_hand if tool=="axe" else 1
	var hand:=review.imported.find_child("Hand"+("-1" if index==0 else "1"),true,false) as MeshInstance3D
	var model:Node3D=b.axe_model if tool=="axe" else b.hammer_model
	var grip:=model.get_child(1) as MeshInstance3D
	if hand==null or hand.skin==null or hand.mesh==null or grip==null or not grip.mesh is CylinderMesh: return false
	var cylinder:=grip.mesh as CylinderMesh
	var axis:=grip.global_basis.y.normalized()
	var radius:=cylinder.top_radius*grip.global_basis.x.length()
	var half:=cylinder.height*grip.global_basis.y.length()*.5
	var binds:Array[Transform3D]=[]
	for j in range(hand.skin.get_bind_count()):
		var bone:=hand.skin.get_bind_bone(j)
		if bone<0: bone=review.skeleton.find_bone(hand.skin.get_bind_name(j))
		if bone<0: return false
		binds.append(review.skeleton.get_bone_global_pose(bone)*hand.skin.get_bind_pose(j))
	var near:=0
	var minimum:=INF
	var probes:=0
	for surface in range(hand.mesh.get_surface_count()):
		var data:=hand.mesh.surface_get_arrays(surface)
		var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var bones:PackedInt32Array=data[Mesh.ARRAY_BONES]
		var weights:PackedFloat32Array=data[Mesh.ARRAY_WEIGHTS]
		if vertices.is_empty() or bones.size()!=vertices.size()*4 or weights.size()!=bones.size():return false
		var v:=PackedVector3Array()
		v.resize(vertices.size())
		for i in range(vertices.size()):
			var p:=Vector3.ZERO
			for j in range(4):
				var k:=i*4+j
				if bones[k]<0 or bones[k]>=binds.size():return false
				p+=(binds[bones[k]]*vertices[i])*weights[k]
			v[i]=review.skeleton.to_global(p)
			var gap:=signed_gap(v[i],grip.global_position,axis,radius,half)
			minimum=minf(minimum,gap)
			if absf(gap)<=TOUCH_LIMIT:near+=1
		var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		if indices.is_empty() or indices.size()%3!=0:return false
		for k in range(0,indices.size(),3):
			var x:=v[indices[k]]
			var y:=v[indices[k+1]]
			var z:=v[indices[k+2]]
			for p:Vector3 in [(x+y)*.5,(y+z)*.5,(z+x)*.5,(x+y+z)/3.0]:
				minimum=minf(minimum,signed_gap(p,grip.global_position,axis,radius,half))
				probes+=1
	print("P03 GRIP ",tool," min_m=",minimum," near=",near," probes=",probes)
	return probes>0 and near>=3 and is_finite(minimum) and minimum>=PEN_LIMIT

func motion(label:String,pace:float,grounded:bool,careful:bool,swim:bool,tool:String,side:float,frames:int) -> void:
	for avatar in [a,b]:
		avatar.cancel_harvest()
		avatar.carry(tool,side)
		if label.begins_with("Axe"):
			avatar.harvest_gesture("axe")
			avatar.axe_contact=Vector3(side*.22,1.04,-.65)
		elif label=="Hammer": avatar.harvest_gesture("hammer")
	var seen:=false
	var shown:=0
	var unchanged:=true
	var worst_foot:=0.0
	var worst_grip:=0.0
	var worst_wrist:=0.0
	var dropouts:=0
	var closed_count:=0
	var closed_ok:=true
	for tick in range(frames):
		await physics_frame
		for avatar in [a,b]:
			if swim: avatar.animate_swim(DT,pace*2.75,true)
			else: avatar.animate(DT,pace,grounded,careful)
		b.sync_production_review(DT,pace,grounded,careful,swim)
		unchanged=unchanged and parity()
		if tick>=6 and not review.displayed: dropouts+=1
		var actual_state:bool=review.playback.get_current_node()==label
		seen=seen or actual_state
		if review.displayed and actual_state:
			shown+=1
			worst_foot=maxf(worst_foot,review.foot_error)
			worst_grip=maxf(worst_grip,review.grip_error)
			worst_wrist=maxf(worst_wrist,review.wrist_angle)
			if label in ["Axe_NegX","Axe_PosX","Hammer"]:
				var index:=b.axe_hand if tool=="axe" else 1
				if review.grip_weight[index]>=.99:
					closed_count+=1
					var ok:=grip_ok(tool)
					closed_ok=closed_ok and ok
	check(unchanged,label+" authoritative transform parity")
	check(seen,label+" actual playback state")
	check(dropouts==0,label+" no fallback flicker after warmup")
	check(shown>0 and worst_foot<=Review.TOLERANCE and worst_grip<=Review.TOLERANCE and worst_wrist<=Review.WRIST_LIMIT+.03,label+" visible candidate contacts and bounded wrist")
	verify_sole_evaluator(label)
	if label in ["Axe_NegX","Axe_PosX","Hammer"]:
		check(closed_count>0 and closed_ok,label+" strict closed-grip sweep")
