# War Idol Vol 1 — Pass 1 Verification Check (Neon · 2026-12-12)

Read-only check of `docs/ln/vol1_review.md` against `docs/ln/snapshots/vol1_working_2026-12-12_pre-pass1.md`, `scratch/2026-12-11_vol1_audit_decisions.md` (#1–#46, §3), and `reports/2026-12-12-vol1-pass1-report.md`.

**Pass summary:** **No silent prose changes** outside marks, **no lost archive text**, **no unbalanced `⟦⟧` / `~~` / `[]`**, and **Kathay's pronouns are clean** across all red drafts (`she` before the soak, `he` after). Reported below are only the **16 problems** found (`[seen]` throughout; line numbers are `docs/ln/vol1_review.md`).

## Missed or Incomplete §3 / Settled Items

- `L877, L3135, L3137`: Three live `"humping"` swears (`"this humping coffin!"`, `"do your humping job!"`, `"getting humping hot"`) were missed by `#46` (`hump → real swears`).
- `L953, L1017, L1021, L2227`: All four `"donate/donations"` → `tithe` swaps in master `L138` (`"subs and donations"`, `"please donate"`, `"(or donations!)"`, `"[donate]"`) were missed.
- `L1175`: `"on Mars"` (`#10`) has no amber `[choice: …]` flag as required by master `L94`.
- `L1385`: Swapping `VA → Euterpe` left an ungrammatical article (`"The ⟦Euterpe⟧’s still got you marching"` — drop `"The"`).
- `L1785, L1799, L1821`: `"The Cycnus"` / `"the Cycnus"` still used as Cy's label in Keno's (`L1785`, `L1799`, `L1821`), missed by master `L153`.
- `L1849`: Langley's `"I think dad called it…"` right after `"⟦Papa’s⟧ varmint rifle"` was missed by `#21` (`daddy/dad → Papa`).

## Red-Draft Contradictions With Canon or Settled Calls

- `L33`: Red category clue `"the cheirosiphon's ⟦flame-tank⟧ frame"` uses `"tank"` for a vehicle, violating `canon/15_military.md` `L59` and `canon/10_props.md` `L93–98` (use `⟦flame-rig⟧` or `⟦hover-rig⟧`).
- `L785` (breaking `L825, L831, L2251–2255, L2285, L2733`): Replacing `"Ottenok"` with `"⟦the Faceless Man⟧"` in Chip's first stream (`#45`) breaks Car Chat (`L825` `"ixnay on the Ottenokay?"`, `L831` `"SEO on his name"`), Part III chat (`L2251–2255` `"Chip doxxed... 'Ottenok'"`), `L2285` (`"calls up Ottenok"` before `L2289`), and `L2733` (`"Chip, who first named him, OTTENOK!"`).
- `L1285, L1305`: In moved `Faith on Io`, Chip calls Langley `"the shy one from Tank's garage"` (forgetting the name `"Langley"` she broadcast at `L1021`) and cries `"Partners! We're gonna find your poppa!"` (`L1305`) as if their garage deal (`L1019–1021`) hasn't happened yet.
- `L3025`: Red draft misgenders **Tank** as male (`"parked at Tank's on autopilot. He's gonna kill me."` — Tank is a woman, `L953`, `canon/10_props.md` `L61`).
- `L3418`: Red draft `"We walked through twelve empty chambers to get here"` clashes with `07b. Archives` (`L3158–3164`: `Chamber 12`, `Chamber 33`, `Chamber 954`, `Chamber NYP`, `Chamber ANGEL-3`).

## Broken Marks & Scenes That No Longer Follow

- `L1401`: Nested strike inside a red span (`⟦~~I don't move…~~ The Grand Executor…⟧`) breaks clean mark nesting.
- `L1507–1525`: Striking `L1511–1515` (`power.”`) and `L1519–1521` (`“Lord… Who would not…`) leaves `L1507–1509` with an unclosed opening quote `“` and turns `L1523` (`"Would not speak of thy majesty…"`) into a subjectless fragment with a hanging closing quote `”`.
- `L1989–1991`: Aysel still arrives a second time after her interrogation stream (`"**A shadow wedges right between us at the booth... Aysel... looks us over.**"` / `"Competition?"`), contradicting her new arrival right above it (`L1911–1935`).
- `L2047, L2091`: Raw divider fences (`===` and `====`) remain around Ty Ge's 21-line verse lament.
- `L3812–3816`: The rewritten Maka assault (`L3812`) drops Phoroneus's restraints (leaving no reason he doesn't intervene) and Chip being stripped, breaking untouched `L3816` (`"the coughing Cerberus guard's body. The bandit takes off her shirt to cover Chip."` — Maka was slashed, not choked, and Chip wasn't stripped). *(Minor: `L3808` retains nested `[tk]` inside `[scene change [tk]: …]`.)*

## What I Did
- **Files read:** `scratch/2026-12-11_vol1_audit_decisions.md` (L1–340), `reports/2026-12-12-vol1-pass1-report.md` (L1–70), all 252 marked lines and key seams in `docs/ln/vol1_review.md` (3,828 lines), compared programmatically against `docs/ln/snapshots/vol1_working_2026-12-12_pre-pass1.md` (3,809 lines).
- **Files written:** `reports/2026-12-12-vol1-pass1-check-neon.md` (only file written; zero edits to any other file).
