extends Node3D
const Rig=preload("res://fauna_atlas/extended_creature.gd")
const Atlas=preload("res://fauna_atlas/atlas.gd")
const Art=preload("res://presentation/art.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
var profiles: Dictionary={}
var atlas:=Atlas.new()
var specimen: Node3D
var camera:=Camera3D.new()
var selection:=OptionButton.new()
var stage:=OptionButton.new()
var action:=OptionButton.new()
var label:=Label.new()
var ids: Array[String]=[]
var orbit:=0.65
var distance:=6.0
var target:=Vector3.UP
var dragging:=false
var quality:=OptionButton.new()
var floor_mesh: MeshInstance3D
var view_label:=Label.new()
func _ready() -> void:
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://fauna_atlas/art_profiles.json"))
	if not raw is Dictionary: return
	profiles=raw
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#172c35")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#b4ced3")
	env.environment.ambient_light_energy=.75
	add_child(env)
	for a: Array in [[Vector3(-35,-35,0),Color("#ffe2ba"),1.4],[Vector3(-25,145,0),Color("#9fc5d6"),.65]]:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=a[0]
		light.light_color=a[1]
		light.light_energy=a[2]
		light.shadow_enabled=true
		add_child(light)
	floor_mesh=Art.box(self,Vector3(0,-.12,0),Vector3(38,.22,38),"#566a62")
	add_child(camera)
	camera.current=true
	var layer:=CanvasLayer.new()
	add_child(layer)
	var panel:=PanelContainer.new()
	panel.position=Vector2(20,20)
	panel.custom_minimum_size.x=300
	layer.add_child(panel)
	var column:=VBoxContainer.new()
	panel.add_child(column)
	var title:=Label.new()
	title.text="WILDHAVEN / CREATURE STUDIO"
	title.add_theme_font_size_override("font_size",20)
	column.add_child(title)
	column.add_child(selection)
	for id: String in profiles:
		ids.append(id)
		selection.add_item(str(atlas.species[id].name.en))
	column.add_child(stage)
	for s: String in ["Newborn (design)","Juvenile (design)","Subadult (design)","Adult"]: stage.add_item(s)
	stage.select(3)
	column.add_child(quality)
	for s: String in ["Economy mesh","Standard mesh","High detail mesh"]: quality.add_item(s)
	quality.select(2)
	quality.item_selected.connect(func(_i: int): rebuild())
	column.add_child(action)
	for a: String in ["idle","walk","run","alert","feed","swim","fly"]: action.add_item(a)
	column.add_child(label)
	column.add_child(view_label)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x=280
	selection.item_selected.connect(func(_i: int): rebuild())
	stage.item_selected.connect(func(_i: int): rebuild())
	rebuild()
func rebuild() -> void:
	if is_instance_valid(specimen):
		remove_child(specimen)
		specimen.queue_free()
	var id: String=ids[selection.selected]
	var d: Dictionary=profiles[id]
	specimen=Rig.new()
	add_child(specimen)
	specimen.mesh_quality=quality.selected
	specimen.setup(d,stage.selected)
	var bounds: AABB=Bounds.measure(specimen)
	var extent: float=maxf(.0001,bounds.size.length())
	target=bounds.get_center()
	distance=extent*1.65
	floor_mesh.position=Vector3(target.x,bounds.position.y-extent*.018,target.z)
	floor_mesh.scale=Vector3(extent*6.0,extent*.032,extent*6.0)
	camera.near=maxf(.000001,distance*.004)
	camera.far=maxf(.01,distance*14.0)
	view_label.text="Art scale · %s"%quality.get_item_text(quality.selected)
	label.text="%s\n%s\n%s\nPreview only · locked from Chapter I\nDrag right mouse to orbit · wheel to zoom"%[atlas.species[id].name.ar,atlas.species[id].taxon,d.kind]
func _process(dt: float) -> void:
	if not is_instance_valid(specimen): return
	specimen.animate(dt,action.get_item_text(action.selected))
	camera.position=target+Vector3(sin(orbit)*distance,distance*.29,cos(orbit)*distance)
	camera.look_at(target)
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT: dragging=event.pressed
		if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP: distance=maxf(camera.near*8.0,distance*.9)
		if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN: distance=minf(camera.far*.75,distance*1.1)
	elif event is InputEventMouseMotion and dragging: orbit-=event.relative.x*.008
