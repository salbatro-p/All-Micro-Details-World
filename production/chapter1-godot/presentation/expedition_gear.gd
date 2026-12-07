extends RefCounted
## Original decorative expedition equipment; not inventory, collision or contact geometry.
## Cached meshes/materials via Art, all details follow the existing torso joint.
const Art=preload("res://presentation/art.gd")

static func detail(mesh: MeshInstance3D, tint: String, brush: float=14.) -> MeshInstance3D:
	mesh.material_override=Art.character_surface(Color(tint),brush)
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh

static func fit(torso: Node3D) -> Node3D:
	var gear:=Node3D.new()
	gear.name="ExpeditionGear"
	torso.add_child(gear)
	# Back panel, durable piping and two closure tabs on the existing pack.
	detail(Art.box(gear,Vector3(0,.256,.453),Vector3(.292,.166,.025),"#36595c"),"#36595c")
	detail(Art.tube(gear,Vector3(-.148,.335,.464),Vector3(.148,.335,.464),.009,"#a7a88a"),"#a7a88a")
	detail(Art.tube(gear,Vector3(-.148,.179,.464),Vector3(.148,.179,.464),.009,"#81958b"),"#81958b")
	for side: float in [-1.,1.]:
		detail(Art.box(gear,Vector3(side*.105,.258,.472),Vector3(.032,.148,.012),"#394943"),"#394943")
		detail(Art.box(gear,Vector3(side*.105,.222,.485),Vector3(.043,.030,.017),"#b79a68"),"#b79a68")
		# Jacket pocket seam on the front, away from shoulders and tool contact.
		detail(Art.tube(gear,Vector3(side*.15,.12,-.177),Vector3(side*.21,.20,-.167),.006,"#8b9389"),"#8b9389")
	# Small stitched expedition emblem, not an interactable item.
	var crest:=Art.box(gear,Vector3(0,.30,.474),Vector3(.058,.049,.013),"#c6b389")
	crest.rotation.z=PI*.25
	detail(crest,"#c6b389")
	return gear
