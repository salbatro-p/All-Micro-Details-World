extends RefCounted
## Gameplay-scale vegetation zoning based on the actual piecewise-linear terrain.
## Treeline values are artistic biome parameters, not real climate thresholds.
const TREE_GRADE:=.62 # ~31.8 degrees
const COVER_GRADE:=.80 # ~38.7 degrees
static func allowed(height:float,grade:float,tree:bool,starter:bool)->bool:
	var limit:float=(78.0 if starter else 170.0) if tree else (105.0 if starter else 240.0)
	return is_finite(height) and is_finite(grade) and height>.6 and height<limit and grade<=(TREE_GRADE if tree else COVER_GRADE)

static func cell_grade(state:RefCounted,x:int,z:int)->float:
	var a:float=state.height(x,z,state.occupied)
	var b:float=state.height(x+1,z,state.occupied)
	var c:float=state.height(x,z+1,state.occupied)
	var d:float=state.height(x+1,z+1,state.occupied)
	# The same diagonal as HeightMesh: (a,b,c) and (b,d,c).
	return maxf(Vector2(b-a,c-a).length(),Vector2(d-c,d-b).length())

static func at_site(state:RefCounted,x:float,z:float,height:float,tree:bool)->bool:
	var starter:bool=state.occupied=="overworld" and Vector2(x,z).length()<310.0
	var limit:float=(78.0 if starter else 170.0) if tree else (105.0 if starter else 240.0)
	if height<=.6 or height>=limit:return false
	var ix:=floori(x)
	var iz:=floori(z)
	if state.cave_column(Vector2i(ix,iz)):return false
	var grade:=cell_grade(state,ix,iz)
	if not allowed(height,grade,tree,starter):return false
	if tree:
		# The root footprint may straddle a cell boundary: inspect the neighbouring
		# triangles it actually overlaps instead of planting on the cliff edge.
		for dz:int in range(floori(z-.32),floori(z+.32)+1):
			for dx:int in range(floori(x-.32),floori(x+.32)+1):
				if (dx!=ix or dz!=iz) and not allowed(height,cell_grade(state,dx,dz),true,starter):return false
	return true

# The heightfield can remain above a tunnel or excavated opening. Check the
# actual tetrahedral density beneath all root-footprint points, including draft
# edits prepared asynchronously. No trees balanced on a single solid vertex.
static func supported(sample:RefCounted,base:Vector3,radius:float=.32)->bool:
	for offset:Vector2 in [Vector2.ZERO,Vector2(radius,0),Vector2(-radius,0),Vector2(0,radius),Vector2(0,-radius)]:
		var at:=base+Vector3(offset.x,-.28,offset.y)
		if sample.density(at)<.015:return false
	return true
