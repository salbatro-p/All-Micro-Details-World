extends Node3D
const Terrain=preload("res://terrain.gd")
const Player=preload("res://player.gd")
const SAVE="user://native_candidate_v1.json"
var terrain
var player
var seed_value: int=42
var stone: int=0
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
	setup_environment()
	player=Player.new()
	add_child(player)
	player.position=desired_position if resumed else Vector3(0,terrain.ground(0,0)+2,0)
	terrain.update_stream(player.position)
	terrain.stream_step()
	setup_hud()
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
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	hud=Label.new()
	hud.position=Vector2(16,12)
	root.add_child(hud)
	notice=Label.new()
	notice.position=Vector2(16,65)
	root.add_child(notice)
	var cross:=Label.new()
	cross.text="+"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	root.add_child(cross)
	var top:=HBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	top.position=Vector2(get_viewport().get_visible_rect().size.x-250,12)
	root.add_child(top)
	button(top,"Save",save_state)
	button(top,"Pause",toggle_pause)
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

func button(parent:Control,label:String,fn:Callable) -> void:
	var b:=Button.new()
	b.text=label
	b.custom_minimum_size=Vector2(60,48)
	parent.add_child(b)
	b.pressed.connect(fn)

func toggle_pause() -> void:
	paused=not paused
	player.set_physics_process(not paused)
	player.touch_axis=Vector2.ZERO
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	status="Paused" if paused else "Resumed"
	refresh()

func _process(dt:float) -> void:
	if paused: return
	terrain.update_stream(player.position)
	terrain.stream_step()
	fraction+=minf(dt,.1)
	if fraction>=1.0:
		fraction-=1.0
		tick+=1
		refresh()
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
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and not paused:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if Input.mouse_mode==Input.MOUSE_MODE_VISIBLE else Input.MOUSE_MODE_VISIBLE

func brush(fill:bool) -> void:
	if paused: return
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
	if fill and point.distance_to(player.position)<2.8:
		status="Cannot fill through player."
		refresh()
		return
	var result:Dictionary=terrain.edit(point,1.55,fill,stone)
	if result.ok:
		stone=result.stock
		status="Removed %s / added %s occupancy units" % [result.removed,result.added]
	else: status=result.reason
	refresh()

func refresh() -> void:
	if hud==null: return
	hud.text="WILDHAVEN | Native candidate | Seed %s | Tick %s | Stone %s\nWASD • Space • right-click orbit • G/H sculpt • F5 save • Esc pause" % [seed_value,tick,stone]
	notice.text=status

func save_state() -> void:
	if save_blocked:
		status="Existing save invalid; preserved. Rename it manually before a new save."
		refresh()
		return
	var payload:=JSON.stringify({"version":1,"seed":seed_value,"tick":tick,"stone":stone,"position":[player.position.x,player.position.y,player.position.z],"deltas":terrain.serialize()})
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
	if not data is Dictionary or data.get("version")!=1: return
	for key in ["seed","tick","stone"]:
		var value=data.get(key)
		if not (value is float or value is int) or not is_finite(float(value)) or float(value)!=floorf(float(value)): return
	if data.tick<0 or data.stone<0 or absf(float(data.seed))>4294967295: return
	var p=data.get("position")
	if not p is Array or p.size()!=3: return
	for v in p:
		if not (v is float or v is int) or not is_finite(float(v)) or absf(float(v))>1000000: return
	if not data.get("deltas") is Array: return
	terrain.configure(int(data.seed))
	if not terrain.restore(data.deltas):
		terrain.configure(seed_value)
		return
	seed_value=int(data.seed)
	tick=int(data.tick)
	stone=int(data.stone)
	desired_position=Vector3(p[0],p[1],p[2])
	resumed=true
	save_blocked=false
