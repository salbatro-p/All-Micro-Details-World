# Fivefold archipelago area expansion (owner request)

All 16 overworld islands, including the main starter, use horizontal area factor 5 and linear factor sqrt(5) = 2.23606797749979. All outer polygon vertices, centers, bounds, coast modulation wavelength and area targets scale together from the origin. Inter-island distances scale by sqrt(5), so sea area scales by 5 in the expanded footprint. The starter opening and transition within 105 m retain the prior terrain; 105–200 m blends into the scaled template; starter area is a measured approximation rather than an exact polygon. Vertical relief amplitudes, sea level, player/building/object sizes and other worlds are unchanged. The world limit increases from 7500 to 16771 m; atlas O fits enlarged starter and P fits archipelago by viewport aspect ratio, with additional coarse sample spacings. All island IDs remain unchanged. Island 11 remains provisional.

Reference target dry land: 31.482 to 157.412 km², starter target 0.178 to 0.890 km². Independent JS dry-mask screening on five seeds: 16 substantial separate components each, zero overlap or mixed IDs; starter area ratios 5.1292, 5.1374, 5.1364, 5.1376, 5.1372; worst external sampled polygon error 1.34%. This is not a Godot native run. Native regression expectations updated; native import, collisions, terrain streaming, cave coverage, opening campaign playthrough, ocean traversal, old-save resume, map visibility and performance are NOT verified. Prior saves are not moved or deleted; backup/new expedition recommended because locations outside protected core may be changed. No new settlements, animals, resource density, or ocean transport content added.

# Owner sketch archipelago (2026-12-11)

Previous canonical height sampler had 9 islands (starter plus 8). New sampler has 16: preserved starter plus 15 reference polygons. Number 11 is absent from the supplied drawing; provisional new island in the gap west of starter, south of 1 and north of 4. All other outlines manually traced, no perspective correction; scale 6.25 m per displayed reference pixel, calibrated to the established ~178,000 m² starter. Small seed-dependent coast modulation limited to ±6 m. Main island center, opening within 64 m, relief, and non-overworld worlds unchanged. P atlas overview now centers on the archipelago; not just a decorative map. No new authored settlements/biomes, route unlocks, save migration or gameplay content implied.

| Island | Target polygon area m² | Ratio to ~178,000 m² starter |
|---|---:|---:|
| 1 | 297061 | 1.67 |
| 2 | 365393 | 2.05 |
| 3 | 1258545 | 7.07 |
| 4 | 2995595 | 16.83 |
| 5 | 2626604 | 14.76 |
| 6 | 1365287 | 7.67 |
| 7 | 440613 | 2.48 |
| 8 | 463544 | 2.60 |
| 9 | 1254331 | 7.05 |
| 10 | 652244 | 3.66 |
| 11 | 232496 | 1.31 |
| 12 | 4073611 | 22.89 |
| 13 | 5295087 | 29.75 |
| 14 | 3746014 | 21.05 |
| 15 | 6238066 | 35.05 |

Independent JS 16 m sampling for five seeds: 16 substantial connected land components, no merged island ids, external area deviations below 8%. Starter model in JS is an approximation; native test remains mandatory. Native test updated for the expanded ocean fraction, count, per-island area, preserved start and shared atlas sample. Existing save positions outside starter may be over water or buried: back up and use new expedition for validation. Native Godot import, world_landforms_test, atlas_overview_test, starter_island_expansion_test, starter_mountain_test, coastal_flow_test, ocean_test, full campaign, physical ocean crossing and profiler review NOT RUN. Original source documentation retained below for history.

# Nonperiodic overworld geography
Canonical sampler shared by actual terrain, local and regional atlas. Nine bounded island masks with seed-dependent domain-warped coastlines and nonperiodic value noise. Ridges and valley modulation are erosion-inspired, not hydraulic erosion. Ocean floor -5.5 m, existing voxel ceiling limits peaks to 13.5 m; no new ore mechanics. Opening within 64 m and other chapter world far_shore preserved. Existing four starter ridges blended into irregular outer coastline.
Independent JS sampling for seeds 54321,100579,29764,8063,6262: 97.8584%,97.8276%,97.9082%,97.8922%,97.8181% ocean in 16.384 km square at 32 m spacing; starter dry area 182776,178100,171084,178320,169776 m² at 2 m spacing; zero wet samples in 82–170 m annulus; ~13.292 m peak. These are formula estimates, not native test results. O fits starter, P centers ocean overview; minimum zoom .015625. No saved files accessed or migrated; old remote structures/positions may now lie over water or in raised terrain. Back up old saves or use a new expedition for validation. Superseded old tests that prohibited any lowering or outer geography change; retained core and other-world equivalence and added world coverage. Native Godot import, tests/world_landforms_test.gd, atlas_worker_equivalence.gd, atlas_overview_test.gd, starter_island_expansion_test.gd, starter_mountain_test.gd, coastal_flow_test.gd, ocean_test.gd, full campaign, visual and performance review remain required.
