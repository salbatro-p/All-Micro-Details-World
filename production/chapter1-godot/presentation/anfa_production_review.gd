extends Node3D
## Private owner preview; never owns physics, damage, input or saves.
const LocalAsset=preload("res://presentation/anfa_p03_local_asset.gd")
const GripFit=preload("res://presentation/anfa_p03_grip_fit.gd")
const P04=preload("res://presentation/anfa_p04_motion.gd")
const ClimbIK=preload("res://presentation/anfa_p04_climb_ik.gd")
const TraversalIK=preload("res://presentation/anfa_p04_traversal_ik.gd")
var traversal_ik:=TraversalIK.new()
var traversal_bound:=false
var climb_ik:=ClimbIK.new()
var climb_bound:=false
var last_climb_phase:float=-1.0
var p04:=P04.new()
var p04_states:Array[String]=[]
const EXPECTED_SHA="cc04807b8f5510e12af8b61355804a315a98d8aa02eef3f10cc965dcc721e985"
const EXPECTED_BYTES=7026076
const P03_SHA="19c2533c6a3578f5e4a63ca588951a5241e54cbb5ab9c8f15125dd27982ab906"
const P03_BYTES=20501572
const P03_FLAG="--anfa-p03-owner-preview"
const P03_LOCOMOTION_FLAG="--anfa-p03-locomotion-only"
const CLIPS:Array[String]=["Idle","Walk","Run","Sneak","WalkToRun","JumpLand","Swim","Axe_NegX","Axe_PosX","Hammer"]
const LOOPS:Array[String]=["Idle","Walk","Run","Sneak","Swim"]
const TOLERANCE:=0.010
const WRIST_LIMIT:=0.21 # 12 degrees from the solved forearm; private tool grip only.
const SOLE_DELTA:=0.056 # v0.7 rest sole-to-ankle .130m minus stand-in .074m
const ReviewTools=preload("res://presentation/anfa_review_tools.gd")
var imported:Node3D
var skeleton:Skeleton3D
var player:AnimationPlayer
var tree:AnimationTree
var playback:AnimationNodeStateMachinePlayback
var original_meshes:Array[MeshInstance3D]=[]
var original_visibility:Array[bool]=[]
var ids:Dictionary={}
var current:=""
var reason:="not loaded"
var displayed:=false
var valid_frames:=0
var transition_left:=0.0
var foot_error:=0.0
var grip_error:=0.0
var sole_surfaces:Array[Dictionary]=[]
var loaded:=false
var tool_art:Array[Dictionary]=[]
var grip_weight:Array[float]=[0.0,0.0]
var wrist_angle:=0.0

static func p03_requested() -> bool:
	if P03_FLAG in OS.get_cmdline_user_args(): return true
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--anfa-review-asset=") or arg.begins_with("--anfa-review-test-asset="):return false
	return not LocalAsset.resolve().is_empty()

static func direct_preview() -> bool:
	return p03_requested() and P03_FLAG not in OS.get_cmdline_user_args()

static func authorized() -> bool:
	if p03_requested(): return true
	var project:String=ProjectSettings.get_setting("application/config/name","")
	return project.begins_with("WILDHAVEN-ANFA-REVIEW-") or ("--qa-fresh" in OS.get_cmdline_user_args() and "--anfa-review-test" in OS.get_cmdline_user_args())

static func asset_argument() -> String:
	if not authorized(): return ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--anfa-review-asset="):
			return arg.trim_prefix("--anfa-review-asset=")
	return LocalAsset.resolve() if direct_preview() else ""

func build(avatar:Node3D,path:String) -> bool:
	if not authorized(): return reject("private isolated review required")
	if path.is_empty() or not path.is_absolute_path() or path.get_extension().to_lower()!="glb":
		return reject("explicit absolute GLB path required")
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null: return reject("asset unavailable")
	var expected_size:=P03_BYTES if p03_requested() else EXPECTED_BYTES
	var expected_hash:=P03_SHA if p03_requested() else EXPECTED_SHA
	if file.get_length()!=expected_size:
		file.close()
		return reject("unexpected asset size")
	var bytes:=file.get_buffer(expected_size)
	file.close()
	var hash:=HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256)!=OK or hash.update(bytes)!=OK:
		return reject("hash error")
	if hash.finish().hex_encode()!=expected_hash: return reject("asset digest mismatch")
	var document:=GLTFDocument.new()
	var state:=GLTFState.new()
	if document.append_from_buffer(bytes,"",state)!=OK: return reject("glTF import failed")
	var scene:=document.generate_scene(state,60.0,false,false)
	if not scene is Node3D:
		if is_instance_valid(scene): scene.free()
		return reject("unexpected scene root")
	imported=scene as Node3D
	imported.hide()
	add_child(imported)
	var rigs:=imported.find_children("*","Skeleton3D",true,false)
	var players:=imported.find_children("*","AnimationPlayer",true,false)
	if rigs.size()!=1 or players.size()!=1: return reject("unexpected rig/player count")
	skeleton=rigs[0] as Skeleton3D
	player=players[0] as AnimationPlayer
	if skeleton.get_bone_count()!=61: return reject("unexpected bone count")
	var meshes:=imported.find_children("*","MeshInstance3D",true,false)
	if meshes.size()!=65: return reject("unexpected mesh count")
	for mesh in meshes:
		if (mesh as MeshInstance3D).skin==null: return reject("unskinned imported mesh")
	for side in ["-1","1"]:
		var sole:=imported.find_child("Sole"+side,true,false) as MeshInstance3D
		if sole==null: return reject("missing sole surface")
		var arrays:=sole.mesh.surface_get_arrays(0)
		var active:Dictionary={}
		for influence in range(arrays[Mesh.ARRAY_WEIGHTS].size()):
			if arrays[Mesh.ARRAY_WEIGHTS][influence]<=0.0: continue
			var binding:int=arrays[Mesh.ARRAY_BONES][influence]
			if active.has(binding): continue
			var bone:=sole.skin.get_bind_bone(binding)
			if bone<0: bone=skeleton.find_bone(sole.skin.get_bind_name(binding))
			if bone<0: return reject("unresolved sole binding")
			active[binding]={"bone":bone,"rest":sole.skin.get_bind_pose(binding)}
		sole_surfaces.append({"skin":sole.skin,"vertices":arrays[Mesh.ARRAY_VERTEX],"bones":arrays[Mesh.ARRAY_BONES],"weights":arrays[Mesh.ARRAY_WEIGHTS],"active":active})
	for i in range(skeleton.get_bone_count()):
		ids[String(skeleton.get_bone_name(i))]=i
	# The exact v0.7 file has mesh nodes and joints both named Head/Neck.
	# Godot 4.7.2 uniquifies the joints during glTF import, including tracks.
	# Resolve only these verified aliases; never rename bones after import.
	for bone_name in ["Head","Neck"]:
		if not ids.has(bone_name) and ids.has(bone_name+"_2"):
			ids[bone_name]=ids[bone_name+"_2"]
	for name_value in ["Root","Pelvis","Chest","Head"]:
		if not ids.has(name_value): return reject("missing "+name_value)
	for side in ["NegX","PosX"]:
		for part in ["Clavicle","UpperArm","Forearm","Hand","Thigh","Shin","Foot","Toe"]:
			if not ids.has(part+"_"+side): return reject("missing joint "+part+"_"+side)
		for digit in ["Index","Middle","Ring","Little","Thumb"]:
			for joint in range(1,4):
				if not ids.has(digit+str(joint)+"_"+side): return reject("missing finger joint")
		for chain in [["UpperArm","Forearm","Hand"],["Thigh","Shin","Foot"]]:
			var a:int=ids[chain[0]+"_"+side]
			var b:int=ids[chain[1]+"_"+side]
			var c:int=ids[chain[2]+"_"+side]
			if skeleton.get_bone_parent(b)!=a or skeleton.get_bone_parent(c)!=b:
				return reject("invalid limb hierarchy")
			var l1:=skeleton.get_bone_rest(b).origin.length()
			var l2:=skeleton.get_bone_rest(c).origin.length()
			var expected:=Vector2(.315,.345) if chain[0]=="UpperArm" else Vector2(.390,.350)
			if Vector2(l1,l2).distance_to(expected)>.002: return reject("unexpected limb lengths")
	# Fail closed if the importer introduces an uncalibrated coordinate transform.
	var local_rig:=avatar.global_transform.affine_inverse()*skeleton.global_transform
	if not local_rig.origin.is_equal_approx(Vector3.ZERO) or not local_rig.basis.is_equal_approx(Basis.IDENTITY):
		return reject("unrecognized import axes")
	for clip in CLIPS:
		if not player.has_animation(clip): return reject("missing clip "+clip)
		var anim:=player.get_animation(clip)
		if anim.length<=0.0: return reject("empty clip "+clip)
		anim.loop_mode=Animation.LOOP_LINEAR if clip in LOOPS else Animation.LOOP_NONE
	# Same parent/root path as imported AnimationPlayer keeps imported tracks valid.
	player.stop()
	var graph:=AnimationNodeStateMachine.new()
	for i in range(CLIPS.size()):
		var node:=AnimationNodeAnimation.new()
		node.animation=CLIPS[i]
		graph.add_node(CLIPS[i],node,Vector2(float(i%5)*170.0,float(i/5)*100.0))
	var graph_states:Array[String]=CLIPS.duplicate()
	if p03_requested():
		p04_states=P04.install(player,graph,skeleton,ids)
		graph_states.append_array(p04_states)
		climb_bound=climb_ik.bind(self)
		if "--p04-traversal-review" in OS.get_cmdline_user_args():traversal_bound=traversal_ik.bind(self)
	for source in graph_states:
		for destination in graph_states:
			if source==destination: continue
			var edge:=AnimationNodeStateMachineTransition.new()
			edge.advance_mode=AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
			edge.xfade_time=.12
			graph.add_transition(source,destination,edge)
	tree=AnimationTree.new()
	tree.name="AnfaReviewAnimationTree"
	player.get_parent().add_child(tree)
	tree.root_node=player.root_node
	tree.anim_player=tree.get_path_to(player)
	tree.tree_root=graph
	tree.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	tree.active=true
	playback=tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback==null: return reject("state machine unavailable")
	playback.start("Idle")
	current="Idle"
	tree.advance(0.0)
	# Only old render meshes; tools and their hierarchy stay authoritative.
	for item in avatar.find_children("*","MeshInstance3D",true,false):
		var mesh:=item as MeshInstance3D
		if is_ancestor_of(mesh) or avatar.axe_model.is_ancestor_of(mesh) or avatar.hammer_model.is_ancestor_of(mesh): continue
		original_meshes.append(mesh)
		original_visibility.append(mesh.visible)
	if original_meshes.is_empty(): return reject("no fallback mesh")
	tool_art=ReviewTools.setup(avatar)
	loaded=true
	reason="loaded; waiting for valid contacts"
	return true

func reject(why:String) -> bool:
	reason=why
	show_candidate(false)
	return false

func show_candidate(active:bool) -> void:
	if is_instance_valid(imported): imported.visible=active
	if displayed==active: return
	ReviewTools.show(tool_art,active)
	for i in range(original_meshes.size()):
		if is_instance_valid(original_meshes[i]):
			original_meshes[i].visible=false if active else original_visibility[i]
	displayed=active

func suspend(why:String) -> void:
	valid_frames=0
	if displayed or reason!=why:
		print("ANFA VISUAL fallback: ",why)
	reason=why
	show_candidate(false)

static func choose_state(pace:float,grounded:bool,careful:bool,swimming:bool,tool:String,swinging:bool,side:int,landing:bool,previous:String) -> String:
	if swimming: return "Swim"
	if not grounded or landing: return "JumpLand"
	if swinging and tool=="axe": return "Axe_NegX" if side==0 else "Axe_PosX"
	if swinging and tool=="hammer": return "Hammer"
	if pace<(.045 if previous=="Idle" else .025): return "Idle"
	if careful: return "Sneak"
	if pace>(.62 if previous in ["Run","WalkToRun"] else .72): return "Run"
	return "Walk"

static func endpoint_solution(origin:Vector3,target:Vector3,pole:Vector3,l1:float,l2:float) -> Dictionary:
	var reach:=target-origin
	var dist:=reach.length()
	if dist<.000001 or l1<=0.0 or l2<=0.0: return {}
	var axis:=reach/dist
	var bend:=pole-origin
	bend-=axis*bend.dot(axis)
	if bend.length_squared()<.000001:
		bend=Vector3.FORWARD-axis*Vector3.FORWARD.dot(axis)
	if bend.length_squared()<.000001:
		bend=Vector3.RIGHT-axis*Vector3.RIGHT.dot(axis)
	bend=bend.normalized()
	var distance:=clampf(dist,absf(l1-l2)+.0005,l1+l2-.0005)
	var along:=(l1*l1-l2*l2+distance*distance)/(2.0*distance)
	var height:=sqrt(maxf(0.0,l1*l1-along*along))
	return {"middle":origin+axis*along+bend*height,"end":origin+axis*distance,"residual":absf(dist-distance)}

func pose_at(id:int) -> Transform3D:
	return skeleton.get_bone_global_pose(id)

func point_at(id:int) -> Vector3:
	return pose_at(id).origin

func turn_toward(id:int,child:int,target:Vector3) -> bool:
	var old:=pose_at(id)
	var from_dir:=point_at(child)-old.origin
	var to_dir:=target-old.origin
	if from_dir.length_squared()<.00000001 or to_dir.length_squared()<.00000001: return false
	old.basis=(Basis(Quaternion(from_dir.normalized(),to_dir.normalized()))*old.basis).orthonormalized()
	skeleton.set_bone_global_pose(id,old)
	skeleton.force_update_all_bone_transforms()
	return true

func solve_limb(a:int,b:int,c:int,target:Vector3,pole:Vector3,end_basis:Basis) -> float:
	var l1:=skeleton.get_bone_rest(b).origin.length()
	var l2:=skeleton.get_bone_rest(c).origin.length()
	var result:=endpoint_solution(point_at(a),target,pole,l1,l2)
	if result.is_empty(): return INF
	if not turn_toward(a,b,result["middle"]): return INF
	if not turn_toward(b,c,result["end"]): return INF
	var end_pose:=pose_at(c)
	end_pose.basis=end_basis.orthonormalized()
	skeleton.set_bone_global_pose(c,end_pose)
	skeleton.force_update_all_bone_transforms()
	return point_at(c).distance_to(target)

func lowest_sole(i:int,origin:Vector3=Vector3.ZERO,normal:Vector3=Vector3.UP) -> Vector3:
	var surface:Dictionary=sole_surfaces[i]
	var skin:Skin=surface.skin
	var palette:Array[Transform3D]=[]
	palette.resize(skin.get_bind_count())
	# A sole uses only a small subset of this 61-joint skin. Keep the exact
	# weighted vertices; avoid rebuilding unrelated bindings on every IK iteration.
	for binding:int in surface.active:
		var item:Dictionary=surface.active[binding]
		palette[binding]=pose_at(item.bone)*item.rest
	var world:=skeleton.global_transform
	var lowest:=Vector3(0,INF,0)
	var clearance:=INF
	for v in range(surface.vertices.size()):
		var point:=Vector3.ZERO
		for j in range(4):
			var index:=v*4+j
			if surface.weights[index]<=0.0: continue
			point+=(palette[surface.bones[index]]*surface.vertices[v])*surface.weights[index]
		point=world*point
		var gap:float=(point-origin).dot(normal)
		if gap<clearance:
			clearance=gap
			lowest=point
	return lowest

func close_fingers(side:String,weight:float) -> void:
	var sign_side:=-1.0 if side=="NegX" else 1.0
	var hand_axis:=skeleton.get_bone_rest(ids["Hand_"+side]).origin.normalized()
	var curl_axis:=hand_axis.cross(Vector3.BACK).normalized()
	for digit in ["Index","Middle","Ring","Little","Thumb"]:
		for joint in range(1,4):
			var id:int=ids[digit+str(joint)+"_"+side]
			var degrees:float=[35.0,55.0,35.0][joint-1]*(.45 if digit=="Thumb" else 1.0)
			var goal:=Quaternion(curl_axis,deg_to_rad(degrees)*sign_side)
			skeleton.set_bone_pose_rotation(id,skeleton.get_bone_pose_rotation(id).slerp(goal,weight))
	skeleton.force_update_all_bone_transforms()

func step(avatar:Node3D,delta:float,pace:float,grounded:bool,careful:bool,swimming:bool,unsupported:bool) -> void:
	if not loaded: return
	var climbing_context:=p04.active and bool(p04.context.get("climbing",false))
	# Moving mesh garment audit rejected this candidate. Native review only.
	var climbing:=climbing_context and "--p04-climb-review" in OS.get_cmdline_user_args() and climb_bound and "P04_ClimbUp" in p04_states
	if not climbing:
		climb_ik.reset()
		last_climb_phase=-1.0
	var mode:="exhaustion" if not str(p04.context.get("exhaustion","")).is_empty() else ("mantle" if not str(p04.context.get("mantle","")).is_empty() else ("duck" if bool(p04.context.get("ducked",false)) else ""))
	var traversal:=p04.active and traversal_bound and not mode.is_empty() and "--p04-traversal-review" in OS.get_cmdline_user_args()
	if unsupported and not climbing and not traversal:
		suspend("mountain visual pending garment correction" if climbing_context else "traversal visual pending native garment/contact acceptance")
		return
	var dt:=clampf(delta,0.0,.1)
	var active_tool:String=avatar.swinging_tool if avatar.harvest_motion>0.0 else avatar.carried_tool
	if not climbing and not traversal and p03_requested() and P03_LOCOMOTION_FLAG in OS.get_cmdline_user_args() and not active_tool.is_empty():
		grip_weight=[0.0,0.0]
		suspend("P03 locomotion-only: equipped tool uses shipped avatar")
		return
	var next:=choose_state(pace,grounded,careful,swimming,active_tool,avatar.harvest_motion>0.0,avatar.axe_hand,avatar.landing>.035,current)
	if p04.active and not p04_states.is_empty():
		var state_value:=p04.select(dt,pace,grounded,careful,swimming,avatar.harvest_motion>0.0,avatar.rotation.y)
		if not state_value.is_empty() and (state_value in p04_states or state_value in CLIPS):next=state_value
		if next=="P04Locomotion":tree.set("parameters/P04Locomotion/blend_position",clampf(pace,0.0,1.0))
	else:
		if next=="Run" and current=="Walk":
			transition_left=2.0
		if next=="Run" and transition_left>0.0:
			next="WalkToRun"
			transition_left=maxf(0.0,transition_left-dt)
		elif next!="Run":
			transition_left=0.0
	var action:=next.begins_with("Axe_") or next=="Hammer"
	var state_changed:=next!=current
	if state_changed:
		if action or next=="JumpLand" or (next.begins_with("P04_") and not next in ["P04_IdleBreath","P04_IdleLook","P04_Fatigue","P04_Uphill","P04_Downhill","P04_Dive","P04_Fall"]):
			playback.start(next,true)
			tree.advance(0.0)
		else: playback.travel(next)
		current=next
	# Manual evaluation first; contact correction afterwards. Root motion never drives the player.
	skeleton.reset_bone_poses()
	var advance_time:=dt
	if climbing and next in ["P04_ClimbUp","P04_ClimbDown","P04_ClimbTraverse"]:
		var phase:float=float(p04.context.get("climb_phase",0.0))
		var clip:Animation=player.get_animation("P04/"+next.trim_prefix("P04_"))
		if state_changed or last_climb_phase<0.0:advance_time=phase/TAU*clip.length
		else:advance_time=fposmod(phase-last_climb_phase,TAU)/TAU*clip.length
		last_climb_phase=phase
	if traversal and mode=="exhaustion" and next in ["P04_Collapse","P04_RecoverRise"]:
		var clip:Animation=player.get_animation("P04/"+next.trim_prefix("P04_"))
		var desired_time:float=clampf(float(p04.context.get("exhaustion_clip_phase",0.0)),0.0,1.0)*clip.length
		advance_time=maxf(0.0,desired_time-playback.get_current_play_position())
	if next=="P04Locomotion":advance_time=dt*lerpf(.75,1.15,clampf(pace,0.0,1.0))
	if action:
		var elapsed:float=avatar.SWING_LENGTH-avatar.harvest_motion
		var duration:float=player.get_animation(next).length
		advance_time=maxf(0.0,elapsed*duration/avatar.SWING_LENGTH-playback.get_current_play_position())
	tree.advance(advance_time)
	var root_id:int=ids["Root"]
	# Existing Anfa node already pitches during swimming. Suppress baked root pitch/translation.
	skeleton.reset_bone_pose(root_id)
	skeleton.force_update_all_bone_transforms()
	var inverse:=skeleton.global_transform.affine_inverse()
	foot_error=0.0
	grip_error=0.0
	wrist_angle=0.0
	if traversal:
		grip_weight=[0.0,0.0]
		if not traversal_ik.solve(self,avatar,p04.context,mode):
			suspend("P04 traversal rejected: "+str(traversal_ik.result))
			return
		valid_frames+=1
		if valid_frames>=6:
			reason="private traversal contact/strain candidate"
			show_candidate(true)
		return
	if climbing:
		grip_weight=[0.0,0.0]
		if not climb_ik.solve(self,avatar,p04.context):
			suspend("mountain IK rejected: "+str(climb_ik.last_result))
			return
		valid_frames+=1
		if valid_frames>=6:
			reason="mountain four-limb contact candidate"
			show_candidate(true)
		return
	if not swimming and grounded:
		# Standing on a slope can leave the source ankle above its local floor.
		# Permit a small visual-only downward fit at rest, never during the gait.
		var planted_rest:=pace<.045 and grounded
		var plant_lower:=-.03 if planted_rest else 0.0
		# Match the existing solver's ankle-plus-sole proxy, not a new terrain query.
		var pelvis_id:int=ids["Pelvis"]
		var left:int=ids["Thigh_NegX"]
		var right:int=ids["Thigh_PosX"]
		var hip_y:float=(inverse*avatar.legs[0].global_position).y*.5+(inverse*avatar.legs[1].global_position).y*.5
		var desired_y:=hip_y-.090+SOLE_DELTA
		var actual_y:float=(point_at(left).y+point_at(right).y)*.5
		# Lower the visual pelvis only as needed for both fixed-length chains.
		for i in range(2):
			var suffix:="NegX" if i==0 else "PosX"
			var hip_point:=point_at(ids["Thigh_"+suffix])
			var shoe:Node3D=avatar.boots[i]
			var ankle:Vector3=inverse*shoe.to_global(Vector3.UP*SOLE_DELTA)
			var horizontal:=Vector2(hip_point.x-ankle.x,hip_point.z-ankle.z).length()
			var reach_cap:=skeleton.get_bone_rest(ids["Shin_"+suffix]).origin.length()+skeleton.get_bone_rest(ids["Foot_"+suffix]).origin.length()-.003
			var max_y:=ankle.y+plant_lower+sqrt(maxf(0.0,reach_cap*reach_cap-horizontal*horizontal))
			desired_y=minf(desired_y,max_y-(hip_point.y-actual_y))
		var pelvis:=pose_at(pelvis_id)
		pelvis.origin.y+=clampf(desired_y-actual_y,-.12,.12)
		skeleton.set_bone_global_pose(pelvis_id,pelvis)
		skeleton.force_update_all_bone_transforms()
		for i in range(2):
			var side:="NegX" if i==0 else "PosX"
			var boot:Node3D=avatar.boots[i]
			var target:Vector3=inverse*boot.to_global(Vector3.UP*SOLE_DELTA)
			var pole:Vector3=inverse*avatar.knees[i].global_position
			var basis_value:=inverse.basis*boot.global_basis
			var thigh:int=ids["Thigh_"+side]
			var shin:int=ids["Shin_"+side]
			var foot:int=ids["Foot_"+side]
			foot_error=maxf(foot_error,solve_limb(thigh,shin,foot,target,pole,basis_value))
			skeleton.reset_bone_pose(ids["Toe_"+side])
			# Native v0.7 review found up to 67mm of sole penetration despite
			# sub-mm ankle proxy error. Correct the actual weighted sole, bounded
			# to 80mm, without changing the authoritative boot or terrain.
			var correction:=0.0
			# Keep the source ankle's floor plane stable through refinement;
			# re-querying under a changing lowest vertex can jump between faces.
			var probe:=boot.global_position
			var ray:=PhysicsRayQueryParameters3D.create(probe+Vector3.UP*.45,probe-Vector3.UP*.55,1)
			var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty() or hit.normal.y<.45:
				if p03_requested() and planted_rest:
					suspend("planted foot has no verified supporting floor")
					return
				continue
			if planted_rest:
				# At a triangle seam, the ankle's tangent plane can sit 22mm
				# above the actual shoe footprint. Sample under the sole once,
				# then keep that plane stable throughout refinement.
				var support:=lowest_sole(i,hit.position,hit.normal)
				var support_ray:=PhysicsRayQueryParameters3D.create(support+Vector3.UP*.45,support-Vector3.UP*.55,1)
				var footprint:=get_world_3d().direct_space_state.intersect_ray(support_ray)
				if not footprint.is_empty() and footprint.normal.y>=.45: hit=footprint
			for iteration in range(4):
				var lowest:=lowest_sole(i,hit.position,hit.normal)
				var gap:float=(lowest-hit.position).dot(hit.normal)
				# Preserve swing clearance; planted rest permits up to 30mm down.
				# Signed refinement also removes an earlier upward overshoot.
				var needed:float=(.003-gap)*.8/hit.normal.y
				if absf(needed)<.001: break
				var step_y:=clampf(correction+needed,plant_lower,.08)-correction
				if absf(step_y)<.0001: break
				correction+=step_y
				target+=inverse.basis*Vector3.UP*step_y
				foot_error=maxf(foot_error,solve_limb(thigh,shin,foot,target,pole,basis_value))
			# P03: require actual final sole clearance, not only ankle proxy.
			if p03_requested():
				var final_gap:float=(lowest_sole(i,hit.position,hit.normal)-hit.position).dot(hit.normal)
				if not is_finite(final_gap) or final_gap<-.003 or (planted_rest and final_gap>.010):
					suspend("actual sole clearance outside limits")
					return
	if not swimming:
		var tool:Node3D=null
		var hand_index:=1
		if avatar.axe_model.visible:
			tool=avatar.axe_model
			hand_index=avatar.axe_hand
		elif avatar.hammer_model.visible:
			tool=avatar.hammer_model
		if is_instance_valid(tool) and p03_requested():
			var calibrated:=GripFit.solve(self,avatar,tool,hand_index)
			if calibrated.is_empty():
				grip_weight=[0.0,0.0]
				suspend("calibrated grip: wrist/reach or exact sampled contact failed")
				return
			grip_error=float(calibrated.center_error)
			wrist_angle=float(calibrated.wrist)
			grip_weight=[1.0 if hand_index==0 else 0.0,1.0 if hand_index==1 else 0.0]
		elif is_instance_valid(tool):
			var side:="NegX" if hand_index==0 else "PosX"
			var sign_side:=-1.0 if hand_index==0 else 1.0
			var clav_id:int=ids["Clavicle_"+side]
			var shoulder_target:Vector3=inverse*avatar.arms[hand_index].global_position
			var clav:=pose_at(clav_id)
			# Translate the visual clavicle within a bounded review allowance; no limb scaling.
			clav.origin+=(shoulder_target-point_at(ids["UpperArm_"+side])).limit_length(.09)
			skeleton.set_bone_global_pose(clav_id,clav)
			skeleton.force_update_all_bone_transforms()
			var palm:=Vector3(sign_side*.023,-.042,0.0) # provisional proxy, not finger/handle contact
			var forearm:Node3D=avatar.forearms[hand_index]
			var hand_basis:Basis=(inverse.basis*forearm.global_basis*Basis(Quaternion(palm.normalized(),Vector3.DOWN))).orthonormalized()
			var handle:Vector3=inverse*tool.global_position
			var pole:Vector3=inverse*forearm.global_position
			var upper:int=ids["UpperArm_"+side]
			var lower:int=ids["Forearm_"+side]
			var hand:int=ids["Hand_"+side]
			var wanted_basis:=hand_basis
			var residual:=0.0
			# Fit the palm and the wrist together; forcing the source orientation
			# independently of the solved forearm produced a visibly bent wrist.
			for iteration in range(4):
				var target:=handle-hand_basis*palm
				residual=solve_limb(upper,lower,hand,target,pole,hand_basis)
				var straight:=pose_at(lower).basis.get_rotation_quaternion()
				var wanted:=wanted_basis.get_rotation_quaternion()
				var angle:=straight.angle_to(wanted)
				if iteration<3:
					hand_basis=Basis(straight.slerp(wanted,minf(1.0,WRIST_LIMIT/maxf(angle,.00001))))
			wrist_angle=pose_at(lower).basis.get_rotation_quaternion().angle_to(pose_at(hand).basis.get_rotation_quaternion())
			var actual:=pose_at(ids["Hand_"+side])*palm
			grip_error=maxf(residual,actual.distance_to(handle))
		if not p03_requested():
			for i in range(2):
				grip_weight[i]=move_toward(grip_weight[i],1.0 if is_instance_valid(tool) and i==hand_index else 0.0,dt*9.0)
				if grip_weight[i]>0.0: close_fingers("NegX" if i==0 else "PosX",grip_weight[i])
		elif not is_instance_valid(tool):
			grip_weight=[0.0,0.0]
	if not is_finite(foot_error) or not is_finite(grip_error) or maxf(foot_error,grip_error)>TOLERANCE:
		suspend("contact proxy exceeds 10mm")
		return
	valid_frames+=1
	if valid_frames>=6:
		if not displayed: print("ANFA VISUAL: P03 visible" if p03_requested() else "ANFA VISUAL: v0.7 visible")
		reason="private preview; pose checks within tolerance"
		show_candidate(true)
