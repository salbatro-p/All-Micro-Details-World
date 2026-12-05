# One authoritative WILDHAVEN version — owner direction, 2026-12-05

Every project starts with a review of all existing versions. Identify their unique useful changes, compare against the current baseline, integrate compatible verified improvements into one strongest coherent version, and retire competing launch paths. Keep history and immutable backups; do not blindly merge, duplicate projects, delete data, or promote untested art. Future agents must follow this before new feature work.

## Audit
Compared all ten historical branch heads to main baseline 1a8b252acc6b265d1d0b1d0dab0eb733bd75ee2c using GitHub compare. Every branch is strictly behind, zero ahead; no missing branch commits. This proves ancestry, not semantic equivalence of every file after subsequent edits.

| Historical branch | Commits ahead | Behind |
|---|---:|---:|
| chapter-i/godot-production | 0 | 245 |
| design/asag-hybrid-v08 | 0 | 305 |
| design/pmws-v07 | 0 | 306 |
| design/qa-v081 | 0 | 304 |
| design/world-core-v06 | 0 | 307 |
| implementation/chapter1-spike-01 | 0 | 301 |
| implementation/chapter1-spike-02 | 0 | 296 |
| implementation/chapter1-spike-03 | 0 | 290 |
| implementation/native-godot-foundation | 0 | 285 |
| review/player-pass-v24 | 0 | 241 |

No merge needed; keep historic branches read-only in practice, no permission or ref deletion. Only main and production/chapter1-godot are active.

## Asset selection
Registry inspected: 23 entries, including reference/evidence/source archives, not 23 games. Coastal v1.0: 7 assets, 3937 triangles, nine maps. v1.1: 8 assets, 11713 triangles, identical maps, improved branches, grass, ferns, blooms. Select v1.1 exclusively for owner private play; v1.0 retained for regression only. No final runtime clearance: native visual/performance gate pending.

Anfa v0.2/v0.3 sculpture, v0.4 UV, v0.5 painterly materials, v0.6 rig, v0.7 motion (exact native review tested), v0.8 Blender reconstruction (deformation/grip failure), v0.9 consolidated correction (79818 triangles vs 91466; same 61 joints and ten clips; fewer sampled deformation failures, but no native test). Select v0.9 as sole forward art candidate, preserve v0.7 as known regression reference, leave current baseline avatar in actual owner play until v0.9 integration, grip/sole/animation gates pass. Do not combine meshes or weights blindly. No rights or runtime_allowed change. No claim of full character/environment native integration.

## Unified launch
One root entry: PLAY-WILDHAVEN.cmd. When the exact v1.1 ZIP is present in Downloads or beside the launcher, it chooses the verified private art automatically; ZIP drag/drop also supported. Missing kit clearly announced; standard art runs with normal saves. Explicit --baseline runs standard art. Incorrect kit fails closed. Old coastal command forwards to canonical launcher as compatibility alias; not a competing version. The same source is copied into a disposable review workspace to isolate unreleased assets, with persistent owner-only v1.1 save namespace WILDHAVEN-ENV-REVIEW-owner. Normal checkpoints and previous randomly named review saves are not migrated or overwritten. Do not run concurrent owner review sessions. QA retains unique namespaces; v1.0 historical review retains random namespace.

## Acceptance / rollback
Source and compare audit only; actual Windows launch, v1.1 material import, five paired seed captures and performance, owner save/Continue twice, baseline save preservation, and candidate v0.9 rig/contacts remain required. No AAA certification. No new asset binaries or Drive changes. Roll back scoped source changes; preserve all save directories and immutable archives.


## Owner follow-up — default main graphics
The preceding isolated owner play policy is superseded for new owner launches: use the normal canonical project with exact v1.1 GLB/maps via the root launcher. No new save profile. Normal launch without the kit still has the enhanced built-in environment. Historical private review/testing namespaces are retained, not migrated. Owner authorizes private development use, not public release or final art approval. No new branches.


## Fresh native environment audit — 2026-12-05
Main baseline 4dcd8f8, all ten current historical branch heads rechecked with complete local history: all ancestors, zero ahead. No merge or branch change. The same canonical project now has source-generated detailed crowns/needle sprays and batched distant terrain; retained v1.1 kit supplies its existing additional meshes/maps. Five matched seed captures, native regressions, original save preservation and explicit performance/art limits are recorded in [environment verification](ENVIRONMENT_NATIVE_20261205.md). No parallel game project or new binary asset was created.
