extends Node3D
# Isolated native review; no save system and no changes to the campaign.
const Kit = preload("res://art/p02/kit.gd")
func _ready() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/p02/rock_expansion_catalog.json"))
	var i: int = 0
	for asset: Dictionary in data.assets:
		var at := Vector3(float(i % 4) * 6.5 - 9.75, 0.0, float(i / 4) * 7.0 - 7.0)
		if not Kit.attach(self, str(asset.id), at):
			push_error("Missing P02 candidate: " + str(asset.id))
		var label := Label3D.new()
		label.text = str(asset.id).trim_prefix("p02r_").replace("_", " ")
		label.position = at + Vector3(0.0, 0.12, 2.8)
		label.rotation_degrees.x = -70
		label.font_size = 48
		label.pixel_size = 0.011
		add_child(label)
		i += 1
