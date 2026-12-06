extends RefCounted
## The same color, focus and component tokens for front end, HUD and notebook.
const INK := Color("#0d1720")
const SURFACE := Color("#14232d")
const EDGE := Color("#3a5458")
const MINT := Color("#8de1c1")
const PAPER := Color("#f4f4eb")
const MUTED := Color("#a3bebd")
const WARM := Color("#eac493")

static func panel(fill: Color, edge: Color, radius: int = 6, padding: int = 12) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_corner_radius_all(radius)
	box.set_border_width_all(1)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		box.set_content_margin(side,padding)
	return box

static func label(parent: Control, value: String, point: int, tone: Color) -> Label:
	var control := Label.new()
	control.text = value
	control.add_theme_font_size_override("font_size",point)
	control.add_theme_color_override("font_color",tone)
	parent.add_child(control)
	return control

static func button_style(control: BaseButton, primary: bool = false) -> void:
	var base := Color("#214c45") if primary else Color("#172832")
	var normal := panel(base,MINT.darkened(.36) if primary else EDGE,6,10)
	normal.border_width_left = 3 if primary else 1
	control.add_theme_stylebox_override("normal",normal)
	var hover := panel(base.lightened(0.13),MINT,6,10)
	hover.border_width_left = 3
	control.add_theme_stylebox_override("hover",hover)
	control.add_theme_stylebox_override("pressed",panel(base.darkened(0.20),WARM,6,10))
	control.add_theme_stylebox_override("hover_pressed",panel(base.darkened(0.12),WARM,6,10))
	control.add_theme_stylebox_override("disabled",panel(Color("#12212a"),Color("#263a44"),5,10))
	var outline := panel(Color.TRANSPARENT,MINT,5,1)
	outline.set_border_width_all(2)
	control.add_theme_stylebox_override("focus",outline)
	control.add_theme_color_override("font_color",PAPER)
	control.add_theme_color_override("font_hover_color",PAPER)
	control.add_theme_color_override("font_focus_color",PAPER)
	control.add_theme_color_override("font_disabled_color",Color("#738789"))
