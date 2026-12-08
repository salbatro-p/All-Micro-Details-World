extends SceneTree
const Rig=preload("res://fauna_atlas/extended_creature.gd")
const Atlas=preload("res://fauna_atlas/atlas.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
func _initialize() -> void:
	var a:=Atlas.new()
	var profiles: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://fauna_atlas/art_profiles.json"))
	var errors: Array[String]=[]
	if profiles.size()!=291: errors.append("profile count")
	for id: String in profiles:
		if not a.species.has(id) or a.can_spawn(id,1,"africa","savanna",true): errors.append("gate "+id)
		for stage: int in range(4):
			var rig:=Rig.new()
			rig.setup(profiles[id],stage)
			for action: String in ["idle","walk","run","alert","feed","swim","fly"]:
				rig.animate(.016,action)
			if not is_instance_valid(rig.core) or rig.core.get_child_count()==0: errors.append("empty rig "+id)
			var bounds: AABB=Bounds.measure(rig)
			if not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.length()<=0.0: errors.append("bounds "+id)
			rig.free()
	print("FAUNA_STUDIO errors=",errors)
	quit(0 if errors.is_empty() else 1)
