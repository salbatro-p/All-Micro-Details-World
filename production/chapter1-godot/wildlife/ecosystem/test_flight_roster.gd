extends SceneTree
const Roster=preload("res://wildlife/ecosystem/flight_roster.gd")
const Core=preload("res://wildlife/ecosystem/decision_kernel.gd")
const Field=preload("res://fauna_atlas/field_encounter.gd")
func _initialize() -> void:
	var core=Core.new()
	var field=Field.new()
	var failures: Array[String]=[]
	if core.definitions.size()!=291: failures.append("source roster")
	if field.ids.size()!=271: failures.append("playable roster")
	if Roster.NON_PREDATORY_EXCEPTIONS.size()!=2: failures.append("two exceptions")
	var flyers:=0
	for id in core.definitions:
		var d: Dictionary=core.definitions[id]
		if d.flight_roster_role in ["predator","non_predator_exception"]:
			flyers+=1
			if not field.ids.has(id): failures.append("missing "+id)
		if not Roster.allows(id) and (field.ids.has(id) or d.stream_candidate): failures.append("leak "+id)
	if flyers!=16: failures.append("retained flight roster")
	field.free()
	print("P05 flight roster failures: ",failures)
	quit(0 if failures.is_empty() else 1)
