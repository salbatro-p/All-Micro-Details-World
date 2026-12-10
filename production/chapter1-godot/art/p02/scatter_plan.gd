extends RefCounted
## Seeded decoration placement, isolated from save/gameplay RNG. World cell coordinates are global.
## Reserve footprints for interactive resources, buildings and entrances before planning.
## One layer at a time; supply previous layers as additional reserved disks.
const Kit = preload("res://art/p02/kit.gd")

static func _mix(seed_value: int, x: int, z: int, channel: int) -> float:
	var h: int = (seed_value ^ (x * 73856093) ^ (z * 19349663) ^ (channel * 83492791)) & 0x7fffffff
	h = ((h ^ (h >> 16)) * 1103515245 + 12345) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1103515245 + 12345) & 0x7fffffff
	return float(h) / 2147483648.0

static func _segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var d := b - a
	if d.length_squared() < 0.000001:
		return p.distance_to(a)
	return p.distance_to(a + d * clampf((p-a).dot(d)/d.length_squared(), 0.0, 1.0))

static func _blocked(p: Vector2, radius: float, disks: Array, routes: Array) -> bool:
	for disk: Dictionary in disks:
		if p.distance_to(disk.center) < radius + float(disk.radius):
			return true
	for route: Dictionary in routes:
		if _segment_distance(p, route.a, route.b) < radius + float(route.half_width):
			return true
	return false

# sample(xz: Vector2) returns {valid:bool, height:float, slope_deg:float, moisture:float, biome:String}
# variants contain {id, radius, min_scale, max_scale, min_moisture, max_moisture, max_slope_deg, biomes}
# Jitter is limited to +/- 0.20 cell; the 0.28-cell radius cap guarantees spacing
# across chunk boundaries without chunk-order dependence (minimum centre gap 0.60 cell).
static func plan(seed_value: int, start: Vector2i, end_exclusive: Vector2i, pitch: float, variants: Array, sample: Callable, disks: Array = [], routes: Array = [], density: float = 1.0) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if pitch <= 0.0 or not sample.is_valid() or variants.is_empty():
		return result
	for z in range(start.y, end_exclusive.y):
		for x in range(start.x, end_exclusive.x):
			if _mix(seed_value,x,z,0) >= clampf(density,0.0,1.0):
				continue
			var p := Vector2((float(x)+0.5+(_mix(seed_value,x,z,1)-0.5)*0.4)*pitch, (float(z)+0.5+(_mix(seed_value,x,z,2)-0.5)*0.4)*pitch)
			var surface: Dictionary = sample.call(p)
			if not bool(surface.get("valid",false)):
				continue
			var choices: Array[Dictionary] = []
			for v: Dictionary in variants:
				var lo := float(v.get("min_scale",1.0))
				var hi := float(v.get("max_scale",1.0))
				if str(v.get("id","")).is_empty() or float(v.get("radius",0.0)) <= 0.0 or lo <= 0.0 or hi < lo or hi*float(v.radius) > pitch*0.28:
					continue
				if float(surface.slope_deg) > float(v.get("max_slope_deg",90.0)):
					continue
				if float(surface.moisture) < float(v.get("min_moisture",0.0)) or float(surface.moisture) > float(v.get("max_moisture",1.0)):
					continue
				var biomes: Array = v.get("biomes",[])
				if not biomes.is_empty() and str(surface.biome) not in biomes:
					continue
				choices.append(v)
			if choices.is_empty():
				continue
			var chosen: Dictionary = choices[mini(int(_mix(seed_value,x,z,3)*choices.size()),choices.size()-1)]
			var size := lerpf(float(chosen.get("min_scale",1.0)),float(chosen.get("max_scale",1.0)),_mix(seed_value,x,z,4))
			var radius := size*float(chosen.radius)
			if _blocked(p,radius,disks,routes):
				continue
			var angle := _mix(seed_value,x,z,5)*TAU
			var t := Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*size),Vector3(p.x,float(surface.height),p.y))
			result.append({"cell":Vector2i(x,z),"id":str(chosen.id),"transform":t,"radius":radius})
	return result

# Only noninteractive, non-solid decoration may use this helper. Parent must have
# identity global transform; positions are world coordinates. Batch per chunk.
# No active campaign calls until visual/performance/overlap gates pass.
static func render_decor(parent: Node3D, placements: Array[Dictionary], non_solid_ids: Array[String]) -> int:
	var grouped: Dictionary = {}
	for placement: Dictionary in placements:
		var id := str(placement.id)
		if id not in non_solid_ids:
			continue
		if not grouped.has(id):
			var transforms: Array[Transform3D] = []
			grouped[id] = transforms
		grouped[id].append(placement.transform)
	var total := 0
	for id: String in grouped:
		var transforms: Array[Transform3D] = grouped[id]
		if Kit.batch(parent,"P02Scatter_"+id,id,transforms,Vector3.ONE):
			total += transforms.size()
	return total
