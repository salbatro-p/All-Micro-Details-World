extends VBoxContainer
const Catalog=preload("res://discovery/catalog.gd")
const Guide=preload("res://discovery/field_guide.gd")
const Look=preload("res://presentation/palette.gd")
const MapPreview=preload("res://presentation/discovery_map_preview.gd")
const Specimen=preload("res://presentation/discovery_specimen.gd")
const State=preload("res://state.gd")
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
	frame.add_theme_stylebox_override("panel",Look.panel(DARK,BORDER,5,12))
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
	parent.add_child(btn)
	return btn

func heading(parent:Control,value:String)->void:
	label(parent,value,14,GOLD)
	parent.add_child(HSeparator.new())

func group_of(e:Dictionary)->String:
	var mode:String=str(e.get("guide",{}).get("mode","pending"))
	if mode in ["deposit","quartz"]:return "minerals"
	if mode=="nursery":return "plants"
	if mode=="craft":return "tools"
	if str(e.kind).contains("اختراع"):return "inventions"
	return "nature"

func setup(source:RefCounted,sites:Array=[],position:Vector3=Vector3.ZERO)->void:
	state=source
	starter=sites
	here=position
	add_theme_constant_override("separation",8)
	var banner:=panel(self,0)
	var summary:=HBoxContainer.new()
	banner.add_child(summary)
	label(summary,"الموسوعة العلمية  /  FIELD ENCYCLOPEDIA",20,GOLD)
	var owned_count:=catalog.matching("",-1,"owned",state).size()
	label(summary,"%d records  •  %d owned now  •  17 eras"%[catalog.entries.size(),owned_count],14,Look.MUTED)
	layout=BoxContainer.new()
	layout.add_theme_constant_override("separation",10)
	add_child(layout)
	var left:=panel(layout,248,.88)
	heading(left,"اكتشافات  /  DISCOVERIES")
	query=LineEdit.new()
	query.placeholder_text="Search / ابحث…"
	query.clear_button_enabled=true
	query.custom_minimum_size.y=36
	left.add_child(query)
	var counts:Dictionary={"all":catalog.entries.size()}
	for entry:Dictionary in catalog.entries:
		var group:=group_of(entry)
		counts[group]=int(counts.get(group,0))+1
	var categories:=GridContainer.new()
	categories.columns=2
	categories.add_theme_constant_override("h_separation",4)
	categories.add_theme_constant_override("v_separation",4)
	left.add_child(categories)
	for item:Array in [["all","All"],["minerals","Minerals"],["plants","Plants"],["tools","Tools"],["nature","Nature"],["inventions","Inventions"]]:
		var key:String=item[0]
		var button:=action(categories,"%s · %d"%[item[1],int(counts.get(key,0))],key=="all")
		button.add_theme_font_size_override("font_size",12)
		button.pressed.connect(choose_group.bind(key))
		category_buttons[key]=button
	era_picker=OptionButton.new()
	era_picker.add_item("All eras")
	era_picker.set_item_metadata(0,-1)
	for era:int in range(17):
		era_picker.add_item(str(catalog.eras.get(era,"Era %d"%era)))
		era_picker.set_item_metadata(era+1,era)
	era_picker.clip_text=true
	left.add_child(era_picker)
	mode_picker=OptionButton.new()
	for option:Array in [["All entries","all"],["Natural","natural"],["Inventions","invention"],["Linked to game","linked"],["Owned exact links","owned"]]:
		mode_picker.add_item(option[0])
		mode_picker.set_item_metadata(mode_picker.item_count-1,option[1])
	left.add_child(mode_picker)
	counter=label(left,"",12,Look.MUTED)
	results=ItemList.new()
	results.custom_minimum_size.y=228
	results.size_flags_vertical=Control.SIZE_EXPAND_FILL
	results.fixed_icon_size=Vector2i(34,34)
	results.add_theme_font_size_override("font_size",15)
	results.add_theme_constant_override("v_separation",5)
	left.add_child(results)
	var nav:=HBoxContainer.new()
	left.add_child(nav)
	previous=action(nav,"‹ Previous")
	following=action(nav,"Next ›")
	var middle:=panel(layout,270,1.65)
	heading(middle,"العينة  /  SPECIMEN")
	detail=label(middle,"",25,GOLD)
	status_text=label(middle,"",15,Look.MINT)
	var showcase:=PanelContainer.new()
	showcase.add_theme_stylebox_override("panel",Look.panel(PANEL,BORDER,4,10))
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
	var rotate_left:=action(rotate_row,"‹ Rotate")
	var rotate_right:=action(rotate_row,"Rotate ›")
	rotate_left.pressed.connect(func()->void:model.rotate_by(-25.0))
	rotate_right.pressed.connect(func()->void:model.rotate_by(25.0))
	rotate_row.hide()
	visual_note=label(middle,"",12,Look.MUTED)
	heading(middle,"التقدم  /  PROGRESSION")
	progression=label(middle,"",15)
	var right:=panel(layout,258,1.0)
	heading(right,"الموقع  /  FIELD GUIDANCE")
	map_preview=MapPreview.new()
	right.add_child(map_preview)
	map_preview.configure(state,here)
	label(right,"Local height survey • teal: your position • gold: candidate",12,Look.MUTED)
	locator=label(right,"",15)
	scan_button=action(right,"Find nearby deposit",true)
	track_button=action(right,"Track candidate on map",true)
	scan_button.pressed.connect(scan_deposit)
	track_button.pressed.connect(track)
	label(right,"A candidate is not a guaranteed safe route. Unimplemented entries have no live location.",12,Look.MUTED)
	query.text_changed.connect(func(_value:String)->void:refresh(true))
	era_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	mode_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	previous.pressed.connect(func()->void:page-=1;refresh(false))
	following.pressed.connect(func()->void:page+=1;refresh(false))
	results.item_selected.connect(inspect)
	resized.connect(adapt)
	refresh(true)
	adapt.call_deferred()

func adapt()->void:
	if not is_instance_valid(layout):return
	layout.vertical=size.x<920.0
	preview.custom_minimum_size.y=150 if get_viewport_rect().size.y<800 else 230
	model.custom_minimum_size.y=preview.custom_minimum_size.y

func choose_group(key:String)->void:
	category=key
	for k:String in category_buttons:Look.button_style(category_buttons[k],k==key)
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
		var mark:="◈" if item.status=="runtime_link" else ("◇" if item.status=="related_runtime" else "·")
		results.add_item("%s  %s"%[mark,item.title],Guide.texture(item))
	if visible_rows.is_empty():
		detail.text="No matching entries."
		selected={}
		preview.texture=null
		preview.show()
		model.hide()
		rotate_row.hide()
		visual_note.text=""
		locator.text=""
		progression.text=""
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

func set_target(at:Variant)->void:
	target=at
	map_preview.set_target(at)
	track_button.visible=at is Vector2

func inspect(index:int)->void:
	if index<0 or index>=visible_rows.size():return
	var item:Dictionary=visible_rows[index]
	var link:Dictionary=item.get("link",{})
	selected=item
	preview.texture=Guide.texture(item)
	var linked_id:String=str(link.get("id",""))
	var show_model:=Specimen.supports(linked_id)
	preview.visible=not show_model
	rotate_row.visible=show_model
	model.show_item(linked_id)
	visual_note.text=Guide.visual_label(item)
	if show_model:visual_note.text="Interactive procedural specimen • illustrative, not a geological assay" if item.status=="runtime_link" else "Related procedural specimen • exact entry pending"
	detail.text=str(item.title)
	status_text.text="%s\n%s"%[item.era_label,catalog.status(item,state)]
	if not link.is_empty():status_text.text+=" · %s"%link.label
	locator.text=Guide.describe(item,state,starter,here)
	progression.text=recipe_copy(item)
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
