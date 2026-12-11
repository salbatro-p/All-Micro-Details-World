extends VBoxContainer
const Catalog=preload("res://discovery/catalog.gd")
const Guide=preload("res://discovery/field_guide.gd")
const Look=preload("res://presentation/palette.gd")
const MapPreview=preload("res://presentation/discovery_map_preview.gd")
const Specimen=preload("res://presentation/discovery_specimen.gd")
const State=preload("res://state.gd")
const Cinema=preload("res://presentation/discovery_cinema_skin.gd")
const PAGE_SIZE:=20
const GOLD:=Color("#dfbf81")
const DARK:=Color(.055,.09,.105,.95)
const PANEL:=Color(.09,.14,.15,.94)
const BORDER:=Color("#89734f")
signal track_requested(at:Vector2)
var catalog:=Catalog.new()
var state:RefCounted
var query:LineEdit
var era_picker:OptionButton
var mode_picker:OptionButton
var starter:Array=[]
var here:=Vector3.ZERO
var preview:TextureRect
var model:Specimen
var rotate_row:HBoxContainer
var visual_note:Label
var locator:Label
var scan_button:Button
var track_button:Button
var selected:Dictionary={}
var results:ItemList
var gallery_button:Button
var gallery_mode:=false
var counter:Label
var detail:Label
var status_text:Label
var progression:Label
var previous:Button
var following:Button
var map_preview:MapPreview
var layout:BoxContainer
var category:="all"
var category_buttons:Dictionary={}
var category_meters:Dictionary={}
var owned_meter:ProgressBar
var summary_label:Label
var category_rail:VBoxContainer
var browse_split:BoxContainer
var entry_code:Label
var specimen_subtitle:Label
var state_key:Label
var left_column:VBoxContainer
var category_grid:GridContainer
var progression_cards:HBoxContainer
var habitat_text:Label
var route_caption:Label
var target:Variant=null
var page:=0
var found:Array[Dictionary]=[]
var visible_rows:Array[Dictionary]=[]

func label(parent:Control,value:String,sz:int=15,tone:Color=Look.PAPER)->Label:
	var node:=Look.label(parent,value,sz,tone)
	node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return node

func panel(parent:Control,minimum:float,stretch:float=1.0)->VBoxContainer:
	var frame:=PanelContainer.new()
	frame.custom_minimum_size.x=minimum
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.size_flags_stretch_ratio=stretch
	frame.add_theme_stylebox_override("panel",Cinema.frame(false,8))
	parent.add_child(frame)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	frame.add_child(column)
	return column

func action(parent:Control,value:String,primary:bool=false)->Button:
	var btn:=Button.new()
	btn.text=value
	btn.custom_minimum_size.y=36
	btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	Look.button_style(btn,primary)
	Cinema.decorate(btn,primary)
	parent.add_child(btn)
	return btn

func heading(parent:Control,value:String)->void:
	label(parent,value,14,GOLD)
	Look.rule(parent)

func group_of(e:Dictionary)->String:
	var mode:String=str(e.get("guide",{}).get("mode","pending"))
	var title:String=str(e.title)
	if mode in ["deposit","quartz"] or str(e.get("link",{}).get("id",""))=="stone":return "minerals"
	if mode=="nursery":return "plants"
	if mode=="craft":return "tools"
	if str(e.kind).contains("اختراع"):
		if title.begins_with("الفأس") or title.begins_with("المطرقة") or title.begins_with("الإزميل") or title.begins_with("المنشار"):return "tools"
		return "inventions"
	# Pending source titles are navigational categories, not a spawn claim.
	for token:String in ["خام ","حجر ","رمل الحديد","طين ","البازلت","الغرانيت","الفلوريت","الذهب","الفضة","الكوبالت","الميكا","الكوروندوم"]:
		if title.begins_with(token):return "minerals"
	for token:String in ["نبات ","لحاء ","خشب ","فطر ","راتنج ","الثوم","القمح","الشعير"]:
		if title.begins_with(token):return "plants"
	for token:String in ["اكتشاف موقع","تماثيل","أطلال","موقع "]:
		if title.begins_with(token):return "sites"
	return "nature"

func meter(parent:Control,value:int,total:int)->ProgressBar:
	var bar:=ProgressBar.new()
	bar.max_value=maxi(1,total)
	bar.value=value
	bar.show_percentage=false
	bar.custom_minimum_size.y=5
	bar.add_theme_stylebox_override("background",Look.panel(Color("#223333"),Color("#3c4d48"),2,0))
	bar.add_theme_stylebox_override("fill",Look.panel(Color("#78b88c"),Color("#a8d4a4"),2,0))
	parent.add_child(bar)
	return bar

func icon_for(parent:Control,path:String,side:int=40)->TextureRect:
	var texture:=TextureRect.new()
	texture.custom_minimum_size=Vector2(side,side)
	texture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	texture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(path,"Texture2D"):texture.texture=load(path)
	parent.add_child(texture)
	return texture

func set_category_style(btn:Button,active:bool)->void:
	Look.button_style(btn,active)
	Cinema.decorate(btn,active)
	if active:
		btn.add_theme_color_override("font_color",Color("#ffedbd"))

func setup(source:RefCounted,sites:Array=[],position:Vector3=Vector3.ZERO)->void:
	state=source
	starter=sites
	here=position
	add_theme_constant_override("separation",8)
	var banner:=panel(self,0)
	var summary:=HBoxContainer.new()
	banner.add_child(summary)
	var masthead:=VBoxContainer.new()
	masthead.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	summary.add_child(masthead)
	label(masthead,"WILDHAVEN — Discovery & Invention",22,GOLD)
	label(masthead,"موسوعة الاكتشاف والاختراع",14,Look.PAPER)
	var panorama:=TextureRect.new()
	panorama.texture=Cinema.BACKDROP
	panorama.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panorama.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	panorama.custom_minimum_size.y=38
	banner.add_child(panorama)
	var earned:=catalog.matching("",-1,"acquired",state).size()
	var total:=catalog.matching("",-1,"linked",state).size()
	var exact:=0
	for entry:Dictionary in catalog.entries:
		if entry.status=="runtime_link":exact+=1
	var progress_stack:=VBoxContainer.new()
	progress_stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	summary.add_child(progress_stack)
	summary_label=label(progress_stack,"%d / %d implemented entries acquired  •  %d catalog records"%[earned,exact,catalog.entries.size()],13,Look.MUTED)
	owned_meter=meter(progress_stack,earned,exact)
	summary_label.tooltip_text="%d linked or related records; acquisition progress only counts exact implemented entries."%total
	layout=BoxContainer.new()
	layout.add_theme_constant_override("separation",10)
	add_child(layout)
	var left:=panel(layout,365,1.48)
	left_column=left
	heading(left,"اكتشافات  /  DISCOVERIES")
	query=LineEdit.new()
	query.placeholder_text="Search / ابحث…"
	query.clear_button_enabled=true
	query.custom_minimum_size.y=36
	left.add_child(query)
	var counts:Dictionary={"all":catalog.entries.size()}
	var completed:Dictionary={"all":earned}
	for entry:Dictionary in catalog.entries:
		var group:=group_of(entry)
		counts[group]=int(counts.get(group,0))+1
		if catalog.acquired(entry,state):completed[group]=int(completed.get(group,0))+1
	browse_split=BoxContainer.new()
	browse_split.add_theme_constant_override("separation",7)
	left.add_child(browse_split)
	category_rail=VBoxContainer.new()
	category_rail.custom_minimum_size.x=150
	category_rail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	browse_split.add_child(category_rail)
	var records:=VBoxContainer.new()
	records.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	browse_split.add_child(records)
	category_grid=GridContainer.new()
	category_grid.columns=1
	category_grid.add_theme_constant_override("h_separation",5)
	category_grid.add_theme_constant_override("v_separation",5)
	category_rail.add_child(category_grid)
	for item:Array in [["all","الكل / All","ui_book"],["minerals","معادن / Minerals","stone"],["plants","نباتات / Plants","fiber"],["tools","أدوات / Tools","axe"],["nature","طبيعة / Nature","ui_wildlife"],["inventions","اختراعات / Inventions","ui_craft"],["sites","مواقع / Sites","ui_compass"]]:
		var key:String=item[0]
		var cell:=VBoxContainer.new()
		cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation",2)
		category_grid.add_child(cell)
		var button:=action(cell,"%s\n%d / %d"%[item[1],int(completed.get(key,0)),int(counts.get(key,0))],key=="all")
		button.clip_text=true
		button.add_theme_font_size_override("font_size",12)
		button.custom_minimum_size.y=43
		var path:="res://presentation/icons/%s.svg"%item[2]
		if ResourceLoader.exists(path,"Texture2D"):button.icon=load(path)
		button.add_theme_constant_override("icon_max_width",18)
		button.pressed.connect(choose_group.bind(key))
		set_category_style(button,key=="all")
		category_buttons[key]=button
		category_meters[key]=meter(cell,int(completed.get(key,0)),int(counts.get(key,0)))
	era_picker=OptionButton.new()
	era_picker.add_item("All eras")
	era_picker.set_item_metadata(0,-1)
	for era:int in range(17):
		era_picker.add_item(str(catalog.eras.get(era,"Era %d"%era)))
		era_picker.set_item_metadata(era+1,era)
	era_picker.clip_text=true
	records.add_child(era_picker)
	mode_picker=OptionButton.new()
	for option:Array in [["All entries","all"],["Natural","natural"],["Inventions","invention"],["Linked to game","linked"],["Acquired","acquired"],["In pack now","owned"],["Pending exact","pending"]]:
		mode_picker.add_item(option[0])
		mode_picker.set_item_metadata(mode_picker.item_count-1,option[1])
	records.add_child(mode_picker)
	var browse_bar:=HBoxContainer.new()
	records.add_child(browse_bar)
	counter=label(browse_bar,"",12,Look.MUTED)
	gallery_button=action(browse_bar,"▦ Gallery")
	gallery_button.size_flags_horizontal=Control.SIZE_SHRINK_END
	gallery_button.custom_minimum_size.y=30
	gallery_button.add_theme_font_size_override("font_size",12)
	gallery_button.tooltip_text="Switch between readable list and larger visual tiles. Placeholder symbols do not represent finished assets."
	gallery_button.toggle_mode=true
	gallery_button.toggled.connect(set_gallery)
	results=ItemList.new()
	results.custom_minimum_size.y=228
	results.size_flags_vertical=Control.SIZE_EXPAND_FILL
	results.fixed_icon_size=Vector2i(44,34)
	results.add_theme_stylebox_override("panel",Cinema.frame(false,4))
	results.add_theme_stylebox_override("selected",Cinema.frame(true,4))
	results.add_theme_stylebox_override("selected_focus",Cinema.frame(true,4))
	results.add_theme_font_size_override("font_size",15)
	results.add_theme_constant_override("v_separation",7)
	results.add_theme_constant_override("h_separation",6)
	results.add_theme_constant_override("icon_margin",6)
	records.add_child(results)
	var nav:=HBoxContainer.new()
	records.add_child(nav)
	previous=action(nav,"‹ Previous")
	following=action(nav,"Next ›")
	var middle:=panel(layout,290,1.85)
	var hero_heading:=HBoxContainer.new()
	middle.add_child(hero_heading)
	detail=label(hero_heading,"",25,GOLD)
	entry_code=label(hero_heading,"",11,Look.MUTED)
	entry_code.size_flags_horizontal=Control.SIZE_SHRINK_END
	specimen_subtitle=label(middle,"",16,Look.PAPER)
	var status_frame:=PanelContainer.new()
	status_frame.add_theme_stylebox_override("panel",Cinema.frame(false,4))
	middle.add_child(status_frame)
	status_text=label(status_frame,"",13,Look.MINT)
	var showcase:=PanelContainer.new()
	showcase.add_theme_stylebox_override("panel",Cinema.frame(false,5))
	middle.add_child(showcase)
	preview=TextureRect.new()
	preview.custom_minimum_size.y=188
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var display:=VBoxContainer.new()
	showcase.add_child(display)
	display.add_child(preview)
	model=Specimen.new()
	model.hide()
	display.add_child(model)
	rotate_row=HBoxContainer.new()
	display.add_child(rotate_row)
	var controls:Array=[["↶","Rotate left"],["↷","Rotate right"],["−","Zoom out"],["+","Zoom in"],["⌂","Reset view"]]
	for i:int in range(controls.size()):
		var button:=action(rotate_row,controls[i][0])
		button.custom_minimum_size=Vector2(28,32)
		button.tooltip_text=controls[i][1]
		button.pressed.connect(specimen_action.bind(i))
	rotate_row.hide()
	visual_note=label(middle,"",12,Look.MUTED)
	heading(middle,"الموطن  /  HABITAT")
	habitat_text=label(middle,"",14,Look.MUTED)
	heading(middle,"التقدم  /  PROGRESSION")
	progression_cards=HBoxContainer.new()
	progression_cards.add_theme_constant_override("separation",5)
	middle.add_child(progression_cards)
	progression=label(middle,"",14)
	var right:=panel(layout,235,1.0)
	heading(right,"الموقع  /  FIELD GUIDANCE")
	map_preview=MapPreview.new()
	right.add_child(map_preview)
	map_preview.configure(state,here)
	label(right,"Local height survey • teal: your position • gold: candidate",12,Look.MUTED)
	heading(right,"الحصول  /  ACQUISITION")
	locator=label(right,"",14)
	route_caption=label(right,"",12,GOLD)
	scan_button=action(right,"اعثر على مكمن قريب\nFind Nearby Deposit",true)
	scan_button.custom_minimum_size.y=54
	if ResourceLoader.exists("res://presentation/icons/axe.svg","Texture2D"):scan_button.icon=load("res://presentation/icons/axe.svg")
	scan_button.add_theme_constant_override("icon_max_width",26)
	track_button=action(right,"تتبع / Track on map",true)
	scan_button.pressed.connect(scan_deposit)
	track_button.pressed.connect(track)
	label(right,"A candidate is not a guaranteed safe route. Unimplemented entries have no live location.",12,Look.MUTED)
	var footer:=panel(self,0)
	state_key=label(footer,"✓ Acquired / مكتشف     ◈ Available / متاح     ◇ Related / مرتبط     · Reference / مرجع",12,Look.MUTED)
	state_key.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	query.text_changed.connect(func(_value:String)->void:refresh(true))
	era_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	mode_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	previous.pressed.connect(func()->void:page-=1;refresh(false))
	following.pressed.connect(func()->void:page+=1;refresh(false))
	results.item_selected.connect(inspect)
	resized.connect(adapt)
	refresh(true)
	adapt.call_deferred()


func specimen_action(index:int)->void:
	match index:
		0:model.rotate_by(-25.0)
		1:model.rotate_by(25.0)
		2:model.zoom_by(1.0/1.2)
		3:model.zoom_by(1.2)
		4:model.reset_view()

func adapt()->void:
	if not is_instance_valid(layout):return
	layout.vertical=size.x<960.0
	browse_split.vertical=layout.vertical
	category_grid.columns=2 if layout.vertical else 1
	var compact:=get_viewport_rect().size.y<800
	preview.custom_minimum_size.y=190 if compact else 300
	model.custom_minimum_size.y=preview.custom_minimum_size.y
	results.custom_minimum_size.y=176 if compact else 265
	map_preview.custom_minimum_size.y=150 if compact else 225
	layout.add_theme_constant_override("separation",6 if compact else 10)

func set_gallery(enabled:bool)->void:
	gallery_mode=enabled
	gallery_button.text="☰ List" if enabled else "▦ Gallery"
	results.max_columns=2 if enabled else 1
	results.fixed_column_width=112 if enabled else 0
	results.same_column_width=enabled
	results.icon_mode=ItemList.ICON_MODE_TOP if enabled else ItemList.ICON_MODE_LEFT
	results.fixed_icon_size=Vector2i(70,54) if enabled else Vector2i(44,34)
	results.max_text_lines=2 if enabled else 1
	if not selected.is_empty():results.ensure_current_is_visible()

func choose_group(key:String)->void:
	category=key
	for k:String in category_buttons:set_category_style(category_buttons[k],k==key)
	refresh(true)

func refresh(reset:bool)->void:
	if reset:page=0
	found=catalog.matching(query.text,int(era_picker.get_item_metadata(era_picker.selected)),str(mode_picker.get_item_metadata(mode_picker.selected)),state)
	if category!="all":
		var filtered:Array[Dictionary]=[]
		for entry:Dictionary in found:
			if group_of(entry)==category:filtered.append(entry)
		found=filtered
	var pages:=maxi(1,ceili(float(found.size())/PAGE_SIZE))
	page=clampi(page,0,pages-1)
	previous.disabled=page==0
	following.disabled=page>=pages-1
	counter.text="%d / %d · Page %d / %d"%[found.size(),catalog.entries.size(),page+1,pages]
	results.clear()
	visible_rows.clear()
	for i:int in range(page*PAGE_SIZE,mini(found.size(),(page+1)*PAGE_SIZE)):
		var item:Dictionary=found[i]
		visible_rows.append(item)
		var mark:="✓" if catalog.acquired(item,state) else ("◈" if item.status=="runtime_link" else ("◇" if item.status=="related_runtime" else "·"))
		results.add_item("%s  %s"%[mark,item.title],Guide.texture(item))
		results.set_item_custom_fg_color(results.item_count-1,Look.MINT if catalog.acquired(item,state) else (Look.PAPER if item.status=="runtime_link" else Look.MUTED))
		results.set_item_tooltip(results.item_count-1,"%s\n%s\n%s"%[item.title,item.id,catalog.status(item,state)])
	if visible_rows.is_empty():
		detail.text="No matching entries."
		entry_code.text=""
		specimen_subtitle.text=""
		selected={}
		preview.texture=null
		preview.show()
		model.hide()
		rotate_row.hide()
		visual_note.text=""
		locator.text=""
		progression.text=""
		habitat_text.text=""
		clear_progression()
		status_text.text=""
		scan_button.hide()
		set_target(null)
	else:
		results.select(0)
		inspect(0)

func recipe_copy(item:Dictionary)->String:
	var link:Dictionary=item.get("link",{})
	var id:String=str(link.get("id",""))
	if item.status!="runtime_link":
		return "Exact progression not implemented. No active recipe is implied."
	if State.RECIPES.has(id):
		var parts:=PackedStringArray()
		for material:String in State.RECIPES[id]:
			parts.append("%s ×%d"%[material.capitalize(),int(State.RECIPES[id][material])])
		return "Game blueprint\n"+" + ".join(parts)+" → "+id.capitalize()+"\n"+state.craft_status(id)
	var uses:=PackedStringArray()
	for recipe:String in State.RECIPES:
		if State.RECIPES[recipe].has(id):uses.append(recipe.capitalize())
	if not uses.is_empty():return "Used by existing game blueprints\n"+", ".join(uses)
	return "No linked downstream blueprint yet."

func clear_progression()->void:
	for child:Node in progression_cards.get_children():
		progression_cards.remove_child(child)
		child.queue_free()

func recipe_icon(parent:Control,id:String,amount:int)->void:
	var frame:=PanelContainer.new()
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var enough:bool=amount<=0 or state.count(id)>=amount
	var edge:Color=Color("#587c6d") if enough else Color("#967352")
	frame.add_theme_stylebox_override("panel",Look.panel(Color("#17282b"),edge,6,4))
	parent.add_child(frame)
	var card:=VBoxContainer.new()
	card.add_theme_constant_override("separation",3)
	frame.add_child(card)
	var path:="res://presentation/icons/%s.svg"%id
	if not ResourceLoader.exists(path,"Texture2D"):path=Guide.FALLBACK
	var art:=icon_for(card,path,42)
	if Guide.PORTRAITS.has(id):art.texture=Guide.PORTRAITS[id]
	var text:=label(card,("%s ×%d"%[id.capitalize(),amount]) if amount>0 else id.capitalize(),11,Look.PAPER)
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if amount>0:
		var stock:=label(card,"%d / %d"%[state.count(id),amount],11,Look.MINT if enough else Look.WARM)
		stock.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func show_progression(item:Dictionary)->void:
	clear_progression()
	var id:String=str(item.get("link",{}).get("id",""))
	if item.status!="runtime_link":return
	if State.RECIPES.has(id):
		for material:String in State.RECIPES[id]:
			recipe_icon(progression_cards,material,int(State.RECIPES[id][material]))
		label(progression_cards,"→",20,GOLD)
		recipe_icon(progression_cards,id,0)
	else:
		var uses:Array[String]=[]
		for recipe:String in State.RECIPES:
			if State.RECIPES[recipe].has(id):uses.append(recipe)
		if not uses.is_empty():
			recipe_icon(progression_cards,id,0)
			label(progression_cards,"→",20,GOLD)
			for recipe:String in uses.slice(0,3):recipe_icon(progression_cards,recipe,0)

func habitat_copy(item:Dictionary)->String:
	var mode:String=str(item.guide.mode)
	match mode:
		"deposit","quartz":return "Rocky overworld • mineralized solid samples. Survey depth and exact location vary with world seed."
		"nursery":return "Managed camp nursery. Wild collection is not implied."
		"craft","processing":return "Crafting and existing expedition facilities."
		"gather":return "Starter gathering sites; current depletion is checked."
	var zones:Array=item.guide.get("planned_zones",[])
	return "Planned habitat only: "+", ".join(PackedStringArray(zones)) if not zones.is_empty() else "No confirmed world habitat."

func set_target(at:Variant)->void:
	target=at
	map_preview.set_target(at)
	track_button.visible=at is Vector2
	route_caption.text="No live candidate selected"
	if at is Vector2:
		route_caption.text="X %.0f · Z %.0f · %.0f m away"%[at.x,at.y,at.distance_to(Vector2(here.x,here.z))]

func inspect(index:int)->void:
	if index<0 or index>=visible_rows.size():return
	var item:Dictionary=visible_rows[index]
	var link:Dictionary=item.get("link",{})
	selected=item
	preview.texture=Guide.texture(item)
	var linked_id:String=str(link.get("id",""))
	var plant:Dictionary={}
	if linked_id.ends_with("_produce"):plant=state.flora.catalog.definitions.get(linked_id.trim_suffix("_produce"),{})
	var show_model:=Specimen.supports(linked_id) or not plant.is_empty()
	preview.visible=not show_model
	rotate_row.visible=show_model
	if plant.is_empty():model.show_item(linked_id)
	else:model.show_plant(plant)
	visual_note.text=Guide.visual_label(item)
	if show_model:
		visual_note.text=("Mature botanical game model • drag / zoom" if not plant.is_empty() else "Interactive mineral illustration • drag / zoom") if item.status=="runtime_link" else "Related game model • exact entry pending"
	if not plant.is_empty():visual_note.text+="\n"+str(plant.name.en)+" · "+str(plant.taxon)
	detail.text=str(item.title)
	entry_code.text=str(item.id)
	specimen_subtitle.text=linked_id.trim_suffix("_produce").replace("_"," ").capitalize() if not link.is_empty() else str(item.kind)
	status_text.text="%s · %s"%[item.era_label,catalog.status(item,state)]
	if not link.is_empty():status_text.tooltip_text=str(link.label)
	else:status_text.tooltip_text=""
	locator.text=Guide.describe(item,state,starter,here)
	progression.text=recipe_copy(item)
	show_progression(item)
	habitat_text.text=habitat_copy(item)
	status_text.add_theme_color_override("font_color",Look.MINT if catalog.acquired(item,state) else (GOLD if item.status=="runtime_link" else Look.MUTED))
	scan_button.visible=Guide.can_scan(item,state)
	set_target(null)
	if item.status=="runtime_link" and state.occupied=="overworld":
		var mode:String=str(item.guide.mode)
		if mode in ["gather","quartz"]:
			var site:=Guide.nearest_starter(state,starter,here,str(link.id))
			if not site.is_empty():set_target(site.at)
		elif mode=="nursery":set_target(Guide.Garden.SITE)

func scan_deposit()->void:
	if selected.is_empty():return
	var result:=Guide.nearby_deposit(selected,state,here)
	locator.text=Guide.describe(selected,state,starter,here)
	set_target(null)
	if result.is_empty():
		locator.text+="\nNo matching solid sample in the sampled ±64 m area. Explore another mountain."
	else:
		var p:Vector3i=result.position
		locator.text+="\nCandidate: X %d / Y %d / Z %d · %.1f m below local surface."%[p.x,p.y,p.z,float(result.depth)]
		set_target(Vector2(p.x,p.z))

func track()->void:
	if target is Vector2:track_requested.emit(target)
