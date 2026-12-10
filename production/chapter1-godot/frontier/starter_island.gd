extends RefCounted
## Starter landform expansion. Coordinates and all authored sites stay in metres.
## This enlarges the radial starter template, not the unbounded surrounding archipelago.
const AREA_MULTIPLIER:=30.0
const LINEAR_SCALE:=5.477225575051661
const CORE_RADIUS:=64.0
const BLEND_RADIUS:=100.0
const OUTER_FADE_START:=240.0
const OUTER_LIMIT:=280.0
const FOOTHILL_BLEND_RADIUS:=90.0
# Keep the natural surface below the existing 17 m voxel lattice ceiling.
const RIDGE_SOFT_LIMIT:=13.5

static func starter(x: float,z: float) -> float:
	return 6.0-Vector2(x,z).length()*.16+.55*sin(x*.17)*cos(z*.13)

static func expanded_starter(x: float,z: float) -> float:
	return starter(x/LINEAR_SCALE,z/LINEAR_SCALE)

static func ridge(x: float,z: float,cx: float,cz: float,ux: float,uz: float,span: float,width: float) -> float:
	var dx:=x-cx
	var dz:=z-cz
	var a: float=(dx*ux+dz*uz)/span
	var bb: float=(-dx*uz+dz*ux)/width
	return exp(-(a*a+bb*bb))

static func mountain_target(x: float,z: float,expanded: float) -> float:
	# Broad asymmetric ridges; low inter-ridge saddles, not cylindrical plugs.
	# Coastline feather follows the expanded landform rather than an arbitrary circle.
	var interior:=smoothstep(.2,2.0,expanded)
	var west:=ridge(x,z,-110.0,-48.0,.6,.8,59.0,31.0)
	var north_east:=ridge(x,z,102.0,-72.0,.8,-.6,59.0,30.0)
	var south_east:=ridge(x,z,96.0,92.0,.6,.8,54.0,33.0)
	var south_west:=ridge(x,z,-96.0,98.0,.8,-.6,57.0,32.0)
	var mass:=maxf(maxf(west,north_east),maxf(south_east,south_west))
	var detail: float=(.6*sin(x*.095+z*.047)+.38*cos(z*.12-x*.052))*mass
	var target: float=expanded+interior*(4.8+6.8*mass+detail)
	# Soft compression avoids a flat tabletop or unsupported voxel ceilings.
	if target>12.0:
		target=12.0+(RIDGE_SOFT_LIMIT-12.0)*(1.0-exp(-(target-12.0)/(RIDGE_SOFT_LIMIT-12.0)))
	return target

static func expand(original: float,x: int,z: int,which: String) -> float:
	if which!="overworld": return original
	# Squared bounds avoid trigonometry for the overwhelming majority of distant tiles.
	var radius_sq:=float(x)*float(x)+float(z)*float(z)
	if radius_sq<=CORE_RADIUS*CORE_RADIUS or radius_sq>=OUTER_LIMIT*OUTER_LIMIT: return original
	var radius:=sqrt(radius_sq)
	var fade:=1.0-smoothstep(OUTER_FADE_START,OUTER_LIMIT,radius)
	var expanded:=expanded_starter(float(x),float(z))
	var blend:=smoothstep(CORE_RADIUS,BLEND_RADIUS,radius)*fade
	var previous:=maxf(original,lerpf(original,expanded,blend))
	# Preserve the previous expansion, then lift internal depressions into solid foothills.
	var foothill_blend:=smoothstep(CORE_RADIUS,FOOTHILL_BLEND_RADIUS,radius)*fade
	return maxf(previous,lerpf(original,mountain_target(float(x),float(z),expanded),foothill_blend))
