# Survival interaction and clock correctness — 2026-12-06

Base: `026cdb24b42c2532d85f3616ef5629fe651db76a`. Official Godot project only. No alternative project, branch, save migration, asset promotion or economy rebalance.

- Added illustrated Eat berries and Drink water actions to the existing Field Kit, including current meters, disabled states and supply feedback. Keyboard actions share the same transaction; full meters never consume stock. Existing amounts (+20 food, +35 water) and costs remain unchanged.
- Fixed batch survival damage: damage counts only earned 12-tick boundaries at or after the first actual depletion of food or water. Previously any batch ending with an empty meter incorrectly charged damage for the entire interval. One-tick behavior, shared clock and offline freeze remain unchanged.
- Clarified recovery supply cost message.
- Authored regression cases in existing chapter and player-pass suites. A separate independent JavaScript arithmetic reference passed 2,500 combinations of starting tick, supply levels and batch sizes, including clock cap. This is arithmetic validation only, not Godot execution.
- Native import, UI focus/gamepad behavior, save roundtrip, actual gameplay and performance have not been rerun in this session (Godot unavailable). Before considering this pass accepted, run the chapter and player-pass tests, extended native campaign, real keyboard and physical controller tests, and compare UI at 720p/1080p. No AAA or P00/P01 acceptance claimed.
- Existing environment report records 6/25 warmed cameras at 16.67ms p95, hard LOD transitions, real frame spikes, unfinished art and independent human acceptance. The next quality gate must address frame consistency and actual first-ten-minute engagement rather than accumulate more features.
- Drive unchanged — no asset changes or permissions modified. Registry unchanged. Rollback: revert this scoped commit without resetting user data.
