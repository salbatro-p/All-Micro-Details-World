# Shore Lookout — اختبار الطريق بلا تلميحات

The original approach could be physically traversable yet unreadable: a foreground tree covered the station and the lower route in normal third-person view. Separate seed checks found both missing stations on unsuitable terrain and blocked bypasses on otherwise compatible terrain. The previous fixture's direct repositioning did not cover that approach.

- The approach now has an uninterrupted worn track to a clearing, with earthen lower trail and pale ridge trail. Two physical posts identify the sheltered and wind-exposed routes; existing visual flags still show gusts. The scope tells the player the inlet is open on foot and gives the exact optional lens recipe.
- New Chapter I expeditions choose one of five verified starting layouts (`54321`, `100579`, `29764`, `8063`, `29774`). These seed choices intentionally narrow first-coast variation for this milestone. Existing saves and their seeds are not migrated; the site remains conditional in older incompatible saves. Controls, story gates and recipe costs have not changed.
- [Approach and split](evidence/shore-replay-shelter-fork.jpg) · [Unaided lookout](evidence/shore-replay-shelter-optics.jpg) · [Inlet from the ridge](evidence/shore-replay-ridge-entry.jpg).

## Evidence

On Windows Godot 4.7.2, each of the five candidate seeds ran both routes from the end of the opening to the inscription using movement input, with automatic guidance disabled and no teleport, bridge repair, lens, or mandatory objective. 10 runs/70 checks passed. The normal New Expedition menu was also run with an isolated profile (8 checks). Rendered replays on Quadro P1000 passed 20 checks and the fork, unaided view and inlet were inspected. Seven regression suites passed 273 checks, including quartz extraction and the optional crafted zoom.

Reproduce in the Godot project:
```
godot --headless --fixed-fps 60 --path . --script res://tests/shore_replay_test.gd -- --qa-fresh --qa-campaign --seed=54321
godot --headless --fixed-fps 60 --path . --script res://tests/shore_replay_test.gd -- --qa-fresh --qa-campaign --seed=54321 --ridge
```

The replay follows authored waypoints; it establishes continuity and visibility, not that a first-time human notices the fork unaided. The optional zoom is covered by the previous dedicated fixture, not a continuous out-and-back crafting playthrough. No Android, campaign completion or human acceptance claims.
