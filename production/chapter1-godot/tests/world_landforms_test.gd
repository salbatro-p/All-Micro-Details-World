extends SceneTree
const Land=preload("res://frontier/world_landforms.gd")
const State=preload("res://state.gd")
const Overview=preload("res://presentation/atlas_overview_worker.gd")
const Geology=preload("res://geology/strata.gd")
func _initialize()->void:
	var failures:Array[String]=[]
	for seed_id: int in [54321,100579,29764,8063,6262]:
		var state:=State.new()
		state.start(seed_id)
		var dry:=0
		var inner_wet:=0
		var mountain:=0
		var peak:=0.0
		var core_ok:=true
		for z: int in range(-700,701,4):
			for x: int in range(-700,701,4):
				var r:=Vector2(x,z).length()
				var h:=state.baseline(x,z,"overworld")
				if h>Land.SEA:dry+=16
				if h>=10.0:mountain+=16
				peak=maxf(peak,h)
				if r>=82.0 and r<=170.0 and h<=Land.SEA:inner_wet+=1
				if r<=64.0 and h!=Land.legacy(x,z,seed_id,"overworld"):core_ok=false
		if not core_ok or inner_wet!=0:failures.append("protected start or interior "+str(seed_id))
		if dry<750000 or dry>1100000 or mountain<40000 or peak<65.0 or peak>180.0:failures.append("starter geography "+str(seed_id))
		var sea_cells:=0
		var total:=0
		for z: int in range(-18318,18319,72):
			for x: int in range(-18318,18319,72):
				if state.baseline(x,z,"overworld")<=Land.SEA:sea_cells+=1
				total+=1
		var fraction:=float(sea_cells)/float(total)
		if fraction<.78 or fraction>.94:failures.append("ocean dominance "+str(seed_id))
		if Land.SHAPES.size()!=16 or Land.COASTS.size()!=15:failures.append("island count")
		if absf(Land.LINEAR_SCALE*Land.LINEAR_SCALE-5.0)>.00001:failures.append("area scale")
		# Measure each real dry mask at 36 m resolution, not its bounding rectangle.
		for id:int in range(1,16):
			var box:Array=Land.COAST_BOUNDS[id-1]
			var measured:=0
			for iz:int in range(floori(float(box[1]))-36,ceili(float(box[3]))+37,36):
				for ix:int in range(floori(float(box[0]))-36,ceili(float(box[2]))+37,36):
					if Land.island_height(ix,iz,seed_id,id)>Land.SEA:measured+=1296
			var target:=float(Land.COAST_AREAS_M2[id-1])
			if absf(float(measured)/target-1.0)>.08:failures.append("island area "+str(id)+" seed "+str(seed_id))
		for shape: Array in Land.SHAPES:
			if state.baseline(int(shape[0]),int(shape[1]),"overworld")<=Land.SEA:failures.append("missing island")
		for p: Vector2i in [Vector2i(14000,0),Vector2i(0,-14000),Vector2i(18318,18318)]:
			if state.baseline(p.x,p.y,"overworld")!=Land.DEEP:failures.append("open ocean")
		for p: Vector2i in [Vector2i(130,70),Vector2i(1120,-1320),Vector2i(4000,4000)]:
			if Overview.sample(p.x,p.y,seed_id,"overworld",{}, {})!=Geology.column_surface(p,state.baseline(p.x,p.y,"overworld"),{},state.caves()):failures.append("overview mismatch")
		print("WORLD_GEOGRAPHY ",JSON.stringify({"seed":seed_id,"starter_dry_m2":dry,"highland_m2":mountain,"peak_m":peak,"inner_wet_samples":inner_wet,"ocean_fraction":fraction}))
	print("WORLD_GEOGRAPHY failures=",failures)
	quit(0 if failures.is_empty() else 1)
