# First Light v05 — player presentation and modern visual language

This is a playable interface/art pass on Chapter I, not a completed Chapter I or an AAA release. It is entirely native Godot. No assets from private Drive or reference images are packaged.

## What actually runs
- Front end: branded title framed against the actual 3D library, new/continue/load expedition, control reference, settings and quit. Pause suspends the gameplay tick; resume restores input and HUD. Save & return confirms the checkpoint write before leaving. New expeditions get separate save locations; the legacy checkpoint is still accessible.
- A consistent ink/mint/paper palette and keyboard focus treatment across main menu, pause, controls, field kit, HUD and ASAG. Camera FOV, mouse/right-stick sensitivity, inverted vertical look, audio, HUD text scale and reduced motion. Settings are applied live and can be kept locally in normal play. The review launcher intentionally writes no save or settings to the player's profile.
- Onboarding: contextual inspect/open/gather prompts, concise mission text, separate survival indicators and resource kit built from actual recipes and stock. Basic gamepad movement, look, interact, notebook, pause and kit mappings, plus keyboard equivalents. Some advanced actions still need keyboard.
- Art: authored first-shore sightline and terrain trail toward an original layered arch, plus an animated in-engine Quartz specimen in ASAG with its own offscreen scene. The mineral card labels itself as a visual model; it does not change the scientific gates. The environment still uses stylized low-cost geometry and is not a final AAA art library.

## Acceptance evidence
Godot 4.7.2 on Windows, NVIDIA Quadro P1000, OpenGL compatibility. Final suite **139/139**. Tested title freezing world time, settings signals/live application and separate persistence, isolated profile identifiers, title-to-new-game action, proximity prompt, Escape pause, resume, kit and a deliberately blocked craft, plus existing world/ASAG regressions. Keyboard event on pause and gamepad mapping metadata were tested; no physical gamepad, input-latency or mobile certification is claimed. Software texture captures are not presented as concept renders: they came from the actual Windows game's viewport.

- [Title](evidence/godot/first-light-v05/windows-title.jpg) · [Settings](evidence/godot/first-light-v05/windows-settings.jpg)
- [Prologue HUD](evidence/godot/first-light-v05/windows-opening.jpg) · [First-shore route](evidence/godot/first-light-v05/windows-overworld.jpg)
- [Pause](evidence/godot/first-light-v05/windows-pause.jpg) · [ASAG specimen screen](evidence/godot/first-light-v05/windows-asag.jpg)

Next quality gates: physical controller end-to-end, authored skinned Anfa and more realistic animation, non-repeating vegetation/rock assets and one profiled exterior route, accessibility and localized/mobile layouts. Chapter acceptance matrix is unchanged.

## Asset and rollback record
Added source-generated assets and small Windows viewport JPEGs to private GitHub only. Private Drive and registry unchanged. No public release or paid services. Existing v04 and main are untouched. Revert the presentation commit if needed; prior saves are retained. If playing an older build, it only sees the legacy profile; select the v05 build to recover v05 expedition folders.
