extends RefCounted
## CPU-only full tile. All inputs are immutable copies; no scene/state/RenderingServer access.
const SIDE:=129
const IMAGE_SIDE:=257
const STRIDE:=259
const SEA_LEVEL=preload("res://physics/ocean_motion.gd").SURFACE
const WorldLandforms=preload("res://frontier/world_landforms.gd")

static func bake(job:Dictionary)->Dictionary:
	var started:=Time.get_ticks_usec()
	var origin:Vector2i=job.origin
	var seed_value:int=job.seed
	var world:String=job.world
	var terrain:Dictionary=job.terrain
	var columns:Dictionary=job.columns
	var heights:=PackedFloat32Array()
	heights.resize(STRIDE*STRIDE)
	for z in range(STRIDE):
		for x in range(STRIDE):
			var wx:int=origin.x+x
			var wz:int=origin.y+z
			var h:=WorldLandforms.height(wx,wz,seed_value,world)
			if not terrain.is_empty():h+=float(terrain.get("%s:%s"%[wx,wz],0))
			var at:=Vector2i(wx,wz)
			if columns.has(at):
				var column:Dictionary=columns[at]
				var base:=h
				h=-7.
				for y in range(16,-8,-1):
					var a:float=column.get(y,base-float(y))
					var b:float=column.get(y+1,base-float(y+1))
					if absf(a)<.0001:a=-.0001
					if absf(b)<.0001:b=-.0001
					if a>0. and b<=0.:
						h=float(y)+a/(a-b)
						break
			heights[z*STRIDE+x]=h
	# Image is a private CPU resource; only its bytes leave the worker.
	var image:=Image.create(IMAGE_SIDE,IMAGE_SIDE,false,Image.FORMAT_RGB8)
	var walkable:=PackedByteArray()
	walkable.resize(SIDE*SIDE)
	var sea_deep:=Color("#112f40")
	var sea_shallow:=Color("#427d84")
	var land_low:=Color("#47705d")
	var land_high:=Color("#b4b395")
	var sand:=Color("#c9b28b")
	for z in range(IMAGE_SIDE):
		for x in range(IMAGE_SIDE):
			var idx:int=z*STRIDE+x
			var h:float=heights[idx]
			var grade:=clampf((h-heights[idx+1]+h-heights[idx+STRIDE])*.17,-.22,.22)
			var col:=sea_deep.lerp(sea_shallow,clampf((h-SEA_LEVEL+4.)/4.,0.,1.))
			if h>=SEA_LEVEL:
				col=land_low.lerp(land_high,clampf((h-SEA_LEVEL)/12.,0.,1.))
				if h<SEA_LEVEL+.50:col=sand
				elif fposmod(h,2.0)<.18:col=col.darkened(.19)
				col=col.lightened(grade) if grade>0. else col.darkened(-grade)
			image.set_pixel(x,z,col)
			if x%2==0 and z%2==0:
				var rx:float=heights[idx+2]
				var rz:float=heights[idx+STRIDE*2]
				walkable[(z>>1)*SIDE+(x>>1)]=1 if minf(h,minf(rx,rz))>=SEA_LEVEL+.25 and maxf(absf(h-rx),absf(h-rz))<1.25 else 0
	return {"ticket":job.ticket,"heights":heights,"rgb":image.get_data(),"walkable":walkable,"us":Time.get_ticks_usec()-started}
