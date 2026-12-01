# Persistent Multi-World Simulation — PMWS v0.7
Owner approved 2026-12-01. Replaces WC-07 v0.6 only. Other eight decisions, including WC-09 closure freeze, remain binding. Design specification, not game implementation. [Arabic](PMWS_AR.md) · [World Core](WORLD_CORE_APPROVED.md) · [Interactive preview](../../previews/pmws.html).
![Shared clock](../../assets/reference/design/world-clocks.svg)
## Approved behavior
A single persisted global gameplay clock advances for all unlocked chapter worlds while playing, regardless of occupied chapter. I→II and II→I are symmetric. Three simulation tiers: complete 3D/physics/AI near player; reduced simulation in distant chunks of occupied world; compact mathematical/event simulation in other worlds without terrain meshes, rendering, detailed physics or individual animal movement. Application closure stops all time; no real-time offline rewards, losses or catch-up. Minecraft is an inspiration, not a claim that it simulates all unloaded chunks. No physical time manipulation or explanation of the mysterious gateway.
| System | While player explores another world |
|---|---|
| Plants/farms | growth, irrigation, yield subject to seeds, soil, water, climate, storage |
| Factories | production until material, energy, storage, maintenance or fault limits |
| Robots | authorized automated tasks subject to energy, tools, materials, wear, protection |
| Livestock | growth/reproduction with feed, water, habitat constraints |
| Wild ecology | aggregate population, predators/prey, carrying capacity; no individual pathfinding |
| Weather and seasons | deterministic region-level evolution, different local climates |
| Resources | renewable stocks regenerate at bounded rates; finite ores do not magically renew |
| Food | spoilage and preservation according to conditions |
| Batteries | consumption/charging, capacity and conversion losses |
| Terrain/buildings | durable edits persist; modeled automated/natural changes respect protected story elements |
| Research | eligible automated processes advance; manual observations and decisions never auto-complete |
## Proposed implementation contract
GlobalClock: persisted monotonic integer simulation ticks; advance by accepted gameplay steps, independent of FPS, OS clock/date/timezone. WorldState: stable world ID, seed, generator version, delta index, last reconciled global tick, per-system records and timers, energy/inventory, environment and event queues, schema versions. Separate residency from simulation eligibility. Only one detailed resident world; other worlds may retain compact records. No enumeration of infinite territory; track changed/registered systems and compute untouched baseline from seed and time. Initialize newly unlocked world at explicit tick; exact locked-world initialization policy remains pending.
Reconcile from last cursor to target earned global tick via bounded batch/event intervals; use exhaustion, storage, weather, season, completion and maintenance boundaries. Stable ordering (tick, priority, stable ID), deterministic random streams, fixed-point accounting where appropriate. Shared resource ledger prevents simultaneous consumers spending same stock or power. Process chains respect upstream timing and capacity, no free cycles. Track atomic state+cursor commits, idempotent event IDs, crash replay. No full-frame simulation for long absences, no fictitious robot work or unsupported catastrophic losses. Reconstruct local entities coherently from aggregate records and stable IDs; never resurrect harvested resources/objects. Bound CPU/RAM/IO, prioritize destination and visible records; if necessary show reconciliation progress rather than omit events. Measure on actual Android/PC, no FPS guarantee.
Gateway transaction: checkpoint global tick/source edits/player → unload source detailed state → reconcile destination to same earned tick → load and validate spawn/protected access → atomically commit occupied world pointer. Return preserves civilization and all durable changes, plus legitimate gameplay-time evolution, not exact former dynamic state. Interruptions resume last durable transaction or idempotent replay; no item duplication/loss. Transfer rules/activation costs remain pending. Recommended pause during loading/mobile OS suspension, exact menu/loading policy pending. Close: save clock/cursors/journal, stop all progression; restart from durable tick, reconcile only previously earned gameplay ticks, not wall time. Crash may lose uncommitted frames. Future v0.6 save migration needs explicit tick mapping, no invented retroactive accrual. Current prototype untouched.
## Factory demonstration (illustrative game values)
5 kg/h max, 1 kg raw per kg product, 3 kWh/kg, 100 kg free storage. For whole-unit example Q=min(5t,R,floor(E/3),100). t=10 h, R=80 kg, E=120 kWh yields 40 kg, raw left 40 kg, energy used 120 kWh, energy left 0. Limiting constraint(s) displayed; no new resources after input/energy/storage exhausted. Values are illustrative, not real industrial yield or approved balance. Complex connected systems require event dependencies and resource ledger. Preview clock and calculator are independent demonstrations, not game runtime.
## Acceptance additions — all pending
- PMWS-T01 bidirectional I→II→I→II; same earned global time for unlocked worlds, no other-world full geometry/physics residency.
- PMWS-T02 example factory and zero input/energy/storage, ties and saturation.
- PMWS-T03 connected producers/consumers, shared ledger, no double spend, no free cycles; batch vs reference step equivalence within defined tolerance.
- PMWS-T04 farms, robots, ecology, weather, season, spoilage, renewable resources and power progress within constraints; PSE critical paths protected.
- PMWS-T05 repeated reconciliation, crash midway, reload and switch; no duplicate production or lost committed state.
- PMWS-T06 app closure and arbitrary OS time jumps; zero new gameplay time, only earned pending events reconciled.
- PMWS-T07 many settlements/worlds and long gameplay absence, bounded CPU/RAM/IO, no full-world iteration, no skipped events; real device sustained profiling.
- PMWS-T08 locked-world initialization prevents unintended retroactive rewards; exact initialization policy pending.
Retain 15 World Core tests, revise T08/09/10/13/14/15; eight PMWS tests added. All 23 are design acceptance cases, not executed. Exact models, tick rate, scheduler budgets, hardware, engine, pause and locked-world policies pending. Preserve scientific canon, ASAG, smooth terrain, story protection, chapter return, asset management.

## ASAG v0.8 integration
[ASAG Hybrid](ASAG_HYBRID_APPROVED.md) is approved: manual discovery/reading and foundational player actions never auto-complete; eligible automated tests after mastery may advance on shared earned gameplay ticks, subject to equipment, calibration, quality, power, samples, storage and maintenance. Commit resource use, job output and evidence with cursor/idempotent ID. Logical faults produce diagnostic report and repair/retest route; stop jobs without prerequisites. Modular systems need validated coarse simulation before unattended operation. Closure freezes all. See ASAG-T12, PMWS-T03/05/06.
