# WILDHAVEN — AAA quality production roadmap (2026-12-04)
Owner requested a structured implementation plan and complete quality passes, not random feature additions. This is an internal production target, not an assertion of AAA budget, staffing, schedule, market success or certification. Current authoritative project: production/chapter1-godot/project.godot on main only. Baseline a51ff212c74da3578db69fa5c2749d4a511aed76. Historical branches and browser code are not active game projects.
## Product promise
Observe -> explore -> discover -> apply science -> see a useful physical consequence -> prepare for a harder expedition. Maintain freedom and readable risk. Original painterly art inspired by Arcane's light/material language, Palworld-like readable third-person exploration, Minecraft-like systemic freedom, never copy assets/UI. Preserve Anfa's approved reference, ten-year shelter story, nature-only Chapter I, nine ages and gateway mystery, all WC/PMWS/ASAG decisions. Prior 39 production gates are not waived. No release or spending without owner approval.
## Phases (dependency order; art/UI can overlap after the slice proves the loop)
| ID | Phase | Work | Exit gate | Status |
|---|---|---|---|---|
| P00 | Production foundation | Baseline, test harness, fail-closed gate, save isolation, profile and native evidence | Native import and critical regression; reproducible crash/save tests; fresh PC captures and frame metrics; identify exact commit. | native_review_open |
| P01 | First ten minutes | One complete optional expedition: shelter exit, tool/camp or coast, meaningful risk, visible payoff and return with a useful rule. | 8/10 new players craft first tool within 5 min unaided; >=2 viable routes; 6/10 reuse a rule elsewhere; observe voluntary continuation without coaching. | planned |
| P02 | Anfa and player feel | Approved original character turnaround -> sculpt, retopo, UV, hand-painted PBR, rig, animation, LOD; camera and locomotion; contact, traversal, accessibility. | Approved front/rear/side model at play distance, no serious clipping, measurable tool contact <=3.5 cm in defined fixtures, controller/mouse, actual video and user review. | planned |
| P03 | World art and atmosphere | One polished coastal region: authored silhouettes, terrain layers, foliage, rocks, weather, lighting, sound and landmark sightlines; measured rendering cost. | Fresh gameplay frames at 720p/1080p day/night/weather; readable resource shapes and risk; no path/collision conflict; device budgets met. | planned |
| P04 | Survival and wildlife | Deepen deer/boar behavior before predators and more species; readable warnings, avoidance, escape, food/water/shelter, meaningful recovery. | Predictable risk and multiple responses, no unfair hits or resource duplication, actual playtests and AI navigation/streaming tests. | planned |
| P05 | UI/UX excellence | Illustrated inventory, craft and build preview, ASAG quick/engineering/science views; progressive disclosure; accessibility, AR/EN/TR localization planning. | Mouse/controller navigation, 720/900/1080p no overlap, text scaling, icon+text/audio redundancy, usability tests without explanations; Arabic RTL review before certification. | planned |
| P06 | Science and civilization | Nine approved ages, real science/evidence, modular ports, quality, diagnostics, energy, factory scheduling and automation; integration with actual exploration. | No impossible physical claims, independently reviewed scientific sources, no free materials/energy, working alternate recipes, approved ASAG tests and deterministic ledger. | planned |
| P07 | Living open world | Seed-solvable islands, geology, climate, ecosystems, volumetric edits, hydrology/structural limits, LOD/streaming and PMWS bounded reconciliation. | 200m slice then 1km² pilot then regional alpha; all unlocked worlds progress only earned gameplay time, one detailed resident scene, cross-seed routes and measured memory/time. | planned |
| P08 | Chapter I completion | Complete required content across all nine ages; final ASAG page and mysterious gateway only after civilization proof. No other humans in Chapter I. | Complete start-to-gateway routes without debug grants, alternate orders/seeds, saved return and full 39 binding gates reviewed with evidence. | planned |
| P09 | Release quality | Independent playtest, stability, platform builds, localization, asset rights, save migrations, performance and distribution. | No known critical/high severity release defects; PC/Android target device matrix, measured frame times, release candidate approval and private versioned assets; no automatic public release. | planned |
## P00 execution order
1. Freeze exact source baseline, inspect actual existing evidence, distinguish old builds from current source. Done: GitHub readback.
2. Provide one native regression entry point with explicit QA flags, timeout, captured stdout/stderr, exit status AND positive assertion summary, no false green if Godot logs an error. Done: source and wrapper self-tests.
3. Actual Windows execution is now recorded in packets 26/27: import, extended 34-suite regression and separate save/Continue pass; installed Godot and real local GUI used. See [latest native evidence](P01_NATIVE_EXPANDED_20261204.md).
4. Current-main regression, five native seed routes, PC captures and frame metrics are collected. Physical controller/Android, sustained shipping performance, final art review and independent first-time-player acceptance remain open. No automatic P00/P01 or 39-gate signoff.
## Execution protocol per work packet
A. Inspect current main SHA, active work, binding design, asset registry, existing evidence and dependencies. B. Define defect/desired behavior, reproduction and measurable acceptance before implementation. C. Build a small integrated slice, no parallel game or permanent branch. D. Run unit/integration/real renderer and save tests as appropriate; record exact SHA, engine, hardware, settings, failures and captures. E. Three reviews: player (fun, agency, feedback), developer (architecture, stability, performance), art/UI (silhouette, composition, legibility, accessibility). F. Fix and rerun; any critical regression blocks promotion. G. Register large assets immutably in private Drive, verify hash/size and rights; source-only updates log Drive unchanged. H. Verify main readback without force, document rollback and update gate state. Never conflate source review with native execution or independent playtest.
## Proposed performance targets — not measurements
Choose minimum/recommended hardware after P00 measurement (historical Quadro P1000 Windows is one reference, not a final specification). PC recommended 1080p 60fps target, p95 frame time <=16.7ms; minimum and Android 30fps target, p95 <=33.3ms, bounded memory, no repeated long streaming stalls. Record CPU/GPU times, p95/p99, peak RAM/VRAM, residency, loading, 30-minute traversal and soak. Do not silently lower simulation fidelity or change gameplay to meet FPS; choose scalable quality and budgets from evidence. Full P09 requires actual target device matrix and user approval.
## Next work after native green
P01: complete optional first expedition in one zone, including a visible cause-and-effect from water/crossing/crop, then reuse at another site. No extra content just to inflate counts. Integrate feedback with camera, art and ASAG. Start P02/P03 professional asset production concurrently only once blockout motion and composition are validated. Final quality is demonstrated by real frames and people, not check counts.
## Current limitations
The previous 336 native checks on axe/fieldcraft/chapter/player/expedition relate to prior code, not this baseline or its new shader/feedback changes. No claim of final gameplay/visual quality or chapter completion. Review notes are proposed production ordering; canon, material costs, saves, art rights and original scope remain unchanged. No paid services or public publishing.

Wrapper evidence: 10 unit checks and two fake-engine end-to-end scenarios passed. Exact source blob verified against the local file. Native results remain blocked, not inferred from simulation.

## P01 packet 1 preparation
[Route outcomes](P01_FIRST_EXPEDITION_PACKET_1.md) source implemented without promoting P00 or P01. Complete native regression and graphical/player review before broader production.

## P01 packet 2
[Readable cause and effect](P01_FIRST_EXPEDITION_PACKET_2.md): source implemented; P00 and P01 blocked on native evidence, independent learning and real visual quality not demonstrated.

## P01 packet 3
[Wildlife readability](P01_FIRST_EXPEDITION_PACKET_3.md): source implementation and fixtures, native/player evidence pending. Not P04 completion.

## P01 packet 4
[Sensory survival feedback](P01_FIRST_EXPEDITION_PACKET_4.md): grounded movement cues and early oxygen warning source implemented. Actual engine/audio/playtest required. P00/P01 remain unapproved.

## P01 packet 5
[Player control and camera feel](P01_FIRST_EXPEDITION_PACKET_5.md): manual priority and conservative camera easing. Source only; engine verification required before gate promotion.
