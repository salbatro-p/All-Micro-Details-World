# First Light v04 — Chapter I presentation pass

This is a playable art-direction pass, not an AAA claim or a finished chapter. The old Windows preview and the legacy browser project are preserved. Normal user-data schema is unchanged. The PC review instance uses an isolated fresh state and does not save.

## Implemented and verified
- Authored underground library composition: ribbed ceiling, segmented walls and floor, worn concrete, pipe couplings, layered shelves, provisions, practical amber and teal fixtures, and navigation by value/color contrast. The opening camera favors the shelf and the bulkhead.
- Anfa's original in-engine articulated mesh assembly keeps the approved off-white quilted jacket, charcoal trousers and dark-teal backpack silhouette without packaging references or real likeness. Joints animate opposing limbs and react to movement. Camera distance/framing differs from indoor to outside. This is not yet a skinned and retopologized final character.
- Terrain and water shader treatments, chunk-seeded decorative groves with two instanced batches per populated chunk, layered starter-tree silhouettes, and visible ground/rock variation. Scatter does not alter resources or traversal rules.
- New UI hierarchy: primary mission, contextual interaction, compass, survival meters and pack are separated; button labels and noncolor states; notebook opens without HUD overlap. ASAG continues to use the same catalogs and science/recipe logic.
- Original local ambience and footstep synthesis, floor selection, and mute via M. No external audio, music, VO or original reference imagery is packaged.
- Godot 4.7.2: 121/121 native checks on final Windows build. Linux passed 121/121 before the last art-only silhouette/framing refinement. Real OpenGL rendering on NVIDIA Quadro P1000, no reported shader or script errors in capture. Visually checked placement, full-screen 1280×720 capture (exported proof images at 1100×619) and the in-game readability of the three views. Audio sample-generation test and runtime launch are not a headphone mix review.

## Real in-engine evidence
- [Previously shipped v03 opening](evidence/godot/windows-opening.jpg)
- [First Light v04 library](evidence/godot/first-light-v04/windows-opening.jpg)
- [First Light v04 first shore and HUD](evidence/godot/first-light-v04/windows-overworld.jpg)
- [First Light v04 ASAG](evidence/godot/first-light-v04/windows-asag.jpg)

## Remaining quality gates
1. Replace procedural stand-in with an original skinned Anfa: approved orthographic turnaround, fabric/gear meshes and facial topology, hand-painted PBR, locomotion blend tree, clipping/IK review from three cameras.
2. Art-direct one continuous route beyond the library: path hierarchy, non-repeating authored flora, coastal rocks, hero ruin, natural shoreline, weather, wildlife animations and environmental sound. Test first-play path comprehension.
3. Validate ASAG/field HUD at laptop and phone scales, keyboard/controller focus, text scaling and contrast, localization; instrument traversal/edit spikes on named PC and Android hardware. Production gate list is unchanged.
4. A successful opening is not proof of Chapter I progression, art consistency across regions or a sustained frame-rate target. No Android package or console test was performed.

## Asset and rollback record
All new runtime art/audio is source-generated, uses no external asset license and does not include owner-only references. Added only small viewport JPEG evidence to private GitHub. Private Drive, asset registry, permissions, v03 and main are unchanged. Revert this commit to restore prior presentation without save migration.
