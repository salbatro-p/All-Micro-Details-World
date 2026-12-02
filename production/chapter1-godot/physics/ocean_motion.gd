extends RefCounted
## Player/prop motion in water. Coastal connectivity lives in coastal_flow.gd.
const SURFACE := 0.15
const EYE_HEIGHT := 1.50
const SWIM_DEPTH := 0.95
const SWIM_SPEED := 2.75
enum Zone {DRY, WADE, SWIM}
var zone := Zone.DRY
var overflow := 0.0

func reset() -> void:
	zone = Zone.DRY
	overflow = 0.0

static func classify(floor_height: float,feet: float,indoors: bool) -> int:
	if indoors or floor_height >= SURFACE-0.025 or feet >= SURFACE+0.02:
		return Zone.DRY
	if SURFACE-floor_height >= SWIM_DEPTH:
		return Zone.SWIM
	return Zone.WADE

static func wet_eye(feet: float) -> bool:
	return feet+EYE_HEIGHT < SURFACE-0.07

static func walk_multiplier(feet: float) -> float:
	return lerpf(0.84,0.55,clampf((SURFACE-feet)/0.86,0,1))

static func swim_velocity(source: Vector3,wish: Vector2,feet: float,vertical: float,next_floor: float,dt: float) -> Vector3:
	var lateral := Vector2(source.x,source.z).move_toward(wish.limit_length()*SWIM_SPEED,4.2*dt)
	var lift := clampf((SURFACE-0.77-feet)*2.8,-1.40,1.32)
	if vertical < -0.1:
		lift = -1.85
	elif vertical > 0.1:
		lift = minf(2.15,maxf(0.0,(SURFACE-0.13-feet)*5.5))
	if vertical >= 0.0 and wish.length_squared()>0.04 and next_floor > feet+0.17 and next_floor < SURFACE+0.44:
		lift = maxf(lift,clampf((next_floor+0.09-feet)*4.8,0.0,2.45))
	return Vector3(lateral.x,move_toward(source.y,lift,5.1*dt),lateral.y)

func oxygen(amount: float,exposed: bool,dt: float) -> Dictionary:
	var after := clampf(amount+(29.0 if exposed else -11.0)*dt,0.0,100.0)
	var damage := 0
	if after <= 0.0 and not exposed:
		overflow += dt
		if overflow >= 1.0:
			overflow -= 1.0
			damage = 6
	else:
		overflow = 0.0
	return {"air":after,"damage":damage}

static func lift_force(mass: float, immersion: float, can_float: bool) -> float:
	return mass*9.81*clampf(immersion,0.0,1.0)*(1.68 if can_float else 0.62)
