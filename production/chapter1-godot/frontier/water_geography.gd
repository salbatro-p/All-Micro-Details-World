extends RefCounted
## Fixed contained freshwater basins on owner-approved enlarged geography.
## Water plane remains at the shared sea datum; freshwater is a habitat tag, not simulated salinity.
const LAKES=[[4,896,2016,62,145,8],[4,-416,5856,57,140,7],[9,3264,-3168,64,145,8],[9,5152,-1408,54,135,6],[13,5344,2352,70,150,9],[13,3328,8464,62,140,8]]
const ABYSS:=-120.0
const SHELF:=-5.5
const SEA:=.15
# island, center x/z, wet radius, blend radius, maximum depth
static func lake_at(x:float,z:float)->Array:
	for row:Array in LAKES:
		var dx:=x-float(row[1])
		var dz:=z-float(row[2])
		if dx*dx+dz*dz<=float(row[4])*float(row[4]):return row
	return []
static func lake_height(x:float,z:float,base:float)->float:
	var row:=lake_at(x,z)
	if row.is_empty():return base
	var r:=Vector2(x-float(row[1]),z-float(row[2])).length()
	var wet_radius:=float(row[3])
	var outer:=float(row[4])
	if r<=wet_radius:
		return SEA-float(row[5])*(1.0-smoothstep(0.0,wet_radius,r))
	var bank:=SEA+4.0*smoothstep(wet_radius,wet_radius+18.0,r)
	return lerpf(bank,maxf(base,bank),smoothstep(wet_radius+8.0,outer,r)) if r<outer else base
static func water_type(x:float,z:float)->String:
	var row:=lake_at(x,z)
	if not row.is_empty() and Vector2(x-float(row[1]),z-float(row[2])).length()<=float(row[3]):return "fresh"
	return "marine"
static func near_freshwater(x:float,z:float)->bool:
	var row:=lake_at(x,z)
	return not row.is_empty()
static func ocean_floor(distance:float,noise_value:float)->float:
	# Keep a 90 m shallow shelf; progressively deepen to 120 m beyond 700 m.
	var blend:=smoothstep(90.0,700.0,distance)
	return lerpf(SHELF,ABYSS+8.0*clampf(noise_value,0.0,1.0),blend)
