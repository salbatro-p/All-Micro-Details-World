extends Node3D
## Smooth scalar-field terrain candidate; fixed resolution, bounded synchronous queue.
const N: int = 16
const RADIUS: int = 2
const LOW: int = -16
const HIGH: int = 32
const LIMIT: int = 200000
const CORNERS = [Vector3i(0,0,0),Vector3i(1,0,0),Vector3i(1,1,0),Vector3i(0,1,0),Vector3i(0,0,1),Vector3i(1,0,1),Vector3i(1,1,1),Vector3i(0,1,1)]
const TETS = [[0,5,1,6],[0,1,2,6],[0,2,3,6],[0,3,7,6],[0,7,4,6],[0,4,5,6]]
var seed_value: int = 42
var deltas: Dictionary = {}
var chunks: Dictionary = {}
var queue: Array[Vector2i] = []
var wanted: Dictionary = {}
var center := Vector2i(999999,999999)
var material := StandardMaterial3D.new()
var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()

func configure(s: int) -> void:
	seed_value=s
	noise.seed=s
	noise.frequency=0.0035
	noise.fractal_octaves=3
	detail.seed=s ^ 7321
	detail.frequency=0.04
	detail.fractal_octaves=2
	material.vertex_color_use_as_albedo=true
	material.roughness=0.95

func ground(x: float,z: float) -> float:
	var islands: float= noise.get_noise_2d(x,z)*35.0-3.0
	var home: float=10.0-Vector2(x,z).length()*0.13
	return clampf(maxf(islands,home)+detail.get_noise_2d(x,z)*2.5,LOW+3,HIGH-4)

func baseline(p: Vector3i) -> float:
	return clampf(ground(p.x,p.z)-p.y,-8.0,8.0)

func density(p: Vector3i) -> float:
	if deltas.has(p): return float(deltas[p])
	return baseline(p)

func cell_at(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/N),floori(p.z/N))

func update_stream(p: Vector3) -> void:
	var c := cell_at(p)
	if c==center:
		return
	center=c
	wanted.clear()
	queue.clear()
	for x in range(c.x-RADIUS,c.x+RADIUS+1):
		for z in range(c.y-RADIUS,c.y+RADIUS+1):
			wanted[Vector2i(x,z)]=true
	for key in chunks.keys():
		if not wanted.has(key):
			chunks[key].queue_free()
			chunks.erase(key)
	for key in wanted.keys():
		if not chunks.has(key):
			queue.append(key)
	queue.sort_custom(func(a:Vector2i,b:Vector2i): return a.distance_squared_to(c)<b.distance_squared_to(c))

func stream_step() -> void:
	if not queue.is_empty():
		var key: Vector2i=queue.pop_front()
		if wanted.has(key) and not chunks.has(key):
			build_chunk(key)

func build_chunk(k:Vector2i) -> void:
	if chunks.has(k):
		chunks[k].free()
		chunks.erase(k)
	var verts: PackedVector3Array=mesh_vertices(k)
	var holder := Node3D.new()
	holder.name="Chunk_%s_%s" % [k.x,k.y]
	add_child(holder)
	chunks[k]=holder
	if verts.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,verts.size(),3):
		# Godot front faces are clockwise; emitted vertices face toward empty density.
		var normal: Vector3=(verts[i+2]-verts[i]).cross(verts[i+1]-verts[i]).normalized()
		for j in range(3):
			var p: Vector3=verts[i+j]
			var grass: Color=Color("#638d69").lerp(Color("#477e70"),clampf((detail.get_noise_2d(p.x,p.z)+1.0)*0.5,0.0,1.0))
			var rock: Color=Color("#846d58").lerp(Color("#344b54"),clampf((p.y+12.0)/40.0,0.0,1.0))
			st.set_color(grass if normal.y>0.55 and p.y>0.0 else rock)
			st.set_normal(normal)
			st.add_vertex(p)
	var mesh: ArrayMesh=st.commit()
	var instance := MeshInstance3D.new()
	instance.mesh=mesh
	instance.material_override=material
	holder.add_child(instance)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape=mesh.create_trimesh_shape()
	body.add_child(shape)
	holder.add_child(body)

func intersect(a:Vector3,b:Vector3,da:float,db:float) -> Vector3:
	return a.lerp(b,da/(da-db))

func emit(out:PackedVector3Array,a:Vector3,b:Vector3,c:Vector3,empty:Vector3) -> void:
	var cross := (c-a).cross(b-a)
	if cross.length_squared()<0.00000001:
		return
	if cross.dot(empty-(a+b+c)/3.0)<0.0:
		out.append_array(PackedVector3Array([a,c,b]))
	else:
		out.append_array(PackedVector3Array([a,b,c]))

func mesh_vertices(k:Vector2i) -> PackedVector3Array:
	var out := PackedVector3Array()
	var cache: Dictionary={}
	var ox: int=k.x*N
	var oz: int=k.y*N
	for x in range(ox,ox+N+1):
		for z in range(oz,oz+N+1):
			var h:float=ground(x,z)
			for y in range(LOW,HIGH+1):
				var p := Vector3i(x,y,z)
				cache[p]=float(deltas[p]) if deltas.has(p) else clampf(h-y,-8.0,8.0)
	for x in range(ox,ox+N):
		for y in range(LOW,HIGH):
			for z in range(oz,oz+N):
				var p := Vector3i(x,y,z)
				var ds: Array[float]=[]
				var ps: Array[Vector3]=[]
				var solid: int=0
				for corner in CORNERS:
					var q: Vector3i=p+corner
					var d: float=cache[q]
					ds.append(d)
					ps.append(Vector3(q))
					if d>0.0: solid+=1
				if solid==0 or solid==8:
					continue
				for tet in TETS:
					var inside: Array[int]=[]
					var outside: Array[int]=[]
					for idx in tet:
						if ds[idx]>0.0: inside.append(idx)
						else: outside.append(idx)
					if inside.is_empty() or outside.is_empty():
						continue
					var e: Vector3=Vector3.ZERO
					for i in outside: e+=ps[i]
					e/=float(outside.size())
					if inside.size()==1:
						var a: int=inside[0]
						var v: Array[Vector3]=[]
						for b in outside: v.append(intersect(ps[a],ps[b],ds[a],ds[b]))
						emit(out,v[0],v[1],v[2],e)
					elif outside.size()==1:
						var b: int=outside[0]
						var v: Array[Vector3]=[]
						for a in inside: v.append(intersect(ps[a],ps[b],ds[a],ds[b]))
						emit(out,v[0],v[1],v[2],e)
					else:
						var a: int=inside[0]
						var b: int=inside[1]
						var c: int=outside[0]
						var d: int=outside[1]
						var ac:=intersect(ps[a],ps[c],ds[a],ds[c])
						var ad:=intersect(ps[a],ps[d],ds[a],ds[d])
						var bc:=intersect(ps[b],ps[c],ds[b],ds[c])
						var bd:=intersect(ps[b],ps[d],ds[b],ds[d])
						emit(out,ac,ad,bc,e)
						emit(out,ad,bd,bc,e)
	return out

func edit(p:Vector3, radius:float, fill:bool, stock:int) -> Dictionary:
	if not p.is_finite() or not is_finite(radius) or radius<=0.0 or radius>4.0 or stock<0 or absf(p.x)>999900.0 or absf(p.z)>999900.0:
		return {"ok":false,"reason":"Invalid edit request"}
	var updates: Dictionary={}
	var removed: int=0
	var added: int=0
	var dirty: Dictionary={}
	for x in range(floori(p.x-radius-1),ceili(p.x+radius+1)+1):
		for y in range(floori(p.y-radius-1),ceili(p.y+radius+1)+1):
			for z in range(floori(p.z-radius-1),ceili(p.z+radius+1)+1):
				var q:=Vector3i(x,y,z)
				var old:=density(q)
				var d:=radius-Vector3(q).distance_to(p)
				if d<=-1.0: continue
				var next:=clampf(maxf(old,d) if fill else minf(old,-d),-8.0,8.0)
				if is_equal_approx(old,next): continue
				if y<=LOW+1 or y>=HIGH-1 or Vector2(x,z).length()<5.0:
					return {"ok":false,"reason":"Protected spawn or vertical limit"}
				if old>0.0 and next<=0.0: removed+=1
				if old<=0.0 and next>0.0: added+=1
				updates[q]=next
				for ox in [-1,0]:
					for oz in [-1,0]:
						dirty[Vector2i(floori(float(x+ox)/N),floori(float(z+oz)/N))]=true
	if updates.is_empty():
		return {"ok":false,"reason":"No change"}
	if stock+removed<added or deltas.size()+updates.size()>LIMIT:
		return {"ok":false,"reason":"Insufficient material or delta budget"}
	for q in updates:
		if is_equal_approx(float(updates[q]),baseline(q)):
			deltas.erase(q)
		else:
			deltas[q]=updates[q]
	# Synchronous replacement for collision correctness in this bounded candidate.
	for key in dirty.keys():
		if chunks.has(key): build_chunk(key)
	return {"ok":true,"stock":stock+removed-added,"removed":removed,"added":added}

func serialize() -> Array:
	var rows: Array=[]
	for k in deltas:
		rows.append([k.x,k.y,k.z,deltas[k]])
	return rows

func restore(rows:Array) -> bool:
	if rows.size()>LIMIT: return false
	var temp: Dictionary={}
	for row in rows:
		if not row is Array or row.size()!=4: return false
		for v in row:
			if not (v is float or v is int) or not is_finite(float(v)): return false
		if absf(float(row[0]))>1000000 or absf(float(row[2]))>1000000 or row[1]<=LOW or row[1]>=HIGH or absf(float(row[3]))>8.0: return false
		for i in range(3):
			if float(row[i])!=floorf(float(row[i])): return false
		var k:=Vector3i(int(row[0]),int(row[1]),int(row[2]))
		if temp.has(k) or Vector2(k.x,k.z).length()<5.0: return false
		temp[k]=float(row[3])
	deltas=temp
	return true
