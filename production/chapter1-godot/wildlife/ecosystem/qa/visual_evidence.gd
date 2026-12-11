extends SceneTree
## Native asset evidence, not an artistic approval or natural encounter screenshot.
const D=preload("res://wildlife/ecosystem/world_deployment.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Finish=preload("res://fauna_atlas/finish/finish.gd")
var rows:Array[Dictionary]=[]
var viewport:SubViewport
var stage:Node3D
var camera:Camera3D
const OUT="res://qa-reports/visual"
func _initialize()->void:
	call_deferred("run")
func setup()->void:
	viewport=SubViewport.new()
	viewport.size=Vector2i(480,360)
	viewport.own_world_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	stage=Node3D.new()
	viewport.add_child(stage)
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#263743")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#c7d6de")
	env.ambient_light_energy=.65
	world.environment=env
	stage.add_child(world)
	for light_data:Array in [[Vector3(-40,-35,0),Color("#ffe2bb"),1.6],[Vector3(-20,145,0),Color("#91c9ee"),1.0]]:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=light_data[0]
		light.light_color=light_data[1]
		light.light_energy=light_data[2]
		stage.add_child(light)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	stage.add_child(camera)
	camera.current=true
func snap(id:String,view:String,direction:Vector3,center:Vector3,span:float)->Dictionary:
	camera.size=span*1.38
	camera.near=maxf(.00001,span*.001)
	camera.far=maxf(10.0,span*12.0)
	camera.position=center+direction.normalized()*span*2.5
	camera.look_at(center,Vector3.UP)
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=viewport.get_texture().get_image()
	if im==null or im.is_empty():return {"ok":false,"view":view,"reason":"empty_frame"}
	var background:=im.get_pixel(0,0)
	var foreground:=0
	for y:int in range(0,im.get_height(),3):
		for x:int in range(0,im.get_width(),3):
			var c:=im.get_pixel(x,y)
			if absf(c.r-background.r)+absf(c.g-background.g)+absf(c.b-background.b)>.10:foreground+=1
	var path:=OUT+"/"+id+"-"+view+".png"
	var saved:=im.save_png(path)==OK
	return {"ok":saved and foreground>=30,"view":view,"path":path,"foreground_samples":foreground,"width":im.get_width(),"height":im.get_height()}
func run()->void:
	if DisplayServer.get_name()=="headless":
		printerr("Visual evidence needs an actual renderer")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	setup()
	var deployment:=D.new()
	var ids:Array=deployment.entries.keys()
	ids.sort()
	var failed:=0
	for id:String in ids:
		var row:Dictionary=deployment.entries[id]
		var path:=Hero.asset_path(id,str(row.asset))
		if not ResourceLoader.exists(path,"PackedScene"):path=str(row.asset)
		var result:Dictionary={"id":id,"asset":path,"status":"FAIL_CAPTURE","views":[],"art_approval":"NOT_REVIEWED"}
		var packed:=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
		if packed!=null:
			var actor:=packed.instantiate() as Node3D
			if actor!=null:
				stage.add_child(actor)
				var box:=Bounds.measure(actor)
				var span:=box.size.length()
				if box.size.is_finite() and span>.00001 and span<80.0:
					var anim:=Hero.find_animator(actor)
					var clips:Dictionary={}
					if anim!=null:
						Finish.prepare_motion(anim)
						for clip:StringName in anim.get_animation_list():clips[str(clip).get_file().to_lower()]=clip
						if clips.has("idle"):
							anim.play(clips["idle"])
							anim.seek(anim.get_animation(clips["idle"]).length*.35,true)
							anim.pause()
					result.views.append(await snap(id,"three-quarter",Vector3(1,.42,1),box.get_center(),span))
					var candidates:Array=["swim","cruise"] if row.medium=="water" else (["flight","fly","glide"] if row.medium=="air" else ["walk","run","crawl","slither","hop","climb"])
					if anim!=null:
						for name in candidates:
							if not clips.has(name):continue
							var clip:StringName=clips[name]
							anim.play(clip)
							anim.seek(anim.get_animation(clip).length*.5,true)
							anim.pause()
							result["motion_pose"]=str(clip)
							break
					result.views.append(await snap(id,"side",Vector3(1,.08,0),box.get_center(),span))
					if result.views[0].ok and result.views[1].ok:result.status="CAPTURED"
				actor.free()
		if result.status!="CAPTURED":failed+=1
		rows.append(result)
		print("VISUAL_CAPTURE ",JSON.stringify(result))
		await process_frame
	var file:=FileAccess.open(OUT+"/manifest.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"scope":"native studio captures, not game-world screenshots or artistic approval","expected":256,"processed":rows.size(),"captured":rows.size()-failed,"failed":failed,"species":rows},"\t"))
	print("VISUAL_CAPTURE_SUMMARY ",JSON.stringify({"expected":256,"processed":rows.size(),"captured":rows.size()-failed,"failed":failed}))
	quit(0 if rows.size()==256 and failed==0 and file!=null else 1)
