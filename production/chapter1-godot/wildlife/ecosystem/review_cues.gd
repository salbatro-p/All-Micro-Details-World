extends RefCounted
## Original synthetic review cues, NOT recordings or authentic species calls.
const Sound=preload("res://presentation/soundscape.gd")
static var clips: Dictionary={}
static func cue(family: String) -> AudioStreamWAV:
	if clips.has(family): return clips[family]
	var sample_rate: int=Sound.SAMPLE_RATE
	var samples:=PackedFloat32Array()
	samples.resize(roundi(sample_rate*.32))
	var hz: float=float({"herbivore":195.0,"defensive":105.0,"predator":360.0,"bird":720.0,"aquatic":490.0}.get(family,180.0))
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(family)
	var filtered:=0.0
	var phase:=0.0
	for i in range(samples.size()):
		var t:=float(i)/samples.size()
		filtered=lerpf(filtered,rng.randf_range(-1.0,1.0),.12)
		phase+=TAU*hz*(1.0-.30*t)/sample_rate
		var pulse:=sin(PI*t)*(.65+.35*sin(TAU*2.0*t))
		samples[i]=(sin(phase)*.22+filtered*.34)*pulse
	var result:=Sound.pcm(samples,false)
	clips[family]=result
	return result
