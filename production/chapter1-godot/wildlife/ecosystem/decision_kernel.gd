extends RefCounted
## P05 candidate decision kernel. No scene or save side effects.
const DATA = "res://wildlife/ecosystem/species_all.json"
const ATLAS = preload("res://fauna_atlas/atlas.gd")
const STATES = ["forage","rest","drink","explore","watch","flee","defend","stalk","chase","recover"]
var definitions: Dictionary = {}

func _init() -> void:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not doc is Dictionary: return
	var atlas = ATLAS.new()
	for row: Dictionary in doc.get("species", []):
		if atlas.species.has(row.id) and not definitions.has(row.id):
			definitions[row.id] = row

static func active_at(d: Dictionary, hour: float) -> bool:
	var h := fposmod(hour, 24.0)
	var ranges: Array = d.active_hours
	for i in range(0, ranges.size(), 2):
		if h >= float(ranges[i]) and h < float(ranges[i+1]): return true
	return false

static func interval(distance: float) -> float:
	if distance < 35.0: return 0.1
	if distance < 90.0: return 0.5
	if distance < 180.0: return 2.0
	return 8.0

static func perception(d: Dictionary, distance: float, facing_dot: float, line_clear: bool, noise: float) -> Dictionary:
	var seen := line_clear and distance <= float(d.sight_m) and facing_dot >= cos(deg_to_rad(float(d.fov_deg)*0.5))
	var heard := noise > 0.0 and distance <= float(d.hearing_m)*clampf(noise,0.0,1.0)*(1.0 if line_clear else 0.45)
	return {"seen":seen,"heard":heard,"detected":seen or heard}

static func fresh() -> Dictionary:
	return {"hunger":0.2,"thirst":0.2,"fatigue":0.0,"stamina":1.0,"awareness":0.0,"state":"explore","state_seconds":0.0}

# Environment inputs must be sampled by the world adapter, not inferred from player distance alone.
static func step(d: Dictionary, memory: Dictionary, env: Dictionary, dt: float) -> String:
	dt = clampf(dt, 0.0, 8.0)
	var previous: String = memory.state
	memory.state_seconds = float(memory.state_seconds)+dt
	var detected: bool = env.get("detected",false)
	var threat: float = clampf(float(env.get("threat",0.0)),0.0,1.0)
	var distance: float = float(env.get("distance",INF))
	var escape: bool = env.get("escape_available",true)
	var prey_visible: bool = env.get("prey_visible",false)
	var prey_is_player: bool = env.get("prey_is_player",false)
	var provoked: bool = env.get("provoked",false)
	var moving := previous in ["flee","chase","stalk","explore"]
	memory.hunger = clampf(float(memory.hunger)+dt*float(d.needs.hunger_per_second)-(dt*0.25 if previous=="forage" and env.get("at_food",false) else 0.0),0.0,1.0)
	memory.thirst = clampf(float(memory.thirst)+dt*float(d.needs.thirst_per_second)-(dt*0.35 if previous=="drink" and env.get("at_water",false) else 0.0),0.0,1.0)
	memory.fatigue = clampf(float(memory.fatigue)+dt*(float(d.needs.fatigue_per_second) if moving else -0.06),0.0,1.0)
	memory.stamina = clampf(float(memory.stamina)+dt*(-1.0/float(d.endurance_seconds) if previous in ["flee","chase"] else 0.08),0.0,1.0)
	memory.awareness = clampf(float(memory.awareness)+dt*(1.2 if detected else -0.6),0.0,1.0)
	var next := "explore"
	if detected and threat >= 0.45:
		if d.family=="defensive" and (provoked or (not escape and distance<4.0)) and float(memory.stamina)>0.15:
			next = "defend" if (previous=="watch" and float(memory.state_seconds)>=1.2) or (previous=="defend" and float(memory.state_seconds)<0.85) else ("recover" if previous=="defend" else "watch")
			if previous=="recover" and float(memory.state_seconds)<2.0: next="recover"
		elif threat*float(d.fear)>=0.3 or d.family in ["herbivore","bird","aquatic"]:
			next = "flee" if escape and float(memory.stamina)>0.12 else "watch"
		else: next = "watch"
	elif previous=="recover" and float(memory.state_seconds)<2.0: next = "recover"
	elif float(memory.stamina)<0.2: next = "recover"
	elif float(memory.thirst)>=0.55 and env.get("water_available",false): next = "drink"
	elif d.family=="predator" and float(memory.hunger)>0.65 and prey_visible and (not prey_is_player or env.get("player_vulnerable",false)):
		next = "chase" if previous=="stalk" and float(memory.state_seconds)>=1.0 and env.get("prey_in_range",false) else "stalk"
		if previous=="chase" and float(memory.stamina)>0.2 and env.get("prey_in_range",false): next = "chase"
	elif float(memory.hunger)>=0.5 and env.get("food_available",false): next = "forage"
	elif not active_at(d,float(env.get("hour",12.0))) or float(memory.fatigue)>=0.65: next = "rest"
	elif float(memory.awareness)>0.4: next = "watch"
	if next!=previous:
		memory.state=next
		memory.state_seconds=0.0
	return next

# Local steering: supplied traversable predicate must test medium, slope and swept clearance.
static func steer(origin: Vector3, desired: Vector3, traversable: Callable, probe: float = 1.0) -> Vector3:
	if desired.length_squared()<0.00001: return Vector3.ZERO
	var heading := desired.normalized()
	for angle in [0.0,0.35,-0.35,0.7,-0.7,1.2,-1.2,1.57,-1.57]:
		var candidate := heading.rotated(Vector3.UP,angle)
		if traversable.call(origin+candidate*probe): return candidate
	return Vector3.ZERO

# Scientific note entitlement is evidence-gated; this does not alter the campaign save schema.
static func note_unlocked(evidence: Dictionary) -> bool:
	return bool(evidence.get("direct_observation",false)) and float(evidence.get("clear_observation_seconds",0.0))>=1.3 and bool(evidence.get("identified",false))
