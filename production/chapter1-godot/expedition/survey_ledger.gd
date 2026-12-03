extends RefCounted
## Small optional expedition record, namespaced to the first detailed world.
const REFILL_TICKS := 130
const LINE_COST := {"wood":2,"fiber":1}
const ANCHORS := [Vector2(-10,-7),Vector2(-15,-8),Vector2(-22,-15),Vector2(-21,-8),Vector2(-29,-9)]
const ROUTES := ["","ridge","wind"]
const EMPTY := {"started":false,"line":false,"route":"","read":false,"returned":false,"next_water":0}

static func protected_foot(at: Vector2,handline: bool) -> bool:
	for anchor: Vector2 in ANCHORS:
		if at.distance_to(anchor)<1.65:
			return true
	if handline:
		for i in range(6):
			if at.distance_to(Vector2(-15.4-2.25*i,-7.42))<0.84:
				return true
	return false

static func record(state: RefCounted) -> Dictionary:
	var w: Dictionary = state.worlds.overworld
	if not w.has("field_survey"):
		w.field_survey = EMPTY.duplicate()
	return w.field_survey

static func valid(raw: Variant,tick: int) -> bool:
	if not raw is Dictionary or raw.size()!=EMPTY.size()+int(raw.has("calibration")):
		return false
	for id in EMPTY:
		if not raw.has(id):
			return false
	for id in ["started","line","read","returned"]:
		if not raw[id] is bool:
			return false
	if raw.route not in ROUTES or not (raw.next_water is int or raw.next_water is float):
		return false
	var refill := float(raw.next_water)
	if not is_finite(refill) or refill!=floorf(refill) or refill<0 or refill>tick+REFILL_TICKS:
		return false
	if not raw.started and (raw.line or raw.route!="" or raw.read or raw.returned):
		return false
	if (raw.read and raw.route=="") or (raw.returned and not raw.read):
		return false
	if raw.has("calibration"):
		var trial: Variant=raw.calibration
		if not raw.returned or not trial is Dictionary or trial.size()!=2 or not trial.get("filed") is bool or not trial.get("method") is String or trial.method not in ["","high","screen"] or (trial.filed and trial.method==""):
			return false
	return raw.returned or refill==0

static func act(state: RefCounted, action: String) -> String:
	if state.occupied!="overworld":
		return ""
	var d := record(state)
	match action:
		"start":
			if not d.started:
				d.started = true
				return "Survey opened. Follow teal ridge stakes or take the amber Wind Cut."
		"line":
			if d.started and not d.line:
				if not state.spend(LINE_COST):
					return "Handline needs 2 wood and 1 fiber. The sheltered ridge costs nothing."
				d.line=true
				return "Handline rigged. Wind Cut no longer knocks Anfa off balance."
		"ridge","wind":
			if d.started and not d.read and d.route!=action:
				d.route=action
				return "Route bearing recorded. Keep going to the glass survey gauge."
		"read":
			if d.started and not d.read:
				if d.route=="":
					return "Take a bearing at either route marker, then come back to read the gauge."
				d.read=true
				return "Gauge reading saved. Return to the field station to finish the survey."
		"return":
			if d.read and not d.returned:
				d.returned=true
				state.add("water",1)
				d.next_water=state.tick+REFILL_TICKS
				return "Survey complete. Opened the drip cistern; took one water. It slowly refills."
		"water":
			if d.returned:
				if state.tick<int(d.next_water):
					return "Cistern is collecting. %d active seconds left." % (int(d.next_water)-state.tick)
				state.add("water",1)
				d.next_water=state.tick+REFILL_TICKS
				return "One water collected. The cistern starts to refill."
	return ""

