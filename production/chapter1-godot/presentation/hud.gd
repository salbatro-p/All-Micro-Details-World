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
var notice: Label
var survey_line: Label
var wildlife_line: Label
var build_line: Label
var build_palette: PanelContainer
var mission_box: PanelContainer
var kit_panel: PanelContainer
var inventory: Label
var quick_supply_counts: Dictionary = {}
var quick_supply_icons: Dictionary = {}
const ICON_AXE=preload("res://presentation/field_axe.svg")
const ICON_HAMMER=preload("res://presentation/field_hammer.svg")
var tool_panel: PanelContainer
var tool_cards: Dictionary={}
var tool_icons: Dictionary={}
var tool_labels: Dictionary={}
var tool_state := ""
var status_labels: Array[Label] = []
var meters: Array[ProgressBar] = []
var compass: Label
var bearing: Label
var compass_strip: Control
var compact_bearing: Label
var bearing_angle := 0.
var bearing_distance := -1.
var bearing_reading := ""
var wildlife_card: PanelContainer
var wildlife_icon: TextureRect
var wildlife_signature := ""
var controls: Label
var pickup_label: Label
var pickup_icon:TextureRect
var pickup_panel: PanelContainer
var receipt_remaining:float=0.0
var receipt_event:String=""
var pickup_material := ""
var pickup_gain := 0
var pickup_total := 0
var screen_status: HBoxContainer
var vital_panel: PanelContainer
var vital_icons: Array[TextureRect] = []
var vital_warning: Label
var vital_warning_key := ""
var vital_warning_panel: PanelContainer
var last_vital_values: Array = []
var controls_group: PanelContainer
var last_notice := ""
var notice_remaining:float=0.0
var finish_card: PanelContainer
var reticle: Control
var action_label: Label
var harvest_panel: PanelContainer
var harvest_icon: TextureRect
var harvest_title: Label
var harvest_segments: HBoxContainer
var harvest_signature := ""
var harvest_count := 0
var harvest_required := 0
var harvest_resource := ""
var action_panel: PanelContainer
var last_action_text:String=""
var breath_panel: PanelContainer
var breath_meter: ProgressBar
var breath_hint: Label
var impact_text: Label
var impact_tween: Tween
var base_scale := 1.0
var exploration_hints := true
var applied_scale := 0.0
var reduced_motion := false
var receipt_tween: Tween
var impact_fx: ColorRect
var impact_fx_tween: Tween
var mission_brand: HBoxContainer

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
	item.add_theme_font_override("font",Look.typeface(size>=20))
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
	theme=Look.theme_for_game()
	mission_box = panel(self,Vector4(26,25,369,25),Vector4.ZERO)
	var mission := mission_box
	var card := box(Color(0.035,0.071,0.094,0.91),Color("#40594e"),12,8)
	card.border_width_left = 3
	mission.add_theme_stylebox_override("panel",card)
	var stack := VBoxContainer.new()
	mission.add_child(stack)
	stack.add_theme_constant_override("separation",5)
	var brand := HBoxContainer.new()
	mission_brand = brand
	brand.add_theme_constant_override("separation",12)
	stack.add_child(brand)
	var crest := TextureRect.new()
	crest.texture=preload("res://presentation/expedition_crest.svg")
	crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.custom_minimum_size=Vector2(25,25)
	crest.mouse_filter=Control.MOUSE_FILTER_IGNORE
	brand.add_child(crest)
	label(brand,"W I L D H A V E N",15,GOLD)
	chapter = label(brand," /  I",14,MUTED)
	objective = label(stack,"",23,PAPER)
	objective.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	interaction = label(stack,"",15,GOLD)
	interaction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interaction.custom_minimum_size.x = 245
	notice = label(stack,"",13,Look.WARM)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.max_lines_visible = 3
	notice.add_theme_color_override("font_shadow_color",Color("#0b151a"))
	survey_line = label(stack,"",13,Look.MINT)
	survey_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	survey_line.hide()
	compact_bearing = label(stack,"",12,Look.WARM)
	compact_bearing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	compact_bearing.hide()
	wildlife_card = PanelContainer.new()
	wildlife_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(wildlife_card)
	var wildlife_row := HBoxContainer.new()
	wildlife_card.add_child(wildlife_row)
	wildlife_icon = TextureRect.new()
	wildlife_icon.custom_minimum_size = Vector2(24,24)
	wildlife_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wildlife_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wildlife_icon.texture = preload("res://presentation/icons/ui_wildlife.svg")
	wildlife_row.add_child(wildlife_icon)
	wildlife_line=label(wildlife_row,"",13,Look.WARM)
	wildlife_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wildlife_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wildlife_line.hide()
	wildlife_card.hide()
	build_line=label(stack,"",13,Look.MINT)
	build_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_line.hide()
	build_palette = preload("res://presentation/build_palette.gd").new()
	add_child(build_palette)
	build_palette.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	build_palette.offset_left = -344
	build_palette.offset_right = -28
	build_palette.offset_top = 84
	build_palette.hide()
	var nav := panel(self,Vector4(-164,23,164,23),Vector4(0.5,0,0.5,0))
	nav.add_theme_stylebox_override("panel",Look.surface("panel",7))
	var navigation := VBoxContainer.new()
	navigation.add_theme_constant_override("separation",2)
	nav.add_child(navigation)
	compass = label(navigation,"N  000°",11,GOLD)
	compass.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_strip = preload("res://presentation/field_compass.gd").new()
	navigation.add_child(compass_strip)
	bearing = label(navigation,"",12,Look.WARM)
	bearing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bearing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bearing.hide()
	var bottom := panel(self,Vector4(26,-106,400,-26),Vector4(0,1,0,1))
	vital_panel=bottom
	bottom.add_theme_stylebox_override("panel",Look.surface("panel",9))
	var vital_stack := VBoxContainer.new()
	bottom.add_child(vital_stack)
	screen_status = HBoxContainer.new()
	screen_status.add_theme_constant_override("separation",12)
	vital_stack.add_child(screen_status)
	var names := ["HP","FOOD","WATER"]
	var pictograms := ["heart","food","water"]
	var colors := [Color("#c08575"),Color("#cfab70"),Color("#70b4b8")]
	for index in range(names.size()):
		var group := VBoxContainer.new()
		group.custom_minimum_size.x = 88
		group.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		screen_status.add_child(group)
		var top := HBoxContainer.new()
		group.add_child(top)
		var art := TextureRect.new()
		art.texture = load("res://presentation/icons/vital_%s.svg"%pictograms[index])
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size=Vector2(22,22)
		art.mouse_filter=Control.MOUSE_FILTER_IGNORE
		top.add_child(art)
		vital_icons.append(art)
		status_labels.append(label(top,names[index],12,PAPER))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(76,9)
		bar.show_percentage = false
		bar.max_value = 100.0
		bar.add_theme_stylebox_override("background",box(Color("#253542"),Color("#253542"),0,4))
		bar.add_theme_stylebox_override("fill",box(colors[index],colors[index],0,4))
		group.add_child(bar)
		meters.append(bar)
	vital_warning_panel=PanelContainer.new()
	vital_warning_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	vital_warning_panel.add_theme_stylebox_override("panel",Look.panel(Color("#392a27"),Color("#b17960"),5,5))
	vital_stack.add_child(vital_warning_panel)
	vital_warning=label(vital_warning_panel,"",12,Look.WARM)
	vital_warning.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	vital_warning_panel.hide()
	var inv := panel(self,Vector4(-315,-105,-34,-62),Vector4(1,1,1,1))
	kit_panel = inv
	var pack_row := HBoxContainer.new()
	pack_row.add_theme_constant_override("separation",7)
	inv.add_child(pack_row)
	inventory = label(pack_row,"PACK",12,MUTED)
	inventory.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id: String in ["berries","water"]:
		var supply := HBoxContainer.new()
		supply.add_theme_constant_override("separation",3)
		pack_row.add_child(supply)
		var pic := TextureRect.new()
		pic.texture = load("res://presentation/icons/%s.svg" % id)
		pic.custom_minimum_size = Vector2(24,24)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		supply.add_child(pic)
		quick_supply_icons[id] = pic
		quick_supply_counts[id] = label(supply,"0",14,PAPER)
	pickup_panel=panel(self,Vector4(-315,-165,-34,-116),Vector4(1,1,1,1))
	pickup_panel.add_theme_stylebox_override("panel",Look.panel(Color("#18332e"),Look.MINT,6,9))
	var receipt_row:=HBoxContainer.new()
	pickup_panel.add_child(receipt_row)
	pickup_icon=TextureRect.new()
	pickup_icon.custom_minimum_size=Vector2(30,30)
	pickup_icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pickup_icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	receipt_row.add_child(pickup_icon)
	pickup_label=label(receipt_row,"",17,Look.PAPER)
	pickup_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	pickup_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	pickup_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	pickup_panel.hide()
	tool_panel=panel(self,Vector4(-147,-139,147,-83),Vector4(.5,1,.5,1))
	tool_panel.add_theme_stylebox_override("panel",box(Color("#10202a"),Color("#435b5a"),5))
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	tool_panel.add_child(row)
	for id:String in ["axe","hammer"]:
		var cell:=PanelContainer.new()
		cell.custom_minimum_size=Vector2(131,42)
		cell.mouse_filter=Control.MOUSE_FILTER_IGNORE
		row.add_child(cell)
		var h:=HBoxContainer.new()
		h.add_theme_constant_override("separation",5)
		cell.add_child(h)
		var icon:=TextureRect.new()
		icon.custom_minimum_size=Vector2(32,32)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture=ICON_AXE if id=="axe" else ICON_HAMMER
		h.add_child(icon)
		tool_cards[id]=cell
		tool_icons[id]=icon
		tool_labels[id]=label(h,"",13,PAPER)
	tool_panel.hide()
	controls_group = panel(self,Vector4(-460,-51,-34,-25),Vector4(1,1,1,1))
	controls_group.add_theme_stylebox_override("panel",box(Color(0.055,0.09,0.12,0.8),Color("#4e5b57"),6))
	controls = label(controls_group,"",13,PAPER)
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	finish_card = panel(self,Vector4(-16,-16,16,16),Vector4(0.5,0.5,0.5,0.5))
	finish_card.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	reticle = preload("res://presentation/field_reticle.gd").new()
	finish_card.add_child(reticle)
	action_panel = panel(self,Vector4(-164,141,164,178),Vector4(0.5,0.5,0.5,0.5))
	action_panel.add_theme_stylebox_override("panel",Look.panel(Color(0.06,0.11,0.14,0.9),Look.MINT,5,8))
	action_label = label(action_panel,"",16,Look.PAPER)
	action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	action_label.custom_minimum_size.x=250
	action_panel.hide()
	harvest_panel = panel(self,Vector4(-130,48,130,90),Vector4(.5,.5,.5,.5))
	harvest_panel.add_theme_stylebox_override("panel",Look.panel(Color(0.05,0.105,0.13,.92),Look.EDGE,6,6))
	var harvest_row := HBoxContainer.new()
	harvest_row.add_theme_constant_override("separation",8)
	harvest_panel.add_child(harvest_row)
	harvest_icon = TextureRect.new()
	harvest_icon.custom_minimum_size = Vector2(32,32)
	harvest_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	harvest_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	harvest_row.add_child(harvest_icon)
	var harvest_stack := VBoxContainer.new()
	harvest_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	harvest_row.add_child(harvest_stack)
	harvest_title = label(harvest_stack,"",12,Look.PAPER)
	harvest_segments = HBoxContainer.new()
	harvest_segments.add_theme_constant_override("separation",4)
	harvest_stack.add_child(harvest_segments)
	harvest_panel.hide()
	impact_fx = ColorRect.new()
	impact_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	impact_fx.color = Color(0.48,0.12,0.08,0.)
	add_child(impact_fx)
	move_child(impact_fx,0)
	impact_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var edge_material := ShaderMaterial.new()
	edge_material.shader = preload("res://presentation/impact_edge.gdshader")
	impact_fx.material = edge_material
	var damage := panel(self,Vector4(-160,-100,160,-62),Vector4(0.5,0.5,0.5,0.5))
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

func show_tools(owned: Dictionary, active: String, shown: bool) -> void:
	tool_panel.visible=shown
	var signature:="%s:%s:%s" % [owned.has("axe"),owned.has("hammer"),active]
	if signature==tool_state:
		return
	tool_state=signature
	for id:String in ["axe","hammer"]:
		var have:=owned.has(id)
		var in_hand:=id==active and have
		var cell:PanelContainer=tool_cards[id]
		cell.add_theme_stylebox_override("panel",box(Color("#233e3a") if in_hand else Color("#15252e"),Look.MINT if in_hand else Color("#445653"),4))
		tool_icons[id].modulate=Color.WHITE if have else Color(.54,.59,.61)
		var title:String="Field axe" if id=="axe" else "Stone hammer"
		tool_labels[id].text=title+"\n"+("IN HAND" if in_hand else ("IN KIT" if have else "NOT CRAFTED"))

# Receipts describe committed outcomes only; their lifetime is visible gameplay UI time.
func gather_receipt(material: String, gained: int, total: int) -> void:
	if receipt_remaining>0.0 and pickup_material==material and pickup_total+gained==total:
		pickup_gain+=gained
	else:
		pickup_gain=gained
	pickup_material=material
	pickup_icon.texture=load("res://presentation/icons/%s.svg"%material)
	receipt_event="+%d %s  •  Added to pack" % [gained,material]
	update_receipt_total(total)
	show_receipt()
	receipt_remaining=2.8

# Actual consumption receipt: show the measured recovery, including partial recovery at the cap.
func supply_receipt(id: String, restored: int, remaining: int) -> void:
	clear_gather_receipt()
	pickup_icon.texture=load("res://presentation/icons/%s.svg"%id)
	pickup_label.text="+%d %s  |  %d left" % [restored,"hydration" if id=="water" else "food",remaining]
	show_receipt()
	receipt_remaining=2.8

func craft_receipt(id:String) -> void:
	clear_gather_receipt()
	var names:Dictionary={"axe":"Field axe ready","hammer":"Stone hammer ready","bench":"Workbench built","camp":"Camp built","lens":"Lens crafted","beacon":"Beacon built","kiln":"Kiln built"}
	pickup_icon.texture=load("res://presentation/icons/%s.svg"%id)
	pickup_label.text=str(names.get(id,id.capitalize()+" ready"))
	show_receipt()
	receipt_remaining=3.5

func show_receipt() -> void:
	var was_visible := pickup_panel.visible
	pickup_panel.show()
	if receipt_tween != null and receipt_tween.is_valid():
		receipt_tween.kill()
	if not was_visible and not reduced_motion:
		pickup_panel.modulate.a = .15
		receipt_tween = create_tween()
		receipt_tween.tween_property(pickup_panel,"modulate:a",1.0,.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		pickup_panel.modulate.a = 1.0

func clear_gather_receipt() -> void:
	if receipt_tween != null and receipt_tween.is_valid():
		receipt_tween.kill()
	pickup_panel.modulate.a = 1.0
	receipt_remaining=0.0
	receipt_event=""
	pickup_material=""
	pickup_gain=0
	pickup_total=0
	pickup_panel.hide()

func update_receipt_total(total: int) -> void:
	pickup_total=total
	var reading := "+%d %s  |  %d in pack" % [pickup_gain,pickup_material.capitalize(),total]
	if pickup_label.text!=reading:
		pickup_label.text=reading

func set_bearing(reading: String, relative: float = 0., distance: float = -1.) -> void:
	bearing_reading = reading
	bearing_angle = relative
	bearing_distance = distance if not reading.is_empty() else -1.
	if bearing.text!=reading:
		bearing.text=reading
		bearing.visible=not reading.is_empty()
	if compact_bearing.text!=reading:
		compact_bearing.text=reading
	compact_bearing.visible = size.x<1120. and not reading.is_empty()

func set_survey_line(value: String) -> void:
	if survey_line.text!=value: survey_line.text=value
	survey_line.visible = not value.is_empty()

func show_build_catalog(active: bool, state: RefCounted, index: int = 0, orientation: int = 0, offset: int = 0, checked: bool = false, reason: String = "", pad: bool = false) -> void:
	build_palette.update_catalog(active,state,index,orientation,offset,checked,reason,pad)

func set_build_line(value: String) -> void:
	if build_line.text!=value:
		build_line.text=value
	build_line.visible=not value.is_empty()
	# Preserve the semantic build line for the current HUD contract; the illustrated catalog owns details.
	if build_palette.visible:
		build_line.add_theme_font_size_override("font_size",12)

func set_wildlife_line(value: String) -> void:
	wildlife_card.visible=not value.is_empty()
	wildlife_line.visible=not value.is_empty()
	if wildlife_signature==value:
		return
	wildlife_signature=value
	wildlife_line.text=value
	var danger:bool=value.contains("CHARGE") or value.contains("WARNING")
	var observing:bool=value.contains("Observ")
	var tone:Color=Color("#ffad92") if danger else (Look.MINT if observing else Look.WARM)
	wildlife_line.add_theme_color_override("font_color",tone)
	wildlife_icon.modulate=tone
	var background := Color("#402726") if danger else (Color("#193831") if observing else Color("#302e26"))
	var treatment := Look.panel(background,tone.darkened(.35),5,5)
	treatment.border_width_left=3
	wildlife_card.add_theme_stylebox_override("panel",treatment)

func water_status(swimming: bool,air: float,under: bool,pad: bool) -> void:
	breath_panel.visible = swimming or air < 99.9
	breath_meter.value = air
	var copy:String=air_copy(swimming,air,under,pad)
	if breath_hint.text!=copy: breath_hint.text=copy
	var tone:Color=Color("#ffad92") if under and air<=25.0 else (Look.MINT if not under else Color.WHITE)
	if breath_hint.get_theme_color("font_color")!=tone: breath_hint.add_theme_color_override("font_color",tone)

static func air_copy(swimming:bool,air:float,under:bool,pad:bool) -> String:
	var surface:String="A" if pad else "Space"
	if under and air<=25.0: return "AIR %d%% · SURFACE (%s)"%[roundi(air),surface]
	var binding:String="A surface · RB dive" if pad else "Space surface · Ctrl dive"
	return "AIR %d%% · %s"%[roundi(air),binding if swimming else "recovering"]

# Only committed material strikes are displayed; wind-up never increases this count.
func show_harvest_progress(material: String, count: int, required: int, hit: bool) -> void:
	var active := not material.is_empty() and required>0
	if harvest_panel.visible!=active:
		harvest_panel.visible=active
		position_interaction_panels()
	var signature := "%s:%d:%d:%s" % [material,count,required,hit]
	if signature==harvest_signature:
		return
	harvest_signature = signature
	harvest_resource = material if active else ""
	harvest_count = clampi(count,0,maxi(0,required)) if active else 0
	harvest_required = required if active else 0
	reticle.set_harvest_hit(active and hit)
	if not active:
		return
	harvest_icon.texture = load("res://presentation/icons/%s.svg" % material)
	harvest_title.text = "%s   %d / %d" % [material.capitalize(),harvest_count,required]
	while harvest_segments.get_child_count()>required:
		var old := harvest_segments.get_child(harvest_segments.get_child_count()-1)
		harvest_segments.remove_child(old)
		old.queue_free()
	while harvest_segments.get_child_count()<required:
		var segment := ColorRect.new()
		segment.custom_minimum_size = Vector2(20,7)
		segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		harvest_segments.add_child(segment)
	for i in range(required):
		var segment: ColorRect = harvest_segments.get_child(i)
		segment.color = (Look.WARM if hit and i==harvest_count-1 else Look.MINT) if i<harvest_count else Color("#344853")

func impact_feedback(value: String) -> void:
	if impact_tween != null and impact_tween.is_valid():
		impact_tween.kill()
	impact_text.text = value
	impact_text.get_parent().show()
	if impact_fx_tween != null and impact_fx_tween.is_valid():
		impact_fx_tween.kill()
	impact_fx.color.a=0.
	if not reduced_motion:
		impact_fx.color.a=.26
		impact_fx_tween=create_tween()
		impact_fx_tween.tween_property(impact_fx,"color:a",0.,.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	impact_tween = create_tween()
	impact_tween.tween_interval(1.65)
	impact_tween.tween_callback(impact_text.get_parent().hide)

# No flashing and no change to simulation. Priority is measured from the same survival values.
static func warning_for(stats: Array) -> String:
	if stats[0]<24:
		return "health"
	if stats[1]<=0 or stats[2]<=0:
		return "depleted"
	if stats[2]<24:
		return "water"
	if stats[1]<24:
		return "food"
	return ""

func update_vitals(stats: Array, pad: bool) -> void:
	var key := warning_for(stats)
	var copy := ""
	match key:
		"health": copy="LOW HEALTH  ·  Find safety"
		"depleted": copy="SUPPLIES DEPLETED  ·  Restore food / water"
		"water": copy="LOW WATER  ·  Drink from pack" if pad else "LOW WATER  ·  H to drink"
		"food": copy="LOW FOOD  ·  Eat from pack" if pad else "LOW FOOD  ·  R to eat"
	vital_warning_panel.visible=not key.is_empty()
	if vital_warning.text!=copy:
		vital_warning.text=copy
	vital_warning_key=key
	for i in range(3):
		var reading: float=clampf(float(stats[i]),0.,100.)
		if meters[i].value!=reading:
			meters[i].value=reading
		var stat_copy := "%s  %d" % [["HP","FOOD","WATER"][i],roundi(reading)]
		if status_labels[i].text!=stat_copy:
			status_labels[i].text=stat_copy
		status_labels[i].modulate=Color("#ff9e8d") if reading<24 else Color.WHITE
		vital_icons[i].modulate=Color("#ffb18f") if reading<24 else Color.WHITE
	last_vital_values=stats.duplicate()

func reflow() -> void:
	var tight := size.x < 900.0
	vital_panel.offset_left=14. if tight else 26.
	vital_panel.offset_right=350. if tight else 400.
	build_palette.offset_left = -320.0 if tight else -344.0
	build_palette.offset_right = -15.0 if tight else -28.0
	build_palette.offset_top = 18.0 if tight else 84.0
	mission_box.offset_right = 313.0 if tight else 369.0
	kit_panel.offset_left = -222.0 if tight else -315.0
	pickup_panel.offset_left=kit_panel.offset_left
	pickup_panel.offset_top=-176. if tight else -165.
	pickup_panel.offset_bottom=-119. if tight else -116.
	# Reserve separate vertical lanes for vitals, tools and underwater air.
	var narrow := size.x < 1120.0
	tool_panel.offset_top = -182.0 if narrow else -139.0
	tool_panel.offset_bottom = -126.0 if narrow else -83.0
	breath_panel.offset_bottom = -191.0 if narrow else -47.0
	breath_panel.offset_top = -245.0 if narrow else -109.0
	position_interaction_panels()
	controls_group.visible = not tight
	compass.get_parent().get_parent().visible = size.x>=1120.
	compact_bearing.visible = size.x<1120. and not bearing_reading.is_empty()

# A side interaction lane preserves the complete central weapon/contact silhouette.
# Normal interactions retain their old anchor; active harvest uses a separate lane.
func position_interaction_panels() -> void:
	var short_screen:=size.y<620.
	var active:=harvest_panel.visible
	if active:
		var lane_width:=minf(316.,maxf(220.,size.x*.30))
		for item: PanelContainer in [harvest_panel,action_panel]:
			item.anchor_left=1.
			item.anchor_right=1.
			item.anchor_top=0.
			item.anchor_bottom=0.
			item.offset_left=-lane_width-18.
			item.offset_right=-18.
		harvest_panel.offset_top=92.
		harvest_panel.offset_bottom=137.
		action_panel.offset_top=145.
		action_panel.offset_bottom=194.
		action_label.custom_minimum_size.x=maxf(0.,lane_width-22.)
	else:
		for item: PanelContainer in [harvest_panel,action_panel]:
			item.anchor_left=.5
			item.anchor_right=.5
			item.anchor_top=.5
			item.anchor_bottom=.5
		harvest_panel.offset_left=-130.
		harvest_panel.offset_right=130.
		harvest_panel.offset_top=20. if short_screen else 43.
		harvest_panel.offset_bottom=62. if short_screen else 85.
		action_panel.offset_left=-164.
		action_panel.offset_right=164.
		action_panel.offset_top=70. if short_screen else 96.
		action_panel.offset_bottom=107. if short_screen else 133.
		action_label.custom_minimum_size.x=250.

func announce(value:String) -> void:
	last_notice=value
	notice_remaining=7.0 if not value.is_empty() else 0.0
func _process(delta:float) -> void:
	if receipt_remaining>0.0 and pickup_panel.is_visible_in_tree():
		receipt_remaining=maxf(0.0,receipt_remaining-delta)
		if receipt_remaining<=0.0: pickup_panel.hide()
	if visible and notice_remaining>0.0:
		notice_remaining=maxf(0.0,notice_remaining-delta)
		if notice_remaining<=0.0 and is_instance_valid(notice):
			notice.hide()
			if not objective.visible and not survey_line.visible and not wildlife_line.visible and not build_line.visible and not compact_bearing.visible:
				mission_box.hide()

func show_state(state: RefCounted, interior: bool, studied: bool, event_text: String, nearby: String, facing: float, reading: bool, local_action: String = "", pad: bool = false, focused_task: String = "", course:Array=[]) -> void:
	if reading:
		hide()
		return
	show()
	if not is_equal_approx(base_scale,applied_scale):
		applied_scale = base_scale
		objective.add_theme_font_size_override("font_size",roundi(23*base_scale))
		interaction.add_theme_font_size_override("font_size",roundi(15*base_scale))
		action_label.add_theme_font_size_override("font_size",roundi(16*base_scale))
		inventory.add_theme_font_size_override("font_size",roundi(14*base_scale))
		for hint_label: Label in [notice,survey_line,wildlife_line,build_line,breath_hint,controls]:
			hint_label.add_theme_font_size_override("font_size",roundi(13*base_scale))
		for stat_label in status_labels:
			stat_label.add_theme_font_size_override("font_size",roundi(12*base_scale))
	action_panel.visible = not local_action.is_empty()
	reticle.set_target(action_panel.visible)
	var action_text:String=("X  ·  " if pad else "Right click / E  ·  ") + local_action if not local_action.begins_with("Gateway") and not local_action.contains("Hold ") and not local_action.contains("Tap ") and not local_action.contains(" | ") and not local_action.contains("  ·  ") else local_action
	if last_action_text!=action_text:
		last_action_text=action_text
		action_label.text=action_text
	chapter.text = " /  PROLOGUE" if interior else " /  CHAPTER I"
	var next := next_step(state,interior,studied,pad)
	var objective_copy:String="Field construction" if build_line.visible else str(next[0])
	var interaction_copy:String="Choose a piece and check its footprint." if build_line.visible else str(next[1])
	interaction.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var explicit:bool=course.size()==2 and not str(course[0]).is_empty() and not interior and not build_line.visible
	var guidance:=exploration_hints or interior or build_line.visible or explicit
	objective.visible=guidance
	interaction.visible=guidance and (focused_task.is_empty() or build_line.visible or explicit)
	if explicit:
		objective_copy=str(course[0])
		interaction_copy=str(course[1])
	elif exploration_hints and not build_line.visible and not focused_task.is_empty():
		objective_copy=focused_task
	if objective.text!=objective_copy: objective.text=objective_copy
	if interaction.text!=interaction_copy: interaction.text=interaction_copy
	if event_text!=last_notice: announce(event_text)
	if notice.text!=event_text: notice.text=event_text
	notice.visible = not interior and notice_remaining>0.0 and not event_text.is_empty() and event_text!=receipt_event
	compact_bearing.visible = not interior and size.x<1120. and not bearing_reading.is_empty()
	mission_box.visible = guidance or notice.visible or survey_line.visible or wildlife_line.visible or build_line.visible or compact_bearing.visible
	mission_brand.visible = guidance
	vital_panel.visible = not interior
	kit_panel.visible = not interior and size.x >= 690.0
	compass.get_parent().get_parent().visible = not interior and size.x >= 1120.0
	finish_card.visible = not interior
	if interior:
		controls.text = "LS  Move      X  Inspect      Y  Notebook" if pad else "WASD  Move    Mouse  Look    Right click  Use    F1  Help"
		return
	var stats := [state.health,state.food,state.water]
	update_vitals(stats,pad)
	for id: String in quick_supply_counts:
		var amount: int = state.count(id)
		var count_label: Label = quick_supply_counts[id]
		var pic: TextureRect = quick_supply_icons[id]
		var copy := str(amount)
		if count_label.text != copy:
			count_label.text = copy
		var low: bool = (state.food<24 if id=="berries" else state.water<24)
		count_label.modulate = Color("#ffb18f") if low else Color.WHITE
		pic.modulate.a = 1.0 if amount>0 else 0.45
	if pickup_panel.visible and not pickup_material.is_empty():
		update_receipt_total(state.count(pickup_material))
	inventory.text = "PACK · View" if pad else "PACK · I"
	controls.text = "RT Gather   X Use   View Pack   Y ASAG" if pad else "LMB Gather   R Eat   H Drink   I Pack   F1 Help"
	var directions := ["N","NW","W","SW","S","SE","E","NE"]
	var mid := posmod(roundi(facing / TAU * 8.0),8)
	var degrees := posmod(roundi(-rad_to_deg(facing)),360)
	var heading_copy := "%s  %03d°" % [directions[mid],degrees]
	if compass.text!=heading_copy:
		compass.text=heading_copy
	compass_strip.update_reading(facing,bearing_angle,bearing_distance)


static func next_step(state: RefCounted,interior: bool,studied: bool,pad: bool) -> Array:
	if interior:
		return ["Open the bulkhead","Follow the teal light to the hatch."] if studied else ["The last night below","Inspect your father's library."]
	if state.occupied != "overworld":
		return ["The far shore","Explore. The gateway is your way back."]
	var built: Dictionary = state.world().buildings
	if not built.has("axe"):
		var needs: Dictionary = state.RECIPES.axe
		var enough: bool = state.count("wood")>=needs.wood and state.count("stone")>=needs.stone and state.count("fiber")>=needs.fiber
		return ["Make your first tool",("Open Kit to craft the axe." if pad else "Open your pack (I) to craft the axe.") if enough else "Wood %d/%d  ·  Stone %d/%d  ·  Fiber %d/%d" % [state.count("wood"),needs.wood,state.count("stone"),needs.stone,state.count("fiber"),needs.fiber]]
	if not built.has("bench"):
		return ["Set up a workbench","Gather wood and stone, then craft it in Kit."]
	if not state.knowledge.get("quartz_observed",false) and not built.has("hammer"):
		return ["Craft a stone hammer","Open Field Kit to craft it at your bench tier."]
	if not state.knowledge.get("quartz_observed",false):
		return ["Find quartz","Look for pale crystals. Aim and hold the gather control."]
	if not built.has("lens"):
		return ["Build a lens","Craft a lens from quartz and wood in Kit."]
	if not state.knowledge.get("optics_tested",false):
		return ["Run the optics experiment","Use the ASAG notebook with one spare quartz." if pad else "Press T or use ASAG with one spare quartz."]
	if not built.has("beacon"):
		return ["Power the gateway","Build the beacon using the glass from your optics test."]
	var e: Dictionary=state.world().get("island_works",{})
	if e.get("filed",false):
		return ["Foundation trial complete","Keep exploring. The final ASAG page is still sealed."]
	if int(e.get("flow",0))>=8 and int(e.get("harvests",0))>=1:
		return ["File the foundation trial","Bring your working results to the stone arch."]
	return ["Commission the Foundation Works","At the teal console northwest of camp: sustain pump cycles and collect a crop."]

