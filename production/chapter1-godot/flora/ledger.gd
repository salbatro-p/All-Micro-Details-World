extends RefCounted
## Independent, deterministic flora simulation. Only callers advance time.
const CATALOG_PATH := "res://flora/catalog.json"
var definitions: Dictionary = {}
var profiles: Dictionary = {}
var plots: Dictionary = {}

func _init() -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if not raw is Dictionary:
		return
	profiles = raw.get("game_profiles", {})
	for entry: Dictionary in raw.get("species", []):
		definitions[entry.id] = entry

func plant(plot_id: String, species_id: String) -> bool:
	if plot_id.is_empty() or plot_id.length() > 128 or plots.has(plot_id) or not definitions.has(species_id) or plots.size() >= 4096:
		return false
	plots[plot_id] = {"species": species_id, "progress": 0.0, "target": float(definitions[species_id].game.ticks_to_first_harvest), "harvests": 0}
	return true

func suitability(species_id: String, temperature_c: float, moisture: float, light: float) -> float:
	if not definitions.has(species_id) or not is_finite(temperature_c) or not is_finite(moisture) or not is_finite(light):
		return 0.0
	var p: Dictionary = profiles[definitions[species_id].game.profile]
	var bounds: Array = p.temperature_c
	var wet: Array = p.moisture
	if temperature_c < float(bounds[0]) or temperature_c > float(bounds[1]) or moisture < float(wet[0]) or moisture > float(wet[1]) or light < float(p.light_min):
		return 0.0
	var span: float = maxf(absf(float(bounds[0]) - float(p.optimum_c)), absf(float(bounds[1]) - float(p.optimum_c)))
	return clampf(1.0 - 0.65 * absf(temperature_c - float(p.optimum_c)) / maxf(span, 1.0), 0.0, 1.0)

func advance(ticks: float, temperature_c: float, moisture: float, light: float) -> void:
	if not is_finite(ticks) or ticks <= 0.0:
		return
	for key: String in plots:
		var plot: Dictionary = plots[key]
		plot.progress = minf(float(plot.target), float(plot.progress) + ticks * suitability(plot.species, temperature_c, moisture, light))

func stage(plot_id: String) -> int:
	if not plots.has(plot_id):
		return -1
	var p: Dictionary = plots[plot_id]
	var fraction: float = float(p.progress) / float(p.target)
	if fraction >= 1.0:
		return 4
	if int(p.harvests) > 0:
		return 3
	return mini(3, int(fraction * 4.0))

func harvest(plot_id: String) -> Dictionary:
	if stage(plot_id) != 4:
		return {}
	var p: Dictionary = plots[plot_id]
	var d: Dictionary = definitions[p.species]
	var result := {"item": d.game.harvest_item, "quantity": int(d.game.yield_units)}
	if int(d.game.regrowth_ticks) > 0:
		p.progress = 0.0
		p.target = float(d.game.regrowth_ticks)
		p.harvests = int(p.harvests) + 1
	else:
		plots.erase(plot_id)
	return result

func snapshot() -> Dictionary:
	return {"schema": 1, "plots": plots.duplicate(true)}

func restore(raw: Variant) -> bool:
	if not raw is Dictionary or raw.get("schema") != 1 or not raw.get("plots") is Dictionary or raw.plots.size() > 4096:
		return false
	var clean: Dictionary = {}
	for key: Variant in raw.plots:
		if not key is String or key.is_empty() or key.length() > 128:
			return false
		var p: Variant = raw.plots[key]
		if not p is Dictionary or not p.get("species") is String or not definitions.has(p.species):
			return false
		for field: String in ["progress", "target", "harvests"]:
			var value: Variant = p.get(field)
			if not (value is int or value is float) or not is_finite(float(value)):
				return false
		var d: Dictionary = definitions[p.species].game
		var count: float = float(p.harvests)
		var expected: float = float(d.ticks_to_first_harvest) if count == 0.0 else float(d.regrowth_ticks)
		if count < 0.0 or count != floorf(count) or count > 1000000.0 or expected <= 0.0 or float(p.target) != expected or float(p.progress) < 0.0 or float(p.progress) > expected:
			return false
		clean[key] = {"species": p.species, "progress": float(p.progress), "target": expected, "harvests": int(count)}
	plots = clean
	return true
