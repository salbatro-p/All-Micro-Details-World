# P05 — Wildlife & Living Ecosystem / foundation candidate
Additive in the canonical Chapter I project. The current campaign boar/deer remain untouched; the atlas's candidate release flags are unchanged. This is a decision kernel, not a completed autonomous ecosystem or a final art delivery.

Five catalog-linked behavioral profiles: roe deer, wild boar, red fox, common raven, Eurasian otter. These are candidates for woodland/grassland/mountain/river/coast, not a claim of approved geographic distribution. Existing candidate GLBs remain untouched. Numerical values are illustrative gameplay tuning, not zoological measurements. No extinct spawns.

Implemented: profile data, activity windows, perception calculation with caller-supplied line of sight, needs/stamina, threat-sensitive shared state decisions, defensive warning, conditional predation, distance-based tick intervals, local steering probe and evidence gate. Native fixture script is included but has not been executed. No world adapter calls this kernel yet. It has no save side effects.

Remaining integration: world adapter with actual ray queries, event-based hearing, spatial neighbor grid, group cohesion/separation, terrain/medium checks and global pathfinding with bounded repaths, population persistence, water/air locomotion, collision, tracks and audio, pooling, notebook integration and save migration. Rebuild/review boar and deer artistically: anatomy, sculpt, retopology, UVs, textures, rig, clips, foot contact, LOD; do not classify existing candidate assets as final. Verify candidate regional placement with ecological review. Keep all release flags off until tested.

Native gates:
- godot --headless --path production/chapter1-godot --editor --import
- godot --headless --path production/chapter1-godot --script res://wildlife/ecosystem/test_decision_kernel.gd
- godot --headless --path production/chapter1-godot --script res://tests/wildlife_test.gd
- full existing suite, then actual gameplay near trees, buildings, slopes, coast and water; measure CPU and frame p95/p99 with equal seed and 10/50/100 agents, compare ABBA baseline. No runtime measurements or art approval claimed.
