extends VBoxContainer
const Catalog=preload("res://discovery/catalog.gd")
const Guide=preload("res://discovery/field_guide.gd")
const Look=preload("res://presentation/palette.gd")
const PAGE_SIZE:=20
var catalog:=Catalog.new()
var state:RefCounted
var query:LineEdit
var era_picker:OptionButton
var starter:Array=[]
var here:=Vector3.ZERO
var preview:TextureRect
var visual_note:Label
var locator:Label
var scan_button:Button
var selected:Dictionary={}
var mode_picker:OptionButton
var results:ItemList
var counter:Label
var detail:Label
var previous:Button
var following:Button
var page:=0
var found:Array[Dictionary]=[]
var visible_rows:Array[Dictionary]=[]

func line(text:String,sz:int=15)->Label:
	var label:=Look.label(self,text,sz,Look.PAPER)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return label

func setup(source:RefCounted,sites:Array=[],position:Vector3=Vector3.ZERO)->void:
	state=source
	starter=sites
	here=position
	add_theme_constant_override("separation",8)
	line("%d discoveries & inventions · %d eras"%[catalog.entries.size(),catalog.eras.size()],16)
	line("Reference entries are not automatically discovered or granted. Linked entries use your real expedition stock.",14)
	query=LineEdit.new()
	query.placeholder_text="Search materials, plants & inventions…"
	query.clear_button_enabled=true
	query.custom_minimum_size.y=40
	add_child(query)
	var filters:=HBoxContainer.new()
	add_child(filters)
	era_picker=OptionButton.new()
	era_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	era_picker.add_item("All eras")
	era_picker.set_item_metadata(0,-1)
	for era:int in range(17):
		era_picker.add_item(str(catalog.eras.get(era,"Era %d"%era)))
		era_picker.set_item_metadata(era+1,era)
	filters.add_child(era_picker)
	mode_picker=OptionButton.new()
	mode_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for option:Array in [["All entries","all"],["Natural","natural"],["Inventions","invention"],["Linked to game","linked"],["Owned exact links","owned"]]:
		mode_picker.add_item(option[0])
		mode_picker.set_item_metadata(mode_picker.item_count-1,option[1])
	filters.add_child(mode_picker)
	counter=line("",14)
	results=ItemList.new()
	results.custom_minimum_size.y=224
	results.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	results.add_theme_font_size_override("font_size",16)
	results.add_theme_constant_override("v_separation",5)
	results.fixed_icon_size=Vector2i(32,32)
	add_child(results)
	var nav:=HBoxContainer.new()
	add_child(nav)
	previous=Button.new()
	previous.text="‹ Previous"
	following=Button.new()
	following.text="Next ›"
	for control:Button in [previous,following]:
		control.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		Look.button_style(control)
		nav.add_child(control)
	var card:=HBoxContainer.new()
	add_child(card)
	preview=TextureRect.new()
	preview.custom_minimum_size=Vector2(92,92)
	preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card.add_child(preview)
	var notes:=VBoxContainer.new()
	notes.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	card.add_child(notes)
	visual_note=Look.label(notes,"",12,Look.MUTED)
	visual_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail=Look.label(notes,"",15,Look.PAPER)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	locator=Look.label(notes,"",14,Look.MINT)
	locator.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	scan_button=Button.new()
	scan_button.text="Find nearby deposit"
	Look.button_style(scan_button)
	add_child(scan_button)
	scan_button.pressed.connect(scan_deposit)
	query.text_changed.connect(func(_value:String)->void:refresh(true))
	era_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	mode_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	previous.pressed.connect(func()->void:page-=1;refresh(false))
	following.pressed.connect(func()->void:page+=1;refresh(false))
	results.item_selected.connect(inspect)
	refresh(true)

func refresh(reset:bool)->void:
	if reset:page=0
	found=catalog.matching(query.text,int(era_picker.get_item_metadata(era_picker.selected)),str(mode_picker.get_item_metadata(mode_picker.selected)),state)
	var pages:=maxi(1,ceili(float(found.size())/PAGE_SIZE))
	page=clampi(page,0,pages-1)
	previous.disabled=page==0
	following.disabled=page>=pages-1
	counter.text="%d / %d entries · Page %d / %d"%[found.size(),catalog.entries.size(),page+1,pages]
	results.clear()
	visible_rows.clear()
	for i:int in range(page*PAGE_SIZE,mini(found.size(),(page+1)*PAGE_SIZE)):
		var item:Dictionary=found[i]
		visible_rows.append(item)
		results.add_item("%s   |   %s"%[item.title,catalog.status(item,state)],Guide.texture(item))
	if visible_rows.is_empty():
		detail.text="No matching entries."
		selected={}
		preview.texture=null
		visual_note.text=""
		locator.text=""
		scan_button.hide()
	else:
		results.select(0)
		inspect(0)

func inspect(index:int)->void:
	if index<0 or index>=visible_rows.size():return
	var item:Dictionary=visible_rows[index]
	var link:Dictionary=item.get("link",{})
	selected=item
	preview.texture=Guide.texture(item)
	visual_note.text=Guide.visual_label(item)
	var copy:="%s\n%s  |  %s\n%s"%[item.title,item.era_label,item.kind,catalog.status(item,state)]
	if not link.is_empty():copy+="\nGame item: %s · %d in stock / built"%[link.label,catalog.owned(item,state)]
	detail.text=copy
	locator.text=Guide.describe(item,state,starter,here)
	scan_button.visible=Guide.can_scan(item,state)

func scan_deposit()->void:
	if selected.is_empty():return
	var result:=Guide.nearby_deposit(selected,state,here)
	locator.text=Guide.describe(selected,state,starter,here)
	if result.is_empty():
		locator.text+="\nNo matching solid sample found within the sampled 64 m search radius. Explore another mountain."
	else:
		var p:Vector3i=result.position
		locator.text+="\nSurvey candidate: X %d / Y %d / Z %d · %.1f m below the local surface. Not a guaranteed accessible deposit."%[p.x,p.y,p.z,float(result.depth)]
