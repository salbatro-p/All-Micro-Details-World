extends Node3D
## Native review scene, within the official Godot project. No saves or game state.
const Kit=preload("res://art/p02/kit.gd")
const IDS=["rock_limestone", "rock_shale", "oak_tree", "pine_tree", "fern", "reed_clump", "berry_shrub", "terrain_tile", "camp_hearth", "workshop_bench", "ruin_wall", "camp_shelter", "coastal_slab", "oak_crown", "pine_crown", "field_kiln", "supply_crate", "driftwood_bundle", "quartz_outcrop", "ruin_arch_segment", "weathered_hatch", "salt_grass", "masonry_block", "camp_flame"]
func _ready()->void:
	for i in range(IDS.size()):
		var at:=Vector3(float(i%5)*4.7-9.4,0,float(i/5)*4.5-9.0)
		Kit.attach(self,IDS[i],at)
		var caption:=Label3D.new()
		caption.text=IDS[i].replace("_"," ").capitalize()
		caption.position=at+Vector3(0,.07,1.8)
		caption.rotation_degrees.x=-70
		caption.font_size=42
		caption.pixel_size=.009
		add_child(caption)
