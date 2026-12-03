# Field tools | WILDHAVEN Chapter I

## Why this pass
The first player review and feedback identified a feedback loop that was technically functional but not legible. Both meshes were previously hidden outside a ~0.33 s gesture and were similarly shaped. The handful of particles and the world cue could be covered by Anfa; successful crafting left an older gathering notice on screen.

[Minecraft controls](https://www.minecraft.net/en-us/article/minecraft-controls) documents the relationship between item in hand, hotbar, aimed action and item pickup. The [Palworld capture at the opening of the supplied walkthrough](https://www.youtube.com/watch?v=9BYKwIHXYxQ&t=120s) was used with the [existing survival review](PALWORLD_SURVIVAL_WORLD_REVIEW_AR.md) as a third-person reference: gear needs to read on the character, and materials must give meaningful feedback and connect to what you can build. [Pocketpair's official overview](https://pocketpair.jp/en/games-en/palworld-en/) describes the build/production connection. These are design references, not copied assets or parity claims.

## Implementation
- Two distinct original world meshes, a bright axe edge and a blue-grey hammer head, carry at rest after crafting. Anfa shows the validated action’s tool during the strike. Owned gear auto-selects for a reachable aimed target, using the existing keys and controller bindings. Swimming and building stow the visual equipment.
- Original illustrated HUD cards say **IN HAND**, **IN KIT**, or **NOT CRAFTED** rather than relying on color alone. This is not a new inventory selection control.
- Separate windups and follow-through share the existing .15 s gameplay impact. The surface cue shows the real count (e.g. 1/3 for wood, 1/2 for quartz). A brief cue and material-specific chips only follow a valid strike; reduced-motion mode omits the new transient mark. Targets still have to pass physical reach and sight checks. The persistent cue may draw over Anfa once validated.
- Crafting replaces the obsolete receipt and displays the next valid use for axe and hammer; a refused craft gives its actual reason. Costs, controls, save schema, materials and hit counts are unchanged.

## Actual rendered evidence
[Before ownership](evidence/tools-field-tool-before.jpg) · [Axe in hand](evidence/tools-field-tool-axe-ready.jpg) · [Cut progress](evidence/tools-harvest-first-cut.jpg) · [Harvest receipt](evidence/tools-harvest-fall-and-receipt.jpg) · [Hammer in hand](evidence/tools-field-tool-hammer-ready.jpg) · [Quartz impact](evidence/tools-v17-quartz-contact.jpg).

47 rendered fieldcraft checks on Godot 4.7.2 / Windows / Quadro P1000, including both tool silhouettes at rest, valid contact progress, wall cancellation, real resource balance, keyboard/mouse and controller input. Five final native suites cover fieldcraft, campaign regression, controls, quartz and a continuous coastal approach. Current screenshots show the cue and hand tool, but the body can still overlap the physical quartz from some angles. This is not a full visual overhaul, an independent human playtest or a claim that the first expedition's pacing is solved.
