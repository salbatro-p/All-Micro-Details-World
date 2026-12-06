extends PanelContainer
signal observe_optics
signal close_requested
const Look = preload("res://presentation/palette.gd")
const Specimen = preload("res://presentation/specimen.gd")
const Book = preload("res://asag.gd")
const ICONS := {
	"MIN_QUARTZ":"quartz","wood":"wood","ironOre":"stone","motion":"hammer",
	"heat":"camp","glass":"glass","iron":"kiln","pump":"bench","motor":"hammer",
	"ohm":"beacon","ecology":"fiber","farm":"berries","camp":"camp","generator":"beacon",
	"factory":"kiln","automation":"bench","gateway":"quartz"
}
var model := Book.new()
var game_state: RefCounted
var search: LineEdit
var categories: OptionButton
var entries: ItemList
var tabs: OptionButton
var depths: OptionButton
var body: Label
var volts: SpinBox
var resistance: SpinBox
var lab: Label
var mass: SpinBox
var specimen: PanelContainer
var selected := "MIN_QUARTZ"
var result_count: Label
var topic_title: Label
var topic_status: Label
var topic_icon: TextureRect
var evidence_box: VBoxContainer
var article_scroll: ScrollContainer
var main: BoxContainer
var article: BoxContainer
var text_column: VBoxContainer
var lab_controls: BoxContainer
var lab_panel: PanelContainer
var lab_toggle: Button
var close_button: Button
var optics_button: Button
var optics_plate: TextureRect
var lab_open := false

func button(parent: Control,text: String) -> Button:
	var item := Button.new()
	item.text = text
	item.custom_minimum_size.y = 36.0
	Look.button_style(item)
	parent.add_child(item)
	return item

func number(row: Control,label_text: String,min_value: float,max_value: float,step: float,start: float) -> SpinBox:
	var field := HBoxContainer.new()
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(field)
	Look.label(field,label_text,13,Look.MUTED)
	var widget := SpinBox.new()
	widget.min_value = min_value
	widget.max_value = max_value
	widget.step = step
	widget.value = start
	widget.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_child(widget)
	return widget

func card(parent: Control) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel",Look.surface("panel",10))
	parent.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",7)
	panel.add_child(stack)
	return stack

func configure(state: RefCounted) -> void:
	game_state = state
	theme=Look.theme_for_game()
	add_theme_stylebox_override("panel",Look.surface("panel",14))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",9)
	add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var crest := TextureRect.new()
	crest.texture=preload("res://presentation/expedition_crest.svg")
	crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.custom_minimum_size=Vector2(38,38)
	header.add_child(crest)
	var title := Look.label(header,"ASAG  /  FIELD ATLAS",24,Look.PAPER)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lab_toggle = button(header,"Field lab")
	lab_toggle.pressed.connect(func() -> void: set_lab_open(not lab_open))
	close_button = button(header,"Close  [Esc / B]")
	close_button.pressed.connect(func() -> void: close_requested.emit())
	var subtitle := Look.label(column,"ALL SCIENCE & ARCHITECTURE GUIDE  ·  Knowledge is not a crafting unlock",13,Look.MUTED)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Look.rule(column)
	var filters := HBoxContainer.new()
	column.add_child(filters)
	search = LineEdit.new()
	search.placeholder_text = "Search topic, material or ID"
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.custom_minimum_size.y = 38
	search.add_theme_stylebox_override("normal",Look.panel(Color("#192e39"),Look.EDGE,6,8))
	filters.add_child(search)
	categories = OptionButton.new()
	Look.button_style(categories)
	categories.add_item("All")
	for name_of_category in Book.CATEGORIES:
		categories.add_item(name_of_category)
	filters.add_child(categories)
	main = BoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation",10)
	column.add_child(main)
	var index := card(main)
	result_count = Look.label(index,"",13,Look.MINT)
	entries = ItemList.new()
	entries.custom_minimum_size = Vector2(210,100)
	entries.size_flags_vertical = Control.SIZE_EXPAND_FILL
	entries.fixed_icon_size = Vector2i(32,32)
	entries.add_theme_constant_override("v_separation",8)
	entries.add_theme_stylebox_override("panel",Look.panel(Color("#10212b"),Color("#29444c"),5,5))
	index.add_child(entries)
	var right := card(main)
	right.size_flags_stretch_ratio = 2.6
	var topic := HBoxContainer.new()
	right.add_child(topic)
	topic_icon = TextureRect.new()
	topic_icon.custom_minimum_size = Vector2(58,58)
	topic_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	topic_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	topic.add_child(topic_icon)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topic.add_child(heading)
	topic_title = Look.label(heading,"",24,Look.PAPER)
	topic_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	topic_status = Look.label(heading,"",13,Look.MINT)
	topic_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Look.rule(right)
	var switches := HBoxContainer.new()
	right.add_child(switches)
	tabs = OptionButton.new()
	Look.button_style(tabs)
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for tab_name in Book.TABS:
		tabs.add_item(tab_name)
	switches.add_child(tabs)
	depths = OptionButton.new()
	Look.button_style(depths)
	for level in Book.DEPTHS:
		depths.add_item(level)
	switches.add_child(depths)
	article = BoxContainer.new()
	article.size_flags_vertical = Control.SIZE_EXPAND_FILL
	article.add_theme_constant_override("separation",8)
	right.add_child(article)
	article_scroll = ScrollContainer.new()
	article_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	article_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	article_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	article_scroll.custom_minimum_size.y = 100
	article.add_child(article_scroll)
	text_column = VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation",10)
	article_scroll.add_child(text_column)
	body = Look.label(text_column,"",17,Look.PAPER)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("line_spacing",5)
	body.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	optics_plate=TextureRect.new()
	optics_plate.texture=preload("res://presentation/skin/optics_plate.svg")
	optics_plate.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	optics_plate.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	optics_plate.custom_minimum_size.y=125
	optics_plate.tooltip_text="Illustrative converging lens ray diagram; not a measured experiment."
	text_column.add_child(optics_plate)
	optics_plate.hide()
	evidence_box = VBoxContainer.new()
	text_column.add_child(evidence_box)
	specimen = Specimen.new()
	article.add_child(specimen)
	lab_panel = PanelContainer.new()
	lab_panel.add_theme_stylebox_override("panel",Look.panel(Color("#132b31"),Look.EDGE,7,8))
	column.add_child(lab_panel)
	var lab_stack := VBoxContainer.new()
	lab_panel.add_child(lab_stack)
	Look.label(lab_stack,"FIELD LAB  /  IDEAL CALCULATIONS",13,Look.MINT)
	lab_controls = BoxContainer.new()
	lab_controls.add_theme_constant_override("separation",8)
	lab_stack.add_child(lab_controls)
	volts = number(lab_controls,"V",1,24,1,12)
	resistance = number(lab_controls,"Ω",50,1000,50,100)
	mass = number(lab_controls,"SiO₂ g",100,10000,100,100)
	lab = Look.label(lab_stack,"",14,Look.PAPER)
	lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	optics_button = button(column,"Run field optics [T]")
	optics_button.pressed.connect(func() -> void: observe_optics.emit())
	search.text_changed.connect(func(_v: String) -> void: refresh_index())
	categories.item_selected.connect(func(_i: int) -> void: refresh_index())
	entries.item_selected.connect(func(i: int) -> void:
		selected = str(entries.get_item_metadata(i))
		refresh_page())
	tabs.item_selected.connect(func(_i: int) -> void: refresh_page())
	depths.item_selected.connect(func(_i: int) -> void: refresh_page())
	for spin in [volts,resistance,mass]:
		spin.value_changed.connect(func(_v: float) -> void: refresh_lab())
	resized.connect(reflow)
	set_lab_open(false)
	refresh_index()
	refresh_lab()
	reflow()

func reflow() -> void:
	if not is_instance_valid(main):
		return
	main.vertical = size.x < 760.
	# Keep the reading surface usable: on smaller screens the specimen scrolls with text.
	var compact := size.x < 1020.
	if is_instance_valid(specimen):
		var destination: Node = text_column if compact else article
		if specimen.get_parent()!=destination:
			specimen.reparent(destination,false)
	article.vertical = false
	lab_controls.vertical = size.x < 640.
	entries.custom_minimum_size.y = 100 if main.vertical else 140

func set_lab_open(opened: bool) -> void:
	lab_open = opened
	lab_panel.visible = opened
	lab_toggle.text = "Hide field lab" if opened else "Field lab"
	Look.button_style(lab_toggle,opened)

func refresh_index() -> void:
	entries.clear()
	var active := -1
	var category := categories.get_item_text(categories.selected)
	for row in model.find_entries(search.text,category):
		var locked: bool = not model.reason(game_state,row).is_empty()
		var icon: Texture2D = load("res://presentation/icons/%s.svg" % ICONS.get(row.id,"quartz"))
		var idx := entries.add_item(row.name + ("  [Locked]" if locked else ""),icon)
		entries.set_item_metadata(idx,row.id)
		if locked:
			entries.set_item_custom_fg_color(idx,Look.WARM)
		if row.id == selected:
			active = idx
	result_count.text = "%d / %d topics" % [entries.item_count,model.entries.size()]
	if entries.item_count == 0:
		selected = ""
	else:
		active = maxi(0,active)
		entries.select(active)
		selected = str(entries.get_item_metadata(active))
	refresh_page()

func refresh_page() -> void:
	var entry := model.page(game_state,selected,tabs.selected,depths.selected)
	for child in evidence_box.get_children():
		evidence_box.remove_child(child)
		child.queue_free()
	specimen.visible = selected == "MIN_QUARTZ" and not entry.is_empty()
	optics_plate.visible=selected=="MIN_QUARTZ" and not entry.is_empty()
	article_scroll.set_deferred("scroll_vertical",0)
	optics_button.visible = selected == "MIN_QUARTZ"
	if entry.is_empty():
		topic_icon.texture = null
		topic_title.text = "No matching topics"
		topic_status.text = "Change search or category"
		body.text = "No matches. Try another topic or category."
		return
	topic_icon.texture = load("res://presentation/icons/%s.svg" % ICONS.get(selected,"quartz"))
	topic_title.text = entry.title
	topic_status.text = "LOCKED  /  "+entry.locked if not entry.locked.is_empty() else "REFERENCE  /  "+Book.DEPTHS[depths.selected]
	topic_status.add_theme_color_override("font_color",Look.WARM if not entry.locked.is_empty() else Look.MINT)
	var lines: PackedStringArray = [entry.body]
	if not entry.locked.is_empty():
		lines.append("\nLocked: " + entry.locked)
	if not entry.extra.is_empty():
		lines.append("\n" + entry.extra)
	if not entry.source.is_empty():
		lines.append("\nSource: " + entry.source)
	if tabs.selected == 7:
		for branch in entry.evidence:
			lines.append("%s: %s" % [branch,", ".join(entry.evidence[branch])])
			var heading := Look.label(evidence_box,str(branch),14,Look.MINT)
			heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var stages := PackedStringArray()
			for stage in Book.STAGES:
				stages.append(("✓ " if stage in entry.evidence[branch] else "○ ")+stage)
			var stage_line := Look.label(evidence_box,"  ·  ".join(stages),13,Look.PAPER)
			stage_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.text = "\n".join(lines)
	optics_button.disabled = not game_state.world().buildings.has("lens") or game_state.count("quartz")<1 or game_state.knowledge.get("optics_tested",false)
	optics_button.text = "Optics evidence recorded" if game_state.knowledge.get("optics_tested",false) else "Run field optics [T]  ·  Lens + 1 quartz"

func refresh_lab() -> void:
	var result := Book.ohm(volts.value,resistance.value)
	var quartz := Book.composition(mass.value)
	lab.text = "IDEAL MODEL · %.1f mA · %.2f W     |     QUARTZ COMPOSITION · %.2f g Si · %.2f g O (not extraction output)" % [
		result.milliamps,result.watts,quartz.silicon,quartz.oxygen]
