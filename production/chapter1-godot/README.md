# WILDHAVEN · Chapter I — Godot project

This is the separate native production-engine codebase, not the completed chapter. Import this directory's `project.godot` in Godot 4 (verified on 4.7.2) and press **F6** if `main.tscn` is open or **F5** to run the project. No add-ons or private art downloads are required for the current build.

- WASD / mouse camera, Shift / Space, E gather or harvest, 1–5 craft, J field notebook, T optics experiment, P plant, G gateway near the arch, X/C surface excavation/refill, F5 in game to checkpoint, Esc release mouse.
- Start near the sealed shelter. Gather wood, stone, fiber and quartz; use the HUD keys to make a tool, camp, bench and lens. Perform the manual optics experiment, craft the beacon and approach the stone arch. Return through the arch on the far shore to see the original state intact. Berries and water support the sample farm near camp.
- Local checkpoints alternate between two validated files in the Godot user-data directory. This does not read or overwrite browser saves. Tests use separate temporary checkpoint directories.
- Placeholder native geometry only. Private visual references set art direction, but none of their bytes are packaged. No network or telemetry at runtime.

## Verify

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --quit-after 70 -- --qa-fresh
godot --headless --path . --script res://tests/chapter_test.gd -- --qa-fresh
```

[Gate review and engine decision](../../docs/GODOT_CHAPTER_I_ACCEPTANCE.md). [Binding design](../../docs/DESIGN_INDEX.md). [Private asset workflow](../../docs/ASSET_MANAGEMENT.md).
