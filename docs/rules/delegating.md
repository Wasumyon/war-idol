<!-- task rules | updated 2026-12-14 | source: E:\Work\AI\ai-optimization\rules\tasks\delegating.md | copied by sync-rules.ps1: edit the master, not this copy -->
# Handing work to subagents, builders or another model
- Big builds go to linked sessions I can see, one session per stage, not hidden background work.
- Read-only subagents run freely. Any subagent or builder that writes gets a brief: the task, the files it may touch (one writing session at a time, per core), what done looks like, and "commit nothing outside these files". No worktrees: builders take turns in the repo's one checkout.
- Builders do only what the brief says. A builder that can't ask directly writes its question at the top of its report and stops.
- The lead checks the diff and runs the tests before handing the work to me.
- **Step checks by another model:** pair across families (Claude ↔ Gemini) at two gates only: after a major plan/spec and after a big build. Skip routine edits. Follow `rules/review.md` (in the ai-optimization folder).
- **Copy-paste handbacks:** When asked for a report, brief revision, or hand-off to pass to another model or session, put the whole hand-back in one self-contained fenced Markdown code block (plain repo-relative paths, no `file:///` links or surrounding chat chatter) so Wasu can copy it in one click.
