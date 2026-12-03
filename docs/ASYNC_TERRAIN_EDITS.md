# WILDHAVEN — Background preparation for cross-chunk terrain edits

This updates the real Chapter I campaign after [coastal edit profiling](COASTAL_DIG_PERFORMANCE.md), base `609cdeaf`. No canon, save format, content, asset registry, or private Drive change.

## Production behavior

- A dig or backfill that changes more than one chunk can queue one worker job. A detached state preview checks the same brush rules. The worker produces CPU-side geometry arrays, not nodes, GPU meshes, physics bodies, or mutable live world data. Ordinary single-chunk edits and a failed worker startup use the existing synchronous route.
- The game keeps the old terrain, water mask, resources and collision while preparing. The player can still move. Mesh attachment, collision, vegetation, water and material accounting update together before the next movement step on the game thread. Backfill checks current bodies again. A scene/profile replacement or changed density snapshot invalidates the result. Repeated brush inputs while one is pending are rejected; pausing defers commit, and a pending brush isn't written to a checkpoint.
- The local benchmark's `--qa-sync-dig` flag is gated behind disposable test mode. It is not a player's setting.

## Windows renderer comparison

Two runs per mode using the same test and seed 54321 on a Quadro P1000, Godot 4.7.2 Compatibility, 1280×720 with VSync off. The test opened the actual expedition and made 49 accepted edits per run, including the flooded inlet, sealing, and 12 corner digs plus 12 corner fills; 24 edits queued per async run. Across all four logs, corresponding rows match chunk count, edit count, flood count, wet/current observations and hashes of each changed mesh's complete surface arrays.

| Timing in ms (A / B) | Synchronous | Background preparation |
|---|---:|---:|
| Median longest process interval for a four-chunk dig | 86.240 / 82.759 | 32.527 / 32.505 |
| Worst of those intervals, four-chunk digs | 101.788 / 85.564 | 38.154 / 36.523 |
| p95 longest process interval, all 49 edits | 89.859 / 83.954 | 33.110 / 36.260 |
| Median request to visible-update frame, four-chunk dig | 86.240 / 82.759 | 82.017 / 95.663 |

[Sync A](evidence/terrain_sync_a.json) / [B](evidence/terrain_sync_b.json), [async A](evidence/terrain_async_a.json) / [B](evidence/terrain_async_b.json). Reduced stalls, **not** a consistent reduction in the time for the hole to appear, and not a 60 fps guarantee. The maximum recorded interval across all async edits was 41.314 ms. The sample is short and on one machine; no long-session, mobile or release gate is certified. In the raw breakdown, the async path installs prepared meshes directly, so `chunks_ms` excludes those installs; `install_ms` includes them and can overlap `misc_ms`. Compare process intervals and response time across modes.

[Benchmark script](../production/chapter1-godot/tests/campaign_async_dig.gd): create a local `build/` directory and run `--script res://tests/campaign_async_dig.gd -- --qa-fresh --qa-campaign --dig-tag=unique_name` with the normal renderer. Add `--qa-sync-dig` for the synchronous control. The timing is a process-frame proxy, not input-to-photon.

## Verification and rollback

- **794 checks across 26 native suites** passed in isolated Windows settings. This includes 15 lifecycle checks for actual X-key routing, native raycasts, pause, save gating, occupied backfill and stale work across an expedition reset. Also passed **39 New/Save/Continue checks** in separate processes.
- Independent exported pack default-scene boot passed (387,764 bytes; SHA-256 `3be251d3f38e823a1e76e14a1bfedd2a45dcb3cf0bf67c8beb1b85ae95c0983a`).

No public release. Roll back by reverting this commit or restoring the three previous runtime scripts and removing the newly introduced terrain worker script/UID if unused. No migration. Next performance work: budget mesh/collider attachment and foliage installation without exposing half-committed edits, then run longer release profiling.
