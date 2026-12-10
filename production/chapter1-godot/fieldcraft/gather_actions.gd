extends Node3D
## Revocable material strikes. Only impact commits, with a fresh range and line-of-sight check.
const Art = preload("res://presentation/art.gd")
const Sound = preload("res://presentation/soundscape.gd")
const HARD := {"wood":["axe",3,"Standing timber","Chop"],"stone":["hammer",3,"Rock seam","Quarry"],"quartz":["hammer",2,"Quartz vein","Extract"]}
const IMPACT_AT := .15
const CONTACT_TOLERANCE := .035
var last_contact:Dictionary={}
var contact_serial:=0
const AXE_BARK_REACH := 1.36
const RECOVERY := .29
const TOOL_NAMES := {"axe":"Field axe","hammer":"Stone hammer"}
var game: Node3D
var marks: Dictionary = {}
var bark_scars: Dictionary = {}
var pending := -1
var elapsed := 0.0
var recovery := 0.0
var queued := -1
var aim_only := false
var impact_target := -1
var impact_flash := 0.0
var repeat_target := -1
const Effects=preload("res://presentation/contact_effect_pool.gd")
var effects: Node3D
var impact_audio: AudioStreamPlayer3D
var streams: Dictionary = {}
var impact_variant:=0

func setup(host: Node3D) -> void:
	game=host
	if DisplayServer.get_name()!="headless":
		impact_audio=AudioStreamPlayer3D.new()
		impact_audio.max_distance=17.0
		impact_audio.unit_size=4.5
		add_child(impact_audio)
		effects=Effects.new()
		add_child(effects)
		# Prepare all nine original contact clips before interactive strikes.
		for kind_id: String in Effects.TYPES:
			var bank: Array[AudioStreamWAV]=[]
			for variant in range(3):
				bank.append(make_impact(kind_id,variant))
			streams[kind_id]=bank

func clear_input() -> void:
	if pending>=0 and is_instance_valid(game) and is_instance_valid(game.avatar):
		game.avatar.cancel_harvest()
	pending=-1
	queued=-1
	repeat_target=-1

func clear_effects() -> void:
	if is_instance_valid(effects):
		effects.clear()
	if is_instance_valid(impact_audio):
		impact_audio.stop()
	impact_variant=0

func reset() -> void:
	last_contact.clear()
	contact_serial=0
	clear_effects()
	marks.clear()
	bark_scars.clear()
	impact_target=-1
	impact_flash=0.0
	clear_input()
	elapsed=0
	recovery=0

func continuous() -> bool:
	if not game.prefs.values.toggle_gather:
		return Input.is_action_pressed("wild_gather")
	var picked: int=game.aimed_resource()
	if Input.is_action_just_pressed("wild_gather"):
		if repeat_target>=0:
			clear_input()
			return false
		if picked>=0 and kind(picked)!="" and game.state.world().buildings.has(HARD[kind(picked)][0]):
			repeat_target=picked
	if repeat_target>=0 and repeat_target!=picked:
		clear_input()
	return repeat_target>=0

func kind(i: int) -> String:
	var item: Array=game.STARTER[i]
	var k: String=item[2]
	return k if item.size()==4 and HARD.has(k) else ""

func prompt(i: int,pad: bool,aimed: bool = true) -> String:
	var type := kind(i)
	if type=="":
		var entry: Array=game.STARTER[i]
		var gather_key := ("RT / X" if pad else "LMB / E") if aimed else ("X" if pad else "Right click / E")
		return "%s  ·  Pick up %s" % [gather_key,str(entry[4] if entry.size()>4 else entry[2])]
	var rule: Array=HARD[type]
	if not game.state.world().buildings.has(rule[0]):
		return "%s  |  Needs %s" % [rule[2],TOOL_NAMES[rule[0]]]
	if not aimed:
		return "%s  |  %s once or aim to repeat" % [rule[2],"X" if pad else "E"]
	if type=="wood" and not axe_in_reach(i):
		return "Standing timber  |  Step closer"
	if type in ["stone","quartz"] and not hammer_in_reach(i):
		return "%s  |  Step closer"%rule[2]
	var count:=int(marks.get(i,0))
	return "%s  %d/%d  ·  %s %s / %s once" % [rule[3],count,rule[1],"Tap" if game.prefs.values.toggle_gather else "Hold","RT" if pad else "LMB","X" if pad else "E"]

func gather(i: int) -> void:
	var entry: Array=game.STARTER[i]
	if game.state.collect("starter-%d" % i,entry[2],entry[3]):
		if kind(i)=="":game.avatar.p04_event("Pickup")
		if kind(i)=="wood":
			fall_tree(i)
		marks.erase(i)
		bark_scars.erase(i)
		game.hud.gather_receipt(str(entry[2]),int(entry[3]),game.state.count(entry[2]))
		game.soundscape.reward(false,str(entry[2]))
		game.set_message("+%d %s  •  Added to pack" % [int(entry[3]),str(entry[2])])
		game.build_markers()

func can_reach(i: int,aim: bool) -> bool:
	return game.resource_reachable(i) and (not aim or game.aimed_resource()==i)

func request(i: int) -> void:
	if i<0 or not game.resource_reachable(i):
		return
	if pending>=0:
		return # A committed strike may not be replaced by another request.
	var type:=kind(i)
	if type=="":
		game.avatar.place_gesture()
		gather(i)
	elif not game.state.world().buildings.has(HARD[type][0]):
		game.set_message("Craft a %s first. Loose supplies can be picked up by hand." % TOOL_NAMES[HARD[type][0]])
	elif pending<0 and recovery<=0.0:
		start(i,false)
	else:
		queued=i

func bark_contact(i: int) -> Vector3:
	var foot: Vector3=game.resource_foot(i)
	var actor: Vector3=game.player.global_position
	# Match the tilted cylinder used for both the trunk mesh and its collider.
	var axis:=Vector3(.20,2.25,.20)
	var height:=clampf(actor.y+1.29-foot.y,.36,1.90)
	var center:=foot+axis*(height/axis.y)
	var toward:=Vector3(actor.x-center.x,0.,actor.z-center.z)
	var radial:=toward.slide(axis.normalized()).normalized()
	return center+radial*.125

func axe_in_reach(i: int) -> bool:
	var at:=bark_contact(i)
	var actor: Vector3=game.player.global_position
	var gap:=at-actor
	if Vector2(gap.x,gap.z).length()>AXE_BARK_REACH:
		return false
	var ray:=PhysicsRayQueryParameters3D.create(actor+Vector3.UP*1.26,at,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.is_empty() or str(hit.collider.name)=="ResourceTrunk_%d" % i

# Raycast to the first real rock collider from the lowered mining shoulder.
# A generic point at the resource origin is not evidence of contact.
func hammer_target(i:int) -> Vector3:
	var shoulder:Vector3=game.player.global_position+Vector3.UP*1.12
	var target:Vector3=game.resource_contact(i)
	var ray:=PhysicsRayQueryParameters3D.create(shoulder,target,1)
	var hit:=game.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or str(hit.collider.name)!="ResourceRock_%d"%i:return Vector3.INF
	return hit.position

func hammer_in_reach(i:int) -> bool:
	var target:=hammer_target(i)
	if not target.is_finite():return false
	# Actual fixed arm reach plus the tool face, not the 2.25m interaction cone.
	var shoulder:Vector3=game.player.global_position+Vector3.UP*1.12
	return shoulder.distance_to(target)<=1.12

static func contact_matches(actual:Vector3,target:Vector3,expected:String,collider_name:String) -> bool:
	return actual.is_finite() and target.is_finite() and actual.distance_to(target)<=CONTACT_TOLERANCE and expected==collider_name

func validate_contact(i:int,tool:String,target:Vector3) -> bool:
	last_contact.clear()
	if not target.is_finite():return false
	var tip:Vector3=game.avatar.strike_contact_pose(tool,target)
	if not tip.is_finite() or tip.distance_to(target)>CONTACT_TOLERANCE:return false
	var model:Node3D=game.avatar.axe_model if tool=="axe" else game.avatar.hammer_model
	var direction:Vector3=(tip-model.global_position).normalized()
	if direction.length_squared()<.99:return false
	# The first solid along the visible tool cannot be a wall or another resource.
	var ray:=PhysicsRayQueryParameters3D.create(model.global_position,tip+direction*.04,1)
	var hit:=game.get_world_3d().direct_space_state.intersect_ray(ray)
	var expected:=("ResourceTrunk_%d" if tool=="axe" else "ResourceRock_%d")%i
	var name_value:=str(hit.collider.name) if not hit.is_empty() else ""
	if not contact_matches(tip,target,expected,name_value):return false
	if hit.position.distance_to(tip)>.075:return false
	contact_serial+=1
	last_contact={"serial":contact_serial,"index":i,"tool":tool,"tip":tip,"point":hit.position,"gap":tip.distance_to(target)}
	return true

func face_bark(at: Vector3) -> void:
	var offset: Vector3=at-game.player.global_position
	if Vector2(offset.x,offset.z).length_squared()>.01:
		game.avatar.rotation.y=atan2(-offset.x,-offset.z)

func start(i: int,strict_aim: bool) -> void:
	if not can_reach(i,strict_aim):
		return
	if kind(i)=="wood" and not axe_in_reach(i):
		if not strict_aim:
			game.set_message("Step closer so the axe can reach the bark.")
		return
	if kind(i) in ["stone","quartz"] and not hammer_in_reach(i):
		if not strict_aim:game.set_message("Step closer so the hammer can reach the rock.")
		return
	pending=i
	aim_only=strict_aim
	elapsed=0.0
	var where: Vector3=game.resource_foot(i)
	var v: Vector3=where-game.player.position
	if Vector2(v.x,v.z).length_squared()>.01:
		game.avatar.rotation.y=atan2(-v.x,-v.z)
	game.avatar.axe_shoulder=game.shoulder_sign if game.integrated else 1.0
	game.avatar.harvest_gesture(str(HARD[kind(i)][0]))
	if kind(i)=="wood":
		game.avatar.axe_contact=bark_contact(i)
		face_bark(game.avatar.axe_contact)
	else:
		game.avatar.hammer_contact=hammer_target(i)
		face_bark(game.avatar.hammer_contact)

func tick(dt: float,held: bool) -> void:
	recovery=maxf(0.0,recovery-dt)
	impact_flash=maxf(0.0,impact_flash-dt)
	if pending>=0:
		var wood:=kind(pending)=="wood"
		if not can_reach(pending,aim_only) or (wood and not axe_in_reach(pending)) or (not wood and not hammer_in_reach(pending)):
			game.avatar.cancel_harvest()
			pending=-1
			recovery=0.10
			queued=-1
			return
		if wood:
			game.avatar.axe_contact=bark_contact(pending)
			face_bark(game.avatar.axe_contact)
		else:
			game.avatar.hammer_contact=hammer_target(pending)
			face_bark(game.avatar.hammer_contact)
		elapsed+=dt
		if elapsed+0.001>=IMPACT_AT:
			var index:=pending
			var type:=kind(index)
			var target:Vector3=game.avatar.axe_contact if wood else game.avatar.hammer_contact
			# Timing is only a request to evaluate contact, never authority to grant resources.
			if not validate_contact(index,str(HARD[type][0]),target):
				game.avatar.cancel_harvest()
				pending=-1
				queued=-1
				recovery=.10
				game.set_message("Strike missed or blocked. Move closer and aim at the surface.")
				return
			pending=-1
			recovery=RECOVERY
			var count:=int(marks.get(index,0))+1
			impact_target=index
			impact_flash=.20
			var hit:Vector3=last_contact.point
			# Hold the measured contact pose through the following animation pass.
			game.avatar.harvest_motion=game.avatar.SWING_LENGTH-IMPACT_AT+dt
			var outward:=Vector3.ZERO
			if wood:
				outward=game.player.global_position-hit
				outward.y=0.0
				outward=outward.normalized()
			burst(hit,type,outward)
			if count>=int(HARD[type][1]):
				gather(index)
			else:
				marks[index]=count
				if wood:
					var scars: Array=bark_scars.get(index,[])
					scars.append([hit-game.resource_foot(index),outward])
					bark_scars[index]=scars
					var crown: Node3D=game.local_markers.get_node_or_null("HarvestTree_%d" % index)
					if crown!=null:
						mark_cut(crown,index)
			return
	if pending<0 and recovery<=0.0 and (held or queued>=0):
		var explicit:bool=queued>=0
		var candidate:int=queued if explicit else game.aimed_resource()
		queued=-1
		if candidate>=0:
			var type:=kind(candidate)
			if type!="" and game.state.world().buildings.has(HARD[type][0]):
				start(candidate,held and not explicit)

func mark_cut(crown: Node3D,i: int) -> void:
	var old:=crown.get_node_or_null("FreshCuts")
	if old!=null:
		crown.remove_child(old)
		old.queue_free()
	var scars: Array=bark_scars.get(i,[])
	if scars.is_empty():
		return
	var strip:=Node3D.new()
	strip.name="FreshCuts"
	crown.add_child(strip)
	for n in scars.size():
		var scar: Array=scars[n]
		var normal: Vector3=scar[1]
		if normal==Vector3.ZERO:
			continue
		var face: Vector3=scar[0]-Vector3.UP*(.25+.051*n)+normal*.004
		var notch:=Art.box(strip,face,Vector3(.13,.043,.026),"#d9a97b",0.)
		notch.rotation=Vector3(0.,atan2(normal.x,normal.z),.22 if n==0 else -.14)

func fall_tree(i: int) -> void:
	if DisplayServer.get_name()=="headless" or game.prefs.values.reduced_motion:
		return
	var source: Node3D=game.local_markers.get_node_or_null("HarvestTree_%d" % i)
	if source==null:
		return
	# Only the visual tree falls, never the harvested collider or a second reward.
	var fall:=source.duplicate(0) as Node3D
	fall.name="FelledTreeVisual"
	game.scene_world.add_child(fall)
	fall.global_transform=source.global_transform
	var away: Vector3=fall.global_position-game.player.global_position
	away.y=0
	if away.length_squared()<.001:
		away=Vector3.FORWARD
	var axis:=Vector3.UP.cross(away.normalized().rotated(Vector3.UP,.77))
	var initial:=fall.basis
	var tween:=fall.create_tween()
	tween.tween_method(func(phase: float) -> void:
		fall.basis=Basis(axis,phase)*initial,0.0,PI*.45,.61).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(.82)
	tween.tween_property(fall,"scale",Vector3.ONE*.12,.30)
	tween.tween_callback(fall.queue_free)

func burst(foot: Vector3,type: String,outward: Vector3 = Vector3.ZERO) -> void:
	if DisplayServer.get_name()=="headless" or not is_instance_valid(effects):
		return
	effects.emit_hit(foot,type,outward,game.prefs.values.reduced_motion)
	if not game.soundscape.muted and game.prefs.values.volume>.01 and streams.has(type):
		var bank: Array=streams[type]
		impact_audio.global_position=foot
		impact_audio.stream=bank[impact_variant%bank.size()]
		impact_variant+=1
		impact_audio.volume_db=-9.0+linear_to_db(maxf(.01,game.prefs.values.volume))
		impact_audio.play()

static func make_impact(type: String,variant: int=0) -> AudioStreamWAV:
	var line:=PackedFloat32Array()
	line.resize(1160)
	var hard:=type!="wood"
	var rng:=RandomNumberGenerator.new()
	rng.seed=91273+variant*347+int({"wood":3,"stone":17,"quartz":31}.get(type,0))
	var low:=0.
	for i in range(line.size()):
		var t:=float(i)/8000.0
		var noise:=rng.randf_range(-1.,1.)
		low=lerpf(low,noise,.35)
		var grain:=low*.65+noise*.35
		var body:=sin(TAU*((287.0 if hard else 98.0)+variant*8.0)*t)*exp(-33.0*t)
		var upper:=sin(TAU*((1288.0 if type=="quartz" else 940.0)+variant*27.0)*t)*exp(-41.0*t) if hard else 0.0
		var tail:=sin(TAU*(.51+variant*.03)*160.0*t)*exp(-24.0*t)
		line[i]=(.40*grain*exp(-52.0*t)+.31*body+.19*upper+.06*tail)*minf(1.0,i/8.0)
	return Sound.pcm(line,false)
