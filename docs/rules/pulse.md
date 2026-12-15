<!-- task rules | updated 2026-12-14 | source: E:\Work\AI\ai-optimization\rules\tasks\pulse.md | copied by sync-rules.ps1: edit the master, not this copy -->
# Pulse block (read before rewriting it at hand-off)
The production board reads this block from the status file. It only reads: never edit anything in `E:\Work\AI\production` to report status.
- Keep it the first section of the status file, under the title. Rewrite all five lines at every hand-off, as plain lines (no table, no code fence). Template:

## Pulse
- Stage: <one of: Seed | Brief / Spec | In Build / Draft | Playtest / Polish | Ready / Ship>
- Progress: <number + unit: 41.7k words / 13 of 49 tasks / 4 of 16 pages>
- Next: <one milestone> by <YYYY-MM-DD or none>
- Waiting on wasu: <count> (<where they're listed>)
- Updated: <today, YYYY-MM-DD>

- **Progress** is the real number, counted now. With a goal: `<done> of <goal> <unit>` (for a range like 35k-75k, use the number you're aiming for). Count finished units, or name the pass ("4 of 16 pages inked"). Nothing to count yet: `none`. If the number lives outside the repo (a Google Doc's word count), ask me for it; don't read a big doc just to count.
- **Next:** `none` if nothing is planned. **Waiting on wasu:** only what I must do (playtests, decisions, approvals); `0 (none)` if nothing. Do not fold agent-only chores from reports into this count.
- **Updated** changes at every hand-off, even if nothing else did. Older than 14 days (or missing/invalid) shows as stale on the board.
- **Two cards on one file:** if the project's `AGENTS.md` says the status file feeds a second board card (e.g. War Idol LN), use `## Pulse: <name>` (e.g. `## Pulse: LN`) and rewrite only the block for the work you did.
