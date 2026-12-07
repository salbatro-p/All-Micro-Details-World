extends SceneTree
const State=preload("res://state.gd")
const NewTerrain=preload("res://physics/height_mesh.gd")
const Volume=preload("res://volume.gd")
const OldVolume=preload("res://tests/volume_reference_legacy.gd")
var total:=0
var errors:=0

func _initialize() -> void:
	call_deferred("run")

func ok(v: bool,msg: String) -> void:
	total+=1
	if not v:
		errors+=1
		printerr("FAIL ",msg)

func verts(state: RefCounted,start: Vector2i,width: int) -> PackedVector3Array:
	var data:=PackedVector3Array()
	for z in range(start.y,start.y+width):
		for x in range(start.x,start.x+width):
			var a:=Vector3(x,state.height(x,z,state.occupied),z)
			var b:=Vector3(x+1,state.height(x+1,z,state.occupied),z)
			var c:=Vector3(x,state.height(x,z+1,state.occupied),z+1)
			var d:=Vector3(x+1,state.height(x+1,z+1,state.occupied),z+1)
			data.append_array(PackedVector3Array([a,b,c,b,d,c]))
	return data

func verify_stencil(state: RefCounted,p: Vector2i) -> void:
	var chunk:=NewTerrain.build(state,p,16)
	var observed:=chunk.get_faces()
	var legacy:=SurfaceTool.new()
	legacy.begin(Mesh.PRIMITIVE_TRIANGLES)
	for vertex in verts(state,p,16):
		legacy.add_vertex(vertex)
	legacy.index()
	var expected:=legacy.commit().get_faces()
	var difference:=0.0
	if observed.size()==expected.size():
		for i in range(observed.size()):
			difference=maxf(difference,observed[i].distance_to(expected[i]))
	else:
		difference=10000.0
	print("HEIGHTFIELD max_position_error=",difference," faces=",observed.size(),"/",expected.size())
	ok(difference<.00001,"same heightfield triangle order, orientation and points within 10 micrometers")
	var arrays:=chunk.surface_get_arrays(0)
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var same:=true
	for i in range(vertices.size()):
		var x:=int(vertices[i].x)
		var z:=int(vertices[i].z)
		var d:=Vector3(state.height(x-1,z,state.occupied)-state.height(x+1,z,state.occupied),2,state.height(x,z-1,state.occupied)-state.height(x,z+1,state.occupied)).normalized()
		if normals[i].distance_to(d)>.001:
			same=false
	ok(same,"cached border stencil preserves all normals")

func volume_case(state: RefCounted,start: Vector2i) -> void:
	var original:=OldVolume.mesh_for(state,start,16)
	var current:=Volume.mesh_for(state,start,16)
	ok(original.get_faces()==current.get_faces(),"same edited faces, order and winding")
	ok(original.get_surface_count()==current.get_surface_count() and original.surface_get_arrays(0)==current.surface_get_arrays(0),"same edited mesh positions, indices, normals and colors")

func legacy_ground(state: RefCounted,x: float,z: float) -> float:
	var ix:=floori(x)
	var iz:=floori(z)
	var fx:=x-ix
	var fz:=z-iz
	var a: float=state.height(ix,iz,state.occupied)
	var b: float=state.height(ix+1,iz,state.occupied)
	var c: float=state.height(ix,iz+1,state.occupied)
	var d: float=state.height(ix+1,iz+1,state.occupied)
	return a+fx*(b-a)+fz*(c-a) if fx+fz<=1.0 else d+(1.0-fx)*(c-d)+(1.0-fz)*(b-d)

func verify_depth_and_ground(state: RefCounted) -> void:
	var Art=preload("res://presentation/art.gd")
	var start:=Vector2i(-80,-64)
	var columns: Dictionary={Vector2i(-5,-6):true,Vector2i(2,4):true}
	var prior:=Art.water_depth(state,columns,start,0.)
	for offset: Vector2i in [Vector2i(16,0),Vector2i(-16,16),Vector2i(32,-48),Vector2i(1,0),Vector2i(240,0),Vector2i.ZERO]:
		var next:=start+offset
		# Change mask columns deliberately: the old mask must never leak into the new image.
		var current_columns: Dictionary={Vector2i(4,10):true}
		var fresh:=Art.water_depth(state,current_columns,next,0.)
		var partial:=Art.water_depth(state,current_columns,next,0.,prior,start)
		ok(fresh.get_data()==partial.get_data(),"overlap preserves every depth and mask byte: "+str(offset))
	ok(Art.depth_overlap(start+Vector2i(16,0),start,prior)==73*81,"adjacent chunk reuses exactly 5913 of 6561 depth samples")
	ok(Art.depth_overlap(start+Vector2i(1,0),start,prior)==0,"unaligned depth lattice cannot be reused")
	var same:=true
	for z in range(-12,13):
		for x in range(-12,13):
			for f: Vector2 in [Vector2(0.,0.),Vector2(.125,.25),Vector2(.5,.5),Vector2(.75,.625),Vector2(.999,.999)]:
				var px:=float(x)+f.x
				var pz:=float(z)+f.y
				same=same and NewTerrain.sample_ground(state,px,pz)==legacy_ground(state,px,pz)
	ok(same,"3125 fractional ground probes preserve exact legacy interpolation")

func run() -> void:
	var Cache=preload("res://physics/terrain_residency.gd")
	var cache=Cache.new()
	var fixture:=State.new()
	fixture.start(54321)
	var sample:=NewTerrain.build(fixture,Vector2i.ZERO,16)
	ok(cache.find_mesh(Vector2i.ZERO)==null,"fresh geometry cache misses")
	cache.remember_mesh(Vector2i.ZERO,sample)
	ok(cache.find_mesh(Vector2i.ZERO)==sample and cache.mesh_hits==1,"resident mesh is reused without new triangulation")
	for i in range(1,Cache.MESH_LIMIT+1):
		cache.remember_mesh(Vector2i(i,0),sample)
	ok(cache.meshes.size()==Cache.MESH_LIMIT and cache.find_mesh(Vector2i.ZERO)==null,"mesh LRU is bounded")
	cache.find_mesh(Vector2i(1,0))
	cache.remember_mesh(Vector2i(100,0),sample)
	ok(cache.meshes.has(Vector2i(1,0)) and not cache.meshes.has(Vector2i(2,0)),"recently touched mesh survives eviction")
	var generation: int=cache.generation
	cache.last_depth_image=Image.create(81,81,false,Image.FORMAT_RG8)
	cache.invalidate()
	ok(cache.meshes.is_empty() and cache.depth_textures.is_empty() and cache.last_depth_image==null and cache.generation==generation+1,"world/edit invalidation discards both caches and CPU overlap image")
	for s in [54321,77,193872]:
		var state:=State.new()
		state.start(s)
		state.world().buildings.axe=true
		verify_depth_and_ground(state)
		check_seed(state)
		verify_depth_and_ground(state)
	# Dense global edits trigger local canonical lookups; out-of-chunk records are not scanned here.
	var dense:=State.new()
	dense.start(54321)
	dense.world().buildings.axe=true
	ok(dense.carve(Vector3i(-16,roundi(dense.height(-16,12,"overworld")),12),false)>0,"negative-coordinate seam cut")
	for i in range(4110):
		dense.world().volume[dense.voxel_id(Vector3i(140+int(i/48),-3+(i%12),210+i%48))]=-1.15
	ok(dense.world().volume.size()>Volume.MAX_SPARSE_SCAN,"dense fallback really exercised")
	volume_case(dense,Vector2i(-16,0))
	volume_case(dense,Vector2i(-32,0))
	var sparse:=State.new()
	sparse.start(54321)
	sparse.world().volume["-0:3:0"]=-8.0
	volume_case(sparse,Vector2i.ZERO)
	var edits:=State.new()
	edits.start(54321)
	edits.world().buildings.axe=true
	for p in [Vector2i(13,-18),Vector2i(16,31),Vector2i(-16,12),Vector2i(16,-15)]:
		var at:=Vector3i(p.x,roundi(edits.height(p.x,p.y,"overworld")),p.y)
		check_receipt(edits,at,false)
		check_receipt(edits,at,true)
	var rejected: Dictionary={Vector2i(999,999):true}
	ok(edits.carve(Vector3i.ZERO,false,rejected)==0 and rejected.is_empty(),"declined edit cannot leak a previous receipt")
	print("WILDHAVEN MESH FIDELITY: %d checks, %d failures" % [total,errors])
	quit(1 if errors else 0)

func check_receipt(state: RefCounted,at: Vector3i,fill: bool) -> void:
	var before: Dictionary=state.world().volume.duplicate()
	var receipt: Dictionary={}
	var n: int=state.carve(at,fill,receipt)
	var after: Dictionary=state.world().volume
	var verified: Dictionary={}
	var diff:=0
	var keys: Dictionary=before.duplicate()
	keys.merge(after)
	for key: String in keys:
		if before.get(key)==after.get(key):
			continue
		diff+=1
		var p:=key.split(":")
		var x:=int(p[0])
		var z:=int(p[2])
		for cell_x in [x-1,x]:
			for cell_z in [z-1,z]:
				verified[Vector2i(floori(cell_x/16.0),floori(cell_z/16.0))]=true
	ok(n>0 and diff==n and receipt==verified,"dig/fill rebuild receipt is exactly the changed density owners %s fill=%s count=%d diff=%d" % [at,fill,n,diff])

func check_seed(state: RefCounted) -> void:
	for p in [Vector2i(0,0),Vector2i(-16,-16),Vector2i(16,-16)]:
		verify_stencil(state,p)
	var at:=Vector3i(16,roundi(state.height(16,-14,state.occupied)),-14)
	ok(state.carve(at,false)>0,"real cross-chunk voxel cut")
	volume_case(state,Vector2i(0,-16))
	volume_case(state,Vector2i(16,-16))
