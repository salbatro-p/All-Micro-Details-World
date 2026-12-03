# WILDHAVEN — Tidal Basin Landmarks v19

**GO for an uncoached playtest of the opt-in basin. NO-GO as a Chapter I release or a claim of competitor parity.** Builds on [v18](TIDAL_BASIN_V18_REVIEW.md) and the [competitive development study](COMPETITIVE_DEVELOPMENT_STUDY_AR.md). Canon, campaign entry point, campaign files, and the 39-gate acceptance result are unchanged.

## Player-facing change

The opening points toward the orchard and the distant ruined sluice, not a route-selection UI. Near the west ford, pale stones lead to carved posts and a gauge that moves with the collision/wading surface. On the east, the unbuilt bridge has empty sockets and an actual simulated wind indicator; further east, stacked cairns and stone treads lead to the already dry crossing. The brief at the stone describes what these shapes mean without listing a construction recipe. Interaction text still appears nearby. Optional readings (F3 or controller Y) expose exact water, stock and wind rather than filling the opening HUD. The trees show three states: dry, new leaves, ripe fruit. New world-space ground material, cedars and ruined masonry are original procedural art.

A v18 mismatch let the visible continuous tide and the shovel interaction disagree for part of a second. v19 uses the observed tide at the middle plug; the water ledger still advances on deterministic earned seconds. Restart/load refresh the rendered surface, gauge and physical depth immediately. No change in ledger or campaign save schema. The new test uses actual capsule movement and the same use handler to fill and deliver five separate buckets and finish the route without spending timber or stone.

## Reproduce

Run [PLAY-BASIN-LANDMARKS.cmd](../production/chapter1-godot/PLAY-BASIN-LANDMARKS.cmd). Click the window to capture mouse. WASD/left stick to move, E/X to use, F3/Y for readings, Esc or Start to pause/resume. F2 restarts the pilot; F5/F9 use explicit v19-only checkpoints. Old campaign and v18 saves are unaffected.

- [Opening frame](evidence/v19-landmarks-opening.jpg)
- [West ford exposed](evidence/v19-landmarks-west-low.jpg) and [same camera, west ford covered](evidence/v19-landmarks-west-high.jpg)
- Windows Godot 4.7.2, Quadro P1000 OpenGL Compatibility. Final source: 513 campaign + 48 existing basin + 51 new basin assertions = 612 native checks, zero failures across 20 suites. Separate GPU capture fixture 10/10; three frames reviewed at 1160×653. The detector compares the continuous tide at 7.2 vs 7.8 earned seconds and checks that the interaction agrees within the same integer second. Fixture ticks do not measure player route times.
- Independent pack boot passed. Local PCK size 308,904 bytes; SHA-256 `802c9f88b36ea3eb9e0717c019251f68f48cb40cbc853c1f44277deebcf22281`. Pack and local saves are not committed.
- Asset registry, external assets and private Drive unchanged; the Git evidence images were rendered from the game and are not runtime assets. Rollback by returning to the v18 commit/playtest or reverting the v19 commit on the private branch, without resetting saved games.

## Design review

The same water level visibly covers the opening, and the routes now have distinct silhouettes without arrows. That is progress in discoverability, not proof that players discover or prefer any route. The dry route is now fully verified but its five repeats are a pacing risk. Environment remains a stylized blockout; banks are planar, foliage repeats and the small pilot is not visually representative of the planned archipelago. Character art, animation, accessibility, mobile performance, wider chapter content, and real comparative playtesting are not certified. Do not expand this loop across the map until uncoached players can find a route and explain its cost, and choose whether to automate before the repeated trip becomes a chore. A fair v18/v19 test uses the same objective and stock, counterbalanced builds and no spoken hints, and captures first choice, first delivery, any wrong approach and the player's reason to cross again. No recruitment or user testing was performed.
