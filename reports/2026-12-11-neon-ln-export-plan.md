# Neon Review: LN Vol 1 Export & Edit Plan (2026-12-11)

Critique of `scratch/2026-12-11 brief neon ln-vol1-export.md`, sorted by importance.

## 1. Export method: don't use `export?format=md` (data-loss risk)
**Seen** (`brief:28`): Claude proposes `/export?format=md&tab=<id>`. That loses critical state (**inferred** from Google's Markdown exporter + **seen** in `gdocs` skill docs):
- **Claude's red text & strikethroughs:** dropped—unapproved edits silently merge into Wasu's prose.
- **Comments & suggestions:** comments drop; pending suggestions flatten or half-apply unflagged.
- **Yellow marks:** `⟦?N⟧` survives as text, but yellow highlights without `⟦?N⟧` vanish.
- **Italics & markup:** italics usually survive, but Google backslash-escapes brackets (`\[TK\]`, `\[choice\]`) and mangles scene breaks.

**Better method:** pull each allowed tab one at a time via `gdocs readonly dump-body DOC_ID --tab <id> --json` (never touching `Overflow`) plus `gdocs readonly list-comments DOC_ID --json` (**seen** in `gdocs` `SKILL.md:155,185-190`, `metadata_retention.md:101-106`). A small Python parser over the JSON AST checks `suggestedInsertionIds`/`suggestedDeletionIds` first (listing open suggestions for Wasu), preserves red text, yellow highlights, italics, and headings, emits clean UTF-8 Markdown, exports open comments to `docs/ln/notes.md`, and checks `gdocs readonly word-count --tab <id>`.

**Plain marker for Claude's red text:** skip bold (`docs/ln/README.md:12`—collides with emphasis and ships accidentally) and HTML. Wrap inline additions as `[[CLAUDE: ...]]` (prefix added paragraphs `[CLAUDE]`), tinted soft red in VS Code via a 5-line `.vscode/settings.json` rule (Todo Tree / Highlight). Plain English, searchable, and an export check blocks submission while any `[[CLAUDE` remains.

## 2. Audit & 5-pass order: too heavy for 18 days — merge and reorder
**Seen** (`outline_vol1.md:181`, `vol1_checklist.md:35-60`): zero chapters are converted yet, ~40k words need conversion/approval, and beta notes arrive Dec 20 (`handoff:12`).

**Audit changes (`brief:50-52`):**
- **Check Round 3 rules TODAY (before Job 2).** Catch 2026 word-limit, format, or synopsis changes now.
- **Extend `docs/ln/glossary_vol1.md`** (**seen**, 20 terms) instead of rebuilding a term ledger.
- **Cap *ATLAS* / *Cavalier Magica* calibration at 30 min (Ch. 1 only), or skip if gated.** Check hook speed/term density only; don't flatten War Idol's slang/satire into generic JNC openers.
- **Add two audit outputs:** (1) one **open-locks & `[TK]`/`[choice]` table** so Wasu resolves canon locks in 15 min; (2) a **word-floor check** (~40k vs. 35k floor, `outline_vol1.md:14,180`) before cutting speeches/lyrics.

**Collapse 5 passes (`brief:56-62`) into 4:**
1. **Structure + seams + term audit** (Neon reads → Claude triages `Fix/Upgrade/Choice?` → Wasu approves breaks/locks).
2. **Merge Pass 2 (conversion + clarity) & Pass 3 (voice/line edit) into ONE pass**, chapter by chapter, Parts 1–2 first. Converting speaker tags *is* writing P's voice; reopening every chapter twice doubles Wasu's workload. Fold Dec 20 beta notes here.
3. **Script-assisted copyedit (1 day):** lint `glossary_vol1.md` + `vol1_checklist.md` locks (`Nemean Company`, `Dekaros`, `donations`, `Logethe`, `Dingsheng`, `[[CLAUDE`, `[TK]`, `⟦?N⟧`).
4. **Proofread the contest export once (Dec 26–28).**

## 3. Reading order mismatches (Brief vs. 12-09 hand-off)
Checked `brief:30-35` against `handoff` and `vol1_checklist.md` (Doc unopened):
- **Parts 1, 3, 4 match** the 12-09 hand-off (`09b Esagila`, `10b Interlude: Kathay`, ending at `11 Ice`). Update stale `vol1_checklist.md:57-60` and `outline_vol1.md:78-160` (still list Ch. 19–20) post-export.
- **Doubt 1 — Duplicate Kathay interlude (`brief:33,35` vs. `handoff:42,61`):** `handoff:42` says Part 4's `10b Interlude: Kathay` *is* Kathay's POV interlude; `handoff:61` calls Part 2's piece `H3R3T1C stream`. Confirm `Interlude B` is just that stream (and its tab—Chip or Kathay), not a second Kathay POV piece (`vol1_checklist.md:49`).
- **Doubt 2 — New prologue (`brief:3,31` vs. `outline_vol1.md:27`):** confirm whether it replaces or precedes `00 Chaac Patera`.
- **Doubt 3 — Interlude & bridges:** `brief:32` matches `vol1_checklist.md:43` (`Faith on Io` after Ch. 05), though `handoff:67-72` left it open with a possible Part 3 Langley reminder. Confirm where Neon's two bridges (`handoff:10`) land so the duplicate Watcher 6 bridge (`vol1_checklist.md:45`) gets caught.

## 4. One-file plan (`docs/ln/vol1.md`): good call, 3 fixes
- **Don't rely on git diffs for Wasu's review (`brief:11,37`):** one-paragraph-per-line makes raw diffs noisy, and `AGENTS.md` says not to make Wasu review diffs. Use git for undo (one commit/chapter); let Wasu review highlighted `[[CLAUDE: ...]]` prose in VS Code.
- **Prevent Dec 11–20 beta split-brain (`brief:16`, `handoff:12`):** freeze the Doc as a comment-only beta copy after export; run **one** comment harvest Dec 20—no two-way sync.
- **Add a chapter-index script** (`##` lines + word counts) for agent reads; keep `docs/ln/snapshots/` until Pass 1 closes.

## 5. Making the 18 days to Dec 29 work
- **Hard gates:** Dec 11–12 rules/prologue/export; Dec 13–14 Pass 1 + locks; Dec 15–22 combined Pass 2 (~5k/day, Dec 20 betas); Dec 23–25 rewrites + linter + synopsis; Dec 26–28 export & proofread; Dec 29 submit.
- **Draft the synopsis right after Pass 1 (Dec 14)** and **test `.docx`/contest export on Ch. 1 early** (`* * *`, stream blocks, `FAILURE` page break).
- **Clean git first:** `master` has uncommitted edits (`CLAUDE.md`, `docs/canon/*`, `tools/make_audio.py`, etc.—**seen** via `git status`); commit or stash before Job 2.

## What I did
- **Read:** `brief`, `AGENTS.md`, `docs/ln/{README,outline_vol1,vol1_checklist,glossary_vol1,notes}.md`, `handoff` (12-09), `STATUS.md`, `review.md`, `gdocs`/`gdrive` skill docs.
- **Commands:** `git status`, `git branch`, listings of `docs/ln/`, `reports/`, `gdocs/references/`.
- **Skipped:** Google Doc, `Overflow`, Job 2, other edits/commits.
- **Written:** `reports/2026-12-11-neon-ln-export-plan.md`.
