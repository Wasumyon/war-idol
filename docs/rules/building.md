<!-- task rules | updated 2026-12-11 | source: E:\Work\AI\ai-optimization\rules\tasks\building.md | copied by sync-rules.ps1: edit the master, not this copy -->
# Building and testing (code projects)
- Verification has two tiers. **Tier 1** (mechanical / static visual): run it, confirm zero errors and the core path works, screenshot static visual changes, check them yourself, and share the screenshot. **Tier 2** (human feel: motion, timing, sound, pacing, big features): pass Tier 1's mechanical check first, then give me a playtest checklist (where to open, what to do, what I should see) and wait for my OK.
- While working, run targeted tests with quiet flags. When a test fails, quote the first error and the lines that matter, not the whole log.
- At hand-off, run the full test suites before committing.
