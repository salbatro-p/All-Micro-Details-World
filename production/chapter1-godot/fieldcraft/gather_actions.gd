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
var impact_target := -1
var impact_flash := 0.0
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
	if pending>=0 and is_instance_valid(game) and is_instance_valid(game.avatar):
		game.avatar.harvest_motion=0.0
		game.avatar.refresh_tool()
	pending=-1
	queued=-1
	repeat_target=-1

func reset() -> void:
	marks.clear()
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
	var count:=int(marks.get(i,0))
	return "%s  %d/%d  ·  %s %s / %s once" % [rule[3],count,rule[1],"Tap" if game.prefs.values.toggle_gather else "Hold","RT" if pad else "LMB","X" if pad else "E"]

func gather(i: int) -> void:
	var entry: Array=game.STARTER[i]
	if game.state.collect("starter-%d" % i,entry[2],entry[3]):
		if kind(i)=="wood":
			fall_tree(i)
		marks.erase(i)
		game.hud.gather_receipt(str(entry[2]),int(entry[3]),game.state.count(entry[2]))
		game.set_message("+%d %s  •  Added to pack" % [int(entry[3]),str(entry[2])])
		game.build_markers()

func can_reach(i: int,aim: bool) -> bool:
	return game.resource_reachable(i) and (not aim or game.aimed_resource()==i)

func request(i: int) -> void:
	if i<0 or not game.resource_reachable(i):
		return
	if pending>=0 and pending!=i:
		return # Never redirect an in-flight swing to another resource.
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
	impact_flash=maxf(0.0,impact_flash-dt)
	if pending>=0:
		if not can_reach(pending,aim_only):
			game.avatar.harvest_motion=0.0
			game.avatar.refresh_tool()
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
			impact_target=index
			impact_flash=.20
			burst(game.resource_contact(index),type)
			if count>=int(HARD[type][1]):
				gather(index)
			else:
				marks[index]=count
				if type=="wood":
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
	var count:=int(marks.get(i,0))
	if count==0:
		return
	var strip:=Node3D.new()
	strip.name="FreshCuts"
	crown.add_child(strip)
	var chip:=Label3D.new()
	chip.position=Vector3(.08,1.63,.08)
	chip.text="●  ◇  ◇" if count==1 else "●  ●  ◇"
	chip.font_size=37
	chip.outline_size=8
	chip.modulate=Color("#ffcf90")
	chip.pixel_size=.005
	chip.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	strip.add_child(chip)
	for n in count:
		var y:=.65+float(n)*.067
		var center:=Vector3(.077,y,.077)
		Art.tube(strip,center,center+Vector3.UP*.037,.165,"#edb774")
		Art.tube(strip,center+Vector3.UP*.027,center+Vector3.UP*.042,.142,"#764c33")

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
	if not game.prefs.values.reduced_motion:
		var light:=Label3D.new()
		light.text="+"
		light.font_size=67
		light.pixel_size=.0038
		light.outline_size=8
		light.no_depth_test=true
		light.render_priority=11
		light.modulate=Color("#ffe4a4") if type=="wood" else Color("#c3f6ff")
		light.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		group.add_child(light)
		tween.tween_property(light,"modulate:a",0.,.22)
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
