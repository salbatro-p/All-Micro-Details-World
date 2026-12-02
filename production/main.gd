extends Node3D
const Terrain=preload("res://terrain.gd")
const Player=preload("res://player.gd")
const Gameplay=preload("res://gameplay.gd")
const SAVE="user://native_candidate_v2.json"
var terrain
var player
var seed_value: int=42
var game
var loaded_game:Dictionary={}
var pending_brush:int=0
var book:PanelContainer
var recipes_menu:OptionButton
var entry_menu:OptionButton
var entry_label:RichTextLabel
var craft_status:Label
var inventory_label:Label
var fps_label:Label
var selected_recipe:String="camp"
var tick: int=0
var fraction: float=0
var hud:Label
var notice:Label
var paused:bool=false
var save_blocked:bool=false
var status:String="Native 3D candidate — placeholder art; no final release."
var desired_position:=Vector3.ZERO
var resumed:bool=false

func _ready() -> void:
	seed_value=int(randi() & 0x7fffffff)
	terrain=Terrain.new()
	add_child(terrain)
	terrain.configure(seed_value)
	load_state()
	game=Gameplay.new()
	add_child(game)
	if not game.configure(terrain,seed_value):
		push_error("Progression data missing or invalid")
		return
	if resumed:
		if not game.restore(loaded_game):
			save_blocked=true
			status="Gameplay checkpoint invalid. Existing save preserved."
	setup_environment()
	player=Player.new()
	add_child(player)
	player.position=desired_position if resumed else Vector3(0,terrain.ground(0,0)+2,0)
	terrain.update_stream(player.position)
	terrain.stream_step()
	setup_hud()
	setup_book()
	game.sync(player.position,tick,true)
	refresh()

func setup_environment() -> void:
	var env:=WorldEnvironment.new()
	var e:=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#708fa0")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("#a7b9b9")
	e.ambient_light_energy=.65
	e.fog_enabled=true
	e.fog_light_color=Color("#89a4aa")
	e.fog_density=.012
	env.environment=e
	add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-48,-35,0)
	sun.light_color=Color("#ffe5b3")
	sun.light_energy=1.3
	sun.shadow_enabled=true
	add_child(sun)
	var sea:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(600,600)
	sea.mesh=plane
	var water:=StandardMaterial3D.new()
	water.albedo_color=Color("#406d80")
	water.roughness=.32
	sea.material_override=water
	sea.position.y=-.12
	add_child(sea)

func setup_hud() -> void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var root:=Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud=Label.new()
	hud.position=Vector2(16,12)
	root.add_child(hud)
	notice=Label.new()
	notice.position=Vector2(16,88)
	root.add_child(notice)
	var cross:=Label.new()
	cross.text="+"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	root.add_child(cross)
	var top:=HBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	top.position=Vector2(get_viewport().get_visible_rect().size.x-300,12)
	root.add_child(top)
	button(top,"Save",save_state)
	button(top,"Pause",toggle_pause)
	button(top,"ASAG",toggle_book)
	var controls:=HBoxContainer.new()
	root.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	controls.position.y=get_viewport().get_visible_rect().size.y-65
	for pair in [["↑",Vector2(0,-1)],["↓",Vector2(0,1)],["←",Vector2(-1,0)],["→",Vector2(1,0)]]:
		var b:=Button.new()
		b.text=pair[0]
		b.custom_minimum_size=Vector2(56,48)
		controls.add_child(b)
		var axis:Vector2=pair[1]
		b.button_down.connect(func():player.touch_axis=axis)
		b.button_up.connect(func():player.touch_axis=Vector2.ZERO)
	button(controls,"Jump",func():player.jumping=true)
	button(controls,"Dig",func():brush(false))
	button(controls,"Fill",func():brush(true))
	button(controls,"Gather",gather)
	button(controls,"Eat",func():act("eat"))
	button(controls,"Drink",func():act("drink"))

func button(parent:Control,label:String,fn:Callable) -> void:
	var b:=Button.new()
	b.text=label
	b.custom_minimum_size=Vector2(60,48)
	parent.add_child(b)
	b.pressed.connect(fn)

func toggle_pause() -> void:
	if player==null: return
	if book!=null and book.visible:
		toggle_book()
		return
	if game.health<=0: return
	paused=not paused
	player.set_physics_process(not paused)
	player.touch_axis=Vector2.ZERO
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	status="Paused" if paused else "Resumed"
	refresh()

func _process(dt:float) -> void:
	if game==null or player==null or paused: return
	terrain.update_stream(player.position)
	terrain.stream_step()
	fraction+=minf(dt,.1)
	if fraction>=1.0:
		fraction-=1.0
		tick+=1
		game.step()
		if game.health<=0.0:
			status="Survival failed. Saved progress is retained; restart to load your checkpoint."
			paused=true
			player.set_physics_process(false)
		refresh()
	game.sync(player.position,tick)
	if player.position.y<Terrain.LOW-8 or absf(player.position.x)>999900.0 or absf(player.position.z)>999900.0:
		player.position=Vector3(0,terrain.ground(0,0)+2,0)
		player.velocity=Vector3.ZERO

func _unhandled_input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ESCAPE: toggle_pause()
			KEY_F5: save_state()
			KEY_G: brush(false)
			KEY_H: brush(true)
			KEY_E: gather()
			KEY_TAB: toggle_book()
			KEY_1: act("eat")
			KEY_2: act("drink")
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and not paused:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if Input.mouse_mode==Input.MOUSE_MODE_VISIBLE else Input.MOUSE_MODE_VISIBLE

func brush(fill:bool) -> void:
	if paused or game==null or game.health<=0: return
	pending_brush=2 if fill else 1

func _physics_process(_dt:float) -> void:
	if pending_brush==0: return
	var fill:bool=pending_brush==2
	pending_brush=0
	if paused or player==null: return
	var cam:Camera3D=player.camera
	var origin:Vector3=cam.global_position
	var target:Vector3=origin-cam.global_basis.z*16
	var query:=PhysicsRayQueryParameters3D.create(origin,target)
	query.exclude=[player.get_rid()]
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or player.position.distance_to(hit.position)>7.0:
		status="Aim at terrain within reach."
		refresh()
		return
	var point:Vector3=hit.position+hit.normal*(.6 if fill else -.6)
	if fill and point.distance_to(player.position)<3.3:
		status="Cannot fill through player."
		refresh()
		return
	for b in game.structures:
		if Vector2(point.x-b.x,point.z-b.z).length()<5.0:
			status="Protected construction foundation."
			refresh()
			return
	var result:Dictionary=terrain.edit(point,1.55,fill,game.amount("stone"))
	if result.ok:
		game.inventory["stone"]=result.stock
		status="Removed %s / added %s occupancy units" % [result.removed,result.added]
	else: status=result.reason
	refresh()

func refresh() -> void:
	if hud==null: return
	hud.text="WILDHAVEN / FIRST FIRE | Seed %s | Tick %s | FPS %s\nHealth %s / Food %s / Water %s | Stone %s\nWASD · E gather · Tab ASAG · G/H sculpt · F5 save" % [seed_value,tick,Engine.get_frames_per_second(),roundi(game.health),roundi(game.hunger),roundi(game.thirst),game.amount("stone")]
	var near:Dictionary=game.nearest(player.position)
	notice.text=status+("\nNearby: "+str(near.type) if not near.is_empty() else "")
	if book!=null and book.visible: refresh_book()

func save_state() -> void:
	if player==null or game==null: return
	if save_blocked:
		status="Existing save invalid; preserved. Rename it manually before a new save."
		refresh()
		return
	var payload:=JSON.stringify({"version":2,"seed":seed_value,"tick":tick,"position":[player.position.x,player.position.y,player.position.z],"deltas":terrain.serialize(),"gameplay":game.serialize()})
	var file:=FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
	if file==null:
		status="Save write failed."
		refresh()
		return
	file.store_string(payload)
	file.close()
	if FileAccess.get_file_as_string(SAVE+".tmp")!=payload:
		status="Save readback failed."
	else:
		var err:=DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE+".tmp"),ProjectSettings.globalize_path(SAVE))
		status="Saved." if err==OK else "Save replacement failed; temporary file retained."
	refresh()

func load_state() -> void:
	if not FileAccess.file_exists(SAVE): return
	save_blocked=true
	var data=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary or data.get("version")!=2: return
	for key in ["seed","tick"]:
		var value=data.get(key)
		if not (value is float or value is int) or not is_finite(float(value)) or float(value)!=floorf(float(value)): return
	if data.tick<0 or absf(float(data.seed))>4294967295: return
	var p=data.get("position")
	if not p is Array or p.size()!=3: return
	for v in p:
		if not (v is float or v is int) or not is_finite(float(v)) or absf(float(v))>1000000: return
	if not data.get("deltas") is Array or not data.get("gameplay") is Dictionary: return
	terrain.configure(int(data.seed))
	if not terrain.restore(data.deltas):
		terrain.configure(seed_value)
		return
	seed_value=int(data.seed)
	tick=int(data.tick)
	loaded_game=data.gameplay
	desired_position=Vector3(p[0],p[1],p[2])
	resumed=true
	save_blocked=false

func gather() -> void:
	if paused or game==null: return
	status=game.gather(player.position,tick)
	refresh()
func act(id:String) -> void:
	if game==null or game.health<=0: return
	match id:
		"eat": status=game.eat()
		"drink": status=game.drink()
		"supply": status=game.supply()
		"harvest": status=game.harvest()
		"quartz": status=game.verify_quartz()
	refresh()

func setup_book() -> void:
	var layer:=CanvasLayer.new()
	layer.layer=5
	add_child(layer)
	book=PanelContainer.new()
	layer.add_child(book)
	book.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	book.offset_left=-370
	book.offset_right=370
	book.offset_top=-310
	book.offset_bottom=310
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#162331")
	style.border_color=Color("#d5aa65")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left=18
	style.content_margin_right=18
	style.content_margin_top=14
	style.content_margin_bottom=14
	book.add_theme_stylebox_override("panel",style)
	var col:=VBoxContainer.new()
	col.add_theme_constant_override("separation",9)
	book.add_child(col)
	var title:=Label.new()
	title.text="ASAG  /  ALL SCIENCE & ARCHITECTURE GUIDE"
	title.add_theme_color_override("font_color",Color("#f1cf90"))
	title.add_theme_font_size_override("font_size",20)
	col.add_child(title)
	var intro:=Label.new()
	intro.text="The father's library · early native gameplay candidate"
	col.add_child(intro)
	inventory_label=Label.new()
	inventory_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	col.add_child(inventory_label)
	entry_menu=OptionButton.new()
	for e in game.data.catalog:
		entry_menu.add_item(e.category+" / "+e.name)
	col.add_child(entry_menu)
	entry_menu.item_selected.connect(func(_i):refresh_book())
	entry_label=RichTextLabel.new()
	entry_label.custom_minimum_size=Vector2(660,160)
	entry_label.bbcode_enabled=false
	col.add_child(entry_label)
	var line:=HBoxContainer.new()
	col.add_child(line)
	button(line,"Quartz observation",func():act("quartz"))
	button(line,"Supply farm",func():act("supply"))
	button(line,"Harvest",func():act("harvest"))
	recipes_menu=OptionButton.new()
	for r in game.data.recipes: recipes_menu.add_item(r.id.capitalize())
	col.add_child(recipes_menu)
	recipes_menu.item_selected.connect(func(i):selected_recipe=game.data.recipes[i].id; refresh_book())
	craft_status=Label.new()
	craft_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	col.add_child(craft_status)
	var actions:=HBoxContainer.new()
	col.add_child(actions)
	button(actions,"Craft / build",func():
		if game.health>0:
			status=game.craft(selected_recipe,player.position)
		refresh())
	button(actions,"Close / resume",toggle_book)
	book.hide()
func toggle_book() -> void:
	if book==null or game.health<=0: return
	book.visible=not book.visible
	paused=book.visible
	player.set_physics_process(not paused)
	player.touch_axis=Vector2.ZERO
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()
func refresh_book() -> void:
	var parts:=PackedStringArray()
	for k in game.inventory:
		if game.amount(k)>0: parts.append("%s %s"%[k,game.amount(k)])
	inventory_label.text="Inventory: "+(" · ".join(parts) if not parts.is_empty() else "Empty")
	var e:Dictionary=game.data.catalog[maxi(0,entry_menu.selected)]
	var unlocked:bool=e.gate==null or int(game.built.get(e.gate,0))>0
	entry_label.text=e.name+"\n"+e.summary+"\n"+(e.eng+"\n"+e.sci if unlocked else "Details locked — requires "+str(e.gate))+"\n"+str(e.ref)
	var r:Dictionary=game.recipe(selected_recipe)
	var need:=PackedStringArray()
	for k in r.need: need.append("%s %s"%[k,r.need[k]])
	var why:PackedStringArray=game.reasons(selected_recipe,player.position)
	craft_status.text="BOM: "+", ".join(need)+"\n"+("Ready" if why.is_empty() else "; ".join(why))+"\nFarm ready: "+str(game.farm.harvest)+" | "+status
