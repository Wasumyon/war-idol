# War Idol — project context

The map of the project. Read `AGENTS.md` first, then this, then `STATUS.md`. Keep it under a page; detail lives in the files it points to.

## The game
A hard-boiled sci-fi visual novel set on Io, Jupiter's volcanic moon. A broke, one-legged veteran
partners with a VTuber covering the war for money. Choices flag special events and lead to two
endings. Between story scenes there is a runner: a 5-lane infinite runner (Nikke-like) where you
film dangerous events with the cursor (Pokémon Snap-like). The twist: the AR visors render ordinary
human colonists as monsters.

## Engine
Godot **4.7.x**, GDScript, Forward Plus, 960×540. **The game is the root `game/` project**
(`game/project.godot`). `sandbox/` holds the old prototypes (frozen). `tunnel/` is what is left of the Tunnel Escape jam project (its port into `game/` is done except the play check).

- Main scene: `game/main/main.tscn` (**Main**), the one persistent scene. Layers: World /
  Story / HUD / Pause / Dossier (the files, an overlay, not a segment) / Transition / Debug.
- **Debug builds:** F3 opens the debug panel; F4 files every dossier entry; F5 toggles the visor
  reveal. A new key is one `_hotkey()` line in `game/ui/debug.gd` plus a `debug_*` function on
  Main; the panel lists them all. F6 plays the tunnel, F7 the runner, F9 a scene through the shared
  VN engine (all hub only; F9 is a dry run that saves nothing); F8 toggles the runner bend; F10–F11
  are free. Inside an engine scene, Shift+F1/F2/F3 are the engine's own debug tools.
- Autoloads: `GameState` (`game/autoload/game_state.gd`) — the save (`user://campaign.save`), stats, flags,
  chapter, player name, and the calendar position (day, slot, segment in play). `Game`
  (`game/autoload/vn_game.gd`) is the shared VN engine's state, under the name the engine needs: the live
  copy of stats, flags and name while an engine scene plays; `GameState` stays the campaign of record.
- **The calendar drives the game.** A day has two slots (day, evening). A slot is scripted (fixed
  segments) or free (the player picks an offer in the hub). Data: `game/calendar/calendar_data.gd`.
- **A segment** is a VN scene or a minigame. Its root emits `finished(result)` and never changes
  scene or advances the day; Main swaps it through the Transition layer and saves.
- Test: `powershell -File tools/run_tests.ps1` runs every headless test in `game/tests/` (must say 0 failed).

## Where things are
| path | what |
|---|---|
| `docs/io_story_bible.md` | **the big picture and the source of truth** — premise, twist, characters, Albrecht, acts, endings |
| `docs/canon.md` → `docs/canon/NN_*.md` | detailed rulings a scene must obey, one topic per file ("canon §4" = `docs/canon/04_narrator.md`) |
| `docs/outline.md` | the game's beats in order; up to the bandits' cell the LN's Volume 1 outline leads |
| `docs/ln/outline_vol1.md` | **the LN's Volume 1** (the contest entry): parts, chapters, status, word budget. The LN leads the story; the VN follows it once the LN is done |
| `claude/decisions.md` (Claude Project, not the repo) | settled decisions not yet applied to their home files; "Still open" is the to-do list |
| `docs/style_guide.md` | how to write: tense, voice, register, engine syntax |
| `docs/game_design.md` | the game design doc: overview, target experience, the day, the runner (filming, snaps, slow motion, failure), other minigames in brief, money and debt walls, Hype and the dials, flags, ending models, what the player sees, teaching, saving, scope |
| `docs/punchlist.md`, `docs/01_intro_punchlist.md` | open errors and considerations |
| `docs/main_spec.md` | Main, the calendar data model, the draft 40-day placement |
| `docs/dossier_spec.md` | the in-game files: entry format, unlocks, pre/post-reveal versions, glitched text |
| `docs/stealth_spec.md` | the stealth minigame (story beats and the on-foot job): rules, party, segment contract, build steps |
| `docs/chaac_run_spec.md` | Day 1's opening run (replaces the opener): beats, mechanics, build order, title menu and name entry |
| `docs/demo_spec.md` | itch.io browser demos of the minigames: shell, export presets, tooling (approved; tunnel demo built) |
| `docs/tickets/` | jobs Claude hands to the builders, one file each (`TEMPLATE.md`); checked ones move to `done/` |
| `scratch/` | git-ignored throwaway notes (hand-offs, scratch plans, pasted briefs); see `AGENTS.md`, Tickets |
| `docs/story_inbox.md` | story ideas noted mid-build, waiting to be sorted |
| `docs/songs/` | **every song's lyrics**, one file each; start at `docs/songs/README.md` (the index). Working copy: the Google Doc "Wasumyon — Songs" (https://docs.google.com/document/d/1Xdpvd9uNkfnrXywVxpNXb0RoLWnCtOBqJtkrhgvqhDE/edit) (all of Wasu's songs, one tab each; War Idol's are listed under "In War Idol"); the doc wins if they disagree |
| `docs/ln/` | **the light novel**: local mirror of the LN Google Docs ("War Idol — LN working" for writing, "War Idol — LN manuscript" for converted chapters; the docs win). UTF-8 `.md` tab snapshots, approved chapters, notes, and the script-to-prose conversion rules. Start at `docs/ln/README.md` |
| LN working doc tabs | Google Doc `1QdW9UXBso-h3bhZ4nNmt3XYDHkKXyW6AaFJrSQ8rw5M`. Volume 1: **Phoroneus** `t.0`, **Chip** `t.16hs052js5f5`, **Kathay** `t.cb0x5fdr4x3w`. Others: Read Me `t.asx72fl3kuhd`, Langley (Vol 2) `t.j5lcj1djdfj9`, Aysel `t.7mo9kh3gq7qv`, Albrecht `t.xmv5ufhl1cck`, Doc Map `t.vbzw5gldg0bk`, Feedback `t.duvuxhsggu5d`. Open a tab as `.../edit?tab=<id>`. To read one tab's text live (no snapshot): in the built-in browser on the doc, `fetch('/document/d/<doc id>/export?format=md&tab=<id>')`. Only read a tab when Wasu asks for that tab |
| `docs/voices/` | character voice profiles for writing lines (`ottenok.md`: Ott/Faceless) |
| `docs/` | every design doc: bible, canon, outline, specs, punchlists, `game_design.md`, the design-doc `.docx`, `stories/`, `boundarypush/` |
| `source_art/` | unshipped art and prompts (characters, backgrounds, enemy models, concept art, UI base, raw sources, review thumbnails, source music). Not part of any Godot project. `source_art/REFERENCES.md` says which sheets count for image generation |
| `docs/tunnel_port_plan.md`, `docs/tunnel/` | the tunnel port: plan, steps and inventory; the jam project's own design docs |
| `tools/` | scripts: `run_tests.ps1`, `stale_names.ps1` (fails the tests if a retired name comes back), `export_demo.ps1 <name>` (builds a browser demo zip into `build/demo/<name>/`), `commission.ps1`, `make_plain.ps1`, `make_flatline.ps1`, `stale_dossiers.ps1`, `link_engine.ps1` (links the shared VN engine in as `game/vn_engine/`); `tools/tunnel/` holds the jam project's generators, archived as they were (they do not run from there) |
| `game/vn_engine/` | **a link** (git-ignored) to the shared VN engine repo `E:\Work\AI\vn-engine`, also used by Apocalypse Years. Since ticket 018 every scene plays through it, via the wrapper `game/story/vn_segment.tscn`. Make it with `tools/link_engine.ps1`; rules in `AGENTS.md`, The shared VN engine |
| `game/story/` | the VN: the engine wrapper `vn_segment.tscn`/`.gd` (phone, quick menu, History, dossier, first shot on top of the engine's player; what Main plays) and its config `vn_config.tres`; the old fork `vn.tscn`/`vn.gd` (+ `script_effect.gd`) is unused and goes in ticket 020 (`inline_marks.gd` is still used by the dossier); `scenes/NN_*.txt` (the written scenes, plain text), `scenes/placeholder/` (stand-ins for unwritten calendar days), and Day 1's `opener/` and `first_shot/` |
| `game/main/` | **Main** (`main.tscn`, the conductor: layers, segment swap, save) and `transition.gd` |
| `game/ui/` | the overlay layers' scripts: `phone.gd`, `pause.gd`, `debug.gd` |
| `game/hub/`, `game/calendar/`, `game/dossier/` | the hub (placeholder layout), the calendar, the files screen (`entries/<id>.txt`; a scene line's `@ file <id>` files one) |
| `game/autoload/` | `GameState` (`game_state.gd`) and `Game` (`vn_game.gd`, the VN engine's state and War Idol's hooks into it) |
| `game/minigames/runner/` | the runner: `runner_segment.tscn` wraps the ported prototype (`run.tscn`/`run.gd` is the run itself, `player_craft.gd` the player's vehicle; R restarts, Enter ends with `{outcome, followers, money}`) |
| `game/minigames/stealth/` | the stealth minigame (`stealth.tscn` is the segment root) |
| `game/minigames/tunnel/` | Tunnel Escape, a segment (`tunnel_segment.tscn` is the root; `begin({"start": "intro"|"chamber_0", "ending": "sequence"|"none"})`, emits `finished({outcome: "escaped", deaths})`). Launched from the F3 debug panel (F6, from the hub, chamber 0, no ending); **not in the calendar yet** (its place in the story: after the crew saves Kathay, outline Beat 14, and again at Aysel's later ambush) and not yet play-checked in a window. Its tests are `game/tests/tunnel_*`. See `docs/tunnel_port_plan.md` |
| `game/demo/` | the browser demo shell (`demo_shell.tscn`: title, controls, segment, result) and `demo_entries.gd`, one entry per demo (tunnel only so far). Exported demos start here, not on Main, through the `demo` feature override in `project.godot`; presets are in `game/export_presets.cfg`. See `docs/demo_spec.md` |
| `game/assets/` | shared `img/` and `sfx/` (feature-specific art stays in its feature's folder) |
| `game/tests/` | headless tests, run by `tools/run_tests.ps1` |
| `sandbox/vn/` | the older copy of the VN and its drafts — superseded by `game/story/` |
| `sandbox/slice/` | the old runner prototype; copied into `game/minigames/runner/` (ported 2026-11-16), now frozen — edit `game/minigames/runner/` |
| `sandbox/wip/`, `sandbox/test*.tscn` | older car-physics tests, frozen |
| `tunnel/` | leftovers of **Tunnel Escape**, a minigame of this game (an escape sequence, like the one in Danganronpa 3; a short stealth/light-puzzle walk in 5 chambers), built for a game jam as its own Godot project. Its files have moved out; what remains is `project.godot`, the icon, a nested git repo and git-ignored files (`build/`, `_tools/`, `mainguy.*`). It no longer runs on its own and is deleted at the port's last step. Design doc: Google Doc "War Idol Tunnel Escape" |
| `_archive/` | superseded docs — do not use as reference |

## Rules
- **Before generating any image**, look the subject up in `source_art/REFERENCES.md`: attach its
  listed sheets as reference images and paste its Prompt and Never lines into the prompt.
- **Every fact lives in one file. The bible wins any conflict**; fix canon or the outline to match.
- Canon changes as the story is written. Record decisions; don't infer them from old drafts.
- **The narrative events and the calendar are in flux.** Treat every event, day, wall timing and
  scene placement as provisional until it is marked locked in `claude/decisions.md` (Project doc).
  They get locked one at a time; don't build on an unlocked one as if it were final.
- **All work is built directly in `game/`**, whoever or whatever writes it. `sandbox/` is the old
  prototype project, frozen. It is a separate Godot project, so `game/` cannot load its files:
  copy anything the game needs into `game/`.
- New playable content is a segment listed in `calendar_data.gd`. Never call
  `change_scene_to_file` in `game/`.
- Files starting `_` are drafts or generated reading copies (`_read_*.txt`). Don't edit them or
  use them as source unless asked (reading copies: see AGENTS.md, Source of truth).
- Inside `game/`, move files in the FileSystem dock, or on disk with Godot closed (then run `godot --headless --path game --import` and `tools/run_tests.ps1`); elsewhere (`docs/`, `source_art/`, `tools/`) use `git mv`. Commit to git before each step.

## Working here
How agents work, who does what, tickets, git and hand-off: **`AGENTS.md`**.
What is being worked on now: **`STATUS.md`** (this file no longer carries status).
Which design doc to load: core systems → `docs/game_design.md`; stealth → `docs/stealth_spec.md`; tunnel → `docs/tunnel/design.md` and `docs/tunnel_port_plan.md`; Chaac run → `docs/chaac_run_spec.md`. Load only the file the task needs.
