# Ticket 009 — runner: one look per hazard, fair hitboxes, new controls

**For:** Codex (Sol)   **Written by:** Claude, 2026-11-20   **Status:** done 2026-11-20 (built by Claude Opus; waits on Wesley's playtest)

(The design doc's build order calls this "ticket 1".)

## Goal
In the runner, every threat tells the player what to do by how it looks: dodge it, duck it,
or ignore it. The bullet cap is split so there can be lots of harmless fire on screen. Four
fairness bugs from the hazard review are fixed. The controls are the new layout: left click
ducks, the back thumb button or Q snaps, and S brakes.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/game_design.md`, THE RUNNER: CONTROLS, HAZARDS: ONE LOOK PER ACTION, SLOW MOTION
  AND THE SHUTTER, DIFFICULTY: TUNED FOR FEELING
- `game/minigames/runner/`: `hazard.gd`, `drone.gd`, `hazard_emitter.gd`, `blast.gd`,
  `laser.gd`, `fighter.gd`, `battle_pocket.gd`, `lane_spawner.gd`, `route_def.gd`,
  `player_craft.gd`, `run.gd`, `runner_segment.gd`
- the runner tests: `game/tests/runner_*.gd`

## You may change
- `game/minigames/runner/` (scripts, and `routes/*.tres` only for the new lane-weight field)
- `game/tests/runner_*` (update, and add a test for this ticket)
- `STATUS.md`, this ticket

## Do not touch
- Story docs, canon, the outline, `docs/game_design.md`.
- Anything outside `game/minigames/runner/` and its tests.
- The scoring rules, the spawn timing and battles (those are later tickets).
- Never call `change_scene_to_file`.

## Decisions you need
- **Controls (Wesley, 2026-11-20).**
  - A / D strafe, W boost, Space jump, Shift dash, mouse aims, right mouse zooms: as now.
  - **Left mouse, held, ducks.** The front thumb button (`MOUSE_BUTTON_XBUTTON2`) is a second
    duck input. Ducking already stops filming; keep that.
  - **The back thumb button (`MOUSE_BUTTON_XBUTTON1`) snaps; Q is the keyboard backup.** A snap
    triggers on the press, as left click does now.
  - **S brakes** (the vehicle only, what Ctrl and Down do now). Down keeps braking too. Ctrl
    no longer does anything.
  - The slow-time module (S slowing all time) is a later upgrade. Not in this ticket. Keep
    the automatic slow-down while aiming as it is.
- **One look per action (provisional; Wesley left the colours to Claude).** Each look is used
  for nothing else on screen.

  | action | what | look |
  |---|---|---|
  | Dodge (hits the car) | drone YELLOW shot, emitter pellets | hot magenta orb (about `Color(1.0, 0.1, 0.65)`), white core, a dark shadow dot on the road under it |
  | Duck (hits the filmer) | drone CYAN bolt, the road-wide laser, the beam drone's beam, the blast | electric cyan (about `Color(0.2, 0.95, 1.0)`); the bolt becomes a short horizontal bar, not a cylinder pointing at you |
  | Ignore (passes overhead) | drone ORANGE shot | thin pale white-gold streak (about `Color(1.0, 0.93, 0.7)`), no shadow dot |
  | Obstacles | walls, slabs, towers' bodies | dull rust (about `Color(0.45, 0.22, 0.12)`) |
  | Spectacle | battle fighters, explosions | never magenta or cyan. Recolour the cyan fighter team (for example to a pale olive) |

  - A drone's body is the colour of what it fires (the beam drone becomes cyan, not purple).
    The emitter tower's glowing parts are magenta, its body rust.
  - The drone's red-cross warning stays red (the visor's alert colour).
  - Sound: each look gets its own cue later (a whine for duck threats, a whizz for overhead
    shots). Add one `AudioStreamPlayer3D` slot per look with no stream, so the sounds can be
    dropped in later; don't make sounds.
- **The cap is split (provisional, Wesley let Claude retune).** Replace the single cap of 14:
  - car-lethal shots (dodge look) alive at once: **5**;
  - overhead shots (ignore look): **60**, a performance ceiling only;
  - duck threats (bolts, lasers, beams, blasts) alive at once: **1**.
  Put the three numbers in one place (constants or `RouteDef` exports) and count each group
  separately. Cyan bolts are counted (today they aren't counted at all).
- **Fixes from the review.**
  - The emitter tower's collision is a 3 m sphere, which hits a car in the next lane. Make it
    a box about one lane wide (`GameState.lane_width`, 4 m) minus a little, smaller than the
    tower's art.
  - The cyan blast grows to about 5.4 m across, three lanes. Cap its hit size at about one
    lane (radius about 1.8 m at full size); the art may stay a little bigger.
  - A drone shows its 0.6 s red-cross warning and then fires nothing when the cap is full.
    Check the cap before the warning; if full, hold the warning off until there is room.
  - The lane weights are fixed in `lane_spawner.gd` (edge lanes weighted 3, centre 1), so the
    centre lane is always safest. Move them to a `RouteDef` export, `lane_weights`, with today's
    values as the default. Varying them by section comes in a later ticket.

## Steps (commit after each; tests must say 0 failed)
1. **Controls.** Change `player_craft.gd` and `run.gd` to the layout above. Update the
   controls comments at the top of both files.
2. **The split cap.** Three counters, the warning held while full, cyan bolts counted.
3. **Looks.** Recolour and reshape per the table, the shadow dot under dodge shots, the empty
   sound slots. Fighters and explosions off magenta and cyan.
4. **Hitboxes.** The emitter box, the blast's hit size.
5. **Lane weights** as a `RouteDef` export, defaults unchanged.
6. **Test.** Add `game/tests/runner_hazard_rules.gd` (+ `.tscn`): it checks the three caps hold
   over a seeded run, that a car centred in the lane next to an emitter is not hit, and that
   the blast's hit radius stays at or under 1.8 m.

## Running tests
Codex's sandbox can't write `%APPDATA%`. Before running tests:
`New-Item -ItemType Directory -Force "$env:TEMP\godot_appdata"; $env:APPDATA = "$env:TEMP\godot_appdata"`,
then `powershell -File tools/run_tests.ps1`.

## Done when
- [x] In a run, a magenta orb means dodge, cyan means duck, a pale streak can be ignored.
      (Checked in rendered frames of a seeded run; Wesley's playtest still to come.)
- [x] Left click ducks, the back thumb button and Q snap, S brakes.
- [x] There can be lots of overhead fire, but never more than 5 car-lethal shots or 1 duck
      threat at once, and a drone's warning is always followed by a shot.
- [x] An emitter in the next lane never hits the car; a blast takes about one lane.
- [x] `powershell -File tools/run_tests.ps1` says 0 failed (26 tests)
- [x] committed; STATUS.md updated

## Report back
What changed, in plain words. How to check it in a run. Any number you think needs tuning,
and any question you stopped on.
