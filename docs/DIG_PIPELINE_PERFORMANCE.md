# WILDHAVEN — Campaign digging and collision performance

This follow-up starts from [the first main-campaign terrain optimization](MAIN_CAMPAIGN_PERFORMANCE.md), commit `6804b0b`. It improves actual digging in the existing campaign; no separate game or rules change. It is a scoped Windows diagnostic, not a desktop or mobile release-performance certification.

## What caused the remaining stalls?

Two runs on the same Windows i7-8850H / Quadro P1000, Godot 4.7.2 Compatibility, 1280×720 with VSync off. The integrated campaign runs with a fixed seed and a disposable profile. The renderer measures the elapsed time from each production remesh call to the next process frame. The fixture makes **44 successful digs per run** with accumulating edits, including shared chunk boundaries. The probe separately records time inside the live water-graph rebuild, chunk rebuild, collision/foliage installation (a subset of chunk time), and remaining work. It does not simulatedly walk at a human pace or certify streaming across a whole map.

| Same 44-dig workload | Before (A / B) | Final (A / B) |
|---|---:|---:|
| Median synchronous edit | 84.610 / 83.220 ms | 31.091 / 36.011 ms |
| p95 synchronous edit | 170.516 / 162.543 ms | 57.954 / 80.171 ms |
| Worst synchronous edit | 188.722 / 192.471 ms | 96.513 / 99.440 ms |
| p95 time to next process frame | 175.353 / 167.777 ms | 61.507 / 85.008 ms |
| p95 water rebuild in this fixture | 2.214 / 1.922 ms | 1.318 / 1.944 ms |
| Number of chunk rebuilds | 82 / 82 | 65 / 65 |

This fixture did not flood a connected pool (water cells remain zero); the low water rebuild times here cannot be generalized to flooded worlds. Separate native ocean and coastal tests passed. The largest remaining spikes involve four genuinely changed volumes at a corner; they were not hidden or delayed by the fix. No FPS or input-latency guarantee.

## Changes

1. **Sparse density assembly and vertical masks**: for smaller edit sets, build the canonical column baseline once, apply only local edited world samples, and keep positive-density bitmasks. Four column masks identify cubes with a solid and an air corner before allocating any geometry. The six tetrahedra, vertex order, winding and density rules are untouched. Above a bounded sparse scan threshold, use exact local voxel lookups instead of scanning the entire world edit set per chunk. Color calculation is shared across the three vertices of each face.
2. **Exact affected-chunk set**: successful production dig/backfill returns the chunks owning the changed vertices, including both sides of a shared border; rejected edits clear the result. The normal input handler rebuilds just those chunks. Tooling without a change set keeps the conservative old neighborhood fallback.
3. **Safety:** still synchronous in the existing accepted edit transaction; no frame can use a new empty mesh with an old collider or walk on an uninstalled chunk. Material accounting, canonical protected-site rules, save schema, and water/flood code are unchanged. Maps, art and runtime asset registry are unchanged.

The [mesh-only trial A](evidence/dig_after_a.json) / [B](evidence/dig_after_b.json) isolated step 1, giving p95 83.122 / 82.187 ms before step 2. [Baseline A](evidence/dig_before_a.json) / [B](evidence/dig_before_b.json); [final A](evidence/dig_final_a.json) / [B](evidence/dig_final_b.json). Timing varies with scheduling; treat ranges as measured runs, not guaranteed limits.

## Verification and reproduction

[Profiler](../production/chapter1-godot/tests/campaign_dig_profile.gd): run Godot with `--script res://tests/campaign_dig_profile.gd -- --qa-fresh --qa-campaign --dig-tag=your_tag`, windows renderer on, without fixed FPS. The test only exercises fixture data. Reports separate collision/foliage (already included in chunk time to avoid double-counting), water, total and observed next process frame.

- **50 geometry/ownership checks** incl. exact older edited arrays, dense/sparse paths, signed seams, successful dig/fill receipts, and rejected edit cleanup; **779 native assertions** across 25 suites including those 50, and **39** separate New/Save/Continue assertions. Existing coastal and native tunnel tests pass. No actual Android or long-session certification.
- Independent default-scene Windows pack boot passed: **382,972 bytes**, SHA-256 `33211a1fca6706bfd1f38adbc4a4ae2b53ea987f188688f517e0ab33a7938364`. No external assets; private Drive and registry unchanged. Package remains local. Roll back by reverting the commit or using the previous verified workspace sources; do not alter save files.
- Next technical gate: actual flooded scenarios and frequent four-chunk corners, followed by staged volume cooking with atomic visible/collider install if stalls remain. Async streaming and mobile release performance are not implemented or claimed by this patch.
