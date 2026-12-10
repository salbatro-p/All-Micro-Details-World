extends RefCounted
## A deterministic, sparse coastal flood graph for the edited density lattice.
## The undeformed ocean is the reservoir; sealed hollows do not get water from their altitude.
const Tide = preload("res://physics/ocean_motion.gd")
const BOTTOM := -3
const MASK_SIDE := 160
const FACES := [Vector3i.LEFT,Vector3i.RIGHT,Vector3i.FORWARD,Vector3i.BACK,Vector3i.DOWN,Vector3i.UP]
var state: RefCounted
var domain: Dictionary = {}
var flooded: Dictionary = {}
var surge: Dictionary = {}
var columns: Dictionary = {}
var excavated_columns:Dictionary={}
var age := 10.0
# Transaction-local lattice cache. Runtime probes always sample live density.
var vertex_cache: Dictionary = {}
var caching_vertices := false

func point(cell: Vector3i) -> Vector3:
	return Vector3(cell)+Vector3(0.5,0.10 if cell.y==0 else 0.5,0.5)

func sample_vertex(p: Vector3i) -> float:
	if not caching_vertices:
		return state.volume_value(p,state.height(p.x,p.z,state.occupied))
	if vertex_cache.has(p):
		return vertex_cache[p]
	var value: float=state.volume_value(p,state.height(p.x,p.z,state.occupied))
	vertex_cache[p]=value
	return value

func density(p: Vector3) -> float:
	# Same six tetrahedra/diagonal as Volume.mesh_for, not trilinear interpolation.
	var base := Vector3i(floori(p.x),floori(p.y),floori(p.z))
	var f := p-Vector3(base)
	var a := Vector3i.RIGHT
	var b := Vector3i.UP
	var u := f.x
	var v := f.y
	var w := f.z
	if f.x>=f.y and f.x>=f.z:
		if f.z>f.y:
			b = Vector3i.BACK
			v = f.z
			w = f.y
	elif f.y>=f.z:
		a = Vector3i.UP
		b = Vector3i.RIGHT if f.x>=f.z else Vector3i.BACK
		u = f.y
		v = maxf(f.x,f.z)
		w = minf(f.x,f.z)
	else:
		a = Vector3i.BACK
		b = Vector3i.RIGHT if f.x>=f.y else Vector3i.UP
		u = f.z
		v = maxf(f.x,f.y)
		w = minf(f.x,f.y)
	return (1.0-u)*sample_vertex(base)+(u-v)*sample_vertex(base+a)+(v-w)*sample_vertex(base+a+b)+w*sample_vertex(base+Vector3i.ONE)

func terrain_height(p: Vector3, original: bool) -> float:
	var x := floori(p.x)
	var z := floori(p.z)
	var fx := p.x-x
	var fz := p.z-z
	var h: Array[float] = []
	for offset: Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
		if original:
			h.append(state.baseline(x+offset.x,z+offset.y,state.occupied))
		else:
			h.append(state.height(x+offset.x,z+offset.y,state.occupied))
	return h[0]+fx*(h[1]-h[0])+fz*(h[2]-h[0]) if fx+fz<=1.0 else h[3]+(1.0-fx)*(h[2]-h[3])+(1.0-fz)*(h[1]-h[3])

func rebuild(source: RefCounted, animate: bool) -> void:
	state = source
	var old := flooded
	domain = {}
	flooded = {}
	surge.clear()
	columns.clear()
	excavated_columns.clear()
	age = 0.0 if animate else 10.0
	for key: String in state.world().volume:
		var p := key.split(":")
		var at:=Vector3i(int(p[0]),int(p[1]),int(p[2]))
		for dx:int in [-1,0]:
			for dz:int in [-1,0]:excavated_columns[Vector2i(at.x+dx,at.z+dz)]=true
		add_vertex(at)
	for key: String in state.world().terrain:
		var p := key.split(":")
		for y in range(BOTTOM,2):
			add_vertex(Vector3i(int(p[0]),y,int(p[1])))
	caching_vertices = true
	var open_cells: Dictionary = {}
	var queue: Array[Vector3i] = []
	for cell: Vector3i in domain:
		if density(point(cell)) < -0.012:
			open_cells[cell] = true
	for cell: Vector3i in open_cells:
		for direction: Vector3i in FACES:
			var neighbor := cell+direction
			# No invisible source directly above a cave, or below the modeled bed.
			if neighbor.y>0 or neighbor.y<BOTTOM or domain.has(neighbor):
				continue
			var sea := point(neighbor)
			if maxf(terrain_height(sea,true),terrain_height(sea,false)) >= sea.y-0.025:
				continue
			if not passable(cell,neighbor):
				continue
			flooded[cell] = true
			queue.append(cell)
			if animate and not old.has(cell):
				surge[cell] = Vector3(-direction)
			break
	var head := 0
	while head<queue.size():
		var cell := queue[head]
		head += 1
		for direction: Vector3i in FACES:
			var next := cell+direction
			if not open_cells.has(next) or flooded.has(next) or not passable(cell,next):
				continue
			flooded[next] = true
			queue.append(next)
			if animate and not old.has(next):
				surge[next] = Vector3(direction)

	caching_vertices = false
	vertex_cache.clear()

func add_vertex(p: Vector3i) -> void:
	for dy in [-1,0]:
		var y: int = p.y+dy
		if y<BOTTOM or y>0:
			continue
		for dx in [-1,0]:
			for dz in [-1,0]:
				var cell := Vector3i(p.x+dx,y,p.z+dz)
				domain[cell] = true
				columns[Vector2i(cell.x,cell.z)] = true

func passable(a: Vector3i,b: Vector3i) -> bool:
	var start := point(a)
	var end := point(b)
	for t in [0.25,0.5,0.75]:
		if density(start.lerp(end,t)) >= -0.012:
			return false
	return true

func edited(p: Vector3) -> bool:
	var at:=Vector2i(floori(p.x),floori(p.z))
	return columns.has(at) or excavated_columns.has(at) or (state!=null and state.cave_column(at))

func contains(p: Vector3) -> bool:
	if p.y>=Tide.SURFACE or state==null:
		return false
	var cell := Vector3i(floori(p.x),floori(p.y),floori(p.z))
	if domain.has(cell):
		return flooded.has(cell) and density(p)<-0.014
	return not edited(p) and terrain_height(p,false)<p.y+0.035 or edited(p) and maxf(terrain_height(p,true),terrain_height(p,false))<p.y+0.035 and density(p)<-0.014

func floor_below(p: Vector3, fallback: float) -> float:
	if not edited(p):
		return fallback
	# A player's point can be beneath a roof; sample below their feet, not from the sky.
	for i in range(22):
		var sample := p-Vector3.UP*(float(i)*0.20)
		if density(sample)>=0.0:
			return sample.y+0.10
	return p.y-4.4

func current(p: Vector3) -> Vector3:
	if age>3.0 or surge.is_empty() or not contains(p):
		return Vector3.ZERO
	var cell := Vector3i(floori(p.x),floori(p.y),floori(p.z))
	return Vector3(surge.get(cell,Vector3.ZERO))*maxf(0.0,0.75-age*0.25)

func surface_mask(origin: Vector2i) -> Image:
	var pixels := PackedByteArray()
	pixels.resize(MASK_SIDE*MASK_SIDE)
	pixels.fill(255)
	for col: Vector2i in columns:
		var d := col-origin
		if d.x<0 or d.y<0 or d.x>=MASK_SIDE or d.y>=MASK_SIDE:
			continue
		var cell := Vector3i(col.x,0,col.y)
		if domain.has(cell) and not flooded.has(cell):
			pixels[d.y*MASK_SIDE+d.x] = 0
	return Image.create_from_data(MASK_SIDE,MASK_SIDE,false,Image.FORMAT_R8,pixels)
