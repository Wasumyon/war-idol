<!-- task rules | updated 2026-12-14 | source: E:\Work\AI\ai-optimization\rules\tasks\editing.md | copied by sync-rules.ps1: edit the master, not this copy -->
# Editing text (story, script, other writers' work)
Read before proposing or making any text change: edits, typo fixes, conversions, critiques. The propose-only rule in AGENTS.md always applies.

- Proposal layout: the original stays in place with the cut struck through; next line the reason (bigger changes only); then the new text on its own line. Never clump old and new into one paragraph. Marks by surface:
  | Where | Cut | Reason | New text |
  |---|---|---|---|
  | Google Doc | red strikethrough | red `<angle brackets>` | red, own line |
  | `.md` file | `~~cut~~` | `[WHY: ...]` (Markdown hides `<...>`) | own line starting `* `; a short fix that stays inline goes in `⟦...⟧` (a bare `*` turns into italics) |
  | Engine `.txt` scenes | never mark up: propose in chat or a review copy | | |
  | Chat | `Now:` / `Try:` / `Why:` lines | | |
- Obvious fixes in narration (typos, missing words, tense slips inside a scene) may go in inline without a `[WHY:]` line or paragraph break, keeping the old word struck through inline (e.g. `~~teh~~ ⟦the⟧` in `.md`, red strikethrough + red word in Google Docs). Never in dialogue or voice.
- Mark up a review copy (a Doc's manuscript copy, or a local file after committing a clean version), never the writer's working tab.
- Staging lines (`@` directives) may be edited directly, never touching story wording. Add a plain-words note on what changes on screen.
- When converting script text, copy the words exactly. Flag anything odd in the report.
- For a Sanderson, "rules of writing" or other craft critique, read `E:\Work\AI\production\craft\story-craft.md` first.

## Before showing me a proposal, check
- The original is still there, cut struck through, not deleted (including inline narration fixes).
- Nothing changed outside what you marked: no silent fixes to dialogue or voice.
- The marks are the right ones for this surface (table above).
- Quotes and my phrasing are copied exactly.
- Each reason matches its change.

## Editing a file I have open (no clobbering)
- Write to a file I have open in VS Code only after I hand it over and it's saved. Keep Auto Save on (`"files.autoSave": "afterDelay"`) for shared files—agents outside VS Code can't see an unsaved dot, and an unsaved tab keeps its own version until save. Agents inside VS Code edit the open tab directly; the handover still applies.
- Only one AI session writes at a time (core); readers are free. I hand a file over by asking, and I don't type in it until you say "done".
- Right before writing, re-read the file and change only the lines you mean to. Never write a whole file back from an earlier read: a stale copy wipes whatever changed since.
- If your write lands on an unsaved tab anyway, tell me. On save I click **Overwrite** (keeps mine; you then re-apply your lines to the saved file) or **Compare** (I merge both sides; nothing to re-apply).
- During a read-through, a handoff is the commit step (the end of a chapter or block, or before a clean-up pass). Don't commit small tweaks mid-read, so the margin markers keep showing my changes since the last commit.

## Model split (long prose edits)
- **Opus:** deep theme, canon synthesis, and voice/subtext audits (skip Max effort on quick back-and-forth bites).
- **Neon:** fast interactive decision sparring, physical/timeline continuity sweeps, and cross-checks.
- **VN ↔ LN conversion:** see "Who does what" in `E:\Work\AI\ai-optimization\rules\vn-ln.md`.
