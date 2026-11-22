# Ticket 016 — audit: moving War Idol onto the shared VN engine

**For:** Opus (linked session)   **Written by:** Claude, 2026-11-22   **Status:** open

## Goal
A written plan for moving War Idol off its own VN fork (`game/story/vn.gd`) onto the shared engine
(`game/vn_engine/`, a link to `E:\Work\AI\_vn-engine`), split into build stages Claude can turn into tickets.
This ticket changes no code.

## Read first
- `AGENTS.md` ("The shared VN engine"), `CLAUDE.md`, `STATUS.md`.
- The fork: `game/story/vn.gd`, `vn.tscn`, `inline_marks.gd`, `script_effect.gd`; how Main loads and swaps the VN segment
  (`game/main/`), `GameState` (`game/autoload/game_state.gd`), the dossier (`game/dossier/`, `docs/dossier_spec.md`), the phone (`game/ui/phone.gd`).
- The engine: `E:\Work\AI\_vn-engine\README.md`, `vn_engine/vn.gd` (header), `game.gd` (the `Game` autoload it expects),
  `vn_config.gd`, `vn_save.gd`, `vn_rollback.gd`. Engine ticket 001 (`docs/tickets/001_flags_and_conditions.md` there) is being built at the same time.
- `game/story/scenes/` (to see which syntax the written scenes actually use).

## You may change
- New `docs/vn_migration_plan.md` only. Commit just that file (`git add docs/vn_migration_plan.md` then commit). Do not push.

## Do not touch
- Any code, scene text, the engine repo, or other docs.

## The plan must cover
1. **Feature table:** every line type, directive and behaviour in the fork vs the engine: same / engine has it under another
   name / fork only / engine only. Include `@ file`, dossier terms, inline marks, phone, script effects, `+ stat`, Hype.
2. **For each fork-only feature:** goes into the engine (general enough for any VN) or stays in War Idol as a hook (say which hook the engine
   must offer, e.g. a signal or a `Game` override).
3. **`Game` vs `GameState`:** the engine expects its own `Game` autoload; War Idol has `GameState`. Recommend how they fit
   (bridge, subclass, or config) without the engine knowing about War Idol.
4. **Segment contract:** how the engine VN becomes a segment that emits `finished(result)` and never changes scene.
5. **Saves:** what happens to existing `user://campaign.save` files; keep them loading.
6. **Script changes:** any syntax the written scenes use that differs, and whether a conversion is needed (list lines, change nothing).
7. **Stages:** 3-6 build stages in order, each small enough for one ticket, with its tests and what Wasu playtests.
8. **Risks and open questions** for Wasu, in plain words, at the top.

## Done when
- [ ] `docs/vn_migration_plan.md` committed. `powershell -File tools/run_tests.ps1` still says 0 failed (nothing should change).

## Report back
The open questions, the stage list, anything surprising.
