# WILDHAVEN Field Motion v23

**GO for Windows control playtesting; NO-GO for AAA controls, final animation, or Chapter I release.** [Arabic first-party research and prioritized findings](CONTROL_AND_TRAVERSAL_STUDY_AR.md). Preserve v22's opening/menu, free route choice, all campaign and pilot save files, and the 39 acceptance gates.

Run [PLAY-FIELD-MOTION.cmd](../production/chapter1-godot/PLAY-FIELD-MOTION.cmd), choose **New expedition** (or skip the intro), and look right from the first dirt trail for the washhouse. **C / B** crouches, **Space / A** jumps or climbs an eligible ledge, **Q / D-pad Left** swaps shoulder, **R / right-stick click** recenters. Settings adds a separate look-stick dead zone. The two routes are an optional demonstration, not a forced tutorial. No movement speed rebalance or new map expansion.

## Executed evidence

- The standing 1.72 m capsule is blocked at the low roof; the 1.04 m foot-relative capsule fits; an attempted stand is refused under the roof, then returns to standing on exit. Added a visible bent-body pose.
- Actual jump key handler accepts the 0.91 m marked sill only when the front face, floor, clearance, and landing check all make sense. The fixture inserts an overhead obstruction and verifies rejection. It then removes it, observes the initial movement is not a teleport, and verifies landing on the physical surface. No general free climbing.
- Both shoulder actions swap the camera. A placed side wall cuts the shoulder offset while present; on removal the frame recovers progressively. On-demand recenter aligns the camera with the avatar.
- Windows Godot 4.7.2 / Quadro P1000 OpenGL Compatibility: all **729 native assertions** across 24 suites passed, including 22 new ones. Separate renderer fixture **24/24**, with [low roof](evidence/v23-crouch-under-roof.jpg) and [ledge ascent](evidence/v23-mantle-sill.jpg). Controller actions exercised through their configured route, not measured with a plugged physical controller. No measured end-to-end latency or independent human preference. The close crouch view remains tight and the hand contact animation is a prototype. 
- Independent exported PCK boot passed. Local pack 369,512 bytes; SHA-256 `e160f5497380d31c8f825d1846f587ac9d29bb6fd52f34631e0958b2fedc06d0`. Old saves and private Drive/registry unchanged. All new geometry is original procedural source. Rollback: launch v22 or revert this commit; no save deletion needed.
