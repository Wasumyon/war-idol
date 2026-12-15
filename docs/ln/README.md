# War Idol — the light novel (LN)

The LN is a separate book built from the same story as the VN. This folder is its local mirror.

## Where the text lives
- **Volume 1 (`Phoroneus`, `Chip`, `Kathay`) lives locally in `docs/ln/vol1_working.md`** (migrated 2026-12-11). **The local Markdown file is the source of truth for Volume 1.** Edit it in VS Code; big structural passes happen in this single combined file before splitting approved chapters into `docs/ln/chapters/`.
- **Volume 1 tabs in Google Doc "War Idol — LN working"** (id `1QdW9UXBso-h3bhZ4nNmt3XYDHkKXyW6AaFJrSQ8rw5M`: `Phoroneus`, `Chip`, `Kathay`) are **frozen as of 2026-12-11** (comment-only beta copy; no two-way sync).
- **Volume 2+ tabs** (`Langley`, `Aysel`, `Albrecht`) remain in Google Doc "War Idol — LN working" until migrated. Read one tab at a time (never the whole doc if a single tab or snapshot will do). **Never read `Overflow`.** **Do not read meta/non-story tabs as story** (`Read Me`, `Doc Map`, `Feedback`, `Assorted Interviews`) unless Wasu explicitly asks.
- **Pass 1 (2026-12-12):** the cleaned, marked-up Volume 1 is split by chapter in `docs/ln/chapters/` (12 files; the TOC is in `scratch/2026-12-11_vol1_audit_decisions.md` §5). Wasu reads and edits those. `vol1_working.md` stays the pre-pass text, `vol1_review.md` is the combined pass-1 copy, and the archive is `snapshots/vol1_working_2026-12-12_pre-pass1.md`.
- **Converted / approved chapters** go into `docs/ln/chapters/` (and to Google Doc "War Idol — LN manuscript", id `1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU`, if needed for beta sharing).
- **Manuscript layout: web style** (2026-12-05): a 10 pt gap after each paragraph, no first-line indent. Centred `* * *` only for a jump in time or place.
- **For Volume 1, the local `.md` wins.** For Volume 2+ tabs still in Google Docs, the Google Doc wins until migrated.

## What is in this folder
- `vol1_working.md` — **Volume 1 working manuscript** (combined `Phoroneus`, `Chip`, `Kathay`, ~41.5k words). Agents grep `###` headings and read only the chapter line range needed.
- `snapshots/` — older UTF-8 Markdown copies of working-doc tabs (kept for reference until Pass 1 closes).
- `chapters/` — Volume 1 by chapter, one file each: `00_prologue.md` … `09_icefall.md`, interludes `02b_` and `08b_` (split 2026-12-12 from the pass-1 review copy; still marked up, pending Wasu's read, then pass 2: script tags → prose).
- `passes/` — pick sheets for focused passes during the read (e.g. `chip_voice_blockA.md`); shown in the read workspace as "LN passes".
- `outline_vol1.md` — Volume 1 (the contest entry): parts, chapter order, status, word budget. The game's beat list stays in `docs/outline.md`.
- `notes.md` — typo fixes, open questions and proposals per chapter.
- `fix_notes/` — the notes behind the yellow ⟦?N⟧ marks in the working doc, one file per tab (`fix_notes_<tab>.md`: mc-chip, kathay, kathay_warrens, langley, collector). Moved out of `scratch/` 2026-12-08.
- `war_idol_ln_tracker.xlsx` — progress tracker per arc (drafted / converted / approved, pace to the deadline). Its max target is set to 65k; the 2026 contest allows 75k.
- Older sources, outside this folder: `docs/stories/` holds the pre-Google-Doc drafts (`war-idol-ln-draft.txt`, *Finding a Connection*, *Chip's Concert*, `test.txt`); canon and the scene files cite them there.

## File rules
- Markdown (`.md`), UTF-8.
- VN scene scripts stay `.txt` in `game/story/scenes/`: the engine reads those, not this folder.

## Editing alongside Wasu (no clobbering)
- Wasu reads and edits the chapters in VS Code through `ln_vol1_read.code-workspace` (repo root): the sidebar shows only the chapters, and Auto Save is on (1 second), so the file on disk matches his screen.
- **Any number of agents may read; only one writes to a file at a time.** Right before writing, re-read the file and change only the lines you mean to (targeted replacements). Never write a whole file back from an earlier read: a stale copy wipes whatever changed since.
- Wasu hands a chapter over by asking for the change and doesn't type in it until the agent says "done"; VS Code then shows the change at once. Other chapters are safe to edit meanwhile.
- If his tab shows an unsaved dot, VS Code won't reload the file from disk, and saving warns that the disk copy is newer: **Overwrite** keeps his version, **Compare** shows both. The agent then re-applies its lines on the saved file.
- Commit at handoffs (the end of a chapter or block, and before stage 2 clean-up), not mid-read, so VS Code's margin markers keep showing Wasu's changes since the last commit.
- **Main writer for now: Opus** (Wasu, 2026-12-12). Other agents read and report; they write to a chapter only when Wasu hands it to them.

## Converting VN script to LN prose (Wasu's rules, 2026-12-05)
Full guide for any project: `E:\Work\AI\ai-optimization\rules\vn-ln.md`. The War Idol specifics:
- Wasu's lines are his: dialogue word for word, narration as written. Obvious fixes (typos, a missing word, tense slips inside a scene) go straight in: new text red, old text deleted. Other suggestions: new text red, cuts red strikethrough, the reason in red `<angle brackets>`; in chat, `Now:` / `Try:` / `Why:` lines.
- Speaker tags go; attribution comes from action beats and context, "said" only where needed, no said-bookisms.
- Stage directions and sprite moments become short prose beats. Add a line of setting or a first look at a character only where the VN's art did that work, and only from the script or checked art; otherwise `[TK: setting]`.
- P narrates in first person; tense per `docs/style_guide.md` (scenes present, backstory past). Fix tense slips inside a scene; leave deliberate past; flag unclear cases.
- LN register: short paragraphs, dialogue-forward, centred scene-break marks, end on the source's hook.
- No new facts, names, places or plot; stop and ask on anything canon-flavoured. Keep [TK] marks.
- Distances in klicks; register words per the style guide.
- Edit marks follow `docs/rules/editing.md`: in `.md` files, cuts are `~~cut~~`, reasons are `[WHY: ...]`, inline additions are `⟦...⟧`, and added paragraphs start with `* `. Nothing is approved until Wasu says so.
