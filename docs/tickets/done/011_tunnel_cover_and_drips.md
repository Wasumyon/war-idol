# Ticket 011 — tunnel: guards behind the cover, blood drips on the worms

**For:** Codex (Astra)   **Written by:** Claude, 2026-11-21   **Status:** done (built 2026-11-21: A 0868185, 46d1d61; B 56fb3c5, ee3d510; checked by Claude; play check owed)

Two visual changes from a playtest. Neither changes gameplay: no rule, timing, collider or
detection check moves. Build part A, commit, then part B.

## Goal
A. In chambers 2 and 3 the guard walks *behind* the pillars and crates. He drops out of view
for a moment as he passes the cover you are hiding at, and you follow him by his light, which
shows behind the pillar and around its edges, never painted over the front of it.
B. Vent worms drip blood before they move. Vent grates drip from the grate's lower lip while the
worm inside is dormant, and tubeworm clusters drip from their plumes while grown.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/tunnel/design.md`, section 0: the two bullets dated 2026-11-21 (the decisions below repeat them)
- `game/minigames/tunnel/scripts/`: `enemy_guard.gd` (`_build()`, `_update_visual()`),
  `player.gd` (`set_hidden()`: hiding drops him one `z_index` below where the chamber placed
  him), `spotlight_sweep.gd` (pillars on `light_mask` bit 2), `tubeworm_cluster.gd` (`_draw()`,
  batched mesh), `vent_lunger.gd` (`_draw()`), `passage_vent.gd` (extends the lunger; `Phase`)
- `game/minigames/tunnel/scenes/chambers/chamber_2.tscn`, `chamber_3.tscn`
- the tunnel tests: `game/tests/tunnel_*.gd`, `tunnel_visual_pass.gd`

## You may change
- `game/minigames/tunnel/scripts/enemy_guard.gd`, `tubeworm_cluster.gd`, `vent_lunger.gd`,
  `passage_vent.gd`
- `game/minigames/tunnel/scenes/chambers/chamber_2.tscn`, `chamber_3.tscn`
- `game/tests/tunnel_*` (update, and add the test below)

## Do not touch
- Story docs, canon, `docs/tunnel/design.md`, scene text.
- Chamber 4's catwalk guards (`catwalk_guard.gd`) and the searchlight's own drawing.
- Any gameplay value: patrols, speeds, sight ranges, catch times, hide zones, colliders, worm
  growth/retract rules, vent hearing and strike timing.
- Never call `change_scene_to_file`.

## Decisions you need
- **Guards walk behind the cover (Wesley, 2026-11-21).** Draw order, back to front:
  backdrop → guard (body and both beam glows) → pillars and crates → player, hidden or not.
  - The guard's "?"/"!" label stays above the pillars, so a catch is always readable.
  - The guard's lamps (`LanternLight`, `BeamLight`) must not light the front of a pillar. Chamber
    3's pillars are already on `light_mask` 2 and the guard's lights cull mask 1, so check this
    rather than assume it; give chamber 2's cover the same treatment.
  - Chamber 2: the hide pillar (`Backdrop/Pillar2`, `PillarFace2`, at x 1155–1285, the one
    `Zones/HidePillar` sits on) and the crates (`Backdrop/Crates`, `CrateTop`) move in front
    of the guard. The other chamber-2 pillars may move too, for consistency, but nothing in the
    backdrop (back wall, alcove, strips, beam, ceiling) does. The alcove stays recessed: the guard
    walks in front of it.
  - Chamber 3: all five pillars (the `Pillars` node) end up in front of both `BridgeGuard`s.
  - Every guard is on the far side of every piece of cover, always. Never in front of one pillar
    and behind another.
  - The deck, trusses and floor (chamber 3's `EnvironmentWalls`, `z_index` 2) keep drawing where
    they do now. If the new order puts a guard's feet behind the deck in a way that looks wrong,
    stop and report rather than restructure the floor.
  - Gameplay is unchanged: hiding is a state, the guard already cannot see or touch a hidden
    player, and pillars are not sight blockers. Don't add one.
  - Don't resize the pillars: chamber 3's `shadow_spans` match them. How long he is out of view
    gets tuned at the play check.
- **Vent worms drip blood (Wesley, 2026-11-21).**
  - Colour: dark arterial red near `Color(0.45, 0.02, 0.04)`, with a small bright wet highlight
    on each drop. The highlight (and only it) ignores the room's darkness (`LIGHT_MODE_UNSHADED`
    or equivalent), or the drops vanish on dark rock. The drops must not cast light or count as
    a light source for anything.
  - **Vent grates** (`vent_lunger.gd`, so both `passage_vent.gd` and chamber 0's lungers get it):
    1–3 drops form on the grate's lower lip, swell, fall a short way and splash into a small
    dark stain below the hole. One drop every 1–2.5 s per grate, randomised from `random_seed`.
    A passage vent drips only while `DORMANT`; it stops while it warns, strikes and cools down.
    Lungers drip whenever they are not lunging.
  - **Tubeworm clusters:** drops fall from a few plume tips (not every stalk) only while
    `growth` is above about 0.8, and stop as soon as light makes them pull back; a stain on the
    rubble fades in while they are grown. Build the drops into the existing batched mesh
    (`_mv`/`_mc`/`_mi`) so it stays one draw call; the unbatched path may get a plain version.
    Respect `redraw_fps` and the off-screen cull.
  - Add exports to turn it off and tune it: `drip_enabled` (default true), `drip_interval`,
    `drip_color`. Defaults as above.
  - The highlight drawn unshaded is the one visual exception; everything else in the worms
    stays lit by the room as now.

## Steps (commit after each; tests must say 0 failed)
1. **Draw order in chamber 3.** Rework the `z_index` of the guards (root, glows, label) and the
   `Pillars` node so the order above holds, the player in front of the pillars hidden or not.
2. **Draw order in chamber 2.** Move the hide pillar and the crates out of `Backdrop` into a
   node in front of the guard (keep their names and polygons), set their light mask, check the
   guard's lights skip them.
3. **Grate drips** in `vent_lunger.gd`, gated by phase in `passage_vent.gd`.
4. **Cluster drips** in `tubeworm_cluster.gd`.
5. **Tests**, one per part, each added with its part. Part A (after step 2):
   `game/tests/tunnel_cover_order.gd` (+ `.tscn`): in chambers 2 and 3 every guard's sprite and
   glows draw behind every cover polygon and the player draws in front of them, hidden and not
   hidden (compare effective `z_index`, including `z_as_relative`), and the label draws above the
   cover. Part B (after step 4): `game/tests/tunnel_drips.gd` (+ `.tscn`): a passage vent reports
   drips only while dormant; a cluster reports drips only while grown, none while lit. Expose a
   small read-only drip count or flag for the test.

**Two builders.** Part A (steps 1, 2 and its test) and part B (steps 3, 4 and its test) run as
separate builds, one after the other. Each touches only its own part's files. Claude updates
`STATUS.md` and this ticket's status after review; builders leave both alone.

## Running tests
Codex's sandbox can't write `%APPDATA%`. Before running tests:
`New-Item -ItemType Directory -Force "$env:TEMP\godot_appdata"; $env:APPDATA = "$env:TEMP\godot_appdata"`,
then `powershell -File tools/run_tests.ps1`. Add the `.uid` files Godot generates for new scripts.

## Done when
- [ ] In chambers 2 and 3 a guard passing a pillar or the crates disappears behind it; his beam
      glows behind and around the pillar, not over its face; his "?"/"!" stays visible.
- [ ] The player draws in front of the cover, hiding or not.
- [ ] Vent grates drip red while dormant and stop when they wake; worm clusters drip while grown
      and stop in the light; the drops show in the dark rooms.
- [ ] No gameplay value changed (the diff touches no patrol, sight, catch, hide, collider or
      vent/worm timing numbers).
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed; STATUS.md updated (add both to the tunnel play check)

## Report back
What changed, in plain words, and which `z_index` each layer ended on. How to see it (F3 or F6
from the hub, then the chamber). Any question you stopped on.
