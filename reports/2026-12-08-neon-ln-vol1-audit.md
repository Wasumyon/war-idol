# War Idol LN — Volume 1 Audit (Second Opinion by Neon)

*Reviewed 2026-12-08 against `scratch/2026-12-08 brief neon ln-vol1-audit.md`. No canon, bible, outline, or snapshot files were modified.*

## Summary
- **Claude's audit is ~85% accurate**, with one major misread: `chip:1182–1418` is **not** all old corporate-Aysel text—only `1182–1253` is old, while `1256–1418` is already the rewritten interrogation, brawl, and Ty Ge blinding scene (with Ty Ge's speech duplicated twice). Active prose is closer to **~28.5k** once that's fixed.
- **Biggest craft risks for Dec 30:** (1) Ch 01 tips the visor twist too explicitly (`phoroneus:341, 347`); (2) Langley's Watcher 6 cliffhanger is dropped unanswered (`chip:1177`); (3) Phoroneus accepts the Showman's cube (`chip:1497`) but later says Chip has it (`kathay:852`); (4) a missing bridge between the rescue and the Stythe (`kathay:345→355`) leaves P's lost gun and Chip's corpser abduction off-page; (5) Opiconsivia + Keno's (~9k words) sags before the Debtobot restarts the plot.
- **Volume 1 shape works well** as a 4-part *Kishōtenketsu* book—MYRMIDON + P's own clone is strong enough to carry Part 3's twist—**provided** Part 4 delivers an active climax (Logothete + escape) so the book doesn't end on existential dread, and **Watcher 6** is promoted to **Interlude A** to fix its POV jump.
- **Script-to-prose conversion** of ~28.5k words + writing ~6.5k new words before Dec 30 is the real schedule bottleneck, not word count.

---

## 1. Audit check
- **Word counts (`seen`):** Claude's ~27.4k total is close, with three corrections:
  - `phoroneus_working_2026-12-08.md`: **4,436** words excl. `# Map` (`L1–22`) and headings (~4,370 excl. 69 speaker tags) — **confirmed**.
  - `chip_working_2026-12-08.md`: **14,843** words excl. Neon tidbits (`L67–77`, `L295–305`) and headings. Claude subtracted `L1182–1418` as "old corporate Aysel (+2,023w)", but **only `L1182–1253` (~530w) is old corporate Aysel**; **`L1256–1418` (~1,680w) is already rewritten**. However, **`L1365` and `L1370–1412` duplicate Ty Ge's speech** (~210w redundant), plus ~250w of inline `<...>`/`[Why:...]` notes. Active Chip prose is **~13.8k**.
  - `kathay_working_2026-12-08.md`: **10,754** words excl. `OLD` (`L127–257`), Neon tidbits (`L1092–1104`, `L1465–1513`), and the MYRMIDON table (`L1375–1412`, 379w); minus notes/tags ≈ **10.3–10.4k** — **confirmed**.
  - Speaker tags: **679** line-start tags (`P:`, `C:`, `K:`, etc.) plus ~100 inline multi-speaker turns (`chip:91, 96, 675, 729–742, 1424–1444`) — Claude's `~780` **confirmed**.
- **Moved/merged items 1–6 (`seen`):** All 6 **confirmed**:
  1. Gazestruck veteran red flag (Beat 13) merged into foot of the stairs (Beat 03) (`phoroneus:235–352`).
  2. Ottenok pre-existing (`chip:45, 98–112`); broker's leak (Beat 15) obsolete; Ottenok's trap (Beat 18) replaced by Ott's interview + PLUTO job (`kathay:682–862`).
  3. Rival confrontation at Keno's (Beat 11) moved after Opiconsivia (`chip:961–1418`); Day-1 aftermath (Beat 10) compressed into montage (`chip:370`); Langley introduced at Tank's garage (Beat 08) (`chip:308–337`).
  4. Kathay's banned stream (Beat 14), LZ rescue (Beat 16), and tunnels (Beat 18) merged into one run (`kathay:1–680`).
  5. Loan is Chip's (`chip:402–408, 1438–1444`); collector (Beat 13A) points to PLUTO (`chip:1465–1500`, `kathay:840–852`); Showman named (`chip:1470–1479`).
  6. PLUTO/MYRMIDON climaxes Kathay's arc (`kathay:1088–1460`), replacing the outline's ARGUS → ANANKE → LETHE raid sequence (`outline.md:214–221, 272–295`).
- **Not yet placed (`seen`):** Confirmed—Albrecht's rescue (Beat 17) and Ottenok dead / Aysel in the locker (Beat 19) are absent from all three tabs.

---

## 2. What Claude missed (Top 10 by severity)
1. **Visor twist tipped too bluntly in Ch 01 (`seen`, `phoroneus:130–133, 341, 347`):** Ty Ge explicitly shouts *"Will their visors wipe my memory?"* (`341`) and *"They're not real!"* (`347`) right after the prologue's glitched backup feed (`130–133`). Naming **visors** in Chapter 1 risks spoiling the series twist for Volume 1 readers (canon §8 only has him rant about teeth and *"They're not bugs!"*).
2. **Missing bridge between the Rescue and the Stythe (`seen`, `kathay:345→355, 381, 386`):** At `345`, P and Kathay are surrounded on open sand as a bullet knocks off P's cap; at `355`, they're suddenly underground after an off-page fall that also stripped P's las-pistol (`381`) and left Chip's corpser abduction (`866, 1073, 1332`) unexplained.
3. **Prop continuity break on the Showman's cube (`seen`, `chip:1497` vs `kathay:852`):** Phoroneus takes the black cube himself (`chip:1497`: *"I accept the object"*), yet at `kathay:852` says *"If only Chip were here, she had that package"*.
4. **Langley's Watcher 6 cliffhanger dropped unanswered (`seen`, `chip:1175–1179` → `1357–1418`):** Langley hears her dad's voice on Io Colony News and asks *"Chip? Where did you pull that transmission?"* (`1177`). Aysel enters, the brawl erupts, and Langley vanishes with no answer or exit.
5. **Misclassified Keno's rewrite + duplicated Ty Ge speech (`seen`, `chip:1182–1418`):** `1256–1418` is already the rewritten Aysel/brawl/Ty Ge scene, and Ty Ge's speech appears twice back-to-back (`1365` prose + `1370–1412` verse between `===`/`====`).
6. **Speaker-tag swaps that invert dialogue (`seen`):**
   - `chip:275–281`: `P:` proposes Isabella (`275`), then `P:` mocks himself (`279`) and `C:` defends herself (`281`) — `P:`/`C:` swapped at `279/281`.
   - `chip:1242`: `K: COPYING HUH!? I'm on the bleeding edge little sis!` — should be `A:` (Aysel).
   - `kathay:119`: `O: Do you know how big Io is lady` after Ott hung up (`110`) — should be `P:`.
7. **Keno's vs. Kathay's intro seam + recycled Beta Rosa line (`seen`, `chip:1014–1050`, `kathay:125, 268, 289`):** `kathay:125` seam asks *"who this Kathay person is"* while `kathay:268` already recognizes her from Keno's. `kathay:289` also repeats the `"Beta Rosa"` bum tip from the OLD block (`236`) even though they tracked her via live stream + landtide.
8. **Missed phantom-pain tell at Uz (`seen`, `kathay:630–643` vs `canon/04_narrator.md:30–40`):** When P spots Nemean/cohort insignia on feral Gazestruck miners—direct proximity to the truth—he freezes/loops without the phantom pain firing, whereas `chip:682–685` makes the pain look purely mechanical until `kathay:1436`.
9. **Minor character/world drift (`seen`):** Chip's eyes flip `ruby` (`phoroneus:451`) → `blue` (`chip:18`) → `sapphires sapphires, strobing to ruby` (`chip:424`, doubled word); Cy is `Cycnus Company` (`phoroneus:264`) / `Cycnus' cohort` (`chip:1158`) yet wears `Nemean uniform colors` (`chip:1072`); P is called `Dekaros` (`chip:91`) vs `Dekarchos` (`phoroneus:273`).
10. **POV jolt in Watcher 6 + leftover draft markers (`seen`):** `chip:419–560` jumps from P's 1st-person to 3rd-person Chip (`424`) then 3rd/1st-person astronaut (`517–560`)—reads like an interlude, not a main chapter. Unfilled placeholders remain at `phoroneus:528–530`, `chip:256, 293 (KMN-4), 866, 1444, 1456`, `kathay:332, 397, 399, 1034, 1495 (Logethe)`.

---

## 3. Volume 1 shape
- **Beginning / Middle / End (`inferred`):** **Yes, with one guard.** Part 1 (*The Contract*) hooks and sets the Volume 1 goal (survive, pay tax, climb the Feed); Part 2 (*War Idols*) widens the cast and locks the concrete Volume 1 quest (clear the debt at PLUTO + rescue Kathay / pay Ott); Part 3 (*Hades*) pivots the genre into conspiracy horror; Part 4 (*Conclusion*) resolves the debt, closes Kathay's spotlight arc, and hooks Volume 2.
- **Is Part 3's twist strong enough without the visor twist? (`inferred`):** **Yes.** MYRMIDON's `FAILURE`/`SUCCESS` wall (`kathay:1372–1412`) + Phoroneus seeing his own clone (`kathay:1450–1459`) reframes the whole book from "media satire" to "the Ministry is farming its own dead" while keeping the visor reveal intact for later volumes.
- **Is Part 4 a real climax or just dread? (`inferred`):** Right now `08b` ends on dread. Part 4 **will** land as a real climax only if `09` (Logothete confrontation + prank) and `10` (escape + shutter split) pay off P's restored veteran agency (`04_narrator.md:26–29`) with active stakes, not just a quiet walk out.
- **Where Part 2 sags (`seen` / `inferred`):** Opiconsivia (`chip:564–810`, ~3.5k) + Concert (`811–960`, ~1.5k) + Keno's (`961–1418`, ~4.2k) = **~9.2k words** (nearly a third of the book) of uninterrupted festival/bar scenes before the Debtobot (`1419`) restarts plot danger. **`[proposed]`** Cut the duplicate Ty Ge speech + old corporate-Aysel stretch (`~750w`) and tighten the Cy/Langley rifle banter (`chip:1116–1158`) so the night escalates cleanly into the Debtobot.
- **Interlude slots (`inferred`):**
  - **`[proposed]`** Promote **Watcher 6 (`chip:419–560`)** to **Interlude A** (between Part 1 and Part 2) instead of pulling an unread Assorted Interview—solves its POV shift and sets up Io Colony News at Keno's.
  - **Interlude B ("H3R3T1C" banned stream)** between Debtobot and The Call works well if kept tight (~400–600w) so it doesn't stall post-Debtobot urgency.

---

## 4. The open calls (Clashes 1–10)
1. **Kathay's gender:** (a) Update bible/outline to `he` (keep `she` in P's POV pre-06b); (b) Revert draft to `she`. → **`[proposed]` (a)** (matches canon §8 + `06b` payoff).
2. **Albrecht at Opiconsivia vs. Act 2 rescue (Beat 17):** (a) Keep both—Opiconsivia shows personal craft/charm, Act 2 rescue earns battlefield loyalty; (b) Cut Act 2 rescue; (c) Keep Opiconsivia distant (no leg repair). → **`[proposed]` (a)** (warmth ≠ battlefield debt; neither spoils his Act 3 speech).
3. **MC's family & Lerna timeline:** (a) Change `phoroneus:228` `"dad moved out"` → `"granddad moved out"` and `kathay:550` `"hundred years"` → `"decades"`; (b) Make P 2nd-gen and cut the multi-gen lines (`phoroneus:76`, `kathay:423, 576`). → **`[proposed]` (a)** (preserves his deep Io roots).
4. **MYRMIDON timing (`ready for processing` vs. grown clones):** (a) Tubes hold pre-grown birth-registry bodies; `"ready for processing"` means the crematorium scanner (`kathay:1216`) just flagged live arrivals for imprint/harvest; (b) Cut `"when we got in here"` (`kathay:1358`); (c) Make tubes rapid-growth vats. → **`[proposed]` (a)** (connects `1216` directly to `1347` with zero retcon).
5. **Empty PLUTO vs. planted patrols (`kathay:872`):** (a) Logothete Esagila cleared the floor for a private inspection/rite, explaining both the haunted halls and her entry in `09`; (b) Skeleton crew pulled topside for the Watcher 6 / Icefall panic (`chip:1153`); (c) Cut the patrols line in `06`. → **`[proposed]` (a) + (b) light** (turns a contradiction into dread).
6. **Who holds Ott's drive at the split:** (a) Keep `08` (`kathay:1427`, Chip pockets it), run all three through `09` The Prank, and have Chip shove the drive to Kathay at the shutter in `10`; (b) Change `08` so Kathay pockets it; (c) Split before `09`. → **`[proposed]` (a)** (no rewrite to `08`; keeps trio together for the Logothete).
7. **Watcher 6 man vs. Langley's father:** (a) Change `chip:520` `"on Mars"` → `"on Ouranos"`; (b) Mars childhood, later pioneered to Ouranos; (c) Decouple him from Langley's dad. → **`[proposed]` (a)** (one-word fix, preserves `chip:1177`).
8. **Rig name:** (a) Lock **ARION** as the hood name (`chip:352`), keep `"Isabella"` as P's private gag (`chip:370, 1421`), replace `"Stagetank"` (`kathay:115`) / `[vehicle name]` (`kathay:332`) with `Arion`; (b) Use lowercase `stagetank` as vehicle class and `Arion` as its name. → **`[proposed]` (b)**.
9. **Chip into the corpser + Arion on autopilot:** (a) In the missing fall bridge (`kathay:345→355`), autopilot Arion stalls under fire, Chip bails and gets scooped by a corpser (losing her phone), and Tank later recovers the Arion via beacon; (b) Chip intentionally hid in a corpser to follow P. → **`[proposed]` (a)** (matches `kathay:866, 1073, 1332`).
10. **Already-open items:**
    - *Nemean Company vs. Cohort:* **`[proposed]`** Standardize on **Nemean Cohort** (`canon §15`), keep `N.Co. 9625` as pre-reform stencil.
    - *Corporate Aysel:* **`[proposed]`** Rewrite/trim only `chip:1182–1253`; keep `1256–1418` and pick one Ty Ge speech.
    - *Dollars vs. obols / debt:* **`[proposed]`** Obols = coin, Dollars = Albrecht's paper bills (`chip:689`); set debt to **100,000 obols** (Recettear scale, credible pressure).
    - *"Sectoid":* **`[proposed]`** Keep only in Chip's mouth (`chip:27`, per `style_guide.md:83–85`); drop struck-out narration use (`chip:1250`).
    - *Satyrion "barbiturate":* **`[proposed]`** Replace `"and barbiturate"` (`chip:647`) with `"and euphoriant"` (avoids stimulant/depressant clash).

---

## 5. The missing chapters (`[proposed]` beat lists)
- **09. The Prank (Logothete)**
  1. Burst out of Processing (`kathay:1456`) into the lower ops room (`kathay:1134`); Phoroneus is back in sharp veteran mode (`04_narrator.md:26–29`) and produces the Showman's **black cube** (paying off `chip:1497`, once `kathay:852` is aligned).
  2. Deploy the reverse-smuggle payload—something absurdly childish/insulting (`fix_notes_collector.md:38–42`: e.g., hijacking the base's internal ritual/liturgical feed with crude graffiti or a ridiculous delivery, paying off `kathay:1123`).
  3. **Logothete Esagila Polyhymnia** walks in (`kathay:1495`), paying off Opiconsivia (`chip:715–781`) and Keno's briefing (`chip:976–987`), revealing why PLUTO's inner ring was cleared.
  4. Short, high-tension standoff: Kathay triggers the **Dingshen Ice-9 breaker** (`kathay:1152`) or P uses Tank's **upgraded leg** (`chip:814`, `kathay:1233–1241`) to break contact as alarms wake the base.
  5. Debt-cleared confirmation pings on **P's wrist deck** (respecting Chip's lost phone, `kathay:1332`) as they sprint for the lower extraction shaft.
- **10. The Separation (Escape)**
  1. Base lockdown seals the crematorium return route; panopticon searchlight (`kathay:1148`) tracks them into the **tube-worm service tunnels** (`kathay:872, 1107`).
  2. Active escape setpiece: Phoroneus leads with cane blade + leg, Chip holds her nerve without a camera, Kathay hacks bulkheads (paying off his tech-operator claim, `kathay:1034`).
  3. Containment blast shutter drops across the main junction—neither side can double back (`handoff pluto-myrmidon.md:11`).
  4. **The Split:** Chip shoves **Ott's MYRMIDON drive** (`kathay:1427`) through to Kathay; Kathay chooses to take the deep route to Ottenok alone with the haul, stepping into Ott's apprenticeship.
  5. Shutter seals; Phoroneus and Chip fight/climb out a sulfur vent to the surface under Jupiter's Eye (`style_guide.md:147–149`).
- **11. Epilogue (Topside + Stinger)**
  1. **Tank's garage / Keno's:** Arion recovered and smoking; debt reads zero, bank balance still near zero ("debt gone, still broke").
  2. Chip gets a new phone and checks the Feed (rescue clip spiked her numbers); **Langley** catches them to finally get her answer on **Watcher 6 / Lerna / Icefall** (`chip:1150, 1177`), handing off to Volume 2.
  3. Encrypted ping or rumor confirms **Kathay** reached Ottenok and is now his apprentice (closing Kathay's arc cleanly).
  4. Quiet close on Phoroneus: leg quiet, cloak back on, refusing to dwell on Processing (honoring the `08b` rule—never explained).
  5. **Stinger:** The Showman's pirate stream drops a viral satire of the PLUTO prank—humiliating the Ministry and hinting the "harmless" drop cracked open something bigger.

---

## 6. Revised outline (`[proposed]`)
- **Yes—create `docs/ln/outline_vol1.md`** and leave `docs/outline.md` untouched for the game (their beat orders and raid lists have already diverged cleanly).
- **Proposed headings (`docs/ln/outline_vol1.md`):**
  - `# War Idol — Light Novel Volume 1 Outline`
  - `## Part 1 — Introduction: The Contract` (`00. Prologue: Chaac Patera`, `01. The Recruiter & The Prophet`, `02. Captain Keno's White Cow`, `03. The Alley & The Contract`, `04. The First Stream & Car Chat`, `05. The First Run & Tank's Garage (ARION)`)
  - `## Interlude A — Finding a Connection (Watcher Station 6)`
  - `## Part 2 — Development: War Idols` (`06. Opiconsivia Festival`, `07. Chip's Concert`, `08. Keno's: After the Festival`, `09. The Alleyway & The Debtobot`, `Interlude B — H3R3T1C (Banned Stream)`, `10. The Call, The Rescue & The Fall`)
  - `## Part 3 — Twist: Hades` (`11. The Stythe & The Lava Tubes`, `12. Uz: The Rain Pocket & The Ferals`, `13. Ottenok: Interview with the Faceless Man`, `14. Finding Chip & The Soak`, `15. PLUTO & The Archives`, `16. Myrmidon & Processing`)
  - `## Part 4 — Conclusion: Exit from Hades` (`17. The Prank`, `18. The Separation`, `19. Epilogue: Topside`, `Stinger — The Showman's Broadcast`)

---

## Blocking questions
- None—all inputs were readable and complete.

## What I did
- **Files read:** `scratch/2026-12-08 brief neon ln-vol1-audit.md`, `E:\Work\AI\ai-optimization\rules\review.md`, `scratch/2026-12-08 handoff pluto-myrmidon.md`, `scratch/fix_notes_collector.md`, `docs/outline.md`, `docs/io_story_bible.md`, `docs/canon/04_narrator.md`, `docs/canon/05_chip.md`, `docs/canon/08_cast.md`, `docs/canon/15_military.md`, `docs/style_guide.md`, `docs/ln/README.md`, `docs/ln/notes.md`, `docs/ln/snapshots/phoroneus_working_2026-12-08.md`, `docs/ln/snapshots/chip_working_2026-12-08.md`, `docs/ln/snapshots/kathay_working_2026-12-08.md`.
- **Commands run:** Read-only directory listing for `docs/canon/15_*.md` and read-only Python word/tag count verification on the three 2026-12-08 snapshots.
- **Files written:** `reports/2026-12-08-neon-ln-vol1-audit.md` (at Wasu's request, matching the filename named in the brief).
