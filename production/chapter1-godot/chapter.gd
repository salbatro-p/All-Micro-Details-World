extends Node3D

const Tide = preload("res://physics/ocean_motion.gd")
const CoastalFlow = preload("res://physics/coastal_flow.gd")
const Motion = preload("res://physics/player_motion.gd")
const ContactMotion=preload("res://traversal/contact_motion.gd")
const MountainClimb=preload("res://traversal/mountain_climb.gd")
const Geology=preload("res://geology/strata.gd")
var mountain:=MountainClimb.new()
const Film=preload("res://campaign/first_light_cinematic.gd")
const Trailwork=preload("res://campaign/trailwork.gd")
const Headland=preload("res://campaign/lantern_headland.gd")
var headland_available:=false
const ShoreSpan=preload("res://campaign/shore_span.gd")
var shore_span: Node3D
const QuartzLookout=preload("res://campaign/quartz_lookout.gd")
# Chapter I starts on one of the coast layouts validated by shore_replay_test.
# Existing expeditions keep their saved seed; this is only used for new profiles.
const FIRST_LIGHT_SEEDS := [54321,100579,29764,8063,29774]
var quartz_lookout: Node3D
var lookout_available:=false
const StoneRelay=preload("res://campaign/stone_relay.gd")
const FieldChart=preload("res://expedition/relay_field_chart.gd")
const CampGarden=preload("res://campaign/camp_garden.gd")
var garden: Node3D
var flora_slot := "0"
var flora_selection := "radish"
var flora_page := 0
var flora_clear_pending := ""
var relay_course: String=""
var opening_course:String="" # Optional session-local compass choice, not a quest or save flag.
var stone_relay: Node3D
const Gathering = preload("res://fieldcraft/gather_actions.gd")
var fieldcraft: Node3D
const Props = preload("res://physics/loose_props.gd")
const P02=preload("res://art/p02/kit.gd")
const Atlas=preload("res://presentation/navigation_atlas.gd")
var atlas:Control
var workshop_camera=preload("res://presentation/workshop_camera.gd").new()
const Bindings = preload("res://presentation/input_bindings.gd")
const Prefs = preload("res://presentation/preferences.gd")
const Solid = preload("res://physics/world_solids.gd")
const Gateway = preload("res://physics/gateway.gd")
const FirstShore = preload("res://presentation/first_shore.gd")
const Front = preload("res://presentation/front_end.gd")
const Art = preload("res://presentation/art.gd")
const Anfa = preload("res://presentation/anfa.gd")
const IslandRecovery=preload("res://frontier/island_recovery.gd")
const Grove = preload("res://presentation/grove.gd")
const CoastReview=preload("res://presentation/coastal_art_review.gd")
const LimestoneLandmarks=preload("res://presentation/limestone_landmarks.gd")
const DistantCoast=preload("res://presentation/distant_coast.gd")
const CoastalWeather=preload("res://presentation/coastal_weather.gd")
var coastal_weather:Node3D
const Soundscape = preload("res://presentation/soundscape.gd")
const FieldHud = preload("res://presentation/hud.gd")
const CourseGuide=preload("res://presentation/course_guide.gd")
const State = preload("res://state.gd")
const Checkpoint = preload("res://checkpoint.gd")
const Prologue = preload("res://prologue.gd")
const Notebook = preload("res://asag_ui.gd")
const Bearing = preload("res://expedition/field_bearing.gd")
const Survey = preload("res://expedition/wind_survey.gd")
const Animal = preload("res://wildlife/woodland_animal.gd")
const TrackLog = preload("res://wildlife/track_ledger.gd")
const FaunaEncounter = preload("res://fauna_atlas/field_encounter.gd")
var fauna_encounter: Node3D
const WildlifeStream=preload("res://wildlife/ecosystem/wildlife_stream.gd")
var wildlife_stream: Node3D
const FloraField=preload("res://flora/field_patches.gd")
var flora_field: Node3D
const Works = preload("res://settlement/works_ledger.gd")
const WorksView = preload("res://settlement/works_view.gd")
const FieldBuilder = preload("res://construction/field_builder.gd")
const BuildData = preload("res://construction/build_ledger.gd")
var builder: Node3D
var works_view: Node3D
var fauna: Array[CharacterBody3D] = []
var quiet := false
var field_survey: Node3D
const Volume = preload("res://volume.gd")
const HeightMesh=preload("res://physics/height_mesh.gd")
const CHUNK := 16
const RADIUS := 2
const SEA := Tide.SURFACE
const GATE := Vector2(18, 10)
const STARTER := [
	[4, 3, "wood", 6], [7, -5, "wood", 8], [12, 2, "wood", 8],
	[5, -3, "stone", 6], [9, 5, "stone", 7], [9, 1, "quartz", 4],
	[4, -1, "fiber", 3], [3, 7, "berries", 4], [0, 7, "water", 4],
	[-3, 3, "wood", 6], [-5, 1, "stone", 6],
	[-2, -4, "wood", 4, "driftwood"],
	[3, -2, "stone", 6, "loose flint"],
	[0, 3, "fiber", 3, "reed fiber"],
	[54, 10, "quartz", 4],
	[-7, -1, "stone", 6, "west flint scatter"],
	[7, 7, "stone", 4, "south flint scatter"],
]
const TerrainCook=preload("res://physics/terrain_cook.gd")
var terrain_job: TerrainCook
var terrain_epoch:=0
const TerrainResidency=preload("res://physics/terrain_residency.gd")
var terrain_residency:=TerrainResidency.new()
var prepared_surfaces: Dictionary={}
var staged_chunks: Dictionary={}
var last_stage_frame: int=-1
var state := State.new()
var save_store := Checkpoint.new()
var scene_world: Node3D
var player: CharacterBody3D
var motion := Motion.new()
var tide := Tide.new()
var coastal := CoastalFlow.new()
var under_camera := false
var loose_props: Node3D
var avatar: Node3D
var asag_from_kit := false
var yaw: Node3D
var pitch: Node3D
var boom: SpringArm3D
var camera_mount: Node3D
var camera_shoulder: Node3D
var shoulder_return := preload("res://presentation/boom_recovery.gd").new()
const CameraRecovery=preload("res://presentation/boom_recovery.gd")
var camera_return := CameraRecovery.new()
var camera_physics_cap:=INF
const ExplorationZoom=preload("res://presentation/exploration_zoom.gd")
var exploration_zoom:=ExplorationZoom.new()
const ContactArt = preload("res://fieldcraft/contact_art.gd")
const FieldProps=preload("res://presentation/field_props.gd")
var contact_marker: Label3D
var chunks: Dictionary = {}
var wanted: Array[Vector2i] = []
var center_chunk := Vector2i(999,999)
var hud: Control
var shell: Control
var prefs := Prefs.new()
var profile_has_save := false
var expedition_started := false
var camera: Camera3D
var using_pad := false
var soundscape := Soundscape.new()
var asag: PanelContainer
var task_elapsed := 0.0
var mouse_sensitivity := 0.003
var message := ""
var lock_input := false
var local_markers: Node3D
var shore_art: Node3D
var gateway_collision: Node3D
var terrain_material := Art.start_material(true)
var world_environment: Environment
var review_sun:DirectionalLight3D
var ocean: MeshInstance3D
var entry_splash: CPUParticles3D
var is_test := false
var depth_adjust := 0
var volume_window: Dictionary = {}
var inside_shelter := false
var read_shelf := false
var integrated:=false
var qa_campaign_folder:=""
var screen_story: Node3D
var contact:=ContactMotion.new()
var body_collider: CollisionShape3D
var shoulder_sign:=1.0
var recenter_time:=0.0
var pending_mantle:=false
var exhaustion_phase:=""
var exhaustion_elapsed:=0.0

func _ready() -> void:
	if CoastReview.load_requested():
		CoastReview.apply_material(terrain_material)
	elif CoastReview.authorized():
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--environment-review-asset=") or arg.begins_with("--environment-main-asset="):
				push_error("COAST ART REVIEW refused: "+CoastReview.reason)
				set_process(false)
				set_physics_process(false)
				set_process_input(false)
				get_tree().quit(1)
				return
		print("COAST ART REVIEW baseline: ",CoastReview.reason)
	if not CoastReview.enabled and P02.apply_terrain(terrain_material):
		terrain_material.set_shader_parameter("production_art_grade",true)
	is_test = "--qa-fresh" in OS.get_cmdline_user_args()
	integrated=not is_test or "--qa-campaign" in OS.get_cmdline_user_args()
	Bindings.install()
	state.start(54321 if is_test else FIRST_LIGHT_SEEDS.pick_random())
	if not is_test:
		prefs.read()
		save_store.folder = prefs.folder(prefs.active_profile)
		profile_has_save = save_store.load_data(state)
		if not profile_has_save and prefs.active_profile != "legacy":
			prefs.active_profile = "legacy"
			save_store = Checkpoint.new()
			profile_has_save = save_store.load_data(state)
	if is_test and integrated and not qa_campaign_folder.is_empty():
		save_store.folder=qa_campaign_folder
		profile_has_save=save_store.load_data(state)
	get_tree().auto_accept_quit = false
	create_lighting()
	add_child(soundscape)
	create_player()
	fieldcraft=Gathering.new()
	add_child(fieldcraft)
	fieldcraft.setup(self)
	create_ui()
	if integrated:
		screen_story=Film.new()
		add_child(screen_story)
		screen_story.ended.connect(complete_opening)
	if (integrated or not is_test or "--qa-menu" in OS.get_cmdline_user_args()) and not state.intro_complete:
		start_intro()
	else:
		load_world()
	apply_settings()
	if integrated or "--qa-menu" in OS.get_cmdline_user_args() or not is_test:
		show_shell("title")
	else:
		expedition_started = true
	if not inside_shelter:
		set_message("Anfa • The shelter is behind you. Explore, gather and rebuild.")
	_refresh_ui()
	coastal_weather=CoastalWeather.new()
	add_child(coastal_weather)
	coastal_weather.setup(self)

func create_lighting() -> void:
	var env := WorldEnvironment.new()
	var values := Environment.new()
	world_environment = values
	var sky := Sky.new()
	var sky_material := ShaderMaterial.new()
	sky_material.shader = preload("res://presentation/first_light_sky.gdshader")
	sky.sky_material = sky_material
	values.background_mode = Environment.BG_SKY
	values.sky = sky
	values.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	Art.atmosphere(values,false)
	env.environment = values
	add_child(env)
	var sun := DirectionalLight3D.new()
	review_sun=sun
	sun.rotation_degrees = Art.FIRST_LIGHT_SUN
	sun.light_color = Color("#ffd1a0")
	sun.light_energy = 1.46
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance=90.0
	add_child(sun)
	# Godot's directional light shines along local -Z; the sky sun lies along +Z.
	sky_material.set_shader_parameter("sun_direction",sun.global_transform.basis.z.normalized())

func coast_atmosphere(room:bool,submerged:bool=false) -> void:
	Art.atmosphere(world_environment,room,submerged)
	var coast:bool=not room and not submerged and state.occupied=="overworld"
	if is_instance_valid(review_sun):
		review_sun.light_energy=1.62 if coast else 1.46
		review_sun.light_color=Color("#ffe1b8") if coast else Color("#ffd1a0")
	if coast:
		world_environment.ambient_light_color=Color("#9fb8d0")
		world_environment.ambient_light_energy=.57
		world_environment.fog_light_color=Color("#a0b4be")
		world_environment.fog_density=.006
		world_environment.fog_sun_scatter=.24
		world_environment.fog_aerial_perspective=.22

func create_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Anfa"
	player.collision_layer = 2
	player.collision_mask = 13
	motion.configure(player)
	add_child(player)
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.8
	capsule.shape = shape
	capsule.position.y = 0.9
	player.add_child(capsule)
	body_collider=capsule
	contact.stand_height=shape.height
	contact.height_shape.radius=shape.radius
	contact.height_shape.height=shape.height
	avatar = Anfa.new()
	player.add_child(avatar)
	yaw = Node3D.new()
	yaw.position = Vector3(0,1.46,0)
	player.add_child(yaw)
	camera_shoulder=Node3D.new()
	camera_shoulder.position.x=.73
	yaw.add_child(camera_shoulder)
	pitch = Node3D.new()
	pitch.rotation.x = -0.27
	camera_shoulder.add_child(pitch)
	boom = SpringArm3D.new()
	boom.spring_length = exploration_zoom.target(false,false)
	boom.margin = 0.13
	boom.collision_mask = 5
	var camera_probe := SphereShape3D.new()
	camera_probe.radius = 0.16
	boom.shape = camera_probe
	boom.add_excluded_object(player.get_rid())
	pitch.add_child(boom)
	camera = Camera3D.new()
	camera.fov = 59
	camera.far = 650.0
	camera_mount=Node3D.new()
	boom.add_child(camera_mount)
	pitch.add_child(camera)
	camera.make_current()

func settle_shoulder(delta: float) -> void:
	if integrated:
		var crouching:=contact.ducked and not inside_shelter
		var target:=.87 if crouching else 1.46
		yaw.position.y=target if prefs.values.reduced_motion else (minf(yaw.position.y,target) if crouching else lerpf(yaw.position.y,target,1.0-exp(-12.0*delta)))
		boom.spring_length=exploration_zoom.advance(boom.spring_length,delta,inside_shelter,crouching,prefs.values.reduced_motion)
		var width_live: float=(.26 if inside_shelter else (.45 if crouching else exploration_zoom.shoulder_width()))*shoulder_sign
		if "--adaptive-workshop-camera" in OS.get_cmdline_user_args():
			width_live=workshop_camera.choose(self,width_live,delta)
		var reach_live:=yaw.global_basis.x*width_live
		var safe_live:=contact.shoulder_limit(player,yaw.global_position,reach_live)
		var current:=camera_shoulder.position.x
		var allowed: float=width_live*safe_live
		if absf(current)>.006:
			current*=contact.shoulder_limit(player,yaw.global_position,yaw.global_basis.x*current)
		camera_shoulder.position.x=CameraRecovery.shoulder_step(current,allowed,delta,prefs.values.reduced_motion)
		update_camera_physics_cap()
		return
	boom.spring_length=exploration_zoom.advance(boom.spring_length,delta,inside_shelter,false,prefs.values.reduced_motion)
	var width:=.26 if inside_shelter else exploration_zoom.shoulder_width()
	var from:=yaw.global_position
	var reach:=yaw.global_basis.x*width
	var q:=PhysicsRayQueryParameters3D.create(from,from+reach,5)
	q.hit_from_inside=true
	var hit:=get_world_3d().direct_space_state.intersect_ray(q)
	var safe:=width if hit.is_empty() else maxf(0.0,from.distance_to(hit.position)-.18)
	camera_shoulder.position.x=shoulder_return.step(safe,delta,prefs.values.reduced_motion)
	update_camera_physics_cap()

# Same-frame sweep supplements the native SpringArm, which may still hold the
# preceding physics pose after a fast shoulder turn. Never extend beyond either cap.
func update_camera_physics_cap() -> void:
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=boom.shape
	query.transform=Transform3D(Basis.IDENTITY,pitch.global_position)
	query.collision_mask=boom.collision_mask
	query.exclude=[player.get_rid()]
	query.margin=.001
	var space:=get_world_3d().direct_space_state
	if not space.intersect_shape(query,1).is_empty():
		camera_physics_cap=0.0
		return
	query.motion=pitch.global_basis.z.normalized()*boom.spring_length
	var cast:=space.cast_motion(query)
	camera_physics_cap=0.0 if cast.size()<2 else (boom.spring_length if cast[0]>=.9999 else maxf(0.0,boom.spring_length*cast[0]-boom.margin))

func _process(delta: float) -> void:
	prepare_next_chunk()
	if is_instance_valid(coastal_weather):
		coastal_weather.tick(delta)
	if not is_instance_valid(camera_mount):
		return
	# SpringArm places its mount from the native sweep. The render camera only moves toward the pivot.
	var safe:=minf(camera_physics_cap,clampf(camera_mount.position.z,0.0,boom.spring_length))
	camera.position.z=camera_return.step(safe,delta,prefs.values.reduced_motion)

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
	flora_field=null
	fauna_encounter=null
	wildlife_stream=null
	fieldcraft.clear_effects()
	hud.clear_gather_receipt()
	garden=null
	stone_relay=null
	terrain_epoch+=1
	terrain_residency.invalidate()
	reset_contact()
	camera_return.reset()
	camera_physics_cap=INF
	shoulder_return.reset()
	builder=null
	works_view=null
	fauna.clear()
	quiet=false
	field_survey = null
	gateway_collision = null
	loose_props = null
	shore_span=null
	quartz_lookout=null
	lookout_available=false
	motion.reset()
	tide.reset()
	under_camera = false
	entry_splash=null
	if is_instance_valid(scene_world):
		remove_child(scene_world)
		scene_world.queue_free()
	chunks.clear()
	wanted.clear()
	inside_shelter = true
	terrain_material.set_shader_parameter("first_shore",false)
	if CoastReview.enabled:
		terrain_material.set_shader_parameter("review_materials",false)
	terrain_material.set_shader_parameter("headland_trail",false)
	terrain_material.set_shader_parameter("lookout_trails",false)
	read_shelf = false
	yaw.rotation.y = 0.18
	pitch.rotation.x = -0.19
	boom.spring_length = 3.22
	soundscape.set_room(true)
	coast_atmosphere(true)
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
		yaw.rotation.y = -1.97
		pitch.rotation.x = -0.19
		load_world()
		set_message("Chapter I • First light. Gather nearby wood, stone and fiber.")
	else:
		set_message("Approach the library shelf or the pale hatch.")
	_refresh_ui()

func load_world() -> void:
	flora_field=null
	fauna_encounter=null
	wildlife_stream=null
	hud.clear_gather_receipt()
	stone_relay=null
	terrain_epoch+=1
	terrain_residency.invalidate()
	reset_contact()
	camera_return.reset()
	camera_physics_cap=INF
	shoulder_return.reset()
	fieldcraft.reset()
	builder=null
	works_view=null
	fauna.clear()
	quiet=false
	field_survey = null
	gateway_collision = null
	loose_props = null
	shore_span=null
	quartz_lookout=null
	lookout_available=false
	motion.reset()
	tide.reset()
	under_camera = false
	entry_splash=null
	inside_shelter = false
	terrain_material.set_shader_parameter("first_shore",state.occupied == "overworld")
	if CoastReview.enabled:
		terrain_material.set_shader_parameter("review_materials",state.occupied=="overworld")
	headland_available=integrated and state.occupied=="overworld" and Headland.site_clear(state)
	lookout_available=headland_available and QuartzLookout.compatible(state)
	terrain_material.set_shader_parameter("headland_trail",headland_available)
	terrain_material.set_shader_parameter("lookout_trails",lookout_available)
	boom.spring_length = exploration_zoom.target(false,false)
	soundscape.set_room(false)
	coast_atmosphere(false)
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
	if state.occupied=="overworld" and integrated:
		stone_relay=StoneRelay.new()
		stone_relay.name="StoneRelay"
		scene_world.add_child(stone_relay)
		stone_relay.setup(self)
		where=stone_relay.safe_resume(where)
		# Relief redesign changes old surface heights. Keep the saved X/Z and
		# reconcile only gross vertical mismatches outside the protected opening,
		# excluding any cave or excavated chunk (a legitimate underground save).
		var horizontal:=Vector2(where.x,where.z)
		var cell:=Vector2i(floori(where.x/CHUNK),floori(where.z/CHUNK))
		if horizontal.length()>64.0 and horizontal.length()<300.0 and not volume_window.has(cell):
			var surface_y:=ground(where.x,where.z)
			if surface_y>SEA+.25 and absf(where.y-surface_y)>4.0:
				where.y=surface_y+.20
	player.position = where
	player.velocity = Vector3.ZERO
	ocean = MeshInstance3D.new()
	var sea_mesh := PlaneMesh.new()
	sea_mesh.size = Vector2(600,600)
	ocean.mesh = sea_mesh
	ocean.position = Vector3(where.x,SEA,where.z)
	ocean.material_override = Art.start_material(false)
	(ocean.material_override as ShaderMaterial).set_shader_parameter("review_style",state.occupied=="overworld")
	(ocean.material_override as ShaderMaterial).set_shader_parameter("motion_scale",.28 if prefs.values.reduced_motion else 1.0)
	scene_world.add_child(ocean)
	if DisplayServer.get_name()!="headless":
		entry_splash=Art.splash_emitter(scene_world)
	coastal.rebuild(state,false)
	refresh_window()
	create_chunk(center_chunk)
	wanted.erase(center_chunk)
	if state.occupied == "overworld":
		loose_props = Props.new()
		scene_world.add_child(loose_props)
		loose_props.place(self,state.world().physics)
		loose_props.push_feedback.connect(set_message)
		synchronize_prop_pause()
	if state.occupied=="overworld":
		var horizon:=DistantCoast.new()
		scene_world.add_child(horizon)
		horizon.setup(self)
	refresh_shore()
	if integrated and state.occupied=="overworld":
		LimestoneLandmarks.place(self,scene_world)
	build_gateway()
	build_markers()
	if state.occupied=="overworld":
		field_survey = Survey.new()
		scene_world.add_child(field_survey)
		field_survey.setup(self)
		works_view=WorksView.new()
		scene_world.add_child(works_view)
		works_view.setup(self)
		builder=FieldBuilder.new()
		scene_world.add_child(builder)
		builder.setup(self)
		if integrated:
			Trailwork.place(self,scene_world)
			Headland.place(self,scene_world)
			if headland_available:
				shore_span=ShoreSpan.new()
				scene_world.add_child(shore_span)
				shore_span.setup(self)
			if lookout_available:
				quartz_lookout=QuartzLookout.new()
				scene_world.add_child(quartz_lookout)
				quartz_lookout.setup(self)
	if state.occupied=="overworld":
		for species in [true,false]:
			var creature := Animal.new()
			scene_world.add_child(creature)
			creature.setup(self,species)
			fauna.append(creature)
	fauna_encounter=FaunaEncounter.new()
	fauna_encounter.name="ExperimentalFaunaEncounters"
	scene_world.add_child(fauna_encounter)
	if state.occupied=="overworld" and (not is_test or "--p05-ecosystem" in OS.get_cmdline_user_args() or "--p05-catalog-stream" in OS.get_cmdline_user_args()):
		wildlife_stream=WildlifeStream.new()
		wildlife_stream.name="WorldWildlife"
		scene_world.add_child(wildlife_stream)
	flora_field=FloraField.new()
	flora_field.name="BotanicalFieldPatches"
	scene_world.add_child(flora_field)
func ground(x: float, z: float) -> float:
	return HeightMesh.sample_ground(state,x,z)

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
	refresh_sea_mask()

func refresh_sea_mask() -> void:
	var material := ocean.material_override as ShaderMaterial
	material.set_shader_parameter("use_coastal_mask",not coastal.columns.is_empty())
	var start := center_chunk*CHUNK+Vector2i.ONE*(CHUNK/2-CoastalFlow.MASK_SIDE/2)
	# Refreshed with the existing chunk/edit window, never per frame.
	var depth:=terrain_residency.find_depth(center_chunk)
	if depth==null:
		var began:=Time.get_ticks_usec()
		var reused:=Art.depth_overlap(start,terrain_residency.last_depth_origin,terrain_residency.last_depth_image)
		var image:=Art.water_depth(state,coastal.columns,start,SEA,terrain_residency.last_depth_image,terrain_residency.last_depth_origin)
		terrain_residency.last_depth_image=image
		terrain_residency.last_depth_origin=start
		terrain_residency.depth_reused_samples+=reused
		terrain_residency.depth_evaluated_samples+=Art.WATER_DEPTH_SIDE*Art.WATER_DEPTH_SIDE-reused
		depth=ImageTexture.create_from_image(image)
		terrain_residency.depth_build_us+=Time.get_ticks_usec()-began
		terrain_residency.remember_depth(center_chunk,depth)
	material.set_shader_parameter("visual_depth",depth)
	material.set_shader_parameter("depth_origin",Vector2(start))
	material.set_shader_parameter("has_visual_depth",true)
	if coastal.columns.is_empty():
		return
	material.set_shader_parameter("coastal_mask",ImageTexture.create_from_image(coastal.surface_mask(start)))
	material.set_shader_parameter("mask_origin",Vector2(start))

func water_at(point: Vector3) -> bool:
	return not inside_shelter and coastal.contains(point)

func terrain_point(x: int, z: int) -> Vector3:
	return Vector3(x, state.height(x,z,state.occupied), z)

func create_chunk(id: Vector2i) -> void:
	# Edited volumetric surfaces stay on the authoritative existing rebuild path.
	if volume_window.has(id):
		install_surface(id,Volume.mesh_for(state,id*CHUNK,CHUNK))
		return
	var mesh:=terrain_residency.find_mesh(id)
	if mesh==null:
		var began:=Time.get_ticks_usec()
		mesh=HeightMesh.build(state,id*CHUNK,CHUNK)
		terrain_residency.mesh_build_us+=Time.get_ticks_usec()-began
		terrain_residency.remember_mesh(id,mesh)
	install_surface(id,mesh)

func install_surface(id: Vector2i,mesh: ArrayMesh) -> void:
	var began:=Time.get_ticks_usec()
	var surface:=chunk_node(id,mesh)
	scene_world.add_child(surface)
	decorate_chunk(id,surface)
	chunks[id]=surface
	terrain_residency.attach_us+=Time.get_ticks_usec()-began
	terrain_residency.attach_count+=1

func chunk_node(id: Vector2i,mesh: ArrayMesh) -> MeshInstance3D:
	var surface := MeshInstance3D.new()
	surface.name = "Chunk_%s_%s" % [id.x,id.y]
	surface.mesh = mesh
	surface.material_override = terrain_material
	return surface

# Also used with detached nodes: these colliders are not active until their parent enters the tree.
func decorate_chunk(id: Vector2i,surface: MeshInstance3D,draft: RefCounted=null,edited: bool=false) -> void:
	if surface.mesh.get_surface_count()>0:
		surface.create_trimesh_collision()
	for child in surface.get_children():
		if child is StaticBody3D:
			child.collision_layer |= 32
			child.add_to_group("wild_mountain_terrain")
	Grove.visual_for(self,surface,id,CHUNK,draft,edited)
	IslandRecovery.install(self,surface,id,edited)

func render_edits(x: int,z: int,changed_chunks: Variant=null) -> void:
	# The depth texture samples neighbouring cells; conservatively discard all cached
	# meshes and depths, including border normals, before any canonical edit rebuild.
	terrain_residency.invalidate()
	coastal.rebuild(state,true)
	refresh_sea_mask()
	var dirty: Dictionary=changed_chunks if changed_chunks is Dictionary else {}
	volume_window=state.volume_chunks()
	if dirty.is_empty():
		for dz in range(-3,4):
			for dx in range(-3,4):
				var id:=Vector2i(floori(float(x+dx)/CHUNK),floori(float(z+dz)/CHUNK))
				dirty[id]=true
	for id in dirty:
		if chunks.has(id):
			scene_world.remove_child(chunks[id])
			chunks[id].queue_free()
			chunks.erase(id)
			if staged_chunks.has(id):
				var surface: MeshInstance3D=staged_chunks[id]
				staged_chunks.erase(id)
				scene_world.add_child(surface)
				chunks[id]=surface
			elif prepared_surfaces.has(id):
				install_surface(id,Volume.mesh_from_arrays(prepared_surfaces[id]))
			else:
				create_chunk(id)
	if is_instance_valid(flora_field):flora_field.invalidate_chunks(dirty)
	if x >= -4 and x <= 22 and z >= -4 and z <= 14:
		refresh_shore()
	build_gateway()
	build_markers()

func refresh_shore() -> void:
	if is_instance_valid(shore_art) and shore_art.get_parent() == scene_world:
		scene_world.remove_child(shore_art)
		shore_art.queue_free()
	shore_art = null
	if state.occupied == "overworld":
		shore_art = FirstShore.art_for(self,scene_world)

func is_gateway_open() -> bool:
	return state.occupied != "overworld" or state.world().buildings.has("beacon")

func build_gateway() -> void:
	if is_instance_valid(gateway_collision) and gateway_collision.get_parent()==scene_world:
		gateway_collision.set_access(is_gateway_open())
		return
	gateway_collision = Gateway.new()
	scene_world.add_child(gateway_collision)
	gateway_collision.build(Vector3(GATE.x,ground(GATE.x,GATE.y),GATE.y),state.occupied=="overworld",is_gateway_open())

func build_markers() -> void:
	garden=null
	if is_instance_valid(gateway_collision):
		gateway_collision.set_access(is_gateway_open())
	if is_instance_valid(local_markers) and local_markers.get_parent() == scene_world:
		scene_world.remove_child(local_markers)
		local_markers.queue_free()
	local_markers = Node3D.new()
	scene_world.add_child(local_markers)
	if state.occupied == "overworld":
		var shelter := Vector3(-2, ground(-2,-1), -1)
		if not P02.attach(local_markers,"weathered_hatch",shelter):
			block(local_markers, shelter + Vector3(0,0.23,0), Vector3(2.2,0.46,1.5), Color("#454a42"))
			block(local_markers, shelter + Vector3(0,0.47,0), Vector3(1.3,0.07,0.95), Color("#353b39"))
		Solid.box(Solid.body(local_markers,"ShelterHatchBody"),shelter+Vector3(0,0.23,0),Vector3(2.18,0.46,1.49))
	var gate := Vector3(GATE.x, ground(GATE.x,GATE.y), GATE.y)
	if state.occupied != "overworld":
		for side in [-1,1]:
			block(local_markers,gate+Vector3(side*0.97,1.3,0),Vector3(0.6,2.6,0.57),Color("#495a55"))
		block(local_markers,gate+Vector3(0,2.55,0),Vector3(2.55,0.44,0.57),Color("#495a55"))
	var origin := Vector3(2,ground(2,1),1)
	if state.world().buildings.has("camp"):
		FieldProps.camp(local_markers,origin)
		Solid.box(Solid.body(local_markers,"CampSolid"),origin+Vector3(0,0.24,0),Vector3(0.70,0.48,0.70))
		if integrated and state.occupied=="overworld":
			garden=CampGarden.new()
			garden.name="CampGarden"
			local_markers.add_child(garden)
			garden.setup(self)
	if state.world().buildings.has("kiln"):
		FieldProps.kiln(local_markers,origin+Vector3(2,0,0))
		Solid.box(Solid.body(local_markers,"KilnSolid"),origin+Vector3(2,0.58,0),Vector3(0.90,1.10,0.90))
	if state.world().buildings.has("bench"):
		FieldProps.bench(local_markers,origin+Vector3(1,0,0))
		Solid.box(Solid.body(local_markers,"BenchSolid"),origin+Vector3(1,0.48,0),Vector3(0.90,0.62,0.52))
	for i in range(STARTER.size()):
		var entry: Array = STARTER[i]
		if i==QuartzLookout.SAMPLE_ID and not lookout_available:
			continue
		var key := "starter-%d" % i
		var p := Vector3(entry[0], ground(entry[0],entry[1]), entry[1])
		if state.tick < int(state.world().removed.get(key, -1)):
			if entry.size()==4 and entry[2]=="wood":
				var stump:=Node3D.new()
				stump.name="HarvestStump_%d" % i
				local_markers.add_child(stump)
				Art.tube(stump,p+Vector3.DOWN*.05,p+Vector3.UP*.24,.154,"#594132")
				Art.tube(stump,p+Vector3.UP*.231,p+Vector3.UP*.255,.137,"#d3a76a")
				Art.tube(stump,p+Vector3.UP*.25,p+Vector3.UP*.26,.068,"#a57149")
				Solid.trunk(Solid.body(stump,"StumpSolid"),p,p+Vector3.UP*.24,.145)
			continue
		if entry.size()>4:
			match entry[2]:
				"wood":
					if P02.attach(local_markers,"driftwood_bundle",p): continue
					for n in range(4):
						var t := Vector3((n-1.5)*.072,.075,(n%2)*.086)
						var a:=p+t+Vector3(-.31,0,-.11)
						var z:=p+t+Vector3(.33,.055,.20-n*.12)
						Art.tube(local_markers,a,z,.033+n*.003,["#8c6347","#a77b52","#b69a72","#75523e"][n])
						var along:Vector3=(z-a).normalized()
						Art.tube(local_markers,z,z+along*.009,.026+n*.003,"#d5b48a",0)
						if n%2==0:
							Art.tube(local_markers,a.lerp(z,.48),a.lerp(z,.48)+Vector3(-.12,.10,.09),.016,"#876348",0)
				"stone":
					if P02.attach(local_markers,"rock_shale",p,Vector3(.40,.24,.38)): continue
					for n in range(6):
						var angle := n*2.399
						var t := Vector3(cos(angle)*.19,.055,sin(angle)*.17)
						var chip:=Art.sphere(local_markers,p+t,Vector3(.24,.12+(n%3)*.025,.17),["#778184","#a6a8a0","#c4ba9f"][n%3],true)
						chip.rotation=Vector3(.12*(n%3),angle,.18*sin(angle))
				"fiber":
					if P02.attach(local_markers,"reed_clump",p,Vector3(.85,.68,.85)): continue
					for n in range(6):
						var angle := n*2.399
						var t := Vector3(cos(angle),0,sin(angle))*.15
						var tip:=p+t*1.65+Vector3.UP*(.39+.065*(n%3))
						var foot:=p+t
						Art.tube(local_markers,foot,tip,.013,"#bba767",0)
						Art.tube(local_markers,foot.lerp(tip,.42),tip+Vector3(cos(angle)*.13,-.14,sin(angle)*.13),.017,"#769369",0)
						Art.sphere(local_markers,tip,Vector3(.045,.115,.045),"#d6bd79")
			continue
		match entry[2]:
			"wood":
				var top := p+Vector3(0.20,2.25,0.20)
				var crown:=Node3D.new()
				crown.name="HarvestTree_%d" % i
				local_markers.add_child(crown)
				crown.position=p+Vector3.UP*.25
				var wood:=Node3D.new()
				crown.add_child(wood)
				wood.position=-crown.position
				Art.tube(wood,p,top,0.125,"#685543",0.02)
				fieldcraft.mark_cut(crown,i)
				var wooden_body := Solid.body(local_markers,"ResourceTrunk_%d" % i)
				Solid.trunk(wooden_body,p,top,0.123)
				Art.tube(wood,p+Vector3(0.15,1.5,0.1),p+Vector3(-0.46,2.27,0.20),0.064,"#685543",0.02)
				Art.tube(wood,p+Vector3(0.14,1.38,0.02),p+Vector3(0.64,2.14,-0.37),0.066,"#685543",0.02)
				# Same harvestable trunk and contact pose, new sculpted foliage shelves.
				Grove.setup()
				var crown_mesh:Mesh=Grove.Botanical.mesh(false)
				for lobe in range(4):
					var angle := float(i)*0.8 + lobe*TAU/4.0
					var offset := Vector3(cos(angle)*0.57,2.1+(lobe%3)*0.26,sin(angle)*0.62)
					if int(entry[0]) == -3 and int(entry[1]) == 3:
						offset.y += 0.9
					if CoastReview.enabled or Vector2(p.x,p.z).distance_to(Vector2(2,1))<5.0 or not P02.attach(wood,"oak_crown",p+offset,Vector3(1.07+.12*sin(angle),1.04+.09*cos(angle),1.09),angle):
						var cluster:=Art.attach(wood,crown_mesh,p+offset,Vector3(1.07+.12*sin(angle),1.04+.09*cos(angle),1.09),Grove.leaf_material)
						cluster.rotation.y=angle
					# Upper branching only: keep the lower bark surface and swing reach unchanged.
					Art.tube(wood,top-Vector3.UP*.43,p+offset-Vector3.UP*.24,.040,"#685543",.02)
				if CoastReview.enabled or Vector2(p.x,p.z).distance_to(Vector2(2,1))<5.0 or not P02.attach(wood,"oak_crown",p+Vector3(.17,3.75 if int(entry[0])==-3 and int(entry[1])==3 else 2.84,.11),Vector3(.88,.94,.92),float(i)*.41):
					var cap:=Art.attach(wood,crown_mesh,p+Vector3(.17,3.75 if int(entry[0])==-3 and int(entry[1])==3 else 2.84,.11),Vector3(.88,.94,.92),Grove.leaf_material)
					cap.rotation.y=float(i)*.41
			"stone":
				ContactArt.seam(local_markers,p,i)
			"quartz":
				ContactArt.quartz(local_markers,p,i)
			_:
				FieldProps.forage(local_markers,p,str(entry[2]))

func resource_foot(i: int) -> Vector3:
	var entry: Array=STARTER[i]
	return Vector3(entry[0],ground(entry[0],entry[1]),entry[1])

func resource_contact(i: int) -> Vector3:
	var entry: Array=STARTER[i]
	var h := .24
	if entry.size()==4:
		h=float({"wood":.97,"quartz":.61,"stone":.31}.get(entry[2],.24))
	return resource_foot(i)+Vector3.UP*h

func resource_reachable(i: int) -> bool:
	if inside_shelter or tide.zone==Tide.Zone.SWIM or not is_instance_valid(scene_world) or i<0 or i>=STARTER.size():
		return false
	if i==QuartzLookout.SAMPLE_ID and not lookout_available:
		return false
	if state.tick<int(state.world().removed.get("starter-%d" % i,-1)):
		return false
	var actor:=player.global_position
	var foot:=resource_foot(i)
	if actor.distance_to(foot)>=2.25 or absf(actor.y-foot.y)>1.05:
		return false
	var ray:=PhysicsRayQueryParameters3D.create(actor+Vector3.UP*1.25,resource_contact(i),1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or str(hit.collider.name) in ["ResourceTrunk_%d" % i,"ResourceRock_%d" % i]

func aimed_resource() -> int:
	var center:=get_viewport().get_visible_rect().size*.5
	var best:=.128
	var selected:=-1
	for i in range(STARTER.size()):
		if not resource_reachable(i):
			continue
		var spot:=resource_contact(i)
		if camera.is_position_behind(spot):
			continue
		var screen:=camera.unproject_position(spot)
		var distance: float=(screen-center).length()/maxf(center.y*2.0,1.0)
		if distance<best:
			var sight:=PhysicsRayQueryParameters3D.create(camera.global_position,spot,1)
			var hit:=get_world_3d().direct_space_state.intersect_ray(sight)
			if not hit.is_empty() and str(hit.collider.name) not in ["ResourceTrunk_%d" % i,"ResourceRock_%d" % i]:
				continue
			best=distance
			selected=i
	return selected

func near_resource() -> int:
	if inside_shelter or not is_instance_valid(scene_world):
		return -1
	var best := 2.25
	var result := -1
	var usable_best:=2.25
	var usable:=-1
	var actor := player.global_position
	for i in range(STARTER.size()):
		var dist:=actor.distance_to(resource_foot(i))
		if not resource_reachable(i):
			continue
		if dist<best:
			best=dist
			result=i
		var kind:String=fieldcraft.kind(i)
		if dist<usable_best and (kind=="" or state.world().buildings.has(Gathering.HARD[kind][0])):
			usable_best=dist
			usable=i
	return usable if usable>=0 else result

func create_ui() -> void:
	contact_marker=Label3D.new()
	contact_marker.name="ResourceContactCue"
	contact_marker.text="◆"
	contact_marker.font_size=42
	contact_marker.outline_size=10
	contact_marker.pixel_size=.004
	# The target has already passed both world ray checks; the avatar alone must not conceal the cue.
	contact_marker.no_depth_test=true
	contact_marker.render_priority=12
	contact_marker.modulate=Color("#dbf5da")
	contact_marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	contact_marker.hide()
	add_child(contact_marker)
	var screen := CanvasLayer.new()
	add_child(screen)
	hud = FieldHud.new()
	screen.add_child(hud)
	asag = Notebook.new()
	asag.visible = false
	screen.add_child(asag)
	asag.configure(state)
	asag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	asag.offset_left = 24
	asag.offset_top = 20
	asag.offset_right = -24
	asag.offset_bottom = -20
	asag.close_requested.connect(back_or_pause)
	asag.observe_optics.connect(func() -> void: handle_key(KEY_T))
	asag.visibility_changed.connect(_refresh_ui)
	shell = Front.new()
	screen.add_child(shell)
	shell.command.connect(route_menu)
	shell.preference.connect(update_preference)
	shell.profile_selected.connect(choose_profile)
	shell.visibility_changed.connect(synchronize_prop_pause)
	asag.visibility_changed.connect(synchronize_prop_pause)
	atlas=Atlas.new()
	screen.add_child(atlas)
	atlas.setup(self)

func synchronize_prop_pause() -> void:
	if is_instance_valid(loose_props) and is_instance_valid(shell):
		var too_far := Vector2(player.position.x-5.0,player.position.z-3.0).length()>24.0
		loose_props.freeze_state(shell.visible or asag.visible or lock_input or too_far)

func apply_settings() -> void:
	mouse_sensitivity = 0.003 * prefs.values.look_speed
	Grove.set_motion_reduced(prefs.values.reduced_motion)
	if not inside_shelter and is_instance_valid(ocean):
		(ocean.material_override as ShaderMaterial).set_shader_parameter("motion_scale",.28 if prefs.values.reduced_motion else 1.0)
	if is_instance_valid(entry_splash) and prefs.values.reduced_motion:
		entry_splash.emitting=false
	if is_instance_valid(camera):
		camera.fov = prefs.values.field_of_view
	if is_instance_valid(soundscape.bed):
		var gain := linear_to_db(maxf(0.001,prefs.values.volume))
		soundscape.bed.volume_db = -9.0 + gain
		soundscape.step.volume_db = -9.5 + gain
	if is_instance_valid(hud):
		hud.base_scale = prefs.values.hud_scale
		hud.exploration_hints = prefs.values.exploration_hints
		hud.reduced_motion = prefs.values.reduced_motion
	if is_instance_valid(shell):
		shell.preferences = prefs.values
		shell.motion_reduced = prefs.values.reduced_motion
	if is_instance_valid(asag) and is_instance_valid(asag.specimen):
		asag.specimen.is_reduced = prefs.values.reduced_motion

func update_preference(key: String,value: Variant) -> void:
	prefs.update(key,value)
	apply_settings()
	_refresh_ui()
	if not is_test and not prefs.write():
		shell.badge.text = "Setting applied for this session. Could not write it to disk."

func cancel_deferred_controls() -> void:
	# Do not reset actual velocity or an already-started collision-swept mantle.
	pending_mantle=false
	recenter_time=0.0
	motion.queue=0.0
	if is_instance_valid(fieldcraft): fieldcraft.clear_input()

func track_discovery_candidate(at:Vector2)->void:
	if shell.current!="discovery-index":return
	if inside_shelter or not is_instance_valid(atlas):
		shell.badge.text="Leave the shelter to track a field candidate."
		return
	atlas.set_waypoint(at)
	shell.badge.text="Survey candidate pinned on the expedition map."

func show_shell(page: String) -> void:
	if page!="botany": flora_clear_pending=""
	cancel_deferred_controls()
	asag_from_kit = false
	asag.hide()
	shell.page(page,profile_has_save)
	if page=="pause":
		shell.update_pause_snapshot(state)
	unlock_mouse()
	_refresh_ui()
	if page=="shore-view" and is_instance_valid(quartz_lookout):
		quartz_lookout.view(false)
		shell.standfirst.text="Compare the exposed ridge and sheltered lower trail. Moving ribbons show the same wind that pushes Anfa sideways."
		shell.button("scope-eye","Unaided view",">",true)
		var lens_button: Button=shell.button("scope-lens","Fit the quartz lens",">")
		lens_button.disabled=not state.world().buildings.has("lens")
		if lens_button.disabled:
			shell.badge.text="The inlet is open on foot. For a closer look, craft a lens at the workbench (2 quartz + 2 wood)."
		shell.button("resume","Step away","<")
		shell.restore_focus.call_deferred()
	if page in ["works","works-ops"]:
		fill_works_menu(page)
	if page=="foundation-finale":
		shell.pin_works_return(shell.actions["resume"])
		shell.trial_summary(Works.read(state),state.world().buildings.has("beacon"),state.knowledge)
		shell.focus_action.call_deferred("resume")
	if page=="discovery-index":
		if not shell.discovery_track_requested.is_connected(track_discovery_candidate):
			shell.discovery_track_requested.connect(track_discovery_candidate)
		shell.discovery_summary(state,STARTER,player.global_position)
	if page=="technology":
		shell.technology_summary(state,inside_shelter)
		shell.restore_focus.call_deferred()
	if page == "saves":
		for id in ([] if is_test else prefs.profiles()):
			var candidate := Checkpoint.new()
			candidate.folder = prefs.folder(id)
			var trial := State.new()
			if candidate.load_data(trial):
				shell.profile_button(id,"%s  ·  checkpoint %d" % [("Original expedition" if id=="legacy" else "Expedition %s" % id.right(6)),candidate.revision],"Chapter I  ·  %s" % ("Shore expedition" if trial.intro_complete else "Opening"),id==prefs.active_profile)
		if shell.actions.is_empty():
			shell.badge.text="No verified local checkpoints available."
		shell.button("back","Back","↩")
		shell.restore_focus.call_deferred()
	if page=="flora-field":
		fill_flora_field()
	if page=="wildlife":
		fill_fauna_encounter()
		shell.wildlife_summary(state,TrackLog)
		shell.restore_focus.call_deferred()
	if page=="relay-chart":
		fill_relay_chart()
	if page=="camp-garden":
		fill_camp_garden()
	if page=="botany":
		fill_botany()
	if page=="opening-routes":
		shell.opening_route_cards()
		shell.restore_focus.call_deferred()
	if page == "kit":
		shell.begin_kit(state,not inside_shelter)
		shell.stock_summary(state)
		shell.kit_column("survivor")
		shell.survivor_summary(state,avatar.carried_tool)
		if not inside_shelter:
			var eat_button: Button = shell.button("kit-eat","Eat berries  ·  %d/100  +%d" % [state.food,mini(20,100-state.food)],"")
			eat_button.icon = preload("res://presentation/icons/berries.svg")
			eat_button.disabled = state.food >= 100 or state.count("berries") < 1
			eat_button.tooltip_text = "Food already full." if state.food >= 100 else ("No berries in pack." if state.count("berries") < 1 else "Consume one berry.")
			var drink_button: Button = shell.button("kit-drink","Drink water  ·  %d/100  +%d" % [state.water,mini(35,100-state.water)],"")
			drink_button.icon = preload("res://presentation/icons/water.svg")
			drink_button.disabled = state.water >= 100 or state.count("water") < 1
			drink_button.tooltip_text = "Hydration already full." if state.water >= 100 else ("No water in pack." if state.count("water") < 1 else "Consume one water.")
			shell.pin_supply_action(eat_button)
			shell.pin_supply_action(drink_button)
		if not inside_shelter and state.occupied=="overworld":
			shell.button("opening-routes","Choose a direction (optional)","⌖")
		if integrated and FieldChart.known(state):
			shell.button("relay-chart","Field chart | Wind Survey","+")
		if is_instance_valid(builder) and state.world().buildings.has("bench"):
			shell.button("build-mode","Field construction","▧")
		shell.button("wildlife","Wildlife notes","•")
		if not inside_shelter: shell.button("flora-field","Botanical field atlas · 92 varieties","")
		shell.button("discovery-index","Discovery & Invention","")
		shell.button("technology","Technology Atlas","")
		shell.button("kit-asag","Science atlas / ASAG","◇")
		shell.button("resume","Back to expedition","↩")
		shell.kit_column("craft")
		for recipe in State.RECIPES:
			if state.world().buildings.has(recipe):
				continue
			var part: Button = shell.button("craft-"+recipe,"Craft "+recipe.capitalize(),"")
			var reason: String = "Leave the shelter before crafting." if inside_shelter else state.craft_status(recipe)
			shell.style_recipe(part,recipe,reason.is_empty())
			part.text += "\n"+("Ready to craft" if reason.is_empty() else reason)
			if not reason.is_empty():
				part.add_theme_color_override("font_color",Color("#e1c29b"))
			var caution:String=""
			if not state.world().buildings.has("axe") and recipe in ["camp","bench","kiln"] and reason.is_empty():
				caution=" · Uses first-tool supplies; recover more on foot if needed."
			part.focus_entered.connect(func() -> void:
				if shell.feedback_kind.is_empty():
					shell.badge.text = ("Ready to craft."+caution if reason.is_empty() else reason))
			part.tooltip_text = "Ready to craft" if reason.is_empty() else reason
			shell.decorate_recipe(part,recipe,reason,state)
		shell.finish_recipe_summary(state,not inside_shelter)
		shell.restore_focus.call_deferred()

func fill_fauna_encounter() -> void:
	if not is_instance_valid(fauna_encounter) or inside_shelter: return
	var info:=Label.new()
	info.text="Field encounters · %d species · Observed this world session: %d/%d\nMobile wildlife and specialist studies. Extinct animals are fictional previews."%[fauna_encounter.ids.size(),fauna_encounter.session_observations.size(),fauna_encounter.ids.size()]
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	shell.body.add_child(info)
	var search:=LineEdit.new()
	search.placeholder_text="Search English, Arabic or scientific name"
	shell.body.add_child(search)
	var pick:=OptionButton.new()
	pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	shell.body.add_child(pick)
	var rebuild:=func(query: String) -> void:
		pick.clear()
		var matches: Array[String]=fauna_encounter.matching(query)
		var selected: int=-1
		for id: String in matches:
			pick.add_item(fauna_encounter.label_for(id))
			var index: int=pick.item_count-1
			pick.set_item_metadata(index,id)
			if id==fauna_encounter.selected_id: selected=index
		if pick.item_count>0:
			pick.select(maxi(0,selected))
			fauna_encounter.selected_id=str(pick.get_item_metadata(pick.selected))
		else:
			fauna_encounter.selected_id=""
	pick.item_selected.connect(func(index: int) -> void: fauna_encounter.selected_id=str(pick.get_item_metadata(index)))
	search.text_changed.connect(rebuild)
	rebuild.call("")
	var notice:=Label.new()
	notice.text=fauna_encounter.status
	if is_instance_valid(wildlife_stream): notice.text+="\nWorld wildlife: "+str(wildlife_stream.metrics())
	if not fauna_encounter.session_observations.is_empty():
		for observed_id in fauna_encounter.session_observations:
			var evidence: Dictionary=fauna_encounter.session_observations[observed_id]
			notice.text+="\nObserved: "+fauna_encounter.label_for(observed_id)+" · "+str(evidence.observed_state)+" · "+str(evidence.medium)
	notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	shell.body.add_child(notice)
	shell.button("fauna-encounter","Observe selected species in the world","+",true)
	shell.button("fauna-clear","End experimental encounter","×")

func fill_flora_field() -> void:
	shell.headline.text="Botanical field atlas"
	shell.standfirst.text="Explore provisional plants in the world or cultivate all catalog varieties at the camp nursery."
	if not is_instance_valid(flora_field) or inside_shelter:
		shell.button("back-kit","Back to Field Kit","<")
		return
	var info:=Label.new()
	info.text="%d catalog varieties · Trees, fruit, vegetables, grains, herbs and wild plants."%flora_field.ids.size()
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	shell.body.add_child(info)
	var search:=LineEdit.new()
	search.placeholder_text="Search name, scientific name or category"
	shell.body.add_child(search)
	var pick:=OptionButton.new()
	pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	shell.body.add_child(pick)
	var rebuild:=func(query: String) -> void:
		pick.clear()
		var matches: Array[String]=flora_field.matching(query)
		var selected: int=-1
		for id: String in matches:
			pick.add_item(flora_field.label_for(id))
			var index: int=pick.item_count-1
			pick.set_item_metadata(index,id)
			if id==flora_field.selected_id: selected=index
		if pick.item_count>0:
			pick.select(maxi(0,selected))
			flora_field.selected_id=str(pick.get_item_metadata(pick.selected))
		else: flora_field.selected_id=""
	pick.item_selected.connect(func(index: int) -> void: flora_field.selected_id=str(pick.get_item_metadata(index)))
	search.text_changed.connect(rebuild)
	rebuild.call("")
	var notice:=Label.new()
	notice.text=flora_field.status
	notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	shell.body.add_child(notice)
	shell.button("flora-field-observe","Observe selected plant on clear ground","+",true)
	shell.button("flora-field-clear","End plant study","×")
	shell.button("back-kit","Back to Field Kit","<")
	shell.restore_focus.call_deferred()

func fill_relay_chart() -> void:
	var work: Dictionary=state.world().get("field_survey",{})
	if work.get("returned",false):
		shell.standfirst.text="The gauge readings opened a refillable cistern at the station."
		var seconds:=maxi(0,int(work.get("next_water",0))-state.tick)
		shell.badge.text="Water ready to collect" if seconds==0 else "Refilling: %d active seconds" % seconds
		shell.button("relay-water","Pin the survey cistern",">",true)
		if state.world().buildings.has("camp"):
			shell.button("relay-garden","Pin the camp berry bed",">")
	elif work.get("read",false) or not str(work.get("route","")).is_empty():
		var read: bool=work.get("read",false)
		shell.standfirst.text="Return the reading to the field station." if read else "Bearing recorded. Follow the remaining stakes to the glass gauge."
		shell.button("relay-survey","Pin the field station" if read else "Pin the glass gauge",">",true)
	else:
		shell.standfirst.text="Optional survey west of the refuge. Follow the field stakes to a glass gauge and return its readings."
		shell.button("relay-ridge","Sheltered ridge | No materials",">",true)
		shell.button("relay-wind","Wind Cut | Time the lull or rig a handline",">")
		shell.badge.text="Handline: 2 wood + 1 fiber  |  In pack: %d wood, %d fiber" % [state.count("wood"),state.count("fiber")]
	if FieldChart.can_pin(state,relay_course):
		shell.button("relay-unpin","Clear the compass pin","-")
	shell.button("back-kit","Back to Field Kit","<")
	shell.restore_focus.call_deferred()

func fill_camp_garden() -> void:
	var farm: Dictionary=state.world().farm
	shell.standfirst.text="Drink from your pack, or use a water and a berry to grow food."
	shell.badge.text="Pack: %d water / %d berries  |  Thirst: %d/100" % [state.count("water"),state.count("berries"),state.water]
	if int(farm.harvest)>0 or (int(farm.seeds)>0 and int(farm.water)>0):
		shell.badge.text+="  |  "+CampGarden.crop_status(farm,state.tick)+" (expedition time)"
	var plant_btn: Button=shell.button("garden-plant","Plant | 1 berry + 1 water","+",true)
	plant_btn.disabled=state.count("berries")<1 or state.count("water")<1
	var harvest_btn: Button=shell.button("garden-harvest","Collect harvest | %d ready" % int(farm.harvest),">")
	harvest_btn.disabled=int(farm.harvest)==0
	var drink_btn: Button=shell.button("garden-drink","Drink | 1 water",">")
	drink_btn.disabled=state.count("water")<1 or state.water>=100
	shell.button("botany-open","Botanical nursery · 92 varieties","")
	shell.button("resume","Back to expedition","<")
	shell.restore_focus.call_deferred()

func fill_botany() -> void:
	var rules: RefCounted=state.flora
	var w: Dictionary=state.world()
	var d: Dictionary=rules.data(w)
	var ids: Array=rules.catalog.definitions.keys()
	var selected: Dictionary=rules.catalog.definitions[flora_selection]
	shell.standfirst.text="Select a crop and a bed. One water supports 60 growth ticks."
	shell.badge.text="Water %d  |  Fiber %d  |  %s ×%d"%[state.count("water"),state.count("fiber"),selected.name.en,state.count(selected.game.harvest_item)]
	var nav:=HBoxContainer.new()
	shell.body.add_child(nav)
	var page_count: int=ceili(float(ids.size())/8.0)
	flora_page=clampi(flora_page,0,maxi(0,page_count-1))
	for entry: Array in [["botany-prev","‹"],["botany-next","%d/%d  ›"%[flora_page+1,page_count]],["botany-back","Back"]]:
		var b: Button=shell.button(entry[0],entry[1],"",false,nav)
		b.custom_minimum_size=Vector2(76,36)
		b.disabled=(entry[0]=="botany-prev" and flora_page==0) or (entry[0]=="botany-next" and flora_page>=page_count-1)
	var cards:=GridContainer.new()
	cards.columns=4
	shell.body.add_child(cards)
	for i: int in range(flora_page*8,mini(ids.size(),flora_page*8+8)):
		var id: String=ids[i]
		var species: Dictionary=rules.catalog.definitions[id]
		var b: Button=shell.button("botany-species:"+id,str(species.name.en),"",id==flora_selection,cards)
		b.custom_minimum_size=Vector2(88,62)
		b.add_theme_font_size_override("font_size",13)
		b.icon=load("res://flora/icons/%s.svg"%id)
		b.add_theme_constant_override("icon_max_width",32)
		b.tooltip_text="%s · %s"%[species.name.ar,species.taxon]
	var beds:=GridContainer.new()
	beds.columns=2
	shell.body.add_child(beds)
	for slot: String in rules.SLOTS:
		var text: String="Bed %d · empty"%(int(slot)+1)
		if d.plots.has(slot):
			var plot: Dictionary=d.plots[slot]
			text="Bed %d · %s · %d%% · water %d"%[int(slot)+1,rules.catalog.definitions[plot.species].name.en,int(float(plot.progress)/float(plot.target)*100.0),int(d.water[slot])]
		var bed: Button=shell.button("botany-slot:"+slot,text,"",slot==flora_slot,beds)
		bed.custom_minimum_size=Vector2(120,38)
		bed.add_theme_font_size_override("font_size",14)
	var active: bool=d.plots.has(flora_slot)
	if active:
		var plant: Dictionary=d.plots[flora_slot]
		var current: Dictionary=rules.catalog.definitions[plant.species]
		var h: Button=shell.button("botany-harvest","Harvest "+str(current.name.en),"",true)
		h.disabled=rules.stage(w,flora_slot)!=4
		var water_btn: Button=shell.button("botany-water","Irrigate · 1 water","")
		water_btn.disabled=rules.stage(w,flora_slot)==4 or int(d.water[flora_slot])>60 or state.count("water")<1
		if flora_clear_pending==flora_slot:
			shell.button("botany-cancel","Keep plant","",true)
			shell.button("botany-confirm-clear","Confirm removal · no refund","")
		else:
			shell.button("botany-clear","Remove plant…","")
	else:
		var select_btn: Button=shell.button("botany-plant","Plant "+str(selected.name.en)+" · 1 fiber + 1 water","",true)
		select_btn.icon=load("res://flora/icons/%s.svg"%selected.id)
		select_btn.disabled=state.count("water")<1 or state.count("fiber")<1 or (selected.category in ["forest","orchard"] and not w.buildings.has("bench"))
	if rules.consumption(flora_selection)=="fresh":
		var consume: Button=shell.button("botany-eat","Eat %s ×%d"%[selected.name.en,state.count(selected.game.harvest_item)],"")
		consume.disabled=not rules.can_eat(state,flora_selection)
	shell.restore_focus.call_deferred()
	if flora_clear_pending==flora_slot:
		shell.focus_action.call_deferred("botany-cancel")

func botany_action(action: String) -> void:
	if not is_instance_valid(garden) or not garden.near(player.position):
		return
	if action=="botany-open" and shell.current=="camp-garden":
		show_shell("botany")
		return
	if shell.current!="botany":
		return
	var rules: RefCounted=state.flora
	var notice := ""
	if action not in ["botany-clear","botany-confirm-clear","botany-cancel"]: flora_clear_pending=""
	if action.begins_with("botany-slot:"):
		var slot:=action.trim_prefix("botany-slot:")
		if slot in rules.SLOTS: flora_slot=slot
	elif action.begins_with("botany-species:"):
		var id:=action.trim_prefix("botany-species:")
		if rules.catalog.definitions.has(id): flora_selection=id
	else:
		match action:
			"botany-back":
				show_shell("camp-garden")
				return
			"botany-prev": flora_page-=1
			"botany-next": flora_page+=1
			"botany-plant": notice="Planted." if rules.plant(state,flora_slot,flora_selection) else "Planting unavailable."
			"botany-water": notice="Irrigated." if rules.irrigate(state,flora_slot) else "Irrigation unavailable."
			"botany-clear": flora_clear_pending=flora_slot
			"botany-cancel": flora_clear_pending=""
			"botany-confirm-clear":
				if flora_clear_pending==flora_slot:
					notice="Bed cleared." if rules.remove(state,flora_slot) else "Already empty."
				flora_clear_pending=""
			"botany-eat": notice="Fresh produce eaten." if rules.eat(state,flora_selection) else "This stock is not ready to eat."
			"botany-harvest":
				var receipt: Dictionary=rules.harvest(state,flora_slot)
				if receipt.is_empty():
					notice="Not ready to harvest."
				else:
					notice="Harvested %d %s"%[receipt.quantity,receipt.name]
					soundscape.reward(true)
	garden.refresh()
	show_shell("botany")
	if not notice.is_empty():
		set_message(notice)
		shell.badge.text=notice+"  |  "+shell.badge.text

func camp_garden_action(action: String) -> void:
	if shell.current!="camp-garden" or not is_instance_valid(garden) or not garden.near(player.position):
		return
	match action:
		"garden-plant":
			if state.plant():
				set_message("Berry bed watered. One berry and one water planted.")
				soundscape.reward(true)
			else:
				set_message("Planting needs camp, one berry and one water.")
		"garden-harvest":
			var amount:=CampGarden.collect(state)
			if amount>0:
				var detail:String="Harvested %d berries. Water and seed produced a new crop." % amount
				if not finish_opening_course("food",detail): set_message(detail)
				soundscape.reward(false)
			else:
				set_message("No ripe berries yet. Growth uses expedition time.")
		"garden-drink":
			if CampGarden.drink(state):
				set_message("Drank one water.")
			else:
				set_message("Hydration already full." if state.water>=100 else "No water in the pack.")
	garden.refresh()
	resume_game()

func fill_works_menu(page: String) -> void:
	var e := Works.read(state)
	var banner: String=Works.status(e)
	shell.standfirst.text=("%s | Source %d/16 | Pump cycles %s | Harvests %d" % ["Buffer" if e.get("buffered",false) else "Direct",e.get("source",0),Works.goal_label(int(e.get("flow",0)),8),e.get("harvests",0)]) if page=="works-ops" else "Fit real modules, then route the circuit from Operations."
	if page=="works":
		for id: String in Works.MODULES:
			var bill := PackedStringArray()
			for material in Works.COST[id]:
				bill.append("%s %d/%d" % [material,state.count(material),Works.COST[id][material]])
			var row: Button = shell.button("works-install-"+id,"%s   %s" % [Works.NAMES[id]," • ".join(bill)],"+")
			row.custom_minimum_size.y=38
			row.disabled=e.get("built",{}).has(id)
			var reason := Works.place_status(state,id)
			row.tooltip_text="Ready to install." if reason.is_empty() else reason
		shell.button("works-ops","Operations and circuit","›",true)
	else:
		for pair: Array in [["route","Switch direct / buffered circuit"],["enable","Stop works" if e.get("enabled",false) else "Start works"],["water","Load packed water"],["intake","Toggle field cistern feed"],["seed","Plant berry seed"],["harvest","Collect produce"]]:
			var row: Button=shell.button("works-"+str(pair[0]),pair[1],"·")
			row.custom_minimum_size.y=38
		shell.button("works-page","Back to foundations","‹")
	shell.pin_works_return(shell.button("resume","Return to the shore · advance world time","",true))
	shell.works_dashboard(e,Works,page=="works-ops",state.world().buildings.has("beacon"))
	shell.badge.text=banner
	shell.restore_focus.call_deferred()

func unlock_mouse() -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func resume_game() -> void:
	camera.make_current()
	expedition_started = true
	shell.hide()
	_refresh_ui()
	if DisplayServer.get_name() != "headless" and not using_pad and not is_test:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func reset_contact() -> void:
	exhaustion_phase=""
	exhaustion_elapsed=0.0
	mountain.reset()
	if is_instance_valid(body_collider):
		contact.reset(body_collider)
	pending_mantle=false
	recenter_time=0.0

func story_playing() -> bool:
	return is_instance_valid(screen_story) and screen_story.playing

func begin_opening() -> void:
	if not integrated or not inside_shelter or state.intro_complete or story_playing():
		return
	expedition_started=false
	shell.hide()
	asag.hide()
	hud.hide()
	unlock_mouse()
	screen_story.begin(prefs.values.reduced_motion)

func complete_opening() -> void:
	if state.intro_complete:
		return
	inside_shelter=false
	state.intro_complete=true
	# Frame the near reed bed and distant sealed arch as separate depth layers.
	var heading:float=CourseGuide.opening_heading(Vector2.ZERO,Vector2(STARTER[13][0],STARTER[13][1]),GATE)
	yaw.rotation.y=heading
	avatar.rotation.y=heading
	pitch.rotation.x=-.16
	load_world()
	camera.make_current()
	hud.show()
	set_message("An old arch stands inland. The shore is yours to explore.")
	resume_game()

func start_new_expedition() -> void:
	relay_course=""
	opening_course=""
	# Every new expedition gets a separate folder. The older profile stays selectable.
	prefs.active_profile = prefs.new_id()
	save_store = Checkpoint.new()
	save_store.folder = qa_campaign_folder if is_test and integrated and not qa_campaign_folder.is_empty() else prefs.folder(prefs.active_profile)
	profile_has_save = false
	state.start(54321 if is_test else FIRST_LIGHT_SEEDS.pick_random())
	task_elapsed=0.0
	start_intro()
	if integrated:
		begin_opening()
	else:
		resume_game()

func choose_profile(id: String) -> void:
	if not prefs.valid_profile(id) or is_test:
		return
	var candidate := Checkpoint.new()
	candidate.folder = prefs.folder(id)
	if not candidate.load_data(state):
		shell.badge.text = "This checkpoint could not be verified; existing files were not changed."
		return
	relay_course=""
	opening_course=""
	prefs.active_profile = id
	save_store = candidate
	profile_has_save = true
	prefs.write()
	if state.intro_complete:
		load_world()
	else:
		start_intro()
		if integrated:
			begin_opening()
			return
	resume_game()

func route_menu(action: String) -> void:
	if action.begins_with("kit-produce:"):
		if shell.current=="kit" and shell.visible and not inside_shelter:
			var item:=action.trim_prefix("kit-produce:")
			if state.flora.item_valid(item) and state.flora.eat(state,item.trim_suffix("_produce")):
				set_message("Fresh produce eaten.")
				show_shell("kit")
		return
	if action.begins_with("botany-"):
		botany_action(action)
		return
	match action:
		"new": start_new_expedition()
		"continue","resume":
			if integrated and inside_shelter and not state.intro_complete:
				begin_opening()
			else:
				resume_game()
		"discovery-index":
			if shell.current!="discovery-index":show_shell("discovery-index")
		"discovery-craft":
			if shell.current=="discovery-index":
				show_shell("kit")
				shell.focus_kit_section.call_deferred("craft")
		"discovery-map":
			if shell.current=="discovery-index":
				if inside_shelter or not is_instance_valid(atlas):
					shell.badge.text="Leave the shelter to open the expedition map."
				else:
					resume_game()
					atlas.open_map()
		"flora-field": show_shell("flora-field")
		"flora-field-observe":
			if shell.current=="flora-field" and not inside_shelter and is_instance_valid(flora_field):
				if flora_field.observe(self,flora_field.selected_id):
					set_message(flora_field.status)
					resume_game()
				else: shell.badge.text=flora_field.status
		"flora-field-clear":
			if shell.current=="flora-field" and is_instance_valid(flora_field):
				flora_field.clear_study()
				show_shell("flora-field")
		"wildlife": show_shell("wildlife")
		"fauna-encounter":
			if shell.current=="wildlife" and not inside_shelter and is_instance_valid(fauna_encounter):
				if fauna_encounter.encounter(self,fauna_encounter.selected_id):
					set_message(fauna_encounter.status)
					resume_game()
				else: shell.badge.text=fauna_encounter.status
		"fauna-clear":
			if shell.current=="wildlife" and is_instance_valid(fauna_encounter):
				fauna_encounter.clear()
				show_shell("wildlife")
		"relay-chart":
			if integrated and FieldChart.known(state):
				show_shell("relay-chart")
		"relay-ridge","relay-wind","relay-water","relay-survey","relay-garden":
			var course:=action.trim_prefix("relay-")
			if integrated and FieldChart.can_pin(state,course):
				relay_course=course
				opening_course=""
				resume_game()
		"scope-eye","scope-lens":
			if shell.current=="shore-view" and is_instance_valid(quartz_lookout):
				var zoom: bool=action=="scope-lens" and state.world().buildings.has("lens")
				quartz_lookout.view(zoom)
				shell.badge.text="Quartz lens fitted | Same position, narrower field of view." if zoom else "Unaided view | Survey the headland."
		"garden-plant","garden-harvest","garden-drink": camp_garden_action(action)
		"kit-eat","kit-drink":
			if shell.current == "kit" and shell.visible and not inside_shelter:
				var material := "berries" if action == "kit-eat" else "water"
				var before: int = state.count(material)
				var detail := consume_supply(material)
				var consumed: bool = state.count(material)<before
				set_message(detail)
				show_shell("kit")
				shell.action_feedback("success" if consumed else "blocked",detail,material)
				shell.supply_focus.call_deferred(material,action)
		"relay-unpin":
			relay_course=""
			resume_game()
		"opening-routes": show_shell("opening-routes")
		"opening-tools","opening-food","opening-coast","opening-free":
			opening_course=action.trim_prefix("opening-")
			if opening_course=="free": opening_course=""
			relay_course=""
			if opening_course=="tools" and state.world().buildings.has("axe"):
				finish_opening_course("tools","Your first tool is ready. Use it on timber or choose another expedition.")
			else:
				set_message("Custom bearing cleared. Automatic hints follow your settings." if opening_course.is_empty() else "Bearing selected. Change or clear it in your kit.")
			resume_game()
		"back-kit": show_shell("kit")
		"technology":
			if shell.visible and shell.current in ["kit","discovery-index"]:
				show_shell("technology")
		"kit-asag":
			if shell.current in ["kit","discovery-index"] and shell.visible:
				asag_from_kit = true
				shell.hide()
				handle_key(KEY_J)
		"works-ops": show_shell("works-ops")
		"works-page": show_shell("works")
		"build-mode":
			if is_instance_valid(builder):
				if not builder.active:
					set_message(builder.toggle())
				resume_game()
		"settings","controls":
			shell.return_page = "pause" if expedition_started else "title"
			show_shell(action)

		"saves":
			shell.return_page = "title"
			show_shell("saves")
		"toggle-guidance":
			update_preference("exploration_hints",not prefs.values.exploration_hints)
			show_shell("pause")
			shell.focus_action.call_deferred("toggle-guidance")
		"back": show_shell(shell.return_page)
		"reset-settings":
			if shell.current=="settings":
				for key: String in Prefs.OPTIONS:
					prefs.update(key,Prefs.OPTIONS[key])
				apply_settings()
				show_shell("settings")
				var saved: bool = is_test or prefs.write()
				shell.action_feedback("success" if saved else "blocked","Default settings restored." if saved else "Defaults applied for this session; could not save.")
		"save":
			if terrain_job!=null:
				shell.badge.text="Resume briefly to finish the terrain edit before saving."
			elif request_save():
				shell.action_feedback("success","Checkpoint saved.")
			elif integrated and not save_pose_clear():
				shell.badge.text="Stand clear of the low roof or finish climbing before saving."
			else:
				shell.action_feedback("blocked","Could not write checkpoint.")
		"title":
			if terrain_job!=null:
				shell.badge.text="Resume briefly to finish the terrain edit before saving."
			elif request_save():
				expedition_started = false
				show_shell("title")
			else:
				shell.action_feedback("blocked","The checkpoint was not written. You are still in your expedition.")
		"quit":
			get_tree().quit()
		_:
			if action.begins_with("tech-inspect-") and shell.visible and shell.current=="technology":
				var target: String=action.trim_prefix("tech-inspect-")
				if target in ["sample_quartz","optics"]:
					show_shell("kit")
					route_menu("kit-asag")
				elif State.RECIPES.has(target) and not state.world().buildings.has(target):
					show_shell("kit")
					shell.inspect_blueprint(target)
					shell.last_action="craft-"+target
				return
			if action.begins_with("works-") and is_instance_valid(works_view) and works_view.near(player.position):
				var page: String=shell.current
				var e:=Works.read(state)
				var had: int=e.get("built",{}).size()
				var previous_route: bool=e.get("buffered",false)
				var detail := Works.act(state,action.trim_prefix("works-"))
				e=Works.read(state)
				if had!=e.get("built",{}).size() or previous_route!=e.get("buffered",false):
					works_view.refresh()
				show_shell(page)
				shell.badge.text=detail
				return
			if action.begins_with("craft-"):
				var id := action.substr(6)
				if not inside_shelter and state.craft(id):
					build_markers()
					var earned:String = craft_feedback(id)
					show_shell("kit")
					shell.action_feedback("success",earned,id)
				else:
					shell.action_feedback("blocked","Leave the shelter before crafting." if inside_shelter else state.craft_status(id),id if State.RECIPES.has(id) else "")
					soundscape.menu_denied()

func craft_feedback(id:String) -> String:
	avatar.p04_event("Craft")
	var earned:String="Field axe ready · Aim at standing timber" if id=="axe" else ("Stone hammer ready · Aim at a rock seam or quartz" if id=="hammer" else "%s built." % id.capitalize())
	if id in ["axe","hammer"]: avatar.carry(id)
	hud.craft_receipt(id)
	if id!="axe" or not finish_opening_course("tools",earned): set_message(earned)
	soundscape.reward(true)
	return earned

func back_or_pause() -> void:
	if is_instance_valid(atlas) and atlas.full:
		atlas.close_map()
		return
	if asag.visible:
		asag.hide()
		if asag_from_kit:
			show_shell("kit")
		elif expedition_started:
			resume_game()
		return
	if shell.visible:
		match shell.current:
			"pause","kit","shore-view": resume_game()
			"wildlife","flora-field","opening-routes","relay-chart","technology","discovery-index": show_shell("kit")
			"camp-garden": resume_game()
			"botany": show_shell("camp-garden")
			"works","foundation-finale": resume_game()
			"works-ops": show_shell("works")
			"settings","controls","saves": show_shell(shell.return_page)
		return
	show_shell("pause")

func set_message(value: String) -> void:
	message = value
	if is_instance_valid(hud):
		hud.announce(value)
		_refresh_ui()

# A precise, visible crate target may outrank proximity-only interfaces.
func aimed_push_crate() -> bool:
	if not is_instance_valid(loose_props) or shell.visible or asag.visible or tide.zone!=Tide.Zone.DRY:
		return false
	# Physical range and player-side visibility remain authoritative.
	var crate: RigidBody3D=loose_props.push_candidate(player,-yaw.global_basis.z)
	if crate==null:
		return false
	# Resolve the surface actually under the reticle, not a broad screen-space
	# circle around the crate center. A foreground rock or wall wins the ray.
	var center:=get_viewport().get_visible_rect().size*.5
	var from:=camera.project_ray_origin(center)
	var ray:=PhysicsRayQueryParameters3D.create(from,from+camera.project_ray_normal(center)*12.,37,[player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.collider==crate

# One resolved action is used by both the prompt and the E/X/right-click handler.
func interaction_choice(aimed:int) -> Dictionary:
	if inside_shelter:
		var here:=Vector2(player.position.x,player.position.z)
		if here.distance_to(Prologue.BOOKS)<1.8:
			return {"kind":"intro","text":"Inspect the library"}
		if here.distance_to(Prologue.DOOR)<1.8:
			return {"kind":"intro","text":"Open the bulkhead" if read_shelf else "Read the books first"}
		return {}
	# Exact collision hit takes precedence over the resource proximity cone
	# and the nearby garden. Off-reticle crates never steal other actions.
	if is_instance_valid(builder) and not builder.door_prompt().is_empty():return {"kind":"p08-door","text":builder.door_prompt()}
	if aimed_push_crate():
		return {"kind":"push-crate","text":loose_props.action_text()}
	if aimed>=0 and resource_reachable(aimed):
		return {"kind":"resource","index":aimed,"text":fieldcraft.prompt(aimed,using_pad,true)}
	if is_instance_valid(quartz_lookout) and quartz_lookout.at_observation(player.position):
		return {"kind":"lookout","text":"Look from the survey stand"}
	if is_instance_valid(quartz_lookout) and quartz_lookout.at_marker(player.position):
		return {"kind":"shore-mark","text":"Inspect the old shore mark"}
	if is_instance_valid(shore_span) and shore_span.in_range(player.position) and not shore_span.installed():
		return {"kind":"bridge","text":shore_span.prompt(using_pad)}
	if is_instance_valid(stone_relay) and stone_relay.visible and not stone_relay.taken() and stone_relay.at_cache(player.position):
		return {"kind":"relay","text":"Recover field supplies"}
	if is_instance_valid(works_view) and works_view.near(player.position):
		return {"kind":"works","text":"Open Foundation Works"}
	if is_instance_valid(garden) and garden.near(player.position):
		return {"kind":"garden","text":"Tend berry bed"}
	if near_gateway() and can_file_trial():
		return {"kind":"trial","text":"File the foundation trial"}
	if is_instance_valid(field_survey):
		var survey_action:String=field_survey.prompt(player.position)
		if not survey_action.is_empty():
			return {"kind":"survey","text":survey_action}
	var subject:=nearest_observable()
	if subject!=null:
		return {"kind":"wildlife","subject":subject,"text":"Record wildlife observation"}
	var nearby:=near_resource()
	if nearby>=0:
		return {"kind":"resource","index":nearby,"text":fieldcraft.prompt(nearby,using_pad,false)}
	if state.world().farm.harvest>0 and Vector2(player.position.x-2,player.position.z-1).length()<3.0:
		return {"kind":"harvest","text":"Collect harvest"}
	if is_instance_valid(flora_field) and not flora_field.nearest_description(player.global_position).is_empty():
		return {"kind":"flora-study","text":"Inspect botanical specimen"}
	var recovery:=IslandRecovery.nearest(self)
	if recovery!=null:
		var row:Dictionary=recovery.get_meta(IslandRecovery.META)
		return {"kind":"island-recovery","text":"Inspect sealed cache" if row.sealed else "Recover field cache"}
	if near_gateway() and not is_gateway_open():
		return {"kind":"arch-note","text":"Inspect sealed arch"}
	if is_instance_valid(loose_props) and loose_props.packed_state() and tide.zone==Tide.Zone.DRY:
		return {"kind":"rebuild-crate","text":"Rebuild packed crate on clear ground"}
	return {}

func execute_interaction(choice:Dictionary) -> void:
	if not exhaustion_phase.is_empty():return
	match str(choice.get("kind","")):
		"intro": intro_interact()
		"p08-door": set_message(builder.toggle_door(builder.aim_piece()))
		"flora-study":
			if is_instance_valid(flora_field):
				var detail: String=flora_field.nearest_description(player.global_position)
				if not detail.is_empty(): set_message(detail)
		"island-recovery":
			var recovered:=IslandRecovery.interact(self)
			if not recovered.is_empty():set_message(recovered)
		"resource": fieldcraft.request(int(choice.index))
		"lookout":
			if is_instance_valid(quartz_lookout) and quartz_lookout.at_observation(player.position):
				show_shell("shore-view")
				if finish_opening_course("coast","Shore lookout reached. The ridge catches the wind; the lower trail offers shelter. Explore either way."):
					soundscape.reward(true)
		"shore-mark": set_message("A wave scratched into the old sill. The entry faces away from the wind. Try the same shelter principle at the field station west of camp.")
		"bridge":
			if is_instance_valid(shore_span):
				var was_installed:bool=shore_span.installed()
				var result:String=shore_span.repair(player.position)
				if not result.is_empty(): set_message(result)
				if not was_installed and shore_span.installed():
					avatar.p04_event("Build")
					soundscape.reward(true)
		"relay":
			var recovered:String=stone_relay.interact(player.position)
			if not recovered.is_empty(): set_message(recovered)
		"push-crate":
			if is_instance_valid(loose_props) and loose_props.push_crate(player,-yaw.global_basis.z):
				avatar.p04_event("Push")
				if loose_props.push_mode=="salvage":
					avatar.place_gesture()
				else: set_message("Pushing crate. Checking movement...")
		"rebuild-crate":
			if is_instance_valid(loose_props) and loose_props.rebuild_crate(player,-yaw.global_basis.z): avatar.place_gesture()
			else: set_message("Cannot rebuild here. Aim at clear, level ground away from the workshop.")
		"works": show_shell("works")
		"garden": show_shell("camp-garden")
		"trial": file_trial()
		"arch-note":
			if near_gateway() and not is_gateway_open():
				var clue:String=CourseGuide.arch_note(state.world().buildings.has("lens"),state.knowledge.get("optics_tested",false),state.world().buildings.has("beacon"))
				if is_instance_valid(quartz_lookout) or not finish_opening_course("coast",clue): set_message(clue)
		"survey":
			var detail:String=field_survey.interact(player.position)
			if not detail.is_empty(): set_message(detail)
		"wildlife":
			if is_instance_valid(choice.get("subject")) and choice.subject in fauna and not inside_shelter and tide.zone!=Tide.Zone.SWIM:
				var note:String=choice.subject.observe()
				if not note.is_empty():
					set_message(note)
					soundscape.reward(false)
				else: set_message("Observation interrupted. Keep a quiet distance and a clear view.")
		"harvest":
			if Vector2(player.position.x-2,player.position.z-1).length()<3.0:
				var amount:int=CampGarden.collect(state)
				if amount>0:
					var detail:String="Harvested %d berries. Water and seed produced a new crop."%amount
					if not finish_opening_course("food",detail): set_message(detail)
					soundscape.reward(false)

func crossing_ahead(here:Vector2) -> bool:
	return is_instance_valid(shore_span) and CourseGuide.crossing_ahead(here,shore_span.live,shore_span.installed(),ShoreSpan.BX)

# Optional route completion changes only session-local guidance; no XP, items or save flags.
func finish_opening_course(course:String,detail:String) -> bool:
	if opening_course!=course or state.occupied!="overworld": return false
	opening_course=""
	set_message(detail)
	return true

func opening_waypoint(here:Vector2) -> Dictionary:
	if state.occupied!="overworld" or opening_course.is_empty():
		return {}
	if opening_course=="tools":
		if state.world().buildings.has("axe"): return {}
		return Bearing.target(state,here,GATE,Vector2(STARTER[5][0],STARTER[5][1]),STARTER)
	if opening_course=="food":
		var farm:Dictionary=state.world().farm
		if is_instance_valid(garden) and (int(farm.harvest)>0 or (int(farm.seeds)==0 and state.count("water")>0 and state.count("berries")>0)):
			return {"title":"Camp berry bed","at":CampGarden.SITE}
		if int(farm.seeds)>0 and int(farm.water)>0: return {}
		if not state.world().buildings.has("camp") and state.count("water")>0 and state.count("berries")>0:
			var supplies:Dictionary=CourseGuide.supply_target(state,here,STARTER,[11,12,15,16],State.RECIPES.camp)
			if (supplies.is_empty() or str(supplies.get("title","")).contains("regrows")) and is_instance_valid(stone_relay) and stone_relay.visible and not stone_relay.taken() and not state.craft_status("camp").is_empty():
				return {"title":"Stone Relay • free supplies via east walkway","at":StoneRelay.SIDE_END}
			return supplies
		return CourseGuide.food_target(state,here,STARTER,[7,8])
	if opening_course=="coast":
		if crossing_ahead(here):
			var lower:Dictionary=ShoreSpan.lower_route_target(here)
			if not lower.is_empty(): return lower
			return {"title":"Broken crossing • lower path or bridge","at":Vector2(ShoreSpan.WEST,ShoreSpan.Z)}
		if is_instance_valid(quartz_lookout):
			return {"title":"Shore lookout • observe the coast","at":QuartzLookout.OBS}
		return {"title":"Old stone arch • explore","at":GATE}
	return {}

func _refresh_ui() -> void:
	var aimed:=aimed_resource() if not inside_shelter else -1
	contact_marker.visible=aimed>=0 and (fieldcraft.pending<0 or fieldcraft.pending==aimed) and not shell.visible and not asag.visible and (not is_instance_valid(builder) or not builder.active)
	var gear:String=avatar.carried_tool
	var owned:Dictionary=state.world().buildings
	if not owned.has(gear):
		gear="axe" if owned.has("axe") else ("hammer" if owned.has("hammer") else "")
	if contact_marker.visible:
		var type:String=fieldcraft.kind(aimed)
		contact_marker.global_position=resource_contact(aimed)+Vector3.UP*(.52 if type=="wood" else .43)
		if type=="":
			contact_marker.text="◇"
			contact_marker.modulate=Color("#edf6d4")
		else:
			var rule:Array=Gathering.HARD[type]
			var ready:bool=owned.has(rule[0])
			var hit:bool=fieldcraft.impact_target==aimed and fieldcraft.impact_flash>0.
			contact_marker.modulate=Color("#ffe39d") if hit or not ready else Color("#d9fbef")
			contact_marker.text=("%d / %d" % [int(fieldcraft.marks.get(aimed,0)),rule[1]]) if ready else "◇"
			if ready:
				gear=rule[0]
	# Keep the HUD in lockstep with the same authoritative strike counter as the world cue.
	var progress_material := ""
	var progress_count := 0
	var progress_required := 0
	var progress_hit := false
	if contact_marker.visible:
		var material: String = fieldcraft.kind(aimed)
		if not material.is_empty() and owned.has(Gathering.HARD[material][0]) and (material!="wood" or fieldcraft.axe_in_reach(aimed)):
			progress_material = material
			progress_count = int(fieldcraft.marks.get(aimed,0))
			progress_required = int(Gathering.HARD[material][1])
			progress_hit = fieldcraft.impact_target==aimed and fieldcraft.impact_flash>0.
	hud.show_harvest_progress(progress_material,progress_count,progress_required,progress_hit)
	var show_gear:bool=not mountain.active and not inside_shelter and tide.zone!=Tide.Zone.SWIM and (not is_instance_valid(builder) or not builder.active)
	avatar.carry(gear if show_gear else "",shoulder_sign if integrated else 1.0)
	hud.show_tools(owned,gear if show_gear else "",show_gear and not shell.visible and not asag.visible)
	var choice:=interaction_choice(aimed)
	if fieldcraft.pending>=0:
		choice={"kind":"resource","index":fieldcraft.pending,"text":"Striking %s | Finish the swing"%str(STARTER[fieldcraft.pending][2]).capitalize()}
	var nearby:int=int(choice.get("index",-1))
	var target:String=str(STARTER[nearby][2]).capitalize() if nearby>=0 else ""
	var local_action:String=str(choice.get("text",""))
	if local_action.is_empty() and not inside_shelter:
		if near_gateway():
			local_action=("Gateway: LB to cross" if using_pad else "Gateway: G to cross") if is_gateway_open() else "Gateway sealed · requires beacon"
		elif is_instance_valid(shore_span) and shore_span.in_range(player.position) and shore_span.installed():
			local_action=shore_span.prompt(using_pad)
		elif is_instance_valid(stone_relay):
			local_action=stone_relay.prompt(player.position)
	if local_action.is_empty() and is_instance_valid(loose_props) and loose_props.packed_state() and not inside_shelter:
		local_action="Crate kit packed • K: rebuild on clear ground"
	if not inside_shelter and not mountain.hint(using_pad).is_empty(): local_action=mountain.hint(using_pad)
	var build_hint := ""
	var building: bool = is_instance_valid(builder) and builder.active
	if building:
		var part: String=BuildData.NAME[BuildData.PIECES[builder.selected]]
		local_action = "Place "+part if builder.preview_checked and builder.hint()=="" else ""
		build_hint="BUILD | "+part
		hud.show_build_catalog(not shell.visible and not asag.visible,state,builder.selected,builder.orientation,builder.offset,builder.preview_checked,builder.hint(),using_pad)
	else:
		hud.show_build_catalog(false,state)
	var bearing_text := ""
	var bearing_measurement: Dictionary = {}
	var atlas_guidance:Dictionary={}
	var atlas_manual_allowed:=false
	var calibration_title := ""
	if is_instance_valid(field_survey) and build_hint.is_empty():
		calibration_title=field_survey.calibration.focus_title(player.position)
	if not inside_shelter and build_hint.is_empty():
		var here := Vector2(player.position.x,player.position.z)
		var outcrop := Vector2(STARTER[5][0],STARTER[5][1])
		if calibration_title.is_empty() or calibration_title=="File the calibration" or not opening_course.is_empty() or not relay_course.is_empty():
			var pin:=FieldChart.waypoint(state,relay_course,here) if integrated and not relay_course.is_empty() else {}
			if pin.is_empty(): pin=opening_waypoint(here)
			if pin.is_empty() and prefs.values.exploration_hints and opening_course.is_empty():
				pin=Bearing.target(state,here,GATE,outcrop,STARTER)
			if (opening_course in ["","tools"]) and (prefs.values.exploration_hints or opening_course=="tools") and (pin.is_empty() or str(pin.get("title","")).contains("regrows")) and is_instance_valid(stone_relay) and stone_relay.visible and not stone_relay.taken():
				var needed:String="axe" if not owned.has("axe") else ("bench" if not owned.has("bench") else ("hammer" if not owned.has("hammer") else ""))
				if not needed.is_empty() and not state.craft_status(needed).is_empty() and (state.count("wood")<int(State.RECIPES[needed].get("wood",0)) or state.count("stone")<int(State.RECIPES[needed].get("stone",0))):
					pin={"title":"Stone Relay • free supplies via east walkway","at":StoneRelay.SIDE_END}
			atlas_manual_allowed=true
			atlas_guidance=pin if not (aimed>=0 and nearby==aimed and CourseGuide.pin_matches_resource(pin,STARTER,aimed)) else {}
			if is_instance_valid(atlas) and atlas.has_waypoint:
				pin={"title":"Custom waypoint","at":atlas.waypoint}
			if (is_instance_valid(atlas) and atlas.has_waypoint) or not (aimed>=0 and nearby==aimed and CourseGuide.pin_matches_resource(pin,STARTER,aimed)):
				bearing_text=Bearing.reading(here,yaw.rotation.y,pin)
				bearing_measurement=Bearing.measurement(here,yaw.rotation.y,pin)
	if is_instance_valid(atlas): atlas.set_guidance(atlas_guidance,atlas_manual_allowed)
	hud.set_bearing(bearing_text,float(bearing_measurement.get("relative",0.)),float(bearing_measurement.get("distance",-1.)))
	hud.set_build_line(build_hint)
	hud.set_wildlife_line(wildlife_status())
	var field_note:String=""
	if prefs.values.exploration_hints and build_hint.is_empty() and not inside_shelter:
		if is_instance_valid(quartz_lookout) and tide.zone!=Tide.Zone.SWIM:
			field_note=quartz_lookout.wind_reading(player.position,float(state.tick)+task_elapsed)
		if field_note.is_empty() and is_instance_valid(field_survey) and opening_course.is_empty():
			field_note=field_survey.objective(player.position)
	hud.set_survey_line(field_note)
	var farm:Dictionary=state.world().farm
	var route_copy:Array=CourseGuide.route(opening_course,state.count("berries")>0,state.count("water")>0,crossing_ahead(Vector2(player.position.x,player.position.z)),owned.has("camp"),int(farm.seeds)>0 and int(farm.water)>0,int(farm.harvest)>0)
	if opening_course=="coast" and crossing_ahead(Vector2(player.position.x,player.position.z)) and not ShoreSpan.lower_route_target(Vector2(player.position.x,player.position.z)).is_empty():
		route_copy=["Explore the coast","Follow the lower trail to the far bank."]
	if opening_course=="coast" and not is_instance_valid(quartz_lookout) and not crossing_ahead(Vector2(player.position.x,player.position.z)):
		route_copy=["Explore the coast","Inspect the old arch or explore freely."]
	if opening_course=="tools": route_copy=FieldHud.next_step(state,inside_shelter,read_shelf,using_pad)
	if state.occupied!="overworld": route_copy=[]
	if not opening_course.is_empty(): calibration_title=""
	var focused:String=calibration_title if prefs.values.exploration_hints else ""
	if state.occupied=="overworld" and not relay_course.is_empty(): route_copy=["Field expedition","Follow your selected field-chart bearing."]
	hud.show_state(state,inside_shelter,read_shelf,message,target,yaw.rotation.y,asag.visible or (is_instance_valid(shell) and shell.visible),local_action,using_pad,focused,route_copy)

func nearest_observable() -> CharacterBody3D:
	if inside_shelter or tide.zone==Tide.Zone.SWIM: return null
	var best: CharacterBody3D
	var closest := INF
	for animal in fauna:
		if animal.ready_observe():
			var distance := player.position.distance_squared_to(animal.position)
			if distance<closest:
				closest=distance
				best=animal
	return best

func wildlife_status() -> String:
	if inside_shelter or tide.zone==Tide.Zone.SWIM: return ""
	var threat:CharacterBody3D
	var rank:int=0
	var nearest:float=INF
	for animal in fauna:
		if not is_instance_valid(animal) or not animal.alert_label.visible: continue
		var distance:float=player.position.distance_to(animal.position)
		var severity:int=Animal.threat_rank(animal.mood)
		if distance<11.0 and (severity>rank or (severity==rank and severity>0 and distance<nearest)):
			threat=animal
			rank=severity
			nearest=distance
	if is_instance_valid(threat):
		var species:String="Boar" if threat.boar else "Deer"
		return species+": "+threat.alert_label.text
	if not prefs.values.exploration_hints: return ""
	var subject:CharacterBody3D
	var progress:float=0.04
	for animal in fauna:
		if quiet and animal.observing_now and Animal.observation_window(animal.position,player.position) and animal.observation>progress and not TrackLog.seen(state,animal.id):
			subject=animal
			progress=animal.observation
	if is_instance_valid(subject):
		var species:String="Boar" if subject.boar else "Deer"
		return species+" · Observation ready" if subject.ready_observe() else "%s · Observing %d%%"%[species,mini(99,roundi(progress/Animal.OBSERVE_SECONDS*100.0))]
	return ""

func can_file_trial() -> bool:
	return state.occupied=="overworld" and state.world().buildings.has("beacon") and Works.qualified(Works.read(state)) and not Works.read(state).get("filed",false)

func file_trial() -> void:
	if not near_gateway() or not can_file_trial():
		return
	store_position()
	var before: Dictionary=state.snapshot()
	var detail:=Works.act(state,"file")
	if not is_test and not save_store.save_data(state):
		state.restore(before)
		set_message("Trial not filed. Checkpoint write failed; retry at the arch.")
		return
	set_message(detail)
	show_shell("foundation-finale")

func _physics_process(delta: float) -> void:
	poll_terrain_edit()
	if not is_instance_valid(player) or story_playing():
		return
	if not wanted.is_empty():
		var stream_started:=Time.get_ticks_usec()
		var stream_id:Vector2i=wanted.pop_front()
		create_chunk(stream_id)
		if "--qa-profile-streaming" in OS.get_cmdline_user_args():
			var stream_us:=Time.get_ticks_usec()-stream_started
			if stream_us>8000: print("WH_STREAM ",JSON.stringify({"chunk":str(stream_id),"us":stream_us,"frame":Engine.get_process_frames()}))
	if is_instance_valid(builder):
		builder.tick(delta)
	if not exhaustion_phase.is_empty():
		advance_exhaustion(delta)
		settle_shoulder(delta)
		_refresh_ui()
		return
	if asag.visible or shell.visible or lock_input:
		if mountain.active:
			mountain.cancel()
			player.velocity.y=minf(player.velocity.y,0.0)
		settle_shoulder(delta)
		if not lock_input:
			fieldcraft.clear_input()
		return
	var m := Input.get_vector("wild_left","wild_right","wild_forward","wild_back",0.16)
	var look := Bindings.look_curve(Input.get_vector("wild_look_left","wild_look_right","wild_look_up","wild_look_down",0.14))
	if look.length_squared() > 0.000001:
		using_pad = true
		recenter_time=0.0
		yaw.rotate_y(-look.x*delta*2.8*prefs.values.look_speed)
		pitch.rotation.x = clampf(pitch.rotation.x-look.y*delta*2.4*prefs.values.look_speed*(-1.0 if prefs.values.invert_y else 1.0),-1.1,0.38)
	elif integrated and recenter_time>0.0:
		recenter_time=maxf(0.0,recenter_time-delta)
		yaw.rotation.y=lerp_angle(yaw.rotation.y,avatar.rotation.y,CameraRecovery.recenter_weight(15.5,delta,prefs.values.reduced_motion))
		pitch.rotation.x=lerpf(pitch.rotation.x,-.22,CameraRecovery.recenter_weight(12.0,delta,prefs.values.reduced_motion))
		if prefs.values.reduced_motion: recenter_time=0.0
	var heading := yaw.global_basis * Vector3(m.x,0,m.y)
	var sprinting := Input.is_action_pressed("wild_sprint") and not inside_shelter and not Input.is_action_pressed("wild_dive")
	var move_aim := Vector2(heading.x,heading.z)
	if heading.length_squared() > 0.1:
		avatar.rotation.y = lerp_angle(avatar.rotation.y,atan2(-heading.x,-heading.z),1.0-exp(-19.0*delta))
	step_traversal(move_aim,sprinting,Input.is_action_pressed("wild_jump"),Input.is_action_pressed("wild_dive"),delta)
	# Sweep from the current pose after collision/stance changes, not the preceding position.
	settle_shoulder(delta)
	P02.update_camera_corridor(player.global_position+Vector3.UP*.9,not inside_shelter)
	if not CoastReview.enabled: Grove.production_clearance(player.global_position+Vector3.UP*.9,not inside_shelter)
	if not mountain.active and not contact.ducked and contact.path.is_empty() and not inside_shelter and tide.zone!=Tide.Zone.SWIM and (not is_instance_valid(builder) or not builder.active):
		if Input.is_action_just_pressed("wild_gather"):
			var picked:=aimed_resource()
			if picked>=0 and fieldcraft.kind(picked)=="":
				fieldcraft.request(picked)
		fieldcraft.tick(delta,fieldcraft.continuous())
	else:
		fieldcraft.clear_input()
	if is_instance_valid(loose_props):
		synchronize_prop_pause()
		Props.transfer(player,heading*(Motion.RUN if sprinting else Motion.WALK),delta)
		if not loose_props.paused:
			loose_props.apply_tide(self)
			loose_props.recover_outside()
	if is_instance_valid(field_survey):
		field_survey.tick_visual(float(state.tick)+task_elapsed)
	if is_instance_valid(quartz_lookout):
		quartz_lookout.signal_wind(float(state.tick)+task_elapsed)
	if is_instance_valid(works_view):
		works_view.update_world(delta)
	var actual := player.get_real_velocity()
	var feet_speed := Vector2(actual.x,actual.z).length()
	var prior_foot_serial:int=avatar.feet.contact_serial
	if tide.zone != Tide.Zone.SWIM:
		avatar.animate(delta,feet_speed/Motion.RUN,player.is_on_floor(),quiet)
		if mountain.active:
			# Face into the verified rock even while descending or traversing.
			var inward:=MountainClimb.attached_probe_aim(mountain.normal)
			avatar.rotation.y=atan2(-inward.x,-inward.y)
			avatar.pose_mountain(mountain.cycle)
			avatar.axe_model.hide()
			avatar.hammer_model.hide()
		elif integrated and contact.ducked:
			avatar.torso.position.y=.449+sin(avatar.stride*2.0)*.014
			avatar.torso.rotation.x=-.84
			for i in range(2):
				avatar.legs[i].position.y=.448
				avatar.feet.solve(avatar,avatar.legs[i],avatar.knees[i],avatar.boots[i],i,avatar.stride,0.28,player.is_on_floor())
		elif integrated and not contact.path.is_empty():
			avatar.torso.rotation.x=-.41
			avatar.arms[0].rotation.x=1.64
			avatar.arms[1].rotation.x=1.49
		var grade:=0.0
		if player.is_on_floor() and feet_speed>.2:
			var normal:=player.get_floor_normal()
			if normal.y>.2:grade=-normal.dot(Vector3(actual.x,0,actual.z).normalized())/normal.y
		if integrated and (contact.ducked or not contact.path.is_empty()):
			avatar.axe_model.hide()
			avatar.hammer_model.hide()
		avatar.p04_context({"ducked":integrated and contact.ducked,"mantle":contact.visual_phase(player) if integrated else "","mantle_holds":contact.mantle_holds.duplicate(),"vertical":player.velocity.y,"landing_speed":motion.last_landing_speed,"grade":grade,"climbing":mountain.active,"climb_normal":mountain.normal,"climb_phase":mountain.cycle,"climb_direction":mountain.direction,"climb_point":mountain.contact_point,"climb_travel":mountain.travel,"fatigued":state.health<35 or state.food<20 or state.water<20,"reduced":prefs.values.reduced_motion})
		avatar.sync_production_review(delta,feet_speed/Motion.RUN,player.is_on_floor(),quiet,false,mountain.active or (integrated and (contact.ducked or not contact.path.is_empty())))
	var acoustic_ground:=player.global_position.y
	# Use actual player elevation, not a new terrain probe each physics frame.
	var acoustic_surface:=Soundscape.dry_surface(inside_shelter,acoustic_ground,SEA)
	soundscape.movement(delta,tide.zone,quiet,player.is_on_floor(),move_aim.length_squared()>.04,feet_speed,acoustic_surface,avatar.feet.contact_serial!=prior_foot_serial)
	if tide.zone == Tide.Zone.DRY and motion.last_landing_speed > 2.6:
		var harm := Motion.impact_damage(motion.last_landing_speed)
		soundscape.land(motion.last_landing_speed)
		avatar.absorb_impact(motion.last_landing_speed)
		if harm > 0:
			avatar.p04_event("Hurt")
			state.health = maxi(0,state.health-harm)
			hud.impact_feedback("Hard landing  −%d health" % harm)
	if inside_shelter:
		_refresh_ui()
		return
	if player.position.y < -28.0 or absf(player.position.x) > State.MAX_COORD - 100 or absf(player.position.z) > State.MAX_COORD - 100:
		player.position = Vector3(0,ground(0,0)+0.2,0)
		player.velocity = Vector3.ZERO
		motion.reset()
		reset_contact()
		set_message("Returned to safe ground from outside the playable depth.")
	refresh_window()
	if begin_exhaustion():
		return
	task_elapsed += delta
	for animal in fauna:
		animal.advance(delta,player,quiet,sprinting,feet_speed)
	if is_instance_valid(fauna_encounter): fauna_encounter.tick(delta,player,quiet,feet_speed)
	if is_instance_valid(wildlife_stream):
		if is_instance_valid(fauna_encounter) and not fauna_encounter.active_id.is_empty():
			if not wildlife_stream.entries.is_empty(): wildlife_stream.suspend()
		else: wildlife_stream.tick(self,delta,player,quiet,feet_speed)
	if is_instance_valid(flora_field): flora_field.tick(delta,self)
	if begin_exhaustion():
		return
	if task_elapsed >= 1.0:
		task_elapsed -= 1.0
		state.advance(1)
		if is_instance_valid(garden):
			garden.refresh()
		if begin_exhaustion():
			return
		if state.tick >= 160:
			for expiry in state.world().removed.values():
				if int(expiry) == state.tick:
					build_markers()
					break
	_refresh_ui()

# Visual collapse is bounded and only staged on stable dry ground. Unsafe
# exhaustion (water, falling, steep traversal) uses the existing refuge transaction immediately.
func begin_exhaustion()->bool:
	if inside_shelter or state.health>0:return false
	if not exhaustion_phase.is_empty():return true
	cancel_deferred_controls()
	avatar.cancel_harvest()
	if tide.zone!=Tide.Zone.DRY or not player.is_on_floor() or mountain.active or not contact.path.is_empty() or contact.ducked:
		return recover_exhausted()
	exhaustion_phase="Collapse"
	exhaustion_elapsed=0.0
	motion.reset()
	player.velocity=Vector3.ZERO
	return true

func advance_exhaustion(delta:float)->void:
	if exhaustion_phase.is_empty():return
	var dt:=clampf(delta,0.0,.05)
	var reduced:bool=prefs.values.reduced_motion
	var collapse_time:=.25 if reduced else .68
	var hold_time:=.12 if reduced else .34
	var rise_time:=.35 if reduced else .80
	exhaustion_elapsed+=dt
	# No root motion; the same capsule remains authoritative.
	motion.simulate(player,Vector2.ZERO,false,false,dt)
	if exhaustion_phase!="RecoverRise" and not player.is_on_floor():
		exhaustion_elapsed=collapse_time+hold_time
	if exhaustion_phase=="Collapse" and exhaustion_elapsed>=collapse_time:
		exhaustion_phase="Unconscious"
	if exhaustion_phase=="Unconscious" and exhaustion_elapsed>=collapse_time+hold_time:
		if not recover_exhausted():
			exhaustion_phase=""
			exhaustion_elapsed=0.0
			return
		exhaustion_phase="RecoverRise"
		exhaustion_elapsed=0.0
	if exhaustion_phase=="RecoverRise" and exhaustion_elapsed>=rise_time:
		exhaustion_phase=""
		exhaustion_elapsed=0.0
		avatar.animate(dt,0.0,player.is_on_floor(),false)
		avatar.p04_context({"vertical":player.velocity.y,"reduced":reduced})
		avatar.sync_production_review(dt,0.0,player.is_on_floor(),false,false)
		return
	var fraction:float=clampf(exhaustion_elapsed/collapse_time,0.0,1.0) if exhaustion_phase=="Collapse" else (1.0 if exhaustion_phase=="Unconscious" else 1.0-clampf(exhaustion_elapsed/rise_time,0.0,1.0))
	avatar.animate(dt,0.0,player.is_on_floor(),false)
	avatar.pose_exhaustion(fraction)
	var clip_phase:=fraction if exhaustion_phase=="Collapse" else (1.0-fraction if exhaustion_phase=="RecoverRise" else 0.0)
	avatar.p04_context({"exhaustion":exhaustion_phase,"exhaustion_fraction":fraction,"exhaustion_clip_phase":clip_phase,"reduced":reduced})
	avatar.sync_production_review(dt,0.0,player.is_on_floor(),false,false,true)

func recover_exhausted() -> bool:
	if inside_shelter or state.health>0:
		return false
	var camp: bool = state.world().buildings.has("camp")
	# Both refuges sit inside the protected clearing, away from the hatch, camp and benches.
	var at := Vector2(1.9,-1.7) if camp else Vector2(-1.9,-2.0)
	player.position = Vector3(at.x,ground(at.x,at.y)+0.13,at.y)
	reset_contact()
	player.velocity = Vector3.ZERO
	player.force_update_transform()
	motion.reset()
	tide.reset()
	var consumed := PackedStringArray()
	for supply: String in ["berries","water"]:
		if state.count(supply)>0:
			state.add(supply,-1)
			consumed.append(supply)
	avatar.p04_event("Recover")
	state.health = 48 if camp else 32
	state.food = maxi(state.food,28)
	state.water = maxi(state.water,33)
	state.breath = 100.0
	refresh_window()
	if not chunks.has(center_chunk):
		create_chunk(center_chunk)
		wanted.erase(center_chunk)
	store_position()
	var cost := "No packed food or water left." if consumed.is_empty() else "Used one unit of each listed supply: %s." % ", ".join(consumed)
	set_message(("Collapsed. Recovered near the fire. " if camp else "Collapsed. Recovered near the refuge. ")+cost)
	return true

func step_traversal(move_aim: Vector2,sprinting: bool,ascend: bool,dive: bool,delta: float) -> void:
	var pos := player.position
	var feet := pos.y
	var floor_y := ground(pos.x,pos.z) if not inside_shelter else feet
	var sample := pos+Vector3.UP*maxf(0.0,minf(0.23,SEA-0.008-feet))
	var edited := not inside_shelter and coastal.edited(pos)
	var blocked_water := edited and not water_at(sample)
	if edited:
		floor_y = coastal.floor_below(pos+Vector3.UP*0.08,floor_y)
	var before_zone := tide.zone
	tide.zone = Tide.classify(floor_y,feet,inside_shelter or blocked_water)
	quiet = not inside_shelter and dive and tide.zone==Tide.Zone.DRY
	if integrated:
		contact.wanted=quiet
		contact.shift_pose(player,body_collider)
		quiet=quiet or contact.ducked
		if contact.ducked:
			yaw.position.y=minf(yaw.position.y,.87)
	coastal.age = minf(10.0,coastal.age+delta)
	if tide.zone == Tide.Zone.SWIM:
		mountain.cancel()
		pending_mantle=false
		contact.path.clear()
		contact.mantle_holds.clear()
		if before_zone != Tide.Zone.SWIM:
			motion.reset()
		var bank_y := ground(player.position.x+move_aim.x*0.56,player.position.z+move_aim.y*0.56)
		player.velocity = Tide.swim_velocity(player.velocity,move_aim,feet,float(ascend)-float(dive),bank_y,delta)
		var drift := coastal.current(pos+Vector3.UP*0.15)
		var intent := player.velocity
		player.velocity += drift
		player.move_and_slide()
		player.velocity = Motion.remove_clipped_drift(player.velocity,intent,drift)
		avatar.animate_swim(delta,Vector2(player.velocity.x,player.velocity.z).length(),dive)
		avatar.p04_context({"diving":dive,"vertical":player.velocity.y,"reduced":prefs.values.reduced_motion})
		avatar.sync_production_review(delta,Vector2(player.velocity.x,player.velocity.z).length()/2.75,false,false,true)
	else:
		var traction := Tide.walk_multiplier(feet) if tide.zone == Tide.Zone.WADE else 1.0
		var wind := Vector2.ZERO
		if is_instance_valid(field_survey) and not shell.visible and not asag.visible:
			wind = field_survey.wind_force(pos,float(state.tick)+task_elapsed,delta)
		if is_instance_valid(quartz_lookout) and not shell.visible and not asag.visible:
			wind+=quartz_lookout.breeze(pos,float(state.tick)+task_elapsed)
		var climbing_allowed:bool=integrated and not inside_shelter and tide.zone==Tide.Zone.DRY and not quiet and contact.path.is_empty() and (not is_instance_valid(builder) or not builder.active)
		var climbed:=mountain.step(player,move_aim,ascend,climbing_allowed,delta)
		if climbed:
			pending_mantle=false
			motion.reset()
		elif integrated and pending_mantle:
			pending_mantle=false
			var aim:=Vector3(move_aim.x,0.,move_aim.y)
			if aim.length_squared()<.055:
				aim=-yaw.global_basis.z
			if tide.zone==Tide.Zone.DRY and not quiet and contact.begin(player,aim):
				motion.reset()
				avatar.rotation.y=atan2(-aim.x,-aim.z)
			elif not quiet and contact.path.is_empty():
				motion.request_jump()
		if not climbed and (not integrated or not contact.step(player,delta)):
			motion.simulate(player,move_aim,sprinting and not quiet,ascend,delta,traction*(0.45 if quiet else 1.0),wind)
	var eye := player.position+Vector3.UP*Tide.EYE_HEIGHT
	var submerged := not inside_shelter and Tide.wet_eye(player.position.y) and (water_at(eye) if coastal.edited(eye) else tide.zone == Tide.Zone.SWIM)
	var respiration := tide.oxygen(state.breath,not submerged,delta)
	state.breath = respiration.air
	if respiration.damage > 0:
		state.health = maxi(0,state.health-int(respiration.damage))
		hud.impact_feedback("Depleted air · surface to breathe")
	hud.water_status(tide.zone == Tide.Zone.SWIM,state.breath,submerged,using_pad)
	soundscape.update_breath(state.breath,submerged)
	if not inside_shelter and is_instance_valid(ocean):
		var material := ocean.material_override as ShaderMaterial
		var amount:float=Art.wake_amount(tide.zone,player.velocity)
		material.set_shader_parameter("disturbance",Vector3(player.position.x,player.position.z,amount))
		material.set_shader_parameter("wake_velocity",Vector2(player.velocity.x,player.velocity.z))
		if is_instance_valid(entry_splash) and not prefs.values.reduced_motion and before_zone==Tide.Zone.DRY and tide.zone!=Tide.Zone.DRY and absf(player.position.y-SEA)<.95 and water_at(Vector3(player.position.x,SEA-.03,player.position.z)):
			entry_splash.global_position=Vector3(player.position.x,SEA+.025,player.position.z)
			entry_splash.restart()
			entry_splash.emitting=true
		var now_under := camera.global_position.y<SEA-0.02 and water_at(camera.global_position)
		if now_under != under_camera:
			under_camera = now_under
			coast_atmosphere(false,under_camera)

func store_position() -> void:
	if not inside_shelter:
		state.world().position = [player.position.x,player.position.y,player.position.z]
		if is_instance_valid(loose_props):
			state.world().physics = loose_props.observe()

func save_pose_clear() -> bool:
	return exhaustion_phase.is_empty() and not story_playing() and not mountain.active and (not integrated or (contact.path.is_empty() and (not contact.ducked or contact.can_stand(player))))

func request_save() -> bool:
	if terrain_job!=null or not save_pose_clear() or (is_instance_valid(loose_props) and not loose_props.push_mode.is_empty()):
		return false
	store_position()
	if is_test and (not integrated or qa_campaign_folder.is_empty()):
		return true
	if not save_store.save_data(state):
		return false
	profile_has_save = true
	if not is_test:
		prefs.write()
	return true

func near_gateway() -> bool:
	if inside_shelter or not is_instance_valid(gateway_collision):
		return false
	return Vector2(player.position.x-GATE.x,player.position.z-GATE.y).length()<=3.0 and absf(player.position.y-gateway_collision.position.y)<=1.30

func can_backfill(center: Vector3i) -> bool:
	var sphere := SphereShape3D.new()
	sphere.radius=2.55
	var check := PhysicsShapeQueryParameters3D.new()
	check.shape=sphere
	check.transform=Transform3D(Basis.IDENTITY,Vector3(center))
	check.collision_mask=14
	return get_world_3d().direct_space_state.intersect_shape(check,1).is_empty()

func travel() -> void:
	if not near_gateway():
		set_message("Approach the arch at ground level to cross.")
		return
	store_position()
	var before := state.snapshot()
	if not state.cross():
		set_message(CourseGuide.arch_note(state.world().buildings.has("lens"),state.knowledge.get("optics_tested",false),state.world().buildings.has("beacon")))
		return
	if not is_test and not save_store.save_data(state):
		state.restore(before)
		set_message("Gateway aborted: checkpoint could not be written.")
		return
	opening_course=""
	relay_course=""
	load_world()
	set_message("Crossed the validation route. The final ASAG page remains sealed.")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		cancel_deferred_controls()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if terrain_job!=null:
			set_message("Resume briefly and let the terrain edit finish before closing.")
			return
		if is_instance_valid(player) and expedition_started:
			if not request_save():
				set_message("Checkpoint write failed. Retry F5 before closing.")
				return
		get_tree().quit()

func _input(event: InputEvent) -> void:
	if not exhaustion_phase.is_empty():
		get_viewport().set_input_as_handled()
		return
	if not is_instance_valid(shell):
		return
	if is_instance_valid(atlas) and atlas.full:
		atlas.map_input(event)
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(atlas) and atlas.active() and not shell.visible and not asag.visible and not lock_input:
		if event is InputEventKey and not event.echo:
			var atlas_key:int=event.physical_keycode if event.physical_keycode!=0 else event.keycode
			if atlas_key==KEY_TAB and event.pressed:
				atlas.toggle()
				get_viewport().set_input_as_handled()
				return
			if atlas_key==KEY_ALT:
				atlas.focus_cursor(event.pressed)
				get_viewport().set_input_as_handled()
				return
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and atlas.cursor_held and atlas.mini_rect.has_point(event.position):
			atlas.cursor_held=false
			atlas.open_map()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_DPAD_DOWN and (not is_instance_valid(builder) or not builder.active):
			using_pad=true
			atlas.open_map()
			get_viewport().set_input_as_handled()
			return
	if story_playing():
		var escape: bool=event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode==KEY_ESCAPE or event.keycode==KEY_ESCAPE)
		var start: bool=event is InputEventJoypadButton and event.pressed and (event.button_index==JOY_BUTTON_START or event.button_index==JOY_BUTTON_B)
		if escape or start:
			get_viewport().set_input_as_handled()
			screen_story.finish()
		return
	# Pack shortcut closes an open kit before a focused control can swallow it.
	if shell.visible and shell.current=="kit":
		var pack_key: bool = event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode==KEY_I or event.keycode==KEY_I)
		var pack_pad: bool = event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_BACK
		var focused_control := get_viewport().gui_get_focus_owner()
		if (pack_key and not focused_control is LineEdit) or pack_pad:
			using_pad = pack_pad
			resume_game()
			get_viewport().set_input_as_handled()
			return
	# Pause/back must take precedence over a focused button.
	if event is InputEventKey and event.pressed and not event.echo and (event.physical_keycode == KEY_ESCAPE or event.keycode == KEY_ESCAPE):
		back_or_pause()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed and (event.button_index == JOY_BUTTON_START or (event.button_index == JOY_BUTTON_B and (shell.visible or asag.visible))):
		using_pad = true
		back_or_pause()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if shell.visible or story_playing():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] and not asag.visible and not lock_input and not inside_shelter and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and (not is_instance_valid(atlas) or (not atlas.full and not atlas.cursor_held)):
		if not is_instance_valid(builder) or not builder.active:
			using_pad=false
			if exploration_zoom.shift(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1): set_message("Camera: "+exploration_zoom.description())
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not asag.visible and not lock_input:
		using_pad = false
		if event.relative.length_squared()>1.0:
			recenter_time=0.0
		yaw.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch.rotation.x = clampf(pitch.rotation.x - event.relative.y * mouse_sensitivity*(-1.0 if prefs.values.invert_y else 1.0),-1.1,0.38)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not asag.visible and DisplayServer.get_name() != "headless":
		using_pad = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and not asag.visible and not lock_input:
		using_pad=false
		handle_key(KEY_E)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadMotion and absf(event.axis_value)>.29:
		using_pad=true
	if event is InputEventJoypadButton and event.pressed:
		using_pad = true
		if integrated and event.button_index==JOY_BUTTON_RIGHT_STICK and not asag.visible:
			recenter_time=.32
			return
		var mapped := Bindings.key_from_pad(event.button_index)
		if mapped != 0:
			handle_key(mapped)
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	using_pad = false
	var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	handle_key(key)

func handle_key(key: int) -> void:
	if not exhaustion_phase.is_empty():return
	if key in [KEY_PAGEUP,KEY_PAGEDOWN,KEY_F6] and not shell.visible and not asag.visible and not lock_input and not inside_shelter and (not is_instance_valid(atlas) or (not atlas.full and not atlas.cursor_held)) and (not is_instance_valid(builder) or not builder.active):
		if key==KEY_F6: exploration_zoom.cycle()
		else: exploration_zoom.shift(1 if key==KEY_PAGEDOWN else -1)
		set_message("Camera: "+exploration_zoom.description())
		return
	if is_instance_valid(builder) and not shell.visible and not asag.visible:
		if key==KEY_B:
			set_message(builder.toggle())
			return
		if builder.active and (key in [KEY_E,KEY_R,KEY_Q,KEY_1,KEY_2,KEY_3,KEY_X,KEY_C,KEY_G,KEY_V,KEY_Y,KEY_U,KEY_I,KEY_T,KEY_L,KEY_O,KEY_P,KEY_J,KEY_N] or (using_pad and key in [KEY_F5,KEY_M])):
			var result: String=builder.input(key,using_pad)
			if result.ends_with(" built."):
				avatar.place_gesture()
			if not result.is_empty():
				set_message(result)
			return
	if key == KEY_SPACE and not shell.visible and not asag.visible:
		if integrated and not inside_shelter:
			pending_mantle=true
		else:
			motion.request_jump()
		return
	if integrated and not shell.visible and not asag.visible and not inside_shelter:
		if key==KEY_V:
			shoulder_sign=-shoulder_sign
			return
		if key==KEY_HOME:
			recenter_time=.32
			return
	if key==KEY_F7 and not inside_shelter and not shell.visible and not asag.visible and not lock_input and not mountain.active:
		var from:=player.global_position+Vector3.UP*1.05
		var dir:Vector3=-yaw.global_basis.z
		var query:=PhysicsRayQueryParameters3D.create(from,from+dir*5.0+Vector3.DOWN*.65,32,[player.get_rid()])
		var hit:=get_world_3d().direct_space_state.intersect_ray(query)
		var at:=Vector3i((player.global_position-Vector3.UP*.55).round())
		if not hit.is_empty():
			var hit_pos:Vector3=hit.position
			var hit_normal:Vector3=hit.normal
			at=Vector3i((hit_pos-hit_normal*.65).round())
		var sample:Dictionary=state.geology_at(at)
		var ore:String=str(sample.ore)
		set_message("Rock survey | %s%s · %d m elevation"%[Geology.label(str(sample.host)),(" / "+Geology.label(ore)) if not ore.is_empty() else "",at.y])
		return
	if key == KEY_F1 and not asag.visible and not shell.visible and not lock_input:
		route_menu("controls")
		return
	if key == KEY_I and not asag.visible and not shell.visible:
		show_shell("kit")
		return
	if key == KEY_M:
		soundscape.toggle()
		return
	if key==KEY_K and not shell.visible and not asag.visible and not lock_input and not inside_shelter and tide.zone==Tide.Zone.DRY and (not is_instance_valid(builder) or not builder.active):
		if is_instance_valid(loose_props) and loose_props.packed_state():
			if loose_props.rebuild_crate(player,-yaw.global_basis.z): avatar.place_gesture()
			else: set_message("Cannot rebuild here. Aim at clear, level ground away from the workshop.")
		return
	if key == KEY_ESCAPE:
		back_or_pause()
		return
	if key == KEY_J:
		if asag.visible:
			back_or_pause()
			return
		asag.show()
		cancel_deferred_controls()
		asag.refresh_index()
		unlock_mouse()
		focus_asag_index.call_deferred()
		_refresh_ui()
		return
	if asag.visible and key != KEY_T:
		return
	if inside_shelter and key != KEY_F5:
		if key == KEY_E and not asag.visible:
			intro_interact()
		return
	match key:
		KEY_E:
			if fieldcraft.pending>=0: return
			execute_interaction(interaction_choice(aimed_resource()))
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			var recipe: String = ["axe","camp","bench","lens","beacon","kiln"][key - KEY_1]
			if state.craft(recipe):
				build_markers()
				craft_feedback(recipe)
			else:
				set_message(state.craft_status(recipe))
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
			set_message(consume_supply("water"))
		KEY_R:
			set_message(consume_supply("berries"))
		KEY_P:
			if Vector2(player.position.x-2,player.position.z-1).length() < 3.0 and state.plant():
				if is_instance_valid(garden):
					garden.refresh()
				set_message("Planted a berry plot. Growth uses earned gameplay time.")
			else:
				set_message("Plant near camp with berries and water.")
		KEY_Q, KEY_Z:
			depth_adjust = clampi(depth_adjust + (1 if key == KEY_Q else -1),-4,4)
			set_message("Dig height offset: %d m" % depth_adjust)
		KEY_X, KEY_C:
			var target := player.position + avatar.global_basis * Vector3(0,0,-3.5)
			var at := Vector3i(roundi(target.x), roundi(player.position.y)+depth_adjust, roundi(target.z))
			request_terrain_edit(at,key==KEY_C)
		KEY_G:
			travel()
		KEY_F5:
			set_message("Wait for the terrain edit before saving." if terrain_job!=null else ("Checkpoint saved." if request_save() else "Checkpoint failed."))
	_refresh_ui()


# The keyboard and illustrated Field Kit share the same inventory transaction.
func focus_asag_index() -> void:
	if is_instance_valid(asag) and asag.is_visible_in_tree() and is_instance_valid(asag.entries) and asag.entries.is_inside_tree() and asag.entries.is_visible_in_tree():
		asag.entries.grab_focus()

func consume_supply(item: String) -> String:
	if item == "water":
		var before: int = state.water
		if CampGarden.drink(state):
			avatar.p04_event("Drink")
			hud.supply_receipt("water",state.water-before,state.count("water"))
			return "Drank one water."
		return "Hydration already full." if state.water >= 100 else "No water in the pack."
	if item == "berries":
		if state.food >= 100:
			return "Nourishment already full."
		if state.spend({"berries": 1}):
			var before: int = state.food
			state.food = mini(100,state.food + 20)
			avatar.p04_event("Eat")
			hud.supply_receipt("berries",state.food-before,state.count("berries"))
			return "Ate berries · nourishment restored."
		return "No berries in the pack. Look for low berry shrubs."
	return "Unknown supply."

# At most one pending edit; state, material accounting and collision all remain old until commit.
func request_terrain_edit(at: Vector3i,fill: bool) -> bool:
	if mountain.active:
		set_message("Find stable footing before excavation.")
		return false
	if terrain_job!=null:
		set_message("Finishing the previous terrain edit.")
		return false
	if fill and not can_backfill(at):
		set_message("Backfill blocked: move clear of the brush and make room around bodies.")
		return false
	var x_local:=posmod(at.x,CHUNK)
	var z_local:=posmod(at.z,CHUNK)
	var on_seam:=x_local<=2 or x_local>=CHUNK-2 or z_local<=2 or z_local>=CHUNK-2
	if integrated and on_seam and not (is_test and "--qa-sync-dig" in OS.get_cmdline_user_args()):
		var candidate:=TerrainCook.new()
		if candidate.start(state,at,fill,CHUNK,terrain_epoch):
			terrain_job=candidate
			set_message("Preparing terrain edit…")
			return true
	return commit_terrain_edit(at,fill)

func commit_terrain_edit(at: Vector3i,fill: bool) -> bool:
	var dirty: Dictionary={}
	var changed:=state.carve(at,fill,dirty)
	if changed<=0:
		var receipt:Dictionary=state.last_excavation
		if receipt.get("needs_hammer",false):set_message("Mineralized rock · craft a hammer to extract it.")
		elif receipt.has("costs"):set_message("Backfill requires the extracted material types.")
		else:set_message("Edit denied: tool, materials, height, empty brush or protected approach.")
		return false
	render_edits(at.x,at.z,dirty)
	if is_instance_valid(atlas): atlas.invalidate_surface(at)
	var report:PackedStringArray=[]
	var materials:Dictionary=state.last_excavation.get("costs" if fill else "yields",{})
	for item:String in materials:report.append("%d %s"%[int(materials[item]),Geology.label(item)])
	var summary:="Changed %d solid samples (game units)."%changed
	if not report.is_empty():summary=("Backfilled: " if fill else "Extracted: ")+", ".join(report)
	if state.last_excavation.get("needs_hammer",false):summary+=" · Hammer needed for remaining mineral"
	set_message(summary)
	return true

func discard_staged_chunks() -> void:
	for node: MeshInstance3D in staged_chunks.values():
		node.free()
	staged_chunks.clear()

func poll_terrain_edit() -> void:
	if terrain_job==null or terrain_job.thread.is_alive():
		return
	var job:=terrain_job
	if not job.matches(state,terrain_epoch):
		if job.thread.is_started():
			job.thread.wait_to_finish()
		discard_staged_chunks()
		terrain_job=null
		return
	if shell.visible or asag.visible or story_playing():
		return
	if job.thread.is_started():
		var result: Variant=job.thread.wait_to_finish()
		if result is Dictionary:
			job.mesh_data=result["meshes"]
			job.volume_ids=result["volume_ids"]
			job.pending_ids.assign(job.mesh_data.keys())
			job.density=CoastalFlow.new()
			job.density.state=result["draft"]
	if stage_install(job) and (not job.pending_ids.is_empty() or last_stage_frame==Engine.get_process_frames()):
		return
	terrain_job=null
	if job.fill and not can_backfill(job.at):
		discard_staged_chunks()
		set_message("Backfill cancelled: the brush is no longer clear.")
		return
	prepared_surfaces=job.mesh_data
	commit_terrain_edit(job.at,job.fill)
	prepared_surfaces.clear()
	discard_staged_chunks()
	_refresh_ui()

func stage_install(job: TerrainCook) -> bool:
	return job.mesh_data.size()>=3 and not (is_test and "--qa-unsliced-dig" in OS.get_cmdline_user_args())

# CPU mesh arrays are ready. Spread engine resource setup over draw frames,
# then let the physics step commit all matching surfaces together.
func prepare_next_chunk() -> void:
	var job:=terrain_job
	if job==null or not stage_install(job) or job.pending_ids.is_empty():
		return
	if shell.visible or asag.visible or story_playing() or not job.matches(state,terrain_epoch):
		return
	last_stage_frame=Engine.get_process_frames()
	var id: Vector2i=job.pending_ids.pop_front()
	var surface:=chunk_node(id,Volume.mesh_from_arrays(job.mesh_data[id]))
	decorate_chunk(id,surface,job.density,job.volume_ids.has(id))
	staged_chunks[id]=surface

func _exit_tree() -> void:
	if terrain_job!=null:
		if terrain_job.thread.is_started():
			terrain_job.thread.wait_to_finish()
		terrain_job=null
	discard_staged_chunks()

