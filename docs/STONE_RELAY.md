# WILDHAVEN — Stone Relay expedition stop

Stone Relay is an optional salvage landmark in the live Chapter I overworld (approximately east/north of the opening, at world x=10, z=-8.54). It does not redirect the main campaign or require a new save. Look for the gold rails and Stone Relay sign.

- **Build shortcut:** after crafting a workbench, stand just south of the empty brass-marked footing. Enter Build mode, choose Timber ramp and face north into the opening. The game uses ordinary placement, cost (3 wood + 1 stone) and real ramp collision; the footing makes the aim repeatable. A wall or other placement cannot close the intended corridor.
- **Free alternative:** use the longer stone walkway from the east, without a bench or construction. Geometry follows the local seeded terrain.
- **Reward:** recover 4 wood and 3 stone with normal keyboard/controller interaction while standing on the raised deck. The short path spends resources but makes the approach direct and leaves a reusable solid ramp. Front walking without a ramp and pickup from below are blocked. The cache claim and player-built ramp persist in existing save records and cannot be farmed by reloading.
- The optional station yields to conflicting pre-existing saved construction; an old position beneath a new surface at the same footprint can resume above it, instead of spawning inside the stone. Extreme grades outside this authored walkable envelope can omit the optional site. No change to chapter completion, world-generation limits, save schema, or release gates.

## Evidence

Actual Windows renderer frames: [empty footing and path](evidence/stone-relay-approach-evidence.jpg), [ramp built by the player](evidence/stone-relay-ramp-evidence.jpg), [no-build east walkway](evidence/stone-relay-east-walkway-evidence.jpg). These are automated gameplay captures, not concept renders or a human review.

- [Native fixture](../production/chapter1-godot/tests/stone_relay_test.gd): **16/16** assertions on each of five seeds (54321, 77, 193872, 91802, 14211); **20/20** on the Windows GPU capture run. Tests use native player motion, exact cost and reward deltas, actual construction/interaction routing, controller event routing, checkpoint validation/reload, and a safe resume check. The fixture grants the bench on the build branch; ordinary bench crafting is separately tested by the campaign integration suite.
- **815** checks across 27 native suites; **39** additional New/Save/Continue checks across separate Windows processes; independent default-scene pack boot passed (395,644 bytes, SHA-256 `13b1e06c1791d1a4249cf30410c900b7ef9ed9618ccce6e50a81d247057c3081`).
- Code-generated geometry reuses existing shaders. New JPGs are only small QA evidence. Private Drive and asset registry unchanged; no new runtime asset files. Rollback: revert this commit or use the previous runtime sources; do not delete player saves. The optional spent/reward records remain compatible with the existing schema.
