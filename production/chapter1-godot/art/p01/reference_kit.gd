extends RefCounted
## Same project, opt-in review assets. No gameplay collision, save or inventory changes.
const P02=preload("res://art/p02/kit.gd")
const STANDARD="res://art/p01/standard.json"
static func standard() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(STANDARD))

static func parts(id:String,level:int) -> Array:
	for row: Dictionary in standard().references:
		if row.id==id and row.provider=="p01_source":
			return row.parts.filter(func(p:Dictionary)->bool:return int(p.lod)==level)
	return []

static func source_mesh(id:String,level:int) -> Node3D:
	var holder:=Node3D.new()
	holder.name=id
	for part: Dictionary in parts(id,level):
		var mesh:=load("res://"+str(part.path)) as Mesh
		var mat:=load("res://art/p02/materials/"+str(part.material)+".tres") as Material
		if mesh==null or mat==null:
			holder.free()
			return null
		var node:=MeshInstance3D.new()
		node.name=part.part
		node.mesh=mesh
		node.material_override=mat
		holder.add_child(node)
	if holder.get_child_count()==0:
		holder.free()
		return null
	return holder

static func attach(parent:Node3D,id:String,at:Vector3) -> bool:
	var levels:Array[Node3D]=[]
	for level in range(3):
		var model:=source_mesh(id,level)
		if model==null:
			for old in levels:old.free()
			return false
		levels.append(model)
	var holder:=Node3D.new()
	holder.name="P01_"+id
	parent.add_child(holder)
	holder.position=at
	for level in range(3):
		var model:=levels[level]
		holder.add_child(model)
		model.name="LOD%d"%level
		for visual:MeshInstance3D in model.get_children():
			visual.visibility_range_begin=[0.,18.,34.][level]
			visual.visibility_range_end=[18.,34.,0.][level]
	return true

static func lineup(parent:Node3D) -> int:
	var count:=0
	for spec:Array in [["rock_limestone",Vector3(-4,0,0)],["oak_tree",Vector3(-.9,0,0)],["fern",Vector3(3.2,0,0)],["ruin_wall",Vector3(-3,0,4)]]:
		if P02.attach(parent,spec[0],spec[1]):count+=1
	for spec:Array in [["field_axe",Vector3(.5,0,4)],["folded_canvas",Vector3(2.8,0,4)]]:
		if attach(parent,spec[0],spec[1]):count+=1
	return count
