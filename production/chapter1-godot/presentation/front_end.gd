extends Control
signal command(id: String)
signal preference(key: String,value: Variant)
signal profile_selected(id: String)
const Look = preload("res://presentation/palette.gd")
var region: VBoxContainer
var kicker: Label
var headline: Label
var standfirst: Label
var badge: Label
var body: VBoxContainer
var scroller: ScrollContainer
var hint: Label
var game_has_save := false
var current := ""
var return_page := "title"
var preferences := {}
var actions: Dictionary = {}
var shade: TextureRect
var chart: ColorRect
var chart_caption: Label
var motion_reduced := false
var last_action := ""
var fade: Tween
var stock_grid:GridContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	shade = TextureRect.new()
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0,0.42,0.82,1.0])
	ramp.colors = PackedColorArray([Color("#08151e"),Color(0.034,0.078,0.104,0.94),Color(0.027,0.062,0.080,0.48),Color(0.02,0.05,0.07,0.20)])
	var texture := GradientTexture2D.new()
	texture.width = 384
	texture.height = 4
	texture.gradient = ramp
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	chart = ColorRect.new()
	add_child(chart)
	chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var linework := ShaderMaterial.new()
	linework.shader = preload("res://presentation/menu_chart.gdshader")
	chart.material = linework
	chart_caption = Look.label(self,"W I L D H A V E N   /   F I E L D   A T L A S",14,Look.MINT)
	chart_caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	chart_caption.offset_left = -342
	chart_caption.offset_top = -52
	chart_caption.offset_right = -38
	chart_caption.offset_bottom = -23
	chart_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	chart_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	region = VBoxContainer.new()
	region.name = "MenuContent"
	add_child(region)
	region.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	region.add_theme_constant_override("separation",7)
	kicker = Look.label(region,"◆  W I L D H A V E N",22,Look.MINT)
	headline = Look.label(region,"",68,Look.PAPER)
	standfirst = Look.label(region,"",18,Look.MUTED)
	standfirst.custom_minimum_size.y = 28
	standfirst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	region.add_child(HSeparator.new())
	scroller=ScrollContainer.new()
	scroller.name="MenuRows"
	scroller.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	scroller.follow_focus=true
	region.add_child(scroller)
	body = VBoxContainer.new()
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",7)
	scroller.add_child(body)
	# Feedback and navigation are fixed siblings, never on top of recipe rows.
	region.add_child(HSeparator.new())
	badge = Look.label(region,"",15,Look.WARM)
	badge.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	badge.custom_minimum_size.y = 22
	hint = Look.label(region,"",14,Look.MUTED)
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(reflow)
	hide()

func reflow() -> void:
	var left:=26. if size.x<920. else 63.
	var top:=25. if size.y<750. else 44.
	var width:=minf(size.x-left-20.,680. if current=="kit" else (660. if current=="controls" else 550.))
	region.offset_left=left
	region.offset_right=left+maxf(220.,width)-size.x
	region.offset_top=top
	region.offset_bottom=-22.
	headline.add_theme_font_size_override("font_size",48 if size.y<750. else 62)
	chart_caption.visible = current=="title" and size.x >= 960.0
	chart.visible = chart_caption.visible
	if is_instance_valid(stock_grid): stock_grid.columns=4 if size.x>=780 else 2

func clear_rows() -> void:
	stock_grid=null
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	actions.clear()

func button(id: String, name_of_action: String, icon: String, primary: bool = false) -> Button:
	var item := Button.new()
	item.text = "%s   %s" % [icon,name_of_action]
	item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	item.custom_minimum_size = Vector2(220,45)
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_font_size_override("font_size",19)
	Look.button_style(item,primary)
	body.add_child(item)
	actions[id] = item
	item.pressed.connect(func() -> void:
		last_action = id
		command.emit(id))
	return item

func stock_summary(state:RefCounted) -> void:
	var grid:=GridContainer.new()
	stock_grid=grid
	grid.columns=4 if size.x>=780 else 2
	grid.add_theme_constant_override("h_separation",5)
	grid.add_theme_constant_override("v_separation",5)
	body.add_child(grid)
	for id in state.ITEMS:
		var cell:=PanelContainer.new()
		cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		cell.add_theme_stylebox_override("panel",Look.panel(Look.SURFACE,Look.EDGE,7,4))
		grid.add_child(cell)
		var line:=HBoxContainer.new()
		cell.add_child(line)
		var pic:=TextureRect.new()
		pic.texture=load("res://presentation/icons/%s.svg"%id)
		pic.custom_minimum_size=Vector2(27,27)
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		line.add_child(pic)
		var amount:int=state.count(id)
		Look.label(line,"%s %d"%[id.capitalize(),amount],14,Look.PAPER if amount>0 else Look.MUTED)

func style_recipe(item:Button,id:String,ready:bool) -> void:
	item.icon=load("res://presentation/icons/%s.svg"%id)
	item.expand_icon=true
	item.add_theme_constant_override("icon_max_width",46)
	item.add_theme_constant_override("h_separation",10)
	Look.button_style(item,ready)
	item.custom_minimum_size.y=66

func restore_focus() -> void:
	var retained:BaseButton=actions.get(last_action) if current=="kit" else null
	if is_instance_valid(retained) and not retained.disabled:
		retained.grab_focus()
		scroller.ensure_control_visible.call_deferred(retained)
		return
	for child in body.get_children():
		if child is BaseButton and not child.disabled:
			child.grab_focus()
			return

func control_column(grid: Control, title: String, rows: Array) -> void:
	var group := PanelContainer.new()
	group.custom_minimum_size.x = 286.0
	group.add_theme_stylebox_override("panel",Look.panel(Look.SURFACE,Look.EDGE,8,12))
	grid.add_child(group)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",4)
	group.add_child(list)
	Look.label(list,title,14,Look.MINT)
	for row: Array in rows:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation",10)
		list.add_child(line)
		var action := Look.label(line,row[0],14,Look.PAPER)
		action.custom_minimum_size.x = 97
		Look.label(line,row[1],14,Look.WARM)

func page(id: String, available_save: bool) -> void:
	var previous:=current
	current = id
	if current!=previous:
		scroller.set_deferred("scroll_vertical",0)
	game_has_save = available_save
	clear_rows()
	badge.text = ""
	shade.modulate.a=.72 if id=="shore-view" else 1.0
	kicker.text = "◆  W I L D H A V E N"
	hint.text = "↑  ↓  Navigate    ·    Enter / A  Select    ·    Esc / B  Back"
	match id:
		"title":
			headline.text = "First Light"
			standfirst.text = "CHAPTER I    /    SURVIVAL  •  EXPLORATION  •  REBUILDING"
			if game_has_save:
				button("continue","Continue expedition","▶",true)
			button("new","New expedition","＋",not game_has_save)
			button("saves","Load expedition","↳")
			button("settings","Settings","≡")
			button("controls","Controls","⌁")
			button("quit","Quit to desktop","×")
			badge.text = "CHAPTER I  /  DEVELOPMENT BUILD  /  LOCAL SAVE"
		"pause":
			headline.text = "Paused"
			standfirst.text = "World time is frozen. Your expedition stays where you left it."
			button("resume","Resume expedition","▶",true)
			button("save","Save checkpoint","◇")
			button("toggle-guidance","Exploration hints: "+("On" if preferences.get("exploration_hints",true) else "Off"),"?")
			button("settings","Settings","≡")
			button("controls","Controls","⌁")
			button("title","Save & return to title","↩")
		"settings":
			headline.text = "Settings"
			standfirst.text = "CAMERA · AUDIO · ACCESSIBILITY"
			slider("field_of_view","Field of view",55,90,1)
			slider("look_speed","Look sensitivity",0.4,2,0.05)
			slider("volume","Game volume",0,1,0.05)
			slider("hud_scale","HUD scale",0.8,1.25,0.05)
			tick("invert_y","Invert vertical look")
			tick("reduced_motion","Reduce menu motion")
			tick("toggle_gather","Tap again to stop gathering")
			button("back","Back","↩")
		"controls":
			headline.text = "Controls"
			standfirst.text = "Aim at what you want to gather. Use the prompt beside the reticle."
			var grid := HBoxContainer.new()
			grid.add_theme_constant_override("separation",12)
			body.add_child(grid)
			control_column(grid,"KEYBOARD & MOUSE",[
				["Move / look","WASD / Mouse"],["Jump / climb","Space"],["Sprint / sneak","Shift / Ctrl"],
				["Gather","Left click"],["Use / place","Right click or E"],["Pack / build","I / B"],
				["Notebook","J"],["Dig / fill","X / C"],["Cross gateway","G"],["Pause / save","Esc / F5"]])
			control_column(grid,"GAMEPAD (XBOX)",[
				["Move / look","Left / Right stick"],["Jump / climb","A"],["Sprint / sneak","L3 / RB"],
				["Gather","RT"],["Use / place","X"],["Pack / build","View / B"],
				["Notebook","Y"],["Dig / fill","D-pad Left / Right"],["Cross gateway","LB"],["Pause / save","Menu / D-pad Up"]])
			badge.text = "CAMERA  V / Home: swap side / center   ·   R3: center    |    Ctrl / RB: dive"
			hint.text = "In play: F1 opens this guide   ·   Esc / B goes back"
			button("back","Back","↩")
		"saves":
			headline.text = "Expeditions"
			standfirst.text = "Choose a recovered checkpoint. New expeditions keep the older saves."
		"works","works-ops":
			headline.text = "Foundation Works" if id=="works" else "Operations"
			standfirst.text = "Connect working modules using game-unit power and water."
		"foundation-finale":
			headline.text = "Trial complete"
			standfirst.text = "A working shore settlement. The gateway’s purpose is still unknown."
			badge.text = "FOUNDATION PROOF FILED  /  ADVANCED ASAG PAGE STILL SEALED"
			button("resume","Keep exploring","›",true)
		"opening-routes":
			headline.text = "Choose your way"
			standfirst.text = "Optional bearings. No locked route, no required tutorial. You can change your mind at any time."
		"camp-garden":
			headline.text = "Camp Berry Bed"
			standfirst.text = "Food grows when time passes in the expedition."
		"shore-view":
			headline.text = "Shore Lookout"
			standfirst.text = "Same viewpoint. Compare what you can see without moving."
		"relay-chart":
			headline.text = "Relay Field Chart"
			standfirst.text = "A route note recovered from Stone Relay."
		"wildlife":
			headline.text = "Wildlife notes"
			standfirst.text = "Observations from this island, kept with your expedition."
		_:
			headline.text = "Field Kit"
			standfirst.text = "Review stock and choose a recipe without leaving the game."
	reflow()
	show()
	if fade != null and fade.is_valid():
		fade.kill()
	if not motion_reduced:
		modulate.a = 0.0
		fade = create_tween()
		fade.tween_property(self,"modulate:a",1.0,0.13)
	else:
		modulate.a = 1.0
	restore_focus.call_deferred()

func profile_button(id: String, name_of_profile: String) -> void:
	var item := button("profile-"+id,name_of_profile,"◇")
	item.pressed.connect(func() -> void: profile_selected.emit(id))

func slider(id: String,title: String,low: float,high: float,increment: float) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(525,41)
	body.add_child(row)
	var caption := Look.label(row,title,17,Look.PAPER)
	caption.custom_minimum_size.x = 184
	var knob := HSlider.new()
	knob.min_value = low
	knob.max_value = high
	knob.step = increment
	knob.value = preferences.get(id,low)
	knob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(knob)
	var number := Look.label(row,display_value(id,knob.value),16,Look.MINT)
	number.custom_minimum_size.x = 66
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	knob.value_changed.connect(func(value: float) -> void:
		number.text = display_value(id,value)
		preference.emit(id,value))

func display_value(key: String,value: float) -> String:
	match key:
		"field_of_view": return "%d°" % roundi(value)
		"volume","hud_scale": return "%d%%" % roundi(value*100.0)
	return "%.2f×" % value

func tick(id: String,title: String) -> void:
	var control := CheckButton.new()
	control.text = title
	control.button_pressed = preferences.get(id,false)
	control.custom_minimum_size.y = 30
	control.add_theme_color_override("font_color",Look.PAPER)
	body.add_child(control)
	control.toggled.connect(func(value: bool) -> void: preference.emit(id,value))
