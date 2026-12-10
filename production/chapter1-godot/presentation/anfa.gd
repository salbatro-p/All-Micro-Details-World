extends Node3D
## Custom reference-inspired silhouette, no likeness textures. Art-only articulated joints.
const Art = preload("res://presentation/art.gd")
const Forms = preload("res://presentation/anfa_forms.gd")
const Gear = preload("res://presentation/expedition_gear.gd")
var expedition_gear: Node3D
var idle_clock:=0.0
var idle_weight:=0.0
const SkinPreview=preload("res://presentation/anfa_skin_preview.gd")
var skin_preview:SkinPreview
# UI portrait explicitly selects the same owner asset after constructing its private stage.
var preview_only := false
const FacePreview=preload("res://presentation/anfa_face_preview.gd")
var face_preview:FacePreview
const ProductionReview=preload("res://presentation/anfa_production_review.gd")
var production_review:ProductionReview
var head_art:Node3D
var torso: Node3D
var arms: Array[Node3D] = []
var forearms: Array[Node3D] = []
const UPPER_ARM := .315
const LOWER_ARM := .345
# Center of the cutting edge's outer face, in rigid axe-mesh coordinates.
const AXE_EDGE := Vector3(.022,-.428,-.2675)
var axe_contact := Vector3.INF
var hammer_contact := Vector3.INF
const HAMMER_FACE := Vector3(0,-.51,0)
var axe_hand := 1
var axe_shoulder := 1.0
var legs: Array[Node3D] = []
const Footwork = preload("res://presentation/field_footwork.gd")
var knees: Array[Node3D] = []
var boots: Array[Node3D] = []
var feet := Footwork.new()
var landing := 0.0
var placement := 0.0
var harvest_motion := 0.0
var carried_tool := ""
var swinging_tool := ""
const SWING_LENGTH := .38
var axe_model: Node3D
var hammer_model: Node3D
var stride := 0.0
var locomotion := 0.0

func joint(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	return node

func _ready() -> void:
	name = "Anfa_Art"
	torso = joint(self,Vector3(0,0.91,0))
	Forms.part(torso,"jacket",Vector3.ZERO,"#dedbd0")
	Forms.part(torso,"shirt",Vector3.ZERO,"#2b6576")
	Art.sphere(torso,Vector3(0,.51,.09),Vector3(.35,.20,.30),"#aaa08c")
	for side:float in [-1.0,1.0]:
		Art.tube(torso,Vector3(side*.085,.12,-.186),Vector3(side*.09,.38,-.19),.009,"#7b8985",0)
		Art.tube(torso,Vector3(side*.09,.38,-.19),Vector3(side*.07,.49,-.13),.009,"#7b8985",0)
		Art.tube(torso,Vector3(side*.13,.15,-.161),Vector3(side*.21,.23,-.137),.011,"#a29d8f",0)
	head_art=joint(torso,Vector3(0,.70,-.031))
	head_art.name="HeadArt"
	Forms.part(head_art,"head",Vector3.ZERO,"#a87955",18.0)
	Forms.part(head_art,"hair",Vector3.ZERO,"#282927",22.0)
	Art.sphere(head_art,Vector3(0,-.10,-.072),Vector3(.196,.122,.13),"#483b33",true)
	Art.sphere(head_art,Vector3(0,-.015,-.132),Vector3(.056,.083,.068),"#ad7d58")
	for side:float in [-1.0,1.0]:
		Art.sphere(head_art,Vector3(.129*side,.004,.013),Vector3(.051,.082,.062),"#9c6e50")
		Art.sphere(head_art,Vector3(side*.052,.021,-.111),Vector3(.052,.019,.026),"#ddd4bc")
		Art.sphere(head_art,Vector3(side*.052,.021,-.124),Vector3(.019,.019,.011),"#34332e")
		Art.tube(head_art,Vector3(side*.027,.048,-.123),Vector3(side*.079,.053,-.107),.008,"#332f29",0)
	for side in [-1.0,1.0]:
		var arm := joint(torso,Vector3(side*0.277,0.445,0.009))
		arms.append(arm)
		arm.rotation.z = side*0.13
		Forms.part(arm,"upper_sleeve",Vector3.ZERO,"#d9d7ce")
		var elbow:=joint(arm,Vector3.DOWN*UPPER_ARM)
		forearms.append(elbow)
		Forms.part(elbow,"lower_sleeve",Vector3.ZERO,"#c9ccc3")
		Art.sphere(elbow,Vector3(0,-.228,.004),Vector3(.139,.091,.132),"#8e846d")
		Art.sphere(elbow,Vector3(0,-LOWER_ARM,0),Vector3(.117,.132,.103),"#a47657")
		var leg := joint(self,Vector3(side*0.143,0.91,0))
		legs.append(leg)
		Forms.part(leg,"thigh",Vector3.ZERO,"#292e34")
		var knee := joint(leg,Vector3(0,-0.423,0))
		knees.append(knee)
		Forms.part(knee,"shin",Vector3.ZERO,"#252b31")
		var foot := joint(knee,Vector3(0,-0.414,0))
		boots.append(foot)
		Forms.part(foot,"shoe",Vector3.ZERO,"#41464a")
		Forms.part(foot,"sole",Vector3.ZERO,"#20282c")
		for lace in range(3):
			Art.tube(foot,Vector3(-.047,.044-lace*.008,-.074-lace*.033),Vector3(.047,.044-lace*.008,-.074-lace*.033),.006,"#88918b",0)
		Art.tube(torso,Vector3(side*0.205,0.47,0.18),Vector3(side*0.221,0.06,0.10),0.026,"#313e3e")
	axe_model=tool_mesh(forearms[1],false)
	hammer_model=tool_mesh(forearms[1],true)
	Forms.part(torso,"pack",Vector3.ZERO,"#2d6575")
	Art.sphere(torso,Vector3(0,.085,.36),Vector3(.40,.16,.26),"#25343b")
	Art.sphere(torso,Vector3(0,.42,.35),Vector3(.40,.14,.19),"#386d7a")
	Art.tube(torso,Vector3(-.145,.414,.44),Vector3(.145,.414,.44),.012,"#a5bcb5",0)
	Art.tube(torso,Vector3(.09,.13,.43),Vector3(.09,.35,.43),.012,"#223c43",0)
	Art.tube(torso,Vector3(-.07,.49,.29),Vector3(.07,.49,.29),.021,"#2c3638",0)
	for side in [-1.0,1.0]:
		Art.box(torso,Vector3(side*0.141,0.367,0.471),Vector3(0.047,0.054,0.014),"#bd9a62",0.36)

	expedition_gear=Gear.fit(torso)
	if preview_only:
		return
	if "--anfa-skin-preview" in OS.get_cmdline_user_args():
		enable_skin_preview()
	if "--anfa-face-preview" in OS.get_cmdline_user_args():
		enable_face_preview()
	var review_path:=ProductionReview.asset_argument()
	if not review_path.is_empty():
		enable_production_review(review_path)

func enable_production_review(path:String) -> bool:
	if is_instance_valid(production_review): return production_review.loaded
	# Avoid mixing independently authored preview systems and visibility state.
	if is_instance_valid(skin_preview) or is_instance_valid(face_preview):
		print("ANFA REVIEW fallback: legacy experimental previews already enabled")
		return false
	production_review=ProductionReview.new()
	production_review.name="AnfaProductionReview"
	add_child(production_review)
	if not production_review.build(self,path):
		print("ANFA REVIEW fallback: ",production_review.reason)
		production_review.free()
		production_review=null
		return false
	print("ANFA REVIEW: verified private asset loaded")
	return true

func p04_context(data:Dictionary) -> void:
	if is_instance_valid(production_review):production_review.p04.update_context(data)

func p04_event(kind:String) -> void:
	if is_instance_valid(production_review):production_review.p04.event(kind)

func sync_production_review(delta:float,pace:float,grounded:bool,careful:bool,swimming:bool,unsupported:bool=false) -> void:
	if is_instance_valid(production_review):
		production_review.step(self,delta,pace,grounded,careful,swimming,unsupported)

func enable_face_preview() -> FacePreview:
	if is_instance_valid(face_preview): return face_preview
	face_preview=FacePreview.new()
	add_child(face_preview)
	face_preview.build(self)
	return face_preview

func enable_skin_preview() -> SkinPreview:
	if is_instance_valid(skin_preview): return skin_preview
	skin_preview=SkinPreview.new()
	add_child(skin_preview)
	skin_preview.build(self)
	return skin_preview

func sync_skin_preview() -> void:
	if is_instance_valid(skin_preview):
		skin_preview.sync_pose()

func tool_mesh(parent: Node3D,stone: bool) -> Node3D:
	var model:=joint(parent,Vector3.DOWN*LOWER_ARM)
	Art.tube(model,Vector3(0,.31,0),Vector3(0,-.48,0),.032,"#a06a40")
	Art.tube(model,Vector3(0,-.065,0),Vector3(0,.14,0),.044,"#624b39")
	Art.tube(model,Vector3(0,-.37,0),Vector3(0,-.25,0),.044,"#dfb876")
	if stone:
		var rock:=Art.box(model,Vector3(0,-.42,0),Vector3(.18,.18,.34),"#758e9b",.15)
		rock.rotation.y=.12
		Art.box(model,Vector3(0,-.42,-.17),Vector3(.147,.146,.05),"#cfdfde",.24)
		Art.box(model,Vector3(0,-.42,.17),Vector3(.147,.146,.055),"#536969")
	else:
		var edge:=Art.box(model,Vector3(.026,-.43,-.124),Vector3(.088,.285,.245),"#c7d9ce",.45)
		edge.rotation.x=-.17
		Art.box(model,Vector3(.022,-.428,-.252),Vector3(.052,.245,.031),"#e9e7c9",.31)
		Art.box(model,Vector3(0,-.422,.065),Vector3(.106,.107,.177),"#526a62",.31)
	model.hide()
	return model

func carry(tool: String, camera_side: float = 1.0) -> void:
	if carried_tool!=tool and not tool.is_empty():p04_event("Equip")
	carried_tool=tool
	axe_shoulder=camera_side
	if harvest_motion<=0.0 and tool=="axe":
		select_axe_hand()
	refresh_tool()

func select_axe_hand() -> void:
	axe_hand=0 if axe_shoulder<0.0 else 1
	if axe_model.get_parent()!=forearms[axe_hand]:
		axe_model.reparent(forearms[axe_hand],false)

func refresh_tool() -> void:
	var active:=swinging_tool if harvest_motion>0.0 else carried_tool
	axe_model.visible=active=="axe"
	hammer_model.visible=active=="hammer"

func harvest_gesture(tool: String) -> void:
	hammer_contact=Vector3.INF
	if tool=="axe":
		select_axe_hand()
	harvest_motion=SWING_LENGTH
	swinging_tool=tool
	axe_contact=Vector3.INF
	refresh_tool()

func cancel_harvest() -> void:
	hammer_contact=Vector3.INF
	harvest_motion=0.
	axe_contact=Vector3.INF
	refresh_tool()

func pose_axe(target: Vector3, beat: float) -> void:
	var side:=1.0 if axe_hand==1 else -1.0
	var forward:=target-global_position
	forward.y=0.
	if forward.length_squared()<.001:
		return
	forward=forward.normalized()
	var aim:=Basis(Vector3.UP.cross(-forward),Vector3.UP,-forward)
	var shoulder:=arms[axe_hand].global_position
	var ready:=axe_model.global_transform
	var raised:=shoulder+aim*Vector3(.39*side,.31,.13)
	var raised_blade:=aim*Basis(Vector3.BACK,side*2.38)*Basis(Vector3.RIGHT,.40)
	var hit_blade:=aim*Basis(Vector3.BACK,-side*.28)*Basis(Vector3.RIGHT,1.08)
	var hit:=target-hit_blade*AXE_EDGE
	var recoil:=shoulder+aim*Vector3(.39*side,-.12,-.32)
	var recoil_blade:=aim*Basis(Vector3.BACK,side*.72)*Basis(Vector3.RIGHT,.49)
	var grip: Vector3
	var blade: Basis
	if beat<.078:
		var k:=smoothstep(0.,.078,beat)
		grip=ready.origin.lerp(raised,k)
		blade=ready.basis.slerp(raised_blade,k)
	elif beat<=.15:
		# A broad arc stays outside the body, then reaches actual bark.
		var k:=smoothstep(.078,.15,beat)
		grip=raised.lerp(hit,k)+aim.x*side*sin(PI*k)*.15
		blade=raised_blade.slerp(hit_blade,k)
	elif beat<=.18:
		grip=hit
		blade=hit_blade
	elif beat<.27:
		var k:=smoothstep(.18,.27,beat)
		grip=hit.lerp(recoil,k)
		blade=hit_blade.slerp(recoil_blade,k)
	else:
		var k:=smoothstep(.27,SWING_LENGTH,beat)
		grip=recoil.lerp(ready.origin,k)
		blade=recoil_blade.slerp(ready.basis,k)
	var reach:=grip-shoulder
	var distance:=clampf(reach.length(),.06,UPPER_ARM+LOWER_ARM-.004)
	var direction:=reach.normalized()
	if direction==Vector3.ZERO:
		return
	var pole:=aim.x*side-Vector3.UP*.68
	var bend:=(pole-direction*pole.dot(direction)).normalized()
	if bend==Vector3.ZERO:
		bend=direction.cross(forward).normalized()
	var along:=(UPPER_ARM*UPPER_ARM-LOWER_ARM*LOWER_ARM+distance*distance)/(2.*distance)
	var height:=sqrt(maxf(0.,UPPER_ARM*UPPER_ARM-along*along))
	var elbow:=shoulder+direction*along+bend*height
	var hand:=shoulder+direction*distance
	arms[axe_hand].global_basis=limb_basis(elbow-shoulder)
	forearms[axe_hand].global_basis=limb_basis(hand-elbow)
	axe_model.global_basis=blade

# Aim the visible hammer face with fixed-length authoritative arm segments.
func hammer_face_world() -> Vector3:
	return hammer_model.to_global(HAMMER_FACE)

func pose_hammer(target:Vector3,beat:float) -> void:
	if not target.is_finite():return
	var shoulder:Vector3=arms[1].global_position
	var direction:Vector3=(target-shoulder).normalized()
	if direction.length_squared()<.99:return
	var ready:=hammer_model.global_transform
	var hit_basis:=Basis(Quaternion(Vector3.DOWN,direction))
	var hit_grip:=target-hit_basis*HAMMER_FACE
	var raised:=shoulder+global_basis*Vector3(.28,.34,.13)
	var raised_basis:=global_basis*Basis(Vector3.RIGHT,-1.6)
	var recovery:=shoulder+global_basis*Vector3(.24,-.26,-.15)
	var grip:Vector3
	var basis_value:Basis
	if beat<.082:
		var t:=smoothstep(0.,.082,beat)
		grip=ready.origin.lerp(raised,t)
		basis_value=ready.basis.slerp(raised_basis,t)
	elif beat<.15:
		var t:=smoothstep(.082,.15,beat)
		grip=raised.lerp(hit_grip,t)
		basis_value=raised_basis.slerp(hit_basis,t)
	elif beat<=.18:
		grip=hit_grip
		basis_value=hit_basis
	else:
		var t:=smoothstep(.18,SWING_LENGTH,beat)
		grip=hit_grip.lerp(recovery,t)
		basis_value=hit_basis.slerp(ready.basis,t)
	var reach:=grip-shoulder
	if reach.length_squared()<.000001:return
	var distance:=clampf(reach.length(),absf(UPPER_ARM-LOWER_ARM)+.004,UPPER_ARM+LOWER_ARM-.004)
	var along:=(UPPER_ARM*UPPER_ARM-LOWER_ARM*LOWER_ARM+distance*distance)/(2.*distance)
	var axis:=reach.normalized()
	var pole:=global_basis.x-Vector3.UP*.5
	var bend:=pole.slide(axis).normalized()
	if bend.length_squared()<.001:bend=global_basis.z.slide(axis).normalized()
	if bend.length_squared()<.001:return
	var elbow:=shoulder+axis*along+bend*sqrt(maxf(0.,UPPER_ARM*UPPER_ARM-along*along))
	var wrist:=shoulder+axis*distance
	arms[1].global_basis=limb_basis(elbow-shoulder)
	forearms[1].global_basis=limb_basis(wrist-elbow)
	hammer_model.global_basis=basis_value

# Evaluate the authoritative visible impact pose before a resource transaction.
# The usual animation pass repeats this exact contact phase after physics.
func strike_contact_pose(tool:String,target:Vector3) -> Vector3:
	if tool=="axe":
		axe_contact=target
		pose_axe(target,.15)
		return axe_edge_world()
	if tool=="hammer":
		hammer_contact=target
		torso.position.y=minf(torso.position.y,.70)
		pose_hammer(target,.15)
		return hammer_face_world()
	return Vector3.INF

static func limb_basis(toward_hand: Vector3) -> Basis:
	return Basis(Quaternion(Vector3.DOWN,toward_hand.normalized()))

func axe_edge_world() -> Vector3:
	return axe_model.to_global(AXE_EDGE)

func absorb_impact(speed: float) -> void:
	landing=clampf(speed*0.028,0.08,0.24)

func place_gesture() -> void:
	placement=0.33

func animate(delta: float, effort: float, grounded: bool, careful: bool = false) -> void:
	rotation.x = lerpf(rotation.x,0.0,minf(delta*9.0,1.0))
	position.y = lerpf(position.y,0.0,minf(delta*9.0,1.0))
	locomotion = move_toward(locomotion,clampf(effort,0.0,1.0),delta*5.0)
	var pace:=clampf(effort,0.0,1.0)
	var stance_ratio:=lerpf(0.57,0.35,smoothstep(0.52,0.96,pace))
	stride += delta * maxf(0.95,TAU*(6.15*pace)*stance_ratio/0.64)
	var amount := locomotion*(0.36 if grounded else 0.08)
	landing=move_toward(landing,0.0,delta*0.76)
	placement=move_toward(placement,0.0,delta)
	harvest_motion=move_toward(harvest_motion,0.0,delta)
	refresh_tool()
	axe_model.rotation=Vector3(-.18 if harvest_motion==0.0 else -.58,0,0)
	hammer_model.rotation=Vector3(-.29 if harvest_motion==0.0 else -.28,0,0)
	var swing_time:=SWING_LENGTH-harvest_motion
	var chopping:=harvest_motion>0.0 and swinging_tool=="axe" and axe_contact.is_finite()
	var mining:=harvest_motion>0.0 and swinging_tool=="hammer" and hammer_contact.is_finite()
	var tool_side:=1.0 if axe_hand==1 else -1.0
	var plant:=smoothstep(.07,.15,swing_time)*(1.-smoothstep(.18,.34,swing_time)) if chopping else 0.0
	var coil:=sin(PI*smoothstep(0.,.15,swing_time)) if chopping and swing_time<.15 else 0.0
	# Counterweight away from the swing, without moving the player collider or feet.
	torso.position.x=-tool_side*.21*plant
	torso.position.z=-.25*plant+.07*coil
	torso.position.y = lerpf(torso.position.y,(0.70 if mining else (0.80 if careful else 0.91))-landing*0.78+absf(sin(stride))*locomotion*0.034,minf(1.0,delta*12.0))
	torso.rotation.x = lerpf(torso.rotation.x,0.245 if careful else 0.0,minf(delta*9.0,1.0))
	torso.rotation.z = sin(stride)*locomotion*.035+tool_side*(.08*coil-.08*plant)
	if chopping:
		torso.rotation.y=tool_side*(.36*plant-.31*coil)
	for i in range(2):
		var sign_side := -1.0 if i==0 else 1.0
		forearms[i].rotation=Vector3(-.19-amount*.21,0,0)
		arms[i].rotation.y=0.0
		arms[i].rotation.z = lerpf(arms[i].rotation.z,sign_side*0.13,minf(delta*9.0,1.0))
		arms[i].rotation.x = sin(stride)*sign_side*amount-(sin(placement/0.33*PI)*0.99 if i==1 else 0.0)
		var gear_hand:=axe_hand if carried_tool=="axe" or chopping else 1
		if i==gear_hand and (not carried_tool.is_empty() or chopping):
			arms[i].rotation.z=.35*sign_side
			arms[i].rotation.x=arms[i].rotation.x*.44-.23
		if harvest_motion>0.0 and not chopping and i==1:
			# Both poses reach contact with the .15 s gameplay impact, then recover visibly.
			var elapsed:=SWING_LENGTH-harvest_motion
			var heavy:=swinging_tool=="hammer"
			var lifted:float=-2.94 if heavy else -2.61
			var contact:float=-1.35 if heavy else -1.20
			var pose:=lerpf(-.23,lifted,smoothstep(0.,.082,elapsed)) if elapsed<.082 else lerpf(lifted,contact,smoothstep(.082,.15,elapsed))
			arms[i].rotation.x=lerpf(pose,-.23,smoothstep(.19,SWING_LENGTH,elapsed))
			arms[i].rotation.z=lerpf(.57 if not heavy else .34,.35,smoothstep(.15,SWING_LENGTH,elapsed))
			torso.rotation.y=sin(clampf(elapsed/SWING_LENGTH,0.,1.)*PI)*(.18 if heavy else -.23)
			torso.rotation.y=lerpf(torso.rotation.y,.36,plant)
		elif chopping and i!=axe_hand:
			var brace:=maxf(plant,coil*.65)
			arms[i].rotation.x=lerpf(arms[i].rotation.x,.48,brace)
			arms[i].rotation.z=lerpf(arms[i].rotation.z,.51*sign_side,brace)
		elif i==1 and not chopping:
			torso.rotation.y=move_toward(torso.rotation.y,0.,delta*5.)
		legs[i].position.y=(0.83 if careful else 0.893)-landing*0.64
		feet.solve(self,legs[i],knees[i],boots[i],i,stride,pace,grounded)
	if chopping:
		pose_axe(axe_contact,swing_time)
	elif mining:
		if swing_time>=.149 and swing_time<=.181:torso.position.y=minf(torso.position.y,.70)
		pose_hammer(hammer_contact,swing_time)
	# Head-only idle attention. No torso, foot, shoulder or axe-contact change.
	# Fade out immediately when movement or a tool action needs the authored pose.
	var idle:=grounded and pace<.06 and not careful and harvest_motion<=0. and placement<=0. and landing<=0.
	idle_weight=move_toward(idle_weight,1. if idle else 0.,delta*(1.8 if idle else 10.))
	idle_clock=fposmod(idle_clock+delta,24.)
	var glance:=sin(idle_clock*TAU/12.)*.075*idle_weight
	var nod:=sin(idle_clock*TAU/4.)*.016*idle_weight
	head_art.rotation.x=lerpf(head_art.rotation.x,-torso.rotation.x*.28+nod,minf(delta*6.0,1.0))
	head_art.rotation.y=lerpf(head_art.rotation.y,-torso.rotation.y*.18+glance,minf(delta*6.0,1.0))
	if is_instance_valid(face_preview):
		face_preview.update_pose(self,delta,pace,careful,false)
	sync_skin_preview()

# Provisional alternating scramble pose; no claim of contact IK or authored climbing clips.
# Grounded kneeling collapse / recovery for the shipped render rig.
# The physical capsule stays upright; no ragdoll impulses or root translation.
func pose_exhaustion(fraction:float)->void:
	var t:=smoothstep(0.0,1.0,clampf(fraction,0.0,1.0))
	torso.position=Vector3(0,lerpf(.91,.44,t),0)
	torso.rotation=Vector3(-.92*t,0,.10*t)
	head_art.rotation=Vector3(.24*t,0,-.08*t)
	for i in range(2):
		var sign_side:float=-1.0 if i==0 else 1.0
		legs[i].position.y=lerpf(.893,.448,t)
		feet.solve(self,legs[i],knees[i],boots[i],i,0.0,0.0,true)
		arms[i].rotation=Vector3(-.26*t,0,sign_side*(.13+.13*t))
		forearms[i].rotation=Vector3(-.35*t,0,0)
	axe_model.hide()
	hammer_model.hide()

func pose_mountain(phase:float)->void:
	torso.rotation.x=-.30
	torso.rotation.z=sin(phase)*.10
	for i:int in range(2):
		var wave:=sin(phase+float(i)*PI)
		var side:float=-1.0 if i==0 else 1.0
		arms[i].rotation.x=-2.05+.38*wave
		arms[i].rotation.z=side*.24
		forearms[i].rotation.x=-.58-.24*wave
		legs[i].rotation.x=-.35-.33*wave
		knees[i].rotation.x=.68+.32*wave
		head_art.rotation.x=.12

func animate_swim(delta: float, speed: float, diving: bool) -> void:
	hammer_contact=Vector3.INF
	idle_weight=0.
	harvest_motion=0.0
	axe_contact=Vector3.INF
	torso.position.x=0.0
	torso.position.z=0.0
	torso.rotation.y=0.0
	axe_model.hide()
	hammer_model.hide()
	feet.reset()
	var drive := clampf(speed / 2.75,0.0,1.0)
	var pitch_goal := -0.35 if diving and drive<0.12 else lerpf(-0.12,-1.05,drive)
	rotation.x = lerpf(rotation.x,pitch_goal,minf(delta*6.5,1.0))
	position.y = lerpf(position.y,drive*0.42,minf(delta*6.5,1.0))
	stride += delta*lerpf(3.3,6.0,drive)
	torso.position.y = 0.91 + sin(stride*1.1)*0.025
	torso.rotation.x = lerpf(torso.rotation.x,0.0,minf(delta*9.0,1.0))
	torso.rotation.z = sin(stride)*drive*0.12
	head_art.rotation=Vector3.ZERO
	for i in range(2):
		var phase := stride+i*PI
		forearms[i].rotation=Vector3(-.28,0,0)
		arms[i].rotation.y=0.0
		arms[i].rotation.z = (-1.0 if i==0 else 1.0)*lerpf(0.37,0.18,drive)
		arms[i].rotation.x = lerpf(-0.26,-0.92,drive)+sin(phase)*lerpf(0.29,0.79,drive)
		legs[i].position.y=0.91
		legs[i].rotation.x = sin(phase+0.56)*lerpf(0.24,0.35,drive)
		knees[i].rotation.x = -maxf(0.0,cos(phase))*0.36
		boots[i].rotation.x = 0.12
	if is_instance_valid(face_preview):
		face_preview.update_pose(self,delta,drive,false,true)
	sync_skin_preview()
