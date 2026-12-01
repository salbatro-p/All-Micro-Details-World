# World atlas — expansive open world target
![Chapter I archipelago concept: seed-dependent islands and curated landmarks](../assets/reference/design/overworld-archipelago.svg)
Current approved design: near-unbounded procedural island world; diagram is illustrative, not a fixed seed/map. [Historical region network](../assets/reference/world-regions.svg) preserves earlier later-chapter location proposals only.
The owner requires a very large explorable world. Historical 100–400 km² planning envelope is not a limit on the approved near-unbounded world. Measurable pilot areas and content density remain engineering targets, not a claim of implemented area. Begin with 200 m art slice, then 1 km² traversal/streaming pilot, then 10–25 km² regional alpha, then expand in gated increments. Distances, area and counts are proposals, not claims of current content. Preserve the joy of discovery rather than empty land.
## Region identities — retained proposals
The four named cast locations are later-chapter candidates only, not connected Chapter I encounter locations. Other biome concepts may be adapted to procedural islands.
| Region | Palette / landmarks | Ecology and gameplay |
|---|---|---|
| Green Valley | moss/amber; hatch, library, lake | first camp, deer, wolves, water and weather |
| Lantern Ruins | teal/amber; viaduct, tunnels, relay | Riven, navigation, cover and rescue |
| Broken Quarry | slate/violet; terraces, rails, mineral seams | Titan, material science, rockfall, repair |
| Clockwork City | ink/ivory/brass; power hubs and bridges | Mechanist, automation, citizens, resource networks |
| False Sky Observatory | cobalt/violet/crimson; dome, mirrors | Sultan, optics, perception and memories |
| Coast & delta | turquoise/copper; drowned port, estuary | tides, wetlands, water transport, birds |
| Highland & snow | cold blue/ivory; passes, hydro stations | temperature, altitude, traversal, regional predators |
| Savanna & drylands | ochre/teal; grassland, reservoirs | water scarcity, seasonal migration, region-specific predators |
| Dense forest | emerald/indigo; canopy and research station | ecology, shelter, biodiversity, navigation |
| Reclaimed metropolis | moss/steel/gold; transit, rooftops | late reconstruction, settlements and logistics |
## World systems and streaming
Persistent stable region/chunk IDs; layered terrain, navigation and object streaming; world-origin precision strategy; deterministic seed with authored landmarks and authored quest triggers; distant wildlife approximation; finite resource networks and regional climate, season and water cycles; no arbitrary mixing of species. Regions connect by roads, trails, rivers and transit routes. No large invisible walls except explicit safety boundaries. Discovery through horizon silhouettes, local clues, sound, maps and paths. 
## Expansion gates
200 m: target art, one predator, ASAG Quartz and meaningful camp loop; no human NPC. 1 km²: streaming without visible stalls/holes, saved state continuity, camera/collision, landmark navigation and real device profiling. Regional alpha: multiple biomes with distinct ecology, quest and hazards, traversal time/density measured by playtest. Further increments: verify memory/frame-time p95, loading, save size, pathing, repeatable generation, no orphan quests; measure meaningful encounters per traversal interval rather than filling map with repetitive markers. Track actual playable km² separately from planned area. No scale expansion before the previous quality gate passes.

## v0.5 revision
Chapter I is a procedurally generated archipelago of very large islands with region-specific seasons and geological resources. Earlier named cast locations preserved as later-world candidates, not Chapter I encounters. Earlier area envelope is illustrative, not a settled bound. See [Overworld](design/CHAPTER_I_OVERWORLD.md) for islands, generator, hazards, deltas and open scope choices. G2 wildlife-only slice with ASAG replaces old human-NPC slice for Chapter I.

## Owner-approved World Core v0.7 (2026-12-01)
The [nine-decision contract](design/WORLD_CORE_APPROVED.md) supersedes conflicting v0.5 proposals. Near-unbounded hybrid archipelago; smooth volumetric free edits; distinct new seeds with guaranteed essentials/landmarks; mysterious gateway; persistent return; real science with compressed long processes; all unlocked worlds progress during gameplay under PMWS; narrowly protected critical story elements; all time frozen on application closure. Only the occupied world is loaded in detail; distant chunks and other worlds use compact shared-clock simulation. See [PMWS](design/PMWS.md). No wall-clock catch-up. [Arabic approval](design/WORLD_CORE_APPROVED_AR.md). Runtime v0.3 unchanged.
