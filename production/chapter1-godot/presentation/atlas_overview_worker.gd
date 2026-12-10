extends RefCounted
## CPU-only multiscale atlas layer. Not a routing grid.
const SIDE:=257
const WIDE_SIDE:=513
const MIN_ZOOM:=0.03125
const MAX_ZOOM:=8.0
const SEA=preload("res://physics/ocean_motion.gd").SURFACE
const Island=preload("res://frontier/starter_island.gd")

static func scale_for(rect: Rect2,zoom: float) -> float:
	return maxf(.0001,maxf(rect.size.x,rect.size.y)/256.0*clampf(zoom,MIN_ZOOM,MAX_ZOOM))

static func side_for(step: int) -> int:
	return WIDE_SIDE if step>=8 else SIDE

static func spacing_for(rect: Rect2,zoom: float) -> int:
	var needed:=maxf(rect.size.x,rect.size.y)/scale_for(rect,zoom)*1.35
	for step: int in [2,4,8,16,24,32]:
		if float((side_for(step)-1)*step)>=needed: return step
	return 32

static func fit_zoom(rect: Rect2) -> float:
	# Fit the full +/-280 m expansion with breathing room.
	return clampf(minf(rect.size.x,rect.size.y)/maxf(1.0,maxf(rect.size.x,rect.size.y))*256.0/640.0,MIN_ZOOM,1.0)

static func sample(x: int,z: int,seed_id: int,world: String,terrain: Dictionary,columns: Dictionary) -> float:
	var phase:=float(posmod(seed_id,104729))*.011
	if world!="overworld": phase+=2.7
	var land:=4.5+3.2*sin(float(x)*.044+phase)+3.1*cos(float(z)*.048-phase)
	land+=1.25*sin(float(x+z)*.081+phase)
	var starter:=6.0-Vector2(x,z).length()*.16+.55*sin(x*.17)*cos(z*.13)
	var h:=Island.expand(maxf(land-3.6,starter),x,z,world)
	if not terrain.is_empty(): h+=float(terrain.get("%s:%s"%[x,z],0))
	var at:=Vector2i(x,z)
	if columns.has(at):
		var column:Dictionary=columns[at]
		var base:=h
		h=-7.0
		for y in range(16,-8,-1):
			var a:float=column.get(y,base-float(y))
			var bb:float=column.get(y+1,base-float(y+1))
			if absf(a)<.0001: a=-.0001
			if absf(bb)<.0001: bb=-.0001
			if a>0.0 and bb<=0.0:
				h=float(y)+a/(a-bb)
				break
	return h

static func bake(job: Dictionary) -> Dictionary:
	var center:Vector2i=job.center
	var step:int=job.step
	var seed_id:int=job.seed
	var world:String=job.world
	var terrain:Dictionary=job.terrain
	var columns:Dictionary=job.columns
	var side:=side_for(step)
	var origin:=center-Vector2i.ONE*(int((side-1)/2)*step)
	var stride:=side+1
	var heights:=PackedFloat32Array()
	heights.resize(stride*stride)
	for z: int in range(stride):
		for x: int in range(stride):
			heights[z*stride+x]=sample(origin.x+x*step,origin.y+z*step,seed_id,world,terrain,columns)
	var image:=Image.create(side,side,false,Image.FORMAT_RGB8)
	var deep:=Color("#112f40")
	var shallow:=Color("#427d84")
	var low:=Color("#47705d")
	var high:=Color("#b4b395")
	var sand:=Color("#c9b28b")
	for z: int in range(side):
		for x: int in range(side):
			var i:=z*stride+x
			var h:float=heights[i]
			var grade:=clampf((h-heights[i+1]+h-heights[i+stride])*.17/float(step),-.22,.22)
			var col:=deep.lerp(shallow,clampf((h-SEA+4.0)/4.0,0.0,1.0))
			if h>=SEA:
				col=low.lerp(high,clampf((h-SEA)/12.0,0.0,1.0))
				if h<SEA+.5: col=sand
				elif step<=4 and fposmod(h,2.0)<.18: col=col.darkened(.19)
				col=col.lightened(grade) if grade>0.0 else col.darkened(-grade)
			image.set_pixel(x,z,col)
	return {"ticket":job.ticket,"center":center,"step":step,"side":side,"rgb":image.get_data()}
