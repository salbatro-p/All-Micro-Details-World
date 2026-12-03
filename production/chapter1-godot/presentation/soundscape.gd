extends Node
## Amplitudes are normalized and intentionally quiet. No downloaded or generated binary audio.
const SAMPLE_RATE := 8000
var bed: AudioStreamPlayer
var step: AudioStreamPlayer
var wind: AudioStreamWAV
var room: AudioStreamWAV
var earth: AudioStreamWAV
var concrete: AudioStreamWAV
var impact: AudioStreamPlayer
var reward_player:AudioStreamPlayer
var pickup_sound:AudioStreamWAV
var craft_sound:AudioStreamWAV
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

func set_room(inside: bool) -> void:
	sheltered = inside
	step_accum = 0.0
	if not is_instance_valid(bed):
		return
	bed.stream = room if inside else wind
	if not muted:
		bed.play()

func leg_step(delta: float, moving: bool, grounded: bool, running: bool) -> void:
	if not moving or not grounded:
		step_accum = 0.0
		return
	if not is_instance_valid(step) or muted:
		return
	step_accum += delta
	var period := 0.36 if running else 0.48
	if step_accum >= period:
		step_accum = fmod(step_accum,period)
		step.stream = concrete if sheltered else earth
		step.pitch_scale = 0.98 + randf_range(-0.07,0.075)
		step.play()

func land(speed: float) -> void:
	if not is_instance_valid(impact) or muted or (is_instance_valid(bed) and bed.volume_db < -60.0):
		return
	impact.stream = concrete if sheltered else earth
	impact.pitch_scale = clampf(1.05 - speed*0.039,0.54,0.98)
	impact.volume_db = step.volume_db + clampf(speed-4.0,-7.0,5.0)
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

func reward(crafted:bool) -> void:
	if muted or not is_instance_valid(reward_player) or not is_instance_valid(bed) or bed.volume_db<-60.0: return
	reward_player.stream=craft_sound if crafted else pickup_sound
	reward_player.volume_db=bed.volume_db-3.0
	reward_player.play()

func toggle() -> void:
	muted = not muted
	if is_instance_valid(bed):
		if muted:
			bed.stop()
			step.stop()
			impact.stop()
			if is_instance_valid(reward_player): reward_player.stop()
		else:
			bed.play()
