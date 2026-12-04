extends RefCounted
## Private candidate art only. Tool roots, length and authoritative edge stay fixed.
const Art=preload("res://presentation/art.gd")
const Forms=preload("res://presentation/anfa_forms.gd")

static func axe_head(parent:Node3D) -> MeshInstance3D:
	var profile:Array[Vector2]=[Vector2(-.515,-.2675),Vector2(-.541,-.23),Vector2(-.505,-.065),Vector2(-.478,.085),Vector2(-.365,.085),Vector2(-.351,-.065),Vector2(-.315,-.23),Vector2(-.341,-.2675)]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var middle:=Vector3(.022,-.428,-.09)
	for side:float in [-1.0,1.0]:
		var center:=middle+Vector3.RIGHT*.033*side
		for i in range(profile.size()):
			var a:=profile[i]
			var b:=profile[(i+1)%profile.size()]
			var width_a:=.005 if a.y<-.26 else (.018 if a.y<-.2 else .033)
			var width_b:=.005 if b.y<-.26 else (.018 if b.y<-.2 else .033)
			Forms.tri(st,center,Vector3(.022+side*width_a,a.x,a.y),Vector3(.022+side*width_b,b.x,b.y),Vector3.RIGHT*side)
	for i in range(profile.size()):
		var a:=profile[i]
		var b:=profile[(i+1)%profile.size()]
		var wa:=.005 if a.y<-.26 else (.018 if a.y<-.2 else .033)
		var wb:=.005 if b.y<-.26 else (.018 if b.y<-.2 else .033)
		var p:=Vector3(.022-wa,a.x,a.y)
		var q:=Vector3(.022+wa,a.x,a.y)
		var r:=Vector3(.022+wb,b.x,b.y)
		var s:=Vector3(.022-wb,b.x,b.y)
		var outward:=Vector3(0,(a.x+b.x)*.5-middle.y,(a.y+b.y)*.5-middle.z).normalized()
		Forms.tri(st,p,q,r,outward)
		Forms.tri(st,p,r,s,outward)
	st.generate_normals()
	var mesh:=MeshInstance3D.new()
	mesh.name="PrivateReviewAxeHead"
	mesh.mesh=st.commit()
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("#8faaa8")
	material.metallic=.72
	material.roughness=.48
	mesh.material_override=material
	mesh.hide()
	parent.add_child(mesh)
	return mesh

static func setup(avatar:Node3D) -> Array[Dictionary]:
	var changes:Array[Dictionary]=[]
	for tool in [avatar.axe_model,avatar.hammer_model]:
		# Existing 64mm shaft and 88mm grip conceal the imported fingers.
		for i in range(3):
			var mesh:=tool.get_child(i) as MeshInstance3D
			var factor:float=[.016/.032,.018/.044,.020/.044][i]
			changes.append({"mesh":mesh,"original":mesh.transform,"candidate":Transform3D(mesh.basis.scaled_local(Vector3(factor,1,factor)),mesh.position)})
	for i in range(3,6):
		changes.append({"mesh":avatar.axe_model.get_child(i),"original_visible":true,"candidate_visible":false})
	var head:=axe_head(avatar.axe_model)
	changes.append({"mesh":head,"original_visible":false,"candidate_visible":true})
	return changes

static func show(changes:Array[Dictionary],active:bool) -> void:
	for row in changes:
		var mesh:MeshInstance3D=row.mesh
		if row.has("original"):
			mesh.transform=row.candidate if active else row.original
		else:
			mesh.visible=row.candidate_visible if active else row.original_visible
