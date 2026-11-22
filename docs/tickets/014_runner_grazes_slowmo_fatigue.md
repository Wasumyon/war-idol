# Ticket 014 — runner: grazes, slow motion, the shutter, and filming the same thing twice

**For:** a Claude session (Sonnet)   **Written by:** Claude, 2026-11-21   **Status:** done (built 2026-11-21, awaiting review and the director's playtest)

(The design doc's build order calls the fatigue part "ticket 4". Grazes and slow motion are
already decided in the design doc but were never built, and fatigue needs grazes to exist, so
they go together.)

## Goal
Grazing a hazard (passing very close without being hit) pays, and a close call briefly slows
the world. Aiming at a big subject slows it gently. A snap freezes for a few frames with a white
flash. Filming the same type of subject over and over pays less and less, recovering when the
player films something else, and the reticle says so.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/game_design.md`, THE RUNNER: WHAT A GOOD RUN FEELS LIKE, FILMING AND SNAPS, SLOW
  MOTION AND THE SHUTTER, DIFFICULTY: TUNED FOR FEELING, FILMING THE SAME THING TWICE
- `game/minigames/runner/`: `run.gd` (filming, `_proximity_mult`, the snap, `footage_by_type`),
  `reticle.gd`, `hazard.gd` (the `LOOK_*` constants and cap groups), `player_craft.gd` (the
  hitboxes, ducking), `laser.gd`, `blast.gd`, `drone.gd`, `hazard_emitter.gd`, `route_def.gd`,
  `visor_alerts.gd`, `cooldown_bubbles.gd`
- the runner tests, `game/tests/runner_*.gd`

## You may change
- `game/minigames/runner/` (scripts, `run.tscn`, `routes/*.tres`, new files)
- `game/tests/runner_*` (update and add tests)
- `STATUS.md`, this ticket

## Do not touch
- Story docs, canon, the outline, `docs/game_design.md`, scene text.
- The calendar, the payouts and `runner_segment.gd`'s result (the next ticket).
- The hazard looks, caps, controls, rev-up and spectacle, except where this ticket says.
- Never call `change_scene_to_file`.

## Decisions you need (all numbers provisional, tuned in the director's playtest)
- **Grazes.** These are the skill layer, Touhou-style: the closer, the more they pay.
  - A **car graze** is a dodge shot (magenta) or an obstacle that passes within about 1.2 m of
    the car's hitbox without touching it.
  - A **duck graze** is a duck threat (bolt, laser, beam, blast) that passes over a ducked
    filmer within about 0.6 m.
  - Overhead shots (the pale streaks) never graze, because they always miss.
  - Pay is a burst of followers scaled by how close it came, measured on real distance and
    never inflated by slow motion. Grazes within 2 s of each other build a chain that raises
    the burst (cap it, about ×3).
  - Each hazard grazes once at most.
  - Show it: a short "GRAZE" tag near the rig, in the visor's main colour (phosphor green,
    as ROUTE LOCKED), off the lanes' centre, with the chain count. Add a sound slot with no
    file.
- **Slow motion: three tiers, never stacked; the strongest active one wins.**
  1. Close call (a graze): about 0.25 s at about 30% speed, easing back. Cooldown about 2 s, so
     a run full of grazes isn't one long slow-motion run.
  2. Aiming: the viewfinder on a tier-3 or tier-4 subject. Gentle: ease to about 70% speed
     (the design doc's 50% is too strong for something that happens this often; note it in
     your report), for at most 1.5 s at a time, then ease back, with a slight camera push-in.
     It stays in the game until the slow-time module replaces it (a later decision).
  3. The finale: that is the bail-out ticket, not this one. Leave a hook for it.
  - The world slows; the cursor, the viewfinder and the HUD do not. Aiming must never feel
    sluggish, so drive the reticle and the visor overlays on real time.
  - Sound: while slowed, effects drop in pitch (for example
    `AudioServer.playback_speed_scale`, or per-player pitch).
- **The shutter.** A snap is a hit-stop, not slow motion. The world freezes for 3 frames with a
  white flash and a hard click (a sound slot with no file), then goes straight back to full
  speed. That jolt is the shot's recoil.
- **Filming the same thing twice (the director, 2026-11-20).**
  - Each subject type (`type_name`) has a fatigue value in this run. Filming a type raises
    its fatigue: after about 8 s of filming one type, it pays about 40%. Its pay never drops
    below 25%.
  - Fatigue recovers fully over about 20 s of not filming that type.
  - Snaps pay at the type's current factor, and add fatigue too.
  - Grazes are exempt.
  - Show it: when a type's factor is below about 60%, the reticle's tag reads "SEEN IT"
    (visor style) instead of, or beside, the multiplier.
  - Put the numbers in one place (`RouteDef` or constants). Kills ("kill") get fatigue like
    any other type.
  - The design doc wants three to five filmable types per route. Count them per route in your
    report; don't add new types.

## Steps (commit after each; tests must say 0 failed)
1. **Grazes:** detection, pay, chain, tag, sound slot.
2. **Slow motion**, tiers 1 and 2, with the real-time cursor, viewfinder and HUD, and the pitch drop.
3. **The shutter** hit-stop on a snap.
4. **Fatigue** and the "SEEN IT" tag.
5. **Test.** Add `game/tests/runner_scoring.gd` (+ `.tscn`). It checks that:
   - a shot passing at 1 m grazes once and pays more than one at 1.15 m;
   - an overhead shot never grazes;
   - grazes during slow motion pay the same as at full speed;
   - the slow-motion tiers don't stack, and the close call's cooldown holds;
   - fatigue drops a type's pay as it's filmed, never below the floor, and recovers after 20 s;
   - grazes aren't fatigued.

## Done when
- [x] Threading close past a magenta orb pays a GRAZE with a short slow-motion beat; a chain
      pays more.
- [x] Holding the viewfinder on a big subject eases the world a little; the cursor stays sharp.
- [x] A snap freezes and flashes for a moment.
- [x] Filming the same type for a while shows "SEEN IT" and pays less; it recovers.
- [x] `powershell -File tools/run_tests.ps1` says 0 failed
- [x] committed; STATUS.md updated (what to check in the playtest)

## Report back
What changed, in plain words. How to see each piece in a run. Every number you think needs
tuning in the playtest, and any question you stopped on.
