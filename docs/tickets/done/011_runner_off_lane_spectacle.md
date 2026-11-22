# Ticket 011 — runner: off-lane spectacle

**For:** a Claude session (Sonnet)   **Written by:** Claude, 2026-11-21   **Status:** done (built 2026-11-21; waiting on the director's playtest)

(The design doc's build order calls this "ticket 2". It builds on tickets 009 and 010.)

## Goal
The fights off the road pay off where the player can see them. Fighters kill each other while
the fight is still ahead of the rig and in frame, not after it has passed. Lulls carry more
spectacle and busy stretches less. Shoulder sweeps, lasers that can't hit the player, burn
down the sides of the road, making explosions to film. The fighters look like the game's
drones instead of cubes. An edge-of-screen cue tells the player when a big kill is about to
happen off screen.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/game_design.md`, THE RUNNER: WHAT A GOOD RUN FEELS LIKE, HAZARDS: ONE LOOK PER ACTION,
  OFF THE LANES, THE OFF-SCREEN CUE; WHAT THE PLAYER SEES, THE AR VISOR LAYER
- `game/minigames/runner/`: `lane_spawner.gd`, `battle_pocket.gd`, `fighter.gd`, `tracer.gd`,
  `explosion.gd`, `laser.gd`, `drone.gd` (the model and the tint), `hazard.gd` (the `LOOK_*`
  constants and cap groups), `route_def.gd`, `routes/*.tres`, `run.gd`, `run.tscn`,
  `route_lock.gd` and the rev-up (ticket 010)
- the runner tests, especially `game/tests/runner_sim_harness.gd` and `runner_spawn_sim.gd`

## You may change
- `game/minigames/runner/` (scripts, `run.tscn`, `routes/*.tres`, new files)
- `game/tests/runner_*` (update and add tests)
- `STATUS.md`, this ticket

## Do not touch
- Story docs, canon, the outline, `docs/game_design.md`, scene text.
- The hazard looks, the caps and the controls (ticket 009), except to read their constants.
- Scoring and payouts (filming the same type twice is a later ticket).
- Anything that hits the player. Sweeps that clear lanes are ticket 3 (route sections).
- Never call `change_scene_to_file`.

## Decisions you need
- **Nothing off the lanes can hit the player.** Everything in this ticket is spectacle.
  Spectacle never uses the dodge (magenta) or duck (cyan) look.
- **Kills land in frame (provisional numbers).**
  - Problem: fighters fire every 0.7 s with 5 HP, so the kill comes about 4 s after a
    cluster spawns 100–150 m ahead. By then the rig has reached or passed it, and the kill
    is out of frame.
  - Goal: a kill lands while the pocket is **25–45° off the road ahead**. The camera's
    horizontal half-angle is about 55° (vertical FOV 78° at 16:9), so that is inside the
    frame with margin. It must hold at base speed (26) and boost speed (44).
  - Approach (yours to choose, but this is the suggestion): let the fight run as now, but
    hold the deciding hit until the pocket is inside that angle band, then let it land.
    That way the kill time follows the rig's distance and doesn't depend on speed. A pocket
    the rig passes before the band (a very short run, a dash) still dies, so nothing just
    hangs.
- **Battles follow the route's intensity (proposed, Wasu agreed that lulls get more).**
  Scale the time between battles by intensity, so low intensity means more battles. For
  example, `battle_interval * lerp(0.6, 1.6, intensity)`; put the two ends in `RouteDef`.
  The rule that only one cluster runs at a time stays.
- **The fighters become drones.** Use the drone model (`droneEdited20.glb`), tinted by team
  colour: pale olive and orange as now, never magenta or cyan. They hover at about the same
  height and keep their tracers. Keep `Fighter`'s logic, scoring fields and groups; only the
  look changes. They never fly over the lanes.
- **Shoulder sweeps (Wasu, 2026-11-20). This ticket builds the first stage only, the safe
  show.**
  - A powerful beam sweeps down one shoulder, travelling along the road towards the rig like
    the road-wide laser does. It covers from just outside the lanes, about 12 m from the
    centre (the lanes end at about ±10 m), out past the battle pockets (about 80 m). It
    can't hit the player or the car. It destroys every fighter it touches, and each one
    explodes normally (filmable, a tier-4 kill).
  - Warning: about 2 s before, a visor alert marker at that side's screen edge (the alert
    colour, red), plus a sound slot with no file (`AudioStreamPlayer`, as ticket 009 did).
    The beam itself has its own spectacle look: a white-hot core with an amber halo
    (provisional). It must be clearly bigger and brighter than the duck laser.
  - Frequency: about one per 20–30 s, more likely in lulls. Put it in `RouteDef`, with 0
    turning sweeps off. Supply road gets them; the others too, unless a route's tone says
    otherwise.
  - Later stages (a lit lane swept, a cleared lane becoming a corridor) are ticket 3. Build
    the sweep so a later ticket can point it at a lane.
- **The off-screen cue (proposed in the design doc; build the base version).**
  - A ring with an arrow at the screen edge, pointing towards an event about to pay most
    that is off screen. It only appears for a fighter whose kill is coming (its HP ≤ 2, or
    its held deciding hit is waiting for the band) and for tier-4 events. It's not for
    ordinary subjects.
  - It blinks faster as the kill nears, with a sound slot (no file). It's in the visor's main
    colour (phosphor green, the same as ROUTE LOCKED) and fades when the event comes on
    screen or ends.
  - It sits on the left or right edge and never covers the lanes (the lower middle of the
    screen) or the viewfinder's spot. At most two at once.
  - The upgrade (more events, everything off screen) is a later ticket. Leave a single flag
    for it.

## Steps (commit after each; tests must say 0 failed)
1. **Kills in frame.** The held deciding hit (or your approach), measured in the sim.
2. **Battles by intensity.** The interval scaling and its two `RouteDef` values.
3. **Drone fighters.** The model swap and team tint.
4. **Shoulder sweeps.** The beam, its warning, the frequency setting, and fighters burning
   with explosions.
5. **The off-screen cue.**
6. **Tests.** Add `game/tests/runner_spectacle.gd` (+ `.tscn`), using the sim harness, over
   seeded runs on all three routes:
   - at least 80% of kills land 25–45° off axis, at base and at boost speed;
   - battles start more often in the low-intensity stretches than in the high ones;
   - a sweep never touches the player's hitbox or anything in the lanes, and does destroy
     the fighters in its path;
   - at most two cues show at once, and none overlaps the lane area on screen.
   Update `runner_spawn_sim` where its battle checks assumed the old fixed interval.

## Done when
- [x] Watching a side fight from the road, the kill happens ahead of the rig, in frame.
- [x] Lulls have more going on off the road than busy stretches.
- [x] A shoulder sweep is announced, burns down the side without touching the rig, and leaves
      explosions to film.
- [x] The fighters look like drones, not cubes.
- [x] A big kill off screen gets an edge cue that blinks faster before it lands.
- [x] `powershell -File tools/run_tests.ps1` says 0 failed
- [x] committed; STATUS.md updated

## Report back
What changed, in plain words. How to see each piece in a run (which route and roughly when).
Any number you think needs tuning in Wasu's playtest, and any question you stopped on.
