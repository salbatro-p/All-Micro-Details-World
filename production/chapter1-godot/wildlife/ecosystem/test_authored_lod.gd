extends SceneTree
const LOD=preload("res://wildlife/ecosystem/authored_lod.gd")
const Atlas=preload("res://fauna_atlas/atlas.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
var failures: Array[String]=[]
func check(ok: bool,label: String) -> void:
	if not ok: failures.append(label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	check(LOD.select_level(18.0,0)==0,"near")
	check(LOD.select_level(21.0,0)==1,"mid")
	check(LOD.select_level(18.0,1)==1,"hysteresis")
	check(LOD.select_level(37.0,1)==2,"far")
	check(LOD.select_level(34.0,2)==2,"far hysteresis")
	check(LOD.select_level(12.0,2)==0,"return near")
	var atlas:=Atlas.new()
	var verified:=0
	for id: String in atlas.species:
		var path:=str(atlas.species[id].art.get("hero_asset",""))
		if not ("/batch15/" in path or "/batch17/" in path or "/batch18/" in path or "/batch19/" in path or "/batch20/" in path or "/batch21/" in path or "/batch22/" in path or "/batch23/" in path or "/batch24/" in path or "/batch25/" in path or "/batch26/" in path or "/batch27/" in path or "/batch28/" in path or "/batch29/" in path or "/batch30/" in path or "/batch31/" in path or "/batch32/" in path or "/batch33/" in path or "/batch34/" in path or "/batch35/" in path or "/batch36/" in path or "/batch37/" in path or "/batch38/" in path or "/batch39/" in path): continue
		var packed:=ResourceLoader.load(path,"PackedScene") as PackedScene
		if packed==null:
			failures.append(id+": missing base")
			continue
		var actor:=packed.instantiate() as Node3D
		if actor==null:
			failures.append(id+": invalid scene")
			continue
		root.add_child(actor)
		var mesh:=LOD.first_mesh(actor)
		var animator:=Hero.find_animator(actor)
		var original: Mesh=mesh.mesh if mesh!=null else null
		if not LOD.setup_review(actor,path):
			failures.append(id+": authored LOD incompatible or missing")
		else:
			var data: Dictionary=actor.get_meta(LOD.METADATA)
			var original_skin: Skin=mesh.skin
			var original_skeleton:=mesh.skeleton
			LOD.tick(actor,actor.global_position+Vector3(25,0,0),.3)
			check(mesh.mesh==data.meshes[1],id+": middle swap")
			LOD.tick(actor,actor.global_position+Vector3(45,0,0),.3)
			check(mesh.mesh==data.meshes[2],id+": far swap")
			LOD.tick(actor,actor.global_position,.3)
			check(mesh.mesh==original,id+": restore original")
			check(mesh.skin==original_skin and mesh.skeleton==original_skeleton,id+": skin/skeleton retained")
			check(animator!=null and Hero.find_animator(actor)==animator,id+": animator retained")
			verified+=1
		actor.free()
		await process_frame
	check(verified==108,"batch15/17/18/19/20/21/22/23/24/25/26/27/28/29/30/31/32/33/34/35/36/37/38/39 compatible asset coverage")
	print("P05 authored LOD verified=",verified," failures=",failures)
	quit(1 if not failures.is_empty() else 0)
