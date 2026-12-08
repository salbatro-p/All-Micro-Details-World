extends RefCounted
## Original stone forms, one visual/collision footprint per major resource.
const Art = preload("res://presentation/art.gd")
const Shore = preload("res://presentation/first_shore.gd")
const Solid = preload("res://physics/world_solids.gd")
const P02=preload("res://art/p02/kit.gd")
static var core: CylinderMesh
static var point: CylinderMesh

static func quartz(parent: Node3D,at: Vector3,id: int) -> void:
	if not P02.attach(parent,"quartz_outcrop",at,Vector3(.95,1.23,.95),.38):
		var rock:=Art.attach(parent,Shore.natural_stone(id%3),at+Vector3(0,.20,0),Vector3(.89,.47,.74),Art.geology(Color("#5a7470")))
		rock.rotation.y=.38
		if core==null:
			core=CylinderMesh.new()
			core.radial_segments=6
			core.top_radius=.84
			core.bottom_radius=1.0
			core.height=1.0
			point=CylinderMesh.new()
			point.radial_segments=6
			point.top_radius=.045
			point.bottom_radius=.84
			point.height=1.0
		var tint:=Art.surface(Color("#89d9cc"),9.3,.22,.20)
		var cap:=Art.surface(Color("#d9f4df"),8.5,.15,.38)
		for j in range(5):
			var phi:=j*2.399
			var inside:=j==0
			var foot:=at+Vector3(cos(phi)*(.0 if inside else .27),.26,sin(phi)*(.0 if inside else .23))
			var pole:=Node3D.new()
			parent.add_child(pole)
			pole.position=foot
			pole.rotation=Vector3(cos(phi)*(.08 if inside else .35),phi,sin(phi)*(.09 if inside else .33))
			var h:=.66 if inside else .30+float(j%3)*.10
			var radius:=.144 if inside else .104
			Art.attach(pole,core,Vector3.UP*h*.35,Vector3(radius,h*.72,radius),tint)
			Art.attach(pole,point,Vector3.UP*h*.86,Vector3(radius,h*.30,radius),cap)
	var body:=Solid.body(parent,"ResourceRock_%d" % id)
	Solid.box(body,at+Vector3.UP*.17,Vector3(.72,.34,.62))
	Solid.box(body,at+Vector3.UP*.54,Vector3(.21,.64,.21))

static func seam(parent: Node3D,at: Vector3,id: int) -> void:
	if not P02.attach(parent,"rock_limestone",at,Vector3(.46,.42,.48),sin(float(id))*1.91):
		var base:=Art.attach(parent,Shore.natural_stone(id%3),at+Vector3.UP*.235,Vector3(.79,.54,.66),Art.geology(Color("#73756b")))
		base.rotation.y=sin(float(id))*1.91
	for k in range(3):
		var strip:=Art.box(parent,at+Vector3(-.035+.017*k,.16+.086*k,.211-.009*k),Vector3(.38-.04*k,.026,.020),"#a99374",.05)
		strip.rotation.z=.15
	Solid.box(Solid.body(parent,"ResourceRock_%d" % id),at+Vector3.UP*.19,Vector3(.59,.37,.52))
