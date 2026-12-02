# WILDHAVEN Chapter I — Coast & Contact v08

## Play
Open the v08 Godot project. Normal play uses the same prologue and checkpoint format. The optional isolated QA entry point is:
```sh
godot --path . --script res://tests/solid_world_review.gd -- --qa-fresh --qa-menu
```
F8 opens the gateway test view; F9 places Anfa in the open sea; F10 places Anfa at a dry excavated pit and F11 opens the inlet. Press F10 again to reseal. These shortcuts are QA-only and write no production saves.

## Changes
- Coastal water now tests face-connected air cells in the edited density field, seeded from the existing ocean. A dry enclosed cut is distinct from a breach that lets the sea reach it. Resolved flooded occupancy is shared by water appearance, swimming, breath, camera fog and buoyancy. Opening new cells adds a short inlet current; closing the only connection drains the modeled pocket. No save migration: the settled result is reconstructed from terrain on load.
- The coast surface uses a mask derived from the same connectivity; the ground shader uses world-space color so switching a chunk from height mesh to volumetric mesh does not flip its whole palette.
- Added solid cabinet, bunk and workbench contacts without closing the shelter aisle or the book/bulkhead story interactions.

## Verification
Godot 4.7.2 on Windows, NVIDIA Quadro P1000 / OpenGL Compatibility. Native suites: 139 chapter, 25 locomotion/rigid-body, 15 streamed objects and gateway, 15 ocean, 19 coastal connectivity and 9 shelter-to-outdoors contacts (222 checks, no failures on final assertions). Actual F8/F9/F10/F11/F10 input sequence verified. On QA seed 54321, the native dig tool removed 28 density samples for the pit and 21 at the inlet. Backfilling cost 23 samples because the brush overlap restored two of the adjacent pit-edge samples as well. The pocket alone became wet or dry; the ocean stayed wet; opening/closing results survived checkpoint reconstructs.

[Dry basin GPU capture](evidence/v08-sealed-basin.jpg) · [Open inlet GPU capture](evidence/v08-open-inlet.jpg)

The Windows PCK was exported without capture/QA files and booted independently (150,744 bytes, SHA-256 `4b0bc85da0ac4375fd79a47dce45a550de7312cf5a0411d2b4d95ac69007a9e7`, exit 0). The pack is local build output, not checked in.

## Limits and rollback
The edited-coast graph recomputes synchronously on edits and world load. This is a bounded, coarse sea-level settlement model, not per-tick fluid conservation, hand-placed source blocks, rainfall, staged waterfalls, pressure, or arbitrary-depth fluids. Dry cells are solved on the coarse adjacent-cell graph and the water mask is 1 m resolution; narrow passages below that resolution are not a guarantee. No Android benchmark, full seed/wildlife/contact matrix, full Chapter I or AAA certification. The 39 release gates remain uncertified; WC-T07 now has partial water evidence only. Next validate multiple openings, vertical drops, camera/prop edge cases across wider terrain, then benchmark dense edits.

Source, original shaders, test fixtures and small repository-local gameplay evidence only. No Drive revision, registry entry, paid service, or public sharing change. Rollback: use v07 or revert this commit on the private production branch; no save schema or Drive rollback is required.
