extends PanelContainer
## Read-only visual build catalog; the authoritative builder still owns placement and spending.
const Data = preload("res://construction/build_ledger.gd")
const Look = preload("res://presentation/palette.gd")
var cards: Dictionary = {}
var numbers: Dictionary = {}
var stock: Dictionary = {}
var status: Label
var pose_line: Label
var controls: Label
var signature := ""
var selected_kind := ""
var placement_status := ""
var state_label: Label
var category_line:Label
var cards_grid:HBoxContainer
var icons:Dictionary={}
var card_titles:Dictionary={}

func _ready() -> void:
	name = "ConstructionPalette"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme=Look.theme_for_game()
	add_theme_stylebox_override("panel",Look.surface("panel",10))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",6)
	add_child(stack)
	Look.label(stack,"FIELD CONSTRUCTION",14,Look.MINT)
	Look.rule(stack)
	category_line=Look.label(stack,"",13,Look.MINT)
	var grid := HBoxContainer.new()
	cards_grid=grid
	grid.add_theme_constant_override("separation",5)
	stack.add_child(grid)
	for i in range(Data.PIECES.size()):
		var id: String = Data.PIECES[i]
		var card := PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.custom_minimum_size.x = 86
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(card)
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation",2)
		card.add_child(column)
		numbers[id] = Look.label(column,str(i+1),11,Look.MUTED)
		var art := TextureRect.new()
		art.texture = load("res://presentation/icons/build_%s.svg" % id)
		icons[id]=art
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(64,48)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(art)
		var title := Look.label(column,Data.NAME[id],12,Look.PAPER)
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		card_titles[id]=title
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cards[id] = card
		var costs := VBoxContainer.new()
		column.add_child(costs)
		for item: String in Data.COST[id]:
			var row := HBoxContainer.new()
			costs.add_child(row)
			var pic := TextureRect.new()
			pic.texture = load("res://presentation/icons/%s.svg" % item)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic.custom_minimum_size = Vector2(18,18)
			row.add_child(pic)
			stock[id+":"+item] = Look.label(row,"",12,Look.PAPER)
	state_label = Look.label(stack,"",12,Look.MINT)
	pose_line = Look.label(stack,"",13,Look.MUTED)
	status = Look.label(stack,"",14,Look.PAPER)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.x = 250
	controls = Look.label(stack,"",12,Look.MUTED)
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hide()

func update_catalog(active: bool, state: RefCounted, index: int, orientation: int, offset: int, checked: bool, reason: String, pad: bool) -> void:
	visible = active
	if not active:
		signature = ""
		selected_kind = ""
		placement_status = ""
		return
	var kind: String = Data.PIECES[index]
	var counts:Array=[]
	var cat:=Data.category(kind)
	var group:Array=Data.CATEGORIES[cat]
	var index_in_group:=group.find(kind)
	var page:=floori(float(index_in_group)/3.0)
	var visible_group:=group.slice(page*3,mini(page*3+3,group.size()))
	for part:String in visible_group:
		for item:String in Data.COST[part]:counts.append(state.count(item))
	var sig := str([kind,orientation,offset,checked,reason,pad,counts,Data.existing(state).size()])
	if sig == signature:
		return
	signature = sig
	selected_kind = kind
	category_line.text="%s · %d/%d · N next category"%[Data.CATEGORY_NAMES[cat],index_in_group+1,group.size()]
	for id: String in cards:
		var selected := id==kind
		var card: PanelContainer = cards[id]
		card.visible=id in visible_group
		if not card.visible:continue
		card.add_theme_stylebox_override("panel",Look.panel(Color("#22453e") if selected else Color("#14252e"),Look.MINT if selected else Look.EDGE,6,5))
		numbers[id].text = ("‹" if id==Data.PIECES[posmod(index-1,Data.PIECES.size())] else ("›" if id==Data.PIECES[posmod(index+1,Data.PIECES.size())] else "●")) if pad else str(Data.PIECES.find(id)+1)
		for item: String in Data.COST[id]:
			var have: int = state.count(item)
			var need: int = Data.COST[id][item]
			var reading: Label = stock[id+":"+item]
			reading.text = "%d/%d" % [have,need]
			reading.add_theme_color_override("font_color",Look.PAPER if have>=need else Look.WARM)
	state_label.text = "%d / %d placed modules" % [Data.existing(state).size(),Data.CAP]
	pose_line.text = "%s  •  %d°  •  +%.1f m" % [Data.NAME[kind],orientation*90,offset*.5]
	placement_status = "CHECKING" if not checked else ("READY" if reason.is_empty() else "BLOCKED")
	var bill:=PackedStringArray()
	for item:String in Data.COST[kind]:bill.append("%s %d/%d"%[item,state.count(item),Data.COST[kind][item]])
	status.text = ("Checking footprint…" if not checked else ("Ready to place" if reason.is_empty() else reason))+"\n"+" · ".join(bill)
	status.add_theme_color_override("font_color",Look.MINT if placement_status=="READY" else Look.WARM)
	controls.text = "D-pad ←/→ Select · X Place\nLB Turn · ↑ Height · ↓ Reclaim · B Exit" if pad else "1–3 Select · E / Right click Place\nN Category · C Cycle parts · R Turn · Q Height · X Reclaim · B Exit\nV Door · Y Item · U Deposit · I Withdraw · L Link · T Repair/service · O Pause · P Inspect · J Discharge"
