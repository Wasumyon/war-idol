# Ticket 004 — runner stage tier, pacing curve and F7 launcher

**For:** GPT (Sol)   **Written by:** Claude, 2026-11-19   **Status:** reviewed by Claude 2026-11-19 (22 tests, 0 failed); awaiting Wesley playtest (F7)

## Goal
Each runner stage file gets its tier (easy / medium / hard), its follower and pay bonus, and
an intensity curve that shapes its hazards over the run, calm stretches included. Tests prove
the three stages differ the way their tiers say, and that the design's route rules hold. An F7
debug entry starts any stage with a chosen seed and start time. **This ticket changes play.**

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `docs/runner_routes_spec.md` §2, §4, §6a, §7 tests 4 and 6 (the rest is other tickets)
- `docs/game_design.md`, THE RUNNER: "What a good run feels like", "Building the routes",
  "Difficulty: tuned for feeling"
- `game/minigames/runner/`: `route_def.gd`, `routes/*.tres`, `run.gd`, `runner_segment.gd`,
  `lane_spawner.gd`, `drone.gd` (`_fire`, the ORANGE shot), `hazard.gd`, `player_craft.gd`
  (its `Hitbox` / `StreamHit` and jump), `run.tscn` (the player's hitbox shapes)
- `game/tests/runner_sim_harness.gd`, `runner_spawn_sim.gd`, `runner_routes.gd`
- `game/ui/debug.gd` and `debug_tunnel()` in `game/main/main.gd` (the pattern to copy)
- `game/calendar/calendar_data.gd` (the runner offers' `route` and `zone` args; read only)

## You may change
- `game/minigames/runner/route_def.gd`, `routes/*.tres`, `run.gd`, `runner_segment.gd`,
  `lane_spawner.gd`
- `game/tests/runner_sim_harness.gd`, `runner_spawn_sim.gd`, `runner_routes.gd`
- new: `game/tests/runner_rules.gd` + `runner_rules.tscn`
- `game/ui/debug.gd`: one F7 hotkey and its panel row
- `game/main/main.gd`: one new `debug_runner(zone, seed, start_t)` function, nothing else
- `docs/tickets/done/004_runner_stage_pacing.md`: the Status line

## Do not touch
- `calendar_data.gd`, `GameState`, story docs, canon, scene text, `sandbox/`, art, the other
  runner scripts (`drone.gd`, `hazard.gd`, `player_craft.gd`, `battle_pocket.gd` …: read only).
- No difficulty slider, no shared difficulty table, no Story/Challenge mode (spec §2: later).
- No bend (ticket 005). Do not change battle logic, drone shots or the `spawn_log` format.

## Decisions you need
- **New `RouteDef` fields** (an "Tier" group and a "Pacing" group): `tier: String`
  (`easy`/`medium`/`hard`/`premium`), `follower_mult := 1.0`, `money_mult := 1.0`,
  `intensity: Curve` (x = run time 0..1, y = multiplier). A null curve means 1.0 everywhere,
  which is today's runner.
- **Stage values:** supply_road easy 1.0 / 1.0; perimeter medium 1.25 / 1.25; sulfur_pits hard
  1.6 / 1.6. These match the calendar's `route` args.
- **Bonuses** multiply followers and money as they accrue in `run.gd`, so the HUD and the
  `finished` result both show the bonus. Main applies nothing extra.
- **What intensity scales:** with `i` the curve value now, ground rows spawn with chance
  `min(1, spawn_chance * i)`; the air and laser cooldowns are drawn as today and divided by
  `max(i, 0.1)`. **Battle clusters are not scaled**: in a calm stretch the fights are still
  there to film. Run time is the run's elapsed time over `duration`; `run.gd` exposes
  `func intensity() -> float` and the spawner reads it from its parent (the harness's
  stand-in run gets the same function).
- **The curves** (build them in the `.tres` files; exact points are yours): a short ramp from
  about 0.5 over the first 10% of the run; two calm stretches, each at least 8 s long at or below
  0.35, one around 30–40% of the run and one around 65–75%; the rest at the stage's peak:
  easy 0.8, medium 1.0, hard 1.3; the last 10% may ease off.
- **`begin()` args:** `zone`, `seed` (as now), and new, debug only, `start_t` (0..1, default 0):
  the run starts with that fraction of `duration` already elapsed (timer and intensity both).
- **F7:** a panel row in `debug.gd` with a stage picker (the `.tres` files found in
  `routes/`), a seed box (0 = random) and a start-time box (0..1), plus the F7 hotkey that
  starts the runner with the row's current values. Like `debug_tunnel`: hub only, nothing saved,
  no slot used, results only printed. While the debug run plays, the run's HUD shows one small
  debug line: stage, tier, time, current intensity (debug builds only).

## Steps
1. `route_def.gd` fields and the three `.tres` files (values and curves above).
2. `run.gd`: elapsed time, `start_t`, `intensity()`, the bonuses, the debug HUD line.
   `runner_segment.gd`: pass `start_t` through.
3. `lane_spawner.gd`: apply intensity as above. Nothing else changes.
4. Harness: the stand-in run tracks elapsed time and provides `intensity()`. Existing checks
   in `runner_spawn_sim` keep passing; widen a rate band only if intensity is why it fails, and
   say which and by how much.
5. Extend `runner_spawn_sim` (3 seeds per stage, as now):
   - hazards per minute (emitters + drones + lasers) are strictly hard > medium > easy, averaged
     over the seeds;
   - density follows the curve: in each stage, ground hazards per second inside the two calm
     stretches are at most half the rate in the peak stretches;
   - no two ground entries in one run share a z (one item per row: a row never blocks every
     lane, so there is always a free lane to film from);
   - battle clusters per minute do not drop in the calm stretches (print the numbers).
   Keep printing the 003 measurements.
6. `runner_routes`: each runner offer in `calendar_data.gd` has a `route` arg equal to its
   stage's `tier`; every stage curve has two calm stretches as defined above (sample the curve);
   a run with `start_t = 0.5` starts with half its timer gone.
7. New `runner_rules` test — **rounds pass over a grounded rig**: build a minimal scene with the
   real `player_craft` (its real hitboxes) and real ORANGE `Hazard`s fired the way `drone.gd`
   aims them, from hover-drone positions (x −14..14, y 7–11, 30–150 m ahead) at a player who stays
   on the ground in each lane at base speed (26 m/s) and at boost speed (44 m/s). Assert no hit.
   Then show the test can fail: with the player jumping at a timing you choose, at least one
   orange round does hit. If the real player cannot run headless without input, drive its
   position directly but keep its real collision shapes, and say so.
   *If a grounded player can be hit, do not change game code: report it with the numbers.*
8. F7 entry (debug.gd + `debug_runner` in main.gd).
9. Run `powershell -File tools/run_tests.ps1`. Commit. Do not push.

## Done when
- [ ] the three stages load with their tier, bonuses and curves; the calendar offers still start
- [ ] `runner_spawn_sim`, `runner_routes`, `runner_rules` pass; runtimes reported
- [ ] F7 starts a chosen stage at a chosen seed and start time from the hub, saves nothing
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed, not pushed (do not commit files already modified in the tree that this ticket
      does not list, e.g. `STATUS.md`, `docs/stealth_spec.md`)

## Report back
Questions at the top. What changed, in plain words. The curve points you chose per stage. The
sim's printed numbers in full, per stage. The grounded-rig result, including the jump timing that
hits. Every check you could not make pass (say so; do not weaken it silently). How Wesley tries
it: the F7 steps.
