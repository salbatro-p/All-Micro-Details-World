extends RefCounted
## Starter landform expansion. Coordinates and all authored sites stay in metres.
## This enlarges the radial starter template, not the unbounded surrounding archipelago.
const AREA_MULTIPLIER:=30.0
const LINEAR_SCALE:=5.477225575051661
const CORE_RADIUS:=64.0
const BLEND_RADIUS:=100.0
const OUTER_FADE_START:=240.0
const OUTER_LIMIT:=280.0

static func starter(x: float,z: float) -> float:
	return 6.0-Vector2(x,z).length()*.16+.55*sin(x*.17)*cos(z*.13)

static func expanded_starter(x: float,z: float) -> float:
	return starter(x/LINEAR_SCALE,z/LINEAR_SCALE)

static func expand(original: float,x: int,z: int,which: String) -> float:
	if which!="overworld": return original
	# Squared bounds avoid trigonometry for the overwhelming majority of distant tiles.
	var radius_sq:=float(x)*float(x)+float(z)*float(z)
	if radius_sq<=CORE_RADIUS*CORE_RADIUS or radius_sq>=OUTER_LIMIT*OUTER_LIMIT: return original
	var radius:=sqrt(radius_sq)
	var blend:=smoothstep(CORE_RADIUS,BLEND_RADIUS,radius)*(1.0-smoothstep(OUTER_FADE_START,OUTER_LIMIT,radius))
	# Additive terrain only; no existing dry land becomes ocean.
	return maxf(original,lerpf(original,expanded_starter(float(x),float(z)),blend))
