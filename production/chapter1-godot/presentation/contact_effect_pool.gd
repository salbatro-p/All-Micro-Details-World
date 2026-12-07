extends Node3D
## Original material-specific contact fragments. Presentation only, no physics bodies.
## Six fixed draw groups, each with twelve reusable instance transforms.
const TYPES: Array[String]=["wood","stone","quartz"]
const PER_TYPE:=2
const CHIPS:=12
const LIFE:=.42
var slots: Array[Dictionary]=[]
var cursor: Dictionary={}
var emitted:=0
var active_count:=0

func _ready() -> void:
	for kind: String in TYPES:
		cursor[kind]=0
		var mesh: PrimitiveMesh
		match kind:
			"wood":
				var splinter:=BoxMesh.new()
				splinter.size=Vector3(.025,.025,.115)
				mesh=splinter
			"stone":
				var shard:=PrismMesh.new()
				shard.size=Vector3(.069,.042,.052)
				mesh=shard
			_:
				var crystal:=CylinderMesh.new()
				crystal.top_radius=.007
				crystal.bottom_radius=.031
				crystal.height=.084
				crystal.radial_segments=5
				mesh=crystal
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.38 if kind=="quartz" else .87
		mesh.material=mat
		var base: Color={"wood":Color("#c99866"),"stone":Color("#a9a79b"),"quartz":Color("#bdebe2")}[kind]
		for bank in range(PER_TYPE):
			var batch:=MultiMesh.new()
			batch.transform_format=MultiMesh.TRANSFORM_3D
			batch.use_colors=true
			batch.mesh=mesh
			batch.instance_count=CHIPS
			batch.custom_aabb=AABB(Vector3(-2,-2,-2),Vector3(4,4,4))
			batch.visible_instance_count=0
			for i in range(CHIPS):
				batch.set_instance_color(i,base.lerp(Color.WHITE,.10+.07*float(i%4)))
			var visual:=MultiMeshInstance3D.new()
			visual.name="Contact_"+kind+"_"+str(bank)
			visual.multimesh=batch
			visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(visual)
			visual.hide()
			slots.append({"visual":visual,"age":LIFE,"calm":false,"outward":Vector3.ZERO,"kind":kind})
	set_process(false)

func emit_hit(at: Vector3,kind: String,outward: Vector3,calm: bool) -> void:
	var family:=TYPES.find(kind)
	if family<0 or slots.is_empty():
		return
	var bank: int=cursor[kind]
	cursor[kind]=(bank+1)%PER_TYPE
	var slot: Dictionary=slots[family*PER_TYPE+bank]
	var visual: MultiMeshInstance3D=slot.visual
	visual.global_position=at
	slot.age=0.
	slot.calm=calm
	slot.outward=outward.normalized()
	visual.multimesh.visible_instance_count=3 if calm else CHIPS
	pose(slot)
	visual.show()
	emitted+=1
	recount()
	set_process(true)

func pose(slot: Dictionary) -> void:
	var visual: MultiMeshInstance3D=slot.visual
	var age: float=slot.age
	var calm: bool=slot.calm
	var outward: Vector3=slot.outward
	var count:=3 if calm else CHIPS
	var fade:=maxf(.015,1.0-smoothstep(.16,LIFE,age))
	for i in range(count):
		var phi:=float(i)*2.399963
		var direction:=Vector3(cos(phi),0.,sin(phi))
		if outward.length_squared()>.001:
			direction=direction.slide(outward)+outward*(.72+.035*i)
		var speed:=.65+.12*float(i%5)
		var velocity:=direction*speed+Vector3.UP*(.86+.14*float(i%4))
		var pos:=velocity*age-Vector3.UP*2.6*age*age
		if calm:
			pos=direction*.085+Vector3.UP*.045
		var size:=fade*(.65+.13*float(i%4))
		var spin:=phi+(0. if calm else age*6.)
		var basis:=Basis.from_euler(Vector3(spin,phi*.41,phi*.23)).scaled(Vector3.ONE*size)
		visual.multimesh.set_instance_transform(i,Transform3D(basis,pos))

func recount() -> void:
	active_count=0
	for slot: Dictionary in slots:
		if slot.age<LIFE:
			active_count+=1

func advance(delta: float) -> void:
	for slot: Dictionary in slots:
		if slot.age>=LIFE:
			continue
		slot.age=minf(LIFE,slot.age+maxf(delta,0.))
		var visual: MultiMeshInstance3D=slot.visual
		if slot.age>=LIFE:
			visual.hide()
			visual.multimesh.visible_instance_count=0
		else:
			pose(slot)
	recount()
	if active_count==0:
		set_process(false)

func _process(delta: float) -> void:
	advance(delta)

func clear() -> void:
	for slot: Dictionary in slots:
		slot.age=LIFE
		var visual: MultiMeshInstance3D=slot.visual
		visual.hide()
		visual.multimesh.visible_instance_count=0
	for kind: String in TYPES:
		cursor[kind]=0
	active_count=0
	set_process(false)
