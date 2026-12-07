extends VBoxContainer
## Read-only research atlas. Actual gates are read from Dependency and State; no unlocking here.
signal inspect(id: String)
const Look = preload("res://presentation/palette.gd")
const Graph = preload("res://dependency.gd")
const Names := {"axe":"Field axe","camp":"Camp","bench":"Workbench","hammer":"Stone hammer","sample_quartz":"Quartz sample","lens":"Quartz lens","optics":"Optics experiment","beacon":"Gateway beacon","kiln":"Kiln"}
const Notes := {"axe":"Harvest standing timber.","camp":"Start a renewable food supply.","bench":"Open workbench-dependent recipes.","hammer":"Extract stone and quartz from hard deposits.","sample_quartz":"Observe quartz in the world; no research-point purchase.","lens":"Build the lens for the field optics experiment.","optics":"Run the field optics test in ASAG with a lens and one quartz.","beacon":"Complete optics and craft the gateway beacon.","kiln":"Process materials at the workshop."}
const Icons := {"sample_quartz":"quartz","optics":"glass"}
const Stages := [["FIELD FUNDAMENTALS",["axe","camp","bench","kiln"]],["MATERIAL SCIENCE",["hammer","sample_quartz","lens"]],["APPLIED RESEARCH",["optics","beacon"]]]
var source: RefCounted
var shelter := false
var selected := ""
var status_by_id: Dictionary = {}
var cards: Dictionary = {}
var done: Dictionary = {}
var detail: Label
var title_line: Label
var requirement_box: VBoxContainer
var action: Button
var progress: ProgressBar
var content: BoxContainer
var stage_rules: Array[TextureRect] = []
var stage_labels: Array[Label] = []
var compact_mode := false

func setup(state: RefCounted, inside_shelter: bool) -> void:
	source=state
	shelter=inside_shelter
	done=state.world().buildings.duplicate()
	done["sample_quartz"]=state.knowledge.get("quartz_observed",false)
	done["optics"]=state.knowledge.get("optics_tested",false)
	add_theme_constant_override("separation",12)
	var count := 0
	for id: String in Graph.GRAPH:
		var status := status_for(id)
		status_by_id[id]=status
		if status=="COMPLETE":
			count+=1
	var summary := Look.label(self,"%d / %d documented milestones complete" % [count,Graph.GRAPH.size()],18,Look.MINT)
	summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	progress=ProgressBar.new()
	progress.max_value=Graph.GRAPH.size()
	progress.value=count
	progress.show_percentage=false
	progress.custom_minimum_size.y=8
	progress.add_theme_stylebox_override("background",Look.panel(Color("#253640"),Look.EDGE,3,0))
	progress.add_theme_stylebox_override("fill",Look.panel(Look.MINT,Look.MINT,3,0))
	add_child(progress)
	content=BoxContainer.new()
	content.add_theme_constant_override("separation",12)
	add_child(content)
	var catalog:=VBoxContainer.new()
	catalog.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	catalog.size_flags_stretch_ratio=1.65
	content.add_child(catalog)
	for stage: Array in Stages:
		stage_labels.append(Look.label(catalog,stage[0],13,Look.MINT))
		stage_rules.append(Look.rule(catalog))
		var grid := HFlowContainer.new()
		grid.add_theme_constant_override("h_separation",8)
		grid.add_theme_constant_override("v_separation",8)
		catalog.add_child(grid)
		for id: String in stage[1]:
			var card := Button.new()
			card.text=Names[id]+"\n"+str(status_by_id[id])
			card.icon=load("res://presentation/icons/%s.svg"%str(Icons.get(id,id)))
			card.expand_icon=true
			card.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
			card.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
			card.alignment=HORIZONTAL_ALIGNMENT_CENTER
			card.custom_minimum_size=Vector2(132,87)
			card.add_theme_constant_override("icon_max_width",36)
			card.add_theme_font_size_override("font_size",14)
			Look.button_style(card,status_by_id[id]=="READY" or status_by_id[id]=="COMPLETE")
			if status_by_id[id]=="LOCKED" or status_by_id[id]=="NEEDS MATERIALS":
				card.add_theme_color_override("font_color",Look.WARM)
			grid.add_child(card)
			cards[id]=card
			card.pressed.connect(func() -> void: select(id))
			card.focus_entered.connect(func() -> void: select(id))
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel",Look.surface("panel",12))
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.size_flags_stretch_ratio=1.0
	content.add_child(frame)
	var stack := VBoxContainer.new()
	frame.add_child(stack)
	var detail_header := HBoxContainer.new()
	stack.add_child(detail_header)
	var banner := TextureRect.new()
	banner.texture=preload("res://presentation/skin/banner_science.svg")
	banner.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	banner.custom_minimum_size=Vector2(94,47)
	detail_header.add_child(banner)
	title_line=Look.label(detail_header,"",21,Look.PAPER)
	title_line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	title_line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail=Look.label(stack,"",14,Look.MUTED)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	requirement_box=VBoxContainer.new()
	stack.add_child(requirement_box)
	action=Button.new()
	action.custom_minimum_size.y=44
	Look.button_style(action,true)
	stack.add_child(action)
	action.pressed.connect(func() -> void: inspect.emit(selected))
	resized.connect(reflow)
	reflow()
	select("axe")

func reflow() -> void:
	if is_instance_valid(content):
		content.vertical=size.x<850.

func set_compact(value: bool) -> void:
	compact_mode=value
	add_theme_constant_override("separation",8 if value else 12)
	for rule: TextureRect in stage_rules:
		rule.visible=not value
	for label: Label in stage_labels:
		label.add_theme_font_size_override("font_size",12 if value else 13)
	for card: Button in cards.values():
		card.custom_minimum_size.y=72 if value else 87
		card.add_theme_constant_override("icon_max_width",28 if value else 36)
		card.add_theme_font_size_override("font_size",13 if value else 14)

func status_for(id: String) -> String:
	if done.get(id,false):
		return "COMPLETE"
	if shelter:
		return "LOCKED"
	if not Graph.satisfied(id,Graph.GRAPH,done):
		return "LOCKED"
	if id=="sample_quartz":
		return "EXPLORE"
	if id=="optics":
		return "READY" if source.count("quartz")>=1 else "NEEDS MATERIALS"
	return "READY" if source.craft_status(id).is_empty() else "NEEDS MATERIALS"

func select(id: String) -> void:
	if not cards.has(id):
		return
	selected=id
	title_line.text=Names[id]+"  /  "+str(status_by_id[id])
	detail.text=Notes[id]
	for key: String in cards:
		Look.button_style(cards[key],key==id)
		if status_by_id[key] in ["LOCKED","NEEDS MATERIALS"]:
			cards[key].add_theme_color_override("font_color",Look.WARM)
	for child in requirement_box.get_children():
		requirement_box.remove_child(child)
		child.queue_free()
	var groups: Array = Graph.GRAPH[id]
	for group: Array in groups:
		for requirement: String in group:
			var complete: bool=done.get(requirement,false)
			Look.label(requirement_box,("✓  " if complete else "○  ")+str(Names[requirement]),14,Look.MINT if complete else Look.WARM)
	if source.RECIPES.has(id):
		for material: String in source.RECIPES[id]:
			var have: int=source.count(material)
			var need: int=source.RECIPES[id][material]
			Look.label(requirement_box,"%s   %d / %d" % [material.capitalize(),have,need],14,Look.PAPER if have>=need else Look.WARM)
	elif id=="optics":
		Look.label(requirement_box,"Quartz   %d / 1"%source.count("quartz"),14,Look.PAPER if source.count("quartz")>=1 else Look.WARM)
	action.visible=not done.get(id,false) and not shelter
	action.text="Open science atlas" if id in ["optics","sample_quartz"] else "Inspect blueprint in Field Kit"
