# Ticket 010 — runner: the rev-up and ROUTE LOCKED

**For:** Codex (Astra)   **Written by:** Claude, 2026-11-20   **Status:** done (built 2026-11-21 by a Claude Sonnet session; playtest owed, see STATUS.md)

(The design doc's build order calls this "ticket 5". It can be built alongside ticket 009;
the two touch different parts of `run.gd`, so build one, commit, then the other.)

## Goal
A run no longer starts at full speed with hazards already coming. The rig cruises and speeds up
over a few seconds while chat scrolls by, the lanes draw in, X's appear on the shoulders and
"ROUTE LOCKED" blinks three times and fades. Then the run starts. In the run, steering into
the edge of the lanes gives a bump and flashes the lock.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/game_design.md`, THE RUNNER: RUN START: REV-UP AND ROUTE LOCKED, CONTROLS; and
  WHAT THE PLAYER SEES, THE AR VISOR LAYER (the visor's look and rules)
- `game/minigames/runner/`: `run.gd`, `run.tscn`, `runner_segment.gd`, `player_craft.gd`,
  `lane_spawner.gd`, `lane_lines.gd`, `route_def.gd`, `routes/*.tres`
- the runner tests: `game/tests/runner_*.gd`

## You may change
- `game/minigames/runner/` (scripts, `run.tscn`, `routes/*.tres`, new files for the overlay)
- `game/tests/runner_*` (update, and add a test for this ticket)
- `STATUS.md`, this ticket

## Do not touch
- Story docs, canon, the outline, `docs/game_design.md`, scene text.
- The hub and map screen (the X'd-out routes there wait for the hub work).
- Hazard looks, caps and controls (ticket 009).
- Never call `change_scene_to_file`.

## Decisions you need
- **The rev-up (Wesley, 2026-11-20).** Each run starts with the rig cruising, then speeding up
  to full speed. Starting value: **8 s** on a route's first run, **4 s** on a restart (R) of
  the same route in the same segment. Put both in `RouteDef`.
  - The run timer does not run during it, and nothing hostile spawns. Background scenery may.
  - Speed eases from about 40% of base speed up to base speed.
  - Steering works; the player can't boost, dash, snap or take damage yet.
  - A debug `start_t` above 0 skips the rev-up.
- **Chat during the rev-up.** Chat and super chat lines scroll as text, and double as a
  briefing for the route and the controls. Amounts never show in the run; they are only on the
  phone. Each `RouteDef` gets a `rev_up_lines` array of strings; write placeholder lines
  for the three routes (mark them `# placeholder`), including one that teaches the new
  buttons, for example "chip pls dont click to shoot, its the thumb button or Q". Story text is
  Wesley's; keep these clearly placeholders.
- **ROUTE LOCKED (Wesley, 2026-11-20).** In the AR visor's look: dark military sci-fi, close to
  Alien, not neon cyberpunk. One main colour (phosphor green, about `Color(0.45, 1.0, 0.55)`),
  blocky terminal-style type. It must never cover the lanes or the aim spots.
  - Over the rev-up: the lane lines draw in from the rig forward; small X's appear on the ground
    on points of a grid on both shoulders (outside the five lanes); a floating holographic
    "ROUTE LOCKED" stays with the rig, blinks three times and fades, all before the run starts.
  - The colour is a parameter, so the LETHE setpiece can use the alert colour later.
  - In a run, steering into the outer edge of lane 0 or lane 4 gives a bump (a small shove
    back and a short camera shake), a thunk sound slot (no sound file yet) and a brief flash of
    the X's and the lock text near that edge. At most once every 0.5 s.
- Open, don't decide: whether the lock is real or only the visor's text. Build it as the
  visor's overlay; nothing in the code should depend on the answer.

## Steps (commit after each; tests must say 0 failed)
1. **The pre-run phase.** A rev-up state in `run.gd` before the timer starts: timer held,
   spawner held, speed easing in, restricted inputs, `start_t` skip, the shorter restart.
2. **Chat lines.** `rev_up_lines` in `RouteDef`, placeholder lines, shown as scrolling text in a
   corner away from the lanes.
3. **ROUTE LOCKED.** Lane draw-in, the shoulder X grid, the floating text blinking three times.
4. **The edge bump** in a run.
5. **Test.** Add `game/tests/runner_rev_up.gd` (+ `.tscn`): over a seeded run, nothing hostile
   exists and the timer hasn't moved until the rev-up ends; the run then starts; a restart uses
   the shorter rev-up; `start_t` > 0 skips it.

## Running tests
Codex's sandbox can't write `%APPDATA%`. Before running tests:
`New-Item -ItemType Directory -Force "$env:TEMP\godot_appdata"; $env:APPDATA = "$env:TEMP\godot_appdata"`,
then `powershell -File tools/run_tests.ps1`.

## Done when
- [x] A run starts with the rig speeding up, chat scrolling, lanes drawing in, X's on the
      shoulders and ROUTE LOCKED blinking three times; then hazards begin.
- [x] A restart has a shorter rev-up; the timer only runs after it.
- [x] Steering into the edge bumps the rig and flashes the lock.
- [x] Nothing from the overlay covers the lanes or the aim spots.
- [x] `powershell -File tools/run_tests.ps1` says 0 failed
- [x] committed; STATUS.md updated

## Report back
What changed, in plain words. How to see it in a run. Any question you stopped on.
