extends CharacterBody3D
## One detailed animal agent; navigation sampled from the native terrain/colliders.
const Rig = preload("res://wildlife/animal_rig.gd")
const Log = preload("res://wildlife/track_ledger.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
var hero_visual: Node3D
enum Mood { FORAGE, ALERT, WARN, CHARGE, RECOVER, FLEE }
const START_BOAR := Vector2(12.6,-9.6)
const START_DEER := Vector2(-24.3,-19.8)
const MARKS := ["","DISTURBED","WARNING | BACK AWAY","CHARGE","RECOVERING","FLEEING"]
const OBSERVE_MIN:=3.4
const OBSERVE_MAX:=10.5
const OBSERVE_LEVEL:=2.35
const OBSERVE_SECONDS:=1.30
var home := Vector2.ZERO
var id := ""
var boar := true
var mood := Mood.FORAGE
var phase_left := 0.0
var awareness := 0.0
var charge_vector := Vector2.ZERO
var wander := 0.0
var nearby := false
var hit_once := false
var observation := 0.0
var last_sensed := false
var observing_now:=false
var alert_label: Label3D
var body: Node3D
var host: Node3D
var snort: AudioStreamPlayer3D

func setup(game: Node3D,is_boar: bool) -> void:
	host=game
	boar=is_boar
	id="shore_boar" if boar else "ridge_deer"
	name="ShoreBoar" if boar else "RidgeDeer"
	collision_layer=8
	collision_mask=7
	floor_snap_length=0.28
	floor_max_angle=deg_to_rad(38.0)
	floor_stop_on_slope=true
	home=START_BOAR if boar else START_DEER
	position=Vector3(home.x,host.ground(home.x,home.y)+0.16,home.y)
	var hull := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius=0.36 if boar else 0.27
	capsule.height=1.41
	hull.position.y=capsule.radius+0.035
	hull.rotation.x=PI/2.0
	hull.shape=capsule
	add_child(hull)
	body=Rig.new()
	add_child(body)
	body.setup(boar)
	if "--p05-hero-wildlife" in OS.get_cmdline_user_args():
		var candidate:=Hero.new()
		add_child(candidate)
		if candidate.setup(boar):
			hero_visual=candidate
			body.hide()
		else:
			remove_child(candidate)
			candidate.queue_free()
	alert_label=Label3D.new()
	alert_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	alert_label.font_size=42
	alert_label.outline_size=11
	alert_label.position.y=1.59 if boar else 1.96
	alert_label.pixel_size=0.0041
	alert_label.visibility_range_end=13.0
	alert_label.hide()
	add_child(alert_label)
	if DisplayServer.get_name()!="headless":
		snort=AudioStreamPlayer3D.new()
		snort.max_distance=20.0
		snort.unit_size=5.0
		snort.stream=alert_audio()
		add_child(snort)

static func alert_audio() -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(3200)
	var rng := RandomNumberGenerator.new()
	rng.seed=72415
	var breath := 0.0
	for i in range(samples.size()):
		var t := float(i)/8000.0
		breath=lerpf(breath,rng.randf_range(-1.0,1.0),0.19)
		var envelope := sin(PI*float(i)/samples.size())
		samples[i]=(breath*0.52+sin(t*TAU*(108.0-t*40.0))*0.17)*envelope
	return preload("res://presentation/soundscape.gd").pcm(samples,false)

func unobstructed(start: Vector3,end: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(start,end,1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func can_stand(at: Vector2) -> bool:
	if at.distance_to(home)>13.2 or at.length()<8.5:
		return false
	var from := Vector3(at.x,global_position.y+1.35,at.y)
	var query := PhysicsRayQueryParameters3D.create(from,from-Vector3.UP*2.44,1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.normal.y>=0.73 and hit.position.y>0.25 and absf(hit.position.y-global_position.y)<=0.67

func choose_direction(desired: Vector2) -> Vector2:
	if desired.is_zero_approx():
		return desired
	var here := Vector2(position.x,position.z)
	for a in [0.0,0.48,-0.48,0.92,-0.92,1.57,-1.57]:
		var attempt := desired.rotated(a)
		if can_stand(here+attempt*0.68):
			return attempt
	return Vector2.ZERO

func signal_state(mode: int,duration: float=0.0) -> void:
	mood=mode
	phase_left=duration
	if mood not in [Mood.FORAGE,Mood.ALERT]: observing_now=false
	if mode==Mood.WARN:
		alert_label.modulate=Color("#ffe0a0")
		if is_instance_valid(snort) and not host.soundscape.muted and float(host.prefs.values.volume)>0.01:
			snort.volume_db=-6.0+linear_to_db(maxf(0.01,host.prefs.values.volume))
			snort.play()
	elif mode==Mood.CHARGE:
		alert_label.modulate=Color("#ffad92")
	else:
		alert_label.modulate=Color("#e8dfc7")

# Solid cover attenuates noise, but does not grant magical silence.
# Keep clear-ground ranges unchanged; crouching is still the quiet approach.
static func hearing_range(stealth:bool,sprint:bool,move_speed:float,clear_path:bool) -> float:
	if stealth or move_speed<=0.8: return 0.0
	var radius:float=10.5 if sprint else 4.2
	return radius if clear_path else radius*0.45

static func observation_window(animal_at:Vector3,actor_at:Vector3) -> bool:
	var distance:float=Vector2(actor_at.x-animal_at.x,actor_at.z-animal_at.z).length()
	return absf(actor_at.y-animal_at.y)<OBSERVE_LEVEL and distance>=OBSERVE_MIN and distance<=OBSERVE_MAX

static func threat_rank(mode:int) -> int:
	match mode:
		Mood.CHARGE: return 4
		Mood.WARN: return 3
		Mood.ALERT: return 2
		Mood.FLEE: return 1
	return 0

func advance(dt: float,actor: CharacterBody3D,stealth: bool,sprint: bool,move_speed: float) -> void:
	var p := Vector2(actor.position.x,actor.position.z)
	var here := Vector2(position.x,position.z)
	var toward := p-here
	var dist := toward.length()
	if dist>31.0:
		nearby=false
		observing_now=false
		observation=0.0
		mood=Mood.FORAGE
		awareness=0.0
		velocity=Vector3.ZERO
		alert_label.hide()
		return
	nearby=true
	var same_level := absf(actor.position.y-position.y)<2.35
	var line := same_level and dist<13.0 and unobstructed(position+Vector3.UP*0.90,actor.position+Vector3.UP*(0.92 if stealth else 1.32))
	var heard := same_level and dist<hearing_range(stealth,sprint,move_speed,line)
	var facing := Vector2(-sin(rotation.y),-cos(rotation.y))
	var visible := line and dist<(2.35 if stealth else 7.3) and (dist<2.0 or facing.dot(toward.normalized())>-0.18)
	last_sensed=visible or heard
	awareness=clampf(awareness+dt*(2.55 if heard and sprint else (1.05 if last_sensed else -1.25)),0.0,1.0)
	observing_now=line and stealth and observation_window(position,actor.position) and mood in [Mood.FORAGE,Mood.ALERT]
	observation=clampf(observation+dt*(1.0 if observing_now else -2.0),0.0,1.7)
	phase_left=maxf(0.0,phase_left-dt)
	wander+=dt
	var direction:=Vector2.ZERO
	var speed:=0.0
	match mood:
		Mood.FORAGE:
			if awareness>=0.60:
				signal_state(Mood.ALERT,0.68)
			var goal:=home+Vector2(sin(wander*0.27),cos(wander*0.31))*2.2
			direction=(goal-here).normalized()
			speed=0.75 if here.distance_to(goal)>0.45 else 0.0
		Mood.ALERT:
			direction=toward.normalized()
			if awareness<=0.12 or dist>11.3:
				signal_state(Mood.FORAGE)
			elif phase_left<=0.0 and awareness>=0.86:
				if not boar:
					signal_state(Mood.FLEE,2.75)
				elif dist<6.1 and line:
					signal_state(Mood.WARN,1.22)
		Mood.WARN:
			direction=toward.normalized()
			if not line or dist>7.2:
				# Retreat and cover work before commitment; charge direction still locks at launch.
				signal_state(Mood.RECOVER,1.9)
			elif phase_left<=0.0:
				charge_vector=direction
				hit_once=false
				signal_state(Mood.CHARGE,0.93)
		Mood.CHARGE:
			direction=charge_vector
			speed=5.35
			if phase_left<=0.0 or not can_stand(here+direction*0.65):
				signal_state(Mood.RECOVER,2.6)
				speed=0.0
		Mood.RECOVER:
			if phase_left<=0.0:
				awareness=0.0
				signal_state(Mood.FORAGE)
		Mood.FLEE:
			direction=(-toward).normalized()
			speed=4.25
			if phase_left<=0.0 or dist>15.5:
				awareness=0.0
				signal_state(Mood.FORAGE)
	if speed>0.0 and mood!=Mood.CHARGE:
		direction=choose_direction(direction)
	var target_yaw:=atan2(-direction.x,-direction.y)
	if not direction.is_zero_approx():
		rotation.y=lerp_angle(rotation.y,target_yaw,minf(1.0,dt*(11.0 if mood!=Mood.CHARGE else 18.0)))
	var velocity_xz:=Vector2(velocity.x,velocity.z).move_toward(direction*speed,dt*(28.0 if mood==Mood.CHARGE else 11.0))
	velocity.x=velocity_xz.x
	velocity.z=velocity_xz.y
	velocity.y=-0.15 if is_on_floor() else maxf(-18.0,velocity.y-9.81*dt)
	move_and_slide()
	if mood==Mood.CHARGE:
		for i in range(get_slide_collision_count()):
			var collision:=get_slide_collision(i)
			if collision.get_collider()==actor and not hit_once and host.state.health>0:
				hit_once=true
				host.state.health=maxi(0,host.state.health-16)
				host.hud.impact_feedback("Boar impact  -16 HP")
				signal_state(Mood.RECOVER,2.6)
				break
			if absf(collision.get_normal().y)<0.46:
				signal_state(Mood.RECOVER,2.6)
				break
	if position.y<0.1 or here.distance_to(home)>15.0:
		position=Vector3(home.x,host.ground(home.x,home.y)+0.12,home.y)
		velocity=Vector3.ZERO
		signal_state(Mood.FORAGE)
	var actual:=get_real_velocity()
	var actual_speed:=Vector2(actual.x,actual.z).length()
	body.animate(dt,actual_speed,mood,is_on_floor())
	if is_instance_valid(hero_visual): hero_visual.animate(actual_speed,mood)
	alert_label.visible=line and dist<10.3 and mood in [Mood.ALERT,Mood.WARN,Mood.CHARGE,Mood.FLEE]
	if alert_label.visible and alert_label.text!=MARKS[mood]:
		alert_label.text=MARKS[mood]

func ready_observe() -> bool:
	return nearby and observing_now and mood in [Mood.FORAGE,Mood.ALERT] and observation>=OBSERVE_SECONDS and is_instance_valid(host.player) and observation_window(position,host.player.position) and not Log.seen(host.state,id)

func observe() -> String:
	if not ready_observe(): return ""
	# Input may arrive between physics updates. Recheck the actual current line of sight.
	if not unobstructed(position+Vector3.UP*.90,host.player.position+Vector3.UP*.92):
		return ""
	if not Log.observe(host.state,id): return ""
	return "Field note: shore boar. Back away at the warning; moving quietly gives you room." if boar else "Field note: ridge deer. Stay quiet to observe; a sprint sends it away."
