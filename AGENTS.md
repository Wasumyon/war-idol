# War Idol — how every agent works here

Every AI agent reads this file first, whatever tool it runs in. `CLAUDE.md` is the map of the
project (engine, folders, code rules). `STATUS.md` says what is being worked on now.

## Who does what
| who | role |
|---|---|
| **Wasu** | Director. Writes the story, decides canon, playtests. Nothing is "done" until he has played or read it. He knows little code: explain in plain words, say what changed and how to check it. |
| **Claude** | Lead. Story discussion, canon and outline work, design, specs, architecture, review. Writes tickets for the builders, checks their work, keeps `STATUS.md` and the decisions log. |
| **GPT, DeepSeek** | Builders. Do one ticket at a time: building from a spec, file moves, path fixes, converting script text, tool scripts, mechanical punchlist items. Wasu starts them (Codex or opencode) with "do ticket NNN". |
| **GPT, Grok (images)** | Image generation from a written brief. Output goes to `source_art/` first; Wasu picks what goes into `game/`. |

**All work is built directly in `game/`.** There is no separate area for AI-written code and no
rewrite step before it counts. What makes work count is the tests passing and Wasu playtesting it.

**When Claude is out of tokens,** GPT may carry on with build work: take the next open ticket, or
the next item under "Next" in `STATUS.md`. Story, canon and design decisions wait for Claude and
Wasu; note them in `STATUS.md` under "Waiting on Wasu" or in `docs/story_inbox.md`.

## Delegating build work (Claude Code)
Claude Opus, the main Claude Code session, is the **main designer**: it designs, writes the
ticket and reviews. Implementation goes to cheaper models, run where Wasu can see them:
- **Linked sessions.** Start each build task as a linked session (`start_session` with `model`
  set) so it appears as a row under the main session in the desktop app's sidebar. Never as a
  hidden background subagent. Break a big task or design into stages, one linked session per
  stage, so each stage can be watched, steered and checked on its own.
- **Pick the model by difficulty:**
  - Haiku: mechanical or read-only work (renames, path fixes, searches, test runs).
  - Sonnet: most build steps.
  - Opus, Fable or a higher model: the hard stages (subtle logic, changes that cross several
    systems, save formats, anything where a wrong guess is costly to undo).
- **Codex (GPT)** for tickets Wasu wants spread off Claude's tokens: Sol for mechanical work,
  Astra for subtle work.
- The brief carries the ticket number, the files it may touch, what done looks like, and "commit
  nothing outside these files". Two builders never edit the same files at once.
- When the builder finishes, Opus checks the diff, runs `tools/run_tests.ps1`, and fixes or
  returns the work before it counts as done.
- Opus builds a piece itself only when it is design-heavy or so small that a brief would take longer.

## What wins when files disagree
1. A decision in the decisions log that is not yet applied (Claude Project, `claude/decisions.md`).
2. `docs/io_story_bible.md`
3. `docs/canon/`
4. `docs/outline.md`
5. The written scenes.

**The writing is provisional until whole chunks are written out.** Do not "fix" canon to match a
draft, or a draft to match canon, without asking Wasu.

## Every session
1. Read this file, `CLAUDE.md` and `STATUS.md`. Claude also reads the decisions log.
2. Say the task back in one sentence before starting.
3. Load only the files the task needs. Never load art, `.import` files, `build/`, `_archive/`,
   or files starting with `_`.
4. One task per chat. Do the work.
5. Hand off (see below).

## Stop and ask
Stop and ask Wasu; do not guess and carry on. This applies when:
- a story or character question comes up that the docs do not answer;
- the task would change the bible, canon or the outline;
- the ticket and the code disagree, or the ticket is unclear;
- a test fails for a reason outside the task.

A builder who cannot ask directly writes the question at the top of its report and stops there.

## Story ideas that turn up mid-build
Wasu gets story ideas while working on the minigames. When he mentions one, add it to
`docs/story_inbox.md` in his own words with the date, then go back to the task. Do not act on it
and do not edit canon. Claude sorts the inbox into the decisions log in a story chat.

## How a feature moves
idea → decision (log) → written into its home doc → spec in `docs/` → ticket → built in `game/`
→ tests say 0 failed → Wasu playtests → done.

The runner and stealth are playtested through game jams. Jam feedback goes into
`docs/punchlist.md`, not straight into code.

## Tickets (Claude → builders)
One file per job in `docs/tickets/`, from `docs/tickets/TEMPLATE.md`. A ticket carries everything
the builder needs, including any decision from the log, because builders cannot see the log.
Tickets stay tracked in git: builders read them from the checkout (a fresh worktree has only
tracked files), and commit messages cite them. Once Claude has checked a ticket's work and marked
it done, `git mv` it into `docs/tickets/done/`; any playtest still owed is listed in `STATUS.md`.

**Where notes go.** If a builder or a later session must read it, it is tracked (`docs/tickets/`,
`STATUS.md`, a spec). If it is only for the next reader (a hand-off note, a scratch plan, a brief
pasted to a builder), it goes in `scratch/` at the root, which git ignores. Nothing tracked may
point into `scratch/`.

Builders:
- do only what the ticket says and touch only the files it lists;
- never edit `docs/io_story_bible.md`, `docs/canon/`, `docs/outline.md`, `docs/style_guide.md`
  or the scene text in `game/story/scenes/` unless the ticket is a script conversion;
- when converting script text, copy the words exactly. Never reword, trim or "improve" them.
  Flag anything odd in the report;
- run `powershell -File tools/run_tests.ps1` and report the result.

## The shared VN engine
The VN engine is its own repo, shared with Apocalypse Years: `E:\Work\AI\_vn-engine` (private, `https://github.com/Wasumyon/vn-engine`).
`game/vn_engine/` (`res://vn_engine/`) is a **link** to its `vn_engine/` folder, not a copy, and
is git-ignored here. Its rules are in that repo's `AGENTS.md` and `README.md`; the ones that bite here:
- **Read the engine's `docs/STATUS.md` before planning or building any VN feature.** It says what the
  engine has, what each game builds on top, and what is built twice. Don't re-read the engine code to find out.
- **Engine work is run from the engine side** (Wasu's engine architect session, in that repo): it writes the
  engine tickets and builds them. War Idol sessions do not edit engine code. If War Idol needs something the
  engine lacks, stop and write it in the report (and the engine `docs/STATUS.md`, "Not built anywhere yet").
- **When a War Idol ticket moves a feature onto the engine** (tickets 017-020), it updates its row and the
  ownership notes in the engine's `docs/STATUS.md`, committed in that repo on its own (docs only).
- **A fresh clone or worktree has no link.** Run `powershell -File tools/link_engine.ps1` once.
  A builder working in a worktree runs it before the tests.
- **Engine changes, when the engine side makes them, are committed in the engine repo**, never
  here, and logged in its `CHANGELOG.md`. Keep the engine general: nothing War Idol-specific in it
  (no dossier, phone, Hype, GameState). War Idol plugs in from `game/`.
- **A change there reaches Apocalypse Years too.** After one, run this repo's tests and AY's
  (`AGENTS.md` in `E:\Work\AI\Apocalypse-Years-Git`, "The VN engine"). Keep script, staging and
  save formats backward-compatible: AY's team has data in them.
- **Not migrated yet.** War Idol still runs its own fork, `game/story/vn.gd`. Moving onto the
  shared engine is its own ticket; until then nothing in `game/` loads `res://vn_engine/`, and the
  fork's own features (dossier terms, `@ file`, phone, inline marks) are what the migration must
  carry over, into the engine where they are general, or as hooks from `game/` where they are not.
- **Player-facing VN behaviour follows Ren'Py's defaults** unless Wasu says otherwise (2026-11-22).
  The migration's settled answers are in `docs/vn_migration_plan.md`, "Decided by Wasu".
- **What the engine already has, and what stays War Idol's**: the engine's `docs/STATUS.md`. Read it
  before building any VN behaviour here. Rule: behaviour goes in the engine, the look stays here;
  War Idol code never reads engine fields that start with `_` (ask for a public function instead).
- At each export, note the engine commit (`git -C E:\Work\AI\_vn-engine log -1 --format=%h`) in `STATUS.md`.

## Git
- Commit without asking: one step, one commit, with a message that says what changed.
- Commit before any risky step (moves, renames, bulk edits).
- Push when a whole chunk is finished and the tests pass. Remote: `https://github.com/Wasumyon/war-idol`.
- Canon, bible and outline edits are committed only after Wasu has said yes to them.

## Hand-off (end of every session)
- Commit.
- Update `STATUS.md`: what is done, what is next, what is blocked or waiting on Wasu.
- Claude: log any decision made in the chat; mark the ticket done after checking the work.
- Tell Wasu in plain words: what changed, how to see it in the game, what he needs to decide.

## Art work

Before any art task (BGs, CGs, concept images, character art, sprite repaints), read `E:\Work\AI\art-procedure.md` and follow it. Every BG or CG concept generation must come with a perspective/structure guide (horizon line, vanishing points, rough floor grid, gray boxes) for the author to sketch over.
