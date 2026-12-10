# World kit unified catalog and placement gate

The registry references the existing P02 manifest plus the new rock expansion. All approval flags are false; this does not change runtime approval or the legacy project's current visual use. The world planner is a deterministic, seed-driven, chunk-independent placement module. It reserves roads (segment corridors), entrances and resource/building footprints (disks), and filters by biome, slope and moisture. Each layer's radius cap mathematically prevents same-layer candidate overlap; reserve previous layers explicitly for cross-layer clearance. For real terrain, the caller must provide the game's authoritative surface sampler, including water exclusion and changed/digged geometry. Never place gameplay resources through this planner; retain their established coordinates and state identifiers.

Run the native gate:
```
godot --headless --path . --script res://art/p02/qa/scatter_plan_gate.gd
```
The native gate is written but not executed in this session. Rendering helper calls the existing Kit.batch MultiMesh and LOD implementation for explicitly non-solid decoration; not enabled in campaign. Native screenshots and profiler comparisons still required. Existing Kit.batch uses batch-level LOD switching, so chunk size must be profiled.
