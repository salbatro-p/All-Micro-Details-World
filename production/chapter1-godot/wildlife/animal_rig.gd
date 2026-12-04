extends Node3D
## Original runtime geometry and native two-link support legs. Forward is -Z.
const Art = preload("res://presentation/art.gd")
var body_root: Node3D
var neck: Node3D
var ears: Array[Node3D] = []
var ear_rest: Array[Vector3] = []
var tail: Node3D
var hips: Array[Node3D] = []
var knees: Array[Node3D] = []
var hooves: Array[Node3D] = []
var broad := true
var upper := 0.30
var lower := 0.33
var stride := 0.0
var step_rate := 0.0
var phase_bias := 0.0
var breath := 0.0
var ground_cache: Array[float] = [0.0,0.0,0.0,0.0]
var fitted_sample := 0.0

static func pivot(parent: Node3D,at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position=at
	parent.add_child(node)
	return node

func setup(is_boar: bool) -> void:
	broad=is_boar
	upper=0.31 if broad else 0.45
	lower=0.33 if broad else 0.44
	var coat := "#544036" if broad else "#a57252"
	var dark := "#342c29" if broad else "#54433b"
	var mane := "#6f5443" if broad else "#bf956d"
	var shoulder := 0.73 if broad else 0.96
	body_root=pivot(self,Vector3(0,shoulder,0))
	Art.sphere(body_root,Vector3(0,0.07,0.05),Vector3(0.75,0.65,1.32) if broad else Vector3(0.52,0.58,1.33),coat,true)
	Art.sphere(body_root,Vector3(0,0.18,-0.27),Vector3(0.63,0.63,0.70) if broad else Vector3(0.48,0.56,0.60),mane,true)
	Art.sphere(body_root,Vector3(0,0.02,0.48),Vector3(0.53,0.51,0.58) if broad else Vector3(0.47,0.54,0.55),coat,true)
	if broad:
		for i in range(7):
			var z := -0.32+i*0.09
			Art.sphere(body_root,Vector3(0,0.48-i*0.016,z),Vector3(0.17,0.18,0.15),dark,true).rotation.x=-0.28
	else:
		Art.sphere(body_root,Vector3(0,-0.10,0.48),Vector3(0.35,0.39,0.29),"#d7b899",true)
	var tail_at := Vector3(0,0.20,0.74)
	tail=pivot(body_root,tail_at)
	Art.sphere(tail,Vector3.ZERO,Vector3(0.12,0.13,0.28),dark,true).rotation.x=0.30
	neck=pivot(body_root,Vector3(0,0.13,-0.44))
	var head_y := 0.02 if broad else 0.45
	Art.sphere(neck,Vector3(0,head_y*0.54,-0.13),Vector3(0.45,0.44,0.70) if broad else Vector3(0.29,0.66,0.38),coat,true).rotation.x=-0.25
	Art.sphere(neck,Vector3(0,head_y,-0.30),Vector3(0.44,0.39,0.35) if broad else Vector3(0.35,0.35,0.44),mane,true)
	Art.sphere(neck,Vector3(0,head_y-0.08,-0.55),Vector3(0.30,0.21,0.30) if broad else Vector3(0.22,0.20,0.29),dark,true)
	for side in [-1.0,1.0]:
		var ear := Art.sphere(neck,Vector3(side*0.145,head_y+0.175,-0.20),Vector3(0.145,0.22,0.093) if broad else Vector3(0.13,0.30,0.12),coat,true)
		ear.rotation.z=side*-0.62
		ears.append(ear)
		ear_rest.append(ear.rotation)
		Art.sphere(neck,Vector3(side*0.171,head_y+0.034,-0.37),Vector3(0.038,0.037,0.041),"#1b1916")
		if broad:
			Art.tube(neck,Vector3(side*0.155,-0.12,-0.43),Vector3(side*0.22,0.018,-0.49),0.024,"#c1ad87",0.13)
	for row in range(2):
		for side in [-1.0,1.0]:
			var hx: float = side*(0.245 if broad else 0.19)
			var hz := -0.41 if row==0 else 0.46
			var h := pivot(self,Vector3(hx,upper+lower,hz))
			hips.append(h)
			var k := pivot(h,Vector3(0,-upper,0))
			knees.append(k)
			hooves.append(pivot(k,Vector3(0,-lower,0)))
			Art.sphere(h,Vector3(0,-upper*0.37,0),Vector3(0.20 if broad else 0.135,upper*1.27,0.23 if broad else 0.15),coat,true)
			Art.tube(k,Vector3.ZERO,Vector3(0,-lower+0.025,0),0.055 if broad else 0.036,dark,0.12)
			Art.sphere(hooves[-1],Vector3(0,0.033,-0.036),Vector3(0.115 if broad else 0.084,0.087,0.14),dark,true)
			for toe in [-1.0,1.0]:
				Art.box(hooves[-1],Vector3(toe*0.024,0.034,-0.073),Vector3(0.036,0.066,0.070),dark)

func animate(dt: float,speed: float,mode: int,grounded: bool) -> void:
	breath += dt
	var weight := clampf(speed/4.5,0.0,1.0)
	step_rate=move_toward(step_rate,speed,dt*11.0)
	stride += dt * step_rate * (3.65 if broad else 3.1)
	var alert := mode==1
	var warn := mode==2
	var charge := mode==3
	var recover := mode==4
	var flee := mode==5
	# Pose changes precede the response: feed, listen, brace, rush/escape, recover.
	var head_pitch:float=-0.18+sin(breath*1.8)*.08
	if alert: head_pitch=.16
	elif warn: head_pitch=-.32
	elif charge: head_pitch=.27
	elif recover: head_pitch=-.19
	elif flee: head_pitch=.12
	neck.rotation.x=lerpf(neck.rotation.x,head_pitch,minf(1.0,dt*9.0))
	neck.rotation.y=lerpf(neck.rotation.y,sin(breath*2.0)*.18 if mode==0 else 0.0,minf(1.0,dt*8.0))
	for i in range(ears.size()):
		var side:float=-1.0 if i==0 else 1.0
		var target:Vector3=ear_rest[i]
		target.x+=(-.38 if warn or charge else (.18 if alert else .04*sin(breath*2.1+i)))
		target.z+=side*(.20 if alert else (-.22 if warn or charge else 0.0))
		ears[i].rotation=ears[i].rotation.lerp(target,minf(1.0,dt*8.0))
	tail.rotation.x=lerpf(tail.rotation.x,-.66 if flee else (.22 if warn else .06*sin(breath*3.0)),minf(1.0,dt*8.0))
	tail.rotation.y=sin(stride)*weight*.13
	var low := -0.065 if warn else 0.0
	body_root.position.y=(0.73 if broad else 0.96)+low+sin(stride*2.0)*weight*0.034+sin(breath*3.1)*0.009
	body_root.rotation.x=sin(stride)*weight*0.047+(0.09 if charge else 0.0)
	body_root.rotation.z=sin(stride)*weight*0.055
	fitted_sample-=dt
	var sample_ground := grounded and fitted_sample<=0.0
	if sample_ground:
		fitted_sample=0.046
	for i in range(4):
		var phase := stride+(PI if i in [1,2] else 0.0)
		var reach := sin(phase)*(0.17 if broad else 0.22)*clampf(speed/1.4,0.0,1.0)
		var lift := maxf(0.0,cos(phase))*(0.13 if broad else 0.20)*clampf(speed/1.7,0.0,1.0)
		if not grounded:
			lift+=0.12
		# Controlled diagonal gait, distal joint solves against the stride target.
		if sample_ground:
			var h := hips[i].position
			var target := to_global(Vector3(h.x,0.0,h.z+reach))
			var floor_ray := PhysicsRayQueryParameters3D.create(target+Vector3.UP*0.42,target-Vector3.UP*0.37,1)
			var hit := get_world_3d().direct_space_state.intersect_ray(floor_ray)
			ground_cache[i]=clampf(hit.position.y-target.y,-0.20,0.22) if hit.has("position") else 0.0
		var drop: float = upper+lower-0.035-lift+low-(ground_cache[i] if grounded else 0.0)
		var distance := clampf(Vector2(drop,reach).length(),0.10,upper+lower-0.003)
		var bend := acos(clampf((upper*upper+lower*lower-distance*distance)/(2.0*upper*lower),-1.0,1.0))
		var bend_offset := PI-bend
		var hip_offset := acos(clampf((upper*upper+distance*distance-lower*lower)/(2.0*upper*distance),-1.0,1.0))
		var direction := -1.0 if i<2 else 1.0
		hips[i].position.y=upper+lower+low
		hips[i].rotation.x=-atan2(reach,drop)-hip_offset*direction
		knees[i].rotation.x=bend_offset*direction
		hooves[i].rotation.x=-hips[i].rotation.x-knees[i].rotation.x
