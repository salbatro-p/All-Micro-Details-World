# WILDHAVEN · Chapter I — Godot project

This is the separate native production-engine codebase, not the completed chapter. Import this directory's `project.godot` in Godot 4 (verified on 4.7.2) and press **F6** if `main.tscn` is open or **F5** to run the project. No add-ons or private art downloads are required for the current build.

- WASD moves, mouse aims, Space jumps, Shift sprints, Ctrl sneaks/dives. Left click / RT gathers the aimed resource. Right click or E / X uses nearby objects or places in Build mode. I opens the Field Kit; F1 opens Controls. Existing shortcuts remain. Pause > Exploration hints toggles the suggested objectives and automatic bearings without restricting play. [Controls evidence](../../docs/CLEAR_CONTROLS.md).
- If starting a new save, inspect the books and leave the underground library; then start near the sealed shelter. Gather wood, stone, fiber and quartz; use the HUD keys to make a tool, camp, bench and lens. Perform the manual optics experiment, craft the beacon and approach the stone arch. Return through the arch on the far shore to see the original state intact. Berries and water support the sample farm near camp.
- After crafting the sample kiln (6), use 7 to feed stone, 8 to charge, 9 to authorize or pause, 0 to unload and U to repair. These are illustrative game units, not real production instructions.
- J opens ASAG: 17 searchable sample entries, category tabs and detail levels, ideal Ohm and Quartz composition tools. The final page is locked; the short gate crossing only validates scene state.
- Local checkpoints alternate between two validated files in the Godot user-data directory. This does not read or overwrite browser saves. Tests use separate temporary checkpoint directories.
- Placeholder native geometry only. Private visual references set art direction, but none of their bytes are packaged. No network or telemetry at runtime.

## Verify

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --quit-after 70 -- --qa-fresh
godot --headless --path . --script res://tests/chapter_test.gd -- --qa-fresh
```

[Gate review and engine decision](../../docs/GODOT_CHAPTER_I_ACCEPTANCE.md). [Binding design](../../docs/DESIGN_INDEX.md). [Private asset workflow](../../docs/ASSET_MANAGEMENT.md).

## First Light v04
[Visual notes and real Windows screenshots](../../docs/FIRST_LIGHT_VISUAL_PASS.md). Press **M** to mute audio. Presentation updates retain the existing save format and gameplay systems. Not a finished chapter.

## First Light v05 controls
Start via **New expedition** or recover a checkpoint via **Load expedition**. **Esc** pauses, **I** opens the field kit, **J** opens ASAG, **M** mutes. Use the title's Controls screen for gamepad basics. [In-engine screenshots and scope](../../docs/FIRST_LIGHT_PLAYER_EXPERIENCE.md).

## First Light v06 physics
Tap or hold **Space/A** for different jump heights. Push the small trail crate by walking against it. [Physics mechanics, measurable fixtures and limits](../../docs/FIRST_LIGHT_PHYSICS.md).

## Solid World v07
Ocean controls: **Ctrl / RB** to dive and **Space / A** to rise. Approach the gate: its visible seal is solid until the existing beacon condition. [World collision/ocean audit and optional no-save playtest](../../docs/SOLID_WORLD_V07.md).

## Player Pass v24 (review candidate)
[Details and validation](../../docs/PLAYER_PASS_V24_REVIEW.md). `PLAY-PLAYER-PASS.cmd` opens a fresh isolated campaign, not the v23 traversal pilot. Title identifies the candidate. Actual Godot run pending; normal saves and the previous branch are preserved.

## Canonical game (2026-12-04)
This is the only active game project on main. Run the root `PLAY-WILDHAVEN.cmd` or import this project.godot. Older version-named launchers and scenes are QA fixtures, not alternative releases. Current integrated source awaits native regression. [Active work](../../docs/ACTIVE_WORK.md). First-expedition test: `godot --headless --path . --script res://tests/first_expedition_test.gd -- --qa-fresh --qa-campaign`.

## Native quality gate (P00)
Run `python tools/native_qa.py --godot "C:/path/to/Godot_console.exe"` from this project (or pass `--suite expedition_focus_test` to select a single fixture). If Godot is in PATH or GODOT_EXE is set, omit --godot. `python tools/native_qa.py --self-test` tests only the wrapper. The runner creates an isolated temporary project copy with a unique application name; never launches a regular save. Logs and JSON are under `.godot/qa-reports/`. The default 11 suites are a focused regression, not the entire chapter or graphical/player QA. Unique test user-data namespaces may remain on disk; do not delete normal saves. A failure or missing positive assertion summary is not green. See [production roadmap](../../docs/AAA_PRODUCTION_ROADMAP.md).

P01 packet 2 expands the default focused native QA suite list from 11 to 14, adding quartz lookout, shore span and wind survey tests. These do not replace fresh visual and independent player QA.

P01 packet 3 adds the existing wildlife regression to the default focused native QA list (15 suites). Native validation remains required.

P01 packet 4 adds ocean_test to focused QA (16 suites). Real audio audition and accessibility checks are still required.

P01 packet 5 adds camera_feel_test (17 focused suites). Inspect actual camera and controller behavior in a real renderer before accepting the pass.


## Combined native gate (P00/P01)
From this project directory run `python tools/native_qa.py --campaign` (or add `--godot "C:/path/to/Godot_console.exe"`). This runs import, the 17 existing focused suites, then campaign save and independent Continue in the same isolated temporary QA project with a random 12-hex slot. A failed import stops the run; failed writer skips reader and makes the gate fail. Logs and report.json record all executed jobs, revision, engine and scope. `--suite` remains a selected diagnostic, never the whole gate. `--self-test` and simulated engine tests verify the runner only; neither validates Godot, visual quality, performance or enjoyment. Do not use production saves or promote a release on these results alone.


## Anfa native quality gate — packet 18
The combined gate now includes 18 focused suites, including `anfa_quality_test`. From this project directory: `python tools/native_qa.py --campaign` (add `--godot "C:/path/to/Godot_console.exe"` if necessary). For a selected native diagnostic: `python tools/native_qa.py --suite anfa_quality_test`. For actual character images, run the same canonical project's standalone test script in a real renderer: `godot --path . --script res://tests/anfa_quality_test.gd -- --capture-anfa`. It creates a fixture stage, not another game or a normal expedition, and does not open or write checkpoints. PNGs go to the timestamped `user://anfa-qa-*` folder printed in the console. A headless capture request fails deliberately. Compare neutral front/side/rear, blink close-up, motions and fallback images; inspect grip, intersection, cloth deformation, expression quality, readability and silhouettes by eye. These images alone do not certify live-world rendering, FPS or player experience. No native run is recorded for packet 18; previews remain opt-in.


## Private Anfa v0.7 integration review — packet 25
The default avatar remains unchanged. Download the registered private v0.7 ZIP from https://drive.google.com/file/d/1FWW9Ne3L93tu9iOj9tNnbysTewYPfonf/view and extract anfa_motion_v0.7.glb outside the repository. From this game directory, run:

    py tools/anfa_review.py --asset "C:/path/anfa_motion_v0.7.glb" --godot "C:/path/Godot_console.exe"

This launches the optional 48-check native fixture using an isolated temporary copy of the same canonical project. It fails if the exact asset is missing, the engine fails, any required state is not actually played/displayed or contact checks fail. Logs are in .godot/qa-reports/anfa-*. For private interactive review only add --play (use normal Godot executable if desired); it uses a distinct randomly named user data namespace, not your normal saves, and the temporary source copy is removed after the process ends. The review save namespace, if created, is separate and may remain. Do not combine with legacy --anfa-skin-preview or --anfa-face-preview. No public/runtime clearance or automatic asset download; ordinary launch never imports this asset. A missing or invalid asset, unsupported deep duck/mantle or proxy error >10mm leaves/restores the original avatar. Six valid frames required before displaying candidate. This does not validate actual boot sole, finger grip, collisions, topology, render or FPS. Run normal full campaign QA separately. Native engine execution pending at packet 25.

## Actual Windows review — packet 26

[Measured results and remaining art gates](../../docs/P01_NATIVE_PLAYTEST_20261204.md). The exact-asset fixture now requires all 60 checks, including actual flat-floor sole contact, wrist bounds and fallback restoration; native execution is recorded. The launcher imports its isolated copy before play. Add `--playtest --evidence-dir "C:/absolute/private-output"` instead of `--play` for the scripted ten-minute renderer diagnostic. It uses explicit setups and includes idle stability time; it is not an unaided player study. Default character, ordinary saves and runtime clearance remain unchanged.

## Expanded native review — packet 27

[Current five-seed coverage, measured foot fix and limits](../../docs/P01_NATIVE_EXPANDED_20261204.md). `py tools/native_qa.py --campaign --extended --godot ABSOLUTE_GODOT_CONSOLE` selects 34 current-main suites plus import and separate campaign writer/reader. Without `--extended`, the existing 18-suite default remains. Historical pilot scenes and capture scripts are not current-game acceptance suites.

`py tools/seed_playtest.py --asset ABSOLUTE_V07_GLB --godot ABSOLUTE_GODOT_CONSOLE --evidence-dir NEW_ABSOLUTE_OUTPUT_DIRECTORY` runs all five shipped seeds in an isolated native renderer at 1920×1080. Add `--seed 54321` to select one; replace `--asset ...` with `--baseline` for the original avatar comparison. `--headless` is accelerated functional coverage only. The routes use actual movement input, paid crafting, accepted bark impacts, camp, lower coast and exposed ridge; screenshots and independent settled-sole measurements are saved alongside logs and source hashes. Existing measured runs are not overwritten. Scripted UI invocation and programmed navigation do not establish unaided human acceptance.

The exact-asset review fixture now requires 70 checks, including independent full-surface evaluator parity. Planted-rest foot fitting addresses the measured triangle-seam hover; swing clearance and authoritative physics are preserved. The default avatar and runtime asset clearance remain unchanged. See the linked evidence for actual outcomes and remaining graphics, hardware, audio and player gates.
