extends RefCounted
## Bounded, noninteractive surface dressing. No physics, no saved entities.
const ROOT:="res://art/shore_finish/"
static var cached:Dictionary={}
static var finish_material:StandardMaterial3D

static func mesh_for(id:String,lod:int)->Mesh:
	var key:="%s_lod%d"%[id,lod]
	if cached.has(key):return cached[key] as Mesh
	var path:=ROOT+key+".glb"
	if not ResourceLoader.exists(path):return null
	var scene:=load(path) as PackedScene
	if scene==null:return null
	var root:=scene.instantiate()
	var found:Array[Node]=root.find_children("*","MeshInstance3D",true,false)
	var result:Mesh=null
	if root is MeshInstance3D:result=(root as MeshInstance3D).mesh
	elif found.size()==1:result=(found[0] as MeshInstance3D).mesh
	root.free()
	if result!=null:cached[key]=result
	return result

static func surface()->StandardMaterial3D:
	if finish_material==null:
		finish_material=StandardMaterial3D.new()
		finish_material.vertex_color_use_as_albedo=true
		finish_material.roughness=.91
		finish_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	return finish_material

static func batch(parent:Node3D,id:String,entries:Array[Transform3D])->void:
	if entries.is_empty():return
	# Two true geometry levels, one draw batch per group. Very small details fade out at 20 m.
	for lod in [2]:
		var mesh:=mesh_for(id,lod)
		if mesh==null:continue
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=entries.size()
		for i in range(entries.size()):mm.set_instance_transform(i,entries[i])
		var visual:=MultiMeshInstance3D.new()
		visual.name="ShoreFinish_%s_%d"%[id,lod]
		visual.multimesh=mm
		visual.material_override=surface()
		visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visual.visibility_range_begin=0.
		visual.visibility_range_end=18.
		parent.add_child(visual)

static func scatter(game:Node3D,chunk:Node3D,entries:Array[Transform3D])->void:
	var groups:Dictionary={"woodland_litter":[],"coastal_shingle":[],"ruin_spall":[],"camp_shavings":[]}
	var accepted:=0
	for i in range(0,entries.size(),4):
		if accepted>=8:break
		var p:Vector3=entries[i].origin
		var at:=Vector2(p.x,p.z)
		if at.length()<3.8 or at.distance_to(Vector2(2.5,1.8))<3.0:continue
		if game.state.terrain_build_protected(at):continue
		if is_instance_valid(game.stone_relay) and game.stone_relay.clearance(at):continue
		if game.lookout_available and p.x>41.5 and p.x<71.1 and p.z>6.0 and p.z<15.5:continue
		if game.headland_available and p.x>9.0 and p.x<29.0 and p.z>1.0 and p.z<6.5:continue
		var y:float=game.ground(p.x,p.z)
		if y<.62 or maxf(absf(game.ground(p.x+.3,p.z)-y),absf(game.ground(p.x,p.z+.3)-y))>.09:continue
		var near_resource:=false
		for resource in game.STARTER:
			if at.distance_to(Vector2(resource[0],resource[1]))<1.15:near_resource=true;break
		if near_resource:continue
		var id:String="woodland_litter"
		if y<1.45:id="coastal_shingle"
		elif at.distance_to(game.GATE)<5.:id="ruin_spall"
		elif at.distance_to(Vector2(3,1))<7.:id="camp_shavings"
		var angle:float=float(i)*2.399+float(game.state.seed_value%101)*.1
		var tr:=Transform3D(Basis(Vector3.UP,angle),Vector3(p.x,y+.013,p.z))
		groups[id].append(tr)
		accepted+=1
	for id:String in groups:
		var transforms:Array[Transform3D]=[]
		transforms.assign(groups[id])
		batch(chunk,id,transforms)

static func apron(parent:Node3D,p:Vector3)->void:
	for lod in range(3):
		var mesh:=mesh_for("workshop_apron",lod)
		if mesh==null:continue
		var visual:=MeshInstance3D.new()
		visual.name="WorkshopApron_%d"%lod
		visual.mesh=mesh
		visual.material_override=surface()
		# Hang from the front apron of the existing bench; not a separate obstacle.
		visual.position=p+Vector3(-.06,.65,.222)
		visual.visibility_range_begin=[0.,9.,18.][lod]
		visual.visibility_range_end=[9.,18.,28.][lod]
		parent.add_child(visual)
