extends RefCounted
const Vertical=preload("res://physics/vertical_terrain.gd")
const Geology=preload("res://geology/strata.gd")
## CPU-only multiscale atlas layer. Not a routing grid.
const SIDE:=257
const WIDE_SIDE:=513
const MIN_ZOOM:=0.00390625
const MAX_ZOOM:=8.0
const SEA=preload("res://physics/ocean_motion.gd").SURFACE
const WorldLandforms=preload("res://frontier/world_landforms.gd")

static func scale_for(rect: Rect2,zoom: float) -> float:
	return maxf(.0001,maxf(rect.size.x,rect.size.y)/256.0*clampf(zoom,MIN_ZOOM,MAX_ZOOM))

static func side_for(step: int) -> int:
	return WIDE_SIDE if step>=8 else SIDE

static func spacing_for(rect: Rect2,zoom: float) -> int:
	var needed:=maxf(rect.size.x,rect.size.y)/scale_for(rect,zoom)*1.35
	for step: int in [2,4,8,16,24,32,48,64,96,128,192]:
		if float((side_for(step)-1)*step)>=needed: return step
	return 192

static func fit_zoom(rect: Rect2) -> float:
	# Fit the enlarged starter with breathing room.
	return clampf(minf(rect.size.x,rect.size.y)/maxf(1.0,maxf(rect.size.x,rect.size.y))*256.0/(640.0*WorldLandforms.LINEAR_SCALE),MIN_ZOOM,1.0)

static func fit_archipelago_zoom(rect:Rect2)->float:
	var pixels_per_m:=minf(rect.size.x/WorldLandforms.OVERVIEW_EXTENT.x,rect.size.y/WorldLandforms.OVERVIEW_EXTENT.y)
	return clampf(pixels_per_m*256.0/maxf(1.0,maxf(rect.size.x,rect.size.y)),MIN_ZOOM,1.0)

static func sample(x: int,z: int,seed_id: int,world: String,terrain: Dictionary,columns: Dictionary,cave_data:Variant=null) -> float:
	var h:=WorldLandforms.height(x,z,seed_id,world)
	if not terrain.is_empty(): h+=float(terrain.get("%s:%s"%[x,z],0))
	var at:=Vector2i(x,z)
	var caves:Array[Dictionary]=Geology.cave_layout(seed_id,world) if cave_data==null else cave_data
	return Geology.column_surface(at,h,columns.get(at,{}),caves)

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
	var caves:=Geology.intersecting(Geology.cave_layout(seed_id,world),origin,(side+1)*step)
	var heights:=PackedFloat32Array()
	heights.resize(stride*stride)
	for z: int in range(stride):
		for x: int in range(stride):
			heights[z*stride+x]=sample(origin.x+x*step,origin.y+z*step,seed_id,world,terrain,columns,caves)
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
				col=low.lerp(high,clampf((h-SEA)/12.0,0.0,1.0)) if h<=13.5 else Vertical.relief_color(h)
				if h<SEA+.5: col=sand
				elif step<=4 and fposmod(h,2.0)<.18: col=col.darkened(.19)
				col=col.lightened(grade) if grade>0.0 else col.darkened(-grade)
			image.set_pixel(x,z,col)
	return {"ticket":job.ticket,"center":center,"step":step,"side":side,"rgb":image.get_data()}
