extends RefCounted
## Marching tetrahedra on a shared integer lattice. Positive density is solid.
const MIN_Y := -7
const MAX_Y := 17
const CORNERS := [Vector3i(0,0,0),Vector3i(1,0,0),Vector3i(1,1,0),Vector3i(0,1,0),
	Vector3i(0,0,1),Vector3i(1,0,1),Vector3i(1,1,1),Vector3i(0,1,1)]
const TETS := [[0,1,2,6],[0,2,3,6],[0,3,7,6],[0,7,4,6],[0,4,5,6],[0,5,1,6]]

static func mesh_for(state: RefCounted, start: Vector2i, width: int) -> ArrayMesh:
	var world: String = state.occupied
	var side:=width+1
	var layers:=MAX_Y-MIN_Y+1
	var row:=side*layers
	var grid:=PackedFloat64Array()
	grid.resize(side*row)
	for z in range(side):
		for x in range(side):
			var wx:=start.x+x
			var wz:=start.y+z
			var surface: float=state.height(wx,wz,world)
			var index:=z*row+x*layers
			for y in range(layers):
				grid[index+y]=state.volume_value(Vector3i(wx,MIN_Y+y,wz),surface)
	var offsets:=PackedInt32Array([0,layers,layers+1,1,row,row+layers,row+layers+1,row+1])
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	var ps: Array[Vector3]=[]
	ps.resize(8)
	var ds: Array[float]=[]
	ds.resize(8)
	for z in range(width):
		for x in range(width):
			var column:=z*row+x*layers
			for y in range(layers-1):
				var index:=column+y
				var mask:=0
				for j in range(8):
					var density: float=grid[index+offsets[j]]
					ds[j]=density
					if density>0.0:
						mask|=1<<j
				if mask==0 or mask==255:
					continue
				var origin:=Vector3i(start.x+x,MIN_Y+y,start.y+z)
				for j in range(8):
					ps[j]=Vector3(origin+CORNERS[j])
				for tet in TETS:
					cut(tool,ps,ds,tet)
	tool.index()
	tool.generate_normals()
	return tool.commit()


static func edge(a: Vector3, b: Vector3, da: float, db: float) -> Vector3:
	return a.lerp(b,da/(da-db))

static func cut(tool: SurfaceTool, p: Array[Vector3], d: Array[float], tet: Array) -> void:
	var solid: Array[int] = []
	var air: Array[int] = []
	for id in tet:
		if d[id] > 0.0:
			solid.append(id)
		else:
			air.append(id)
	if air.is_empty() or solid.is_empty():
		return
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
		var points: Array[Vector3] = []
		for other in others:
			points.append(edge(p[one],p[other],d[one],d[other]))
		triangle(tool,points[0],points[1],points[2],outward)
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
	for point in points:
		var p: Vector3 = point
		var rock := Color("#5b5651").lerp(Color("#6c7956"),clampf(outward.normalized().y,0,1))
		var shade := 0.035 * (1.0+sin(p.x*0.56+p.z*0.71))
		tool.set_color(rock.darkened(shade))
		tool.add_vertex(p)
