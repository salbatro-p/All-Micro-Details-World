extends SceneTree
const Data = preload("res://construction/build_ledger.gd")
var game: Node3D

func _initialize() -> void:
	call_deferred("run")

func pose(x: float,z: float,yaw: float,pitch: float) -> void:
	game.player.position=Vector3(x,game.ground(x,z)+0.085,z)
	game.player.velocity=Vector3.ZERO
	game.player.force_update_transform()
	game.yaw.rotation.y=yaw
	game.avatar.rotation.y=yaw
	game.pitch.rotation.x=pitch
	game.refresh_window()

func snap(id: String) -> bool:
	for i in range(14):
		await physics_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	image.resize(1100,619,Image.INTERPOLATE_LANCZOS)
	return image.save_jpg("res://build/"+id+".jpg",0.88)==OK

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	game=preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process_input(false)
	game.set_process_unhandled_input(false)
	game.lock_input=true
	game.shell.hide()
	game.state.world().buildings.merge({"axe":true,"bench":true})
	game.state.add("wood",20)
	game.state.add("fiber",5)
	game.state.add("stone",4)
	pose(-17.38,-2.0,-PI/2,-0.38)
	for i in range(34):
		await physics_frame
	game.handle_key(KEY_B)
	game.builder.tick(0.20)
	game._refresh_ui()
	var ghost:=await snap("v13-build-preview")
	game.handle_key(KEY_E)
	game.builder.tick(0.25)
	game._refresh_ui()
	var denied:=await snap("v13-overlap-warning")
	var built:=Data.existing(game.state).size()==1
	game.handle_key(KEY_B)
	pose(-14.75,1.62,0.22,-0.26)
	await snap("v13-deck-built")
	# Short rendered control-driven movement sample, not an uncut human playthrough.
	pose(3.0,-1.8,-2.08,-0.48)
	for i in range(35):
		await physics_frame
	game.lock_input=false
	Input.action_press("wild_forward",0.72)
	var previous: Array[Vector3]=[Vector3.ZERO,Vector3.ZERO]
	var prior: Array[bool]=[false,false]
	var sample: Array[float]=[]
	var segment: Array[Vector3]=[Vector3.ZERO,Vector3.ZERO]
	var high: Array[float]=[0.0,0.0]
	var phase_slide: Array[float]=[]
	for i in range(147):
		await physics_frame
		for j in range(2):
			var foot:Vector3=game.avatar.boots[j].global_position
			var solid:bool=game.avatar.feet.supported[j]
			if solid and prior[j]:
				sample.append(Vector2(foot.x-previous[j].x,foot.z-previous[j].z).length()*100.0)
			if solid and not prior[j]:
				segment[j]=foot
				high[j]=0
			if solid:
				high[j]=maxf(high[j],Vector2(foot.x-segment[j].x,foot.z-segment[j].z).length()*100.0)
			elif prior[j]:
				phase_slide.append(high[j])
			prior[j]=solid
			previous[j]=foot
	Input.action_release("wild_forward")
	game.lock_input=true
	sample.sort()
	phase_slide.sort()
	print("WILDHAVEN v13 visible evidence: preview=",ghost," invalid=",denied," placed=",built," stance_pairs=",sample.size()," adjacent_frame_foot_shift_p95_cm=",sample[floori((sample.size()-1)*0.95)] if not sample.is_empty() else -1.0)
	print("WILDHAVEN v13 planted-foot travel: n=",phase_slide.size()," phase_peak_p95_cm=",phase_slide[floori((phase_slide.size()-1)*0.95)] if not phase_slide.is_empty() else -1.0)
	quit(0 if ghost and denied and built else 1)
