extends SceneTree
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
const Atlas=preload("res://fauna_atlas/atlas.gd")
const Encounter=preload("res://fauna_atlas/field_encounter.gd")
var failures:=0
func check(ok: bool,label: String) -> void:
	if not ok:
		failures+=1
		printerr("FAIL: ",label)
func _initialize() -> void:
	var core=Core.new()
	var atlas=Atlas.new()
	var field=Encounter.new()
	var extinct:=0
	var living:=0
	var skinned:=0
	var procedural:=0
	var pool:=0
	var modes: Dictionary={}
	check(core.definitions.size()==291 and atlas.species.size()==291 and field.ids.size()==Roster.PLAYABLE_COUNT,"source and playable coverage")
	for id: String in atlas.species:
		check(core.definitions.has(id),"definition "+id)
		if not core.definitions.has(id): continue
		var d: Dictionary=core.definitions[id]
		check(d.family in ["herbivore","defensive","predator","bird","aquatic"],"family "+id)
		check(d.locomotion in ["mobile","stationary","micro","large_study"],"mode "+id)
		check(field.habitat_mode(id) in ["land","water","air"],"medium "+id)
		check(not d.release_enabled and not atlas.species[id].release.enabled,"release gate "+id)
		check(d.gameplay_enabled==Roster.allows(id) and field.ids.has(id)==Roster.allows(id),"roster "+id)
		if not Roster.allows(id): check(not d.stream_candidate,"excluded stream "+id)
		modes[d.locomotion]=int(modes.get(d.locomotion,0))+1
		if d.extinction=="extinct_candidate":
			extinct+=1
			check(not d.stream_candidate,"no automatic extinct "+id)
		else: living+=1
		if d.asset_kind=="skinned_candidate": skinned+=1
		else: procedural+=1
		if d.stream_candidate: pool+=1
		var m:=Core.fresh()
		var state:=Core.step(d,m,{},.1)
		check(state in Core.STATES,"valid initial decision "+id)
	check(extinct==78 and living==213,"living/extinct counts")
	check(skinned==186 and procedural==105,"source art coverage")
	print("P05 coverage: ",modes," auto candidate pool=",pool," failures=",failures)
	field.free()
	quit(1 if failures else 0)
