extends Node3D

const Art = preload("res://presentation/art.gd")
const Anfa = preload("res://presentation/anfa.gd")
const Grove = preload("res://presentation/grove.gd")
const Soundscape = preload("res://presentation/soundscape.gd")
const FieldHud = preload("res://presentation/hud.gd")
const State = preload("res://state.gd")
const Checkpoint = preload("res://checkpoint.gd")
const Prologue = preload("res://prologue.gd")
const Notebook = preload("res://asag_ui.gd")
const Volume = preload("res://volume.gd")
const CHUNK := 16
const RADIUS := 2
const SEA := 0.15
const GATE := Vector2(18, 10)
const STARTER := [
	[4, 3, "wood", 6], [7, -5, "wood", 8], [11, 3, "wood", 8],
	[5, -3, "stone", 6], [9, 5, "stone", 7], [9, 1, "quartz", 4],
	[4, -1, "fiber", 3], [3, 7, "berries", 4], [0, 7, "water", 4],
	[-3, 3, "wood", 6], [-5, 1, "stone", 6],
]
var state := State.new()
var save_store := Checkpoint.new()
var scene_world: Node3D
var player: CharacterBody3D
var avatar: Node3D
var yaw: Node3D
var pitch: Node3D
var boom: SpringArm3D
var chunks: Dictionary = {}
var wanted: Array[Vector2i] = []
var center_chunk := Vector2i(999,999)
var hud: Control
var soundscape := Soundscape.new()
var asag: PanelContainer
var wildlife: Node3D
var task_elapsed := 0.0
var wildlife_phase := 0.0
var mouse_sensitivity := 0.003
var message := ""
var lock_input := false
var local_markers: Node3D
var terrain_material := Art.start_material(true)
var world_environment: Environment
var ocean: MeshInstance3D
var is_test := false
var depth_adjust := 0
var volume_window: Dictionary = {}
var inside_shelter := false
var read_shelf := false

func _ready() -> void:
	is_test = "--qa-fresh" in OS.get_cmdline_user_args()
	state.start(54321 if is_test else int(randi() & 0x7fffffff))
	if not is_test:
		save_store.load_data(state)
	get_tree().auto_accept_quit = false
	create_lighting()
	add_child(soundscape)
	create_player()
	create_ui()
	if not is_test and not state.intro_complete:
		start_intro()
	else:
		load_world()
	if not is_test and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not inside_shelter:
		set_message("Anfa • The shelter is behind you. Explore, gather and rebuild.")
	_refresh_ui()

func create_lighting() -> void:
	var env := WorldEnvironment.new()
	var values := Environment.new()
	world_environment = values
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#234455")
	sky_material.sky_horizon_color = Color("#95b1ac")
	sky_material.ground_horizon_color = Color("#394b56")
	sky.sky_material = sky_material
	values.background_mode = Environment.BG_SKY
	values.sky = sky
	values.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	values.ambient_light_color = Color("#acb9ca")
	values.ambient_light_energy = 0.57
	values.fog_enabled = true
	values.fog_light_color = Color("#829ca1")
	values.fog_density = 0.007
	env.environment = values
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-27, -48, 0)
	sun.light_color = Color("#ffd19d")
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	add_child(sun)

func create_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Anfa"
	player.floor_snap_length = 0.5
	add_child(player)
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.8
	capsule.shape = shape
	capsule.position.y = 0.9
	player.add_child(capsule)
	avatar = Anfa.new()
	player.add_child(avatar)
	yaw = Node3D.new()
	yaw.position = Vector3(0.36,1.46,0)
	player.add_child(yaw)
	pitch = Node3D.new()
	pitch.rotation.x = -0.27
	yaw.add_child(pitch)
	boom = SpringArm3D.new()
	boom.spring_length = 5.3
	boom.margin = 0.2
	boom.add_excluded_object(player.get_rid())
	pitch.add_child(boom)
	var camera := Camera3D.new()
	camera.fov = 59
	camera.far = 250.0
	boom.add_child(camera)
	camera.make_current()

func block(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	instance.mesh = box
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance

func start_intro() -> void:
	if is_instance_valid(scene_world):
		remove_child(scene_world)
		scene_world.queue_free()
	chunks.clear()
	wanted.clear()
	inside_shelter = true
	read_shelf = false
	yaw.rotation.y = 0.18
	pitch.rotation.x = -0.19
	boom.spring_length = 3.22
	soundscape.set_room(true)
	world_environment.ambient_light_energy = 0.13
	world_environment.fog_density = 0.001
	scene_world = Node3D.new()
	scene_world.name = "FathersLibrary"
	add_child(scene_world)
	Prologue.build(self,scene_world)
	player.position = Prologue.SPAWN
	player.velocity = Vector3.ZERO
	set_message("Ten years underground. [E] Inspect your father's books.")
	_refresh_ui()

func intro_interact() -> void:
	var here := Vector2(player.position.x,player.position.z)
	if here.distance_to(Prologue.BOOKS) < 1.8:
		read_shelf = true
		set_message("His books taught you the theory. Now open the hatch and put it to work.")
	elif here.distance_to(Prologue.DOOR) < 1.8:
		if not read_shelf:
			set_message("Take one last look at your father's library first.")
			return
		inside_shelter = false
		state.intro_complete = true
		yaw.rotation.y = -0.46
		pitch.rotation.x = -0.19
		load_world()
		set_message("Chapter I • First light. Gather nearby wood, stone and fiber.")
	else:
		set_message("Approach the library shelf or the pale hatch.")
	_refresh_ui()

func load_world() -> void:
	boom.spring_length = 5.6
	soundscape.set_room(false)
	world_environment.ambient_light_energy = 0.59
	world_environment.fog_density = 0.007
	if is_instance_valid(scene_world):
		remove_child(scene_world)
		scene_world.queue_free()
	chunks.clear()
	volume_window = state.volume_chunks()
	wanted.clear()
	center_chunk = Vector2i(999,999)
	scene_world = Node3D.new()
	scene_world.name = "Detailed_" + state.occupied
	add_child(scene_world)
	var saved: Array = state.world().position
	var where := Vector3(float(saved[0]), float(saved[1]), float(saved[2]))
	if where.is_zero_approx():
		if state.occupied == "far_shore":
			where = Vector3(16.0, 0.0, 10.0)
		where.y = ground(where.x, where.z) + 0.2
	player.position = where
	player.velocity = Vector3.ZERO
	ocean = block(scene_world, Vector3(where.x,SEA - 0.15,where.z), Vector3(130,0.3,130), Color("#31556a"))
	ocean.material_override = Art.start_material(false)
	refresh_window()
	create_chunk(center_chunk)
	wanted.erase(center_chunk)
	build_markers()
	wildlife = Node3D.new()
	wildlife.name = "Wildlife"
	scene_world.add_child(wildlife)
	block(wildlife, Vector3(0,0.45,0), Vector3(0.35,0.45,0.8), Color("#825a43"))
	block(wildlife, Vector3(0,0.72,-0.4), Vector3(0.23,0.33,0.31), Color("#825a43"))
	for dx in [-0.11,0.11]:
		for dz in [-0.23,0.23]:
			block(wildlife, Vector3(dx,0.19,dz), Vector3(0.075,0.41,0.08), Color("#5a3d31"))

func ground(x: float, z: float) -> float:
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - ix
	var fz := z - iz
	var a := state.height(ix, iz, state.occupied)
	var b := state.height(ix + 1, iz, state.occupied)
	var c := state.height(ix, iz + 1, state.occupied)
	var d := state.height(ix + 1, iz + 1, state.occupied)
	return a + fx * (b - a) + fz * (c - a) if fx + fz <= 1.0 else d + (1.0 - fx) * (c - d) + (1.0 - fz) * (b - d)

func refresh_window() -> void:
	var c := Vector2i(floori(player.position.x / CHUNK), floori(player.position.z / CHUNK))
	if c == center_chunk:
		return
	center_chunk = c
	wanted.clear()
	for p in chunks.keys():
		if absi(p.x - c.x) > RADIUS or absi(p.y - c.y) > RADIUS:
			scene_world.remove_child(chunks[p])
			chunks[p].queue_free()
			chunks.erase(p)
	for ring in range(RADIUS + 1):
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				var p := c + Vector2i(x,z)
				if maxi(absi(x),absi(z)) == ring and not chunks.has(p):
					wanted.append(p)
	ocean.position.x = player.position.x
	ocean.position.z = player.position.z

func terrain_point(x: int, z: int) -> Vector3:
	return Vector3(x, state.height(x,z,state.occupied), z)

func create_chunk(id: Vector2i) -> void:
	if volume_window.has(id):
		install_surface(id,Volume.mesh_for(state,id*CHUNK,CHUNK))
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(id.y * CHUNK, (id.y + 1) * CHUNK):
		for x in range(id.x * CHUNK, (id.x + 1) * CHUNK):
			var a := terrain_point(x,z)
			var b := terrain_point(x+1,z)
			var c := terrain_point(x,z+1)
			var d := terrain_point(x+1,z+1)
			for pos in [a,b,c,b,d,c]:
				var height: float = pos.y
				var color := Color("#2f554c").lerp(Color("#728964"), clampf((height - 1.0) / 7.0, 0, 1))
				if height < 1.1:
					color = Color("#9c9174").lerp(color, clampf(height - 0.1, 0, 1))
				st.set_color(color.darkened(0.045 * (1.0 + sin(pos.x * 0.56 + pos.z * 0.71))))
				var px := int(pos.x)
				var pz := int(pos.z)
				st.set_normal(Vector3(
					state.height(px-1,pz,state.occupied) - state.height(px+1,pz,state.occupied),
					2.0, state.height(px,pz-1,state.occupied) - state.height(px,pz+1,state.occupied)).normalized())
				st.add_vertex(pos)
	st.index()
	install_surface(id,st.commit())

func install_surface(id: Vector2i, mesh: ArrayMesh) -> void:
	var surface := MeshInstance3D.new()
	surface.name = "Chunk_%s_%s" % [id.x,id.y]
	surface.mesh = mesh
	surface.material_override = terrain_material
	scene_world.add_child(surface)
	surface.create_trimesh_collision()
	Grove.visual_for(self,surface,id,CHUNK)
	chunks[id] = surface

func render_edits(x: int, z: int) -> void:
	var dirty: Dictionary = {}
	volume_window = state.volume_chunks()
	for dz in range(-3,4):
		for dx in range(-3,4):
			var id := Vector2i(floori(float(x+dx) / CHUNK),floori(float(z+dz) / CHUNK))
			dirty[id] = true
	for id in dirty:
		if chunks.has(id):
			scene_world.remove_child(chunks[id])
			chunks[id].queue_free()
			chunks.erase(id)
			create_chunk(id)
	build_markers()

func build_markers() -> void:
	if is_instance_valid(local_markers) and local_markers.get_parent() == scene_world:
		scene_world.remove_child(local_markers)
		local_markers.queue_free()
	local_markers = Node3D.new()
	scene_world.add_child(local_markers)
	if state.occupied == "overworld":
		var shelter := Vector3(-2, ground(-2,-1), -1)
		block(local_markers, shelter + Vector3(0,0.23,0), Vector3(2.2,0.46,1.5), Color("#454a42"))
		block(local_markers, shelter + Vector3(0,0.47,0), Vector3(1.3,0.07,0.95), Color("#353b39"))
	var gate := Vector3(GATE.x, ground(GATE.x,GATE.y), GATE.y)
	for side in [-1,1]:
		block(local_markers, gate + Vector3(side * 0.97,1.3,0), Vector3(0.6,2.6,0.57), Color("#495a55"))
	block(local_markers, gate + Vector3(0,2.55,0), Vector3(2.55,0.44,0.57), Color("#495a55"))
	var origin := Vector3(2,ground(2,1),1)
	if state.world().buildings.has("camp"):
		block(local_markers, origin + Vector3(0,0.24,0), Vector3(0.72,0.48,0.72), Color("#be6949"))
	if state.world().buildings.has("kiln"):
		block(local_markers, origin + Vector3(2,0.58,0), Vector3(0.9,1.1,0.9), Color("#805348"))
	if state.world().buildings.has("bench"):
		block(local_markers, origin + Vector3(1,0.48,0), Vector3(0.9,0.62,0.52), Color("#705541"))
	for i in range(STARTER.size()):
		var entry: Array = STARTER[i]
		var key := "starter-%d" % i
		if state.tick < int(state.world().removed.get(key, -1)):
			continue
		var p := Vector3(entry[0], ground(entry[0],entry[1]), entry[1])
		match entry[2]:
			"wood":
				Art.tube(local_markers,p,p+Vector3(0.20,2.25,0.20),0.125,"#685543",0.02)
				Art.tube(local_markers,p+Vector3(0.15,1.5,0.1),p+Vector3(-0.46,2.27,0.20),0.064,"#685543",0.02)
				Art.tube(local_markers,p+Vector3(0.14,1.38,0.02),p+Vector3(0.64,2.14,-0.37),0.066,"#685543",0.02)
				for lobe in range(4):
					var angle := float(i)*0.8 + lobe*TAU/4.0
					var offset := Vector3(cos(angle)*0.57,2.1+(lobe%3)*0.26,sin(angle)*0.62)
					if int(entry[0]) == -3 and int(entry[1]) == 3:
						offset.y += 0.9
					Art.sphere(local_markers,p+offset,Vector3(1.38,1.15,1.26),["#426c54","#51745c","#315848","#547557"][lobe],true)
				Art.sphere(local_markers,p+Vector3(0.17,3.75 if int(entry[0]) == -3 and int(entry[1]) == 3 else 2.84,0.11),Vector3(1.18,1.03,1.19),"#507761",true)
			"stone":
				Art.sphere(local_markers,p+Vector3(0,0.22,0),Vector3(0.74,0.53,0.60),"#797b71",true).rotation.z = float(i)
			"quartz":
				for crystal in range(3):
					var offset := Vector3((crystal-1)*0.14,0.26+(crystal%2)*0.15,(crystal%2)*0.07)
					Art.sphere(local_markers,p+offset,Vector3(0.23,0.59,0.23),"#aacdc4",true).rotation.z = (crystal-1)*0.30
			_:
				var color := Color("#a35667") if entry[2] == "berries" else (Color("#567a9e") if entry[2] == "water" else Color("#898c5d"))
				Art.sphere(local_markers,p+Vector3(0,0.20,0),Vector3(0.53,0.34,0.47),color.to_html(),true)

func near_resource() -> int:
	var best := 2.25
	var result := -1
	for i in range(STARTER.size()):
		if state.tick < int(state.world().removed.get("starter-%d" % i, -1)):
			continue
		var e: Array = STARTER[i]
		var dist := Vector2(player.position.x - float(e[0]),player.position.z - float(e[1])).length()
		if dist < best:
			best = dist
			result = i
	return result

func create_ui() -> void:
	var screen := CanvasLayer.new()
	add_child(screen)
	hud = FieldHud.new()
	screen.add_child(hud)
	asag = Notebook.new()
	asag.position = Vector2(43,48)
	asag.visible = false
	screen.add_child(asag)
	asag.configure(state)
	asag.observe_optics.connect(func() -> void: handle_key(KEY_T))
	asag.visibility_changed.connect(_refresh_ui)

func set_message(value: String) -> void:
	message = value
	if is_instance_valid(hud):
		_refresh_ui()

func _refresh_ui() -> void:
	var nearby := near_resource() if not inside_shelter else -1
	var target := str(STARTER[nearby][2]).capitalize() if nearby >= 0 else ""
	hud.show_state(state,inside_shelter,read_shelf,message,target,yaw.rotation.y,asag.visible)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if not wanted.is_empty():
		create_chunk(wanted.pop_front())
	if asag.visible or lock_input:
		return
	var m := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	var heading := (yaw.global_basis * Vector3(m.x,0,m.y)).normalized()
	var speed := 6.3 if Input.is_physical_key_pressed(KEY_SHIFT) else 4.3
	player.velocity.x = heading.x * speed
	player.velocity.z = heading.z * speed
	if heading.length_squared() > 0.1:
		avatar.rotation.y = lerp_angle(avatar.rotation.y,atan2(-heading.x,-heading.z), minf(delta*12.0,1.0))
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	player.move_and_slide()
	avatar.animate(delta,m.length(),player.is_on_floor())
	soundscape.leg_step(delta,m.length_squared()>0.01,player.is_on_floor(),speed>5.0)
	if inside_shelter:
		return
	if player.position.y < SEA - 2.0 or absf(player.position.x) > State.MAX_COORD - 100 or absf(player.position.z) > State.MAX_COORD - 100:
		player.position = Vector3(0,ground(0,0)+0.2,0)
		player.velocity = Vector3.ZERO
		set_message("Returned to safe ground. Sea traversal is not implemented.")
	refresh_window()
	task_elapsed += delta
	wildlife_phase += delta * 0.55
	var wx := 12.0 + cos(wildlife_phase) * 3.0
	var wz := -4.0 + sin(wildlife_phase) * 3.0
	wildlife.position = Vector3(wx,ground(wx,wz),wz)
	wildlife.rotation.y = -wildlife_phase + PI
	if task_elapsed >= 1.0:
		task_elapsed -= 1.0
		state.advance(1)
		if state.tick >= 160:
			for expiry in state.world().removed.values():
				if int(expiry) == state.tick:
					build_markers()
					break
	_refresh_ui()

func store_position() -> void:
	if not inside_shelter:
		state.world().position = [player.position.x,player.position.y,player.position.z]

func request_save() -> bool:
	store_position()
	return is_test or save_store.save_data(state)

func travel() -> void:
	if Vector2(player.position.x-GATE.x,player.position.z-GATE.y).length() > 3.0:
		set_message("The stone arch lies southeast of the shelter.")
		return
	store_position()
	var before := state.snapshot()
	if not state.cross():
		set_message("The arch is silent. Complete the optics experiment and craft a beacon (5).")
		return
	if not is_test and not save_store.save_data(state):
		state.restore(before)
		set_message("Gateway aborted: checkpoint could not be written.")
		return
	load_world()
	set_message("Crossed the validation route. The final ASAG page remains sealed.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_instance_valid(player):
			if not request_save():
				set_message("Checkpoint write failed. Retry F5 before closing.")
				return
		get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not asag.visible:
		yaw.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch.rotation.x = clampf(pitch.rotation.x - event.relative.y * mouse_sensitivity,-1.1,0.38)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not asag.visible and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	handle_key(key)

func handle_key(key: int) -> void:
	if key == KEY_M:
		soundscape.toggle()
		return
	if key == KEY_ESCAPE:
		if asag.visible:
			asag.hide()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if key == KEY_J:
		asag.visible = not asag.visible
		if asag.visible:
			asag.refresh_index()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_refresh_ui()
		return
	if asag.visible and key != KEY_T:
		return
	if inside_shelter and key != KEY_F5:
		if key == KEY_E and not asag.visible:
			intro_interact()
		return
	match key:
		KEY_SPACE:
			if player.is_on_floor():
				player.velocity.y = 6.0
		KEY_E:
			var i := near_resource()
			if i >= 0:
				var e: Array = STARTER[i]
				if state.collect("starter-%d" % i,e[2],e[3]):
					set_message("Gathered %s × %s" % [e[2],e[3]])
					build_markers()
			elif state.world().farm.harvest > 0 and Vector2(player.position.x-2,player.position.z-1).length() < 3.0:
				state.add("berries",int(state.world().farm.harvest))
				state.world().farm.harvest = 0
				set_message("Harvest collected.")
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			var recipe: String = ["axe","camp","bench","lens","beacon","kiln"][key - KEY_1]
			if state.craft(recipe):
				set_message("Crafted " + recipe)
				build_markers()
			else:
				set_message("Cannot craft %s: check materials, evidence, bench or existing build." % recipe)
		KEY_7, KEY_8, KEY_9, KEY_0, KEY_U:
			if Vector2(player.position.x-4,player.position.z-1).length() > 3.0:
				set_message("Operate the kiln next to the workbench.")
			else:
				var actions := {KEY_7:"feed",KEY_8:"charge",KEY_9:"authorize",KEY_0:"unload",KEY_U:"repair"}
				if state.industry_action(actions[key]):
					var r: Dictionary = state.world().factory
					set_message("%s | stock %d | energy %d | output %d | wear %d" % [State.Industry.diagnostic(r),r.ore,r.energy,r.ready,r.wear])
				else:
					set_message("Cannot operate kiln: check construction, supply, or repair cost.")
		KEY_T:
			set_message("Optics evidence recorded." if state.experiment_optics() else "Optics lab needs a lens and one quartz sample.")
			asag.refresh_page()
		KEY_H:
			if state.spend({"water": 1}):
				state.water = mini(100,state.water + 35)
		KEY_R:
			if state.spend({"berries": 1}):
				state.food = mini(100,state.food + 20)
		KEY_P:
			if Vector2(player.position.x-2,player.position.z-1).length() < 3.0 and state.plant():
				set_message("Planted a berry plot. Growth uses earned gameplay time.")
			else:
				set_message("Plant near camp with berries and water.")
		KEY_Q, KEY_Z:
			depth_adjust = clampi(depth_adjust + (1 if key == KEY_Q else -1),-4,4)
			set_message("Dig height offset: %d m" % depth_adjust)
		KEY_X, KEY_C:
			var target := player.position + avatar.global_basis * Vector3(0,0,-3.5)
			var at := Vector3i(roundi(target.x), roundi(player.position.y)+depth_adjust, roundi(target.z))
			var samples := state.carve(at,key == KEY_C)
			if samples > 0:
				render_edits(at.x,at.z)
				set_message("Changed %d solid samples (game units)." % samples)
			else:
				set_message("Edit denied: tool, materials, height, empty brush or protected approach.")
		KEY_G:
			travel()
		KEY_F5:
			set_message("Checkpoint saved." if request_save() else "Checkpoint failed.")
	_refresh_ui()
