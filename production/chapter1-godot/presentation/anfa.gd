extends Node3D
## Custom reference-inspired silhouette, no likeness textures. Art-only articulated joints.
const Art = preload("res://presentation/art.gd")
var torso: Node3D
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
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
		Art.sphere(leg,Vector3(0,-0.245,0.008),Vector3(0.239,0.59,0.252),"#343a40")
		Art.sphere(leg,Vector3(0,-0.55,0.006),Vector3(0.205,0.50,0.206),"#30373e")
		Art.sphere(leg,Vector3(0,-0.802,-0.085),Vector3(0.23,0.175,0.37),"#41464a")
		Art.box(leg,Vector3(0,-0.875,-0.083),Vector3(0.209,0.055,0.298),"#20282c")
		Art.tube(torso,Vector3(side*0.205,0.47,0.18),Vector3(side*0.221,0.06,0.10),0.026,"#313e3e")
	var pack := Art.sphere(torso,Vector3(0,0.249,0.30),Vector3(0.441,0.474,0.30),"#2e6260")
	Art.sphere(torso,Vector3(0,0.126,0.406),Vector3(0.331,0.211,0.16),"#427a70")
	Art.sphere(torso,Vector3(0,0.396,0.387),Vector3(0.369,0.139,0.185),"#315551")
	pack.rotation.x = -0.10
	for side in [-1.0,1.0]:
		Art.box(torso,Vector3(side*0.141,0.367,0.471),Vector3(0.047,0.054,0.014),"#bd9a62",0.36)

func animate(delta: float, effort: float, grounded: bool, careful: bool = false) -> void:
	rotation.x = lerpf(rotation.x,0.0,minf(delta*9.0,1.0))
	position.y = lerpf(position.y,0.0,minf(delta*9.0,1.0))
	locomotion = move_toward(locomotion,clampf(effort,0.0,1.0),delta*5.0)
	stride += delta * lerpf(5.0,11.0,locomotion)
	var amount := locomotion*(0.36 if grounded else 0.08)
	torso.position.y = lerpf(torso.position.y,(0.80 if careful else 0.91)+absf(sin(stride))*locomotion*0.034,minf(1.0,delta*12.0))
	torso.rotation.x = lerpf(torso.rotation.x,0.245 if careful else 0.0,minf(delta*9.0,1.0))
	torso.rotation.z = sin(stride)*locomotion*0.035
	for i in range(2):
		var sign_side := -1.0 if i==0 else 1.0
		arms[i].rotation.z = lerpf(arms[i].rotation.z,sign_side*0.13,minf(delta*9.0,1.0))
		arms[i].rotation.x = sin(stride)*sign_side*amount
		legs[i].rotation.x = -sin(stride)*sign_side*amount

func animate_swim(delta: float, speed: float, diving: bool) -> void:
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
		legs[i].rotation.x = sin(phase+0.56)*lerpf(0.24,0.35,drive)
