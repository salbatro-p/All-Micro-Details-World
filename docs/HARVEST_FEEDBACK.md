# Harvest feedback: hit, break, receive

## Reference and design
- [Mojang's illustrated crafting guide](https://www.minecraft.net/en-us/article/how-craft) shows the tree interaction, the wood drop, then the inventory step as distinct states. The useful lesson is to make action, world reaction and player ownership separately legible, not to copy blocks or require an extra pickup.
- Comparison footage references: [Minecraft's official beginner videos](https://www.minecraft.net/en-us/minecraft-tips-for-beginners), [Epic's LEGO Fortnite gameplay trailer](https://www.youtube.com/watch?v=AZAuqt_AvYY), and [Iron Gate's Valheim trailers and screenshots](https://store.steampowered.com/app/892970/Valheim/). The footage was located, not frame- or timestamp-verified. The visual review below is of WILDHAVEN's actual capture, not of a claimed full comparative playthrough.

## WILDHAVEN implementation
- A confirmed axe contact produces cut geometry and a staged marker on the tree. A swing cancelled before contact, including a blocked line, cannot modify the tree or grant wood.
- The finishing hit replaces the standing tree body with a low solid stump, animates a separate visual canopy away, and commits the existing wood amount once. The fall is an authored visual effect, not a colliding falling log; reduced motion skips it. The stump follows the existing respawn record and lifetime.
- Pickups and mining also report exact gain adjacent to the pack. The displayed total tracks real inventory, even if the resource is spent while the receipt is visible. Trees, collision and saves retain the existing IDs and ledger.

## Actual visual review
[First hit](evidence/harvest-first-cut-evidence.jpg) shows 1/3 while the tree stands. The avatar can still obscure part of the contact surface. [Finishing hit during the fall](evidence/harvest-fall-and-receipt-evidence.jpg) shows the silhouette tipping and +6 Wood / 8 in pack. The stump exists under the old trunk pivot. This passes the scripted encounter, not a novice readability test or an overall art review. Next, review off-axis approaches and narrower fields of view and carry the same action/reaction/result standard into other interactions.

## Verification and rollback
Godot 4.7.2, Windows: **34/34 native harvest checks**, **39/39** in the rendered run (Quadro P1000), **139/139** Chapter and **14/14** Controls. Native test proves no wood on the first hit, a real stump, an exact positive receipt, no second reward and correct quartz credit. The exported Windows pack cold boots (SHA-256 `725559f300c375815737bba1159c7445c51ea6fe8b307045889af2dea38c1b27`). No new runtime assets, no Drive or save-schema change, and no acceptance promotion. Revert this patch to restore previous runtime scripts; no save rollback is required.
