# War Idol — process details

Moved here from `AGENTS.md` (2026-11-23) to keep that file under its line cap. Read before ticket work.

## How a feature moves
idea → decision (log) → written into its home doc → spec in `docs/` → ticket → built in `game/`
→ tests say 0 failed → Wasu signs off (see Verification in `AGENTS.md`) → done.

The runner and stealth are playtested through game jams. Jam feedback goes into
`docs/punchlist.md`, not straight into code.

## Tickets (Claude → builders)
One file per job in `docs/tickets/`, from `docs/tickets/TEMPLATE.md`. A ticket carries everything
the builder needs, including any decision from the log, because builders cannot see the log.
Tickets stay tracked in git; commit messages cite them. Once Claude has checked a ticket's work and
marked it done, `git mv` it into `docs/tickets/done/`; any playtest still owed is listed in `STATUS.md`.

Builders:
- do only what the ticket says and touch only the files it lists;
- never edit `docs/io_story_bible.md`, `docs/canon/`, `docs/outline.md`, `docs/style_guide.md`
  or the scene text in `game/story/scenes/` unless the ticket is a script conversion;
- run `powershell -File tools/run_tests.ps1` and report the result.
When the builder finishes, Opus checks the diff, runs the tests, and fixes or returns the work
before it counts as done.

## Engine migration (ticket 018, 2026-11-22)
The calendar and Main play every scene through the engine, in `game/story/vn_segment.tscn` (War
Idol's wrapper: dossier terms, `@ file`, phone, quick menu, first shot as hooks from `game/`). The old
fork (`game/story/vn.gd`, `vn.tscn`) is no longer used and is deleted by ticket 020 (after 019).
The migration's settled answers are in `docs/vn_migration_plan.md`, "Decided by Wasu".
