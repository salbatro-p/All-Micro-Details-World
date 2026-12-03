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
