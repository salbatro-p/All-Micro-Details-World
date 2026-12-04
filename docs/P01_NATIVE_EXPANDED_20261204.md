# P01 packet 27 — expanded native validation and measured polish

Continuation of [packet 26](P01_NATIVE_PLAYTEST_20261204.md), baseline main `077c9c78f86d9da370ceb3158462efad248f6412`. Same canonical checkout and installed Windows PC: Godot 4.7.2 `ed1daf0bf`, NVIDIA Quadro P1000 / driver 555.99, Intel i7-8850H. No other game project, permanent branch, normal-save launch or source GLB replacement. Exact external v0.7 SHA-256 remains `cc04807b8f5510e12af8b61355804a315a98d8aa02eef3f10cc965dcc721e985`.

## Controls, collision and progression

Added opt-in `native_qa.py --extended`: the original 18 suites plus 16 additional current-main suites covering contact routes, object collision, presentation, spatial integrity, coastal flow, mesh fidelity, asynchronous terrain, stone relay, relay chart, lantern approach, continuous shore replay, calibration, camera contact, first light, foundation commissioning and modular construction. Historical pilot scenes and capture-only scripts are not counted as current-game suites.

Initial extended execution found four stale fixtures. They expected an old `Press 1` prompt, a superseded opening camera framing, a previous mineral marker height, or time passage from uncapped render-frame counts. Foundation gathering also teleported inside resource solids and blindly issued three hits even though quartz needs two. Corrected the fixtures to use visible/reachable legal approaches, assert the actual selected target, use the existing hardness rule, and wait actual physics/time intervals. Recipe costs, reach limits, terrain, collision, item rewards and progression requirements remain unchanged. The real E interactions, real Field Kit/Works buttons, typed network commissioning and checkpoint semantics still run. Original red logs are retained in private evidence.

An actual UI defect was separate from those fixtures: turning exploration hints off left the old objective visible until the next UI tick. Apply the existing UI refresh immediately after the preference changes. The seed fixture now asserts both the initial hints-on state and immediate hints-off behavior.

Native stress initially completed its operations but failed the strict engine-error check at exit. Verbose readback identified an orphan `soundscape.gd` Node, its script and native class. Six instrumented fixtures instantiated the production root (which creates that Node in a member initializer), then replaced its script before `_ready()` could parent the Node. Instantiate the instrumentation subclass directly, with the same root name; the current main.tscn is a childless Node3D with chapter.gd. No normal-game audio or physics change. Re-run all six affected renderer diagnostics; retain initial error logs and reject missing reports or any exit resource error.

**Final extended result:** **1198 checks, zero failures, 37/37 jobs** (import, 34 suites and separate writer/reader). The final complete run is `20261204T122231224013Z`; original failing runs and corrected selected rerun remain in the evidence. Private exact-asset fixture: **70 checks, zero failures** (`anfa-20261204T122256961220Z`).

## Five-seed native routes

`tests/seed_playtest.gd` drives the actual motor through native input actions and keyboard events. Each seed starts with an empty pack, walks continuously from spawn to driftwood/flint/reeds, crafts the paid axe through the actual UI, re-approaches bark for three accepted impacts, builds the paid camp, follows the lower coastal bypass to the lookout, then follows the exposed ridge to the inlet. It tests both shoulders and bounded resident chunks. No route teleport, inventory grant or increased reach. New/recipe buttons are invoked programmatically; this is scripted coverage, not independent human discoverability.

`tools/seed_playtest.py` creates an isolated temporary source copy, verifies the private GLB before import, rejects engine errors/missing positive summaries/incorrect JSON, records source hashes and uses a fresh random user-data namespace. `--baseline` explicitly selects the original avatar. `--headless` is accelerated functional coverage only, never GPU performance evidence. Evidence directories cannot overwrite a completed run.

**Final real-renderer results at 1920×1080:** **5/5 seeds, 240 checks, zero failures**, with no candidate fallback during recorded routes. Final sequential run: `controlled-candidate`; real 1920×1080 OpenGL, no other QA Godot workload running.

| Seed | Checks | p50 / p95 / p99 / max frame ms |
|---|---:|---|
| 54321 | 48, zero failures | 9.310 / 15.982 / 22.963 / 261.228 |
| 100579 | 48, zero failures | 9.478 / 16.102 / 22.203 / 86.405 |
| 29764 | 48, zero failures | 10.639 / 17.109 / 35.310 / 401.661 |
| 8063 | 48, zero failures | 9.508 / 16.568 / 21.380 / 99.409 |
| 29774 | 48, zero failures | 9.480 / 15.861 / 22.950 / 90.431 |

Final 50 settled foot observations: minimum actual clearances **1.805–3.579mm**, all 15,000 native ground rays hit. These observations are narrowly scoped to the five recorded checkpoints per seed.

At five settled checkpoints per seed, every one of the 300 vertices in each sole is independently skinned and ray-tested against native terrain. These are 50 settled foot observations / 15,000 rays, not continuous all-motion/all-terrain certification. Grip readback is explicitly a palm proxy plus wrist angle; it does not certify finger/handle intersection.

An under-load seed run exposed an additional fixture race: multiple physics catch-up ticks occurred before the queued I event and menu construction completed. The actual capture showed the kit opening after recipe inspection. Wait for render/input-dispatch turns before asserting the real kit, and fail early if it is absent. The quiet final five-seed run passes; an accelerated headless fixed-fps-5 route also passes, exercising several physics ticks per dispatch. No game input/reach/cost rule was altered to conceal a failure. Under-load frame timings are retained but excluded from the sequential comparison.

## Observed foot defect and correction

The first cross-seed surface review found the candidate hovering at the opening of seed `100579`: minimum actual terrain gaps **22.581 / 16.644mm**. The original ankle tangent-plane check reported only about 2–3mm. The shoe footprint straddles different terrain triangles, so a good tangent-plane result was insufficient. A first bounded downward allowance alone reproduced the failure and was rejected.

At planted rest, including stationary tool use, sample the native floor under the actual weighted sole, then hold that plane stable through refinement. Permit at most 30mm downward visual correction and reserve fixed-length leg reach; retain the existing 80mm upward bound. Walking/running swing clearance, physical capsule, authoritative boot/tool transforms and saves are unchanged. The seed gate was tightened from an exploratory -10/+30mm interval to **±10mm**; it was not loosened after finding the defect.

Headless reproduction after the correction: opening `100579` now **3.139 / 2.672mm**, with all 300 rays per foot hitting native ground and no fallback. The final five-seed renderer run confirms the corrected contact; see the table above.

## Performance and exact surface evaluation

The sole evaluator rebuilt every binding in a 61-joint skin, even though most have zero influence on that sole, and repeatedly queried the same global transform. Cache the nonzero binding map once during verified import, evaluate only used bindings/weights, and reuse the global transform within an evaluation. Every original weighted vertex remains in the minimum calculation; no geometry, texture, LOD or simulation quality reduction.

Independent original evaluator comparison across ten actual playback states and two normals per foot: 40 paired evaluations, clearance agreement below one micrometre. One same-process sample fell from **37.472ms to 23.780ms** total, approximately 36.5% less CPU work for that function. This is not a 36.5% whole-game FPS claim. The final native fixture requires 70 positive checks, including playback, parity, contact bounds, both axe hands, hammer, swim, no fallback flicker and restoration.

**Final 1080p traversal timings and 720p terrain/build/save stress:** Final five-seed frame intervals are in the table above; baseline default-avatar seed 54321 p50/p95/p99/max = **9.004/12.242/14.653/84.446ms**. The private candidate still costs more and long stalls remain; no blanket 1080p60 or shipping-performance signoff. Native 720p terrain/build/save benchmark: zero fixture errors. Independent foundation checkpoint writer/reader recovered revision 1 after deliberately corrupting the newer isolated slot. Timed terrain/water stress: **66.761s, 23 cycles, 369 operations**, errors zero, peak staged chunks 4, resident chunks 25; same-position node range 1367–1367. Full JSON records CPU/render setup, draw calls, memory and phase timings. GPU timer availability is reported rather than invented. Debug desktop runs use vsync off; captures and settled surface probes are excluded from route intervals. OS scheduling, shader/streaming hitches and background desktop work remain relevant. A p95 below budget in one short route does not establish the 30-minute shipping/device gate.

## Graphics review and remaining gates

The [prior GitHub and private library audit](P01_NATIVE_PLAYTEST_20261204.md#owner-requested-github-graphics-audit) still applies. Approved direction is original painterly cinematic 3D with authored silhouettes, materials and anatomy; the actual scene still contains procedural low-detail art. Shader/atmosphere passes are integrated. The registered environment and material folders were empty. No evidence supports a finished environment kit lost by the owner's merge.

These fixes do not create a finished sculpt, topology, expressions, hair, clothing or environment kit. Blender was not found. Private candidate remains below the owner references; deep duck/mantle still use the deliberate fallback. No physical gamepad, Android device test, independent first-time-player sample, professional art approval, full nine-age completion or 39-gate certification. Sound tests do not replace actual audio audition. Keep the default avatar and all registry `runtime_allowed=false`; no AAA or release promotion.

## Evidence, preservation and rollback

Private immutable `ANFA_NATIVE_PLAYTEST_EVIDENCE@v0.7.2`; actual Drive ID, byte count, SHA-256 and verified readback are pinned in the registry and asset changelog. Source hashes identify tested dirty-tree content independently of the base commit recorded by runners. All 63 pre-existing untracked paths retained; all 144 normal user-data files unchanged by SHA-256. Connector exposes no account quota; browser capacity check stopped because URL verification failed. No paid storage, public sharing or upgrade. Retain old Drive versions and original model/reference bytes. Roll back by reverting this packet's scoped Git changes, without deleting evidence, normal saves or user files.

The private bundle includes `foot-before/foot.png` and `foot-after/foot.png`: identical native diagnostic camera, seed 100579, 1280×720, unchanged source GLB. Before uses the previous committed solver in a temporary copy; after uses this packet's solver. Both include independent all-vertex readbacks. They demonstrate the contact correction, not finished shoe topology or art approval. All six affected instrumentation diagnostics and independent checkpoint writer/reader pass without the initial exit leak. Timed stress held 1,367 nodes at the same coast position across 23 cycles; this is a 66.761-second observation, not indefinite leak certification.

Reproduce from the canonical project, with the actual installed executable and an external exact asset:

```text
py tools/native_qa.py --campaign --extended --godot ABSOLUTE_GODOT_CONSOLE
py tools/anfa_review.py --asset ABSOLUTE_V07_GLB --godot ABSOLUTE_GODOT_CONSOLE
py tools/seed_playtest.py --asset ABSOLUTE_V07_GLB --godot ABSOLUTE_GODOT_CONSOLE --evidence-dir NEW_ABSOLUTE_OUTPUT_DIRECTORY
py tools/seed_playtest.py --baseline --seed 54321 --godot ABSOLUTE_GODOT_CONSOLE --evidence-dir ANOTHER_NEW_OUTPUT_DIRECTORY
```

Add `--headless` only for functional route checking. Ordinary launch and normal save namespaces remain unchanged.


Verified private archive: [WILDHAVEN_Native_Expanded_v0.7.2.zip](https://drive.google.com/file/d/1y4FvB64xtwtYEJHJZ7VrKPOEPbBMUj6I/view?usp=drivesdk), 46,578,553 bytes, SHA-256 `37ea352b32b0de991d8d2731cea5bbc34f1f1e7be9f8cd4f4d73ff70fc785778`, 277 entries. Independently downloaded and byte/hash/ZIP/source verified; metadata owner-only. Registry `ANFA_NATIVE_PLAYTEST_EVIDENCE@v0.7.2`.
