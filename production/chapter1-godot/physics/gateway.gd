extends Node3D
## Physical frame is always solid. Only the visibly sealed center can open.
const Solid = preload("res://physics/world_solids.gd")
const Art = preload("res://presentation/art.gd")
const Shore = preload("res://presentation/first_shore.gd")
var center: CollisionShape3D
var seal: Node3D
var frame: StaticBody3D
var can_pass := false

func build(at: Vector3,detailed: bool,available: bool) -> void:
	name = "GatewayCollision"
	position = at
	frame = Solid.body(self,"GatewayFrame")
	var pillar_width := 0.73 if detailed else 0.59
	var pillar_depth := 0.71 if detailed else 0.57
	for side in [-1.0,1.0]:
		Solid.box(frame,Vector3(side*0.94,1.02,0),Vector3(pillar_width,2.06,pillar_depth))
		if detailed:
			Solid.box(frame,Vector3(side*1.02,0.13,0),Vector3(1.13,0.27,1.16))
	if detailed:
		Shore.install_cap_collisions(frame)
	else:
		Solid.box(frame,Vector3(0,2.48,0),Vector3(2.20,0.43,0.65))
	seal = Node3D.new()
	seal.name = "VisibleSeal"
	add_child(seal)
	for band in range(5):
		var color := "#263e40" if band%2==0 else "#314e4d"
		Art.box(seal,Vector3(0,0.20+band*0.405,0.015),Vector3(1.29,0.405,0.25),color,0.22)
	for side in [-1.0,1.0]:
		Art.box(seal,Vector3(side*0.47,1.03,0.155),Vector3(0.035,1.94,0.03),"#79664d",0.36)
	Art.emissive(seal,Vector3(0,1.08,0.15),Vector3(0.18,0.036,0.025),Color("#ba7d54"))
	# The ornament belongs to the moving seal, so it vanishes with the existing unlock.
	if detailed:
		for face:float in [-1.0,1.0]:
			Art.ruin_motif(seal,Vector3(0,1.38,.015+face*.136),Vector3(0,0 if face>0 else PI,0),1.35)
	var blocker := Solid.body(self,"GatewaySeal")
	center = Solid.box(blocker,Vector3(0,1.03,0.015),Vector3(1.32,2.12,0.27))
	center.disabled = available
	seal.visible = not available
	can_pass = available

func set_access(available: bool) -> void:
	if can_pass == available:
		return
	can_pass = available
	seal.visible = not available
	center.set_deferred("disabled",available)
