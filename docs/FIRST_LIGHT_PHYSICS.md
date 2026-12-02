# First Light v06 — player and object physics

Playable Godot improvement, not AAA certification. v05 menu/art and gameplay systems remain in place. QA preview does not write production saves.

## Changes
- Meter-scale movement uses fixed 60 Hz simulation, shared 9.81 m/s² gravity, finite ground acceleration and braking, restrained air steering, diagonal normalization and analog input. Jump release limits ascent for a short hop. A 120 ms input buffer and 95 ms edge grace are explicit game-feel assists, not claimed laws of nature. Landing uses actual approach velocity for audio and damage feedback.
- The grounded motor classifies slopes (42° walkable limit) and probes obstacles continuously; a swept, clearance-checked step may climb obstacles up to 0.27 m. Does not vault tall walls or step onto pushable bodies. Third-person spring arm uses a sphere sweep to improve clearance. No exhaustive camera obstruction playtest is claimed.
- Two local props, a 6 kg crate and a 19 kg stone, have mass, material friction, restitution, frictional collision and bounded player push. Collision transfer is not hand-animated. They suspend in menus or beyond the detailed shore radius; velocity is restored on resume. Validated version-5 checkpoints capture transform and momentum. v4 saves migrate with empty physics state; older game builds do not read new v5 checkpoint payloads.
- Footsteps and stride animation use measured motion, not raw input, so pushing into immovable terrain does not keep pretending to walk.

## Verification
Godot 4.7.2; **139 chapter regression checks and 25 physics checks passed on Linux and Windows**. The Windows review was also launched with real OpenGL hardware rendering on NVIDIA Quadro P1000. Test fixtures are repeatable native engine scenes, not measurements of commercial games or all generated terrain.

| Native fixture | Observed |
|---|---:|
| First physics tick horizontal speed, from rest | 0.242 m/s |
| Walk speed cap; stop distance from that cap | 4.10 m/s; 0.461 m |
| Held and short-tap jump apex | 0.849 m; 0.265 m |
| Normal landing speed | 4.012 m/s, no harm |
| Traversal | 0.18 m step and 20° slope pass; 0.92 m obstacle and 54° slope block |
| Equal 6 N·s impulse to two controlled masses | 6 kg yields 1.000 m/s; 18 kg yields 0.333 m/s |
| Contact pushes light crate in a fixture | 1.006 m horizontal displacement |
| Pause / distance deactivation | stops integration, preserves momentum |
| Save | v5 round trip, v4 migration and invalid-ID rejection |

Commands from this Godot project:
```sh
godot --headless --path . --script res://tests/chapter_test.gd -- --qa-fresh
godot --headless --path . --script res://tests/physics_test.gd -- --qa-fresh
```

Next open gates: wet/snow material traction, buoyancy/swimming, vault/climb and IK, construction/support loads, many-objects stress or replays at world scale, and profiling on named PC/Android devices. The 39 main Chapter I gates are not signed off by these fixtures. No large asset or reference change; Drive and main stay untouched.
