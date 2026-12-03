# Chapter I — use the survey water at camp

Camp now includes a visible berry bed. Press **E / X** beside the bed for three contextual actions: drink from your pack, plant with 1 packed water + 1 berry, or collect ripe food. Drinking adds up to 35 thirst points; it does not spend water at full hydration. One watering and berry produce two harvestable berries on the next existing growth tick (up to 20 active seconds). The menu and pause do not advance growth. Empty, seedling, and fruiting states are drawn from the same farm counters, and harvesting consumes the stored produce once.

The recovered Relay Chart still leads to the real Wind Survey. After opening the cistern it can pin the camp bed once a camp exists. Cistern water is ordinary packed water, not a quest-only item: wild water still works, and players need not discover the chart or do the survey to farm. No new save fields, clock, paid service, public release or acceptance promotion.

## Verification

- [Playable choice](evidence/camp-garden-choice.jpg) and [ripe crop in the world](evidence/camp-garden-ready.jpg) are actual gameplay captures.
- [Integrated playback](../production/chapter1-godot/tests/relay_chart_test.gd) walks from the Relay through the actual Wind Survey, obtains cistern water, crafts a camp, gathers wild berries and returns to the garden. The test verifies the water choice and exact inventory deltas, a planted checkpoint round trip, pause freeze, active growth, and a one-time harvest.
- **48** native connected-replay checks and **52** rendered-playback checks passed. **863** native assertions across 28 suites, plus **39** New/Save/Continue assertions across two processes. The independent Windows PCK cold boot passed (403,852 bytes; SHA-256 `bb3cf94de3aae322493fe6c97e9ab2bf0ffb479ade97c4fdc7f177ba75d5e7b0`).
- Runtime geometry is procedural and reuses existing materials. Small images are GitHub QA evidence only. Private Drive and asset registry unchanged. Revert this commit or restore the three previous scripts to roll back; do not touch save files.
