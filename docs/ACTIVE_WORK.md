# Active work — player experience first
Owner decision 2026-12-04: one authoritative main branch and one Godot project. Goal: the first ten minutes are engaging enough that a player wants to continue, not feature-count growth. Current playable candidate is the integrated development source, not a certified build.

## This integration
Production Godot (49 commits ahead of old main) + Player Pass shared target and visual kit + optional early route choice and two finite hand-flint locations. No duplicate game code imported from the alternative native foundation; its history is preserved as a merge parent. Existing save schema, canon, material costs and clock rules stay. New resource IDs are appended (15,16); old 0..14 remain unchanged. Additional flint is a small authored balance decision, not infinite ore. Actual collision/approaches across all five shipped seeds need verification. Optional route pins are session-local and reset for new/loaded profile. Free choice clears the custom pin; automatic hints obey settings.

## Experience acceptance (internal target, not a measured result)
| Minute | Player experience | Evidence required |
|---|---|---|
| 0–1 | skippable story, free handoff, camera clear | real frame and inputs, no mandatory book menu |
| 1–3 | identify loose wood/flint/fiber by shape, no wrong target | real E/X/LMB selection, reach/occlusion and tool visibility |
| 3–5 | craft first useful axe, immediately see result | 8/10 first-time players unaided within 5 minutes, actual input and contact distance |
| 5–10 | at least two viable choices: build/camp or explore coastal crossing and learn | real walking, resource cost, visible consequence; 6/10 reuse a rule at another place without explanation |
| beyond | voluntary continuation and curiosity | consented observation, no completion claim from scripts |
No scripted time gating or compulsory objectives. Existing director-review thresholds are unchanged; [detailed reference](PLAYTEST_EXECUTION_REFERENCE_AR.md).

## Next priorities, in order
1. Compile/import and execute all old native suites, new player-pass and first-expedition regression, real Windows frames and save compatibility. Reject if regression or syntax failure. No engine available in current authoring environment.
2. Tool contact, camera compression and animation: measure head-to-surface at impact, avoid floating avatar/hand poses, compare gameplay captures. Replace primitive avatar with authorized original rig and authored environments using registered assets.
3. Deepen coastal water/bridge and farm choice into one ten-minute systemic loop: observation -> explanation -> meaningful build or walk -> visible outcome -> reuse. Preserve free exploration. Prioritize risk readability, texture/lighting and sound, then independent player test.
4. Expand only after first slice demonstrates engagement; all 39 chapter acceptance gates remain binding. Android and performance still pending.
Source tests alone cannot establish quality, and native v23 evidence applies to its original commit only.

## First expedition focus pass
[Current source changes and verification limits](EXPEDITION_FOCUS_REVIEW.md): coherent optional course objective, arch clue, nearest missing loose supplies, feedback audio/HUD, camp light and terrain contrast. Run native regression and fresh player captures before further expanding. No new branch/project or release promotion.

## AAA production roadmap / P00
[Roadmap and exit gates](AAA_PRODUCTION_ROADMAP.md) · [machine-readable tracker](../data/design/production-gates.json). First packet: baseline and native QA runner implemented, 10 wrapper tests run locally; native regression blocked in this environment, fresh render/player evidence pending. Do not promote P00 or add competing projects. This roadmap supersedes older proposed sequencing, not binding canon.

## P01 packet 1 — route outcomes
[Scope, implementation and evidence](P01_FIRST_EXPEDITION_PACKET_1.md). Source prepared while P00 native execution is blocked. Coast/food/tool route completion and actual missing supplies now guide choices; no new game or gate certification.

## P01 packet 2 — cause and effect
[Scope and evidence](P01_FIRST_EXPEDITION_PACKET_2.md). Wind, crop visual status and optional reuse clue now implemented at source level. Focused native QA expanded to 14 suites. No promotion before real engine/visual/player verification.

## P01 packet 3 — wildlife readability
[Scope and evidence](P01_FIRST_EXPEDITION_PACKET_3.md). Threat ordering, guarded observation and feedback source implemented. Native run pending; no promotion of P00/P01 or P04.

## P01 packet 4 — sensory survival feedback
[Scope and evidence](P01_FIRST_EXPEDITION_PACKET_4.md). Contextual movement sounds and low-air feedback implemented at source level, native audition/verification pending. 16 focused suites; do not promote P00/P01.

## P01 packet 5 — camera and control
[Review](P01_FIRST_EXPEDITION_PACKET_5.md). Source changes prepared; native input/collision and player QA pending. 17 focused suites; P00/P01 remain blocked.

## P00 recovery — owner-reported native playtest (2026-12-04)
Baseline 7ca335ce6fb816da80703371b3f192c784d76146. Owner supplied results from real Godot: 14/17 focused suites passed; three reportedly pass after temporary wording/case fixes. The exact third suite and raw logs were not supplied. Owner also reports completing gather, axe, bench, platform, save and reopen after aiming at intended supplies and moving closer to bark; same stock, deck and collision restored. This is reported evidence, not a new independently executed run.
- Main: corrected two confirmed stale prompt expectations (LMB / E and Reed Fiber) and adapted the two-process campaign fixture to assert explicit reachable/visible targets and bark range; retains walking, real E/crafting, exact stock, disk revisions and restored collision. Source-level changes only; rerun required. No runtime or save-schema change. Drive unchanged — no asset changes.
- **Stop gate:** obtain all 17 suite logs, identify and correct third failing expectation without weakening semantic checks, run isolated campaign writer and reader using the same unique slot, and record exact main SHA. Do not promote P00 from the reported temporary runs.
- **First playable art/gameplay slice after green:** one coastal opening, not a new project. Let the sealed arch visibly signal a longer-term mystery; make nearby loose resources and a choice of safe/exposed routes legible from the opening camera with silhouettes, path composition and environmental marks. Keep free exploration and the current gate requirements. Contextual action has highest HUD priority; compass conveys direction, objective conveys purpose, no repeated instructions. Verify all five shipped seeds, hints off/on, 720p/1080p, both input devices and two viable routes; capture opening and actual traversal. Human acceptance remains 8/10 unaided first axe in five minutes, 6/10 reuse a learned rule, and record voluntary continuation. No gate promoted.
- Then produce original runtime-cleared Anfa model/rig and a polished coastal environment using registered assets and the approved Drive version workflow; validate tool contact/animation and frame budget before expansion. Wildlife and illustrated UX deepen the same slice. No parallel project, no release, no new lore or costs.

Follow-up: source inspection also found `expedition_focus_test.gd` expecting `Loose flint` while `CourseGuide.supply_target()` capitalizes both words. Corrected the expectation to `Loose Flint` on main (`d1cd821`). This is the third identified stale expectation; correspondence with the owner's third failing suite remains unconfirmed without the raw logs. All 17 suites still require a native rerun on the new head.


## P01 packet 6 — opening composition and readable field cues (2026-12-04)
Source baseline 74ab51bdb3485ece2637808688e2c18e3e576e61. Player feedback: sealed arch dominates the initial view while compass points elsewhere; loose materials lack recognizable silhouettes and repeated guidance competes for attention.
- New expedition only: camera heading bisects the directions from spawn to actual reed fiber (starter-13) and the distant arch; slightly downward pitch frames near ground. Arch remains a future mystery, not an immediate quest. Continue, existing positions, camera controls and resource availability unchanged.
- Original procedural loose-resource art: driftwood has branching silhouette and pale cut/broken ends; flint has flattened irregular chips and mineral palette; reeds have upright stems, angled leaves and seed heads. No new collider, resource ID, quantity, reward, cost, save field or clock behavior. No imported/private assets.
- Compass drops a bearing only while the actual aimed resource has the same coordinate as the bearing target; other landmarks and renewal hints remain. Axe objective retains exact material counts without redundant pickup command. Context action and safety/wildlife/air warnings remain; optional routes and hints-off behavior preserved by design.
- Five new source-authored checks cover heading, same/different target, renewal, invalid target. No actual Godot import, render, native rerun, audio, performance or human playtest in this session. P00 and P01 remain open. Visual readability, camera framing, resource selection and performance are hypotheses until captured on all five seeds.
- Acceptance: repeat 17 suites and two-process save/continue; capture opening at 720p/1080p with both shoulder settings; verify near resources versus arch on all five seeds; test compass suppression/restoration, no lost critical cues and hints-off; observe first-time players. Compare before/after actual frames, not concepts. Revert scoped P01 changes if regressions; no save migration. Drive and registry unchanged — no asset changes requiring external storage.


## P01 packet 7 — honest, satisfying action feedback (2026-12-04)
Baseline c82c584708f17cec73bc0253ee75100a098946fd. Focus: immediate readable reward, real consequence, and momentum from gathering to making and building; no artificial XP, loot or progression changes.
- Existing illustrated receipt aggregates consecutive same-material gains only when the reported pack total agrees; new material starts a new receipt. Actual inventory total remains live. Duplicate pickup notice suppressed. No changes to collection, quantities or renewal.
- Craft success uses the existing recipe illustration and a short outcome label. Receipt lifetime counts visible HUD time, not time spent in the Field Kit. Successful construction plays an existing confirmation tone only after the ledger accepts the record and refreshes the body. Failed placement and failed craft do not play a new success cue. World/profile transitions clear transient receipts.
- Material pickup sound has small deterministic pitch distinctions, neutral fallback, existing mute and volume guards. No third-party assets; Drive and registry unchanged.
- Seven assertions added (five receipt behavior, two sound mapping), not executed. Verified recipe icon paths exist on GitHub. Native P00/P01 remain blocked/pending; no visual/audio approval. Re-run all focused suites, campaign writer/reader, and actual first-tool/construction sequence with menu held open, repeated pickups, failed recipes/placement, mute, 720p/1080p and both inputs. Check layout, stale notices and actual inventory. Use actual player observation before expanding world; next packet should deepen environmental challenge only after the current feedback pass is checked.


## P01 packet 8 — readable wildlife and cover-aware hearing (2026-12-04)
Baseline 4f1e3b95ef828883b4758b50a74f4c855ddf01a7. Narrow source-level wildlife pass, not ecosystem completion. Player should read animal body language and understand why cover, quiet movement and retreat change an encounter.
- Existing boar/deer detection keeps clear-ground sprint/walk hearing ranges (10.5m/4.2m); solid obstruction attenuates the game-model range to 45%, not perfect silence. Quiet or stationary footstep hearing remains zero. This is an authored tuning hypothesis, not a validated animal-acoustics simulation.
- Existing articulated animal rig now has animated ears and tail; distinct feeding/listening/bracing/rushing/recovery/escape poses via head, ears and tail. Existing warning snort, labels, damage, collision, charge lock, recovery, observation rules and mute controls retained. No new species, loot, rewards, or save changes. Existing line-of-sight escape behavior now gets a native regression assertion.
- Six new assertions authored: four hearing range tests, rig cue structure and a cover-before-charge fixture. Not executed. Godot executable unavailable in this session. No visual, sound, frame-time or human-player verification. P00/P01 remain open; all previous source-only packets remain unverified on this head.
- Acceptance before expanding: isolated 17-suite regression and campaign writer/reader; playtest sprint vs quiet approach with and without solid cover, read body-language cues before labels, retreat during warning, verify no contact through cover and no damage/loot inflation. Capture actual boar/deer at gameplay distance and compare warning readability. Test both devices and all five seeds. Tune the 45% coefficient only from observed behavior; do not certify ecosystem quality from fixtures. Drive and registry unchanged; procedural source only. Next priority is native verification and then authored environmental encounters, not more unverified feature accumulation.


## P00/P01 verification consolidation — stop gate before Environmental Encounters
Baseline 3ba3279f468d4bb6c2b50367af72a15e05d57000. New `--campaign` option in the existing native runner combines import, all 17 focused suites and separate campaign writer/reader processes using a unique QA-only slot and isolated application name. A failed writer never launches the reader; missing checks/engine errors remain fail-closed. No game runtime, save schema, canon or assets changed.
- Runner source commit 929ace05dc0a9d843b8e4a0581a0ec724c60d42e; local Linux copy verified Git blob ad3b25dd32f56c7ece79950efbcb224963b74da8. 13/13 Python wrapper unit tests passed; two synthetic-engine end-to-end scenarios passed (20 jobs success; failed writer with reader skipped and overall failure). These are NOT native game checks. No push workflow runs were returned for the baseline and no Godot executable was available. Native gate remains blocked.
- Next authored encounter proposal: use the existing coastal crossing and sheltered/exposed trails, not a new region. Player sees readable shore marks and terrain, chooses the lower detour or pays existing bridge materials, experiences the real wind/shelter difference, then applies the principle at the existing field station. Reuse current physics, resources and landmarks; no new forced quest, free reward, species, map or canon. Native gate first, then real before/after scene captures and first-time player observation; do not expand unverified gameplay. This is a proposed implementation scope, not implemented gameplay.
- Run from canonical project directory: `python tools/native_qa.py --campaign`. Keep report.json and all logs; review exact clean main SHA; 720p/1080p and controller/keyboard captures still required. Drive unchanged — no asset changes. Revert the runner commit if needed; prior command still supported.


## P01 packet 9 — Environmental Encounters: coastal route agency and truthful wind cues
Baseline 381f34f44fb73a17def6949b7d70c1cfa7547dce. Owner requested continuing the environmental pass despite the unresolved native gate. Scope deliberately restricted to the existing coast, guidance, and visual signals; no new world content or progression gate.
- Optional coast bearing now respects a player already on the lower detour beside the missing bridge. Uses the existing traversal fixture's lower entry (33.12, 6.95) and exit (40.8, 6.95). Upper approach retains both options, far bank clears the detour, and free exploration remains unpinned by this change. Context copy follows the lower trail instead of urging a return uphill. The old bridge sign fades at 13 m rather than competing with distant cues.
- Existing quartz lookout ribbons now point along the actual horizontal wind drift vector (-.52,-.64); weak wind droops and stronger wind straightens. Reduced-motion preference removes oscillatory flutter, not the informative phase change. Same drift vector and phase drive the existing player movement. No physical wind or damage change.
- Eight new assertions authored (five route/choice checks in shore_span_test.gd, three ribbon checks in quartz_lookout_test.gd), not run. Analytical direction review confirms normalized alignment 1.0 and phase at 2s stronger than at 6s; not renderer/native evidence. Godot not installed in execution container. P00/P01 remain blocked; no certified gameplay improvement. All five seeds and real path visibility still need testing; detour coordinate range is provisional and may need tuning for edited terrain. No new colliders, material costs, save fields, rewards, binaries, asset registry or Drive changes.
- Acceptance: combined native gate on clean main, both genuine coast routes and detour compass behavior, verify no re-route for free exploration, compare wind ribbon direction in actual frames and controller/keyboard/reduced-motion operation, verify the existing coast-to-field-station principle is transferable with player observation. Revert these scoped commits on regression. Next: native approval, then art polish and real encounter playtest, not another unverified system.


## P01 packet 10 — Environmental Art / coastal material and silhouette pass
Baseline dbd2b491eccf3e27145185082682f86bcdc4753e. Owner requested first environmental art implementation; scope is the existing first shore, not a final production asset claim.
- Original procedural fern and shale meshes add two low decorative layers in the first 48 m around the refuge. Separate seeded stream preserves existing tree/grass placements. Maximum 24 candidates per chunk, at most two extra MultiMesh batches per decorated chunk, no new collision and no shadow casting for these details. Exclude edited chunks, spawn, arch approach, starter resources, main coastal corridor and survey region; reject steep/low ground. Ground cover placement and visual density require renderer review. These are small procedural source meshes, not imported or externally generated binaries.
- Harvestable trees use sculpted asymmetric foliage shelves and upper branches, replacing spherical crown pieces while keeping exact trunk collision, axe contact, resource IDs, quantities, fall/stump behavior and world positions. Original art palette mineral teal/moss/brass and warm/cool contrast retained. Existing canopy camera-clearance shader retained.
- Terrain painterly shader now separates wet coastal shale, mossy ground and sediment using existing noise samples, without altering terrain height, traversal, water physics or path color logic. No new shader textures. Seven new assertions authored for detail exclusions, mesh surfaces and candidate budget; not run. Native/render and frame-time performance still unknown. P00/P01 remain blocked; 25 streamed chunks imply theoretical max 600 detail candidates and 50 additional batch nodes (actual fewer); not a measured draw-call or frame-rate result.
- Acceptance: full native gate, actual 720p and 1080p opening/arch/grove views before/after, five seeds, tree harvest/contact/camera, construction and terrain-edit checks, real frame-time p95 and memory vs baseline. Review visual silhouettes, color hierarchy, coverage, shadow and render compatibility before expanding the art kit. No asset registered or Drive change. Revert scoped commits if regression; preserve saves. Final P02/P03 rigged character and curated production environment assets remain unstarted.
