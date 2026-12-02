# WILDHAVEN Chapter I — First Light v14

**Verdict: GO for a clearly labeled playtest. NO-GO for Chapter I completion or a competitive release.** This is a rendered polish, wayfinding and collision consistency pass, not a replacement for the release checklist. The [39-gate audit](GODOT_CHAPTER_I_ACCEPTANCE.md) still stands: 35 partial, 4 pending, 0 certified. No final ASAG page or official Chapter II gate is unlocked.

## Delivered

- Original sky shader with cloud layers and a warm/cool light split, while retaining stronger underwater fog. A beveled, patinated arch and verge chevrons give the player landmarks. Revised tree geometry and a specifically cleared forecourt sightline keep the arch visible from the tested approach without removing trunk colliders.
- Field bearing shows distance and left/right/ahead/behind for known quartz, Foundation Works, the stone arch and relevant Survey legs; it is not GPS or an instruction to cross a hazard. The start of the optional Survey no longer blanks the main objective; later survey markers are labeled as such. No save writes or schema changes from wayfinding.
- The overworld arch cap now derives native convex shapes from the five actual stone meshes. The old rectangular lintel hit empty upper corners. Closed seal, open aperture, pillars, two-way ground-level transfer and far shore behavior remain checked.

## Windows evidence

- Godot 4.7.2, Windows, OpenGL Compatibility on Quadro P1000. **431 checks, 0 failures across 15 suites**, plus successful simulated F2/F4/F6–F11 playtest-key tour, 3 GPU stills and separate exported PCK boot. v14 has 26 focused checks including read-only state, both route choices, and positive/negative front/back cap rays.
- Matched captures (same deterministic seed and camera framing, 1280×720 rendered): [v13 arch](evidence/v14-baseline-arch.jpg) vs [v14 arch](evidence/v14-first-light-arch.jpg); [v14 trail](evidence/v14-first-light-trail.jpg); [v14 coast](evidence/v14-first-light-shore.jpg). These are standing fixture captures, not player footage. Independent review caught heavy close-canopy dither over the arch; the final frame was re-rendered after tightening the fade and opening the physical canopy sightline. It is not a camera-orbit certification.
- Short matched exploratory run using the existing frame-sample script: 720 frames, 1280×720, VSYNC off, two teleports. v13 p50/p95/p99 **4.05/6.80/75.19 ms**, observed peak draw calls 1168; v14 **4.64/7.01/40.29 ms**, peak 1259. This is one sample per version, not proof of improvement, a representative FPS, or the five-minute shipping gate. Crown triangle count doubled per instance and should be profiled. PCK: 241864 bytes, SHA-256 `914448367b981b859cf8745cf28442b2316426490a4075b9328cdcecff5068bc`; launched with `--main-pack` from the build directory.
- Local no-save window **WILDHAVEN - First Light v14 Playtest (no saves)**. F8 takes you to the sealed arch, F7 to Wind Survey, F4 to Field Builder, and normal New Expedition begins in the library. Close only this window to return to the untouched v13 playtest.

## Independent review and remaining work

| Discipline | Findings and decision |
|---|---|
| Code and physics | Verified bearing sign and unchanged foot endpoints of lifted trees. Found invisible upper corners and optional compass priority. Corrected both and reran native tests. Remaining: sustained Camera3D/slope/coastal-edit tests, large-world and 1080p/mobile stress. |
| Art and UI | Better direction, framing and cloud depth. Fixed the reviewed arch occluder in the known shot and restored compact HUD visibility coverage. Repeated canopies, primitive surfaces/avatar, incomplete polished assets, layout/input/accessibility test gaps remain. |
| Animation | v13 two-link footwork retained. No v14 gait claim: test planted-foot drift and boot sinking on turning, slopes, sharp starts/stops and stairs; author and blend final animations. |
| Game design | Compass lowers friction, but it does not create another reason to build or fix discovery before the first tool. Next: one authored objective with two player-built solutions, for example ramp to a cache or screen shelter on the exposed alternate route; each should have a useful persistent result. Then run an uncoached audience playtest. No retention claim or universal approval. |

No large or externally sourced assets. Private Drive and asset registry unchanged; no external asset IDs or versions added. Only original procedural runtime visuals and small JPEG evidence; no private reference images shipped. No change to `main`, v0.3, or save formats. Rollback: keep v13 folder, or revert this single v14 commit on the production branch; no destructive reset or asset rollback.
