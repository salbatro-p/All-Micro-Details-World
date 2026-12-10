# P02 rock expansion — candidate gate

Baseline: 8db58909f7d3018a708b2a9115d489840d37f609. This additive package deliberately does not modify the active world, saves, gameplay colliders or existing P02 manifest. Eleven new original profile-based rock meshes have three explicit LODs each (33 glTF resources), geometry-driven seams, distinct aspect ratios and reuse existing P02 PBR materials. They are **not** individually hand-sculpted or visually approved. Four pre-existing rock IDs are rock_limestone, rock_shale, coastal_slab, quartz_outcrop. Thus there are 15 rock-family candidates, not 15 accepted production assets.

Static generation checks: finite nonzero triangle area; decreasing triangle counts; normalized common bounds per LOD. Native import, material appearance, collider fit and performance are NOT verified.

Run from official Godot project:
```
godot --headless --path . --editor --import
godot --headless --path . --script res://art/p02/qa/rock_expansion_gate.gd
godot --path . res://art/p02/rock_expansion_gallery.tscn
```
Gallery is for geometry inspection only, not a before/after world capture. Convex shapes are test candidates: concave rocks may require compound hulls. Preserve gameplay colliders and IDs during eventual integration; only approved visual variants may replace active models. Native before/after fixed cameras, overlap checks, save regression, profiler measurements and art review are mandatory.

Remaining P02: eight terrain families (current terrain maps cover moss, soil, stone), four tree species with genuine variants/growth stages/dead/stumps, secondary vegetation, at least 25 props, deterministic placement, in-world integration and matched native evidence. No final acceptance claimed.
