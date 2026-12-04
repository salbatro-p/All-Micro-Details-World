extends Node3D
## Private, opt-in integration candidate; never owns physics, damage, input or saves.
const EXPECTED_SHA="cc04807b8f5510e12af8b61355804a315a98d8aa02eef3f10cc965dcc721e985"
const EXPECTED_BYTES=7026076
const CLIPS:Array[String]=["Idle","Walk","Run","Sneak","WalkToRun","JumpLand","Swim","Axe_NegX","Axe_PosX","Hammer"]
const LOOPS:Array[String]=["Idle","Walk","Run","Sneak","Swim"]
const TOLERANCE:=0.010
const SOLE_DELTA:=0.056 # v0.7 rest sole-to-ankle .130m minus stand-in .074m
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
var loaded:=false

static func authorized() -> bool:
	var project:String=ProjectSettings.get_setting("application/config/name","")
	return project.begins_with("WILDHAVEN-ANFA-REVIEW-") or ("--qa-fresh" in OS.get_cmdline_user_args() and "--anfa-review-test" in OS.get_cmdline_user_args())

static func asset_argument() -> String:
	if not authorized(): return ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--anfa-review-asset="):
			return arg.trim_prefix("--anfa-review-asset=")
	return ""

func build(avatar:Node3D,path:String) -> bool:
	if not authorized(): return reject("private isolated review required")
	if path.is_empty() or not path.is_absolute_path() or path.get_extension().to_lower()!="glb":
		return reject("explicit absolute GLB path required")
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null: return reject("asset unavailable")
	if file.get_length()!=EXPECTED_BYTES:
		file.close()
		return reject("unexpected asset size")
	var bytes:=file.get_buffer(EXPECTED_BYTES)
	file.close()
	var hash:=HashingContext.new()
	if hash.start(HashingContext.HASH_SHA256)!=OK or hash.update(bytes)!=OK:
		return reject("hash error")
	if hash.finish().hex_encode()!=EXPECTED_SHA: return reject("asset digest mismatch")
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
	for i in range(skeleton.get_bone_count()):
		ids[String(skeleton.get_bone_name(i))]=i
	for name_value in ["Root","Pelvis","Chest","Head"]:
		if not ids.has(name_value): return reject("missing "+name_value)
	for side in ["NegX","PosX"]:
		for part in ["Clavicle","UpperArm","Forearm","Hand","Thigh","Shin","Foot","Toe"]:
			if not ids.has(part+"_"+side): return reject("missing joint "+part+"_"+side)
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
	for source in CLIPS:
		for destination in CLIPS:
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
	for i in range(original_meshes.size()):
		if is_instance_valid(original_meshes[i]):
			original_meshes[i].visible=false if active else original_visibility[i]
	displayed=active

func suspend(why:String) -> void:
	valid_frames=0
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

func step(avatar:Node3D,delta:float,pace:float,grounded:bool,careful:bool,swimming:bool,unsupported:bool) -> void:
	if not loaded: return
	if unsupported:
		suspend("deep duck / mantle needs dedicated motion")
		return
	var dt:=clampf(delta,0.0,.1)
	var active_tool:String=avatar.swinging_tool if avatar.harvest_motion>0.0 else avatar.carried_tool
	var next:=choose_state(pace,grounded,careful,swimming,active_tool,avatar.harvest_motion>0.0,avatar.axe_hand,avatar.landing>.035,current)
	if next=="Run" and current=="Walk":
		transition_left=2.0
	if next=="Run" and transition_left>0.0:
		next="WalkToRun"
		transition_left=maxf(0.0,transition_left-dt)
	elif next!="Run":
		transition_left=0.0
	var action:=next.begins_with("Axe_") or next=="Hammer"
	if next!=current:
		if action or next=="JumpLand":
			playback.start(next,true)
			tree.advance(0.0)
		else: playback.travel(next)
		current=next
	# Manual evaluation first; contact correction afterwards. Root motion never drives the player.
	skeleton.reset_bone_poses()
	var advance_time:=dt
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
	if not swimming and grounded:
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
			var max_y:=ankle.y+sqrt(maxf(0.0,reach_cap*reach_cap-horizontal*horizontal))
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
			foot_error=maxf(foot_error,solve_limb(ids["Thigh_"+side],ids["Shin_"+side],ids["Foot_"+side],target,pole,basis_value))
			skeleton.reset_bone_pose(ids["Toe_"+side])
	if not swimming:
		var tool:Node3D=null
		var hand_index:=1
		if avatar.axe_model.visible:
			tool=avatar.axe_model
			hand_index=avatar.axe_hand
		elif avatar.hammer_model.visible:
			tool=avatar.hammer_model
		if is_instance_valid(tool):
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
			var target:=handle-hand_basis*palm
			var pole:Vector3=inverse*forearm.global_position
			var residual:=solve_limb(ids["UpperArm_"+side],ids["Forearm_"+side],ids["Hand_"+side],target,pole,hand_basis)
			var actual:=pose_at(ids["Hand_"+side])*palm
			grip_error=maxf(residual,actual.distance_to(handle))
	if not is_finite(foot_error) or not is_finite(grip_error) or maxf(foot_error,grip_error)>TOLERANCE:
		suspend("contact proxy exceeds 10mm")
		return
	valid_frames+=1
	if valid_frames>=6:
		reason="private preview; proxy contacts within tolerance"
		show_candidate(true)
