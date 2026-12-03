# WILDHAVEN main campaign — Windows terrain profiling and optimization

Revision under investigation: `12b0550599f284ccd87175605567f904fb76029e`. The current change optimizes the actual default campaign, not a new playable prototype. Code and diagnostic runs are private. **This is a targeted performance improvement, not certification of WC-T15 or a frame-rate guarantee.**

## Setup and comparison

Windows, Intel Core i7-8850H / NVIDIA Quadro P1000, Godot 4.7.2 OpenGL Compatibility, 1280×720, VSync off, seed 54321. Four separate runs: two before and two after. Each starts the real main campaign through New Expedition with the intro skipped and a test-only profile. The renderer is live; no fixed-FPS shortcut. A warm-up allows chunks to settle. The same fixture covers forest rendering, 16 controlled adjacent boundary crossings (80 chunk creation calls), five real digs, one deck placement and an isolated checkpoint rehydrate. The crossings set a reproducible position on either side of a boundary, so this stresses residency and is not a claim about a five-minute player's route. The separate two-process campaign regression verifies the user-facing Continue path. Hardware timer queries are sampled every 12 frames. Godot static allocator and renderer memory are *not* operating-system working-set or whole-board VRAM measurements.

| Metric | Before A / B | After A / B |
|---|---:|---:|
| Steady forest frame p95 | 5.812 / 5.843 ms | 5.839 / 5.735 ms |
| Stream churn frame p95 | 35.119 / 35.097 ms | 10.906 / 11.178 ms |
| Stream churn frame p99 | 64.159 / 63.073 ms | 11.547 / 15.267 ms |
| CPU chunk creation median incl. collision + foliage | 29.267 / 29.303 ms | 4.980 / 5.080 ms |
| Stream churn GPU time p95 | 5.626 / 5.657 ms | 5.630 / 5.660 ms |
| Stream churn sampled draw-call p95 | 1,582 / 1,582 | 1,582 / 1,582 |
| Stream churn peak sampled Godot static memory | 77.722 / 77.722 MiB | 77.738 / 77.738 MiB |
| Worst measured digging remesh (five digs/run) | 122.292 / 128.604 ms | 87.938 / 95.866 ms |
| Synchronous Continue world load (one sample/run) | 51.851 / 51.229 ms | 26.638 / 29.400 ms |

Raw results: [before A](evidence/campaign-perf-before_a.json), [before B](evidence/campaign-perf-before_b.json), [after A](evidence/campaign-perf-after_a.json), [after B](evidence/campaign-perf-after_b.json).

## Interpretation and change

The rendering workload stayed approximately unchanged. The long frames track CPU work creating terrain, not a demonstrated GPU bottleneck. No visual quality setting was lowered; no shadow, instancing, LOD, threading or world-size change is part of this patch. Two exact-work reductions:
1. [Height mesh](../production/chapter1-godot/physics/height_mesh.gd) samples each chunk lattice point plus one shared stencil border once. Each position, normal and vertex color is prepared once, and the same two triangles per cell are emitted as index arrays. It replaces repeated terrain evaluation and per-triangle vertex submissions.
2. [Volume mesher](../production/chapter1-godot/volume.gd) stores samples contiguously, reuses its corner arrays and builds positions only for cells containing both air and solid. Same density rule, extraction order, colors, topology and normals. Storage of simulation data, world seed and saves is unchanged.

This cut the normal-chunk median by about 83% and the boundary-stress p95 by about 69% on this PC. Dig still produced ~88–96 ms remesh spikes, which remain visible; the important follow-up is segmenting/caching dense edits or planning off-thread, then verifying collision safety at edit boundaries. Android, thermal/long-session stability, process-wide RAM and uncoached playtest preference were not measured.

## Reproduce and rollback

Benchmark: [campaign_performance.gd](../production/chapter1-godot/tests/campaign_performance.gd), run Godot with `--script res://tests/campaign_performance.gd -- --qa-fresh --qa-campaign --profile-tag=your_tag` (not headless, not fixed FPS). [Timing probe](../production/chapter1-godot/tests/campaign_perf_probe.gd) subclasses the main script only in the test. The probe runs on the parent revision for the two original measurements.

- **33 mesh-fidelity checks**: exact visible triangle positions and winding against the same original SurfaceTool representation, normals on border samples, and exact edited mesh arrays (positions, indices, normals, colors) across 3 seeds. The old volumetric version is test-only. **762 native regression checks** across 25 suites incl. the 33, plus **39** independent New/Save and Continue assertions. The optimized default-scene PCK booted independently. QA checks used isolated slots.
- Local PCK size: 381,244 bytes. SHA-256 `243abb683a84a19a1bf84b5c6d9bbe998ae05c43027518e3f8a8985c77db4bd3`. No runtime assets added or imported; private Drive and asset registry unchanged. To roll back, restore the earlier source/build or revert this commit. Save data format unchanged.
