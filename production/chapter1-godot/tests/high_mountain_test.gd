extends SceneTree
const State=preload("res://state.gd")
const Land=preload("res://frontier/world_landforms.gd")
const Vertical=preload("res://physics/vertical_terrain.gd")
const Volume=preload("res://volume.gd")
const Overview=preload("res://presentation/atlas_overview_worker.gd")
const Worker=preload("res://presentation/atlas_tile_worker.gd")
func _initialize()->void:
	var failures:Array[String]=[]
	var state:=State.new()
	state.start(54321)
	var peaks:Array[float]=[]
	var summit:=Vector2i.ZERO
	for id:int in range(Land.SHAPES.size()):
		var shape:Array=Land.SHAPES[id]
		var radius:=ceili(float(shape[2])*1.3)
		var peak:=0.0
		for z:int in range(int(shape[1])-radius,int(shape[1])+radius+1,8):
			for x:int in range(int(shape[0])-radius,int(shape[0])+radius+1,8):
				var h:=state.baseline(x,z,"overworld")
				if h>peak:
					peak=h
					if id==3:summit=Vector2i(x,z)
		peaks.append(peak)
		if peak<(65.0 if id==0 else 150.0) or peak>=Vertical.MAX_Y-4:failures.append("peak "+str(id))
	if state.baseline(0,0,"overworld")!=Land.legacy(0,0,54321,"overworld"):failures.append("opening")
	var y:=floori(state.height(summit.x,summit.y,"overworld"))
	state.world().buildings.axe=true
	var at:=Vector3i(summit.x,y,summit.y)
	var n:=state.carve(at,false)
	if n<=0:failures.append("high altitude excavation")
	var start:=Vector2i(floori(summit.x/16.0),floori(summit.y/16.0))*16
	var bands:=Volume.slab_ranges(state,start,16)
	for band:Vector2i in bands:
		if band.y-band.x>24:failures.append("unbounded slab")
	var mesh:=Volume.mesh_for(state,start,16)
	if mesh.get_surface_count()==0 or mesh.get_aabb().end.y<y-5:failures.append("clipped high terrain")
	var column:Dictionary={}
	for key:String in state.world().volume:
		var part:=key.split(":")
		if int(part[0])==summit.x and int(part[2])==summit.y:column[int(part[1])]=state.world().volume[key]
	var base:=state.height(summit.x,summit.y,"overworld")
	var surface:=Vertical.surface(base,column)
	if surface>=base or surface<base-5.0:failures.append("high altitude edited surface")
	var columns:Dictionary={summit:column}
	if Overview.sample(summit.x,summit.y,state.seed_value,state.occupied,{},columns)!=surface:failures.append("regional edit")
	var restored:=State.new()
	if not restored.restore(JSON.parse_string(JSON.stringify(state.snapshot()))):failures.append("high altitude save roundtrip")
	if state.carve(at,true)!=n:failures.append("high altitude backfill")
	print("HIGH_MOUNTAIN ",JSON.stringify({"peaks_m":peaks,"slabs":bands.size(),"carved":n,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
