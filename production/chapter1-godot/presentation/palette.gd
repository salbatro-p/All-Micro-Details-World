extends RefCounted
## The same color, focus and component tokens for front end, HUD and notebook.
const INK := Color("#0d1720")
const SURFACE := Color("#14232d")
const EDGE := Color("#3a5458")
const MINT := Color("#8de1c1")
const PAPER := Color("#f4f4eb")
const MUTED := Color("#a3bebd")
const WARM := Color("#eac493")
const SKINS := {
	"idle":preload("res://presentation/skin/idle.svg"),
	"primary":preload("res://presentation/skin/primary.svg"),
	"hover":preload("res://presentation/skin/hover.svg"),
	"pressed":preload("res://presentation/skin/pressed.svg"),
	"disabled":preload("res://presentation/skin/disabled.svg"),
	"panel":preload("res://presentation/skin/panel.svg")
}
static var shared_theme: Theme
static var display_font: FontVariation
static var reading_font: FontVariation

# Uses Godot's bundled fallback; no external font file or machine-specific font dependency.
static func typeface(display: bool = false) -> FontVariation:
	if display:
		if display_font==null:
			display_font=FontVariation.new()
			display_font.base_font=ThemeDB.fallback_font
			display_font.variation_embolden=.35
			display_font.spacing_glyph=1
		return display_font
	if reading_font==null:
		reading_font=FontVariation.new()
		reading_font.base_font=ThemeDB.fallback_font
	return reading_font
static var cached_surfaces: Dictionary = {}

static func surface(id: String, padding: int = 10) -> StyleBoxTexture:
	var key := "%s:%d" % [id,padding]
	if not cached_surfaces.has(key):
		var skin := StyleBoxTexture.new()
		skin.texture=SKINS[id]
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
			skin.set_texture_margin(side,12.)
			skin.set_content_margin(side,padding)
		cached_surfaces[key]=skin
	return cached_surfaces[key]

static func rule(parent: Control) -> TextureRect:
	var line := TextureRect.new()
	line.texture=preload("res://presentation/skin/rule.svg")
	line.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	line.stretch_mode=TextureRect.STRETCH_SCALE
	line.custom_minimum_size.y=8
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)
	return line

static func theme_for_game() -> Theme:
	if shared_theme!=null:
		return shared_theme
	var out := Theme.new()
	out.default_font_size=16
	out.default_font=typeface()
	out.set_constant("line_spacing","Label",4)
	out.set_color("font_color","Label",PAPER)
	for type: String in ["Button","OptionButton","CheckButton","LineEdit","ItemList","PopupMenu"]:
		out.set_color("font_color",type,PAPER)
		out.set_color("font_hover_color",type,PAPER)
		out.set_color("font_selected_color",type,PAPER)
		out.set_color("font_disabled_color",type,Color("#9bafb0"))
		out.set_color("font_placeholder_color",type,MUTED)
	for type: String in ["Button","OptionButton","CheckButton"]:
		out.set_stylebox("normal",type,surface("idle"))
		out.set_stylebox("hover",type,surface("hover"))
		out.set_stylebox("pressed",type,surface("pressed"))
		out.set_stylebox("disabled",type,surface("disabled"))
	out.set_stylebox("panel","PopupMenu",surface("panel",8))
	out.set_stylebox("hover","PopupMenu",surface("hover",6))
	out.set_stylebox("panel","ItemList",panel(INK,EDGE,5,6))
	out.set_stylebox("selected","ItemList",surface("primary",5))
	out.set_stylebox("selected_focus","ItemList",surface("hover",5))
	out.set_stylebox("normal","LineEdit",panel(INK,EDGE,5,8))
	out.set_stylebox("focus","LineEdit",panel(SURFACE,MINT,5,8))
	for type: String in ["VScrollBar","HScrollBar"]:
		out.set_stylebox("scroll",type,panel(Color("#14232d"),EDGE,3,2))
		out.set_stylebox("grabber",type,panel(Color("#537f79"),Color("#698e86"),3,3))
		out.set_stylebox("grabber_highlight",type,panel(Color("#7db2a1"),MINT,3,3))
		out.set_stylebox("grabber_pressed",type,panel(Color("#88bba8"),WARM,3,3))
	out.set_stylebox("separator","HSeparator",panel(Color("#355451"),Color("#355451"),0,1))
	out.set_constant("separation","HSeparator",5)
	shared_theme=out
	return out

static func panel(fill: Color, edge: Color, radius: int = 6, padding: int = 12) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_corner_radius_all(radius)
	box.set_border_width_all(1)
	if padding>=5:
		box.shadow_color=Color(0.01,0.025,0.035,.35)
		box.shadow_size=3
		box.shadow_offset=Vector2(0,2)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		box.set_content_margin(side,padding)
	return box

static func label(parent: Control, value: String, point: int, tone: Color) -> Label:
	var control := Label.new()
	control.text = value
	control.add_theme_font_size_override("font_size",point)
	control.add_theme_font_override("font",typeface(point>=20))
	control.add_theme_color_override("font_color",tone)
	parent.add_child(control)
	return control

static func button_style(control: BaseButton, primary: bool = false) -> void:
	control.add_theme_stylebox_override("normal",surface("primary" if primary else "idle"))
	control.add_theme_stylebox_override("hover",surface("hover"))
	control.add_theme_stylebox_override("pressed",surface("pressed"))
	control.add_theme_stylebox_override("hover_pressed",surface("pressed"))
	control.add_theme_stylebox_override("disabled",surface("disabled"))
	var outline := panel(Color.TRANSPARENT,MINT,5,1)
	outline.set_border_width_all(2)
	control.add_theme_stylebox_override("focus",outline)
	control.add_theme_color_override("font_color",PAPER)
	control.add_theme_color_override("font_hover_color",PAPER)
	control.add_theme_color_override("font_focus_color",PAPER)
	control.add_theme_color_override("font_disabled_color",Color("#9bafb0"))
