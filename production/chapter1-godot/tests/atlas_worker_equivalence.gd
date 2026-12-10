extends SceneTree
# Supplementary numerical fixture only. Does not replace the original 60-frame smoke.
const State=preload("res://state.gd")
const Worker=preload("res://presentation/atlas_tile_worker.gd")
const SEA=preload("res://physics/ocean_motion.gd").SURFACE
const Vertical=preload("res://physics/vertical_terrain.gd")
const Geology=preload("res://geology/strata.gd")

func _initialize()->void:
	call_deferred("run")

func run()->void:
	var mismatches:=0
	var max_error:=0.
	for seed_value:int in [8063,1,99999]:
		var state:=State.new()
		state.start(seed_value)
		for fixture:int in [0,1]:
			var columns:Dictionary={}
			if fixture==1:
				state.world().terrain["9:-9"]=-1.25
				for y in range(2,7):
					state.world().volume["9:%d:-9"%y]=-.75
					if not columns.has(Vector2i(9,-9)):columns[Vector2i(9,-9)]={}
					columns[Vector2i(9,-9)][y]=-.75
			var origin:=Vector2i(-128,-128)
			var result:Dictionary=Worker.bake({"ticket":1,"origin":origin,"seed":seed_value,"world":state.occupied,"terrain":state.world().terrain.duplicate(true),"columns":columns})
			var actual:PackedFloat32Array=result.heights
			var expected:=PackedFloat32Array()
			expected.resize(259*259)
			for z in range(259):
				for x in range(259):
					var wx:=origin.x+x
					var wz:=origin.y+z
					var h:float=state.height(wx,wz,state.occupied)
					if columns.has(Vector2i(wx,wz)) or Geology.affects_surface(Vector2i(wx,wz),h,state.caves()):
						var base:=h
						h=-7.
						for y in range(maxi(16,ceili(base)),-8,-1):
							var a:float=state.volume_value(Vector3i(wx,y,wz),base)
							var b:float=state.volume_value(Vector3i(wx,y+1,wz),base)
							if absf(a)<.0001:a=-.0001
							if absf(b)<.0001:b=-.0001
							if a>0. and b<=0.:
								h=float(y)+a/(a-b)
								break
					expected[z*259+x]=h
					max_error=maxf(max_error,absf(actual[z*259+x]-expected[z*259+x]))
					if actual[z*259+x]!=expected[z*259+x]:mismatches+=1
			var image:=Image.create(257,257,false,Image.FORMAT_RGB8)
			var expected_mask:=PackedByteArray()
			expected_mask.resize(129*129)
			for z in range(257):
				for x in range(257):
					var idx:=z*259+x
					var h:=expected[idx]
					var grade:=clampf((h-expected[idx+1]+h-expected[idx+259])*.17,-.22,.22)
					var col:=Color("#112f40").lerp(Color("#427d84"),clampf((h-SEA+4.)/4.,0.,1.))
					if h>=SEA:
						col=Color("#47705d").lerp(Color("#b4b395"),clampf((h-SEA)/12.,0.,1.)) if h<=13.5 else Vertical.relief_color(h)
						if h<SEA+.50:col=Color("#c9b28b")
						elif fposmod(h,2.0)<.18:col=col.darkened(.19)
						col=col.lightened(grade) if grade>0. else col.darkened(-grade)
					image.set_pixel(x,z,col)
					if x%2==0 and z%2==0:
						var rx:=expected[idx+2]
						var rz:=expected[idx+518]
						expected_mask[(z>>1)*129+(x>>1)]=1 if minf(h,minf(rx,rz))>=SEA+.25 and maxf(absf(h-rx),absf(h-rz))<1.25 else 0
			if image.get_data()!=result.rgb:mismatches+=1
			if expected_mask!=result.walkable:mismatches+=1
			print("WH_WORKER_EQ ",JSON.stringify({"seed":seed_value,"fixture":fixture,"mismatches":mismatches,"max_height_error":max_error,"worker_cpu_us":result.us}))
	quit(0 if mismatches==0 else 1)
