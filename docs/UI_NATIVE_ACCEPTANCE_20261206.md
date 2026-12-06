# UI interaction and native acceptance — 2026-12-06
Base a914ca284599f7b2d03e24fbe7e0dae23e461820. One canonical project. Native reticle replaces the generic center panel and responds to the existing contextual prompt. Pack key/controller View toggles the open kit. Direct food use keeps pack selection; hidden survivor controls cannot steal focus. A hidden portrait requests a fresh frame when shown. Existing costs, state and input mappings preserved.
The existing isolated native runner now accepts --ui-capture, launches the real Field Kit fixture without --headless, copies its three actual JPGs into the revision-tagged report directory and fails if any capture is missing. No normal-save launch. On the owner's Godot-equipped Windows machine, from production/chapter1-godot run:
```powershell
python tools/native_qa.py --godot "C:\path\to\Godot.exe" --suite field_kit_layout_test --suite chapter_test --suite presentation_test --suite clear_controls_test --ui-capture
```
The executable path is a placeholder. Engine, graphical capture and new regression assertions were not run in this environment: no Godot executable or checked-in workflow. A green headless run alone is not visual or AAA acceptance; inspect all captured images and test mouse/gamepad in real play. No assets, saves, canon or Drive files modified. Rollback by reverting this commit.
