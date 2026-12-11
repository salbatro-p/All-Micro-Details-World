extends RefCounted
## Stable IDs and integer earned ticks. Quantities in this edition are game units.
const Dependency = preload("res://dependency.gd")
const Industry = preload("res://industry.gd")
const FieldLedger = preload("res://expedition/survey_ledger.gd")
const TrackLedger = preload("res://wildlife/track_ledger.gd")
const Works = preload("res://settlement/works_ledger.gd")
const P08=preload("res://construction/p08_network.gd")
const Build = preload("res://construction/build_ledger.gd")
const FloraFarm = preload("res://flora/farm.gd")
const WorldLandforms=preload("res://frontier/world_landforms.gd")
const Vertical=preload("res://physics/vertical_terrain.gd")
const Geology=preload("res://geology/strata.gd")
var cave_cache_key:=""
var cave_cache:Array[Dictionary]=[]
var last_excavation:Dictionary={}
const BUILD := 6
var flora := FloraFarm.new()
const MAX_SAFE_TICK := 1000000000
const MAX_COORD := 1000000
const ITEMS := ["wood", "stone", "fiber", "quartz", "berries", "water", "glass", "ceramic"]
const RECIPES := {
	"axe": {"wood": 2, "stone": 2, "fiber": 1},
	"camp": {"wood": 3, "stone": 2},
	"bench": {"wood": 4, "stone": 2},
	"hammer": {"wood": 2, "stone": 2},
	"lens": {"quartz": 2, "wood": 2},
	"beacon": {"wood": 8, "stone": 5, "glass": 1},
	"kiln": {"stone": 6, "wood": 4},
}
var seed_value := 1
var tick := 0
var occupied := "overworld"
var bag: Dictionary = {}
var knowledge: Dictionary = {}
var worlds: Dictionary = {}
var food := 100
var water := 100
var health := 100
var breath := 100.0
var intro_complete := false

func start(seed_id: int) -> void:
	seed_value = seed_id
	tick = 0
	occupied = "overworld"
	bag = {}
	knowledge = {}
	worlds = {"overworld": new_world(0)}
	food = 100
	water = 100
	health = 100
	breath = 100.0
	intro_complete = false

func new_world(at_tick: int) -> Dictionary:
	return {"cursor": at_tick, "removed": {}, "terrain": {}, "volume": {}, "buildings": {},
		"factory": Industry.new_state(at_tick),
		"farm": {"water": 0, "seeds": 0, "harvest": 0},
		"position": [0.0, 0.0, 0.0], "physics": {}}

func world() -> Dictionary:
	return worlds[occupied]

func coord_id(x: int, z: int) -> String:
	return "%s:%s" % [x, z]

func baseline(x: int, z: int, which: String) -> float:
	return WorldLandforms.height(x,z,seed_value,which)

func height(x: int, z: int, which: String) -> float:
	var w: Dictionary = worlds.get(which, {})
	var edits: Dictionary=w.get("terrain",{})
	var unedited:=baseline(x,z,which)
	if edits.is_empty():
		return unedited+0.0
	return unedited+float(edits.get(coord_id(x,z),0))

func pack_items() -> Array:
	var ids: Array=ITEMS.duplicate()
	var extra: Array=[]
	for item: String in bag:
		if (flora.item_valid(item) or (item in Geology.RAW and item not in ITEMS)) and count(item)>0:
			extra.append(item)
	extra.sort()
	ids.append_array(extra)
	return ids

func count(item: String) -> int:
	return int(bag.get(item, 0))

func add(item: String, quantity: int) -> void:
	if item in ITEMS or item in Geology.RAW or flora.item_valid(item):
		var previous:=count(item)
		bag[item] = maxi(0, previous + quantity)
		# Record real acquisition only. Remember existing stock when first spent
		# after upgrading an older save; never infer historical mastery.
		if (quantity>0 or previous>0) and worlds.has(occupied):
			var seen:Dictionary=world().get("discovery_acquired",{})
			if not seen.has(item):
				seen[item]=true
				world().discovery_acquired=seen

func has_acquired(item:String)->bool:
	if count(item)>0:return true
	for record:Dictionary in worlds.values():
		if record.get("discovery_acquired",{}).get(item,false):return true
	return false

func has_built_recipe(id:String)->bool:
	for record:Dictionary in worlds.values():
		if record.get("buildings",{}).get(id,false):return true
	return false

func spend(cost: Dictionary) -> bool:
	for item in cost:
		if count(item) < int(cost[item]):
			return false
	for item in cost:
		add(item, -int(cost[item]))
	return true

func collect(key: String, item: String, amount: int) -> bool:
	if item not in ITEMS or amount <= 0 or amount > 50 or key.length() > 96:
		return false
	if world().removed.has(key) and tick < int(world().removed[key]):
		return false
	var finite := item in ["stone", "quartz"]
	world().removed[key] = MAX_SAFE_TICK + 1 if finite else tick + 160
	add(item, amount)
	if item == "quartz":
		knowledge.quartz_observed = true
	return true

func craft_status(key: String) -> String:
	if not RECIPES.has(key):
		return "Unknown recipe."
	if world().buildings.has(key):
		return "Already built."
	var completed: Dictionary = world().buildings.duplicate()
	completed.sample_quartz = knowledge.get("quartz_observed",false)
	completed.optics = knowledge.get("optics_tested",false)
	if not Dependency.satisfied(key,Dependency.GRAPH,completed):
		var names := {"bench":"workbench","sample_quartz":"quartz sample","optics":"optics experiment"}
		var alternatives := PackedStringArray()
		for group in Dependency.GRAPH[key]:
			var need := PackedStringArray()
			for id in group:
				if not completed.get(id,false):
					need.append(names.get(id,id))
			if not need.is_empty():
				alternatives.append(", ".join(need))
		return "First complete: %s." % " or ".join(alternatives)
	var shortages := PackedStringArray()
	for item in RECIPES[key]:
		var gap: int = int(RECIPES[key][item])-count(item)
		if gap>0:
			shortages.append("%d %s" % [gap,item])
	return "" if shortages.is_empty() else "Need %s." % ", ".join(shortages)

func craft(key: String) -> bool:
	if not craft_status(key).is_empty() or not spend(RECIPES[key]):
		return false
	world().buildings[key] = true
	return true

func experiment_optics() -> bool:
	if not world().buildings.has("lens") or knowledge.get("optics_tested", false):
		return false
	if not spend({"quartz": 1}):
		return false
	knowledge.optics_tested = true
	add("glass", 1)
	return true

func edit(x: int, z: int, fill: bool) -> bool:
	if absi(x) > MAX_COORD or absi(z) > MAX_COORD:
		return false
	if Vector2(x, z).length() < 7.0 or Vector2(x - 18, z - 10).length() < 5.0:
		return false
	if not world().buildings.has("axe"):
		return false
	var w := world()
	for ox in range(-1, 2):
		for oz in range(-1, 2):
			var px := x + ox
			var pz := z + oz
			if Vector2(px, pz).length() < 7.0 or Vector2(px - 18, pz - 10).length() < 5.0 or terrain_build_protected(Vector2(px,pz)):
				return false
			var k := coord_id(px, pz)
			var d := (1.0 if ox == 0 and oz == 0 else 0.5) * (1 if fill else -1)
			if absf(float(w.terrain.get(k, 0)) + d) > 4 or w.terrain.size() >= 8192:
				return false
	if fill and not spend({"stone": 1}):
		return false
	for ox in range(-1, 2):
		for oz in range(-1, 2):
			var k := coord_id(x + ox, z + oz)
			var d := (1.0 if ox == 0 and oz == 0 else 0.5) * (1 if fill else -1)
			var new_value := float(w.terrain.get(k, 0)) + d
			if is_zero_approx(new_value):
				w.terrain.erase(k)
			else:
				w.terrain[k] = new_value
	if not fill:
		add("stone", 1)
	return true

func voxel_id(p: Vector3i) -> String:
	return "%d:%d:%d" % [p.x,p.y,p.z]

func caves()->Array[Dictionary]:
	var key:="%s:%s"%[seed_value,occupied]
	if key!=cave_cache_key:
		cave_cache=Geology.cave_layout(seed_value,occupied)
		cave_cache_key=key
	return cave_cache

func cave_bands(start:Vector2i,width:int)->Array[Dictionary]:
	return Geology.intersecting(caves(),start,width)

func cave_column(at:Vector2i)->bool:
	for cave:Dictionary in caves():
		var bounds:Rect2=cave.rect
		if bounds.has_point(Vector2(at)):return true
	return false

func geology_at(p:Vector3i)->Dictionary:
	return Geology.sample(p,baseline(p.x,p.z,occupied),seed_value,occupied)

func volume_value(p: Vector3i, surface: float) -> float:
	var base:=Geology.density(p,surface-float(p.y),caves())
	return float(world().volume.get(voxel_id(p),base))

func volume_chunks() -> Dictionary:
	var ids := {}
	for cave:Dictionary in caves():
		var bounds:Rect2=cave.rect
		var lo:=Vector2i((bounds.position/16.0).floor())-Vector2i.ONE
		var hi:=Vector2i((bounds.end/16.0).floor())+Vector2i.ONE
		for z:int in range(lo.y,hi.y+1):
			for x:int in range(lo.x,hi.x+1):
				var origin:=Vector2i(x,z)*16
				if bounds.intersects(Rect2(Vector2(origin)-Vector2.ONE,Vector2.ONE*18.0),true):ids[Vector2i(x,z)]=true
	for key in world().volume:
		var parts: PackedStringArray = key.split(":")
		var x := int(parts[0])
		var z := int(parts[2])
		mark_voxel_chunks(ids,x,z)
	return ids

static func mark_voxel_chunks(target: Dictionary,x: int,z: int) -> void:
	for vx in [x-1,x]:
		for vz in [z-1,z]:
			target[Vector2i(floori(float(vx)/16),floori(float(vz)/16))]=true

func survey_protected(at: Vector2) -> bool:
	return occupied=="overworld" and (FieldLedger.protected_foot(at,world().get("field_survey",{}).get("line",false)) or Works.supports(at))

func terrain_build_protected(at: Vector2) -> bool:
	return survey_protected(at) or Build.protected_ground(world().get("construction",{}),at)

func carve(center: Vector3i,fill: bool,changed_chunks: Variant=null) -> int:
	last_excavation={}
	if changed_chunks is Dictionary:
		changed_chunks.clear()
	if not world().buildings.has("axe") or center.y < 0 or center.y > Vertical.MAX_BRUSH_CENTER:
		return 0
	if absi(center.x) >= MAX_COORD-3 or absi(center.z) >= MAX_COORD-3:
		return 0
	var edits: Dictionary = world().volume
	var receipts:Dictionary=world().get("geology_receipts",{})
	var changes := {}
	var yields:Dictionary={}
	var costs:Dictionary={}
	var needs_hammer:=false
	for z in range(-2,3):
		for y in range(-2,3):
			for x in range(-2,3):
				var delta := Vector3i(x,y,z)
				if delta.length_squared() > 4:
					continue
				var p := center + delta
				if Vector2(p.x,p.z).length() < 7.0 or Vector2(p.x-18,p.z-10).length() < 5.0 or terrain_build_protected(Vector2(p.x,p.z)):
					return 0
				var key := voxel_id(p)
				var surface := height(p.x,p.z,occupied)
				if fill and edits.has(key):
					changes[key] = true
					var material:String=str(receipts.get(key,"stone"))
					costs[material]=int(costs.get(material,0))+1
				elif not fill and volume_value(p,surface) > 0.0:
					var ore:String=Geology.sample(p,baseline(p.x,p.z,occupied),seed_value,occupied).ore
					if not ore.is_empty() and not world().buildings.has("hammer"):
						needs_hammer=true
						continue
					var material:String="stone" if ore.is_empty() else ore
					changes[key] = {"density":-maxf(0.18,2.2-delta.length()),"material":material}
					yields[material]=int(yields.get(material,0))+1
	if changes.is_empty() or (not fill and edits.size()+changes.size()>8192):
		if needs_hammer:last_excavation={"needs_hammer":true}
		return 0
	if fill and not spend(costs):
		last_excavation={"costs":costs}
		return 0
	for key in changes:
		if fill:
			edits.erase(key)
			receipts.erase(key)
		else:
			var record:Dictionary=changes[key]
			edits[key]=record.density
			if record.material!="stone":receipts[key]=record.material
		if changed_chunks is Dictionary:
			var parts: PackedStringArray=key.split(":")
			mark_voxel_chunks(changed_chunks,int(parts[0]),int(parts[2]))
	if receipts.is_empty():world().erase("geology_receipts")
	else:world().geology_receipts=receipts
	if not fill:
		for item:String in yields:
			add(item,int(yields[item]))
			if item=="quartz":knowledge.quartz_observed=true
	last_excavation={"yields":yields,"costs":costs,"needs_hammer":needs_hammer}
	return changes.size()

func plant() -> bool:
	if not world().buildings.has("camp") or not spend({"berries": 1, "water": 1}):
		return false
	world().farm.seeds += 1
	world().farm.water += 1
	return true

func industry_action(action: String) -> bool:
	if not world().buildings.has("kiln"):
		return false
	var f: Dictionary = world().factory
	match action:
		"feed":
			var quantity := mini(5,count("stone"))
			if quantity <= 0 or f.ore + quantity > Industry.MAX_STOCK:
				return false
			add("stone",-quantity)
			f.ore += quantity
		"charge":
			if f.energy > Industry.MAX_STOCK - 15 or not spend({"wood":1}):
				return false
			f.energy += 15
		"authorize":
			f.enabled = not f.enabled
		"unload":
			if f.ready <= 0:
				return false
			add("ceramic",int(f.ready))
			f.ready = 0
		"repair":
			if f.wear <= 0 or not spend({"stone":2}):
				return false
			f.wear = 0
		_:
			return false
	return true

func advance(steps: int) -> void:
	var next_tick := mini(tick + clampi(steps, 0, 3600), MAX_SAFE_TICK)
	var elapsed := next_tick - tick
	if elapsed == 0:
		return
	# Damage begins at the first exhausted tick, not at the start of a batch.
	# Preserve the existing rates and the ordering of an individual earned tick.
	var food_empty_tick: int = tick + 1 if food == 0 else (tick / 35 + food) * 35
	var water_empty_tick: int = tick + 1 if water == 0 else (tick / 24 + water) * 24
	var first_empty_tick := mini(food_empty_tick, water_empty_tick)
	food = maxi(0, food - (next_tick / 35 - tick / 35))
	water = maxi(0, water - (next_tick / 24 - tick / 24))
	if first_empty_tick <= next_tick:
		health = maxi(0, health - (next_tick / 12 - (first_empty_tick - 1) / 12))
	for key in worlds:
		var entry: Dictionary = worlds[key]
		var farm: Dictionary = entry.farm
		var growth: int = mini(next_tick / 20 - int(entry.cursor) / 20, mini(int(farm.seeds), int(farm.water)))
		farm.seeds -= growth
		farm.water -= growth
		farm.harvest += growth * 2
		flora.advance(entry,elapsed)
		Industry.advance(entry.factory,next_tick)
		if key=="overworld":Build.wear(entry,int(entry.cursor),next_tick)
		if key=="overworld" and entry.has("p08"):P08.advance(entry.p08,next_tick)
		if key=="overworld" and entry.has("island_works"):
			Works.advance(entry.island_works,next_tick,entry.get("field_survey",{}))
		entry.cursor = next_tick
	tick = next_tick

func cross() -> bool:
	if occupied == "overworld":
		if not world().buildings.has("beacon"):
			return false
		if not worlds.has("far_shore"):
			worlds.far_shore = new_world(tick)
		occupied = "far_shore"
	else:
		occupied = "overworld"
	return true

func snapshot() -> Dictionary:
	return {"version": BUILD, "seed": seed_value, "tick": tick, "occupied": occupied,
		"bag": bag.duplicate(true), "knowledge": knowledge.duplicate(true),
		"worlds": worlds.duplicate(true), "food": food, "water": water, "health": health,"breath":breath,"intro_complete":intro_complete}

func natural(v: Variant, maximum: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and v >= 0 and v <= maximum

func restore(d: Variant) -> bool:
	if not d is Dictionary or not natural(d.get("version"),BUILD) or int(d.version) < 1 or not natural(d.get("seed"), 2147483647) or not natural(d.get("tick"), MAX_SAFE_TICK):
		return false
	if int(d.version) >= 4 and not d.get("intro_complete") is bool:
		return false
	if not d.get("bag") is Dictionary or not d.get("knowledge") is Dictionary or not d.get("worlds") is Dictionary:
		return false
	for item in d.bag:
		if (item not in ITEMS and item not in Geology.RAW and not flora.item_valid(item)) or not natural(d.bag[item], 1000000):
			return false
	for key in d.knowledge:
		if key not in ["quartz_observed", "optics_tested"] or d.knowledge[key] != true:
			return false
	for stat in ["food", "water", "health"]:
		if not natural(d.get(stat), 100):
			return false
	if not d.worlds.has("overworld") or not d.worlds.has(d.get("occupied")):
		return false
	for key in d.worlds:
		if key not in ["overworld", "far_shore"]:
			return false
		var w: Variant = d.worlds[key]
		if not w is Dictionary or w.get("cursor") != d.tick:
			return false
		if w.has("botany") and (key!="overworld" or not flora.valid(w.botany)):
			return false
		if w.has("animal_tracks") and (key!="overworld" or not TrackLedger.valid(w.animal_tracks)):
			return false
		if w.has("field_survey") and (key!="overworld" or not FieldLedger.valid(w.field_survey,int(d.tick))):
			return false
		for field in ["removed", "terrain", "buildings", "farm"]:
			if not w.get(field) is Dictionary:
				return false
		if w.get("field_survey",{}).has("calibration") and not w.buildings.has("bench"):
			return false
		if w.has("construction") and (key!="overworld" or not w.buildings.has("bench") or not Build.valid(w.construction)):
			return false
		if w.has("p08_condition") and (key!="overworld" or not Build.condition_valid(w.p08_condition,w.get("construction",{}))):return false
		if w.has("p08") and (key!="overworld" or not P08.valid(w.p08,w.get("construction",{}),int(d.tick))):return false
		if not w.has("p08"):
			for piece:Dictionary in w.get("construction",{}).values():
				if P08.is_station(str(piece.kind)):return false
		if w.has("island_works") and (key!="overworld" or not Works.valid(w.island_works,int(d.tick)) or (w.island_works.filed and not w.get("buildings",{}).has("beacon")) or (w.island_works.intake and not w.get("field_survey",{}).get("returned",false))):
			return false
		if w.removed.size() > 100000 or w.terrain.size() > 8192:
			return false
		var volume: Variant = w.get("volume",{})
		if not volume is Dictionary or volume.size() > 8192:
			return false
		for key_id in volume:
			if not key_id is String or key_id.length() > 32:
				return false
			var parts: PackedStringArray = key_id.split(":")
			if parts.size() != 3 or not parts[0].is_valid_int() or not parts[1].is_valid_int() or not parts[2].is_valid_int():
				return false
			if voxel_id(Vector3i(int(parts[0]),int(parts[1]),int(parts[2]))) != key_id or absi(int(parts[0])) > MAX_COORD or absi(int(parts[2])) > MAX_COORD or int(parts[1]) < -2 or int(parts[1]) > Vertical.MAX_BRUSH_CENTER+2:
				return false
			var density: Variant = volume[key_id]
			if not (density is float or density is int) or not is_finite(float(density)) or density >= 0.0 or density < -3.0:
				return false
		var receipts:Variant=w.get("geology_receipts",{})
		if not receipts is Dictionary or receipts.size()>volume.size():return false
		for key_id in receipts:
			if not volume.has(key_id) or receipts[key_id] not in Geology.RAW:return false
		for v in w.terrain.values():
			if not (v is int or v is float) or not is_finite(float(v)) or absf(float(v)) > 4:
				return false
		for v in w.removed.values():
			if not natural(v, MAX_SAFE_TICK + 160):
				return false
		if w.buildings.has("hammer") and not w.buildings.has("bench"):
			return false
		for id in w.buildings:
			if not RECIPES.has(id) or w.buildings[id] != true:
				return false
		var factory: Variant = w.get("factory",Industry.new_state(int(d.tick)))
		if not factory is Dictionary or factory.get("reference_tick") != d.tick or not factory.get("enabled") is bool:
			return false
		for field in ["ore","energy","ready","wear"]:
			var cap := 100 if field in ["ready","wear"] else Industry.MAX_STOCK
			if not natural(factory.get(field),cap):
				return false
		if not w.buildings.has("kiln") and (factory.ore != 0 or factory.energy != 0 or factory.ready != 0 or factory.wear != 0 or factory.enabled):
			return false
		for field in ["seeds", "water", "harvest"]:
			if not natural(w.farm.get(field), 1000000):
				return false
		if w.has("crate_packed") and (key!="overworld" or not w.crate_packed is bool):
			return false
		var acquired:Variant=w.get("discovery_acquired",{})
		if not acquired is Dictionary or acquired.size()>128:return false
		for item in acquired:
			if not item is String or (item not in ITEMS and item not in Geology.RAW and not flora.item_valid(item)) or acquired[item]!=true:return false
		var saved_waypoint:Variant=w.get("atlas_waypoint",[])
		if not saved_waypoint is Array or saved_waypoint.size() not in [0,2]:return false
		for coordinate in saved_waypoint:
			if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)) or absf(float(coordinate))>MAX_COORD:return false
		var atlas_seen:Variant=w.get("atlas_seen",{})
		if not atlas_seen is Dictionary or atlas_seen.size()>4096:
			return false
		for cell in atlas_seen:
			if not cell is String or cell.length()>20 or atlas_seen[cell]!=true: return false
			var coords:PackedStringArray=cell.split(":")
			if coords.size()!=2 or not coords[0].is_valid_int() or not coords[1].is_valid_int(): return false
			if absi(int(coords[0]))>MAX_COORD/16+1 or absi(int(coords[1]))>MAX_COORD/16+1: return false
		var prop_data: Variant = w.get("physics",{})
		if not prop_data is Dictionary or prop_data.size() > 2:
			return false
		if w.get("crate_packed",false) and prop_data.has("trail_crate"):
			return false
		for prop_id in prop_data:
			if prop_id not in ["trail_crate","drift_stone"]:
				return false
			var values: Variant = prop_data[prop_id]
			if not values is Array or values.size() != 12:
				return false
			for j in range(values.size()):
				var v: Variant = values[j]
				var lim := 88.0 if j < 3 else (TAU+0.1 if j < 6 else 55.0)
				if not (v is float or v is int) or not is_finite(float(v)) or absf(float(v)) > lim:
					return false
		if not w.get("position") is Array or w.position.size() != 3:
			return false
		for val in w.position:
			if not (val is float or val is int) or not is_finite(float(val)) or absf(float(val)) > MAX_COORD:
				return false
	var stored_air: Variant = d.get("breath",100.0)
	if not (stored_air is float or stored_air is int) or not is_finite(float(stored_air)) or float(stored_air)<0.0 or float(stored_air)>100.0:
		return false
	seed_value = int(d.seed)
	tick = int(d.tick)
	occupied = d.occupied
	bag = d.bag.duplicate(true)
	knowledge = d.knowledge.duplicate(true)
	worlds = d.worlds.duplicate(true)
	for key in worlds:
		if not worlds[key].has("volume"):
			worlds[key].volume = {}
		if not worlds[key].has("physics"):
			worlds[key].physics = {}
		if not worlds[key].has("factory"):
			worlds[key].factory = Industry.new_state(tick)
	food = int(d.food)
	water = int(d.water)
	health = int(d.health)
	breath = float(stored_air)
	intro_complete = d.get("intro_complete",true)
	return true

