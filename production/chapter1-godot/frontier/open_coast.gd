extends "res://basin/play_basin.gd"
## Story is a skippable in-engine sequence. No journal to unlock movement or destinations.
const Shelter=preload("res://opening/shelter_set.gd")
const Coast=preload("res://frontier/coast_wings.gd")
const OUTSIDE:=Vector3(0.18,.04,28.08)
const FORK:=Vector3(.30,.09,20.23)
const SETTINGS_FILE:="user://wildhaven-open-coast-v22-settings.cfg"
const INTRO_END:=24.0
const TEXTS: Array[String]=[
	"A catastrophe emptied the world Anfa knew.",
	"For ten years below, sealed provisions kept him alive. His father's books taught him what he could not learn outside.",
	"Today, the shelter opens. What lies beyond it is his to discover."
]
enum Phase { TITLE, STORY, PLAY, PAUSE, SETTINGS }
var phase:=Phase.TITLE
var settings_return:=Phase.TITLE
var shelter: Node3D
var coast: Node3D
var story_camera: Camera3D
var story_clock:=0.0
var hud: CanvasLayer
var overlay: CanvasLayer
var menu_page: ColorRect
var menu_card: PanelContainer
var menu_title: Label
var subline: Label
var choices: VBoxContainer
var story_label: Label
var story_page: Control
var skip_button: Button
var resume_button: Button
var hud_area: PanelContainer
var region_text: Label
var region_hint: Label
var compass: Label
var volume:=.80
var sensitivity:=1.0
var show_hints:=true
var pause_on_focus:=false
var visited: Dictionary={}
var basin_engaged:=false

func _ready() -> void:
	super._ready()
	get_window().title="WILDHAVEN - Chapter I: Open Coast v22"
	saves.stem="user://wildhaven-open-coast-v22"
	hud=main_label.get_parent().get_parent().get_parent().get_parent()
	story_camera=Camera3D.new()
	add_child(story_camera)
	story_camera.fov=57.0
	build_interface()
	load_preferences()
	show_title()

func south_rim() -> float:
	return 43.05

func make_world() -> void:
	super.make_world()
	shelter=Shelter.new()
	world.add_child(shelter)
	coast=Coast.new()
	world.add_child(coast)
	var sign:=Vector3(.85,0,19.10)
	Art.tube(world,sign,sign+Vector3.UP*1.65,.08,"#715c46")
	Art.box(world,sign+Vector3(-.36,1.47,0),Vector3(.88,.17,.08),"#a68f64")
	Art.box(world,sign+Vector3(.31,1.19,0),Vector3(.86,.17,.08),"#b2986e")

func initial_position() -> Vector3:
	return OUTSIDE

func look_multiplier() -> float:
	return sensitivity

func build_interface() -> void:
	var page: Control=main_label.get_parent().get_parent().get_parent()
	hud_area=panel(page,Vector4(0,0,0,0),Vector4(24,24,414,102))
	var stack:=VBoxContainer.new()
	hud_area.add_child(stack)
	compass=tag(stack,"",13,Color("#c5af7f"))
	region_text=tag(stack,"",23,Color("#f7f0e4"))
	region_hint=tag(stack,"",14,Color("#d3dfd7"))
	region_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

	overlay=CanvasLayer.new()
	overlay.layer=20
	add_child(overlay)
	menu_page=ColorRect.new()
	menu_page.color=Color("#101b2594")
	overlay.add_child(menu_page)
	menu_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_card=panel(menu_page,Vector4(0,.5,0,.5),Vector4(45,-224,497,225))
	menu_card.mouse_filter=Control.MOUSE_FILTER_STOP
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",11)
	menu_card.add_child(column)
	tag(column,"W I L D H A V E N     /     C H A P T E R   I",14,Color("#dbba83"))
	menu_title=tag(column,"",39,Color("#f5ede0"))
	subline=tag(column,"",15,Color("#c5d4cc"))
	subline.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	choices=VBoxContainer.new()
	choices.add_theme_constant_override("separation",10)
	column.add_child(choices)
	story_page=Control.new()
	overlay.add_child(story_page)
	story_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	story_page.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var lower:=panel(story_page,Vector4(.5,1,.5,1),Vector4(-302,-139,302,-47))
	story_label=tag(lower,"",20,Color("#f1e9da"))
	story_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	story_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	story_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	skip_button=Button.new()
	story_page.add_child(skip_button)
	skip_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip_button.offset_left=-188
	skip_button.offset_top=22
	skip_button.offset_right=-24
	skip_button.offset_bottom=62
	skip_button.text="Skip cinematic"
	skip_button.pressed.connect(finish_story)

func wipe_buttons() -> void:
	for child in choices.get_children():
		choices.remove_child(child)
		child.queue_free()

func button(copy: String,action: Callable,secondary: bool=false) -> Button:
	var control:=Button.new()
	control.text=copy
	control.custom_minimum_size.y=46
	control.add_theme_font_size_override("font_size",16)
	var normal:=StyleBoxFlat.new()
	normal.bg_color=Color("#283943") if secondary else Color("#39544c")
	normal.border_color=Color("#65786c")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	var hover:=normal.duplicate() as StyleBoxFlat
	hover.bg_color=Color("#526c60")
	control.add_theme_stylebox_override("normal",normal)
	control.add_theme_stylebox_override("hover",hover)
	control.add_theme_stylebox_override("pressed",hover)
	choices.add_child(control)
	control.pressed.connect(action)
	return control

func screen(state: Phase) -> void:
	phase=state
	paused=state!=Phase.PLAY
	hud.visible=state==Phase.PLAY
	menu_page.visible=state in [Phase.TITLE,Phase.SETTINGS,Phase.PAUSE]
	story_page.visible=state==Phase.STORY
	rainworks.pause_audio(paused)
	if state!=Phase.PLAY:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	wipe_buttons()

func show_title() -> void:
	screen(Phase.TITLE)
	story_camera.make_current()
	story_camera.global_position=Vector3(17.4,8.2,27.5)
	story_camera.look_at(Vector3(-12.9,1.23,4.4))
	menu_title.text="Open Coast"
	subline.text="Start with Anfa's story, then choose your own way along the coast."
	var start:=button("New expedition",begin_story)
	resume_button=button("Continue from coast trailhead",continue_saved,true)
	resume_button.disabled=saves.latest().is_empty()
	button("Settings",func(): open_settings(Phase.TITLE),true)
	start.grab_focus()

func begin_story() -> void:
	book=Ledger.new()
	elapsed=0.0
	basin_engaged=false
	visited.clear()
	move.reset()
	player.position=Vector3(.13,-.52,38.0)
	player.velocity=Vector3.ZERO
	avatar.visible=false
	refresh_basin()
	screen(Phase.STORY)
	story_clock=0.0
	story_camera.make_current()
	stage_story()
	skip_button.grab_focus()

func stage_story() -> void:
	var t:=story_clock
	if t<6.5:
		var u:=smoothstep(0.,6.5,t)
		story_camera.global_position=Vector3(.32,1.01,40.06).lerp(Vector3(-.53,1.08,38.78),u)
		story_camera.look_at(Vector3(-1.87,.73,37.12))
		story_label.text=TEXTS[0]
	elif t<16.4:
		var u:=smoothstep(6.5,16.4,t)
		story_camera.global_position=Vector3(.86,1.13,40.52).lerp(Vector3(.88,1.34,38.63),u)
		story_camera.look_at(Vector3(2.33,.42,38.75).lerp(Vector3(-1.94,.72,37.26),u))
		story_label.text=TEXTS[1]
	else:
		var u:=smoothstep(18.65,INTRO_END,t)
		story_camera.global_position=Vector3(.08,1.47,34.74).lerp(Vector3(.13,1.63,28.74),u)
		story_camera.look_at(Vector3(.1,1.51,22.4))
		story_label.text=TEXTS[2]
	shelter.sample(smoothstep(16.8,19.1,t))

func finish_story() -> void:
	if phase!=Phase.STORY:
		return
	enter_coast(OUTSIDE)
	message("Feel the coast open around you. The ridge and cove are both walkable.",8.0)
	update_hud()

func enter_coast(pos: Vector3) -> void:
	player.position=pos
	player.velocity=Vector3.ZERO
	yaw.rotation.y=0.
	pitch.rotation.x=-.19
	recover.reset()
	boom.spring_length=3.1 if pos.z>25.0 else 5.32
	move.reset()
	shelter.sample(1.0)
	avatar.visible=true
	screen(Phase.PLAY)
	camera.make_current()
	update_hud()

func continue_saved() -> void:
	var candidate:=saves.latest()
	if candidate.is_empty() or not book.restore(candidate.world):
		subline.text="No valid Open Coast checkpoint."
		return
	elapsed=0.0
	basin_engaged=book.s.spent>0 or book.s.rain_key
	refresh_basin()
	enter_coast(FORK)
	message("Checkpoint restored at the trailhead.")

func pause_menu() -> void:
	screen(Phase.PAUSE)
	menu_title.text="Expedition paused"
	subline.text="The coast and its tide only advance while you play."
	button("Resume",resume_play).grab_focus()
	button("Save at coast trailhead",save_run,true)
	button("Settings",func(): open_settings(Phase.PAUSE),true)
	button("Return to title",show_title,true)

func save_run() -> void:
	if "--basin-qa" in OS.get_cmdline_user_args():
		subline.text="QA mode leaves your playtest files unchanged."
		return
	subline.text="Saved. Continue starts at the coast trailhead." if saves.write(book) else "Could not verify a saved checkpoint."

func resume_play() -> void:
	screen(Phase.PLAY)
	camera.make_current()

func open_settings(from: Phase) -> void:
	settings_return=from
	screen(Phase.SETTINGS)
	menu_title.text="Settings"
	subline.text="These preferences only apply to this playtest."
	slider("Game volume",0.0,1.0,volume,.05,func(v: float): volume=v; apply_preferences())
	slider("Look sensitivity",.45,2.0,sensitivity,.05,func(v: float): sensitivity=v)
	var hints:=CheckButton.new()
	hints.text="Show movement hints"
	hints.button_pressed=show_hints
	choices.add_child(hints)
	hints.toggled.connect(func(on: bool): show_hints=on; apply_preferences())
	settings_extra()
	button("Back",close_settings,true).grab_focus()

func slider(copy: String,lo: float,hi: float,value: float,step_size: float,changed: Callable) -> void:
	tag(choices,copy,15,Color("#d8dcd0"))
	var s:=HSlider.new()
	s.min_value=lo
	s.max_value=hi
	s.step=step_size
	s.value=value
	s.custom_minimum_size.y=22
	choices.add_child(s)
	s.value_changed.connect(changed)

func preference_path() -> String:
	return SETTINGS_FILE

func settings_extra() -> void:
	pass

func save_extra(_prefs: ConfigFile) -> void:
	pass

func load_extra(_prefs: ConfigFile) -> void:
	pass

func close_settings() -> void:
	if not "--basin-qa" in OS.get_cmdline_user_args():
		var prefs:=ConfigFile.new()
		prefs.set_value("controls","look",sensitivity)
		prefs.set_value("audio","volume",volume)
		prefs.set_value("controls","hints",show_hints)
		save_extra(prefs)
		prefs.save(preference_path())
	if settings_return==Phase.PAUSE:
		pause_menu()
	else:
		show_title()

func load_preferences() -> void:
	if not "--basin-qa" in OS.get_cmdline_user_args():
		var prefs:=ConfigFile.new()
		if prefs.load(preference_path())==OK:
			var v:=float(prefs.get_value("audio","volume",.8))
			var l:=float(prefs.get_value("controls","look",1.))
			volume=clampf(v,0.,1.) if is_finite(v) else .80
			sensitivity=clampf(l,.45,2.0) if is_finite(l) else 1.0
			show_hints=bool(prefs.get_value("controls","hints",true))
			load_extra(prefs)
	apply_preferences()

func apply_preferences() -> void:
	AudioServer.set_bus_mute(0,volume<=.001)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(volume,.001)))
	controls.get_parent().visible=show_hints

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and phase==Phase.PLAY and is_instance_valid(menu_page) and not lock:
		pause_on_focus=true

func _input(event: InputEvent) -> void:
	var escape: bool=event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE
	var start: bool=event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START
	if escape or start:
		get_viewport().set_input_as_handled()
		match phase:
			Phase.STORY: finish_story()
			Phase.PLAY: pause_menu()
			Phase.PAUSE: resume_play()
			Phase.SETTINGS: close_settings()

func _unhandled_input(event: InputEvent) -> void:
	if phase!=Phase.PLAY:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int=event.physical_keycode if event.physical_keycode else event.keycode
		if key==KEY_F2 or key==KEY_F9:
			return
	super._unhandled_input(event)

func _physics_process(dt: float) -> void:
	if pause_on_focus:
		pause_on_focus=false
		if phase==Phase.PLAY:
			pause_menu()
	if phase==Phase.STORY:
		story_clock+=dt
		stage_story()
		if story_clock>=INTRO_END:
			finish_story()
	elif phase==Phase.PLAY and not lock:
		var goal:=lerpf(5.32,3.1,smoothstep(24.4,28.08,player.position.z))
		boom.spring_length=move_toward(boom.spring_length,goal,dt*5.0)
		super._physics_process(dt)
		update_hud()

func near_action() -> String:
	if phase!=Phase.PLAY:
		return ""
	var p:=player.position
	for mark: String in ["ridge","cove","fork"]:
		var v: Vector2=Coast.RIDGE if mark=="ridge" else (Coast.COVE if mark=="cove" else Vector2(.53,19.47))
		if Vector2(p.x,p.z).distance_to(v)<1.44:
			return mark
	return super.near_action()

func caption_for(id: String) -> String:
	match id:
		"fork": return "Read the trail sign"
		"ridge": return "Survey the ridge"
		"cove": return "Read the cove tide post"
	return super.caption_for(id)

func use(id: String) -> void:
	match id:
		"fork": message("West: Cedar Ridge. East: Tideglass Cove. Ahead: the old orchard.",12.0)
		"ridge":
			visited.ridge=true
			message("High ground. The coast opens below, and the stone orchard channel is easier to see.",12.0)
		"cove":
			visited.cove=true
			message("The lower pool floods on this tide. The shelf beside the post stays dry." if last_tide>.68 else "Low water exposes the pool crossing. The higher shore stays dry through the next rise.",12.0)
		_:
			if id!="":
				basin_engaged=true
			super.use(id)
	update_hud()

func depth_at(p: Vector3,t: float) -> float:
	if is_instance_valid(coast) and p.x>=14.0:
		return coast.depth(p)
	return super.depth_at(p,t)

func tick_visual(t: float,dt: float) -> void:
	super.tick_visual(t,dt)
	coast.apply_tide(last_tide,t)

func update_hud() -> void:
	var p:=player.position
	var in_basin:=basin_engaged and absf(p.x)<13.0 and p.z<14.0
	var card: PanelContainer=main_label.get_parent().get_parent()
	card.visible=in_basin
	hud_area.visible=not in_basin
	region_text.text="Cedar Ridge" if p.x<-17.0 else ("Tideglass Cove" if p.x>18.0 else "Shelter Coast")
	var degrees_n:=fposmod(-rad_to_deg(yaw.rotation.y),360.0)
	var direction: String=["N","NE","E","SE","S","SW","W","NW"][int(floorf((degrees_n+22.5)/45.0))%8]
	compass.text="%s    /    %03d°" % [direction,int(degrees_n)]
	var current: String=feedback.text if feedback.visible and notice_clock>0.0 else ""
	region_hint.text=current if current!="" else ("Esc opens pause and settings." if p.z>25.0 else "")
