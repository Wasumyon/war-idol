# Ticket 003 — runner spawn simulation test

**For:** GPT (Sol)   **Written by:** Claude, 2026-11-19   **Status:** built 2026-11-19; awaiting Claude review. All 3 zones x 3 seeds x 90 s pass; simulation runtime 3.720 s; full suite 21 tests, 0 failed; no gameplay files changed; committed locally, not pushed.

## Goal
A headless test that runs the runner's spawner on its own, against a fake player driving at
constant speed, for a full run of game time per zone, and checks what it spawned. No game code
changes behaviour. Ticket 004 will extend this test with difficulty and intensity checks, so the
harness must be easy to reuse.

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `docs/runner_routes_spec.md` §5 and §7 test 4
- `game/minigames/runner/lane_spawner.gd` (the spawner; `spawn_log` is already there),
  `route_def.gd`, `run.gd` (how the spawner finds its def and generator: `get_parent()`),
  `player_craft.gd` (`base_speed`, the `player` group)
- `game/tests/runner_routes.gd` (the style to follow, and how it replays a seed)
- `tools/run_tests.ps1` (runner tests already run at `--fixed-fps 60`; each test file has a
  120 s timeout)

## You may change
- new: `game/tests/runner_spawn_sim.gd` + `runner_spawn_sim.tscn`
- new, if you want the harness in its own file: `game/tests/runner_sim_harness.gd`
- `game/minigames/runner/lane_spawner.gd`: **only** if the harness cannot drive it otherwise,
  and only in a way that changes nothing in play (say exactly what and why in the report)
- `docs/tickets/003_runner_spawn_sim.md`: the Status line

## Do not touch
- Story docs, canon, scene text, `calendar_data.gd`, `GameState`, `run.tscn`, the other runner
  scripts, `sandbox/`, art, and anything not listed above.
- Do not build the difficulty table, the intensity curve or the bend (later tickets).
- Do not change the format of `spawn_log` entries (`runner_routes` checks it has exactly
  `kind`, `lane`, `z`).

## Decisions you need
- The harness is a plain node standing in for the run: it carries `route_def` and `rng` (the two
  things the spawner reads from its parent) and has the real `LaneSpawner` as a child. The fake
  player is a `Node3D` in the `player` group that moves `z -= speed * delta` each physics frame
  at `base_speed` (26 m/s). No `run.tscn`, no HUD, no camera.
- Spawned nodes must be allowed to live their normal life (move, fire, be freed), so drive the
  harness with real frames (`await get_tree().physics_frame`) under `--fixed-fps 60`, not by
  calling `_process` in a loop. Mind the 120 s timeout: if a full 90 s run per zone is too slow,
  simulate fewer seconds and say what you chose.
- Some checks are **measurements, not assertions** (marked below). Print them; do not fail on them.
  Claude reads them to decide what ticket 004 should enforce.

## Steps
1. A harness function: `simulate(def: RouteDef, seed: int, seconds: float) -> Dictionary` that
   builds the stand-in run, the fake player and the spawner, runs it, frees everything, and
   returns at least: the spawn log, the simulated time, and the peak count seen in the `pocket`
   and `hover_drone` groups (sample each physics frame).
2. For each zone in `game/minigames/runner/routes/`, simulate with a fixed seed and check:
   - every `target` / `emitter` entry has a lane in `0 .. GameState.lane_count - 1`;
   - two consecutive ground entries never share a lane (the spawner's existing rule);
   - `emitter` entries are at least `emitter_min_gap` apart in z;
   - the `pocket` group never holds pockets from more than one cluster at once
     (count clusters, not pockets: a cluster is one `_spawn_battle` call);
   - the `hover_drone` group never exceeds `max_hover`;
   - spawns per kind per minute land within a wide band of what the def's intervals predict
     (e.g. lasers per minute within 50%–150% of `60 / laser_interval`; ground rows roughly
     `speed / row_spacing * spawn_chance` per second). Pick bands that a correct spawner passes on
     every seed; check three seeds to be sure.
3. **Measurements (print, do not assert),** per zone:
   - spawns per minute of each kind;
   - the number of lasers that land within one `row_spacing` in z of an `emitter`
     (a possible unfair moment: duck under the beam while a pellet comes down the lane);
   - the longest gap in z with no ground spawn, and the shortest gap between any two hazards.
4. Print a one-line summary per zone, then `runner spawn sim: N failures`, and quit non-zero on
   failure, like the other tests.
5. Run `powershell -File tools/run_tests.ps1` and commit. Do not push.

## Done when
- [ ] `runner_spawn_sim` runs every zone file and passes on today's spawner
- [ ] its runtime is well under the 120 s limit (report the number)
- [ ] no change in play (no runner script changed, or a change you explain)
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed, not pushed

## Report back
What changed, in plain words. The test's printed measurements, pasted in full. Its runtime. Any
check you could not make pass on today's code (say so; do not weaken it silently). Questions at
the top.
