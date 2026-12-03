# Historical records — not active games
The canonical project is [main / production/chapter1-godot](../production/chapter1-godot/). Historic files stay at their original paths because old reports and tests link to them; they are read-only references, not alternative development targets. Git history is the archive of versions. No new version branches or duplicate projects should become permanent workspaces.

| Record | Preserved location |
|---|---|
| v0.2 browser | [immutable HTML](Wildhaven_Frontier_Rising_v02.html) |
| v0.3 browser | [original snapshot](https://github.com/salbatro-p/All-Micro-Details-World/tree/3d883a23dfd19da2d12ade6b8b0358d0f3f78832/game) |
| Chapter I JS spikes | [snapshot](https://github.com/salbatro-p/All-Micro-Details-World/tree/3d883a23dfd19da2d12ade6b8b0358d0f3f78832/chapter1) |
| Early alternative native foundation | [snapshot](https://github.com/salbatro-p/All-Micro-Details-World/tree/021561e23c9d1db9ad29c5964ccc5d43aaf69cc6/production); unique five commits preserved through merge ancestry, not copied into active runtime |
| Prior Godot production | [verified-source history](https://github.com/salbatro-p/All-Micro-Details-World/tree/2f64838669c283846f09f9520db965c7a8990abc/production/chapter1-godot) |
| Player Pass source review | [snapshot](https://github.com/salbatro-p/All-Micro-Details-World/commit/0e0d2a84aa9a4b5df6c609cdc463536d2574cbc3) |

Branches retained as historical pointers because current connector supports create/update but not deleting branch refs. Do not develop on them. Once independently verified that their commits are ancestors of main, owner may remove obsolete refs through GitHub branch management; no history rewrite or deletion of unique content. Pilot scenes and their launchers within the Godot project are developer fixtures, not release channels. Rollback is a normal Git revert after reviewing changes, or checkout a historical SHA separately for comparison (never force-reset shared main). No local saves or Drive files removed.
