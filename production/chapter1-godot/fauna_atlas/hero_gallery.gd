extends Node3D
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
var data: Dictionary
var actor: Node3D
var animator: AnimationPlayer
var camera:=Camera3D.new()
var choose:=OptionButton.new()
var clips:=OptionButton.new()
var status:=Label.new()
var center:=Vector3.ZERO
var distance:=3.0
var angle:=.8
func _ready() -> void:
	data={"assets":[]}
	for batch: int in range(1,14):
		var part: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://fauna_atlas/hero_assets/batch%02d/manifest.json"%batch))
		data.assets.append_array(part.assets)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#243943")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#b8d1db")
	env.environment.ambient_light_energy=.75
	add_child(env)
	for r: Array in [[Vector3(-40,-30,0),Color("#ffdcaa"),1.6],[Vector3(-25,150,0),Color("#a6c8e1"),.75]]:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=r[0]
		light.light_color=r[1]
		light.light_energy=r[2]
		light.shadow_enabled=true
		add_child(light)
	add_child(camera)
	camera.current=true
	var ui:=CanvasLayer.new()
	add_child(ui)
	var panel:=PanelContainer.new()
	panel.position=Vector2(18,18)
	ui.add_child(panel)
	var col:=VBoxContainer.new()
	panel.add_child(col)
	var title:=Label.new()
	title.text="WILDHAVEN / SKINNED FAUNA ASSETS"
	col.add_child(title)
	col.add_child(choose)
	col.add_child(clips)
	col.add_child(status)
	for d: Dictionary in data.assets: choose.add_item(str(d.id))
	choose.item_selected.connect(func(_i: int): rebuild())
	clips.item_selected.connect(func(_i: int): play_clip())
	rebuild()
func find_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer: return n
	for c: Node in n.get_children():
		var a:=find_player(c)
		if a!=null: return a
	return null
func rebuild() -> void:
	if is_instance_valid(actor):
		remove_child(actor)
		actor.queue_free()
	var d: Dictionary=data.assets[choose.selected]
	var packed: Resource=load(d.path)
	if not packed is PackedScene:
		status.text="Import unavailable: "+str(d.id)
		return
	actor=packed.instantiate()
	add_child(actor)
	var box:=Bounds.measure(actor)
	center=box.get_center()
	distance=maxf(.1,box.size.length()*1.6)
	camera.near=maxf(.001,distance*.006)
	camera.far=distance*20.0
	animator=find_player(actor)
	clips.clear()
	if animator!=null:
		for clip: StringName in animator.get_animation_list(): clips.add_item(str(clip))
	status.text="%s · candidate · chapter locked"%d.id
	play_clip()
func play_clip() -> void:
	if is_instance_valid(animator) and clips.item_count>0: animator.play(clips.get_item_text(clips.selected))
func _process(dt: float) -> void:
	angle+=dt*.16
	camera.position=center+Vector3(sin(angle)*distance,distance*.22,cos(angle)*distance)
	camera.look_at(center)
	if is_instance_valid(animator) and clips.item_count>0 and not animator.is_playing(): play_clip()
