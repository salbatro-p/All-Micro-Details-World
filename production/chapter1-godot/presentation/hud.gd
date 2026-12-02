extends Control
## Responsive HUD component. Only updates display values when they change.
const Look = preload("res://presentation/palette.gd")
const GOLD := Look.MINT
const INK := Color("#111d26")
const PAPER := Color("#f0ebdf")
const MUTED := Color("#a9b9b9")
var chapter: Label
var objective: Label
var interaction: Label
var inventory: Label
var status_labels: Array[Label] = []
var meters: Array[ProgressBar] = []
var compass: Label
var controls: Label
var screen_status: HBoxContainer
var controls_group: PanelContainer
var last_notice := ""
var finish_card: PanelContainer
var action_label: Label
var action_panel: PanelContainer
var breath_panel: PanelContainer
var breath_meter: ProgressBar
var breath_hint: Label
var impact_text: Label
var impact_tween: Tween
var base_scale := 1.0
var applied_scale := 0.0

func box(bg: Color, edge: Color, margin: int = 13, radius: int = 5) -> StyleBoxFlat:
	var out := StyleBoxFlat.new()
	out.bg_color = bg
	out.border_color = edge
	out.set_border_width_all(1)
	out.set_corner_radius_all(radius)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		out.set_content_margin(side,margin)
	return out

func label(group: Control, text: String, size: int, color: Color) -> Label:
	var item := Label.new()
	item.text = text
	item.add_theme_font_size_override("font_size",size)
	item.add_theme_color_override("font_color",color)
	group.add_child(item)
	return item

func panel(free: Control, rect: Vector4, anchor: Vector4) -> PanelContainer:
	var item := PanelContainer.new()
	free.add_child(item)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.anchor_left = anchor.x
	item.anchor_top = anchor.y
	item.anchor_right = anchor.z
	item.anchor_bottom = anchor.w
	item.offset_left = rect.x
	item.offset_top = rect.y
	item.offset_right = rect.z
	item.offset_bottom = rect.w
	item.add_theme_stylebox_override("panel",box(Color(0.055,0.090,0.12,0.91),Color("#4e5b57")))
	return item

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mission := panel(self,Vector4(34,30,433,138),Vector4.ZERO)
	var stack := VBoxContainer.new()
	mission.add_child(stack)
	var brand := HBoxContainer.new()
	brand.add_theme_constant_override("separation",12)
	stack.add_child(brand)
	label(brand,"◆   W I L D H A V E N",16,GOLD)
	chapter = label(brand," /  I",14,MUTED)
	objective = label(stack,"",25,PAPER)
	interaction = label(stack,"",15,GOLD)
	interaction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interaction.custom_minimum_size.x = 338
	var nav := panel(self,Vector4(-124,29,124,63),Vector4(0.5,0,0.5,0))
	nav.add_theme_stylebox_override("panel",box(Color(0.055,0.09,0.12,0.74),Color("#4e5b57"),7))
	compass = label(nav,"W    ·    N    ·    E",14,GOLD)
	compass.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bottom := panel(self,Vector4(34,-104,408,-32),Vector4(0,1,0,1))
	screen_status = HBoxContainer.new()
	screen_status.add_theme_constant_override("separation",20)
	bottom.add_child(screen_status)
	var names := ["VITALITY","NOURISHMENT","HYDRATION"]
	var colors := [Color("#c08575"),Color("#cfab70"),Color("#70b4b8")]
	for index in range(names.size()):
		var group := VBoxContainer.new()
		group.custom_minimum_size.x = 95
		screen_status.add_child(group)
		status_labels.append(label(group,names[index],12,PAPER))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(88,6)
		bar.show_percentage = false
		bar.max_value = 100.0
		bar.add_theme_stylebox_override("background",box(Color("#253542"),Color("#253542"),0,4))
		bar.add_theme_stylebox_override("fill",box(colors[index],colors[index],0,4))
		group.add_child(bar)
		meters.append(bar)
	var inv := panel(self,Vector4(-315,-105,-34,-62),Vector4(1,1,1,1))
	inventory = label(inv,"",14,MUTED)
	inventory.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_group = panel(self,Vector4(-460,-51,-34,-25),Vector4(1,1,1,1))
	controls_group.add_theme_stylebox_override("panel",box(Color(0.055,0.09,0.12,0.8),Color("#4e5b57"),6))
	controls = label(controls_group,"",13,PAPER)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	finish_card = panel(self,Vector4(-12,-12,12,12),Vector4(0.5,0.5,0.5,0.5))
	finish_card.add_theme_stylebox_override("panel",box(Color(0.01,0.015,0.02,0.6),Color("#8dac9e"),0,50))
	var aim := label(finish_card,"·",16,GOLD)
	aim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action_panel = panel(self,Vector4(-164,70,164,112),Vector4(0.5,0.5,0.5,0.5))
	action_panel.add_theme_stylebox_override("panel",Look.panel(Color(0.06,0.11,0.14,0.9),Look.MINT,5,8))
	action_label = label(action_panel,"",16,Look.PAPER)
	action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action_panel.hide()
	var damage := panel(self,Vector4(-160,119,160,157),Vector4(0.5,0.5,0.5,0.5))
	damage.add_theme_stylebox_override("panel",Look.panel(Color(0.10,0.065,0.065,0.91),Color("#bc756a"),5,7))
	impact_text = label(damage,"",16,Look.WARM)
	impact_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	damage.hide()
	breath_panel = panel(self,Vector4(-173,-109,173,-47),Vector4(0.5,1,0.5,1))
	var oxygen := VBoxContainer.new()
	breath_panel.add_child(oxygen)
	breath_hint = label(oxygen,"",13,Look.MINT)
	breath_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	breath_meter = ProgressBar.new()
	breath_meter.custom_minimum_size = Vector2(280,7)
	breath_meter.show_percentage = false
	breath_meter.add_theme_stylebox_override("background",box(Color("#24445a"),Color("#24445a"),0,3))
	breath_meter.add_theme_stylebox_override("fill",box(Color("#70c5c0"),Color("#70c5c0"),0,3))
	oxygen.add_child(breath_meter)
	breath_panel.hide()
	resized.connect(reflow)
	reflow()

func water_status(swimming: bool,air: float,under: bool,pad: bool) -> void:
	breath_panel.visible = swimming or air < 99.9
	breath_meter.value = air
	var binding := "A surface  ·  RB dive" if pad else "Space surface  ·  Ctrl dive"
	breath_hint.text = ("AIR %d%%   " % roundi(air)) + (binding if swimming else "recovering")
	breath_hint.modulate = Color("#ff9390") if under and air<25.0 else Color.WHITE

func impact_feedback(value: String) -> void:
	if impact_tween != null and impact_tween.is_valid():
		impact_tween.kill()
	impact_text.text = value
	impact_text.get_parent().show()
	impact_tween = create_tween()
	impact_tween.tween_interval(1.65)
	impact_tween.tween_callback(impact_text.get_parent().hide)

func reflow() -> void:
	var tight := size.x < 900.0
	controls_group.visible = not tight
	if tight:
		compass.get_parent().hide()
	else:
		compass.get_parent().show()

func show_state(state: RefCounted, interior: bool, studied: bool, event_text: String, nearby: String, facing: float, reading: bool, local_action: String = "", pad: bool = false) -> void:
	if reading:
		hide()
		return
	show()
	if not is_equal_approx(base_scale,applied_scale):
		applied_scale = base_scale
		objective.add_theme_font_size_override("font_size",roundi(25*base_scale))
		interaction.add_theme_font_size_override("font_size",roundi(15*base_scale))
		action_label.add_theme_font_size_override("font_size",roundi(16*base_scale))
		inventory.add_theme_font_size_override("font_size",roundi(14*base_scale))
	action_panel.visible = not local_action.is_empty()
	action_label.text = ("X    " if pad else "E    ") + local_action if not local_action.begins_with("Gateway") else local_action
	chapter.text = " /  PROLOGUE" if interior else " /  CHAPTER I"
	objective.text = ("Open the bulkhead" if studied else "The last night below") if interior else ("The first shore" if state.occupied=="overworld" else "The far shore")
	if interior:
		interaction.text = "Take what your father left behind." if not studied else "Follow the teal light to the hatch."
	elif state.occupied == "overworld" and not state.world().buildings.has("axe"):
		interaction.text = "Gather wood, stone and fiber. Build your first tool."
	else:
		interaction.text = event_text
	screen_status.get_parent().visible = not interior
	inventory.get_parent().visible = not interior
	compass.get_parent().visible = not interior and size.x >= 900.0
	finish_card.visible = not interior
	if interior:
		controls.text = "LS  Move      X  Inspect      Y  Notebook" if pad else "WASD  Move      E  Inspect      J  Notebook"
		return
	var stats := [state.health,state.food,state.water]
	for i in range(3):
		meters[i].value = stats[i]
	var packed: PackedStringArray = []
	for name_of_item in state.ITEMS:
		if state.count(name_of_item) > 0:
			packed.append("%s %d" % [name_of_item.capitalize(),state.count(name_of_item)])
	inventory.text = "FIELD PACK    " + ("Empty" if packed.is_empty() else "  ·  ".join(packed))
	controls.text = "X  Interact     Y  ASAG     View  Kit     Menu  Pause" if pad else "E  Interact     J  ASAG     I  Kit     X/C  Terrain     Esc  Pause"
	var directions := ["N","NW","W","SW","S","SE","E","NE"]
	var mid := posmod(roundi(facing / TAU * 8.0),8)
	compass.text = "%s      ·      %s      ·      %s" % [directions[posmod(mid-1,8)],directions[mid],directions[posmod(mid+1,8)]]
