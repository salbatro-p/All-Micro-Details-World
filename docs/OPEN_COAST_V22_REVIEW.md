# WILDHAVEN — Open Coast v22

**GO for an opt-in opening and navigation playtest; NO-GO for Chapter I or open-world release.** The owner corrected the opening after playing Daybreak: put story in the introductory filmmaking, give control while exiting, provide distinct choices outside, and restore front-end menus. The campaign default scene, 39 acceptance gates, prior playtests, and old saves remain unchanged.

## Specific decisions

| Issue | Implemented in v22 |
|---|---|
| The shelter book reads like a compulsory tutorial | 24-second, skippable 3D camera sequence establishes the catastrophe, ten years of provisions, and the father's books. The steel hatch opens during the sequence. There is no optional or mandatory book interaction in this build. |
| Gameplay should start with emergence | Natural ending and Skip converge on the same gameplay start just outside the hatch. The cinematic blocks character input and earned gameplay time, and the player gets the usual third-person camera at handoff. |
| The only visible objective was the orchard in a small box | The trail fork offers Cedar Ridge to the west, Tideglass Cove to the east and the old orchard ahead. Both side routes are optional, physically traversable extensions with no scene load or quest prerequisite. The orchard progress HUD appears only after an interaction with basin content. Until then the HUD shows region and compass. |
| Menus were missing in a test scene | The new front end has New Expedition, Continue, Settings and an in-game Pause menu with Resume, Save, Settings and Return to Title. The options actually change game volume, mouse and stick view speed, and movement-hint visibility. These desktop settings are not the full planned campaign menu set. |

In the ridge the player walks up a continuous slope to a viewpoint over the basin. In the cove, the lower pool becomes wadeable at high tide, but the higher shelf stays dry. Mesh and collision come from the same triangles, and cove water rendering and depth use the same level driven by earned time. Overall designed footprint spans about 112 m east–west, versus the earlier basin's approximately 29 m width; not all 112 m is contiguous flat land or richly authored content. Distant shapes are skyline art, not a claim of playable islands.

## Reproduce

Launch [PLAY-OPEN-COAST.cmd](../production/chapter1-godot/PLAY-OPEN-COAST.cmd). Choose **New expedition**; use Skip if desired. WASD / left stick moves, E / X interacts, Esc / Start opens Pause. Settings are saved when leaving Settings. Saving from Pause writes only the v22 water/progress slot; Continue places the player at the coast trailhead, not at arbitrary saved coordinates. Region visits themselves are not stored. A new expedition does not remove the prior local checkpoint unless the player intentionally saves over the pilot slot.

Actual Godot frames: [title and menu](evidence/v22-open-coast-title.jpg), [story excerpt](evidence/v22-open-coast-prologue.jpg), [first control outdoors](evidence/v22-open-coast-first-control.jpg), [Cedar Ridge](evidence/v22-open-coast-ridge.jpg), [Tideglass Cove at high tide](evidence/v22-open-coast-cove.jpg).

## Evidence and remaining work

- Windows Godot 4.7.2, Quadro P1000 OpenGL Compatibility. **707 native assertions passed across 23 suites**, including 30 new checks for real buttons/settings, natural/skip outcomes, both physical walks without orchard progress, cove depth, and continue from an isolated QA slot. **36/36 in the separate GPU fixture**, including five viewport captures and a visual check that the camera handoff is not blocked by uniform clipped scenery.
- Fixed two defects before final verification: a trunk blocking the west trail, and the outdoor handoff camera clipping into the shelter-side scenery. The test now walks the authored ridge line and checks the actual outdoor frame.
- Independently booted exported PCK (local, not distributed): 353,744 bytes, SHA-256 `21553a773063cd962d96a60e7c1aca0361286c8fb8bace129231c2dc4bb14fd6`.
- No external runtime assets; private Drive and registry unchanged. Screenshots document the local render. Rollback: play v21 or revert v22 without touching old saves.
- The 3D sequence is animated-camera storytelling with text and a moving gate, not a finished character-animated film or voice-over. Both terrain wings, character motion and UI art are still a prototype. Terrain is bounded, repeatable, and hand-designed, not the procedural archipelago. Untested here: human discovery quality, settings/accessibility across devices, real frame-time budgets, and full campaign UI and completion.
