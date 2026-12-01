# Chapter I — experimental technical spike 0.3

**Not a completed chapter.** This browser spike exercises a subset of the approved design without replacing the legacy game or selecting the final production engine.

## Run
Download/clone the private repository with authorized access. Serve its root locally: `python -m http.server 8000`, then visit `http://localhost:8000/chapter1/`. Alternatively open [index.html](index.html) with all sibling JavaScript files present (file URL storage behavior varies by browser). No network dependency for gameplay.
- [Main client](index.html): six-seed-tested sample progression, local industry, ASAG index/labs, survival, gateway test destination, and two-slot checkpoints.
- [Separate terrain laboratory](terrain-lab.html): sparse volumetric excavation, smooth triangular mesh and material ledger; not the live world's terrain.
- Run `node chapter1/tests/run-all.cjs` from repo root (Node 18+ recommended; no dependencies).
- [Implementation record](../docs/CHAPTER_I_IMPLEMENTATION.md) · [All 39 production gates](../docs/CHAPTER_I_ACCEPTANCE.md).

The factory uses illustrative game units and requires nearby factory, local installed generator/automation, mastery by repeated prototype craft, stock and fuel. Supply and authorize jobs, then leave for the gateway test destination to observe earned-time progression. Stop, repair and withdraw from nearby factory. ASAG has 17 sample entries, not the full catalog; the final gateway page stays locked until optics. All real-world equations are ideal examples, not instructions for real manufacturing.

## Spike 0.3 controls
Modular engineering: add components, connect typed ports, undo, load example, commission supported irrigation assembly, deposit stock, operate/repair. Quality: prepare glass samples and apply them to compatible uses. Underground: craft pickaxe, select depth, excavate/backfill, inspect section and local triangle count. Avatar cannot traverse caves yet. Renewables regrow on earned gameplay time, ore remains finite. Camp rest costs fuel, food and water.
