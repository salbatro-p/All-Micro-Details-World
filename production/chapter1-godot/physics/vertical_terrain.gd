extends RefCounted
## Shared excavation bounds and column reconstruction; no scene dependencies.
const MIN_Y:=-128
const LEGACY_BOTTOM:=-7
const LEGACY_TOP:=17
const MAX_Y:=512
const MAX_BRUSH_CENTER:=508
const SLAB_CELLS:=24

static func surface(base: float,column: Dictionary)->float:
	if column.is_empty():return base
	var start:=mini(MAX_Y-1,maxi(LEGACY_TOP-1,ceili(base)))
	for y: int in range(start,MIN_Y-1,-1):
		var a:float=column.get(y,base-float(y))
		var b:float=column.get(y+1,base-float(y+1))
		if absf(a)<.0001:a=-.0001
		if absf(b)<.0001:b=-.0001
		if a>0.0 and b<=0.0:return float(y)+a/(a-b)
	return float(MIN_Y)

static func slab_index(y: int)->int:
	return floori(float(y-MIN_Y)/float(SLAB_CELLS))

static func relief_color(h:float)->Color:
	var grass:=Color("#667b59")
	var rock:=Color("#8b8c80")
	var summit:=Color("#d0d0c4")
	return grass.lerp(rock,smoothstep(25.0,160.0,h)).lerp(summit,smoothstep(180.0,400.0,h))
