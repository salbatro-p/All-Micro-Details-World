# Chapter I — native Godot acceptance review

This implements the first integrated playable segment in Godot, not the full Chapter I. Binding design, legacy browser runtimes and the previous acceptance record remain intact.

## Engine decision

Selected Godot 4, GDScript and the Compatibility renderer: installed and executable in the validation environment, native 3D physics, quick Windows editor import, no paid runtime services, and Android export support. Unreal was not installed or built here and would require an unverified heavier pipeline; Unity likewise was not installed or measured. This is a delivery-fit decision, not a performance benchmark. Re-evaluate rendering and terrain technology only after instrumented Windows and Android runs.

## Executed evidence

- Godot 4.7.2: native Linux editor import/runtime and Windows 11 headless test suite; 74 checks, zero failures on each. Visible Windows game launch on NVIDIA Quadro P1000 (OpenGL 3.3 / driver 555.99). A 40,392-byte PCK exported and booted headless from outside the source tree (SHA-256 `3b57e19056095b407e60ebb5a785815f1bf1c9178fde76ebbfe20db0dc9c4018`). No standalone EXE or APK yet.
- Real engine scene/physics tests verified floor collision, active third-person camera, bounded build/eviction of 25 chunks, resource collection and action handlers from an empty inventory, optics evidence and two scene transitions.
- Core tests verified deterministic point samples including chunk edges, reversible surface accounting and protected edit refusal, bounded offscreen farm growth, finite ore, renewable reappearance, checkpoint validation/fallback, replaced-world state and absence of wall-time accrual in loaded state. Route tests move the character by fixture and invoke actions directly; they are not a manual playthrough or input performance test.
- Windows native window and GPU startup were observed; no pixel-level visual review, sustained frame-time profile, Android export, controller or touchscreen tests. Placeholder native geometry only; rights-restricted assets are not packaged.

- Follow-up: first Windows test run produced 51/52 because a random remote chunk fixture could land in the sea; the revised fixture selects dry land and uses a fixed QA seed. Native mesh edit/collision tests cover a synthetic underground passage at a chunk boundary, including capsule travel, exact sampled material accounting, v1 checkpoint migration and corruption fallback. Industry covers the 40-unit reference limit, zero-input/energy/storage, equal batched and tick-by-tick updates, and a native kiln advancing in the inactive world. This does not prove open-world access or general fault recovery.

## All 39 production gates

  **Partial** = prototype or bounded native evidence. **Pending** = no sufficient gate evidence. **Certified** = zero.

| Gate | Status | Native evidence and remaining work |
|---|---|---|
| WC-T01 | Partial | Native seeded height baseline; macro diversity and seed validator pending. |
| WC-T02 | Partial | Deterministic edge sampling and bounded mesh stream; concurrent generation/LOD verification pending. |
| WC-T03 | Partial | Live marching-tetrahedra chunks/collision and tested capsule crossing of a synthetic underground seam; natural cave entrances, LOD, all seam configurations and navigation pending. |
| WC-T04 | Partial | Reversible signed solid-sample units, duplicate mining blocked; physical volumes, grades and structural analysis pending. |
| WC-T05 | Partial | Sparse 3D edit records persisted and corruption fallback tested in Linux/Windows; full OS/power-loss edit/reload workflow pending. |
| WC-T06 | Partial | 25-resident-chunk cap and checked eviction; untouched-chunk disk measurement and memory profiling pending. |
| WC-T07 | Partial | Narrow protected brush areas; foundation, slope and water solvers pending. |
| WC-T08 | Partial | Two native scene transitions and retained state; complete civilization and permanent destination not implemented. |
| WC-T09 | Partial | Shared clock and one native detailed scene; compact crop and kiln models, not full PMWS. |
| WC-T10 | Partial | State restoration has no wall-time path; OS-clock and shutdown/restart matrix pending. |
| WC-T11 | Partial | Brush footprint protects shelter/arch; full PSE approach and support graph pending. |
| WC-T12 | Partial | Quartz observation and distinct optics evidence; full geology/evidence/recipes pending. |
| WC-T13 | Partial | Validated alternating checkpoint slots and rollback on failed gateway write; hard-crash fault injection and durable journal pending. |
| WC-T14 | Pending | No Android build or measurements. |
| WC-T15 | Pending | No measured Windows traversal/rendering profile. |
| PMWS-T01 | Partial | Occupied scene changes and both world cursors follow same ticks; scene residency instrumentation pending. |
| PMWS-T02 | Partial | Native 40-unit reference calculation plus zero-stock/energy/capacity cases and closed-ledger balance; larger production systems and independent measurement pending. |
| PMWS-T03 | Partial | Native batched kiln equals per-tick calculation; shared multi-producer capacity graph absent. |
| PMWS-T04 | Partial | Native crop, kiln and bounded regrowth; robot, ecology, spoilage and weather models pending. |
| PMWS-T05 | Partial | Native checkpoint fallback and repeat-gather prevention; crash/replay event IDs pending. |
| PMWS-T06 | Partial | No wall-time in native time advancement; OS and process restart matrix pending. |
| PMWS-T07 | Pending | No many-world workload/profile. |
| PMWS-T08 | Partial | Sample destination initializes at earned tick; full later-world policy pending. |
| ASAG-T01 | Partial | Native starter index and evidence requirements; complete reviewed predicates pending. |
| ASAG-T02 | Partial | Quartz observation and optics separate; general six-state property model pending. |
| ASAG-T03 | Partial | Manual optics experiment; reviewed experiment catalog and equipment/mastery automation pending. |
| ASAG-T04 | Partial | Prior JS breadth and native starter notebook; full native structure and accessibility pending. |
| ASAG-T05 | Partial | Prior JS evidence only; native quantitative fixtures and source audit pending. |
| ASAG-T06 | Partial | Native short recipe chain; alternative-path/cycle verifier pending. |
| ASAG-T07 | Partial | Prior JS limited editor and ports only; native editor not yet ported. |
| ASAG-T08 | Partial | Prior JS separate glass properties; native quality matrix not ported. |
| ASAG-T09 | Partial | Native kiln wear, supply/capacity diagnostic and repair actions; wider faults and end-to-end retest coverage pending. |
| ASAG-T10 | Partial | Prior JS draft BOM; native installation/reservation planner pending. |
| ASAG-T11 | Partial | Prior JS shared energy/stock; native capacity graph pending. |
| ASAG-T12 | Partial | Native manual evidence and crop offscreen test; journaled automatic laboratory not yet ported. |
| ASAG-T13 | Partial | Native schema v3 with additive v1/v2 migration and validated Quartz/optics/terrain/kiln persistence; blueprint versions pending. |
| ASAG-T14 | Partial | Scientific facts versus game abstractions labeled, no private references bundled; full review pending. |
| ASAG-T15 | Pending | No native mobile/Windows performance/accessibility evidence. |
| ASAG-T16 | Partial | Native nature-only, gate depends on optics, sample route starts with empty inventory; full seed and story acceptance pending. |

## Asset transaction and rollback

Code/documents only. Private Drive folders were accessible by connector; Drive bytes, rights, permissions and asset registry were not changed. No large binary or public release. This native project uses a new save namespace. To roll back, return to the unchanged main branch or revert the native branch commit; do not delete private Drive references or any saves.

Next: instrument real traversal/edit timings, complete the native ASAG catalog and engineering, ecology and civilization progression, produce final original art and qualify PC/Android.
