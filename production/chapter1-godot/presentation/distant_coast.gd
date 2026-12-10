extends Node3D
## Visual-only horizon from the same deterministic terrain height function.
## One resident world, bounded tiles, exact one-metre shared boundaries, no colliders.
const TILE:=16
const EXTENT:=16
const DETAIL_RADIUS:=2
const FRAME_BUDGET_USEC:=1500
var game:Node3D
var tiles:Dictionary={}
var pending:Array[Vector2i]=[]
var sectors:Dictionary={}
var dirty:Dictionary={}
var center:=Vector2i(999999,999999)

func setup(owner_game:Node3D) -> void:
	game=owner_game
	name="DistantCoast"
	if DisplayServer.get_name()=="headless":
		set_process(false)
		return
	synchronize()

func synchronize() -> void:
	var next:Vector2i=game.center_chunk
	if next==center: return
	center=next
	pending.clear()
	for key:Vector2i in tiles.keys():
		var offset:Vector2i=key-center
		if maxi(absi(offset.x),absi(offset.y))>EXTENT or (absi(offset.x)<=DETAIL_RADIUS and absi(offset.y)<=DETAIL_RADIUS):
			tiles.erase(key)
			dirty[sector_for(key)]=true
	for key:Vector2i in dirty.keys():
		var low:=key*4
		var high:=low+Vector2i(3,3)
		if low.x<=center.x+DETAIL_RADIUS and high.x>=center.x-DETAIL_RADIUS and low.y<=center.y+DETAIL_RADIUS and high.y>=center.y-DETAIL_RADIUS:
			rebuild_sector(key)
	# Near-to-far order hides the transition first; no synchronous world-sized bake.
	for ring in range(DETAIL_RADIUS+1,EXTENT+1):
		for z in range(-ring,ring+1):
			for x in range(-ring,ring+1):
				if maxi(absi(x),absi(z))!=ring: continue
				var key:=center+Vector2i(x,z)
				if not tiles.has(key): pending.append(key)

func _process(_delta:float) -> void:
	if not is_instance_valid(game): return
	synchronize()
	var start:=Time.get_ticks_usec()
	while not pending.is_empty() and Time.get_ticks_usec()-start<FRAME_BUDGET_USEC:
		install(pending.pop_front())
	if not dirty.is_empty(): rebuild_sector(dirty.keys()[0])

func settled() -> bool:
	return pending.is_empty() and dirty.is_empty()

static func sector_for(key:Vector2i) -> Vector2i:
	return Vector2i(floori(float(key.x)/4.0),floori(float(key.y)/4.0))

func install(key:Vector2i) -> void:
	tiles[key]=build(game.state,key).surface_get_arrays(0)
	dirty[sector_for(key)]=true

func rebuild_sector(key:Vector2i) -> void:
	dirty.erase(key)
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var indices:=PackedInt32Array()
	for z in range(4):
		for x in range(4):
			var tile:=key*4+Vector2i(x,z)
			if not tiles.has(tile): continue
			var arrays:Array=tiles[tile]
			var offset:int=vertices.size()
			vertices.append_array(arrays[Mesh.ARRAY_VERTEX])
			normals.append_array(arrays[Mesh.ARRAY_NORMAL])
			for index:int in arrays[Mesh.ARRAY_INDEX]: indices.append(index+offset)
	if vertices.is_empty():
		if sectors.has(key):
			sectors[key].queue_free()
			sectors.erase(key)
		return
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	var colors:=PackedColorArray()
	colors.resize(vertices.size())
	colors.fill(Color.WHITE)
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	if not sectors.has(key):
		var visual:=MeshInstance3D.new()
		visual.name="HorizonSector_%d_%d" % [key.x,key.y]
		visual.material_override=game.terrain_material
		visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(visual)
		sectors[key]=visual
	sectors[key].mesh=mesh

static func build(state:RefCounted,key:Vector2i) -> ArrayMesh:
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var indices:=PackedInt32Array()
	var origin:=key*TILE
	# A fan with unit-spaced edges matches the detailed terrain and neighbouring tiles.
	# The centre retains the actual source height; distant interiors are an explicit LOD.
	var cells:Array[Vector2i]=[Vector2i(8,8)]
	for x in range(TILE): cells.append(Vector2i(x,0))
	for z in range(TILE): cells.append(Vector2i(TILE,z))
	for x in range(TILE,0,-1): cells.append(Vector2i(x,TILE))
	for z in range(TILE,0,-1): cells.append(Vector2i(0,z))
	for cell in cells:
		var p:Vector2i=origin+cell
		var y:float=state.height(p.x,p.y,state.occupied)
		vertices.append(Vector3(p.x,y,p.y))
		var dx:float=state.height(p.x-1,p.y,state.occupied)-state.height(p.x+1,p.y,state.occupied)
		var dz:float=state.height(p.x,p.y-1,state.occupied)-state.height(p.x,p.y+1,state.occupied)
		normals.append(Vector3(dx,2,dz).normalized())
	for i in range(1,cells.size()):
		indices.append_array(PackedInt32Array([0,i,1 if i==cells.size()-1 else i+1]))
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_INDEX]=indices
	var result:=ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result
