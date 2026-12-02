extends CharacterBody3D
var rig := Node3D.new()
var spring := SpringArm3D.new()
var camera := Camera3D.new()
var avatar := Node3D.new()
var pitch:float=-0.35
var limbs:Array[Node3D]=[]
var gait:float=0.0
var speed:float=5.5
var touch_axis:=Vector2.ZERO
var jumping:bool=false

func _ready() -> void:
	var col:=CollisionShape3D.new()
	var capsule:=CapsuleShape3D.new()
	capsule.radius=0.34
	capsule.height=1.8
	col.shape=capsule
	add_child(col)
	add_child(avatar)
	part(Vector3(0,0.15,0),Vector3(.64,.78,.42),Color("#e5e1d6"))
	part(Vector3(0,.77,0),Vector3(.36,.35,.34),Color("#b88162"))
	part(Vector3(0,.97,0),Vector3(.39,.13,.36),Color("#302c2d"))
	limb(Vector3(-.17,-.24,0),Vector3(.26,.62,.27),Color("#303540"))
	limb(Vector3(.17,-.24,0),Vector3(.26,.62,.27),Color("#303540"))
	limb(Vector3(-.42,.43,0),Vector3(.23,.66,.28),Color("#ddd9ce"))
	limb(Vector3(.42,.43,0),Vector3(.23,.66,.28),Color("#ddd9ce"))
	part(Vector3(0,.12,.34),Vector3(.49,.63,.25),Color("#477e70"))
	rig.position.y=0.65
	add_child(rig)
	spring.spring_length=5.8
	spring.margin=0.15
	spring.add_excluded_object(get_rid())
	rig.add_child(spring)
	spring.rotation.x=pitch
	spring.add_child(camera)
	camera.current=true
	camera.fov=70

func part(p:Vector3,size:Vector3,c:Color) -> void:
	var m:=MeshInstance3D.new()
	var b:=BoxMesh.new()
	b.size=size
	m.mesh=b
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=c
	mat.roughness=.9
	m.material_override=mat
	m.position=p
	avatar.add_child(m)

func limb(p:Vector3,size:Vector3,c:Color) -> void:
	var pivot:=Node3D.new()
	pivot.position=p
	avatar.add_child(pivot)
	var m:=MeshInstance3D.new()
	var b:=BoxMesh.new()
	b.size=size
	m.mesh=b
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=c
	m.material_override=mat
	m.position.y=-size.y/2
	pivot.add_child(m)
	limbs.append(pivot)

func orbit(delta:Vector2) -> void:
	rig.rotate_y(-delta.x*.004)
	pitch=clampf(pitch-delta.y*.004,-1.15,.25)
	spring.rotation.x=pitch

func _unhandled_input(event:InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		orbit(event.relative)
	if event is InputEventScreenDrag and event.position.x>get_viewport().get_visible_rect().size.x*.45:
		orbit(event.relative)

func _physics_process(dt:float) -> void:
	var axis:=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	axis=(axis+touch_axis).limit_length(1.0)
	var direction:Vector3=rig.global_basis*Vector3(axis.x,0,axis.y)
	direction.y=0
	velocity.x=direction.x*speed
	velocity.z=direction.z*speed
	if direction.length_squared()>.01:
		avatar.rotation.y=atan2(-direction.x,-direction.z)
	if not is_on_floor(): velocity.y-=18.0*dt
	elif Input.is_physical_key_pressed(KEY_SPACE) or jumping: velocity.y=6.0
	jumping=false
	move_and_slide()
	gait+=dt*8.0*axis.length()
	for i in range(limbs.size()):
		var target:float=sin(gait)*.45*(1.0 if i in [0,3] else -1.0) if axis.length()>.1 and is_on_floor() else 0.0
		limbs[i].rotation.x=lerpf(limbs[i].rotation.x,target,minf(1,dt*12))
