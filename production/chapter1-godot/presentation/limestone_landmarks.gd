extends RefCounted
## Original limestone landmarks, canonical overworld. Exact static mesh collision.
const Art=preload("res://presentation/art.gd")
const Shore=preload("res://presentation/first_shore.gd")
const Solid=preload("res://physics/world_solids.gd")
const ARC_CENTER:=Vector2(37,26)
const ARC_YAW:=.96
const ARC_SEGMENTS:=24
const SIDES:=16
const STACK_CENTER:=Vector2(55,55)
static var arch_mesh:ArrayMesh
static var stack_mesh:ArrayMesh

static func arch_center(i:int) -> Vector3:
	if i==0: return Vector3(6,-3,0)
	if i==ARC_SEGMENTS+2: return Vector3(-6,-3,0)
	var t:float=PI*float(i-1)/float(ARC_SEGMENTS)
	return Vector3(6*cos(t),3.4+7.0*sin(t),.40*sin(t*2.0))

static func arch_ring(i:int) -> Array[Vector3]:
	var t:float=PI*clampf(float(i-1)/float(ARC_SEGMENTS),0.0,1.0)
	var radial:=Vector3(cos(t),sin(t),0)
	var center:=arch_center(i)
	var thick:float=1.70+.30*sin(t*4.0+.8)+.23*cos(t*7.0)
	if i==0 or i==ARC_SEGMENTS+2: thick*=1.16
	var points:Array[Vector3]=[]
	for j in range(SIDES):
		var a:float=TAU*float(j)/float(SIDES)
		var edge:float=1.0+.11*sin(a*5.0+i*.43)+.075*cos(a*3.0-i*.8)
		points.append(center+radial*(cos(a)*thick*edge)+Vector3(0,0,sin(a)*(1.68+.32*cos(t*3.0))*edge))
	return points

static func natural_arch() -> ArrayMesh:
	if arch_mesh!=null: return arch_mesh
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings:Array[Array]=[]
	for i in range(ARC_SEGMENTS+3): rings.append(arch_ring(i))
	for i in range(rings.size()-1):
		var center:Vector3=(arch_center(i)+arch_center(i+1))*.5
		for j in range(SIDES):
			var k:int=(j+1)%SIDES
			var a:Vector3=rings[i][j]
			var b:Vector3=rings[i][k]
			var c:Vector3=rings[i+1][k]
			var d:Vector3=rings[i+1][j]
			var outward:Vector3=(a+b+c+d)*.25-center
			Shore.tri(st,a,b,c,outward)
			Shore.tri(st,a,c,d,outward)
	for j in range(SIDES):
		var k:int=(j+1)%SIDES
		Shore.tri(st,arch_center(0),rings[0][j],rings[0][k],Vector3.DOWN)
		Shore.tri(st,arch_center(ARC_SEGMENTS+2),rings[-1][j],rings[-1][k],Vector3.DOWN)
	st.generate_normals()
	arch_mesh=st.commit()
	return arch_mesh

static func sea_stack() -> ArrayMesh:
	if stack_mesh!=null: return stack_mesh
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rings:Array[Array]=[]
	var heights:Array[float]=[-3.0,-.8,.45,2.5,4.0,5.9,7.2,8.3,9.0]
	var radii:Array[float]=[3.2,3.7,3.45,2.85,3.1,2.55,2.20,2.42,1.55]
	for i in range(heights.size()):
		var row:Array[Vector3]=[]
		for j in range(SIDES):
			var a:float=TAU*float(j)/float(SIDES)
			var edge:float=radii[i]*(1.0+.14*sin(a*5.0+.25*i)+.11*cos(a*3.0-.31*i))
			row.append(Vector3(cos(a)*edge+.12*i,heights[i]+.18*sin(a*3.0+i*.7),sin(a)*edge*.81))
		rings.append(row)
	for i in range(rings.size()-1):
		for j in range(SIDES):
			var k:int=(j+1)%SIDES
			var a:Vector3=rings[i][j]
			var b:Vector3=rings[i][k]
			var c:Vector3=rings[i+1][k]
			var d:Vector3=rings[i+1][j]
			# Ring order is clockwise from above; keep topology consistent even at concave flutes.
			for v:Vector3 in [a,b,c,a,c,d]:
				st.add_vertex(v)
	for j in range(SIDES):
		var k:int=(j+1)%SIDES
		for v:Vector3 in [Vector3(0,heights[0],0),rings[0][k],rings[0][j]]:
			st.add_vertex(v)
		for v:Vector3 in [Vector3(.12*(heights.size()-1),heights[-1],0),rings[-1][j],rings[-1][k]]:
			st.add_vertex(v)
	st.generate_normals()
	stack_mesh=st.commit()
	return stack_mesh

# Leave earlier player construction and terrain edits untouched.
static func compatible(state:RefCounted,center:Vector2,radius:float) -> bool:
	var w:Dictionary=state.world()
	for record:Dictionary in w.get("construction",{}).values():
		if Vector2(float(record.x)*2.0,float(record.z)*2.0).distance_to(center)<radius+2.0: return false
	for key:String in w.get("terrain",{}):
		var parts:PackedStringArray=key.split(":")
		if parts.size()==2 and Vector2(float(parts[0]),float(parts[1])).distance_to(center)<radius: return false
	for key:String in w.get("volume",{}):
		var parts:PackedStringArray=key.split(":")
		if parts.size()==3 and Vector2(float(parts[0]),float(parts[2])).distance_to(center)<radius: return false
	return true

static func solid_mesh(parent:Node3D,label:String,mesh:ArrayMesh,at:Vector3,yaw:float) -> Node3D:
	var body:=Solid.body(parent,label)
	body.position=at
	body.rotation.y=yaw
	Art.attach(body,mesh,Vector3.ZERO,Vector3.ONE,Art.geology(Color("#c3bca4")))
	var collider:=CollisionShape3D.new()
	var shape:=mesh.create_trimesh_shape()
	shape.backface_collision=true
	collider.shape=shape
	body.add_child(collider)
	return body

static func place(game:Node3D,root:Node3D) -> void:
	var arch_basis:=Basis(Vector3.UP,ARC_YAW)
	var foot_a:=arch_basis*Vector3(6,0,0)
	var foot_b:=arch_basis*Vector3(-6,0,0)
	var ya:float=game.ground(ARC_CENTER.x+foot_a.x,ARC_CENTER.y+foot_a.z)
	var yb:float=game.ground(ARC_CENTER.x+foot_b.x,ARC_CENTER.y+foot_b.z)
	var y:float=maxf(ya,yb)
	var pos:=Vector3(ARC_CENTER.x,y,ARC_CENTER.y)
	var local:Vector3=arch_basis.inverse()*(game.player.position-pos)
	var player_clear:bool=absf(local.z)>2.6 or absf(local.x)<3.1 or absf(local.x)>9.1 or local.y>12.8 or local.y< -3.5
	if absf(ya-yb)<2.4 and minf(ya,yb)>.35 and player_clear and compatible(game.state,ARC_CENTER,10.0):
		solid_mesh(root,"LimestoneNaturalArch",natural_arch(),pos,ARC_YAW)
	var floor_y:float=game.ground(STACK_CENTER.x,STACK_CENTER.y)
	var stack_pos:=Vector3(STACK_CENTER.x,minf(.15,floor_y+.8),STACK_CENTER.y)
	var clear:bool=Vector2(game.player.position.x,game.player.position.z).distance_to(STACK_CENTER)>5.5 or game.player.position.y>stack_pos.y+10.0
	if floor_y> -2.8 and floor_y<1.0 and clear and compatible(game.state,STACK_CENTER,5.5):
		solid_mesh(root,"LimestoneSeaStack",sea_stack(),stack_pos,.27)
