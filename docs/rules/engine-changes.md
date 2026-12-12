<!-- task rules | updated 2026-12-11 | source: E:\Work\AI\ai-optimization\rules\tasks\engine-changes.md | copied by sync-rules.ps1: edit the master, not this copy -->
# Changing engine code (or game code that calls the engine)
- Keep the engine general: no game-specific story, characters, UI skin or hacks. Behaviour goes in the engine; the look stays in the game.
- Game code never reads engine fields starting with `_`; ask for a public function.
- Engine changes are committed in the engine repo and logged in its `CHANGELOG.md`, never in a game repo.
- The engine's own tests live in the Apocalypse Years repo, in `vn-engine\tests\`.
- A change reaches every linked game: run every linked game's tests after one. Keep script, staging and save formats backward-compatible.
- New behaviour is off by default, so every game plays exactly as before.
- Player-facing VN behaviour follows Ren'Py's defaults unless I say otherwise.
