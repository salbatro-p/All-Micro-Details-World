extends Node3D
## A finite raised freshwater reserve, independent of tide, water line and wind.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const SURFACE:=Vector3(-8.0,1.04,6.12)
const DITCH:= [Vector3(-7.16,.748,6.03),Vector3(-4.86,.64,5.05),Vector3(-2.68,.545,4.23),Vector3(-.41,.54,3.73)]
var pool: MeshInstance3D
var gate: Node3D
var spare: Node3D
var flowing: Node3D
var installed: Node3D
var runoff: AudioStreamPlayer3D
var audio_frozen:=false

func _ready() -> void:
	name="Rainworks"
	make_runoff()
	var body:=Solid.body(self,"RaisedRainCistern")
	var pedestal:=Vector3(-8.04,.37,6.10)
	var base_size:=Vector3(1.85,.74,2.05)
	Solid.box(body,pedestal,base_size)
	Art.box(self,pedestal,base_size,"#546562")
	for i in range(3):
		var h:=.12+i*.24
		Art.box(self,Vector3(-8.047,h,7.14),Vector3(1.86,.047,.045),"#8b9180")
		Art.box(self,Vector3(-7.10,h,6.10),Vector3(.043,.047,2.11),"#839084")
	# Open top with retained water, near face offset for a usable approach.
	for x: float in [-8.89,-7.16]:
		var p:=Vector3(x,1.0,6.10)
		var size:=Vector3(.14,.53,2.06)
		Art.box(self,p,size,"#5d6e66")
		Solid.box(body,p,size)
	for z: float in [5.13,7.06]:
		var p:=Vector3(-8.03,1.0,z)
		var size:=Vector3(1.71,.53,.14)
		Art.box(self,p,size,"#798174")
		Solid.box(body,p,size)
		Art.box(self,p+Vector3.UP*.25,Vector3(1.81,.07,.21),"#b39d77")
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#4d9cac")
	mat.roughness=.22
	var plane:=PlaneMesh.new()
	plane.size=Vector2(1.55,1.77)
	pool=Art.attach(self,plane,SURFACE,Vector3.ONE,mat)
	pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pillar:=Vector3(-6.94,.61,6.95)
	Art.tube(self,Vector3(-6.94,.03,6.95),pillar,.071,"#755f45")
	gate=Node3D.new()
	gate.position=pillar
	add_child(gate)
	Art.box(gate,Vector3(0,.09,0),Vector3(.18,.28,.12),"#655342")
	installed=Node3D.new()
	add_child(installed)
	installed.position=pillar+Vector3(0,.38,0)
	stem(installed,Vector3.ZERO)

	var old:=Vector3(3.76,.33,-13.24)
	var shelf:=Solid.body(self,"ValveRepairShelf")
	Solid.box(shelf,old,Vector3(1.52,.66,.84))
	Art.box(self,old,Vector3(1.52,.66,.84),"#555f5e")
	Art.box(self,old+Vector3.UP*.34,Vector3(1.67,.12,.93),"#818b7e")
	Art.box(self,old+Vector3(0,.65,-.34),Vector3(1.49,.53,.18),"#6f7c70")
	spare=Node3D.new()
	add_child(spare)
	spare.position=old+Vector3(0,.41,.14)
	stem(spare,Vector3.ZERO)

	flowing=Node3D.new()
	add_child(flowing)
	for i in range(DITCH.size()-1):
		var a: Vector3=DITCH[i]
		var b: Vector3=DITCH[i+1]
		var side:=Vector3.UP.cross((b-a).normalized()).normalized()*.124
		Art.tube(self,a-side,b-side,.042,"#8b8b6d")
		Art.tube(self,a+side,b+side,.042,"#918d73")
		Art.tube(self,a-Vector3.UP*.068,b-Vector3.UP*.068,.13,"#526967")
		Art.tube(flowing,a,b,.084,"#72c7c2",.19)
		var midpoint: Vector3=a.lerp(b,.46)-Vector3.UP*.20
		Art.box(self,Vector3(midpoint.x,midpoint.y*.5,midpoint.z),Vector3(.35,midpoint.y,.32),"#747c69")
	# Shore-facing slate fins form a silhouette behind the elevated catchment.
	for i in range(5):
		var x: float=-9.3+float(i%2)*.39
		var z: float=4.8+float(i)*.69
		var h: float=.55+.31*absf(sin(float(i)*1.86))
		var slab:=Art.sphere(self,Vector3(x,h*.31,z),Vector3(.72,h,.78),"#65796a",true)
		slab.rotation.y=i*.33

func make_runoff() -> void:
	if DisplayServer.get_name()=="headless":
		return
	runoff=AudioStreamPlayer3D.new()
	runoff.position=Vector3(-5.24,.63,5.22)
	runoff.unit_size=2.5
	runoff.max_distance=13.0
	runoff.volume_db=-24.0
	var hz:=16000
	var count:=hz*2
	var samples:=PackedByteArray()
	samples.resize(count*2)
	var dice:=RandomNumberGenerator.new()
	dice.seed=392407
	var slow:=0.0
	var body:=0.0
	for i in range(count):
		var w:=dice.randf_range(-1.0,1.0)
		slow=lerpf(slow,w,.032)
		body=lerpf(body,w,.29)
		var t:=float(i)/hz
		var envelope:=clampf(minf(float(i),float(count-i)) / 120.0,0,1)
		var ripple:=.73+.14*sin(TAU*2*t)+.11*sin(TAU*5.5*t)
		var val: float=(.62*(body-slow)+.08*(w-body))*ripple*envelope
		samples.encode_s16(i*2,roundi(clampf(val,-1.,1.)*24000.0))
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=hz
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin=0
	wav.loop_end=count
	wav.data=samples
	runoff.stream=wav
	add_child(runoff)

func stem(root: Node3D,p: Vector3) -> void:
	Art.tube(root,p,p+Vector3.UP*.25,.063,"#a27a41")
	Art.tube(root,p+Vector3(-.24,.24,0),p+Vector3(.24,.24,0),.053,"#cd9855")
	for i in range(3):
		Art.box(root,p+Vector3(-.15+i*.15,.277,0),Vector3(.061,.05,.08),"#ffca7f")

func sync(units: int,recovered: bool,open: bool,delivered: int) -> void:
	pool.visible=units>0
	pool.position.y=.77+float(units)*.044
	spare.visible=not recovered
	installed.visible=recovered
	installed.rotation.y=PI*.5 if open else 0.0
	gate.position.y=.72 if open else .44
	flowing.visible=delivered>0
	if is_instance_valid(runoff):
		if delivered>0 and not audio_frozen and not runoff.playing:
			runoff.play()
		elif (delivered==0 or audio_frozen) and runoff.playing:
			runoff.stop()


func pause_audio(on: bool) -> void:
	audio_frozen=on
	if is_instance_valid(runoff):
		if on:
			runoff.stop()
		elif flowing.visible:
			runoff.play()
