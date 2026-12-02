extends RefCounted
## Stable IDs and integer earned ticks. Quantities in this edition are game units.
const BUILD := 1
const MAX_SAFE_TICK := 1000000000
const MAX_COORD := 1000000
const ITEMS := ["wood", "stone", "fiber", "quartz", "berries", "water", "glass"]
const RECIPES := {
	"axe": {"wood": 2, "stone": 2, "fiber": 1},
	"camp": {"wood": 3, "stone": 2},
	"bench": {"wood": 4, "stone": 2},
	"lens": {"quartz": 2, "wood": 2},
	"beacon": {"wood": 8, "stone": 5, "glass": 1},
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

func new_world(at_tick: int) -> Dictionary:
	return {"cursor": at_tick, "removed": {}, "terrain": {}, "buildings": {},
		"farm": {"water": 0, "seeds": 0, "harvest": 0},
		"position": [0.0, 0.0, 0.0]}

func world() -> Dictionary:
	return worlds[occupied]

func coord_id(x: int, z: int) -> String:
	return "%s:%s" % [x, z]

func baseline(x: int, z: int, which: String) -> float:
	var phase := float(posmod(seed_value, 104729)) * 0.011
	if which != "overworld":
		phase += 2.7
	var land := 4.5 + 3.2 * sin(float(x) * 0.044 + phase) + 3.1 * cos(float(z) * 0.048 - phase)
	land += 1.25 * sin(float(x + z) * 0.081 + phase)
	# A continuous starter island eases naturally into the larger deterministic archipelago.
	var starter := 6.0 - Vector2(x, z).length() * 0.16 + 0.55 * sin(x * 0.17) * cos(z * 0.13)
	return maxf(land - 3.6, starter)

func height(x: int, z: int, which: String) -> float:
	var w: Dictionary = worlds.get(which, {})
	return baseline(x, z, which) + float(w.get("terrain", {}).get(coord_id(x, z), 0))

func count(item: String) -> int:
	return int(bag.get(item, 0))

func add(item: String, quantity: int) -> void:
	if item in ITEMS:
		bag[item] = maxi(0, count(item) + quantity)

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

func craft(key: String) -> bool:
	if not RECIPES.has(key) or world().buildings.has(key):
		return false
	if key in ["lens", "beacon"] and not world().buildings.has("bench"):
		return false
	if key == "lens" and not knowledge.get("quartz_observed", false):
		return false
	if key == "beacon" and not knowledge.get("optics_tested", false):
		return false
	if not spend(RECIPES[key]):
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
			if Vector2(px, pz).length() < 7.0 or Vector2(px - 18, pz - 10).length() < 5.0:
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

func plant() -> bool:
	if not world().buildings.has("camp") or not spend({"berries": 1, "water": 1}):
		return false
	world().farm.seeds += 1
	world().farm.water += 1
	return true

func advance(steps: int) -> void:
	var next_tick := mini(tick + clampi(steps, 0, 3600), MAX_SAFE_TICK)
	var elapsed := next_tick - tick
	if elapsed == 0:
		return
	if next_tick / 35 > tick / 35:
		food = maxi(0, food - (next_tick / 35 - tick / 35))
	if next_tick / 24 > tick / 24:
		water = maxi(0, water - (next_tick / 24 - tick / 24))
	if (food == 0 or water == 0) and next_tick / 12 > tick / 12:
		health = maxi(1, health - (next_tick / 12 - tick / 12))
	for key in worlds:
		var entry: Dictionary = worlds[key]
		var farm: Dictionary = entry.farm
		var growth: int = mini(next_tick / 20 - int(entry.cursor) / 20, mini(int(farm.seeds), int(farm.water)))
		farm.seeds -= growth
		farm.water -= growth
		farm.harvest += growth * 2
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
		"worlds": worlds.duplicate(true), "food": food, "water": water, "health": health}

func natural(v: Variant, maximum: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v)) and v >= 0 and v <= maximum

func restore(d: Variant) -> bool:
	if not d is Dictionary or d.get("version") != BUILD or not natural(d.get("seed"), 2147483647) or not natural(d.get("tick"), MAX_SAFE_TICK):
		return false
	if not d.get("bag") is Dictionary or not d.get("knowledge") is Dictionary or not d.get("worlds") is Dictionary:
		return false
	for item in d.bag:
		if item not in ITEMS or not natural(d.bag[item], 1000000):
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
		for field in ["removed", "terrain", "buildings", "farm"]:
			if not w.get(field) is Dictionary:
				return false
		if w.removed.size() > 100000 or w.terrain.size() > 8192:
			return false
		for v in w.terrain.values():
			if not (v is int or v is float) or not is_finite(float(v)) or absf(float(v)) > 4:
				return false
		for v in w.removed.values():
			if not natural(v, MAX_SAFE_TICK + 160):
				return false
		for id in w.buildings:
			if not RECIPES.has(id) or w.buildings[id] != true:
				return false
		for field in ["seeds", "water", "harvest"]:
			if not natural(w.farm.get(field), 1000000):
				return false
		if not w.get("position") is Array or w.position.size() != 3:
			return false
		for val in w.position:
			if not (val is float or val is int) or not is_finite(float(val)) or absf(float(val)) > MAX_COORD:
				return false
	seed_value = int(d.seed)
	tick = int(d.tick)
	occupied = d.occupied
	bag = d.bag.duplicate(true)
	knowledge = d.knowledge.duplicate(true)
	worlds = d.worlds.duplicate(true)
	food = int(d.food)
	water = int(d.water)
	health = int(d.health)
	return true
