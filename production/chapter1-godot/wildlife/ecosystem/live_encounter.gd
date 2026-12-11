extends CharacterBody3D
## Experimental physics adapter for a catalog-defined individual. No combat damage,
## population release, fake food or persistent save mutations.
const Hydro=preload("res://frontier/water_geography.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Groups=preload("res://wildlife/ecosystem/group_logic.gd")
const Population=preload("res://wildlife/ecosystem/population_director.gd")
const Cues=preload("res://wildlife/ecosystem/review_cues.gd")
var cue_player: AudioStreamPlayer3D
var cue_left:=0.0
var streaming:=false
var stationary:=false
var wildlife_neighbors: Array[CharacterBody3D]=[]
var hunt_target: CharacterBody3D
var captured:=false
var last_observed_state: String=""
var last_observed_medium: String=""
var peer_positions: Array[Vector3]=[]
var food_goal: Dictionary={}
var water_goal: Dictionary={}
var resource_left:=0.0
var track_serial:=0
var definition: Dictionary={}
var memory: Dictionary={}
var host: Node3D
var home:=Vector3.ZERO
var motion_medium: String="land"
const LAND_CLEARANCE:=.10
var half_height:=0.3
var center_offset:=Vector3.ZERO
var heading:=Vector3.FORWARD
var desired:=Vector3.ZERO
var decision_left:=0.0
var elapsed:=0.0
var route_left:=0.0
var waypoint:=Vector3.ZERO
var has_waypoint:=false
var initialized:=false
var failed:=false
var observed_seconds:=0.0
var observed:=false
var clear_sight:=false
var decision_count:=0
var probe_count:=0
var track_events: Array[Dictionary]=[]
var track_at:=Vector3.ZERO

func configure(game: Node3D,d: Dictionary,visual_origin: Vector3,box: AABB,kind: String) -> void:
	host=game
	definition=d
	memory=Core.fresh()
	motion_medium=kind
	center_offset=box.get_center()
	var hull:=CollisionShape3D.new()
	var shape:=CapsuleShape3D.new()
	shape.radius=clampf(minf(box.size.x,box.size.z)*0.35,0.035,8.0)
	shape.height=maxf(shape.radius*2.0,box.size.y)
	half_height=shape.height*0.5
	if kind=="land":center_offset.y=box.position.y+half_height
	hull.shape=shape
	add_child(hull)
	collision_layer=8
	collision_mask=15
	motion_mode=CharacterBody3D.MOTION_MODE_GROUNDED if kind=="land" else CharacterBody3D.MOTION_MODE_FLOATING
	floor_snap_length=0.24
	floor_max_angle=atan(float(d.max_slope))
	global_position=visual_origin+center_offset
	if kind=="land": global_position.y=float(host.ground(global_position.x,global_position.z))+half_height+LAND_CLEARANCE
	home=global_position
	track_at=home
	if DisplayServer.get_name()!="headless":
		cue_player=AudioStreamPlayer3D.new()
		cue_player.stream=Cues.cue(str(d.family))
		cue_player.max_distance=18.0
		cue_player.unit_size=3.0
		add_child(cue_player)

func visual_position() -> Vector3:
	return global_position-Basis(Vector3.UP,rotation.y)*center_offset

func _clear_line(a: Vector3,b: Vector3) -> bool:
	var q:=PhysicsRayQueryParameters3D.create(a,b,5,[get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func _surface(p: Vector3) -> Vector3:
	var y: float=host.ground(p.x,p.z)
	if motion_medium=="land": p.y=y+half_height+LAND_CLEARANCE
	elif motion_medium=="air": p.y=maxf(home.y,y+half_height+2.0)
	else: p.y=home.y
	return p

func _medium_ok(p: Vector3) -> bool:
	if Vector2(p.x-home.x,p.z-home.z).length()>20.0: return false
	if streaming and not host.chunks.has(Vector2i(floori(p.x/16.0),floori(p.z/16.0))): return false
	var floor_y: float=host.ground(p.x,p.z)
	if motion_medium=="land":
		return floor_y>host.SEA+0.18 and not host.water_at(Vector3(p.x,host.SEA-0.04,p.z))
	if motion_medium=="swim":
		return Hydro.water_type(p.x,p.z)==str(definition.get("water_type",Hydro.water_type(home.x,home.z))) and host.water_at(p) and floor_y<p.y-half_height-0.12 and p.y+half_height<host.SEA+0.05
	return p.y-floor_y>half_height+1.0

func _edge(a: Vector3,b: Vector3) -> bool:
	probe_count+=1
	if not _medium_ok(b): return false
	var flat:=Vector2(b.x-a.x,b.z-a.z).length()
	if motion_medium=="land" and absf(b.y-a.y)>float(definition.max_slope)*maxf(flat,0.01)+0.12: return false
	var start:=global_transform
	start.origin=a
	# Sweep at the higher endpoint to avoid floor contacts on ascending slopes.
	var lift:=0.04 if motion_medium!="land" else 0.14
	start.origin.y=maxf(a.y,b.y)+lift
	var end:=b
	end.y=start.origin.y
	var collision:=KinematicCollision3D.new()
	if not test_move(start,end-start.origin,collision,0.025,true): return true
	# A chase may approach the selected prey, but not other solids. The actual
	# movement remains collision-resolved, and capture still requires contact.
	return memory.get("state","")=="chase" and is_instance_valid(hunt_target) and collision.get_collider()==hunt_target and _clear_line(a,hunt_target.global_position)

func _open_initial() -> bool:
	for ring in range(3):
		for i in range(8):
			var a:=float(i)*TAU/8.0
			var candidate:=_surface(home+Vector3(sin(a),0,cos(a))*float(ring)*1.5)
			if not _medium_ok(candidate): continue
			var start:=global_transform
			start.origin=candidate
			if test_move(start,Vector3.ZERO,null,0.025,true): continue
			global_position=candidate
			home=candidate
			track_at=candidate
			return true
	return false

# Bounded two-segment local detour. No whole-world navmesh claim.
func _detour(goal: Vector3) -> Vector3:
	var here:=global_position
	var flat:=Vector3(goal.x-here.x,0,goal.z-here.z).normalized()
	var best:=here
	var score:=INF
	for radius in [1.5,3.0]:
		for angle in [0.65,-0.65,1.1,-1.1,1.57,-1.57]:
			var p:=_surface(here+flat.rotated(Vector3.UP,angle)*float(radius))
			if not _edge(here,p): continue
			var after:=_surface(p+Vector3(goal.x-p.x,0,goal.z-p.z).normalized()*1.0)
			if not _edge(p,after): continue
			var cost:=here.distance_to(p)+p.distance_to(goal)
			if cost<score:
				score=cost
				best=p
	return best

func _choose_direction(goal: Vector3) -> Vector3:
	var p:=global_position
	var aim:=Vector3(goal.x-p.x,0,goal.z-p.z)
	if aim.length()<0.25: return Vector3.ZERO
	if has_waypoint and p.distance_to(waypoint)<0.5: has_waypoint=false
	if has_waypoint:
		aim=Vector3(waypoint.x-p.x,0,waypoint.z-p.z)
	var direct:=aim.normalized()
	if _edge(p,_surface(p+direct*0.85)): return direct
	has_waypoint=false
	if route_left<=0.0:
		route_left=1.0
		waypoint=_detour(goal)
		has_waypoint=waypoint.distance_to(p)>0.5
		if has_waypoint: return Vector3(waypoint.x-p.x,0,waypoint.z-p.z).normalized()
	return Core.steer(p,aim,func(q: Vector3) -> bool: return _edge(p,_surface(q)),0.8)

# Actual currently available Chapter I resource markers, read-only.
func _resource(kind: String) -> Dictionary:
	if motion_medium!="land" or host.state.occupied!="overworld": return {}
	if kind=="berries" and "fruit" not in definition.diet: return {}
	var result: Dictionary={}
	var best:=18.0
	for i in range(host.STARTER.size()):
		var entry: Array=host.STARTER[i]
		if str(entry[2])!=kind: continue
		if host.state.tick<int(host.state.world().removed.get("starter-%d"%i,-1)): continue
		var point: Vector3=host.resource_foot(i)
		var candidate:=_surface(point)
		var distance:=global_position.distance_to(candidate)
		if distance>=best or not _medium_ok(candidate): continue
		best=distance
		result={"position":candidate,"index":i}
	return result

func _nearest_wildlife(wants_prey: bool) -> CharacterBody3D:
	var best: CharacterBody3D
	var best_distance:=float(definition.sight_m)
	for other in wildlife_neighbors:
		if other==self or not is_instance_valid(other) or other.captured or other.failed or not other.initialized: continue
		var compatible: bool=Population.compatible(definition,other.definition) if wants_prey else Population.compatible(other.definition,definition)
		if not compatible: continue
		var toward:=other.global_position-global_position
		var dist:=toward.length()
		if dist>=best_distance or not _clear_line(global_position,other.global_position): continue
		if wants_prey and dist>2.0 and heading.dot(toward.normalized())<cos(deg_to_rad(float(definition.fov_deg)*0.5)): continue
		best=other
		best_distance=dist
	return best

func tick(dt: float,player: CharacterBody3D,quiet: bool,feet_speed: float) -> void:
	if failed or captured or not is_instance_valid(player): return
	if not initialized:
		initialized=_open_initial()
		failed=not initialized
		if failed: return
	elapsed+=dt
	cue_left=maxf(0.0,cue_left-dt)
	resource_left-=dt
	if resource_left<=0.0:
		resource_left=2.0
		food_goal=_resource("berries")
		water_goal=_resource("water")
	route_left=maxf(0.0,route_left-dt)
	var delta_to:=player.global_position-global_position
	var distance:=delta_to.length()
	var flat_to:=Vector3(delta_to.x,0,delta_to.z).normalized()
	decision_left-=dt
	if decision_left<=0.0:
		var period:=Core.interval(distance)
		decision_left=period
		decision_count+=1
		clear_sight=distance<=float(definition.sight_m) and _clear_line(global_position,player.global_position+Vector3.UP*0.85)
		var noise:=0.0 if quiet else clampf(feet_speed/5.0,0.0,1.0)
		var perception:=Core.perception(definition,distance,heading.dot(flat_to),clear_sight,noise)
		var threat:=clampf(1.0-distance/12.0+noise*0.45,0.0,1.0)
		var threat_direction:=flat_to
		var predator:=_nearest_wildlife(false)
		if is_instance_valid(predator):
			var to_predator:=predator.global_position-global_position
			var predator_threat:=clampf(1.1-to_predator.length()/20.0,0.0,1.0)
			if predator_threat>threat or not perception.detected:
				threat=predator_threat
				threat_direction=Vector3(to_predator.x,0,to_predator.z).normalized()
				perception.detected=true
		hunt_target=_nearest_wildlife(true)
		var escape:=_edge(global_position,_surface(global_position-threat_direction*0.9))
		# No fictional resources, vulnerable-player classification or predation target.
		# Chapter I has fixed lighting; use a fixed preview hour, not an invented live day cycle.
		var at_food:=not food_goal.is_empty() and global_position.distance_to(food_goal.position)<1.1 and _clear_line(global_position,food_goal.position)
		var at_water:=not water_goal.is_empty() and global_position.distance_to(water_goal.position)<1.1 and _clear_line(global_position,water_goal.position)
		var env: Dictionary={"detected":perception.detected,"distance":distance,"threat":threat,"escape_available":escape,"provoked":distance<2.0 and noise>0.6,"hour":8.0,"food_available":not food_goal.is_empty(),"water_available":not water_goal.is_empty(),"at_food":at_food,"at_water":at_water}
		if is_instance_valid(hunt_target):
			env.prey_visible=true
			env.prey_in_range=global_position.distance_to(hunt_target.global_position)<9.0
		var previous: String=memory.state
		var state:=Core.step(definition,memory,env,period)
		if previous!=state and state in ["watch","defend","flee","chase"] and cue_left<=0.0 and distance<18.0:
			cue_left=5.0
			if is_instance_valid(cue_player) and not host.soundscape.muted and float(host.prefs.values.volume)>.01:
				cue_player.volume_db=-14.0+linear_to_db(maxf(.01,float(host.prefs.values.volume)))
				cue_player.play()
		var goal:=home+Vector3(sin(elapsed*0.17),0,cos(elapsed*0.13))*6.0
		if state=="explore": goal+=Groups.social_offset(global_position,peer_positions)
		match state:
			"forage": goal=global_position if at_food else food_goal.position
			"drink": goal=global_position if at_water else water_goal.position
			"flee": goal=global_position-threat_direction*6.0
			"watch","defend": heading=threat_direction
			"stalk","chase":
				if is_instance_valid(hunt_target): goal=hunt_target.global_position
			"rest","recover": goal=global_position
		desired=Vector3.ZERO if state in ["watch","defend","rest","recover"] else _choose_direction(goal)
		if motion_medium=="air" and state in ["watch","rest","recover"]:
			# Preview is flying-only; do not hover or pretend a landing is implemented.
			desired=_choose_direction(home+Vector3(sin(elapsed*0.17),0,cos(elapsed*0.13))*6.0)
		if clear_sight and quiet and distance>=3.4 and distance<=10.5 and state in ["rest","explore","watch"]:
			observed_seconds+=period
		else: observed_seconds=0.0
		if Core.note_unlocked({"direct_observation":clear_sight,"identified":true,"clear_observation_seconds":observed_seconds}) and not observed:
			observed=true
			last_observed_state=state
			last_observed_medium=motion_medium
	if not desired.is_zero_approx(): heading=desired
	if stationary:desired=Vector3.ZERO
	if not heading.is_zero_approx(): rotation.y=lerp_angle(rotation.y,atan2(-heading.x,-heading.z),minf(1.0,dt*8.0))
	var speed:=float(definition.run_mps if memory.state in ["flee","chase"] else definition.walk_mps)
	if memory.state=="stalk": speed*=0.65
	if memory.state=="chase" and not is_instance_valid(hunt_target): desired=Vector3.ZERO
	var target:=desired*speed
	velocity.x=move_toward(velocity.x,target.x,dt*8.0)
	velocity.z=move_toward(velocity.z,target.z,dt*8.0)
	if motion_medium=="land": velocity.y=-0.2 if is_on_floor() else maxf(-15.0,velocity.y-dt*9.81)
	else: velocity.y=clampf((_surface(global_position).y-global_position.y)*2.0,-2.0,2.0)
	move_and_slide()
	if is_instance_valid(hunt_target) and not hunt_target.captured and not hunt_target.failed:
		var contact:=false
		for i in range(get_slide_collision_count()):
			if get_slide_collision(i).get_collider()==hunt_target: contact=true
		if Population.capture_allowed(str(memory.state),float(memory.hunger),float(memory.stamina),global_position.distance_to(hunt_target.global_position),_clear_line(global_position,hunt_target.global_position),contact):
			hunt_target.captured=true
			hunt_target.velocity=Vector3.ZERO
			hunt_target.collision_layer=0
			hunt_target.collision_mask=0
			memory.hunger=0.15
			memory.state="recover"
			memory.state_seconds=0.0
			hunt_target=null
			desired=Vector3.ZERO
	if motion_medium=="land" and is_on_floor() and half_height>.15 and global_position.distance_to(track_at)>1.1:
		track_at=global_position
		track_serial+=1
		track_events.append({"at":Vector3(global_position.x,float(host.ground(global_position.x,global_position.z)),global_position.z),"heading":heading,"time":elapsed,"species":definition.id,"serial":track_serial})
		if track_events.size()>24: track_events.pop_front()
	if not _medium_ok(global_position) or global_position.y<host.SEA-4.0 and motion_medium=="land":
		# Fail closed rather than teleport through a building or swim on land.
		desired=Vector3.ZERO
		velocity=Vector3.ZERO
		failed=true

func clip_candidates() -> Array[String]:
	if stationary:return ["idle"]
	if motion_medium=="air": return ["flight","fly","glide","cruise","idle"]
	if motion_medium=="swim": return ["swim","cruise","idle"]
	if memory.state=="defend": return ["warn","attack","defend","bite","alert","idle"]
	if memory.state=="recover": return ["recover","idle"]
	if memory.state=="chase" and get_real_velocity().length()>.25:return ["charge","run","walk","idle"]
	if memory.state=="flee" and get_real_velocity().length()>.25: return ["flee","run","walk","idle"]
	if memory.state=="watch": return ["alert","idle"]
	if memory.state=="forage" and desired.is_zero_approx(): return ["eat","feed","idle"]
	if memory.state=="drink" and desired.is_zero_approx(): return ["drink","idle"]
	if get_real_velocity().length()>float(definition.walk_mps)*1.5: return ["run","walk","idle"]
	if get_real_velocity().length()>0.2: return ["walk","crawl","slither","hop","climb","idle"]
	return ["idle"]
