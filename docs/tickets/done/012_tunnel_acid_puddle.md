# Ticket 012 — tunnel: an acid puddle and a gentle slope into chamber 1's first pool

**For:** Claude Sonnet   **Written by:** Claude, 2026-11-21   **Status:** done (built 2026-11-21: df3ebf8, eea24d2, cb09e2e; checked by Claude, who kept the full surface roil in the pool; play check owed)

## Goal
In chamber 1, before the first (shallow) acid pool, the player walks through a puddle of
acid-green film lying flush on the floor. It splashes and squelches and can't hurt him. Then the
floor eases down in a long gentle slope into the first pool, so the green gets deeper gradually
instead of the floor dropping away. Players learn the acid is walkable before they meet a worm.

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `docs/tunnel/design.md`: §0, the bullet "The pools look like acid on purpose" (2026-11-21), and
  §1 Chamber 1
- `game/minigames/tunnel/scripts/acid_pool.gd` (geometry exports, `_feet_in_acid`, `_draw`,
  `_surface_y`, the wading squelch, the entry stalk), `footsteps.gd`
- `game/minigames/tunnel/scenes/chambers/chamber_1.tscn`: `EnvironmentWalls/FloorCollider`,
  `FloorBand`, `FloorLip`, `PuzzlesAndHazards/ShallowAcidPool`, `ShallowAcidGlow`, `Zones/HintWalk`
- `game/tests/tunnel_chamber1.gd`

## You may change
- `game/minigames/tunnel/scripts/acid_pool.gd`
- `game/minigames/tunnel/scenes/chambers/chamber_1.tscn`
- `game/tests/tunnel_chamber1.gd`, and a new `game/tests/tunnel_acid_puddle.gd` (+ `.tscn`, `.uid`)

## Do not touch
- Story docs, canon, `docs/`, `STATUS.md`, scene text.
- The deep pool (`AcidPool`, x ~1876–2580) and everything from the lamp hint (x 770) on.
- Other chambers' pools: chamber 2's `ShallowAcidPool` uses the same script, so any new export
  must default to today's behaviour.
- Never call `change_scene_to_file`.

## Decisions you need
- **The pools look like acid on purpose (Wesley, 2026-11-21).** Every pool is ankle deep; the acid
  never hurts, only the worms do, if you linger. Keep the acid look (green, glow, bubbles): don't
  make any of it read as water.
- **Today's geometry** (chamber 1): the player starts at x 0. The floor is flat to x 335, drops to
  y 31 by x 375 (a steep ~38° slope), is flat to x 625, and climbs back to y 0 by x 665. The
  shallow pool sits at x 500 (`half_width` 156, `bottom_half_width` 125, `depth` 24, no dense
  bed, entry stalk at x ~589 that warns after 1.25 s).
- **New geometry, starting values** (tune by eye, keep the intent):
  - **Puddle:** a thin acid film flush with the floor from about x 150 to the top of the slope.
    Visually the same acid (colour, surface shimmer, faint glow), but only a few px thick. Stepping
    in it squelches (the pool's wading squelch, or `footsteps.gd`'s surface override, whichever
    fits). No worms, no bubbling warning, no sizzle swell, and no warning ever starts here.
  - **Slope:** the floor eases from y 0 at about x 200 down to the pool bottom (y 31) at x 375,
    roughly 10° instead of 38°. The acid surface stays level across the slope, so it gets deeper
    as he walks down.
  - **Unchanged:** the pool bottom x 375–625, the right-hand slope 625–665, the entry stalk and its
    timing, the lamp hint at x 770, and everything after. The room is no longer, so the pacing
    holds.
  - The floor collider, `FloorBand` and `FloorLip` must keep one shared outline.
- **How to build it in `acid_pool.gd`:** today the left and right slopes share one width
  (`half_width - bottom_half_width`) and `entry_extension` lengthens both surface and bottom.
  Add what you need to give the left bank its own long, shallow slope and a flat film ahead of
  it (for example `left_slope_width` and `puddle_length` exports defaulting to 0 = today's shape),
  or make the puddle a separate small node. Your choice; report which.
- **The worm must not reach further up.** The entry stalk's reach and `_feet_in_acid` /
  `reach_margin` keep their effect: no warning can start while he is in the puddle or on the upper
  half of the slope. The "!" mark and the bubbling only happen where they do now.
- **Walking:** he walks the 10° slope with his normal walk/limp and no snag, slide or bounce,
  forwards and backwards. Hurry (Shift) works across it.
- **Gameplay values otherwise unchanged:** warn times, light hold, strike, lives, checkpoints.

## Steps (commit after each; tests must say 0 failed)
1. **Floor shape.** Reshape `FloorCollider`, `FloorBand` and `FloorLip` together for the new slope.
2. **Pool shape.** Give `ShallowAcidPool` the long left slope and the puddle (new exports or a
   node), drawn and sensed to match the new floor; move `ShallowAcidGlow` if it now sits off-centre.
3. **Puddle feel.** Squelch in the puddle; no hazard there.
4. **Tests.** Keep `tunnel_chamber1.gd` passing (update a constant only if the geometry change
   requires it, never to weaken a check). Add `tunnel_acid_puddle.gd`: walking from the start
   through the puddle and down the slope never starts a warning or the "!" mark; standing still in
   the puddle for 5 s starts nothing; standing at the entry stalk still warns as before; he walks
   down and back up the slope without getting stuck. Also confirm chamber 2's pool is unchanged.

## Running tests
`powershell -File tools/run_tests.ps1` must say 0 failed. Godot is not open: after editing a
`.tscn` by hand, run `godot --headless --path game --import` first. Add the `.uid` files Godot
generates for new scripts.

## Done when
- [ ] In chamber 1, a green film lies on the floor near the start, he squelches through it, and
      the floor eases gently down into the first pool.
- [ ] No warning or worm in the puddle or on the upper slope; the entry worm behaves as before.
- [ ] He walks the slope both ways without snagging.
- [ ] Chamber 2's pool and chamber 1's deep pool are unchanged.
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed

## Report back
What changed, in plain words, and how the puddle is built (exports or a node). The final x/y of
the puddle and slope. How to see it (F3 or F6 from the hub; chamber 1 is the first room after the
fall). Any question you stopped on.
