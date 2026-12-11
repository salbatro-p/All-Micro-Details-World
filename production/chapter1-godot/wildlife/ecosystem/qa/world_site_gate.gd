extends SceneTree
## Native geographic coverage audit. Samples the real seed terrain and exact
## production candidate pool, including measured imported-model footprint.
## Does not instantiate full Chapter I scenery or certify physical encounters.
const State=preload("res://state.gd")
const Land=preload("res://frontier/world_landforms.gd")
const Hydro=preload("res://frontier/water_geography.gd")
const Deployment=preload("res://wildlife/ecosystem/world_deployment.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Hero=preload("res://wildlife/ecosystem/hero_visual.gd")
const Bounds=preload("res://fauna_atlas/creature_bounds.gd")
const Coastal=preload("res://physics/coastal_flow.gd")
const Height=preload("res://physics/height_mesh.gd")
var state:=State.new()
var coast:=Coastal.new()
var deployment:=Deployment.new()
var core:=Core.new()
var candidate_sites:Dictionary={}
var cells:Dictionary={}
var sizes:Dictionary={}
const SEED:=54321
func _initialize()->void:
	call_deferred("run")
func add_cell(x:float,z:float)->void:
	var cell:=Vector2i(floori(x/16.0),floori(z/16.0))
	cells[cell]=true
func ground(x:float,z:float)->float:
	return Height.sample_ground(state,x,z)
func collect_cells()->void:
	# A deterministic coarse lattice covers all 16 islands plus adjacent ocean.
	for s:Array in Land.SHAPES:
		for iz:int in range(-12,13):
			for ix:int in range(-12,13):
				add_cell(float(s[0])+float(s[2])*float(ix)/12.0,float(s[1])+float(s[3])*float(iz)/12.0)
	# Additional points near every traced shore, both sides of the coast,
	# plus deep water beyond the shelf. Never assume a bounding box is land.
	for poly:Array in Land.COASTS:
		for i:int in range(poly.size()):
			var a:=Vector2(float(poly[i][0]),float(poly[i][1]))
			var next:Array=poly[(i+1)%poly.size()]
			var bb:=Vector2(float(next[0]),float(next[1]))
			var normal:=Vector2(-(bb-a).y,(bb-a).x).normalized()
			for t:float in [.25,.5,.75]:
				var point:=a.lerp(bb,t)
				for offset:float in [-900.,-500.,-200.,-80.,-24.,24.,80.,200.,500.,900.]:
					var p:=point+normal*offset
					add_cell(p.x,p.y)
	# All freshwater cells and adjoining habitat banks, not only lake centers.
	for lake:Array in Hydro.LAKES:
		var center:=Vector2(float(lake[1]),float(lake[2]))
		var r:=ceili(float(lake[4])/16.0)
		for z:int in range(-r,r+1):
			for x:int in range(-r,r+1):
				add_cell(center.x+x*16.0,center.y+z*16.0)
	for z:int in range(-14500,14501,1500):
		for x:int in range(-14500,14501,1500):add_cell(x,z)

func load_size(id:String,row:Dictionary)->Vector3:
	var path:=Hero.asset_path(id,str(row.asset))
	if not ResourceLoader.exists(path,"PackedScene"):path=str(row.asset)
	var scene:=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if scene==null:return Vector3.ZERO
	var visual:=scene.instantiate() as Node3D
	if visual==null:return Vector3.ZERO
	var box:=Bounds.measure(visual)
	visual.free()
	return box.size

func fits(id:String,p:Vector3,wet:bool,size:Vector3)->bool:
	if not size.is_finite() or size.length()<=.00001 or size.length()>80.0:return false
	var d:Dictionary=core.definitions[id]
	if wet:
		var half_height:=maxf(clampf(minf(size.x,size.z)*.35,.035,8.0),size.y*.5)
		var depth:=Land.SEA-p.y
		if depth<half_height*2.0+.65:return false
		var room:=depth-half_height*2.0-.65
		var center_depth:=half_height+.30+minf(3.0,maxf(0.0,room*.22))
		var footprint:=clampf(maxf(size.x,size.z)*.45,.10,35.0)
		var water_type:=Hydro.water_type(p.x,p.z)
		for v:Vector2 in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
			var at:=Vector2(p.x,p.z)+v*footprint
			if Hydro.water_type(at.x,at.y)!=water_type or Land.SEA-ground(at.x,at.y)<center_depth+half_height+.15:return false
		return coast.contains(Vector3(p.x,Land.SEA-center_depth,p.z))
	for v:Vector2 in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
		if absf(ground(p.x+v.x,p.z+v.y)-p.y)>float(d.max_slope):return false
	if d.encounter_medium=="air":return true
	var footprint:=clampf(maxf(size.x,size.z)*.35,.25,12.0)
	for v:Vector2 in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
		var y:=ground(p.x+v.x*footprint,p.z+v.y*footprint)
		if y<=Land.SEA+.2 or absf(y-p.y)>float(d.max_slope)*footprint+.25:return false
	return true

func run()->void:
	state.start(SEED)
	coast.rebuild(state,false)
	collect_cells()
	var ids:Array=deployment.entries.keys()
	ids.sort()
	for id:String in ids:
		sizes[id]=load_size(id,deployment.entries[id])
	var matched:Dictionary={}
	var first:Dictionary={}
	var key_list:Array=cells.keys()
	key_list.sort()
	for cell:Vector2i in key_list:
		var at:=Vector2(cell*16)+Vector2(8,8)
		if at.length()<36.0:continue
		var y:=ground(at.x,at.y)
		var wet:=coast.contains(Vector3(at.x,Land.SEA-.15,at.y))
		if wet and Land.SEA-y<1.0:continue
		if not wet and y<=Land.SEA+.35:continue
		var candidates:=deployment.candidates(SEED,cell,wet,y)
		for id:String in candidates:
			if matched.has(id) and int(matched[id])>=3:continue
			if not fits(id,Vector3(at.x,y,at.y),wet,sizes[id]):continue
			matched[id]=int(matched.get(id,0))+1
			if not first.has(id):first[id]={"cell":[cell.x,cell.y],"position_m":[at.x,y,at.y],"depth_m":Land.SEA-y if wet else 0.0,"water_type":Hydro.water_type(at.x,at.y) if wet else "none"}
	var rows:Array[Dictionary]=[]
	var failed:=0
	for id:String in ids:
		var count:=int(matched.get(id,0))
		if count==0:failed+=1
		var size:Vector3=sizes[id]
		rows.append({"id":id,"medium":deployment.entries[id].medium,"sites_verified_up_to_3":count,"first_site":first.get(id,{}),"bounds_m":[size.x,size.y,size.z],"status":"PASS_GEOGRAPHY" if count>0 else "NO_VALID_SAMPLED_SITE"})
	var report:Dictionary={"scope":"actual seed terrain + candidate pool + model bounds; not full scenery physics or natural spawn proof","seed":SEED,"sampled_cells":cells.size(),"roster":ids.size(),"passed":ids.size()-failed,"failed":failed,"species":rows}
	var file:=FileAccess.open("res://qa-reports/world-sites.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t"))
	else:push_error("Cannot write world-sites.json")
	for row:Dictionary in rows:
		if row.status!="PASS_GEOGRAPHY":print("WORLD_SITE_MISSING ",row.id)
	print("WORLD_SITE_SUMMARY ",JSON.stringify({"sampled_cells":cells.size(),"roster":ids.size(),"passed":ids.size()-failed,"failed":failed}))
	quit(0 if failed==0 and ids.size()==256 and file!=null else 1)
