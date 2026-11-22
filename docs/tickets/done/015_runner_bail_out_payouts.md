# Ticket 015 — runner: the MC pulls Chip out, and the run pays what it earned

**For:** a Claude session (Sonnet)   **Written by:** Claude, 2026-11-21   **Status:** done 2026-11-21 (built by the scheduled resume run); reviewed 2026-11-22 (tests 35, 0 failed)

## Goal
A run never restarts and never says "RUN OVER". When the shields run out, the MC calls it: a
few seconds remain, slowed a little, with the rig smoking and the points amplified, and placeholder
bail-out lines play over it. Then a results card shows. The calendar pays what the run actually
earned (scaled per segment) instead of fixed amounts. The player can also turn back early.

## Read first
- `AGENTS.md`, `CLAUDE.md`, `STATUS.md`
- `docs/game_design.md`, THE RUNNER: SLOW MOTION AND THE SHUTTER (tier 3, the finale), FAILURE:
  NO RESTARTS, THE MC PULLS CHIP OUT
- `game/minigames/runner/`: `run.gd` (`on_player_hit`, `_end_run`, the HUD), `runner_segment.gd`
  (R restart, Enter continue, the result), `time_director.gd` (`finale_scale`, the tier 3 hook),
  `rev_up_chat.gd` (how chat lines show), `route_def.gd`, `routes/*.tres`
- `game/calendar/calendar_data.gd` (the three runner segments' `outcomes`),
  `game/calendar/calendar.gd` (`outputs_for`), `game/main/main.gd` around `outputs_for`
- the runner tests `game/tests/runner_*.gd`, and `game/tests/first_shot_campaign.gd`

## You may change
- `game/minigames/runner/` (scripts, `run.tscn`, `runner_segment.*`, `routes/*.tres`, new files)
- `game/calendar/calendar_data.gd` (the runner segments only), `game/calendar/calendar.gd`
  (`outputs_for` only)
- `game/tests/runner_*` and any other test that breaks because of this change
- `STATUS.md`, this ticket

## Do not touch
- Story docs, canon, the outline, `docs/game_design.md`, scene text.
- Main, GameState and the save format. Main already applies whatever `outputs_for` returns.
- Grazes, slow-motion tiers 1–2, fatigue, hazards, controls, rev-up, spectacle (except where
  this ticket says).
- Never call `change_scene_to_file`.

## Decisions you need (all numbers provisional, tuned in the director's playtest)
- **No restarts (the director, design doc).** When the player would die, the run does not
  restart; it shortens. Story progress never depends on score: any run that reaches the end
  counts as finished. Score only affects extras.
- **Three ways a run ends** (the result's `outcome`):
  - `"bailed"`: the shields hit zero. The MC calls it. This is **the burning finale**:
    - About **6 s** remain (`RouteDef.finale_seconds`). The timer shows them.
    - Slow motion tier 3: `director.finale_scale` about **0.8**, held for the whole finale and
      eased in over about 0.3 s. It beats tiers 1 and 2 only when it is slower, as now.
    - **Amplified points:** filming and snaps pay about **×2** (`RouteDef.finale_mult`). Grazes
      pay as normal.
    - Further hits cost nothing (no shield below zero, no second finale). Keep the shake and the
      flash so a hit still feels like a hit.
    - The rig smokes and burns: a placeholder smoke and fire particle effect on the player's
      vehicle, and the screen edge tinted a little warmer. No new art files.
    - The bail-out lines play over it (below).
  - `"complete"`: the route timer runs out with shields left. The MC turns back at the end of
    the route. Use the same finale seconds and the same tier 3 slow motion, but no fire and no
    ×2, and its own line set.
  - `"early"`: the player turns back early (step 4). Bank the points: a short finale (about
    **3 s**, no slow motion, no fire, no ×2) with its own line set. The burning-finale bonus stays
    with runs the MC calls.
- **Danger rises toward the end** so the pull-out lands at the most intense point. That is already
  `intensity()`; nothing new is needed unless the finale resets it. It must not reset.
- **Bail-out lines: placeholders.** The real sets are open (the director writes them). Put the
  placeholders in one place, in data (a `RouteDef` export or a small `bail_out_lines.gd`
  dictionary), keyed by set. Show them the way the rev-up chat does, or as subtitles low on the
  screen in the visor colour; pick whichever reads better while the player is still dodging.
  Sets:
  - `bailed_cut_short`: the shields went in the first half of the route.
  - `bailed_barely`: the shields went in the second half.
  - `bailed_huge`: the shields went and the score is high (more than about 1.5× the route's
    typical score; put that threshold beside the lines).
  - `complete`, `early`.
  For the three `bailed_*` sets, use the director's example from the design doc as the
  placeholder, copied exactly:
    MC: "Alright! That's as much as she can take."
    Chip: "No! Just a little more!"
    MC: "You ain't gonna take me along with your death wish, we're turning around!"
  For `complete` and `early`, write one plain placeholder line each, marked `[placeholder]`.
  No emoji.
- **The results card.** After the finale, the run stops (hazards gone or frozen, the rig
  coasting), and a card shows the outcome in plain words, followers and money earned this run,
  grazes, and best snap if one exists. "Enter or click to continue" ends the segment. No "R restart"
  in a release build. Keep R restart in debug builds only (`OS.is_debug_build()`), as a tester
  tool, and leave a debug-panel route to it if that is simple.
- **The result** stays `{outcome, followers, money}`, plus `grazes` (count), `snaps` (count) and
  `finale` (true when the burning finale ran). `outcome` is one of the three above. Old `"good"` and
  `"bad"` go away. Update every test that checks them.
- **Payouts.** Today the calendar pays fixed amounts by outcome and ignores the run's own numbers.
  Change it:
  - A runner segment gets `"pay": {"followers": k, "money": k}` in `calendar_data.gd`.
    `outputs_for` adds `int(result.followers * k)` and `int(result.money * k)` to the outputs.
    Segments without `pay` behave as today.
  - Pick each segment's scales so that a typical run (a bot or sim run that films normally and
    loses one or two shields) pays about what the old `"good"` amounts paid: perimeter about
    200 followers and $150, supply road about 60 and $70, sulfur pits about 260 and $220. Report the
    measured run totals and the scales you chose.
  - **Flags by outcome:** every finished run counts. `d03_frontline`'s `perimeter_filmed` flag
    moves to `outputs` (given on any outcome), so the story never depends on score. The
    `outcomes` dictionaries can stay for later extras, empty for now.
- **Out of scope:** hearts, repairs, the repair bill, the low-HP bonus and the garage (later
  tickets). The shot grades and the polaroid.

## Steps (commit after each; tests must say 0 failed)
1. **The finale:** zero shields starts the burning finale instead of ending the run; route time
   running out starts the `complete` finale. Tier 3 slow motion, ×2, smoke and fire, no extra
   shield loss.
2. **Lines and the results card:** placeholder line sets in data, shown over the finale; the card;
   Enter or click continues; R restart only in debug builds; the new result keys.
3. **Payouts:** `pay` scales in `calendar_data.gd`, `outputs_for`, `perimeter_filmed` moved to
   `outputs`, scales measured and set.
4. **Early bail-out:** hold a key for about 1 s to turn back early (the key is your choice: not
   A, D, W, S, Space, Shift or Q; say it in the HUD while held, with a small fill ring in the visor
   colour). It cannot start during the rev-up or the finale.
5. **Test.** Add `game/tests/runner_bail_out.gd` (+ `.tscn`). It checks that:
   - the third hit starts the finale with `bailed`, the run keeps going for `finale_seconds`, and
     further hits cost nothing;
   - filming during the burning finale pays about ×2, and grazes do not;
   - tier 3 holds the world slowed through the finale and wins over a weaker tier;
   - the timer running out gives `complete` with no ×2;
   - an early bail-out gives `early` and cannot start in the rev-up;
   - the right line set is picked for cut short, barely and huge;
   - `outputs_for` pays the scaled run totals and `perimeter_filmed` on every outcome;
   - R restarts nothing in a release-like run (if the test can fake that; otherwise say so).

## Done when
- [x] Losing the last shield never shows RUN OVER: the rig burns, the world slows a little, the
      lines play, points come faster, then a results card.
- [x] Finishing the route plays the calmer `complete` finale and the card.
- [x] Holding the bail-out key turns back early and banks the points.
- [x] The calendar pays the run's own followers and money, scaled; the perimeter flag comes on
      every outcome.
- [x] `powershell -File tools/run_tests.ps1` says 0 failed
- [x] committed; STATUS.md updated (what to check in the playtest)

## Report back
What changed, in plain words. How to see each ending in a run. The run totals you measured and the
pay scales you set. Every number you think needs tuning in the playtest, and any question you
stopped on.

## Build notes (2026-11-21)
- Steps 1-5 committed one each ("Ticket 015 step N"). Test: `game/tests/runner_bail_out` (66 checks).
- **Measured run totals** (a bot that keeps the viewfinder on the best subject in view all route and
  snaps whenever it can; shields unlimited, so every run is `complete`; 2 seeds per route):
  perimeter 27,647 followers / $6,638; supply road 20,795 / $3,730; sulfur pits 35,025 / $11,354.
  **Scales set** (`calendar_data.gd`, `PAY_*`): perimeter 0.0072 / 0.0226, supply road 0.0029 /
  0.0188, sulfur pits 0.0074 / 0.0194 (followers / money). A player films less than the bot, so a
  real run will pay somewhat under the old amounts.
- `RouteDef.typical_followers` (the bailed_huge threshold base) is set to those averages;
  `BailOutLines.HUGE_FACTOR` is 1.5. Since the bot is near-perfect, huge is hard to reach.
- Choices made: the bail-out key is **B**; the lines show as subtitles low in the centre in the
  visor colour (not the rev-up chat box); the finale counts world seconds, so at 0.8 speed it lasts
  about 7.5 real seconds; a click on the card counts only after 0.5 s (left click is also duck).
- R restart is debug-build only. No debug-panel route was added: it would mean editing Main or
  `ui/debug.gd`, outside this ticket's files; R on the keyboard still works in debug builds.
- The release-only R check is faked with `runner_segment.release_like`.
- `runner_bend`'s 600-frame replay now keeps the run live (it used to stop at three hits); its
  baseline is extended, and the first 11 entries are unchanged.
- To tune: `RouteDef` Finale group (6 s, 0.8, 0.3 s ease, x2, early 3 s / 1 s hold), the `PAY_*`
  scales, `HUGE_FACTOR`, `run.gd` `WARM_COLOR` and `COAST_DECEL`, `rig_fire.gd` particles.
