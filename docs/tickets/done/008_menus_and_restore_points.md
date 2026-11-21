# Ticket 008 — title screen, in-game menu, settings, history, skip, restore points

**For:** Claude Code   **Written by:** Claude, 2026-11-20   **Status:** built 2026-11-20, waiting on Wasu's playtest

(Handed over as "ticket 003"; saved as 008 because `003_runner_spawn_sim.md` already has that number.)

## Goal
The game has the basic menus every VN has, laid out like Ren'Py's default menus (a plain
placeholder look until the UI gets its real design): a title screen, an in-game menu, settings
with working volume sliders, a history (backlog) of past lines, skipping of already-read lines,
and three rotating autosave "restore points" so players can backtrack.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/main_spec.md` §3 (saving) and §5 (control flow)
- `docs/chaac_run_spec.md` §11 (title menu): use its menu items and the `--skip-title` flag;
  its green visor look is the later target, not needed now
- `docs/game_design.md`, "SAVING, SETTINGS AND ACCESSIBILITY"
- `game/main/main.gd`, `game/main/transition.gd`, `game/ui/pause.gd`, `game/story/vn.gd`,
  `game/autoload/game_state.gd`

## You may change
- `game/main/`, `game/ui/`, `game/autoload/game_state.gd`, `game/story/vn.gd`
- a new `game/title/` folder
- a new `game/default_bus_layout.tres` (audio buses), and the audio-player code in
  `game/minigames/` only to route sounds onto the right bus
- `game/calendar/calendar.gd` and `calendar_data.gd`, only for restore points (step 7)
- `game/tests/` (new tests, and `first_shot_campaign` for `--skip-title`)
- `STATUS.md`, this ticket

## Do not touch
- Story docs, canon, the outline, and the scene text in `game/story/scenes/`.
- `@ input_name` stays where it is. Name entry on New Game is a later ticket.
- Never call `change_scene_to_file`. The title screen is shown by Main, like the hub.

## Decisions you need
- **Saving stays segment-based.** No Ren'Py-style save-on-any-line for now. ("No manual save
  slots" was Claude's recommendation, written in as Wasu's decision by mistake; Wasu opened manual
  saves on 2026-11-21, ticket 013.) The one live campaign save works as it does today (written when a
  segment starts and when it ends).
- **Plus three rotating autosaves ("restore points") at major moments,** so players who regret a
  choice can backtrack. The details come from Wasu's answers below.
- **Layout reference:** Ren'Py's default menus. The title has a column of buttons on the left
  and art on the right (a placeholder for now). The in-game menu has a left column of items
  with the content on the right and Return at the bottom.
- Skipping read lines is a must-have: missing a debt wall replays a five-day cycle.

## Steps (commit after each; tests must say 0 failed)
1. **Audio buses.** Add Master → Music and SFX. Route VN `@ music` and the Tunnel's music onto
   Music, and every other sound onto SFX.
2. **Settings file.** Save master/music/SFX volume, fullscreen and text speed to
   `user://settings.cfg` (ConfigFile), separate from the campaign. Load and apply it at launch.
   Text speed scales the VN typewriter.
3. **Title screen.** Main boots to it: Continue (only when a save exists), New Game (confirm if
   a save exists, then start as today), Load (the restore points, from step 7; leave it greyed
   out until then), Settings, Quit. Add a `--skip-title` flag for tests and quick iteration.
4. **In-game menu** (replaces the pause menu; Esc opens it, and the game stays paused while it
   is open): History, Settings, Files, Main Menu, Quit, and Return at the bottom. Main Menu and
   Quit ask for confirmation and warn that the current scene or run restarts from its start.
5. **History (backlog).** The VN records each shown line (speaker and text) since launch. History
   shows them in a scrolling list; the mouse wheel up during a scene opens it too.
6. **Skip read lines.** Remember every line ever shown in `user://read_lines.save`, shared across
   all saves, keyed by the scene file plus the line's text so edits don't break it. A Skip toggle
   (and holding Ctrl) fast-forwards through read lines only, and stops at choices and at the
   first unread line. Minigames are never skipped.
7. **Restore points.** Ask Wasu the questions below first, then build to his answers. Then
   enable Load on the title screen.

## Questions for Wasu (ask before step 7, one at a time, in plain words)
Start by explaining the key point: saves can only be made *between* segments, so a restore point
"before a big choice" means before the scene that contains it. Restoring replays that scene from
its first line, with Skip making the read part quick.
1. Which moments should leave a restore point? Options: every 5-day checkpoint (the calendar
   already marks one, `CHECKPOINT_EVERY`); before scenes the calendar marks as big choices; before
   each debt wall; before the finale. Any mix.
2. Is three enough, with the oldest replaced each time?
3. What should Load show for each one: day, time of day, the name of the scene that's next,
   real-world date?
4. Restoring throws away everything after that point. Should it say so and ask to confirm?

### Wasu's answers
(recorded before step 7 is built)
1. All four (2026-11-20): every 5-day checkpoint, before big-choice scenes, before each debt
   wall, and before the finale. The calendar has no marks yet for big choices, debt walls or the
   finale: step 7 adds an optional per-segment mark in `calendar_data.gd` and the code that makes a
   restore point when it sees one; only the 5-day checkpoint fires until scenes are marked.
2. Three by default. Settings gets a choice of 1 to 6 (Wasu: down to 1 for less clutter). Lowering it
   keeps the newest.
3. Each entry shows: location, day, time slot, days to the next debt wall and the debt left, plus
   the real-world save date and time small in the corner. Fields with no data yet (no location or
   debt walls in the calendar so far) are left off, not shown as blanks. Location for now is the
   next segment's place or title from the calendar. The ticking debt (usury) idea goes to
   `docs/story_inbox.md`, not this ticket: the Load screen shows the debt as it stood at that save.
   Wasu (2026-11-20): "build what needs to be built", so step 7 also adds the data the entries
   need where it is missing (a place per segment, debt-wall days, the big-choice/wall/finale
   marks), as optional fields in `calendar_data.gd`, with no story placement invented: entries
   leave a field off until the calendar fills it in. A loading animation is welcome later (art to
   come); restoring is quick, so it is not part of this step.
4. Yes: "Go back to Day N? Your current progress will be lost." with Load / Cancel. Loading keeps the other restore points (they are autosaves; Wasu, 2026-11-21: "I dont think they should be deleted").

## Done when
- [ ] Launch shows the title; Continue resumes; New Game starts fresh.
- [ ] Esc in the hub, a scene or a minigame opens the in-game menu and pauses the game.
- [ ] The volume sliders work separately for music and effects, and settings survive a relaunch.
- [ ] History shows earlier lines; Skip passes read lines and stops at new ones and at choices.
- [ ] Restore points are made as Wasu decided, and Load restores one.
- [x] `powershell -File tools/run_tests.ps1` says 0 failed
- [x] committed; STATUS.md updated

## Report back
What changed, in plain words, and how to try each piece in the game. Any question you stopped on.
