extends Node3D
signal ended
const Look=preload("res://presentation/palette.gd")
const Prologue=preload("res://prologue.gd")
const LENGTH:=24.0
var camera: Camera3D
var layer: CanvasLayer
var panel_root: Control
var copy: Label
var skip: Button
var top_bar: ColorRect
var bottom_bar: ColorRect
var cut_veil: ColorRect
var shot_title: Label
var progress: ProgressBar
var subtitle_panel: PanelContainer
var current_shot := -1
var elapsed:=0.0
var playing:=false
var reduced:=false

func _ready() -> void:
	camera=Camera3D.new()
	camera.fov=49.
	add_child(camera)
	layer=CanvasLayer.new()
	layer.layer=30
	add_child(layer)
	panel_root=Control.new()
	panel_root.theme=Look.theme_for_game()
	layer.add_child(panel_root)
	panel_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	top_bar = ColorRect.new()
	top_bar.color = Color("#080f16")
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_root.add_child(top_bar)
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 76.
	bottom_bar = ColorRect.new()
	bottom_bar.color = Color("#080f16")
	bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_root.add_child(bottom_bar)
	bottom_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.offset_top = -104.
	var brand := HBoxContainer.new()
	panel_root.add_child(brand)
	brand.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	brand.position = Vector2(26,13)
	brand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var crest := TextureRect.new()
	crest.texture = preload("res://presentation/expedition_crest.svg")
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.custom_minimum_size = Vector2(48,48)
	crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand.add_child(crest)
	var brand_copy := VBoxContainer.new()
	brand.add_child(brand_copy)
	Look.label(brand_copy,"WILDHAVEN  /  CHAPTER I",12,Look.MINT)
	shot_title = Look.label(brand_copy,"FIRST LIGHT",18,Look.PAPER)
	var bar:=PanelContainer.new()
	subtitle_panel=bar
	panel_root.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left=-319.0
	bar.offset_top=-150.0
	bar.offset_right=319.0
	bar.offset_bottom=-35.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#0d1923ee")
	style.set_corner_radius_all(6)
	style.set_border_width_all(1)
	style.border_color=Color("#617970")
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,14)
	bar.add_theme_stylebox_override("panel",Look.surface("panel",14))
	copy=Look.label(bar,"",19,Look.PAPER)
	copy.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	copy.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	progress = ProgressBar.new()
	progress.show_percentage = false
	progress.max_value = LENGTH
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_root.add_child(progress)
	progress.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	progress.offset_left=28.
	progress.offset_right=-28.
	progress.offset_top=-18.
	progress.offset_bottom=-13.
	progress.add_theme_stylebox_override("background",Look.panel(Color("#293a43"),Color("#293a43"),2,0))
	progress.add_theme_stylebox_override("fill",Look.panel(Look.MINT,Look.MINT,2,0))
	cut_veil = ColorRect.new()
	cut_veil.color = Color(0.015,0.025,0.035,0.)
	cut_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Fade only the picture; subtitles and skip stay legible.
	panel_root.add_child(cut_veil)
	panel_root.move_child(cut_veil,0)
	cut_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_root.resized.connect(reflow)
	reflow()
	skip=Button.new()
	skip.text="Skip opening"
	skip.custom_minimum_size=Vector2(158,42)
	panel_root.add_child(skip)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left=-183
	skip.offset_top=23
	skip.offset_right=-22
	skip.offset_bottom=68
	Look.button_style(skip,false)
	skip.pressed.connect(finish)
	layer.hide()

func reflow() -> void:
	var half := minf(319.,maxf(130.,panel_root.size.x*.5-20.))
	subtitle_panel.offset_left=-half
	subtitle_panel.offset_right=half
	copy.add_theme_font_size_override("font_size",17 if panel_root.size.x<850. else 21)

# Fade to near-black at the actual three authored cut boundaries. No flash or motion in reduced mode.
static func cut_opacity(time: float, reduced_motion: bool) -> float:
	if reduced_motion:
		return 0.
	var distance := minf(absf(time),absf(time-LENGTH))
	for boundary in [6.5,16.4]:
		distance=minf(distance,absf(time-boundary))
	return .96*(1.-smoothstep(0.,.34,distance))

func begin(reduced_motion: bool) -> void:
	playing=true
	elapsed=0.0
	reduced=reduced_motion
	current_shot=-1
	camera.make_current()
	layer.show()
	skip.grab_focus()
	update_shot()

func _process(dt: float) -> void:
	if playing:
		advance(dt)

func advance(dt: float) -> void:
	if not playing:
		return
	elapsed+=dt
	if elapsed>=LENGTH:
		finish()
		return
	update_shot()

func update_shot() -> void:
	progress.value=elapsed
	cut_veil.color.a=cut_opacity(elapsed,reduced)
	var shot := 0 if elapsed<6.5 else (1 if elapsed<16.4 else 2)
	if shot!=current_shot:
		current_shot=shot
		shot_title.text=["THE LOST WORLD","TEN YEARS BELOW","FIRST LIGHT"][shot]
		copy.text=["The catastrophe took the world Anfa knew.","For ten years, sealed provisions kept him alive. His father's books taught him how to start again.","Ten years below. The shore lies beyond the hatch."][shot]
	var y: float=Prologue.Y
	var at: Vector3
	var look: Vector3
	if elapsed<6.5:
		var u:=smoothstep(0.0,6.5,elapsed) if not reduced else .30
		at=Vector3(-.31,y+1.36,.31).lerp(Vector3(-.71,y+1.51,-.16),u)
		look=Vector3(-2.46,y+1.03,-2.42)
	elif elapsed<16.4:
		var u:=smoothstep(6.5,16.4,elapsed) if not reduced else .32
		at=Vector3(.86,y+1.45,1.25).lerp(Vector3(1.07,y+1.56,1.27),u)
		look=Vector3(2.33,y+.95,1.83)
	else:
		var u:=smoothstep(16.4,LENGTH,elapsed) if not reduced else .34
		at=Vector3(.59,y+1.48,.52).lerp(Vector3(1.53,y+1.52,-.60),u)
		look=Vector3(2.65,y+1.28,-3.2)
	camera.global_position=at
	camera.look_at(look)
	camera.fov=49. if reduced else lerpf(49.,46.,smoothstep(0.,LENGTH,elapsed))

func finish() -> void:
	if not playing:
		return
	playing=false
	cut_veil.color.a=0.
	layer.hide()
	ended.emit()
