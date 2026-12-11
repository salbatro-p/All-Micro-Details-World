extends Node3D
## P05 derivative asset review adapter. Campaign physics, original rig and save remain unchanged.
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Finish=preload("res://fauna_atlas/finish/finish.gd")
const BOAR="res://wildlife/ecosystem/art/sus_scrofa_p05_v02.glb"
const DEER="res://wildlife/ecosystem/art/capreolus_capreolus_p05_v02.glb"
const REQUIRED=["idle","walk","run","alert","feed","warn","recover","drink","flee","charge"]
var visual: Node3D
var animator: AnimationPlayer
var clips: Dictionary={}
var active_clip: StringName=&""
var species_id: String=""
var scale_factor:=1.0

static func asset_path(id: String,fallback: String="") -> String:
	match id:
		"sus_scrofa": return BOAR
		"capreolus_capreolus": return DEER
	return fallback

static func find_animator(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var result:=find_animator(child)
		if result!=null: return result
	return null

static func clip_for(mood: int,speed: float) -> String:
	match mood:
		1: return "alert"
		2: return "warn"
		3: return "charge"
		4: return "recover"
		5: return "flee" if speed>.25 else "alert"
	return "walk" if speed>.25 else "feed"

func setup(is_boar: bool) -> bool:
	species_id="sus_scrofa" if is_boar else "capreolus_capreolus"
	var path:=asset_path(species_id)
	if not ResourceLoader.exists(path,"PackedScene"): return false
	var scene:=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_REUSE) as PackedScene
	if scene==null: return false
	visual=scene.instantiate() as Node3D
	if visual==null: return false
	add_child(visual)
	var box:=Bounds.measure(visual)
	if box.size.y<.1 or box.size.z<.1: return false
	animator=find_animator(visual)
	if animator==null: return false
	Finish.prepare_motion(animator)
	for full: StringName in animator.get_animation_list():
		var key:=str(full).get_file().to_lower()
		clips[key]=full
	for key in REQUIRED:
		if not clips.has(key): return false
	for key in ["idle","walk","run","feed","flee","alert"]:
		var anim:=animator.get_animation(clips[key])
		anim.loop_mode=Animation.LOOP_LINEAR
	# Preserve ground-center pivot; uniform scale based on campaign silhouette target.
	scale_factor=(1.78 if is_boar else 1.62)/box.size.z
	visual.scale=Vector3.ONE*scale_factor
	visual.position=Vector3(-box.get_center().x,-box.position.y,-box.get_center().z)*scale_factor
	_play("idle",1.0)
	return true

func _play(key: String,pace: float) -> void:
	if not clips.has(key): key="idle"
	var clip: StringName=clips[key]
	if clip!=active_clip:
		animator.play(clip,.14,pace)
		active_clip=clip
	else:
		animator.speed_scale=pace

func animate(speed: float,mood: int) -> void:
	if not is_instance_valid(animator): return
	var key:=clip_for(mood,speed)
	var pace:=1.0
	if key=="walk": pace=clampf(speed/.8,.55,1.65)
	elif key=="flee": pace=clampf(speed/4.25,.75,1.25)
	_play(key,pace)
