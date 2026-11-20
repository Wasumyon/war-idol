# Runner routes — spec

**Written by:** Claude, 2026-11-19   **Status:** §2 decided; tickets 002–003 done
**Code:** `game/minigames/runner/`   **Design:** `docs/game_design.md`, "Routes and lanes", "Difficulty"

How the runner is split into maps ("routes") that differ in enemies, background, pacing and
the shape of the road, and how each is tested. Built in four tickets (§8). Nothing here makes a
calendar day, a route's place in the story or a payout final: those stay provisional (CLAUDE.md).

## 1. Today
- The calendar passes `{route, zone}` to `runner_segment.gd` (`calendar_data.gd`: easy/supply_road,
  medium/perimeter, hard/sulfur_pits). The segment stores it and ignores it.
- All tuning is `@export` values on `lane_spawner.gd` and constants in `run.gd`.
- One backdrop (`art/backdrop/`, wired in `run.tscn`), one ground palette (`ground.gdshader`).
- Randomness is the global `randf()`/`randi()` in the spawner and in `battle_pocket.gd`,
  `drone.gd`, `fighter.gd`, `hazard_emitter.gd` and `run.gd` (donations). Runs cannot be replayed.
- The road is flat and straight.

## 2. Zone and route (decided by Wesley, 2026-11-19)
- A route is a choice on the map the player picks from, and leads into the stage they play.
  **One data file per stage** (`zone`) holds all of its tuning: look, roster, pacing, road shape,
  run length, and its tier.
- **No difficulty slider and no shared difficulty table.** Each stage is tuned by hand. Its
  `tier` (`easy`, `medium`, `hard`, later `premium`) is a label plus the stage's follower and pay
  bonus. The calendar's `route` arg must match the stage's `tier` (a test checks it).
- An unknown zone falls back to `supply_road` with a warning.
- **Later, not built yet:** an optional game-wide Story / Challenge choice for players who want
  more challenge. Story is the default the stages are tuned for. Challenge would sit on top as
  one setting (denser spawns, less hidden forgiveness). [OPEN] What Challenge changes, whether it
  pays anything extra (it should not make Story players poorer), and where it is chosen.

## 3. `RouteDef` — one resource per zone
`game/minigames/runner/route_def.gd` (`class_name RouteDef extends Resource`), one `.tres` per
zone in `game/minigames/runner/routes/<zone>.tres`. Fields, grouped:

| group | fields |
|---|---|
| id | `zone_id`, `display_name` |
| run | `duration`, `start_shields`, `follow_per_sec`, `donation_rate` |
| look | `sky_texture`, `far_texture`, ground `flat_dark`, `flat_light`, `track_color` |
| ground layer | `spawn_ahead`, `row_spacing`, `spawn_chance`, `emitter_chance`, `emitter_min_gap`, `flat_chance` |
| air layer | `air_interval`, `air_spawn_ahead`, `hover_chance`, `max_hover`, `drone_shots` (the shot types this zone uses, with weights) |
| battles | `battle_interval`, `cluster_min`, `cluster_max`, `pocket_x`, `cluster_x_spread`, `cluster_z_spread`, `cluster_z_min`, `cluster_z_max` |
| lasers | `laser_interval` (0 = none) |
| tier and pacing (ticket 004) | `tier`, `follower_mult`, `money_mult`; `intensity: Curve` over run time 0..1, multiplying the hazard spawn rates |
| road shape (ticket 005) | `bend_x: Curve`, `bend_y: Curve` over distance, `bend_scale` |
| timeline (later) | `timeline: Array[Dictionary]` of `{t, kind, params}`, the Chaac run format (`docs/chaac_run_spec.md` §7) |

New enemy kinds join a roster field; the spawner does not grow a branch per zone.

## 4. Tier and pacing per stage (ticket 004)
Each stage file gets `tier`, `follower_mult`, `money_mult` and an `intensity` curve. Starting
values (tune in playtests): supply_road easy 1.0 / 1.0, peaks 0.8; perimeter medium 1.25 / 1.25,
peaks 1.0; sulfur_pits hard 1.6 / 1.6, peaks 1.3. Every curve has two calm stretches (§6a).
Battles are not scaled by intensity, so a calm stretch is when the fights are there to film.
Danger is still sold by presentation, not failure rate (`game_design.md`, "Difficulty: tuned
for feeling").

## 5. Seeded randomness
`run.gd` owns one `RandomNumberGenerator`. `begin()` may pass `seed` (an int); without it the run
randomizes. The spawner and everything it spawns draw from that generator (handed over before
`add_child`); no runner script calls the global `randf`/`randi`. Same seed + fixed frame rate =
the same run, which is what makes the tests in §7 possible.

## 6. The undulating road (ticket 005)
**Bend the picture, not the road.** Gameplay keeps straight lanes in straight coordinates. A
vertex function displaces what is drawn by its distance `d` ahead of the camera:
`offset.x = curve_x * d²`, `offset.y = curve_y * d²`, where `curve_x/curve_y` are the zone's
bend curves sampled at the distance travelled, pushed each frame as global shader uniforms.
- Collisions, dodging and spawning do not change. Near the player `d` is small, so the drawn
  position matches the collision position.
- Every runner material gets the bend: the ground shader, and the code-built materials of the
  enemies, which move to one shared `ShaderMaterial` / shader include.
- **Filming must use the bent position.** `_film_target()` unprojects targets; with the bend on,
  a far target is drawn elsewhere. A `RunnerBend.visual(pos)` helper in GDScript, the same formula
  as the shader, is used wherever the code unprojects a world position.
- The backdrop rig shifts in X (and Y) with the current curvature so the horizon swings with turns.
- `bend_scale = 0` turns it off (and is the default until a zone sets it).

## 6a. What the design asks of a route
From `game_design.md`, "What a good run feels like" and "Building the routes" (Wesley,
2026-11-19). These are the rules the tickets build and test against.
- **Rhythm with lulls.** The intensity curve is not a ramp: it has calm stretches where the
  road asks little, so the player can follow a distant fight. Ticket 004's default curve
  dips at least twice. Today the longest empty stretch is about 2 s (ticket 003), so lulls
  are new.
- **A safer lane to film from.** No row blocks every lane. During a battle cluster, at least
  one lane stays clear of ground hazards so the player can watch it.
- **Rounds pass over a grounded rig.** Drone fire aimed above the road never hits a player who
  stays on the ground; only a jump puts the rig in its path. Ticket 004 tests it.
- **A damage-free way past every unbreakable cluster,** visible and reachable with the
  abilities that map has, checked at boost speed (44 m/s, `player_craft.gd`). With the bend
  (005), checked past a crest too.
- **Flat first.** Early zones keep `bend_scale = 0` and clear sightlines; rises and bends come
  in later zones. Roadside landmarks (props that show speed and trace the road ahead) are a
  later art ticket, after 005.
- **Grazing pays more** is scoring, not route data; it is not in these tickets.
- [OPEN] in the design doc: which terrain, encounter patterns and abilities first appear on
  each route; how far a returning player can anticipate enemy-on-enemy footage. Until those are
  settled the three zones keep today's roster.

## 7. Tests
All headless, in `game/tests/`, run by `tools/run_tests.ps1`. Runner tests run at `--fixed-fps 60`
like the tunnel tests.
1. **Data** (`runner_routes`): every `zone` named in `calendar_data.gd` has a `.tres`; each loads,
   its textures exist, weights are positive, counts are in order (`cluster_min <= cluster_max`).
2. **Wiring**: `begin({zone, route})` puts that def on the run; an unknown zone falls back with a
   warning; the current smoke test still passes.
3. **Replay**: two runs with the same seed log the same spawns (kind, lane, time) over 10 s;
   different seeds differ.
4. **Spawn simulation** (ticket 003): the spawner alone, against a fake player at constant speed,
   90 s of game time per stage. Checks: hard > medium > easy in hazards per minute;
   spawn density follows the intensity curve; no row blocks all 5 lanes; a laser never lands
   within one row of a ground hazard in every lane; at most one battle cluster at a time.
5. **Bend** (ticket 005): offset is 0 at the camera; `RunnerBend.visual` matches the shader
   formula; a target far ahead on a bent stretch can still be filmed.
6. **By eye**: F3 panel entry (F7 is free) to start a run with a chosen zone, route and seed,
   jump to time t, toggle the bend, show the current intensity. Wesley checks the bend in a window.
7. **Later, optional**: a bot that dodges naively, 20 seeds per route at high `time_scale`, logs
   survival time and followers: a balance canary, not pass/fail. A per-run log to `user://`
   (hits, grazes, followers over time) for jam playtests.

## 8. Build order (one ticket each, each reviewed before the next)
| ticket | what | play changes? |
|---|---|---|
| 002 | `RouteDef` + three zone files holding today's values; segment loads by zone; seeded RNG; tests 1–3 | none |
| 003 | spawn simulation test (test 4, without the intensity and difficulty checks) | none |
| 004 | tier, pay bonus and intensity curve per stage; test 4 in full; F3 entry | yes |
| 005 | the bend (§6), test 5 | yes, Wesley checks in a window |

After 005: give each zone its own look and roster (art and tuning, with Wesley), then the
timeline format for hand-made routes.
