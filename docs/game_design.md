WAR IDOL -- GAME DESIGN
=======================

The game design document: how the game plays. The day, the runner, the other minigames,
money, the hidden story stats, what the player sees, teaching, saving and scope. Where a
spec owns the detail, this gives the short version and points to it.

Canon 11 keeps the campaign beats -- the 40 days, checkpoints, Kathay's arrival, the shop
lines. The story bible keeps the fork and the endings. This document owns the systems.

Open questions are marked [OPEN]. The author's decisions are unmarked. Anything marked
"(mine)" is an observation from the design pass and "(proposed)" a suggestion; neither is
a decision. "(provisional)" is a decision locked in for now, with numbers to tune in
playtests or a note on what would reopen it.

Written as plain text on purpose -- no markup, so it reads correctly raw.


OVERVIEW
--------

  A hard-boiled sci-fi visual novel on Io, Jupiter's volcanic moon. A broke, one-legged
  veteran partners with Chip, a VTuber covering the war for money. Choices flag special
  events and lead to two endings. Between scenes he drives her rig down a five-lane runner
  while the player films the danger with the cursor. The twist: the AR visors render
  ordinary human colonists as monsters. (Bible, CLAUDE.md.) Feel: tense, scrappy,
  everything costs something; the runner sells danger, it is not a skill wall.

  This document covers the core systems, the runner included. Each other minigame's
  detail lives in its own spec: stealth in docs/stealth_spec.md, Tunnel in
  docs/tunnel/design.md and docs/tunnel_port_plan.md, the Chaac run in
  docs/chaac_run_spec.md. STEALTH AND OTHER MINIGAMES gives one paragraph each.

  Length: 40 in-game days, two slots a day; roughly 24-28 story days and about 12 free
  days, so about half the 80 slots are the player's (docs/main_spec.md).
  Platforms: PC (Godot 4.7, 960x540). Browser demos of each minigame on itch.io for
  playtests, exported from the same code (docs/demo_spec.md).

  Content warnings (mine, from the material so far): war violence and death, a disabled
  veteran, debt and predatory lending, propaganda, sexualised streaming culture, stalkers,
  a fan who enlists after watching Chip's videos.
  [OPEN] Audience and the age rating aimed at.
  Aim for a punchy story the player can live through. Reading takes most of the play
  time. As a pacing check, can someone comfortably clear at least two debt walls in an
  evening of play? [OPEN] Total hours and the split between runner and stealth.
  [OPEN] Release platform; controller and touch (out of scope for stealth, open elsewhere).
  [OPEN] The content-warning list and where the player sees it.


TARGET EXPERIENCE
-----------------

  The intro invites the player into a magnificent, harsh caper. Pay that off by giving
  them people on Io they want to know, trouble they want to see coming, and a hand in
  how the crew gets through it. An interview can do this quietly. In Finding a
  Connection, the payoff is the connection two people make over the intercom.

  (proposed) A way to assess individual mechanics. The eight kinds of fun from
  MDA (Hunicke, LeBlanc, Zubek, 2004): Sensation, Fantasy, Narrative, Challenge, Fellowship,
  Discovery, Expression, Submission. Pick the feelings first, then judge every mechanic by
  which one it serves.

  Core       :  Narrative (the hard-boiled story, two endings). Fantasy (the MC, a gutter
                veteran and a War Idol of a different kind, keeping a reckless streamer
                alive). Sensation (the runner's danger must feel dangerous).
  Supporting :  Expression (VN choices, the rig's name, the lane pick). Discovery (snap
                shots, hidden event flags, the dossier's glitched entries). Challenge
                (optional only: grazing and upgrades, never a gate).
  Fellowship :  simulated -- chat, followers, super chats. It pays off as Narrative: Chip's
                concert scene where she meets a fan, and the dark turn that her videos
                inspired that kid to enlist.
  Avoid      :  Submission as grind.
  Per section: VN scenes -> Narrative, Expression. Runner -> Sensation, Fantasy; Challenge
  only through grazing. Snap shots and the dossier -> Discovery. Chat -> Fellowship.

  Rules of thumb:
    -  Let people who saw the feed react to what the player actually did. The celebration
       after the first run and the big interview about the fall of Watcher 6 give them
       something specific to remember.
    -  A character can hint at something the crew missed. The line should leave the
       player curious about Io and happy to keep going. See WHAT THE PLAYER SEES.
    -  Effects loud, lanes and hitboxes readable. Juice must not sneak difficulty back in.
    -  Seed the dossier's glitches early, so the "AR lies" lane pick after the EMP is earned.

  Playtest questions: which moment felt tense, which felt like you, when did you want to
  know what happens next. A beat whose answers miss its target needs work.
  [OPEN] Whether to tag outline beats with the proposed targets.
  [OPEN] Chip's concert scene and the fan kid who enlists: not in canon or the outline yet.


THE DAY
-------

  The calendar drives the game: 40 days, a checkpoint every five, two slots a day (day and
  evening). Detail: docs/main_spec.md. A scripted slot plays fixed segments in order, VN
  scenes or minigames. Some days skip the hub (Day 1, the ice sequence, captivity). A
  free slot opens the hub, which lists every offer the player qualifies for: runner
  routes, the stealth job, interviews, evening scenes. Story days give Hype its floor;
  free slots give its window (THE METER).

  Canon 11's loop: choose a route (easy / medium / hard) -> vehicle mission -> shop ->
  canteen or evening scene. A route is a map (THE RUNNER). The shop is a hub hotspot,
  not a slot.

  A free slot is a choice. The runner pays audience: followers, donations, Hype. The job
  pays cash: a lot of money, little or no Hype (docs/stealth_spec.md, section 5). Rest pays no
  money but is never a net zero: it repairs, prepares and restores Hype (REST, below).
  Resting every time is still the only way to lose (MONEY).

  Checkpoints are a story gate on days 5, 10, ... and a debt wall (MONEY); main_spec also
  assumes a save to return to. Only the gate is built.
  INTERVIEWS
    The usual rhythm to aim for is one game and one interview. The player chooses whom
    to interview. Most interviews are modular, so they can be read in different orders.
    The interviews that teach the concept are scripted. Watcher 6 already has a place
    in the story (outline Beat 12).

    Some interviews happen face to face. Early candidates are Tank, Langley and Keno,
    whom the player has already met. Later subjects include Kathay, Aysel, the recruiter
    and Ty Ge. Voices can reach the crew from outside the room, too. Finding a Connection
    introduces the intercom interview, and Ottonok can be interviewed by radio.

    Aim to give the player a taste of Albrecht in the first quarter, before they get
    to know him in the story. [OPEN] His interview could be a player choice or a fixed
    encounter triggered by the story.

    (proposed) If playtests leave players wanting more time for games, try a third
    slot for a second game alongside the interview.

  (proposed) Interviews are VN scenes in design and code: dialogue and choices that set
  flags and move Hype or followers, built with the VN engine, not as a minigame. The hub
  lists them as offers like any other.
  [OPEN] Whether a warstream is its own segment or simply what a runner run is.

  THE OPENING CYCLES                                              (provisional)
    One new system per 5-day cycle, so the player is at home in the runner before
    anything else arrives.
      -  Cycle 1 (days 1-5): the runner, about 6 runs counting Day 1's Chaac run. Rest,
         repair and the hub's offer list come in here. Finding a Connection lands on
         day 2, afternoon, after three runs (author, 2026-11-17). This scripted encounter
         introduces the interview mechanic. Wall 1 on day 5 is easy to clear.
      -  Two creditors (author, 2026-11-17). The starting debt is the bank loan that set up
         the operation; the walls are its payments. The loanshark acts for a mysterious
         client, and it is the client who pays off the rest of the bank debt. From then on
         Chip owes the client, through the loanshark.
      -  At wall 1 the loanshark appears. He has watched the stream, and as a favour to a
         rising up-and-comer he offers to buy out the debt -- the bigger walls ahead look
         impossible. The buyout is scripted and does not need a missed wall. He asks for
         nothing yet (author, 2026-11-18): Chip takes it as a gift from heaven, the MC is
         skeptical, and the wait builds the tension.
      -  Cycle 2 (days 6-10): partway through, the audition shows up in the mission menu as
         an optional event, the first stealth map (author, 2026-11-18). The MC calls it
         fishy. The holodisc with the base plans is handed over at this event, as its
         briefing. The target is a secret facility, ARGUS.
           Take it: after the mission the MC realises what they just broke into and wants
         out; Chip had fun and likes the pay; the MC asks her to trust his gut. At wall 2
         the player can press him for information.
           Refuse it: at wall 2 the job is forced on the player, with the interest trap.
      -  Wall 2 on day 10 is the fakeout: the interest fine print. The rigged system shows
         itself; the player was set up, not careless. The interest hits either way; taking
         the audition early is read as passing a test. The servitor congratulates the
         player, the praise scaled to how well the audition went (a minimum clear gets the
         sneer, STEALTH), and the MC tells him where his client can shove it. It is a
         scripted story beat, not a real miss: every player gets it, however much they
         earned, so it doesn't break THE ONLY WAY TO LOSE IS TO KEEP RESTING.
      -  After wall 2 the stealth jobs come as special missions to pay down the big debt
         or defer the principal. The next offer stays open; the servitor snickers that the
         player should try to earn it the legitimate way, which can't be done, and the job
         is forced before the next wall. (provisional) How these are spaced over the
         remaining walls (8 in all) is for playtesting.
    Emotional key: the economy is rigged, and the player beats it through persistence,
    courage, creativity and stubbornness. A miss should feel like the system's fault,
    never the player's (MONEY, MISSING A WALL).

  REST
    Rest is a buff, never a net zero. For the MC, rest is planning and reinforcing. Chip
    always wants the adventure, and so does he, but he is a veteran: adventures without
    preparation get you killed. Rest gives the MC a win in Chip's own field, though he won't
    have the words for it.

    Design rule: no skills that don't get used. The game builds the "defence" side --
    preparing, repairing, staying alive -- into something that matters in play.

    Rest does three things:
      -  Repairs: restores HP, so the repair cost is mitigated (MONEY, THE SHOP).
      -  Prepares: a buff to the next played segment -- an extra heart, or any other
         gameplay part of it.
      -  Restores Hype: the audience gets time to miss you (THE METER).

    (provisional) Starting numbers, tune in playtests:
      -  Each rest repairs one point free (one heart). Further damage is billed (MONEY,
         REPAIR).
      -  Each rest offers one prep buff for the next segment, chosen at the table: in the
         runner an extra heart or a full boost at the start; in stealth extra stamina or a
         quieter shutter for one map. A buff lasts one segment and doesn't stack with a
         second rest.
      -  Each rest moves every tired segment type one step back toward full pay.
      -  The buff choice is a short scene: planning at the table, work on the rig.
    [OPEN] Whether rest also nudges a dial or plays a character scene.

    The scene that explains Hype (the MC wins the argument for rest with Chip's own
    analytics) is in Wesley's words in docs/story_inbox.md, 2026-11-17.

    REST, REPAIR, RECON
      Until the scene above plays, the hub shows a single option: Rest. After it, the same
      option is relabelled "Rest, Repair, Recon". The label change is the payoff of the
      scene: the game adopts the MC's view of what rest is.

      There is no pick between the three; rest always gives all three effects. A pick
      between them would be a dead choice: the right answer is almost always obvious from
      the hearts and the Hype, so it would be a chore, not a decision. The one real choice
      in a rest is the prep buff.
      (provisional) Revisit if rest gains more kinds of buff: with enough options that no
      answer is obvious, a pick between them (Rest / Repair / Recon as separate choices,
      each with a focus bonus) could become meaningful again.
        -  Before the scene: rest repairs the free heart and restores Hype. The prep buff
           is a fixed default.
        -  After the scene: the table offers three prep buffs drawn from a pool and the
           player takes one, and every rest rolls for a premium map.
      Design principle: randomness goes into what is offered, not into the result. The
      only roll is the premium map, and it is pure upside, so a miss never costs anything.
      (provisional) A 25% chance per rest. Tune in playtests.

      PREMIUM MAPS EXPIRE
        A premium map expires if not taken: someone else takes the route, the battlefield
        moves. Taking an interview or another kind of slot shouldn't feel punished.
        (provisional) A fixed, visible lifetime: 3 free slots, shown on the phone ("intel
        goes stale in 3"). Scripted slots don't count. The slot before it expires, a warning
        line ("another crew is eyeing it"). Visible beats random: the player can plan
        around it. With only two repeatable types, most players will take a runner slot
        within 3 anyway; revisit the lifetime if more slot types are added.


THE RUNNER
----------

  Chip's rig drives down five lanes. The player dodges with the keyboard and films
  dangerous events with the cursor. Code: game/minigames/runner/.

  WHAT A GOOD RUN FEELS LIKE
    The player finds a rhythm they trust enough to look up from the road. From a safer
    lane they can watch a fight through the zoom, earn a good shot and feel clever for
    picking their line. A narrow gap invites them closer. Grazing pays more for the
    risk, and threading the gap should feel good even before the score comes in.

    The reference moment from playtesting is slipping between two hazards as four
    rounds whistle overhead. The rounds pass cleanly over a grounded rig every time;
    jumping into their path is a risk the player takes. The pass still feels close on
    replay. Give the player time to see the gap, commit and enjoy pulling it off.

    Leave stretches where the road asks little enough that the player can follow a
    distant fight. One playtest highlight was catching an explosion as two enemies
    fought each other. A player who spends that stretch filming can have as satisfying
    a run as one who uses it to line up the next graze. The story can return later to
    what draws people to this work.

  BUILDING THE ROUTES
    Start with flatter ground and clear sightlines. Introduce rises and bends as maps
    get more complex. Roadside landmarks can show speed and trace the road ahead.
    At an unbreakable cluster, the player must be able to see and reach a damage-free
    way past with the abilities available on that map. Check the exit at boost speed
    wherever boost is available, including past a crest or a foreground obstruction.

    In playtests, watch whether players can both choose a line and notice a fight away
    from it. When everyone films only the usual targets, check what is competing for
    their attention before adding another encounter.
    [OPEN] How much a returning player can learn to anticipate enemy-on-enemy footage;
    which terrain, encounter patterns and movement abilities first appear on each route.

  CONTROLS (2026-11-20; the build still has the old layout)
    A / D strafe, W boost, S brake, Space jump, Shift dash (super armour, smashes
    obstacles). Mouse aims the viewfinder, right mouse zooms.
    Left mouse (hold) ducks into cover: dodges attacks aimed at the filmer and stops
    filming, so it never competes with the camera. The front thumb button is a second
    duck input.
    The back thumb button snaps; Q is the keyboard backup for the snap.
    -  S is a brake on the vehicle only. In a lull the player can hang back near
       something worth filming and keep the points coming instead of driving past it.
    -  The slow-time module is an upgrade: once bought, S slows all time, so the player
       can graze on purpose. [OPEN] Meter refilled by grazes and snaps, or free once
       bought; whether the automatic aim slow-down (tier 2 below) goes when it arrives.
    -  Teach the new buttons in the rev-up chat (RUN START); "click to shoot" is the
       habit players bring.
    The build has S duck, Ctrl and Down slow, left mouse snap; ticket 1 below changes it.

  FILMING AND SNAPS
    Holding the viewfinder on a subject earns followers over time; the reticle's colour
    shows the subject's tier, the tag above it the distance multiplier. A snap is one shot
    of a good subject: a burst of followers, then a cooldown. A good shot is a high-tier
    subject, close to danger, well framed; grazes and key events pay most, the burning
    finale most of all.
    A snap has the shape of a harpoon shot: aim -> release -> impact -> closure.
      Weight   :  Chip's camera visibly turns with the cursor; the viewfinder lags a little.
      Read     :  a focus ring tightens and changes colour as the shot gets better.
      Release  :  the shutter (below); the subject reacts and chat reacts.
      Closure  :  the frame shrinks into a polaroid that slides to the corner, its border
                  showing the grade.
    [OPEN] The shot grades and the subject tiers.

  SLOW MOTION AND THE SHUTTER
    In the runner slow motion makes the player sharper. Three tiers, never stacked; the
    strongest active one wins.
      1. Close call    :  a graze. Short and strong, with a cooldown so a run full of
                          grazes is not one long slow-motion run.
      2. Aiming a snap :  viewfinder over a filmable event. Gentle, a slight push-in.
      3. The finale    :  the last seconds before the MC turns back. Held throughout, with
                          the MC/Chip bail-out lines over it.

    The shutter is a hit-stop, not slow motion: a freeze of a few frames, white flash, hard
    click, then full speed again. That jolt is the shot's recoil.
    Sound carries half of it. Slowed, effects drop in pitch, music muffles, a heartbeat or
    Chip's breathing comes up. The click and Chip's line play at normal speed.

    The world slows; the cursor, viewfinder and HUD do not, so aiming never feels sluggish.
    Slowed time must not inflate scores: grazes score on real distance to the hazard.

    Starting values (proposed, tune in playtests): close call about 0.25 s at about 30%
    speed, easing back; aim slow-down about 50%; shutter freeze 2-4 frames.
    Stealth and Tunnel are evasion, where the player steers his own body, so their slow
    motion follows other rules: docs/tunnel/design.md and docs/stealth_spec.md.

  DIFFICULTY: TUNED FOR FEELING
    The VN half has no walls. The runner should make the player feel the thrill of danger
    (Chip, the adrenaline junkie) and the competence of keeping someone alive (the MC).
    Danger is sold through presentation and close calls, not a high failure rate. (Tunnel
    playtesters found the minigames harder than Wesley does.)

    -  Grazes stay: the more dangerous the situation, the more dangerous the footage, the
       higher the points. Close grazing is the skill layer, Touhou-style.
    -  Fake close calls: hazards that graze and leave a sliver of health, felt as clutch saves.
    -  Hidden forgiveness: hitboxes a bit smaller than the art, invisible mercy frames, a
       last hit that leaves 1 HP instead of zero.
    -  Presentation sells it: sound, screen shake, near-miss slow motion, nervous lines.

  FAILURE: NO RESTARTS, THE MC PULLS CHIP OUT
    Grazes pay and hits cost health. When the player would die, the run does not restart;
    it shortens. The MC calls it, and a last few seconds remain to grab points before they
    shuttle back home. Wesley's example:
      MC   :  "Alright! That's as much as she can take."
      Chip :  "No! Just a little more!"
      MC   :  "You ain't gonna take me along with your death wish, we're turning around!"

    The final shots, vehicle smoking and on fire, give amplified points.
    Story progress never depends on score. Any run that reaches the bail-out counts as
    finished; score only affects extras (bonus lines, gallery, optional flags).

    (proposed) Make the final seconds a moment (slight slow motion, a framed last shot).
    Push your luck: a long run is a big score, a short one smaller, every run ends with
    footage. Several sets of bail-out lines by how the run went (barely made it, cut short,
    huge score). Danger rises toward the end, so the pull-out lands at the most intense point.

    (mine) The current build still has R to restart and "RUN OVER" at zero shields.
    Early bail-out is a player choice: turn back early and bank the points. Cheap to add,
    and it adds a choice mid-run. (mine) Who uses it: a player at low HP who can't afford
    the repair, or one who already has the shot they wanted. The burning-finale lines and
    bonus stay with runs the MC calls at the end.
    [OPEN] The bail-out line sets.

  HAZARDS: ONE LOOK PER ACTION (2026-11-20; colours and numbers provisional)
    A review of the build's hazards (all from the early prototype) found the player
    can't tell at a glance what a shot wants from them. Rule: every threat says what to
    do by its colour, shape and sound, and nothing else on screen uses that look.
      Dodge (hits the car)      :  hot magenta orb, white core, a shadow dot on its lane.
      Duck (hits the filmer)    :  electric cyan horizontal bar, a rising whine. Every
                                   duck threat (bolt, beam, blast) uses it.
      Ignore (passes overhead)  :  thin pale white-gold streak, a whizz, no shadow.
      Obstacles                 :  dull rust.
      Spectacle (fights, blasts off the lanes): never magenta or cyan.
    A drone's body is the colour of what it fires. Lane warnings on the road use the
    visor's alert colour (WHAT THE PLAYER SEES), not a new one.

    Bullet counts, shmup-style: lots of fire on screen as long as little of it can hit.
    The one cap of 14 becomes three:
      -  few car-lethal shots near the player at once (about 4-6);
      -  many harmless overhead shots, limited only by performance;
      -  one duck threat at a time.

    Fixes from the review:
      -  The emitter tower's hitbox is a 3 m sphere, which hits a car in the next lane.
         Make it a box about a lane wide, a bit smaller than the art.
      -  The cyan blast grows to about 5 m, three lanes wide. Cap it at about one lane.
      -  A drone shows its red-cross warning and then fires nothing when the cap is
         full. Hold the warning until it can fire.
      -  Cyan bolts are not counted against any cap.
      -  The lane weights are fixed, so the centre lane is always the safest. Vary
         them by section.

  OFF THE LANES (2026-11-20)
    The shoulders outside the five lanes are not interactive: nothing there can hit the
    player. They carry spectacle, and they carry more of it in lulls.
    -  Busy stretches: the background is noise, worth watching only for a good player.
       Lulls: more happens off the lanes, a safe moment to breathe and film.
       (proposed) Battles spawn more often as the route's intensity falls; the build
       spawns them every 5.5 s whatever the intensity.
    -  Battle timing: fighters kill each other about 4 s after spawning, by which time
       the rig has reached or passed them, so the kill is out of frame. This is why
       "they don't always blow up". (proposed) Spawn them further ahead or with less
       HP so the kill lands 30-60 degrees off the road ahead.
    -  Shoulder sweeps: powerful lasers sweep down the shoulders, just past the edge of
       the screen. They cannot hit the player and burn whatever is off the lanes,
       fighters included, so they make kill explosions to film. A timed sound or
       warning lets the player anticipate them. They show why the route was planned
       (to keep the rig out of this) and teach the beam's safe distance before beams
       that clear lanes appear: first a safe show, then a sweep of a lane that is lit
       first, then a cleared lane that becomes a safe corridor.
    -  Background enemies: the same drone types far off the road, in lulls only, never
       aiming at the player. They replace the build's cube fighters. (provisional)
       Drop them if they make the game feel worse in playtests.

  THE OFF-SCREEN CUE (2026-11-20; proposed)
    Problem from playtesting: the player watches a side fight, waits for the kill and
    gets hit. A cue tells them when to look away from the road for a second.
    -  Base game: a ring or arrow at the screen edge, pointing at an event about to pay
       most (a fighter at 2 HP or less, any tier-4 event). It blinks faster as the event
       nears, with a sound. Only the biggest events get one.
    -  Upgrade: a module that extends the cue to more events, or to everything off
       screen. In the visor's main colour, never covering the lanes.

  FILMING THE SAME THING TWICE (2026-11-20; numbers proposed)
    Each type of subject pays less the more of it the player has filmed in this run,
    and recovers over about 20 s of not filming it, so the player moves their focus
    around. Each route gives three to five types to choose from. The drop shows: a tag
    on the reticle or chat saying "seen it". Grazes are exempt.
    This is within one run; Hype's variety-and-rest model works across days (OPEN
    QUESTIONS 6).

  RUN START: REV-UP AND ROUTE LOCKED (2026-11-20)
    A run starts with the rig cruising and speeding up to full speed over 6-10 s
    (shorter on a repeat). The timer doesn't run and nothing hostile spawns.
    -  Chat and super chats scroll as text, partly a briefing for the route and the
       controls. Amounts show only on the phone.
    -  The lanes draw in, small X's appear on a grid on the shoulders, and a floating
       "ROUTE LOCKED" blinks three times and fades, in the visor's main colour (the
       alert colour in the setpiece below).
    -  In a run, steering into the edge gives a bump, a thunk and a flash of the lock.
    -  The map screen X's out the routes the player can't take, each saying why. A
       later story beat may have Kathay crack one. Waits for the hub work.
    The lock is real (2026-11-21): it is programmed into the run for safety, so the rig's
    AI won't steer past it. The visor only shows it.

  ROUTE SECTIONS (2026-11-20; proposed)
    A route becomes a timeline of hand-built sections between the random stretches.
    -  The road split: the road narrows to two or three lanes between walls while
       harmless fire flies overhead and around, for the moments of trusting the gap
       and not panicking. Always a damage-free path.
    -  The lane count can change in a section, a sixth lane included (the setpiece).
    -  The laser squeeze, the setpiece: a slow beam knocks out the three lanes on one
       side, the player weaves (few enemies), the beam creeps until one shoulder lane
       is left with obstacles to jump, dash through or sit out, and drones sail shots
       overhead. Then the energy levels out, everything on that side is melted, no
       one is left harassing the rig, and the player films the wreckage before the
       goal. Rules: the beam moves slower than a strafe, every lane it takes is lit
       first, the dash is ready when it starts, and it cannot fail the run (worst case
       leaves 1 HP). It has its own MC bail-out line.
       Story place: the LETHE getaway (outline Beat 36A), where Kathay hacks the nav
       module and a new lane opens onto the shoulder.

  BUILD ORDER (2026-11-20; tickets in docs/tickets/ (done ones in done/): 1 is 009, 5 is 010)
    1. Hazard look and fairness (HAZARDS, the new controls).
    2. Off-lane spectacle (OFF THE LANES, the cue).
    3. Route sections.
    4. Scoring (filming the same thing twice, the cue module).
    5. Run start (the rev-up and ROUTE LOCKED); can run alongside 1.
    Order: 1 and 5, then a playtest in a window, then 2, then 3; 4 any time.

  RUN LENGTH
    Leaning 60-90 s for a full run, shorter for the tutorial run. The build runs 90 s.
    [OPEN] Settle segment length (decisions log, still open).

  ROUTES AND LANES
    Routes are maps. Picking a route picks a different map, with different enemies, a
    different background and a different tone. Lanes are only the five positions the
    vehicle can hold on any map. The Chaac run's wave-timeline format later builds the
    routes by hand (docs/chaac_run_spec.md, section 7).
    A route also carries a difficulty, with follower and pay bonuses to match (canon 11's
    easy / medium / hard). Premium maps sit above hard.

  THE LANE PICK
    A separate thing: a story pick that happens inside runs (the rig's naming, the motif).
    Five lanes are part of the title's motif. The idea (decisions log 2026-10-29, [idea]):
    the lane pick recurs in different forms -- chat writes the options, answers under fire,
    the default turns dark, the AR lies after Aysel's EMP, callbacks.
    [OPEN] Where the lane pick appears and what a pick looks like in play.


STEALTH AND OTHER MINIGAMES
---------------------------

  STEALTH
    A real-time sneak on foot, 5-10 minutes a map. Q pauses the action so the player can
    read a cluster of guards and spot the one whose back nobody covers. Peeling that guard
    opens the next approach. Stop when the way to the picture or objective is clear, or
    clear a flank for the trip back. If spotted, break sight and escape on the same map.
    Guards (human or drone) come in three chase types, read by silhouette and a visor tag:
    sentries shoot from their post, melee guards chase then hold at cover, chargers dash
    past you then recover. Contact costs a heart; at zero, back to the checkpoint.
    Early rooms teach the rules that return in the heist. Story maps at outline beats 16, 18, 27-28,
    35, 38, 39, plus the audition, the loanshark's first map (an optional event in
    days 6-10, forced at wall 2 if refused: THE DAY, THE OPENING CYCLES). The audition
    opens the job, a repeatable free-slot offer to photograph fortified positions and sell the dirt. The job pays a lot of
    cash and little or no Hype; story maps pay in flags; snaps beyond the minimum pay
    extra. Minimum clear: a few successful snaps clear a map, and with them the player
    can bail out at any respawn point. This is the answer for story-only players. A
    minimum clear of the audition earns the loanshark's passive-aggressive insult, and
    he brings it up again at wall 2. The stealth game is built standalone first, as a
    test for the next game jam. [Stealth design and build steps](stealth_spec.md).
    [OPEN] How many snaps is "a few"; whether the spawn counts as a bail-out point.

  TUNNEL ESCAPE
    An escape sequence like Danganronpa 3's: a short stealth and light-puzzle walk in five
    chambers, on foot, by work lamp. A jam piece, now ported to game/minigames/tunnel/.
    Used at least twice: once after saving Kathay, and again for Aysel's later ambush.
    Not in the calendar yet. It always ends in an escape (deaths are counted, not
    failed), so the minimum clear is reaching the end. Detail: docs/tunnel/design.md,
    docs/tunnel_port_plan.md.
    [OPEN] What it pays, and where the two uses land in the three-act outline
           (docs/tunnel/design.md section 0 still has an old beat number).

  THE CHAAC RUN
    Day 1 opens with a playable Battle of Chaac Patera in the runner, about two minutes.
    The player is Dek, the cheirosiphon's commander: the mouse is his cupola gun, steering
    is his calls to the driver. No score, no pay and no game over: hull at zero cuts to
    the missile, so there is no minimum to clear. It ends in 00_prologue. Draft, not
    approved. Detail: docs/chaac_run_spec.md.


MONEY
-----

  FOLLOWERS AND DONATIONS
    -  Spectacular failures make followers jump massively: people love watching a fail.
    -  Followers raise the baseline donation rate: more followers, a steadier trickle.
    -  Certain actions and recorded moments draw extra donations (super chats) on top.

    Without Hype, followers go stale: dead subs, drying donations (THE METER).
    (proposed) Hype scales these payouts and rewards variety and rest (THE METER).

  REWARDS ALWAYS BEAT COSTS
    Even a disastrous run pays: a reward floor, and a higher ceiling for skill. Core rewards
    come from the filming, so they don't swing much with skill. Skill players get earnable
    upgrades, more spectacle, and close grazing. Balancing is delegated to Claude: numbers
    proposed, then tuned in playtests.

    (proposed) A disastrous run earns about 2x the followers of a clean run and about half
    its donations; a skilled run 2-3x a disastrous run's donations; no run below a set
    donation floor. Followers raise later baselines, so a crash is partly an investment.
    Upgrades are bought with donations, so they track skill; followers are long-term growth.

  THE ONLY WAY TO LOSE IS TO KEEP RESTING
    A player who keeps running always clears the debt walls. One who rests every time
    cannot make the money. Failure comes from choices, not skill. Rest has real value
    (THE DAY, REST), so the price of resting is only the money not earned that slot.

  DEBT WALLS AND THE CLOCK
    A running debt clock, Recettear-style: what is due, when, and how far off the player is.
    It lives on the phone and in the hub, possibly also on the pause screen if that serves
    the narrative. It is not an overlay during scenes or runs, so it keeps the no-HUD rule.

    A wall falls every 5 days, one per checkpoint: 8 over the 40 days.
    Walls are lenient. Floor-level income from about a third of the offered jobs clears
    each wall; the other slots can all be rest. Skill and follower growth make walls
    easier, never required.
      -  The clock reacts: the MC or Chip comment when a wall slips out of reach, so a
         player who keeps resting does it knowingly. No doomed save found hours later.
    [OPEN] The wall amounts.
    [OPEN] Whether the clock also shows on the pause screen.

    MISSING A WALL
      -  Missing should cost something, or the wall means nothing.
      -  The first miss is a fakeout, scripted at wall 2 (day 10): the loanshark's
         interest. It plays like the end, then a scene carries the debt (THE DAY, THE
         OPENING CYCLES). It is a story beat every player gets, not a real miss.
      -  A small shortfall after a real try is forgiven at a price: the gap rolls into
         the next wall with interest.
         (provisional) "Small" means within about 20% of the wall. "A real try" means at
         least a third of the cycle's slots went to paid jobs.
      -  Any other miss restarts the 5-day cycle from its first day. Skipping read
         dialogue keeps the replay cheap, so VN skip of read lines is a must-have
         (SETTINGS).
      -  Earning nothing at all toward a wall gets its own response, written for the
         player testing the limits. [OPEN] What that response is.

    AUTO RUN
      An auto option for the runner, and for later filming minigames, like Nikke's auto,
      for players who mainly want the story. It unlocks per route, after clearing that
      route by hand a few times: the crew are veterans now, it's a cakewalk, on to greener
      pastures.
      (provisional) Unlocks after 3 clears by hand (range 2-4).
      (proposed) Auto pays enough to clear the walls but less than playing by hand: it
      films only common subjects and never earns the low-HP bonus. In the fiction it is
      Chip's autopilot camera.
      [OPEN] Whether the easiest route allows auto from the start for story players.
      Stealth gets no auto, easy mode or skip. Its answer for story-only players is the
      minimum clear: a few snaps, then bail out at a respawn point (STEALTH).

  THE SHOP
    Canon 11's lines: personal gear (armour, lithium, alcohol), streaming gear (lens, gyro,
    signal booster), vehicle (armour, turret, NOS, turbo, treads, suspension), info (new
    zones and routes). Stealth adds its own run items (docs/stealth_spec.md, section 7).
    The phone has a Shop tab.

    A repair cost exists. It fits the scrappy world and the engine-debt gag, and under the
    rule above it is always smaller than the run's rewards. Rest mitigates it (REST).

  REPAIR
    Repair is a choice, made before each runner mission. Damage carries over between
    missions, and the player can head out hurt. There are three ways to fix the rig, each
    with its own speed and price:
      -  The MC does it himself while resting: free (THE DAY, REST).
      -  The garage does it while the rig is idle, because the player took a different kind
         of mission (stealth, an interview): a discounted heart. Varying the work pays twice,
         here and in Hype (THE METER).
      -  Rush repair right before a runner mission: full price plus a premium, for same-day
         work.

    Low HP pays more: the audience smells blood. Filming points get a baseline bonus the
    fewer hearts the vehicle starts with. This applies to the runner and to any later
    minigame that films for an audience. Failure must still cost something, or running on
    one heart becomes the best move: if the MC bails out, the footage is kept but the
    repair bill is full.

    The pre-mission screen shows hearts and the repair price, with repair already ticked,
    so most players just press go. Running damaged is something chosen on purpose.

    AUTO-REPAIR POLICY
      For players who don't want to engage with this, a checkbox: "Always repair before a
      run." The screen explains the trade-off when it is ticked: the rig always starts
      full, but every repair is billed at rush price and the low-HP bonus never applies.

    (provisional) Starting numbers, tune in playtests:
      -  Garage repair (rig idle): about half price per heart.
      -  Rush repair: about 1.5x price per heart.
      -  Low-HP bonus: +10% filming points per missing heart, capped at +30%.
    [OPEN] The base price of a heart, against a run's typical pay and the debt walls.
    [OPEN] What each runner upgrade changes in play.
    Gear comes from the shop, not from follower counts. Follower milestones bring fan
    mail instead, the way real fans post things to streamers they like: care packages,
    letters, odd gifts. (This replaces the old design doc's milestone gear.)
    (proposed) A package can hold a small consumable, a cosmetic, or a letter that opens a
    short scene -- a natural home for the fan kid.
    [OPEN] The milestone counts and what each package holds.

  The loanshark: see THE DAY, THE OPENING CYCLES, and EVENT FLAGS.


THE METER
---------

  HYPE
    Hype is staying fresh in the headlines. Doing dangerous things is not enough on its own:
    unless they are new, you get no activity.

    SEEING HYPE (decided 2026-11-17, reverses the earlier rule that nobody sees Hype)
      The player should feel Hype having real effects, so it shows -- but never as an exact
      number.
      -  Analytics: the phone's analytics tab tries to give a Hype %, and the number
         strobes oddly and unpredictably. Hype is too far outside rational compute to
         measure. The joke is the point.
      -  Chip's Hype app: after a scene where Chip argues with the computer over the
         wild numbers, she builds her own app from illogical pieces -- astrology,
         misremembered mythology, what her toast did that morning. Its readout is a
         flame on the phone and in the hub (size and colour), plus a line of her
         reasoning ("toast landed butter-side up: bullish").
      (proposed) Under the nonsense, the flame is honest: it tracks real Hype in rough
      steps, so the player can read when they're going stale. The analytics number
      jitters around the true value within a band, so it is funny but never misleading.
      Randomness stays in the display, never in results.
      (proposed) The app scene sits in cycle 1, soon after the first run where staleness
      bites.
      Both live on in-world screens (phone, hub), so the no-HUD rule still holds.

    Followers are not everything. Without Hype, most of them become dead subs and the
    donations dry up. A big follower count can even hurt you without Hype. A story scene
    can explain this to the player.

    Earned by performing. Every dial below feeds it.

    Rest restores Hype, like leaving a field fallow so it pays out more the next time
    (THE DAY, REST).

    (proposed) In play, Hype rewards variety:
      -  Doing the same kind of segment again and again pays less each time. Switching
         between minigame types keeps the payouts high.
      -  Hype scales the followers and donations a segment pays, and high Hype flags events.
    So far there are only two repeatable types, the runner and the stealth job, unless
    Tunnel becomes a repeatable type too.

    It carries risk as well as pay: high Hype, and high danger, flag trouble events.


THE DIALS
---------

  Two are SIGNED AXES, where both ends have content to write.
  Two are ONE-DIRECTIONAL METERS, where the safe pole is the default and needs nothing
  written for it -- you only accumulate toward the dangerous end. This is why the safe
  pole of Bloodlust needs no "mercy" tree: being sane is the absence of a number.


  1. DRAMA <> SYMPATHY                          [signed axis -- THE DECIDER]
     Provoking, angering, creating problems for an interviewee or any other NPC.

     Sympathy comes through in what the player does for someone. The narrator gives
     Ty Ge coins to get him to go away either way. The choice is whether to discipline
     the drunk soldiers. When Ty Ge helps later, both players should be surprised by
     what he can do and glimpse how formidable he once was. If the narrator stepped in,
     Ty Ge's gratitude shows. If he stood by, accepting help from this man can sting.

       High Drama    :  [OPEN -- access not yet named]
       High Sympathy :  [OPEN -- access not yet named]

     This is the conduct axis and the only one carrying STORY paths. It does not pick
     the ending: its answers lean the MC's deliberation at the finale concert, and the
     player has the final say (THE ENDING).

     It is a conduct axis rather than a faction one, which is why it works -- it is
     available in every scene. You can offer it in a bedroom, a bar or a car.


  2. JINGOISM / PATRIOTISM <> BLEEDING HEART / CONSPIRACY      [signed axis]
     Propagandistic choices.

       Patriotism side :  access to the Military / Ministry tree.
       Conspiracy side :  access to the Conspiracy tree.
       Cross-effects   :  accosted by peaceniks (flag). Going hard one way costs you
                          the other tree.

     Patriotism is also the Ministry's belonging word (canon 13), so the Ministry's view
     of it belongs on paper -- a status line, a pass, a pay grade -- not in a face. It
     has no true antagonist: the opposite of a patriot is an absentee, not a position.


  3. BLOODLUST -> SANE                     [one-directional meter]
     Violence. Only bloodlust accumulates.

       Gains :  high Hype bonus. Access to the mercs and dangerous-individuals tree.
       Costs :  accosted by gangsters and the like (flag). Lose certain sponsorships.


  4. SEX APPEAL -> FAMILY FRIENDLY         [one-directional meter]
     Flirty choices. Only sex appeal accumulates.

       Gains    :  access to many male fans.
       Costs    :  go too far and you take a backlash from male and/or female fans.
                   Lose female fans at the top end. Lose sponsorships and opportunities.
       Flags    :  stalker trouble events.
       Rewards  :  sponsorship proposals while in the family-friendly range. Does not
                   need to be shown to the player.


EVENT FLAGS
-----------

  LOANSHARK           Buys out the debt at wall 1, scripted, asking nothing yet. Paid
                      back in the audition (optional, forced at wall 2 if refused), then
                      in interest at wall 2 (THE DAY, THE OPENING
                      CYCLES). Later pressure (the old idea: he hacks your computer,
                      damages your car) follows MISSING A WALL and never softlocks.

  SPONSORSHIP         Based on audience. Mostly flavour plus money.
    PROPOSAL

  MAKE-UP             Requires a female audience.

  VIRILITY PILLS      Requires a male audience.

  CONSPIRACY          Event type.
    THEORISTS

  PEACE PROTESTORS    Event type.


TROUBLE
-------

  The dangerous ends of the dials pay more Hype and flag trouble events: stalkers,
  bounty hunters, gangsters, peaceniks.

  The event names the cause, so the trouble IS the feedback. There is no meter to read.
  The stealth job adds Ministry trouble when caught (docs/stealth_spec.md, section 5).


MECHANICS RULES STILL IN FORCE (from canon 11)
----------------------------------------------

  No HUD. A number may only be displayed where the fiction holds an instrument for it --
  the phone, the wallet. Hype's payouts are visible; the meter only roughly, through
  in-world readouts that never give an exact number (SEEING HYPE). The deciding axis
  has no instrument BY DESIGN: sympathy is unmeasurable because it is real. The debt clock
  obeys this: it lives on the phone and in the hub (MONEY). The AR visor is an instrument
  for what it senses -- the wearer's HP and vitals, targets, location -- so those may show
  on its layer (THE AR VISOR LAYER, under WHAT THE PLAYER SEES). Money and followers
  still never do. (Added 2026-11-18.)

  Signed axes move +-1 per choice, uniformly. Uniform weights are what keep the marker
  honest, and a consistent marker on every axis choice is how the player infers a tally.
  One marker lands in the intro.

  The ending is settled: a two-door choice made at the finale concert. See THE ENDING below.

  Hype is floor plus window. The floor comes only from mandatory content and gates the
  story; the window comes from optional content and performance and gates the bonus.

  Hidden gate, diegetic invitation. The player sees a rough Hype (THE METER, SEEING
  HYPE) but never the gate's threshold; the invitation comes as a phone call.
  (Changed 2026-11-17: earlier, nobody saw Hype.)

  A locked bonus gate offers a shared fallback, written once, always worth strictly
  less than the full version.

  Nothing gated is load-bearing. A player who missed a gated beat must never meet a line
  that assumes they saw it.

  Sympathy must be a viable playstyle, not the losing one. Because spectacle pays, the
  Drama pole is also optimal play. If sympathy only ever costs, the axis stops measuring
  who he was and starts measuring whether the player engaged with the mechanics.


THE ENDING
----------

  [SETTLED 2026-11-19. Model C, chosen at the finale concert. Models A (the total
  decides) and B (the total sets the offers) are dropped. The story side -- both
  endings, Aysel, the costs -- is the bible's, Act 3.]


  THE CHOICE

    A straight two-door choice at the climax: support Albrecht or betray him. Both
    doors are open to every player.

    It is made inside the finale concert, the culmination of the concert rhythm game,
    the way the rig's name is picked in the first run. At Chip's side, the MC talks it
    through with her: the player makes his intentions clear and they weigh the
    problems. Then the choice drops as lanes, some for siding with Albrecht and some
    for betraying him. Chip starts in a neutral lane and the split is even, so the
    player has to move; freezing decides nothing.
    (proposed) Two lanes per side, the middle lane forcing a move.

    Act 3 is one shared path up to it: at the interrogation the crew accepts
    Albrecht's deal out loud, everyone runs the heist and has the evidence, and the
    concert decides whether it is used.


  WHAT THE RUN DOES

    No axis decides the ending or closes a door. Certain answers through the game lean
    the MC's deliberation with Chip toward one side; the player always has the final
    say. Each epilogue shows the consequences of the lane picked.

    One branch inside an ending: in Ending B the player can talk Albrecht into saving
    a few of the infested side, and the epilogue answers for it (bible, Act 3).

  [OPEN] Which answers lean the deliberation which way, and how the lines read them.
  [OPEN] The lane layout.
  [OPEN] What it takes to talk Albrecht round in Ending B.
         The calendar's route flag is now set by the lane pick (docs/main_spec.md).


WHAT THE PLAYER SEES
--------------------

  Only what the fiction holds an instrument for. No meters, except Hype's rough in-world
  readouts on the phone and in the hub (THE METER, SEEING HYPE).

  The phone: the HUD layer holds only the phone (docs/main_spec.md, section 4). Its Feed,
  Wallet and Shop tabs show followers, the balance, the rig debt and its installment
  (game/ui/phone.gd). The debt clock lives here and in the hub.

  In a run: the runner is Chip's stream, so its numbers and chat are her broadcast's.
  Super chats flood it (outline Beat 09). (proposed) They show as chat messages with the
  amount, fired by graze chains, a great shot of a key event, the burning-finale shot, and
  scripted "money moments" per run.
  In stealth: the cones, circles and meters are the AR visor's overlay, which is what
  allows them (docs/stealth_spec.md, section 3).

  THE AR VISOR LAYER (2026-11-18; look and layout proposed)
  Almost everyone on Io wears an AR visor nearly all the time. Some keep it on in their
  sleep, everyone wears it outside, even inside the dome: just in case, and because it
  does everything a phone does (apps, swipes, games). So the player looks through the
  visor in almost every scene, VN segments included. Name entry is the visor booting.
    -  Shows: HP and vitals on missions; target tags and threat markers; location. Only
       what the visor senses. Money, followers and the debt clock stay on the phone.
    -  Look: dark military sci-fi, close to Alien, not neon cyberpunk. A helmet-cam
       frame: corner brackets, LIVE/REC, timecode, callsign. One main colour (phosphor
       green or amber) on near-black, plus one alert colour (red or orange) kept for
       damage and warnings. Blocky terminal type for labels, a more readable face for
       dialogue.
    -  Layout: small readouts in the corners, a few icon buttons, the middle of the
       screen kept clear. Dialogue sits in a box beside the speaker's portrait; each
       speaker can have their own text colour. In VN scenes the readouts stay small
       and out of the way.
    -  Damage reads as analog signal breakup: horizontal tearing, rolling, static,
       ghosting, dropped frames. It gets worse with damage, stress or interference, so
       the layer tells the player something instead of decorating. Portraits can break
       up on a weak signal.
    -  The twist rides on it: the visor that is always on is the thing that lies. After
       Aysel's EMP the same breakup is how the player learns the AR text can't be
       trusted (the lane-pick return, decisions 2026-10-29).
    -  Never cover the runner's lanes or the spots the player aims at.
    -  (idea) Choices hang off the dialogue box like branches, joined to it by thin
       wire lines, each option in its own small box; the hovered one gets a target-lock
       bracket, as if the visor were locking onto it. Our boxes may sit differently, so
       borrow the idea, not the layout. Reference: neo_junk_city_choices.png.
    -  (idea) An Alien-style motion tracker ping as the runner's danger readout,
       louder as hazards come down the rails.
    -  Reference: Neo Junk City (source_art/ui_base/neo_junk_city_hud.png), for the
       layout and the glitch tied to game state only, not its colours.
  [OPEN] Is the phone a separate device, or an app on the visor?

  The dossier: the in-game files, with tabs, numbered entries, a picture and a found counter
  per tab; pre- and post-reveal versions and glitched text. Opened from the hub and the
  pause menu; never spends a slot. Detail: docs/dossier_spec.md.

  Gallery and hints (proposed, TARGET EXPERIENCE): silhouettes for shots not yet taken,
  Chip's "chat would've lost it" hints, a rare-shot tally after a run.
  [OPEN] Which run numbers stay on screen mid-run (the build shows followers, money and
         shields as plain labels), and how much chat the player reads while dodging.
  [OPEN] Whether there is a gallery, where it lives and what it holds.
  [OPEN] Which missed moments deserve a hint. In playtests, check whether a remark
         sparks curiosity or makes the player feel obliged to reload.


FIRST HOUR AND TEACHING
-----------------------

  Day 1, in order: title -> New Game -> name entry (the visor booting; default Phoroneus)
  -> briefing -> the Chaac run -> prologue, intro, first stream, first shot, aftermath. No
  hub (docs/chaac_run_spec.md section 11, docs/main_spec.md section 2).

  The Chaac run teaches lanes, reticle and mouse, as a gun. The first stream run (outline
  Beat 07) is a half-tutorial: Chip and the narrator teach the controls in banter, each
  line fired by an event (first dodge, three dodges, first beam), and bicker over the rig's
  name. The tutorial run is shorter than a full run. The first shot (game/story/first_shot/)
  is Day 1's filming moment; its followers and donations show on the phone.
  The first dial marker lands in the intro (MECHANICS RULES).
  [OPEN] Which moment teaches the snap step by step: the first shot or the tutorial run.
  [OPEN] Where the lane pick is first taught, if it becomes a mechanic.
  [OPEN] When the shop and debt clock are first shown. (The hub's offer list comes in
         cycle 1, the stealth job after the audition: THE DAY, THE OPENING CYCLES.)


SAVING, SETTINGS AND ACCESSIBILITY
----------------------------------

  One campaign save, written when a segment starts and when it finishes, so a payout never
  applies twice and a quit resumes the segment in play (docs/main_spec.md, section 3).
  Stealth maps have their own checkpoints. Checkpoint days as saves to return to: not built.

  Settings, from the title menu: master, music and sfx volume, fullscreen, text speed;
  saved apart from the campaign (docs/chaac_run_spec.md, section 11).
  Skip of read lines in the VN is a must-have (MONEY, MISSING A WALL).
  [OPEN] Back-log and rollback in the VN.
  [OPEN] Manual saves or slots beyond the one campaign save.
  [OPEN] Assist options beyond AUTO RUN and stealth's minimum clear, key rebinding,
         chatter subtitles, colour-safe reticle tiers, shake and flash toggles.


SCOPE AND PRIORITIES
--------------------

  Build ONE dial end to end first (OPEN QUESTIONS 5).

  The minimum game is the VN, the runner, and the systems that tie them together in the
  story: debt walls, Hype, interviews, fan mail and auto run.
  (mine) Stealth story maps sit at outline beats 16, 18, 27-28, 35, 38, 39, plus the
  audition. If stealth is cut, those beats need VN or runner stand-ins.

  (proposed) Cut order: the stealth job first, then the Tunnel, then the stealth story
  maps.


OPEN QUESTIONS
--------------

  1.  THE ENDING. Settled 2026-11-19 -- see THE ENDING above.

  2.  "Only Drama <> Sympathy has different paths" does not match the bullets above:
      propaganda has two trees and Bloodlust has one. If the distinction is STORY
      BRANCHES versus ACCESS TREES, say so and it is consistent.

  3.  THE LOANSHARK CAN SOFTLOCK YOU. Money is tight by design, and a collector who
      wrecks your car until you pay can make the game unwinnable. It needs an escape
      valve: pay in labour, in footage, in a favour.

      Answered: the starting debt is a bank loan; the loanshark acts for a mysterious
      client who pays off the rest of it. At wall 1 he buys out the debt "as a favour to
      a rising up-and-comer" and asks nothing yet; the favour is repaid in service
      with the audition, the first stealth map, optional in days 6-10 and forced at
      wall 2 if refused. Wall 2 (day 10) is the scripted interest fakeout.
      After it, stealth jobs pay down or defer the debt. Misses after that follow MISSING A WALL. (THE DAY, THE OPENING
      CYCLES.)

  4.  THE SEX-APPEAL MODEL is now the game's physics and nothing in the fiction remarks
      on it. If the crudeness is the platform's model being satirised, it should read as
      the platform's. Craft question, not a comfort one: does any character object?

  5.  SIZE. Four dials times (choices + reads + access trees + trouble events) is a lot.
      Recommendation (mine): fill the dials one at a time as scenes need them, and build
      ONE dial end to end first -- that is what proves the read verb and the event
      pipeline work at all.

  6.  HYPE AS A MECHANIC. Answered: it is a mechanic, and the player sees it roughly,
      through the strobing analytics % and Chip's Hype app flame (THE METER, SEEING HYPE).
      [OPEN] How the variety-and-rest model works in numbers (how fast a repeated type
      stops paying, how much rest restores). Whether a third repeatable type, perhaps
      Tunnel, is needed to give variety some room. A big follower count can hurt without
      Hype: how, in play?


ENGINE REQUIREMENTS
-------------------

  Nothing above can be authored yet.

  -  The script can WRITE stats and deeds today (+ hype 5 and + spared_warden 1 both
     work) and cannot READ them. get_stat and has_flag exist in autoload/game_state.gd and are
     called from nowhere in the project. One conditional verb is the entire addition,
     placed so it attaches to the node it precedes, like @ glitch and @ auto.

  -  make_plain.ps1 drops ? blocks, so the reading copy will silently lose every choice.
     This is now a hard requirement rather than a nicety, because the design depends on
     choices being authored.


DEPENDENCIES
------------

  canon 11 ................ the campaign beats, and the stat list this document supersedes.
  canon 13 ................ Patriotism as the Ministry's belonging word, and the authority.
  canon 3 ................. water, certification, the counter-market, money slang.
  io_story_bible.md ....... the fork and both endings.
  outline.md .............. the beats in order; the first-stream tutorial.
  main_spec.md ............ Main, the calendar, slots, the save, the 40-day placement.
  chaac_run_spec.md ....... Day 1's run, the title menu, name entry, settings.
  stealth_spec.md ......... stealth, the job, the loanshark's first map, stealth slow motion.
  tunnel/design.md ........ Tunnel Escape, and its slow-motion rules.
  tunnel_port_plan.md ..... Tunnel as a segment.
  dossier_spec.md ......... the in-game files.
  demo_spec.md ............ the browser demos.
  punchlist.md ............ open mechanical items, and the engine gap.
