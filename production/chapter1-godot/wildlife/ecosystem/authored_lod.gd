extends RefCounted
## Opt-in authored LOD mesh switching. Keep the original animated skeleton/skin.
const FLAG="--p05-authored-lod"
const METADATA=&"p05_authored_lod"
static func first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D: return node
	for child in node.get_children():
		var result:=first_mesh(child)
		if result!=null: return result
	return null

static func compatible(a: MeshInstance3D,b: MeshInstance3D) -> bool:
	if a==null or b==null or a.mesh==null or b.mesh==null or a.skin==null or b.skin==null: return false
	if a.mesh.get_surface_count()!=b.mesh.get_surface_count(): return false
	if a.skin.get_bind_count()!=b.skin.get_bind_count(): return false
	for i in range(a.skin.get_bind_count()):
		if a.skin.get_bind_name(i)!=b.skin.get_bind_name(i) or a.skin.get_bind_bone(i)!=b.skin.get_bind_bone(i): return false
		if not a.skin.get_bind_pose(i).is_equal_approx(b.skin.get_bind_pose(i)): return false
	var sa:=a.get_node_or_null(a.skeleton) as Skeleton3D
	var sb:=b.get_node_or_null(b.skeleton) as Skeleton3D
	if sa==null or sb==null or sa.get_bone_count()!=sb.get_bone_count(): return false
	for i in range(sa.get_bone_count()):
		if sa.get_bone_name(i)!=sb.get_bone_name(i) or sa.get_bone_parent(i)!=sb.get_bone_parent(i): return false
		if not sa.get_bone_rest(i).is_equal_approx(sb.get_bone_rest(i)): return false
	# Geometry stays in the original mesh-instance coordinate system.
	return a.transform.is_equal_approx(b.transform)

static func mesh_count(node: Node) -> int:
	var total:=1 if node is MeshInstance3D else 0
	for child in node.get_children(): total+=mesh_count(child)
	return total

static func setup(actor: Node3D,path: String) -> bool:
	if not FLAG in OS.get_cmdline_user_args(): return false
	return setup_review(actor,path)

## Explicit test entry point; does not enable the runtime feature.
static func setup_review(actor: Node3D,path: String) -> bool:
	if actor==null or not path.ends_with(".glb"): return false
	if mesh_count(actor)!=1: return false
	var target:=first_mesh(actor)
	if target==null or target.mesh==null: return false
	var meshes: Array[Mesh]=[target.mesh]
	for level in [1,2]:
		var p:=path.trim_suffix(".glb")+"_lod%d.glb"%level
		if not ResourceLoader.exists(p,"PackedScene"): return false
		var packed:=ResourceLoader.load(p,"PackedScene",ResourceLoader.CACHE_MODE_REUSE) as PackedScene
		if packed==null: return false
		var candidate:=packed.instantiate()
		var alternate:=first_mesh(candidate)
		var ok:=mesh_count(candidate)==1 and compatible(target,alternate)
		if ok: meshes.append(alternate.mesh)
		candidate.free()
		if not ok: return false
	actor.set_meta(METADATA,{"target":target,"meshes":meshes,"level":0,"left":0.0})
	return true

static func select_level(distance: float,previous: int) -> int:
	match previous:
		0: return 2 if distance>36.0 else (1 if distance>20.0 else 0)
		1: return 0 if distance<16.0 else (2 if distance>36.0 else 1)
		_: return 0 if distance<16.0 else (1 if distance<32.0 else 2)

static func tick(actor: Node3D,observer: Vector3,dt: float) -> void:
	if not is_instance_valid(actor) or not actor.has_meta(METADATA): return
	var data: Dictionary=actor.get_meta(METADATA)
	data.left=float(data.left)-dt
	if data.left>0.0: return
	data.left=.25
	actor.set_meta(METADATA,data)
	var distance:=actor.global_position.distance_to(observer)
	var level:=select_level(distance,int(data.level))
	if level==int(data.level): return
	var target: MeshInstance3D=data.target
	if not is_instance_valid(target): return
	target.mesh=data.meshes[level]
	data.level=level
	actor.set_meta(METADATA,data)
