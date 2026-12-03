# Clear controls and optional exploration hints
WILDHAVEN keeps its third-person camera. The input reference is [Mojang's control guide](https://www.minecraft.net/en-us/article/minecraft-controls), specifically movement/look and the distinction between left-click work and right-click use. The existing keyboard shortcuts and Xbox actions are retained. The new mouse actions use existing range, visibility, build costs, and collision rules.

The title and pause screens have a two-column Controls reference; F1 opens it in live play. The interaction prompt distinguishes aimed gathering, proximity use, and a missing tool. Pause > Exploration hints hides automatic objective text and bearings; it does not change the rules of gathering, crafting, building, or exploration, or remove explicit chart pins or interaction and safety feedback. This is a local display preference, not a save-schema change.

Developer verification: use the normal main scene with `--script res://tests/clear_controls_test.gd -- --qa-fresh --qa-campaign`. It injects genuine key and mouse events into the running campaign. It does not measure novice comprehension or change the later technology and gateway prerequisites.

## Direction approved by the owner
Minecraft-like freedom between God of War-like authored story beats is a design target, not a comparison of current quality. Let players choose routes, resources and builds without following a quest list. Offer direction; do not gate free play on a suggested objective. The authored opening and future story revelations have an intentional order, but cannot be used as excuses to lock ordinary play. Keep genuine material, capability and world prerequisites (e.g., tools or the sealed gate). This change does not add story scenes.

## Results on Godot 4.7.2 for Windows
- **14/14** native campaign input checks and **16/16** with real OpenGL rendering on Quadro P1000. See [Controls menu](evidence/clear-controls-reference.jpg) and [aimed gather prompt with suggestions hidden](evidence/clear-controls-gather.jpg).
- **231/231** separate regressions: 28 Fieldcraft, 139 Chapter, 16 Stone Relay and 48 Relay Chart.
- Windows PCK cold boot passed; 405,676 bytes, SHA-256 `28b777938577a4ce2f121fb4665f1bdcce50b34dc0c08781886f99c9568158e9`.
- No new production assets, no Drive changes, no release gate promoted. No Android or human usability test. Rollback: revert this commit or restore the five runtime scripts from the previous build; no expedition-save rollback needed.
