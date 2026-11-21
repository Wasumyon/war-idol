# Ticket 007 — stealth: the three chase types, their tells, and a chase test room

**For:** GPT / DeepSeek   **Written by:** Claude, 2026-11-20   **Status:** open (after ticket 006 is done)

## Goal
Every stealth guard has a chase type (sentry, melee or charger) that decides what he does once
alarmed. A switch gives him a drone stand-in body instead of a capsule. The player can read
the type: by silhouette, by a type tag and chase lines in Q, and by a stamina bar over guards
who are chasing or recovering. A new test map, the chase room, has one of each type to tune on.

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `docs/stealth_spec.md` §3 ("What the overlay shows when"), §4 (the paragraph under the
  actions table: one heart total, shared invulnerability), §6 ("How guards pursue", "Drones
  reuse the types", "Reading the type")
- Ticket 006 and what it built (`damage_player()`, hearts, invulnerability, marks)
- `game/minigames/stealth/`: `guard.gd`, `guard.tscn`, `stealth.gd`, `draw.gd`, `layers.gd`,
  `maps/map.gd`, `maps/block.gd`, `maps/test_map.tscn`

## You may change
- `game/minigames/stealth/guard.gd`, `guard.tscn`, `stealth.gd`, `draw.gd`
- new: `game/minigames/stealth/tracer.gd` (if a shot needs its own node),
  `game/minigames/stealth/maps/chase_room.tscn`
- `game/tests/` (a new `stealth_chase.gd` / `.tscn`, or extend `stealth_smoke`)

## Do not touch
- Story docs and scene text, `docs/`, the runner, the tunnel, and anything not listed above.
- Takedowns, aim-mode actions, Chip's distraction, pictures: those are later tickets.

## Decisions you need
Decided by Wesley on 2026-11-20 unless marked. Numbers are starting values. Make each an
`@export`.

**The types.** `@export var chase_type` on the guard: `SENTRY`, `MELEE`, `CHARGER`. The type
only changes the alarmed (red) behaviour. Patrol, suspicious and searching work as now for all.

1. **Sentry.** When alarmed he stays where he is (doesn't run to the player) and turns to face
   him. If his line to the narrator is clear (a ray from his muzzle height to the narrator's
   `sight_point()` hits nothing on `L.WALL | L.COVER | L.FLOOR`, so low cover blocks it too),
   he fires a **burst**. These are the rules settled for the Tunnel catwalk guard (decisions
   log 2026-11-17):
   - 3–5 rounds over about 1 s; rounds are near-instant tracers (a thin line for a few
     frames), **not** projectiles the player dodges;
   - **the first round always misses**, sparking on the floor near the narrator's feet;
   - he aims where the narrator **was** about `aim_delay` seconds ago (start 0.25 s), not where
     he is going; each round's spread shrinks;
   - a round hits only if its line to the aim point passes within about 0.4 m of the narrator
     and nothing solid blocks it. A hit calls `damage_player(1)`. The invulnerability from
     ticket 006 stops a second heart from the same burst. One burst never takes him from
     full hearts to zero;
   - if the line is blocked mid-burst, stop the burst (rounds ping off the obstacle);
   - `burst_cooldown` between bursts (start 1.5 s).
   When the alarm turns to searching, he stays at his post and looks around it. He doesn't
   walk off to search.
2. **Melee.** When alarmed he runs at the narrator at `alarm_speed`, spending his own stamina
   (`guard_stamina`, start 4 s). Reaching him is a contact (ticket 006's heart rule). When
   he loses sight, he goes to the low cover or wall corner nearest the spot where he lost the
   narrator, stops there, and looks around for the search time. If his stamina runs out while
   chasing, he slows to `search_speed` until it refills.
3. **Charger.** When alarmed he dashes at `charge_speed` (start 6 m/s) toward the last place he
   saw the narrator and **overshoots** it by `charge_overshoot` (start 4 m) in the same
   direction. Then, or as soon as his stamina is empty, he goes to the nearest low cover and
   recovers there (stamina refills at `guard_recover_rate`, start 1 per second, while he
   stands still). Full again and still alarmed, he charges again from there. Contact = heart
   as above.
4. **Stamina bar over guards.** Melee guards and chargers show a small bar over their heads
   while chasing or recovering, in real time, in every overlay mode except `aim_only`. It hides
   when full and not chasing. Sentries have none.
5. **Drone body.** `@export var drone := false`. A drone uses a different stand-in under the
   guard's `Visual` node: a floating sphere (about 0.8 m, hovering at 1 m) instead of a
   capsule, same rules. A drone charger "docks" instead of taking cover: it recovers at the
   nearest `dock` marker if the map has one (a `Marker3D` in a `docks` group), else at the
   nearest cover. A drone's cone can be wider: give the chase room's drone sentry a 160°
   cone to show it.
6. **Silhouette.** Until real models arrive, make the types tell apart by stand-in shape. Sentry:
   capsule with a long thin box (a rifle) forward. Melee: capsule with a short box (a baton)
   at the side. Charger: a wider, shorter capsule leaning forward. Keep them all under
   `Visual` so the modeller replaces them later.
7. **Q (overlay view) additions:**
   - a **type tag** over each guard: a small icon or a one-letter placeholder (S, M, C) in a
     visor-style frame;
   - **sentries:** a red **line of fire** from the sentry toward the narrator, drawn to where
     it is blocked (stop the line at the first solid hit), shown when the sentry is suspicious
     or alarmed, and as a faint line when relaxed;
   - **melee and chargers:** a dashed **run path** from the guard toward the narrator, ending
     where he would stop: for melee, at the narrator's position (or the cover he would stop at
     if the narrator is out of his sight); for chargers, at the overshoot point. Straight
     lines are fine for this ticket (no pathfinding preview).
   These lines are an experiment Wesley wants to playtest. Put them behind one `@export var
   show_chase_lines := true` on the segment root and add a debug key for it in the
   segment's `KEYS` (pick a free letter and add it to the on-screen hint).
8. **Chase room.** `maps/chase_room.tscn`: one open yard with scattered low cover and a few
   walls; a checkpoint at the start; one sentry on a raised post covering the yard; one melee
   guard and one charger on short patrols; one drone sentry with the wide cone; one drone
   charger with a dock marker. Let the segment root pick the map by an `@export var map_path`
   (default the test map), so Wesley can switch maps in the Inspector.

## Steps
Commit after each step.
1. `chase_type`, `drone` and the stand-in silhouettes; nothing behaves differently yet.
2. Sentry: hold position, line check, burst with the rules above, `damage_player`.
3. Melee: chase with stamina, stop at cover where sight broke.
4. Charger: dash, overshoot, recover at cover (or dock), re-charge.
5. Guard stamina bars.
6. Q: type tags, lines of fire, run paths, the show/hide toggle.
7. Chase room and `map_path`.
8. Tests (headless): a sentry with a blocked line never damages the narrator; an unblocked
   burst's first round misses; one burst takes at most one heart; a melee guard ends next to
   cover after losing sight; a charger ends past the last-seen point and then at cover; a
   charger's stamina refills while he recovers.

## Done when
- [ ] Wesley sets `map_path` to the chase room, runs `stealth.tscn` with F6 (Godot's Run
      Current Scene), gets spotted, and sees each type chase differently: the sentry shoots
      from his post and the shots stop when a crate is between them; the melee guard
      runs, then waits at cover; the charger overshoots, hides, and comes back.
- [ ] Pressing Q shows the type tags, the sentry's line of fire cut off by cover, and the run
      paths; the debug key hides the lines.
- [ ] Stamina bars show over the melee guard and charger while they chase or recover.
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed

## Report back
What changed, in plain words. How to see each type in the chase room. The starting numbers you
used. Any question you stopped on (write it at the top).
