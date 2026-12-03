# Relay Field Chart — from salvage to a working cistern

In the live Chapter I campaign, taking Stone Relay's supplies also makes **Field Kit → Field chart | Wind Survey** available. Earlier profiles that already claimed the cache get the same chart without a new claim or inventory grant.

- Before a real bearing is recorded, pin the free Sheltered Ridge or Wind Cut. The chart shows the handline cost (2 wood, 1 fiber) and current stock. Both first point to the field station, then their mapped approach. The bearing is a compass target, not a guaranteed navmesh path.
- A pin is optional and replaceable or clearable. A pin never starts the actual survey, records a bearing, removes wind, or grants water. After a real bearing, the page tracks the next unfinished leg; after filing results the cistern becomes the target and the page reports readiness in active seconds.
- During the tested connected route, Anfa walks into Stone Relay without building, salvages stock, walks to existing reeds, collects fiber, uses the actual station, spends relay wood plus gathered fiber to construct the real wind handline, traverses during a gust using native movement, records gauge evidence, and returns for one water. The existing survey still works without ever visiting Stone Relay.
- Claim and completion are already saved. A manually selected pin is per session and clears at expedition/profile change. No save migration, new reward flags, changes to art assets or Drive, or Chapter I completion claim.

## Evidence
- [Initial chart](evidence/relay-field-chart.jpg) and [completed route / cistern](evidence/relay-cistern-chart.jpg): actual Windows game renderer.
- [Native gameplay replay](../production/chapter1-godot/tests/relay_chart_test.gd), `-- --qa-fresh --qa-campaign`: 28 checks headless and 30 renderer checks on final code. 27 other native suites (815 checks) and the separate 39-check New/Save/Continue campaign replay passed during integration.
- Windows PCK default-scene boot passed, 399,076 bytes; SHA-256 `3d526604091cbef3051c18b6ceea775b927270073b26518c636c1f6fb1984c4c`. No public release.
- Revert this commit or restore the prior runtime files to roll back; existing saved records are unchanged.
