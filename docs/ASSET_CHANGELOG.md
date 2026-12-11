# Asset transaction log

## 2026-12-11 — owner requested self-contained game asset
- Exact v0.10 GLB (20,501,572 bytes) now stored as 11 byte-identical transport chunks in private main, with raw backup in private Drive, original archive unchanged. SHA-pinned reconstruction in normal Godot startup and launcher. This is owner preview, not release approval. Native runtime gates remain.

## 2026-12-11 — P03/P04 registry reconciliation
- Added eight existing private ZIP archives (199529800 bytes, 179 entries); checked all nine including existing v0.10 against Drive metadata and local CRC. No reupload or permission change. Registry 24 → 32. Exact dated-folder validation and cache launcher lookup corrected. [Scope](P03_P04_RECONCILIATION_20261211.md).

## 2026-12-10 — P03 conditional owner preview
- Registered `ANFA_P03_FACIAL_GEOMETRY_REVIEW@v0.10`, existing private Drive archive `18dTn3L5IY8bIa-58QPFyAY8b8NyIkcf-`, 57,309,436 bytes, SHA-256 `21df102045d8ac7a546fddf3171b1f9999ceb51312331d6c8f6ad2885b6974fa`. Exact local ZIP and LOD0 hashes verified; ZIP CRC test passed. No binary overwrite, upload, or permission change. Release runtime_allowed remains false. See [activation policy](P03_CONDITIONAL_ACTIVATION_20261210.md).

## 2026-12-10 — P01 source references
Original Git text OBJ source: field_axe and folded_canvas v1.0.0, three LODs; reuse P02 candidate shared PBR. Metadata in art/p01/standard.json, development-only and unreviewed; GLB/atlas output requires private staging and immutable Drive transaction before approved distribution. No new binary or Drive registry change. [Scope](P01_ART_PRODUCTION_STANDARD_20261210.md).

## 2026-12-07 — UI studio source art
- Original procedural mesh source `presentation/item_studio.gd` and small `presentation/skin/optics_plate.svg`; uses engine bundled font variations, no external binaries or font files. Git-managed source only; Drive registry unchanged. [Scope](UI_STUDIO_TYPOGRAPHY_20261207.md).

## 2026-12-07 — original UI item SVG source art
- Git-only small original source illustrations: 15 existing `production/chapter1-godot/presentation/icons/*.svg` item/recipe paths revised at 256 px. No Drive binary transaction, external sources, new asset IDs or registry changes. See [scope](UI_ITEM_ART_20261207.md); native review pending. Revert scoped commit to restore former art.

## 2026-12-04 — packet 27 / expanded native evidence v0.7.2
- Added only `ANFA_NATIVE_PLAYTEST_EVIDENCE@v0.7.2`: private Drive file `1y4FvB64xtwtYEJHJZ7VrKPOEPbBMUj6I`, `01 - Character Assets/Anfa/v0.7.2-native-expanded-20261204/v0.7.2/WILDHAVEN_Native_Expanded_v0.7.2.zip`, 46,578,553 bytes, SHA-256 `37ea352b32b0de991d8d2731cea5bbc34f1f1e7be9f8cd4f4d73ff70fc785778`. Owner-only metadata; independent authenticated download byte-identical; 277/277 ZIP entries valid and archived file/source hashes independently checked. Staged upload organized into the exact-version subfolder before final registry validation; file ID/content retained. New immutable folders under the existing Anfa family; previous versions retained. No public sharing or paid storage/upgrade. Quota could not be read: connector lacks it and browser URL verification stopped the capacity check.
- Actual Windows extended native gate 1198 assertions; exact-asset fixture 70; five sequential 1080p native-input routes 240. Corrected measured triangle-seam sole hover, exact evaluator cost, immediate hint refresh, input-dispatch fixture timing and instrumented-scene audio-node lifecycle. Native terrain/water stress 66.761s / 369 operations, node count 1367 at the same coast position, zero fixture or exit errors after correction. [Scope, frame metrics, original failures and rollback](P01_NATIVE_EXPANDED_20261204.md).
- GLB v0.7 and original reference bytes unchanged; no topology, texture, rig or normal-save replacement. Default avatar retained; all registry runtime flags false. Final art, physical gamepad/Android, independent player acceptance, sustained shipping performance and all 39 gates remain unapproved. Roll back scoped Git references/code while retaining this evidence and all older Drive versions.

## 2026-12-04 — packet 26 / actual native evidence v0.7.1
- Added only `ANFA_NATIVE_PLAYTEST_EVIDENCE@v0.7.1`: private Drive file `1GsFf-AC160wB6xrvVBZNohG4hiPchTnf`, `01 - Character Assets/Anfa/v0.7.1-native-20261204/v0.7.1/ANFA_Native_Playtest_v0.7.1.zip`, 29,482,892 bytes, SHA-256 `a977e556f347f4876bd9d3d0bef482472dc30502e70542628afc9bea786dc947`. Actual metadata owner-only, independent download byte-identical, ZIP integrity 85/85 files. No public sharing or overwrite. Two new private version folders under the existing Anfa folder; all old versions retained.
- Evidence contains actual Windows Godot logs/captures, final-source hashes, before/after weighted-sole measurements and GitHub graphics audit. Model v0.7, original references, geometry/UV/textures/weights/bind remain unchanged. Code-only private tool rendering/wrist correction has no new binary model. Runtime disallowed for both source model and evidence; final anatomy/topology/art/performance acceptance pending.
- Native regression 772 assertions and exact-asset fixture 60 assertions pass; actual GUI/scripted ten-minute run plus actual duck/mantle/menu spot review. Not an unaided player study or AAA approval. [Detailed results and rollback](P01_NATIVE_PLAYTEST_20261204.md). Revert scoped code/registry/docs to roll back; preserve immutable evidence and old assets.

## 2026-12-01 — AM-001 / Central Asset Management v1.0
- Owner approved hybrid GitHub/Drive/free-first architecture and mandatory two-system workflow for future updates.
- Created private project library in Primary account; 12 category folders; Character References/v1.0; reverse START_HERE index.
- Uploaded six exact original files: four portraits, ensemble PNG, ZIP. Downloaded all six from Drive and compared SHA-256 and bytes with original local files; 6/6 matched. 6,656,351 bytes in these six files (including redundant ZIP); registry records exact per-file count and hashes. No public sharing or collaborator permissions changed.
- GitHub: add registry, Python pull/verify tool, unit tests, developer onboarding, asset policy, change log, ignore rules, and link/update previous docs. No gameplay code or canon mechanisms changed. Runtime v0.3 and visual/science canon v0.4 remain distinct.
- Offline test suite 7/7 passed using simulated rclone subprocess. Actual Drive transfers were via connected file tools, not rclone; OAuth/rclone end-to-end is not yet tested. Local verified copies use SHA-256.
- Rollback: revert the GitHub asset-system commit if necessary; keep Drive assets intact, previous references remain in GitHub. No deletion required.

For future changes append date/task ID, actor, affected asset ID@version, Drive IDs/paths, byte/hash verification, GitHub branch/commit or PR, rights, tests and rollback. Preserve history.

## 2026-12-01 — DOC-002
GitHub documentation/data/example UI and small original SVG design diagrams only; Drive unchanged — no large asset changes. Registry and existing six original reference files remain unchanged. New diagrams are repository-local illustrations, not production runtime assets. Rollback: revert documentation commit; no cloud file deletion needed.

## 2026-12-01 — WC-001 / approved World Core v0.6
Documentation, policy JSON and two small original local SVG schematics only. Drive unchanged — no asset changes; registry unchanged. No new large binary assets; no permission changes. Rollback by reverting this GitHub commit (requires owner review for canon). No cloud deletions.

## 2026-12-01 — PMWS-001 / v0.7
Documentation/policy/standalone preview and replacement small SVG only. Drive unchanged — no large asset changes; registry unchanged. Existing original assets preserved. Revert commit only with owner review of canon; no cloud deletion.

## 2026-12-01 — ASAG-002 / v0.8
Small GitHub documentation, policy/fixtures, local SVG schematics and HTML preview only. Drive unchanged — no large asset changes; registry unchanged. Existing six original references preserved. No permission changes or paid services. Rollback by reverting reviewed design commit; no cloud deletion.

## 2026-12-01 — documentation QA v0.8.1
Reorganized small repository SVG diagrams and direct original-reference navigation. Original Drive files, registry and permissions unchanged; no new large binaries. Historical image previews retained, clearly marked as too small for detail. Rollback by reverting documentation commit.

## 2026-12-02 — protagonist concept registration v1.0
Added REF_ANFA_FRONT, REF_ANFA_REAR, REF_ANFA_DESIGN_SHEET @v1.0. Private Drive folder 03 - Concept Art/Protagonist/v1.0; all 3 fresh readback hashes/lengths match source exactly; no prior asset removed or replaced. Native WebP/WebP/PNG; generated derivative separate from originals. Registry and visual/narrative/artist docs updated. Private reference only, runtime disallowed; rights and 3D production pending. Rollback: revert registry/docs with review; retain Drive originals.

## 2026-12-02 — Chapter I technical spike
Code/docs only, no new large assets, Drive and registry unchanged. Original private concept references not shipped. Rollback via Git revert.

## 2026-12-02 — Chapter I spike 0.2
Code and documentation only. New JS modules and browser terrain laboratory use original procedural geometry. No large binary, no Drive upload or permission change; registry unchanged. Rollback: revert spike 0.2 commits or use prior commit; preserve user saves and original asset references.

## 2026-12-02 — Chapter I spike 0.3
Code/docs only. No large binaries; private Drive and asset registry unchanged. Rollback via non-destructive Git revert, preserving prior saves and original references.

## 2026-12-02 — native Godot project
Code and docs only. No large binaries; private Drive, permissions and registry unchanged. See the [native review](GODOT_CHAPTER_I_ACCEPTANCE.md). Rollback: revert the native code commit, retaining all saves.

## 2026-12-02 — native volume and industry
Source, QA and export preset only. PCK generated in ignored build directory, not added to GitHub/Drive. No private asset or permission changes.

## 2026-12-02 — native prologue and ASAG
Added two small, in-engine Windows screenshots as GitHub verification evidence, not production assets. The existing private Drive, permission settings and registry remain unchanged; no large files were added or overwritten.

## First Light v04 — visual presentation
Original source-generated materials, meshes and audio. Three small Windows viewport JPEGs in private GitHub only; no large files, Drive permission changes or registry updates.

## First Light v05 — presentation and evidence
Source-generated arch and Quartz card, plus six small game viewport evidence images in GitHub. No Drive changes or runtime asset rights changes.

## First Light v06 — mechanics
Source and verification only. Two original source-built rigid-body props; no contributed artwork or external binaries. Drive and the registry are unchanged.

## Solid World v07
Original collision, figures and shader changes; two small actual Windows viewport images in the private repository. Drive and registry unchanged.

### Coast & Contact v08
Source and QA only plus two small original Windows in-engine evidence JPEGs kept in the private repository. Drive unchanged — no asset changes; registry unchanged. Clean exported PCK excluded from version control.

### First Light v09
Original code-generated foliage and graphics, no third-party production art. Four small private in-engine evidence images. Drive unchanged — no asset changes; registry unchanged.

### Wind Survey v10
Native source, procedural art/audio and tests only. Drive unchanged — no asset changes; registry unchanged.

### Wildlife & Contact v11
Original source-native wildlife art/audio and two small original GPU evidence images in private GitHub only. Drive and registry unchanged. Pack excluded from GitHub.

### Foundation Works v12
Original procedural source, QA and three small actual Windows viewport captures in the private repo. Drive and registry unchanged; no large binary or public access change.

### Field Builder v13
Source-native models/animation, QA code and three small Windows viewport captures in private GitHub. Drive unchanged; asset registry unchanged.

## 2026-12-02 — Godot First Light v14
Original procedural masonry, sky and grove changes in source. Matched small JPEG render evidence in private GitHub. Drive, permissions, external IDs/versions, reference art and registry unchanged. [Evidence and rollback](FIRST_LIGHT_V14_REVIEW.md).

## 2026-12-03 — Godot Windworks v15
New original procedural site instruments, guide marks and animated rotor authored in source, plus two private GitHub JPEG evidence frames. No external assets, new asset IDs or Drive versions. Drive, registry and permissions unchanged. [Review and rollback](WINDWORKS_V15_REVIEW.md).

## 2026-12-03 — Godot Fieldcraft v16
Original procedural loose-resource and hand tool meshes, material chips/audio from source, two small native GPU screenshots. No competitor assets or large binaries used; private Drive, registry and sharing unchanged. [Evidence and rollback](FIELDCRAFT_V16_REVIEW.md).

## 2026-12-03 — Godot Contact v17
Original procedural quartz, seam and Split Ridge meshes/collision and terrain apron plus two private render stills. No Drive transactions, registry changes, external IDs, or imported competitor assets. [Review and rollback](CONTACT_V17_REVIEW.md).

## 2026-12-03 — Tidal Basin v18 pilot
Original Godot-generated scene, procedural rocks, plants, geometry and tide shader. Three private GPU evidence frames only. No external assets, Drive versions, registry edits or sharing changes. [Evidence](TIDAL_BASIN_V18_REVIEW.md).

## 2026-12-03 — Tidal Basin Landmarks v19
Procedural Godot environment, HUD and route cues. No private Drive or registry changes; no new external asset IDs or versions. Three small runtime screenshots are evidence only. [Verification and rollback](TIDAL_BASIN_V19_REVIEW.md).

## 2026-12-03 — Rainworks v20
Original procedural art and positional audio encoded in Godot source. Private Drive and registry unchanged; no external asset IDs or versions. Two renderer screenshots are evidence only. [Verification and rollback](TIDAL_BASIN_V20_REVIEW.md).

## 2026-12-03 — Daybreak v21
Original Godot geometry and lighting only. No new external asset IDs; registry and private Drive unchanged. Five renderer captures are documentation evidence. [Verification and rollback](DAYBREAK_V21_REVIEW.md).

## 2026-12-03 — Open Coast v22
Original Godot terrain and UI, shared prior props, and five rendered evidence stills. Registry and private Drive unchanged, no new external asset IDs. [Evidence and rollback](OPEN_COAST_V22_REVIEW.md).

## 2026-12-03 — Field Motion v23
Original Godot geometry and articulated existing avatar. No imported runtime files or Drive/registry changes. [Rendered evidence and rollback](FIELD_MOTION_V23_REVIEW.md).

## 2026-12-03 — Main campaign integration
Re-used original scene art and source-built gameplay features. No new external runtime assets, registry entries, or Drive changes. Five render captures are documentation evidence. [Reproduction and rollback](MAIN_CAMPAIGN_INTEGRATION.md).

## 2026-12-03 — Main campaign terrain performance
Code and test-only profiling; no runtime assets, asset IDs, or private Drive revisions changed. [Method and rollback](MAIN_CAMPAIGN_PERFORMANCE.md).

## 2026-12-03 — Dig pipeline latency
Code and test profiling only; no runtime art, asset IDs, registry or private Drive changes. [Evidence and rollback](DIG_PIPELINE_PERFORMANCE.md).

## 2026-12-03 — Staged terrain installation
Code, QA and documentation only on `chapter-i/godot-production`, following `fe80030`. Drive unchanged; no new or replaced assets; registry unchanged. [Implementation and evidence](STAGED_TERRAIN_INSTALL.md). Rollback requires no Drive changes.

## 2026-12-03 — Stone Relay, Field Chart, and Camp Berry Bed
Runtime objects constructed with existing materials in code; no new external runtime files or asset IDs. Small rendered QA images are kept with [Stone Relay](STONE_RELAY.md), [the Field Chart](RELAY_FIELD_CHART.md), and [the camp loop](CAMP_WATER_TO_FOOD.md) in the private GitHub branch. Drive, permissions, and asset registry unchanged.

## 2026-12-03 — Clear controls and optional exploration hints
- GitHub: source, input regression and two small native QA images; see [Clear Controls](CLEAR_CONTROLS.md).
- Drive: unchanged. No new large or runtime asset or registry change.

## 2026-12-03 — Harvest feedback
- GitHub: original in-engine visuals, code and two native QA captures ([verification](HARVEST_FEEDBACK.md)).
- Private Drive and asset registry unchanged; no new large or external runtime asset.

## 2026-12-03 — Lantern Headland
- GitHub: Godot-native procedural architecture, painterly terrain changes, and two small QA screenshots. [Comparison and verification](LANTERN_HEADLAND.md).
- Drive and private asset registry unchanged. No source footage or external assets in the game.

## 2026-12-03 — Lantern Crossing
- GitHub: procedural stone and timber architecture, bridge gameplay code, native test, and two QA JPEGs. [Evidence](LANTERN_CROSSING.md).
- Private Drive and asset registry unchanged.

## 2026-12-03 — Quartz Lookout
- GitHub: original procedural fixtures, trail/optics code, native regression test, and four small gameplay captures. [Evidence](QUARTZ_LOOKOUT.md).
- Drive and asset registry unchanged. No large external runtime asset.

## 2026-12-03 — Shore Lookout readability and starter-coast verification
- Native shader wear, authored route posts and local foliage clearance; private QA captures in Git, no new external or large assets and no Drive transaction.

## 2026-12-03 — Field tools visibility
- Original Godot geometry, two small SVG pictograms and Windows QA evidence; no new large, external, or Drive asset transaction.

## 2026-12-04 — Player Pass v24 candidate
15 original small SVG icons and original procedural geometry source only. No large binaries, private Drive assets or registry changes. Candidate branch isolated, no public publishing or save deletion.

## 2026-12-04 — canonical main / opening experience
Code and documentation only. Existing 15 small source SVG icons retained; no new large binaries, no Drive or registry change. Original references, save schema and history retained. Rollback via reviewed Git revert; no force push.

## 2026-12-04 — first expedition focus
Source-only UI, code-synthesized audio, camp light and shader color changes. No large binary assets, Drive and registry unchanged. Main canonical project only. Rollback by reverting pass commits, keep existing saves.

## 2026-12-04 — P00 production roadmap and regression entry point
Code/test/docs only, no new binary assets. Drive and registry unchanged. Main only, rollback by reviewed revert, no saves deleted.

## 2026-12-04 — P01 packet 1
Code/test/docs only; existing synthesized feedback reused. No binary or Drive/registry changes. Main only; revert this pass if native regressions found, preserve saves.

## 2026-12-04 — P01 packet 2
Source-only changes to procedural flags, crop status labels and HUD. No binaries, registry or Drive changes; preserve saves; revert pass if native regression.

## 2026-12-04 — P01 packet 3
Source-only wildlife and HUD changes, no binary assets. Drive and registry unchanged. Main only; preserve saves.

## 2026-12-04 — P01 packet 4
Original procedural audio samples generated in code, HUD source, test and docs; no binary audio or Drive/registry changes. Preserve saves.

## 2026-12-04 — P01 packet 5
Camera/input source, compatibility API, tests and docs only. No binaries, Drive or registry changes.


## 2026-12-04 — P01 packet 10 / first shore art
Original source-generated fern/shale geometry, harvest tree crowns/branches, terrain palette, tests and docs. No external binaries, registered asset changes, new permissions or Drive uploads. Existing private concept references remain runtime-disallowed. Native/render verification pending; rollback by reviewed revert, preserve saves.


## 2026-12-04 — P01 packet 11 / geological identity
Original procedural stone mesh variants and painterly geological shader source, tests and documentation only. No external binaries, asset registry or Drive changes; no new runtime-cleared assets. Preserve previous collision geometry and saves; revert scoped commits if needed. Native/render review pending.


## 2026-12-04 — P01 packet 12 / ancient architectural identity
Original source-defined double-chevron ornament, weathered masonry shader, existing path fragments and landmark appearance, tests and documentation. No new imported assets, binary files, asset registry entries, Drive uploads or permission changes. Existing concept references remain runtime-disallowed. Native/render verification pending; revert scoped commits on regression.


## 2026-12-04 — P01 packet 13 / cinematic atmosphere
Original sky shader and authored lighting profiles, tests and documentation only. No external assets, binaries, new registry entries, Drive changes or permission changes. Native render validation pending; preserve saves and revert scoped commits if needed.


## 2026-12-04 — P01 packet 14 / water and environmental VFX
Original water and foliage shader code, runtime-generated visual depth texture and small reusable droplet mesh/emitter, tests and documentation only. No imported binary assets, registry or Drive changes, permissions or new canon. Native/render verification pending; revert scoped commits if needed.


## 2026-12-04 — P01 packet 15 / Anfa character foundation
Original procedural authored profiles for 11 closed character art shell types, source materials, head-only motion, small visual trim, tests and docs. Outfit follows recorded owner visual specification; private reference images remain runtime-disallowed and were not imported or modified. No new binary assets, registry entries, Drive changes or permissions. Native renderer, animation clipping and final production skinning pending; preserve saves and revert scoped commits if needed.


## 2026-12-04 — P01 packet 16 / Anfa phase II technical preview
Original code-native weighted garment geometry, UV procedural shader and Skeleton3D bridge, tests and docs. Opt-in only. No binary files, no Drive or registry changes, no public reference or new permissions. No imported model, final textures or motion capture. Native validation and rights/quality gates pending. Preserve saves, revert scoped commits if needed.


## 2026-12-04 — P01 packet 17 / Anfa face and hands
Original code-native indexed facial geometry, three facial morphs and articulated digit preview, tests and documentation. No external images, binary models, artist texture maps, Drive uploads, registry or permissions changes. Private concept references remain runtime-disallowed. Preview only pending native acceptance; preserve saves.


## 2026-12-04 — P01 packet 18 / Anfa quality gate
Source-only eyelid scale correction, standalone native character QA, runner and documentation. No screenshots generated, imported art, binaries, new registry entries, Drive changes or permission changes. Native approval pending; scoped revert preserves saves.


## 2026-12-04 — P01 packet 19 / ANFA_SCULPT_REVIEW@v0.2
New immutable private review ZIP in 01 - Character Assets/Anfa/v0.2; file ID 1H8yZ0rKHHHFxI_LybHGAAjjy89PRCZTm; folder ID 1M41oluEW29rA4rYDfl4QRf25iPL6tT6z. 2,270,799 bytes and SHA-256 ef6b883e9c9240e7efb0ef4cdb7f6bb4f7aeff5f1158d312e0b159b285a3b7df match Drive metadata. No independent download this pass. Original source-generated candidate, GLB, generator and actual offline render packaged; runtime_allowed=false. No imported reference bytes, previous files overwritten, public sharing or permission changes. No gameplay files changed. Rollback registry/docs via scoped revert, retain Drive binary.


## 2026-12-04 — P01 packet 20 / ANFA_SCULPT_REVIEW@v0.3
New private immutable ZIP 01 - Character Assets/Anfa/v0.3/ANFA_Refinement_v0.3.zip; folder 1CnMbl2edE5c5WvhqKNswHEBm1fKMx9YP; file 1TD1u7SMsQFW5D3v6xvApzpeS1okCIqET; 3,735,166 bytes; SHA-256 b659d379444c8257a8fee960246b99987463a3ca99c2d1e285cdfc02ed4cec6c. Drive metadata matches local archive; no independent remote download. Original procedural art, high/low GLBs, OBJ cage, source, report and real offline render. v0.2 retained. No new public rights, reference bytes, sharing, permission or runtime changes. Review only; scoped rollback of metadata retains binary.


## 2026-12-04 — P01 packet 21 / ANFA_UV_BAKE_REVIEW@v0.4
New private immutable ZIP 01 - Character Assets/Anfa/v0.4/ANFA_UV_Bake_v0.4.zip; folder 1FSKWh3lSR2pYEqn_aK8adZr5wfxkyEmg; file 1-ipbhHYexmr8HS0xGafS1bgyj8l7j-ZT; 6,789,850 bytes; SHA-256 bd72a88811eaa8ac994c73878f27b31ba5263b337cc973b2cb25d5399952dcb8. Metadata matches local archive; no independent download. Static GLB, six texture map PNGs, actual UV layout and VTK render, source/reproduction/verification files. Depends on ANFA_SCULPT_REVIEW@v0.3. runtime_allowed=false. No new permissions, imported reference bytes or runtime changes. Prior assets preserved. Rollback registry/docs, retain Drive binary.


## 2026-12-04 — P01 packet 22 / ANFA_PAINTERLY_PBR_REVIEW@v0.5
New immutable private ZIP 01 - Character Assets/Anfa/v0.5/ANFA_Painterly_PBR_v0.5.zip; folder 16D3V-UwUo7oRCszL-bFE_ss3cr_Xiq7N; file 1bwH1JcS6tofZNhV2MNcZDOBHHZiwFYDs; 21,067,362 bytes; SHA-256 c57e3737b0c167272d1aa37472a3cfc8a942dcc358635e369a190ad2d0930577. Drive metadata matches and independent retrieved ZIP byte-identical. 34 files: corrected static high/low, fresh bake GLB/UV, final static GLB, 7 map/ID PNGs, actual VTK comparison and source/report files. Both private reference images inspected and original hashes checked, no reference pixels or brand text packaged. Depends on v0.3/v0.4 and private front/rear refs. runtime_allowed=false, no public rights granted. Earlier immutable assets preserved; no game source, save or permission changes. Scoped rollback metadata/docs, retain asset.


## 2026-12-04 — P01 packet 23 / ANFA_FULLBODY_RIG_REVIEW@v0.6
New immutable private ZIP 01 - Character Assets/Anfa/v0.6/ANFA_FullBody_Rig_v0.6.zip; folder 131bNvaw1zgZrQlhxvi3a1nkL03Z6Gb4L; file 1aaBm3AMZ-g3XOkJzbinGyxceASgN64pS; 6,298,416 bytes, SHA-256 e415726c16fda82073ef01a8723d56bd2abefd1a254a541e5fa6f516627d11c6. Independent remote readback byte-identical. 13 files: textured rigged GLB, joint plot and actual offline pose render, reproducible generator and independent verifier, initial/final reports, contact mapping and instructions. Depends on v0.5; no reference image pixels included. No runtime clearance, public rights, permission, game code, save or canon changes. Prior versions immutable. Scoped rollback metadata/docs only, retain binary.


## 2026-12-04 — P01 packet 24 / ANFA_ADVANCED_MOTION_REVIEW@v0.7
Private immutable ZIP 01 - Character Assets/Anfa/v0.7/ANFA_Advanced_Motion_v0.7.zip; folder 1OsmsbYw9g4sTxVGqbGliNOHlsWDFfUdK; file 1FWW9Ne3L93tu9iOj9tNnbysTewYPfonf; 6,220,868 bytes; SHA-256 2bf75f5388baf5dfc53decfb9afe91242c5c8eae5d0878c134933e494e919e6c, independent readback exact. 13 files: animated textured GLB, actual offline review sheet, reproducible generator, garment weight search, verifier and reports/contact documentation. Depends on v0.6. runtime_allowed=false; no external reference pixels, public rights, permission or game changes. Previous versions preserved; rollback registry/docs only, retain binary.


## 2026-12-04 — P01 packet 25 / private Anfa native review source
Code/docs only; consumes exact registered ANFA_ADVANCED_MOTION_REVIEW@v0.7 externally and only in isolated private review. No new binary, upload, registry change, release asset, public clearance, permission change or reference pixels. Default avatar and normal save namespace preserved. Native test execution pending; rollback scoped source/docs, retain immutable assets.


## 2026-12-04 — register actual Work v0.8 and consolidated review v0.9
v0.8 .blend, GLB and evidence ZIP independently retrieved, hashes matched and registered without overwrite. v0.9 private immutable ZIP `ANFA_CONSOLIDATED_CORRECTION_REVIEW@v0.9`, 8478780 bytes SHA-256 f3df9a02d49a59dc9763aaac4b9a47f34092b90a12ed7d2c3f4349597ca1c030, Drive 15uNL20Ye2SqRWTGR2E4xOJHj4meG3-E7, folder 1aK8I2PkQNV93ja1G0HorotC_vJAbMpqD, independent readback byte-identical and 22 ZIP entries. GLB/source scripts/maps/render/reports/isolated native launcher; runtime disallowed, no permissions or normal saves modified. See [consolidated review](ANFA_CONSOLIDATED_REVIEW_20261204.md).


## 2026-12-05 — COASTAL_ENVIRONMENT_ART_REVIEW@v1.0
Private immutable first coastal kit ZIP, 25 entries, 8,163,567 bytes SHA-256 02a590c7c6cd206cb96ad1ffd2c7b0524d7c1acce0a245a636b5111adf222d21; Drive 100ybPK9FFoF-e-wEqxZ8ycy1z0rEII8P, folder 11cOPmDeT9dS7UMQp8b-gwZPqu-SC90ke, independent retrieved bytes identical. Seven GLB assets, nine maps, sources and actual offline preview. Original authored procedural assets, no external imagery, runtime disallowed, no new public permissions. Scoped code/docs rollback, keep archive.


## 2026-12-05 — COASTAL_ENVIRONMENT_ART_REVIEW@v1.1
Private immutable ZIP `WILDHAVEN_Coastal_Art_Kit_v1.1.zip`, Drive 16kwCWYl7H9FKekVrlhA9yiZ-N2kweduv, folder 1EkCGXNppew9RIJ08YqXzL3gQIod8I5rO, 6677283 bytes SHA-256 7732c4fcf57d3da1a09b4e87e0bb42a60b4062eb9ba8e65b9508e453b3153075. Retrieved bytes match, 24 manifest checks pass. Eight GLB meshes, nine unchanged maps, actual offline render and source. Private review only, no public or runtime permission, no normal saves or character modifications. Retain v1.0 and v1.1.


## 2026-12-05 — private owner canonical use of existing v1.1
Owner explicitly requests graphics in main. Existing immutable kit and nine map hashes unchanged; allow exact v1.1 in private canonical development play only. Public/shipping runtime clearance remains false; no new bytes, Drive changes or sharing. Original built-in geometry/material source improvements are GitHub code. Prior native import reported at bca933f; new code native verification pending.


## 2026-12-05 — canonical source environment refinement
Original procedural canopy geometry and runtime-generated needle artwork, shaders, distant visual terrain, weather and native evidence were updated on main. Existing COASTAL_ENVIRONMENT_ART_REVIEW@v1.1 GLB/maps and all registered versions remain unchanged; no new Drive item or binary upload, permission or runtime clearance change. Asset checker now accepts an exact version followed by a descriptive directory suffix while rejecting version-prefix collisions and version-only filenames (10 tests pass, 23-entry registry validates). [Native evidence and rollback](ENVIRONMENT_NATIVE_20261205.md).
