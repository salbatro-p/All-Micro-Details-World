extends Node3D
## Bounded specific props. Dynamic state stored independently of terrain and resources.
const Tide = preload("res://physics/ocean_motion.gd")
const Art = preload("res://presentation/art.gd")
const P02=preload("res://art/p02/kit.gd")
const SPECS := [
	["trail_crate",Vector2(5.6,0.8),6.0,Vector3(0.67,0.56,0.49)],
	["drift_stone",Vector2(6.8,4.2),19.0,Vector3(0.59,0.42,0.58)],
]
var items: Dictionary = {}
var rests: Dictionary = {}
var paused := false
# Measured feedback and deliberate recovery. Never write the body's position or disable its collision.
signal push_feedback(value:String)
var push_mode:String=""
var push_elapsed:float=0.0
var push_origin:=Vector3.ZERO
var jammed:=false
var jammed_at:=Vector3.ZERO
var lift_targets:Array[Vector3]=[]
var lift_index:=0
var settle_elapsed:=0.0

func action_text() -> String:
	if not push_mode.is_empty():return "Crate moving - wait"
	var crate:RigidBody3D=items.get("trail_crate")
	if jammed and is_instance_valid(crate) and crate.global_position.distance_to(jammed_at)<.20:
		return "Dismantle wedged crate"
	return "Push the crate clear"

func motion_test(crate:RigidBody3D,pose:Transform3D,motion:Vector3,result:PhysicsTestMotionResult3D) -> bool:
	var params:=PhysicsTestMotionParameters3D.new()
	params.from=pose
	params.motion=motion
	params.margin=.003
	params.recovery_as_collision=false
	return PhysicsServer3D.body_test_motion(crate.get_rid(),params,result)

# Check a raised route with the real rigid body's full box shape, and require a terrain landing.
# No direct transform writes: physics forces carry out the player's explicit lift command.
func plan_lift(crate:RigidBody3D,player:CharacterBody3D) -> Array[Vector3]:
	var start:Transform3D=crate.global_transform
	var approach:=Vector3(start.origin.x-player.global_position.x,0,start.origin.z-player.global_position.z).normalized()
	var best:Array[Vector3]=[]
	var best_score:float=-INF
	# The previous straight-up sweep failed at CampSolid. Search a bounded set of
	# short diagonal exits before trying the vertical/horizontal/landing route.
	# All segments use the real body shape at the original orientation.
	var exits:Array[Vector3]=[Vector3.ZERO]
	for i in range(12):
		var theta:=TAU*float(i)/12.0
		var dir:=Vector3(cos(theta),0,sin(theta))
		for amount:float in [.12,.23]:
			var escape:=dir*amount+Vector3.UP*amount*1.2
			if not motion_test(crate,start,escape,PhysicsTestMotionResult3D.new()):
				exits.append(escape)
	for escape in exits:
		var escaped:=start
		escaped.origin+=escape
		for rise:float in [1.05,1.45,1.8]:
			var up:=Vector3.UP*rise
			if motion_test(crate,escaped,up,PhysicsTestMotionResult3D.new()):continue
			var raised:=escaped
			raised.origin+=up
			for index in range(12):
				var angle:=TAU*float(index)/12.0
				var direction:=Vector3(cos(angle),0,sin(angle))
				if direction.dot(approach)<-.20:continue
				for distance:float in [1.15,1.55,1.95]:
					var sideways:=direction*distance
					if motion_test(crate,raised,sideways,PhysicsTestMotionResult3D.new()):continue
					var end:=raised
					end.origin+=sideways
					var land:=PhysicsTestMotionResult3D.new()
					if not motion_test(crate,end,Vector3.DOWN*(rise+1.35),land):continue
					var collider:=land.get_collider() as Node
					if collider==null or not String(collider.name).begins_with("Chunk_"):continue
					var landing:=end.origin+land.get_travel()
					if landing.y>start.origin.y+.4 or landing.distance_to(player.global_position)<.85:continue
					var score:=2.0*absf(direction.cross(approach).y)+.20*distance-.24*rise-escape.length()
					if score>best_score:
						best_score=score
						best.clear()
						if escape.length_squared()>.0001:best.append(escaped.origin)
						best.append(raised.origin)
						best.append(end.origin)
			if not best.is_empty():break
		if not best.is_empty():break
	return best

func begin_lift(crate:RigidBody3D,player:CharacterBody3D) -> bool:
	lift_targets=plan_lift(crate,player)
	if lift_targets.is_empty():
		push_feedback.emit("Crate wedged. No collision-clear lift route from here; approach from another side.")
		return false
	push_mode="lift"
	push_origin=crate.global_position
	push_elapsed=0.0
	lift_index=0
	settle_elapsed=0.0
	crate.sleeping=false
	return true

func finish_push(crate:RigidBody3D,moved:bool) -> void:
	var distance:=Vector2(crate.global_position.x-push_origin.x,crate.global_position.z-push_origin.z).length()
	push_mode=""
	lift_targets.clear()
	jammed=not moved
	jammed_at=crate.global_position
	if moved:
		push_feedback.emit("Crate moved %.2f m. Check the approach."%distance)
	else:
		push_feedback.emit("Crate wedged; it did not move clear. Aim at it to dismantle and pack it.")

func _physics_process(delta:float) -> void:
	if paused or push_mode.is_empty():return
	if push_mode=="rebuild":
		tick_rebuild(delta)
		return
	var crate:RigidBody3D=items.get("trail_crate")
	if not is_instance_valid(crate) or crate.freeze:return
	if push_mode=="salvage":
		tick_salvage(crate,delta)
		return
	push_elapsed+=delta
	var distance:=Vector2(crate.global_position.x-push_origin.x,crate.global_position.z-push_origin.z).length()
	if push_mode=="push":
		if push_elapsed>=.60:finish_push(crate,distance>=.06)
		return
	if push_elapsed>10.0:
		finish_push(crate,false)
		return
	if lift_index<lift_targets.size():
		var error:=lift_targets[lift_index]-crate.global_position
		if error.length()<.075:
			lift_index+=1
			return
		# Bounded force controller; normal physics still resolves every contact.
		var desired:Vector3=(error*3.5).limit_length(1.25)
		var accel:Vector3=((desired-crate.linear_velocity)*10.0).limit_length(28.0)
		var gravity:float=float(ProjectSettings.get_setting("physics/3d/default_gravity",9.8))
		crate.apply_central_force((accel+Vector3.UP*gravity*crate.gravity_scale)*crate.mass)
		crate.apply_torque(-crate.angular_velocity*crate.mass*.35)
		return
	# Release the crate: no position snap; allow the engine to settle it under gravity.
	settle_elapsed+=delta
	if settle_elapsed>1.25 and crate.linear_velocity.length()<.35:
		finish_push(crate,distance>=.35)


func place(game: Node3D,saved: Dictionary,only_id:String="") -> void:
	name = "LooseFieldObjects"
	recovery_game=game
	if only_id.is_empty(): packed=bool(game.state.world().get("crate_packed",false))
	for spec in SPECS:
		var id: String = spec[0]
		if (not only_id.is_empty() and id!=only_id) or (id=="trail_crate" and packed) or items.has(id): continue
		var coords: Vector2 = spec[1]
		var size_of_prop: Vector3 = spec[3]
		var object := RigidBody3D.new()
		object.name = id
		object.mass = spec[2]
		object.linear_damp = 0.46
		object.angular_damp = 1.8
		object.continuous_cd = true
		object.collision_layer = 4
		object.collision_mask = 5
		var surface := PhysicsMaterial.new()
		surface.friction = 0.32 if id=="trail_crate" else 0.79
		surface.bounce = 0.06 if id=="trail_crate" else 0.10
		object.physics_material_override = surface
		var shape := CollisionShape3D.new()
		if id=="trail_crate":
			var box := BoxShape3D.new()
			box.size = size_of_prop
			shape.shape = box
		else:
			var rough_shape := SphereShape3D.new()
			rough_shape.radius = 0.25
			shape.shape = rough_shape
		object.add_child(shape)
		var home := Vector3(coords.x, game.ground(coords.x,coords.y)+size_of_prop.y*0.5+0.12,coords.y)
		add_child(object)
		object.position = home
		rests[id] = home
		items[id] = object
		if id == "trail_crate":
			if not P02.attach(object,"supply_crate",Vector3.ZERO,Vector3(.95,.92,.91)):
				Art.box(object,Vector3.ZERO,size_of_prop,"#765940")
				for offset in [-0.25,0.25]:
					Art.box(object,Vector3(offset,0,0),Vector3(0.075,size_of_prop.y+0.017,size_of_prop.z+0.021),"#a1875a")
				Art.box(object,Vector3(0,0,size_of_prop.z*0.511),Vector3(0.57,0.033,0.011),"#463e38")
		else:
			if not P02.attach(object,"rock_shale",Vector3(0,-.18,0),Vector3(.36,.34,.36)):
				Art.sphere(object,Vector3.ZERO,size_of_prop*1.17,"#647273",true)
		if saved.has(id):
			var parts: Array = saved[id]
			object.position = from_set(parts,0)
			object.rotation = from_set(parts,3)
			object.linear_velocity = from_set(parts,6)
			object.angular_velocity = from_set(parts,9)

func freeze_state(freeze: bool) -> void:
	if paused == freeze:
		return
	paused = freeze
	for object in items.values():
		# Disabled integration must not destroy momentum across a modal.
		var linear:Vector3 = object.linear_velocity
		var angular:Vector3 = object.angular_velocity
		if freeze:
			object.set_meta("paused_v",linear)
			object.set_meta("paused_w",angular)
		object.freeze = freeze
		if not freeze:
			object.linear_velocity = object.get_meta("paused_v",Vector3.ZERO)
			object.angular_velocity = object.get_meta("paused_w",Vector3.ZERO)
			if object.linear_velocity.length_squared()+object.angular_velocity.length_squared()>0.002:
				object.sleeping = false

func observe() -> Dictionary:
	var result := {}
	for key in items:
		var object: RigidBody3D = items[key]
		var v:Vector3 = object.get_meta("paused_v",Vector3.ZERO) if paused else object.linear_velocity
		var w:Vector3 = object.get_meta("paused_w",Vector3.ZERO) if paused else object.angular_velocity
		if object.position.distance_to(rests[key]) > 80.0:
			continue
		result[key] = flat(object.position)+flat(object.rotation)+flat(v.limit_length(45.0))+flat(w.limit_length(50.0))
	return result

func apply_tide(game: Node3D) -> void:
	if paused:
		return
	stone_rolling_resistance(get_physics_process_delta_time())
	for id in items:
		var object: RigidBody3D = items[id]
		if object.position.y>Tide.SURFACE+0.28:
			continue
		var sample := object.position-Vector3.UP*0.21
		sample.y = minf(sample.y,Tide.SURFACE-0.01)
		if not game.water_at(sample):
			continue
		var depth := clampf((Tide.SURFACE-(object.position.y-0.26))/0.52,0.0,1.0)
		if depth > 0.0:
			var force := Vector3.UP*Tide.lift_force(object.mass,depth,id=="trail_crate")
			object.apply_central_force(force-(object.linear_velocity-game.coastal.current(sample))*(object.mass*1.20*depth))

func recover_outside() -> void:
	for key in items:
		var object: RigidBody3D = items[key]
		if object.position.y < -7.0 or object.position.distance_to(rests[key]) > 75.0:
			object.position = rests[key]
			object.rotation = Vector3.ZERO
			object.linear_velocity = Vector3.ZERO
			object.angular_velocity = Vector3.ZERO

# An intentional push is a physical impulse, not a transform write.
# Saved crate poses are preserved; players can move a displaced crate too.
func push_candidate(player: CharacterBody3D,forward: Vector3) -> RigidBody3D:
	var crate: RigidBody3D=items.get("trail_crate")
	if not is_instance_valid(crate) or crate.freeze or paused:
		return null
	var delta:=crate.global_position-player.global_position
	var planar:=Vector3(delta.x,0,delta.z)
	var facing:=Vector3(forward.x,0,forward.z).normalized()
	if planar.length()<.25 or planar.length()>1.55 or absf(delta.y)>.85 or planar.normalized().dot(facing)<.55:
		return null
	var ray:=PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*.38,crate.global_position,37,[player.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.collider!=crate:
		return null
	return crate

# Prefer a straight push. If a static body blocks it, inspect short
# diagonal alternatives with the crate's actual shape before applying force.
# A sweep is advisory, not a position correction or a collision bypass.
func push_direction(crate: RigidBody3D,away: Vector3) -> Vector3:
	var best:=away
	var best_score:=-INF
	var test_distance:=.48
	for degrees: float in [0.,45.,-45.,70.,-70.]:
		var direction:=away.rotated(Vector3.UP,deg_to_rad(degrees))
		var result:=PhysicsTestMotionResult3D.new()
		var blocked:=motion_test(crate,crate.global_transform,direction*test_distance,result)
		var travel:=clampf(result.get_travel().dot(direction),0.,test_distance) if blocked else test_distance
		if degrees==0. and travel>=.35:
			return direction
		if travel<.14:
			continue
		var score:=travel-absf(degrees)*.0015
		if score>best_score:
			best_score=score
			best=direction
	return best

func push_crate(player: CharacterBody3D,forward: Vector3) -> bool:
	var crate:=push_candidate(player,forward)
	if crate==null or not push_mode.is_empty():
		return false
	if jammed and crate.global_position.distance_to(jammed_at)<.20:
		return begin_salvage(crate,player)
	jammed=false
	var direction:=crate.global_position-player.global_position
	direction.y=0.
	direction=push_direction(crate,direction.normalized())
	# Limit repeat pushes along the selected direction; never teleport or erase collisions.
	var speed:=crate.linear_velocity.dot(direction)
	if speed>=1.35:
		return false
	crate.sleeping=false
	push_origin=crate.global_position
	push_elapsed=0.0
	push_mode="push"
	crate.apply_central_impulse(direction*crate.mass*minf(.95,1.35-speed))
	return true

static func flat(v: Vector3) -> Array:
	return [v.x,v.y,v.z]

static func from_set(numbers: Array,i: int) -> Vector3:
	return Vector3(float(numbers[i]),float(numbers[i+1]),float(numbers[i+2]))

static func transfer(player: CharacterBody3D, intent: Vector3, delta: float) -> void:
	var once := {}
	for i in range(player.get_slide_collision_count()):
		var hit := player.get_slide_collision(i)
		var body := hit.get_collider() as RigidBody3D
		if body == null or body.freeze or body.collision_layer != 4 or once.has(body):
			continue
		var direction := -hit.get_normal().slide(Vector3.UP).normalized()
		var relative := (intent-body.linear_velocity).dot(direction)
		if relative <= 0.2:
			continue
		var force := minf(74.0,relative*17.0)
		body.apply_central_impulse(direction*force*delta)
		once[body] = true

# A deliberate, reversible construction action, not a stronger physics impulse.
var recovery_game:Node3D
var packed:=false
var salvage_elapsed:=0.0
var salvage_player:CharacterBody3D
var salvage_parts:Array[MeshInstance3D]=[]
var salvage_visuals:Array[Node3D]=[]
var salvage_sizes:Array[Vector3]=[]
var rebuild_preview:Node3D
var rebuild_target:=Vector3.ZERO
var rebuild_player:CharacterBody3D
var rebuild_elapsed:=0.0
var rebuild_parts:Array[MeshInstance3D]=[]
var rebuild_sizes:Array[Vector3]=[]

func packed_state() -> bool:
	return packed

func abort_salvage() -> void:
	for part in salvage_parts:
		if is_instance_valid(part): part.queue_free()
	for node in salvage_visuals:
		if is_instance_valid(node): node.show()
	salvage_parts.clear()
	salvage_sizes.clear()
	salvage_visuals.clear()
	push_mode=""
	salvage_elapsed=0.0
	salvage_player=null

func begin_salvage(crate:RigidBody3D,player:CharacterBody3D) -> bool:
	if packed or paused or not push_mode.is_empty() or crate.linear_velocity.length()>.15 or crate.angular_velocity.length()>.35:
		return false
	if not is_instance_valid(recovery_game): return false
	# Keep the original rigid-body shape for the complete dismantling animation.
	# Replace the visible shell with six separable wooden boards, never ghost geometry.
	for child in crate.get_children():
		if child is Node3D and not child is CollisionShape3D:
			salvage_visuals.append(child)
			child.hide()
	var dims:=[Vector3(.67,.045,.49),Vector3(.67,.045,.49),Vector3(.045,.47,.49),Vector3(.045,.47,.49),Vector3(.58,.47,.045),Vector3(.58,.47,.045)]
	var centers:=[Vector3(0,.255,0),Vector3(0,-.255,0),Vector3(-.31,0,0),Vector3(.31,0,0),Vector3(0,0,-.22),Vector3(0,0,.22)]
	for i in range(6):
		var board:=Art.box(crate,centers[i],dims[i],"#9a7651" if i%2==0 else "#73553d")
		salvage_parts.append(board)
		salvage_sizes.append(board.scale)
	salvage_player=player
	salvage_elapsed=0.0
	push_mode="salvage"
	push_feedback.emit("Dismantling crate â€¢ stay near and keep the area clear.")
	return true

func tick_salvage(crate:RigidBody3D,delta:float) -> void:
	if not is_instance_valid(salvage_player) or salvage_player.global_position.distance_to(crate.global_position)>1.65 or crate.linear_velocity.length()>.25 or crate.angular_velocity.length()>.5:
		abort_salvage()
		push_feedback.emit("Dismantling interrupted. Crate remains intact.")
		return
	salvage_elapsed+=delta
	for i in range(salvage_parts.size()):
		var part:=salvage_parts[i]
		if not is_instance_valid(part): continue
		var stage:=clampf((salvage_elapsed-float(i)*.22)/.34,0.,1.)
		# Each board is removed visibly; the old body remains solid until the last board.
		part.scale=salvage_sizes[i]*(1.-stage*.92)
		if stage>=1.: part.hide()
	if salvage_elapsed<1.55: return
	# One portable kit, no duplicate resource grant. Existing camp/bench/stone unaffected.
	packed=true
	recovery_game.state.world()["crate_packed"]=true
	recovery_game.state.world().physics.erase("trail_crate")
	items.erase("trail_crate")
	rests.erase("trail_crate")
	crate.queue_free()
	salvage_parts.clear()
	salvage_sizes.clear()
	salvage_visuals.clear()
	push_mode=""
	jammed=false
	salvage_player=null
	push_feedback.emit("Crate packed. Check the passage; K or interact on clear ground to rebuild.")

func rebuild_pose(player:CharacterBody3D,forward:Vector3) -> Dictionary:
	if not packed or paused or not push_mode.is_empty() or not is_instance_valid(recovery_game): return {}
	var dir:=Vector3(forward.x,0,forward.z).normalized()
	if dir.length_squared()<.5: return {}
	var at:=player.global_position+dir*2.0
	var h:float=recovery_game.ground(at.x,at.z)
	if h<recovery_game.SEA+.2: return {}
	for x in [-.38,.38]:
		for z in [-.30,.30]:
			if absf(recovery_game.ground(at.x+x,at.z+z)-h)>.09:return {}
	at.y=h+.36
	if not valid_rebuild_at(at):return {}
	return {"position":at}

func valid_rebuild_at(at:Vector3) -> bool:
	var h:float=recovery_game.ground(at.x,at.z)
	if absf(at.y-h-.36)>.03 or h<recovery_game.SEA+.2:return false
	for x in [-.38,.38]:
		for z in [-.30,.30]:
			if absf(recovery_game.ground(at.x+x,at.z+z)-h)>.09:return false
	var box:=BoxShape3D.new()
	box.size=Vector3(.75,.64,.57)
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=box
	q.transform=Transform3D(Basis.IDENTITY,at)
	q.collision_mask=0xFFFFFFFF
	if not get_world_3d().direct_space_state.intersect_shape(q,1).is_empty():return false
	# Keep the kit outside the original camp working corridor, and avoid unloaded terrain.
	if Vector2(at.x-2.5,at.z-1.8).length()<2.5:return false
	if Vector2(at.x,at.z).length()>65.0:return false
	return true

func rebuild_crate(player:CharacterBody3D,forward:Vector3) -> bool:
	var pose:=rebuild_pose(player,forward)
	if pose.is_empty():return false
	rebuild_target=pose.position
	rebuild_player=player
	rebuild_elapsed=0.
	push_mode="rebuild"
	rebuild_preview=Node3D.new()
	add_child(rebuild_preview)
	rebuild_preview.global_position=rebuild_target
	var dims:=[Vector3(.67,.045,.49),Vector3(.67,.045,.49),Vector3(.045,.47,.49),Vector3(.045,.47,.49),Vector3(.58,.47,.045),Vector3(.58,.47,.045)]
	var centers:=[Vector3(0,-.255,0),Vector3(-.31,0,0),Vector3(.31,0,0),Vector3(0,0,-.22),Vector3(0,0,.22),Vector3(0,.255,0)]
	# Use matching dimensions in assembly order: base, two sides, two faces, lid.
	dims=[dims[0],dims[2],dims[3],dims[4],dims[5],dims[1]]
	for i in range(6):
		var board:=Art.box(rebuild_preview,centers[i],dims[i],"#9a7651" if i%2==0 else "#73553d")
		rebuild_parts.append(board)
		rebuild_sizes.append(board.scale)
		board.hide()
	push_feedback.emit("Assembling crate â€¢ keep this footprint clear.")
	return true

func finish_rebuild(success:bool)->void:
	if is_instance_valid(rebuild_preview):rebuild_preview.queue_free()
	rebuild_preview=null
	rebuild_parts.clear()
	rebuild_sizes.clear()
	rebuild_player=null
	push_mode=""
	if not success:
		push_feedback.emit("Assembly cancelled. Your crate kit is still packed.")
		return
	packed=false
	recovery_game.state.world().erase("crate_packed")
	# Construct a new rigid body from the one packed kit. No existing body is moved.
	place(recovery_game,{"trail_crate":flat(rebuild_target)+flat(Vector3.ZERO)+flat(Vector3.ZERO)+flat(Vector3.ZERO)},"trail_crate")
	push_feedback.emit("Crate rebuilt. One kit consumed; no resources duplicated.")

func tick_rebuild(delta:float)->void:
	if not is_instance_valid(rebuild_player) or rebuild_player.global_position.distance_to(rebuild_target)>3.0 or not valid_rebuild_at(rebuild_target):
		finish_rebuild(false)
		return
	rebuild_elapsed+=delta
	for i in range(rebuild_parts.size()):
		var part:=rebuild_parts[i]
		var stage:=clampf((rebuild_elapsed-float(i)*.22)/.34,0.,1.)
		if stage>0.:
			part.show()
			part.scale=rebuild_sizes[i]*maxf(.08,stage)
	if rebuild_elapsed>=1.55:finish_rebuild(true)

# Surface-dependent rolling resistance for an irregular stone, without freezing it.
# Keep its original sphere and collision identity; preserve all saved poses/velocities.
func stone_rolling_resistance(delta:float)->void:
	var stone:RigidBody3D=items.get("drift_stone")
	if paused or not is_instance_valid(stone) or stone.freeze or stone.sleeping:return
	if stone.global_position.y<Tide.SURFACE+.30:return
	var origin:=stone.global_position
	var ray:=PhysicsRayQueryParameters3D.create(origin,origin-Vector3.UP*.29,1,[stone.get_rid()])
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():return
	var normal:Vector3=hit.normal
	if normal.y<.70:return
	var g:float=float(ProjectSettings.get_setting("physics/3d/default_gravity",9.8))
	var tangent:=stone.linear_velocity.slide(normal)
	var gravity:=Vector3.DOWN*g
	var downslope:=gravity.slide(normal)
	var normal_force:float=stone.mass*g*normal.y
	# Limit resistance by load, with a static rolling threshold at low speed.
	# This is a continuous force model, not a zero-velocity or transform assignment.
	var desired:=-(tangent/maxf(delta,.001)+downslope)*stone.mass
	var limit:float=normal_force*(.32 if tangent.length()<.40 else .18)
	stone.apply_central_force(desired.limit_length(limit))
	var spin:=stone.angular_velocity.slide(normal)
	var inertia:float=.4*stone.mass*.25*.25
	var torque:Vector3=(-spin*inertia/maxf(delta,.001)).limit_length(normal_force*.25*.16)
	stone.apply_torque(torque)
