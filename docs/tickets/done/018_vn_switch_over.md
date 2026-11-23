# Ticket 018 — switch War Idol onto the engine VN (migration stage 4)

**For:** Sonnet (linked session)   **Written by:** Claude, 2026-11-22   **Status:** done 2026-11-22 — War Idol `3ede77b`; Wasu's playtest is in `STATUS.md`, Waiting on Wasu

## Goal
The game itself plays every scene through the engine; the fork is no longer used.

## Read first
Plan section 7 and stage 4 in section 8.

## You may change
`game/main/` (`_show_vn`), the Day 1 opening and first shot wiring, `game/tests/dossier_test*` and `menus_test*`,
the `tremble` → `quake` rename in `game/story/scenes/00_prologue.txt` (lines 36, 51, 70, 73) and `01_intro.txt`
(lines 55, 110): staging lines only, approved by Wasu 2026-11-22.

## Build
Main builds the wrapper from 017 instead of the fork. Replace any stand-in 017 left for engine ticket 005 (TODOs naming 005: auto-forward, state checks) with 005's public API. Mouse wheel up goes back a line (History on its button).

Playtest for Wasu: New Game through Day 2's scene: History, Skip (Ctrl), going back a line and over a choice,
clicking a dossier term, the phone receipt, Esc menu, Main Menu then Continue.

## Rules for every migration ticket
- Read `AGENTS.md` (especially "The shared VN engine"), `CLAUDE.md`, `STATUS.md`, then `docs/vn_migration_plan.md` ("Decided by Wasu" and the sections named above).
- `game/vn_engine/` is a link to the engine repo: never edit engine code from a War Idol ticket. If the engine lacks something, stop and say so in the report.
- Do not change story wording in `game/story/scenes/`. Staging lines change only where the ticket says.
- Player-facing behaviour follows Ren'Py's defaults unless the plan's decisions say otherwise.
- Also read the engine's `E:\Work\AI\_vn-engine\AGENTS.md` and `docs/STATUS.md`. Engine work is the engine side's: change no engine file.
  When done, update this stage's row and any ownership notes in that `docs/STATUS.md` and commit only that file in the engine repo.
- Done needs `powershell -File tools/run_tests.ps1` to say 0 failed (`runner_routes` is flaky: rerun once). Commit; push nothing. Mark this ticket done with the commit hashes and list the playtest in `STATUS.md` under "Waiting on Wasu".
- Report in plain words: what changed, how Wasu sees it in the game, what to playtest.

## Done (2026-11-22)
- `Main._show_vn` builds `story/vn_segment.tscn`; the finished result's `vn_state` is written back to `GameState` (`VN_GAME.write_back`) just before the one save. The Day 1 opening (`begin({})`) and the first shot already ran through the wrapper from 017. The fork's files are still on disk, unused (ticket 020 deletes them).
- 017's stand-ins for engine 005 were already replaced by the public API in 017 itself (nothing in `vn_segment.gd` reads a `_` field or names 005 as a TODO). Mouse wheel up going back a line is the engine's own; the old History-on-wheel handler lived only in the fork.
- `tremble` -> `quake` in `00_prologue.txt` (lines 36, 51, 70, 73) and `01_intro.txt` (55, 110); also the three `#` comment lines that name it (00 lines 29 and 32, 01 line 54), so the notes stay true. No story wording touched.
- Tests moved off the fork's private variables: `dossier_test`, `menus_test` (buses, text speed, History, wheel, Skip), `first_shot_campaign` (drives the wrapper frame by frame). 39 tests, 0 failed. (A first run showed tunnel script errors on `persistent_file`: the engine side was mid-edit on its config; a rerun was clean.)
