# War Idol — how every agent works here

Every AI agent reads this file first, whatever tool it runs in. `CLAUDE.md` is the map of the
project (engine, folders, code rules). `STATUS.md` says what is being worked on now.
Rule modules from E:\Work\AI\ai-optimization: core, story, art, ui, vn-engine, delegation.

Main branch: `master`. Remote: `https://github.com/Wasumyon/war-idol`. Tests: `powershell -File tools/run_tests.ps1`.
Ticket work, how a feature moves, builder rules and the engine migration notes: `docs/process.md`. Read it before ticket work.

## Who does what
| who | role |
|---|---|
| **Wasu** | Director. Writes the story, decides canon, playtests. |
| **Claude** | Lead. Story discussion, canon and outline work, design, specs, architecture, review. Writes tickets for the builders, checks their work, keeps `STATUS.md` and the decisions log. |
| **GPT, DeepSeek** | Builders. One ticket at a time: building from a spec, file moves, path fixes, converting script text, tool scripts, punchlist items. Wasu starts them (Codex or opencode) with "do ticket NNN". |
| **GPT, Grok (images)** | Image generation from a written brief. Output goes to `source_art/` first; Wasu picks what goes into `game/`. |

All work is built directly in `game/`. There is no separate area for AI-written code.
When Claude is out of tokens, GPT may carry on with build work: the next open ticket, or the next
item under "Next" in `STATUS.md`. Story, canon and design decisions wait for Claude and Wasu; note
them in `STATUS.md` under "Waiting on Wasu" or in `docs/story_inbox.md`.
Codex tickets: Sol for mechanical work, Astra for subtle work. Opus builds a piece itself only when it
is design-heavy or so small that a brief would take longer.

## What wins when files disagree
1. A decision in the decisions log that is not yet applied (Claude Project, `claude/decisions.md`).
2. `docs/io_story_bible.md`
3. `docs/canon/`
4. `docs/outline.md`
5. The written scenes.

The writing is provisional until whole chunks are written out. Do not "fix" canon to match a draft,
or a draft to match canon, without asking Wasu. Canon, bible and outline edits are committed only after Wasu says yes.

## This project
- Session start: read this file and `CLAUDE.md`; Claude also reads the decisions log.
- Story inbox: `docs/story_inbox.md`. Claude sorts it into the decisions log in a story chat.
- Tickets: one file per job in `docs/tickets/` (from `TEMPLATE.md`), tracked in git, carrying every decision the builder needs. When Claude marks one done, `git mv` it into `docs/tickets/done/`.
- Engine link: `game/vn_engine/` links to `E:\Work\AI\vn-engine\vn_engine` (git-ignored; fresh clone runs `powershell -File tools/link_engine.ps1`). At each export, note the engine commit (`git -C E:\Work\AI\vn-engine log -1 --format=%h`) in `STATUS.md`.
- File types: prose and docs (the LN, design docs, notes, snapshots) are UTF-8 `.md`; engine scenes are `.txt` in the engine's own script format. The story is written LN-first in Google Docs ("War Idol — LN working"; converted chapters in "War Idol — LN manuscript"); the Docs win any conflict. Local `.md` snapshots and the LN conversion rules: `docs/ln/README.md`. Script scenes are adapted from the LN afterwards (tags, `@` staging, choices), never the other way round.
- LN doc: in "War Idol — LN working", read **one tab at a time** (never the whole doc). **Only the six story-arc tabs count as story text and LN word counts:** `Phoroneus`, `Chip`, `Kathay`, `Langley` (`Langley - Vol 2 ...`), `Aysel`, and `Albrecht`. **Never read `Overflow`** (Wasu's recycle bin, for his reference only — don't open it, quote it, or use it as source). **Do not read meta/non-story tabs as story** (`Read Me`, `Doc Map`, `Feedback`, `Assorted Interviews`) — only open them when Wasu explicitly asks.
- Engine gaps & migrations: if War Idol needs an engine feature, log it in the report and engine `docs/STATUS.md` ("Not built anywhere yet"). Moving a feature onto the engine updates its row in engine `docs/STATUS.md` in its own docs-only commit.


<!-- rule-module: core | updated 2026-12-07 | source: E:\Work\AI\ai-optimization\rules\core.md -->
## Core rules

### Working with me
- I'm wasu / wasumyon. I'm the director and playtester, not a coder. Explain in plain words; don't ask me to review code or diffs.
- Verification has two tiers—**never hand me a broken build to test.** **Tier 1** (mechanical / static visual): run it, confirm zero errors and the core path works, screenshot static visual changes, check them yourself, and share the screenshot. **Tier 2** (human feel: motion, timing, sound, pacing, big features): pass Tier 1's mechanical check first, then give me a playtest checklist (where to open, what to do, what I should see) and wait for my OK.
- If a request is too big or bundles several jobs, say so and suggest how to split it.
- In story, design and planning content, mark anything not established by the docs as **[proposed]** or **[open]**. Never present guesses as settled.
- When I settle an open question, update the doc it belongs in. Writing down a decision I just made counts as my OK.

### Debugging & diagnosis
- When I describe a bug or suggest its cause, treat my diagnosis as a hypothesis. Check the actual error, code or file before changing anything. If the evidence points elsewhere, tell me before fixing. Skip this for simple, obvious requests.

### Every session
1. Start: `git status` and check the branch. If there are uncommitted changes you didn't make, stop and tell me before touching anything. Then `git pull`.
2. Read the project's status file (STATUS.md / TASKS.md).
3. Say the task back in one sentence before starting.
4. One main task per session. Only one AI session writes in a repo's checkout at a time.
5. Load only the files the task needs. Find line numbers with search/grep first and read targeted line ranges; do not dump whole multi-hundred-line files. Never load `.import` or `build/`, and don't load art files unless the task is an art task.
6. While working, run targeted tests with quiet flags. When a test fails, quote the first error and the lines that matter, not the whole log.

### Stop and ask
Stop and ask me; don't guess and carry on, when:
- a question comes up that the docs don't answer;
- the task would change a source-of-truth doc (except recording a decision I just made);
- the task description and the code disagree, or the task is unclear;
- a test fails for a reason outside the task. Report it; don't fix it on the side.
- the same step fails twice (a tool error, a rejected or stale write). Don't loop or retry another way; report it and ask.

### Source of truth
- **Read the live files, not a snapshot.** claude.ai Project uploads fall behind fast. A session that can read live files checks them before saying something is missing or broken. A session with only uploads never states what the repo contains or its state.
- **The local folder is the truth.** Google Docs, Ellipsus, other web editors and reading copies (read-files: plain text without code, staging or VN effects) are for quick writing. Bake their edits into the work files only when I ask; if a work file changed since, show me the clash first.
- **Reading a Google Doc:** read only what the task covers. When the task is one tab or chapter of a big multi-tab doc, never read the whole doc to get at it (Claude: no Docs `read_doc`, not even into a file or through a helper): ask me to paste it, or export that tab in the browser (`/export?format=txt&tab=<tab id>`), and review it in chat (red marks in the doc need a whole-doc read for positions). Read the whole doc only when the task is the whole doc.
- Every fact lives in one file. When files disagree, the project's AGENTS.md says which wins.
- Don't infer decisions from old drafts; record decisions instead.
- Inside a repo, files and folders starting with `_` are drafts, generated copies or archives, and so is `archive/`. Don't read, edit or use them as source unless asked.

### Git
- One step, one commit, with a message that says what changed. Commit before any risky step (moves, renames, bulk edits).
- "Main" means the project's main branch, named in its AGENTS.md. Only a tiny one-file fix may go straight to it; anything beyond that goes on a feature branch.
- Push branches freely. Merge into main only after my sign-off. Never force-push or rewrite history.
- The engine is the exception: main only, and push nothing unless I ask.
- Never commit ignored files.
- Don't commit work you didn't make without telling me.

### Files & folders
- The repo root holds current docs only. Dated reports and finished hand-offs go in `archive/`.
- Scratch notes, temporary scripts and screenshots go in a git-ignored scratch folder, never the root. Nothing tracked may point into it.
- Progress lives in the tracked status file (STATUS.md, or TASKS.md where the project uses it). Chat-to-chat notes go in scratch. No tracked HANDOFF.md.
- Project work goes in the project's folder. Anything not tied to a project goes in `E:\Work\AI`.

### On-demand rules (in `E:\Work\AI\ai-optimization\rules`)
- Audit or cleanup: read `audit.md` first. "Stretch mode" or a radical target ("halve it"): `stretch.md`. A review by another model: `review.md`.

### Hand-off (end of every session)
- Run the full test suites and commit.
- Update the status file: what's done, what's next, what's blocked or waiting on me.
- List any branches awaiting my sign-off.
- Log any decision made in the chat.
- Tell me in plain words what changed, how to see it, and what I need to decide.
- When the task is done and saved, say so and suggest a fresh session for the next one. If the same task continues but the session has grown long, save progress first, then suggest /compact.
<!-- /rule-module: core -->

<!-- rule-module: story | updated 2026-11-30 | source: E:\Work\AI\ai-optimization\rules\story.md -->
## Story & script text
- **Propose only.** Never change dialogue or narration wording, not even typos, unless I or the story's writer has accepted it.
- Write proposals with each cut and add on its own line, plus a one-line WHY, never inline:
  ```
  kept text
  {-cut-}
  {+added+}
  [WHY: ...]
  ```
- Staging lines (`@` directives) may be edited directly, never touching story wording. Add a plain-words note on what changes on screen.
- When converting script text, copy the words exactly. Flag anything odd in the report.
- Canon changes as the story is written. Treat events, calendar placement and scene order as provisional until marked locked.
- For a Sanderson, "rules of writing" or other craft critique, read `E:\Work\AI\production\craft\story-craft.md` first.
- Story ideas I mention mid-task: note them in the project's story inbox in my words with the date, then go back to the task. Don't act on them.
<!-- /rule-module: story -->

<!-- rule-module: art | updated 2026-11-22 | source: E:\Work\AI\ai-optimization\rules\art.md -->
## Art
- Before any art task (BGs, CGs, concepts, character art, sprite repaints), read `E:\Work\AI\art-procedure.md` and follow it.
- Every BG or CG concept comes with a perspective/structure guide (horizon line, vanishing points, rough floor grid, gray boxes) for me to sketch over.
- Look the subject up in the project's reference list first; attach its sheets and use its prompt and "never" lines. If a subject has no entry, ask; don't guess a design.
- Give prompts and negative prompts in copyable code blocks.
- A generated image is a candidate until I approve it.
- Follow the project's art-dimensions doc for sizes. List anything generated or stand-in in the project's placeholders list.
<!-- /rule-module: art -->

<!-- rule-module: ui | updated 2026-11-27 | source: E:\Work\AI\ai-optimization\rules\ui.md -->
## UI & presentation
- Before building or revising UI, HUD, menus, or windows, read `E:\Work\AI\production\craft\ui-feel.md` and apply it (eased transitions, 5-state animated controls, deliberate window framing—no sudden jumps or bare default widgets). Motion/feel ships only after Tier 2 playtest OK.
<!-- /rule-module: ui -->

<!-- rule-module: vn-engine | updated 2026-11-30 | source: E:\Work\AI\ai-optimization\rules\vn-engine.md -->
## Shared VN engine
The engine is its own repo, `E:\Work\AI\vn-engine`, linked into each game (not copied).
- Read the engine's `docs/STATUS.md` before planning or building any VN feature.
- Keep the engine general: no game-specific story, characters, UI skin or hacks. Behaviour goes in the engine; the look stays in the game.
- Game code never reads engine fields starting with `_`; ask for a public function.
- Engine changes are committed in the engine repo and logged in its `CHANGELOG.md`, never in a game repo.
- The engine's own tests live in the Apocalypse Years repo, in `vn-engine\tests\`.
- A change reaches every linked game: run every linked game's tests after one. Keep script, staging and save formats backward-compatible.
- New behaviour is off by default, so every game plays exactly as before.
- Engine code is written only in the engine's own checkout: the games link to that folder, so changes anywhere else are not what the tests run.
- A game session may make a small engine fix only if no engine ticket session is running, it touches 1-2 engine files, and it changes no script or save format. Anything bigger is an engine ticket.
- A fresh clone has no link; run the project's link script first.
- Player-facing VN behaviour follows Ren'Py's defaults unless I say otherwise.
<!-- /rule-module: vn-engine -->

<!-- rule-module: delegation | updated 2026-12-07 | source: E:\Work\AI\ai-optimization\rules\delegation.md -->
## Delegating & model choice
| Tier | Models | Use it for |
|---|---|---|
| Fast/Cheap | Haiku, Flash | Mechanical or read-only work: renames, path fixes, searches, test runs, typos in non-story docs, crops. |
| Everyday | Sonnet, Carbon | Most build steps, everyday staging and engine work, docs, lighter step-check reviews. |
| Deep | Opus, Neon | Hard stages: subtle logic, cross-system changes, save formats, design/narrative grills, voice/pacing reviews, and high-stakes step checks. Fable only for whole-project audits where a wrong guess is costly. |
| GPT | Codex | **Paused (GPT sub lapsed): don't call Codex or gpt-image until Wasu says he resubscribed.** Was: code offload and image generation. |

- Unsure: start one tier lower and move up if the result disappoints. Don't use a bigger tier on routine file work. If a job fits a cheaper tier, say so before starting.
- Big builds go to linked sessions I can see, one session per stage, not hidden background work.
- Read-only subagents run freely. Any subagent or builder that writes gets a brief: the task, the files it may touch (one writer per file), what done looks like, and "commit nothing outside these files". No worktrees: builders take turns in the repo's one checkout.
- Builders do only what the brief says. A builder that can't ask directly writes its question at the top of its report and stops.
- The lead checks the diff and runs the tests before handing the work to me.
- **Step checks by another model:** pair across families (Claude ↔ Gemini) at two gates only: after a major plan/spec and after a big build. Skip routine edits. Follow `rules/review.md` (in the ai-optimization folder).
<!-- /rule-module: delegation -->
