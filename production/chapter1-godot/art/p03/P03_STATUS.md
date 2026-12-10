# P03 Anfa professional production — external anatomical donor checkpoint

Current main baseline 8abc98acb5c5f7fbb28877aef83721e85662ccee. Existing P02 world and official avatar remain untouched. Current user P03 scope is character production (the older AAA roadmap uses different phase numbering).

## Existing review
The original private Anfa v0.9 bundle was retrieved from Drive and its exact ZIP SHA-256 independently matched `f3df9a02d49a59dc9763aaac4b9a47f34092b90a12ed7d2c3f4349597ca1c030`. Existing consolidated review: 79,818 triangles, 61 joints, ten clips, failures at sleeves and left trouser, v0.8 grip penetration ~17 mm and v0.9 hands unchanged. Existing v0.7 remains historical native regression reference. v0.9 is the existing forward costume/identity candidate, not accepted. The approved front/rear references and visual description in docs/design/PROTAGONIST_VISUAL.md control Anfa's look: former athlete, short tousled dark hair, trimmed beard, warm medium skin, ivory quilted hooded jacket, teal shirt and backpack, charcoal loose trousers, trail shoes. No approved exact height or age. No copied reference pixels or logo.

## Actual donor added
Quaternius Universal Base Characters Standard Superhero Male, uncompressed repack from programasweights/avatar, CC0-1.0. Exact source blob `b3fd79533fdb9fcedd077744f7e120920eb6cc97` verified by destination Git blob SHA. 8483 vertices, 14318 triangles, 65 joints including finger segments, three skinned mesh parts. Static audit of actual binary: maximum weight sum error 1.2293457984924316e-7, 0 near-zero-area triangle(s), finite vertex positions, valid indices and joint IDs. It is a genuine rigged 3D asset, not concept art. Source repack intentionally stripped original textures and carries matte jade; not Anfa, not a replacement avatar. No clips in this asset. It is isolated from gameplay and inventory.

Other evaluated options: MakeHuman/MPFB CC0 assets (more realistic but need fitting), Quaternius modular Ranger/Traveller garment sources (the retrieved alternative GLBs required EXT_meshopt_compression and EXT_texture_webp, and hair also KHR_mesh_quantization; not used without conversion/import verification). No paid license or code copied from third parties.

## Native review
From production/chapter1-godot, run:
```
godot --headless --path . --editor --import
godot --headless --path . --script res://art/p03/donor_import_gate.gd
godot --path . res://art/p03/donor_review.tscn
```
The review displays current fallback and donor, identical camera and rotations, four neutral angles, local-axis joint diagnostic sweeps and four uncalibrated attachments. The gate validates import, rig and skin only. No actual native execution or screenshots in this session. No changes to chapter controller, collision, save schema, default portrait or prior review authorization.

## Promotion blockers
A real tailored ivory puffer and separate teal backpack, proper hair and beard, hand/face sculpt, retopology and high-to-low baking, skin/cloth/leather/metal PBR, deform-aware LODs, complete face rig/expressions, animation/retarget, calibrated grips and sole contact must be authored and visually inspected. Donor needs anatomy/shape fit with owner-approved identity; do not merely recolor or swap current avatar. Keep collisions and gameplay controllers authoritative. Do not combine v0.9 and 65-joint donor weights without remapping/fit. Require zero >1mm grip penetration and at least 3 vertices within 3mm per sampled tool pose (existing strict gate), shoulder/elbow/wrist/knee/face/cloth review, actual inventory and gameplay screenshots and benchmark on named hardware. Full native suite and save tests required. No final AAA or runtime clearance claimed. Drive unchanged; binary source is small and committed only inside private main, not publicly published.
