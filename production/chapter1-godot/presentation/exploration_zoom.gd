extends RefCounted
## Third-person distance, independent of FOV, aim, map zoom and shoulder side.
const DISTANCES: Array[float]=[3.4,5.6,8.5,12.5,18.0,24.0]
const DEFAULT_INDEX:=1
const ZOOM_RATE:=9.0
var index:=DEFAULT_INDEX

func shift(step: int) -> bool:
	var next:=clampi(index+step,0,DISTANCES.size()-1)
	if next==index: return false
	index=next
	return true

func cycle() -> void:
	index=(index+1)%DISTANCES.size()

func target(indoors: bool,crouching: bool) -> float:
	if indoors: return minf(3.22,DISTANCES[index])
	if crouching: return minf(3.15,DISTANCES[index])
	return DISTANCES[index]

func advance(current: float,dt: float,indoors: bool,crouching: bool,reduced: bool) -> float:
	var goal:=target(indoors,crouching)
	if reduced or ((indoors or crouching) and current>goal): return goal
	return lerpf(current,goal,1.0-exp(-ZOOM_RATE*clampf(dt,0.0,.1)))

func shoulder_width() -> float:
	# Center the framing progressively at wider exploration distances.
	return lerpf(.73,.12,smoothstep(5.6,24.0,DISTANCES[index]))

func description() -> String:
	return "%s · %.1f m"%[["Close","Standard","Medium","Wide","Far","Panoramic"][index],DISTANCES[index]]
