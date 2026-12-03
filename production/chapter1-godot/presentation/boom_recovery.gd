extends RefCounted
## Native spring-arm sweep stays authoritative. Only extend softly back to its safe cap.
const RETURN_RATE := 10.5
var shown := -1.0

func reset() -> void:
	shown=-1.0

func step(safe: float,dt: float,snap: bool=false) -> float:
	safe=maxf(safe,0.0)
	if snap or shown<0.0 or safe<=shown:
		shown=safe
	else:
		shown=lerpf(shown,safe,1.0-exp(-RETURN_RATE*clampf(dt,0.0,.1)))
	return shown

## Current and destination offsets must already have passed their respective sphere sweeps.
## Retreat immediately; only ease outward. Crossing through center is safe between those two caps.
static func shoulder_step(current_safe:float,target_safe:float,dt:float,snap:bool=false) -> float:
	if snap or is_zero_approx(target_safe): return target_safe
	if signf(current_safe)==signf(target_safe) and absf(target_safe)<absf(current_safe):
		return target_safe
	return lerpf(current_safe,target_safe,1.0-exp(-13.0*clampf(dt,0.0,.1)))

static func recenter_weight(rate:float,dt:float,reduced:bool) -> float:
	return 1.0 if reduced else 1.0-exp(-rate*clampf(dt,0.0,.1))
