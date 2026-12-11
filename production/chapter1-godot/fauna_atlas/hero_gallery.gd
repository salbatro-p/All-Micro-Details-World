extends Node3D
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Finish=preload("res://fauna_atlas/finish/finish.gd")
const LOD=preload("res://fauna_atlas/finish/lod_build.gd")
var use_finish:=true
var lod_multiplier:=1.0
var current_id: String=""
var finish_button:=CheckButton.new()
var lod_choice:=OptionButton.new()
var lod_status:=Label.new()
var baked_choice:=OptionButton.new()
var selected_lod:=0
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
	for batch: int in range(1,100):
		if not FileAccess.file_exists("res://fauna_atlas/hero_assets/batch%02d/manifest.json"%batch): break
		var part: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://fauna_atlas/hero_assets/batch%02d/manifest.json"%batch))
		if part.has("assets"):
			data.assets.append_array(part.assets)
		else:
			for entry: Dictionary in part.get("species", []):
				var levels: Array=entry.get("levels", [])
				if levels.is_empty(): continue
				var lods: Array=[]
				for i: int in range(levels.size()):
					var l: Dictionary=levels[i]
					lods.append({"level":i,"path":"res://fauna_atlas/hero_assets/batch%02d/%s"%[batch,str(l.filename)],"triangles":int(l.triangles)})
				data.assets.append({"id":entry.id,"path":lods[0].path,"lods":lods})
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
	finish_button.text="Painterly finish / original"
	finish_button.button_pressed=true
	col.add_child(finish_button)
	finish_button.toggled.connect(func(value: bool):
		use_finish=value
		refresh_finish()
	)
	lod_choice.add_item("LOD · Balanced")
	lod_choice.add_item("LOD · Near detail")
	lod_choice.add_item("LOD · Early simplification")
	col.add_child(lod_choice)
	for i: int in range(3): baked_choice.add_item("Authored LOD %d"%i)
	col.add_child(baked_choice)
	baked_choice.item_selected.connect(func(i: int):
		selected_lod=i
		rebuild()
	)
	lod_choice.item_selected.connect(func(i: int):
		lod_multiplier=[1.0,4.0,0.25][i]
		refresh_finish()
	)
	var bake:=Button.new()
	bake.text="Generate and preview native LODs"
	bake.pressed.connect(_bake_lod_preview)
	col.add_child(bake)
	col.add_child(lod_status)
	col.add_child(status)
	for d: Dictionary in data.assets: choose.add_item(str(d.id))
	choose.item_selected.connect(func(_i: int):
		selected_lod=0
		baked_choice.select(0)
		rebuild()
	)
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
	if choose.selected<0 or choose.selected>=data.assets.size(): return
	var d: Dictionary=data.assets[choose.selected]
	current_id=str(d.id)
	lod_status.text="Imported LODs · generation unverified"
	var paths: Array=d.get("lods",[])
	baked_choice.disabled=paths.is_empty()
	var asset_path:=str(d.path)
	if selected_lod<paths.size():
		asset_path=str(paths[selected_lod].path)
		lod_status.text="Authored LOD %d · %d triangles"%[selected_lod,paths[selected_lod].triangles]
	var packed: Resource=load(asset_path)
	if not packed is PackedScene:
		status.text="Import unavailable: "+str(d.id)
		return
	actor=packed.instantiate()
	add_child(actor)
	refresh_finish()
	var box:=Bounds.measure(actor)
	center=box.get_center()
	distance=maxf(.1,box.size.length()*1.6)
	camera.near=maxf(.001,distance*.006)
	camera.far=distance*20.0
	animator=find_player(actor)
	clips.clear()
	if animator!=null:
		Finish.prepare_motion(animator)
		for clip: StringName in animator.get_animation_list():
			if str(clip).to_lower()!="reset": clips.add_item(str(clip))
		animator.animation_finished.connect(_return_to_idle)
	refresh_finish()
	play_clip()
func refresh_finish() -> void:
	if not is_instance_valid(actor): return
	var count:=Finish.apply(actor,current_id,use_finish,lod_multiplier)
	status.text="%s · %s · %d meshes · NOT VERIFIED"%[current_id,"painterly" if use_finish else "original",count]
func _bake_lod_preview() -> void:
	if not is_instance_valid(actor): return
	var result:=LOD.apply_preview(actor)
	lod_status.text=str(result)
	refresh_finish()
func play_clip() -> void:
	if is_instance_valid(animator) and clips.item_count>0: Finish.play(animator,StringName(clips.get_item_text(clips.selected)),current_id)
func _return_to_idle(_name: StringName) -> void:
	if not is_instance_valid(animator): return
	for i: int in range(clips.item_count):
		if clips.get_item_text(i).to_lower()=="idle":
			clips.select(i)
			play_clip()
			return
func _process(dt: float) -> void:
	angle+=dt*.16
	camera.position=center+Vector3(sin(angle)*distance,distance*.22,cos(angle)*distance)
	camera.look_at(center)
