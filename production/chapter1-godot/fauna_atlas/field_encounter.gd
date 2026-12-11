extends Node3D
## Explicit opt-in, in-world observation of provisional atlas art.
## Deliberately separate from the two campaign animals, saves, combat and release gates.
const AtlasData=preload("res://fauna_atlas/atlas.gd")
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
const Procedural=preload("res://fauna_atlas/extended_creature.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Finish=preload("res://fauna_atlas/finish/finish.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Live=preload("res://wildlife/ecosystem/live_encounter.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
const AuthoredLOD=preload("res://wildlife/ecosystem/authored_lod.gd")
var ecosystem=Core.new()
var live: CharacterBody3D
var current_clip: StringName=&""
const Groups=preload("res://wildlife/ecosystem/group_logic.gd")
const Tracks=preload("res://wildlife/ecosystem/track_pool.gd")
const Population=preload("res://wildlife/ecosystem/population_director.gd")
var population=Population.new()
var population_left:=0.0
var companions: Array[Dictionary]=[]
var tracks: Node3D
var last_track: Dictionary={}
var session_observations: Dictionary={}
var marker_update:=0.0
const WATER_KINDS=["cetacean","shark","sirenian","ray","fish","seahorse","eel","cephalopod","jelly","star","urchin","coral","sponge","marine_reptile"]
const FLYING_KINDS=["bird","bat","pterosaur","butterfly"]
const STATIONARY_KINDS=["coral","sponge","shell","urchin","star"]
var atlas:=AtlasData.new()
var profiles: Dictionary={}
var ids: Array[String]=[]
var selected_id: String=""
var active_id: String=""
var actor: Node3D
var animator: AnimationPlayer
var marker: Label3D
var world: Node3D
var anchor:=Vector3.ZERO
var visual_offset:=Vector3.ZERO
var mode: String=""
var medium: String=""
var clock:=0.0
var study_seconds:=0.0
var study_scale:=1.0
var size_hint:=1.0
var source: String=""
var status: String="Choose a species to observe in the expedition."
func _init() -> void:
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://fauna_atlas/art_profiles.json"))
	if raw is Dictionary: profiles=raw
	for id: String in atlas.species:
		if profiles.has(id) and Roster.allows(id): ids.append(id)
	if not ids.is_empty(): selected_id=ids[0]
func habitat_mode(id: String) -> String:
	if not ecosystem.definitions.has(id): return ""
	return str(ecosystem.definitions[id].encounter_medium)
func matching(query: String) -> Array[String]:
	var matches: Array[String]=[]
	var needle:=query.strip_edges().to_lower()
	for id: String in ids:
		var row: Dictionary=atlas.species[id]
		var label: String="%s %s %s %s"%[id,row.name.en,row.name.ar,row.taxon]
		if needle.is_empty() or needle in label.to_lower(): matches.append(id)
	return matches
func label_for(id: String) -> String:
	var row: Dictionary=atlas.species[id]
	return "%s | %s%s"%[row.name.en,row.name.ar," [extinct / fictional]" if row.extinction=="extinct_candidate" else ""]
func _find_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for child: Node in node.get_children():
		var found:=_find_player(child)
		if found!=null: return found
	return null
func clear() -> void:
	for entry in companions:
		for node in [entry.body,entry.visual]:
			if is_instance_valid(node):
				remove_child(node)
				node.queue_free()
	companions.clear()
	population=Population.new()
	population_left=0.0
	last_track.clear()
	if is_instance_valid(tracks): tracks.reset()
	if is_instance_valid(live):
		remove_child(live)
		live.queue_free()
	live=null
	current_clip=&""
	if is_instance_valid(actor):
		remove_child(actor)
		actor.queue_free()
	if is_instance_valid(marker):
		remove_child(marker)
		marker.queue_free()
	actor=null
	animator=null
	marker=null
	active_id=""
	study_seconds=0.0
	study_scale=1.0
	mode=""
	source=""
	status="No active atlas encounter."
func build_visual(id: String) -> Node3D:
	if not atlas.species.has(id) or not profiles.has(id): return null
	var row: Dictionary=atlas.species[id]
	var art: Dictionary=row.art
	var original: String=str(art.get("hero_asset",""))
	var path: String=Hero.asset_path(id,original)
	if path.is_empty() or not ResourceLoader.exists(path,"PackedScene"): path=original
	if not path.is_empty() and ResourceLoader.exists(path,"PackedScene"):
		var packed: Resource=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_REUSE)
		if packed is PackedScene:
			source="skinned candidate"
			var candidate:=packed.instantiate() as Node3D
			if candidate!=null: AuthoredLOD.setup(candidate,path)
			return candidate
	var fallback:=Procedural.new()
	fallback.mesh_quality=1
	source="procedural candidate"
	return fallback
func _site_clear(origin: Vector3, box: AABB) -> bool:
	# Conservative footprint clearance for stationary and large studies as well as mobile rigs.
	var shape:=BoxShape3D.new()
	shape.size=Vector3(maxf(.01,box.size.x*.84),maxf(.01,box.size.y*.84),maxf(.01,box.size.z*.84))
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=Transform3D(Basis.IDENTITY,origin+box.get_center()+Vector3.UP*.04)
	query.collision_mask=13
	query.collide_with_areas=false
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func _site(origin: Vector3, box: AABB) -> Dictionary:
	# Use the existing terrain and water queries; never manufacture a habitat.
	var extent: float=maxf(box.size.x,box.size.z)
	var radius: float=clampf(extent*.65+4.0,5.0,24.0)
	var depth: float=maxf(.35,box.size.y*.60)
	var bottom: float=box.position.y
	var half: float=maxf(.25,box.size.y*.5)
	for ring: int in range(4):
		for i: int in range(12):
			var a:=float(i)*TAU/12.0
			var p:=origin+Vector3(sin(a),0,cos(a))*(radius+float(ring)*6.0)
			var floor_y: float=world.ground(p.x,p.z)
			if medium=="water":
				var d: Dictionary=ecosystem.definitions.get(selected_id,{})
				if d.get("locomotion","")=="stationary":
					p.y=floor_y+.03
					if not world.water_at(p+Vector3.UP*box.size.y) or p.y+box.size.y>=world.SEA: continue
					p.y-=bottom
				else:
					p.y=world.SEA-depth
					if not world.water_at(p) or floor_y>p.y-half: continue
					p.y-=box.get_center().y
				if not _site_clear(p,box): continue
				return {"ok":true,"position":p}
			if floor_y<=world.SEA+.20: continue
			var ray:=PhysicsRayQueryParameters3D.create(Vector3(p.x,floor_y+maxf(3.0,box.size.y+1.0),p.z),Vector3(p.x,floor_y-.5,p.z),1)
			var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty() or absf(float(hit.position.y)-floor_y)>.25: continue
			p.y=floor_y-bottom
			if medium=="air": p.y+=maxf(2.5,half+1.0)
			if not _site_clear(p,box): continue
			return {"ok":true,"position":p}
	return {"ok":false}
func _play(candidates: Array[String]) -> void:
	if not is_instance_valid(animator): return
	for wanted: String in candidates:
		for clip: StringName in animator.get_animation_list():
			if str(clip).get_file().to_lower()==wanted:
				if current_clip!=clip or not animator.is_playing():
					Finish.play(animator,clip,active_id)
					current_clip=clip
				return
func encounter(game: Node3D,id: String) -> bool:
	clear()
	world=game
	if not ids.has(id):
		status="Species not in the playable roster."
		return false
	selected_id=id
	medium=habitat_mode(id)
	actor=build_visual(id)
	if actor==null:
		status="Asset unavailable: "+id
		return false
	actor.visible=false
	add_child(actor)
	if actor.has_method("setup") and source=="procedural candidate":
		actor.setup(profiles[id],3)
	var box:=Bounds.measure(actor)
	if box.size.length()<=.00001:
		clear()
		status="Asset has no measurable mesh: "+id
		return false
	var definition: Dictionary=ecosystem.definitions[id]
	if definition.locomotion=="micro" and box.size.length()<.20:
		study_scale=minf(50.0,.20/maxf(.001,box.size.length()))
		actor.scale*=study_scale
		box=Bounds.measure(actor)
	# Prefer a real wet site for the amphibious pilot; land is an explicit fallback.
	var live_medium:=medium
	var placement: Dictionary={}
	if id=="lutra_lutra":
		medium="water"
		placement=_site(game.player.global_position,box)
		if placement.get("ok",false): live_medium="swim"
		else:
			medium="land"
			live_medium="land"
	if placement.is_empty() or not placement.get("ok",false): placement=_site(game.player.global_position,box)
	if live_medium=="water": live_medium="swim"
	if not placement.get("ok",false):
		clear()
		status="No suitable nearby %s site. Move to %s and retry."%[medium,"deeper coastal water" if medium=="water" else "open dry ground"]
		return false
	anchor=placement.position
	actor.global_position=anchor
	actor.visible=true
	active_id=id
	size_hint=maxf(.1,box.size.length())
	clock=0.0
	mode="idle" if definition.locomotion=="stationary" else ("swim" if medium=="water" else ("fly" if medium=="air" else "idle"))
	animator=_find_player(actor)
	if animator!=null:
		Finish.prepare_motion(animator)
		_play([mode,"idle"])
	marker=Label3D.new()
	marker.text=label_for(id)+"\nExperimental · "+source+" · "+str(definition.locomotion)
	if study_scale>1.0: marker.text+="\nMagnified study ×%.1f"%study_scale
	marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	marker.pixel_size=.004
	marker.font_size=36
	marker.outline_size=6
	marker.no_depth_test=false
	add_child(marker)
	marker.global_position=anchor+Vector3.UP*(maxf(box.end.y,.3)+.4)
	visual_offset=marker.global_position-anchor
	status="Encounter: "+label_for(id)+" ("+source+"). "+str(definition.locomotion)+" study."
	if definition.locomotion=="mobile" and box.size.length()<=5.0:
		live=Live.new()
		add_child(live)
		live.configure(game,ecosystem.definitions[id],anchor,box,live_medium)
		if not is_instance_valid(tracks):
			tracks=Tracks.new()
			add_child(tracks)
		if source=="skinned candidate" and id in ["capreolus_capreolus","sus_scrofa","oryctolagus_cuniculus"]: _spawn_companions(box,live_medium)
		if id=="vulpes_vulpes" and live_medium=="land": _spawn_prey()
		status="P05 live candidate: "+label_for(id)+" · "+live_medium+" · "+str(1+companions.size())+" individuals · no combat or release approval."
	return true
func _spawn_companions(box: AABB,live_medium: String) -> void:
	var d: Dictionary=ecosystem.definitions[active_id]
	if live_medium!="land": return
	for i in range(1,Groups.group_size(d)):
		var visual:=build_visual(active_id)
		if visual==null: continue
		add_child(visual)
		visual.visible=false
		var body:=Live.new()
		add_child(body)
		body.configure(world,d,anchor+Vector3(float(i)*2.8,0,1.6),box,live_medium)
		var anim:=_find_player(visual)
		if anim!=null: Finish.prepare_motion(anim)
		companions.append({"body":body,"visual":visual,"animator":anim,"clip":&"","species":active_id})

func _spawn_prey() -> void:
	var d: Dictionary=ecosystem.definitions.get(active_id,{})
	var prey_ids: Array=d.get("prey_ids",[])
	if prey_ids.is_empty(): return
	var id: String=prey_ids[0]
	if not ecosystem.definitions.has(id): return
	var old_source:=source
	for i in range(2):
		if companions.size()+1>=Population.MAX_INDIVIDUALS: break
		var visual:=build_visual(id)
		if visual==null: continue
		if source!="skinned candidate":
			visual.free()
			continue
		add_child(visual)
		visual.hide()
		var box:=Bounds.measure(visual)
		if box.size.length()<=.00001:
			visual.queue_free()
			continue
		var body:=Live.new()
		add_child(body)
		body.configure(world,ecosystem.definitions[id],anchor+Vector3(2.0+float(i)*2.0,0,-5.0-float(i)*2.0),box,"land")
		var anim:=_find_player(visual)
		if anim!=null: Finish.prepare_motion(anim)
		companions.append({"body":body,"visual":visual,"animator":anim,"clip":&"","species":id})
	source=old_source
	# Intentional hungry fox fixture, not a claim of autonomous campaign population.
	if not companions.is_empty(): live.memory.hunger=0.8

func _tracks_for(body: CharacterBody3D) -> void:
	if not is_instance_valid(tracks) or body.track_events.is_empty(): return
	var key:=body.get_instance_id()
	var event: Dictionary=body.track_events.back()
	if int(last_track.get(key,0))>=int(event.serial): return
	last_track[key]=event.serial
	var p: Vector3=event.at
	var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.5,p-Vector3.UP*.5,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or absf(float(hit.position.y)-p.y)>.18: return
	tracks.emit_track(hit.position,event.heading,hit.normal,0.85 if event.species=="sus_scrofa" else 0.6)

func _tick_group(dt: float,player: CharacterBody3D,quiet: bool,feet_speed: float) -> void:
	var all: Array[CharacterBody3D]=[live]
	for e in companions:
		if is_instance_valid(e.body) and not e.body.failed and not e.body.captured: all.append(e.body)
	population_left-=dt
	if population_left<=0.0:
		population_left=.2
		population.rebuild(all)
		for body in all:
			var peers: Array[Vector3]=[]
			var neighbors: Array[CharacterBody3D]=population.nearby(body.global_position,float(body.definition.sight_m))
			body.wildlife_neighbors=neighbors
			for other in neighbors:
				if other!=body and other.definition.id==body.definition.id: peers.append(other.global_position)
			body.peer_positions=peers
	for e in companions:
		var body: CharacterBody3D=e.body
		if body.failed or body.captured:
			e.visual.hide()
			if is_instance_valid(e.animator): e.animator.stop()
			body.collision_layer=0
			body.collision_mask=0
			continue
		body.tick(dt,player,quiet,feet_speed)
		e.visual.visible=body.initialized and not body.failed
		e.visual.global_position=body.visual_position()
		e.visual.rotation.y=body.rotation.y
		AuthoredLOD.tick(e.visual,player.global_position,dt)
		var anim: AnimationPlayer=e.animator
		if is_instance_valid(anim):
			var candidates: Array[String]=body.clip_candidates()
			for wanted in candidates:
				if anim.has_animation(wanted):
					if str(e.clip)!=wanted or not anim.is_playing():
						Finish.play(anim,wanted,str(e.species))
						e.clip=wanted
					break
		_tracks_for(body)

func tick(dt: float,player: CharacterBody3D,quiet: bool=false,feet_speed: float=0.0) -> void:
	if not is_instance_valid(actor): return
	if not is_instance_valid(player) or player.global_position.distance_to(anchor)>maxf(60.0,size_hint*2.0):
		clear()
		return
	clock+=dt
	if is_instance_valid(live):
		_tick_group(dt,player,quiet,feet_speed)
		live.tick(dt,player,quiet,feet_speed)
		if live.failed:
			clear()
			status="Live candidate stopped: no safe traversable site."
			return
		actor.global_position=live.visual_position()
		actor.rotation.y=live.rotation.y
		var candidates: Array[String]=live.clip_candidates()
		_play(candidates)
		mode=candidates[0]
		if mode not in ["walk","run","swim","fly","idle","feed"]: mode="idle"
		if is_instance_valid(tracks): tracks.advance(dt)
		_tracks_for(live)
		if live.observed and not session_observations.has(active_id):
			session_observations[active_id]={"identified":true,"observed_state":live.last_observed_state,"medium":live.last_observed_medium}
		marker_update-=dt
		if marker_update<=0.0:
			marker_update=.25
			var count:=0
			for entry in companions:
				if entry.body.captured: count+=1
			marker.text=label_for(active_id)+"\nP05 candidate · "+str(live.memory.state)+("\nObserved in this session" if session_observations.has(active_id) else "")
			if count>0: marker.text+="\nPrey captured: "+str(count)
	if not is_instance_valid(live):
		var distance:=player.global_position.distance_to(actor.global_position)
		var ray:=PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*.9,actor.global_position+visual_offset*.4,1)
		var clear_path:=get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
		study_seconds=study_seconds+dt if quiet and distance<10.5 and clear_path else 0.0
		if Core.note_unlocked({"direct_observation":clear_path,"identified":true,"clear_observation_seconds":study_seconds}) and not session_observations.has(active_id):
			session_observations[active_id]={"identified":true,"observed_state":"study","medium":medium}
	if actor.has_method("animate") and source=="procedural candidate":
		actor.animate(dt,mode)
	# No artificial forward translation: in-place clips are not navigation.
	# Actual species AI, collisions, movement paths and ecological approval remain separate.
	AuthoredLOD.tick(actor,player.global_position,dt)
	if is_instance_valid(marker): marker.global_position=actor.global_position+visual_offset
