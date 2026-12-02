# Verification record — v0.3
Source: previously supplied Wildhaven v0.2 HTML, preserved as archive. v0.3 modifies that source rather than starting over.
Performed: source transformation anchors checked, original complete closing tags checked, story IDs/prerequisite logic reviewed, new UI IDs and functions inserted. GitHub main verified at commit 9bd2c954a1b4fbb5dc7e9af2a32aba8287583050; archive text matched original exactly; JavaScript syntax parsed successfully.
Not performed: executable browser/WebGL test, mobile test, GPU visual review, full playthrough, save migration or automated regression suite. No claim of successful rendering or production quality. 
Manual smoke plan: open game/index.html; start new world; check no console/shader errors, orbit/movement/zoom; gather, axe, camp, shelter; visit ruins near (-24,-20), Riven at (-24,-16); press E, then Q with stamina; visit Titan (-48,30), fight with F and avoid warning rings; build shelter, approach Mechanist (48,32), strike during warning; then Sultan (-48,-49). Retreat beyond 24m resets a trial. Save, reload, confirm story wins/knowledge/dash; reset only if intended. Test touch and screen widths, old save and corrupted save. Boss encounters and character art are intentionally simplified. Verify landmark reachability and UI overlap before marking playable build verified.

## Executed mocked-runtime smoke test
Executed the committed JavaScript in a JS runtime with stubbed DOM, WebGL, canvas 2D and localStorage. 19/19 assertions passed: initial gates, ruin discovery, Riven dialogue/dash unlock, axe gate, crafting, dash movement and stamina, each of three boss gates/start/victory, Mechanist ward block, final knowledge and progress, save and reload. Render functions were called against no-op graphics APIs. This proves selected logic paths only; coordinates and combat timing were directly controlled by test, not an actual player. No shader compilation, visual rendering, device performance, complete real-input walkthrough or actual browser storage verification. Next gate remains G1.

## Asset system v1.0 — 2026-12-01
Created 12 categories and reference version folder in private Drive. Uploaded five originals + ZIP; re-downloaded all six and compared exact bytes and SHA-256: 6/6 matched. Direct IDs, sizes and checksums are in assets/registry.json. START_HERE index created and listing confirmed. Python 3 local check validated six registry entries; seven offline unit tests passed (registry selection, traversal rejection, duplicate rejection, verified mock pull/reuse, rejected bad download, local change protection, actual registry). rclone not installed in test environment; live rclone/OAuth and collaborator access are not verified. No game code modified; prior mocked game checks remain historical and real-browser G1 remains outstanding. See ASSET_CHANGELOG.md.

## Design v0.5 recording
Documentation-only change: two discussions consolidated in docs/design, sample quartz data, original SVG schematics and standalone UI mockup. No gameplay changes or measured procedural/mobile performance. External chat image references described, not copied. Existing runtime and Drive registry untouched. Review links, JSON and mockup syntax; actual browser interaction test not claimed unless separately recorded.

## v0.6 approval record
Documentation-only: nine owner choices reconciled in canon, world design, onboarding, narrative, roadmap and policy JSON. No game runtime changes or actual engine/device tests. New 15-item World Core acceptance plan pending. Drive unchanged, registry unchanged; small local SVG schematics only. Verify commit, local links, JSON and preview script syntax on readback; no live browser rendering claimed.

## v0.7 PMWS revision
WC-07 changed by owner; all other decisions retained. Prior freeze tests superseded by revised World Core and eight PMWS acceptance cases, all pending runtime implementation. No game runtime or Drive registry changes. Standalone preview is illustrative; verify syntax, policy and links, not actual rendering or simulation performance.

## v0.8 ASAG Hybrid design approval
Six owner choices recorded. 16 ASAG acceptance cases added to 23 existing World Core/PMWS cases, all runtime cases pending. Existing game/archive and asset registry unchanged. Preview examples are illustrative, not production ASAG; no browser/device/performance or scientific source review claimed. Verify readback policy, fixtures, relative links, JS syntax and mocked example interactions before publishing; record actual evidence separately.

## v0.8.1 documentation clarity audit
[Findings, fixes, checked scope and limitations](DESIGN_QA.md). 27 original Markdown files' relative links checked; two actual small WebP previews inspected and six retained local Drive originals rehashed. Targeted scientific source verification for Quartz and ideal Ohm/motor equations. No current remote byte re-download, real browser/device visual validation or production engine testing in this audit. 39 future acceptance tests remain pending. Runtime and asset registry unchanged.

## Protagonist references v1.0 (2026-12-02)
Uploaded two owner images and one generated concept sheet to private Drive and independently downloaded all three. Exact byte comparison and SHA-256: 3/3 matched, sizes 44,418 / 42,812 / 2,088,830 bytes. Image dimensions 1147×1536 / 1024×1536 / 1448×1086. No 3D or game tests, no public rights clearance. Existing runtime and World Core/PMWS/ASAG policies unchanged. See registry and protagonist visual brief.

## Chapter I core spike (2026-12-02)
60 isolated JavaScript core assertions passed; UI syntax checked. [Scope and limitations](CHAPTER_I_IMPLEMENTATION.md). No actual browser/device test; no full Chapter I claim, production gates remain pending. Drive unchanged.

Follow-up: six seed scripted routes failed initially (iron bottleneck), corrected starter quantities and passed 1266 route assertions; 60 core regression assertions and wildlife/cooking fixture passed. No real browser. See implementation review.

## Chapter I spike 0.2
1,390 counted assertions in isolated JavaScript (60 core, 1,266 six scripted routes, 27 industry, 22 ASAG/checkpoint, 15 volume), plus wildlife/cooking fixture. UI script syntax and mocked DOM/Canvas interactions; no actual device/browser/performance claims. See [all 39 gates](CHAPTER_I_ACCEPTANCE.md). Original runtime, canon and Drive registry preserved.

## Spike 0.3
1458 isolated JS assertions across 8 suites, additional wildlife fixture and mocked UI interactions passed. Mesh source mismatch and target marker fixed; foundation guard added. 35 partial, 4 pending, 0 certified production gates. No actual browser, PC/Android build or visual/performance QA.

## Native foundation candidate
Godot 4 project and terrain test authored; engine absent and download DNS failed. No native run, build, screenshots or tests passed claimed. [Evidence](NATIVE_ENGINE_FOUNDATION.md).

## Native 0.2 source
Data port, native survival/gather/craft/farm UI, animation blockout, and headless gameplay tests authored. No engine execution, screenshots, native test passes or exports claimed. Existing JS and canon unchanged. See native foundation record.

### Native 0.2 source readback review
49 isolated JavaScript assertions passed against the committed data and tree: recipe/age parity with spike, 17 entries across 12 categories, unique recipes, valid positive integer inputs and recipe dependencies, abstract resource-ledger reachability of all 15 non-gateway blueprints, nonnegative stock, res:// file references, and preservation of unrelated repository files. This is NOT GDScript compilation, a native playthrough or a graphical/physics test. Both native test scripts and Windows smoke helper remain to be executed on a real Godot installation. All 39 production gates remain uncertified. Branch update/readback verified; main and private Drive assets unchanged.
