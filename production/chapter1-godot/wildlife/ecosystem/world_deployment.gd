extends RefCounted
## Owner-authorized Chapter I candidate deployment, independent of scientific/AAA review.
const PATH="res://wildlife/ecosystem/world_deployment.json"
const Land=preload("res://frontier/world_landforms.gd")
const Regions=preload("res://frontier/island_regions.gd")
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
const COUNT:=256
const PALEO_ISLANDS=[12,13,15]
const ZONES=[["woodland","grassland","coast","soil"],["grassland","savanna","soil"],["woodland","grassland","soil"],["mountain","woodland","tundra","polar"],["rainforest","woodland","wetland","river","soil"],["savanna","grassland","desert"],["mountain","woodland","tundra","polar"],["coast","grassland","wetland"],["desert","savanna"],["rainforest","wetland","river","soil"],["woodland","mountain","coast","soil"],["woodland","grassland","coast"],["mountain","tundra","polar","paleo_reserve"],["rainforest","woodland","wetland","river","soil","paleo_reserve"],["grassland","savanna","desert"],["woodland","mountain","grassland","paleo_reserve"]]
var entries:Dictionary={}
var pools:Dictionary={}
func _init()->void:
	var doc:Variant=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not doc is Dictionary:return
	for row:Dictionary in doc.get("species",[]):
		var id:=str(row.id)
		if not row.enabled or not Roster.allows(id) or entries.has(id):continue
		entries[id]=row
		for island in row.islands:
			var key:="%d:%s:%s"%[int(island),str(row.medium),"paleo" if row.paleo else "living"]
			if not pools.has(key):pools[key]=[]
			pools[key].append(id)
	for key in pools:pools[key].sort()

static func closest_island(x:float,z:float)->int:
	var best:=INF
	var id:=0
	for i:int in range(Land.SHAPES.size()):
		var s:Array=Land.SHAPES[i]
		var dx:=x-float(s[0])
		var dz:=z-float(s[1])
		var distance:=maxf(0.0,sqrt(dx*dx+dz*dz)-minf(float(s[2]),float(s[3])))
		if distance<best:
			best=distance
			id=i
	return id

# Candidate pools may include species that fail physical site checks.
# No freshwater body is certified by the current ocean system.
func candidates(seed_id:int,cell:Vector2i,wet:bool,height:float)->Array[String]:
	var x:float=(float(cell.x)+.5)*16.0
	var z:float=(float(cell.y)+.5)*16.0
	var island:=closest_island(x,z) if wet else Regions.island_at(x,z,seed_id)
	if island<0:return []
	var hash_value:=posmod(hash("world-fauna:%d:%d:%d"%[seed_id,cell.x,cell.y]),1000000)
	if hash_value%100<28:return []
	var paleo:=island in PALEO_ISLANDS and posmod(floori(float(hash_value)/100.0),100)<58
	var label:="paleo" if paleo else "living"
	var result:Array[String]=[]
	var habitat:Array=ZONES[island]
	if not wet:
		if height>110.0:habitat=["mountain","tundra","polar"]
		elif height<3.0:habitat=["coast","grassland","wetland","river"]
		else:
			habitat=habitat.duplicate()
			# River/wetland animals require actual lowland terrain; avoid mountaintops.
			if height>18.0:
				habitat.erase("river")
				habitat.erase("wetland")
	for medium:String in (["water"] if wet else ["land","air"]):
		for id:String in pools.get("%d:%s:%s"%[island,medium,label],[]):
			var row:Dictionary=entries[id]
			if wet:
				if row.water_type!="marine":continue
			elif not paleo:
				var match_found:=false
				for h in row.habitats:
					if h in habitat:
						match_found=true
						break
				if not match_found:continue
			result.append(id)
	result.sort()
	if result.is_empty():return result
	var offset:=posmod(floori(float(hash_value)/100.0),result.size())
	var rotated:Array[String]=[]
	for i:int in range(result.size()):rotated.append(result[(i+offset)%result.size()])
	return rotated
