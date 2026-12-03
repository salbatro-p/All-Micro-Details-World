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
	layer.add_child(panel_root)
	panel_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var bar:=PanelContainer.new()
	panel_root.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left=-319.0
	bar.offset_top=-139.0
	bar.offset_right=319.0
	bar.offset_bottom=-44.0
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#0d1923ee")
	style.set_corner_radius_all(6)
	style.set_border_width_all(1)
	style.border_color=Color("#617970")
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,14)
	bar.add_theme_stylebox_override("panel",style)
	copy=Look.label(bar,"",21,Look.PAPER)
	copy.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	copy.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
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

func begin(reduced_motion: bool) -> void:
	playing=true
	elapsed=0.0
	reduced=reduced_motion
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
	var y: float=Prologue.Y
	var at: Vector3
	var look: Vector3
	if elapsed<6.5:
		var u:=smoothstep(0.0,6.5,elapsed) if not reduced else .30
		at=Vector3(-.31,y+1.36,.31).lerp(Vector3(-.71,y+1.51,-.16),u)
		look=Vector3(-2.46,y+1.03,-2.42)
		copy.text="The catastrophe took the world Anfa knew."
	elif elapsed<16.4:
		var u:=smoothstep(6.5,16.4,elapsed) if not reduced else .32
		at=Vector3(.86,y+1.45,1.25).lerp(Vector3(1.07,y+1.56,1.27),u)
		look=Vector3(2.33,y+.95,1.83)
		copy.text="For ten years, sealed provisions kept him alive. His father's books taught him how to start again."
	else:
		var u:=smoothstep(16.4,LENGTH,elapsed) if not reduced else .34
		at=Vector3(.59,y+1.48,.52).lerp(Vector3(1.53,y+1.52,-.60),u)
		look=Vector3(2.65,y+1.28,-3.2)
		copy.text="Ten years below. The shore lies beyond the hatch."
	camera.global_position=at
	camera.look_at(look)

func finish() -> void:
	if not playing:
		return
	playing=false
	layer.hide()
	ended.emit()
