# Environment refinement — actual native verification, 2026-12-05

Base main: `4dcd8f852c0ce90680065d5b94ba5a0aab31638f`. One official project at `production/chapter1-godot`, edited and tested in place on `main`. No alternate project, branch, force push, save migration or public release. This is a verified development improvement, **not a finished or top-tier AAA environment**. Owner criticism of the sparse conifer was addressed in this packet; it is not treated as art approval.

## Implemented source changes

- Original broadleaf crowns use individual curved leaves and branching boughs. The rejected sparse conifer/solid crown experiments were replaced by overlapping bent needle sprays, a connected branching stem, original runtime-generated two-channel needle artwork, mipmaps and stable distant coverage. Existing kit files are retained unchanged. Tree placement, resource IDs, RNG streams and trunk collision remain unchanged.
- Shared near/far canopy geometry, identical instance transforms and conservative wind-expanded bounds. Decorative grass/fern visibility is bounded at 38 m, shale at 55 m; ground foliage uses an opaque dither fade. MSAA 2x reduces leaf-edge aliasing. Tree LOD still switches rather than using a fully authored crossfade.
- Draw-batched visual distant terrain samples the same deterministic heights, preserves unit-sampled shared boundaries and excludes the detailed collision window. At most 1,064 distant tiles, grouped in 4x4-tile sectors. Generation is spread across frames with a 1.5 ms scheduling budget plus one sector upload, not a guaranteed maximum frame time. No additional colliders or resident worlds. Ocean visual extent is 600 m; physics and local wet/coastal masks remain authoritative.
- Natural resource stone bases replace block-like visual bases, loose stones have smoother silhouettes, decorative cobbles and existing limestone landmarks have smooth shading. All gameplay collision shapes and source terrain geometry remain intact.
- Terrain/stone micro-relief is distance filtered, rain and tidal surfaces darken and become less rough. Water has analytic wave normals, dielectric shading and local rain rings; surface position, depth grid, wakes and tide physics remain intact.
- Passing coastal squalls derive from earned gameplay ticks: cloud drift/cover, directional-light attenuation, haze, foliage gusts, wet shading and a bounded 220-particle local rain emitter. Menus freeze atmospheric progression, reduced motion hides rain, roofs above the player suppress the local emitter, and shelter/underwater lighting profiles are protected. This is presentation, not a new ecological weather/season simulation.
- Added reusable in-place Windows QA/capture tools. Fixed the asset auditor rejecting existing descriptive version-directory names; exact version boundaries, size/hash validation, immutable registry entries and runtime clearance stay intact.

## Rendering verification

Actual Windows Godot `4.7.2.stable.official.ed1daf0bf`, OpenGL Compatibility, NVIDIA driver 555.99, NVIDIA Quadro P1000. CPU: Intel Core i7-8850H (6 cores / 12 threads), approximately 32 GB RAM. Real 1920x1080 viewport, vsync disabled, five fixed cameras in the full campaign environment for each of seeds 54321, 100579, 29764, 8063 and 29774.

All 50 before/after images were captured from the actual engine. Five additional rain views and a default no-kit launch view were captured. Source before/after were exercised sequentially in the same official checkout; original source bytes were restored in `finally` blocks. No project copy was used. Captures warm the horizon then wait 90 frames, sample 180 real frame intervals per view, and exclude screenshot encoding from timings. Animated wind and loose-prop settling are not pixel-identical between captures.

**25/25 static collision-shape/transform signatures and 25/25 complete saved-state snapshot signatures match.** Separate native physics/camera/edit/save tests also pass. Dynamic loose-prop transforms are excluded from static signatures; the real motor/prop tests cover their behavior.

These are scaled, unretouched documentation previews; the task retains the full PNG evidence:

![Before, same seed and camera](evidence/godot/environment-20261205/before-opening.jpg)
![After, same seed and camera](evidence/godot/environment-20261205/after-opening.jpg)
![Actual water view](evidence/godot/environment-20261205/after-water.jpg)
![Actual passing-squall presentation](evidence/godot/environment-20261205/after-rain.jpg)

## Gameplay and save verification

- 35 native suites plus independent campaign save and Continue processes: **1231 assertions, all pass**. The environment fixture was corrected to avoid waiting on a graphics-only frame event in headless mode; its earlier rejected attempt and rerun are recorded in the native report. Final focused checks cover source meshes/normals, weather state isolation, shelter/underwater/reduced-motion handling, exact distant edges and sector batching.
- Actual renderer environment checks: **29 assertions, zero failures**. All five native-input seed routes pass headless (36 checks each); the actual renderer route passes 41 checks, including exact v1.1 import and near/far instance/bounds/range checks. Baseline and final renderer routes use the same current input harness against their respective source revisions.
- Existing normal saved-game/settings files: **110 checked, all byte-identical**. QA uses a verified per-process Windows APPDATA override. Normal checkpoint files were never replaced or deleted. Godot diagnostic logs are not save data.
- Asset registry: 23 valid entries; 10 offline asset tests and 14 QA-runner self-tests pass. Existing registry data, permissions and binary bytes are unchanged.

## Performance verification

Across all 25 warmed cameras, p95 before = **10.81–19.17 ms**, after = **14.98–24.25 ms**. **6/25** final views meet a 16.67 ms p95 target on this machine. Median after/before p95 ratio = **1.347**. The added horizon, needle coverage, material work and AA have a real cost; this is not a blanket performance improvement or a 60 FPS certification.

Representative seed 54321 (real frame intervals, milliseconds):

| View | Before p95 | After p95 | Draw calls before / after |
|---|---:|---:|---:|
| opening | 12.13 | 14.98 | 926 / 961 |
| meadow | 12.56 | 17.07 | 328 / 360 |
| arch | 14.12 | 17.74 | 608 / 635 |
| coast | 15.07 | 18.04 | 502 / 531 |
| inlet | 19.09 | 22.41 | 1425 / 1455 |

Actual scripted input route, baseline versus final:

| Source | p50 ms | p95 ms | p99 ms | Maximum ms |
|---|---:|---:|---:|---:|
| Baseline | 16.74 | 20.36 | 25.71 | 1223.46 |
| Final | 20.74 | 25.15 | 43.13 | 355.92 |

The final route was measured with one renderer process active; an earlier concurrently exercised route was superseded. Input-route timings include gameplay, UI, streaming and driver stalls. The maximum frames above remain real gaps, not discarded outliers. Distant-horizon completion during capture warmup ranged from 0.36 to 10.96 seconds, separate from steady-frame sampling. Single runs on this older GPU do not establish shipping performance, thermal stability or Android acceptance.

## Assets, audit and provenance

All ten historic non-main heads are ancestors of current main with zero unique commits; the shallow local history was completed before the final ancestry audit. Existing v1.1 was selected over v1.0; existing character candidates stay unpromoted.

`COASTAL_ENVIRONMENT_ART_REVIEW@v1.1`, existing Drive file `16kwCWYl7H9FKekVrlhA9yiZ-N2kweduv`, was verified from the retained local package. GLB: 708,888 bytes, SHA-256 `dd04ec4de53ac7cd73e98a702f2a740817591c38441ab89a5343f25ae28565d5`; nine sibling maps also pass their pinned hashes. The registered broadleaf/cedar originals are retained; canonical source crowns override their visual use. Runtime-generated needle artwork and geometry are original source code, not new imported binaries. **Drive unchanged — no binary asset changes or uploads.** Registry `runtime_allowed` flags and private owner-development authorization remain unchanged; no public art clearance is inferred.

## Remaining gaps

The owner's top-AAA target is not reached: some architecture/props and terrain remain stylized or visibly simple; tree/biome variety and artistic composition still need independent review. Distant terrain is a coarse visual height LOD without far vegetation or full distant volumetric edits. Initial far geometry appears incrementally; hard tree LOD transitions remain. No new true volumetric fog, screen-space reflections/GI, day/night or regional seasons were completed. Actual 60 FPS consistency, frame hitches, Android/device tiers and human art/playability acceptance remain open. Two ObjectDB shutdown warnings occur in both baseline and candidate; they are recorded, not claimed fixed. No P00/P01/P04 or AAA gate is promoted by these checks.

## Committed source verification

The original source manifest preserves exact tested working-tree bytes. Git normalized Windows CRLF line endings in `project.godot` and `tests/seed_playtest.gd`; all 22 committed source files match tested content after line-ending normalization. [Committed blob digests](evidence/godot/environment-20261205/committed-source-sha256.json) and the [comparison result](evidence/godot/environment-20261205/source-verification.json) make this distinction explicit. The executable source commit is `bde6e2fc86cc03bcc2b39ab660f710eee0487bd7`; the follow-up changes evidence only.

## Evidence, reproduction and rollback

[Summary](evidence/godot/environment-20261205/summary.json) · [paired measurements](evidence/godot/environment-20261205/paired-render-report.json) · [native gate](evidence/godot/environment-20261205/native-regression/report.json) · [source digests](evidence/godot/environment-20261205/source-sha256.json) · [ancestry audit](evidence/godot/environment-20261205/branch-audit.json).

From the canonical project, use the installed Windows Godot console executable and a new evidence directory outside the project:

```powershell
python tools/environment_qa.py --godot "ABSOLUTE_GODOT_CONSOLE.exe" --evidence-dir "NEW_ABSOLUTE_EVIDENCE_DIR" --regression --captures --routes --asset "ABSOLUTE_VERIFIED_V11_GLB"
```

Omit `--asset` for built-in art. `--headless-routes` is functional coverage only, not render/performance evidence. The tool isolates user data without copying or renaming the project. Roll back by reverting the evidence-only follow-up and then source commit `bde6e2fc86cc03bcc2b39ab660f710eee0487bd7` in reverse order; retain all saves, immutable binaries and historical evidence.
