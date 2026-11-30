# Ticket 019 — saves reopen on the exact line (migration stage 5)

**For:** Opus (linked session)   **Written by:** Claude, 2026-11-22   **Status:** done 2026-11-30 — War Idol `eef1b04` (branch `feat/019-vn-midscene-saves`); Wasu's playtest is in `STATUS.md`, Waiting on Wasu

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
- Also read the engine's `E:\Work\AI\vn-engine\AGENTS.md` and `docs/STATUS.md`. Engine work is the engine side's: change no engine file.
  When done, update this stage's row and any ownership notes in that `docs/STATUS.md` and commit only that file in the engine repo.
- Done needs `powershell -File tools/run_tests.ps1` to say 0 failed (`runner_routes` is flaky: rerun once). Commit; push nothing. Mark this ticket done with the commit hashes and list the playtest in `STATUS.md` under "Waiting on Wasu".
- Report in plain words: what changed, how Wasu sees it in the game, what to playtest.

## Done (2026-11-30)
- `GameState` bumped to `SAVE_VERSION := 3` with `vn_line` (`VNSave.capture()` Dictionary, or `{}`). `_checked()` upgrades version 1 → 2 → 3 (adding `vn_line = {}`), so old campaign saves, manual slots and restore points still load cleanly. `advance_chapter()`, `start_first_shot()`, `record_first_shot()`, `begin_segment()` (on a new segment), `complete_segment()`, and `jump_to_day()` clear `vn_line`. Both `save_manual()` and `make_restore_point()` carry `vn_line`.
- `game/story/vn_segment.gd`: added `can_capture_line()` / `capture_line()` using `VNSave.capture(player)`, and `_restore_saved_line()` using `VNSave.validate()` / `VNSave.restore()`. When restoring a mid-scene save, the wrapper initializes the player silently before connecting signals, syncs earlier mid-scene `file:*` flags into `GameState` in memory (no duplicate toast) so dossier terms stay underlined, and handles `VNSave.CHAPTER_UPDATED` (edited scene restarts cleanly from the top without double-applying beat 0's stats) and unusable/mismatched saves (falls back to the top).
- `game/main/main.gd` & `game/ui/pause.gd`: `Main.save_manual()` captures `current.capture_line()` when in a non-debug VN on a capturable line; `Main._show_vn()` passes `GameState.vn_line` into `vn.begin()`; the Save page hides its "Saves at the start of this scene or run." note when saving mid-VN on a capturable line (still shows it in minigames or during name entry / uncapturable moments).
- New test `game/tests/midscene_saves_test.tscn` / `.gd`; full suite `powershell -File tools/run_tests.ps1`: 40 test(s), 0 failed (including `restore_points_test`, `manual_saves_test`, `first_shot_campaign`, `menus_test`, `vn_state_round_trip`, `stale_names.ps1`).
- No files touched in `E:\Work\AI\vn-engine` (per Wasu's instruction while an engine ticket wraps up there); the engine `docs/STATUS.md` stage 5 row update is noted in the session report.
