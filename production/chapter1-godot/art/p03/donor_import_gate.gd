extends SceneTree
const Donor = preload("res://art/p03/quaternius_donor.glb")
var failures := 0
func check(ok: bool, label: String) -> void:
	print("P03_DONOR ", label, " ", "PASS" if ok else "FAIL")
	if not ok: failures += 1
func _initialize() -> void:
	call_deferred("run")
func collect(n: Node, rigs: Array[Skeleton3D], meshes: Array[MeshInstance3D]) -> void:
	if n is Skeleton3D: rigs.append(n)
	if n is MeshInstance3D: meshes.append(n)
	for child in n.get_children(): collect(child,rigs,meshes)
func run() -> void:
	var model := Donor.instantiate()
	root.add_child(model)
	await process_frame
	var rigs: Array[Skeleton3D] = []
	var meshes: Array[MeshInstance3D] = []
	collect(model,rigs,meshes)
	check(rigs.size() == 1,"single skeleton")
	check(meshes.size() == 3,"expected mesh parts")
	if rigs.size() == 1:
		var rig := rigs[0]
		check(rig.get_bone_count() == 65,"65 imported joints")
		for key in ["pelvis","spine_03","Head","upperarm_l","upperarm_r","lowerarm_l","lowerarm_r","hand_l","hand_r","thigh_l","thigh_r","calf_l","calf_r","foot_l","foot_r","index_03_l","index_03_r","thumb_03_l","thumb_03_r"]:
			check(rig.find_bone(key) >= 0,"joint "+key)
		for mi in meshes:
			check(mi.skin != null and mi.mesh != null,"skinned mesh "+str(mi.name))
			if mi.mesh == null: continue
			for s in range(mi.mesh.get_surface_count()):
				var a := mi.mesh.surface_get_arrays(s)
				check(a[Mesh.ARRAY_BONES] != null and a[Mesh.ARRAY_WEIGHTS] != null and a[Mesh.ARRAY_TEX_UV] != null,"bones weights UV "+str(mi.name))
		for key in ["hand_r","hand_l","spine_03","pelvis"]:
			if rig.find_bone(key) < 0: continue
			var socket := BoneAttachment3D.new()
			socket.bone_name = key
			rig.add_child(socket)
			await process_frame
			check(socket.get_bone_idx() == rig.find_bone(key),"attachment "+key)
	model.queue_free()
	await process_frame
	print("P03_DONOR failures=",failures,"; import only, not artistic/grip/deformation gate")
	quit(1 if failures else 0)
