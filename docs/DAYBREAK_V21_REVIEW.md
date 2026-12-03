# WILDHAVEN Chapter I — Daybreak v21

**GO for an opt-in Windows opening playtest. NO-GO for Chapter I release.** The prior playable campaign, Rainworks test scene, data, canon, and 39-gate acceptance result are unchanged. The aim here was to join the first shelter-to-repair sequence into an actual playthrough, not to add another disconnected basin vignette.

## What is playable

Anfa starts below ground amid his father's books, sealed provisions and workshop fittings. Read the shelf note (optional), walk up a physical ramp, and turn the brass crank. The steel hatch slides up into a housing; the collider rises with the visible leaf, remaining in the way partway through travel. The doorway frames warm interior lighting against the cooler coast. Walk through it to the outside tree-lined approach; the player capsule, camera, clock, and scene remain continuous. The objective changes on reaching the shore. Find your own way to irrigate the orchard. The demonstrated solution uses the existing finite Rainworks model, one spring bucket and a real brass part; west cut, wind and fully manual routes remain available. The resulting watered orchard grows visible fruit, and the playtest carries it to the overlook. The overlook is not the story's Chapter I ending.

## Try it

[PLAY-DAYBREAK.cmd](../production/chapter1-godot/PLAY-DAYBREAK.cmd) launches the opt-in scene. Click to capture mouse. WASD / left stick to move, E / X to use, Esc / Start to pause, F2 to restart. F3 / Y shows basin readings. F5 can save this opening's basin state only after emergence; F9 resumes from the outdoor orchard approach, not from a partially raised hatch. The save slots are separate from v20 and the campaign. No scene is overwritten as the project default.

**Actual Godot frames:** [shelter](evidence/v21-daybreak-shelter.jpg) · [open hatch](evidence/v21-daybreak-threshold.jpg) · [footpath to the coast](evidence/v21-daybreak-coast.jpg) · [first water](evidence/v21-daybreak-first-water.jpg) · [orchard in fruit](evidence/v21-daybreak-orchard.jpg).

## Verification and limits

- Windows Godot 4.7.2, Quadro P1000 OpenGL Compatibility. 645 earlier assertions re-run successfully against the integration, plus **32/32 Daybreak** on the final build. The separate GPU fixture ran **37/37**, including five captures. It checked real ray/capsule geometry at closed, mid-lift and open positions; optional journal and viewport bounds; continuous traversal; real E actions at the spring, gate, cistern and harvest; and reset. Scripted earned ticks are not human play duration. Playtest timing and uncoached comprehension were not measured.
- Independently booted Windows PCK: 331,364 bytes, SHA-256 `45bb67cf6d1ae0a488132ad8e6e32bd0ee74582479161c6483492d5331e5bd3b`. Package intentionally stays local. No external assets used. Private Drive and registry unchanged; runtime captures are documentation only. Roll back by launching the previous version or reverting this commit without changing saves.
- Review caught the wrapped journal overlapping the lower margin and the raised leaf showing above its housing; both fixed before the final capture. The new opening gives continuity and contrast, not final studio-quality character motion, environments, lighting or UI. The existing controller and avatar are reused. The full chapter, wider world systems, Android budgets, and test-player preference versus commercial titles remain unverified.
