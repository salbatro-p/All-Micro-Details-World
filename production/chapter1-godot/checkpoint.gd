extends RefCounted
const State = preload("res://state.gd")
var revision := 0
var folder := "user://chapter-one"
var current_slot := -1

func save_data(state: RefCounted) -> bool:
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return false
	var slot := 1 if current_slot == 0 else 0
	var next := revision + 1
	var dest := folder.path_join("slot%d.json" % slot)
	var temp := dest + ".new"
	var payload := JSON.stringify({"revision": next, "state": state.snapshot()})
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"hash": payload.sha256_text(), "payload": payload}))
	file.flush()
	file.close()
	if int(read_slot(temp).get("revision", -1)) != next:
		return false
	if DirAccess.rename_absolute(temp, dest) != OK:
		return false
	revision = next
	current_slot = slot
	return true

func read_slot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() > 16000000:
		return {}
	var data: Variant = JSON.parse_string(f.get_as_text())
	if not data is Dictionary or not data.get("payload") is String:
		return {}
	var body: String = data.payload
	if body.sha256_text() != data.get("hash"):
		return {}
	var value: Variant = JSON.parse_string(body)
	if not value is Dictionary or not State.new().natural(value.get("revision"), 2147483647) or not State.new().restore(value.get("state")):
		return {}
	return value

func load_data(state: RefCounted) -> bool:
	var result: Dictionary = {}
	for position in range(2):
		var other := read_slot(folder.path_join("slot%d.json" % position))
		if int(other.get("revision", -1)) > int(result.get("revision", -1)):
			result = other
			current_slot = position
	if result.is_empty() or not state.restore(result.state):
		return false
	revision = int(result.revision)
	return true
