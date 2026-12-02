extends PanelContainer
signal observe_optics
const Look = preload("res://presentation/palette.gd")
const Specimen = preload("res://presentation/specimen.gd")
const Book = preload("res://asag.gd")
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

func button(parent: Control,text: String) -> Button:
	var item := Button.new()
	item.text = text
	item.custom_minimum_size.y = 36.0
	Look.button_style(item)
	parent.add_child(item)
	return item

func number(row: Control,label_text: String,min_value: float,max_value: float,step: float,start: float) -> SpinBox:
	var caption := Label.new()
	caption.text = label_text
	row.add_child(caption)
	var widget := SpinBox.new()
	widget.min_value = min_value
	widget.max_value = max_value
	widget.step = step
	widget.value = start
	row.add_child(widget)
	return widget

func configure(state: RefCounted) -> void:
	game_state = state
	custom_minimum_size = Vector2(970,540)
	var color := StyleBoxFlat.new()
	color.bg_color = Look.INK
	color.border_color = Look.EDGE
	color.set_border_width_all(1)
	color.set_corner_radius_all(5)
	color.content_margin_left = 24
	color.content_margin_right = 24
	color.content_margin_top = 20
	color.content_margin_bottom = 14
	add_theme_stylebox_override("panel",color)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "◆   ANFA’S FIELD NOTEBOOK"
	title.add_theme_font_size_override("font_size",29)
	title.add_theme_color_override("font_color",Look.MINT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	button(header,"Close [Esc]").pressed.connect(hide)
	var subtitle := Label.new()
	subtitle.text = "ASAG   /   ALL SCIENCE & ARCHITECTURE GUIDE"
	subtitle.add_theme_color_override("font_color",Color("#94aaa9"))
	subtitle.add_theme_font_size_override("font_size",14)
	column.add_child(subtitle)
	column.add_child(HSeparator.new())
	var filters := HBoxContainer.new()
	column.add_child(filters)
	search = LineEdit.new()
	search.placeholder_text = "Search topic, material or ID"
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filters.add_child(search)
	categories = OptionButton.new()
	Look.button_style(categories)
	categories.add_item("All")
	for name_of_category in Book.CATEGORIES:
		categories.add_item(name_of_category)
	filters.add_child(categories)
	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(main)
	entries = ItemList.new()
	entries.custom_minimum_size = Vector2(285,300)
	entries.add_theme_constant_override("v_separation",7)
	main.add_child(entries)
	main.add_theme_constant_override("separation",22)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.add_child(right)
	var switches := HBoxContainer.new()
	right.add_child(switches)
	tabs = OptionButton.new()
	Look.button_style(tabs)
	for tab_name in Book.TABS:
		tabs.add_item(tab_name)
	switches.add_child(tabs)
	depths = OptionButton.new()
	Look.button_style(depths)
	for level in Book.DEPTHS:
		depths.add_item(level)
	switches.add_child(depths)
	var article := HBoxContainer.new()
	article.size_flags_vertical = Control.SIZE_EXPAND_FILL
	article.add_theme_constant_override("separation",12)
	right.add_child(article)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	article.add_child(scroll)
	body = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("font_size",19)
	body.add_theme_constant_override("line_spacing",5)
	body.add_theme_color_override("font_color",Color("#e8ebdf"))
	body.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	scroll.add_child(body)
	specimen = Specimen.new()
	article.add_child(specimen)
	column.add_child(HSeparator.new())
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation",9)
	column.add_child(controls)
	volts = number(controls,"V",1,24,1,12)
	resistance = number(controls,"Ω",50,1000,50,100)
	mass = number(controls,"SiO₂ g",100,10000,100,100)
	button(controls,"Run field optics [T]").pressed.connect(func() -> void: observe_optics.emit())
	lab = Label.new()
	lab.add_theme_color_override("font_color",Look.MINT)
	lab.add_theme_font_size_override("font_size",15)
	column.add_child(lab)
	search.text_changed.connect(func(_v: String) -> void: refresh_index())
	categories.item_selected.connect(func(_i: int) -> void: refresh_index())
	entries.item_selected.connect(func(i: int) -> void:
		selected = str(entries.get_item_metadata(i))
		refresh_page())
	tabs.item_selected.connect(func(_i: int) -> void: refresh_page())
	depths.item_selected.connect(func(_i: int) -> void: refresh_page())
	for spin in [volts,resistance,mass]:
		spin.value_changed.connect(func(_v: float) -> void: refresh_lab())
	refresh_index()
	refresh_lab()

func refresh_index() -> void:
	entries.clear()
	var active := -1
	var category := categories.get_item_text(categories.selected)
	for row in model.find_entries(search.text,category):
		var idx := entries.add_item(row.name + ("  [Locked]" if not model.reason(game_state,row).is_empty() else ""))
		entries.set_item_metadata(idx,row.id)
		if row.id == selected:
			active = idx
	if entries.item_count == 0:
		selected = ""
	else:
		active = maxi(0,active)
		entries.select(active)
		selected = str(entries.get_item_metadata(active))
	refresh_page()

func refresh_page() -> void:
	var entry := model.page(game_state,selected,tabs.selected,depths.selected)
	specimen.visible = selected == "MIN_QUARTZ" and not entry.is_empty()
	if entry.is_empty():
		body.text = "No matches. Try another topic or category."
		return
	var lines: PackedStringArray = [entry.title,"",entry.body]
	if not entry.locked.is_empty():
		lines.append("\nLocked: " + entry.locked)
	if not entry.extra.is_empty():
		lines.append("\n" + entry.extra)
	if not entry.source.is_empty():
		lines.append("\nSource: " + entry.source)
	if tabs.selected == 7:
		for branch in entry.evidence:
			lines.append("%s: %s" % [branch,", ".join(entry.evidence[branch])])
	body.text = "\n".join(lines)

func refresh_lab() -> void:
	var result := Book.ohm(volts.value,resistance.value)
	var quartz := Book.composition(mass.value)
	lab.text = "IDEAL MODEL · %.1f mA · %.2f W     |     QUARTZ COMPOSITION · %.2f g Si · %.2f g O (not extraction output)" % [
		result.milliamps,result.watts,quartz.silicon,quartz.oxygen]
