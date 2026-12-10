# Visual direction and asset pipeline
Target: original painterly cinematic 3D, rich atmosphere, hand-painted material breakup, deliberately authored silhouettes, dramatic warm/cool contrast, human expressions and animation. Reference inspiration: Arcane-like painterly aesthetic and Palworld-like readable third-person framing, not copied characters, meshes, textures, maps, UI or branding.
Palette: deep ink #10192C, mineral teal #477E70, moss #638D69, brass #D5AA65, amber #F1CF90, violet #AE76D0, cobalt #797BD2. Natural daylight contrasts with industrial interiors; accent colors identify powers without being the only gameplay signal. 
Art bible: triangular/clipped architectural shapes, asymmetric weathering, clustered foliage, purposeful negative space, foreground/midground/background, visible paths, subtle brushwork, fog layers and strong lighting composition. Characters: identifiable at gameplay camera distance; stylized proportions with real anatomy, layered fabric, hand-painted roughness/albedo, purposeful seams, restrained emissives, original fictional facial designs. Riven warm teal/amber, Titan mineral violet, Mechanist ivory/brass, Sultan ink/gold/cobalt. No public release of recognizable real-person lookalikes without rights review. User-supplied references and generated ensemble are concept targets, not rigged assets or clearance.
Pipeline: original concept sheets (front/side/back, expressions, costume detail) → blockout at consistent meters → sculpt → retopology/UV → hand-painted PBR maps → rig/skin → locomotion, idle, attack, dialogue and facial animation → export glTF/FBX as appropriate → engine import → LOD/collision/material validation → lighting/color grade → gameplay captures. Keep source files and exported runtime assets separate. License/provenance for each model, texture, audio and font.
Environment: terrain layers, rock/foliage kits, ruins modules, water shader, directional light, ambient occlusion, shadow cascades, fog and time-of-day; prioritize one polished 200 m test area. VFX: distinct anticipation/impact/recovery, screen shake optional. UI: restrained dark ink panels, gold type accents, readable scale, not intrusive.
Quality gates (targets, not achieved): character model renders approved from three angles, readable at 6 m camera, skinning free of obvious clipping during locomotion, consistent materials and lighting across day/night, stable camera collision, no placeholder assets in vertical slice. PC target 1080p 60 fps on explicitly selected midrange hardware, mobile 30 fps only after profiling and scope reduction; measure frame time p95, draw calls, memory, shader complexity and load times on named devices. No claim of parity with a commercial game until actual gameplay capture and playtest review.
Current shader update: cooler shadows, warmer highlights, procedural surface variation, stronger rim and distance haze; new site silhouettes and prototype clothing colors. Primitive geometry only, not production painterly artwork.

## Illustrated canon update
![Color language](../assets/reference/palette.svg)
![Private cast thumbnails](../assets/reference/cast-reference.webp)
See [Visual atlas](VISUAL_ATLAS.md) for character shapes and asset requirements. The owner requires consistent Arcane-inspired painterly color and lighting across all world regions. Retain original assets, readable cues and equipment design consistent with [science bible](SCIENCE_AND_POWERS.md). Full-size originals are now byte-verified in private Drive; use the [asset registry](../assets/registry.json) and [asset policy](ASSET_MANAGEMENT.md). Thumbnails and full-size references are not model sheets.

## v0.5 art briefs
See [Overworld](design/CHAPTER_I_OVERWORLD.md) and [ASAG Quartz](design/ASAG_QUARTZ.md) for islands, season variants, survival/civilization age and mineral illustration briefs. Small local SVGs in assets/reference/design are schematic UI/design aids, not final art. Future production imagery and 3D assets follow approved Drive registry. Keep original painterly palette.

## ASAG Hybrid art brief v0.8
Dark ink/gold scientific book, material illustrations, scientific instruments, exploded assemblies, field/chemical/mechanical/electrical/advanced labs, modular assembly and factory/greenhouse diagrams, quality and fault interfaces. Three information depths and clear noncolor status cues. [Specification](design/ASAG_HYBRID_APPROVED.md) and [prototype preview](../previews/asag-hybrid.html); no production art claim.

## Protagonist visual reference v1.0 (2026-12-02)
[Visual specification and originals](design/PROTAGONIST_VISUAL.md). Owner reference controls Anfa's look: ivory quilted jacket, teal shirt and backpack, charcoal trousers, trail shoes, dark hair and trimmed beard. Supplementary generated sheet supports turnaround planning only. Future rigged mesh, neutral poses, material review, rights/branding review and mobile/PC import tests pending. No runtime change.


## Coastal art kit v1.0 — private look development
[Actual assets and integration review](COASTAL_ART_REVIEW_V1.md). Original seven-mesh kit and nine painterly maps; standalone real geometry renders, still polygonal and not artist-approved. Optional native review only; normal game art retained pending actual same-seed comparison and quality gates.

## P01 production standard v1.0
[Applied reference pipeline and acceptance](P01_ART_PRODUCTION_STANDARD_20261210.md). Machine-readable standard in art/p01; candidate reference meshes, existing P02 materials, Blender staging bridge and native review gate. Not approved visual assets.
