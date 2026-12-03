extends RefCounted
## Entries are OR lists of AND groups; an empty group is a starting capability.
const GRAPH := {
	"axe":[[]],
	"camp":[[]],
	"bench":[[]],
	"hammer":[["bench"]],
	"sample_quartz":[[]],
	"lens":[["bench","sample_quartz"]],
	"optics":[["lens","sample_quartz"]],
	"beacon":[["bench","optics"]],
	"kiln":[[]],
}
static func audit(graph: Dictionary) -> Dictionary:
	var marks: Dictionary = {}
	var errors: Array[String] = []
	for key in graph:
		walk(key,graph,marks,errors)
	return {"valid":errors.is_empty(),"errors":errors}

static func walk(id: String,graph: Dictionary,marks: Dictionary,errors: Array[String]) -> void:
	if marks.get(id,0) == 1:
		errors.append("Dependency cycle at "+id)
		return
	if marks.get(id,0) == 2:
		return
	if not graph.has(id):
		errors.append("Unknown prerequisite "+id)
		return
	if not graph[id] is Array or graph[id].is_empty():
		errors.append("No alternative for "+id)
		return
	marks[id] = 1
	for group in graph[id]:
		if not group is Array:
			errors.append("Malformed prerequisite group for "+id)
			continue
		for item in group:
			if not item is String:
				errors.append("Non-text identifier for "+id)
			else:
				walk(item,graph,marks,errors)
	marks[id] = 2

static func satisfied(id: String,graph: Dictionary,completed: Dictionary) -> bool:
	if not graph.has(id):
		return false
	for group in graph[id]:
		var pass_group := true
		for prerequisite in group:
			if not completed.get(prerequisite,false):
				pass_group = false
				break
		if pass_group:
			return true
	return false

static func closure(graph: Dictionary,completed: Dictionary = {}) -> Dictionary:
	var found := completed.duplicate()
	if not audit(graph).valid:
		return found
	for i in range(graph.size()):
		for id in graph:
			if not found.has(id) and satisfied(id,graph,found):
				found[id] = true
	return found
