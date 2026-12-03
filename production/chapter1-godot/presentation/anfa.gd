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
	Art.sphere(torso,Vector3(0,0.29,0),Vector3(0.60,0.63,0.39),"#c6ba9e")
	Art.sphere(torso,Vector3(0,0.27,-0.101),Vector3(0.43,0.41,0.19),"#42736c")
	for band in range(4):
		var height := 0.095+band*0.115
		var width := [0.49,0.56,0.59,0.48][band] as float
		Art.sphere(torso,Vector3(0,height,0.005),Vector3(width,0.136,0.384),"#d2c6ac" if band%2==0 else "#c7bca1")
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
		Art.sphere(arm,Vector3(0,-0.162,0),Vector3(0.194,0.430,0.188),"#c8bda0")
		for i in range(3):
			Art.sphere(arm,Vector3(0,-0.094-i*0.081,0.012),Vector3(0.190-i*0.015,0.103,0.190-i*0.013),"#cdbfa4")
		Art.sphere(arm,Vector3(0,-0.331,0.009),Vector3(0.139,0.087,0.132),"#8e846d")
		Art.sphere(arm,Vector3(0,-0.39,0),Vector3(0.117,0.152,0.103),"#a47657")
		var leg := joint(self,Vector3(side*0.143,0.91,0))
		legs.append(leg)
		Art.sphere(leg,Vector3(0,-0.214,0.006),Vector3(0.239,0.48,0.252),"#343a40")
		var knee := joint(leg,Vector3(0,-0.423,0))
		knees.append(knee)
		Art.sphere(knee,Vector3(0,-0.18,0.006),Vector3(0.205,0.42,0.206),"#30373e")
		var foot := joint(knee,Vector3(0,-0.414,0))
		boots.append(foot)
		Art.sphere(foot,Vector3(0,-0.001,-0.073),Vector3(0.23,0.155,0.34),"#41464a")
		Art.box(foot,Vector3(0,-0.054,-0.071),Vector3(0.209,0.036,0.28),"#20282c")
		Art.tube(torso,Vector3(side*0.205,0.47,0.18),Vector3(side*0.221,0.06,0.10),0.026,"#313e3e")
	axe_model=tool_mesh(arms[1],false)
	hammer_model=tool_mesh(arms[1],true)
	var pack := Art.sphere(torso,Vector3(0,0.249,0.30),Vector3(0.441,0.474,0.30),"#2e6260")
	Art.sphere(torso,Vector3(0,0.126,0.406),Vector3(0.331,0.211,0.16),"#427a70")
	Art.sphere(torso,Vector3(0,0.396,0.387),Vector3(0.369,0.139,0.185),"#315551")
	pack.rotation.x = -0.10
	for side in [-1.0,1.0]:
		Art.box(torso,Vector3(side*0.141,0.367,0.471),Vector3(0.047,0.054,0.014),"#bd9a62",0.36)

func tool_mesh(parent: Node3D,stone: bool) -> Node3D:
	var model:=joint(parent,Vector3(0,-.39,-.062))
	Art.tube(model,Vector3(0,0,.10),Vector3(0,0,-.60),.027,"#785541")
	Art.box(model,Vector3(0,0,-.53),Vector3(.095,.26,.12) if stone else Vector3(.072,.26,.145),"#606a65" if stone else "#83938a",.32 if stone else .64)
	Art.box(model,Vector3(0,0,-.49),Vector3(.081,.071,.13),"#b38a5d")
	model.hide()
	return model

func harvest_gesture(tool: String) -> void:
	harvest_motion=.33
	axe_model.visible=tool=="axe"
	hammer_model.visible=tool=="hammer"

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
	if harvest_motion==0.0:
		axe_model.hide()
		hammer_model.hide()
	torso.position.y = lerpf(torso.position.y,(0.80 if careful else 0.91)-landing*0.78+absf(sin(stride))*locomotion*0.034,minf(1.0,delta*12.0))
	torso.rotation.x = lerpf(torso.rotation.x,0.245 if careful else 0.0,minf(delta*9.0,1.0))
	torso.rotation.z = sin(stride)*locomotion*0.035
	for i in range(2):
		var sign_side := -1.0 if i==0 else 1.0
		arms[i].rotation.z = lerpf(arms[i].rotation.z,sign_side*0.13,minf(delta*9.0,1.0))
		arms[i].rotation.x = sin(stride)*sign_side*amount-(sin(placement/0.33*PI)*0.99 if i==1 else 0.0)
		if harvest_motion>0.0 and i==1:
			var beat:=1.0-harvest_motion/.33
			var pose:=lerpf(-.15,-2.38,smoothstep(0.0,.27,beat)) if beat<.27 else lerpf(-2.38,-.76,smoothstep(.27,.48,beat))
			arms[i].rotation.x=lerpf(pose,0.0,smoothstep(.54,1.0,beat))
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
