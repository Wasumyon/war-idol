# Ticket 006 — stealth: sprint, automatic crouch, status marks, hearts, fading crisis, sleepers

**For:** GPT / DeepSeek   **Written by:** Claude, 2026-11-20   **Status:** open

## Goal
The stealth prototype plays by the movement and recovery rules settled on 2026-11-20. Sprinting
costs stamina and is the only footstep noise. Crouching happens by itself in low cover. Guards
show **?** and **!** over their heads. Contact costs a heart instead of an instant reset. Crisis
fades after an alarm. Sleeping guards exist, and once woken they stay awake at their post.
Ticket 007 (chase types) builds on this one. Don't start it here.

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `docs/stealth_spec.md` §2 (the new rows), §3, §4 (the paragraph under the actions table), §6
- `game/minigames/stealth/`: `player.gd`, `guard.gd`, `stealth.gd`, `noise.gd`, `layers.gd`,
  `draw.gd`, `maps/test_map.tscn`, `maps/block.gd`, `maps/zone.gd`
- `game/tests/stealth_smoke.gd` / `.tscn`

## You may change
- `game/minigames/stealth/player.gd`, `player.tscn`, `guard.gd`, `guard.tscn`, `stealth.gd`,
  `stealth.tscn`, `noise.gd`, `maps/test_map.tscn`
- `game/tests/stealth_smoke.gd` (extend it), and a new test `game/tests/stealth_rules.gd` /
  `.tscn` if you want the new rules in their own test

## Do not touch
- Story docs and scene text, `docs/` (Claude updates the spec), the runner, the tunnel,
  and anything not listed above.

## Decisions you need
All decided by Wesley on 2026-11-20. Numbers are starting values. Make each one an
`@export` so it can be tuned.

1. **Sprint and stamina.** Hold Shift to sprint: faster than walking, and it drains a stamina
   bar. Empty bar: he drops to a walk until it refills. It refills while walking, faster while
   crouched or standing still. Show the bar on the HUD (small, near the narrator or bottom-left).
   Starting values: sprint 7 m/s, stamina 3 s of sprint, refill 1.5 s per second walking,
   3 per second still or crouched.
2. **Automatic crouch, no crouch key.** Remove the `stealth_crouch` action (Ctrl/C) and its
   line in the on-screen hint. The narrator is crouched whenever he stands next to or inside
   low cover (`L.COVER` blocks, and concealment zones that the map marks as a bush, so add a
   `crouch_here` bool on `zone.gd` if you need it, default false). Use a short overlap check
   around his feet (about 0.6 m) for "next to low cover". When crouched he moves at
   `crouch_speed` and the existing low-cover sight rule in `guard.gd` (`can_see`) applies as
   now. Walking away from cover stands him up.
3. **Footsteps: sprint only.** Walking and crouching make no footstep noise. Sprinting makes
   footstep noise in a small radius (start 4 m), drawn as the existing red dashed noise
   outline around the narrator while he sprints. A guard who hears it reacts as he does to
   noise today (goes suspicious, investigates). Sound alone never takes a guard past
   suspicious (yellow) to alarmed (red).
4. **Status marks.** Over each guard: nothing when relaxed. When suspicious, a **?** with a
   small bar under it that fills with his meter. When alarmed, a red **!** in a triangle.
   Shown in real time in every overlay mode except `aim_only`, which hides them outside Q.
   Searching can keep the existing "..." mark. Keep marks readable at the default camera zoom.
5. **Yellow linger.** A suspicious guard who loses sight stays suspicious for `yellow_linger`
   seconds (start 6) before his meter starts to drain back to relaxed.
6. **Hearts and contact.** The narrator has `max_hearts` (start 3), shown on the HUD. When an
   alarmed guard reaches him (today's `catch_player`), he loses one heart and gets
   `invulnerable_time` (start 1.5 s) during which nothing can take another heart. Show it
   (red flash, the narrator blinks). The guard is knocked back or pauses for `invulnerable_time`
   so he doesn't stand on him. The player keeps control. **At zero hearts:** do what
   `_do_catch` does today (back to the checkpoint, guards reset), refill hearts, and count a
   catch. Unbanked shots don't exist yet; leave a `# TODO ticket: lose unbanked shots` comment
   where that will go. Add a public `damage_player(amount := 1)` on the segment root, so
   ticket 007's sentries can call it.
7. **Crisis fades.** Each alarm still raises `crisis_level` by one (meters fill faster). Once
   no guard is alarmed or searching, crisis drops by one level every `crisis_fade_time`
   seconds (start 45) until zero. A new alarm stops the fade. A catch keeps the crisis
   level and doesn't stop the fade. Show the current level on the HUD as now.
8. **Sleepers.** Add `@export var asleep := false` on the guard. A sleeper has no vision cone
   and no facing marker (draw a "z" mark instead). Noise wakes him: he becomes suspicious and
   investigates as any guard does. **After his search ends, he goes back to where he slept and
   stands there as a stationary sentry**, facing the way he lay, with a short cone
   (`woken_cone_length`, start 5 m). He never sleeps again and never starts a patrol.
   Put one sleeper on the test map, somewhere a noise can reach.
9. **Overlay debug toggle:** the existing three overlay modes stay as they are.

## Steps
Commit after each step.
1. Player: sprint, stamina and its HUD bar; remove the crouch key; automatic crouch.
2. Footstep noise from sprinting only; check that walking past a guard's hearing arc no longer
   alerts him.
3. Status marks (? with bar, red !), and yellow linger.
4. Hearts, invulnerability and zero-hearts reset; `damage_player()`.
5. Crisis fade.
6. Sleepers and the woken-sleeper behaviour; one sleeper on the test map.
7. Tests: extend `stealth_smoke` (or add `stealth_rules`) to check, headless: walking makes
   no noise and sprinting does; stamina drains and refills; standing beside low cover sets
   `crouched`; a contact takes exactly one heart, and a second contact inside the
   invulnerability window takes none; zero hearts returns to the checkpoint with full hearts;
   crisis falls to zero after the fade time with no alarm; a woken sleeper ends as a
   stationary guard at his sleeping spot.

## Done when
- [ ] Wesley can open `game/minigames/stealth/stealth.tscn` in Godot, press F6 (Run Current
      Scene, Godot's own key, not the game's debug F6), sprint with Shift and see the stamina
      bar, walk past a guard without being heard, crouch by walking into a crate row, see
      **?** and **!** over guards, lose a heart when caught and keep running, and see crisis
      tick down after an alarm.
- [ ] A sleeping guard on the test map wakes to a noise and afterwards stands guard where he slept.
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed

## Report back
What changed, in plain words. How to check each point in a window. The starting numbers you
used. Any question you stopped on (write it at the top).
