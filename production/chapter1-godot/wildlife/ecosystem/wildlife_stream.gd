extends Node3D
## Opt-in streaming pilot. No changes to existing campaign animal or save contracts.
const Regions=preload("res://frontier/island_regions.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
const Live=preload("res://wildlife/ecosystem/live_encounter.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
const AuthoredLOD=preload("res://wildlife/ecosystem/authored_lod.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Finish=preload("res://fauna_atlas/finish/finish.gd")
const Atlas=preload("res://fauna_atlas/atlas.gd")
const Population=preload("res://wildlife/ecosystem/population_director.gd")
const Tracks=preload("res://wildlife/ecosystem/track_pool.gd")
const Groups=preload("res://wildlife/ecosystem/group_logic.gd")
const CELL:=16
const MAX_AGENTS:=8
const MAX_RECORDS:=256
const PROTECTED_RADIUS:=36.0
const DESPAWN_DISTANCE:=50.0
const LAND_IDS=["oryctolagus_cuniculus","capreolus_capreolus","sus_scrofa","vulpes_vulpes","corvus_corax"]
var core=Core.new()
var atlas=Atlas.new()
var index=Population.new()
var entries: Dictionary={}
var history: Dictionary={}
var retry: Dictionary={}
var scan_left:=0.0
var neighbor_left:=0.0
var tracks: Node3D
var host: Node3D
var elapsed:=0.0
var biome_pools: Dictionary={}
var full_catalog_mode:=false
var peak_agents:=0
var total_spawns:=0
var total_captures:=0
var tick_us:=0
var peak_tick_us:=0

static func cell_at(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

static func plan(seed_id: int,cell: Vector2i,wet: bool) -> String:
	var n:=posmod(hash("%d:%d:%d"%[seed_id,cell.x,cell.y]),100)
	if wet: return "lutra_lutra" if n<20 else ""
	if n<32: return ""
	if n<58: return LAND_IDS[0]
	if n<72: return LAND_IDS[1]
	if n<82: return LAND_IDS[2]
	if n<91: return LAND_IDS[3]
	return LAND_IDS[4]

func _ready() -> void:
	full_catalog_mode="--p05-catalog-stream" in OS.get_cmdline_user_args()
	for id: String in core.definitions:
		var d: Dictionary=core.definitions[id]
		if not Roster.allows(id) or not d.stream_candidate or d.extinction!="living_candidate": continue
		for biome in d.habitats:
			var key:=str(biome)+":"+str(d.encounter_medium)
			if not biome_pools.has(key): biome_pools[key]=[]
			biome_pools[key].append(id)
	for key in biome_pools: biome_pools[key].sort()
	tracks=Tracks.new()
	add_child(tracks)

func _animator(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var result:=_animator(child)
		if result!=null: return result
	return null

func _remove(key: Vector2i,remember: bool=true) -> void:
	var e: Dictionary=entries[key]
	var body: CharacterBody3D=e.body
	if remember and is_instance_valid(body) and body.initialized and not body.failed:
		history[key]={"id":e.id,"captured":body.captured,"memory":body.memory.duplicate(true)}
	for node in [e.body,e.visual]:
		if is_instance_valid(node):
			remove_child(node)
			node.queue_free()
	entries.erase(key)

func suspend() -> void:
	for key: Vector2i in entries.keys(): _remove(key)
	if is_instance_valid(tracks): tracks.reset()

# Habitat proxy, not a certified geographic distribution or complete biome simulation.
func _catalog_plan(seed_id: int,cell: Vector2i,wet: bool,height: float) -> String:
	var hash_value:=posmod(hash("catalog:%d:%d:%d"%[seed_id,cell.x,cell.y]),1000000)
	if hash_value%100<35: return ""
	var biomes:Array[String]=Regions.habitat((float(cell.x)+.5)*CELL,(float(cell.y)+.5)*CELL,height,seed_id,wet)
	var pool: Array[String]=[]
	for biome in biomes:
		var media: Array[String]=["water"] if wet else ["land","air"]
		for medium in media:
			for id in biome_pools.get(biome+":"+medium,[]):
				if id not in pool: pool.append(id)
	pool.sort()
	if pool.is_empty(): return ""
	return pool[posmod(floori(float(hash_value)/100.0),pool.size())]

func _site(cell: Vector2i,player: CharacterBody3D) -> Dictionary:
	var p:=Vector3((float(cell.x)+.5)*CELL,0,(float(cell.y)+.5)*CELL)
	p.y=host.ground(p.x,p.z)
	if not is_finite(p.y) or Vector2(p.x,p.z).length()<PROTECTED_RADIUS: return {}
	var distance:=Vector2(p.x-player.global_position.x,p.z-player.global_position.z).length()
	if distance<18.0 or distance>38.0: return {}
	var wet: bool=host.water_at(Vector3(p.x,host.SEA-.15,p.z))
	var id:=_catalog_plan(int(host.state.seed_value),cell,wet,p.y) if full_catalog_mode else plan(int(host.state.seed_value),cell,wet)
	if id.is_empty() or not Roster.allows(id) or not core.definitions.has(id): return {}
	if history.has(cell):
		if history[cell].captured or history[cell].id!=id: return {}
	elif history.size()>=MAX_RECORDS: return {}
	if wet:
		if host.SEA-p.y<1.4: return {}
	else:
		if p.y<=host.SEA+.35: return {}
		var d: Dictionary=core.definitions[id]
		for v: Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			if absf(host.ground(p.x+v.x,p.z+v.z)-p.y)>float(d.max_slope): return {}
		var q:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*4.0,p-Vector3.UP*.5,1)
		var hit:=get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() or absf(float(hit.position.y)-p.y)>.25: return {}
	return {"point":p,"wet":wet,"id":id}

func _spawn(key: Vector2i,site: Dictionary) -> bool:
	var id: String=site.id
	var original: String=str(atlas.species[id].art.get("hero_asset",""))
	var path: String=Hero.asset_path(id,original)
	if not ResourceLoader.exists(path,"PackedScene"): path=original
	if path.is_empty() or not ResourceLoader.exists(path,"PackedScene"): return false
	var packed:=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_REUSE) as PackedScene
	if packed==null: return false
	var visual:=packed.instantiate() as Node3D
	if visual==null: return false
	visual.hide()
	AuthoredLOD.setup(visual,path)
	add_child(visual)
	var box:=Bounds.measure(visual)
	if box.size.length()<=.00001:
		remove_child(visual)
		visual.queue_free()
		return false
	var origin: Vector3=site.point
	var medium: String="air" if core.definitions[id].encounter_medium=="air" else ("swim" if site.wet else "land")
	if box.size.length()>5.0:
		remove_child(visual)
		visual.queue_free()
		return false
	if medium=="swim":
		origin.y=host.SEA-maxf(.55,box.size.y*.65)-box.get_center().y
	elif medium=="air": origin.y+=3.5-box.position.y
	else: origin.y-=box.position.y
	var body:=Live.new()
	add_child(body)
	body.configure(host,core.definitions[id],origin,box,medium)
	body.streaming=true
	# Preserve state within the current world session, not across checkpoint reload.
	if history.has(key): body.memory=history[key].memory.duplicate(true)
	else: history[key]={"id":id,"captured":false,"memory":body.memory.duplicate(true)}
	var anim:=_animator(visual)
	if anim!=null: Finish.prepare_motion(anim)
	entries[key]={"id":id,"body":body,"visual":visual,"animator":anim,"clip":&"","last_track":0}
	total_spawns+=1
	peak_agents=maxi(peak_agents,entries.size())
	return true

func _scan(player: CharacterBody3D) -> void:
	for key: Vector2i in entries.keys():
		var body: CharacterBody3D=entries[key].body
		if body.captured:
			total_captures+=1
			_remove(key)
		elif body.failed:
			_remove(key,false)
			retry[key]=elapsed+30.0
		elif body.global_position.distance_to(player.global_position)>DESPAWN_DISTANCE or not host.chunks.has(cell_at(body.global_position)):
			_remove(key)
	for key in retry.keys():
		if float(retry[key])<=elapsed: retry.erase(key)
	if entries.size()>=MAX_AGENTS: return
	# At most one instantiation attempt per scan. Stable order, loaded terrain only.
	var center:=cell_at(player.global_position)
	for dz in range(-2,3):
		for dx in range(-2,3):
			var key:=center+Vector2i(dx,dz)
			if entries.has(key) or retry.has(key) or not host.chunks.has(key): continue
			var site:=_site(key,player)
			if site.is_empty(): continue
			if not _spawn(key,site): retry[key]=elapsed+30.0
			return

func _neighbors() -> void:
	var all: Array[CharacterBody3D]=[]
	for e in entries.values(): all.append(e.body)
	index.rebuild(all)
	for body in all:
		var peers: Array[Vector3]=[]
		body.wildlife_neighbors=index.nearby(body.global_position,float(body.definition.sight_m))
		for other in body.wildlife_neighbors:
			if other!=body and other.definition.id==body.definition.id: peers.append(other.global_position)
		body.peer_positions=peers

func _trace(e: Dictionary) -> void:
	var body: CharacterBody3D=e.body
	if body.track_events.is_empty(): return
	var event: Dictionary=body.track_events.back()
	if int(event.serial)<=int(e.last_track): return
	e.last_track=event.serial
	var p: Vector3=event.at
	var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.4,p-Vector3.UP*.4,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and absf(float(hit.position.y)-p.y)<.18:
		tracks.emit_track(hit.position,event.heading,hit.normal,.65)

func tick(game: Node3D,dt: float,player: CharacterBody3D,quiet: bool,speed: float) -> void:
	host=game
	if game.state.occupied!="overworld": return
	var start:=Time.get_ticks_usec()
	elapsed+=dt
	scan_left-=dt
	neighbor_left-=dt
	if scan_left<=0.0:
		scan_left=1.25
		_scan(player)
	if neighbor_left<=0.0:
		neighbor_left=.2
		_neighbors()
	tracks.advance(dt)
	for e in entries.values():
		var body: CharacterBody3D=e.body
		body.tick(dt,player,quiet,speed)
		var visual: Node3D=e.visual
		visual.visible=body.initialized and not body.failed and not body.captured
		if not visual.visible: continue
		visual.global_position=body.visual_position()
		visual.rotation.y=body.rotation.y
		AuthoredLOD.tick(visual,player.global_position,dt)
		var anim: AnimationPlayer=e.animator
		if is_instance_valid(anim):
			var candidates: Array[String]=body.clip_candidates()
			for clip in candidates:
				if anim.has_animation(clip):
					if str(e.clip)!=clip or not anim.is_playing():
						Finish.play(anim,clip,str(e.id))
						e.clip=clip
					break
		_trace(e)
	tick_us=Time.get_ticks_usec()-start
	peak_tick_us=maxi(peak_tick_us,tick_us)

func metrics() -> Dictionary:
	return {"active":entries.size(),"peak":peak_agents,"records":history.size(),"spawned":total_spawns,"captures":total_captures,"tick_us":tick_us,"peak_tick_us":peak_tick_us}
