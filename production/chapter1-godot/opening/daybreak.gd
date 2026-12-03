extends "res://basin/play_basin.gd"
## Opt-in bridge between the shelter and the basin. No scene loads or spawn teleports.
const Set=preload("res://opening/shelter_set.gd")
const SHELTER_START:=Vector3(.12,-.51,38.1)
const EXIT_Z:=29.55
const GATE_T:=1.45
const JOURNAL:=Vector3(-1.88,-.34,37.12)
const LEVER:=Vector3(1.13,-.10,32.85)
var stage_set: Node3D
var hatch_progress:=0.0
var hatch_requested:=false
var emerged:=false
var shelter_note:=""
var shelter_note_time:=0.0
var intro_panel: PanelContainer
var intro_heading: Label
var intro_explainer: Label

func _ready() -> void:
	super._ready()
	get_window().title="WILDHAVEN - Chapter I: Daybreak v21"
	saves.stem="user://wildhaven-daybreak-v21"
	var page: Control=main_label.get_parent().get_parent().get_parent()
	intro_panel=panel(page,Vector4(0,1,0,1),Vector4(25,-159,393,-25))
	var stack:=VBoxContainer.new()
	intro_panel.add_child(stack)
	tag(stack,"C H A P T E R   I   /   D A Y B R E A K",14,Color("#d9be8c"))
	intro_heading=tag(stack,"Leave the shelter",22,Color("#fff4e5"))
	intro_explainer=tag(stack,"The brass crank opens the hatch.",15,Color("#c2d8d4"))
	intro_explainer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	message("Ten years below. Today, Anfa goes outside.")
	sync_opening(0.0)

func south_rim() -> float:
	return 43.05

func initial_position() -> Vector3:
	return SHELTER_START

func make_world() -> void:
	super.make_world()
	stage_set=Set.new()
	world.add_child(stage_set)

func local_reachable(p: Vector3,reach: float) -> bool:
	if player.position.distance_to(p)>reach:
		return false
	var ray:=PhysicsRayQueryParameters3D.create(player.position+Vector3.UP*.88,p+Vector3.UP*.72,1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func near_action() -> String:
	if player.position.z>30.0:
		if not hatch_requested and local_reachable(LEVER,1.65):
			return "hatch"
		if local_reachable(JOURNAL,1.35):
			return "journal"
	return super.near_action()

func caption_for(id: String) -> String:
	match id:
		"hatch": return "Turn the brass hatch crank"
		"journal": return "Read Father's margin notes"
	return super.caption_for(id)

func use(id: String) -> void:
	match id:
		"hatch":
			if not hatch_requested:
				hatch_requested=true
				shelter_note_time=0.0
				message("The hatch is lifting. The way opens when the steel clears.")
		"journal":
			set_shelter_note("Father filled these shelves. Anfa lived on sealed jars and put what he read to work.")
		_:
			super.use(id)

func handle(key: int) -> void:
	if key==KEY_F5 and not emerged:
		set_shelter_note("Checkpoint becomes available after leaving the shelter.")
		return
	super.handle(key)
	if key==KEY_ESCAPE:
		sync_opening(0.0)
	if key==KEY_F2:
		hatch_requested=false
		hatch_progress=0.0
		emerged=false
		shelter_note_time=0.0
		message("Ten years below. Today, Anfa goes outside.")
		sync_opening(0.0)
	elif key==KEY_F9 and player.position.z<EXIT_Z:
		hatch_requested=true
		hatch_progress=1.0
		emerged=true
		sync_opening(0.0)

func _physics_process(dt: float) -> void:
	if paused or lock:
		return
	sync_opening(dt)
	super._physics_process(dt)

func set_shelter_note(copy: String) -> void:
	shelter_note=copy
	shelter_note_time=10.0
	sync_opening(0.0)

func sync_opening(dt: float) -> void:
	shelter_note_time=maxf(0.0,shelter_note_time-dt)
	if hatch_requested:
		hatch_progress=move_toward(hatch_progress,1.0,dt/GATE_T)
	stage_set.sample(hatch_progress)
	if not emerged and player.position.z<EXIT_Z:
		emerged=true
		message("Salt on the wind. A stone channel leads toward the dry orchard.",7.0)
	var in_shelter: bool=player.position.z>=EXIT_Z
	var basin_card: PanelContainer=main_label.get_parent().get_parent()
	basin_card.visible=not in_shelter
	intro_panel.visible=in_shelter
	if in_shelter:
		intro_heading.text="Daylight ahead" if hatch_requested else "Leave the shelter"
		intro_explainer.text=("Walk through the opening." if hatch_progress>=1.0 else "Give the steel leaf room to clear.") if hatch_requested else "The brass crank opens the hatch."
		if shelter_note_time>0.0:
			intro_explainer.text=shelter_note
		if paused:
			intro_explainer.text="Paused. Esc / Start to resume."