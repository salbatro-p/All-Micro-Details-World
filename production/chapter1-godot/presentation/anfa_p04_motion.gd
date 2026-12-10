extends RefCounted
## Explicit time-keyed prototype curves on the actual imported skeleton, not final artist animation.
const SPEC={"IdleBreath":{"duration":3.2,"base":"Idle","loop":true,"keys":{"Chest":[[0,0,0],[-1,0,0],[-2,0,0],[-1,0,0],[0,0,0]],"Head":[[0,0,0],[1,0,0],[2,0,0],[1,0,0],[0,0,0]]}},"IdleLook":{"duration":2.6,"base":"Idle","loop":false,"keys":{"Head":[[0,0,0],[-2,-13,0],[-3,-22,2],[0,-9,0],[0,0,0]],"Chest":[[0,0,0],[0,-3,0],[0,-6,0],[0,-2,0],[0,0,0]]}},"Stop":{"duration":0.32,"base":"Idle","loop":false,"keys":{"Chest":[[9,0,0],[13,0,0],[5,0,0],[1,0,0],[0,0,0]],"UpperArm_NegX":[[-12,0,0],[-8,0,0],[3,0,0],[0,0,0],[0,0,0]],"UpperArm_PosX":[[12,0,0],[8,0,0],[-3,0,0],[0,0,0],[0,0,0]]}},"TurnLeft":{"duration":0.48,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[0,-12,0],[0,-10,0],[0,-3,0],[0,0,0]],"Head":[[0,0,0],[0,-20,0],[0,-12,0],[0,-3,0],[0,0,0]]}},"TurnRight":{"duration":0.48,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[0,12,0],[0,10,0],[0,3,0],[0,0,0]],"Head":[[0,0,0],[0,20,0],[0,12,0],[0,3,0],[0,0,0]]}},"JumpRise":{"duration":0.4,"base":"JumpLand","loop":false,"keys":{"Chest":[[-5,0,0],[-8,0,0],[-6,0,0],[-4,0,0],[0,0,0]],"Head":[[0,0,0],[4,0,0],[4,0,0],[0,0,0],[0,0,0]]}},"Fall":{"duration":0.7,"base":"JumpLand","loop":true,"keys":{"Chest":[[7,0,0],[7,0,0],[7,0,0],[7,0,0],[7,0,0]],"UpperArm_NegX":[[-10,0,-12],[-10,0,-12],[-10,0,-12],[-10,0,-12],[-10,0,-12]],"UpperArm_PosX":[[-10,0,12],[-10,0,12],[-10,0,12],[-10,0,12],[-10,0,12]]}},"Land":{"duration":0.42,"base":"Idle","loop":false,"keys":{"Chest":[[12,0,0],[20,0,0],[12,0,0],[3,0,0],[0,0,0]],"Head":[[-3,0,0],[-8,0,0],[-4,0,0],[0,0,0],[0,0,0]]}},"Uphill":{"duration":0.9,"base":"Walk","loop":true,"keys":{"Chest":[[9,0,0],[9,0,0],[9,0,0],[9,0,0],[9,0,0]]}},"Downhill":{"duration":0.9,"base":"Walk","loop":true,"keys":{"Chest":[[-6,0,0],[-6,0,0],[-6,0,0],[-6,0,0],[-6,0,0]]}},"Dive":{"duration":1.2,"base":"Swim","loop":true,"keys":{"Head":[[7,0,0],[7,0,0],[7,0,0],[7,0,0],[7,0,0]],"Chest":[[6,0,0],[6,0,0],[6,0,0],[6,0,0],[6,0,0]]}},"SwimExit":{"duration":0.55,"base":"Idle","loop":false,"keys":{"Chest":[[19,0,0],[15,0,0],[9,0,0],[3,0,0],[0,0,0]],"Head":[[-7,0,0],[-5,0,0],[-2,0,0],[0,0,0],[0,0,0]]}},"Equip":{"duration":0.48,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[0,-5,0],[0,5,0],[0,2,0],[0,0,0]],"Head":[[0,0,0],[4,0,0],[6,0,0],[2,0,0],[0,0,0]]}},"Pickup":{"duration":0.64,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[15,0,0],[26,0,0],[13,0,0],[0,0,0]],"Head":[[0,0,0],[8,0,0],[15,0,0],[6,0,0],[0,0,0]],"UpperArm_NegX":[[0,0,0],[-18,0,0],[-42,0,0],[-15,0,0],[0,0,0]],"Forearm_NegX":[[0,0,0],[0,0,-12],[0,0,-24],[0,0,-12],[0,0,0]]}},"Craft":{"duration":0.85,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[8,0,0],[12,0,0],[5,0,0],[0,0,0]],"UpperArm_NegX":[[0,0,0],[-25,0,0],[-42,0,0],[-18,0,0],[0,0,0]],"Forearm_NegX":[[0,0,0],[0,0,-25],[0,0,-42],[0,0,-18],[0,0,0]]}},"Build":{"duration":0.8,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[11,0,0],[15,0,0],[5,0,0],[0,0,0]],"UpperArm_NegX":[[0,0,0],[-34,0,0],[-55,0,0],[-22,0,0],[0,0,0]],"UpperArm_PosX":[[0,0,0],[-34,0,0],[-55,0,0],[-22,0,0],[0,0,0]]}},"Eat":{"duration":1.05,"base":"Idle","loop":false,"keys":{"Head":[[0,0,0],[6,0,0],[10,-3,0],[4,0,0],[0,0,0]],"UpperArm_NegX":[[0,0,0],[-22,0,0],[-45,0,0],[-20,0,0],[0,0,0]],"Forearm_NegX":[[0,0,0],[0,0,-45],[0,0,-78],[0,0,-35],[0,0,0]]}},"Drink":{"duration":1.2,"base":"Idle","loop":false,"keys":{"Head":[[0,0,0],[-4,0,0],[-13,0,0],[-5,0,0],[0,0,0]],"UpperArm_NegX":[[0,0,0],[-30,0,0],[-55,0,0],[-20,0,0],[0,0,0]],"Forearm_NegX":[[0,0,0],[0,0,-42],[0,0,-70],[0,0,-32],[0,0,0]]}},"Push":{"duration":0.62,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[12,0,0],[18,0,0],[9,0,0],[0,0,0]],"UpperArm_NegX":[[0,0,0],[-40,0,0],[-62,0,0],[-30,0,0],[0,0,0]],"UpperArm_PosX":[[0,0,0],[-40,0,0],[-62,0,0],[-30,0,0],[0,0,0]]}},"Hurt":{"duration":0.5,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[14,0,-9],[9,0,-5],[3,0,0],[0,0,0]],"Head":[[0,0,0],[8,0,4],[4,0,2],[0,0,0],[0,0,0]]}},"Fatigue":{"duration":2.4,"base":"Idle","loop":true,"keys":{"Chest":[[8,0,0],[8,0,0],[8,0,0],[8,0,0],[8,0,0]],"Head":[[5,0,0],[5,0,0],[5,0,0],[5,0,0],[5,0,0]]}},"Recover":{"duration":1,"base":"Idle","loop":false,"keys":{"Chest":[[24,0,0],[19,0,0],[11,0,0],[4,0,0],[0,0,0]],"Head":[[14,0,0],[10,0,0],[6,0,0],[2,0,0],[0,0,0]]}},"ClimbEnter":{"duration":0.3,"base":"Idle","loop":false,"keys":{"Chest":[[0,0,0],[5,0,0],[11,0,0],[15,0,0],[14,0,0]],"UpperArm_NegX":[[0,0,0],[-32,0,-5],[-60,0,-9],[-90,0,-12],[-105,0,-12]],"UpperArm_PosX":[[0,0,0],[-28,0,5],[-55,0,9],[-75,0,12],[-82,0,12]]}},"ClimbUp":{"duration":1.2,"base":"Idle","loop":true,"keys":{"Chest":[[14,0,0],[17,0,-3],[14,0,0],[17,0,3],[14,0,0]],"Head":[[0,0,0],[-5,0,0],[-2,0,0],[-5,0,0],[0,0,0]],"UpperArm_NegX":[[-105,0,-12],[-118,0,-15],[-82,0,-12],[-70,0,-10],[-105,0,-12]],"UpperArm_PosX":[[-82,0,12],[-70,0,10],[-105,0,12],[-118,0,15],[-82,0,12]],"Forearm_NegX":[[0,0,-35],[0,0,-50],[0,0,-48],[0,0,-32],[0,0,-35]],"Forearm_PosX":[[0,0,48],[0,0,32],[0,0,35],[0,0,50],[0,0,48]],"Thigh_NegX":[[22,0,0],[12,0,0],[40,0,0],[48,0,0],[22,0,0]],"Thigh_PosX":[[40,0,0],[48,0,0],[22,0,0],[12,0,0],[40,0,0]],"Shin_NegX":[[-35,0,0],[-20,0,0],[-60,0,0],[-70,0,0],[-35,0,0]],"Shin_PosX":[[-60,0,0],[-70,0,0],[-35,0,0],[-20,0,0],[-60,0,0]]}},"ClimbDown":{"duration":1.4,"base":"Idle","loop":true,"keys":{"Chest":[[14,0,0],[17,0,3],[14,0,0],[17,0,-3],[14,0,0]],"Head":[[0,0,0],[-5,0,0],[-2,0,0],[-5,0,0],[0,0,0]],"UpperArm_NegX":[[-105,0,-12],[-70,0,-10],[-82,0,-12],[-118,0,-15],[-105,0,-12]],"UpperArm_PosX":[[-82,0,12],[-118,0,15],[-105,0,12],[-70,0,10],[-82,0,12]],"Forearm_NegX":[[0,0,-35],[0,0,-32],[0,0,-48],[0,0,-50],[0,0,-35]],"Forearm_PosX":[[0,0,48],[0,0,50],[0,0,35],[0,0,32],[0,0,48]],"Thigh_NegX":[[22,0,0],[48,0,0],[40,0,0],[12,0,0],[22,0,0]],"Thigh_PosX":[[40,0,0],[12,0,0],[22,0,0],[48,0,0],[40,0,0]],"Shin_NegX":[[-35,0,0],[-70,0,0],[-60,0,0],[-20,0,0],[-35,0,0]],"Shin_PosX":[[-60,0,0],[-20,0,0],[-35,0,0],[-70,0,0],[-60,0,0]]}},"ClimbTraverse":{"duration":1.3,"base":"Idle","loop":true,"keys":{"Chest":[[14,0,0],[17,0,-8],[14,0,0],[17,0,8],[14,0,0]],"Head":[[0,0,0],[-5,0,0],[-2,0,0],[-5,0,0],[0,0,0]],"UpperArm_NegX":[[-105,0,-12],[-118,0,-15],[-82,0,-12],[-70,0,-10],[-105,0,-12]],"UpperArm_PosX":[[-82,0,12],[-70,0,10],[-105,0,12],[-118,0,15],[-82,0,12]],"Forearm_NegX":[[0,0,-35],[0,0,-50],[0,0,-48],[0,0,-32],[0,0,-35]],"Forearm_PosX":[[0,0,48],[0,0,32],[0,0,35],[0,0,50],[0,0,48]],"Thigh_NegX":[[22,0,0],[12,0,0],[40,0,0],[48,0,0],[22,0,0]],"Thigh_PosX":[[40,0,0],[48,0,0],[22,0,0],[12,0,0],[40,0,0]],"Shin_NegX":[[-35,0,0],[-20,0,0],[-60,0,0],[-70,0,0],[-35,0,0]],"Shin_PosX":[[-60,0,0],[-70,0,0],[-35,0,0],[-20,0,0],[-60,0,0]]}},"ClimbDismount":{"duration":0.4,"base":"Idle","loop":false,"keys":{"Chest":[[14,0,0],[11,0,0],[7,0,0],[3,0,0],[0,0,0]],"UpperArm_NegX":[[-105,0,-12],[-80,0,-8],[-45,0,0],[-15,0,0],[0,0,0]],"UpperArm_PosX":[[-82,0,12],[-60,0,8],[-30,0,0],[-10,0,0],[0,0,0]]}}}
const PHASES=[0.0,.2,.5,.8,1.0]
const EVENTS=["Equip","Pickup","Craft","Build","Eat","Drink","Push","Hurt","Recover"]
var active:=false
var action:=""
var remaining:=0.0
var idle_clock:=0.0
var last_pace:=0.0
var last_grounded:=true
var last_swimming:=false
var last_climbing:=false
var climb_elapsed:=0.0
var last_yaw:=0.0
var initialized:=false
var context:Dictionary={}
func event(kind:String)->void:
	if not kind in EVENTS:return
	if action in ["Hurt","Recover"] and not kind in ["Hurt","Recover"]:return
	action=kind
	remaining=float(SPEC[kind].duration)
func update_context(data:Dictionary)->void:
	active=true
	context=data.duplicate()
static func clip_name(key:String)->String:
	return "P04_"+key
static func offset_rotation(q:Quaternion,d:Array)->Quaternion:
	var rot:=Vector3(deg_to_rad(float(d[0])),deg_to_rad(float(d[1])),deg_to_rad(float(d[2])))
	return (q*Basis.from_euler(rot).get_rotation_quaternion()).normalized()

static func install(player:AnimationPlayer,graph:AnimationNodeStateMachine,rig:Skeleton3D,ids:Dictionary)->Array[String]:
	var animation_root:=player.get_node_or_null(player.root_node)
	if animation_root==null:return []
	var skeleton_path:String=str(animation_root.get_path_to(rig))
	var library:=AnimationLibrary.new()
	var states:Array[String]=[]
	for key:String in SPEC:
		var row:Dictionary=SPEC[key]
		if not player.has_animation(row.base):continue
		var src:Animation=player.get_animation(row.base)
		var anim:=Animation.new()
		anim.length=float(row.duration)
		anim.loop_mode=Animation.LOOP_LINEAR if bool(row.loop) else Animation.LOOP_NONE
		var covered:Dictionary={}
		for track in range(src.get_track_count()):
			var kind:=src.track_get_type(track)
			if not kind in [Animation.TYPE_ROTATION_3D,Animation.TYPE_POSITION_3D,Animation.TYPE_SCALE_3D]:continue
			if src.track_get_key_count(track)==0:continue
			var dest:=anim.add_track(kind)
			var path:=src.track_get_path(track)
			anim.track_set_path(dest,path)
			anim.track_set_interpolation_type(dest,Animation.INTERPOLATION_LINEAR)
			var bone:=String(path).get_slice(":",1)
			if bone.ends_with("_2"):bone=bone.trim_suffix("_2")
			var offsets:Array=row["keys"].get(bone,[])
			if kind==Animation.TYPE_ROTATION_3D:covered[bone]=true
			for i in range(PHASES.size()):
				var phase:float=PHASES[i]
				var source_time:float=src.length*phase if bool(row.loop) else minf(.1,src.length)
				var at:float=anim.length*phase
				if kind==Animation.TYPE_ROTATION_3D:
					var q:=src.rotation_track_interpolate(track,source_time)
					if offsets.size()==PHASES.size():
						q=offset_rotation(q,offsets[i])
					anim.rotation_track_insert_key(dest,at,q)
				elif kind==Animation.TYPE_POSITION_3D:
					anim.position_track_insert_key(dest,at,src.position_track_interpolate(track,source_time))
				else:
					anim.scale_track_insert_key(dest,at,src.scale_track_interpolate(track,source_time))
		# A sparse source clip does not necessarily animate every authored bone.
		# Create its missing rotation tracks from the exact imported rest basis.
		for bone:String in row["keys"]:
			if covered.has(bone):continue
			if not ids.has(bone):
				push_error("P04 missing authored joint: "+bone)
				return []
			var id:int=ids[bone]
			var base:=rig.get_bone_rest(id).basis.get_rotation_quaternion()
			var dest:=anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(dest,NodePath(skeleton_path+":"+String(rig.get_bone_name(id))))
			anim.track_set_interpolation_type(dest,Animation.INTERPOLATION_LINEAR)
			for i in range(PHASES.size()):
				anim.rotation_track_insert_key(dest,anim.length*float(PHASES[i]),offset_rotation(base,row["keys"][bone][i]))
		if anim.get_track_count()==0:continue
		if library.add_animation(key,anim)!=OK:continue
		var node:=AnimationNodeAnimation.new()
		node.animation="P04/"+key
		var name_value:=clip_name(key)
		graph.add_node(name_value,node,Vector2(185.0*float(states.size()%5),360.0+100.0*float(states.size()/5)))
		states.append(name_value)
	if player.add_animation_library("P04",library)!=OK:return []
	var blend:=AnimationNodeBlendSpace1D.new()
	blend.min_space=0.0
	blend.max_space=1.0
	for entry:Array in [["Idle",0.0],["Walk",.67],["Run",1.0]]:
		var node:=AnimationNodeAnimation.new()
		node.animation=entry[0]
		blend.add_blend_point(node,float(entry[1]))
	graph.add_node("P04Locomotion",blend,Vector2(940,100))
	states.append("P04Locomotion")
	return states
func select(dt:float,pace:float,grounded:bool,quiet:bool,swim:bool,tool_action:bool,yaw:float)->String:
	var turn:=0.0 if not initialized else wrapf(yaw-last_yaw,-PI,PI)
	var landed:=initialized and grounded and not last_grounded
	var exited:=initialized and grounded and last_swimming and not swim
	var climbing:=bool(context.get("climbing",false))
	var dismounted:=last_climbing and not climbing and grounded
	if climbing:
		climb_elapsed=(climb_elapsed+dt) if last_climbing else 0.0
	else:climb_elapsed=0.0
	last_climbing=climbing
	var stopped:=initialized and last_pace>.18 and pace<.055
	last_yaw=yaw
	last_pace=pace
	last_grounded=grounded
	last_swimming=swim
	initialized=true
	remaining=maxf(0.0,remaining-dt)
	if remaining<=0.0:action=""
	if climbing:
		action=""
		remaining=0.0
		if climb_elapsed<float(SPEC.ClimbEnter.duration):return clip_name("ClimbEnter")
		var direction:String=str(context.get("climb_direction","up"))
		return clip_name("ClimbDown" if direction=="down" else ("ClimbTraverse" if direction=="traverse" else "ClimbUp"))
	if swim:
		action=""
		remaining=0.0
		return clip_name("Dive") if bool(context.get("diving",false)) else "Swim"
	if not grounded:
		action=""
		remaining=0.0
		return clip_name("JumpRise") if float(context.get("vertical",0.0))>.1 else clip_name("Fall")
	if tool_action:
		action=""
		remaining=0.0
		return ""
	if quiet:return "Sneak"
	if dismounted:
		action="ClimbDismount"
		remaining=float(SPEC.ClimbDismount.duration)
	elif exited:
		action="SwimExit"
		remaining=float(SPEC.SwimExit.duration)
	elif landed and float(context.get("landing_speed",0.0))>2.6:
		action="Land"
		remaining=float(SPEC.Land.duration)
	elif stopped and action.is_empty():
		action="Stop"
		remaining=float(SPEC.Stop.duration)
	elif absf(turn)>.035 and pace<.10 and action.is_empty():
		action="TurnLeft" if turn>0.0 else "TurnRight"
		remaining=float(SPEC[action].duration)
	if not action.is_empty():
		if pace<.20:return clip_name(action)
		action=""
		remaining=0.0
	if pace>.055:
		idle_clock=0.0
		var grade:=float(context.get("grade",0.0))
		if pace<.76 and absf(grade)>.16:return clip_name("Uphill" if grade>0.0 else "Downhill")
		return "P04Locomotion"
	idle_clock+=dt
	if bool(context.get("fatigued",false)):return clip_name("Fatigue")
	if not bool(context.get("reduced",false)) and fposmod(idle_clock,12.0)>9.4:return clip_name("IdleLook")
	return clip_name("IdleBreath")
