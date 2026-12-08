extends RefCounted
## Persistent nursery. Existing camp berry quest remains independent.
const Ledger = preload("res://flora/ledger.gd")
const SLOTS := ["0","1","2","3"]
var catalog := Ledger.new()

func item_valid(id: Variant) -> bool:
	if not id is String:
		return false
	return id.ends_with("_produce") and catalog.definitions.has(id.trim_suffix("_produce"))

func consumption(id: String) -> String:
	if not catalog.definitions.has(id):
		return "not_fresh"
	return str(catalog.definitions[id].game.get("consumption","not_fresh"))

func can_eat(s: RefCounted, id: String) -> bool:
	return consumption(id)=="fresh" and s.food<100 and s.count(id+"_produce")>0

func item_metadata(item: String) -> Dictionary:
	if not item_valid(item):
		return {}
	var id:=item.trim_suffix("_produce")
	var d: Dictionary=catalog.definitions[id]
	return {"name":str(d.name.en),"ar":str(d.name.ar),"icon":"res://flora/icons/%s.svg"%id,"consumption":consumption(id)}

func data(w: Dictionary) -> Dictionary:
	return w.get("botany", {"schema":1,"plots":{},"water":{}})

func valid(raw: Variant) -> bool:
	if not raw is Dictionary or raw.get("schema") != 1 or not raw.get("water") is Dictionary:
		return false
	var l := Ledger.new()
	if not l.restore(raw) or l.plots.size() > SLOTS.size() or raw.water.size() != l.plots.size():
		return false
	for key: String in l.plots:
		var wet: Variant = raw.water.get(key)
		if key not in SLOTS or not (wet is int or wet is float) or not is_finite(float(wet)) or float(wet) != floorf(float(wet)) or wet < 0 or wet > 120:
			return false
	return true

func plant(s: RefCounted, slot: String, id: String) -> bool:
	if s.occupied != "overworld" or not s.world().buildings.has("camp") or slot not in SLOTS or not catalog.definitions.has(id):
		return false
	var w: Dictionary = s.world()
	var d: Dictionary = data(w)
	if d.plots.has(slot):
		return false
	var species: Dictionary = catalog.definitions[id]
	if species.category in ["orchard","forest"] and not w.buildings.has("bench"):
		return false
	# Recovered propagation stock is a fictional game exchange, not biological conversion.
	if not s.spend({"fiber":1,"water":1}):
		return false
	d.plots[slot] = {"species":id,"progress":0.0,"target":float(species.game.ticks_to_first_harvest),"harvests":0}
	d.water[slot] = 60
	w.botany = d
	return true

func irrigate(s: RefCounted, slot: String) -> bool:
	var d: Dictionary = data(s.world())
	if not d.plots.has(slot) or stage(s.world(),slot)==4 or int(d.water[slot]) > 60 or not s.spend({"water":1}):
		return false
	d.water[slot] = mini(120,int(d.water[slot])+60)
	return true

func stage(w: Dictionary, slot: String) -> int:
	var d: Dictionary = data(w)
	if not d.plots.has(slot):
		return -1
	var plot: Dictionary = d.plots[slot]
	if float(plot.progress) >= float(plot.target):
		return 4
	if int(plot.harvests)>0:
		return 3
	return mini(3,int(float(plot.progress)/float(plot.target)*4.0))

func advance(w: Dictionary, elapsed: int) -> void:
	if not w.has("botany"):
		return
	var d: Dictionary = w.botany
	for slot: String in d.plots:
		var plot: Dictionary = d.plots[slot]
		# Irrigated nursery beds have protected crop-specific microclimates.
		# One unit of water buys 60 earned ticks, independent of frame rate or batching.
		if elapsed<=0 or float(plot.progress)>=float(plot.target):
			continue
		var profile: Dictionary = catalog.profiles[catalog.definitions[plot.species].game.profile]
		var moisture := (float(profile.moisture[0])+float(profile.moisture[1]))*0.5
		var rate: float = catalog.suitability(plot.species,float(profile.optimum_c),moisture,1.0)
		if rate<=0.0: continue
		var needed:=ceili((float(plot.target)-float(plot.progress))/rate)
		var active:=mini(needed,mini(elapsed,int(d.water[slot])))
		d.water[slot]=int(d.water[slot])-active
		plot.progress = minf(float(plot.target),float(plot.progress)+float(active)*rate)

func harvest(s: RefCounted, slot: String) -> Dictionary:
	var w: Dictionary = s.world()
	if stage(w,slot)!=4:
		return {}
	var d: Dictionary = w.botany
	var plot: Dictionary = d.plots[slot]
	var definition: Dictionary = catalog.definitions[plot.species]
	var item: String = definition.game.harvest_item
	var amount: int = int(definition.game.yield_units)
	if s.count(item)+amount>1000000:
		return {}
	s.add(item,amount)
	if int(definition.game.regrowth_ticks)>0:
		plot.progress=0.0
		plot.target=float(definition.game.regrowth_ticks)
		plot.harvests=int(plot.harvests)+1
	else:
		d.plots.erase(slot)
		d.water.erase(slot)
	return {"item":item,"quantity":amount,"name":definition.name.en}

func remove(s: RefCounted, slot: String) -> bool:
	var d: Dictionary = data(s.world())
	if not d.plots.has(slot):
		return false
	d.plots.erase(slot)
	d.water.erase(slot)
	return true

func eat(s: RefCounted, id: String) -> bool:
	if not can_eat(s,id) or not s.spend({id+"_produce":1}):
		return false
	s.food=mini(100,s.food+12)
	return true
