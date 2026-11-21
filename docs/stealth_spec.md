# The stealth minigame — spec

**Working design, 2026-11-20.** Build steps 1–3 are in the prototype. Q already freezes movement
and shows the full overlay. Guard chase types, their readability, and the search and recovery
rules were settled with the author on 2026-11-20 (§3, §4, §6). The next build work is tickets
006 and 007 (§11), then target selection and takedowns. Numbers are still playtest values. Project: root `game/`,
folder `game/minigames/stealth/`. Sources: the bible (Act 3, the heist), `outline.md` beats 16, 18, 27–28, 35,
38, 39, canon 8 and 11, `game_design.md`, `main_spec.md` §3 and §5. Replaces the
provisional note `boundarypush/heist-escape-minigame.md`.

Reference for feel only: the exploration layer of GFL2's Boundary Push (move one leader in real
time, read detection ranges, pick off exposed targets, noise draws the rest). Nothing of that
game's maps, units, names or interface is reused, and there is no battle layer behind it.

## 1. What it is

A short real-time sneak on foot. The player steers the narrator through a guarded space, reads
overlapping patrols, and peels the defence back in layers: bypass, distract, disable, knock out.
Clearing guards is never required. It is used two ways:

- **Story maps** at the outline's stealth beats, with a fixed objective.
- **The job** — a repeatable hub offer, the on-foot alternative to the runner: sneak in, take
  enough pictures to meet a quota, get out, get paid.

A map is 5–10 minutes. Depth comes from a small number of abilities against the layout, not from
map size.

### The first formation

Give the player a safe spot overlooking three guards and a goal they can see. One sentry
watches the approach to the goal. A second guard watches that sentry. A third watches the
second guard, but nobody watches the third guard's back. Space them so that a clean approach
to the third guard also puts the takedown outside the other two guards' hearing.

The player presses Q, looks from guard to guard and spots the exposed third guard. Removing
him takes his sightline off the second. Peeling the second opens a path behind the sentry.
From there the player can reach the goal or remove the last guard for a safer trip back.
The first playtest question is whether the player can point to the opening and explain why
it works before taking the first guard down.

Teach this small formation before the heist. In a later room, a passing patrol might briefly
leave a guard exposed, or a planter might let the player cut a sightline themselves. In the
heist and escape, combine familiar rules in denser rooms. An optional side route can hold
intel, a useful item or valuables to sell. The extra reward or a clear flank can make one
more guard worth peeling after the route to the objective is already open.

### Laying out a room

Use rocks and barriers to give routes readable shapes. A row of barriers might close one
approach and leave a gap around its end. A designer can align props to a grid while the
player moves freely around them. Leave some objects off the main routes. A rock beside
an open path can hide a pickup and give the player a reason to look behind it.

## 2. Decisions

| question | decision |
|---|---|
| Where it appears | Story beats and a repeatable free-slot job |
| Control | One leader (the narrator) in real time; crew are abilities, not bodies |
| Detection | A confirmed sighting starts pursuit on the same map. A witnessed takedown costs one heart total, even when multiple sentries fire (§4). The prototype still returns a caught player to a checkpoint. |
| Takedowns | Knockout only, always, before and after the reveal |
| Pictures | An aim-mode action: Q, click the subject, it snaps. No hold. The snap makes noise |
| Overlay | Real time shows guard facing and filling meters; Q shows everything. On a debug toggle to compare |
| Character abilities | Only while that character is in the party |
| Bought items | Run improvements and consumables come from the shop |
| Kathay | Remote hacks by default; a body you escort at beats 16 and 18; sets and disarms traps |
| View | 3D, isometric by default, with a top-down camera on a debug toggle to compare |
| Minimum clear | A few successful snaps clear a map; with them the player can bail out at any respawn point (§12) |
| Guard chase types | Three: sentry (shoots), melee (chases, stops at cover), charger (dashes, then recovers). Drones reuse the same types (§6) |
| Reading a guard's type | Body silhouette plus a visor type tag in Q; Q draws lines of fire and run paths (§3, §6) |
| Movement noise | Only sprinting makes footstep noise; crouch is automatic in low cover (§3) |
| Contact | −1 heart; at zero hearts, back to the checkpoint (§6) |
| Bodies | Removed after a takedown (§4) |
| After an alarm | Faster detection that fades over time; a woken sleeper stays awake at his post (§6) |

## 3. Moving and being seen

- **Move:** WASD. Walking is silent (below).
- **Crouch is automatic** (decided 2026-11-20, author). There is no crouch key. Walking into
  low cover (crates, barriers, a bush) crouches the narrator: his pose changes, he moves at
  crouch speed, and the cover hides him from cones beyond it. Walking out stands him up.
  Replaces the prototype's Ctrl/C crouch key.
- **Sprint and stamina** (author, 2026-11-17: you can't run all the time). Hold Shift to run:
  faster, and the only movement that makes footstep noise. It drains a stamina bar. When the bar is empty he drops to a walk
  until it refills. *(proposed)* It refills while walking, faster while crouched or still. A rest
  buff can give extra stamina for one map (`game_design.md`, REST).
- **Sight:** an attentive guard has a vision cone drawn on the floor. Standing in it fills that guard's
  detection meter; it fills faster the closer you are and drains when you leave. Walls block it.
  Low cover blocks it while the narrator is crouched in it, which is automatic.
  Cone shape is part of a guard's type: a soldier has a forward wedge, and a drone can have a
  wide or round field (reference: Boundary Push's drones).
- **Height:** on high ground you are hidden from guards below. A guard on high ground does not see
  the floor below unless he is already alerted.
- **Concealment:** patches (steam vents, sulfur fog, hanging tarps) hide anyone inside them.
- **Hearing:** Q shows hearing range as a fainter arc than sight. Sound alone raises a guard
  to yellow at most (§6), never to red.
- **Footstep noise: sprint only** (decided 2026-11-20, author). Walking and crouching make no
  noise. Sprinting makes a small red dashed noise outline around the narrator, so stamina and
  noise are one choice. Deliberate actions (snap, shot, takedown) make noise as below. Soft
  soles shrink the sprint outline. Kathay as an escort makes noise while walking (§7).
  Replaces the prototype's walk and crouch footstep noise.
- **Noise:** an action's noise is a **red dashed outline** on the floor with a sound symbol,
  centred on whoever makes it and shown in aim mode before you commit. On the action, a soft
  white ring travels outward from the centre and stops at that outline. A conscious guard inside
  hears the action, even if the source is outside his sightline. A mobile guard may investigate
  the sound's origin. A stationary sentry holds his post and can turn to face it. Deliberately
  drawing that sentry's attention can open the lane he was watching. Q marks who would hear.
- **Guard routines:** a patrol opens and closes gaps as it walks. A stationary sentry can cover
  one narrow lane from a distance. An inattentive guard might have only a short area of vision.
  A sleeper can start with no sight at all. Both can become threats when disturbed. At yellow,
  a guard on post can gain a longer, focused cone, including one who had no cone at rest.
  A sleeper is easy to reach when isolated, but a nearby guard can hear the takedown.

The cones, circles and meters are the AR visor's overlay. That satisfies "no HUD without an
instrument" (`game_design.md`) and gives the reveal something to take away (§10).

**What the overlay shows when** (decided 2026-11-16, to be confirmed in play):

- **In real time:** each guard's facing (a short marker on the floor) and his status mark
  (below). While a guard chases or recovers, a stamina bar shows over him (§6). Nothing else.
- **Status marks** (decided 2026-11-20, author; reference: Boundary Push). A suspicious
  (yellow) guard shows a **?** over his head with a bar under it that fills as his meter
  rises. A guard who has confirmed a sighting (red) shows a red **!** triangle. The marks
  replace the bare meter as the main real-time read.
- **In aim mode (Q):** the full picture — vision cones, hearing arcs, noise outlines, and which
  guards an action would alert. Each guard also carries his **type tag**, a small visor icon
  for sentry, melee or charger. Q also draws how he would chase: a sentry's **line of fire**,
  cut off where a solid object blocks it, and a dashed **run path** for melee guards and
  chargers that ends where he would stop (§6). The run paths are an experiment (Boundary
  Push doesn't have them). Keep them if playtests show they help.
- **Before confirming a takedown:** show a warning bar above the narrator if another guard
  would react. Draw a slowly pulsing arc from each responding guard toward the narrator.
  The bar names the predicted consequence in plain words, such as “Will wake a guard” or
  “Sentry will retaliate · −1 heart” under the proposed retaliation rule (§4). Hearing
  alone can wake a sleeper or draw attention (§6).
  Update the bar and arcs as the player cycles targets. Clear both when nobody would react.
- This is one exported setting on the segment root, switched from the Debug layer, with three
  values: `always` (cones in real time too), `facing` (the default above) and `aim_only` (nothing
  in real time, not even facing). Play all three on the first map, then keep one (§11 step 8).
  The risk with `aim_only` is that the best play becomes tapping Q every two seconds.

## 4. Aim mode and actions

One trigger key (Q) **stops the world** and opens aim mode. Everything in range lights up with
what can be done to it and the noise circle it would cause. Pick a target, pick the action,
confirm; the world resumes and the action plays. Leaving aim mode costs nothing.

Aim mode is for everything: crew abilities, items, planning and **pictures** (§5). There is one
way to act — stop, pick, confirm — and nothing is done by holding the mouse on a target.

Actions on a target:

| action | who | effect | noise |
|---|---|---|---|
| Knockout shot | Langley | One guard down. Fails on a guard in cover | Medium, at the target |
| Barrel shot | Langley | Sulfur-gas barrel bursts; everyone in the cloud is knocked out, the narrator included | Large |
| Distraction | Chip | Her drone or a hijacked speaker pulls guards to a point for a few seconds | Chosen by the player |
| Open / blind | Kathay | Opens a locked door, or blinds a camera or turret for a while | None |
| Trap | Kathay | Sets a trap on a marked point, or disarms one in the way. Spends her resource | Small |
| Takedown | the narrator | Knock out a guard from behind at arm's length | Small |
| Picture | the narrator | One shot of a subject in line of sight and in lens range (§5) | Medium, at the narrator |
| Gas canister | item | Thrown; a small knockout cloud | Small |

A confirmed takedown resolves as previewed. If several sentries witness it and have a clear
shot, the target goes down and all those sentries visibly fire. Their immediate retaliation
costs **one heart total**. Extra shots can visibly miss. Losing a heart starts a short
invulnerability period shared across incoming attacks, giving the player time to move.
Tune its duration in the chase room. This witnessed action counts as a confirmed sighting. The player keeps
control and can flee on the same map. Ordinary exposure still has the §6 detection charge.
A guard who only hears it reacts to the noise. Taking physical cover and being watched by
another guard are separate risks. Cover can spoil Langley's knockout shot. A witness can
spot the narrator even when the knockout itself succeeds. Knocked-out guards stay down for
the rest of the map. **Bodies are removed** after a takedown, as in the reference game
(decided 2026-11-20, author). Nobody finds them, so the takedown's witnesses and noise are
the whole risk. This drops the earlier design's discovered-body suspicion.

### Field tools and escape routes

Smoke bombs and Io foliage planters are single-use items found on the map. Give a player a
reason to notice where they could use one on the way in. On the way out, they might already
have prepared the route, or recognize the opportunity with a guard on their heels.

- A planter completes a row at a spot laid out by the map designer. The empty site gives
  no cover. A completed row blocks sight through it, so the player can cross on the far side
  or cut one guard's view of another. It can be deployed during pursuit in time to escape.
- A smoke bomb gives someone caught in the open a chance to break sight and change direction.
  Smoke placement, reach and duration are still to be tried.
- Other terrain and tool ideas include a ladder to a different approach, a door the player
  can close behind them, or caltrops to slow a pursuer. Choose tools to suit the room.

## 5. Pictures

- A picture is an aim-mode action (§4). Press Q, click a **subject** that is in line of sight and
  within lens range, and the shot is taken when the world resumes. There is no focus ring and no
  holding. *(Changed 2026-11-16 from hover-and-hold in real time.)*
- **The snap makes noise** (shutter and flash) by the rule in §3: its red outline, centred on the
  narrator, shows in aim mode while the subject is under the cursor, so you know who will hear it
  before you click.
- The risk is where you stand, not how long you wait: lens range forces you close, the outline
  decides who hears, and distance to danger (below) pays for nerve.
- Each subject — a guard post, a machine, a document, a room — holds a fixed number of **shots**
  and is exhausted after that. Exhausted subjects are marked.
- **Distance to danger** multiplies a shot's worth: the nearer an un-alerted guard's cone is to
  where you stand, the more it pays. A shot taken from safety pays the base value.
- Shots are **banked at checkpoints** and at the exit. Getting caught loses the unbanked ones.
- In the job, the map ends at the exit; the payout depends on banked value against the quota.
  Story maps may carry subjects too (the evidence in Beat 38 is one) but have no quota.

### The job in the fiction

The job is **collecting dirt**, not streaming. The crew photographs fortified positions — the
Ministry's side or the enemy's — and sells the pictures to dark buyers. Nothing goes on the
channel.

- **It pays a lot of cash and little or no Hype or followers.** The runner is the reverse. A
  free slot is a choice between money and audience.
- **The Ministry must not find out.** Being caught on a job is worse than a lost payout: catches
  and alarms on Ministry-side maps feed a trouble flag *(proposed: a Ministry visit, a fine, a
  search of the garage)*, the way the dials' dangerous ends do in `game_design.md`.
- Subjects are what a buyer wants: gun positions, stores, rosters, who meets whom.
- **How the job opens: the loanshark** (author, 2026-11-15; scene not yet placed or written).
  Chip has borrowed from shady lenders. The first payment is made, and the collector — calm, and
  an automaton — produces a clause with compound interest. The narrator threatens him and gets
  nowhere. The collector shows a holodisc: coordinates and the schematics of a base. Do this job
  for his master and the debt is forgiven. That job is the **first stealth map**, scripted, and
  finishing it unlocks the repeatable job offer in the hub.
  - Calendar: a scripted VN segment followed by a `stealth` segment in `story` mode; its
    `outputs` clear the debt and set the flag the job offers require.
  - This answers `game_design.md` open question 3 (the loanshark softlock): the debt is paid
    in service.
  - *(Reconciled 2026-11-17, author: two creditors. The "shady lenders" are the bank that lent
    the startup money; the loanshark acts for a mysterious client who pays off the rest. So the
    job is not debt forgiveness: it is the favour owed for the buyout, the audition. The
    compound-interest clause belongs to wall 2's interest fakeout.)*
  - The calm automaton collector is the loanshark's **servitor** (author, 2026-11-17). The
    loanshark doesn't like to dirty his hands unless he must, or out of respect or intrigue, so
    the collector handles routine business and the loanshark only appears in person when it
    matters (the buyout, the minimum-clear sneer).
    The servitor is called **Debtobot 4000** (author, 2026-11-18).
  - **Updated flow (author, 2026-11-18).** Wall 1: the buyout, nothing asked yet. Days 6-10:
    the audition appears in the mission menu as an optional event; the **holodisc** (coordinates
    and base plans) is handed over there, as the briefing. Refuse it and at wall 2 it is forced,
    with the interest fine print. Take it and wall 2 reads as a passed test: the interest still
    hits, Debtobot congratulates you (scaled to performance), and the player can press for
    information. After wall 2 the jobs come as special missions to pay down the debt or defer
    the principal; each next offer stays open, Debtobot snickers to try the legitimate way
    (impossible), and the job is forced before the following wall. Spacing is for playtesting.
  - **Facility names** (author, 2026-11-18): dark, mythological. The audition's target is
    **ARGUS**. *(Updated 2026-11-20, author.)* The story raids
    are ARGUS → **ANANKE** → **LETHE**, kicking off in the last third of the game (outline
    Beats 28A, 36A); LETHE ends in the runner getaway. The repeatable job's smaller facility
    is **CHARON**, with a pool for more: CHRONOS, TITAN, CHAOS, the three
    Furies (ALECTO, MEGAERA, TISIPHONE). The minor raids are repeatable (author,
    2026-11-21); the story facilities are raided once, in the story only. Open: PLUTO's place.
- *(mine)* After that the buyer is most naturally the info dealer — Ottenok, then Kathay — or the
  loanshark's master again. Not decided.

## 6. The alarm

- **Blue, relaxed.** The guard follows his ordinary routine. Entering his sight starts a
  visible charge toward full detection. The player has time to react.
- **Yellow, attentive.** A partial sighting or an audible action can draw attention. Break
  sight during the charge and the guard stays yellow for a while before relaxing to blue
  (playtest value; start at about 6 seconds). His **?** mark shows how close he is to red.
  A lone investigator leaving a post can open a route the player can use immediately.
- **Red, confirmed sighting.** A guard must spot the player long enough to fill the meter.
  The area alarm draws a response to the last sighting. The player keeps control and flees
  on the same map. At high alert a gap may still open, but crossing takes quick timing.
- **Losing pursuit.** Once sight breaks, guards search the last known position. The player
  can wait them out, take another route or move through the gap they leave. When the search
  ends, surviving guards resume their usual posts or routes.
- **A woken sleeper stays awake at his post** (decided 2026-11-20, author). After the search
  he goes back to the spot where he slept and stands there as a sentry, facing the way he
  lay, with a short cone. He doesn't sleep again and doesn't start a patrol. This is the
  default. The author leaves room for guards to behave differently by alarm level, guard
  type or difficulty, for example a sleeper who gains a patrol on a hard map. Variants are
  designed per map and are still open.
- **Cost of an alarm: crisis fades** (decided 2026-11-20, author). Each alarm raises crisis,
  which makes every detection meter fill faster. Once the search ends, crisis wears off over
  time (playtest value; start at about one level per 45 seconds without a new alarm) until
  it is back to zero. Guards' routes return to normal at once. This replaces the prototype's
  crisis, which lasts for the rest of the run. Whether the job's payout multiplier also drops
  per alarm is open.
- **Contact: −1 heart, then checkpoint** (decided 2026-11-20, author). A melee hit, a
  charger's hit or a sentry's round costs one heart and starts the shared invulnerability
  period (§4), so the player can break away. At zero hearts the narrator goes back to the
  last checkpoint, loses unbanked shots (§5), and his hearts refill. Crisis is kept, and it
  keeps fading as usual. Story maps do the same unless the beat scripts otherwise. Starting
  hearts: 3 (playtest value; a shop or rest buff may add one).
- Story maps have no fail state beyond the checkpoint, unless the beat scripts one.

### How guards pursue

Every guard has one of three **chase types**. The type decides what he does at red. Blue
and yellow behaviour (patrol, look, investigate) is the same for all three.

- **Sentry (ranged).** He holds his position and shoots when his line to the narrator is
  clear. Any solid obstacle between muzzle and narrator stops the shot, so rounding a rock
  can protect the player even while the sentry is still on alert. He fires short bursts by
  the rules settled for Tunnel's catwalk guard (decisions log 2026-11-17): the first round
  always misses at the narrator's feet. Rounds are near-instant tracers, not dodgeable
  bullets. His aim trails where the narrator was and tightens each round. Reaching cover
  ends the burst. One burst never takes the narrator from full hearts to zero.
- **Melee.** He runs at the narrator while his stamina lasts. When sight breaks he stops at
  the cover nearest the spot where he lost the narrator and holds there, looking. The player
  can circle around him for an exposed knockout shot or a takedown.
- **Charger.** He dashes past the last sighting for a short distance, then takes the nearest
  cover to recover stamina. Watch for the quick return run once he has recovered. Crossing
  open ground exposes him to a knockout shot. His stamina bar is the read: the moment it
  runs out is the moment to act.
- Chase distance, stamina size, drain and recovery time are playtest values.

**Drones reuse the types** (decided 2026-11-20, author). A drone is a body on one of the
three behaviours: a gun drone is a sentry, and a fast drone is a charger whose stamina is
battery and who docks or hovers to recharge. Not every guard is humanoid, so the rules
never depend on human-only animation.

**Reading the type** (decided 2026-11-20, author):

- **Silhouette first.** Each type has its own body and gear: rifle and a planted stance for
  the sentry, a baton or blade for the melee guard, a heavy runner's build for the charger,
  and distinct drone shells. The body still reads after the EMP, when the visor's tags are
  gone (§10, the overlay after the EMP).
- **Visor tag in Q.** A small type icon over each guard in aim mode.
- **Q draws the chase.** A red line of fire for sentries, cut off where it is blocked, and a
  dashed run path for melee guards and chargers, ending where he would stop (§3). This is an
  experiment to playtest.
- **The stamina bar** shows over a guard in real time while he chases or recovers, then
  hides. No body-language animation is needed for tiring, so drones and humans work alike.

**Teaching the types** (decided 2026-11-20, author). A chase happens only when the player
slips, so the game can't count on the player failing in a teaching room. Two ways:

- **Watch a safe chase.** Before the player meets a type, show it chasing something else:
  Chip's distraction drone, a rat, or a colonist. The player sees the behaviour without
  being the target.
- **A scripted spot** where the story earns it. A beat gets the narrator seen on purpose
  (for example during the audition at ARGUS), and that chase is the lesson. Write it only
  where the fiction carries it.

The jam build's chase test room is a test bed for tuning, not a teaching room.

## 7. The party

Character abilities exist only while that character is with the crew on that day. The segment's
`args` name the party; the calendar sets it per beat and the job offer derives it from flags.

| who | from | ability |
|---|---|---|
| The narrator | always | Moves, takedown, the camera |
| Chip | always | Distraction |
| Langley | Beat 26 (reorganised crew); earlier where a beat places her | Knockout shot, barrel shot. Limited rounds per map |
| Kathay | After she takes Ottenok's chair (Beat 26) | Remote: open / blind, limited uses. Traps where a map marks points, limited by her resource |
| Kathay, escorted | Beats 16 and 18 only | A body that follows the narrator, makes more noise than he does, and can be told to wait. She can still set and disarm traps |
| Aysel | Beats 38–39 | Her access: some doors and guards let the party pass *(proposed)* |

**Shop items** improve a run and belong to nobody: gas canisters, soft soles (smaller footsteps),
a quieter shutter, a longer lens (more lens range), extra rounds for Langley, extra
resource for Kathay. They join canon 11's shop lines as personal gear and streaming gear.

## 8. View

- 3D, orthographic camera, fixed isometric angle. Walls between the camera and the narrator fade
  or cut away.
- Grey-box rooms and capsule or chibi stand-ins first. Characters sit behind one scene each so
  the modeller's work replaces them without touching the game.
- The camera is a rig with two presets, isometric and top-down, switched from the Debug layer.
  Build the first map, play both, then keep one. Recommendation: isometric, because characters
  and height read better; top-down only wins if cones behind walls prove unreadable.

### The map *(proposed 2026-11-21, Claude; discussed with the author, not settled)*

Reference for feel: a full-screen holographic map that starts isometric, tilts to top-down as
you zoom in, and lights up a room under the cursor. Stealth maps are small (5–10 minutes), so
we take the cues (the tilt, the hover, the visor look) without a full map screen.

**When a map earns its place**, measured in screens at the play camera's zoom:

| map size | what the player gets |
|---|---|
| Fits in about 1.5 screens | No map. The play camera already shows it |
| About 2–4 screens (most of our maps) | **Zoom out in Q.** Aim mode already stops the world; the mouse wheel pulls the camera back and tilts it from iso to top-down over the whole map. Plus the briefing map (below) |
| Over about 4 screens, or several floors | A real map screen. Not planned |

The map exists to answer: where are the exit and the objective, where is the nearest
checkpoint to bank shots (§5), which subjects are left, and where the side routes go. If a map
answers none of those off screen, it doesn't need one.

- **The briefing map.** Before a map, show its layout as a hologram. The fiction already has
  one: Debtobot's holodisc with the base plans (§5), and Kathay's planning once she holds the
  chair. It shows layout, exit, known subjects and checkpoints, not guards.
- **No live guards on the zoomed-out view.** It shows layout and what the visor has marked:
  visited rooms bright, unvisited ones dim or dashed, guards only at their last-seen spot.
  Reading guards stays the job of the play view and Q.
- **The twist.** Hovering a room shows the visor's label. Before the reveal it can name a
  colonist space as something hostile; after it, the real name or glitched text, as the
  dossier does (`dossier_spec.md`). After the EMP (§10) the hologram is degraded or Kathay's.
- The same widget can serve the hub's colony map (`game_design.md`) and the tunnel's progress.

**Defaults** (playtest values):

- **Tilt:** iso is about 30° down, 45° yaw. It follows zoom over a range, not a threshold:
  full iso up to 1.5× zoomed out, full top-down from about 2.5×. Heights flatten to 0 in
  top-down. Briefing and hub maps are 2D (`Polygon2D`/`Line2D` from map data, under a
  `Node2D` whose transform lerps between an iso matrix and identity). The Q zoom-out reuses
  the 3D camera rig (§8), which already has both presets.
- **Zoom:** about 1×–4×, or 3–4 steps; about 1.2× per wheel notch, toward the cursor; eased
  at about 10–15 per second.
- **Pan:** drag with the left mouse button, plus WASD; clamped with a soft margin; one key
  recentres on the narrator.
- **Icons and labels keep their screen size** at every zoom and in both views. Only the
  geometry scales.
- **Hover:** hit-test the room's polygon, not its box. Respond within a frame; fade in
  80–120 ms, out 150–200 ms. The outline goes from 1 px to 2 px and the fill from about 15% to
  35% opacity, with a faint glow. The label shows after 150–250 ms of rest, beside the cursor
  and kept on screen. An optional soft tick, rate-limited.
- **Open and close:** 0.2–0.3 s. A visor "boot" flicker (0.3–0.5 s) once per session at most,
  or skippable.
- **Look:** three colours (base line, highlight, icon accent) from the visor's palette, the
  same one as the cones. 1 px lines at native resolution, integer scaling, 8 or 16 px pixel
  font, a grid backdrop at 10–20% opacity, a legend always on screen. The narrator's marker
  pulses at about 1 Hz; the objective blinks.
- **Accessibility:** never colour alone (pair it with outline weight or an icon); a
  reduce-motion setting skips the tilt and the flicker.

## 9. Segment contract

A `minigame` segment like the runner (`main_spec.md` §5). Root scene
`res://minigames/stealth/stealth.tscn` with `signal finished(result: Dictionary)` and `func begin(args)`.
It never changes scene, advances the day, or writes the save.

`args`:

| key | meaning |
|---|---|
| `map` | which map scene to load |
| `mode` | `job` or `story` |
| `party` | list of ids: `chip`, `langley`, `kathay`, `kathay_escort`, `aysel` |
| `quota` | job only: the banked value that counts as met |
| `items` | consumables carried in |

`result`:

| key | meaning |
|---|---|
| `outcome` | `clean` (no alarm), `loud` (one or more alarms), `short` (job left under quota) |
| `footage` | banked shot value |
| `alarms`, `catches`, `knockouts` | counts, for outputs and later scenes |
| `flags` | story flags a map sets (a subject filmed, an optional room reached) |
| `items_used` | so `GameState` can deduct them |

The calendar's `outputs` choose a set by `outcome`, as the runner's do by `capture` / `miss`.
Knockouts do not feed Bloodlust.

Files: `game/minigames/stealth/stealth.tscn` and `.gd` (the segment root), `guard.gd`, `player.gd`,
`subject.gd`, `noise.gd`, `aim_mode.gd`, `camera_rig.gd`, `maps/*.tscn`. Maps are data: guards
with patrol paths, subjects, cover, concealment, checkpoints, exit, barrels, trap points.

## 10. Open points

- **Executing a peel.** Should an exposed rear takedown be one immediate, reliable input?
- **Guard behaviour variants** (§6). The default for a woken sleeper is set. Which maps,
  alarm levels, types or difficulties change it, and how, is open.
- **Run paths in Q** (§3, §6): an experiment. Keep them, or drop them, after the chase room
  playtest.
- **Which safe chase teaches each type**, and which beat (if any) carries a scripted spot
  (§6, Teaching the types).
- **The job's payout after an alarm**: whether the payout multiplier also drops (§6).
- **Drone list**: which drones exist and which chase type each one uses.

- **The job's loose ends** (§5): who the dark buyers are, what the Ministry trouble event is, and
  what "the enemy's fortified areas" look like through the visor before the reveal — a colonist
  position rendered as a nest, whose pictures would mean something else afterwards.
- **The overlay after the EMP.** Cones and circles are the visor's. In beats 35–39 the visors
  are dead or untrusted. Either Kathay's intrusion supplies the overlay, or the late maps run with
  less of it. Story decision.
- **Aysel's ability** and whether she is a body on the heist map.
- **The recruiter's standoff** (Beat 38) is a VN scene inside the map or after it.
- **The cost of getting out** (Beat 39): whether the escape reuses the heist map alarmed.
- **Numbers:** cone sizes, meter speeds, stamina (size, drain, refill), shots per subject, the distance multiplier, crisis
  steps and fade rate, yellow linger, hearts, invulnerability time, guard stamina and chase
  distances, uses per ability. Tuned on the first map, then written here.
- **The map** (§8, proposed): whether Q zooms out to the whole map, whether the briefing
  hologram exists, and whether the hub shares the widget. Measure the first map in screens
  before deciding.
- **Controller and touch** are out of scope.
- **Minimum clear** (§12): how many snaps is "a few"; whether the spawn counts as a bail-out
  point.

## 11. Build steps (commit before each)

1. Grey-box test map, the narrator's movement, crouch, the camera rig with both presets.
2. Guards: patrol paths, cones, detection meter, the state machine, the alarm and the checkpoint.
3. Noise circles and concealment, cover and height.
3a. **Ticket 006:** sprint and stamina, automatic crouch in low cover, sprint-only footstep
   noise, the **?** and **!** marks, hearts and contact, crisis that fades, the woken
   sleeper's default.
3b. **Ticket 007:** the three chase types (sentry, melee, charger) with drone bodies as a
   switch, guard stamina bars, the Q type tags, lines of fire and run paths, and a chase
   test room.
4. Extend the existing Q pause into aim mode, with the narrator's takedown and Chip's
   distraction. Use the three-guard formation in §1 to check the first peel. Bodies are
   removed after takedowns. Use Chip's distraction drone for the first "safe chase" check
   (§6). Then try single-use tools in the chase room.
5. Pictures as an aim-mode action: subjects, lens range, shots, distance to danger, banking.
6. The segment root: `begin(args)`, `finished(result)`, and one job offer in `calendar_data.gd`.
   Extend `tests/first_shot_campaign` to play it headless (0 failures).
7. Langley, barrels and gas. Kathay remote, then traps, then the escort.
8. Play both camera presets and settle §8; play the three overlay settings and settle §3. Tune
   and record the numbers.
9. Story maps, one per beat, each after its beat is approved in the outline.

## 12. Minimum clear

Decided 2026-11-17. The answer for story-only players: stealth gets no auto, easy mode or skip
(the runner's auto run, `game_design.md` MONEY > AUTO RUN); it gets a minimum clear instead.

- **A few successful snaps clear a map.** Everything beyond that is extra: more pay, more flags.
- **Bail-out:** once the player has the minimum snaps banked, they can bail out at any respawn
  point (checkpoint), probably including the spawn. The map then ends as cleared.
- **The audition** (the loanshark's first map, ARGUS; optional in days 6-10, forced at wall 2 if
  refused; `game_design.md` THE DAY > THE OPENING CYCLES): on a minimum clear the loanshark passive-aggressively insults you. The
  author's draft line, verbatim:

  > "Oh..! I see you have the abilities of a... voyuer. No matter, it does fulfill the fine print
  > of my client... by a close reading."

  The feeling: besting the legalistic man at his own game with minimal effort. It matches the
  game's emotional key, beating a rigged system by stubbornness and creativity.
- **Wall 2** (day 10, the interest fakeout): Debtobot's congratulations scale with how the audition
  went; on a minimum clear, it gets mentioned.
- **The jam build:** the stealth game is built standalone first, for the next game jam, as a
  test. *(mine)* That build is a good test of whether the minimum clear feels cheeky rather than
  cheap.
- *(proposed)* `result` (§9) carries a `minimum_clear` flag, so the wall 2 scene can check it.
- *(mine)* In the job the quota already plays this role; whether bailing with the minimum but
  under quota is simply a `short` outcome is not decided.
- **Open:** how many snaps is "a few"; whether the spawn counts as a bail-out point (§10).
