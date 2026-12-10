# War Idol — the light novel (LN)

The LN is a separate book built from the same story as the VN. This folder is its local mirror.

## Where the text lives
- **Writing happens in the Google Doc "War Idol — LN working"** (id 1QdW9UXBso-h3bhZ4nNmt3XYDHkKXyW6AaFJrSQ8rw5M). **Story-arc tabs (the only tabs read as story and counted for LN word counts):** `Phoroneus` (prologue to the contract), `Chip`, `Kathay`, `Langley`, `Aysel`, `Albrecht`. Read one tab at a time (never the whole doc if a single tab or snapshot will do). **Never read `Overflow`.** **Do not read meta/non-story tabs as story** (`Read Me`, `Doc Map`, `Feedback`, `Assorted Interviews`) unless Wasu explicitly asks.
- **Converted chapters go to the Google Doc "War Idol — LN manuscript"** (id 1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU), one tab per arc, matching the working doc's tabs. Claude's additions are red until Wasu approves a chapter; then the red comes off.
- **Manuscript layout: web style** (2026-12-05): a 10 pt gap after each paragraph, no first-line indent. Centred `* * *` only for a jump in time or place.
- **The Google Docs win** if they disagree with anything in this folder.

## What is in this folder
- `snapshots/` — cheap UTF-8 Markdown copies of working-doc tabs, for agents to read and search. Name: `<tab>_working_<date>.md`. Claude's red text shows as **bold**. Re-take a snapshot before relying on it; Wasu edits the doc daily.
- `chapters/` — approved manuscript chapters, one file each (`ch00_chaac.md`, ...), copied from the manuscript doc once approved.
- `outline_vol1.md` — Volume 1 (the contest entry): parts, chapter order, status, word budget. The game's beat list stays in `docs/outline.md`.
- `notes.md` — typo fixes, open questions and proposals per chapter.
- `fix_notes/` — the notes behind the yellow ⟦?N⟧ marks in the working doc, one file per tab (`fix_notes_<tab>.md`: mc-chip, kathay, kathay_warrens, langley, collector). Moved out of `scratch/` 2026-12-08.
- `war_idol_ln_tracker.xlsx` — progress tracker per arc (drafted / converted / approved, pace to the deadline). Its max target is set to 65k; the 2026 contest allows 75k.
- Older sources, outside this folder: `docs/stories/` holds the pre-Google-Doc drafts (`war-idol-ln-draft.txt`, *Finding a Connection*, *Chip's Concert*, `test.txt`); canon and the scene files cite them there.

## File rules
- Markdown (`.md`), UTF-8.
- VN scene scripts stay `.txt` in `game/story/scenes/`: the engine reads those, not this folder.

## Converting VN script to LN prose (Wasu's rules, 2026-12-05)
Full guide for any project: `E:\Work\AI\ai-optimization\rules\vn-ln.md`. The War Idol specifics:
- Wasu's lines are his: dialogue word for word, narration as written. Obvious fixes (typos, a missing word, tense slips inside a scene) go straight in: new text red, old text deleted. Other suggestions: new text red, cuts red strikethrough, the reason in red `<angle brackets>`; in chat, `Now:` / `Try:` / `Why:` lines.
- Speaker tags go; attribution comes from action beats and context, "said" only where needed, no said-bookisms.
- Stage directions and sprite moments become short prose beats. Add a line of setting or a first look at a character only where the VN's art did that work, and only from the script or checked art; otherwise `[TK: setting]`.
- P narrates in first person; tense per `docs/style_guide.md` (scenes present, backstory past). Fix tense slips inside a scene; leave deliberate past; flag unclear cases.
- LN register: short paragraphs, dialogue-forward, centred scene-break marks, end on the source's hook.
- No new facts, names, places or plot; stop and ask on anything canon-flavoured. Keep [TK] marks.
- Distances in klicks; register words per the style guide.
- Every added word is marked (bold in chat, red in the doc). Wasu reviews in the manuscript Doc; nothing is approved until he says so.
