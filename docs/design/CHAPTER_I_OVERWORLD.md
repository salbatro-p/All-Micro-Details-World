# Chapter I — Overworld | Procedural survival and civilization
Design record v0.5 — 2026-12-01. Owner requested preservation of both recent design discussions in full detail. This is a specification, not a shipped feature. [Arabic discussion record](DISCUSSIONS_AR.md) · [ASAG design](ASAG_SYSTEM.md) · [Quartz example](ASAG_QUARTZ.md).
## Design direction and status
Owner requirements: dynamically generate terrain during exploration, stream and forget unneeded unmodified data, save modifications quickly, target smooth PC/mobile; very large islands preferred, climate/seasons/geology differentiate resources; first chapter is an entire natural survival/scientific civilization experience, no other human characters (including the four named cast), nature and predators only; discover real chemical/gaseous/solid raw materials and progressively transform them; ASAG theoretical index available at start; details/applications unlock as civilization advances; last page of Chapter I provides a guide to creating the gateway to Chapter II, which is the intended sole potentially non-scientific exception. Inspiration: Minecraft's procedural exploration and world transitions, Dr. Stone's science-driven civilization, Palworld's third-person view and freedom, Arcane's painterly color, lighting and characters. Original art and gameplay; do not copy proprietary assets. Preserve father/library/ten-year isolation, existing cast histories and science-based powers for later chapters.
Owner has since explicitly approved nine decisions in [World Core v0.7](WORLD_CORE_APPROVED.md), authoritative over any historical proposals below. Proposed parameters, names, options and examples below remain proposals unless explicitly marked owner-required. Existing v0.3 demo has early NPCs; keep it as legacy prototype, not authoritative Chapter I.
## 1. Deterministic procedural world
![Streaming zones](../../assets/reference/design/chunk-streaming.svg)
World Seed + World ID + generator version + stable global coordinates + feature IDs regenerate baseline. Generate large-scale landmass/tectonic/geologic/climate fields first, then elevations, drainage, rivers, erosion approximation, caves, strata, soil, biomes, vegetation, wildlife habitats, resources and curated landmarks. Avoid seams at chunk boundaries; generation cannot depend on travel order or thread completion. Terrain is freely editable smooth volumetric 3D (not visible Minecraft blocks); candidate SDF/meshing system subject to engine spike. Generate on demand and prefetch ahead of movement; cancel stale work, bound worker queues, stage CPU data and budget GPU upload/main-thread collision/navmesh creation per frame. Near ring full collision, physics, animals and interactions; middle ring prefetch and medium detail; far ring visual LOD/HLOD; beyond radius unloaded. Chunk dimensions, ring radii, worker counts and terrain representation TBD by engine spike; do not promise infinite coordinates or zero stalls.
## 2. Delta persistence
![Delta flow](../../assets/reference/design/delta-persistence.svg)
Store seed/version and changed state rather than the whole baseline. Untouched generated data may be discarded and regenerated. Preserve edits (tree removal, mining/depletion, placed structures, farms, digging), inventory, discovery journal, local ecology state and important world events. No forgetting meaningful changes. Natural evolution in distant chunks and other unlocked worlds follows [PMWS](PMWS.md): shared gameplay clock and bounded resource-limited reconciliation. Closure freezes global time; no wall-clock catch-up. Dirty-chunk queue with debounced writes, atomic journal/checkpoint, checksums, safe eviction only after durable save or retained pending journal, recovery after crash, versioned migrations. Keep player/global save separate from chunk delta stores. Stable identifiers for removed/generated objects. Distinguish temporary cache from durable state. On generator updates pin old worlds or migrate explicitly; never alter ground beneath saved buildings without migration. Test load → cut tree/build house/farm → unload → return → reload → same changes. Untouched chunk leaves no unnecessary terrain payload.
## 3. Archipelago and real distribution
The first world is an enormous archipelago with multiple biomes per island. Example names and resources, not final content or guarantee of deposits:
| Island | Conditions | Raw materials |
|---|---|---|
| Verdant | forest, plains, rivers | wood, clay, plant fiber |
| Ironfall | mountains, rock formations | iron ores, some copper ores |
| Ashborn | volcanic | basalt, obsidian, sulfur |
| Frostveil | glacial mountain | ice, rocks, mineral ores |
| Sunscar | desert/dry plateau | silica-rich sands, gypsum, salts |
| Emerald | tropical rainforest | plants, natural rubber, fruit |
| Saltwind | coast and salt lakes | salts, shells, limestone |
| Abyss | caves, rugged terrain | geology-dependent ores and groundwater |
Geological hosts, depositional processes, altitude, moisture and rock types determine resources; no arbitrary ore under every tree. Shared resources can occur on several islands, rare deposits only where supported. Geology is simplified game model, not simulated geological history literally. Seed must guarantee essential resources and story sites with reachable progression; a solvability validator and curated starting safety checks are proposed implementation. Seasonal climate: latitude, currents, altitude, prevailing wind, rain shadow and seasons; equatorial regions may have wet/dry cycles rather than four temperate seasons. Spring/summer/autumn/winter where appropriate alter foliage, rivers, crops and animal behavior. Sea traversal, route preparation and map discovery; exact transport mechanics TBD. The approved scope is near-unbounded hybrid procedural generation; the earlier 100–400 km² envelope is not a fixed cap.
## 4. Nature is the only enemy
No other human/NPC/companion/boss encounters in Chapter I; abandoned traces may exist. No Riven/Titan/Mechanist/Sultan until Chapter II or later; do not erase their stories. Prologue shelter and emergence remain. Region-appropriate wolves, bears, tigers, lions, crocodiles and other predators, prey, livestock/fish/birds; more danger at important sites where habitat, prey, water or dens justify it. AI: hunt, sleep, migrate, reproduce, protect young, defend territory, flee, rest; simulation LOD. Weather and hazards: storms, floods, cold, fires, drought, rockfall, terrain surprises. Hunger, thirst, fatigue, injury, disease abstraction, scarcity and exposure; no real clinical claims. Travel preparedness, avoidance and smart routes are alternatives to combat.
## 5. Food and agriculture
Initial gathering, safe in-game edible plants/fruit, fishing/hunting, cooking. Farming needs seeds, soil, water, growth time and season. Develop livestock, cooked food, preservation/storage, irrigation and advanced automated farms; nutrition/energy/hydration/diet diversity simplified for fun, not constant repetitive eating. Fermentation and preservation in game use abstract verified educational models, not real food-safety guarantees. Resource renewal and crop states persist across unloads. Separate raw vs cooked and spoilage. No magic domestication.
## 6. Scientific material system
| Type | Examples |
|---|---|
| Elements | C, Fe, Cu |
| Compounds | H2O, NaCl |
| Minerals | hematite, quartz, calcite |
| Rocks | granite, basalt, limestone |
| Gases | O2, N2, CO2 |
| Biological | wood, cellulose, wool, natural rubber |
| Manufactured | glass, steel, ceramics |
| Advanced | semiconductors, composites, smart materials |
Properties where relevant: composition, density, hardness, conductivity (electrical/thermal), corrosion and temperature resistance, phase, purity, provenance/host, hazards. Raw ore ≠ refined element ≠ alloy. Distinguish chemical, gas, solid and liquid material forms, mixtures and products. Real conservation and verified process dependencies; game-scale approximation rather than atom-by-atom simulation. ASAG database with stable IDs links resources → processing → inventions → practical evidence. Hazardous procedures remain abstract, not actionable real-world instructions.
## 7. ASAG as civilization engine
All Science & Architecture Guide (proposed corrected English expansion; owner originally “all sience and architect guide”; acronym preserved). Father's book with Anfa's notes during isolation. Encyclopedic reference, geological exploration, crafting/engineering, tech dependency graph, experiments and planning. Material images, optional 3D previews, locations, properties, processing stages, tools, uses and related inventions; unlock based on knowledge, observation, available equipment and verified practical milestones, not XP alone. Final Chapter I page is Gateway guide, unlocked at high civilization level. See ASAG_SYSTEM and ASAG_QUARTZ.
## 8. Civilization sequence (proposed tiers)
| Age | Milestones |
|---|---|
| 01 Primitive Survival | fire, stone tools, shelter, food |
| 02 Agricultural Revolution | farming, pottery, storage, settlement |
| 03 Metallurgical Revolution | ores, refining, alloys, advanced tools/workshops |
| 04 Mechanical Revolution | gears, levers, pumps, mechanisms |
| 05 Industrial Revolution | manufacturing, thermal energy, machines, transport |
| 06 Electrical Revolution | generators, motors, energy distribution |
| 07 Automation Revolution | electronics, sensors, programming, automation |
| 08 Advanced Science | advanced materials, optics, precision instruments |
| 09 The Gateway | final ASAG page, build and activate Chapter II gateway |
A lone human cannot recreate industrial supply chains unaided: salvage/repair pre-collapse machinery, automate labor progressively, manage energy, components, maintenance, production quality. No human NPC workforce in Chapter I. Ages are game abstractions; dependency graph supports parallel discoveries, no artificial universal chronology.
## 9. Chapter gateway architecture
![Chapter transition](../../assets/reference/design/chapter-gateway.svg)
Each chapter has independent world ID, seed, generation rules, save/delta namespace; shared protagonist and permitted inventory/knowledge/progression. Transition checkpoint → validate prerequisites → save occupied world atomically → unload detailed resources → reconcile destination to shared gameplay tick → load destination → verify spawn → commit active world pointer, recover safely on interruption. Keep prior worlds' detailed geometry/physics unloaded; retain compact PMWS state and reconcile earned gameplay ticks. Portal is narrative/UI mechanism, not the reason for performance. Owner selected mystery: actual nature remains unresolved until later chapters; no extension to other powers. Return to earlier worlds is approved, with persistent civilization and legitimate gameplay evolution. All unlocked worlds progress during play; app closure freezes all time. Transfer rules pending.
## 10. PC and mobile
Procedural generation alone can cost more CPU than prebuilt levels. Combine streaming, async generation, delta saves, LOD/HLOD, GPU instancing, simulation LOD, pooling, floating origin, adaptive quality, bounded memory and frame-time budgets. Engine spike compare Godot/Unreal/Unity on named low-end mobile and PC, no engine selection implied. Keep same world/canon/geometry for gameplay; reduce decorative vegetation, shadows, post FX, LOD, texture quality and distant simulation without altering deterministic resource placement or hiding important threats. Painterly art with deliberate texture/color/lighting, not expensive photorealism by default.
| Illustrative quality | Budget phone | Strong phone | PC |
|---|---:|---:|---:|
| target FPS |30|60|60|
| ms/frame |33.3|16.7|16.7|
| view distance % |30|60|100|
| vegetation detail % |35|65|100|
| shadows % |20|50|100|
| local wildlife sim detail % |35|65|100|
| effects % |30|60|100|
These percentages are mockup slider values relative to a future profile, not measured metrics; local wildlife gameplay must remain fair. Measure frame-time p50/p95/p99, long stalls, memory peak, GPU/CPU, heat/battery, save latency, generation queue and load time. Test real devices; mobile performance not guaranteed. No upfront generation of the full near-unbounded world.
## 11. Decisions approved — v0.7
All six earlier options and three later choices are now explicitly selected. See [binding nine-decision contract](WORLD_CORE_APPROVED.md) for detailed requirements and acceptance tests. Historical alternatives remain in DISCUSSIONS_AR.md, not current canon. Near-unbounded hybrid, full smooth deformation, mixed seed/guarantees, gateway mystery, return yes, balanced science, PMWS shared gameplay time and compact unoccupied-world simulation, critical-only story protection, closed-app time frozen.
## 12. Acceptance and next work
Legacy browser G1 remains outstanding; new engine spike first demonstrate deterministic neighboring chunks, edit persistence across reload and crash, terrain seams, biome/ore coherence and PC/mobile profiles. Art slice: 200m survival area, predator, ASAG Quartz interaction, no human NPC; 1 km² streaming pilot; then regional multi-island alpha. Later gateway roundtrip prototype and age progression dependency graph. Named cast only in later narrative slices. No changes to current game runtime.
## References (new stable links to support prior discussion)
- Minecraft Wiki world generation and seed: https://minecraft.wiki/w/World_generation ; https://minecraft.wiki/w/World_seed
- Godot threaded resource loading: https://docs.godotengine.org/en/stable/tutorials/io/background_loading.html
- Unreal World Partition reference: https://dev.epicgames.com/documentation/en-us/unreal-engine/world-partition-in-unreal-engine
- Visual reference brief: archipelago, tropical waterfalls, volcano, snow/fjords; seasonal spring/summer/autumn/winter forest; predators/storm/camp; farms/fishing/cattle/preservation; nine age workshops; glowing scientific gateway. Preserve these as art requests in visual atlas, not actual game screenshots or licensed assets.

## Approved ASAG Hybrid v0.8
The [six-decision ASAG contract](ASAG_HYBRID_APPROVED.md) governs civilization: theoretical index initially visible; progressive details and applications, foundational experiments, free modular engineering, quality and repair, Smart Blueprints. Maintain PMWS, scientific compression and seed solvability. Gateway remains final page. No implementation claim.
