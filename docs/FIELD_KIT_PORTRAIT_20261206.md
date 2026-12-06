# Field Kit portrait and visual navigation — 2026-12-06

Base 0bad4150a076519ea4b90ea9e014d8c11461f7f0. Canonical main only. Source-level changes:
- Central isolated 320×240 3D standard Anfa portrait with manual rotate controls, two lights, orthographic camera and pedestal. Existing standard avatar geometry only; no private review asset promotion and no gameplay collider or save state. Render update-once on opening/rotation, not continuous animation.
- Pack / Anfa / Craft navigation buttons focus actual controls, not placeholder tabs; hover and keyboard focus expose illustrated material details. Selection restored when a completed recipe disappears. Larger item icons and stronger shared focus/primary styling.
- HUD pack strip shows actual berry/water quantities using existing icons, dims empty stock and highlights low vital state. Full inventory remains in Field Kit. No new fictional stats or economy changes.
- Authored native tests for isolated portrait, rotation state invariance and section navigation. Native Godot import, GUI/controller, viewport render and performance not executed here. No visual or AAA acceptance. Existing fallback Anfa remains a limitation; no claim of final character art.
- Validate at 720p, 1080p and narrow widths; check focus, mouse, physical controller, portrait visibility and update-once rendering, craft/supply transactions, menu pause and saved state. Run extended native campaign before accepting. Drive unchanged — no asset changes; registry untouched. Rollback by reverting scoped commit, keep all saves.
