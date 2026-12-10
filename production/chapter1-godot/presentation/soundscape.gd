extends Node
## Amplitudes are normalized and intentionally quiet. No downloaded or generated binary audio.
const SAMPLE_RATE := 8000
var bed: AudioStreamPlayer
var step: AudioStreamPlayer
var wind: AudioStreamWAV
var room: AudioStreamWAV
var earth: AudioStreamWAV
var concrete: AudioStreamWAV
var sand: AudioStreamWAV
var land_step_bank: Dictionary = {}
var step_index:=0
var last_surface: String=""
var impact: AudioStreamPlayer
var reward_player:AudioStreamPlayer
var pickup_sound:AudioStreamWAV
var craft_sound:AudioStreamWAV
var denied_sound:AudioStreamWAV
var menu_player:AudioStreamPlayer
var splash_sound:AudioStreamWAV
var swim_sound:AudioStreamWAV
var breath_sound:AudioStreamWAV
var breath_player:AudioStreamPlayer
var air_warned:bool=false
var movement_kind:String=""
var sheltered := false
var muted := false
var step_accum := 0.0

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	wind = ambiance(false)
	room = ambiance(true)
	earth = foot(false)
	concrete = foot(true)
	sand = terrain_foot("sand",0)
	land_step_bank={"earth":[earth,terrain_foot("earth",1),terrain_foot("earth",2)],"sand":[sand,terrain_foot("sand",1),terrain_foot("sand",2)],"concrete":[concrete,terrain_foot("concrete",1),terrain_foot("concrete",2)]}
	bed = AudioStreamPlayer.new()
	bed.volume_db = -11.0
	add_child(bed)
	step = AudioStreamPlayer.new()
	step.volume_db = -11.5
	add_child(step)
	impact = AudioStreamPlayer.new()
	add_child(impact)
	reward_player=AudioStreamPlayer.new()
	add_child(reward_player)
	pickup_sound=reward_wave(false)
	craft_sound=reward_wave(true)
	denied_sound=denied_wave()
	menu_player=AudioStreamPlayer.new()
	add_child(menu_player)
	splash_sound=water_wave(false)
	swim_sound=water_wave(true)
	breath_sound=air_wave()
	breath_player=AudioStreamPlayer.new()
	add_child(breath_player)
	set_room(false)

static func pcm(samples: PackedFloat32Array, repeat: bool) -> AudioStreamWAV:
	var buffer := PackedByteArray()
	buffer.resize(samples.size()*2)
	for i in range(samples.size()):
		buffer.encode_s16(i*2,roundi(clampf(samples[i],-0.98,0.98)*32767.0))
	var result := AudioStreamWAV.new()
	result.format = AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate = SAMPLE_RATE
	result.data = buffer
	if repeat:
		result.loop_mode = AudioStreamWAV.LOOP_FORWARD
		result.loop_begin = 0
		result.loop_end = samples.size()
	return result

static func ambiance(inside: bool) -> AudioStreamWAV:
	var data := PackedFloat32Array()
	data.resize(SAMPLE_RATE*8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8249 if inside else 6849
	var air := 0.0
	for i in range(data.size()):
		var t := float(i) / SAMPLE_RATE
		air = lerpf(air,rng.randf_range(-1.0,1.0),0.045)
		var window := pow(sin(PI*t/8.0),2.0)
		var carrier := sin(TAU*48*t)*0.06+sin(TAU*60*t)*0.04 if inside else sin(TAU*28*t)*0.013
		data[i] = carrier + air * window * (0.12 if inside else (0.38+sin(TAU*t/4)*0.10))
	return pcm(data,true)

static func foot(inside: bool) -> AudioStreamWAV:
	var data := PackedFloat32Array()
	data.resize(SAMPLE_RATE*0.15)
	var rng := RandomNumberGenerator.new()
	rng.seed = 54858 if inside else 27241
	var previous := 0.0
	for i in range(data.size()):
		var t := float(i)/SAMPLE_RATE
		previous = lerpf(previous,rng.randf_range(-1.0,1.0),0.31)
		var envelope := minf(t*175.0,1.0) * exp(-t*(30.0 if inside else 21.0))
		data[i] = envelope*(sin(TAU*(90.0 if inside else 55.0)*t)*0.29 + previous*(0.29 if inside else 0.39))
	return pcm(data,false)

# A small bank of original deterministic PCM clips: no files or per-step synthesis.
static func terrain_foot(surface: String, variant: int) -> AudioStreamWAV:
	var duration:=.18 if surface=="sand" else .15
	var samples:=PackedFloat32Array()
	samples.resize(roundi(SAMPLE_RATE*duration))
	var rng:=RandomNumberGenerator.new()
	rng.seed=73211+variant*719+int({"sand":9,"earth":19,"concrete":29}.get(surface,0))
	var filtered:=0.
	for i in range(samples.size()):
		var t:=float(i)/SAMPLE_RATE
		var grit:=rng.randf_range(-1.,1.)
		filtered=lerpf(filtered,grit,.22 if surface=="sand" else .46)
		var envelope:=minf(t*180.,1.)*exp(-t*(19. if surface=="sand" else 28.))
		var thump:=sin(TAU*(64.+float(variant)*5.)*t)*.19
		if surface=="concrete":
			thump=sin(TAU*(115.+float(variant)*7.)*t)*.23
		var scrape:=filtered*.40+grit*.09 if surface=="sand" else filtered*.24
		samples[i]=envelope*(thump+scrape)
	return pcm(samples,false)

# Acoustic approximation only: the low coastal band is not an authoritative material query.
static func dry_surface(inside: bool, ground_height: float, sea: float) -> String:
	if inside:
		return "concrete"
	return "sand" if ground_height-sea<.85 else "earth"

func set_room(inside: bool) -> void:
	sheltered = inside
	step_index=0
	last_surface=""
	step_accum = 0.0
	movement_kind=""
	air_warned=false
	if is_instance_valid(step): step.stop()
	if is_instance_valid(breath_player): breath_player.stop()
	if not is_instance_valid(bed):
		return
	bed.stream = room if inside else wind
	if not muted:
		bed.play()

## Distinguish actual locomotion, not button presses. No gameplay or AI changes.
static func movement_profile(zone:int,quiet:bool,grounded:bool,driven:bool,speed:float) -> Dictionary:
	if not driven or speed<=.36: return {}
	if zone==2: return {"kind":"swim","period":.78,"offset":-4.0}
	if not grounded: return {}
	if zone==1: return {"kind":"wade","period":clampf(1.65/speed,.42,.90),"offset":-1.0}
	if quiet: return {"kind":"quiet","period":clampf(1.35/speed,.55,1.15),"offset":-13.0}
	return {"kind":"walk","period":clampf(2.05/speed,.34,.75),"offset":0.0}

static func water_wave(swimming:bool) -> AudioStreamWAV:
	var samples:=PackedFloat32Array()
	var duration:float=.32 if swimming else .22
	samples.resize(roundi(SAMPLE_RATE*duration))
	var rng:=RandomNumberGenerator.new()
	rng.seed=9617 if swimming else 5127
	var water:float=0.0
	for n in range(samples.size()):
		var t:float=float(n)/SAMPLE_RATE
		water=lerpf(water,rng.randf_range(-1.0,1.0),.24 if swimming else .48)
		var envelope:float=pow(sin(PI*float(n)/samples.size()),2.0)*exp(-t*3.0)
		samples[n]=(water*.55+sin(TAU*(85.0*t+72.0*t*t))*.09)*envelope
	return pcm(samples,false)

static func air_wave() -> AudioStreamWAV:
	var samples:=PackedFloat32Array()
	samples.resize(roundi(SAMPLE_RATE*.46))
	for n in range(samples.size()):
		var t:float=float(n)/SAMPLE_RATE
		var pulse:float=fmod(t,.23)
		var envelope:float=sin(PI*clampf(pulse/.16,0.0,1.0))
		samples[n]=sin(TAU*196.0*pulse)*envelope*.24
	return pcm(samples,false)

# Hysteresis avoids repeated alerts when bobbing near the air threshold.
static func oxygen_warning(previous:bool,air:float,submerged:bool) -> Dictionary:
	if not submerged and air>=45.0: return {"latched":false,"trigger":false}
	var trigger:bool=submerged and air<=25.0 and not previous
	return {"latched":previous or trigger,"trigger":trigger}

func update_breath(air:float,submerged:bool) -> void:
	var cue:=oxygen_warning(air_warned,air,submerged)
	air_warned=cue.latched
	if not cue.trigger or muted or not is_instance_valid(breath_player) or not is_instance_valid(bed) or bed.volume_db<-60.0: return
	breath_player.stream=breath_sound
	breath_player.volume_db=bed.volume_db-2.0
	breath_player.play()

func movement(delta:float,zone:int,quiet:bool,grounded:bool,driven:bool,speed:float,dry_kind: String="earth",contact_event:Variant=null) -> void:
	var profile:=movement_profile(zone,quiet,grounded,driven,speed)
	if profile.is_empty():
		step_accum=0.0
		movement_kind=""
		return
	var kind:String=profile.kind
	var surface: String="concrete" if sheltered else dry_kind
	if not land_step_bank.has(surface):
		surface="earth"
	if movement_kind!=kind:
		movement_kind=kind
		step_accum=0.0
	last_surface=surface
	if not is_instance_valid(step) or muted or not is_instance_valid(bed) or bed.volume_db<-60.0: return
	step_accum+=delta
	var period:float=profile.period
	# Dry gait uses real stance transitions. Wading/swimming retain their own cadence.
	var contact_driven:=contact_event is bool and kind in ["walk","quiet"]
	if (contact_driven and bool(contact_event)) or (not contact_driven and step_accum>=period):
		step_accum=0.0 if contact_driven else fmod(step_accum,period)
		match kind:
			"swim": step.stream=swim_sound
			"wade": step.stream=splash_sound
			_:
				var bank: Array=land_step_bank.get(surface,[])
				if bank.is_empty():
					step.stream=concrete if sheltered else earth
				else:
					step.stream=bank[step_index%bank.size()]
					step_index+=1
		step.volume_db=bed.volume_db-.5+float(profile.offset)
		step.pitch_scale=.98+randf_range(-.07,.075)
		step.play()

func land(speed: float) -> void:
	if not is_instance_valid(impact) or muted or (is_instance_valid(bed) and bed.volume_db < -60.0):
		return
	impact.stream = concrete if sheltered else earth
	impact.pitch_scale = clampf(1.05 - speed*0.039,0.54,0.98)
	impact.volume_db = bed.volume_db-.5+clampf(speed-4.0,-7.0,5.0)
	impact.play()

static func reward_wave(crafted:bool) -> AudioStreamWAV:
	var data:=PackedFloat32Array()
	var duration:float=.36 if crafted else .16
	data.resize(roundi(SAMPLE_RATE*duration))
	for i in range(data.size()):
		var t:float=float(i)/SAMPLE_RATE
		var f:float=440.0 if not crafted or t<.13 else 660.0
		var phase:float=t if not crafted or t<.13 else t-.13
		var envelope:float=minf(phase*95.0,1.0)*exp(-phase*19.0)
		data[i]=(sin(TAU*f*phase)*.19+sin(TAU*f*2.0*phase)*.045)*envelope
	return pcm(data,false)

# Restrained, deterministic material distinctions; no random pitch or extra audio files.
static func pickup_pitch(material:String) -> float:
	return float({"wood":.87,"stone":1.04,"fiber":1.19,"quartz":1.30,"berries":1.12,"water":.96}.get(material,1.0))

func reward(crafted:bool,material:String="") -> void:
	if muted or not is_instance_valid(reward_player) or not is_instance_valid(bed) or bed.volume_db<-60.0: return
	reward_player.stream=craft_sound if crafted else pickup_sound
	reward_player.pitch_scale=1.0 if crafted else pickup_pitch(material)
	reward_player.volume_db=bed.volume_db-3.0
	reward_player.play()

# Original short low two-tone cue, separate from collection and craft rewards.
static func denied_wave() -> AudioStreamWAV:
	var data := PackedFloat32Array()
	data.resize(roundi(SAMPLE_RATE*.14))
	for i in range(data.size()):
		var t := float(i)/SAMPLE_RATE
		var envelope := minf(t*120.,1.)*exp(-t*28.)
		data[i] = (sin(TAU*230.*t)*.13+sin(TAU*172.*t)*.07)*envelope
	return pcm(data,false)

func menu_denied() -> void:
	if muted or not is_instance_valid(menu_player) or not is_instance_valid(bed) or bed.volume_db<-60.0:
		return
	menu_player.stream = denied_sound
	menu_player.volume_db = bed.volume_db-5.0
	menu_player.play()

func toggle() -> void:
	muted = not muted
	if is_instance_valid(bed):
		if muted:
			bed.stop()
			step.stop()
			impact.stop()
			if is_instance_valid(reward_player): reward_player.stop()
			if is_instance_valid(breath_player): breath_player.stop()
			if is_instance_valid(menu_player): menu_player.stop()
		else:
			bed.play()

# Compatibility entry point for historic scenes; canonical client uses movement().
func leg_step(delta:float,moving:bool,grounded:bool,running:bool) -> void:
	movement(delta,0,false,grounded,moving,6.15 if running else 4.1)
