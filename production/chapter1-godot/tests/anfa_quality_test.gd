extends SceneTree
## Native character gate. No game scene, input, checkpoints or save writes.
## Optional --capture-anfa uses an actual renderer; images are evidence, not art approval.
const Anfa=preload("res://presentation/anfa.gd")
const DT:=1.0/60.0
var checks:=0
var failures:=0
var capture:=false
var evidence_dir:=""
var stage:Node3D
var camera:Camera3D
var baseline:Anfa
var candidate:Anfa

func _initialize() -> void:
	call_deferred("run")

func check(ok:bool,message:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL: ",message)

func setup_stage() -> void:
	stage=Node3D.new()
	root.add_child(stage)
	var floor_body:=StaticBody3D.new()
	floor_body.position.y=-.10
	floor_body.collision_layer=1
	stage.add_child(floor_body)
	var collider:=CollisionShape3D.new()
	var floor_shape:=BoxShape3D.new()
	floor_shape.size=Vector3(12,.20,12)
	collider.shape=floor_shape
	floor_body.add_child(collider)
	if capture:
		var platform:=MeshInstance3D.new()
		var floor_mesh:=BoxMesh.new()
		floor_mesh.size=floor_shape.size
		platform.mesh=floor_mesh
		var floor_mat:=StandardMaterial3D.new()
		floor_mat.albedo_color=Color("#46595c")
		platform.material_override=floor_mat
		floor_body.add_child(platform)
		root.size=Vector2i(1280,720)
		var world_env:=WorldEnvironment.new()
		var env:=Environment.new()
		env.background_mode=Environment.BG_COLOR
		env.background_color=Color("#354653")
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("#a5bcd5")
		env.ambient_light_energy=.63
		world_env.environment=env
		stage.add_child(world_env)
		var sun:=DirectionalLight3D.new()
		sun.rotation_degrees=Vector3(-29,-48,0)
		sun.light_color=Color("#ffd1a0")
		sun.light_energy=1.46
		sun.shadow_enabled=true
		stage.add_child(sun)
		camera=Camera3D.new()
		camera.fov=38.0
		stage.add_child(camera)
		camera.make_current()
	baseline=Anfa.new()
	candidate=Anfa.new()
	stage.add_child(baseline)
	stage.add_child(candidate)
	baseline.hide()
	# The fixture expects default art on the baseline, independent of command-line flags.
	if is_instance_valid(baseline.skin_preview): baseline.skin_preview.set_preview_visible(false)
	if is_instance_valid(baseline.face_preview): baseline.face_preview.set_active(false)
	candidate.enable_skin_preview()
	candidate.enable_face_preview()

func parity() -> bool:
	if baseline.axe_edge_world().distance_to(candidate.axe_edge_world())>.0001: return false
	if baseline.torso.global_position.distance_to(candidate.torso.global_position)>.0001: return false
	for i in range(2):
		if baseline.boots[i].global_position.distance_to(candidate.boots[i].global_position)>.0001: return false
		if baseline.forearms[i].global_position.distance_to(candidate.forearms[i].global_position)>.0001: return false
	return true

func skeleton_matches() -> bool:
	var rig=candidate.skin_preview
	rig.force_update_all_bone_transforms()
	for i in range(rig.get_bone_count()):
		var actual:Transform3D=rig.global_transform*rig.get_bone_global_pose(i)
		var expected:Transform3D=rig.source_nodes[i].global_transform*rig.offsets[i]
		if actual.origin.distance_to(expected.origin)>.0001: return false
		if absf(actual.basis.get_rotation_quaternion().dot(expected.basis.get_rotation_quaternion()))<.9999: return false
	return true

func shot(label:String,offset:Vector3,target:Vector3) -> void:
	if not capture: return
	camera.position=candidate.global_position+offset
	camera.look_at(candidate.global_position+target,Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	var img:Image=root.get_texture().get_image()
	check(not img.is_empty() and img.get_width()>=640 and img.get_height()>=360,"rendered image: "+label)
	if not img.is_empty():
		check(img.save_png(evidence_dir.path_join(label+".png"))==OK,"saved image: "+label)

func motion(label:String,pace:float,careful:bool,swimming:bool,grounded:bool,tool:String,side:float) -> void:
	for avatar in [baseline,candidate]:
		avatar.cancel_harvest()
		avatar.carry(tool,side)
		if label.begins_with("axe"):
			avatar.harvest_gesture("axe")
			avatar.axe_contact=Vector3(side*.22,1.04,-.65)
		elif label=="hammer":
			avatar.harvest_gesture("hammer")
		elif label=="landing":
			avatar.absorb_impact(6.0)
	var same:=true
	var rig_ok:=true
	for tick in range(32):
		await physics_frame
		for avatar in [baseline,candidate]:
			if swimming: avatar.animate_swim(DT,pace*2.75,true)
			else: avatar.animate(DT,pace,grounded,careful)
		same=same and parity()
		rig_ok=rig_ok and skeleton_matches()
		if capture and tick==8 and (label.begins_with("axe") or label=="hammer"):
			await shot(label+"_contact",Vector3(2.8,1.6,-3.5),Vector3(0,1.0,0))
	check(same,label+": preview preserves actual foot, elbow and axe positions")
	check(rig_ok,label+": all bone transforms match the authoritative joints")
	if capture:
		await shot(label,Vector3(2.8,1.6,-3.5),Vector3(0,.90,0))

func run() -> void:
	capture="--capture-anfa" in OS.get_cmdline_user_args()
	if capture and DisplayServer.get_name()=="headless":
		printerr("FAIL: capture requires a real renderer")
		quit(1)
		return
	if capture:
		evidence_dir="user://anfa-qa-"+str(Time.get_unix_time_from_system()).replace(".","-")
		var err:=DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(evidence_dir))
		if err!=OK:
			printerr("FAIL: evidence directory")
			quit(1)
			return
	setup_stage()
	await physics_frame
	check(candidate.skin_preview.get_bone_count()==15,"15-bone rig available")
	check(candidate.face_preview.face.mesh.get_blend_shape_count()==3,"3 facial morph targets available")
	check(parity() and skeleton_matches(),"rest parity")
	check(is_instance_valid(baseline.expedition_gear) and baseline.expedition_gear.get_parent()==baseline.torso and baseline.expedition_gear.get_child_count()==10,"decorative expedition gear follows torso only")
	check(baseline.expedition_gear.get_child(0) is MeshInstance3D,"gear is art without collision")
	for i in range(120):
		baseline.animate(DT,0.,true)
		candidate.animate(DT,0.,true)
	check(baseline.idle_weight>.9 and parity() and skeleton_matches(),"idle attention preserves joint and rig parity")
	for i in range(10):
		baseline.animate(DT,.45,true)
		candidate.animate(DT,.45,true)
	check(baseline.idle_weight<.1 and parity() and skeleton_matches(),"idle attention fades during movement")
	if capture:
		await shot("neutral_front",Vector3(0,1.15,-3.8),Vector3(0,.95,0))
		await shot("neutral_side",Vector3(3.8,1.15,0),Vector3(0,.95,0))
		await shot("neutral_rear",Vector3(0,1.15,3.8),Vector3(0,.95,0))
	var face=candidate.face_preview
	face.clock=4.43
	face.update_pose(candidate,0.0,0.0,false,false)
	check(face.lids[0].visible and face.lids[0].scale.is_equal_approx(face.lid_base_scales[0]),"full blink preserves authored eyelid dimensions")
	if capture: await shot("blink_closeup",Vector3(0,1.62,-.8),Vector3(0,1.61,0))
	face.clock=0.0
	face.update_pose(candidate,0.0,0.0,false,false)
	check(not face.lids[0].visible,"open eye hides blink lid")
	await motion("idle",0.0,false,false,true,"",1.0)
	await motion("walk",.45,false,false,true,"",1.0)
	await motion("sprint",1.0,false,false,true,"",1.0)
	await motion("crouch",.25,true,false,true,"",1.0)
	await motion("landing",.30,false,false,true,"",1.0)
	await motion("axe_right",0.0,false,false,true,"axe",1.0)
	await motion("axe_left",0.0,false,false,true,"axe",-1.0)
	await motion("hammer",0.0,false,false,true,"hammer",1.0)
	await motion("swim",1.0,false,true,false,"",1.0)
	await motion("return_to_land",.45,false,false,true,"",1.0)
	candidate.skin_preview.set_preview_visible(false)
	candidate.face_preview.set_active(false)
	check(candidate.skin_preview.originals[0].visible and not candidate.skin_preview.replacements[0].visible,"garment fallback")
	check(candidate.face_preview.old_parts[0].visible and not candidate.face_preview.face_root.visible,"face fallback")
	if capture:
		await shot("fallback",Vector3(0,1.15,-3.8),Vector3(0,.95,0))
		print("ANFA EVIDENCE: ",ProjectSettings.globalize_path(evidence_dir))
	print("ANFA NATIVE GATE: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
