extends SceneTree
const Field=preload("res://flora/field_patches.gd")
func _initialize() -> void:
	var field:=Field.new()
	var failures: Array[String]=[]
	if field.ids.size()!=92: failures.append("catalog count")
	if field.matching("").size()!=92: failures.append("search coverage")
	var coverage: Dictionary={}
	for x: int in range(92):
		var i:=field.index_for(Vector2i(x,17),54321)
		if i<0 or i>=field.ids.size(): failures.append("invalid index")
		else: coverage[field.ids[i]]=true
	if coverage.size()!=92: failures.append("deterministic rotation coverage")
	if not "apple_dwarf" in field.matching("apple"): failures.append("fruit search")
	if not "carrot" in field.matching("carrot"): failures.append("vegetable search")
	if not "white_oak" in field.matching("forest"): failures.append("forest search")
	if not field.patches.is_empty() or field.study!=null: failures.append("unexpected initial instances")
	field.free()
	print("FLORA_FIELD catalog mapping failures=",failures)
	quit(0 if failures.is_empty() else 1)
