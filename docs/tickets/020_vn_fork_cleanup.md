# Ticket 020 — remove War Idol's VN fork (migration stage 6)

**For:** Sonnet (linked session)   **Written by:** Claude, 2026-11-22   **Status:** open — after 019 and Wasu's playtests of 018 and 019

## Goal
Only the shared engine is left: the fork and its stand-ins are gone and the docs say so.

## Read first
Stage 6 in plan section 8.

## You may change
Delete `game/story/vn.gd`, `vn.tscn`, `script_effect.gd` and the stand-ins the engine now covers (`game/ui/history.gd` etc., as the plan lists);
`inline_marks.gd` as the plan says; `tools/stale_names.ps1` (retire the old names); `CLAUDE.md`, `AGENTS.md` (drop "Not migrated yet"), `STATUS.md`.
`docs/style_guide.md`'s engine syntax section: write the change as a proposal in the report for Wasu; do not edit it.

Playtest for Wasu: one full run from Day 1 to Day 3.

## Rules for every migration ticket
- Read `AGENTS.md` (especially "The shared VN engine"), `CLAUDE.md`, `STATUS.md`, then `docs/vn_migration_plan.md` ("Decided by Wasu" and the sections named above).
- `game/vn_engine/` is a link to the engine repo: never edit engine code from a War Idol ticket. If the engine lacks something, stop and say so in the report.
- Do not change story wording in `game/story/scenes/`. Staging lines change only where the ticket says.
- Player-facing behaviour follows Ren'Py's defaults unless the plan's decisions say otherwise.
- Done needs `powershell -File tools/run_tests.ps1` to say 0 failed (`runner_routes` is flaky: rerun once). Commit; push nothing. Mark this ticket done with the commit hashes and list the playtest in `STATUS.md` under "Waiting on Wasu".
- Report in plain words: what changed, how Wasu sees it in the game, what to playtest.
