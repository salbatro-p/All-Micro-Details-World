extends Control
signal command(id: String)
signal preference(key: String,value: Variant)
signal profile_selected(id: String)
const Look = preload("res://presentation/palette.gd")
const Portrait = preload("res://presentation/kit_portrait.gd")
var region: VBoxContainer
var kicker: Label
var brand_row: HBoxContainer
var brand_crest: TextureRect
const MENU_ICONS := {
	"continue":"play","resume":"play","new":"new","saves":"save","save":"save",
	"settings":"settings","controls":"controls","quit":"exit","title":"exit",
	"toggle-guidance":"compass","opening-routes":"compass","relay-chart":"compass",
	"kit-asag":"book","wildlife":"book","build-mode":"craft","technology":"book","discovery-index":"book"
}
var headline: Label
var standfirst: Label
var page_heading: HBoxContainer
var page_intro: VBoxContainer
var page_illustration: TextureRect
var route_grid: GridContainer
var works_layout: BoxContainer
var works_action_grid: GridContainer
var works_summary_panel: PanelContainer
var works_return: Button
var works_values: Dictionary={}
var finale_values: Dictionary={}
var fixed_atlas_back: Button
var supply_actions: VBoxContainer
var survivor_vitals: GridContainer
var survivor_meters: Dictionary = {}
var wildlife_grid: GridContainer
var wildlife_cards: Dictionary = {}
const PAGE_ART := {
	"kit":"workshop","technology":"science","settings":"system","controls":"system",
	"saves":"expedition","pause":"expedition","wildlife":"wildlife","opening-routes":"navigation",
	"relay-chart":"navigation","camp-garden":"workshop","botany":"workshop","works":"workshop","works-ops":"workshop",
	"shore-view":"expedition","foundation-finale":"expedition"
}
var badge: Label
var feedback_frame: PanelContainer
var feedback_icon: TextureRect
var feedback_kind := ""
var feedback_tween: Tween
var body: VBoxContainer
var scroller: ScrollContainer
var hint: Label
var game_has_save := false
var current := ""
var return_page := "title"
var preferences := {}
var settings_controls: Dictionary = {}
var settings_grid: BoxContainer
var settings_notes := {
	"field_of_view":"Wider view reveals more of the surroundings.",
	"look_speed":"Adjust camera response to mouse or right stick.",
	"volume":"Master level for environment and interaction audio.",
	"hud_scale":"Change HUD text size for readability.",
	"invert_y":"Reverse vertical camera movement.",
	"reduced_motion":"Reduce nonessential transitions and effects.",
	"toggle_gather":"Tap once to begin repeated gathering; tap again to stop.",
	"exploration_hints":"Optional guidance only. Safety warnings remain available."
}
var actions: Dictionary = {}
var shade: TextureRect
var title_art: TextureRect
var scene_veil: ColorRect
var title_detail: PanelContainer
var title_detail_status: Label
var title_detail_copy: Label
var pause_status: Label
var pause_detail: PanelContainer
var chart: ColorRect
var atlas_surface: ColorRect
var chart_caption: Label
var motion_reduced := false
var last_action := ""
var fade: Tween
var entrance: Tween
var stock_grid:GridContainer
var kit_layout: BoxContainer
var kit_columns: Dictionary = {}
var kit_target: VBoxContainer
var kit_items: Dictionary = {}
var kit_state: RefCounted
var kit_selected := ""
var kit_detail_icon: TextureRect
var kit_detail_title: Label
var kit_detail_copy: Label
var kit_portrait: Portrait
var kit_nav: HBoxContainer
var kit_nav_buttons: Dictionary = {}
var kit_frames: Dictionary = {}
var kit_scrolls: Dictionary = {}
var kit_scroll_offsets: Dictionary = {}
var kit_links: HFlowContainer
var kit_link_buttons: Dictionary = {}
var kit_recipe_detail: Label
var kit_recipe_selected := ""
const RECIPE_NOTES := {
	"axe":"Chop standing timber instead of relying on loose branches.",
	"hammer":"Extract stone and quartz from hard deposits.",
	"camp":"Establish a camp and develop renewable food supplies.",
	"bench":"Unlock workbench-dependent tools and technology.",
	"lens":"Focus light for the field optics experiment.",
	"beacon":"Power the gateway after completing its requirements.",
	"kiln":"Process materials using the existing kiln operations."
}
var kit_active_section := "pack"
var kit_compact := false
var kit_fixed_nav: VBoxContainer
var kit_filter := "all"
var kit_filter_buttons: Dictionary = {}
var kit_count: Label
var kit_use: Button
var kit_can_consume := true
var kit_recipe_count: Label
var stock_search: LineEdit
var recipe_search: LineEdit
var stock_sort: OptionButton
var stock_empty: Label
var kit_detail_card: PanelContainer
var kit_equipment: Dictionary = {}
var completed_strip: HFlowContainer
var completed_count: Label
var kit_stock_query := ""
var kit_recipe_query := ""
var kit_sort := 0
var kit_preview_tool := ""
var kit_selection_signature := ""
var stock_studio: PanelContainer
var recipe_studio: PanelContainer
var stock_inspect: Button
var recipe_inspect: Button
const Studio = preload("res://presentation/item_studio.gd")
var tech_atlas: VBoxContainer
var recipe_cards: Dictionary = {}
var recipe_ready: Dictionary = {}
var recipe_filters: Dictionary = {}
var recipe_filter := "all"
var recipe_empty: Label
var recipe_progress: ProgressBar
const SUPPLIES := ["berries","water"]
const ITEM_NOTES := {
	"iron_ore":"Unrefined iron-bearing mineral. Future beneficiation and smelting.",
	"copper_ore":"Unrefined copper-bearing material. Requires future processing.",
	"tin_ore":"Cassiterite-bearing concentrate candidate; not refined tin.",
	"bauxite":"Aluminium-bearing raw material; not aluminium metal.",
	"coal":"Carbon-rich sedimentary fuel resource; future processing.",
	"sulfur":"Native sulfur mineral; raw geological resource.",
	"limestone":"Carbonate rock resource; future lime and cement processes.",
	"clay":"Fine-grained raw material for future ceramics.",
	"wood": "Timber for tools and construction.",
	"stone": "Stone for tools, structures and terrain work.",
	"fiber": "Plant fiber for early tool crafting.",
	"quartz": "Mineral sample for lenses and optics experiments.",
	"berries": "Food. One berry restores up to 20 nourishment.",
	"water": "Drinkable supply. One water restores up to 35 hydration.",
	"glass": "Optics output used in the beacon recipe.",
	"ceramic": "Material produced by the kiln."
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme=Look.theme_for_game()
	title_art = TextureRect.new()
	title_art.name = "TitleCoastalIllustration"
	title_art.texture = preload("res://presentation/title_coast.svg")
	title_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	title_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_art)
	title_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_art.hide()
	scene_veil = ColorRect.new()
	scene_veil.color = Color("#071219")
	scene_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scene_veil)
	scene_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scene_veil.hide()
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
	atlas_surface=ColorRect.new()
	atlas_surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var atlas_material := ShaderMaterial.new()
	atlas_material.shader=preload("res://presentation/skin/atlas_backdrop.gdshader")
	atlas_surface.material=atlas_material
	add_child(atlas_surface)
	atlas_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	atlas_surface.hide()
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
	title_detail = PanelContainer.new()
	title_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_detail.add_theme_stylebox_override("panel",Look.panel(Color(.035,.075,.09,.87),Color("#70938b"),8,17))
	add_child(title_detail)
	title_detail.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	title_detail.offset_left = -370
	title_detail.offset_top = -195
	title_detail.offset_right = -36
	title_detail.offset_bottom = -57
	var title_stack := VBoxContainer.new()
	title_detail.add_child(title_stack)
	Look.label(title_stack,"CHAPTER I   /   FIRST LIGHT",13,Look.MINT)
	title_detail_status = Look.label(title_stack,"",20,Look.PAPER)
	title_detail_copy = Look.label(title_stack,"",14,Look.MUTED)
	title_detail_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_detail.hide()
	pause_detail = PanelContainer.new()
	pause_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_detail.add_theme_stylebox_override("panel",Look.panel(Color(.04,.09,.12,.90),Look.EDGE,8,16))
	add_child(pause_detail)
	pause_detail.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	pause_detail.offset_left = -390
	pause_detail.offset_right = -38
	pause_detail.offset_top = -110
	pause_detail.offset_bottom = 110
	var pause_stack := VBoxContainer.new()
	pause_detail.add_child(pause_stack)
	Look.label(pause_stack,"EXPEDITION  /  SNAPSHOT",13,Look.MINT)
	pause_status = Look.label(pause_stack,"",19,Look.PAPER)
	pause_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_detail.hide()
	region = VBoxContainer.new()
	region.name = "MenuContent"
	add_child(region)
	region.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	region.add_theme_constant_override("separation",7)
	brand_row = HBoxContainer.new()
	brand_row.add_theme_constant_override("separation",10)
	region.add_child(brand_row)
	brand_crest = TextureRect.new()
	brand_crest.texture = preload("res://presentation/expedition_crest.svg")
	brand_crest.custom_minimum_size = Vector2(44,44)
	brand_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	brand_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand_row.add_child(brand_crest)
	kicker = Look.label(brand_row,"W I L D H A V E N",22,Look.MINT)
	kicker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_heading=HBoxContainer.new()
	page_heading.add_theme_constant_override("separation",12)
	region.add_child(page_heading)
	page_intro=VBoxContainer.new()
	page_intro.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	page_heading.add_child(page_intro)
	headline = Look.label(page_intro,"",68,Look.PAPER)
	headline.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	standfirst = Look.label(page_intro,"",18,Look.MUTED)
	page_illustration=TextureRect.new()
	page_illustration.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	page_illustration.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	page_illustration.mouse_filter=Control.MOUSE_FILTER_IGNORE
	page_illustration.custom_minimum_size=Vector2(140,70)
	page_heading.add_child(page_illustration)
	page_illustration.hide()
	standfirst.custom_minimum_size.y = 28
	standfirst.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Look.rule(region)
	kit_fixed_nav = VBoxContainer.new()
	kit_fixed_nav.hide()
	region.add_child(kit_fixed_nav)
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
	Look.rule(region)
	feedback_frame = PanelContainer.new()
	feedback_frame.add_theme_stylebox_override("panel",Look.panel(Color("#13252e"),Look.EDGE,5,6))
	region.add_child(feedback_frame)
	var feedback_row := HBoxContainer.new()
	feedback_frame.add_child(feedback_row)
	feedback_icon = TextureRect.new()
	feedback_icon.custom_minimum_size = Vector2(30,30)
	feedback_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	feedback_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	feedback_icon.hide()
	feedback_row.add_child(feedback_icon)
	badge = Look.label(feedback_row,"",15,Look.WARM)
	badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badge.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	badge.custom_minimum_size.y = 22
	hint = Look.label(region,"",14,Look.MUTED)
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(reflow)
	hide()

func reflow() -> void:
	var left:=18. if current=="discovery-index" else (26. if size.x<920. else 63.)
	var top:=18. if size.y<750. else 36.
	var width:=maxf(220.,size.x-left*2.) if current in ["kit","technology","discovery-index","opening-routes","wildlife","works","works-ops","foundation-finale"] else minf(size.x-left-20.,660. if current=="controls" else 550.)
	region.offset_left=left
	region.offset_right=left+maxf(220.,width)-size.x
	region.offset_top=top
	region.offset_bottom=-22.
	var compact_header := current=="discovery-index" or (current in ["kit","technology","wildlife","works","works-ops","foundation-finale"] and size.y<800.)
	headline.add_theme_font_size_override("font_size",(28 if current=="kit" else 36) if compact_header else (36 if current=="kit" else (48 if size.y<750. else 62)))
	brand_row.visible = not compact_header
	brand_crest.custom_minimum_size = Vector2(64,64) if current=="title" else Vector2(38,38)
	standfirst.visible = current not in ["kit","discovery-index"] or size.y>=750.
	page_illustration.visible=current!="discovery-index" and PAGE_ART.has(current) and size.x>=980. and size.y>=690. and (current!="kit" or size.y>=820.)
	page_illustration.custom_minimum_size=Vector2(116,58) if compact_header else (Vector2(174,87) if current in ["kit","technology"] else Vector2(116,58))
	kit_fixed_nav.visible = (current=="kit" and is_instance_valid(kit_nav)) or (current=="discovery-index" and kit_fixed_nav.get_child_count()>0) or (current in ["works","works-ops","foundation-finale"] and is_instance_valid(works_return))
	if is_instance_valid(works_layout):
		works_layout.vertical=width<870.
	if is_instance_valid(works_action_grid):
		works_action_grid.columns=2 if width>=870. else 1
	if is_instance_valid(wildlife_grid):
		wildlife_grid.columns=2 if width>=900. else 1
	if is_instance_valid(tech_atlas):
		tech_atlas.set_compact(size.y<800.)
	if is_instance_valid(kit_portrait):
		kit_portrait.set_compact(size.y<800.)
	scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if current=="kit" else ScrollContainer.SCROLL_MODE_AUTO
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if current=="kit" else ScrollContainer.SCROLL_MODE_AUTO
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL if current=="kit" else Control.SIZE_SHRINK_BEGIN
	title_art.visible = current=="title"
	scene_veil.visible = current in ["title","discovery-index"]
	scene_veil.color.a = .32 if current=="discovery-index" else (.40 if size.x<960.0 else .05)
	title_detail.visible = current=="title" and size.x>=1080.0 and size.y>=620.0
	pause_detail.visible = current=="pause" and size.x>=1080.0 and size.y>=600.0
	chart_caption.visible = title_detail.visible
	atlas_surface.visible=current in ["kit","technology","settings","controls","saves","wildlife","relay-chart","opening-routes","camp-garden","botany","works","works-ops","foundation-finale"]
	chart.visible = current in ["kit","technology"] and size.y>=800.
	if is_instance_valid(route_grid):
		route_grid.columns=2 if width>=700. else 1
	if is_instance_valid(kit_layout):
		kit_compact = width < 1010.
		kit_layout.vertical = kit_compact
		update_kit_sections()
	if is_instance_valid(stock_grid):
		var pack_width := width if kit_compact else maxf(300.,(width-24.)/3.)
		stock_grid.columns=4 if pack_width>=350. else (3 if pack_width>=270. else 2)

func clear_rows() -> void:
	stock_grid=null
	route_grid=null
	works_layout=null
	works_action_grid=null
	works_summary_panel=null
	works_return=null
	works_values.clear()
	finale_values.clear()
	if is_instance_valid(fixed_atlas_back):
		fixed_atlas_back.get_parent().remove_child(fixed_atlas_back)
		fixed_atlas_back.queue_free()
	fixed_atlas_back=null
	supply_actions=null
	survivor_vitals=null
	survivor_meters.clear()
	wildlife_grid=null
	wildlife_cards.clear()
	kit_layout=null
	kit_target=null
	kit_columns.clear()
	kit_items.clear()
	kit_state=null
	kit_detail_icon=null
	kit_detail_title=null
	kit_detail_copy=null
	kit_portrait=null
	kit_nav=null
	kit_frames.clear()
	settings_controls.clear()
	settings_grid=null
	kit_scrolls.clear()
	kit_link_buttons.clear()
	kit_links=null
	kit_recipe_detail=null
	kit_nav_buttons.clear()
	for child in kit_fixed_nav.get_children():
		kit_fixed_nav.remove_child(child)
		child.queue_free()
	kit_fixed_nav.hide()
	kit_filter_buttons.clear()
	kit_count=null
	kit_use=null
	kit_recipe_count=null
	stock_search=null
	recipe_search=null
	stock_sort=null
	stock_empty=null
	kit_detail_card=null
	kit_equipment.clear()
	completed_strip=null
	completed_count=null
	kit_selection_signature=""
	stock_studio=null
	recipe_studio=null
	stock_inspect=null
	recipe_inspect=null
	tech_atlas=null
	recipe_cards.clear()
	recipe_ready.clear()
	recipe_filters.clear()
	recipe_empty=null
	recipe_progress=null
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	actions.clear()

func button(id: String, name_of_action: String, icon: String, primary: bool = false, parent_override: Control = null) -> Button:
	var item := Button.new()
	item.text = name_of_action if icon.is_empty() or MENU_ICONS.has(id) else "%s   %s" % [icon,name_of_action]
	if MENU_ICONS.has(id):
		item.icon = load("res://presentation/icons/ui_%s.svg" % MENU_ICONS[id])
		item.expand_icon = true
		item.add_theme_constant_override("icon_max_width",26)
		item.add_theme_constant_override("h_separation",12)
	# Safe icon cap even for textures assigned after the button is created.
	item.expand_icon=true
	item.add_theme_constant_override("icon_max_width",28)
	item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	item.custom_minimum_size = Vector2(220,45)
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_font_size_override("font_size",19)
	Look.button_style(item,primary)
	var destination: Control = kit_target if current=="kit" and is_instance_valid(kit_target) else body
	if is_instance_valid(parent_override): destination=parent_override
	destination.add_child(item)
	actions[id] = item
	item.pressed.connect(func() -> void:
		last_action = id
		if current=="kit":
			kit_active_section = "craft" if id.begins_with("craft-") else "survivor"
		command.emit(id))
	return item

# Three independent scrolling stations; compact screens expose the same station through tabs.
func begin_kit(state: RefCounted, allow_consumption: bool = true) -> void:
	kit_state = state
	kit_can_consume = allow_consumption
	kit_nav = HBoxContainer.new()
	kit_nav.add_theme_constant_override("separation",8)
	kit_fixed_nav.add_child(kit_nav)
	kit_fixed_nav.show()
	for tab: Array in [["pack","Pack"],["survivor","Anfa"],["craft","Craft"]]:
		var jump := Button.new()
		jump.text = tab[1]
		var nav_icon: String = {"pack":"pack","survivor":"person","craft":"craft"}[tab[0]]
		jump.icon = load("res://presentation/icons/ui_%s.svg" % nav_icon)
		jump.expand_icon = true
		jump.add_theme_constant_override("icon_max_width",22)
		jump.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		jump.custom_minimum_size.y = 34
		Look.button_style(jump)
		kit_nav.add_child(jump)
		var section: String = tab[0]
		kit_nav_buttons[section] = jump
		jump.pressed.connect(func() -> void: focus_kit_section(section))
	var discovery_button:=Button.new()
	discovery_button.text="Discovery"
	discovery_button.custom_minimum_size=Vector2(98,34)
	Look.button_style(discovery_button)
	kit_nav.add_child(discovery_button)
	discovery_button.pressed.connect(func()->void:command.emit("discovery-index"))
	var return_button := Button.new()
	return_button.text = "↩ Return"
	return_button.custom_minimum_size = Vector2(90,34)
	Look.button_style(return_button)
	kit_nav.add_child(return_button)
	return_button.pressed.connect(func() -> void: command.emit("resume"))
	kit_layout = BoxContainer.new()
	kit_layout.name = "FieldKitDashboard"
	kit_layout.add_theme_constant_override("separation",12)
	kit_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kit_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(kit_layout)
	kit_columns["pack"] = kit_section("pack","PACK  /  MATERIALS",300.)
	kit_columns["survivor"] = kit_section("survivor","ANFA  /  SURVIVAL",250.)
	kit_columns["craft"] = kit_section("craft","CRAFT  /  BLUEPRINTS",330.)
	kit_recipe_count = Look.label(kit_columns["craft"],"",13,Look.MUTED)
	kit_recipe_detail = Look.label(kit_columns["craft"],"Select a blueprint to inspect its purpose.",13,Look.MUTED)
	# A stable one-line detail region prevents hover/focus from moving the
	# recipe under the pointer. Full copy remains available in a tooltip.
	kit_recipe_detail.autowrap_mode = TextServer.AUTOWRAP_OFF
	kit_recipe_detail.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	kit_recipe_detail.custom_minimum_size.y=22
	recipe_inspect=Button.new()
	recipe_inspect.text="Inspect 3D model"
	recipe_inspect.custom_minimum_size.y=36
	Look.button_style(recipe_inspect)
	kit_columns["craft"].add_child(recipe_inspect)
	recipe_inspect.disabled=true
	recipe_inspect.pressed.connect(func() -> void: toggle_studio(true))
	recipe_progress = ProgressBar.new()
	recipe_progress.show_percentage = false
	recipe_progress.custom_minimum_size.y = 7
	recipe_progress.add_theme_stylebox_override("background",Look.panel(Color("#253640"),Color("#253640"),3,0))
	recipe_progress.add_theme_stylebox_override("fill",Look.panel(Look.MINT,Look.MINT,3,0))
	kit_columns["craft"].add_child(recipe_progress)
	recipe_search = search_box(kit_columns["craft"],"Find a blueprint…",kit_recipe_query)
	recipe_search.text_changed.connect(func(query: String) -> void:
		kit_recipe_query=query
		apply_recipe_filter(recipe_filter))
	var filter_row := HBoxContainer.new()
	kit_columns["craft"].add_child(filter_row)
	for pair: Array in [["all","All"],["ready","Ready"],["locked","Needs work"]]:
		var choice := Button.new()
		choice.text = pair[1]
		choice.add_theme_font_size_override("font_size",12)
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filter_row.add_child(choice)
		var key: String = pair[0]
		recipe_filters[key] = choice
		choice.pressed.connect(func() -> void: apply_recipe_filter(key))
	kit_target = kit_columns["pack"]
	reflow()

func kit_section(id: String, title: String, minimum: float) -> VBoxContainer:
	var frame := PanelContainer.new()
	kit_frames[id] = frame
	frame.custom_minimum_size.x = minimum
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel",Look.surface("panel",10))
	kit_layout.add_child(frame)
	var station := VBoxContainer.new()
	station.add_theme_constant_override("separation",7)
	frame.add_child(station)
	var heading := HBoxContainer.new()
	station.add_child(heading)
	var section_icon := TextureRect.new()
	section_icon.texture = load("res://presentation/icons/ui_%s.svg" % {"pack":"pack","survivor":"person","craft":"craft"}[id])
	section_icon.custom_minimum_size = Vector2(24,24)
	section_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	section_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heading.add_child(section_icon)
	Look.label(heading,title,14,Look.MINT)
	Look.rule(station)
	if id=="survivor":
		supply_actions=VBoxContainer.new()
		supply_actions.add_theme_constant_override("separation",5)
		station.add_child(supply_actions)
		survivor_vitals=GridContainer.new()
		survivor_vitals.columns=2
		survivor_vitals.add_theme_constant_override("h_separation",9)
		survivor_vitals.add_theme_constant_override("v_separation",3)
		station.add_child(survivor_vitals)
	var lane := ScrollContainer.new()
	lane.name = "StationScroll_"+id
	lane.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lane.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lane.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lane.follow_focus = true
	station.add_child(lane)
	kit_scrolls[id] = lane
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation",8)
	lane.add_child(stack)
	lane.set_deferred("scroll_vertical",int(kit_scroll_offsets.get(id,0)))
	return stack

func kit_column(id: String) -> void:
	kit_target = kit_columns.get(id)

func update_kit_sections() -> void:
	for id: String in kit_frames:
		var frame: PanelContainer = kit_frames[id]
		frame.visible = not kit_compact or id==kit_active_section
	for id: String in kit_nav_buttons:
		Look.button_style(kit_nav_buttons[id],id==kit_active_section)

func remember_kit_scroll() -> void:
	for id: String in kit_scrolls:
		var lane: ScrollContainer = kit_scrolls[id]
		if is_instance_valid(lane) and lane.is_visible_in_tree():
			kit_scroll_offsets[id] = lane.scroll_vertical

func reveal_control(target: Control) -> void:
	if not is_instance_valid(target) or not target.is_visible_in_tree():
		return
	if current=="kit":
		if is_instance_valid(supply_actions) and supply_actions.is_ancestor_of(target):
			return
		for lane: ScrollContainer in kit_scrolls.values():
			if lane.is_ancestor_of(target):
				lane.ensure_control_visible(target)
				return
	if scroller.is_ancestor_of(target):
		scroller.ensure_control_visible(target)

func focus_kit_section(id: String) -> void:
	if not kit_columns.has(id):
		return
	kit_active_section = id
	update_kit_sections()
	var section: VBoxContainer = kit_columns[id]
	var target: BaseButton
	if id=="pack":
		target = actions.get("stock-"+kit_selected)
	elif id=="survivor" and is_instance_valid(supply_actions):
		target=first_enabled_button(supply_actions)
	if not is_instance_valid(target) or not target.is_visible_in_tree():
		target = first_enabled_button(section)
	if is_instance_valid(target):
		target.grab_focus()
		reveal_control.call_deferred(target)
	else:
		var lane: ScrollContainer = kit_scrolls[id]
		lane.set_deferred("scroll_vertical",0)

func opening_route_cards() -> void:
	route_grid=GridContainer.new()
	route_grid.columns=2
	route_grid.add_theme_constant_override("h_separation",10)
	route_grid.add_theme_constant_override("v_separation",10)
	body.add_child(route_grid)
	for data: Array in [
		["opening-tools","Make a first tool\nCollect loose supplies","axe"],
		["opening-food","Find food and water\nForage or grow","berries"],
		["opening-coast","Explore the shore\nDiscover a crossing","wood"],
		["opening-free","Free exploration\nClear the bearing","ui_compass"]]:
		var choice:=button(data[0],data[1],"",data[0]=="opening-tools")
		body.remove_child(choice)
		route_grid.add_child(choice)
		choice.icon=load("res://presentation/icons/%s.svg"%data[2])
		choice.expand_icon=true
		choice.add_theme_constant_override("icon_max_width",48)
		choice.add_theme_constant_override("h_separation",12)
		choice.custom_minimum_size=Vector2(220,86)
		choice.add_theme_font_size_override("font_size",17)
	button("back-kit","Back to Field Kit","‹")
	reflow()

func pin_supply_action(item: Button) -> void:
	if not is_instance_valid(supply_actions):
		return
	item.get_parent().remove_child(item)
	supply_actions.add_child(item)
	item.custom_minimum_size=Vector2(0,42)
	item.add_theme_font_size_override("font_size",14)
	item.expand_icon=true
	item.add_theme_constant_override("icon_max_width",28)
	item.add_theme_constant_override("h_separation",7)
	item.autowrap_mode=TextServer.AUTOWRAP_OFF
	item.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS

signal discovery_track_requested(at:Vector2)

func discovery_summary(state:RefCounted,sites:Array=[],position:Vector3=Vector3.ZERO)->void:
	var index:=preload("res://presentation/discovery_atlas.gd").new()
	body.add_child(index)
	index.setup(state,sites,position)
	index.track_requested.connect(func(at:Vector2)->void:discovery_track_requested.emit(at))
	var controls:=HBoxContainer.new()
	controls.add_theme_constant_override("separation",6)
	kit_fixed_nav.add_child(controls)
	for tab:Array in [["back-kit","Pack","ui_pack"],["discovery-craft","Craft","ui_craft"],["discovery-index","Discovery","ui_book"],["technology","Technology","ui_book"],["kit-asag","Science","ui_compass"],["discovery-map","Map","ui_compass"]]:
		var id:String=tab[0]
		var nav:=button(id,tab[1],"",id=="discovery-index",controls)
		nav.custom_minimum_size=Vector2(72,34)
		nav.add_theme_font_size_override("font_size",14)
		nav.icon=load("res://presentation/icons/%s.svg"%tab[2])
		nav.add_theme_constant_override("icon_max_width",18)
		nav.alignment=HORIZONTAL_ALIGNMENT_CENTER
		nav.clip_text=true
	reflow()
	index.query.grab_focus.call_deferred()

func technology_summary(state: RefCounted, shelter: bool) -> void:
	tech_atlas=preload("res://presentation/technology_atlas.gd").new()
	body.add_child(tech_atlas)
	tech_atlas.setup(state,shelter)
	tech_atlas.inspect.connect(func(id: String) -> void: command.emit("tech-inspect-"+id))
	fixed_atlas_back=button("back-kit","Back to Field Kit","↩",true)
	body.remove_child(fixed_atlas_back)
	page_heading.add_child(fixed_atlas_back)
	fixed_atlas_back.custom_minimum_size=Vector2(116,38)
	fixed_atlas_back.size_flags_horizontal=Control.SIZE_SHRINK_END
	fixed_atlas_back.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	fixed_atlas_back.text="‹ Back to kit"
	fixed_atlas_back.add_theme_font_size_override("font_size",15)
	reflow()

# Fixed return and an explicit read-only production dashboard. All operations
# still use the original action IDs and authoritative Works.act transaction.
func pin_works_return(item: Button) -> void:
	item.get_parent().remove_child(item)
	kit_fixed_nav.add_child(item)
	works_return=item
	item.custom_minimum_size=Vector2(0,42)
	item.add_theme_font_size_override("font_size",17)
	kit_fixed_nav.show()

func works_dashboard(e: Dictionary,rules: Script,_operations: bool,has_beacon: bool) -> void:
	var buttons: Array[Node]=body.get_children()
	works_layout=BoxContainer.new()
	works_layout.add_theme_constant_override("separation",14)
	body.add_child(works_layout)
	works_action_grid=GridContainer.new()
	works_action_grid.columns=2
	works_action_grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	works_action_grid.size_flags_stretch_ratio=1.35
	works_action_grid.add_theme_constant_override("h_separation",8)
	works_action_grid.add_theme_constant_override("v_separation",8)
	works_layout.add_child(works_action_grid)
	for node: Node in buttons:
		if node is Button:
			body.remove_child(node)
			works_action_grid.add_child(node)
			node.custom_minimum_size=Vector2(180,54)
			node.add_theme_font_size_override("font_size",15)
	works_summary_panel=PanelContainer.new()
	works_summary_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	works_summary_panel.add_theme_stylebox_override("panel",Look.surface("panel",10))
	works_layout.add_child(works_summary_panel)
	var stack:=VBoxContainer.new()
	works_summary_panel.add_child(stack)
	Look.label(stack,"FIELD CIRCUIT  /  "+("RUNNING" if e.get("enabled",false) else "STOPPED"),18,Look.MINT)
	var note:=Look.label(stack,"World time is paused in this menu. Return to the shore to let production advance.",15,Look.WARM)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	Look.rule(stack)
	var built: Dictionary=e.get("built",{})
	for id: String in (["rotor","accumulator","pump","bed"] if e.get("buffered",false) else ["rotor","pump","bed"]):
		Look.label(stack,("✓  " if built.has(id) else "○  ")+str(rules.NAMES[id]),15,Look.PAPER if built.has(id) else Look.MUTED)
	for row: Array in [["Source water","source",16],["Irrigation","irrigation",5],["Pump cycles","flow",8],["Seed growth","crop",6],["Produce ready","produce",12],["Harvests collected","harvests",1]]:
		var value: int=int(e.get(row[1],0))
		works_values[row[1]]=value
		var is_goal: bool=row[1] in ["flow","harvests"]
		var amount: String=rules.goal_label(value,int(row[2])) if is_goal else "%d / %d" % [value,row[2]]
		var copy:=Look.label(stack,"%s  ·  %s" % [row[0],amount],13,Look.MINT if is_goal and value>=int(row[2]) else Look.PAPER)
		copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var bar:=ProgressBar.new()
		bar.max_value=row[2]
		bar.value=mini(value,row[2])
		bar.show_percentage=false
		bar.custom_minimum_size.y=6
		bar.add_theme_stylebox_override("background",Look.panel(Color("#253640"),Look.EDGE,2,0))
		bar.add_theme_stylebox_override("fill",Look.panel(Look.MINT,Look.MINT,2,0))
		stack.add_child(bar)
	var next: Array=rules.objective(e,has_beacon)
	var next_label:=Look.label(stack,str(next[0])+" · "+str(next[1]),15,Look.MINT)
	next_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	reflow()

func trial_summary(e: Dictionary,has_beacon: bool,knowledge: Dictionary) -> void:
	var frame:=PanelContainer.new()
	frame.add_theme_stylebox_override("panel",Look.surface("panel",12))
	body.add_child(frame)
	var stack:=VBoxContainer.new()
	frame.add_child(stack)
	var art:=TextureRect.new()
	art.texture=preload("res://presentation/skin/trial_plate.svg")
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size.y=158
	stack.add_child(art)
	Look.label(stack,"EXPEDITION RECORD  /  "+("FILED" if e.get("filed",false) else "NOT FILED"),20,Look.MINT)
	var grid:=GridContainer.new()
	grid.columns=2
	stack.add_child(grid)
	finale_values={"flow":int(e.get("flow",0)),"harvests":int(e.get("harvests",0)),"optics":bool(knowledge.get("optics_tested",false)),"beacon":has_beacon,"filed":bool(e.get("filed",false))}
	for item: Array in [["PUMP CYCLES",str(finale_values.flow)],["HARVESTS",str(finale_values.harvests)],["OPTICS", "VERIFIED" if finale_values.optics else "PENDING"],["BEACON","BUILT" if has_beacon else "PENDING"]]:
		var tile:=VBoxContainer.new()
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		grid.add_child(tile)
		Look.label(tile,item[0],12,Look.MUTED)
		Look.label(tile,item[1],23,Look.PAPER)
	var note:=Look.label(stack,"You proved the shore can sustain life. The arch remains sealed; its purpose is a question for the next expedition.",16,Look.PAPER)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	reflow()

func wildlife_summary(state: RefCounted, ledger: Script) -> void:
	var observed:=0
	for species: String in ledger.SPECIES:
		if ledger.seen(state,species):
			observed+=1
	Look.label(body,"%d / %d field observations" % [observed,ledger.SPECIES.size()],16,Look.MINT)
	wildlife_grid=GridContainer.new()
	wildlife_grid.columns=2
	wildlife_grid.add_theme_constant_override("h_separation",12)
	wildlife_grid.add_theme_constant_override("v_separation",10)
	body.add_child(wildlife_grid)
	for species: String in ledger.SPECIES:
		var entry: Array=ledger.NOTES[species]
		var known: bool=ledger.seen(state,species)
		var frame:=PanelContainer.new()
		frame.add_theme_stylebox_override("panel",Look.surface("panel",10))
		frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		wildlife_grid.add_child(frame)
		wildlife_cards[species]=frame
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",12)
		frame.add_child(row)
		var picture:=TextureRect.new()
		picture.texture=load("res://presentation/icons/%s.svg"%species)
		picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size=Vector2(144,104)
		picture.modulate.a=1. if known else .38
		picture.tooltip_text="Illustrated species silhouette"
		row.add_child(picture)
		var stack:=VBoxContainer.new()
		stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(stack)
		Look.label(stack,entry[0],20,Look.PAPER)
		Look.label(stack,"OBSERVED" if known else "NOT OBSERVED",12,Look.MINT if known else Look.WARM)
		var copy:=Look.label(stack,entry[1] if known else "Watch quietly from a safe distance. Ctrl / RB to sneak.",15,Look.MUTED)
		copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	button("back-kit","Back to Field Kit","↩")
	reflow()

func search_box(parent: Control, hint_text: String, initial: String) -> LineEdit:
	var search := LineEdit.new()
	search.placeholder_text=hint_text
	search.text=initial
	search.clear_button_enabled=true
	search.custom_minimum_size.y=36
	search.add_theme_font_size_override("font_size",14)
	search.add_theme_stylebox_override("normal",Look.panel(Color("#0d1b24"),Look.EDGE,5,7))
	search.add_theme_stylebox_override("focus",Look.panel(Color("#10232b"),Look.MINT,5,7))
	parent.add_child(search)
	return search

func stock_label(id: String) -> String:
	var d: Dictionary=kit_state.flora.item_metadata(id)
	return str(d.name) if not d.is_empty() else id.capitalize()

func stock_icon(id: String) -> Texture2D:
	var d: Dictionary=kit_state.flora.item_metadata(id)
	var path: String=str(d.icon) if not d.is_empty() else "res://presentation/icons/%s.svg"%id
	return load(path)

func stock_food(id: String) -> bool:
	return id in SUPPLIES or kit_state.flora.item_metadata(id).get("consumption","")=="fresh"

func stock_summary(state:RefCounted) -> void:
	stock_search=search_box(kit_target,"Find a material…",kit_stock_query)
	stock_search.text_changed.connect(func(query: String) -> void:
		kit_stock_query=query
		apply_stock_filter(kit_filter))
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation",4)
	kit_target.add_child(filters)
	for tab: Array in [["all","All"],["materials","Materials"],["supplies","Food / water"]]:
		var filter := Button.new()
		filter.text = tab[1]
		filter.add_theme_font_size_override("font_size",12)
		filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filter.custom_minimum_size.y = 30
		filters.add_child(filter)
		var id: String = tab[0]
		kit_filter_buttons[id] = filter
		filter.pressed.connect(func() -> void: apply_stock_filter(id))
	var sort_row := HBoxContainer.new()
	kit_target.add_child(sort_row)
	kit_count = Look.label(sort_row,"",12,Look.MUTED)
	kit_count.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	kit_count.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stock_sort=OptionButton.new()
	stock_sort.add_item("Default")
	stock_sort.add_item("Quantity")
	stock_sort.add_item("Name")
	stock_sort.selected=kit_sort
	stock_sort.custom_minimum_size.y=32
	Look.button_style(stock_sort)
	sort_row.add_child(stock_sort)
	stock_sort.item_selected.connect(func(index: int) -> void:
		kit_sort=index
		apply_stock_filter(kit_filter))
	var grid:=GridContainer.new()
	stock_grid=grid
	grid.columns=4
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	kit_target.add_child(grid)
	for id: String in state.pack_items():
		var cell := Button.new()
		cell.text = "%s\n×%d" % [stock_label(id),state.count(id)]
		cell.icon = stock_icon(id)
		cell.expand_icon = true
		cell.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		cell.alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.custom_minimum_size = Vector2(64,90)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("icon_max_width",64)
		cell.add_theme_font_size_override("font_size",13)
		cell.tooltip_text = "%s · %d in pack" % [stock_label(id),state.count(id)]
		grid.add_child(cell)
		kit_items[id] = cell
		actions["stock-"+id] = cell
		cell.focus_entered.connect(func() -> void:
			kit_active_section = "pack"
			select_stock(id))
		cell.mouse_entered.connect(func() -> void: select_stock(id))
		cell.pressed.connect(func() -> void:
			last_action = "stock-"+id
			select_stock(id))
	stock_empty=Look.label(kit_target,"No materials match your search.",14,Look.MUTED)
	stock_empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stock_empty.hide()
	var card := PanelContainer.new()
	kit_detail_card=card
	card.add_theme_stylebox_override("panel",Look.surface("panel",10))
	kit_target.add_child(card)
	var detail := VBoxContainer.new()
	card.add_child(detail)
	var row := HBoxContainer.new()
	detail.add_child(row)
	kit_detail_icon = TextureRect.new()
	kit_detail_icon.custom_minimum_size = Vector2(88,88)
	kit_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kit_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(kit_detail_icon)
	var text_stack := VBoxContainer.new()
	text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_stack)
	kit_detail_title = Look.label(text_stack,"",20,Look.PAPER)
	kit_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kit_detail_copy = Look.label(text_stack,"",14,Look.MUTED)
	kit_detail_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Look.label(detail,"USED IN BLUEPRINTS",11,Look.MINT)
	kit_links = HFlowContainer.new()
	kit_links.add_theme_constant_override("h_separation",4)
	kit_links.add_theme_constant_override("v_separation",4)
	detail.add_child(kit_links)
	kit_use = Button.new()
	kit_use.custom_minimum_size.y = 40
	Look.button_style(kit_use,true)
	detail.add_child(kit_use)
	kit_use.pressed.connect(use_selected_supply)
	stock_inspect=Button.new()
	stock_inspect.text="Inspect 3D model"
	stock_inspect.custom_minimum_size.y=36
	Look.button_style(stock_inspect)
	detail.add_child(stock_inspect)
	stock_inspect.pressed.connect(func() -> void: toggle_studio(false))
	if not kit_items.has(kit_selected):
		kit_selected = "wood"
		for id: String in state.pack_items():
			if state.count(id)>0:
				kit_selected = id
				break
	apply_stock_filter(kit_filter)
	reflow()

func apply_stock_filter(id: String) -> void:
	if not kit_filter_buttons.has(id) or kit_state==null:
		return
	kit_filter = id
	var shown := 0
	var first := ""
	var order: Array = kit_items.keys()
	if kit_sort==1:
		order.sort_custom(func(a: String,b: String) -> bool:
			var ca: int=kit_state.count(a)
			var cb: int=kit_state.count(b)
			return ca>cb if ca!=cb else a<b)
	elif kit_sort==2:
		order.sort()
	for i in range(order.size()):
		stock_grid.move_child(kit_items[order[i]],i)
	var query := kit_stock_query.strip_edges().to_lower()
	for key: String in order:
		var cell: Button = kit_items[key]
		var category := id=="all" or (stock_food(key) if id=="supplies" else not stock_food(key))
		cell.visible = category and (query.is_empty() or key.contains(query) or stock_label(key).to_lower().contains(query))
		if cell.visible:
			shown += 1
			if first.is_empty():
				first = key
	for key: String in kit_filter_buttons:
		Look.button_style(kit_filter_buttons[key],key==id)
	var filled := 0
	for key: String in kit_items:
		if kit_state.count(key)>0:
			filled += 1
	kit_count.text = "%d/%d types · %d shown" % [filled,kit_items.size(),shown]
	stock_empty.visible=shown==0
	kit_detail_card.visible=shown>0
	var selected: Button = kit_items.get(kit_selected)
	if not is_instance_valid(selected) or not selected.visible:
		kit_selected = first
	select_stock(kit_selected)

func use_selected_supply() -> void:
	if not kit_can_consume or not is_instance_valid(kit_use) or kit_use.disabled or not kit_use.visible:
		return
	if kit_selected in SUPPLIES:
		last_action = "stock-"+kit_selected
		kit_active_section = "pack"
		command.emit("kit-eat" if kit_selected=="berries" else "kit-drink")
	elif kit_state.flora.can_eat(kit_state,kit_selected.trim_suffix("_produce")):
		last_action="stock-"+kit_selected
		kit_active_section="pack"
		command.emit("kit-produce:"+kit_selected)

func select_stock(id: String) -> void:
	if not kit_items.has(id) or not is_instance_valid(kit_detail_title) or kit_state==null:
		return
	var picked: Button = kit_items[id]
	if not picked.visible:
		return
	var signature := str([id,kit_state.count(id),kit_state.food,kit_state.water,kit_state.world().buildings,kit_can_consume])
	if signature==kit_selection_signature:
		return
	kit_selection_signature=signature
	kit_selected = id
	for key: String in kit_items:
		var cell: Button = kit_items[key]
		Look.button_style(cell,key==id)
		cell.add_theme_color_override("font_color",Look.PAPER if kit_state.count(key)>0 or key==id else Look.MUTED)
	stock_inspect.visible=id in Studio.SUPPORTED
	if is_instance_valid(stock_studio):
		stock_studio.hide()
		stock_inspect.text="Inspect 3D model"
	kit_detail_icon.texture = stock_icon(id)
	kit_detail_title.text = "%s  ×%d" % [stock_label(id),kit_state.count(id)]
	kit_detail_copy.text = ("Fresh produce · +12 food." if stock_food(id) else "Harvested resource · not edible in its current form.") if kit_state.flora.item_valid(id) else str(ITEM_NOTES.get(id,"Material."))
	for child in kit_links.get_children():
		kit_links.remove_child(child)
		child.queue_free()
	kit_link_buttons.clear()
	for recipe: String in kit_state.RECIPES:
		if not kit_state.RECIPES[recipe].has(id):
			continue
		var built: bool = kit_state.world().buildings.has(recipe)
		var link := Button.new()
		link.text = recipe.capitalize()+(" ✓" if built else "")
		link.icon = load("res://presentation/icons/%s.svg"%recipe)
		link.expand_icon = true
		link.add_theme_constant_override("icon_max_width",20)
		link.add_theme_font_size_override("font_size",12)
		link.disabled = built
		Look.button_style(link)
		kit_links.add_child(link)
		kit_link_buttons[recipe] = link
		link.pressed.connect(func() -> void: inspect_blueprint(recipe))
	kit_use.visible = kit_can_consume and (id in SUPPLIES or kit_state.flora.item_metadata(id).get("consumption","")=="fresh")
	if kit_use.visible:
		var full: bool = kit_state.water>=100 if id=="water" else kit_state.food>=100
		kit_use.disabled = full or kit_state.count(id)<1
		var gain: int = mini(35,100-int(kit_state.water)) if id=="water" else mini(20 if id=="berries" else 12,100-int(kit_state.food))
		kit_use.text = ("%s  ·  +%d %s" % ["Drink" if id=="water" else "Eat",gain,"water" if id=="water" else "food"]) if not kit_use.disabled else ("Already full" if full else "None in pack")
		kit_use.icon = kit_detail_icon.texture
		kit_use.expand_icon = true
		kit_use.add_theme_constant_override("icon_max_width",28)

func inspect_blueprint(id: String) -> void:
	if not recipe_cards.has(id):
		return
	kit_recipe_query=""
	if is_instance_valid(recipe_search):
		recipe_search.set_block_signals(true)
		recipe_search.text=""
		recipe_search.set_block_signals(false)
	apply_recipe_filter("all")
	kit_active_section = "craft"
	update_kit_sections()
	var target: Button = actions.get("craft-"+id)
	if is_instance_valid(target):
		select_blueprint(id)
		target.grab_focus()
		reveal_control.call_deferred(target)

func select_blueprint(id: String) -> void:
	if kit_recipe_selected!=id and is_instance_valid(recipe_studio):
		recipe_studio.hide()
	kit_recipe_selected = id
	if is_instance_valid(kit_recipe_detail):
		kit_recipe_detail.text = str(RECIPE_NOTES.get(id,"Field blueprint."))
		kit_recipe_detail.tooltip_text=kit_recipe_detail.text
	if is_instance_valid(recipe_inspect):
		recipe_inspect.disabled=id not in Studio.SUPPORTED
		recipe_inspect.text="Hide 3D model" if is_instance_valid(recipe_studio) and recipe_studio.visible else "Inspect 3D model"

func toggle_studio(recipe: bool) -> void:
	var id := kit_recipe_selected if recipe else kit_selected
	if id not in Studio.SUPPORTED:
		return
	var existing: PanelContainer=recipe_studio if recipe else stock_studio
	var trigger: Button=recipe_inspect if recipe else stock_inspect
	if is_instance_valid(existing) and existing.visible and existing.selected==id:
		existing.hide()
		trigger.text="Inspect 3D model"
		return
	if not is_instance_valid(existing):
		existing=Studio.new()
		trigger.get_parent().add_child(existing)
		# Recipe studio lives below the recipe list; its visibility never
		# moves the actual crafting buttons.
		if not recipe:
			trigger.get_parent().move_child(existing,trigger.get_index()+1)
		if recipe:
			recipe_studio=existing
		else:
			stock_studio=existing
	existing.show()
	existing.show_item(id)
	trigger.text="Hide 3D model"
	if recipe:
		reveal_control.call_deferred(existing)

# Ingredient chips reflect authoritative costs, never grant resources.
func decorate_recipe(item: Button, id: String, reason: String, state: RefCounted) -> void:
	var destination: VBoxContainer = kit_columns["craft"]
	var index := item.get_index()
	destination.remove_child(item)
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel",Look.panel(Color("#142a31") if reason.is_empty() else Color("#13232d"),Look.MINT.darkened(.45) if reason.is_empty() else Look.EDGE,7,6))
	destination.add_child(frame)
	destination.move_child(frame,index)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",4)
	frame.add_child(stack)
	stack.add_child(item)
	item.focus_entered.connect(func() -> void: select_blueprint(id))
	item.mouse_entered.connect(func() -> void: select_blueprint(id))
	var requirements := HFlowContainer.new()
	requirements.add_theme_constant_override("h_separation",5)
	requirements.add_theme_constant_override("v_separation",4)
	stack.add_child(requirements)
	for material: String in state.RECIPES[id]:
		var need: int = int(state.RECIPES[id][material])
		var have: int = state.count(material)
		var enough := have>=need
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel",Look.panel(Color("#213b36") if enough else Color("#382d29"),Color("#4b7467") if enough else Color("#765446"),4,4))
		requirements.add_child(chip)
		var row := HBoxContainer.new()
		chip.add_child(row)
		var pic := TextureRect.new()
		pic.texture = load("res://presentation/icons/%s.svg"%material)
		pic.custom_minimum_size = Vector2(24,24)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(pic)
		Look.label(row,"%d/%d" % [have,need],13,Look.PAPER if enough else Look.WARM)
		chip.tooltip_text = "%s: %d available, %d required" % [material.capitalize(),have,need]
	recipe_cards[id] = frame
	recipe_ready[id] = reason.is_empty()

func apply_recipe_filter(id: String) -> void:
	if not recipe_filters.has(id):
		return
	recipe_filter = id
	var shown := 0
	for key: String in recipe_cards:
		var card: PanelContainer = recipe_cards[key]
		var matches := id=="all" or (bool(recipe_ready[key]) if id=="ready" else not bool(recipe_ready[key]))
		var query := kit_recipe_query.strip_edges().to_lower()
		card.visible = matches and (query.is_empty() or key.contains(query) or str(RECIPE_NOTES.get(key,"")).to_lower().contains(query))
		if card.visible:
			shown += 1
	for key: String in recipe_filters:
		Look.button_style(recipe_filters[key],key==id)
	if is_instance_valid(recipe_empty):
		recipe_empty.visible = shown==0
		recipe_empty.text = "No remaining blueprints match this search or filter." if not recipe_cards.is_empty() else "All current blueprints completed."

func finish_recipe_summary(state: RefCounted, allow_crafting: bool) -> void:
	var ready := 0
	var remaining := 0
	for id: String in state.RECIPES:
		if not state.world().buildings.has(id):
			remaining += 1
			if allow_crafting and state.craft_status(id).is_empty():
				ready += 1
	var total: int = state.RECIPES.size()
	kit_recipe_count.text = "%d built / %d  ·  %d ready" % [total-remaining,total,ready]
	if recipe_cards.has(kit_recipe_selected):
		select_blueprint(kit_recipe_selected)
	recipe_progress.max_value = maxf(1.,float(total))
	recipe_progress.value = total-remaining
	recipe_empty = Look.label(kit_columns["craft"],"",14,Look.MUTED)
	recipe_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	apply_recipe_filter(recipe_filter)
	kit_columns["craft"].add_child(HSeparator.new())
	completed_count=Look.label(kit_columns["craft"],"COMPLETED  ·  %d" % (total-remaining),13,Look.MINT)
	completed_strip=HFlowContainer.new()
	kit_columns["craft"].add_child(completed_strip)
	for id: String in state.RECIPES:
		if not state.world().buildings.has(id):
			continue
		var token := Button.new()
		token.text=id.capitalize()+" ✓"
		token.icon=load("res://presentation/icons/%s.svg"%id)
		token.expand_icon=true
		token.add_theme_constant_override("icon_max_width",28)
		token.add_theme_font_size_override("font_size",13)
		Look.button_style(token)
		completed_strip.add_child(token)
		token.pressed.connect(func() -> void: select_blueprint(id))

func survivor_summary(state: RefCounted, active_tool: String = "") -> void:
	kit_portrait = Portrait.new()
	kit_target.add_child(kit_portrait)
	kit_portrait.setup(state.world().buildings,active_tool)
	kit_portrait.set_compact(size.y<800.)
	kit_preview_tool=kit_portrait.tool
	for entry: Array in [["VITALITY",state.health,Color("#e09b8b")],["FOOD",state.food,Look.WARM],["WATER",state.water,Color("#76c8db")],["BREATH",state.breath,Look.MINT]]:
		var tile:=VBoxContainer.new()
		tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tile.add_theme_constant_override("separation",2)
		survivor_vitals.add_child(tile)
		var line := HBoxContainer.new()
		tile.add_child(line)
		var name_label := Look.label(line,entry[0],12,Look.MUTED)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Look.label(line,"%d" % roundi(float(entry[1])),13,Look.PAPER)
		var meter := ProgressBar.new()
		meter.max_value = 100.
		meter.value = float(entry[1])
		meter.show_percentage = false
		meter.custom_minimum_size.y = 8
		meter.add_theme_stylebox_override("background",Look.panel(Color("#253640"),Color("#253640"),4,0))
		meter.add_theme_stylebox_override("fill",Look.panel(entry[2],entry[2],4,0))
		tile.add_child(meter)
		survivor_meters[entry[0]]=meter
	kit_target.add_child(HSeparator.new())
	Look.label(kit_target,"FIELD TOOLS",13,Look.MINT)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation",8)
	kit_target.add_child(tools)
	for id: String in ["axe","hammer"]:
		var owned: bool = state.world().buildings.has(id)
		var slot := Button.new()
		slot.text=id.capitalize()+("\nIn hand" if id==active_tool and owned else ("\nPreview" if owned else "\nNot crafted"))
		slot.icon=load("res://presentation/icons/%s.svg"%id)
		slot.expand_icon=true
		slot.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		slot.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		slot.alignment=HORIZONTAL_ALIGNMENT_CENTER
		slot.custom_minimum_size=Vector2(88,91)
		slot.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		slot.add_theme_constant_override("icon_max_width",46)
		slot.add_theme_font_size_override("font_size",13)
		Look.button_style(slot,id==kit_preview_tool)
		slot.tooltip_text="Preview this owned tool without changing gameplay equipment." if owned else "Inspect the blueprint to learn its requirements."
		tools.add_child(slot)
		kit_equipment[id]=slot
		slot.pressed.connect(func() -> void:
			if owned:
				preview_equipment(id)
			else:
				inspect_blueprint(id))
	kit_target.add_child(HSeparator.new())

func preview_equipment(id: String) -> void:
	if kit_state==null or not kit_state.world().buildings.has(id) or not is_instance_valid(kit_portrait):
		return
	kit_preview_tool=id
	kit_portrait.preview_tool(id)
	for key: String in kit_equipment:
		Look.button_style(kit_equipment[key],key==id)

func style_recipe(item:Button,id:String,ready:bool) -> void:
	item.icon=load("res://presentation/icons/%s.svg"%id)
	item.expand_icon=true
	item.add_theme_constant_override("icon_max_width",58)
	item.add_theme_constant_override("h_separation",10)
	Look.button_style(item,ready)
	item.custom_minimum_size.y=64 if current=="kit" else 66
	item.add_theme_font_size_override("font_size",16 if current=="kit" else 19)

# Resolve a current action at execution time, never retain a detached old row.
func focus_action(id: String) -> void:
	if not is_inside_tree() or not is_visible_in_tree():
		return
	var target: BaseButton=actions.get(id)
	if is_instance_valid(target) and target.is_inside_tree() and target.is_visible_in_tree() and not target.disabled:
		target.grab_focus()
		reveal_control.call_deferred(target)

func supply_focus(material: String, action: String) -> void:
	if current!="kit" or not is_visible_in_tree():
		return
	var target: BaseButton=actions.get(action)
	if not last_action.begins_with("stock-") and is_instance_valid(target) and not target.disabled and target.is_visible_in_tree():
		last_action=action
		focus_action(action)
		return
	# Preserve the supply context at its cap instead of jumping to portrait rotation.
	kit_active_section="pack"
	kit_stock_query=""
	if is_instance_valid(stock_search):
		stock_search.set_block_signals(true)
		stock_search.text=""
		stock_search.set_block_signals(false)
	apply_stock_filter("supplies")
	select_stock(material)
	last_action="stock-"+material
	update_kit_sections()
	focus_action(last_action)

func restore_focus() -> void:
	if not is_inside_tree() or not is_visible_in_tree():
		return
	var retained:BaseButton=actions.get(last_action) if current in ["kit","botany"] else null
	if is_instance_valid(retained) and not retained.disabled and retained.is_visible_in_tree():
		focus_action(last_action)
		return
	if current=="kit":
		if last_action in ["kit-eat","kit-drink"]:
			supply_focus("berries" if last_action=="kit-eat" else "water",last_action)
			return
		if kit_active_section!="pack":
			focus_kit_section(kit_active_section)
			return
		var selected: BaseButton = actions.get("stock-"+kit_selected)
		if is_instance_valid(selected) and selected.is_visible_in_tree():
			selected.grab_focus()
			reveal_control.call_deferred(selected)
			return
	if current=="technology" and is_instance_valid(tech_atlas):
		var card: Button=tech_atlas.cards.get(tech_atlas.selected)
		if is_instance_valid(card):
			card.grab_focus()
			return
	if current=="settings" and settings_controls.has("field_of_view"):
		var first_setting: Control = settings_controls["field_of_view"]
		first_setting.grab_focus()
		return
	var first := first_enabled_button(body)
	if is_instance_valid(first):
		first.grab_focus()

func first_enabled_button(parent: Node) -> BaseButton:
	for child in parent.get_children():
		if child is Control and not child.is_visible_in_tree():
			continue
		if child is BaseButton and not child.disabled:
			return child
		var nested := first_enabled_button(child)
		if is_instance_valid(nested):
			return nested
	return null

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

# Focus hints never claim success; only a committed craft or supply transaction calls this.
func action_feedback(kind: String, detail: String, material: String = "") -> void:
	feedback_kind = kind
	badge.text = detail
	var tone := Look.MINT if kind=="success" else Look.WARM
	badge.add_theme_color_override("font_color",tone)
	feedback_frame.add_theme_stylebox_override("panel",Look.panel(Color("#193831") if kind=="success" else Color("#352b26"),tone.darkened(.38),5,6))
	feedback_icon.visible = not material.is_empty()
	if feedback_icon.visible:
		feedback_icon.texture = load("res://presentation/icons/%s.svg" % material)
	if feedback_tween != null and feedback_tween.is_valid():
		feedback_tween.kill()
	feedback_frame.modulate.a = 1.0
	if not motion_reduced:
		feedback_frame.modulate.a = .55
		feedback_tween = create_tween()
		feedback_tween.tween_property(feedback_frame,"modulate:a",1.0,.14)

func reset_feedback() -> void:
	if feedback_tween != null and feedback_tween.is_valid():
		feedback_tween.kill()
	feedback_kind = ""
	feedback_icon.hide()
	feedback_frame.modulate.a = 1.0
	feedback_frame.add_theme_stylebox_override("panel",Look.panel(Color("#13252e"),Look.EDGE,5,6))
	badge.add_theme_color_override("font_color",Look.WARM)

func page(id: String, available_save: bool) -> void:
	var previous:=current
	if previous=="kit":
		remember_kit_scroll()
	current = id
	page_illustration.texture=load("res://presentation/skin/banner_%s.svg"%PAGE_ART[id]) if PAGE_ART.has(id) else null
	if current!=previous:
		scroller.set_deferred("scroll_vertical",0)
		if current=="kit" and previous!="kit":
			kit_active_section = "pack"
			last_action = ""
	game_has_save = available_save
	clear_rows()
	reset_feedback()
	badge.text = ""
	shade.modulate.a=.40 if id=="discovery-index" else (.72 if id=="shore-view" else (.84 if id=="pause" else 1.0))
	kicker.text = "W I L D H A V E N"
	hint.text = "↑  ↓  Navigate    ·    Enter / A  Select    ·    Esc / B  Back"
	match id:
		"title":
			headline.text = "First Light"
			standfirst.text = "SURVIVE  /  DISCOVER  /  REBUILD"
			title_detail_status.text = "Expedition ready" if game_has_save else "A new expedition"
			title_detail_copy.text = "Continue your local checkpoint or begin a separate expedition." if game_has_save else "The shore awaits. Start your own path through Chapter I."
			if game_has_save:
				button("continue","Continue expedition","▶",true)
			button("new","New expedition","＋",not game_has_save)
			button("saves","Load expedition","↳")
			button("settings","Settings","≡")
			button("controls","Controls","⌁")
			button("quit","Quit to desktop","×")
			badge.text = "DEVELOPMENT BUILD  ·  LOCAL CHECKPOINTS"
			for action_id: String in ["new","continue","saves","settings","controls"]:
				if actions.has(action_id):
					var menu_button: Button = actions[action_id]
					menu_button.custom_minimum_size.y = 54
		"pause":
			headline.text = "Expedition paused"
			standfirst.text = "World time is frozen. Return when you are ready."
			button("resume","Resume expedition","▶",true)
			button("save","Save checkpoint","◇")
			button("toggle-guidance","Exploration hints: "+("On" if preferences.get("exploration_hints",true) else "Off"),"?")
			button("settings","Settings","≡")
			button("controls","Controls","⌁")
			button("title","Save & return to title","↩")
		"settings":
			headline.text = "Settings"
			standfirst.text = "Changes apply immediately. No restart required."
			settings_section("01  /  CAMERA")
			slider("field_of_view","Field of view",55,90,1)
			slider("look_speed","Look sensitivity",0.4,2,0.05)
			tick("invert_y","Invert vertical look")
			settings_section("02  /  AUDIO & DISPLAY")
			slider("volume","Game volume",0,1,0.05)
			slider("hud_scale","HUD scale",0.8,1.25,0.05)
			settings_section("03  /  ACCESSIBILITY")
			tick("reduced_motion","Reduce motion and effects")
			tick("toggle_gather","Toggle repeated gathering")
			tick("exploration_hints","Optional exploration hints")
			button("reset-settings","Restore default settings","↺")
			button("back","Back","↩",true)
			badge.text="Changes apply to your current session."
		"controls":
			headline.text = "Controls"
			standfirst.text = "Aim at what you want to gather. Use the prompt beside the reticle."
			var grid := HBoxContainer.new()
			grid.add_theme_constant_override("separation",12)
			body.add_child(grid)
			control_column(grid,"KEYBOARD & MOUSE",[
				["Move / look","WASD / Mouse"],["Jump / scramble","Hold Space uphill"],["Sprint / sneak","Shift / Ctrl"],
				["Gather","Left click"],["Use / place","Right click or E"],["Pack / build","I / B"],
				["Notebook / rock survey","J / F7"],["Dig / fill","X / C"],["Cross gateway","G"],["Pause / save","Esc / F5"]])
			control_column(grid,"GAMEPAD (XBOX)",[
				["Move / look","Left / Right stick"],["Jump / scramble","Hold A uphill"],["Sprint / sneak","L3 / RB"],
				["Gather","RT"],["Use / place","X"],["Pack / build","View / B"],
				["Notebook","Y"],["Dig / fill","D-pad Left / Right"],["Cross gateway","LB"],["Pause / save","Menu / D-pad Up"]])
			badge.text = "CAMERA  Wheel / PgUp / PgDn: distance · F6: cycle · V / Home: side / center · R3: center | Ctrl / RB: dive"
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
		"botany":
			headline.text = "Botanical Nursery"
			standfirst.text = "Cultivate living resources."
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
		"discovery-index":
			kicker.text="W I L D H A V E N    /    DISCOVERY"
			headline.text="Discovery & Invention"
			standfirst.text="Unified encyclopedia · field locations & item artwork"
		"technology":
			kicker.text = "W I L D H A V E N    /    EXPEDITION"
			headline.text = "Technology Atlas"
			standfirst.text = "Discover real prerequisites. No artificial research points or mandatory path."
		"kit":
			kicker.text = "W I L D H A V E N    /    EXPEDITION"
			headline.text = "Field Kit"
			standfirst.text = "PACK     /     ANFA     /     BLUEPRINTS"
			hint.text = "↑ ↓ ← →  Navigate    ·    Enter / A  Select    ·    Esc / B  Return"
		_:
			headline.text = "Field Kit"
			standfirst.text = "Review stock and choose a recipe without leaving the game."
	reflow()
	show()
	if fade != null and fade.is_valid():
		fade.kill()
	if entrance != null and entrance.is_valid():
		entrance.kill()
	region.modulate.a = 1.
	if not motion_reduced and previous!=id:
		modulate.a = .38
		fade = create_tween()
		fade.tween_property(self,"modulate:a",1.0,.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		region.modulate.a=.65
		entrance = create_tween()
		entrance.tween_property(region,"modulate:a",1.,.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		modulate.a = 1.0
	restore_focus.call_deferred()

func update_pause_snapshot(state: RefCounted) -> void:
	var completed := 0
	for id: String in state.RECIPES:
		if state.world().buildings.has(id):
			completed+=1
	pause_status.text = "HP   %d / 100\nFood   %d / 100\nWater   %d / 100\n\nBlueprints   %d / %d" % [state.health,state.food,state.water,completed,state.RECIPES.size()]

func profile_button(id: String, name_of_profile: String, detail: String = "", active: bool = false) -> void:
	var item := button("profile-"+id,name_of_profile+("  ·  ACTIVE" if active else ""),"",active)
	item.icon = preload("res://presentation/icons/ui_save.svg")
	item.expand_icon = true
	item.add_theme_constant_override("icon_max_width",28)
	item.custom_minimum_size.y=64
	if not detail.is_empty():
		item.text += "\n"+detail
	item.pressed.connect(func() -> void: profile_selected.emit(id))

func settings_section(title: String) -> void:
	var row := HBoxContainer.new()
	body.add_child(row)
	Look.label(row,title,13,Look.MINT)
	var divider := HSeparator.new()
	divider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(divider)

func settings_card(id: String) -> VBoxContainer:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel",Look.panel(Color("#142730"),Look.EDGE,7,9))
	body.add_child(frame)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",5)
	frame.add_child(stack)
	return stack

func setting_note(stack: VBoxContainer,id: String) -> void:
	var note := Look.label(stack,str(settings_notes.get(id,"")),13,Look.MUTED)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func slider(id: String,title: String,low: float,high: float,increment: float) -> void:
	var stack := settings_card(id)
	var row := HBoxContainer.new()
	stack.add_child(row)
	var caption := Look.label(row,title,17,Look.PAPER)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var knob := HSlider.new()
	knob.min_value = low
	knob.max_value = high
	knob.step = increment
	knob.value = preferences.get(id,low)
	knob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	knob.custom_minimum_size.y=30
	knob.add_theme_stylebox_override("slider",Look.panel(Color("#263b44"),Look.EDGE,4,0))
	knob.add_theme_stylebox_override("grabber_area",Look.panel(Color("#3c7e6e"),Look.MINT.darkened(.3),4,0))
	knob.add_theme_stylebox_override("grabber_area_highlight",Look.panel(Color("#4d9a84"),Look.MINT,4,0))
	var number := Look.label(row,display_value(id,knob.value),16,Look.MINT)
	number.custom_minimum_size.x = 66
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stack.add_child(knob)
	setting_note(stack,id)
	settings_controls[id]=knob
	knob.value_changed.connect(func(value: float) -> void:
		number.text = display_value(id,value)
		preference.emit(id,value))

func display_value(key: String,value: float) -> String:
	match key:
		"field_of_view": return "%d°" % roundi(value)
		"volume","hud_scale": return "%d%%" % roundi(value*100.0)
	return "%.2f×" % value

func tick(id: String,title: String) -> void:
	var stack := settings_card(id)
	var control := CheckButton.new()
	control.text = title
	control.button_pressed = preferences.get(id,false)
	control.custom_minimum_size.y = 40
	Look.button_style(control)
	stack.add_child(control)
	setting_note(stack,id)
	settings_controls[id]=control
	control.toggled.connect(func(value: bool) -> void: preference.emit(id,value))
