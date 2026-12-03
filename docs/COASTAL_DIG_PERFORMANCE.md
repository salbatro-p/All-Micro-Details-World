# WILDHAVEN — Sea-connected excavation and four-chunk timing

Follow-up to [the dry/seam digging pass](DIG_PIPELINE_PERFORMANCE.md) (`3329e9b`). Scope: the default Godot Chapter I campaign. Gameplay rules, mesh/collision swap timing, saves, art, and registry stay the same. Drive unchanged; no runtime asset edits or uploads.

## Reproduction

Two runs per revision on Windows, Quadro P1000, Godot 4.7.2 Compatibility, 1280×720, VSync disabled, seed 54321. [Fixture](../production/chapter1-godot/tests/campaign_coastal_dig.gd) opens New Expedition and skips the intro on disposable data. In the project directory with a `build/` folder, run Godot with `--script res://tests/campaign_coastal_dig.gd -- --qa-fresh --qa-campaign --dig-tag=unique_name`, using the normal renderer without fixed FPS. Times cover the production remesh path directly; they do not measure human-input latency.

Each run issued 49 accepted edits: one isolated dry-basin dig, 12 inlet cuts and 12 seals, then 12 corner digs and 12 corner fills. Inlet cuts reached **41 flooded cells** and caused temporary inlet current; sealing disconnected the basin. All four compared runs matched per-operation chunk counts, edit counts, flooded counts and wet/current probes. The corner sequence touches four loaded chunks at (16, 31).

| Timing in ms (A / B) | Base | Final |
|---|---:|---:|
| Flood rebuild median, open inlet | 7.271 / 7.317 | 2.622 / 2.670 |
| Whole edit median, open inlet | 32.897 / 31.056 | 23.738 / 25.730 |
| Whole edit median, four-chunk dig | 86.829 / 93.493 | 77.087 / 82.306 |
| Next process frame median, four-chunk dig | 90.434 / 97.239 | 80.208 / 85.732 |
| Whole edit p95, all 49 edits | 88.105 / 114.836 | 78.614 / 89.355 |
| Worst whole edit | 91.002 / 115.786 | 86.485 / 103.637 |

[Before A](evidence/coast_pre_a.json) / [B](evidence/coast_pre_b.json); [final A](evidence/coast_final_a.json) / [B](evidence/coast_final_b.json). The final build can still stall visibly on four-chunk digs (worst measured next-process interval 109.750 ms). This is not long-session, mobile, or release certification.

## Implementation and verification

- Same coastal graph and passability thresholds. Density samples are cached only inside a synchronous flood rebuild. The cache is cleared before returning; later movement and terrain probes read live state.
- The Marching Tetrahedra mesher reuses solid/air corner splits for the 256 sign masks, preserving tetrahedron order, interpolation and winding. No background mutation or delayed collider swap.
- **779 checks in 25 native suites** passed, including 50 mesh/ownership checks (exact edited vertex, index, normal and color arrays against reference), 19 coastal checks (render mask, wet/dry movement and reload), and native collision checks. **39 more New/Save/Continue checks** passed across independent Windows processes.
- An independent default-scene Windows export pack booted: **383,644 bytes**, SHA-256 `390e12c5b34c7c81e242dd0cf622437d9accee93bce873aebf43a233e0e54f71`. No public release. Roll back by reverting this commit or restoring the two previous runtime scripts. No save migration.
- Gate status unchanged. Next performance bottleneck: CPU geometry work at four-chunk corners; isolate a worker-safe preparation stage without exposing stale collision or allowing results to cross world/profile changes.
