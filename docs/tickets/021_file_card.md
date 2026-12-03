# Ticket 021 — the file card (item and location reveal)

**For:** GPT (Astra)   **Written by:** Claude, 2026-12-02   **Status:** open

## Goal
A scene line `@ call card <id>` files a dossier entry and, the first time, holds the story on a
full-screen card that shows the entry's picture, name and a short description, with Continue.
Two layouts: an **object** (Chip's glass badge) and a **place** (a new location). The approved
mockups are in `source_art/ui_base/file_card/`: `file_card_object.png` and `file_card_place.png`
(rendered at 2×, so 1920×1080 = the 960×540 screen), plus the `.html` each was drawn from (open it
in a browser for exact sizes and colours). Wasu's canvas: https://claude.ai/artifact/NLmZbjhT7HYT9nhubZcWeC

## Read first
- `AGENTS.md`, `CLAUDE.md`
- `source_art/ui_base/file_card/` (the mockups)
- `docs/dossier_spec.md` §2–3 (entry files, filing, the toast)
- `game/story/vn_segment.gd` (`_on_call`, `_on_directive`, the phone: the card copies how the
  phone holds the story and resumes it)
- `game/dossier/dossier_data.gd`, `game/dossier/dossier.gd` (`notify_filed`)
- `game/ui/debug.gd` (adding a hotkey)

## You may change
- New: `game/story/file_card.gd` (+ `.tscn` if you want one), `game/tests/file_card_test.*`
- New: `game/assets/fonts/` (the three fonts below and their `OFL.txt`)
- `game/story/vn_segment.gd`, `game/dossier/dossier_data.gd`, `game/ui/debug.gd`,
  `game/main/main.gd` (the debug function only)
- `game/dossier/entries/placeholder_*.txt` (add `card:` lines to two placeholders for testing)
- `docs/dossier_spec.md` §2 (add the two header keys below, nothing else)

## Do not touch
- Scene files (`game/story/scenes/`), story docs, canon, real dossier entries. Wasu writes the
  badge entry and the `@ call card` line himself.
- The shared VN engine (`game/vn_engine/`). If it can't do what step 1 needs, stop and report.

## Decisions you need
- **The card files the entry** (Wasu, 2026-12-02). `@ call card <id>` does everything `@ file <id>`
  does, plus the card. It is reusable for any entry.
- **Shown once.** The card shows only the first time the campaign files that entry (the same test
  `_on_directive` uses: `GameState.has_flag("file:" + id)` was false). On rollback, reload,
  replay or when already filed: set the flags as usual and `player.resume()` at once, no card.
- **The card replaces the toast** for that entry: don't emit `filed` when the card shows
  (`notify_filed` only shows the toast). Still emit it when the card is skipped because the entry
  was filed some other way? No: if it was already filed there is nothing new to announce.
- **Two new entry header keys** (add to `HEADER_KEYS`, parse, and to dossier spec §2):
  - `card:` the card's description, 1–3 sentences in the narrator's voice. Inline marks as in
    entries. If missing, the card still shows, with no description.
  - `card_kind:` `object` (default) or `place`. Sets the layout and header.
  - The picture is the entry's existing `image:`. If it has none, show the layout's placeholder
    shape (the ash bloom alone, or an empty plate frame).
- **Unknown id** (no entry): `push_warning`, resume, no card.
- **The look** (copy from the mockup; positions are at 960×540):
  - Behind: the VN screen stays, darkened with a vignette (≈ 55% black in the middle, ≈ 88% at
    the edges) and blurred if cheap (a blur shader on a back-buffer copy is fine; skip the blur if
    it costs more than a small shader).
  - **Visor frame:** four corner brackets 26 px, 1.5 px line, 16 px from each edge, colour
    `ACCENT`. Top-left small text `V-FILTER · REC ●` (the dot blinks, 1.2 s), top-right
    `DOSSIER · <CATEGORY NAME IN CAPS>` (from `category_name`). 10 px, letter-spaced, Chakra Petch.
  - **Header:** `FILE ADDED` (object) or `LOCATION ADDED` (place), Chakra Petch SemiBold 26 px,
    letter spacing 7, colour `#ece6cf`, centred, top at y 34. Under it a 380 px rule (1 px, fading
    at both ends) with a short accent tick in the middle.
  - **Object layout:** a dark ash bloom about 225×185 centred at (480, 210) (`card_bloom.png`
    texture slot; until it exists, a soft dark-brown ellipse). The picture centred on it, about
    112×150. A target box of four 14 px accent brackets around the picture (144×176) with an
    accent scan line moving top to bottom every 2.8 s. Small labels left and right of the box
    (`OBJ 01`; leave the right label empty for now).
  - **Place layout:** a wide plate 452×214 centred at (480, 205): the picture cropped to fill,
    inside a torn edge (`card_plate_mask.png` slot; until then plain rectangle). An accent scan line
    sweeping left to right every 3.4 s. No "you are here" marker yet (where it goes depends on each
    picture; leave a hook: an optional `card_marker: x, y` header in plate pixels, drawn as the
    mockup's diamond + "YOU ARE HERE" if present).
  - **Banner:** a dark torn strip (object 740×62 at y 322; place 660×62 at y 300, overlapping the
    plate's bottom) — `card_banner.png` slot, until then a `#1c1b19` rectangle. A rust-red stamp
    (`#a3352a`) on its left end (`card_stamp_object.png` / `card_stamp_place.png` slots; until then
    nothing). The entry's `title` in Saira Stencil One, 31 px (34 if it fits), `#ece4c6`, centred.
  - **Description:** Spectral 16 px, line height 23, `#ddd6bd`, centred, 580 px wide, under the
    banner (y 398 object, y 380 place).
  - **Buttons** at y 470, centred, 18 px apart: `CONTINUE [SPACE]` (Chakra Petch SemiBold 15,
    dark plate, thin `#6b6553` border, key cap on the right) and a plain-text `OPEN IN FILES` in
    the accent colour.
  - `ACCENT = Color("#c9d36a")`, one constant (the visor colour is provisional).
  - Card fades in over 0.25 s and out over 0.15 s.
- **Input:** Space, Enter, a click on Continue, or Esc close the card and resume the story.
  `OPEN IN FILES` closes the card, resumes, then emits `term_clicked(id)` (same as clicking an
  underlined term: the files open on it). Clicks elsewhere do nothing. While the card is up the
  story can't advance, skip and auto are off (as with the phone).
- **History:** when the card shows, record a History line: `File added — <title>`.
- **Fonts:** Chakra Petch (400, 600), Saira Stencil One, Spectral (400, 400 italic), all SIL OFL
  from Google Fonts, into `game/assets/fonts/` with their licence files. If you can't download
  them, use Godot's default font, keep the names as constants, and say so in the report.
- **Not in this ticket:** the post-reveal glitch (later), the real art, the badge entry text.

## Steps
1. Check that the engine passes the second word of `@ call card <id>` as `arg` to
   `call_requested(name, arg)`. If not, stop and report.
2. Dossier data: add `card` and `card_kind` (and the optional `card_marker`) to the parser and
   entry dict; spec §2 gets three lines describing them.
3. Build the card (`file_card.gd`): `show_entry(id)`, `closed` and `open_files_requested(id)`
   signals. It owns its look and nothing else.
4. `vn_segment.gd`: a `"card"` case in `_on_call` with the rules above; add the card on top of
   the player, under the phone.
5. Debug: F10 = "Preview file card": shows the card for the first entry that has a `card:` line,
   on the Debug layer, without filing anything. Two placeholders get `card:` lines, one with
   `card_kind: place`, so both layouts can be seen.
6. Test `file_card_test`: `card:`/`card_kind:` parse; first `@ call card` holds and shows;
   a second call with the entry filed resumes without showing; unknown id resumes; the place
   layout is chosen by `card_kind`.

## Done when
- [ ] F10 from the hub shows both layouts (press again to cycle), and they look like the mockup
- [ ] A test scene line `@ call card placeholder_feed` holds the story on the card the first time;
      Continue and Space go on; rolling back over it doesn't show it again
- [ ] `OPEN IN FILES` opens the files on the entry
- [ ] `powershell -File tools/run_tests.ps1` says 0 failed
- [ ] committed (on its own branch off `master`)

## Report back
What changed, in plain words. How Wasu checks it. The engine answer from step 1. Anything you
stopped on.
