extends VBoxContainer
const Catalog=preload("res://discovery/catalog.gd")
const Look=preload("res://presentation/palette.gd")
const PAGE_SIZE:=20
var catalog:=Catalog.new()
var state:RefCounted
var query:LineEdit
var era_picker:OptionButton
var volume_picker:OptionButton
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

func setup(source:RefCounted)->void:
	state=source
	add_theme_constant_override("separation",8)
	line("%d entries · %d volumes · %d eras | Arabic source titles"%[catalog.entries.size(),catalog.volumes.size(),catalog.eras.size()],16)
	line("Reference entries are not automatically discovered or granted. Linked entries use your real expedition stock.",14)
	query=LineEdit.new()
	query.placeholder_text="Search Arabic, English or ID (P2-21)…"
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
	volume_picker=OptionButton.new()
	volume_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	volume_picker.add_item("All volumes")
	volume_picker.set_item_metadata(0,-1)
	for part:int in range(1,4):
		volume_picker.add_item("Part %d · %d"%[part,int(catalog.volumes.get(part,0))])
		volume_picker.set_item_metadata(volume_picker.item_count-1,part)
	filters.add_child(volume_picker)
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
	detail=line("",16)
	query.text_changed.connect(func(_value:String)->void:refresh(true))
	era_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	volume_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	mode_picker.item_selected.connect(func(_index:int)->void:refresh(true))
	previous.pressed.connect(func()->void:page-=1;refresh(false))
	following.pressed.connect(func()->void:page+=1;refresh(false))
	results.item_selected.connect(inspect)
	refresh(true)

func refresh(reset:bool)->void:
	if reset:page=0
	found=catalog.matching(query.text,int(era_picker.get_item_metadata(era_picker.selected)),str(mode_picker.get_item_metadata(mode_picker.selected)),state,int(volume_picker.get_item_metadata(volume_picker.selected)))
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
		results.add_item("%s  ·  %s   |   %s"%[item.id,item.title,catalog.status(item,state)])
	if visible_rows.is_empty():
		detail.text="No matching entries."
	else:
		results.select(0)
		inspect(0)

func inspect(index:int)->void:
	if index<0 or index>=visible_rows.size():return
	var item:Dictionary=visible_rows[index]
	var link:Dictionary=item.get("link",{})
	var copy:="%s — %s\n%s   |   %s\nSource class: %s   ·   Station: %s\n%s"%[item.id,item.title,item.era_label,item.kind,item.source_class,item.station,catalog.status(item,state)]
	if not link.is_empty():
		copy+="\nGame link: %s  ·  %d in stock / built\n%s"%[link.label,catalog.owned(item,state),link.route]
	else:
		copy+="\nDesign reference only. Acquisition, crafting and discovery are not yet implemented for this entry."
	detail.text=copy
