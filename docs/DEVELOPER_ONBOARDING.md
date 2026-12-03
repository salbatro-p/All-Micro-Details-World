# START HERE — developer and AI-agent onboarding

This document is the mandatory handoff for every human developer and AI agent. The project is private. A repository URL alone does not grant access.

## 0. Entry points and access
- GitHub (authoritative project): https://github.com/salbatro-p/All-Micro-Details-World
- Drive (authoritative binary asset library): https://drive.google.com/drive/folders/1aeASkM2kRZ7rgRZxYmRD-QBYoPH6cp8j
- Reverse entry point inside Drive: [START_HERE.txt](https://drive.google.com/file/d/1HFk3LGQg3AsvJnVqHvThLwVMMi_xdDxZ/view?usp=drivesdk).
- Request repository collaborator access and Drive folder access from the owner separately, using your own accounts. Read permission for review; Write/Editor only if assigned development work. Never assume a token from GitHub works on Drive. Never bypass missing access, publish private references, share with anyone or change permissions without owner authorization. If one side is inaccessible, report the missing side and do not claim a complete cross-system update.
- An AI agent needs its GitHub and Drive connectors (or approved local tools) authenticated with the corresponding permissions. The agent must not require the user to send passwords, tokens or OAuth codes in chat.

## 1. Understand the game before editing
Read in this order: [README](../README.md), [AGENTS](../AGENTS.md), [Canon](CANON_CONSTITUTION.md), [Narrative](NARRATIVE.md), [Science](SCIENCE_AND_POWERS.md), [Visual Atlas](VISUAL_ATLAS.md), [Art Direction](ART_DIRECTION.md), [World Atlas](WORLD_ATLAS.md), [Game Design](GAME_DESIGN.md), [Roadmap](ROADMAP.md), [Decisions](DECISIONS.md), [Verification](VERIFICATION.md). Then read [Asset Management](ASSET_MANAGEMENT.md), [registry](../assets/registry.json) and [asset changelog](ASSET_CHANGELOG.md).
Current state: one Godot project on main; approved design v0.8, asset system v1.0. Start with [active work](ACTIVE_WORK.md) and [current design index](DESIGN_INDEX.md). Browser prototypes are archived references. Do not conflate concept art with runtime assets.

## 2. Local setup
1. Authenticate GitHub using your approved account. Clone the private repo, or use the GitHub connector to read and edit files. Work from current main. Use temporary review branches only when necessary, integrate reviewed changes into main, never create competing permanent game projects or rewrite history.
2. Install Python 3.10+ and optionally rclone from https://rclone.org/downloads/. The Python asset utility uses only the standard library. A normal local filesystem supporting hard links (e.g. NTFS/ext4) is required for the automatic pull cache.
3. Run `python tools/assets.py check` and `python tools/assets.py list characters`. The list includes direct Drive links; manual browser downloads are supported even without rclone.
4. Use `rclone config`, create remote named wildhaven, choose Google Drive, authorize your own permitted account, use read-only scope for pull-only work or write scope only when needed/authorized. Do not commit rclone.conf, credentials or browser tokens. The script roots transfers at the registered folder ID, not the user's entire Drive.
5. Run `python tools/assets.py pull characters`, then `python tools/assets.py verify characters`. Alternatively use the manifest's direct links, save each file to assets/external/<local_path>, and verify. Never use cloud placeholders or low-resolution GitHub thumbnails as actual assets. See [original image links](VISUAL_ATLAS.md). If rclone fails or is unavailable, use manual/connector download and local verification. Do not disable SHA checks.
6. Import `production/chapter1-godot/project.godot`; run the native test suite and real Windows game. Historical browser/asset tests may be run for archival regression only. Record actual results/limitations.

## 3. Every development task (mandatory)
- Check current main SHA, the relevant canon and asset registry version, the latest Drive paths, rights, and last verification. Plan scope and acceptance before editing.
- GitHub-only changes: use a branch, preserve existing assets, update applicable docs/decisions/verification and record “Drive unchanged — no asset changes” explicitly.
- Asset changes: use the two-system transaction in Asset Management. Work on a copy, upload a NEW immutable version to Drive, download it again, hash and record exact ID/path/size/license, update registry and dependent code/docs on a GitHub branch, test, then review/merge. Never overwrite registered originals.
- If a new feature changes science, art, narrative or world scope, comply with the binding canon. Changes to canon require owner approval and a decision record. Keep visual references and test evidence.
- Verify the final GitHub commit and Drive metadata/bytes before reporting. Report each system's outcome separately; if blocked, identify it and leave a resumable next action. No invented upload, test, implementation or permission.
- Never use `rclone sync`, `move`, `purge`, bulk deletion, force-push, or upload credentials; no public release without approval.

## 4. Completion report format
Task / GitHub branch and commit / Drive changes (new IDs and versions or unchanged) / registry entries / tests with environment and results / visual evidence where relevant / canon or scope decisions / blockers / rollback path. Record durable evidence in the repository, not only a chat. The owner may supply just the repo URL to a future agent; the links and process above are the canonical entry point after authorization.

## Required v0.5 design reads
Before new gameplay work read [Overworld](design/CHAPTER_I_OVERWORLD.md), [ASAG system](design/ASAG_SYSTEM.md), [Quartz exemplar](design/ASAG_QUARTZ.md), [Arabic discussion record](design/DISCUSSIONS_AR.md). [Interactive design preview](../previews/asag-quartz.html) is standalone HTML, not the game. These supersede conflicting earlier Chapter I encounter order; World Core, PMWS and Hybrid selections are now approved; only listed engineering parameters remain pending. Historical note: at that design update the game remained v0.3. No new large binaries or Drive change.

## Binding v0.7 World Core
Read [approved contract](design/WORLD_CORE_APPROVED.md), [Arabic approval](design/WORLD_CORE_APPROVED_AR.md), [policy JSON](../data/design/world-core-policy.json). These nine decisions are approved, not optional. WC-07 updated to [PMWS](design/PMWS.md), with shared clock and compact simulation of other unlocked worlds; app closure stops time. Read PMWS before implementing world/time/save/automation. Previous v0.5 choice screens historical; engineering details pending. No new runtime or Drive assets in this update.

## Binding ASAG v0.8
Read [ASAG Hybrid](design/ASAG_HYBRID_APPROVED.md), [Arabic record](design/ASAG_HYBRID_AR.md), [policy](../data/design/asag-policy.json), [examples](../data/asag/examples/hybrid-examples.json) and [preview](../previews/asag-hybrid.html). Six owner-approved choices supersede old open knowledge-mode options. Follow PMWS, independent evidence, scientific facts vs game values and asset policy. 16 pending ASAG tests. No game runtime changes.
