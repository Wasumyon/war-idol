# Moving War Idol onto the shared VN engine — plan

Ticket 016, written 2026-11-22. An audit: nothing in `game/` or the engine was changed.
Compared: War Idol's fork (`game/story/vn.gd`, 1293 lines) against the engine at
`E:\Work\AI\_vn-engine` commit `1cd8f15` (`vn_engine/vn.gd`, about 4000 lines). Engine ticket 001
(flags and conditions) was being built while this was written; this plan uses its syntax as that
ticket describes it and does not count on its code.

## 1. Open questions for Wasu (plain words)

1. **Mouse wheel up.** In War Idol it opens the History page. In the engine (and in Ren'Py) it
   goes back one line. Which one? *Suggestion: wheel goes back a line; History stays on the
   History button at the bottom of the screen.*
2. **The `tremble` shortcut.** Your two scenes define a shortcut called `tremble` (shake + zoom +
   the shuffle sound). The engine now has its own `@ tremble Name` (makes a character sprite
   shiver), and it wins. So your shortcut would stop working. OK to rename it in the scene files
   (5 lines, `00_prologue.txt` and `01_intro.txt`; the words of the story are not touched), for
   example to `@ quake`?
3. **Going back over a choice.** With the engine the player can go back past a choice and pick
   again (the Hype or other stats from the first pick are taken away). Ren'Py does the same. Is
   that fine for War Idol? *Suggestion: yes.*
4. **Debug keys in a scene.** In debug builds the engine uses F1 (jump to a bookmark), F2 (staging
   editor) and F3 (edit the current line). War Idol's F3 is your debug panel. *Suggestion: in War
   Idol the engine's three tools move to Shift+F1, Shift+F2, Shift+F3; your panel keeps F3.*
5. **Saving in the middle of a scene.** Today a save made mid-scene reopens at the start of that
   scene. After the move it can reopen on the exact line. Do you want that? *Suggestion: yes
   (stage 5). If not, stage 5 is dropped.*
6. **Engine extras.** These come free and start switched off: side portraits, character sprites
   on stage, H / right-click to hide the text box and look at the picture, removing the quote
   marks around dialogue. *Suggestion: switch on "H hides the text box" now; portraits and sprites
   wait for art; quote marks stay as you wrote them.*

### Decided by Wasu, 2026-11-22
**Rule: use Ren'Py's default player-facing behaviour everywhere** unless Wasu says otherwise.
1. Mouse wheel up goes back one line (Ren'Py). History stays on its button.
2. Rename the scene shortcut `tremble` to `quake` (`@ preset quake = ...`, `@ quake`); story words untouched.
3. Going back past a choice and picking again is allowed; the first pick's stats are undone.
4. In War Idol the engine's debug tools move to Shift+F1 / Shift+F2 / Shift+F3; War Idol's panel keeps F3.
5. Mid-scene saves reopen on the exact line: stage 5 is in.
6. Extras: H / right-click hides the text box, on now. Side portraits and stage sprites stay off until
   art exists. Quote marks stay as written (`strip_dialogue_quotes` off).

## 2. Risks

- **The engine is shared.** Stages 1–2 change it, and every change reaches Apocalypse Years.
  Each engine stage runs AY's tests (`regression`, `cinematic`, `rollback`, `playthrough`,
  `backlog`, and ticket 001's `conditions`) as well as War Idol's, and keeps old scripts and saves
  working.
- **`vn.gd` is being edited right now** (engine ticket 001; line numbers moved while this audit
  ran). Engine stages 1–2 start after 001 is merged, and ticket 002 (script checker) should not
  run at the same time as them: they touch the same file.
- **Two copies of the state during a scene.** The engine keeps stats, flags and the name in its
  `Game` autoload; War Idol keeps them in `GameState`. Section 4 says how they are kept in step.
  Getting this wrong loses a flag or a Hype point silently, so stage 3 tests it hard.
- **The engine's `Game` quits the game if its config is missing** (`get_tree().quit(1)`), and on
  start it sets the window size, the stretch mode and a window theme. War Idol already uses
  960×540 and `canvas_items`, so nothing should change, but stage 3 checks the window and every
  headless test.
- **Small look differences.** The engine's `@ glitch` uses a different shader from the fork's;
  its typewriter has no text-speed setting yet. Wasu checks these in the stage 4 playtest.

## 3. Feature table

"same" = same syntax and behaviour. "renamed" = the engine has it in another form.
"fork only" = War Idol has it, the engine does not. "engine only" = new for War Idol.

### Line types
| feature | status | notes |
|---|---|---|
| `Name: text` dialogue, one-word or `@ cast` names, `Narrator:` / `~:` | same | engine also strips a trailing `[expr]` and `(tone)` before the colon |
| narration, grouping, blank line gap, `---` / `@ page`, page turns when full | same | |
| `\|` extra click | same | |
| `? choice`, `-> label`, `->` alone ends, `== label`, `# comment` | same | |
| `+ stat n` | same | Hype is `+ hype n`; no written scene uses `+` yet |
| `Player:` / `{player}` | same | engine reads `Game.display_name()`; initial and blank names come from the config ("Blockhead", "Phoroneus") |
| `Name [expr]:` portrait expression, `Name (whisper):` / `(think):` tone, `//` page break in dialogue | engine only | |
| `+ flag x` / `+ unflag x`, `? text (if cond)`, `-> label if cond` | engine only (ticket 001) | values read through `Game.get_value(name)`, which War Idol overrides (section 4) |

### Directives
| feature | status | notes |
|---|---|---|
| modes: `fullscreen`, `narration`, `box`, `center`, `right`, `small`, `large`, `fast` / `speed` | same | |
| events: `stage`, `sfx`, `music`, `shake`, `glitch`, `auto`, `img`, `zoom`, `pan`, `sat`, `fade`, `input_name` | same | glitch shader differs (risk above); several `@ pan` on one line run in order in the engine |
| `@ preset name = a + b`, `@ cast` | same | **but** a preset named like an engine verb is ignored: War Idol's `tremble` (question 2) |
| `@ call first_shot`, `@ call phone` | renamed | engine parses `@ call` but does nothing with it ("not wired yet"). Stage 1 wires it |
| `@ file <id>` (dossier) | fork only | stays War Idol, as a hook (section 3b) |
| `@ show/hide/move/dash/hop/face/front/shake Name/tremble/camo/shatter/cutin/item/dim/flash`, `@ portrait`, `@ boxed`, `@ bookmark` | engine only | unused by War Idol scenes |

### Text marks
| feature | status | notes |
|---|---|---|
| `***`, `**`, `*`, `_`, `__`, `___`, backticks, `^x^`, `,,x,,`, `\*` literals | same | engine also protects BBCode tags from the marks (better) |
| sub / sup effect (`script_effect.gd`) | same | the two files have the same code; War Idol's copy can go |
| dossier terms underlined and clickable | fork only | hook (3b); clickable text is general, goes in the engine |
| `[[id\|shown]]` hand links, `{{text\|flag}}` glitch spans, `[glitch]` effect | fork only | hook (3b) |

### Behaviour around the text
| feature | status | notes |
|---|---|---|
| segment contract: `begin(args)`, `finished(result)`, never changes scene | fork only | engine has no `finished` signal and just shows "— end —". Stage 1 |
| play one file and stop | renamed | engine has `chapter_file`, but a loaded save forgets it and runs on into the chapter list. Stage 1 |
| start at a label (04 starts at `first_shot_capture` / `_miss`) | fork only | general; stage 1 (`begin` takes a label) |
| phone button on screen, `@ call phone` waits for the phone to close | fork only | stays War Idol; needs the engine's call / hold / resume |
| name entry panel | same | |
| History page (`ui/history.gd`, since launch, 500 lines) | renamed | engine keeps `backlog` (200 lines, per player) and emits `backlog_recorded`; rollback trims it |
| Skip read lines (button, hold Ctrl), read-line store (`GameState.mark_read`) | fork only | AY does the same in its own UI by poking the engine's private `_advance` / `_node_id`. General: the engine should offer it (stage 2) |
| quick menu (History, Skip, Menu) | fork only | stays War Idol UI |
| text speed setting (`SETTINGS.text_speed`) | fork only | general; stage 2 |
| rollback (wheel up / Page Up), hide UI (H), gamepad, translations, F1–F3 debug tools, text overlays, saves of the exact line (`vn_save.gd`) | engine only | |

### 3b. Where each fork-only feature goes

| feature | goes to | the hook the engine must offer |
|---|---|---|
| `finished(result)`, one-file play, start at a label | engine | `signal finished(result)`; `begin({"file", "label"})` or `play_file(path, label)`; one-file mode survives save/restore |
| `@ call` | engine | `signal call_requested(name, arg)`; the story holds (no click, key or `@ auto` advances) until `resume()` |
| `@ file <id>` | War Idol | **custom verbs**: the config lists verbs the game handles (`custom_verbs = ["file"]`); the player emits `directive(verb, arg)` on entering the line, before it is shown, also while replaying (so a loaded save or rollback lands with the right flags) |
| dossier terms, `[[ ]]`, `{{ }}` | War Idol | a **text filter** on `Game`: `filter_text(text, purpose) -> String`, default returns the text; called before the inline marks, for the shown line and (with `purpose = "backlog"`) for the backlog. War Idol's override calls `DOSSIER_DATA.mark_up`, with a new option to skip its own inline pass (else `\*` literals get marked twice) |
| `[glitch]` effect | War Idol | `Game.text_effects() -> Array`, extra `RichTextEffect`s added to both text labels |
| clicking a term | engine | **links**: a `[url=x]` click emits `link_clicked(x)` and never advances the line (the fork's `_link_hover` trick, made general) |
| phone | War Idol | uses `call_requested` + `resume()`; the phone button sits in War Idol's wrapper, above the engine player |
| first shot | War Idol | `call_requested("first_shot")`; Main swaps the minigame in as now |
| History page | War Idol UI, engine data | the page reads `backlog_recorded`; War Idol keeps past scenes' lines itself |
| Skip read lines | engine | public API: `advance()`, `waiting_on_player() -> bool`, `line_key() -> String`, `skip_mode`; the read-line store stays the game's (War Idol keeps `user://read_lines.save` and its key formula, so lines Wasu has read stay read) |
| text speed | engine | `var text_speed := 1.0`, multiplied into both typewriter rates |
| debug keys | engine | config fields for the F1–F3 keys (or `none`) |
| Hype and the other stats, `+ stat` | War Idol state | nothing new: `Game.stats` holds them during a scene (section 4) |

## 4. `Game` and `GameState`

The engine reads and writes `/root/Game` by name: `config`, `stats`, `flags`, `followers`,
`money`, `day`, `player_name`, `chapter_index`, and `display_name()`, `set_player_name()`,
`add_stat()`, `set_flag()`, `has_flag()`, `reset()`. Saves (`VNSave.GLOBALS`) and rollback copy
those variables directly, never through functions. So War Idol cannot make `Game` a thin front
for `GameState`: a rollback would write past it.

**Recommendation: a small subclass plus a copy at the scene's edges.**

- War Idol registers `Game` = `res://autoload/vn_game.gd`, which `extends
  "res://vn_engine/game.gd"`. It adds nothing the engine must know. It overrides
  `get_value(name)` (ticket 001) to answer from `Game` first, then from `GameState` for names
  only War Idol has (`rig_debt`, `first_shot_outcome`, dossier state), and the stage 2 hooks
  `filter_text` and `text_effects`. The config `game/story/vn_config.tres` (named by the engine's config setting in
  `project.godot`) lists `stat_names` = `hype, sympathy, bloodlust, drama, patriotism` (to follow
  `docs/game_design.md`'s dials when those change), names "Blockhead" / "Phoroneus", folders
  `res://story/scenes/`, `res://assets/img/`, `res://assets/sfx/`, `res://assets/music/`, and an
  empty chapter list (War Idol picks files itself).
- **`GameState` stays the campaign of record.** When a VN segment starts, the wrapper copies
  `stats`, `flags`, `player_name`, `followers`, `money`, `day` from `GameState` into `Game`. While
  the scene plays, `Game` is the live copy: choices, `+ stat`, `+ flag`, rollback and saves all
  work on it. When it ends, the wrapper puts the end state in its result
  (`finished({"vn_state": {...}})`) and `GameState.complete_segment` writes it in the same single
  save as the segment's outputs. Main Menu mid-scene still throws it all away, as now.
- Two things in War Idol look at flags *during* a scene: the dossier (is an entry filed?) and the
  glitch spans (`{{text|flag}}`). The `@ file` hook therefore sets the flag in both `Game.flags`
  (so it saves and rolls back with the scene) and `GameState.flags` (so the dossier sees it at
  once). The copy at the end makes them agree.
- The engine never learns about `GameState`.

Not chosen: making `GameState` itself extend the engine's `game.gd` (one autoload under two names
is not possible, and renaming `GameState` touches every file in `game/`); sharing the same
Dictionary objects between the two (saves and rollback replace them with copies, so the link
breaks on the first rollback).

## 5. The segment contract

A new War Idol scene, `game/story/vn_segment.tscn`, is the segment root. It holds the engine
player (`res://vn_engine/vn.tscn`) as a child, plus War Idol's own phone button, phone and quick
menu on top.

- `begin(args)`: `{"file": path}` for a calendar scene; `{}` for the Day 1 opening, which walks
  `GameState.chapters` from `GameState.chapter_index` (start label `first_shot_<outcome>` in
  `04_mission_clear.txt`, as the fork does). Each file plays in one-file mode; between files the
  wrapper calls `GameState.advance_chapter()` (one save, as now).
- `call_requested("first_shot")`: the wrapper calls `GameState.start_first_shot()` and passes the
  call on to Main, which swaps the minigame in and later shows a fresh VN segment, as now.
  `call_requested("phone")`: the wrapper opens the phone and calls `resume()` when it closes.
- `directive("file", id)`: as above; emits `filed(id)` for Main's dossier toast.
  `link_clicked(id)`: emits `term_clicked(id)`. History and Menu: the same signals as now
  (`history_requested`, `menu_requested`), so Main's wiring in `_show_vn` changes only its scene.
- The engine's `finished`: the wrapper adds `vn_state` and emits its own `finished(result)`.
  Nothing calls `change_scene_to_file`.
- The engine's debug jump (F1) calls `Game.reset()` and replays chapters from the config list,
  which is empty in War Idol: it shows nothing useful until bookmarks are used. Leave it.

## 6. Saves

- **`user://campaign.save` keeps loading.** Stages 1–4 do not change its format (version 2). The
  segment in play is still saved by name and replays from its start on Continue, as now.
- **Stage 5 (if Wasu says yes to question 5)** bumps it to version 3 with one new key, `vn_line`:
  the engine's `VNSave.capture()` of the line on screen, or `{}`. `_checked` upgrades a version 2
  save by adding `vn_line = {}`, so every old save still loads (at its segment's start). A manual
  save mid-scene stores that capture in its slot file (an extra key; old slot files have none and
  load as now). Loading one: `GameState` loads the segment-start state, the wrapper calls
  `VNSave.restore()`, which puts the mid-scene `Game` state and the screen back. If the scene file
  was edited since, the engine restarts the scene from the top (its `CHAPTER_UPDATED` rule).
- War Idol uses the engine's `capture` / `validate` / `restore` only, never its `write` / `read`
  (its fixed slot names in `user://vn_saves/`). The engine's `validate` today rejects any save
  whose file is not in `config.chapters`; stage 1 makes it accept a one-file save checked against
  the file itself.
- `user://read_lines.save` keeps its key formula (file path + speaker + text), so read lines stay
  read. `user://settings.cfg` is untouched.

## 7. Script changes

Checked every line of `game/story/scenes/` (5 scenes, 2 placeholders). Almost everything plays
the same. To change (needs Wasu's yes, question 2):

- `00_prologue.txt` line 36 (`@ preset tremble = ...`) and lines 51, 70, 73 (`@ tremble`);
  `01_intro.txt` line 55 (the preset) and line 110 (`@tremble`, no space; fine in both players).
  Rename the preset, e.g. `@ preset quake = shake + zoom 1.15 + sfx shuffle` and `@ quake`.

To watch, no change needed:

- `01_intro.txt` line 325: `I order a [choice] for myself.` shows the literal `[choice]` in both
  (an unknown BBCode tag). Probably a writing placeholder.
- `03_car.txt` lines 30, 37, `04_mission_clear.txt` line 36: `Player: [i]...[/i]`; fine (the
  bracket is after the colon).
- Dialogue in double quotes (`S: "Privetstuyu..."`) keeps its quotes unless `strip_dialogue_quotes`
  is turned on (question 6).
- No scene uses `+ stat` or `@ file` yet, so nothing there to convert.
- The two `@ call` lines and the `== first_shot_capture` / `_miss` labels stay as written.

## 8. Stages

Each is one ticket. Engine stages are committed in the engine repo and logged in its
`CHANGELOG.md`; War Idol stages here.

**Stage 1 — engine: the segment contract.** (Opus; engine repo; after ticket 001 is merged.)
`signal finished(result)`; one-file play that stops at the end and survives save/restore
(old saves stay chapter-mode); start at a label; `@ call` → `call_requested(name, arg)` with
hold / `resume()`; `validate` accepts one-file saves. Tests (in AY's `vn-engine/tests/`, as ticket
001 does): play one file to the end and get `finished`; start at a label; a call holds clicks,
keys and `@ auto` until resume; save and restore mid-file stays one-file; an old chapter save
still loads. AY's five tests pass. War Idol: nothing to playtest.

**Stage 2 — engine: text and input hooks.** (Opus or Sonnet; engine repo.) `custom_verbs` +
`directive(verb, arg)`; `Game.filter_text()` and `Game.text_effects()`; `[url]` links →
`link_clicked`, no advance; `text_speed`; config fields for the F1–F3 debug keys; the public skip
API (`advance()`, `waiting_on_player()`, `line_key()`, `skip_mode`). Tests: each hook with a
fixture script; a link click does not advance; default config behaves exactly as before. AY's
tests pass. Playtest: none (AY's team may want to try skip).

**Stage 3 — War Idol: the wrapper, side by side.** (Opus: it crosses `GameState`, Main and the
dossier.) `game/autoload/vn_game.gd` + `Game` autoload + the engine's config setting in `project.godot`; `game/story/vn_config.tres`;
`game/story/vn_segment.tscn/.gd` with the copy in/out, `@ file`, links, glitch, phone, first shot,
quick menu, History feed, Skip on the read-line store. Not used by the calendar yet: an F-key in
the debug panel (F9) plays any scene file through it. Tests: a **parity test** that parses every
scene with both players and compares the lines (speaker, text, choices, labels); playing each scene
to the end through the wrapper; `vn_state` round trip (a `+ hype` and an `@ file` reach
`GameState` after the segment, and not before Main Menu); every existing test still passes.
Playtest: F9, play the five Day 1 scenes; check text, pictures, sound, the phone, name entry.

**Stage 4 — War Idol: switch over.** (Sonnet.) The `tremble` rename (once Wasu agrees); Main's
`_show_vn` builds the wrapper instead of the fork; the Day 1 opening and the first shot run
through it; `dossier_test` and `menus_test` move from the fork's private variables to the wrapper.
Mouse wheel and debug keys as Wasu decided. Tests: all, `first_shot_campaign` included.
Playtest: New Game through Day 2's scene: History, Skip (Ctrl), going back a line, clicking a
dossier term, the phone receipt, Esc menu, Main Menu then Continue.

**Stage 5 — mid-scene saves.** (Opus: save format.) Only if Wasu wants it (question 5).
`GameState` version 3 with `vn_line`, the upgrade from 2, manual and restore slot files carrying
the line. Tests: a version 2 save loads; a mid-scene manual save reloads on its line with its
Hype; an edited scene restarts from the top; the restore-point and manual-save tests still pass.
Playtest: Esc → Save mid-scene, quit, Load: same line, same picture and music.

**Stage 6 — clean-up.** (Haiku or Sonnet.) Delete the fork (`game/story/vn.gd`, `vn.tscn`,
`script_effect.gd`) and the stand-ins the engine now covers; move `inline_marks.gd` use in the
dossier onto a copy that matches the engine's (or keep it, documented); add the retired names to
`tools/stale_names.ps1`; update `CLAUDE.md`, `AGENTS.md` ("Not migrated yet"), `STATUS.md`,
`docs/style_guide.md`'s engine syntax section (via Wasu). Tests: all, stale names included.
Playtest: one full Day 1 to Day 3 run.

## 9. Things that surprised the audit

- The engine has no way to end a scene for a host game: no `finished` signal, and `@ call` is
  parsed but does nothing. These are the engine's biggest gaps for War Idol.
- The engine's saves only work for files in its chapter list; War Idol plays files one by one.
- War Idol's `tremble` shortcut is silently swallowed by the engine's new `@ tremble` verb (engine
  ticket 002's script checker could warn about a preset named like a verb).
- F3 is taken in both: War Idol's debug panel and the engine's line editor.
- Skip-read-lines is not in the engine; Apocalypse Years builds it in its own UI by calling the
  engine's private functions. Putting it in the engine helps both games.
- No written scene uses `+ stat` or `@ file` yet, so the Hype and dossier hooks can be built and
  tested before any story depends on them.
