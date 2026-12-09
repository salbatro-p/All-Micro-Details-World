extends RefCounted
## CPU-only full tile. All inputs are immutable copies; no scene/state/RenderingServer access.
const SIDE:=129
const IMAGE_SIDE:=257
const STRIDE:=259
const SEA_LEVEL=preload("res://physics/ocean_motion.gd").SURFACE
const StarterIsland=preload("res://frontier/starter_island.gd")

static func bake(job:Dictionary)->Dictionary:
	var started:=Time.get_ticks_usec()
	var origin:Vector2i=job.origin
	var seed_value:int=job.seed
	var world:String=job.world
	var terrain:Dictionary=job.terrain
	var columns:Dictionary=job.columns
	var heights:=PackedFloat32Array()
	heights.resize(STRIDE*STRIDE)
	var phase:=float(posmod(seed_value,104729))*.011
	if world!="overworld":phase+=2.7
	# Preserve the canonical baseline expression and float32 grid storage.
	var sx:=PackedFloat64Array()
	var sz:=PackedFloat64Array()
	var ax:=PackedFloat64Array()
	var az:=PackedFloat64Array()
	var diag:=PackedFloat64Array()
	for i in range(STRIDE):
		var wx:int=origin.x+i
		var wz:int=origin.y+i
		sx.append(3.2*sin(float(wx)*.044+phase))
		sz.append(3.1*cos(float(wz)*.048-phase))
		ax.append(sin(wx*.17))
		az.append(cos(wz*.13))
	for i in range(STRIDE*2-1):
		diag.append(1.25*sin(float(origin.x+origin.y+i)*.081+phase))
	for z in range(STRIDE):
		for x in range(STRIDE):
			var wx:int=origin.x+x
			var wz:int=origin.y+z
			var land:float=4.5+sx[x]+sz[z]
			land+=diag[x+z]
			var starter:=6.0-Vector2(wx,wz).length()*.16+.55*ax[x]*az[z]
			var h:=StarterIsland.expand(maxf(land-3.6,starter),wx,wz,world)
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
