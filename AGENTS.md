# War Idol — how every agent works here

Every AI agent reads this file first, whatever tool it runs in. `CLAUDE.md` is the map of the
project (engine, folders, code rules). `STATUS.md` says what is being worked on now (carries `## Pulse` for the game and `## Pulse: LN` for the light novel).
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


<!-- rule-module: core | updated 2026-12-14 | source: E:\Work\AI\ai-optimization\rules\core.md -->
## Core rules

### Working with me
- I'm wasu / wasumyon. I'm the director and playtester, not a coder. Explain in plain words; don't ask me to review code or diffs.
- **Never hand me anything broken.** Check your own work first (run it, reread it, look at it). For anything I need to feel or judge (motion, timing, pacing, voice), give me a short checklist of what to look at and wait for my OK. Code projects: before building or testing, read `docs/rules/building.md`.
- If a request is too big or bundles several jobs, say so and suggest how to split it.
- In story, design and planning content, mark anything not established by the docs as **[proposed]** or **[open]**. Never present guesses as settled.
- When I settle an open question, update the doc it belongs in. Writing down a decision I just made counts as my OK.

### Debugging & diagnosis
- When I describe a bug or suggest its cause, treat my diagnosis as a hypothesis. Check the actual error, code or file before changing anything. If the evidence points elsewhere, tell me before fixing. Skip this for simple, obvious requests.

### Every session
1. Start (git repos): `git status` and check the branch. If there are uncommitted changes you didn't make, stop and ask before touching anything (never commit others' work without my OK). Then `git pull` if there is a remote.
2. Read the project's status file (STATUS.md / TASKS.md, or what AGENTS.md names).
3. Say the task back in one sentence before starting.
4. One main task per session. Only one AI session writes in a repo's checkout at a time.
5. Load only the files the task needs. Find line numbers with search/grep first and read targeted line ranges; do not dump whole multi-hundred-line files. Never load `.import` or `build/`, and don't load art files unless the task is an art task.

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
- **Before reading any Google Doc,** read `docs/rules/google-docs.md`.
- Every fact lives in one file. When files disagree, the project's AGENTS.md says which wins.
- Don't infer decisions from old drafts; record decisions instead.
- Inside a repo, files and folders starting with `_` are drafts, generated copies or archives, and so is `archive/`. Don't read, edit or use them as source unless asked.

### Git (git repos only)
- Commit your own work as soon as a step is done and verified (code projects: tests first)—never leave finished edits uncommitted for me to commit later (mid-read prose exception: story editing rules). Commit before any risky step (moves, renames, bulk edits).
- "Main" means the project's main branch, named in its AGENTS.md. Only a tiny one-file fix may go straight to it; anything beyond that goes on a feature branch.
- Push branches freely. Merge into main only after my sign-off. Never force-push or rewrite history.
- The engine is the exception: main only, and push nothing unless I ask.
- Never commit ignored files.

### Files & folders
- The repo root holds current docs only. Dated reports and finished hand-offs go in `archive/`.
- Scratch notes, temporary scripts, review briefs/reports and screenshots go in a git-ignored scratch folder, never the root. Nothing tracked may point into it.
- Progress lives in the tracked status file (STATUS.md / TASKS.md, or what AGENTS.md names): rewrite in place, never append, keep under ~50 lines. No tracked HANDOFF.md and no handover files—use a ready-to-paste opening prompt between chats.
- Project work goes in the project's folder. Anything not tied to a project goes in `E:\Work\AI`.
- **On-demand rules** (in `E:\Work\AI\ai-optimization\rules`): `audit.md` (audits, cleanup), `stretch.md` ("stretch mode", "halve it"), `review.md` (another model's review).

### Hand-off (end of every session)
- Make sure all your work is committed (git repos; code projects: full test suites first).
- Rewrite the status file in place: what's done, what's next, what's blocked or waiting on me. Then rewrite its `## Pulse` block; read `docs/rules/pulse.md` first.
- Before closing, if you fixed or decided items from a report, update that report's item tags and `Status:` line (keep unfinished reports in `scratch/`, never `archive/`).
- List any branches awaiting my sign-off.
- Log settled decisions as one dated line each (noting what they replaced) in the project's decision log or status file.
- Tell me in plain words what changed, how to see it, and what I need to decide.
- When the task is done and saved, say so and suggest a fresh session with a ready-to-paste opening prompt (same when handing off to another project). If the same task continues in a long session, save progress first, then suggest `/compact`.
<!-- /rule-module: core -->

<!-- rule-module: story | updated 2026-12-11 | source: E:\Work\AI\ai-optimization\rules\story.md -->
## Story & script text
- **Propose only.** Never change dialogue or a character's voice (dialect, slang, broken speech, deliberate fragments) unless I or the story's writer has accepted it. Typo and tense fixes in narration may go in, but always visibly marked; nothing changes unseen.
- **Before proposing or making any text change** (edits, typo fixes, staging lines, conversions, critiques), read `docs/rules/editing.md` and follow it.
- Canon changes as the story is written. Treat events, calendar placement and scene order as provisional until marked locked.
- Story ideas I mention mid-task: note them in the project's story inbox in my words with the date, then go back to the task. Don't act on them.
<!-- /rule-module: story -->

<!-- rule-module: art | updated 2026-12-11 | source: E:\Work\AI\ai-optimization\rules\art.md -->
## Art
- **Before any art task** (BGs, CGs, concepts, character art, sprite repaints, image prompts), read `docs/rules/art-work.md` and follow it.
- A generated image is a candidate until I approve it.
<!-- /rule-module: art -->

<!-- rule-module: ui | updated 2026-11-27 | source: E:\Work\AI\ai-optimization\rules\ui.md -->
## UI & presentation
- Before building or revising UI, HUD, menus, or windows, read `E:\Work\AI\production\craft\ui-feel.md` and apply it (eased transitions, 5-state animated controls, deliberate window framing—no sudden jumps or bare default widgets). Motion/feel ships only after Tier 2 playtest OK.
<!-- /rule-module: ui -->

<!-- rule-module: vn-engine | updated 2026-12-11 | source: E:\Work\AI\ai-optimization\rules\vn-engine.md -->
## Shared VN engine
The engine is its own repo, `E:\Work\AI\vn-engine`, linked into each game (not copied).
- Read the engine's `docs/STATUS.md` before planning or building any VN feature.
- **Before changing engine code, or game code that calls the engine,** read `docs/rules/engine-changes.md`.
- Engine code is written only in the engine's own checkout: the games link to that folder, so changes anywhere else are not what the tests run.
- A game session may make a small engine fix only if no engine ticket session is running, it touches 1-2 engine files, and it changes no script or save format. Anything bigger is an engine ticket.
- A fresh clone has no link; run the project's link script first.
<!-- /rule-module: vn-engine -->

<!-- rule-module: delegation | updated 2026-12-14 | source: E:\Work\AI\ai-optimization\rules\delegation.md -->
## Delegating & model choice
| Tier | Models | Use it for |
|---|---|---|
| Fast/Cheap | Haiku, Flash | Mechanical or read-only work: renames, path fixes, searches, test runs, typos in non-story docs, crops. |
| Everyday | Sonnet, Carbon | Most build steps, everyday staging and engine work, docs, lighter step-check reviews. |
| Deep | Opus, Neon | Hard stages: subtle logic, cross-system changes, save formats, design/narrative grills, voice/pacing reviews, and high-stakes step checks. |
| GPT | Codex | **Paused until Wasu resubscribes:** no Codex or gpt-image calls. |

- Unsure: start one tier lower and move up if the result disappoints. Don't use a bigger tier on routine file work. If a job fits a cheaper tier, say so before starting.
- **Before handing work to a subagent, builder or linked session, or asking another model for a step check,** read `docs/rules/delegating.md`. Read-only lookups can go straight out.
<!-- /rule-module: delegation -->
