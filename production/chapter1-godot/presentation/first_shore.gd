extends RefCounted
const P02=preload("res://art/p02/kit.gd")
## Authored wind-worn coast. One measured stump pinch-point rock is relocated with its solid.
const Solid = preload("res://physics/world_solids.gd")
const Art = preload("res://presentation/art.gd")
const CoastReview=preload("res://presentation/coastal_art_review.gd")
const GUIDE := [Vector2(-1,0),Vector2(2,2),Vector2(6,2.6),Vector2(9,5.7),Vector2(13,7.4),Vector2(18,10)]
const ARC_POS := Vector2(18,10)
# Move only the proven shape-index-1 obstacle away from the stump passage.
const RIDGE_ROCKS := [Vector2(4.5,7.2),Vector2(10.2,3.7),Vector2(13,9.9),Vector2(16.0,10.7),Vector2(19.0,8.0)]
const SPLIT_RIDGE := [Vector2(-11.0,-17.8),Vector2(-8.63,-18.23)]
static var ashlar_mesh: ArrayMesh
static var natural_meshes: Dictionary={}
const ROCK_VARIANTS:=3
const CAP_STONES := [
	[Vector3(-.84,2.20,0),Vector3(.72,.37,.72),"#817d76",Vector3(0,-.02,-.26)],
	[Vector3(.84,2.20,0),Vector3(.72,.37,.72),"#817d76",Vector3(0,.02,.26)],
	[Vector3(-.50,2.48,0),Vector3(.72,.42,.76),"#929081",Vector3(0,0,-.41)],
	[Vector3(.50,2.48,0),Vector3(.72,.42,.76),"#929081",Vector3(0,0,.41)],
	[Vector3(0,2.58,0),Vector3(.49,.57,.84),"#ad9d83",Vector3.ZERO],
]
static var cap_shapes: Array[ConvexPolygonShape3D] = []

static func ring(radius: Vector3, y: float) -> Array[Vector3]:
	var x := radius.x
	var z := radius.z
	var clip := 0.18
	return [Vector3(-x+clip,y,-z),Vector3(x-clip,y,-z),Vector3(x,y,-z+clip),Vector3(x,y,z-clip),
		Vector3(x-clip,y,z),Vector3(-x+clip,y,z),Vector3(-x,y,z-clip),Vector3(-x,y,-z+clip)]

static func tri(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,outward: Vector3) -> void:
	# Godot clockwise front faces. Compare the geometric normal to the desired exposed face.
	if (c-a).cross(b-a).dot(outward)<0.0:
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	else:
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)

static func stone_mesh() -> ArrayMesh:
	if ashlar_mesh != null:
		return ashlar_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings := [ring(Vector3(.39,0,.39),-.5),ring(Vector3(.5,0,.5),-.39),
		ring(Vector3(.5,0,.5),.39),ring(Vector3(.39,0,.39),.5)]
	for layer in range(3):
		for j in range(8):
			var k := (j+1)%8
			var a: Vector3 = rings[layer][j]
			var b: Vector3 = rings[layer][k]
			var c: Vector3 = rings[layer+1][k]
			var d: Vector3 = rings[layer+1][j]
			var adjust := (a+b+c+d)*.25
			adjust.y = -.30 if layer==0 else (.30 if layer==2 else 0.0)
			tri(st,a,b,c,adjust)
			tri(st,a,c,d,adjust)
	for j in range(1,7):
		tri(st,rings[0][0],rings[0][j],rings[0][j+1],Vector3.DOWN)
		tri(st,rings[3][0],rings[3][j],rings[3][j+1],Vector3.UP)
	st.generate_normals()
	ashlar_mesh = st.commit()
	return ashlar_mesh

# Original irregular closed chips for NON-colliding secondary stones only.
# Larger collidable rocks and the arch retain their existing exact mesh/hull.
static func natural_stone(variant:int) -> ArrayMesh:
	var style:int=posmod(variant,ROCK_VARIANTS)
	if natural_meshes.has(style): return natural_meshes[style]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var levels:Array[Array]=[]
	for layer in range(4):
		var row:Array[Vector3]=[]
		var radius:float=[.34,.48,.46,.29][layer]
		var height:float=[-.48,-.29,.18,.48][layer]
		for i in range(8):
			var angle:float=float(i)*TAU/8.0+float(style)*.19
			var r:float=radius*(.89+.10*sin(i*2.4+style*1.8+layer*.7))
			var offset:float=.045*sin(layer*1.5+style)
			row.append(Vector3(cos(angle)*r+offset,height+.018*sin(i*2.0+style),sin(angle)*r*(.83+.06*style)))
		levels.append(row)
	for layer in range(3):
		for i in range(8):
			var j:int=(i+1)%8
			var a:Vector3=levels[layer][i]
			var b:Vector3=levels[layer][j]
			var c:Vector3=levels[layer+1][j]
			var d:Vector3=levels[layer+1][i]
			var outward:=Vector3((a.x+b.x+c.x+d.x)*.25,0,(a.z+b.z+c.z+d.z)*.25)
			tri(st,a,b,c,outward)
			tri(st,a,c,d,outward)
	for i in range(1,7):
		tri(st,levels[0][0],levels[0][i],levels[0][i+1],Vector3.DOWN)
		tri(st,levels[3][0],levels[3][i],levels[3][i+1],Vector3.UP)
	st.generate_normals()
	var mesh:=st.commit()
	natural_meshes[style]=mesh
	return mesh

static func rock(stage: Node3D, p: Vector3,size: Vector3,tint: String,rot := Vector3.ZERO) -> void:
	var shape := Art.attach(stage,stone_mesh(),p,size,Art.surface(Color(tint),3.7,.23))
	shape.rotation = rot

static func masonry_rock(stage:Node3D,p:Vector3,size:Vector3,tint:String,rot:=Vector3.ZERO,decorative:bool=false) -> void:
	if not CoastReview.enabled and P02.fit_visual(stage,"masonry_block",p,size,rot): return
	var mesh:Mesh=CoastReview.meshes.get("Ashlar") if decorative and CoastReview.enabled else stone_mesh()
	var shape:=Art.attach(stage,mesh,p,size,Art.masonry(Color(tint)))
	shape.rotation=rot

static func geological_rock(stage:Node3D,p:Vector3,size:Vector3,tint:String,rot:Vector3,variant:int=-1) -> void:
	if not CoastReview.enabled and P02.fit_visual(stage,"coastal_slab",p,size,rot): return
	var mesh:Mesh=stone_mesh() if variant<0 else natural_stone(variant)
	var shape:=Art.attach(stage,mesh,p,size,Art.geology(Color(tint)))
	shape.rotation=rot

static func install_cap_collisions(body: StaticBody3D) -> void:
	if cap_shapes.is_empty():
		var verts: PackedVector3Array = stone_mesh().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for piece in CAP_STONES:
			var points := PackedVector3Array()
			var basis := Basis.from_euler(piece[3]).scaled_local(piece[1])
			for v in verts:
				points.append(basis*v)
			var hull := ConvexPolygonShape3D.new()
			hull.points=points
			cap_shapes.append(hull)
	for i in range(CAP_STONES.size()):
		var shape := CollisionShape3D.new()
		shape.position=CAP_STONES[i][0]
		shape.shape=cap_shapes[i]
		body.add_child(shape)

static func arch(stage: Node3D,origin: Vector3) -> void:
	for s in [-1.0,1.0]:
		masonry_rock(stage,origin+Vector3(s*1.02,.14,0),Vector3(1.14,.28,1.15),"#4d5962")
		for step in range(5):
			var shift := (sin(float(step)*2.3+s)*.030)
			var tone: String = ["#686c72","#687678","#76817a","#6a737b","#7c7c74"][step]
			masonry_rock(stage,origin+Vector3(s*.945+shift,.29+.365*step+.178,0),Vector3(.76-.012*step,.366,.72),tone,Vector3(0,shift,shift*.31))

		for face in [-1.0,1.0]:
			# Patinated bronze strips are recessed into the visible stone faces.
			Art.box(stage,origin+Vector3(s*.963,1.24,face*.365),Vector3(.076,1.43,.024),"#6a5946",.67)
			for pin in [0.76,1.39,1.93]:
				Art.box(stage,origin+Vector3(s*.963,pin,face*.381),Vector3(.105,.056,.012),"#ba9861",.49)
	for piece in CAP_STONES:
		masonry_rock(stage,origin+piece[0],piece[1],piece[2],piece[3])
	for face in [-1.0,1.0]:
		Art.box(stage,origin+Vector3(0,2.53,face*.43),Vector3(.21,.21,.032),"#c19a61",.55).rotation.z=PI*.25
		Art.box(stage,origin+Vector3(0,2.53,face*.45),Vector3(.096,.096,.021),"#446465",.52).rotation.z=PI*.25
		Art.ruin_motif(stage,origin+Vector3(0,2.53,face*.469),Vector3(0,0 if face>0 else PI,0),.66)
	# Threshold is flush with the path. Decorative only, no phantom step into the seal.
	masonry_rock(stage,origin+Vector3(0,-.075,0.30),Vector3(1.37,.15,1.74),"#726e64")

static func split_ridge(game: Node3D,stage: Node3D) -> void:
	var terrain := Solid.body(stage,"SplitRidgeStone")
	var verts: PackedVector3Array=stone_mesh().surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for j in range(SPLIT_RIDGE.size()):
		var p: Vector2=SPLIT_RIDGE[j]
		var y: float=game.ground(p.x,p.y)
		var foot:=Vector3(p.x,y,p.y)
		for i in range(3):
			var h := float(i)
			var size := Vector3(2.70-h*.61,1.41-h*.12,2.40-h*.43)*(1.0 if j==0 else .76)
			var rot := Vector3(.12+.065*h,.36+.44*j,.09-h*.105)
			var pos := foot+Vector3(h*(.12 if j==0 else -.12),.32+h*(1.0 if j==0 else .73),h*.15)
			geological_rock(stage,pos,size,["#55636b","#727c77","#a1957a"][i],rot)
			var points:=PackedVector3Array()
			var shape_basis:=Basis.from_euler(rot).scaled_local(size)
			for v in verts:
				points.append(shape_basis*v)
			var hull:=ConvexPolygonShape3D.new()
			hull.points=points
			var collider:=CollisionShape3D.new()
			collider.position=pos
			collider.shape=hull
			terrain.add_child(collider)

static func art_for(game: Node3D,scene: Node3D) -> Node3D:
	var stage := Node3D.new()
	stage.name = "FirstShore_Art"
	scene.add_child(stage)
	for i in range(GUIDE.size()-1):
		var a: Vector2 = GUIDE[i]
		var b: Vector2 = GUIDE[i+1]
		var side := (b-a).normalized().orthogonal()
		for j in range(3):
			var f := .24+j*.241+sin(i*1.4+j*2.1)*.067
			var p := a.lerp(b,f)+side*((1.27+.28*sin(j+i*2.0))*(1.0 if (i+j)%2==0 else -1.0))
			var y: float = game.ground(p.x,p.y)
			# Reuse selected existing low roadside stones as buried worked fragments.
			if j==1 and i in [1,3,4]:
				masonry_rock(stage,Vector3(p.x,y+.025,p.y),Vector3(.42,.15,.30),"#777d70",Vector3(.08*j,i+j*.42,.06*i),true)
			else:
				geological_rock(stage,Vector3(p.x,y+.038,p.y),Vector3(.30+j*.12,.19,.30),["#6c7474","#83816e","#595f68"][(i+j)%3],Vector3(.08*j,i+j*.42,.06*i),i+j)
	# Bronze waymarks at the turns: chevrons indicate the next leg, not colour alone.
	for index in [1,3,4]:
		var at: Vector2 = GUIDE[index]
		var leg: Vector2 = (GUIDE[index+1]-at).normalized()
		var p := at+leg.orthogonal()*1.37
		var y: float = game.ground(p.x,p.y)
		var sign_root := Node3D.new()
		sign_root.position=Vector3(p.x,y,p.y)
		sign_root.rotation.y=atan2(-leg.x,-leg.y)
		stage.add_child(sign_root)
		masonry_rock(sign_root,Vector3(0,.10,0),Vector3(.42,.25,.38),"#5f6867")
		Art.box(sign_root,Vector3(0,.23,0),Vector3(.26,.031,.26),"#506c67",.44)
		Art.ruin_motif(sign_root,Vector3(0,.253,0),Vector3(-PI*.5,0,0),.86)
	var ridge_rocks := Solid.body(stage,"RidgeBoulders")
	for p: Vector2 in RIDGE_ROCKS:
		var y: float = game.ground(p.x,p.y)
		geological_rock(stage,Vector3(p.x,y+.49,p.y),Vector3(1.28,1.16,1.19),"#596970",Vector3(.12,p.x,.19))
		geological_rock(stage,Vector3(p.x-.34,y+.16,p.y+.27),Vector3(.75,.44,.66),"#718170",Vector3(-.18,p.x*.31,.06),roundi(p.x))
		Solid.box(ridge_rocks,Vector3(p.x,y+.51,p.y),Vector3(.81,1.02,.78))
	split_ridge(game,stage)
	arch(stage,Vector3(ARC_POS.x,game.ground(ARC_POS.x,ARC_POS.y),ARC_POS.y))
	return stage
