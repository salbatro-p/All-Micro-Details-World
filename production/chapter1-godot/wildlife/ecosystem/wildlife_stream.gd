extends Node3D
## Default bounded wildlife deployment in the overworld; legacy QA pilot remains opt-in.
const Hydro=preload("res://frontier/water_geography.gd")
const Regions=preload("res://frontier/island_regions.gd")
const Deployment=preload("res://wildlife/ecosystem/world_deployment.gd")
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
const MAX_RECORDS:=1024
const PROTECTED_RADIUS:=36.0
const DESPAWN_DISTANCE:=50.0
const LAND_IDS=["oryctolagus_cuniculus","capreolus_capreolus","sus_scrofa","vulpes_vulpes","corvus_corax"]
var deployment=Deployment.new()
var core=Core.new()
var atlas=Atlas.new()
var index=Population.new()
var entries: Dictionary={}
var history: Dictionary={}
var retry: Dictionary={}
var attempt_cursor:Dictionary={}
var last_spawn_failure:=""
var scan_left:=0.0
var neighbor_left:=0.0
var tracks: Node3D
var host: Node3D
var elapsed:=0.0
var biome_pools: Dictionary={}
var full_catalog_mode:=false
var captured_cells:Dictionary={}
var blocked_depth:=0
var blocked_fit:=0
var blocked_asset:=0
var seen_species:Dictionary={}
var scan_cursor:=0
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
	full_catalog_mode=not "--qa-fresh" in OS.get_cmdline_user_args() or "--p05-catalog-stream" in OS.get_cmdline_user_args()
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
		if body.captured:captured_cells[key]=true
		history.erase(key)
		history[key]={"id":e.id,"captured":body.captured,"memory":body.memory.duplicate(true)}
		while history.size()>MAX_RECORDS:history.erase(history.keys()[0])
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
	if not is_finite(p.y) or Vector2(p.x,p.z).length()<PROTECTED_RADIUS:return {}
	var distance:=Vector2(p.x-player.global_position.x,p.z-player.global_position.z).length()
	if distance<18.0 or distance>38.0 or captured_cells.has(cell):return {}
	var wet:bool=host.water_at(Vector3(p.x,host.SEA-.15,p.z))
	var choices:Array[String]=[]
	if full_catalog_mode:choices=deployment.candidates(int(host.state.seed_value),cell,wet,p.y)
	else:
		var legacy_id:=plan(int(host.state.seed_value),cell,wet)
		if not legacy_id.is_empty():choices.append(legacy_id)
	if history.has(cell):
		if history[cell].captured:return {}
		var remembered:=str(history[cell].id)
		if remembered in choices:
			choices.erase(remembered)
			choices.push_front(remembered)
	if wet and host.SEA-p.y<1.0:return {}
	if not wet:
		if p.y<=host.SEA+.35:return {}
		var q:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*4.0,p-Vector3.UP*.5,1)
		var hit:=get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() or absf(float(hit.position.y)-p.y)>.25:return {}
	var max_grade:=0.0
	if not wet:
		for v:Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			max_grade=maxf(max_grade,absf(host.ground(p.x+v.x,p.z+v.z)-p.y))
	var valid:Array[String]=[]
	for id:String in choices:
		if not Roster.allows(id) or not core.definitions.has(id):continue
		var d:Dictionary=core.definitions[id]
		if not wet and max_grade>float(d.max_slope):continue
		valid.append(id)
		# Keep the whole valid pool. Actual loading remains one attempt per scan.
	if valid.is_empty():return {}
	return {"point":p,"wet":wet,"id":valid[0],"choices":valid}

func _spawn(key:Vector2i,site:Dictionary)->bool:
	last_spawn_failure=""
	var id:String=site.id
	var original:String=str(atlas.species[id].art.get("hero_asset",""))
	var path:String=Hero.asset_path(id,original)
	if not ResourceLoader.exists(path,"PackedScene"):path=original
	if path.is_empty() or not ResourceLoader.exists(path,"PackedScene"):
		blocked_asset+=1
		last_spawn_failure="missing_or_unloadable_asset"
		return false
	var packed:=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_REUSE) as PackedScene
	if packed==null:
		blocked_asset+=1
		last_spawn_failure="missing_or_unloadable_asset"
		return false
	var visual:=packed.instantiate() as Node3D
	if visual==null:
		last_spawn_failure="invalid_scene"
		return false
	visual.hide()
	add_child(visual)
	var box:=Bounds.measure(visual)
	if box.size.length()<=.00001 or not box.size.is_finite() or box.size.length()>80.0:
		blocked_fit+=1
		last_spawn_failure="invalid_bounds"
		remove_child(visual)
		visual.queue_free()
		return false
	var origin:Vector3=site.point
	var definition:Dictionary=core.definitions[id].duplicate(true)
	var medium:String="air" if definition.encounter_medium=="air" else ("swim" if site.wet else "land")
	# Real model dimensions retained. Refuse impossible placements, not entire species.
	var radius:=clampf(minf(box.size.x,box.size.z)*.35,.035,8.0)
	var half_height:=maxf(radius,box.size.y*.5)
	if medium=="swim":
		var depth:float=host.SEA-origin.y
		if depth<half_height*2.0+.65:
			blocked_depth+=1
			last_spawn_failure="water_depth_or_footprint"
			remove_child(visual)
			visual.queue_free()
			return false
		var water_type:=Hydro.water_type(origin.x,origin.z)
		definition["water_type"]=water_type
		var room:=depth-half_height*2.0-.65
		var center_depth:=half_height+.30+minf(3.0,maxf(0.0,room*.22))
		origin.y=host.SEA-center_depth-box.get_center().y
		# The entire horizontal footprint must have enough water, not only its center.
		var swim_fit:=true
		var footprint:=clampf(maxf(box.size.x,box.size.z)*.45,.10,35.0)
		for d:Vector2 in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
			var at:=Vector2(origin.x,origin.z)+d*footprint
			if Hydro.water_type(at.x,at.y)!=water_type or host.SEA-host.ground(at.x,at.y)<center_depth+half_height+.15:swim_fit=false
		if not swim_fit:
			blocked_depth+=1
			last_spawn_failure="water_depth_or_footprint"
			remove_child(visual)
			visual.queue_free()
			return false
	elif medium=="air":origin.y+=maxf(3.5,half_height+2.0)-box.position.y
	else:
		var clear:=true
		var footprint:=clampf(maxf(box.size.x,box.size.z)*.35,.25,12.0)
		for d:Vector2 in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
			var y:float=host.ground(origin.x+d.x*footprint,origin.z+d.y*footprint)
			if y<=host.SEA+.2 or absf(y-origin.y)>float(definition.max_slope)*footprint+.25:clear=false
		if not clear:
			blocked_fit+=1
			last_spawn_failure="land_footprint"
			remove_child(visual)
			visual.queue_free()
			return false
		origin.y-=box.position.y
	if full_catalog_mode:AuthoredLOD.setup_review(visual,path)
	else:AuthoredLOD.setup(visual,path)
	var body:=Live.new()
	add_child(body)
	body.configure(host,definition,origin,box,medium)
	body.streaming=true
	body.stationary=definition.locomotion=="stationary"
	if history.has(key) and history[key].id==id:body.memory=history[key].memory.duplicate(true)
	var anim:=_animator(visual)
	var clips:Dictionary={}
	if anim!=null:
		Finish.prepare_motion(anim)
		for clip:StringName in anim.get_animation_list():
			clips[str(clip).get_file().to_lower()]=clip
	var yaw:=0.0
	if deployment.entries.has(id):yaw=deg_to_rad(float(deployment.entries[id].forward_yaw_deg))
	entries[key]={"id":id,"body":body,"visual":visual,"animator":anim,"clip":&"","last_track":0,"yaw":yaw,"clips":clips}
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
			var next_attempt:=int(entries[key].get("attempt",0))+1
			_remove(key,false)
			retry[key]=elapsed+30.0
			attempt_cursor.erase(key)
			attempt_cursor[key]=next_attempt
			while attempt_cursor.size()>MAX_RECORDS:attempt_cursor.erase(attempt_cursor.keys()[0])
		elif body.global_position.distance_to(player.global_position)>DESPAWN_DISTANCE or not host.chunks.has(cell_at(body.global_position)):
			_remove(key)
	for key in retry.keys():
		if float(retry[key])<=elapsed: retry.erase(key)
	if entries.size()>=MAX_AGENTS: return
	# At most one instantiation attempt per scan. Stable order, loaded terrain only.
	var center:=cell_at(player.global_position)
	for i:int in range(25):
		var n:=posmod(i+scan_cursor,25)
		var key:=center+Vector2i(n%5-2,floori(float(n)/5.0)-2)
		if entries.has(key) or retry.has(key) or not host.chunks.has(key):continue
		var site:=_site(key,player)
		if site.is_empty():continue
		scan_cursor=posmod(n+1,25)
		# Only one actual resource load per scan; rotate choice on future retry.
		var choices:Array=site.choices
		var attempt:=posmod(int(attempt_cursor.get(key,0)),choices.size())
		site.id=choices[attempt]
		if not _spawn(key,site):
			retry[key]=elapsed+30.0
			attempt_cursor.erase(key)
			attempt_cursor[key]=attempt+1
			while attempt_cursor.size()>MAX_RECORDS:attempt_cursor.erase(attempt_cursor.keys()[0])
		else:
			entries[key]["attempt"]=attempt
			attempt_cursor.erase(key)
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
		seen_species[str(e.id)]=true
		visual.rotation.y=body.rotation.y+float(e.get("yaw",0.0))
		visual.global_position=body.global_position-Basis(Vector3.UP,visual.rotation.y)*body.center_offset
		AuthoredLOD.tick(visual,player.global_position,dt)
		var anim: AnimationPlayer=e.animator
		if is_instance_valid(anim):
			var candidates: Array[String]=body.clip_candidates()
			for clip in candidates:
				if e.clips.has(clip):
					var full:StringName=e.clips[clip]
					if e.clip!=full or not anim.is_playing():
						Finish.play(anim,full,str(e.id))
						e.clip=full
					break
		_trace(e)
	tick_us=Time.get_ticks_usec()-start
	peak_tick_us=maxi(peak_tick_us,tick_us)

func metrics() -> Dictionary:
	return {"active":entries.size(),"peak":peak_agents,"records":history.size(),"spawned":total_spawns,"captures":total_captures,"tick_us":tick_us,"peak_tick_us":peak_tick_us,"deployment":deployment.entries.size(),"distinct_spawned":seen_species.size(),"blocked_depth":blocked_depth,"blocked_fit":blocked_fit,"blocked_asset":blocked_asset}
