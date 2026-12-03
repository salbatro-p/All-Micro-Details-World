extends RefCounted
## Marching tetrahedra on a shared integer lattice. Positive density is solid.
const MIN_Y := -7
const MAX_Y := 17
const CORNERS := [Vector3i(0,0,0),Vector3i(1,0,0),Vector3i(1,1,0),Vector3i(0,1,0),
	Vector3i(0,0,1),Vector3i(1,0,1),Vector3i(1,1,1),Vector3i(0,1,1)]
const TETS := [[0,1,2,6],[0,2,3,6],[0,3,7,6],[0,7,4,6],[0,4,5,6],[0,5,1,6]]
const ROCK := Color("#5b5651")
const MOSS := Color("#6c7956")
# Lazily initialized by the main-thread mesher. Each case preserves TETS order.
static var cube_cases: Array = []

static func prepare_cases() -> void:
	if not cube_cases.is_empty():
		return
	cube_cases.resize(256)
	for mask in range(256):
		var intersecting: Array = []
		for tet: Array in TETS:
			var inside: Array[int] = []
			var outside: Array[int] = []
			for id: int in tet:
				if mask&(1<<id):
					inside.append(id)
				else:
					outside.append(id)
			if not inside.is_empty() and not outside.is_empty():
				intersecting.append([inside,outside])
		cube_cases[mask]=intersecting

## Large edited worlds avoid a full dictionary scan for every loaded chunk.
const MAX_SPARSE_SCAN:=4096

static func mesh_samples(state: RefCounted,start: Vector2i,width: int) -> Dictionary:
	var world: String=state.occupied
	var side:=width+1
	var layers:=MAX_Y-MIN_Y+1
	var row:=side*layers
	var grid:=PackedFloat64Array()
	grid.resize(side*row)
	var solid:=PackedInt64Array()
	solid.resize(side*side)
	var edits: Dictionary=state.world().volume
	var use_sparse:=edits.size()<=MAX_SPARSE_SCAN
	for z in range(side):
		for x in range(side):
			var wx:=start.x+x
			var wz:=start.y+z
			var surface: float=state.height(wx,wz,world)
			var col:=z*side+x
			var first:=col*layers
			var flags:=0
			for k in range(layers):
				var y:=MIN_Y+k
				var density: float
				if use_sparse:
					density=surface-float(y)
					if absf(density)<.0001:
						density=-.0001
				else:
					density=state.volume_value(Vector3i(wx,y,wz),surface)
				grid[first+k]=density
				if density>0.0:
					flags|=1<<k
			solid[col]=flags
	if use_sparse:
		for key: String in edits:
			var part:=key.split(":")
			if part.size()!=3:
				continue
			var wx:=int(part[0])
			var y:=int(part[1])
			var wz:=int(part[2])
			var x:=wx-start.x
			var z:=wz-start.y
			if x<0 or x>=side or z<0 or z>=side or y<MIN_Y or y>MAX_Y:
				continue
			# Same canonical keys as volume_value; malformed aliases never override.
			if key!=state.voxel_id(Vector3i(wx,y,wz)):
				continue
			var col:=z*side+x
			var k:=y-MIN_Y
			var v:=float(edits[key])
			grid[col*layers+k]=v
			if v>0.0:
				solid[col]|=1<<k
			else:
				solid[col]&=~(1<<k)
	return {"grid":grid,"solid":solid}

static func mesh_for(state: RefCounted,start: Vector2i,width: int) -> ArrayMesh:
	prepare_cases()
	return mesh_from_arrays(build_arrays(state,start,width))

static func mesh_from_arrays(arrays: Array) -> ArrayMesh:
	var mesh:=ArrayMesh.new()
	if arrays[Mesh.ARRAY_VERTEX]!=null and not arrays[Mesh.ARRAY_VERTEX].is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

## Worker-safe only after prepare_cases() has initialized the shared read-only lookup.
static func build_arrays(state: RefCounted,start: Vector2i,width: int) -> Array:
	var side:=width+1
	var layers:=MAX_Y-MIN_Y+1
	var row:=side*layers
	var samples:=mesh_samples(state,start,width)
	var grid: PackedFloat64Array=samples.grid
	var solid: PackedInt64Array=samples.solid
	var offsets:=PackedInt32Array([0,layers,layers+1,1,row,row+layers,row+layers+1,row+1])
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	var ps: Array[Vector3]=[]
	ps.resize(8)
	var ds: Array[float]=[]
	ds.resize(8)
	var layer_mask: int=(1<<(layers-1))-1
	for z in range(width):
		for x in range(width):
			var col:=z*side+x
			var a:=solid[col]
			var b:=solid[col+1]
			var c:=solid[col+side]
			var d:=solid[col+side+1]
			var some:=a|b|c|d
			var all:=a&b&c&d
			# Each bit is a cube: some corner solid, but not all eight.
			var mixed: int=(some|(some>>1)) & ~(all&(all>>1)) & layer_mask
			if mixed==0:
				continue
			for y in range(layers-1):
				if (mixed&(1<<y))==0:
					continue
				var index:=col*layers+y
				var origin:=Vector3i(start.x+x,MIN_Y+y,start.y+z)
				var flags:=0
				for j in range(8):
					ds[j]=grid[index+offsets[j]]
					ps[j]=Vector3(origin+CORNERS[j])
					if ds[j]>0.0:
						flags|=1<<j
				for split: Array in cube_cases[flags]:
					cut(tool,ps,ds,split[0],split[1])
	tool.index()
	tool.generate_normals()
	return tool.commit_to_arrays()


static func edge(a: Vector3, b: Vector3, da: float, db: float) -> Vector3:
	return a.lerp(b,da/(da-db))

static func cut(tool: SurfaceTool, p: Array[Vector3], d: Array[float], solid: Array[int], air: Array[int]) -> void:
	var empty_center := Vector3.ZERO
	var solid_center := Vector3.ZERO
	for i in air:
		empty_center += p[i]
	for i in solid:
		solid_center += p[i]
	var outward := empty_center / air.size() - solid_center / solid.size()
	if solid.size() == 1 or air.size() == 1:
		var one := solid[0] if solid.size() == 1 else air[0]
		var others := air if solid.size() == 1 else solid
		var q := edge(p[one],p[others[0]],d[one],d[others[0]])
		var r := edge(p[one],p[others[1]],d[one],d[others[1]])
		var s := edge(p[one],p[others[2]],d[one],d[others[2]])
		triangle(tool,q,r,s,outward)
	else:
		var a := edge(p[solid[0]],p[air[0]],d[solid[0]],d[air[0]])
		var b := edge(p[solid[0]],p[air[1]],d[solid[0]],d[air[1]])
		var c := edge(p[solid[1]],p[air[0]],d[solid[1]],d[air[0]])
		var f := edge(p[solid[1]],p[air[1]],d[solid[1]],d[air[1]])
		triangle(tool,a,b,c,outward)
		triangle(tool,b,f,c,outward)

static func triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var normal := (b-a).cross(c-a)
	if normal.length_squared() < 0.00000001:
		return
	# Godot treats clockwise as front facing.
	var points := [a,c,b] if normal.dot(outward)>0 else [a,b,c]
	var rock := ROCK.lerp(MOSS,clampf(outward.normalized().y,0,1))
	for point in points:
		var p: Vector3 = point
		var shade := 0.035 * (1.0+sin(p.x*0.56+p.z*0.71))
		tool.set_color(rock.darkened(shade))
		tool.add_vertex(p)
