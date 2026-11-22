# Ticket 013 — manual save slots

**For:** Claude Code (linked Sonnet session)   **Written by:** Claude, 2026-11-21   **Status:** built, awaiting review

## Goal
The player can save by hand into a few slots and load any of them, next to the restore points
(autosaves) from ticket 008. Useful for players and for debugging (save before a runner job,
replay it; keep a Day 10 save to test from).

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/tickets/done/008_menus_and_restore_points.md` (step 7 and "Wasu's answers")
- `game/autoload/game_state.gd` (the restore-point section), `game/ui/load_page.gd`,
  `game/ui/pause.gd`, `game/title/title.gd`, `game/main/main.gd`, `game/ui/menu_frame.gd`,
  `game/ui/confirm.gd`, `game/tests/restore_points_test.gd`

## You may change
- `game/autoload/game_state.gd`, `game/ui/`, `game/title/`, `game/main/`, `game/tests/`
- this ticket

## Do not touch
- Story docs, canon, the outline, scene text, `game/minigames/` (another session is editing the
  runner), `game/calendar/`. Never call `change_scene_to_file`.

## Decisions you need
- **Saves are segment-based (ticket 008).** The live campaign save is written when a segment
  starts and ends. A manual save writes a copy of that save, so a save made mid-scene or mid-run
  holds the start of that scene or run. Saving on the exact line waits for the VN engine port.
- **Six manual slots.** Separate from the restore points: they never rotate and are never deleted
  by the restore-point count setting. The player overwrites a slot by choosing it (confirm:
  "Overwrite this save?").
- **Same entry look as the restore points:** location, day, time slot, days to the debt wall and
  debt left (fields with no data left off), real date and time small in the corner.
- **Loading confirms** with the same text as restore points: "Go back to Day N? Your current
  progress will be lost." Loading never deletes other saves or restore points.
- Address the director as "Wasu" in anything you write, never another name.

## Steps (commit after each; tests must say 0 failed)
1. **Save files.** In GameState: write/read/list six manual slots beside the restore points
   (temp file + rename, the same metadata, a "manual" kind). Reuse the restore-point code rather
   than copying it; test runs use the scratch path, never the real `user://`.
2. **Save page.** A Save item in the in-game menu (not on the title). It lists the six slots
   (empty ones say "Empty slot"); choosing one saves there (confirm if it is not empty). When a
   segment is in play, the page says "Saves at the start of this scene or run." Not available
   while the transition is busy.
3. **Load page.** Two sections, "Saves" (manual, by slot) and "Autosaves" (restore points, newest
   first), on the title and in the in-game menu. Loading works as it does for restore points.
4. **Tests.** Extend `restore_points_test` or add `manual_saves_test`: save, overwrite confirm,
   load, slots untouched by the restore-point count, mid-segment save holds the segment start.

## Done when
- [x] Esc → Save writes a slot; Load on the title and in the menu lists saves and autosaves
- [x] `powershell -File tools/run_tests.ps1` says 0 failed (the runner tests may fail from the
      other session's uncommitted work: say so, don't fix them)
- [x] committed (pathspec commits only; never commit `game/minigames/` or `docs/outline.md`)

## Report back
What changed, in plain words. How Wasu tries it in the game. Any question you stopped on.
