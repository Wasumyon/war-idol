# Ticket 005 — the runner's bend (curved-world road)

**For:** GPT (Astra)   **Written by:** Claude, 2026-11-19   **Status:** built; 23 tests, 0 failed; awaiting Wesley's clarification on filming's negative control (120 m bend moves 17 px inside a 56 px-high viewfinder; proposed edge-based check), then Claude review and Wesley's window playtest

## Goal
The runner's road can swing left and right and rise and dip ahead of the player, by bending
**the picture, not the road**: gameplay keeps straight lanes in straight coordinates, and only
what is drawn is displaced by its distance ahead of the camera. Filming aims at what the player
sees. It is **off on every stage** (`bend_scale = 0`); a debug key turns on a test bend so
Wesley can judge it in a window. With it off, the runner plays and looks exactly as today.

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `docs/runner_routes_spec.md` §3 (road shape row), §6, §6a (sightlines), §7 test 5
- `docs/game_design.md`, THE RUNNER, "Building the routes"
- `game/minigames/runner/`: `run.gd` (`_film_target`, `_proximity_mult`, `_apply_look`),
  `run.tscn` (Ground is one unsubdivided 2400×8000 plane; Camera3D is a child of Player, 7 m
  behind and 3.5 m up), `ground.gdshader`, `lane_lines.gd` (8000 m boxes), `backdrop.gd`,
  `backdrop_layer.gd`, `lane_spawner.gd`, and every script that builds a mesh: `drone.gd`,
  `fighter.gd`, `battle_pocket.gd`, `film_target.gd`, `hazard.gd`, `hazard_emitter.gd`,
  `laser.gd`, `blast.gd`, `explosion.gd`, `tracer.gd`
- `game/tests/runner_routes.gd`, `runner_spawn_sim.gd`, `runner_rules.gd`; `game/ui/debug.gd`

## You may change
- new: `game/minigames/runner/runner_bend.gd` (`class_name RunnerBend`) and, if you want it
  separate, `bend_visuals.gd` (the node that offsets entity visuals)
- `route_def.gd` (the road shape fields), `run.gd`, `run.tscn` (ground mesh, new node),
  `ground.gdshader`, `lane_lines.gd`, `backdrop.gd`
- the mesh-building scripts listed above, **only** if an entity's visuals cannot be offset from
  outside (say which and why)
- new: `game/tests/runner_bend.gd` + `runner_bend.tscn`
- `game/ui/debug.gd`: one F8 hotkey; `game/main/main.gd`: one `debug_toggle_bend()` function
- `docs/tickets/005_runner_bend.md`: the Status line

## Do not touch
- The stage `.tres` files (they stay at `bend_scale = 0`), `calendar_data.gd`, `GameState`,
  `project.godot`, story docs, canon, `sandbox/`, art.
- Spawning, pacing, collisions, the player's movement, `spawn_log`. Nothing gameplay reads may
  move: Area3D / collision / root node positions stay straight.

## Decisions you need
- **The formula** (one place, `RunnerBend`): for a point at distance `d = max(0, cam_z - z)`
  ahead of the camera, `offset = Vector3(cx * d², cy * d², 0) * scale`, where `cx`, `cy` are the
  stage's `bend_x` / `bend_y` curves (values −1..1) sampled at `fmod(distance travelled,
  bend_length) / bend_length`, and `scale = bend_scale`. `RunnerBend.visual(pos) = pos + offset`.
  `cy > 0` means the road rises ahead; `cy < 0` drops away (a crest).
- **New `RouteDef` fields** ("Road shape" group): `bend_x: Curve`, `bend_y: Curve`,
  `bend_length := 1200.0` (m per loop of the curves), `bend_scale := 0.0`. Null curve = 0.
  A starting scale to try: about `0.0004` (≈ 9 m sideways at 150 m ahead at full curve).
- **How things get bent** (hybrid, because most runner materials are code-built
  `StandardMaterial3D`s and the drone is a textured `.glb`):
  - **Long meshes** (ground, lane lines) bend per vertex. The ground shader gets the same formula
    in `vertex()` (world position, add the offset, back to model space), reading `bend_cx`,
    `bend_cy`, `bend_scale`, `cam_z` uniforms that `run.gd` sets each frame on that material.
    A vertex bend needs vertices: replace the one 8000 m plane with a shorter, subdivided plane
    that follows the player in z (the ground shader is world-space, so its pattern stays put).
    Lane lines: draw them in the ground shader or as subdivided strips that follow the player;
    your call, they must look as they do today with the bend off.
  - **Entities** (everything under the spawner, and what they add to their parent: hazards,
    tracers, blasts) are shifted **rigidly** by the offset at their own position: a `BendVisuals`
    node offsets each entity's visual nodes (`GeometryInstance3D`, lights, particles) each
    frame after physics, recomputing from their rest local transform so nothing drifts. Their
    Area3Ds and roots do not move. Check that no gameplay code reads a mesh's global position
    at runtime (`drone.gd` `_model_center` runs once at build; confirm it still works).
  - **The player and camera are not bent** (`d` ≈ 0 there).
- **Filming uses the drawn position.** `_film_target()` unprojects `RunnerBend.visual(gp)`, and
  `is_position_behind` tests it too. Anywhere else the code unprojects a world position does
  the same. `_proximity_mult` keeps the straight distance.
- **Backdrop:** the rig shifts in x by `cx * scale * K` and in y by `cy * scale * K` (K your
  choice, so the horizon swings with turns and rises); with scale 0 it does not move.
- **F8 (debug builds):** toggles a built-in test bend on the current run: a duplicated def with
  an S-curve in `bend_x`, one rise and one crest in `bend_y`, scale `0.0004`. Pressed again,
  back to the stage's own. The debug HUD line from ticket 004 shows `bend on/off`.

## Steps
1. `RunnerBend` with the formula, `offset(pos, cam_z)`, `visual(pos)`, and the curve sampling;
   the fields in `route_def.gd`.
2. Ground: subdivided follow-plane, the vertex bend, uniforms from `run.gd`. Lane lines.
3. `BendVisuals` for entities; backdrop shift.
4. Filming through `RunnerBend.visual`.
5. F8 test bend.
6. `runner_bend` test:
   - offset is exactly 0 at and behind the camera, and grows with d²;
   - the shader and `RunnerBend` agree: with the same inputs, the ground shader's displaced
     vertex (compute it in GDScript by the formula as written in the shader source, or by a
     shared constant the test reads) equals `RunnerBend.visual`;
   - **bend off changes nothing**: with `bend_scale = 0`, every entity visual sits at its
     straight position after a few hundred frames of a real run, and `runner_routes`' replay
     log is unchanged;
   - **filming follows the picture**: with the test bend on, a target 120 m ahead on a curved
     stretch is filmed with the reticle at its drawn (bent) screen position and not at its
     straight one; with the bend off, the straight position works as today;
   - **visible way past at boost speed**: with the test bend on, sampling a run at 44 m/s, every
     ground hazard is on screen (in front of the camera and inside the viewport) for at least
     1.0 s before it reaches the player. Print the shortest time per curve stretch (left, right,
     rise, crest). This is a measurement on the test bend: print it; assert only on bend off.
7. Run `powershell -File tools/run_tests.ps1`. Commit. Do not push.

## Done when
- [ ] bend off: the runner looks and plays as before (Wesley checks); all old tests pass
- [ ] F8 shows the road swing, rise and dip; entities, ground and lane lines stay together
      (no hazard floating off its lane, no seam where the ground ends)
- [ ] filming hits what is drawn, with the bend on
- [ ] `runner_bend` passes; frame time with bend on is reported (no big cost)
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed, not pushed (do not commit files this ticket does not list)

## Report back
Questions at the top. What changed, in plain words. How the ground and lane lines are built now.
Anything you had to change in an entity script, and why. The visibility numbers per stretch.
What you could not check headless (say so; Wesley checks it with F7 then F8).
