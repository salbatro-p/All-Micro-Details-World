extends SceneTree
const Studio=preload("res://presentation/discovery_studio_materials.gd")
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var failures:Array[String]=[]
	var seen:Dictionary={}
	var checked:=0
	for id:String in Studio.MINERALS.keys()+Studio.BOTANICAL.keys():
		var pair:=Studio.paint_for(id)
		if pair.size()!=2:
			failures.append(id+" missing map")
		else:
			for tex:Texture2D in pair:
				if tex.get_size()!=Vector2(4096,4096):failures.append(id+" wrong dimensions")
				if seen.has(tex.resource_path):failures.append(id+" duplicate path")
				seen[tex.resource_path]=true
				checked+=1
		pair.clear()
		Studio.release_paint_cache()
		await process_frame
	if checked!=54:failures.append("54 map count")
	print("DISCOVERY_4K checked=",checked," failures=",failures)
	quit(0 if failures.is_empty() else 1)
