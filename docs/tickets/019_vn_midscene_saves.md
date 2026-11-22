# Ticket 019 — saves reopen on the exact line (migration stage 5)

**For:** Opus (linked session)   **Written by:** Claude, 2026-11-22   **Status:** open — after 018

## Goal
A save made mid-scene reopens on the same line, with the same picture, music and Hype (Ren'Py default; Wasu said yes 2026-11-22).

## Read first
Plan section 6 and stage 5 in section 8; `game/autoload/game_state.gd`; the manual-save and restore-point code (tickets 013 and 008 in `docs/tickets/done/`).

## You may change
`game/autoload/game_state.gd`, `game/story/vn_segment.gd`, the save and load UI only where the line must be carried, tests.

## Build
`GameState` save version 3 with the VN line, the upgrade from version 2, manual and restore files carrying it.
Tests: a version 2 save loads; a mid-scene save reloads on its line with its Hype; an edited scene restarts from the top;
the restore-point and manual-save tests still pass.

Playtest for Wasu: Esc → Save mid-scene, quit, Load: same line, same picture and music.

## Rules for every migration ticket
- Read `AGENTS.md` (especially "The shared VN engine"), `CLAUDE.md`, `STATUS.md`, then `docs/vn_migration_plan.md` ("Decided by Wasu" and the sections named above).
- `game/vn_engine/` is a link to the engine repo: never edit engine code from a War Idol ticket. If the engine lacks something, stop and say so in the report.
- Do not change story wording in `game/story/scenes/`. Staging lines change only where the ticket says.
- Player-facing behaviour follows Ren'Py's defaults unless the plan's decisions say otherwise.
- Also read the engine's `E:\Work\AI\_vn-engine\AGENTS.md` and `docs/STATUS.md`. Engine work is the engine side's: change no engine file.
  When done, update this stage's row and any ownership notes in that `docs/STATUS.md` and commit only that file in the engine repo.
- Done needs `powershell -File tools/run_tests.ps1` to say 0 failed (`runner_routes` is flaky: rerun once). Commit; push nothing. Mark this ticket done with the commit hashes and list the playtest in `STATUS.md` under "Waiting on Wasu".
- Report in plain words: what changed, how Wasu sees it in the game, what to playtest.
