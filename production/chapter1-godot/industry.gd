extends RefCounted
## Discrete production units (fictional balance). Resource-limited, no wall-clock inputs.
const CAPACITY := 100
const MAX_STOCK := 1000000
const COST_PER_UNIT := 3
const RATE := 5
const PERIOD := 10

static func new_state(cursor: int) -> Dictionary:
	return {"ore":0,"energy":0,"ready":0,"wear":0,"enabled":false,"reference_tick":cursor}

static func produced(intervals: int, ore: int, energy: int, free: int) -> int:
	return maxi(0,mini(intervals*RATE,mini(ore,mini(energy/COST_PER_UNIT,free))))

static func advance(record: Dictionary, to_tick: int) -> void:
	var cursor := int(record.reference_tick)
	if to_tick <= cursor:
		return
	var periods := to_tick / PERIOD - cursor / PERIOD
	if record.enabled:
		var viable := produced(periods,int(record.ore),int(record.energy),CAPACITY-int(record.ready))
		var units := mini(viable,100-int(record.wear))
		record.ore -= units
		record.energy -= units*COST_PER_UNIT
		record.ready += units
		record.wear += units
	record.reference_tick = to_tick

static func diagnostic(record: Dictionary) -> String:
	if record.wear >= 100:
		return "Jammed: spend 2 stone to service"
	if not record.enabled:
		return "Paused"
	if record.ore == 0:
		return "Input empty"
	if record.energy < COST_PER_UNIT:
		return "Insufficient power"
	if record.ready == CAPACITY:
		return "Output storage full"
	return "Production authorized"
