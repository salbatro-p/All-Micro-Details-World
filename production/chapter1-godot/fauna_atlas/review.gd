extends Control
const Atlas=preload("res://fauna_atlas/atlas.gd")
var atlas:=Atlas.new()
var filter:=LineEdit.new()
var list:=ItemList.new()
var details:=RichTextLabel.new()
var ids: Array[String]=[]
var mode:=OptionButton.new()
func _ready() -> void:
	var bg:=ColorRect.new()
	bg.color=Color("#12252d")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin:=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,24)
	add_child(margin)
	var stack:=VBoxContainer.new()
	margin.add_child(stack)
	var heading:=Label.new()
	heading.text="WILDHAVEN / FAUNA ARCHIVE"
	heading.add_theme_font_size_override("font_size",30)
	heading.modulate=Color("#cde5b8")
	stack.add_child(heading)
	var subtitle:=Label.new()
	subtitle.text="Future regions · research catalog · not enabled in Chapter I"
	stack.add_child(subtitle)
	var top:=HBoxContainer.new()
	stack.add_child(top)
	filter.placeholder_text="Search English, Arabic or scientific name"
	filter.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(filter)
	mode.add_item("All")
	mode.add_item("Living")
	mode.add_item("Extinct")
	top.add_child(mode)
	var split:=HSplitContainer.new()
	split.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(split)
	list.custom_minimum_size.x=300
	split.add_child(list)
	details.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	details.bbcode_enabled=false
	split.add_child(details)
	filter.text_changed.connect(func(_s: String): refresh())
	mode.item_selected.connect(func(_i: int): refresh())
	list.item_selected.connect(show_record)
	refresh()
func refresh() -> void:
	ids.clear()
	list.clear()
	var q:=filter.text.strip_edges().to_lower()
	for id: String in atlas.species:
		var d: Dictionary=atlas.species[id]
		var is_extinct: bool=d.extinction=="extinct_candidate"
		if mode.selected==1 and is_extinct: continue
		if mode.selected==2 and not is_extinct: continue
		if not q.is_empty() and not ("%s %s %s"%[d.name.en,d.name.ar,d.taxon]).to_lower().contains(q): continue
		ids.append(id)
		list.add_item(str(d.name.en)+" · "+str(d.name.ar))
	details.text="%d results. Select an animal."%ids.size()
func show_record(index: int) -> void:
	var d: Dictionary=atlas.species[ids[index]]
	details.text="%s / %s\n%s\n\nGroup: %s\nRig family: %s\nStatus: %s\nCandidate habitats: %s\nCandidate regions: %s\nGeological period: %s\n\nLife history: %s\n\nArt: %s\nRelease: LOCKED — no gameplay spawn"%[d.name.en,d.name.ar,d.taxon,d.group,d.rig_family,d.extinction,str(d.habitat_candidates),str(d.region_candidates),str(d.geological_period),str(d.life_history) if d.life_history!=null else "Not verified",d.art.status]
