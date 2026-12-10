extends Node3D
## Bounded botanical field specimens, in the same playable world.
## Catalog timing and climate are design metadata, not verified wild distributions.
const Ledger=preload("res://flora/ledger.gd")
const TerrainSuitability=preload("res://flora/terrain_suitability.gd")
const Specimen=preload("res://flora/specimen.gd")
const Solid=preload("res://physics/world_solids.gd")
const CELL:=16
const MAX_PATCHES:=8
const PROTECTED_RADIUS:=36.0
const STREAM_INTERVAL:=0.65
var catalog:=Ledger.new()
var ids: Array[String]=[]
var patches: Dictionary={}
var failed: Dictionary={}
var selected_id: String=""
var study: Node3D
var study_id: String=""
var host: Node3D
var elapsed:=0.0
var last_cell:=Vector2i(999999,999999)
var status: String="Choose a botanical specimen or explore field patches."
func _init() -> void:
	for id: String in catalog.definitions: ids.append(id)
	if not ids.is_empty(): selected_id=ids[0]
func index_for(cell: Vector2i,seed_id: int) -> int:
	if ids.is_empty(): return -1
	return posmod(cell.x+31*cell.y+seed_id,ids.size())
func matching(query: String) -> Array[String]:
	var result: Array[String]=[]
	var needle:=query.strip_edges().to_lower()
	for id: String in ids:
		var d: Dictionary=catalog.definitions[id]
		var value: String="%s %s %s %s %s"%[id,d.name.en,d.name.ar,d.taxon,d.category]
		if needle.is_empty() or needle in value.to_lower(): result.append(id)
	return result
func label_for(id: String) -> String:
	var d: Dictionary=catalog.definitions[id]
	return "%s | %s · %s"%[d.name.en,d.name.ar,d.category]
func _is_tree(d: Dictionary) -> bool:
	return str(d.form) in ["broadleaf","birch","conifer","palm"]
func _site(at: Vector2,id:String,allow_near: bool=false) -> Dictionary:
	if not is_instance_valid(host) or not is_instance_valid(host.player): return {}
	if not allow_near and at.length()<PROTECTED_RADIUS: return {}
	var cell:=Vector2i(floori(at.x/CELL),floori(at.y/CELL))
	if not host.chunks.has(cell): return {}
	var ground_y: float=host.ground(at.x,at.y)
	if not is_finite(ground_y) or ground_y<=host.SEA+.30 or not TerrainSuitability.at_site(host.state,at.x,at.y,ground_y,_is_tree(catalog.definitions[id])): return {}
	var point:=Vector3(at.x,ground_y,at.y)
	if point.distance_to(host.player.global_position)<3.0: return {}
	# Reject steep or obstructed patches rather than placing inside existing trees or rocks.
	for offset: Vector2 in [Vector2(.7,0),Vector2(-.7,0),Vector2(0,.7),Vector2(0,-.7)]:
		if absf(host.ground(at.x+offset.x,at.y+offset.y)-ground_y)>.42: return {}
	var space:=get_world_3d().direct_space_state
	var ray:=PhysicsRayQueryParameters3D.create(point+Vector3.UP*6.0,point-Vector3.UP*.65,1)
	var hit:=space.intersect_ray(ray)
	if hit.is_empty() or absf(float(hit.position.y)-ground_y)>.45 or hit.normal.y<.75: return {}
	var shape:=SphereShape3D.new()
	shape.radius=.55
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.transform=Transform3D(Basis.IDENTITY,point+Vector3.UP*.85)
	query.collision_mask=1
	if not space.intersect_shape(query,1).is_empty(): return {}
	return {"point":point}
func _make(id: String,point: Vector3,study_only: bool=false) -> Node3D:
	var d: Dictionary=catalog.definitions[id]
	var root:=Node3D.new()
	root.set_meta("species_id",id)
	root.set_meta("study_only",study_only)
	add_child(root)
	root.global_position=point
	var plant:=Specimen.new()
	# Review art is scaled for world readability; these are not measured adult dimensions.
	var factor: float=2.2 if _is_tree(d) else .85
	plant.scale=Vector3.ONE*factor
	plant.rotation.y=float(posmod(hash(id),628))/100.0
	root.add_child(plant)
	plant.show_species(d,4)
	if _is_tree(d) and not study_only:
		var body:=Solid.body(root,"ProvisionalTrunk")
		Solid.trunk(body,Vector3.ZERO,Vector3.UP*2.0,.14)
	var sign:=Label3D.new()
	sign.text=str(d.name.en)+" · "+str(d.name.ar)
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size=28
	sign.pixel_size=.004
	sign.outline_size=6
	sign.position=Vector3.UP*(2.3 if _is_tree(d) else .85)
	sign.visibility_range_end=7.0
	root.add_child(sign)
	return root
func _remove(key: Vector2i) -> void:
	var node: Node3D=patches.get(key)
	if is_instance_valid(node):
		remove_child(node)
		node.queue_free()
	patches.erase(key)
func clear_study() -> void:
	if is_instance_valid(study):
		remove_child(study)
		study.queue_free()
	study=null
	study_id=""
func observe(game: Node3D,id: String) -> bool:
	host=game
	if not catalog.definitions.has(id):
		status="Select a known plant."
		return false
	var here:=Vector2(game.player.global_position.x,game.player.global_position.z)
	for ring: int in range(3):
		for i: int in range(12):
			var a:=float(i)*TAU/12.0
			var at:=here+Vector2(cos(a),sin(a))*(5.0+float(ring)*3.5)
			# Explicit study may be near the player, but still outside the protected camp.
			var site:=_site(at,id)
			if site.is_empty(): continue
			clear_study()
			study=_make(id,site.point,true)
			study_id=id
			status="Field specimen: "+label_for(id)+". Observation only; grow produce in the nursery."
			return true
	status="No clear dry site nearby. Explore beyond the camp and try again."
	return false
func tick(dt: float,game: Node3D) -> void:
	host=game
	var here:=Vector2(game.player.global_position.x,game.player.global_position.z)
	if is_instance_valid(study) and study.global_position.distance_to(game.player.global_position)>48.0: clear_study()
	elapsed+=dt
	if elapsed<STREAM_INTERVAL: return
	elapsed=0.0
	var cell:=Vector2i(floori(here.x/CELL),floori(here.y/CELL))
	if cell!=last_cell:
		failed.clear()
		last_cell=cell
	for key: Vector2i in patches.keys():
		if maxi(absi(key.x-cell.x),absi(key.y-cell.y))>1 or not game.chunks.has(key): _remove(key)
	if here.length()<PROTECTED_RADIUS or ids.is_empty(): return
	if patches.size()>=MAX_PATCHES: return
	# One mesh bake at most per interval. No persistent per-cell state or rewards.
	for offset: Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),Vector2i(1,1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(-1,-1)]:
		var key:=cell+offset
		if patches.has(key) or failed.has(key) or not game.chunks.has(key): continue
		var id:=ids[index_for(key,int(game.state.seed_value))]
		var at:=Vector2(key*CELL)+Vector2(8,8)
		var site:=_site(at,id)
		if site.is_empty():
			failed[key]=true
			continue
		patches[key]=_make(id,site.point)
		break
func nearest_description(player: Vector3) -> String:
	var best:=3.0
	var id: String=""
	var nodes: Array=patches.values()
	if is_instance_valid(study): nodes.append(study)
	for node: Node3D in nodes:
		if not is_instance_valid(node): continue
		var distance:=player.distance_to(node.global_position)
		if distance<best:
			best=distance
			id=str(node.get_meta("species_id"))
	if id.is_empty(): return ""
	var d: Dictionary=catalog.definitions[id]
	return "%s · %s | %s. Provisional botanical specimen; cultivate at the camp nursery."%[d.name.en,d.name.ar,d.taxon]

func invalidate_chunks(dirty:Dictionary)->void:
	for key:Vector2i in patches.keys():
		if dirty.has(key):_remove(key)
	for key:Vector2i in dirty:failed.erase(key)
	if is_instance_valid(study):
		var p:=study.global_position
		if dirty.has(Vector2i(floori(p.x/CELL),floori(p.z/CELL))):clear_study()
