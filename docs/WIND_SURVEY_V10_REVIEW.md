# WILDHAVEN Chapter I — Wind Survey v10

## Playable change
Wind Survey is an optional first-shore expedition independent of the gateway, ASAG unlocks and canonical end of Chapter I. Read the field station west of the refuge, take a bearing, reach the glass survey gauge, and bring the reading back. Teal stakes lead around the exposed ground without a material fee. Amber stakes mark the shorter Wind Cut: cross in a lull, or pay 2 wood and 1 fiber once for a handline. The line is rebuilt visually from the saved world state and reduces the real lateral gust load and prevents the gust damage. Wind acts whether or not Anfa accepted the survey and has a three-second warning (animated flag, countdown, and local tone). The paid handline and gauge supports have narrow edit protections; other ground remains editable.

Returning opens a useful refillable drip cistern. The first use awards one water, then subsequent water requires 130 earned-game seconds. One record holds route, line, reading, claim and cooldown; old checkpoints default to unstarted; malformed states are rejected. No wall-clock accrual, offline simulation or science progression bypass.

## Engine evidence
Godot 4.7.2 on Linux: **314 native checks with zero failures** (255 prior regression checks + 59 expedition); live key-injection checks cover F7, F8, F9, F10/F11 and reseal. The experiment uses the real player CharacterBody and interaction handler: sheltered round trip on seeds 54321, 28 and 117018; native no-line timed crossing and native paid-line round trip on 54321; damage and lateral load without the line, no damage during warning, cooldown after save roundtrip, one reward grant, no cross-world mutation and no vertical interaction bypass. Missing human playtest or GPU screenshots are not replaced with simulated evidence. A portable pack exported and booted headless (SHA-256 `f5d2b8a70102fed744a9814f71c2e4fbc112ebeed1eac36bb67d2341eb1df632`).

To try without touching normal saves: see [playtest instructions](../production/chapter1-godot/PLAYTEST.md). F7 previews the field station; a natural approach remains available after the first tool. No external accounts or paid services.

## Independent development review
**Go for a labeled v10 playtest. No-go for Chapter I release or proof that experienced sandbox players will keep playing.** The review found initially quest-gated wind, weak mission discoverability, terrain/support inconsistencies and no timed no-line walk test; these were addressed. Remaining issue: this is one authored survival choice with a useful but isolated reward, not an interconnected ecosystem. Wildlife decisions, repeat expeditions with meaningful variety, richer persistent construction, advanced settlement progression, broader device/performance checks, and blind player retention remain open. None of the production gate statuses are promoted to certified. Terrain edited before this build is not exhaustively playtested, and the handline is an automatic assistance approximation rather than a physically simulated rope or a new universal building system.

Next acceptance: test uncoached with five experienced Minecraft/Palworld players; target ≥4/5 discover and finish the survey, with ≥4/5 voluntarily selecting another outing. Record route choice, hesitation, abandonment, and reasons for staying. This is a directional quality gate, not a 100% promise.

## Preservation
Private production branch only. Source/QA/docs, no new Drive assets or permissions. v09 and main preserved; rollback by using v09 or reverting this commit. Additive survey data has no new external save file.

### Windows follow-up
The v10 native no-save playtest opened on Windows with Godot 4.7.2 / Quadro P1000 (OpenGL Compatibility). The 59-case expedition suite also passed on Windows (exit 0). This is a live engine launch plus a native scripted run, not a human gameplay review.
