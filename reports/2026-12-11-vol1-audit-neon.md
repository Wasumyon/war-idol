# War Idol — Volume 1 Independent Structural Audit (Neon)

**Date:** 2026-12-11  
**Target:** `docs/ln/vol1_working.md` (3,809 lines; 41,553 raw words across Parts I–III: `Phoroneus`, `Chip`, `Kathay`)  
**Contest Target:** J-Novel Club Original Light Novel Contest ("Ongoing — Volume 1 of a Series", 35,000–75,000 words, deadline Dec 29)  
**Scope:** Independent whole-volume structural audit per `scratch/2026-12-11_vol1_structural_audit_brief.md` (report only; no manuscript edits, no other reports read). Every finding is marked **`[seen]`** (verified against live file lines) or **`[inferred]`**.

---

## Executive Snapshot

*War Idol* Volume 1 already has the hardest parts of a standout contest entry: a distinctive noir-military narrator voice, genuinely fresh Jovian worldbuilding, sharp dark humor, two electric set-piece turns (`07B. Chip's Concert` and `08. Myrmidon`), and a killer Volume 1 twist (Phoroneus facing his own body in a vat while the phantom pain Albrecht "fixed" comes roaring back).

What holds the draft back right now is **assembly debt**, not core story strength:
- **~3,840 words of raw scaffolding, duplicate drafts, and superseded tidbits** are still sitting inside `vol1_working.md`, leaving a **clean prose baseline of ~37,710 words** (~37,350 excluding the `FAILURE` log table) — **only ~2,350–2,700 words above the 35,000-word contest floor.** Cutting blindly during line-editing without writing the missing bridges could accidentally disqualify the submission.
- **Three hard structural breaks** interrupt comprehension: two colliding Aysel drafts in `08. Keno's`, a missing underground-fall transition between Part III `02` and `03`, and an abrupt mid-assault ending at `11. Ice` that leaves Chip stripped and mute, drops Chip's debt arc, and teleports Langley into the Icer Bandits after a 1,890-line absence.
- **Two misplaced interludes** (`Interlude — Faith on Io` breaks an active sentence between `05` and `06` and contradicts Langley's earlier debut; `Interlude — H3R3T1C` spoils Kathay's gender reveal 900 lines early and leaves a gap in Part III `01`).

---

## 1. Macro Arc, Pacing & Chapter Breaks

### 1.1 Does Volume 1 work as a self-contained first volume ending at `11. Ice`?

**Verdict: Almost — the climax (`07. PLUTO` → `10. The Separation`) works brilliantly, but the final 70 lines (`11. Ice`, `L3741–3809`) cut off mid-trauma instead of giving Volume 1 a true landing.** `[seen]`

What **does** pay off as a complete Volume 1 arc `[seen]`:
- **The MYRMIDON mystery (`L3212–3303`):** Pays off Chaac's dread, the phantom pain arc (flares `L288`/`L406`/`L1348` → "cured" by Albrecht `L1374` → erupts again in Processing `L3287`/`L3301`), and delivers an unforgettable Vol 1 hook without prematurely spoiling the series's AR-visor twist.
- **Esagila's confrontation (`L3377–3510`):** Pays off Opiconsivia's masked ritualist as a tragic, human-sized preview of Albrecht's "stability over truth" bargain, culminating in her breakdown beside her husband's and her own vats (`L3499`).
- **Kathay's Vol 1 spotlight (`L3637–3740`):** Resolves cleanly — he claims Ott's drive, gives Chip his phone, confronts his childhood trauma, and heads off toward Ottenok.

What **fails to land** at `11. Ice` (`L3795–3809`) `[seen]`:
1. **Langley's allegiance flip happens completely off-screen.** After asking `"Chip? Where did you pull that transmission?"` in `08. Keno's` (`L1758`), Langley vanishes for **1,890 lines (~19k words)** and reappears at `L3799–3808` in Icer Bandit wrappings rescuing them from another bandit with zero stated reason why a loyal Ministry ranker joined the raiders attacking PLUTO. For a cold reader (especially a contest judge without `docs/ln/outline_vol1.md`), the reveal (`"Hope is that thing with wings"`) looks cool visually but feels unmotivated.
2. **Chip is silenced and degraded on the final page.** Chip's last spoken line in the entire volume is `L3663` (`"But you'll need this!"` in `10. The Separation`). For all 69 lines of `11. Ice` — the finale of a book called *War Idol* — she speaks zero words and ends Volume 1 `"stripped and bruised"`, `"frozen, watching through quivering eyes"` (`L3797`). Phoroneus is likewise bound and mute after `L3789`.
3. **The Showman debt thread fizzles without resolution.** The `One million obols` debt (`L1986`) drove the entire PLUTO expedition (`L2008–2032`, `L2794`), yet `09. The Prank` drops a single unacknowledged line: `"A debt notification pings cleared on Chip's wrist mount. Still 700k to go."` (`L3371`) — contradicting the Debtobot's deal and `docs/ln/outline_vol1.md` (`L21, L109`: debt gone, still broke). Neither P nor Chip ever reacts to it, and Volume 1 ends without closing the partnership/debt loop.

**Structural fix (`UPGRADE` / strongly recommended for contest):** After rewriting the vehicle-bay assault per Wasu's `[tk]` (`L3795`), add a lean **600–1,000-word closing coda** (`Captives by Choice` mini-scene, per `docs/ln/outline_vol1.md` `L146–160`) immediately after `L3807`: Langley sits with them, reveals why she's riding with the bandits (followed Cy's Lerna Icefall slip + Watcher 6 wreckage), finally gets Chip's answer on the Watcher 6 transmission, and P & Chip get one last dry, defiant partner beat acknowledging they beat PLUTO, beat the Showman's debt, lost Arion, and are still standing.

---

### 1.2 Pacing Curve Across Parts I, II, and III

- **Part I — Phoroneus (`L8–751`, 6,752 raw / ~6,250 clean words):** **Strong, lean, high-hook opening.** `[seen]`
  - `00. Prologue` (2,073w) builds well from orbital drop to Ravel-scored landtide to `A leg.`, though the crew-banter/drop preamble (`L26–122`) runs slightly long before contact, and draft alts/timestamps break immersion.
  - `01. Recruiter` (1,972w) and `02. White Cow` (1,554w) are the crispest pacing in the draft (`02` is the standout chapter of Act 1).
  - `03. Alley & Contract` (1,153w) rushes the final 15 lines (`L734–748`) from soaked rescue straight into contract terms without a breath.
- **Part II — Chip (`L752–2043`, 16,227 raw / ~14,750 clean words):** **Most uneven pacing in the book — frantic micro-scenes, then an 8,300-word festival/bar stall.** `[seen]`
  - `01–05` (`L754–1093`, ~3,280 clean words) is split across **five tiny scenes** (390w–1,037w each). The cliffhanger (`03`, 390w) → flashback (`04`, 1,037w) → payoff (`05`, 838w) works great structurally *inside one chapter*, not across three chapter headers.
  - **Rushed montage (`L1050–1088`):** Two-to-three weeks of viral ascent, Tank's prosthetic leg rebuild (unshown!), and Chip taking a catastrophic loan (unshown!) are all crammed into a single paragraph (`L1050`).
  - **Mid-book sag (`07. Opiconsivia` + `07B. Concert` + `08. Keno's` = ~8,300 clean words):** The main Vol 1 plot motor (`09. Debtobot`, `L1964`) doesn't arrive until **>50% through the volume**. Specifically:
    - `07. Opiconsivia` (`L1330–1455`) drags for ~1,600 words across Albrecht's technical speech, an essay-voice tangent (`L1338–1342`), an anatomy/lore wall on Esagila (`L1396`), and the full uninterrupted liturgical call-and-response + 25-line Babylonian hymn (`L1398–1454`). The Albrecht leg-repair (`L1348–1395`) and Ty Ge cake-slap (`L1455–1476`) are phenomenal; trimming ~400–500w from the liturgy/exposition around them will make both pop twice as hard.
    - `08. Keno's` (`L1592–1963`, 4,276 raw words) stalls badly under two stacked Aysel entrances, a duplicate Ty Ge lament, and a slightly overlong Langley-Cy rifle slapstick stretch (`L1666–1744`).
- **Part III — Kathay (`L2044–3809`, 18,509 raw / ~16,400 clean words):** **Best sustained momentum once past `01`, with two tonal potholes.** `[seen]`
  - `01` (`L2072–2323`) is currently bogged down by 60 lines of chatroom scroll (`L2090–2150`) and 754 words of deprecated `OLD` blocks (`L2194–2304`).
  - `02` (`L2324–2381`, 997w) is thrilling action, cut abruptly by the missing Fall bridge (`L2380 → L2388`).
  - `03–05` (Stythe → Uz → Ferals → Ottenok, ~4,350 clean words) and `07–10` (PLUTO → Myrmidon → Prank → Separation, ~5,950 clean words) form an **outstanding escalating thriller spine**.
  - `06–06b` (Spring & Soak, ~1,700 clean words) dips into anime hot-spring comedy (`"PERVERT! GET OUT!"`, `L2884–2900`) — works as a breather before PLUTO and earns Kathay's pronoun reveal + corpser entry plan, just dial the slapstick volume down ~15–20%.
  - `10b. Kathay` (`L3673–3740`) → `11. Ice` (`L3741–3809`) delivers **two sexual-assault/strip sequences back-to-back** (making **three** in Volume 1 after `03. Alley`), causing sharp tonal fatigue right at the climax.

---

### 1.3 Word-Floor Check (35,000-Word Contest Minimum)

Exact programmatic word count of `docs/ln/vol1_working.md` `[seen]`:

| Bucket | Words | Notes |
|---|---:|---|
| **Raw manuscript total (`L1–3809`)** | **41,553** | Includes all draft scaffolding & duplicates |
| Minus header (`L1–6`) | −60 | Export metadata |
| Minus 6 Neon Inspiration Tidbits (`L798–808`, `990–1000`, `3006–3020`, `3305–3317`, `3321–3333`, `3513–3529`) | −894 | All superseded by or contradicting drafted prose |
| Minus duplicated para in `07. Opiconsivia` (`L1284`) | −75 | Verbatim duplicate of `L1290` |
| Minus Old Corporate Aysel block (`L1762–1814`) | −786 | Replaced by clean canon arrival (~+250–350w) |
| Minus duplicated Ty Ge prose lament (`L1914–1916`) | −96 | Keep stronger verse version (`L1918–1958`, ~186w) |
| Minus two `===== OLD =====` wartubers blocks (`L2194–2304`) | −754 | Superseded VN draft + duplicated H3R3T1C clip |
| Minus Wasu notes/bullets/TK blocks (`L2814–2818`, `2904–2916`, `3795`) | −277 | Draft instructions & scene-change note |
| Minus inline `[note:]`, `[WHY:]`, `[TK]`, `[choice]`, `*Source:*`, `~~strikes~~`, draft parens | ~−900 | 709w bracket tags + 121w strikethrough + ~70w parens/sources |
| **Total mandatory scaffolding/duplicate cuts** | **~−3,842** | |
| **Net clean existing prose (before new additions)** | **~37,711** | *(~37,350 if `L3234–3272` FAILURE table pipes/IDs excluded)* |

> **CRITICAL FLOOR WARNING (`[inferred]` from exact counts above):** Clean prose sits **only ~2,350–2,700 words above the 35,000-word floor**. A routine 5% Elements-of-Style tightening (~1,850w) plus trimming 500w from Opiconsivia/Keno's would drop the draft to **~35,000 or even ~34,500 words (disqualified!)** unless the needed structural bridges are written.
>
> **Why the needed additions save the floor organically:**
> - Missing Fall-into-the-Mines bridge (`02 → 03`): **+500–700w**
> - Clean canon Aysel arrival in `08. Keno's`: **+250–350w**
> - Rewritten `11. Ice` assault + `Captives by Choice` Vol 1 closing coda: **+800–1,200w**
> - Missing continuity bridges (`03` alley/contract +150w; `05` Tank leg mod + loan setup +250w; `05. Ottenok` corpophage camera beat +100w; `07. PLUTO` Ott gloss +50w) + natural expansion when converting `P:`/`C:` script tags into prose dialogue beats (+500–800w): **+1,050–1,350w**
> - **Projected final polished Volume 1 length:** **~38,500–40,500 words** (even after ~1,500–2,000w of crisp line-edit trimming) — comfortably above 35k, zero bloat!
> - *(Per `audit.md`, the stretch question "what would this look like at half the size?" is structurally non-viable here because halving ~38k drops to ~19k, failing the 35k J-Novel Club floor; the right discipline is deleting all ~3.8k of dead scaffolding and spending new words strictly on load-bearing bridges and the closing coda.)*

---

### 1.4 Proposed Final Chapter Structure & Breaks (~3k–5k words, ending on hooks)

Consolidate the current 26 uneven sub-headers (358w–4,276w) into **Prologue + 10 Chapters + 2 Formally Labeled Interludes** (using Interludes strictly for POV shifts):

| # | Proposed Chapter Title | Source Sections (`vol1_working.md`) | Est. Clean Words | Ending Hook |
|---|---|---|---:|---|
| **Prologue** | **The Battle of Chaac Patera** | Part I `00` (`L10–255`) | ~2,000 | Glitched visor on a human shin: *"Wait, that's not right. You're not…"* |
| **Ch. 1** | **The Rules of the War Idols** | Part I `01` + `02` + `03` (`L256–751`, +150w bridges) | ~4,650 | *"Stay alive and crush the competition. Those are the rules of the War Idols."* |
| **Ch. 2** | **Big Chip and the Red Button** | Part II `01` + `02` + `03` + `04` + `05` (`L754–1093`, −tidbits, +250w leg/loan montage) | ~3,500 | `NOW EXITING. MINISTRY AUTHORIZED ZONE.` Chip squeezes into the pirate radio rig. |
| **Interlude I** | **Finding a Connection (Watcher Station 6)** | Part II `06` (`L1186–1281`) — **moved immediately after Ch. 2** | ~1,400 | *"Thank you, I'm your biggest fan now."* |
| **Ch. 3** | **Opiconsivia** | **Folded `Faith on Io` broadcast opener** (`L1094–1185`) + Part II `07` + `07B` (`L1282–1591`, −dup para, −450w liturgy/anatomy trim) | ~5,200 *(or ~4,300 if Faith on Io stays separate)* | Juno roars `"HELL NO!"` under Aysel's fireworks, setting up the afterparty collision. |
| **Ch. 4** | **After the Festival** | Part II `08` + `09` (`L1592–2043`, −Old Corporate Aysel, −prose lament, +300w clean Aysel entrance) | ~4,500 | Debtobot winks (`"Next time, get someone to read the fine print."`) / Chip: *"Looks like we made a new fan!"* |
| **Ch. 5** | **The Rescue and the Fall** | Part III `01` + **folded `H3R3T1C` stream** (`L2050–2070` inserted at `L2192`) + `02` + **written Fall bridge** (`L2072–2381`, −OLD blocks) | ~3,100–3,400 | Surrounded under fire on the sand → crust gives way, plunging P and Kathay into the dark (holster lost). |
| **Ch. 6** | **The Warrens of Uz** | Part III `03` + `04` (`L2382–2665`) | ~2,850 | Bulletproof iris door slams shut as the catwalk drops the military-insignia ferals into Hades. |
| **Ch. 7** | **The Faceless Man and the Spring** | Part III `05` + `06` + `06b` (`L2666–3003`, −notes/bullets, +100w camera beat) | ~3,400 | P points to the corpophage route toward PLUTO: *"I think we found our ticket in…"* / Chip: *"No no no no no!"* |
| **Ch. 8** | **PLUTO and Myrmidon** | Part III `07` + `07b` + `08` + `08b` (`L3004–3318`, −tidbits) | ~3,050 | P sees himself in the vat, door opens behind them: *"Sometimes I dream about that room. Or am I in that room dreaming about me?"* |
| **Ch. 9** | **The Prank and the Separation** | Part III `09` + `09b` (incl. Esagila coda) + `10` (`L3319–3672`, −tidbits) | ~3,100 | Blast grate drops; Kathay catches Ott's drive, tosses Chip his phone, and vanishes back into the smoke. |
| **Interlude II** | **H3R3T1C (Tunnel Rat)** | Part III `10b. Kathay` (`L3673–3740`) — **framed as Interlude II** | ~1,230 | Kathay clutches Ott's drive after his first kill: *"I'm going to keep pushing. Until someone pushes me off."* |
| **Ch. 10** | **Icefall** | Part III `11. Ice` (`L3741–3809`, rewritten per `[tk]`) + **closing `Captives by Choice` coda** (+800–1,000w) | ~2,200–2,400 | Langley lowers her visor (`"Hope is that thing with wings"`), answers why she's here, demands the truth on Watcher 6; P & Chip face Vol 2 broke, debt-free, and unbroken. |
| **TOTAL** | **Prologue + 10 Ch. + 2 Interludes** | | **~39,000–40,500** | *(~37.5k–39k even after 1.5k line-edit tightening)* |

---

### 1.5 Interlude Placement Evaluation (`Faith on Io` & `H3R3T1C`)

1. **`Interlude — Faith on Io` (`L1094–1185`, 986 words) — MOVE & PATCH TIMELINE (do not cut):** `[seen]`
   - **Why it cannot stay at `L1094`:**
     1. It physically severs `05` (`L1090`: `NOW EXITING. MINISTRY AUTHORIZED ZONE.`) from `06` (`L1190`: `"The above words flashed off the screen into Chip's tired eyes..."`).
     2. It creates a direct continuity clash with `04. Tank's Garage` (`L1002–1025`): in `04`, Chip already knows Langley's name, deal, and missing father, yet in `Faith on Io` (`L1164`, `L1184`) Chip addresses her as a total stranger (`"Excuse me! Miss soldier!"` → `"Partners! We're gonna find your poppa!"`).
   - **Why it is worth keeping:** It does crucial triple foreshadowing — introduces Esagila's porcelain mask, onyx-star skin, and `"Order"` creed before Opiconsivia & PLUTO; plants Padre Rey for Vol 2; and plants Langley's Ouranos origin, watch-post father, and `"Hope is that thing with wings"` before `11. Ice`.
   - **Recommended placement (`UPGRADE`):** Move `Faith on Io` **immediately AFTER `06. Watcher 6`** — opening **Chapter 3 (Opiconsivia)** as Chip's pre-festival `"CHIP FEED — ARCHIVE: FAITH ON IO SPECIAL"` broadcast (matching Esagila's `"Opposite Day"` line at `L1110–1112`). Adjust `L1164` so Chip *recognizes* Langley kneeling after Mass (`"Hey—Langley?! Didn't peg our shadow ninja for a churchgoer!"`) and hears the *real* backstory of her father for the first time. Bonus payoff: reading Langley's prayer for her watch-post father **seconds after watching him fight for air outside Watcher Station 6** creates devastating dramatic irony! *(Alternative: move `Faith on Io` before `04. Tank's Garage` as the actual first meeting between Chip and Langley, and cut `"Opposite Day"` from `L1110–1112`.)*

2. **`Interlude — H3R3T1C` (`L2046–2071`, 358 words) — FOLD INTO `Part III 01` AT `L2192`:** `[seen]`
   - At 358 words, it is far too short for a standalone interlude; its text is already duplicated verbatim inside `Part III 01`'s `OLD` block (`L2240–2268`); and its third-person stage directions (`L2052` `"his goggles"`, `L2068` `"He grabs the camera"`) **spoil Kathay's `06b. Soak` gender reveal (`L2932–2936`) 900 lines early**.
   - Folding `L2050–2070` directly into `Part III 01` at `L2192` (right when Chip projects Kathay's stream onto P's windshield, replacing the 754w `OLD` block) lets Phoroneus narrate the clip in his own POV (`she/her` until `06b`), fills the gap before `L2306` (`"HEY! I'm driving here!"`), and adds one beat showing the missile striking half of Kathay's buggy so it aligns with chat (`L2118`) and P reading the landtide striations (`L2312`).
   - Meanwhile, **`10b. Kathay` (`L3673–3740`, 1,228 words)** already executes the Kathay-POV interiority brief from `docs/ln/outline_vol1.md` (`L49–60`) — promoting `10b` to **Interlude II** gives the volume a clean, symmetrical two-interlude structure (`Interlude I: Watcher 6` / `Interlude II: Kathay`).

---

## 2. Seams, Bridges & Continuity Clashes

### 2.1 Jarring Jumps, Missing Bridges & Duplicated Beats (All `[seen]`)

| Location | Issue | Evidence & Fix |
|---|---|---|
| **Prologue `L64–66` → `L194`** | **Far-side Jupiter contradiction across `An eye.` / `A leg.` seam** | At `L64–66`, Jupiter sinks completely behind Io's horizon as they drop into Chaac Patera (`"all of him, behind the curve of the moon. For the first time in a year, no one's watching"`, matching `canon/09_places.md` `L258`: Chaac at `157°W` is on the far side, where Jupiter never rises). At `L194`, crawling on the Chaac floor, P says `"The eye is there again. Always watching. The burning gaze of Jupiter."` **Fix:** Make `L194` a cracked-visor delirium/afterimage (or a red warning glare/Argus beacon he hallucinates as Jupiter's Eye) so far-side canon and `L64` both hold. |
| **Part I `01` `L322` & `L418–425`** | **Fake `* * *` & ungrounded night jump** | `L322` breaks mid-scene while P is still lying on the same red pavement (cut `* * *`). `L418–425` jumps from Callisto Street gutter to a different night's bar crawl (`"Can't remember the first two bars"`), then `02` (`L426–442`) opens with an essay summary and *another* `* * *` before `"Next thing I know, I'm nursing an old-fashioned"`. Ground the time jump in one crisp line. |
| **Part I `03` `L734–748`** | **Abrupt jump from alley rescue to contract terms** | Jumps straight from soaked handshake (`L736`) to `"Our contract: I keep her breathing..."` (`L740`). Add 3–6 lines (e.g., drying off at Keno's or a booth) bridging the handshake to the 50/50 + death clause. |
| **Part II `01` `L798–808` vs `02` `L814–825`** | **Duplicated Cycnus van-dump scene** | `INSPIRATION TIDBIT (Neon) — Van Dump` (`L798–808`) was already rewritten into `02. The Car Chat` (`L814–825`). Cut the tidbit. |
| **Part II `04` `L986–1000` → `07` `L1362` / `07B` `L1480`** | **Contradictory tidbit + missing Tank leg-mod & loan setup** | At `L986`, Tank begs to touch P's leg for the *first* time; at `L994` (Neon tidbit), she asks `"Still riding on those shims I tucked into your ankle joint?"` — direct clash. Worse, Langley (`L1002`) and Chip pressing the button (`L1028`) interrupt before Tank ever mods the leg, yet at `L1362` Albrecht finds Tank's mods, at `L1480` P has `"new toes Tank installed"`, and at `L3132` a `"rocket kick"`. **Fix:** Cut the tidbit; add 4–6 lines in the `05` montage (`L1050`) showing P bringing the leg to Tank and Chip tapping a shady "Jubilee" loan to bankroll gear/taxes. |
| **Part II `05` `L1090` → `06` `L1190`** | **Severed sentence link** | `L1090` (`NOW EXITING. MINISTRY AUTHORIZED ZONE.`) is followed 100 lines later by `L1190` (`"The above words flashed off the screen..."`) because `Interlude — Faith on Io` was spliced between them. Moving `Faith on Io` heals it immediately. |
| **Part II `07` `L1284` vs `L1290`** | **Verbatim duplicated paragraph (75 words)** | `"The Watcher 6 tape blows up overnight... a front-row post to watch Chip for me."` appears word-for-word at `L1284` and again inside `L1290`. Delete `L1284` (or keep `L1284` and trim `L1290`). |
| **Part II `08` `L1760–1875` & `L1914–1960`** | **Colliding double Aysel entrances + duplicate Ty Ge lament** | `L1762–1808` (`Old Corporate Aysel`) has Aysel enter Keno's with her guards, order drinks, sign Chip's cleavage, argue with Kathay, and beam her clip; then `L1864` (`A shadow wedges right between us...`) has Aysel arrive **a second time** and repeat `"Competition?"`! Meanwhile Ty Ge gives his lament twice (`L1914` prose, `L1918–1958` verse). **Fix:** Cut `L1762–1814` and `L1914–1916`; play Aysel's interrogation clip on Keno's TV right after `"More to come after the break"` (`L1752`), then write one 250–350w canon arrival for Aysel + her three streetwear Furies leading cleanly into `L1864`. |
| **Part II `09` `L2040` → Part III `01` `L2078`** | **Missing Debtobot → Kathay bridge** | At `L2040` they accept the Showman's PLUTO cube; at `L2078` they are randomly sitting on the frontlines streaming three days of dead air instead of going to the coordinates. **Fix:** Add 2 lines at `L2078`: the cube's Lerna coordinates lie behind locked Ministry sectors with no legal road in, so P is stalling on the perimeter waiting for a break/tip from Ott while Chip hemorrhages viewers. |
| **Part III `01` `L2194–2304` & `L2330`** | **Two `OLD` wartubers blocks (754w) + Beta Rosa seam** | `L2196–2302` drops old Day 5 studio/Langley/Joyous-Meal/United-Planets script + a duplicate of `H3R3T1C` right inside a live chase. Even after deleting it, `L2330` (`"a groundpounder at Beta Rosa said..."`) jars with `L2312–2314` where P just tracked Kathay via live landtide striations. Fold `H3R3T1C` into `L2192` and tweak `L2330` so Beta Rosa confirms the corpser graveyard *inside* the sector P just tracked. |
| **Part III `02` `L2380` → `03` `L2388`** | **Missing Fall-into-the-Mines scene** | `L2380` ends *above ground*, surrounded by bugs, a bullet knocking P's cap off. `L2388` opens *underground* in an ancient mine shaft with busted scrubbers and a missing holster (`L2412`, `L2416`). Write the planned 500–700w collapse/fall scene (`docs/ln/outline_vol1.md` `L47`). |
| **Part III `05` `L2802–2818`** | **Cube carrier contradiction + unwritten camera reveal** | P says `"If only Chip were here, she had that package"` (`L2802`), contradicting `L2078` & `L3349` (P carries the black cube in his coat pocket; locked in `outline_vol1.md` `L70`). Then `L2804` (`"Take a look at my camera feed"`) skips the actual image — Chip trapped inside a corpophage exists only in `NOTES (Wasu)` (`L2816`)! Write 3–5 lines describing the feed on Ott's screen. |
| **Part III `06` `L2904–2916`** | **Unremoved outline bullets** | Five planning bullets sit raw between `06` and `06b. Soak`. Delete. |
| **Part III `07–10` (`L3008–3529`)** | **4 contradicting Neon tidbits + Esagila/elevator timing + empty-hall logic gap** | (1) Cut all 4 tidbits (`L3008–3020`, `L3305–3317`, `L3321–3333`, `L3513–3529`) — they describe a `$100k` debt, coleslaw prank, pre-Prank split, and lost-phone pings that contradict the drafted scenes. (2) At `L3499`, Esagila sobs `"long after... the elevator left"` before starting the 10-minute timer (`L3505`), yet at `L3531–3553` they are *still inside that elevator* when `09:59` triggers — shorten her pause at `L3499` to seconds while the slow deep-shaft elevator ascends. (3) In `07b` (`L3138`), PLUTO's halls are mysteriously empty, then in `10–11` (`L3607`, `L3747`) Cerberus patrols are actively fighting Icer Bandits upstairs — add 1 line at `L3607` connecting the dots (*"That's where the basement patrols went—pulled upstairs for a raid"*). |

---

### 2.2 Canon & Timeline Contradictions (All `[seen]`)

1. **Phoroneus's family timeline on Io:** `01. Recruiter` `L326` says `"The boom times, when dad moved out to the Jovian moons, are long over"`, directly clashing with `00. Prologue` `L216` (`"My dad fought for it, and his dad fought for it, and I'm sure his dad did too"`), `03. Stythe` `L2450` (`"My great-great-granddaddy was here"`), and `04. Uz` `L2580` (`"Grand Pappy strip mined all this"`). Change `L326` to `"when the pioneers first came out"` or `"grandpappy's boom times"`.
2. **Lerna mining timeline (`L2558` `⟦?2⟧`):** P says `"It must have been a hundred years since we mined Lerna"` (`L2558`), clashing 22 lines later with `"Grand Pappy strip mined all this... But dad had no one to sell it to"` (`L2580`) and PLUTO's `"fifty-year-old tech"` (`L3044`) and `outline_vol1.md` `L69` (~13-year market collapse). Lock one number (e.g., `"thirty/forty years"` or `"since grandpappy's day"`).
3. **Debt amounts & currency clashes (`obols` vs `dollars` / `$`, `1M` vs `700k`):**
   - `obols` (`L404, L1600, L1986, L3421, L3703`) clashes with `"$10,000"` (`L788`, also round instead of lumpy per `canon/07_money.md` `L17–21`) and `"one-dollar bill"` (3× in Opiconsivia: `L1378, L1396, L1454`, where `L334` already calls them `"new Albrecht bills"`).
   - `One million obols` (`L1986`, locked in `outline_vol1.md` `L45`, supposed to be wiped completely by the Showman's job per `L2020`, `L2794`, `outline_vol1.md` `L21, L109`) clashes directly with `09. The Prank` `L3371` (`"A debt notification pings cleared on Chip's wrist mount. Still 700k to go."`). Either zero the Showman's 1M completely, or — if the Showman only cleared 300k as a fine-print sting — make P and Chip *react* to getting screwed!
4. **Watcher 6 / Langley's Father contradictions:**
   - `L1254` says `"days with his dad and brothers on Mars"` — clashes with Langley's Ouranos origin (`L1168, L1728, L3805`; `canon/08_cast.md` `L19`; `outline_vol1.md` `L36`). Change `Mars` → `Ouranos`.
   - `L1208` / `L1254` never give him a Vigla tower-and-spectacles patch or a single memory of his daughter (`canon/08_cast.md` `L29`, `canon/15_military.md` `L108`, `outline_vol1.md` `L36–37`).
   - **Broadcast paradox (`L1258–1280` vs `L1754`):** Chip's stream dies at `Connection Lost` (`L1258–1262`), and the astronaut only thinks/says `"Thank you, I'm your biggest fan now"` (`L1280`) inside Bay 17 *after* disconnect — yet Io Colony News (`L1754`) broadcasts that exact quote as `"a short clip from her coverage"`! Either (a) make it a chilling **Ministry propaganda dub/fabrication** that Chip notices (*"Wait—he never said that!"*), (b) add 1 line at `L1278` showing his suit's open emergency audio carrier still broadcasting after video died, or (c) have Io Colony News play a real pre-disconnect clip (`"I got the job after my wife died..."`).
   - **Crash-site canon drift:** Both `L1748` and `L2516` consistently place Watcher 6's wreckage over **Uz in Lerna Regio**, whereas `docs/canon/09_places.md` `L28, L244` places it over **Loki Patera**. Manuscript is internally consistent; update `canon/09_places.md` (or decide if Loki wins).
5. **Unit names & military nomenclature (`canon/15_military.md`):**
   - `NEMEAN COMPANY` (`L948`), `Cretan company⟦?3⟧` (`L2634`), `Cerberus company` (`L3781`) → all should be **Cohort** (`canon/15_military.md` `L88, L94, L99`). (Note: `Cycnus Company` at `L348` is canon-legal as an old Latin-era constellation name per `canon/15_military.md` `L101`.)
   - Typos: `Dekaros` (`L820` → `Dekarchos`), `KMN-4` (`L988` → `KNM-4`), `Lernean` (`L2634` → `Lernaean`), `Cynus` (`L2634` → `Cycnus`).
   - Recruiter's `"Sarge"` (`L282, L286, L306`) & `"VA benefits"` (`L286`): flagged open in `canon/15_military.md` `L129`.
   - **Cerberus 3 heads vs 5 heads (`L2634` vs `L3687`/`L3783`):** Old Uz miner cap has `"three dog heads"` (`L2634`), modern Cerberean soldiers wear `"five sulfur dog heads"` (`L3687, L3783`). This *is* intentional canon (`canon/06_the_three.md` `L12`: *"like the reform's extra heads on the Cerberean seal"*), **but nothing on the page tells the reader**, so cold readers will read it as a bug. Add one 10-word aside in `11. Ice` (e.g., *"Three heads in the old pits; Albrecht's reform bolted on two more."*).
6. **Vehicle naming (`canon/10_props.md` `L40–59, L93–98` & `canon/15_military.md` `L59`):** `Stagetank` (`L2184`) breaks the "nobody on Io says *tank* for a vehicle" rule; `[vehicle name]` (`L2370`) is an unfilled placeholder. Use `Arion` (or `Isabella` in P's narration).
7. **Langley's Dickinson quote leaked into Phoroneus (`L1050`):** Phoroneus thinks `"Is this what hope feels like? That thing with wings?"` at `L1050`, 118 lines *before* Langley introduces her father's idiosyncratic Emily Dickinson misquote (`L1168`, `L3807`). Cut `"That thing with wings?"` from `L1050` so the motif stays uniquely Langley's.
8. **Esagila's son vs husband (`L1606` vs `L3499`):** Keno says Esagila is ruling Euterpe `"until her son comes of age as regent"` (`L1606`), while `L3499` shows her sobbing over two vats — a young man with the Euterpe gorget imprint and herself (and `outline_vol1.md` `L83–86` says she lost her husband and family, with her husband in the hall of faces). Clarify whether the "son coming of age" is a living child offstage or a Ministry cover story for a dead/vatted heir.
9. **Ty Ge cake eye count (`L1454` vs `L1462`):** Spits out `"A stormy eye"` (singular) at `L1454`, then Albrecht pops `"the red eyes"` (plural) into his sockets at `L1462`. Make both plural (or note Albrecht brings the matching second eye from his kit).
10. **Register leaks & typos (`[seen]`):**
    - `Alley` `L668–670`: 2 craters in baldie + 1 in Cassini punk = 2 corpses, then `"Three more meteors for Io"` (clarify `"Three fresh craters"` or 3rd dead man).
    - `Car Chat` `L814`: `"Forty, fifty clicks out"` (kilometers!) → `paces`/`meters`. `Stythe` `L2432`: `"few klicks out"` inside a mine tunnel → `meters`/`feet`.
    - Swapped speakers: `L976–978` (`P:`/`C:` swapped on `"So you DO have romance"`), `L1806` (`K:` → `A:` on `"COPYING HUH!?"`), `L2188` (`O:` → `P:` on `"Do you know how big Io is lady"`).
    - `alien`/`aliens`: `L1232` (Chip — swap to `Sectoid`/`bug`), `L1272` (astronaut — `Bugs?`), `L1648` (Kathay — `bugs` so Langley's `L1650` distinction between Io bugs and frontier aliens pops cleanly per `canon/08_cast.md` `L18–19`!), and `L1814` outdated `[WHY:]` note claiming `"Sectoid" is XCOM's word` (contradicts `style_guide.md` §3 and `L1144`).
    - Minor mechanical typos: `minds` (`L882` → `mines`), `SOE` (`L832` → `SEO`), `And… we're free.` doubled (`L1036`), `Opiconserva` (`L1112` → `Opiconsivia`), `sapphires sapphires` (`L1190`), `H3r3ti1c` (`L2102`), `landslide` (`L2446` → `landtide`), `Hyperborrean` (`L2736`), `House Ops` vs `Opis` (`L2736–2738`), `tetters` (`L3461` → `teeters`), `signed hole` (`L3477` → `singed`).

---

## 3. Character Arcs & POV / Voice Discipline

### 3.1 Seven-Character Arc Audit

| Character | What Works `[seen]` | Where Motivation / Arc Feels Thin, Unearned, or Contradictory `[seen]` |
|---|---|---|
| **Phoroneus** | Razor-sharp Part I voice; "sharp under fire, fragile in the quiet" (`canon/04_narrator.md`) lands brilliantly in PLUTO (`L3138–3303`); phantom pain progression (`L288` → `L406` → `L1348`/`L1374` → `L3287`/`L3301`) is top-tier. | (1) Recruiter's soft refusal (`L306`) dulls P's desperation heading into Chip's contract (`L736`). (2) Passive camera/tripod for ~8,000 words across `07–08` (except the great `L1378` bill beat) — needs 1–2 active beats in `08. Keno's`. (3) Completely silent at the end of `11. Ice` (`L3790–3809`). |
| **Chip** | Alive on every page; `07B. Concert` (`D4rK-P4LaD1N`, `L1492–1526`) and stepping up in `08. Myrmidon` (`L3273–3285`) give her real heart under the clout act. | (1) Debt/loan arrives off-screen without setup before `09. Debtobot` (`L1974`). (2) Zero reaction to `"Still 700k to go"` (`L3371`). (3) Loses all agency and voice in `11. Ice` (`L3797–3809`), ending Vol 1 stripped and mute. |
| **Kathay** | Best complete supporting arc in Vol 1: loud rival (`08`) → rescued (`02`) → vulnerable ally (`03–04`) → Ott interview (`05`) → reveal & competence (`06b–08`) → ideological clash (`09b–10`) → self-sacrifice & baptism by fire (`10`–`10b`). | (1) Tech/hacking competence isn't seeded before `06b` (Wasu's own note at `L2956`) — add 1–2 quick terminal/sensor beats in `03–04`. (2) `10b`'s opening 4 paragraphs (`L3675–3683`) run abstract before the ambush; tighten ~25%. (3) `"tantalum-lined boots"` (`L3727`) appear unseeded. |
| **Langley** | Memorable quirks (1,807 kills on blurring fingers, Harpe rifle, fierce gentleness). | **Most broken Vol 1 arc:** (1) Chronology clash between `04` and `Faith on Io`. (2) Three jarring voice registers — stammering/puppy-like (`04`, `08`), fluent 230-word philosopher (`Faith on Io` `L1168–1176`), cold masked bandit (`11. Ice` `L3803–3807`). (3) Vanishes for 1,890 lines after `L1758` and turns bandit off-screen with zero explanation. |
| **Aysel** | Electric stage charisma (`07`, `07B`); her interrogation stream (`L1816–1852`, real terror flipping to fury and back to idol polish) is gripping. | Undercut by the two-draft collision in `08. Keno's` (`L1762–1875`), mixing snobby corporate chibi-avatar Aysel with raw ex-child-soldier Aysel. Deleting `L1762–1814` fixes her completely. |
| **Albrecht** | **10/10 Vol 1 introduction** (`07. Opiconsivia`): dull-charts speech → kneeling in dust to fix P's leg → crown-folded bill → cake eye → weeping at Ty Ge's slap. Unsettling, humane, unmistakably dangerous. | Only tiny check: verify the Clio advisor's mangled `"Pareto Principle: 80% is zero to one"` (`L1388`) is intentionally bogus (P calling `"bunk!"` at `L1390` suggests yes!). |
| **Ty Ge** | Unforgettable three-beat arc (`01` → `07` → `08`); tearing out Albrecht's fresh eyes (`L1962`) is one of the best images in the book. | Clean once the prose duplicate (`L1914`) is cut and cake-eye singular/plural (`L1454`/`L1462`) is synced. Note his cross-draw lamp-flared pistol (`L332`) is a series plant not yet paid off in Vol 1. |

### 3.2 POV Discipline, Head-Hopping & Voice/Tone Slips (All `[seen]`)

1. **Unannounced POV shifts & head-hopping:**
   - **`06. Watcher 6` (`L1186–1281`):** Jumps from 1st-person P (`05`) → 3rd-person Chip (`L1190`) → astronaut's head (`L1204, L1220`) → back into Chip's head (`L1246`: `"The insult doesn't faze Chip at all; in fact, she is loving the drama"`) → astronaut (`L1252–1268`) → **mid-paragraph 3rd-to-1st person ping-pong at `L1270–1279`** (`"After my wife died... I couldn't give less of a damn... his heart... He squeezes... I don't care... I will find her!"`). **Fix:** Anchor inside the astronaut's 3rd-person limited once the feed connects (show Chip's delight via her grin on screen), and italicize his final `"I"` thoughts cleanly without mixing `"his heart / He squeezes"` inside the same sentence.
   - **`09b. Esagila` coda (`L3497–3510`):** Switches from 1st-person P to 3rd-person Esagila after the trio exits. **Keep it** (it's awesome), but end the chapter or add a clear titled coda break (`### Coda — The Logothete` or clear visual divider at chapter's end) so the camera handoff reads as intentional cinema rather than accidental head-hopping.
   - **`10b. Kathay` (`L3673–3740`):** Abruptly swaps 1st-person `"I"` from P to Kathay. Frame formally as **Interlude II — H3R3T1C (Tunnel Rat)**.
   - **Micro POV leaks inside P's chapters:** `03` `L642` (`"Instead, she sees before her"` → P is behind her; use `"all that answers her"`); `07B` `L1508` (`"I feel her heart sink"` → externalize); `07B` `L1522–1526` (anchor P standing right at the gold rope two feet away so he can hear Chip's off-mic whisper in a roaring crowd); `Part III 01` `L2156–2186` (anchor P eavesdropping via cab monitor/earbud *before* `L2190` instead of narrating Ott's face and Chip's whispered parentheticals telepathically).
2. **Essay-voice & register slips in Phoroneus's narration (`style_guide.md` §2, §9):**
   - **`07. Opiconsivia` `L1396` (Worst voice slip in the manuscript):** `"Her latissimus dorsi visibly wraps around her rotator cuff muscles, and her sartorius clearly delineates her adductors from the heads of her quadriceps under her thigh-high hosiery."` Reads like a clinical anatomy textbook/fetish slip pasted into a hardboiled grunt's head, followed by an encyclopedia dump on House Polyhymnia/Euterpe. Replace with 1 dry sergeant line (*"built like a heavy under the silk—the kind of shoulders that didn't come from pushing papers"*) and trim the exposition ~50%.
   - **`01. Recruiter` `L328`:** `"sycophants, freeters, and burnouts"` (essay voice; already flagged).
   - **`07. Opiconsivia` `L1338–1342`:** `"Why do we go to war? ... old Earth habits die hard for Homo Purgatorio."` (Authorial essay; cut or compress to 2 blunt grunt lines.)
   - **`07. Opiconsivia` `L1390`:** `"Amphigory!"` (`choice?` — fits Don Quixote reach if intentional, but obscure enough to bump readers; `"Sophistry!"` or keep on gut).
   - **`Part III 07` `L3076`:** `"The shadows of lives unlived ever wait to drag us into the same dead places where they reside, along with nostalgia and shattered mirrors."` (Sudden purple essay burst inside a cramped coffin; cut or flatten.)
3. **Abrupt tone shifts & script-tag residue:**
   - **Double sexual-assault ending (`10b` `L3685–3738` → `11. Ice` `L3795–3802`):** Third sexual assault in Vol 1 (`03. Alley`, `10b. Kathay`, `11. Ice`) and two back-to-back in the final 120 lines. Executing Wasu's `[tk]` at `L3795` (battlefield-revenge torture / eye-slashing echoing `"An eye."`) eliminates the repetition and makes *both* `10b` and `11` hit harder.
   - **`06–06b` Hot-spring comedy (`L2884–2975`):** Slight anime-trope spike (`"PERVERT! GET OUT!"`); trim ~15–20% of the shouting so it sits smoothly in the noir register.
   - **Script-format residue:** Most dialogue from `01` through `11` still uses VN speaker tags (`P:`, `C:`, `K:`, `E:`, etc.), with **15+ lines where multiple speakers are jammed onto one unbroken line** (`L820, L824, L988, L1024, L1348, L1406, L1418, L1454, L1616, L1618, L1722, L1740, L1970, L1986, L3439, L3459, L3477`). Separating those first will prevent speaker mis-tags during prose conversion.

---

## 4. Worldbuilding & Term Density

### 4.1 Cold-Reader Friction Points (Especially Part I & Early Part II)

The `"Category, Not Encyclopedia"` rule (`story-craft.md` Rule 5; `glossary_vol1.md` `L4`) works well when applied (`realgar-red dust`, `Vigla listening post`), but **7 load-bearing terms currently hit a cold reader without enough category context** `[seen]`:

1. **`cheirosiphon` (`L40`, `L88`, `L870`):** Introduced at `L40` (`"mohawk flattened against the cheirosiphon's frame"`) with no clue whether it's a gun, mech, plane, or hover-tank until `L70` (`"hover jets and belly shields"`). Add 3 words at `L40` (`"our hover-tank's"` / `"the armoured rig's"` or `"the cheirosiphon's turret frame"`).
2. **`Mandator` (`L36`) & `Siphonarios` (`L38`) & `polybolos` (`L44`):** Four unglossed Greek/Byzantine military terms land inside 12 lines on Page 2 (`L32–44`). Let `L38` use Kallinikos's name (`"Gunner! Kali, how's the Thunder?"` — echoing Wasu's own note!) and give `polybolos` 2 words (`"bandit repeating-gun"` or `"harpoon-crank"`).
3. **`vog` (`L74`, `L78`):** Not explicitly glossed as Io's volcanic smog until **`L2326`** (`"(io volcanic fog)"`) — 2,250 lines late! Slip `"volcanic vog"` at `L74` and cut the parenthetical at `L2326`.
4. **`gazestruck` (`L332`):** First mentioned on Page 6 (`"a gazestruck old man who shares the gutter"`), never connected to Jupiter's Eye until `L2754`! Add 4 words at `L332` (`"a gazestruck old man—stared into Jupiter's Eye too long"`).
5. **`Ottenok` (`L784`, `L826`):** Still unglossed on first appearance (exact beta-reader trip from `glossary_vol1.md` `L24`). Add 4 words at `L826` (`"ixnay on the Ottenokay—the broker who sells us drop tips"`).
6. **`Logothete` / Opiconsivia jargon wall (`L1330–1418`):** `L1330` drops 4 unglossed Greek classes (`Dynatoi, Demotai, Stratiotai — and Atimoi!`), `L1344` drops 5 festival drinks/substances including the pharmacological contradiction `"CNS stimulant and barbiturate: Satyrion"`, and `L1396` stacks 9 Byzantine/anatomical terms in one paragraph. Trim `L1396` by ~50% (matching `glossary_vol1.md` `L25`).
7. **`PLUTO` (`L2778–2790`):** P explicitly asks `"PLUTO? What in the world is that place?"` (`L2790`) — and **Ottenok never answers**, leaving beta readers confused about what PLUTO is (`glossary_vol1.md` `L26`) until `L3040`. Give Ott 2 lines after `L2790` establishing it as an old Ministry black-site under Lerna tied to the corpsers and matching the Showman's cube coordinates.

### 4.2 Audit Against `docs/ln/glossary_vol1.md`

**Existing glossary rows — live status check `[seen]`:**
- **`bugs / bots` (`glossary` L11):** Fixed in `vol1_working.md` (`L240` already says `bug's`). Mark Done.
- **`the Horned` (`glossary` L12 — Pending):** **Appears ZERO times in Volume 1!** The only match for `Horned` in all 3,809 lines is `L1324` (`"ramhorned beret"`). Either drop from Vol 1 glossary or intentionally seed it in a civilian's mouth (e.g., recruiter or Keno's crowd) per `style_guide.md` §3.
- **`Sectoid` (`glossary` L13 — Pending):** Live appearances at `L772` (Chip) and `L1144` (Chip, inline fix); `L1814` still holds an outdated `[WHY:]` comment calling it "XCOM's word" — remove that note.
- **`Nemean Cohort` (`glossary` L14):** Fixed at `L312`, still broken (`NEMEAN COMPANY`) at `L948`.
- **`turbo / tithe` (`glossary` L21):** Partially fixed (`L492` has garbled `⟦turbos tithes⟧`; `L506, L632, L1506` use `tithes`/`turbo-tithes`), but `"donations"` / `"donate"` remains un-swapped at `L956, L1016, L1020, L1850, L2100`.
- **`Ottenok` (`L24`), `Logothete` (`L25`), `PLUTO` (`L26`):** All three beta-reader flags remain **unfixed** in `vol1_working.md`.
- **`MYRMIDON` (`L27`):** First appears at `L2788` (`05. Ottenok`), clear in context at `L3228–3303`.

**Missing load-bearing Vol 1 terms to add to `docs/ln/glossary_vol1.md` `[seen]`:**
`cheirosiphon / Cheiro` (`L40, L88`) · `Pipers / vog` (`L64, L74`) · `Vigla / Watcher Station 6 / Argus Panoptes` (`L26, L50`) · `Varangian` (`L40`) · `Mandator / Siphonarios / Kentarchos / Triarii / Hastati` (`L36, L38, L3763–3769`) · `gazestruck` (`L332`) · `Founding Families (Clio, Melpomene, Urania, Terpsichore, Polyhymnia, Euterpe) & House Ops/Opis` (`L266, L1062, L1108, L2736`) · `Cerberean / Cycnus / Lernaean / Cretan / Hesperian Cohorts & Charon Transit` (`L348, L2634, L3056, L3761`) · `Opiconsivia / Brumalia / the Surge / the Lean / Icefall` (`L1054, L1338, L1418`) · `Satyrion / Vasilopita` (`L1336, L1346`) · `Chimeranet / H3R3T1C / Kathars` (`L1654, L2048`) · `corpser / corpophage / psychopomp` (`L2326, L2966`) · `Stythe / Hydras of Lerna (tube worms)` (`L2434, L2612`) · `Juno / Boösaule Montes / Tholos Dome / Argos / Uz / Lerna Regio / Ouranos` (`L382, L430, L1168, L1286, L2450, L2516`) · `the Showman / Debtobot / Jubilee` (`L1980, L2004, L2008`) · `Icer Bandits / polyboloi` (`L44, L1738, L3755`) · `Arion / KNM-4 / HPR TXN-8 ("Harpe") / SAR-17` (`L988, L1036, L1710, L1722`) · `Nu-net` (orphan term at `L828` — retire to `the Feed`).

---

## 5. Consolidated Open-Locks & `[TK]` / `⟦?N⟧` / Tidbit Triage Table

Every unresolved mark, tidbit, `OLD` block, placeholder, and canon lock in `vol1_working.md`, ordered sequentially by line number (`[seen]` throughout):

| Line(s) | Item / Mark | Brief Summary | Recommended Action | Tag |
|---|---|---|---|---|
| `L1–6` | Export header | Working-draft metadata block | Strip on manuscript export | **FIX** |
| `L38` | `[maybe put name for 1st readers]! [How’s the]` | Draft bracket notes on `Siphonarios` | Rewrite cleanly (`"Kali! How's the Thunder?"`) | **FIX** |
| `L62, L74, L98` | `(or Eyes locked forward?)`, `(an alt...)`, `(Or the Concerto...)` | Three inline author alts in Prologue | Pick one phrasing each and remove parentheticals | **WASU CHOICE** |
| `L64–66` vs `L194` | Far-side Jupiter contradiction | Jupiter sets at `L64`, then glares down at `L194` | Make `L194` a cracked-visor afterimage/delirium | **FIX** |
| `L162, L164, L166` | `(13:20)`, `(14:00)`, `(15:00)`, `(17:55)` | Ravel concerto YouTube timestamps | Delete all 4 timestamps | **FIX** |
| `L282, L286, L306` | `"Sarge"` + soft refusal `[note:]` | Recruiter's rejection too polite; old rank slang | Make refusal unmistakable (`"permanently non-deployable"`); decide `"Sarge"` vs `"Dekarchos"` | **FIX** / **WASU CHOICE** |
| `L312` | `Nemean ⟦Cohort⟧` + unit-anchor `[note:]` | Inline fix + note to anchor key faction names | Accept `Cohort`, drop `[note:]`, add 3-word unit anchor | **FIX** |
| `L322` | Leftover VN `* * *` `[note:]` | P is still on the same red pavement | Cut break & `[note:]` | **FIX** |
| `L326` | `"when dad moved out to the Jovian moons"` | Clashes with `L216, L2450, L2580` (4–5 gens on Io) | Reword to pioneers / grandpappy's boom times | **FIX** |
| `L328` | `"sycophants, freeters, and burnouts"` `[note:]` | Essay voice in P's narration | Rewrite in grunt terms & cut `[note:]` | **UPGRADE** |
| `L420–422` | Two grounding `[note:]` tags | Ungrounded jump from Callisto St. to bar-crawl night | Add 1-line time/place anchor & cut `[note:]` | **FIX** |
| `L442, L452` | Inline bar-pan rewrite + `[note:]` | Explains why Chip picks P (Nemean cloak) | Accept `⟦...⟧` addition; cut `~~...~~` & `[note:]` | **UPGRADE** |
| `L486` | `⟦sapphire eyes, turning them ruby⟧` | Resolves Chip's eye color canon lock (`outline_vol1` L176) | Accept & lock (sapphire shifting ruby under red light) | **WASU CHOICE** |
| `L492, L506, L632` | `⟦turbos tithes⟧`, `⟦tithes⟧` | Garbled double word at `L492`; swap `"donations"` | Pick `"tithes"` or `"turbo-tithes"` at `L492`; sweep `L956/1016/1020/1850/2100` | **FIX** |
| `L542–544` | `I order a [choice] for myself.` + 8-drink list | Leftover VN player choice | Lock **Old-Fashioned** (`style_guide.md` §8: rocks glass vs her martini cone) | **WASU CHOICE** |
| `L626–646` | `[TK]` alley bit + `[note:]` resistance + `[WHY:]` adds | Needs 2 lines of Chip's bit/resistance & grounding | Accept `⟦...⟧`/`*` lines, write 2–3 lines of Chip's bit + mouthing off | **UPGRADE** |
| `L668–670` | `"Three more meteors for Io"` | 3 shots, 2 corpses described | Clarify `"Three fresh craters"` or 3rd dead man | **FIX** |
| `L738` | Contract transition `[note:]` | Abrupt jump from soaked alley to contract | Add 3–6 lines (Keno's booth or drying off) before `"Our contract:"` | **UPGRADE** |
| `L756, 812, 862, 918, 1188, 1764, 2074, 2384, 2686` | `*Source: ...*` lines (9 total) | Google Doc provenance headers | Strip all 9 `*Source:*` lines | **FIX** |
| `L788` | `"$10,000 'k*ll the taxman'"` | Clashes with `obols` currency & lumpy-bill rule (§7) | Convert to lumpy obol figure (e.g. `11,400 obols`) | **FIX** |
| `L798–808` | `=== INSPIRATION TIDBIT (Neon) — Van Dump ===` | Duplicated/rewritten into `02. Car Chat` (`L814–825`) | Cut entire tidbit | **FIX** |
| `L814, L820, L822, L828, L832, L882` | `40–50 clicks`, `Dekaros`, `[I hear on the wind.]`, `Nu-net`, `SOE`, `minds` | Distance/spelling/orphan-term errors & bracketed beat | Fix to `paces/meters`, `Dekarchos`, prose beat, `the Feed`, `SEO`, `mines` | **FIX** |
| `L948, L958, L976–978, L988` | `NEMEAN COMPANY`, `(small text)`, swapped `P:`/`C:`, `KMN-4` | Canon unit error, formatting note, tag swap, model typo | Fix to `NEMEAN COHORT`, remove paren, swap `P:`/`C:`, `KNM-4` | **FIX** |
| `L990–1000` | `=== INSPIRATION TIDBIT (Neon) — Tank's Leg Mods ===` | Contradicts `L986` (Tank hasn't modded leg yet!) | Cut tidbit; move 4–6 lines of leg-mod + loan setup into `05` montage (`L1050`) | **FIX** |
| `L1020` | `"lost in the invasion"` | Canon lock (`outline_vol1` L32): `"cut off since the invasion"` | Change wording to `"cut off since the invasion"` | **FIX** |
| `L1036, L1050` | Doubled `"And… we're free."` + `"That thing with wings?"` | Duplicate sentence + Langley quote leaked into P's head | Delete duplicate sentence & cut `"That thing with wings?"` from `L1050` | **FIX** |
| `L1094–1185` | `Interlude — Faith on Io` + `L1100` `4050.[TK]` + `L1112` `Opiconserva` + `L1164` stranger greeting | Severs `05→06` (`L1090→L1190`); contradicts `04` Langley debut | Move after `06. Watcher 6` (open Opiconsivia), set date, fix `Opiconsivia`, have Chip recognize Langley | **FIX** |
| `L1106, 1112, 1114, 1144` | Inline `⟦...⟧` / `~~alien~~` canon marks | Esagila porcelain mask/onyx skin/Order + `Sectoid` | Accept all inline fixes; strip `[WHY:]` | **FIX** |
| `L1190, L1208, L1232, L1254, L1270–1280` | `06. Watcher 6`: `sapphires sapphires`, `Mars`, missing Vigla/daughter, `alien`, head-hop, post-`Connection Lost` quote vs `L1754` | Continuity, canon, POV, and broadcast paradox | Fix typo; `Mars→Ouranos`; add Vigla patch + 1 daughter shard; clean 3rd→1st shift; decide propaganda dub vs open audio carrier for `L1754` | **FIX** / **WASU CHOICE** |
| `L1284` vs `L1290` | Verbatim 75-word duplicate paragraph | Opening paragraph pasted twice | Delete duplicate at `L1284` (or `L1290`) | **FIX** |
| `L1292–1308, L1398–1454, L1556–1558` | Inline `Bacchae` & Babylonian marks + `[WHY:]` tags | Auloi, gender-swap masks, thyrsus, crowd verse, lyre | Review & accept/drop per Wasu's taste; trim ~400–500w of Opiconsivia liturgy drag | **WASU CHOICE** / **UPGRADE** |
| `L1342, L1344, L1346` | `Homo Purgatorio`, `Satyrion` barbiturate, `(same color as the mountain)` | Essay voice, pharmacology open lock, draft paren | Trim essay, drop paren, confirm whether `Satyrion` speedball is deliberate (`stimulant and sedative` or cut `barbiturate`) | **FIX** / **WASU CHOICE** |
| `L1378, L1396, L1454` | `"one-dollar bill"` (3×) + single vs plural cake eye (`L1454`/`L1462`) | Currency clash with obols/Albrecht bills; 1 eye → 2 eyes | Swap to `"one-obol note"` / `"Albrecht bill"`; sync singular/plural eye | **FIX** |
| `L1390` | `P: "Amphigory!"` | Obscure word vs Don Quixote voice | Keep if loved or swap to `"Sophistry!"` | **WASU CHOICE** |
| `L1396` | Anatomy-textbook Esagila + dense jargon + `~~onyx~~ ⟦white porcelain⟧` | Breaks P's voice; beta-reader jargon flag | Accept `white porcelain`; cut Latin muscle anatomy & ~50% lore dump | **FIX** |
| `L1516, L1528, L1568` | `(this short segment enough?)`, `(the marker...)`, `[Aysel's song...]` | Draft parentheticals & bracket label | Keep short song snippet (lands great!), delete all 3 draft notes | **FIX** |
| `L1602, L1606` | `~~obsidian~~ ⟦porcelain⟧` + Esagila's `"son comes of age"` | Mask fix + possible clash with `L3499` vat husband | Accept `porcelain`; confirm if living son exists or is cover story | **FIX** / **WASU CHOICE** |
| `L1648–1650` | `K: "327 aliens!?"` / `L: "With all aliens..."` | Register slip on Io bugs vs frontier aliens | Change `L1648` to `bugs` so Langley's frontier-alien total lands per canon §8 | **FIX** |
| `L1728` | `(I cant afford anything else…)` | Draft whisper/aside paren | Convert to spoken mutter or cut | **FIX** |
| `L1748` vs `canon/09_places.md` | Watcher 6 falling over `Uz, in Lerna Regio` vs `Loki Patera` | Manuscript (`L1748, L2516`) vs `canon/09_places.md` (`L28, L244`) | Confirm **Uz/Lerna** wins (ties to `03–04`) and update `canon/09_places.md` | **WASU CHOICE** |
| `L1762–1814` | `Old Corporate Aysel` draft + `T/M/At vs F/F2/F3` + `L1768` Furies add + `L1806` `K:` mis-tag + `L1814` `Sectoid` note | Collides with `L1816–1875`; doubles Aysel's arrival | Cut `L1762–1814` (salvage `L1768` 3-Furies streetwear visual + Four Jewels order if desired); write one clean 250–350w arrival | **FIX** |
| `L1870` | `(instead of a tick? Referring to chip's authorization)` | Inline author query | Keep `"no eye"` (or `"no tick"`) and remove parenthetical | **FIX** |
| `L1912` | `~~bacchae~~ ⟦bacchanal.⟧` | Corrects confusion with Aysel's Bacchae guards | Accept `bacchanal.` & strip `[WHY:]` | **FIX** |
| `L1914` vs `L1918–1958` | Duplicated Ty Ge lament (prose vs verse) | Both drafts present separated by `===` / `====` | Cut prose (`L1914–1916`); keep verse (`L1918–1958`, sets up eye-rip!) | **FIX** |
| `L1986, L1992, L1996, L2034` | `One million obols (< is this a good amount?...)` + inline fixes + `(should I keep...)` | Debt locked at 1M in `outline_vol1` L45; draft parens & fixes | Lock **1M obols**, accept `L1992`/`L2034` inline fixes, strip all parens/`[WHY:]` | **FIX** |
| `L2046–2071` | `Interlude — H3R3T1C` (`PROVISIONAL PLACEMENT`) | 358w; spoils Kathay's `he/him` reveal 900 lines early | Fold into `Part III 01` at `L2192` in P's POV (`she/her`), replacing `OLD` block | **FIX** |
| `L2100, 2102, 2156, 2184, 2186, 2188` | `[donate]`, `H3r3ti1c`, draft parens, `Stagetank`, `O:` mis-tag | Typos, canon vehicle violation, wrong speaker | Fix to tithe, `H3R3T1C`, prose beats, `Arion`, `P:` (`L2188`) | **FIX** |
| `L2194–2304` | Two `===== OLD · wartubers.md =====` blocks + `*⟦seam: ...⟧*` notes | 754w deprecated Day 5 script + duplicate H3R3T1C stream | Delete both `OLD` blocks & seam notes; replace with folded `H3R3T1C` clip | **FIX** |
| `L2312, L2326, L2330` | `(looking at Chip's direction)`, `(io volcanic fog)`, Beta Rosa seam | Draft parens + stale Day 7 tracking line | Convert/cut parens; align Beta Rosa with live landtide tracking | **FIX** |
| `L2364` | `Nemean⟦?1⟧` | Open check on unit adjective | Keep `Nemean` (already Cohort-neutral) and remove `⟦?1⟧` | **FIX** |
| `L2370, L2374` | `[vehicle name]`, `[name of lz]`, `(go back to base)` | Unfilled placeholders & paren | Fill `Arion` (or `Isabella`), pick LZ name (e.g., `Lerna flats` / `the L2 approach`), cut paren | **FIX** / **WASU CHOICE** |
| `L2380 → L2388` | Missing Fall-into-the-Mines scene | Teleports from open sand under fire to ancient mine shaft | Write 500–700w collapse/fall scene (loses holster, cracks scrubbers) | **FIX** |
| `L2426, L2428` | `[give me name of an underground old sector.]`, `[name of birth city]` | Unfilled place placeholders | Lock Kathay's undercity sector (e.g., `the Sump` / `Lower Tholos`) & P's birth city (`Juno` per `L1286` `"Juno, my home"`, or `Argos` if he moved!) | **WASU CHOICE** |
| `L2432, L2446` | `few klicks out`, `landslide` | Distance/typo slips | Fix to `few meters` and `landtide` | **FIX** |
| `L2558` | `hundred years since we mined Lerna.⟦?2⟧` | Clashes with Grand Pappy (`L2580`) & ~13-yr collapse | Pick one timeline (e.g., `thirty/forty years` or `since grandpappy's day`) | **WASU CHOICE** |
| `L2634` | `Lernean cohort`, `Cynus`, `Cretan company⟦?3⟧`, `three dog heads` | Typos, `company→Cohort`, 3-vs-5 heads unglossed | Fix typos & `Cretan Cohort`; add 1-line reform note on 5 heads in `11. Ice` | **FIX** |
| `L2736–2738` | `House Ops` vs `Opis`, `Hyperborrean` | Spelling drift two lines apart | Unify `House Ops` (or `Opis`) and `Hyperborean` | **FIX** |
| `L2790` | `"PLUTO"? What in the world is that place?⟦?4⟧` | Beta-reader clarity gap; Ott never answers | Add 2 lines from Ott explaining PLUTO + tying to Showman's coordinates | **FIX** |
| `L2802–2818` | Cube carrier clash + `NOTES (Wasu)` camera feed + `"our"` debts note | P already carries cube (`L2078, L3349`); camera image unwritten | Fix `L2802` (*"I've got the package right here"*); write 4 lines showing Chip inside the corpophage; strip `NOTES` | **FIX** |
| `L2846, L2868` | `(sketchy, possibly fake?)`, `[It's an inspiration really]`, `[mess with...] (smallscript)` | Inline draft brackets/parens | Convert to clean dialogue prose (or whispers) | **FIX** |
| `L2904–2916` | Five outline bullets + `⟦?5⟧` | Raw game/scene planning notes | Delete entire block | **FIX** |
| `L2956` | `[I have to seed backwards, Kathay using the devices...]` | Author reminder to seed Kathay's hacking | Add 1–2 quick tech/sensor beats in `03–04`; strip bracket note | **UPGRADE** |
| `L3006–3020` | `NOTES` + `=== INSPIRATION TIDBIT (Neon) — PLUTO ===` | Contradicts corpser entry & `$100k` debt on lost phone | Cut entire note & tidbit | **FIX** |
| `L3156, L3196` | Duplicate `08. Myrmidon` line + ambiguous `her worried gaze` | Mechanical duplicate & pronoun ambiguity | Delete `L3156`; change `her` to `Chip's` at `L3196` | **FIX** |
| `L3212–3303` | MYRMIDON sampling canon lock + `FAILURE` table (`L3234–3272`) | `outline_vol1` L73: `"ready for processing"` (sampled at entry) vs already-grown clone in vat (`L3301`)! | Clarify whether P's clone was grown earlier (e.g., at Chaac rehab/VA!) while `"ready for processing"` is today's intake queue; keep `FAILURE` log formatted cleanly on its own page | **WASU CHOICE** |
| `L3305–3317` | `=== INSPIRATION TIDBIT (Neon) — Myrmidon ===` | Contradicts `08–08b` (sits *after* Processing!) | Cut entire tidbit | **FIX** |
| `L3321–3333` | `=== INSPIRATION TIDBIT (Neon) — The Prank ===` | Contradicts expanding cube/cake & lost phone | Cut entire tidbit | **FIX** |
| `L3371` | `"A debt notification pings cleared... Still 700k to go."` | **Major contradiction** with Debtobot's 1M forgiveness (`L1986, L2020, L2794`) & `outline_vol1` (`L21, L109`) | Decide: full wipe (`0 obols left — still broke`) OR Showman fine-print sting with immediate Chip/P reaction | **WASU CHOICE** / **FIX** |
| `L3373, 3395, 3403, 3459, 3461, 3477` | Draft parens `(let's work back...)`, `(an accusation...)`, `[cake/tart]`, `(or betrayal...)`, `tetters`, `(simultaneous)`, `signed` | Uncleaned draft notes & typos | Pick `fruit-tart` (`L3367`) & `Traitors` (`L3459`), fix `teeters`/`singed`, strip all parens | **FIX** |
| `L3499–3510` | Esagila POV coda + `"long after... the elevator left"` + `[REDACTED]` (`L3503, L3551`) | Elevator timing clash with `L3553`; verify `[REDACTED]` | Tighten Esagila's pause so elevator is still rising; confirm `[REDACTED]` is intentional Ministry censorship (looks awesome if intentional!) | **FIX** / **WASU CHOICE** |
| `L3513–3529` | `=== INSPIRATION TIDBIT (Neon) — The Separation ===` + Esagila `[A/B/C]` notes + `[OPEN:]` | Contradicts drafted post-Prank separation & misgenders Kathay | Cut tidbit & notes (Esagila's `A/B/C` motives are already dramatized cleanly in `09b`!) | **FIX** |
| `L3665` | `*(Also, when you can, please email...)*` | Inline whispered gag | Format as normal muttered dialogue | **FIX** |
| `L3673–3740` | `### 10b. Kathay` unframed POV switch | Abrupt 1st-person swap from P to Kathay | Promote to **Interlude II — H3R3T1C (Tunnel Rat)** | **UPGRADE** |
| `L3781` | `Cerberus company` | Canon §15 unit error | Change to `Cerberean Cohort` | **FIX** |
| `L3795` | `[scene change [tk]: switching the register from sexual assault...]` | Author rewrite plan for Maka's torture | **Execute this rewrite!** Eliminates double sexual assault after `10b` and mirrors Prologue `"An eye."` | **FIX** / **WASU CHOICE** |
| `L3797–3809` | Abrupt mid-assault Vol 1 ending | Chip stripped/mute, P mute, Langley bandit turn unmotivated | Add 600–1,000w `Captives by Choice` closing coda bridging Langley's motive, Watcher 6, debt, and P/Chip partnership | **UPGRADE** |

---

## 6. Top 5 Highest-Leverage Changes (Before the Combined Line-Edit Pass)

If you only have time for **5 big structural fixes** before converting script tags and running the line-edit sweep for Dec 29, these five give the biggest leap in contest readiness, hook, and emotional payoff:

1. **Rewrite `11. Ice`'s vehicle-bay assault (`L3795–3809`) and add a compact `Captives by Choice` closing coda (+800–1,000 words).**  
   Eliminates the punishing back-to-back sexual-assault whiplash right after `10b. Kathay`, gives Maka an unforgettable scar/eye mirror to the Prologue, explains *why* Langley is with the Icer Bandits (paying off her `L1758` Watcher 6 question), gives Chip and Phoroneus their final War Idol beat together instead of ending bound and mute, and safeguards the 35,000-word contest floor.

2. **Delete the colliding drafts & write the missing Fall (`08. Keno's` `L1762–1875`, `Part III 01` `L2194–2304`, and `02 → 03` `L2380–2388`).**  
   Purging the 786w Old Corporate Aysel opening (replaced by one lean 250–350w canon arrival), the duplicate Ty Ge prose lament, the 754w `OLD` wartubers blocks, the 6 superseded Neon tidbits, and the `L1284` duplicate paragraph — while writing the 500–700w **Fall into the Mines** bridge — removes every comprehension-breaking collision in the book in one clean sweep.

3. **Fix Interlude placement & heal the Watcher 6 / Langley / Kathay continuity chain (`L1094–1281`, `L1754`, `L2046–2071`, `L3673–3740`).**  
   Move `Faith on Io` after `06. Watcher 6` (healing the broken `L1090 → L1190` sentence, fixing Chip's stranger greeting to Langley, and creating killer dramatic irony right after Watcher 6); patch Watcher 6 (`Mars → Ouranos`, Vigla patch, 1 daughter memory, and the post-`Connection Lost` `"biggest fan"` broadcast paradox); fold `H3R3T1C` into `Part III 01` at `L2192` in P's POV (saving the `06b` reveal); and promote `10b. Kathay` to **Interlude II**.

4. **Re-chunk into Prologue + 10 Hook-Ending Chapters, trim `07. Opiconsivia`'s mid-book drag, and plant the 3 missing narrative bridges.**  
   Merge the 26 micro-scenes into 10 punchy ~3k–5k chapters; cut the anatomy-textbook Esagila voice slip (`L1396`) and ~400–500w of Opiconsivia liturgy/essay drag; add 4–6 lines in `05` (`L1050`) seeding Tank's leg mods + Chip's loan (and resolve the `1M` vs `700k` debt clash at `L3371`); and write Ott's corpophage camera reveal (`L2804–2816`) into live prose.

5. **Execute one fast Canon & Cold-Reader Lock Sweep.**  
   Fix the Prologue far-side Jupiter clash (`L64` vs `L194`), P's family timeline (`L326`), Lerna mining timeline (`L2558`), `obols` vs `$`/`dollars` (`L788, L1378–1454`), `Company → Cohort` (`L948, L2634, L3781`), `Stagetank → Arion` (`L2184, L2370`), the Dickinson quote leak (`L1050`), the 3 mis-tagged speakers (`L976, L1806, L2188`), and drop 4-word category glosses on `cheirosiphon` (`L40`), `vog` (`L74`), `gazestruck` (`L332`), `Ottenok` (`L826`), and `PLUTO` (`L2790`).

---

## What I Did

- **Files read:**
  - `scratch/2026-12-11_vol1_structural_audit_brief.md` (full, L1–50)
  - `docs/ln/vol1_working.md` (full, all 3,809 lines in 9 sequential chunks across Parts I–III)
  - `docs/ln/outline_vol1.md` (full, L1–181)
  - `docs/ln/glossary_vol1.md` (full, L1–27)
  - `docs/style_guide.md` (full, L1–280)
  - `docs/io_story_bible.md` (full, L1–219)
  - `docs/canon.md` + targeted canon files: `02_the_lie.md`, `03_water.md`, `04_narrator.md`, `05_chip.md`, `06_the_three.md`, `07_money.md`, `08_cast.md`, `09_places.md`, `10_props.md`, `13_authority.md`, `14_the_flight.md`, `15_military.md`
  - `CLAUDE.md`, `STATUS.md`, `docs/rules/editing.md`, `E:\Work\AI\production\craft\story-craft.md`, `E:\Work\AI\ai-optimization\rules\audit.md`, `E:\Work\AI\ai-optimization\rules\review.md`
- **Files written:** `reports/2026-12-11-vol1-audit-neon.md` (only file written; no manuscript edits, no git commits/pulls).
- **Commands run (read-only PowerShell):** `git status` & branch check; heading map & per-section word counts on `docs/ln/vol1_working.md`; regex extraction of all working marks/placeholders/notes; exact removable-block word-floor calculation; term-frequency & line verification sweep across `docs/ln/vol1_working.md`.
- **Skipped / untouched:** No other reports in `reports/` were opened or listed (preserving audit independence). Pre-existing unstaged repo changes (`docs/voice_guide.md`, `docs/voices/ottenok.md`, `tools/make_audio.py`, and untracked `reports/2026-12-11-neon-ln-export-plan.md`, `tools/__pycache__/`) were observed via `git status` and left completely untouched.
