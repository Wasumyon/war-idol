# War Idol — status

Updated at the end of every session (see `AGENTS.md`, Hand-off). Last update: 2026-11-21 (ticket 011 written).

## Focus
- **The runner and the stealth minigame.** Both will be playtested through upcoming game jams.
- Story is written as it comes; ideas that turn up mid-build go to `docs/story_inbox.md`.

## Next
- Runner: the hazard and controls redesign is written (`docs/game_design.md`, THE RUNNER, 2026-11-20). Ticket 009 built 2026-11-20 (new controls, one look per hazard action, split cap 5/60/1 in `Hazard.CAPS`, emitter box and blast hitboxes, `RouteDef.lane_weights`; test `runner_hazard_rules`). Ticket 010 built 2026-11-21 (rev-up 8 s / 4 s on restart, placeholder chat, ROUTE LOCKED visor overlay, edge bump; test `runner_rev_up`). Next: playtest in a window; then hook followers and money into the payouts.
- Story: loanshark raids ANANKE (Beat 28A) and LETHE (36A) added as proposed beats; Kathay is crew. Open questions are in the beats.
- Stealth: ticket 006 (sprint and stamina, automatic crouch, sprint-only noise, ? and ! marks, hearts, fading crisis, sleepers), then ticket 007 (the three chase types, drones, Q chase lines, chase room). Then build step 4 (aim mode, takedown, Chip's distraction) in `docs/stealth_spec.md` §11.
- Tunnel: ticket 011 done 2026-11-21 (guards draw behind the pillars and crates in chambers 2–3; vent grates and worm clusters drip blood). Part of the step 8 play check below.
- Tunnel port: step 8 next (Wasu's play check in a window), per `docs/tunnel_port_plan.md`. Step 7 done: F3 panel / F6 launches the tunnel from the hub (`debug_tunnel` on Main); not in the calendar; `tunnel_from_main` test covers the round trip.
- Demo builds: the shell (`game/demo/`) and the tunnel web demo are built (2026-11-17); `tools/export_demo.ps1 tunnel` makes the zip. Next: Wasu tries it in a browser (below), then the runner demo, then stealth (`docs/demo_spec.md`, build order).
- Ticket 001 (open): the default player name in code becomes Phoroneus.
- Ticket 008 (menus): steps 1–6 built 2026-11-20 (Music/SFX buses, `user://settings.cfg`, title screen, in-game menu on Esc, History, Skip of read lines). Step 7 built 2026-11-20 (restore points: 1-6 kept, default 3, made at every 5th day and before segments marked `restore` in `calendar_data.gd`, none marked yet; Load on the title and in the in-game menu, with a confirm). Waiting on Wasu's playtest. **Overlap:** the Apocalypse Years VN engine is building its own backlog and skip, to be ported here later; ours are stand-ins to swap then: `game/ui/history.gd`, the read-line store in `GameState` (`mark_read`/`is_read`), and the History/Skip hooks in `vn.gd` (`HISTORY.record`, `_skip_step`, the quick menu).
- Ticket 013 (manual saves): built and reviewed 2026-11-21. Six manual slots (Esc → Save; a save mid-scene or mid-run holds its start until the VN engine port), and Load lists Saves and Autosaves on the title and in the in-game menu. Waiting on Wasu's playtest.
- Day 1 opening run: build order in `docs/chaac_run_spec.md` §10.

## Waiting on Wasu
- Ticket 010: play a runner run and check the start. The rig should cruise from about 40% speed to full over 8 s while the chat (top left, placeholder lines) scrolls, the lane lines draw in green, X's appear on both shoulders and "[ ROUTE LOCKED ]" blinks three times in the sky; then hazards begin and the timer starts. R restarts with a 4 s rev-up. Steer into the outer edge of lane 0 or 4 for the bump (shove, shake, flash; the thunk has no sound file yet: drop one at `res://assets/sfx/bump_thunk.ogg`). Rev-up lengths, `rev_up_lines` and `lock_color` are in each route's `.tres`; F3 `start_t` above 0 skips it. The look (green, X size, text size) is provisional.
- Ticket 009: play a runner run (F3 panel, or a runner day) and check the controls (hold left click to duck, Q or the back thumb button to snap, S to brake) and the looks (magenta orb = dodge, cyan = duck, pale streak = ignore, rust = obstacle). The player's own things (streamer, hover glow, dash bubble, HUD rings) are now green, to keep them off magenta and cyan: say if that's wrong. The caps (5/60/1) and colours are provisional.
- Ticket 008: play the menus in a window (launch → title; Esc in a scene; Settings sliders; mouse wheel up for History; Skip or hold Ctrl on a replayed scene), and Load: finish Day 4 (Rest twice), play on, then Esc → Load → the Day 5 entry; Settings → Restore points. Story-side, mark which segments get a `restore` mark and place the debt walls when the calendar locks. Note: the Tunnel still has its own Esc menu, and its volume slider moves the Master volume. Also Esc → Save into a slot, then Load it (ticket 013).
- Review the three-view buggy concept sheet in `source_art/buggy-concept-sheet.png`.
- Review the porcelain prop finish and two alternate colors in source_art/porcelain-prop-study.svg.
- Review the cel-shaded parade costume turnaround for Aysel in `source_art/aysel-parade-model-sheet.png`.
- Try the tunnel demo in a browser and compare it with the live itch.io page: run `powershell -File tools/export_demo.ps1 tunnel`, then `python -m http.server 8000 --directory build/demo/tunnel/web` (a web build will not run by double-clicking `index.html`), open http://localhost:8000, play to the end. Upload it yourself when happy (steps in the session report; itch.io: new page, HTML5, upload the zip from `build/demo/tunnel/`).
- The feedback link for the demos' result screen: put the URL in `FEEDBACK_URL` in `game/demo/demo_shell.gd` (or give it to Claude).
- Play the tunnel from F3 (or F6) in a window and sign off on the look (tunnel port step 8).
  Also check ticket 011: a guard passing a pillar drops out of view and his light shows around it, not over it (say if he is hidden too long behind chamber 3's wide pillars); the player's own torch no longer lights chamber 2's pillars (chamber 3 already worked that way; one line in `player.tscn` if it looks wrong); the blood drops are small (about 2–5 px at zoom 1), so say whether they read in the dark (drop size is a constant in `vent_lunger.gd` / `tubeworm_cluster.gd`). The acid is quieter (playtest: players feared it): the sizzle is down 8 dB and the bubbling warning is down 8 dB (16 dB when it's for a guard), tunable in the Sound group of `acid_pool.gd`; say if the warning is now too easy to miss. Ticket 012: chamber 1 now has a harmless acid film from x ~150 and a gentle slope (x 200–375) into the first pool; check that the film reads as acid, that he walks the slope cleanly, and whether players still stall. Chamber 2's entry vent (x 650) is removed: the first vent is past the gate, the one the guard dodges; check the approach still feels tense enough.
- A yes or no on the outline's proposed beats and punchlist B10–B14.
- Dossier spec §9 story points; stealth spec §10 points.
- The open story items in the decisions log ("Still open").
- Log in the decisions log: the new Tank sheet (`source_art/characters/tank-character-sheet.webp`) replaces canon §10's look (two mechanical gauntlets, flat round pauldrons, no visible prosthetic leg); then canon §10 gets updated. Open: do her goggles still follow the "clean eyes, never AR" rule?

## Threads
- **Stealth design (2026-11-20).** Settled with Wasu and written into [the stealth spec](docs/stealth_spec.md): three chase types (sentry, melee, charger), with drones on the same types; type read by silhouette plus a visor tag in Q; Q draws lines of fire and run paths (an experiment); guard stamina bars in real time while chasing; ? and ! marks; sprint-only footstep noise and automatic crouch in low cover; contact −1 heart, zero hearts → checkpoint; bodies removed; crisis fades; a woken sleeper stays awake at his post; types taught by a safe chase to watch and by scripted spots. Tickets 006 and 007 written. Still open (§10): behaviour variants per map, alarm level or difficulty; which safe chase teaches each type; the job's payout after an alarm; the drone list; executing a peel.
- **Image generation (2026-11-19).** `source_art/REFERENCES.md` lists the sheets that count; the CLAUDE.md rule and the `war-idol-image-gen` skill (`.claude/skills/`) use it. Tested once (`source_art/characters/nemean-insignia-patch-test.png`).
- **Main design review (2026-11-18).** Wasu's direction on pacing and interviews is in `docs/game_design.md`. Revisit whether Albrecht's interview is optional or fixed once his early appearance is written. Try the two-slot rhythm in playtests before considering a third.
- **Restructure** (done 2026-11-16; the plan is archived). **Old names are retired**: `car/`, `vn/` as the project folder, `MainGame`, the `Game.` autoload, `maingame_spec.md`, `vn_game_design.md`, `campaign_phone.gd`, `HANDOVER.md`, and in the runner `slice.*`, `runner.gd`, `runner_placeholder.*`. `tools/stale_names.ps1` (run by the tests) fails if one comes back in `game/` or the live docs.
- **itch.io demos** of tunnel, runner and stealth, exported from `game/`: `docs/demo_spec.md` (approved 2026-11-17). Shell + tunnel demo built and checked in a browser up to chamber 0; nothing uploaded. Runner and stealth demos: one entry in `game/demo/demo_entries.gd` and one preset each.
- **Tunnel Escape:** finished as a jam piece. Being ported into `game/minigames/tunnel/` by `docs/tunnel_port_plan.md` (steps 1–6 committed 2026-11-16/17: it runs as a segment, `tunnel_segment.tscn`, and all twelve tunnel tests run through it; step 7 added a debug-panel launch; not yet played in a window). The three open points are answered and settled in the plan.
- `docs/outline.md` is in the bible's three acts (2026-11-15). Its *proposed* beats and punchlist
  B10–B14 wait on a yes before scenes are written against them.
- Fill the calendar: days 2–40 are placeholders, placed by `docs/main_spec.md` §2.
- Runner: ported into `game/minigames/runner/` behind the segment contract (2026-11-16), a straight copy, not playtested in a window. Next: playtest, then hook its followers/money into the outcome payouts (the calendar currently pays fixed per-outcome amounts).
- The hub's real room (3D bunker, characters possibly 2D); News/Stats is a stub.
- Dossiers: built from `docs/dossier_spec.md` (merged 2026-11-16), four placeholder entries, no
  `@ file` in any scene yet. Next: settle its §9 story points, then write entries and file them in scenes.
- Stealth minigame: specced in `docs/stealth_spec.md` (2026-11-15, chase and recovery rules 2026-11-20); build steps 1–3 are in (map, guards and detection, noise and concealment); tickets 006–007 next; its §10 points are open.
- Update `GameState` stats to match `docs/game_design.md` (the dials), and move `lane_x()` out of it.

## Character art awaiting Wasu's review
- Phoroneus's character sheet is ready in source_art/phoroneus-character-sheet.png. Wasu can review the cape and service coat for use in the game.
- Three cloak insignia treatments are ready in source_art/phoroneus-cloak-insignia-study.png. Waiting for Wasu to choose a treatment before the turnaround and pose sheets.
