# WILDHAVEN Chapter I — Contact v17

**GO for isolated Windows playtest. Not GO for AAA, Chapter I completion or public release.** The 39-gate audit remains 35 partial, 4 pending, 0 certified.

This pass follows the [Fieldcraft competitor study](FIELDCRAFT_V16_REVIEW.md) and distinct game design, physics and visual reviews. The references are for workflow and readability, not assets or measured performance parity. No outside players have tested the changes.

| Area | Implemented and checked | Critical remaining gap |
|---|---|---|
| Movement and camera | Keeps v16 acceleration/braking and analog aiming. Collision compression remains native and immediate; the camera now has a separate offset that eases outward without extending beyond the engine's swept cap. The outdoor camera has a larger yaw-relative shoulder offset, retracts next to a side wall, and retains the smaller interior offset. | Exercise multiple FOVs, climbs and doorway/arch passes, controller hardware, and 1080p/Android performance. The two measured camera obstacles are native fixtures, not every environment. |
| Resource readability | [Quartz has a distinctive pale faceted silhouette](evidence/v17-vein-target.jpg), and stone seams have visible bands. Deposits have solid collision. The world contact cue is on the genuinely reachable aimed deposit after both body and camera line-of-sight checks. Chip/audio origin uses the same physical contact point. Prompt is lower to make contact readable. | Large landscape distribution, found/depleted resource persistence beyond starter sites, hauling and fine-grained veins, richer production animation. |
| Interaction design | E is deterministic proximity interaction; left mouse / right trigger deliberately aim. Recipe feedback still guides the first chain and older fixtures still earn their materials. | First tools should open a choice of worthwhile activities, not a single next task. Test availability of alternative routes, pacing and reward utility with uncoached players. |
| Environmental art | [Split Ridge](evidence/v17-split-ridge.jpg) gives the survey coast a separate silhouette and material apron, with six matching convex collision shapes. It is not a gateway, does not modify the lore, and can be visited from the existing survey region. | Distinct regions and production-quality material/character art, broad traversal vistas, season and wildlife variety. No claim of global graphics completion. |

## Windows evidence

- **513 native checks, 0 failures across 18 suites**; includes 13 new Contact checks, the original Fieldcraft progression and earned Foundation cycle (nine pump cycles, one harvest). Key tour includes F1 through the existing routes and F12 at Split Ridge. Two native GPU screenshots independently captured on Quadro P1000 / OpenGL Compatibility, Godot 4.7.2, 1280×720. Staged camera poses, not a human playthrough.
- Native wall fixture: clear cap **5.600 m**, blocked cap **2.078 m**. Maximum adjacent outward sample **0.565 m** at 60 Hz in the measured recovery, never above the sampled safe cap, returned to **5.600 m** rounded. Side-wall fixture: shoulder retracted below 0.30 m and recovered above 0.69 m after clearance. Fixture motor: v15→v16/17 stop travel **0.461→0.303 m** at 4.10 m/s. Not a measured competitive latency/FPS improvement.
- Windows PCK **267332 bytes**, SHA-256 `b48880501dbfa6b63076f5500f70e4b92404dcfbc5090585d283ff56bfb65c3a`; separately launched using only the PCK and engine in the build folder.
- **Contact v17 Playtest (no saves)**: F1 begins the playtest opening, F12 overlooks Split Ridge. See [playtest guide](../production/chapter1-godot/PLAYTEST.md).
- No external assets, no paid services, no public release or `main` changes. Original game-native meshes, shader changes and two small private evidence captures; Drive and asset registry unchanged. No new save schema versus Fieldcraft v16. Roll back by closing v17 and returning to the existing v16 window, or reverting this commit. Owners' actual saves were not touched.

## Before calling this a competitor

The meaningful next design test is a first-tool unlock that presents e.g. a build-assisted route and a freely accessible riskier route, both useful for onward production and both persistent. Instrument the decisions, time/harm/resource use, repeated-input errors and camera contact visibility. Validate with uncoached players experienced in comparable craft/survival games on mouse and controller, and run sustained target-hardware profiling before considering shipping. Procedural avatar and route assets are still visibly provisional.
