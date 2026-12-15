# War Idol Vol 1 — Neon Cross-Check of Opus Audit (2026-12-11)

Verified `reports/2026-12-11-vol1-audit-opus.md` and `scratch/2026-12-11_vol1_audit_decisions.md` against `docs/ln/vol1_working.md` (`d5bda8b5cd7a1a1be3dd35368d3af707`).

## 1. Fact-Check of Opus's Report & Decisions File

**Opus report (`reports/2026-12-11-vol1-audit-opus.md`):**
- **Opus L163, L289 — Verse count:** Calls `L1916–1960` `"forty lines of verse"`. Actual text (`L1918–1958`, `"Albrecht… Albrecht"` → `"to see this?"`) is **21 verse lines** across 41 double-spaced file lines. `FIX` `[seen]`
- **Opus L213, L485 (`H32`) — Misread `"hills of bugs"` (`L28`):** Claims `"bugs"` means something else. `L26` (`"last three months... Argus Panoptes"`) and `canon/09_places.md` `L24` confirm this is the station battle — piled enemy corpses, not roaches. Clarify `"piles of dead bugs"` rather than treating it as a wrong register. `UPGRADE` `[seen]`
- **Opus L278 — Mild misread (`L2370`):** `"I zoom in on our quarry."` can mean closing distance (or checking P's cab monitor, `L2358`), not stealing Chip's zoom; still swap to `"I close in on"`. `FIX` `[seen]`
- **Opus L445 (`G10`) — Missed 9th `*Source:*` line:** Omits `L1764` (`"*Source: Ch 1 doc, tab \"Celebration\"..."`), cited only under `D3`. `FIX` `[seen]`
- **Opus L326 — Incomplete `"donations"` sweep:** Flags only `L956`; misses `L1016` (`"please donate"`), `L1020` (`"(or donations!)"`), `L1850` (`"donate"`), `L2100` (`"[donate]"`). `FIX` `[seen]`
- **Opus L489 (Table `I`) — Two false-positive slips:** `L3140` (`"We tried to move quietly..."`) is summarized past action at Chamber 12 (`style_guide.md` §1); `L2028` (`"this is the last time"`) is idiomatic after Chip's prior loan. `WASU CHOICE` `[seen]`

**Decisions file (`scratch/2026-12-11_vol1_audit_decisions.md`):**
- Fairly represents Neon's positions across Settled `1–3`, `K1–K5`, and Bite 1. Notes:
  - `decisions.md L30`: Endorse `"the ground irises open"` (`L2510`: `"someone, had to have opened that shutter"`). `FIX` `[seen]`
  - `decisions.md L36`: Lists `L2364` (`"Nemean⟦?1⟧ special maneuver"`) under `Company → Cohort`; no unit word sits there, just strip `⟦?1⟧`. `FIX` `[seen]`
  - **Taste calls:** `D1` agree (keep scar, brisk past `L3719`); `D2` prefer verse (`L1918–1958`), fine with prose+`L1958`; `D3` concede Mars→Ouranos works (`WASU CHOICE`); `D4` Wasu settled keeping `700k` for Vol 2 (revise `L2794`, react at `L3371`); `10b` prefer `Interlude II` label; `L2078` Opus's `"means to pay clean"` fits `L2078` tighter. `WASU CHOICE` `[seen]`

## 2. Opus-Only Findings (`a`–`w`)

- **a. `L194` (`"burning gaze of Jupiter"`):** In my §2.1/§5; **agree** — make it a delirious/cracked-visor eye with doubt (`"It shouldn't be there"`). `FIX` `[seen]`
- **b. `L3297` (`"I look at Kathay... seeing double"`):** **Agree** — first vat is Kathay's copy (`L3299` is P's), yet Kathay never reacts; showing it fuels `L3543`. `WASU CHOICE` `[seen]`
- **c. `L1606` (`"her son comes of age"`) vs `L3439`/`L3499`:** In my §2.2/§5; **agree** — if a son lives, Kathay (`L3439`) is simply wrong. `WASU CHOICE` `[seen]`
- **d. `L1338, L1418, L1740, L2078` (`"Three days of dead air"`):** **Agree** — stretching `"Three days"` to weeks fixes the Lean→Icefall crunch and view drop. `WASU CHOICE` `[seen]`
- **e. `L2050` (`"stupid ⟦Ministry slop⟧ visors"`):** **Agree (vital)** — civilians in Ministry visors break `io_story_bible.md` `L68`; swap to `"respirators"`/`"goggles"`. `FIX` `[seen]`
- **f. `L3212` (`"Phoroneus: ready for processing"`):** **Agree** — plant his name at `L268–274` so `L3212` doesn't rely solely on `L8`. `UPGRADE` `[seen]`
- **g. `L658, L734` → `L2388+` (cloak):** **Agree** — add one hand-back beat in Part II to align with `style_guide.md` §8. `WASU CHOICE` `[seen]`
- **h. `L40/L44` ↔ `L3755` & `L54` ↔ `L2364`:** `L54↔L2364` in my §2.2; **agree** — clocking the blue hydra/polyboloi in `Ice` + naming Moses at `L2364` bookends Vol 1. `UPGRADE` `[seen]`
- **i. `L1396, L1398, L1402, L1454` (Opiconsivia Bacchae vs `L1874`):** **Agree** — reserve Dionysus for Aysel's Bacchae; keep the `L1418+L1454` kneel/rise pair. `WASU CHOICE` `[seen]`
- **j. `L3222` (`"when we got in here"`):** **Agree** — cut Chip's timestamp deduction so it stops clashing with P's grown clone (`L3301`). `WASU CHOICE` `[seen]`
- **k. `L1096–1100, L1294–1308, L1540–1552` (`"* "`):** **Agree** — collides with `editing.md`'s added-paragraph mark; reset pre-edit. `FIX` `[seen]`
- **l. `L1122/1470` (`R:`), `L1500/1974` (`D:`), `L3110` (`S:`):** **Agree** — disambiguate colliding speaker tags before conversion. `FIX` `[seen]`
- **m. `L1910` (`"fill up some cups"`) vs `L740`:** **Agree** — one move shielding Chip in the brawl upholds `"I keep her breathing"`. `UPGRADE` `[seen]`
- **n. `L1526` (`"He will never forget this day."`):** **Disagree** — natural veteran inference watching a starstruck recruit, not omniscience; keep. `WASU CHOICE` `[seen]`
- **o. `L1144` vs `L1814` (`Sectoid` `[WHY]`):** In my §2.2/§4.2; **agree** — accept `L1144` (`style_guide.md` §3), cut `L1812–1814`. `FIX` `[seen]`
- **p. `L1870` (`"no eye (instead of a tick?)"`):** **Agree** — `"no tick"` obeys `style_guide.md` §3 and preserves `"eye"` motif. `FIX` `[seen]`
- **q. `L1284` vs `L1290`:** In my §2.1; **agree** — keep `L1284` (+ `"Best seats in the house."`) to re-anchor P after `Faith on Io`. `FIX` `[seen]`
- **r. `L902` (`"Who's Isabella?!"`) vs `L976` (`"Ooh, Isabella?"`):** **Agree** — Chip acts surprised six hours later; make `L902` a callback, keep P's dead-Cheiro weight quiet. `FIX` `[seen]`
- **s. `L3483–3485` (`"That traitorous Watcher... executing"`):** **Agree** — clarify Esagila's amnesty offer to hunt Langley's father as a Vol 2 hook. `UPGRADE` `[seen]`
- **t. `L1168/1722` (`Papa`/`daddy`), `L1736/3805` (`slate`/`blue`), Mass voice:** Voice in my §3.1; **agree** — fix `L1736` to blue (`FIX`); pick `Papa` or `Daddy` (`WASU CHOICE`). `[seen]`
- **u. `L2992` vs `L3200` (corpser) & Arion's fate:** **Agree** — 1–2 lines in `06b` explaining why Chip left autopilot Arion (`L2378`) close both holes. `UPGRADE` `[seen]`
- **v. `L3309` (`"authorization codes... Albrecht's era"`):** **Agree** — salvage as one line in `08. Myrmidon` before cutting the tidbit. `UPGRADE` `[seen]`
- **w. `L784` (`"I can't tell you about Ottenok"`) vs `L826`:** Cited both in §4.1; **agree** — gloss at `L784` before `L810`. `FIX` `[seen]`

## 3. Corrections to Neon's Report (`reports/2026-12-11-vol1-audit-neon.md`)

1. **`L322` (§2.1, §5):** `* * *` is **already gone** (`L321–323`); only the stale `[note:]` remains. `FIX` `[seen]`
2. **`L1254` (`"on Mars"`, §2.2, §5):** `L1168` (`"all the way out to Ouranos"`) supports a Mars childhood → Ouranos arc (`WASU CHOICE`, not mandatory `FIX`). `[seen]`
3. **`L3234–3272` table (§1.3):** Ends on **`L3271`**; true word count minus pipes is **222**, not 377. `[seen]`
4. **`L3371` (`"Still 700k"`, §1.1, §2.2, §5):** Missed `L2036` (`"read the fine print"`) setting up the sting (now settled by Wasu). `[seen]`
5. **`L2380→L2388` fall (§2.1):** Missed `L2510` (`"someone, had to have opened that shutter"`), anchoring Ott's shutter-open entry. `[seen]`

## 4. Missed by Both Audits

1. **Vanished-and-returned cane (`L3389` → `L3493` → `L3625`):** P drops his cane (`L3389`: `"I drop the cane"`), exits without picking it up (`L3493`), then uses it (`L3625`: `"I smile and brace my cane"`, `L3635`). Add a grab beat at `L3493`. `FIX` `[seen]`
2. **Elevator on elevator-less floor (`L3285` → `L3499`/`L3531`):** `L3285` says `"No elevator leads there"` to Processing/Esagila's floor (`L3335`), yet `L3499`/`L3531` (`"We dash to the elevators"`) board elevators there. Add one flight up the central stairs first, or let a service lift reach Processing. `FIX` `[seen]`
3. **Dingshen breaker scope (`L3064` → `L3335`):** Defined strictly as a camera freezer (`L3064`: `"patch me into any camera"`), then lobbed to unlock a door (`L3335`). Add `"or pop maglocks"` at `L3064`. `FIX` `[seen]`
4. **Minor doc/astronomy syncs:** `L26` (`"three months"` on Argus Panoptes) vs `canon/09_places.md` `L24` (`"four months"`); `L1404` puts `"Pluto! Eris! Haumea! Makemake!"` `"beyond the Kuiper Belt"` (three sit *in* it, out of order vs `canon/09_places.md` `L206`). `WASU CHOICE` `[seen]`
