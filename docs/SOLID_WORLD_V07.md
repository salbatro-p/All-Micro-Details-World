# Solid World v07 — world contact and ocean traversal

The user reported walking through a visible tree and gateway and asked for a broader physical audit, specifically playable ocean behavior. The previous physics tests exercised a controlled course but did not guarantee that artwork in the real map had collision shapes. This version adds production scene collision and tests the actual player body there. It is not AAA certification.

## Scene audit
| Visible group | Native treatment | Evidence and scope |
|---|---|---|
| Gatherable trees | Trunk cylinders use the same endpoints as the rendered trunks. | Anfa's capsule stops; collecting that tree removes its visual and hitbox together. Small branches and canopy are intentionally nonblocking. |
| Streamed forest | Compound static body per occupied chunk, one cylinder per visible trunk. | Native ray verifies a streamed trunk; colliders unload with the visual chunk/world. |
| Gate | Frame, pillars and lintel stay solid. A visible solid seal closes the center until the existing beacon condition. | The same capsule was blocked before unlock, traveled 3.400 m through afterward, and still hit a side pillar. G triggers the existing crossing; going through the open physical arch alone does not change worlds. |
| Shore rocks, exterior hatch and stations | Added solid hulls to large boulders, resource rocks, hatch, camp, kiln and bench. | Simple shape approximations; not every prop or plant edge is proven. |
| Ocean | Dry, wade and swim states; friction/speed limits, ascent, diving, air, first swim strokes, reactive ripples and camera fog. | Windows CharacterBody reached depth −3.171 m, resurfaced and regained air; returned through wading to dry land on a generated coast without a teleport. The old near-surface sea reset was removed. |
| Loose objects in sea | Same surface plane supplies buoyancy plus damping for the crate and stone. | Crate rose from −0.9 m to +0.249 m in the controlled fixture, stone fell to −1.669 m. These are simplified gameplay coefficients, not material measurements. |

## Windows verification

Godot 4.7.2 on Windows; **194 automated checks passed** (139 chapter, 25 motor and rigid-body, 15 object collision, 15 ocean), plus verified F8/F9 playtest key paths. Real GPU capture ran on Quadro P1000, OpenGL Compatibility. These are implementation and regression tests, not full performance, accessibility or Android certification.

- [Locked gate viewport](evidence/godot/solid-world-v07/windows-solid-gateway.jpg)
- [Ocean viewport with air HUD and reactive wake](evidence/godot/solid-world-v07/windows-live-ocean.jpg)

Start the optional no-save entry point with:
```sh
godot --path . --script res://tests/solid_world_review.gd -- --qa-fresh --qa-menu
```
F8 moves to the gate; F9 starts at the ocean; Ctrl dives and Space surfaces (RB/A on mapped gamepad input). Normal saved play does not expose these review shortcuts. Schema v6 preserves breath; old saves migrate with full air. No large asset added; private Drive and original prototypes unchanged.

## Explicitly not done
Minecraft-style source blocks, bidirectional fluid propagation around excavated terrain, currents, dynamic shore hydrology, waterfall simulation, all-object physics including fauna, and a platform-wide terrain benchmark. The current ocean is a connected-surface approximation plus real player/rigid-body forces where the terrain column is below the sea. It does not simulate all underground water connectivity. The 39 production gates have not been signed off.
