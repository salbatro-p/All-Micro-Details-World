extends RefCounted
const SHADER=preload("res://fauna_atlas/finish/painterly.gdshader")
const PROFILE_PATH="res://fauna_atlas/finish/profiles.json"
const MAP_ROOT="res://fauna_atlas/finish/maps/"
const LOOP_NAMES=["idle","walk","run","swim","fly","glide","cruise","climb","hop"]
static var _profiles: Dictionary={}
static var _textures: Dictionary={}
static func profile(id: String) -> Dictionary:
	if _profiles.is_empty():
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROFILE_PATH))
		if parsed is Dictionary: _profiles=parsed.get("profiles",{})
	return _profiles.get(id,{})
static func texture_for(family: String) -> Texture2D:
	if _textures.has(family): return _textures[family]
	var source: Texture2D=load(MAP_ROOT+family+".png") as Texture2D
	if source==null: return null
	var image: Image=source.get_image()
	if image==null or image.is_empty(): return null
	if image.is_compressed() and image.decompress()!=OK: return null
	if not image.has_mipmaps(): image.generate_mipmaps()
	var texture:=ImageTexture.create_from_image(image)
	_textures[family]=texture
	return texture
static func material_for(p: Dictionary) -> ShaderMaterial:
	if p.is_empty(): return null
	var tex:=texture_for(str(p.family))
	if tex==null: return null
	var mat:=ShaderMaterial.new()
	mat.shader=SHADER
	mat.set_shader_parameter("packed_detail",tex)
	mat.set_shader_parameter("repeats",Vector2(float(p.repeat[0]),float(p.repeat[1])))
	mat.set_shader_parameter("phase",Vector2(float(p.phase[0]),float(p.phase[1])))
	mat.set_shader_parameter("base_roughness",float(p.roughness))
	mat.set_shader_parameter("relief",float(p.relief))
	mat.set_shader_parameter("detail_strength",float(p.detail))
	mat.set_shader_parameter("surface_specular",0.46 if p.family=="aquatic_skin" else 0.30)
	return mat
static func apply(actor: Node, id: String, enabled: bool=true, lod_multiplier: float=1.0) -> int:
	var p:=profile(id)
	if p.is_empty(): return 0
	var mat:=material_for(p) if enabled else null
	if enabled and mat==null: return 0
	var count:=0
	var stack: Array[Node]=[actor]
	while not stack.is_empty():
		var node: Node=stack.pop_back()
		if node is MeshInstance3D:
			var mesh_node:=node as MeshInstance3D
			if mesh_node.mesh!=null:
				if not mesh_node.has_meta("wh_original_override"):
					mesh_node.set_meta("wh_original_override",mesh_node.material_override if mesh_node.material_override!=null else false)
				var original: Variant=mesh_node.get_meta("wh_original_override")
				mesh_node.material_override=mat if enabled else (original as Material if original is Material else null)
				mesh_node.lod_bias=clampf(float(p.lod_bias)*lod_multiplier,0.01,8.0)
				count+=1
		for child: Node in node.get_children(): stack.append(child)
	return count
static func prepare_motion(player: AnimationPlayer) -> int:
	var count:=0
	for lib_name: StringName in player.get_animation_library_list():
		var source: AnimationLibrary=player.get_animation_library(lib_name)
		var local:=AnimationLibrary.new()
		for clip_name: StringName in source.get_animation_list():
			var clip: Animation=source.get_animation(clip_name).duplicate(true) as Animation
			var kind:=str(clip_name).to_lower()
			if kind in LOOP_NAMES:
				clip.loop_mode=Animation.LOOP_LINEAR
				for track: int in range(clip.get_track_count()):
					if clip.track_get_type(track)!=Animation.TYPE_ROTATION_3D: continue
					var keys:=clip.track_get_key_count(track)
					if keys<3 or clip.length<=0.0: continue
					var first: Quaternion=clip.track_get_key_value(track,0)
					var last: Quaternion=clip.track_get_key_value(track,keys-1)
					if absf(clip.track_get_key_time(track,0))>0.001 or absf(clip.track_get_key_time(track,keys-1)-clip.length)>0.001: continue
					if first.angle_to(last)>0.01:
						for key: int in range(1,keys):
							var time:=clip.track_get_key_time(track,key)
							var weight:=smoothstep(clip.length*0.82,clip.length,time)
							if weight<=0.0: continue
							var q: Quaternion=clip.track_get_key_value(track,key)
							clip.track_set_key_value(track,key,q.slerp(first,weight).normalized())
			elif kind!="reset":
				clip.loop_mode=Animation.LOOP_NONE
			if local.add_animation(clip_name,clip)!=OK: return count
			if kind!="reset": count+=1
		player.remove_animation_library(lib_name)
		player.add_animation_library(lib_name,local)
	return count
static func play(player: AnimationPlayer, clip: StringName, id: String) -> void:
	if not player.has_animation(clip): return
	var p:=profile(id)
	var kind:=str(clip).get_file().to_lower()
	var pace:=float(p.get("pace",1.0)) if kind in ["walk","run","swim","fly","hop","climb"] else 1.0
	player.play(clip,0.15 if player.is_playing() else 0.0,pace)
