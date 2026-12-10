extends Node3D
## P03 isolated rig donor evaluation. Never mounted by chapter.gd or inventory.
const DONOR = preload("res://art/p03/quaternius_donor.glb")
const Avatar = preload("res://presentation/anfa.gd")
var donor: Node3D
var rig: Skeleton3D
var fallback: Node3D
var angle := 0.0
var pose := 0
var status: Label
var sockets: Dictionary = {}
func _ready() -> void:
	donor = DONOR.instantiate() as Node3D
	add_child(donor)
	donor.position.x = 1.2
	rig = _find_rig(donor)
	fallback = Avatar.new()
	add_child(fallback)
	fallback.position.x = -1.2
	status = $CanvasLayer/Status
	if rig == null:
		status.text = "Donor rig missing — reject"
		return
	for pair in [["Axe_R","hand_r"],["Hammer_L","hand_l"],["Backpack","spine_03"],["Equipment","pelvis"]]:
		var a := BoneAttachment3D.new()
		a.name = pair[0]
		a.bone_name = pair[1]
		rig.add_child(a)
		sockets[pair[0]] = a
		# Neutral joint origin only. Do not mistake for calibrated grasp or pack offset.
		var marker := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.025
		sphere.height = 0.05
		marker.mesh = sphere
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85,0.59,0.22)
		marker.material_override = mat
		a.add_child(marker)
	_update_pose()
func _find_rig(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var result := _find_rig(child)
		if result != null:
			return result
	return null
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1: angle = 0.0
		KEY_2: angle = PI/2.0
		KEY_3: angle = PI
		KEY_4: angle = -PI/2.0
		KEY_SPACE:
			pose = (pose + 1) % 5
		KEY_ESCAPE: get_tree().quit()
		_: return
	# Identical rotations on both models, never alter camera or scale between views.
	donor.rotation.y = angle
	fallback.rotation.y = angle
	_update_pose()
func _rotate_bone(bone_name: String, axis: Vector3, radians: float) -> void:
	var idx := rig.find_bone(bone_name)
	if idx >= 0:
		rig.set_bone_pose_rotation(idx, Quaternion(axis,radians))
func _update_pose() -> void:
	if rig == null: return
	rig.reset_bone_poses()
	# Diagnostic local-axis sweeps only; not validated anatomical animation.
	match pose:
		1:
			_rotate_bone("upperarm_l", Vector3(0,0,1), 0.75)
			_rotate_bone("upperarm_r", Vector3(0,0,1), -0.75)
			_rotate_bone("lowerarm_l", Vector3(1,0,0), 1.15)
			_rotate_bone("lowerarm_r", Vector3(1,0,0), -1.15)
		2:
			for side in ["l","r"]:
				_rotate_bone("thigh_"+side,Vector3(1,0,0),0.6)
				_rotate_bone("calf_"+side,Vector3(1,0,0),-1.05)
		3:
			for side in ["l","r"]:
				_rotate_bone("hand_"+side,Vector3(0,0,1),0.35)
				for finger in ["index","middle","ring","pinky"]:
					for joint in ["01","02","03"]:
						_rotate_bone(finger+"_"+joint+"_"+side,Vector3(1,0,0),0.45)
		4:
			_rotate_bone("Head",Vector3.UP,0.45)
			_rotate_bone("neck_01",Vector3(1,0,0),0.15)
	status.text = "P03 DONOR REVIEW | left: current visual | right: unapproved anatomical donor\n1/2/3/4: view | Space: joint diagnostic %d/4 | Esc: exit\nGold markers = uncalibrated sockets; not gameplay or grip certification." % pose
