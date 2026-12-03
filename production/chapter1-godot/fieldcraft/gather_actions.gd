extends Node3D
## Revocable material strikes. Only impact commits, with a fresh range and line-of-sight check.
const Art = preload("res://presentation/art.gd")
const Sound = preload("res://presentation/soundscape.gd")
const HARD := {"wood":["axe",3,"Standing timber","Chop"],"stone":["hammer",3,"Rock seam","Quarry"],"quartz":["hammer",2,"Quartz vein","Extract"]}
const IMPACT_AT := .15
const RECOVERY := .29
const TOOL_NAMES := {"axe":"Field axe","hammer":"Stone hammer"}
var game: Node3D
var marks: Dictionary = {}
var pending := -1
var elapsed := 0.0
var recovery := 0.0
var queued := -1
var aim_only := false
var repeat_target := -1
var fx: Node3D
var impact_audio: AudioStreamPlayer3D
var streams: Dictionary = {}

func setup(host: Node3D) -> void:
	game=host
	if DisplayServer.get_name()!="headless":
		impact_audio=AudioStreamPlayer3D.new()
		impact_audio.max_distance=17.0
		impact_audio.unit_size=4.5
		add_child(impact_audio)

func clear_input() -> void:
	pending=-1
	queued=-1
	repeat_target=-1

func reset() -> void:
	marks.clear()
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
		var gather_key := ("RT" if pad else "Left click") if aimed else ("X" if pad else "Right click / E")
		return "%s  ·  Pick up %s" % [gather_key,str(entry[4] if entry.size()>4 else entry[2])]
	var rule: Array=HARD[type]
	if not game.state.world().buildings.has(rule[0]):
		return "%s  |  Needs %s" % [rule[2],TOOL_NAMES[rule[0]]]
	if not aimed:
		return "%s  |  Aim at the %s" % [rule[2],"contact point"]
	var count:=int(marks.get(i,0))
	return "%s  %d/%d  ·  %s %s" % [rule[3],count,rule[1],"Tap" if game.prefs.values.toggle_gather else "Hold","RT" if pad else "Left click"]

func gather(i: int) -> void:
	var entry: Array=game.STARTER[i]
	if game.state.collect("starter-%d" % i,entry[2],entry[3]):
		marks.erase(i)
		game.set_message("+%d %s  •  Added to pack" % [int(entry[3]),str(entry[2])])
		game.build_markers()

func can_reach(i: int,aim: bool) -> bool:
	return game.resource_reachable(i) and (not aim or game.aimed_resource()==i)

func request(i: int) -> void:
	if i<0:
		return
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

func start(i: int,strict_aim: bool) -> void:
	if not can_reach(i,strict_aim):
		return
	pending=i
	aim_only=strict_aim
	elapsed=0.0
	var where: Vector3=game.resource_foot(i)
	var v: Vector3=where-game.player.position
	if Vector2(v.x,v.z).length_squared()>.01:
		game.avatar.rotation.y=atan2(-v.x,-v.z)
	game.avatar.harvest_gesture(str(HARD[kind(i)][0]))

func tick(dt: float,held: bool) -> void:
	recovery=maxf(0.0,recovery-dt)
	if pending>=0:
		if not can_reach(pending,aim_only):
			pending=-1
			recovery=0.10
			queued=-1
			return
		elapsed+=dt
		if elapsed+0.001>=IMPACT_AT:
			var index:=pending
			pending=-1
			recovery=RECOVERY
			var type:=kind(index)
			var count:=int(marks.get(index,0))+1
			burst(game.resource_contact(index),type)
			if count>=int(HARD[type][1]):
				gather(index)
			else:
				marks[index]=count
			return
	if pending<0 and recovery<=0.0 and (held or queued>=0):
		var candidate: int=game.aimed_resource() if held else queued
		queued=-1
		if candidate>=0:
			var type:=kind(candidate)
			if type!="" and game.state.world().buildings.has(HARD[type][0]):
				start(candidate,held)

func burst(foot: Vector3,type: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	var hit:=foot
	fx=Node3D.new()
	add_child(fx)
	fx.global_position=hit
	var group:=fx
	var tint: String={"wood":"#b98664","stone":"#aaa18b","quartz":"#bcf3e8"}[type]
	var tween:=create_tween().set_parallel(true)
	for i in range(7):
		var chip:=Art.box(group,Vector3.ZERO,Vector3(.05,.032,.063),tint)
		var phi:=i*2.399
		var end:=Vector3(cos(phi)*(.28+.03*i),.17+.029*(i%3),sin(phi)*(.28+.03*i))
		tween.tween_property(chip,"position",end,.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(chip,"scale",Vector3.ONE*.008,.28).set_delay(.065)
	tween.chain().tween_callback(group.queue_free)
	if not game.soundscape.muted and game.prefs.values.volume>.01:
		if not streams.has(type):
			streams[type]=make_impact(type)
		impact_audio.global_position=hit
		impact_audio.stream=streams[type]
		impact_audio.volume_db=-9.0+linear_to_db(maxf(.01,game.prefs.values.volume))
		impact_audio.play()

static func make_impact(type: String) -> AudioStreamWAV:
	var line:=PackedFloat32Array()
	line.resize(1160)
	var hard:=type!="wood"
	for i in range(line.size()):
		var t:=float(i)/8000.0
		var grain:=sin(i*17.221)*sin(i*6.113)
		var body:=sin(TAU*(287.0 if hard else 98.0)*t)*exp(-33.0*t)
		var upper:=sin(TAU*(1288.0 if type=="quartz" else 940.0)*t)*exp(-41.0*t) if hard else 0.0
		line[i]=(.41*grain*exp(-52.0*t)+.31*body+.23*upper)*minf(1.0,i/8.0)
	return Sound.pcm(line,false)
