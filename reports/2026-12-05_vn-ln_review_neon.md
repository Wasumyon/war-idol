# Review of `rules/vn-ln.md` (Second Opinion — Gemini 4 Neon)

- **Reviewed file:** `E:\Work\AI\ai-optimization\rules\vn-ln.md` (51 lines, draft dated 2026-12-05)
- **Date:** 2026-12-05
- **Scope:** Read-only review against `rules/core.md`, `rules/story.md`, `rule-suggestions.md` (§5), `war-idols/docs/ln/README.md`, and the real Phoroneus conversion (`01_intro.txt`, `phoroneus_working_2026-12-04.md`, and the [War Idol — LN manuscript](https://docs.google.com/document/d/1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU/edit) Google Doc, `Phoroneus` tab).

---

## Findings

### A. Gaps (what working VN ↔ LN adaptations handle that `vn-ln.md` misses)

1. **Name-box withholding and label flips** — **seen** (`war-idols/game/story/scenes/01_intro.txt:217-219`, `01_intro.txt:267-269`, `01_intro.txt:306-310`; `rules/vn-ln.md:36,48`).
   - A classic VN storytelling trick is keeping a character's name box hidden or generic (`Strange Pink Girl`) even after they introduce themselves, flipping it to `Chip` only when the protagonist mentally accepts it. `vn-ln.md` mentions "choices about names" only in *Who does what* (line 48) and name variables (line 36), with no rule telling the agent how to preserve a name-reveal beat in prose (VN→LN) or where to emit a `@ cast` / label flip (LN→VN).
2. **First-look character anchors** — **seen** (`war-idols/docs/ln/README.md:23` vs. `rules/vn-ln.md:23-24`).
   - `vn-ln.md` covers facial reactions (line 23) and room backgrounds (line 24), but drops the *first look at a character* that `README.md:23` explicitly asks for (*"a first look at a character only where the VN's art did that work"*). In a VN, a sprite walking on screen tells the reader age, build, and outfit immediately; without a rule, prose leaves new characters as blank silhouettes.
3. **Unspoken thoughts vs. spoken dialogue** — **inferred** (from standard LN/VN practice, backed by **seen** examples in `01_intro.txt:155,287,387`).
   - VNs separate spoken lines from unspoken thoughts using speaker boxes, italics, or narration mode. `vn-ln.md` has no house rule for how thoughts appear on the page (plain close-POV narration vs. italics, never quotes) or how prose thoughts map back to VN narration vs. inner-voice boxes.
4. **Inline VN syntax and author notes** — **seen** (`01_intro.txt:287,362,377,391,395` vs. `rules/vn-ln.md:36`).
   - `vn-ln.md:36` strips stats, flags, and choice menus, but misses inline engine tokens like `|` mid-line click pauses (`01_intro.txt:362,395`), VN emphasis conventions (`**ROAR**`, `_aside_`), and `# TODO` author notes (`01_intro.txt:217-219,267-269,307-310`). Agents need an explicit rule: strip click tokens, normalize emphasis to prose italics, and surface `# TODO` notes as open questions instead of silently dropping them.
5. **Orphaned setups when collapsing branches** — **inferred** (from multi-route VN novelizations; extends `rules/vn-ln.md:27`).
   - Picking one branch for the book (line 27) can silently drop a lore reveal, item, or flag from an unchosen path that later scenes expect. An actionable rule: when collapsing a choice, flag any lore or story state that only lived on the dropped branches.
6. **Post-approval cleanup before archiving** — **seen** (`rules/vn-ln.md:7` vs. `war-idols/docs/ln/README.md:7,13`).
   - `vn-ln.md:7` says approved chapters are copied to `docs/ln/chapters/`, and `README.md:7` says the red comes off after approval—but `vn-ln.md` never tells the agent to strip red formatting, `<reason>` tags, and strikethroughs and verify zero leftover markers (`<...>`, `[TK]`, `⟦...⟧`) before copying.
7. **Plain-text / chat suggestion format** — **seen** (`rule-suggestions.md:54` vs. `rules/vn-ln.md:13`).
   - `rule-suggestions.md:54` notes that Wasu wants `Now / Try / Why` labelled lines in plain text and red + strikethrough + `<angle brackets>` in Docs, but `vn-ln.md:13` only documents the Google Docs format.

---

### B. Conflicts (contradictions with `story.md`, `core.md`, or `README.md`)

1. **Source of truth: Google Doc vs. local folder** — **seen**
   - `rules/vn-ln.md:6`: *"Write story **LN-first** in Google Docs (the working doc). Local copies are UTF-8 `.md` snapshots; **the Doc wins**."*
   - `rules/core.md:31`: *"**The local folder is the truth.** Google Docs, Ellipsus, other web editors and reading copies (read-files: plain text without code, staging or VN effects) are for quick writing. Bake their edits into the work files only when I ask; if a work file changed since, show me the clash first."*
   - *(Note: `war-idols/docs/ln/README.md:9` agrees with `vn-ln.md`, and `core.md:33` allows a project's `AGENTS.md` to declare which file wins. `vn-ln.md` should state that "Google Doc wins" is a per-project override declared in `AGENTS.md`, not a universal rule overriding `core.md`.)*

2. **Editing typos and tense slips directly vs. never changing wording unasked** — **seen**
   - `rules/vn-ln.md:12`: *"**Obvious fixes go straight in, in red:** typos, a missing word, tense slips inside a scene. Delete the old text."* (Also `vn-ln.md:26`: *"Fix slips inside a scene; leave deliberate past."*)
   - `rules/story.md:3`: *"**Propose only.** Never change dialogue or narration wording, not even typos, unless I or the story's writer has accepted it."* (Also `story.md:12`: *"When converting script text, copy the words exactly. Flag anything odd in the report."*)
   - `war-idols/docs/ln/README.md:24`: *"Flag mixed tense, don't pick silently."* (Line 21 allows fixing obvious typos if listed, but line 24 forbids silently fixing tense.)
   - *(`rule-suggestions.md:55` flags the `story.md` conflict for reconciliation, but the `README.md:24` conflict on tense is not yet reconciled either.)*

3. **Suggestion markup format** — **seen**
   - `rules/vn-ln.md:13`: *"**Anything else is a suggestion:** new text in red, a cut in red strikethrough, the reason right after in red `<angle brackets>`. Never inline diff syntax."*
   - `rules/story.md:4-10`: *"Write proposals with each cut and add on its own line, plus a one-line WHY, never inline:* `{-cut-}` / `{+added+}` / `[WHY: ...]`"
   - `war-idols/docs/ln/README.md:21`: *"Style suggestions go after the chapter as a ` ```diff ` block (- his line / suggestion / + Why)."*

4. **Drafts go straight to the manuscript Doc vs. chat first** — **seen**
   - `rules/vn-ln.md:7`: *"Converted chapters go to a separate **manuscript** Doc (one tab per arc)."* (And `vn-ln.md:51`: *"Wasu reviews in the manuscript Doc; nothing is approved until he says so."*)
   - `war-idols/docs/ln/README.md:28`: *"Drafts are posted in chat first; nothing goes into a doc before Wasu's OK."*

5. **Reading background art vs. the ban on loading art files** — **seen**
   - `rules/vn-ln.md:24`: *"Backgrounds → one line of setting on arrival (room, people, light), **only what the art showed**."*
   - `rules/core.md:19`: *"**don't load art files unless the task is an art task.**"*
   - *(An agent obeying `core.md:19` cannot look at the background art to obey `vn-ln.md:24`.)*

6. **Snapshots vs. reading live files** — **seen**
   - `rules/vn-ln.md:8`: *"Snapshot a tab fresh before converting; the writer edits the working doc daily."*
   - `rules/core.md:30`: *"**Read the live files, not a snapshot.**"*
   - *(Minor wording clash: `core.md:30` targets stale claude.ai Project uploads, while `core.md:32` allows exporting a Doc tab to scratch. Clarifying "take a fresh tab snapshot at conversion time" removes the ambiguity.)*

7. **Blanket "LN-first" mandate** — **seen**
   - `rules/vn-ln.md:6`: *"Write story **LN-first** in Google Docs... VN scenes are `.txt` in the engine's script format, adapted from the LN afterwards."*
   - `war-idols/docs/ln/README.md:20`: *"Converting VN script to LN prose"* (and `phoroneus_working_2026-12-04.md:137-587` still uses VN speaker tags and `[choice]` menus). Making direction a per-project setting avoids contradicting VN-first projects.

---

### C. Tightness (duplicates, vague rules, merges, cuts)

- **Merge `vn-ln.md:20` and `vn-ln.md:22`** — **seen**: Both govern dialogue paragraphing (action + line in one paragraph; back-to-back lines by one speaker in one paragraph). Merging them saves a line and keeps one clear rule.
- **Deduplicate tense-slip fixing (`vn-ln.md:12` and `vn-ln.md:26`)** — **seen**: Both say to fix tense slips inside a scene. Keep how fixes are marked in *The writer's words*, and keep the tense rule itself in *VN → LN*.
- **Merge `vn-ln.md:27` (Choice points) and `vn-ln.md:36` (Game leftovers)** — **seen**: Both handle removing/collapsing game mechanics and choice menus.
- **Cut essay intro (`vn-ln.md:18`)** — **seen**: *"A VN carries who-speaks, faces and rooms in its art and name box; prose has to carry them in words."* Explains the concept rather than giving an instruction.
- **Trim essay phrasing in `vn-ln.md:28`** — **seen**: *"it reads best on screens and suits short punchy lines"* is rationale, not instruction; cut to a one-line setting rule.
- **Strip War Idol-specific words from universal rules** — **seen**: *"Feed clips, dossier entries"* (`vn-ln.md:30`), *"contest limit"* (`vn-ln.md:35`), and *"hype"* (`vn-ln.md:36`) belong to War Idol, not a shared ruleset.
- **Avoid duplicating model names in `vn-ln.md:48-50`** — **seen**: Naming specific models (`Opus/Neon`, `Sonnet/Carbon`, `Haiku/Flash`) repeats `rules/delegation.md` and goes stale when models change; reference tiers (`Deep`, `Everyday`, `Fast / script`) instead.

---

### D. Test against real material (3 rules checked)

#### Test 1: Rule #2 (`vn-ln.md:20`) — *"An action and its line share a paragraph. VN: action is one click, the line the next. Prose: `She leans in and tugs at my arm. "About the smell…"`. New speaker = new paragraph."*
- **Did the conversion follow it?** **No** — **seen**.
  - Even the exact example quoted in `vn-ln.md:20` is still split across two separate paragraphs in the manuscript Google Doc (`Phoroneus` tab, lines 303 & 305, matching `phoroneus_working_2026-12-04.md:323-325` and `01_intro.txt:240-242`):
    - `She leans in closer and tugs at my arm.`
    - `"About the smell - is it true what they say? ..."`
  - The same split repeats throughout the manuscript: lines 121/123, 141/143, 219/221, 223/225, 227/229, 239/241, 243/245, 291/293, 295/297, 299/301, 311/313, 439/441, 497/499, and 549/551.
  - *(Side note — **seen**: Rule #3, "Group narration into paragraphs", was also not run yet; opening and alley narration stays one sentence per paragraph in `Phoroneus` lines 13–27, 99–105, and 521–529. By contrast, Rule #7 "Scene breaks" **was** followed: VN page-clear `* * *` marks were struck out at lines 29, 45, 75, and 213 while real time/place jumps were kept at lines 89, 163, 261, and 281.)*
- **Would following it have changed anything?** **Yes, noticeably.** Joining action beats to their dialogue lines would have removed redundant `"he asks"` / `"I say"` tags (e.g., manuscript lines 123 and 499) and made the chapter read like book prose rather than a script with speaker tags removed. This confirms why `vn-ln.md:49` separates the layout pass—the rule works, it just hadn't been run on this draft yet.

#### Test 2: Rule #6 (`vn-ln.md:24`) + No new facts (`vn-ln.md:14`) — *"Backgrounds → one line of setting on arrival (room, people, light), only what the art showed."* + *"No new facts, names, places or plot."*
- **Did the conversion follow it?** **Partially — it added setting lines, but invented visual details** — **seen**.
  - At the recruiting office (`01_intro.txt:63` `@ img recruiting_office`), the manuscript (line 107) adds: *"The recruitment center is all bunting and fresh paint, and the line behind me runs out the door. `<a line of setting where the VN shows the office background>`"*. The line behind him is supported by `01_intro.txt:79` ("not short on backlog"), but **"bunting and fresh paint"** does not appear in `01_intro.txt` or `phoroneus_working_2026-12-04.md`.
  - At Keno's bar (`01_intro.txt:206` `@ img keno`), the manuscript (line 285) adds: *"Keno's is dark wood and a brass rail and low amber light, and her screen is the brightest thing in the room. `<... nothing in it goes past what Chip says about the decor>`"*. In `01_intro.txt:224` and `phoroneus_working:307`, Chip only calls the decor *"fun and kitschy"*, *"saloon"*, and mentions crystal-like glasses—**never** dark wood, a brass rail, or amber light.
- **Would following it strictly have changed anything?** **Yes.** Following "only what the art showed" + "no new facts" would have forced the agent either to inspect the actual background art (blocked by `core.md:19`) or to leave a `[TK: setting]` placeholder instead of inventing room details. The rule needs an explicit fallback (`use only what the script or checked art shows; otherwise leave [TK: setting]`).

#### Test 3: Obvious fixes (`vn-ln.md:12`) + Tense (`vn-ln.md:26`) — *"Obvious fixes go straight in, in red: typos, a missing word, tense slips inside a scene. Delete the old text."* + *"Fix slips inside a scene; leave deliberate past."*
- **Did the conversion follow it?** **Inconsistently** — **seen**.
  - **Silent tense fixes (followed line 12):** Multiple past-tense slips in `phoroneus_working` were flipped directly to present in the manuscript without `<reason>` notes (e.g., `phoroneus_working:87` `dropped` → manuscript:71 `drop`; `phoroneus_working:187-195` `woke / stumbled / kicked / shook / made` → manuscript:173-181 `wake / stumbles / kicks / shakes / makes`; `phoroneus_working:251` `had` → manuscript:231 `have`; `phoroneus_working:267-269` `took / felt / turned / shot` → manuscript:247-249 `take / feels / turns / shoots`; `phoroneus_working:421` `looked` → manuscript:401 `looks`).
  - **Missed tense collision:** Manuscript line 157 still mixes past and present in one paragraph (*"For a moment, I **was** satisfied that the show **landed**; but I **landed** harder on account of the stairs. For a moment, I **shift** my weight onto a leg that **belongs** to me."*).
  - **Typos did NOT delete old text (deviated from line 12):** At manuscript line 287 (`~~Privetstuyu~~Privetstvuyu ... <typo: the Russian greeting is "privetstvuyu">`), line 235 (`and ... <typo: missing "and">`), and line 257 (`~~, and~~ ... <the sentence had one "and" too many>`), the conversion kept strikethroughs and `<reason>` tags instead of deleting the old text silently.
- **Would following it have changed anything?** **Yes — in an instructive way.** Showing strikethrough + `<reason>` on lines 257 and 287 was actually *safer* and easier for Wasu to verify than silent replacements, whereas the silent tense flips (invisible in plain-text snapshots) risked changing intentional voice shifts without flagging them. Tightening line 12 to *"delete old text only for unambiguous typos; show strikethrough + reason if a fix could affect voice"* matches what worked best in practice.

---

### E. Verdict on every `[proposed]` rule in `vn-ln.md`

| Rule (`vn-ln.md:line`) | Verdict | Why |
|---|---|---|
| **11. POV** (`:29`) | **Change** | Keep the no-head-hopping rule, make pronouns neutral ("they"), and require asking the writer before recasting a cut-away scene. |
| **12. On-screen text** (`:30`) | **Change** | Good universal rule, but replace War Idol jargon ("Feed clips, dossier entries") with general terms and point to the project's style guide. |
| **13. CGs → illustration spots** (`:31`) | **Change** | Keep `[ILLUS: …]` markers, but cut "slow the prose" (agents shouldn't pad the writer's prose; flag thin beats instead). |
| **14. Sound and music** (`:32`) | **Keep** | Clear, universal, and directly actionable when converting `@ sfx` and `@ music` directives. |
| **15. Invented terms** (`:33`) | **Change** | Make it flag-only ("flag unexplained jargon on first use") so agents don't invent worldbuilding explanations on their own. |
| **16. Minigames** (`:34`) | **Change** | Keep "ask the writer", but cut the default "become condensed action prose" so agents don't invent prose before Wasu decides whether to summarize or cut. |
| **17. Chapters** (`:35`) | **Change** | Drop "contest limit" (project-specific) and tell agents to *propose* chapter breaks rather than silently restructuring. |
| **18. Game leftovers** (`:36`) | **Change** | Merge with Rule #9 (Choices), drop War Idol-specific "hype", and include inline VN click tokens (`|`) and dropped-branch lore checks. |
| **LN → VN section** (`:38-45`) | **Keep (tighten)** | Solid starting scaffold for the reverse pass once run; compact to 4 bullets and add name-label flips (`@ cast`) and unspoken-thought handling. |

---

## Tightened draft

```markdown
<!-- vn-ln | updated 2026-12-05 | source: E:\Work\AI\ai-optimization\rules\vn-ln.md -->
<!-- Read on demand when converting VN script to light-novel (LN) prose or back. Not a module; don't copy into AGENTS.md. DRAFT from War Idol (2026-12-05); refine after Wasu's review and fold in Apocalypse Years' lessons. -->
## VN ↔ LN conversion

### Files and flow
- Check the project's `AGENTS.md` for workflow direction (LN-first vs. VN-first) and which copy wins (when a project writes in Google Docs, the Doc wins as a declared override to `core.md`).
- Working drafts live in the working Doc; converted chapters go to a separate **manuscript** Doc (one tab per arc) after Wasu's OK on chat drafts if the project requires it.
- Take a fresh UTF-8 `.md` snapshot of the tab before converting (never rely on an old snapshot).
- On approval: strip red markup, `<reason>` tags and strikethroughs, verify zero leftover markers, then copy to `docs/ln/chapters/`.

### The writer's words are theirs
- Dialogue word for word; narration as written. No rewording for style.
- **Obvious fixes** [proposed — reconcile with `story.md`]: typos, missing words, and clear mid-scene tense slips go straight in, marked red (or bold in Markdown). Delete old text only for unambiguous typos; show strikethrough + reason if a fix could change voice.
- **Suggestions:** in Google Docs, new text in red, cuts in red strikethrough, reason right after in red `<angle brackets>`; in plain text/chat, three labelled lines (`Now:` / `Try:` / `Why:`). Never inline diff syntax.
- No new facts, names, places, or plot. Canon-flavoured detail: stop and ask. Keep `[TK]` marks and surface `# TODO` script notes as open questions.
- Run a word-for-word check after converting: every original word accounted for, every addition marked.

### VN → LN: page conversion
1. **Attribution:** drop speaker tags; add `"said/asks"` or a short action beat at exchange starts and wherever speakers could blur. Quick two-person volleys can run 4–5 lines bare. No said-bookisms.
2. **Dialogue paragraphing:** put a speaker's action beat and dialogue in the same paragraph (`She leans in. "About the smell…"`). Join back-to-back lines by one speaker. New speaker = new paragraph.
3. **Narration & breaks:** merge choppy one-click sentences of one thought into paragraphs; keep one-line paragraphs only for punch. Use centred `* * *` only for time/place jumps, not VN page clears.
4. **Visuals → prose:** add a short reaction beat for key sprite expressions, a one-line setting on arrival, and a brief first-look anchor on a character's entrance—only from script, character sheets, or art you checked. Never invent room/appearance details; use `[TK: setting/look]` if unknown.
5. **Name reveals:** when the VN withholds or flips a speaker's name box (`???` → name), keep that withholding in prose until the reveal beat; flag early slips.
6. **Thoughts & emphasis:** use one house style for unspoken thoughts (plain close-POV narration or italics, never quotes). Strip engine click tokens (`|`, `@` lines, `#` comments) and normalize VN emphasis to prose italics.
7. **Tense:** follow the project style guide (default: scenes present, backstory/reflection past). Flag mixed tense if intent is unclear; leave deliberate past.
8. **Layout:** set tab-wide paragraph style—default web style (gap after paragraph, no indent); book style (first-line indent, no gaps) for print.
9. **Choices & game leftovers** [proposed]: ask the writer which branch the book takes, and flag any lore/flags lost on dropped branches. Replace name variables with the book's name; strip stats, flags, and choice menus.
10. **POV** [proposed]: describe only what the narrator perceives; never head-hop mid-scene. Mark POV switches at breaks, or ask the writer before recasting cut-away scenes.
11. **On-screen text** [proposed]: give chat, screens, messages, and documents one consistent house style per the project's style guide.
12. **CGs & sound** [proposed]: mark VN CG moments with `[ILLUS: …]` (flag if prose feels thin—don't pad it). Turn `@ sfx` into sensory cues with minimal onomatopoeia; include music only if in-world.
13. **Invented terms & minigames** [proposed]: flag unexplained jargon on first use. Ask the writer how to handle minigames/gameplay loops before drafting prose for them.
14. **Chapters** [proposed]: propose chapter breaks (default 3–6k words, ending on a hook) rather than restructuring silently; track word count against any project target.

### LN → VN [proposed, not yet run]
- **Box vs. narration:** fit dialogue to one text box (~3 lines, split at natural pauses). Put long description or inner monologue in full-screen narration; mark unspoken thoughts consistently.
- **Tags & labels:** add speaker tags, strip page-only `"he says"`, and emit `@ cast` / name-label flips at reveal beats.
- **Visuals & staging:** mark art-covered description as cut candidates (never delete); output a per-scene art list (backgrounds, sprite expressions, CGs) and `@` staging cues.
- **Pacing & choices:** map one-line punches and `* * *` to pauses, fades, or SFX. Note where the VN can restore a choice the book collapsed; never invent branches.

### Who does what
- **Deep** (`delegation.md`): attribution, beats, setting/first-look lines, name reveals, voice calls.
- **Everyday:** layout passes (joining action + line, grouping narration), applying approved edits.
- **Fast / script:** fresh snapshots, word-for-word check, post-approval markup check.
- Wasu reviews in the manuscript Doc; nothing is approved until he says so.
```

*(44 lines total — 7 lines shorter than the 51-line draft, well under the ~55-line cap.)*

---

## What I did

- **Files read:**
  - `E:\Work\AI\ai-optimization\rules\review.md` (lines 1–7)
  - `E:\Work\AI\ai-optimization\rules\vn-ln.md` (lines 1–51)
  - `E:\Work\AI\ai-optimization\rules\story.md` (lines 1–16)
  - `E:\Work\AI\ai-optimization\rules\core.md` (lines 1–61)
  - `E:\Work\AI\ai-optimization\rule-suggestions.md` (lines 1–56, focusing on §5)
  - `E:\Work\AI\war-idols\docs\ln\README.md` (lines 1–28)
  - `E:\Work\AI\war-idols\game\story\scenes\01_intro.txt` (lines 1–491)
  - `E:\Work\AI\war-idols\docs\ln\snapshots\phoroneus_working_2026-12-04.md` (lines 1–603)
  - Google Doc "War Idol — LN manuscript" (`1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU`, `Phoroneus` tab, 4,732 words / 283 lines via `gdocs readonly read`)
- **Files written:**
  - `E:\Work\AI\war-idols\reports\2026-12-05_vn-ln_review_neon.md` (only file written; no other files edited, moved, or committed)
- **Commands run:**
  - `git status --short` in `E:\Work\AI\ai-optimization` (observed pre-existing uncommitted changes: `M CHANGELOG.md`, `M RULES.md`, `M rule-suggestions.md`, `?? rules/vn-ln.md`; left untouched)
  - `gdocs readonly list-tabs 1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU`
  - `gdocs readonly word-count 1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU`
  - `gdocs readonly read 1oUY3Hm0lyQPhqgCy26u6SC1kDI-LIRzpk_rDIXiszBU --tab t.0`
- **Skipped / unreadable:** None. All local files and the Google Doc manuscript tab were read in full. Note: `gdocs readonly read` outputs clean Markdown without text color metadata, so red-vs-black color in the Doc was inferred only from the Doc's header legend and `<angle bracket>` markers, not inspected as raw JSON (per `core.md:32`).


---

## Verdicts (lead: Claude, 2026-12-05)

Every finding was checked against the live files (core.md, story.md, README.md, 01_intro.txt, the manuscript Doc) before this table.

| Finding | Verdict | Why / action |
|---|---|---|
| A1 Name reveals | accept | `01_intro.txt:217,307,310` confirm the label flip. Rule 5 added. |
| A2 First-look anchors | accept | README asked for it; vn-ln dropped it. Folded into rule 4, with a `[TK: look]` fallback. |
| A3 Thoughts vs dialogue | accept | Rule 6. |
| A4 Engine tokens, `# TODO` | accept | `|` confirmed at `01_intro.txt:362,395`. Rule 6; TODOs surfaced as open questions. |
| A5 Dropped-branch setups | accept | Rule 9. |
| A6 Post-approval cleanup | accept | Added to Files and flow. |
| A7 Plain-text format | accept | Now / Try / Why added. |
| B1 Doc vs local truth | accept | Per-project override, which core.md:33 allows. War Idol's AGENTS.md already declares it. |
| B2 Direct fixes vs propose-only | partial | Wasu ruled 2026-12-05 that obvious fixes, tense slips included, go straight in (red, old text deleted). Kept; story.md reconciliation stays open in rule-suggestions §5. README.md:21,24 were stale and are updated. |
| B3 Three markup formats | accept | README's diff-block line and story.md's `{-cut-}` were superseded by Wasu; README updated, story.md change staged in §5. |
| B4 Chat first vs Doc | accept | README.md:28 was stale: Wasu moved review into the manuscript Doc. README updated. |
| B5 "Only what the art showed" vs no art loading | accept | And the manuscript broke it: the recruitment-center and Keno's setting lines invent details. Rule 4 now forbids inventing and falls back to `[TK]`; the two manuscript notes corrected to say so. |
| B6 Snapshot wording | accept | Reworded to "fresh snapshot when you start". |
| B7 Blanket LN-first | accept | Direction is per project. |
| C Tightness | accept | Merges done, rationale cut, War Idol words generalised, model names replaced by tiers. |
| D1 Action + line split | accept | Rule is right; the layout pass hasn't run yet (waiting on Wasu's go). |
| D2 Invented setting | accept | See B5. |
| D3 Fix handling | partial | The typo strikethroughs predate Wasu's "delete old text" ruling, so the inconsistency is real but historical. Rejected the proposal to keep strikethroughs for tense fixes: Wasu decided tense slips go straight in. "For a moment, I was satisfied…" left on purpose: a past report of a beat that just happened, which the style guide allows. |
| E Proposed rules | accept | Taken as Neon suggested (pronoun-neutral POV, no padding at CGs, flag-only for terms, ask first for minigames, propose chapter breaks). |
| Tightened draft | partial | Adopted as the base. Changed: no "chat drafts first" (Wasu reviews in the Doc); direct tense fixes kept per Wasu. |
