extends RefCounted
## Marching tetrahedra on a shared integer lattice. Positive density is solid.
const Vertical=preload("res://physics/vertical_terrain.gd")
const Geology=preload("res://geology/strata.gd")
const MIN_Y := Vertical.MIN_Y
const MAX_Y := Vertical.LEGACY_TOP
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

static func mesh_samples(state: RefCounted,start: Vector2i,width: int,bottom: int=Vertical.LEGACY_BOTTOM,top: int=MAX_Y) -> Dictionary:
	var world: String=state.occupied
	var side:=width+1
	var layers:=top-bottom+1
	var row:=side*layers
	var grid:=PackedFloat64Array()
	grid.resize(side*row)
	var solid:=PackedInt64Array()
	solid.resize(side*side)
	var edits: Dictionary=state.world().volume
	var use_sparse:=edits.size()<=MAX_SPARSE_SCAN
	var natural_caves:Array[Dictionary]=state.cave_bands(start,width)
	for z in range(side):
		for x in range(side):
			var wx:=start.x+x
			var wz:=start.y+z
			var surface: float=state.height(wx,wz,world)
			var col:=z*side+x
			var first:=col*layers
			var flags:=0
			for k in range(layers):
				var y:=bottom+k
				var density: float
				if use_sparse:
					density=Geology.density(Vector3i(wx,y,wz),surface-float(y),natural_caves)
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
			if x<0 or x>=side or z<0 or z>=side or y<bottom or y>top:
				continue
			# Same canonical keys as volume_value; malformed aliases never override.
			if key!=state.voxel_id(Vector3i(wx,y,wz)):
				continue
			var col:=z*side+x
			var k:=y-bottom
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
static func slab_ranges(state:RefCounted,start:Vector2i,width:int)->Array[Vector2i]:
	var lo:=INF
	var hi:=-INF
	for z:int in range(width+1):
		for x:int in range(width+1):
			var h:float=state.height(start.x+x,start.y+z,state.occupied)
			lo=minf(lo,h)
			hi=maxf(hi,h)
	var local_edits:Array[int]=[]
	for key:String in state.world().volume:
		var part:=key.split(":")
		if part.size()!=3:continue
		var x:=int(part[0])
		var z:=int(part[2])
		if x>=start.x and x<=start.x+width and z>=start.y and z<=start.y+width:
			local_edits.append(int(part[1]))
	var ranges:Array[Vector2i]=[]
	var natural_caves:Array[Dictionary]=state.cave_bands(start,width)
	if natural_caves.is_empty() and lo>=Vertical.LEGACY_BOTTOM and hi<MAX_Y and local_edits.all(func(y:int)->bool:return y>=Vertical.LEGACY_BOTTOM and y<=MAX_Y):
		ranges.append(Vector2i(Vertical.LEGACY_BOTTOM,MAX_Y))
		return ranges
	# Include every slab intersecting the sloped surface, plus edited cells on both
	# sides of slab boundaries. Interior solid slabs without edits are not sampled.
	var wanted:Dictionary={}
	var first:=clampi(Vertical.slab_index(floori(lo)-1),0,Vertical.slab_index(Vertical.MAX_Y-1))
	var last:=clampi(Vertical.slab_index(ceili(hi)),0,Vertical.slab_index(Vertical.MAX_Y-1))
	for k:int in range(first,last+1):wanted[k]=true
	for y:int in local_edits:
		for sample_y:int in [y-1,y]:
			if sample_y>=MIN_Y and sample_y<Vertical.MAX_Y:wanted[Vertical.slab_index(sample_y)]=true
	for cave:Dictionary in natural_caves:
		var low:=clampi(Vertical.slab_index(int(cave.low)-1),0,Vertical.slab_index(Vertical.MAX_Y-1))
		var high:=clampi(Vertical.slab_index(int(cave.high)),0,Vertical.slab_index(Vertical.MAX_Y-1))
		for k:int in range(low,high+1):wanted[k]=true
	var ordered:Array=wanted.keys()
	ordered.sort()
	for k:int in ordered:
		var bottom:int=MIN_Y+k*Vertical.SLAB_CELLS
		ranges.append(Vector2i(bottom,mini(Vertical.MAX_Y,bottom+Vertical.SLAB_CELLS)))
	return ranges

static func build_arrays(state: RefCounted,start: Vector2i,width: int) -> Array:
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	for band:Vector2i in slab_ranges(state,start,width):
		append_slab(tool,state,start,width,band.x,band.y)
	tool.index()
	tool.generate_normals()
	return tool.commit_to_arrays()

static func append_slab(tool:SurfaceTool,state:RefCounted,start:Vector2i,width:int,bottom:int,top:int)->void:
	var side:=width+1
	var layers:=top-bottom+1
	var row:=side*layers
	var samples:=mesh_samples(state,start,width,bottom,top)
	var grid: PackedFloat64Array=samples.grid
	var solid: PackedInt64Array=samples.solid
	var offsets:=PackedInt32Array([0,layers,layers+1,1,row,row+layers,row+layers+1,row+1])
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
				var origin:=Vector3i(start.x+x,bottom+y,start.y+z)
				var flags:=0
				for j in range(8):
					ds[j]=grid[index+offsets[j]]
					ps[j]=Vector3(origin+CORNERS[j])
					if ds[j]>0.0:
						flags|=1<<j
				for split: Array in cube_cases[flags]:
					cut(tool,ps,ds,split[0],split[1],state)


static func edge(a: Vector3, b: Vector3, da: float, db: float) -> Vector3:
	return a.lerp(b,da/(da-db))

static func cut(tool: SurfaceTool, p: Array[Vector3], d: Array[float], solid: Array[int], air: Array[int],state:RefCounted=null) -> void:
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
		triangle(tool,q,r,s,outward,state)
	else:
		var a := edge(p[solid[0]],p[air[0]],d[solid[0]],d[air[0]])
		var b := edge(p[solid[0]],p[air[1]],d[solid[0]],d[air[1]])
		var c := edge(p[solid[1]],p[air[0]],d[solid[1]],d[air[0]])
		var f := edge(p[solid[1]],p[air[1]],d[solid[1]],d[air[1]])
		triangle(tool,a,b,c,outward,state)
		triangle(tool,b,f,c,outward,state)

static func triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3,state:RefCounted=null) -> void:
	var normal := (b-a).cross(c-a)
	if normal.length_squared() < 0.00000001:
		return
	# Godot treats clockwise as front facing.
	var points := [a,c,b] if normal.dot(outward)>0 else [a,b,c]
	var rock := ROCK.lerp(MOSS,clampf(outward.normalized().y,0,1))
	var middle:Vector3=(a+b+c)/3.0-outward.normalized()*.6
	if state!=null and Geology.enabled(roundi(middle.x),roundi(middle.z),state.occupied):
		var sample:Dictionary=state.geology_at(Vector3i(middle.round()))
		if float(sample.depth)>=1.4:
			var material:String=str(sample.host) if str(sample.ore).is_empty() else str(sample.ore)
			rock=Geology.color(material)
			rock.a=.35 if str(sample.ore).is_empty() else .12
	for point in points:
		var p: Vector3 = point
		var shade := 0.035 * (1.0+sin(p.x*0.56+p.z*0.71))
		tool.set_color(rock.darkened(shade))
		tool.add_vertex(p)
