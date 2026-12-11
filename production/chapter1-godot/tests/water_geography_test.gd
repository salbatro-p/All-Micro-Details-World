extends SceneTree
const Land=preload("res://frontier/world_landforms.gd")
const Hydro=preload("res://frontier/water_geography.gd")
const State=preload("res://state.gd")
const Coastal=preload("res://physics/coastal_flow.gd")
const Deployment=preload("res://wildlife/ecosystem/world_deployment.gd")
const Volume=preload("res://volume.gd")
var errors:Array[String]=[]
func check(ok:bool,label:String)->void:
	if not ok:errors.append(label)
func _initialize()->void:
	var deploy:=Deployment.new()
	var all_fresh:Dictionary={}
	for seed_id:int in [54321,100579,29764,8063,6262]:
		var state:=State.new()
		state.start(seed_id)
		var coast:=Coastal.new()
		coast.rebuild(state,false)
		for row:Array in Hydro.LAKES:
			var center:=Vector2i(int(row[1]),int(row[2]))
			var h:=state.baseline(center.x,center.y,"overworld")
			check(h< -5.0,"lake depth")
			check(coast.contains(Vector3(center.x,-1.0,center.y)),"lake water")
			check(Hydro.water_type(center.x,center.y)=="fresh","fresh tag")
			for n:int in range(48):
				var angle:=float(n)*TAU/48.0
				var p:=center+Vector2i((Vector2(cos(angle),sin(angle))*(float(row[3])+20.0)).round())
				check(state.baseline(p.x,p.y,"overworld")>Land.SEA+.5,"contained bank")
			for dz:int in range(-3,4):
				for dx:int in range(-3,4):
					var cell:=Vector2i(floori(center.x/16.0)+dx,floori(center.y/16.0)+dz)
					var at:=cell*16+Vector2i(8,8)
					var y:=state.baseline(at.x,at.y,"overworld")
					if y>=Land.SEA-1.0 or Hydro.water_type(at.x,at.y)!="fresh":continue
					for id:String in deploy.candidates(seed_id,cell,true,y):
						check(deploy.entries[id].water_type=="fresh","no marine in lake")
						all_fresh[id]=true
		check(state.baseline(14000,0,"overworld")< -100.0,"deep ocean")
		check(state.baseline(0,0,"overworld")==Land.legacy(0,0,seed_id,"overworld"),"opening unchanged")
		check(coast.contains(Vector3(14000,-40,0)),"deep water probe")
		var bands:=Volume.slab_ranges(state,Vector2i(14000,0),16)
		for band:Vector2i in bands:check(band.y-band.x<=24,"bounded deep slab")
	check(all_fresh.size()==12,"all freshwater species in candidate pools")
	print("WATER_GEOGRAPHY fresh=",all_fresh.size()," errors=",errors)
	quit(0 if errors.is_empty() else 1)
