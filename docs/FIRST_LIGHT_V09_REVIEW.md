# First Light v09 — production review and playable improvements

## What changed in the actual game
- Original procedural cedar and broadleaf silhouettes, terrain-grit/lichen breakup, restrained ripples, and wind-driven coastal cover. Grove collision bodies remain; ground cover is decorative and removed from terrain-edited chunks rather than left hovering.
- Cartographic title artwork; the gameplay HUD separates the live task from transient messages, reads real recipe/evidence state, and adapts the input hint for gamepad. The Field Kit displays exact missing materials or prerequisite steps, using the same checks as the crafting transaction.
- Resource proximity is three-dimensional and gated by a native physics ray. A boulder actually occupied a needed starter wood node: the node moved to a reachable adjacent clearing but retained its persistent ID.
- Health can now reach zero through existing drowning, landing and dehydration/starvation paths. Anfa recovers at a protected refuge in the same world with partial health and at most one berry and one stored water consumed. Building a camp improves recovery. The world clock, quests and collected objects are not reset. Uses the existing checkpoint schema.

## Real Windows evidence
Godot 4.7.2, NVIDIA Quadro P1000, OpenGL Compatibility. **255 native checks passed**: chapter 139, movement 25, objects 15, ocean 15, coast 19, shelter 9, presentation 16, interaction 8, recovery 9. The F8/F9/F10/F11/F10 sequence also passed. The clean, separately booted PCK was 162,680 bytes (SHA-256 `7d11f76ce0f55d07e29d3a231dbc1903c688dc6f3c9654b49dbaf74e02a114d7`). One deterministic resident-window fixture instanced 704 tufts, 52 cedars, 159 broadleaf clumps and 105 trunk shapes; these are counts, not benchmark results.

- Same QA seed and coast camera: [v08 before](evidence/v08-open-inlet.jpg) / [v09 after](evidence/v09-coast.jpg).
- [Title](evidence/v09-title.jpg) · [Trail and HUD](evidence/v09-trail.jpg) · [Approach to arch](evidence/v09-arch.jpg).

## Independent review: still a no-go for experienced-player signoff
The baseline had a decorative animal on a scripted orbit, hard-floor invulnerability at 1 HP, fixed starter pickups that could be used through obstacles, and buildings that mostly changed unique flags. v09 fixes the invulnerability/contact defects and improves early guidance. It does **not** establish that players prefer to keep playing. Wildlife reactions, choice between routes, construction persistence beyond existing flags, variety across expeditions, performance sampling on target devices, Android and final civilization progression are still incomplete. Art remains stylized procedural geometry, not a final rigged/painted production kit. No release gate was certified.

**Next playable acceptance target:** an 8–12 minute coast expedition with two genuinely different routes, one telegraphed ecological hazard with two viable responses, a meaningful persistent build and a durable discovery reward. Require complete recovery without duplication; comparable 720p/1080p accessibility/performance captures; five blind experienced sandbox players, at least 4/5 find and complete the main loop unaided, median first actionable goal within 90 seconds, and at least 4/5 voluntarily choose to continue. A small sample is direction, not a guarantee; nonpassing criteria must be fixed and retested. No external playtest has yet been performed.

## Storage and rollback
Private production branch only. Original code, shaders and four small in-engine evidence JPEGs; no Drive or asset registry changes, no external sharing. Normal saves unchanged at schema level; review launch never uses them. Rollback by returning to the retained v08 build or reverting this commit.
