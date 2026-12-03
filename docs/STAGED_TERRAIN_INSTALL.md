# WILDHAVEN — Stage mesh, collision and foliage before an atomic terrain swap

Follow-up to [background terrain cooking](ASYNC_TERRAIN_EDITS.md), starting at `fe80030`. Runtime changes only, in the real Chapter I campaign. The artifact registry and linked private Drive are unchanged. No changes to map, art assets, canon, save schema, or the release/acceptance status.

## Implementation

The background job still returns CPU arrays. For three- and four-chunk edits, the main thread prepares one detached chunk per process frame, including its triangle collider and deterministic foliage. Foliage samples the draft solid geometry; it does not observe or mutate the current water mask or terrain. Once all replacements are ready, a physics tick publishes the shape, water, material changes, and loaded replacements together. Old terrain remains visible and collidable during preparation. A fresh overlap check can still reject backfill, and a stale world/profile or density change frees every detached chunk instead of installing it. Single- and two-chunk edits keep their previous routes. Up to four detached chunks per pending job; these are not residents in the active physics/render tree.

## Repeated renderer measurements

Windows, Quadro P1000, Godot 4.7.2 Compatibility, 1280×720, VSync off, seed 54321. Four runs with the same [fixture](../production/chapter1-godot/tests/campaign_staged_dig.gd), 49 accepted edits per run. Toggle `--qa-unsliced-dig` to keep CPU cooking but do all resource creation in the commit tick. All corresponding operations matched geometry and collider/foliage signatures, edited sample and affected chunk counts, and wet/current behavior. In staged mode the test observed exactly four detached replacements at the corner, with original active chunks and stone balance kept while pending. Digging here uses the production brush API; this is not manual human play.

| Four-chunk digs, ms, median (A / B) | Prior installation | Staged installation |
|---|---:|---:|
| Longest process interval during each operation | 32.690 / 34.999 | 13.751 / 12.969 |
| Main-thread commit time | 25.238 / 27.226 | 5.796 / 5.513 |
| Request to committed state | 94.194 / 105.733 | 129.189 / 116.362 |

[Control A](evidence/unsliced_final_a.json) / [B](evidence/unsliced_final_b.json); [staged A](evidence/staged_final_a.json) / [B](evidence/staged_final_b.json). Per-operation timing until the simulated fixture observes the committed state is not input-to-photon. The tradeoff is less interruption to movement/rendering but around 11–35 ms more waiting for the tested large edits. The worst corner dig interval was 21.450 ms in the staged comparison; single-chunk work and streaming can still have spikes. This is not a guarantee of 60 FPS.

Reproduce: create `build/` and run Godot with `--script res://tests/campaign_staged_dig.gd -- --qa-fresh --qa-campaign --dig-tag=unique_name`. Use the normal renderer, no fixed FPS. For the sustained test substitute `res://tests/campaign_staged_soak.gd` and retain the two QA flags.

## Verification and rollback

- A [65.9-second repeated renderer test](evidence/staged_soak.json) completed 449 accepted edits and 28 rounds of moving between the coast and corner patch. Residents stayed capped at 25; the returned coast sample had 976 scene nodes each round. This does not prove a lack of native memory leaks or smoothness everywhere: the worst interval over the larger workload was 74.173 ms (p95 36.869 ms).
- **799 assertions in 26 suites** passed, including 20 lifecycle checks with a native raycast during staging and confirmation that a scene reset frees detached chunks. A separate New/Save/Continue replay passed **39** assertions.
- Windows PCK default-scene boot passed: 389,380 bytes, SHA-256 `2f00cd2ae58e972e211753ae005b04207fe15a22679946c35f170e31730093ba`. No mobile or human performance certification.

Rollback by reverting this commit or using the prior runtime scripts. No asset migration, save migration or public release.
