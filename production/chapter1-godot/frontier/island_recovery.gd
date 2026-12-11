extends RefCounted
## One possible recovery site per 96 m macrocell. Loaded chunks only.
## Claim uses the existing authoritative removal ledger; no new save schema.
const Regions=preload("res://frontier/island_regions.gd")
const Land=preload("res://frontier/world_landforms.gd")
const META:="archipelago_recovery"
const CELL:=96
const CHUNK:=16
const REACH:=2.6
static func candidate(seed_id:int,cell:Vector2i)->Dictionary:
	if Regions.roll(seed_id,cell.x,cell.y,1)>.68:return {}
	var at:=Vector2(cell*CELL)+Vector2(8+int(Regions.roll(seed_id,cell.x,cell.y,2)*80),8+int(Regions.roll(seed_id,cell.x,cell.y,3)*80))
	if at.length()<Regions.PROTECTED:return {}
	var id:=Regions.island_at(at.x,at.y,seed_id)
	if id<0:return {}
	var h:=Land.height(int(at.x),int(at.y),seed_id,"overworld")
	if h<Land.SEA+1.0 or h>210.0:return {}
	for d:Vector2 in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
		if absf(Land.height(int(at.x+d.x),int(at.y+d.y),seed_id,"overworld")-h)>.48:return {}
	var p:Array=Regions.PROFILES[id]
	var sealed:=Regions.roll(seed_id,cell.x,cell.y,4)<.24
	return {"key":"arch-cache-v1:%d:%d"%[cell.x,cell.y],"at":at,"island":id,"region":p[0],"item":p[6] if Regions.roll(seed_id,cell.x,cell.y,5)<.62 else p[7],"amount":2+int(Regions.roll(seed_id,cell.x,cell.y,6)*3),"sealed":sealed}

static func chunk_candidate(seed_id:int,chunk:Vector2i)->Dictionary:
	var cell:=Vector2i(floori(float(chunk.x*CHUNK)/CELL),floori(float(chunk.y*CHUNK)/CELL))
	var row:=candidate(seed_id,cell)
	if row.is_empty():return {}
	var at:Vector2=row.at
	return row if Vector2i(floori(at.x/CHUNK),floori(at.y/CHUNK))==chunk else {}

static func claimed(state:RefCounted,row:Dictionary)->bool:
	return state.world().removed.has(str(row.key))

static func claim(state:RefCounted,row:Dictionary)->String:
	if state.occupied!="overworld" or row.is_empty() or claimed(state,row):return ""
	if row.sealed and not state.world().buildings.has("hammer"):return "Sealed field cache. Return with a hammer."
	if not state.collect(str(row.key),str(row.item),int(row.amount)):return ""
	state.world().removed[str(row.key)]=state.MAX_SAFE_TICK+1
	return "%s: recovered %d %s."%[row.region,row.amount,str(row.item).replace("_"," ")]

static func add_mesh(parent:Node3D,mesh:Mesh,at:Vector3,tint:Color)->void:
	var instance:=MeshInstance3D.new()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.roughness=.92
	instance.mesh=mesh
	instance.material_override=mat
	instance.position=at
	parent.add_child(instance)

static func install(game:Node3D,chunk:Node3D,id:Vector2i,edited:bool)->void:
	if edited or game.state.occupied!="overworld":return
	var row:=chunk_candidate(game.state.seed_value,id)
	if row.is_empty() or claimed(game.state,row):return
	var at:Vector2=row.at
	var h:float=game.ground(at.x,at.y)
	if h<Land.SEA+1.0:return
	var root:=Node3D.new()
	root.name="RecoverySite"
	root.position=Vector3(at.x,h,at.y)
	root.set_meta(META,row)
	chunk.add_child(root)
	# Small visible cache with a stacked stone trail marker. No blocking collider.
	var base:=BoxMesh.new()
	base.size=Vector3(.82,.36,.52)
	add_mesh(root,base,Vector3(0,.18,0),Color("#65503b"))
	var lid:=BoxMesh.new()
	lid.size=Vector3(.88,.10,.56)
	add_mesh(root,lid,Vector3(0,.41,0),Color("#8d7048"))
	for sign_value:float in [-1.0,1.0]:
		var strap:=BoxMesh.new()
		strap.size=Vector3(.09,.055,.58)
		add_mesh(root,strap,Vector3(sign_value*.27,.485,0),Color("#3b4241"))
	for i:int in range(3):
		var rock:=SphereMesh.new()
		rock.radius=.22-float(i)*.035
		rock.height=.22-float(i)*.025
		add_mesh(root,rock,Vector3(.75,.10+float(i)*.14,.20),Color("#8c8c78"))

static func nearest(game:Node3D)->Node3D:
	if game.state.occupied!="overworld" or not is_instance_valid(game.player):return null
	var p:Vector3=game.player.global_position
	if Vector2(p.x,p.z).length()<Regions.PROTECTED:return null
	var cell:=Vector2i(floori(p.x/CHUNK),floori(p.z/CHUNK))
	var best:Node3D=null
	var distance:=REACH
	for dz:int in range(-1,2):
		for dx:int in range(-1,2):
			var chunk:Node3D=game.chunks.get(cell+Vector2i(dx,dz))
			if not is_instance_valid(chunk):continue
			var node:=chunk.get_node_or_null("RecoverySite") as Node3D
			if not is_instance_valid(node) or node.is_queued_for_deletion():continue
			var row:Dictionary=node.get_meta(META)
			if claimed(game.state,row):continue
			var d:=p.distance_to(node.global_position)
			if d>=distance or absf(p.y-node.global_position.y)>1.2:continue
			var ray:=PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.0,node.global_position+Vector3.UP*.46,1,[game.player.get_rid()])
			if not game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():continue
			best=node
			distance=d
	return best

static func interact(game:Node3D)->String:
	var node:=nearest(game)
	if node==null:return ""
	var row:Dictionary=node.get_meta(META)
	var result:=claim(game.state,row)
	if claimed(game.state,row):
		node.hide()
		node.queue_free()
	return result
