# Developer handoff
Read README and all docs before editing. Preserve approved premise: former athlete, father collected books, ten years alone underground with long-lasting fermented food, global viral catastrophe, four future encounters (Riven ally; Titan, Mechanist, Sultan adversaries). Distinguish user requirements, proposed canon and implemented features. Names, dates and new lore are proposed and adjustable. Do not equate concept imagery with shipped assets.
- Keep v0.2 archive immutable; no destructive save changes. Add migrations and validate inputs before introducing new schemas.
- Small vertical slices; feature flags for experiments; no untested claims. Record changed files, test evidence, performance hardware and known gaps in docs/VERIFICATION.md.
- Data IDs stable, never localized. Quest state is deterministic, dialogue separated from logic. Avoid bespoke per-NPC code in production. Keep original source/art provenance and license ledger; no real-person likeness for public antagonists without permission.
- Browser prototype remains offline; production client is a separate proposed engine project after an engine spike. Never replace current playable version with a nonfunctional shell.
- Every PR should contain scope, acceptance criteria, actual results, screenshots where rendering changed, regression checks, rollback plan, and updated roadmap. Do not publish public releases or change repository visibility without owner approval.
- Next work: browser runtime smoke tests on desktop + mobile and one polished small biome, before expanding content. 
