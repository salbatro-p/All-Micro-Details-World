# All-Micro-Details-World | WILDHAVEN
**Ashes of Tomorrow — v0.3 experimental browser prototype**

An original single-player third-person survival RPG. A former athlete survives a ten-year pandemic alone in his father's underground library, then emerges to rebuild a world reclaimed by nature. The goal is a vast systemic world, readable third-person exploration and a hand-painted cinematic aesthetic, not a clone of any existing game.

## START HERE — developer / AI agent
- [Current design index and precedence](docs/DESIGN_INDEX.md) — authoritative v0.8 decisions, historical vs current rules. [Clarity audit](docs/DESIGN_QA.md).
- [Complete onboarding](docs/DEVELOPER_ONBOARDING.md) — mandatory first read, permissions, setup, both-system update procedure.
- [Developer contract](AGENTS.md) — binding rules for every update.
- [Private Google Drive asset library](https://drive.google.com/drive/folders/1aeASkM2kRZ7rgRZxYmRD-QBYoPH6cp8j) — original and large assets; separate permission required.
- [Asset management v1.0](docs/ASSET_MANAGEMENT.md) · [Asset registry](assets/registry.json) · [Asset transaction log](docs/ASSET_CHANGELOG.md).

Both systems are linked, not publicly shared or automatically synchronized. Current: 6 verified original files in Drive, preview images in GitHub; playable experimental game v0.3; current approved design v0.8 (visual/science foundation v0.4). See onboarding for selective downloads and safe updates.

## Owner-approved Chapter I World Core v0.7
[Binding nine-decision specification](docs/design/WORLD_CORE_APPROVED.md) · [Arabic approval](docs/design/WORLD_CORE_APPROVED_AR.md) · [Machine-readable policy](data/design/world-core-policy.json). This supersedes conflicting v0.5 proposals; runtime remains v0.3. WC-07 revised to [PMWS](docs/design/PMWS.md): all unlocked worlds progress during gameplay; one detailed world; closure freezes all time. [Interactive preview](previews/pmws.html). Other eight choices unchanged; engineering parameters pending.

## Run the legacy prototype (not the approved Chapter I)
The legacy demo contains early encounters and power abstractions that are not part of production Chapter I. Do not use them as current canon.
Download `game/index.html` and open in a WebGL-capable browser. No server or external dependencies for this prototype. WASD / touch joystick, drag to orbit, Shift sprint, Space jump, E gather/interact, F defend, C craft, B campfire, R berries, V camera, Q dash after Riven. Browser-local save; existing v0.2 save key retained for migration. Reset is explicit.

## Visual and scientific canon (v0.4 design update; game remains v0.3)
[![Low-resolution cast index only; open the visual atlas for full-resolution originals](assets/reference/cast-reference.webp)](docs/VISUAL_ATLAS.md)

[Full-resolution private character references and visual review](docs/VISUAL_ATLAS.md) — thumbnails are navigation aids only.

- [Binding creative constitution](docs/CANON_CONSTITUTION.md)
- [Scientific powers bible](docs/SCIENCE_AND_POWERS.md)
- [Illustrated visual atlas](docs/VISUAL_ATLAS.md)
- [Expansive world atlas](docs/WORLD_ATLAS.md)
- [Decision log](docs/DECISIONS.md)

## Source of truth
- [Narrative bible](docs/NARRATIVE.md) — full premise, cast, arcs and endings (spoilers).
- [Game design](docs/GAME_DESIGN.md) — mechanics, progression and systemic world.
- [Art direction](docs/ART_DIRECTION.md) — target look, asset pipeline and quality gates.
- [Architecture and roadmap](docs/ROADMAP.md) — engineering and release gates.
- [Arabic overview](docs/AR.md)
- [Developer contract](AGENTS.md)
- [Verification](docs/VERIFICATION.md)
- [Archived v0.2](archive/Wildhaven_Frontier_Rising_v02.html)

The repo name is retained. WILDHAVEN is a working game title. v0.3 is a primitive-mesh playable experiment, NOT final character art or a production open world. The four cast members are fictional; redesign facial likenesses before any public release and use original/licensed assets only. No multiplayer or production engine migration yet.

## Chapter I and ASAG design v0.5 — owner direction
[Procedural Overworld](docs/design/CHAPTER_I_OVERWORLD.md) · [ASAG system](docs/design/ASAG_SYSTEM.md) · [Quartz exemplar](docs/design/ASAG_QUARTZ.md) · [Arabic discussion record](docs/design/DISCUSSIONS_AR.md) · [Standalone preview](previews/asag-quartz.html). Chapter I is natural survival and science-driven civilization only, no human encounters. All four cast arcs preserved for later chapters. Open design choices and illustrative targets explicitly labeled. Runtime v0.3 unchanged.

## ASAG Hybrid v0.8 — owner approved
[Full specification](docs/design/ASAG_HYBRID_APPROVED.md) · [Arabic](docs/design/ASAG_HYBRID_AR.md) · [Policy](data/design/asag-policy.json) · [Interactive preview](previews/asag-hybrid.html). Six ASAG decisions approved, 16 additional pending acceptance cases. Current playable game v0.3 unchanged; World Core/PMWS remain binding.

## Main protagonist — visual reference v1.0
[Anfa design and original reference images](docs/design/PROTAGONIST_VISUAL.md) · [Visual atlas](docs/VISUAL_ATLAS.md). Originals and supplemental generated concept sheet are verified in private Drive. No runtime model yet.

## Chapter I technical spike (separate runtime)
[Run and inspect](chapter1/README.md) · [Evidence and remaining gates](docs/CHAPTER_I_IMPLEMENTATION.md). Experimental partial implementation; legacy v0.3 unchanged. All 39 production gates remain uncertified.

### Current Chapter I spike 0.2
[Experimental client](chapter1/README.md) · [Separate volumetric terrain lab](chapter1/terrain-lab.html) · [39-gate acceptance audit](docs/CHAPTER_I_ACCEPTANCE.md). Industry, ASAG sample catalog and recoverable checkpoint implementation added. Not the completed Chapter I; no production gates certified.

### Chapter I spike 0.3
[Client and controls](chapter1/README.md) · [Acceptance audit](docs/CHAPTER_I_ACCEPTANCE.md). Modular irrigation, glass quality, live underground edits and renewable resource lifecycle implemented experimentally. Not full Chapter I.

## Native Chapter I project (Godot 4)
[Run the separate Godot project](production/chapter1-godot/README.md) · [Native verification and all 39 gates](docs/GODOT_CHAPTER_I_ACCEPTANCE.md). First integrated segment, not full chapter, release or replacement for the browser archives.

## Player Pass v24 review candidate
[Review and controls](docs/PLAYER_PASS_V24_REVIEW.md). Native campaign source only; do not confuse with verified v23 or the older main branch. Test isolated using `production/chapter1-godot/PLAY-PLAYER-PASS.cmd`.
