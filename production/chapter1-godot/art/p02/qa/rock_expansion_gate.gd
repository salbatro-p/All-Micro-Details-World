extends SceneTree
const Kit = preload("res://art/p02/kit.gd")
var failures := 0
func check(ok: bool, message: String) -> void:
	print("P02_ROCK ", message, " ", "PASS" if ok else "FAIL")
	if not ok:
		failures += 1
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/p02/rock_expansion_catalog.json"))
	for asset: Dictionary in data.assets:
		var id := str(asset.id)
		var previous := 2147483647
		var bounds := AABB()
		for level in range(3):
			var mesh := Kit.combined(id, level)
			check(mesh != null, id + " import " + str(level))
			if mesh == null:
				continue
			var count := 0
			for s in range(mesh.get_surface_count()):
				var a := mesh.surface_get_arrays(s)
				var indices: Variant = a[Mesh.ARRAY_INDEX]
				count += int((indices.size() if indices != null and not indices.is_empty() else a[Mesh.ARRAY_VERTEX].size()) / 3)
				check(not a[Mesh.ARRAY_NORMAL].is_empty() and not a[Mesh.ARRAY_TEX_UV].is_empty(), id + " normals/UV")
			check(count == int(asset.lods[level].triangles) and count < previous, id + " triangle budget")
			previous = count
			if level == 0:
				bounds = mesh.get_aabb()
			else:
				check(bounds.position.distance_to(mesh.get_aabb().position) < 0.005 and bounds.size.distance_to(mesh.get_aabb().size) < 0.005, id + " stable bounds")
			if level == 2:
				var shape := mesh.create_convex_shape()
				check(shape != null and shape.points.size() >= 4, id + " convex review shape")
	print("P02_ROCK failures=", failures)
	quit(1 if failures else 0)
