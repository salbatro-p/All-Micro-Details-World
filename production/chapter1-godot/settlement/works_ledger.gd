extends RefCounted
## Compressed game units only. Fixed typed ports, limited stock and earned gameplay ticks.
const MODULES := ["rotor","accumulator","pump","bed"]
const NAMES := {"rotor":"Wind rotor","accumulator":"Power buffer","pump":"Water pump","bed":"Grow bed"}
const COST := {"rotor":{"wood":4,"stone":2},"accumulator":{"ceramic":2,"fiber":1},"pump":{"ceramic":1,"wood":2},"bed":{"wood":2,"fiber":1}}
const PORTS := {"rotor":["","power"],"accumulator":["power","power"],"pump":["power","water"],"bed":["water",""]}
const DIRECT := [["rotor","pump"],["pump","bed"]]
const BUFFERED := [["rotor","accumulator"],["accumulator","pump"],["pump","bed"]]
const NUMERIC := {"cursor":1000000000,"stored":10,"source":16,"irrigation":5,"seeds":4,"crop":5,"produce":12,"flow":100000,"harvests":100000}
const EMPTY := {"cursor":0,"built":{},"buffered":false,"enabled":false,"intake":false,"filed":false,"stored":0,"source":0,"irrigation":0,"seeds":0,"crop":0,"produce":0,"flow":0,"harvests":0}
const SITES := [Vector2(-3.1,4.8),Vector2(-4.9,5.9),Vector2(-4.6,7.7),Vector2(-2.65,7.8),Vector2(-0.9,7.85)]
const STATION := Vector2(-3.1,4.8)

static func read(state: RefCounted) -> Dictionary:
	return state.worlds.overworld.get("island_works",{})

static func record(state: RefCounted) -> Dictionary:
	var world: Dictionary = state.worlds.overworld
	if not world.has("island_works"):
		world.island_works=EMPTY.duplicate(true)
		world.island_works.cursor=state.tick
	return world.island_works

static func valid(value: Variant,tick: int) -> bool:
	if not value is Dictionary or value.size()!=EMPTY.size():
		return false
	for key in EMPTY:
		if not value.has(key):
			return false
	for key in NUMERIC:
		var raw: Variant = value[key]
		if not (raw is int or raw is float):
			return false
		var n:=float(raw)
		if not is_finite(n) or n!=floorf(n) or n<0.0 or n>NUMERIC[key]:
			return false
	if int(value.cursor)!=tick or not value.built is Dictionary or value.built.size()>MODULES.size():
		return false
	for key in value.built:
		if key not in MODULES or not value.built[key] is bool or not value.built[key]:
			return false
	for key in ["buffered","enabled","intake","filed"]:
		if not value[key] is bool:
			return false
	if value.buffered and not value.built.has("accumulator"):
		return false
	if value.intake and not value.built.has("pump"):
		return false
	if value.stored>0 and not value.built.has("accumulator"):
		return false
	if value.enabled and not network_valid(value.built,links(value.buffered)):
		return false
	if value.filed and not qualified(value):
		return false
	if (value.flow>0 or value.harvests>0 or value.produce>0) and not network_valid(value.built,links(false)):
		return false
	return true

static func qualified(e: Dictionary) -> bool:
	return int(e.get("flow",0))>=8 and int(e.get("harvests",0))>=1

static func links(buffered: bool) -> Array:
	return BUFFERED if buffered else DIRECT

static func network_valid(built: Dictionary,edges: Array) -> bool:
	var in_use: Dictionary={}
	var out_use: Dictionary={}
	for edge: Variant in edges:
		if not edge is Array or edge.size()!=2:
			return false
		var from: Variant=edge[0]
		var to: Variant=edge[1]
		if from==to or from not in MODULES or to not in MODULES or not built.has(from) or not built.has(to):
			return false
		if PORTS[from][1]=="" or PORTS[from][1]!=PORTS[to][0] or in_use.has(to) or out_use.has(from):
			return false
		in_use[to]=true
		out_use[from]=to
	var at: String="rotor"
	var walked := {}
	while out_use.has(at):
		if walked.has(at):
			return false
		walked[at]=true
		at=out_use[at]
	return at=="bed" and walked.size()==edges.size() and walked.has("pump")

static func supports(at: Vector2) -> bool:
	for p: Vector2 in SITES:
		if p.distance_to(at)<1.19:
			return true
	return false

static func place_status(state: RefCounted,id: String) -> String:
	if state.occupied!="overworld" or id not in MODULES:
		return "Use this blueprint on the first shore."
	if not state.world().buildings.has("bench"):
		return "First craft the workbench."
	if not state.knowledge.get("optics_tested",false):
		return "Complete the hands-on optics experiment first."
	if id in ["pump","accumulator"] and not state.world().buildings.has("kiln"):
		return "Build a kiln and produce ceramic first."
	if read(state).get("built",{}).has(id):
		return "Already installed."
	var gaps := PackedStringArray()
	for key in COST[id]:
		var missing: int=COST[id][key]-state.count(key)
		if missing>0:
			gaps.append("%d %s" % [missing,key])
	return "" if gaps.is_empty() else "Missing: "+", ".join(gaps)

static func act(state: RefCounted,action: String) -> String:
	if state.occupied!="overworld":
		return ""
	var e := record(state)
	if action.begins_with("install-"):
		var id := action.trim_prefix("install-")
		var blocked := place_status(state,id)
		if not blocked.is_empty():
			return blocked
		if not state.spend(COST[id]):
			return "Materials changed. Check the Field Kit."
		e.built[id]=true
		return "%s installed on its foundation." % NAMES[id]
	match action:
		"route":
			if not e.built.has("accumulator"):
				return "Install the power buffer to switch circuits."
			e.buffered=not e.buffered
			if e.enabled and not network_valid(e.built,links(e.buffered)):
				e.enabled=false
			return "Circuit routed through the buffer." if e.buffered else "Circuit routed directly to the pump."
		"enable":
			if e.enabled:
				e.enabled=false
				return "Works stopped."
			if not network_valid(e.built,links(e.buffered)):
				return "Connect rotor, pump and bed before commissioning."
			e.enabled=true
			return "Works running. Add source water and a seed, then let the settlement work."
		"water":
			if e.source>NUMERIC.source-3:
				return "Source tank almost full."
			if not state.spend({"water":1}):
				return "Bring one packed water, or connect the completed field survey cistern."
			e.source+=3
			return "Intake filled with 3 game water units."
		"intake":
			if not state.world().get("field_survey",{}).get("returned",false):
				return "Complete the Wind Survey to route the drip cistern here."
			if not e.built.has("pump"):
				return "Install the pump first."
			e.intake=not e.intake
			return "Field cistern feeding the intake." if e.intake else "Field cistern disconnected."
		"seed":
			if not e.built.has("bed") or e.seeds>=NUMERIC.seeds:
				return "Install the bed or wait for a free planting slot."
			if not state.spend({"berries":1}):
				return "Bring a berry to plant."
			e.seeds+=1
			return "Seed planted in the irrigated bed."
		"harvest":
			if e.produce==0:
				return "No crop ready. Check water, power and seeds."
			var amount: int=e.produce
			state.add("berries",amount)
			e.harvests=mini(NUMERIC.harvests,int(e.harvests)+1)
			e.produce=0
			return "Collected %d berries from the works." % amount
		"file":
			if e.filed:
				return "The trial record is already filed."
			if not state.world().buildings.has("beacon"):
				return "Raise the beacon before filing at the arch."
			if not qualified(e):
				return "File after at least 8 pump cycles and one collected grow-bed harvest."
			e.filed=true
			return "Chapter I trial complete. The last ASAG page remains reserved for advanced civilization."
	return ""

static func advance(e: Dictionary,target: int,cistern: Dictionary) -> void:
	var first := int(e.cursor)+1
	e.cursor=target
	if not e.enabled:
		return
	for tick in range(first,target+1):
		if e.intake and cistern.get("returned",false) and tick>=int(cistern.get("next_water",0)) and e.source<=NUMERIC.source-3:
			e.source+=3
			cistern.next_water=tick+130
		var wind := 3 if tick%12>=4 else 1
		var power := wind
		if e.buffered:
			power+=int(e.stored)
		if power>=2 and e.source>0 and e.irrigation<NUMERIC.irrigation:
			power-=2
			e.source-=1
			e.irrigation+=1
			e.flow=mini(NUMERIC.flow,int(e.flow)+1)
		if e.buffered:
			e.stored=mini(NUMERIC.stored,power)
		if e.seeds>0 and e.irrigation>0 and e.produce<=NUMERIC.produce-3:
			e.irrigation-=1
			e.crop+=1
			if e.crop>=6:
				e.crop=0
				e.seeds-=1
				e.produce+=3

# Separate cumulative goals from bounded tank/bed capacities.
static func goal_label(value: int,target: int) -> String:
	return "%d · goal met (%d)" % [value,target] if value>=target else "%d · goal %d" % [value,target]

# Read-only shared guidance for the live world and station dashboard.
static func objective(e: Dictionary,has_beacon: bool=true) -> Array:
	if e.get("filed",false):
		return ["Foundation trial complete","Keep exploring the shore."]
	if qualified(e):
		if not has_beacon:
			return ["Raise the beacon","Complete the beacon blueprint in Field Kit before filing."]
		return ["File the foundation trial","Return to the stone arch with your recorded results."]
	var built: Dictionary=e.get("built",{})
	if not network_valid(built,links(e.get("buffered",false))):
		return ["Connect the field circuit","Install rotor, pump and grow bed at the console."]
	if not e.get("enabled",false):
		return ["Commission the field circuit","Start the works from Operations."]
	# A collected crop already fulfills the harvest requirement. The remaining
	# cumulative pump goal does not require another seed.
	if int(e.get("harvests",0))>=1 and int(e.get("flow",0))<8:
		var remaining: int=8-int(e.get("flow",0))
		var cycles: String="1 pump cycle" if remaining==1 else "%d pump cycles"%remaining
		# An intake linked through the surveyed cistern supplies water on earned
		# ticks; a temporarily empty tank does not require packed water.
		if int(e.get("irrigation",0))>=NUMERIC.irrigation and int(e.get("seeds",0))==0:
			return ["Free irrigation capacity","%s remaining. The irrigation bed is full; plant a seed to consume stored irrigation."%cycles]
		if int(e.get("source",0))==0 and not e.get("intake",false):
			return ["Refill the intake","%s remaining. Load water or connect the surveyed cistern. No second seed required."%cycles]
		return ["Complete the pump cycles","%s remaining. Return to the shore and let the circuit run."%cycles]
	if int(e.get("produce",0))>0:
		return ["Harvest ready","Collect produce at Foundation Works."]
	if int(e.get("source",0))==0 and int(e.get("irrigation",0))==0:
		return ["Refill the intake","Load water or connect the surveyed cistern."]
	if int(e.get("seeds",0))==0:
		return ["Plant the grow bed","Bring a berry and plant a seed at Operations."]
	return ["Let the settlement work","Explore or forage nearby while the world clock advances."]

static func status(e: Dictionary) -> String:
	if e.is_empty() or not e.enabled:
		return "Stopped. Connect equipment and start the circuit."
	if int(e.harvests)>=1 and int(e.flow)<8:
		return str(objective(e)[1])
	if qualified(e):
		return "Pump and harvest goals met. Check the beacon and file the trial."
	if e.produce>0:
		return "Field crop ready to collect."
	if e.source==0 and e.irrigation==0:
		return "Dry intake. Add source water or connect the drip cistern."
	if e.seeds==0 and e.produce==0:
		return "Bed is empty. Add a berry seed."
	return "Circuit online. Return to the shore for time to advance."
