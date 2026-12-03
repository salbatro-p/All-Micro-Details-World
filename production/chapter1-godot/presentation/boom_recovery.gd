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
