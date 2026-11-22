# Ticket 017 — the engine VN as a War Idol segment, side by side (migration stage 3)

**For:** Opus (linked session)   **Written by:** Claude, 2026-11-22   **Status:** done 2026-11-22 — War Idol `0761cf6`, engine docs `8344781` (built on engine `2e2bdb4`); Wasu's F9 playtest is in `STATUS.md`, Waiting on Wasu

## Goal
War Idol can play any scene through the shared engine from the debug panel (F9), with all of War Idol's own
features working, while the calendar still uses the old fork.

## Read first
Plan sections 3b, 4, 5, 7 and stage 3 in section 8.

## You may change
New `game/autoload/vn_game.gd` (the `Game` autoload, bridging to `GameState`), `game/story/vn_config.tres`,
`game/story/vn_segment.tscn` / `.gd`, `game/project.godot` (autoload and the engine's config setting),
`game/ui/debug.gd` and Main's `debug_*` (one F9 entry), new tests in `game/tests/`, `CLAUDE.md` (the map).

## Build (as stage 3 describes)
The bridge (stats, flags, name in and out), `@ file`, dossier links, glitch, phone, first shot, quick menu, History feed,
Skip on the read-line store. Engine debug keys set to Shift+F1/F2/F3; H hides the text box; quote marks kept.
Tests: the parity test over every scene (both players parse the same lines), each scene played to the end through the
wrapper, the state round trip (a `+ hype` and an `@ file` reach `GameState` after the segment, not before).

Playtest for Wasu: F9, play the five Day 1 scenes; check text, pictures, sound, the phone, name entry.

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
- `game/autoload/vn_game.gd` (`Game`), `game/story/vn_config.tres`, `game/story/vn_segment.tscn/.gd`,
  `Main.debug_vn` + the F9 row in `game/ui/debug.gd`; tests `vn_engine_parity`, `vn_segment_test`,
  `vn_state_round_trip` (fixture `tests/vn_state_scene.txt`), `vn_engine_from_main`. 39 tests, 0 failed.
- Engine 005 landed while this ran, so the buses are named in the config (`music_bus` / `sfx_bus` /
  `ui_bus`) and the quick menu gained Auto (`auto_forward`), as the engine's STATUS asked.
- The result's `vn_state` is written back by `VN_GAME.write_back(state)`; ticket 018 routes it through
  `GameState.complete_segment`. The wrapper's `{}` mode already walks the Day 1 chapters as the fork does
  (saves between files, first shot, phone), tested in `vn_segment_test`.
- Also touched, docs only: `AGENTS.md` ("Not migrated yet" was no longer true).
- Engine side, not blocking: the backlog records a merged narration block whole when it starts (the fork
  did it line by line); noted in the engine's `docs/STATUS.md`.
