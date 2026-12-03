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

func run() -> void:
	for s in [54321,77,193872]:
		var state:=State.new()
		state.start(s)
		state.world().buildings.axe=true
		check_seed(state)
	print("WILDHAVEN MESH FIDELITY: %d checks, %d failures" % [total,errors])
	quit(1 if errors else 0)

func check_seed(state: RefCounted) -> void:
	for p in [Vector2i(0,0),Vector2i(-16,-16),Vector2i(16,-16)]:
		verify_stencil(state,p)
	var at:=Vector3i(16,roundi(state.height(16,-14,state.occupied)),-14)
	ok(state.carve(at,false)>0,"real cross-chunk voxel cut")
	volume_case(state,Vector2i(0,-16))
	volume_case(state,Vector2i(16,-16))
