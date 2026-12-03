# WILDHAVEN Chapter I — Windworks v15

**GO for an isolated Windows playtest; NO-GO for Chapter I content lock or release.** The 39-gate audit remains 35 partial, 4 pending, 0 certified.

## Playable change

After Wind Survey and the workbench, the field station offers an optional instrument calibration. **F3** in the separate no-save playtest stages those prerequisites; use **E** at the station to accept. **B** enters Build mode, **3** selects a ramp, **2** selects a wall, and **E** places the module or interacts outside Build mode.

- **High Sight:** build a ramp inside the teal guide marks, with entry on the south side. Walk up and hold still at the high end to calibrate. The interaction checks a real native floor contact, relative height and a downward ray into a player-built ramp or deck. A deck may also meet this rule, but only the ramp was playtested end to end.
- **Wind Lee:** build a timber screen southwest and upwind of the amber marks. Wait behind it during a simulated gust. Two native rays must hit built wall geometry for the entire 0.90-second reading. A handline still helps the player cross, but it cannot shelter the instrument. A lull, lost protection or leaving the marks cannot complete the reading.
- Both paths record the measured method, then turn in once at the station for fixed offcuts (2 wood and 2 fiber). Construction persists independently after filing, and filing is a historical result, not a claim that removed equipment still shelters the site.
- Calibration markers, contrasting alternative guide colors and names, a gust-driven rotor, HUD percentage/countdown, and return bearing are state-driven. The active instrument temporarily replaces competing HUD objectives and oversized in-world sign text; normal route signs return afterwards. Instrument bases and poles collide only while shown.

## Verified

Windows Godot 4.7.2, Compatibility renderer, NVIDIA Quadro P1000: **469 native checks, zero failures across 16 suites**, including 38 Windworks checks. Both methods used actual build-mode Interact, spent different materials, measured on native geometry, filed through station Interact, and survived JSON snapshot round-trip. The new suite also rejected bare ground, handline substitution, calm wind, leaving the marked site, duplicate rewards and malformed records; older snapshots without calibration still load in v15. Test fixtures seeded the survey prerequisites; no first-time human or full chapter run is claimed.

F3 and the other playtest shortcuts passed through simulated real key events. Two GPU stills show the [elevated sight solution](evidence/v15-elevated-sight.jpg) and [windbreak during measurement](evidence/v15-windbreak-sampling.jpg), captured from the native game. Pack size **251008 bytes**, SHA-256 `b1e1157fab1e4510c9b1f76b1af9f1dddbf9839613e1cb56fc056b76b25c186f`; independently started with `--main-pack` and the isolated no-save flag. These are not 1080p/Android performance results.

## Review and limits

- **Game:** construction now solves an authored optional objective in two physically different ways; it is not yet deep, replayable progression. Test fresh, uncoached players discovering jobs, selecting a method, and opting for a second expedition. The placement fixture was verified on seed 54321 only; stress other seeds and heavily edited terrain. Current readout simulates instrumental stability, not real atmospheric or engineering validation.
- **Visual and animation:** inspected the native GPU frames, fixed camera-adjacent sign clutter, and checked readable HUD transitions. Procedural avatar and environment are still provisional. This is not high-end character art, expressive animation, or verification of controller and small-screen accessibility.
- **Code and physics:** visible marker collision and samples distinguish physical solutions; interrupted samples deliberately restart rather than progress in the background. Core terrain, regional variety, comprehensive performance and longer campaign progression remain open. No change to approved PMWS or ASAG ending.
- **Save safety/rollback:** the owner-facing window is labeled no-save. Older data without calibration loads forward. Older binaries do not understand the added optional survey state; keep v14 saves/slots separate if rolling back. Close only v15 to return to v14; revert v15 source non-destructively if required.
- Original procedural visuals and small private screenshot evidence only. Private Drive, asset registry, external asset versions/links, existing local saves, legacy browser version and `main` remain unchanged. No paid service or public release.
