extends Node3D
## Custom reference-inspired silhouette, no likeness textures. Art-only articulated joints.
const Art = preload("res://presentation/art.gd")
var torso: Node3D
var arms: Array[Node3D] = []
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
	Art.sphere(torso,Vector3(0,0.29,0),Vector3(0.60,0.63,0.39),"#d3d3c9")
	Art.sphere(torso,Vector3(0,0.27,-0.101),Vector3(0.43,0.41,0.19),"#2b6576")
	for band in range(4):
		var height := 0.095+band*0.115
		var width := [0.49,0.56,0.59,0.48][band] as float
		Art.sphere(torso,Vector3(0,height,0.005),Vector3(width,0.136,0.384),"#e3e1d8" if band%2==0 else "#c9ccc7")
	Art.sphere(torso,Vector3(0,0.51,0.09),Vector3(0.36,0.23,0.31),"#a6997f")
	Art.sphere(torso,Vector3(0,0.70,-0.031),Vector3(0.28,0.38,0.27),"#a87955")
	Art.sphere(torso,Vector3(0,0.803,-0.038),Vector3(0.294,0.190,0.29),"#282927")
	for lock in range(6):
		var hair := Art.sphere(torso,Vector3(-0.107+lock*0.043,0.837+(lock%3)*0.011,0.019),Vector3(0.082,0.09,0.16),"#312f2a")
		hair.rotation.z = -0.24+0.14*lock
	Art.sphere(torso,Vector3(0,0.605,-0.061),Vector3(0.235,0.12,0.21),"#483b33")
	for side in [-1.0,1.0]:
		Art.sphere(torso,Vector3(0.134*side,0.70,-0.01),Vector3(0.068,0.099,0.09),"#9c6e50")
		var arm := joint(torso,Vector3(side*0.277,0.445,0.009))
		arms.append(arm)
		arm.rotation.z = side*0.13
		Art.sphere(arm,Vector3(0,-0.162,0),Vector3(0.194,0.430,0.188),"#d0d0c8")
		for i in range(3):
			Art.sphere(arm,Vector3(0,-0.094-i*0.081,0.012),Vector3(0.190-i*0.015,0.103,0.190-i*0.013),"#e0ded3")
		Art.sphere(arm,Vector3(0,-0.331,0.009),Vector3(0.139,0.087,0.132),"#8e846d")
		Art.sphere(arm,Vector3(0,-0.39,0),Vector3(0.117,0.152,0.103),"#a47657")
		var leg := joint(self,Vector3(side*0.143,0.91,0))
		legs.append(leg)
		Art.sphere(leg,Vector3(0,-0.214,0.006),Vector3(0.239,0.48,0.252),"#292e34")
		var knee := joint(leg,Vector3(0,-0.423,0))
		knees.append(knee)
		Art.sphere(knee,Vector3(0,-0.18,0.006),Vector3(0.205,0.42,0.206),"#252b31")
		var foot := joint(knee,Vector3(0,-0.414,0))
		boots.append(foot)
		Art.sphere(foot,Vector3(0,-0.001,-0.073),Vector3(0.23,0.155,0.34),"#41464a")
		Art.box(foot,Vector3(0,-0.054,-0.071),Vector3(0.209,0.036,0.28),"#20282c")
		Art.tube(torso,Vector3(side*0.205,0.47,0.18),Vector3(side*0.221,0.06,0.10),0.026,"#313e3e")
	axe_model=tool_mesh(arms[1],false)
	hammer_model=tool_mesh(arms[1],true)
	var pack := Art.sphere(torso,Vector3(0,0.254,0.293),Vector3(.445,.51,.28),"#2d6575")
	Art.box(torso,Vector3(0,.244,.344),Vector3(.30,.38,.16),"#2d6575")
	Art.sphere(torso,Vector3(0,.085,.36),Vector3(.40,.16,.26),"#25343b")
	Art.sphere(torso,Vector3(0,.42,.35),Vector3(.40,.14,.19),"#386d7a")
	Art.tube(torso,Vector3(-.145,.414,.44),Vector3(.145,.414,.44),.012,"#a5bcb5",0)
	Art.tube(torso,Vector3(.09,.13,.43),Vector3(.09,.35,.43),.012,"#223c43",0)
	Art.tube(torso,Vector3(-.07,.49,.29),Vector3(.07,.49,.29),.021,"#2c3638",0)
	pack.rotation.x = -0.10
	for side in [-1.0,1.0]:
		Art.box(torso,Vector3(side*0.141,0.367,0.471),Vector3(0.047,0.054,0.014),"#bd9a62",0.36)

func tool_mesh(parent: Node3D,stone: bool) -> Node3D:
	var model:=joint(parent,Vector3(.035,-.39,-.015))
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

func carry(tool: String) -> void:
	carried_tool=tool
	refresh_tool()

func refresh_tool() -> void:
	var active:=swinging_tool if harvest_motion>0.0 else carried_tool
	axe_model.visible=active=="axe"
	hammer_model.visible=active=="hammer"

func harvest_gesture(tool: String) -> void:
	harvest_motion=SWING_LENGTH
	swinging_tool=tool
	refresh_tool()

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
	axe_model.rotation.x=-.18 if harvest_motion==0.0 else -.58
	hammer_model.rotation.x=-.29 if harvest_motion==0.0 else -.28
	torso.position.y = lerpf(torso.position.y,(0.80 if careful else 0.91)-landing*0.78+absf(sin(stride))*locomotion*0.034,minf(1.0,delta*12.0))
	torso.rotation.x = lerpf(torso.rotation.x,0.245 if careful else 0.0,minf(delta*9.0,1.0))
	torso.rotation.z = sin(stride)*locomotion*0.035
	for i in range(2):
		var sign_side := -1.0 if i==0 else 1.0
		arms[i].rotation.z = lerpf(arms[i].rotation.z,sign_side*0.13,minf(delta*9.0,1.0))
		arms[i].rotation.x = sin(stride)*sign_side*amount-(sin(placement/0.33*PI)*0.99 if i==1 else 0.0)
		if i==1 and not carried_tool.is_empty():
			arms[i].rotation.z=.35
			arms[i].rotation.x=arms[i].rotation.x*.44-.23
		if harvest_motion>0.0 and i==1:
			# Both poses reach contact with the .15 s gameplay impact, then recover visibly.
			var elapsed:=SWING_LENGTH-harvest_motion
			var heavy:=swinging_tool=="hammer"
			var lifted:float=-2.94 if heavy else -2.61
			var contact:float=-1.35 if heavy else -1.20
			var pose:=lerpf(-.23,lifted,smoothstep(0.,.082,elapsed)) if elapsed<.082 else lerpf(lifted,contact,smoothstep(.082,.15,elapsed))
			arms[i].rotation.x=lerpf(pose,-.23,smoothstep(.19,SWING_LENGTH,elapsed))
			arms[i].rotation.z=lerpf(.57 if not heavy else .34,.35,smoothstep(.15,SWING_LENGTH,elapsed))
			torso.rotation.y=sin(clampf(elapsed/SWING_LENGTH,0.,1.)*PI)*(.18 if heavy else -.23)
		elif i==1:
			torso.rotation.y=move_toward(torso.rotation.y,0.,delta*5.)
		legs[i].position.y=(0.83 if careful else 0.893)-landing*0.64
		feet.solve(self,legs[i],knees[i],boots[i],i,stride,pace,grounded)

func animate_swim(delta: float, speed: float, diving: bool) -> void:
	harvest_motion=0.0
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
	for i in range(2):
		var phase := stride+i*PI
		arms[i].rotation.z = (-1.0 if i==0 else 1.0)*lerpf(0.37,0.18,drive)
		arms[i].rotation.x = lerpf(-0.26,-0.92,drive)+sin(phase)*lerpf(0.29,0.79,drive)
		legs[i].position.y=0.91
		legs[i].rotation.x = sin(phase+0.56)*lerpf(0.24,0.35,drive)
		knees[i].rotation.x = -maxf(0.0,cos(phase))*0.36
		boots[i].rotation.x = 0.12
