# Runtime validation gate — 256 candidate animals

Runtime fixes: full habitat candidate pool retained; failed cells rotate deterministically through all valid choices rather than only the first four. One load attempt per scan remains. Namespaced/case-varied animation names resolve to imported names, medium-specific motion aliases added; terrestrial visual foot alignment uses collider half-height. Failures record explicit rejection reason. No art approval or production population certification implied.

QA runner uses the same imported models, LOD adapter, _spawn, CharacterBody3D, actual native collision and AI tick; each animal is tested separately in a synthetic flat physics fixture with appropriate land/air/water medium. It reports missing imports, bounds, placement failure, initialization, animation availability/active clip, displacement, decision count and probes. It is not an actual archipelago playthrough, verified gait/foot contact or visual inspection. Freshwater fixture uses the first real lake's coordinates and depth with synthetic floor; marine fixture uses -110 m. No normal save is touched. Tests are sharded by sorted species IDs, report one JSON row per species. A failure stays visible and does not change the release flags. Native execution status at commit: NOT_RUN.

Run from production/chapter1-godot with installed Godot 4.7.2:
```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://wildlife/ecosystem/qa/runtime_gate.gd -- --shards=1 --shard=0 --report=user://wildlife-runtime-report.json
```

For CI or repeated local runs, 8 shards cover all 256 IDs (32 each); use --shards=8 --shard=0 through 7, distinct reports. Run tests/world_deployment_test.gd and tests/water_geography_test.gd separately. Full in-world location coverage, player damage policy, behavior fidelity, performance and native art review remain separate gates.
