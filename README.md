# WILDHAVEN — Chapter I
**One project. One active branch: `main`. One game: Godot.**

An original third-person survival and science-driven rebuilding game. Anfa emerges after ten years alone in an underground library. Chapter I is nature-only, with free exploration, crafting, survival and scientific discovery.

## Play / العب
1. Download or update **main**: [Download ZIP](https://github.com/salbatro-p/All-Micro-Details-World/archive/refs/heads/main.zip).
2. Extract, then run **`PLAY-WILDHAVEN.cmd`** at the repository root (Windows; Godot 4 required). If Godot is not found, drag your executable onto the launcher.
3. Alternatively import [the only active project](production/chapter1-godot/project.godot) and press F5. Use New expedition or Continue; previous checkpoints remain local.

WASD + mouse · Space jump · Shift sprint · Ctrl sneak/dive · E/right-click use · LMB gather · I Field Kit · J ASAG · F1 controls · Esc pause. Optional route choices in Field Kit guide tools, food or coastal exploration; they never force a quest. [Controls / engine details](production/chapter1-godot/README.md).

## Coastal graphics — canonical main
The normal game now includes the sunlit limestone, meadow, floral, ocean and sky art pass, including editor F5. For the full existing authored mesh/map enhancement, download [Coastal Art Kit v1.1](https://drive.google.com/file/d/16kwCWYl7H9FKekVrlhA9yiZ-N2kweduv/view) once to Downloads, then run the same `PLAY-WILDHAVEN.cmd` (Python 3.10+ and Godot 4). The launcher verifies exact ZIP and ten runtime files, then runs the actual canonical project using its normal save namespace; no renamed project or private review copy. ZIP drag/drop onto this same launcher works. Missing ZIP means the improved built-in art, not a separate version. Corrupt ZIP fails closed. `--baseline` skips external kit only, not the new built-in art. Earlier review saves are retained separately, not automatically migrated. Do not run simultaneous sessions against the same saves. Private owner development only; no public art clearance or AAA claim. [Audit and verification](docs/UNIFIED_VERSION.md).

The current source also adds detailed branching crowns and cut-out needle sprays, a longer batched terrain/ocean horizon, wet surfaces, wave normals and passing coastal squalls. These run in the same project with ordinary saves, including built-in art without the kit. [Actual native verification, before/after images and measured limits](docs/ENVIRONMENT_NATIVE_20261205.md). The top-AAA target and consistent shipping frame budget remain open.

## Develop
- **Game source:** [production/chapter1-godot/](production/chapter1-godot/). Do not create another runtime project or treat pilot scenes as separate games.
- **Current work and acceptance:** [ACTIVE_WORK.md](docs/ACTIVE_WORK.md) — first ten minutes, player evidence, prioritized backlog.
- **Binding design:** [DESIGN_INDEX](docs/DESIGN_INDEX.md), [AGENTS](AGENTS.md), [onboarding](docs/DEVELOPER_ONBOARDING.md), [39 native gates](docs/GODOT_CHAPTER_I_ACCEPTANCE.md).
- **Assets:** [private Drive](https://drive.google.com/drive/folders/1aeASkM2kRZ7rgRZxYmRD-QBYoPH6cp8j), [registry](assets/registry.json), [asset policy](docs/ASSET_MANAGEMENT.md), [transaction log](docs/ASSET_CHANGELOG.md).
- **Evidence:** [verification](docs/VERIFICATION.md), [playtest reference](docs/PLAYTEST_EXECUTION_REFERENCE_AR.md), [history / rollback](archive/README.md).

## Status
Development source, **not a finished Chapter I or AAA release**. Prior Godot v23 verification was on an earlier commit; the integrated source contains later interaction/UX/art and opening changes awaiting real Godot regression and human playtesting. No gate is certified merely by merging. Original private art is reference-only unless the registry explicitly clears runtime use. Historical HTML, prototypes and pilot launchers remain frozen for reproducibility; do not edit or launch them as the current game. All development continues from main.
