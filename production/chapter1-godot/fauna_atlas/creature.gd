extends Node3D
## Review rig only. The campaign's woodland animals and spawn policy are untouched.
const MeshKit=preload("res://fauna_atlas/anatomy_mesh.gd")
var core: Node3D
var head: Node3D
var tails: Array[Node3D]=[]
var limbs: Array[Node3D]=[]
var lower: Array[Node3D]=[]
var wings: Array[Node3D]=[]
var limb_rest: Array[Vector3]=[]
var profile: Dictionary={}
var phase:=0.0
var clock:=0.0
var base_height:=0.0
var mode:="idle"
var mesh_quality:=1
var animation_gain:=0.0

func pivot(parent: Node3D, pos: Vector3) -> Node3D:
	var n:=Node3D.new()
	n.position=pos
	parent.add_child(n)
	return n

func shape(parent: Node3D, center: Vector3, size: Vector3, color: Color, detail: Color, mark: String="plain") -> MeshInstance3D:
	var rows: Array=[]
	for i: int in range(11):
		var t:=float(i)/10.0
		var r:=maxf(.015,sqrt(maxf(0.0,1.0-pow(2.0*t-1.0,2.0))))
		rows.append([center+Vector3(0,0,(t-.5)*size.z),size.x*.5*r,size.y*.5*r])
	return MeshKit.attach(parent,rows,color,detail,mark)

func setup(d: Dictionary, stage: int=3) -> void:
	MeshKit.surface_kind=MeshKit.skin_for(str(d.kind))
	MeshKit.quality=mesh_quality
	head=null
	phase=0.0
	clock=0.0
	animation_gain=0.0
	for n: Node in get_children():
		remove_child(n)
		n.queue_free()
	tails.clear()
	limbs.clear()
	lower.clear()
	wings.clear()
	limb_rest.clear()
	profile=d
	var g: float=[.35,.60,.82,1.0][clampi(stage,0,3)]
	scale=Vector3.ONE*g
	var k: String=d.kind
	var coat:=Color(d.coat)
	var detail:=Color(d.detail)
	var mark: String=d.mark
	var length: float=d.length
	var w: float=d.width
	var dep: float=d.depth
	var leg: float=d.leg
	var tail_len: float=d.tail
	var rump: float=d.rump
	var aquatic:=k in ["shark","cetacean"]
	base_height=maxf(.012,dep*1.45) if aquatic else leg+dep*.42
	core=pivot(self,Vector3.UP*base_height)
	var rows: Array=[
		[Vector3(0,0,-length*.53),w*.08,dep*.13],
		[Vector3(0,dep*.05,-length*.42),w*.65,dep*.70],
		[Vector3(0,dep*.07,-length*.25),w,dep],
		[Vector3(0,0,0),w*.90,dep*.89],
		[Vector3(0,-dep*.015,length*.26),rump,dep*.83],
		[Vector3(0,0,length*.43),rump*.57,dep*.55],
		[Vector3(0,0,length*.53),rump*.06,dep*.09]]
	MeshKit.attach(core,rows,coat,detail,mark,32)
	if aquatic:
		build_aquatic(k,coat,detail,length,w,dep,tail_len)
		return
	if k in ["bird","dodo"]:
		build_bird(k,coat,detail,w,dep,length,leg)
		return
	var biped:=k=="theropod"
	var front:=Vector3(0,dep*.35,-length*.38)
	var neck_up:=dep*.30
	var neck_forward:=length*.20
	if k=="giraffe" or k=="sauropod":
		neck_up=float(d.height)-base_height-dep*.3
		neck_forward=length*.44
	elif k=="croc":
		neck_up=-dep*.12
		neck_forward=length*.32
	elif k=="theropod":
		neck_up=dep*.75
		neck_forward=length*.40
	var top:=front+Vector3(0,neck_up,-neck_forward)
	MeshKit.segment(core,front,top,w*.54,w*.32,coat,detail,24)
	head=pivot(core,top)
	var skull: float=w*1.45
	var muzzle: float=w*.72
	if k in ["canid","equid","deer","giraffe","croc","theropod","rhino"]: muzzle=w*1.25
	if k=="croc": muzzle=length*.43
	if k=="theropod" and mark!="feathered": skull=w*1.7; muzzle=length*.30
	shape(head,Vector3(0,0,-skull*.22),Vector3(skull,skull*.85,skull),coat,detail,mark)
	shape(head,Vector3(0,-skull*.17,-skull*.49-muzzle*.34),Vector3(skull*.68,skull*.49,muzzle),coat.lightened(.09),detail)
	for side: float in [-1.,1.]:
		shape(head,Vector3(side*skull*.43,skull*.095,-skull*.37),Vector3.ONE*skull*.12,Color("#241e19"),detail)
		shape(head,Vector3(side*skull*.462,skull*.11,-skull*.385),Vector3.ONE*skull*.038,Color("#c0a874"),detail)
		if k not in ["croc","theropod","ceratopsian","stego","sauropod"]:
			var ear:=pivot(head,Vector3(side*skull*.43,skull*.33,-skull*.04))
			ear.rotation.z=side*-.4
			shape(ear,Vector3.UP*skull*.13,Vector3(skull*.30,skull*.45,skull*.16),coat,detail)
		if mark=="antlers":
			for i: int in range(3):
				var a:=Vector3(side*(skull*.30+float(i)*.08),skull*.4+float(i)*.16,0)
				var b:=a+Vector3(side*.16,.28,.04)
				MeshKit.segment(head,a,b,.026,.006,Color("#baac8b"),detail)
		if mark=="sabers":
			MeshKit.segment(head,Vector3(side*skull*.23,-skull*.16,-skull*.76),Vector3(side*skull*.21,-skull*.60,-skull*.73),skull*.085,.004,Color("#dfd4bc"),detail)
	if mark=="mane":
		for i: int in range(12):
			var a:=float(i)*TAU/12.0
			shape(head,Vector3(cos(a)*skull*.48,sin(a)*skull*.48,.08),Vector3(skull*.40,skull*.54,skull*.8),detail,coat)
	if mark in ["trunk","mammoth"]:
		var prior:=Vector3(0,-skull*.10,-skull*.62)
		for i: int in range(6):
			var next:=prior+Vector3(0,-skull*.24,-skull*.07 if i<4 else skull*.09)
			MeshKit.segment(head,prior,next,skull*(.19-.018*float(i)),skull*(.17-.018*float(i)),coat,detail)
			prior=next
		for side: float in [-1.,1.]:
			var ear:=shape(head,Vector3(side*skull*.69,0,.04),Vector3(skull*.90,skull*1.1,skull*.20),coat,detail)
			ear.rotation.y=side*.25
			var a:=Vector3(side*skull*.30,-skull*.25,-skull*.48)
			for i: int in range(4):
				var b:=a+Vector3(side*skull*.06,skull*(-.11+.05*float(i)),-skull*.28)
				MeshKit.segment(head,a,b,skull*(.10-.022*float(i)),skull*(.08-.018*float(i)),Color("#e0d2b1"),detail)
				a=b
	if mark=="horn":
		MeshKit.segment(head,Vector3(0,skull*.12,-skull*.93),Vector3(0,skull*.68,-skull*1.02),skull*.18,.006,Color("#aa9c7e"),detail)
	if mark=="frill":
		shape(head,Vector3(0,skull*.37,skull*.25),Vector3(skull*1.9,skull*1.7,skull*.25),coat,detail)
		for side: float in [-1.,1.]:
			MeshKit.segment(head,Vector3(side*skull*.32,skull*.37,-skull*.38),Vector3(side*skull*.40,skull*.62,-skull*1.13),skull*.15,.009,Color("#d1c19e"),detail)
	if mark=="plates":
		for i: int in range(9):
			var a:=Vector3(float(i%2)*w*.22-w*.11,dep*.78,-length*.42+length*.105*float(i))
			MeshKit.blade(core,a,a+Vector3(0,dep*(.6+.3*sin(float(i)*PI/9.0)),.12),dep*.33,detail,coat)
	if mark=="feathered":
		for i: int in range(12):
			var a:=Vector3(0,dep*.80,-length*.3+float(i)*length*.055)
			MeshKit.blade(core,a,a+Vector3(w*.26,dep*.24,.23),w*.13,coat,detail)
	for row: int in range(2):
		if biped and row==0:
			for side: float in [-1.,1.]:
				MeshKit.segment(core,Vector3(side*w*.68,0,-length*.27),Vector3(side*w*.8,-dep*.42,-length*.40),w*.15,w*.07,coat,detail)
			continue
		for side: float in [-1.,1.]:
			var at:=Vector3(side*w*.64,-dep*.15,length*(-.33 if row==0 else .32))
			make_leg(core,at,leg,w*(.32 if k in ["elephant","rhino","hippo"] else .22),coat,detail,row)
	make_tail(core,Vector3(0,dep*.16,length*.45),tail_len,w*.26,coat,detail,mark, false)

func make_leg(parent: Node3D, at: Vector3, length: float, radius: float, coat: Color, detail: Color,row: int) -> void:
	var h:=pivot(parent,at)
	limbs.append(h)
	limb_rest.append(at)
	var knee:=pivot(h,Vector3(0,-length*.53,.07*length if row==1 else -.035*length))
	lower.append(knee)
	MeshKit.segment(h,Vector3.ZERO,knee.position,radius,radius*.60,coat,detail)
	MeshKit.segment(knee,Vector3.ZERO,Vector3(0,-length*.47,-.035*length),radius*.60,radius*.41,coat,detail)
	shape(knee,Vector3(0,-length*.47,-radius*.27),Vector3(radius*1.28,radius*.78,radius*1.85),detail,coat)

func make_tail(parent: Node3D, at: Vector3, length: float, radius: float, coat: Color, detail: Color, mark: String, swim: bool) -> void:
	var joint:=pivot(parent,at)
	for i: int in range(5):
		tails.append(joint)
		var r:=radius*(1.0-float(i)*.16)
		MeshKit.segment(joint,Vector3.ZERO,Vector3(0,0,length/5.0),r,r*.82,coat,detail)
		if i==4 and swim:
			for side: float in [-1.,1.]:
				var tip:=Vector3(side*length*.30,0,length*.12) if profile.kind=="cetacean" else Vector3(0,side*length*.27,length*.12)
				MeshKit.blade(joint,Vector3(0,0,length*.15),tip,radius*.7,coat,detail)
		elif i<4:
			joint=pivot(joint,Vector3(0,0,length/5.0))

func build_aquatic(k: String,coat: Color,detail: Color,length: float,w: float,dep: float,tail_len: float) -> void:
	head=pivot(core,Vector3(0,0,-length*.45))
	shape(head,Vector3(0,0,-length*.12),Vector3(w*1.4,dep*1.1,length*.32),coat,detail,profile.mark)
	for side: float in [-1.,1.]:
		shape(head,Vector3(side*w*.64,.04,-length*.12),Vector3.ONE*w*.09,Color("#181b1c"),detail)
		MeshKit.blade(core,Vector3(side*w*.65,-dep*.30,-length*.15),Vector3(side*w*2.1,-dep*.48,length*.09),w*.48,coat,detail)
	MeshKit.blade(core,Vector3(0,dep*.65,-length*.10),Vector3(0,dep*2.05,length*.11),w*.45,coat,detail)
	make_tail(core,Vector3(0,0,length*.43),tail_len,w*.43,coat,detail,profile.mark,true)

func build_bird(k: String,coat: Color,detail: Color,w: float,dep: float,length: float,leg: float) -> void:
	head=pivot(core,Vector3(0,dep*.8,-length*.37))
	MeshKit.segment(core,Vector3(0,dep*.15,-length*.3),head.position,w*.45,w*.27,coat,detail)
	shape(head,Vector3.ZERO,Vector3(w*1.25,w*1.35,w*1.45),coat,detail)
	MeshKit.segment(head,Vector3(0,-w*.12,-w*.50),Vector3(0,-w*.27,-w*(1.5 if k=="dodo" else 1.05)),w*.31,.006,Color("#b4a477"),detail)
	for side: float in [-1.,1.]:
		shape(head,Vector3(side*w*.56,.025,-w*.20),Vector3.ONE*w*.15,Color("#322822"),detail)
		var wing:=pivot(core,Vector3(side*w*.65,dep*.18,-length*.15))
		wings.append(wing)
		var span: float=w*(1.0 if k=="dodo" else 4.3)
		for i: int in range(9):
			MeshKit.blade(wing,Vector3(side*span*float(i)/12.0,0,float(i)*.014),Vector3(side*span*(.55+float(i)*.045),-.025,length*(.24+float(i)*.023)),w*.18,coat,detail)
		make_leg(core,Vector3(side*w*.45,-dep*.25,.02),leg,w*.19,Color("#ad8c55"),detail,0)

func animate(dt: float, action: String) -> void:
	if not is_instance_valid(core): return
	clock+=dt
	mode=action
	var moving:=action in ["walk","run","swim","fly"]
	var rate:=2.1 if action=="run" else 1.0
	phase+=dt*TAU*rate if moving else 0.0
	var desired_amp:=.66 if action=="run" else (.34 if moving else 0.0)
	animation_gain=move_toward(animation_gain,desired_amp,dt*2.5)
	var amp:=animation_gain
	var unit: float=maxf(.0001,float(profile.depth))
	core.position.y=base_height+sin(clock*2.5)*unit*.022+absf(sin(phase))*unit*.06*amp
	core.rotation.z=sin(phase)*amp*.026
	for i: int in range(limbs.size()):
		var offset:=PI if i%4 in [1,2] else 0.0
		limbs[i].rotation.x=sin(phase+offset)*amp
		lower[i].rotation.x=maxf(0.0,cos(phase+offset))*.55*amp
	for i: int in range(tails.size()):
		var sway:=sin(phase-float(i)*.64+clock*.65)*(.23 if action=="swim" else .08)
		if profile.kind=="cetacean": tails[i].rotation.x=sway
		else: tails[i].rotation.y=sway
	for i: int in range(wings.size()):
		wings[i].rotation.z=sin(phase)*(1.0 if action=="fly" else .08)*(-1.0 if i==0 else 1.0)
	if is_instance_valid(head):
		head.rotation.x=lerpf(head.rotation.x,.20 if action=="alert" else (-.28 if action=="feed" else sin(clock*1.5)*.04),minf(dt*6.0,1.0))
