extends SceneTree
## Actual Chapter I scene with normal chunk streaming, QA-only relocations.
## Not a player journey, not a 256-species or art-quality proof.
const Land=preload("res://frontier/world_landforms.gd")
const Hydro=preload("res://frontier/water_geography.gd")
var failures:Array[String]=[]
var observations:Array[Dictionary]=[]
func _initialize()->void:
	call_deferred("run")
func check(ok:bool,reason:String)->void:
	if not ok:failures.append(reason)
func run()->void:
	if not "--qa-fresh" in OS.get_cmdline_user_args() or not "--p05-catalog-stream" in OS.get_cmdline_user_args():
		printerr("Required isolated QA launch flags missing")
		quit(2)
		return
	var scene:=load("res://main.tscn") as PackedScene
	if scene==null:
		quit(1)
		return
	var game:=scene.instantiate() as Node3D
	root.add_child(game)
	await process_frame
	if not is_instance_valid(game.get("wildlife_stream")) or not is_instance_valid(game.get("player")):
		printerr("Chapter I did not initialize its wildlife or player")
		quit(1)
		return
	var samples:Array[Dictionary]=[]
	# Find a dry, gently sloped point on the actual starter terrain, beyond opening.
	for z:int in range(-270,271,16):
		if not samples.is_empty():break
		for x:int in range(-270,271,16):
			if Vector2(x,z).length()<120.0:continue
			var y:float=game.ground(x,z)
			if y<Land.SEA+.5 or y>20.0:continue
			if absf(game.ground(x+2,z)-y)>.5 or absf(game.ground(x,z+2)-y)>.5:continue
			samples.append({"label":"starter-land","at":Vector3(x,y+.25,z)})
			break
	var lake:Array=Hydro.LAKES[0]
	samples.append({"label":"freshwater","at":Vector3(float(lake[1]),Land.SEA-.65,float(lake[2]))})
	samples.append({"label":"deep-marine","at":Vector3(14000,Land.SEA-.65,0)})
	for sample:Dictionary in samples:
		var at:Vector3=sample.at
		game.state.world().position=[at.x,at.y,at.z]
		game.state.breath=100
		game.state.health=100
		game.state.food=100
		game.state.water=100
		game.load_world()
		await process_frame
		var before:=Time.get_ticks_msec()
		for frame:int in range(480):
			await physics_frame
			if not is_instance_valid(game.wildlife_stream):break
			if game.wildlife_stream.seen_species.size()>0 and game.chunks.size()>=9:break
		var metrics:Dictionary=game.wildlife_stream.metrics() if is_instance_valid(game.wildlife_stream) else {}
		var ids:Array=game.wildlife_stream.seen_species.keys() if is_instance_valid(game.wildlife_stream) else []
		var row:Dictionary={"site":sample.label,"at_m":[at.x,at.y,at.z],"chunks":game.chunks.size(),"visible_initialized_species":ids,"metrics":metrics,"elapsed_wall_ms":Time.get_ticks_msec()-before}
		observations.append(row)
		print("CHAPTER_WILDLIFE_SITE ",JSON.stringify(row))
		check(not ids.is_empty(),"no visible initialized wildlife at "+str(sample.label))
	check(samples.size()==3,"three geographic smoke sites")
	var f:=FileAccess.open("res://qa-reports/chapter-wildlife.json",FileAccess.WRITE)
	if f!=null:f.store_string(JSON.stringify({"scope":"actual Chapter I, isolated QA relocations, no normal save","observations":observations,"failures":failures},"\t"))
	else:failures.append("report write failed")
	print("CHAPTER_WILDLIFE_SUMMARY ",JSON.stringify({"sites":observations.size(),"failures":failures}))
	game.queue_free()
	await process_frame
	quit(0 if failures.is_empty() else 1)
