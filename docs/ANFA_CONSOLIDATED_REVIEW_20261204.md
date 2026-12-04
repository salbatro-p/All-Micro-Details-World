# Anfa — consolidated correction review, 2026-12-04

Canonical main baseline `9e3def13bb2c2c274b956f1379f4cf491681a5de`. No production game source, default avatar, normal saves, canon, or permissions changed. This is a correction candidate, not an artistic or shipping signoff. No new permanent branch/project.

## Actual Work result v0.8

Retrieved all three owner-only files and verified hashes against Drive metadata: [editable Blender source](https://drive.google.com/file/d/1MjQDK1RwYF9G01NH1WtfO_Pz0gKCj8Od/view), [GLB](https://drive.google.com/file/d/1jOrbWieUu_-ie9d0YUH-anUMlhvrjtBc/view), [evidence and maps](https://drive.google.com/file/d/1itGVD9XMtNKqaixp3rCBLfD1CifYdWyC/view). All 143 manifest entries independently verified. Actual native and Blender comparisons inspected. Work reports 1198 baseline, 70 candidate and 240 five-seed checks passed on actual PC, but artist and deformation gates FAILED. Measured hand penetration at sampled tool poses ~17mm, 99/122/141 vertices >1mm inside the cylinder; 723 compressed and 366 stretched instances over 130 decoded poses. It is not a final model.

## Actual new candidate v0.9

[Private immutable consolidated bundle](https://drive.google.com/file/d/15uNL20Ye2SqRWTGR2E4xOJHj4meG3-E7/view), 22 entries, 8,478,780 bytes, SHA-256 `f3df9a02d49a59dc9763aaac4b9a47f34092b90a12ed7d2c3f4349597ca1c030`. Independent retrieved ZIP byte-identical, all internal manifest hashes and integrity pass. GLB 12,037,932 bytes SHA-256 `4e5f50b3d448a167489646b0c91dd426728ae8863e291cbc1c1e563f6087e0e8`. v0.8 source and every earlier asset remain immutable. Original private reference pixels not redistributed.

- Optimize trousers skinning on actual welded geometry, preserve UV and skin seams. Rejected per-vertex sleeve candidates that traded compression for severe stretching; restored both lower-density v0.7 sleeve primitives instead after actual same-grid comparison. That is a deliberate partial geometry rollback, not final topology. Preserved v0.8 trousers geometry, jacket, hands, boots, hair and backpack geometry.
- Bounded head/orbital, eye/lid/brow/lip geometry refinements, new 1024 face pigment using actual head UV grid and authored backpack vertex pigment; normal recomputation for edited surfaces. Matched camera/light four-view actual GLBs in VTK, visually inspected; still cartoon-like, not comparable to owner art reference. No new hand sculpt, .blend edit, UV overhaul, normal bake, grip solver or hair redesign. Source scripts are included; not manual artistic work.
- Same 61 joints, 65 mesh nodes, 76 primitives, same ten clip metadata, inverse binds, original binary prefix preserved. 49,708 -> 43,706 vertices, 91,466 -> 79,818 triangles. Normalized max weight error 1.91e-7, seam weight gap 0, finite nondegenerate rest mesh. Same 130 grid: <10% area compression instances 723 -> 62; >2x edge instances 366 -> 32. Additional 200 distinct poses: 1147 -> 109 and 592 -> 54. Counts include repeated instances, and sleeve density changed; not equal-topology deformation certification. The 200 grid was also used as reject gate, not a blind holdout. All clips decoded, no nonfinite. Remaining sleeve/left trouser deformation failure.
- No Godot or Blender executable available in current environment. No new native run; existing v0.8 evidence cannot certify v0.9. No actual grip repair, full triangle collisions, motion quality, art, performance or human approval.

## Single verification command for Work

Extract the v0.9 ZIP outside the repo. Use an existing scratch folder with sufficient free disk space. From extracted folder:

```powershell
py native_acceptance.py --project "C:/Users/dipoo/WILDHAVEN/production/chapter1-godot" --godot "ABSOLUTE_GODOT_CONSOLE.exe" --asset "ABSOLUTE_PATH/anfa_refined_v0.9.glb" --evidence-dir "ABSOLUTE_NEW_EVIDENCE_DIR" --scratch "ABSOLUTE_EXISTING_SCRATCH_DIR"
```

Four pure Python launcher unit methods executed and passed. The launcher pins exact asset only in temporary copy, separate random save namespace, checks import, 70 current native candidate assertions, copied Work grip measurement (strict gate: zero vertices >1mm penetration, at least three within 3mm per each sampled tool pose) and five existing 1080p input routes. Expected grip failure until actual correction; no threshold loosening. Use `--play` for isolated interactive visual review. Existing v0.7 canonical loader untouched; normal launch unaffected. Run canonical extended campaign separately. Do not promote until actual native evidence and artist review, physical grasp and topology corrections, performance/device and human acceptance. No new gameplay phase before quality gaps addressed. Revert metadata/docs only if needed; keep immutable assets and user data.
