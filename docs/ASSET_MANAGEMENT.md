# WILDHAVEN — Central Asset Management System v1.0

Owner-approved permanent workflow, 2026-12-01. Applies to every update. [Developer start](DEVELOPER_ONBOARDING.md) · [Registry](../assets/registry.json) · [Change log](ASSET_CHANGELOG.md).

## Architecture and sources of truth
GitHub is authoritative for source code, small documentation previews, canon, asset metadata, version history, dependencies, test evidence, and release pointers. Google Drive is authoritative for the versioned large binary/source files. A local external cache is disposable only after unregistered work is backed up; it is not committed. Git LFS is optional for explicitly approved engine-critical versioned binaries when quotas justify it; no LFS tracking or paid service is enabled in this setup. Avoid duplicate copies except explicit archives/backups. rclone is optional for authorized transfers, not an automatic bidirectional synchronization daemon. No unlimited free storage is promised; owner monitors actual Drive shared account quota and GitHub/LFS quotas before large uploads, and approves any spending or provider migration.

## Private library
[WILDHAVEN - Central Asset Library](https://drive.google.com/drive/folders/1aeASkM2kRZ7rgRZxYmRD-QBYoPH6cp8j), created in the connected Primary Drive account; direct root folder ID: 1aeASkM2kRZ7rgRZxYmRD-QBYoPH6cp8j. [Reverse entry point](https://drive.google.com/file/d/1HFk3LGQg3AsvJnVqHvThLwVMMi_xdDxZ/view?usp=drivesdk). The root link is not permission. Share the private repo and private folder separately with named, approved collaborators. Owner decides Reader/Editor and GitHub roles; no public links or credentials. For work agents, enable both connectors/authorized tools with the correct accounts.

| Category (open folder) | Contents |
|---|---|
| [00 - Master Index](https://drive.google.com/drive/folders/1MOpM3mjmYhGTprIDoMpZO-4bpfAEKgaa) | entry point, reference index |
| [01 - Character Assets](https://drive.google.com/drive/folders/1CiIov_cqNpscXUdeDtdo8hvDdu0afoPW) | source models and runtime exports |
| [02 - Environment Assets](https://drive.google.com/drive/folders/16kMXkGWtpapMZdz14EYBVIQ128dAZVNF) | world and vegetation models |
| [03 - Concept Art](https://drive.google.com/drive/folders/1ice_qvu8M_Im3Q8lCPRJye9Urg0Mdde7) | original visual references |
| [04 - Materials and Textures](https://drive.google.com/drive/folders/1PwsigeXcmnUp65c9oBePw7PUEkrnGBic) | PBR source textures |
| [05 - Animations and Rigging](https://drive.google.com/drive/folders/1-7E7KlbF_giH-sWIuImQuMDXjxsjO80t) | rigs, animation source/exports |
| [06 - Audio and Music](https://drive.google.com/drive/folders/1Ema2v1yGtK3H4w4rNxiaqKA6OPjxSS5r) | audio masters and exports |
| [07 - Cinematics](https://drive.google.com/drive/folders/1abGMf_ri32Y1ki2HwHJevW4O_yrwRamM) | storyboards and source video |
| [08 - Scientific References](https://drive.google.com/drive/folders/1eoiErf-7SFuMIEqTxHqwrvWFyEx_bNE9) | permitted research files |
| [09 - Game Builds](https://drive.google.com/drive/folders/10tLH1qDQRQtgESqPVzkQNTmmaWaeu1EK) | versioned distributable builds |
| [10 - Backups and Archives](https://drive.google.com/drive/folders/12q858BdJiuu8JwKIZsWO1d1sHFZCP8o5) | recovery and retained historical material |
| [11 - Asset Licenses](https://drive.google.com/drive/folders/1dJpc_ZwhYOXRFVIWp9gM0viUPgG0uSxy) | rights/provenance records |

## Identity, naming and metadata
Stable asset_id in uppercase snake case, immutable version vMAJOR.MINOR[.PATCH], one unique file per ID/version, unique Drive ID and paths. Folder layout: category / logical asset family / version / filename. Use stable filename spelling, no duplicates (Drive allows duplicate names), no renames/moves of registered paths. New work lives in local .asset-work/ or an unregistered staging folder. Keep editable source and runtime export as separate IDs and link them through documented dependencies. Registry schema 1 has storage root/provider/cache; per asset it records asset_id, version, category, tags, drive_file_id, direct link, remote and local paths, bytes, SHA-256, source, rights, status, runtime_allowed. Add dimensions, units, engine/import settings, tool/version, format, creator/source, license evidence, derivatives, dependency IDs/versions, content review and release linkage as applicable; use explicit unknown where not yet established, never invent. Before a runtime integration, require approved rights, original fictional design, quality check, import/performance evidence and runtime_allowed=true. All six initial references have runtime_allowed=false.

## Pull and verify
Install Python 3.10+ and optional rclone; set up remote wildhaven with your own authorized Drive login as described in onboarding. Run from repo root:
```bash
python tools/assets.py check
python tools/assets.py list characters
python tools/assets.py pull characters
python tools/assets.py verify characters
python tools/assets.py list all
python tools/assets.py hash path/to/new/file
python -m unittest discover -s tests -p test_assets.py -v
```
Selectors accept all, category, tag, asset ID or ID@version. A non-default remote is `python tools/assets.py --remote myremote pull characters` or environment WILDHAVEN_RCLONE_REMOTE. Pull is read-only remotely; existing valid cache files are reused, mismatched local files are not overwritten. It downloads to a temporary folder, checks byte length and SHA-256, and publishes only verified bytes using a non-clobber hard link. Use NTFS/ext4 or compatible local storage. On unsupported filesystems download manually, retain working copies and run verify. No rclone installation or OAuth was tested in this session. The browser/Drive connector alternative is fully viable: open the registered file links, download and place files under assets/external/ followed by the registry's local_path; verify. Never paste keys into code or commit rclone config. The current runtime does not load private reference files.

## Cross-system change transaction (not atomic across providers)
1. Authorize scope; fetch latest main, registry and exact remote items. Announce/reserve edits in the issue/PR to avoid conflicts. Make a branch and a separate local working copy, do not edit a registered file in place.
2. Create/edit original asset, produce source and runtime derivatives separately, test/inspect, document import settings, rights and dependencies. Keep old versions. Compute hash and byte count using tools/assets.py hash. Check Drive quota and duplicate filenames. If code-only, skip transfer and document Drive unchanged.
3. Create a new version folder; upload using authorized Drive UI/connector, or rclone copyto with --immutable and explicit unique target path. First verify target does not already exist, use --dry-run for CLI changes; never use sync/move/purge/deletion. After upload, obtain actual file ID/link from Drive and download the exact new file; verify SHA-256 and size from readback against local source. A failed verification blocks merge. Unregistered uploads remain staged/orphaned until reconciled; do not delete them without owner authorization.
4. Add the new immutable row to assets/registry.json; retain prior rows. Pin exact ID@version in dependent code or manifest; update visual atlas/other relevant docs, asset changelog, decision and verification records. Keep previews in GitHub only if small and cleared for the repository. Update Drive index only if links/procedure changed, not by duplicating changing code/docs.
5. Run schema check and unit tests plus relevant game and real-engine tests. Review both systems: expected remote file ID/path/size/SHA, permissions unchanged, no duplicate names, branch diff, build/test evidence, rights and canon. Merge only after owner/reviewer acceptance according to repo rules; no force-push. Record commit hash and Drive item IDs in completion report.
6. Rollback: revert the GitHub change or pin previous verified ID@version. Previous Drive version remains; never destroy assets to roll back. If commit fails after upload, report exact staged file IDs and resume from registry update after reading latest main. If Drive fails before upload, leave GitHub registry untouched for that asset and report blocker.

## Capacity and future migration
Free-first. Keep code/docs small; estimate storage and transfer per asset group. Check account quota (shared with other Google services), and GitHub plan/quota directly before uploads. Separate source, derived cache, builds and archives; download only what is needed. Do not enable paid LFS or upgrade accounts without explicit owner approval. If quota or scale becomes a blocker, propose alternatives: local/NAS with independent backup, additional authorized storage or paid object storage. Migrate via copy → hash verification → new provider mapping/schema → reviewed commit → rollback test; retain previous storage until owner approves retirement. Rclone credentials stay local and can be rotated. For very large projects use a tested engine import workflow, LFS/other version-control infrastructure for runtime binaries only as justified, and independent backups; Drive alone is not a backup strategy.
