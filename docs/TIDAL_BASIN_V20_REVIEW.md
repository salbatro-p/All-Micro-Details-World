# WILDHAVEN — Rainworks v20

**GO for playtesting a local basin. NO-GO for Chapter I release or a claim of beating Minecraft or Palworld overall.** Same campaign, same 39 gates, no new lore decision. [Previous v19 fixture](TIDAL_BASIN_V19_REVIEW.md).

## Design decision and evidence

| Source | Observation | WILDHAVEN decision |
|---|---|---|
| [Mobius Digital on Outer Wilds](https://www.mobiusdigitalgames.com/news/the-intentionality-of-wandering) | Curiosity motivates a visit when the world gives a reason to choose a distant route. | Matching three-notch brass marks link a broken hillside valve to a sheltered repair shelf. Looking into an existing ruin pays off through a repair, not another collectible counter. |
| [Minecraft on farmland](https://www.minecraft.net/en-us/article/block-week-farmland) | The placement of water changes how an area can be farmed. | A renewed water supply changes orchard growth; our stored rain is finite, separately accounted and downhill from the trough. |
| [Pocketpair patch v0.2.0.6](https://store.steampowered.com/news/posts/?enddate=1712203628&feed=steam_community_announcements) | The ore site and work assignment reduce repeated gathering via facilities. | Re-use actual infrastructure instead of adding a bigger bucket, Pals, or automatic loot. |
| [Factorio's Space Age development](https://www.factorio.com/blog/post/fff-417) and [playtest event](https://www.factorio.com/blog/post/fff-427) | The developers built end-to-end playable slices and tested with players. | Complete the new route on actual physics and interactions; separately flag what only a player test can prove. |

## What plays

The old dry-bank route can still win entirely by hand (five bucketloads), and the gravity cut and wind pump remain functional. The new route walks through the old site to recover exactly one brass handle. That handle fits the original hillside tank. One spring bucket supplies two units; opening the found reserve supplies up to eight more, at no timber or stone cost. This reduces the number of bucketloads from **five to one** in the tested solution, not measured elapsed play time. It trades repeated hauling for a detour and one-use infrastructure. Rain does not refill, advance offline, or depend on tide/wind. Closing it retains the remaining reserve. If the orchard tank is full the transfer backs up without deleting water. The reserve drops visibly, flow and positioning sound follow actual delivered water, and the handle disappears from the old rack when recovered. Cedar crowns were reshaped after the first visual review exposed disconnected canopy lobes.

## Reproduction

Run [PLAY-RAINWORKS.cmd](../production/chapter1-godot/PLAY-RAINWORKS.cmd); click to capture mouse. WASD/left stick, E/X use, F3/Y readings, Esc pause, F2 restart. F5/F9 use the v20-only namespace, not campaign or v19. Read the tide stone or look for the brass marks.

- GPU frames: [first view](evidence/v20-rainworks-overview.jpg), [active rainworks](evidence/v20-rainworks-flow.jpg).
- Windows Godot 4.7.2 / Quadro P1000 OpenGL Compatibility: **645 native checks, 0 failures** across 21 suites (513 campaign, 48 v18, 51 v19, 33 v20). Renderer/positional-audio fixture: **22 checks, 0 failures**, two captures. The native route physically traverses both banks and finishes with one single bucket journey, including testing valve shut, resume, capacity backpressure, empty state, save readback and fresh reset.
- Independent boot from exported Windows PCK passed. Local pack (untracked): 317,092 bytes, SHA-256 `41653d9642027e65508b9781202775b2fbe6e3113dee75365941b229b43a7b97`.
- No imported assets. Registry, private Drive, and existing saves unchanged. Screenshots are evidence only. Rollback: replay v19 or revert the v20 commit without resetting any saves.

## Honest review

The repeatable improvement is in the basin objective, not broader competitive quality. Functional stones, a colored channel and positional water sound are still built on blockout environment and character animation. It is also possible that the unspent-material rain route is dominant for a single harvest; no human evidence shows it is more engaging or readable than v19. Before scaling, compare unguided v19/v20 players with the same stock and goal: track first noticed clue, why they crossed, time to intentional first water (not scripted clock), number of repeat journeys, and willingness to explore after the fruit. If everyone picks rain and ignores engineering, test a subsequent independent water need against the finite reserve rather than imposing an arbitrary gate or multiplying fetches. No player research, overall ratings, chapter certification, Android performance, or long-run water simulation was claimed here.
