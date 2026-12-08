# Fix notes: tab "MC + Chip" (output: mc_chip.txt)

Assembled 2026-12-02. Transfer only; nothing reworded. Ch 1 doc and the Debt collectors tab had no comments (no comment tags came back).

## Flags in the text (numbered as in the file)
1. Intro (LN draft line 146), "Nemean Company": stale; the unit is the Nemean Cohort. Only this first full "Nemean Company" is flagged; LN lines 172, 403, 405 say just "Nemean" (check them).
2. The rig name pick ("It's—"): Wasu's ruling is that in the LN the name is a [rig] placeholder for now. The five-name branch (One Ring, Isabella, Big Chip, Black Lord, Mr. Van) is kept exactly as written.
3. Tank's garage, "NEMEAN COMPANY": stale, see 1 (Nemean Cohort).
4. Canteen, "Aysel from Phobos": her family is Terpsichore in the Keno's bar scene and the LN; check the Phobos origin against canon.
5. Day 2, "A: Let's take today off huh...": speaker tag A (Aysel) is clearly a slip for Chip (C); the two lines after it are Chip too. Left as written.
6. Keno's bar fight: this tab holds a second version of Aysel's captured-bug stream (the interrogation feed). The canteen heading above has the other (Aysel's "Breaking News Cast"). He chooses; they are not merged. No "8 Families" found in these texts.

## Seams (2)
- After the car chat: the base lacks Chip's "So what do I call you, partner?"; it is fenced from Ch 1 "Stream 1" / 03_car.txt.
- Debtobot: LN snippet continues past "Chip: Thanks!" (coordinates, deal, fine-print exit).

## Edits made (typos, grammar; no tense edits: LN prose and scenes were already present tense, not audited line by line)
- Unescaped markdown backslashes everywhere in Google Doc / Wartubers text; stripped ** bold markers and trailing double-space line breaks; stripped leading spaces from Ch 1 tab lines (markdown line-break artifact).
- Canteen: "Provcative" -> "Provocative".
- Game section: "what im talking about" -> "what I'm talking about".
- Not fixed on purpose (could be intended): "worry wort", "musn't", "Aquiese", "baudy", "We've head rumor" (the last is in an Unplaced OLD block only).
- Dropped scene-label lines: "--- Opening scene —", "---- Opening scene 2 —-" (test.txt), the ">[Mission 1 start]" marker, and in the Celebration tab: "Celebration:", "@cast ...", "=== Beat 11: Enter the Rival ===" (beat label), and the @music/@sfx/@preset/@img directives. @stage lines turned into [..]. Speaker tag "PC" kept (cast line says PC=Meathead).
- Ch 1 doc tab "Flashback to car naming": dropped the lane/name table at the end (it repeats the run: lanes 1-5 One Ring, Isabella, Big Chip, Black Lord, Mr. Van with Chip's reactions). Same five reactions are in the "first run" tab.
- Finding a Connection: the file already has "Connection Lost" and "Io Colony News" (identical to LN lines 679-709), so nothing was added from the LN. Their "=====" banners became "##" sub-headings; the file's own title banner was dropped.

## Game notes moved out of the text (quoted, with where they were)
Wartubers, after "Mission 1 clear" (not copied; the base is test.txt which ends at "I get it OK."):
- "[Open Shop Screen]" with the shop price list (Personal: Body armor 50, Lithium 10, Alcohol 5; Streaming: Polycarbon Lens 50, Camera Gyro 30, Signal Booster 140; Vehicle: Armor+ 200, Turret+ 200, NOS injection 100, Turbo 500, Treads 80, Suspension Bar 80; Info: New Zones x, New Routes y), then "[Popup] C: Following through with our goals helps with viewer retention, but its a free moon isn't it? Drone in whatever you want BOSS!" and "[Close Shop]". The two lines after ("U: We're here lets celebrate." / "[Arrive at the canteen]") WERE kept, closing the Cake walk heading.
Hangover days (Wartubers):
- "[Each day now will have an option for an interview or a warstream]" (after [Day 4])
- "[Map Open] Route Fee: A: Easy B: Med C: Hard", "[Game 2]", "[Game 2 End]", "[Day 2 Game 2 - Shop access after every minigame]", "[Day 2 End]"
- "[game 1 end]", "[Day3 Game1 - Difficulty spike 1, Enemies starting to target you]", "[X Subs] [X Donations] [X Superchats]", "[-5000 $]"
- After the Langley interview: "Hype+150 / Donations +250 / Viewership+1000"
- Stat tails cut from choice lines: " Hype+1 Drama +1 Patriotism -1", " Hype+1 Bloodlust +1", " Hype+1 Sympathy+1", " Hype+2 Bloodlust +1", " *if done 7 times, Langley bursts out laughing pfft."
Game section tab: the "[Lanes clear. The five names appear one at a time ...]" paragraph and the "[HUD: ...]" tutorial brackets are game-design notes but were KEPT (he said keep the name branch exactly; they sit inside it). Move them if he wants a clean scene.
Ch 1 doc other tabs: "Introduction to Interview mechanic" is an empty tab. "Notes/Trash" holds one line: "MC's default name is Phoroneus" (canon 04 and game_design already have Phoroneus).
Flashback tab: "[BRANCH] If {mc_pick} is Big Chip..." is a branching note, kept in place; {mc_pick} is a variable name, not final prose.

## Version comparison
- test.txt, Wartubers "Opening scene" / "Opening scene 2" / "--- Intro ---": identical text (only markup differs), so no OLD blocks. The Intro copy is fenced OLD at the start of the intro heading because the LN has the newer written intro.
- Ch 1 "Stream 1" tab and 02_stream.txt / 03_car.txt are line-split rewrites of test.txt with small wording changes (e.g. "5000 subs" -> "five thousand subs", "$10,000" -> "ten-thousand-dollar", "k*ll" -> "kill", "(Wait!" kept) and the one extra line "So what do I call you, partner?". Not fenced except that line.
- Debtobot: tab draft lines are the main text; LN Beat 13A snippet has four extra closing lines, fenced OLD.
- Unplaced: Bartender (2-line greeting), the Pioneer block (it runs into "Interviews — [Chip's Field Reporting]", Chip's own interview, in the same OLD block), Aysel ("A: Are you"), Soldier, Mercenary, Intelligence Officer (stub), Chaplain Priest, Special Ops (greeting only), Wartuber (greeting only), Moon-touched Soldier. Empty stubs not copied: Dueling Fans, Chaplain, Jaded Soldier, Contented Officer, Stoic Soldier (headings only, lines ~728-738).

## Left out of the tab (stays in the archive) and whether the repo has the idea (grep of docs/ and claude/)
1. Wartubers pitch (lines ~1-4): found (Complicit/Whistleblower endings are in the bible and canon 13).
2. Rough character list and descriptions (Narrator, Chip, Langley, Aysel, Kathay; ~5-61): partly found (Aysel ex-child soldier is in canon 08 and the bible). MISSING from the repo: Langley "kuudere / almost non-verbal"; Chip "Mommy AND Daddy issues"; Kathay "brocon, brother incapacitated, conscious one week a month" and "prophetic dreams" (no hit for "prophetic").
3. Setting, Io (~62-100): found (Steeple Mountain in canon 12, Loki and volcano facts in canon 09).
4. Fantastical elements (~101-126): found (Pipers/Smoketops canon 09, SF6 canon 03, the visor twist in the bible).
5. Kathay scenes, Day 5-7 (~581-652): partly found. MISSING: "Biurnal Brain Broth", "Kathars", "cogitohazards/factdemons" stream bits; "Beta Rosa" bar; Langley's "Hot Dogs / Joyous Meal" first-paycheck scene. (Kathay tab is another agent's.)
6. Day 8-40 plan (~653-683): found as ideas (endings A Complicit / B Whistleblower in bible and game_design). MISSING: "Hostage video" at Day 30, "WarStreamies" event at Day 8.
7. Character sheet / tone notes (~684-722): MISSING as written: "Pauls"/"Sparxie" Chip archetype notes, "Joke character / Champagne" (almost certainly fine to leave: they name real people).
8. "[Langley streams]" onward (~983-1056): MISSING: the whole Langley stream scene (Mk-17 merc, "Black Knives"); no hit for "Langley streams" or "MK-17". Probably belongs in the Langley tab.
9. Trash sections (~1060-1068): MISSING: "Propaganda Minister Inspector" speech ("Is that what they told you? Do you live in a fairy tale?") and the "Humanity spread its wings to the stars" fragment (no hit for "spread its wings"). Langley's father-speech in the Interview 1 block uses the same wings idea and WAS kept.
10. Also not in the repo by grep: "BlackIron" sponsor (canteen, kept in text), "Bertha" (the car's old name, kept in Day 3 text), "Tarsus Victory" cocktail.

---

## Session 2026-12-03 (LN pass on the Chip tab) — proposals, not rulings unless marked WASU

### Done
- Speaker tags in the Chip tab unified to Phoroneus style (Chip/P/Aysel/Langley/Tank); slips fixed (Day 2 "A:" -> Chip x3; interview finger-count + "1,807." -> Langley). OLD blocks, game lines, spelling untouched. Mid-line tags inside choice menus still "C:".
- Car chat lines were NOT merged (soft line breaks); no change needed.

### WASU rulings today
- Opening structure: Stream 1 = Chip alone at the front (MC not there) -> soldier pulls her -> [new 2-3 line intro: soldiers dump her at the van where MC waits] -> car chat -> MC starts the van at end of part 2 -> part 3 the run, streaming on the battlefield. So "Two weeks later. Our first drive." no longer fits (cut or move).
- Albrecht and the money: a believer who doesn't want to be Caesar; takes the cult because it gets things done. Pragmatism + personal distaste (and it probably feels good to any man). The narrator is still loyal early, so the sarcastic jab in the money scene should come from someone else (Chip as content, or the Phoroneus old man) if the scene goes early.

### Running order (proposed)
First Stream -> car chat -> run (cliffhanger) -> Tank's garage -> back to the run -> Cake walk -> canteen (Aysel) -> Days 2-3 + Langley -> Day 4 Watcher 6 -> Colony News -> [Albrecht slot] -> Keno's -> Gazestruck soldier (Beat 13, Unplaced "Moon-touched Soldier") -> Debtobot -> Kathay tab.

### Segments for separate chats
A. Stream -> car chat -> run -> garage -> end of run
B. Days 1-4 + Langley
C. Watcher 6 -> Albrecht -> Keno's
D. Debtobot -> Kathay

### A. Opening
- Missing bridge: end of the run (Beat 09). After "WAIT WAIT WAIT, NOT HERE—": he hits X, booster + shield take the missile, he claims the name ("I saved your life on the [rig]...").
- L2 "0400 push" leak can be the run they drive into (pays the leak off at once).
- Rig name: LN uses [rig] placeholder; "Isabella's got legs" and the five lane reactions need it. Keep one reaction.
- Vehicles: car-chat car with turrets, "ol' Bertha" (Day 3), "busted-up pickup" (Day 3), [rig], "Stagetank" (Kathay tab). Decide which are real.
- Phoroneus -> First Stream: one line for why she's alone at the front right after he signs on.
- Seed a line in the garage that Tank has worked on his leg (needed for the Albrecht scene).

### B. Days 1-4 + Langley
- Langley met twice: garage (on camera, Chip announces her lost father) vs Day 3 "What's your name beanpole?". Cut the father line from the garage, or Chip recognises her ("Tank's smuggler!").
- Langley interview vs canon 08: canon = from Europa, mother dead, father Vigla at Watcher 6. Interview = Terra/Io, "bring me and Momma", and "No" to anyone waiting at home (also contradicts "Momma and Papa and I").
- Langley's voice: near-silent (interview), stutter (garage), fluent (Keno's "Vulkan Security contracts...").
- Choice picks: canteen -> use both lines in order ("How much we talking?" sizing her up, then "the rule is don't ride with crazy"), so Day 2 "I was finding her angle" and Day 3 "you broke your one rule" both work. Cake walk -> "just ONE this time". Langley -> "How much", cat-ears hiss.
- Strip game-only lines when ready: "-- Within Game Section --", lane/HUD directions, [BRANCH], {mc_pick}, [x] placeholders.
- Unplaced interviews: keep Chip's own (Pioneer block, Day 2) and Padre Rey (twist seed) for the Chip tab; park Sola/Medjed.

### C. Watcher 6 -> Albrecht -> Keno's
- "The above words flash..." needs the line directly above to be exactly "Finding a Connection".
- Cat motif: the wife's channel ("cartoon dancing with cats") and Langley's cat-ears hiss could tie her to her mother (seed for father = Watcher 6 voice).
- Does Langley hear the broadcast? Option: the Colony News re-cuts his voice ("proud to sacrifice"), so she doesn't recognise him. Option: Day 4 puts her back on E-4 rotation (also explains her absence in the Kathay arc).
- Albrecht ("Alb-Caocao's sandal fixing", canon extract Item 3A): new short scene at the Watcher 6 memorial (news: "memorial fund opens tonight"), between Colony News and Keno's. Leg flares at a memorial built on the lie (canon 04 tell); Albrecht fixes it unannounced; the narrator places the face later (bill or bar monitor). Keeps Beat 17 mostly intact as a reunion. Needs WASU OK (changes outline Beat 17) and a ruling on canon 10_props (Tank refused-upgrade vendor vs Tank's mods on the leg).
- Aysel twice in person: Day 1 fan -> Keno's enemy works as an arc; give Keno's one line calling back the autograph.
- Duplicate captured-bug stream (?6): keep the canteen one; at Keno's a new clip where the translator audio cuts under the lyre crest; Kathay catches the cut.
- Kathay: add the outline's flinch/tears at Keno's ("weeping pipsqueak" in the Kathay tab).
- Keno's needs an exit: Aysel declares war and leaves, Kathay slips out, then the 2-3 line buyout ping on Chip's phone (collector notes).

### D. Debtobot -> Kathay
- Ending seam: keep OLD "Go to these coordinates...", "Next time, get someone to read the fine print", "Looks like we made a new fan!"; replace "Ok, but this is the last time" with the "under advisement" exit (WASU 12-02).
- Must name the Showman, show PLUTO on the holodisc, hand Chip the package (Kathay tab lines depend on all three). Collector gets a coat, not a cloak.
- Kathay tab opening seam: P recognises her from Keno's, so the question is her name/stream, not who she is.

### D4rK thread
- Already in: First Stream "Ban my whole chat", garage "SYBAU! D4rK-P4LaD1N", Kathay tab "generalissimo".
- First Stream: show what he wrote (one narrator aside that reads young: "Probably some kid.").
- Keno's: after the news line "a true fan to the end, proud to sacrifice", he posts that he's signed up; Chip reads it out as content. Concert pays it off.
- Spelling: D4rK-P4LaD1N (tabs) vs D4rK-P4l1id4n (canon 05, Concert). Pick one.

### Bonus: Kathay -> Langley
- No bridge to write yet: Kathay tab ends at PLUTO (empty). The "Langley" tab holds Ott's Faceless scene. Write PLUTO first; open the Langley tab with her back from rotation.

## Session 2026-12-03 (later) — review of Wasu's reworked Chip timeline (replaces "Running order (proposed)" above). Proposals only; nothing in the gdoc or canon touched.

### Done
- Checked the new order (opening -> Watcher 6 interview + Connection Lost -> Opiconsivia -> Keno's -> debt/Debtobot -> Kathay tab) against these notes, decisions.md (2026-11-17 Musica/Ty Ge, 11-30, 12-01), canon 02/04/06/08/09/10/15, outline (Aysel's bar entrance Beat 11, Watcher 6 Beat 12, Gazestruck veteran Beat 13, Albrecht's rescue Beat 17, Langley's reveal Beat 22), the Kathay and Langley tabs.

### Changed (proposals)
- Running order: First Stream -> van dump -> car chat -> run -> garage -> end of run -> Watcher 6 interview/Connection Lost -> Opiconsivia -> Keno's -> [Ty Ge coda, after the brawl] -> next morning: payout, debt, Debtobot -> slow stream -> Kathay tab.
- "Don't ride with crazy" rule: its setup (canteen) and turn (Day 3 pickup run, "ALWAYS GO WITH CRAZY!") are both cut, but the Kathay tab's "[New rule - always go with crazy]" needs them. Move setup to car chat (right after the soldier's "ARE YOU CRAZY?!"), turn to the end of the first run ("THAT. WAS. AWESOME!").
- Debt crunch + Debtobot -> next morning (hangover; payout lands overnight from the brawl clip; room for the shirt-hug beat). Still satisfies decisions 11-30 (between bar fight and Saving Kathay).
- Ty Ge's eye-ripping -> a quiet coda after the brawl empties the bar, not inside the brawl. Merges with Beat 13 (Gazestruck veteran): he says "They're not bugs!" here; P grabs his wrists / presses money on him -> phantom-pain spike (canon 04). Keeps the MC's kindness that Ty Ge repays later.
- Festival mechanism: Ty Ge as mock king orders Aysel to serve; she refuses -> crowd's "queen = slave" inversion -> Phobos "war dog" jeer -> flash -> her kick starts the fight. Phobos rumour may come from Kathay's banned show (gives Aysel's swing at Kathay a cause).
- Festival drink: satyrion (the Satyricon's aphrodisiac; soma is Vedic / Brave New World), or reuse the draft's "Tarsus Victory".
- Running-gag soldier: Stream 1 soldier = van dump = Langley's interview subject at Keno's. Candidate source text: Langley tab Unplaced "[Langley streams]" merc interview. Candidate identity: Medjed Pasha (canon 08, Free Bird Irregulars, four sons) to avoid a new character.
- Reading taken: "Chip walks her through an impromptu interview" = Langley interviews the soldier with Chip coaching (behind the lens, so she can speak fluently; stutters only in front of it).

### Still open (Wasu)
- Ty Ge's replacement eyes: Ministry optics with the AR (he sees the lie for one night -> rips it out) or plain sight? Canon 10 makes Tank the only character with clean eyes; canon 02 says nobody sees a beast with their own eyes. Also: surgery at a street festival, or clip-on optics?
- Ty Ge vs Albrecht: decisions 11-17 says Ty Ge hates Albrecht; "old friend" + merry night needs that hate to be the thing that returns. Answers "how Albrecht got Ty Ge's maths" (open) if they were colleagues. Who hears "I'm sorry, old friend": P (reads as grace) or only Chip's mic (evidence later)?
- Albrecht meeting P at the festival makes Beat 17 (Albrecht's rescue, "legitimism finally has a face") a second meeting. Needs Wasu's OK; canon 10 Tank-leg ruling still needed for "Tank's mods".
- Langley: canon 08 (Europa, mother dead, father Vigla space-side) vs the old interview (Terra, "Momma and Papa and I", "No" to anyone at home). She must not name Watcher 6 at the bar or Chip would connect the voice. Her wreck search: leave or AWOL (she's E-4)?
- Watcher 6 wreck over Lerna/Uz: the news line says "across the caldera" (Lerna is a regio) — reword. Once Uz is named on air, Kathay tab's "Uz? We're going to Uz?" becomes a callback; adjust P's line. Bridge: the wreck is why Kathay, Langley and the patrol are all in Lerna.
- Keno's draft leftovers: Aysel is the old corporate shill; miners wear "Albrecht-era Urania patches" (Albrecht is Melpomene; Urania was Ty Ge's employer — could make them Ty Ge's old colleagues).
- Numbers: "-1,000 of -100,000" vs Stream 1's $10,000 tax goal every five days and Keno's "Ministry takes eighty percent".
- Unchanged from above: D4rK spelling; Chip's own interview and Padre Rey homes; vehicles (Days 2-3 cut removes ol' Bertha and the pickup; car-chat turrets vs canon 10 / no gun on streams).

## Session 2026-12-03 (Wasu's answers to the review)

### WASU rulings
- Running-gag soldier = the Cycnus Company marine from the prophet scene (01_intro: Swan and Spear cloak, "N.Co. 9625" burned under the swan). He hauls Chip off the LZ in Stream 1, dumps her at the van, manhandles her at Keno's. (Wasu said "Cygnus"; the scene text says Cycnus.)
- Ty Ge: no eye-ripping. He looks at the brawl and laments (all that work and for what; what sort of people are you trying to save; better to leave things broken and live out the stagnant days, when everyone's an animal like this). The fight stops; everyone packs up and goes home.
- "Don't ride with crazy" is a player choice; the LN shows one possible MC. Earlier flag about relocating the rule is withdrawn.
- Albrecht's replacement eyes for Ty Ge are the same as everyone else's (the standard AR eyes).
- Rig: Wasu replaced the car-chat turrets with shields. Turrets come later and are point defence (anti-drone / anti-missile interceptors), never for killing. Settles decisions 2026-11-30 "the rig's gun".

### Done
- Gdoc (doc 1QdW9UXB..., via replaceAllText): Chip tab news line "still falling over Loki Patera" -> "still falling over Uz, in Lerna Regio"; "a slow rainbow across the caldera" -> "a slow rainbow across the sky"; Keno's "faded Albrecht-era Urania patches" -> "faded Melpomene patches". Kathay tab: P's "The first pioneer colony?" -> "The first pioneer colony? Where the Watcher came down?"
- D4rK spelling unified to D4rK-P4LaD1N in canon 05, docs/stories/Chip's Concert.txt, docs/stories/war-idol-ln-draft.txt. Project doc claude/concert_spec.md §5 still says D4rK-P4l1id4n (fix at the next decisions/pruning pass).
- Debt numbers proposed in chat (LN only; game wall amounts stay open): brawl clip grosses $16,500 -> Ministry's 80% leaves $3,300 -> $2,300 tops up the five-day contribution tax ($10,000, Stream 1) -> $1,000 to the loan -> loan was $100,000 but compounds 0.5%/day since signing, so ~$102,500 owed before the payment, ~$101,500 after: they paid a thousand and owe more than they borrowed. The Debtobot's fine print explains why.

### Still open
- Does Ty Ge keep the AR eyes after the festival? With them he sees what everyone sees; bears on "They're not bugs!" (Gazestruck veteran, Beat 13), which now stays a separate later scene.
- These rulings still need a claude/decisions.md entry (Project doc) at the next pruning pass; nothing written there this session.

### WASU rulings (2026-12-03, later)
- Ty Ge DOES rip his eyes out, at the climax of the lament that ends the brawl: he doesn't want to see that their sacrifices might have been in vain. Supersedes "No eye-ripping" above. Blind afterwards; not planned to see again (could happen). Keeps the blind-swordsman trope; other augments help him navigate. Settles "does Ty Ge keep the AR eyes".
- Swan and Spear company: Wasu meant Cygnus; scene text says Cycnus. Both can stand (proposal in handoff).
- Mechanical edits that move or rewrite lines go to Sonnet, not Haiku (mistakes there are costly). Haiku only for trivial find/replace.
- Full handoff for other agents: scratch/2026-12-03 handoff chip-timeline.md

## Session 2026-12-03 (Gemini 4 Neon — Wasu's answers + Chip tab reorder & tidbits)

### WASU rulings
- Per-arc numbering (`01.`–`10.` per tab) rather than continuous book-wide chapter numbers.
- Beat 13 ("They're not bugs!", Gazestruck veteran) stays its own separate scene; Ty Ge's Keno's lament + eye-ripping is separate (lament: all that work and for what / what sort of people are you trying to save / better to leave things broken and live out the stagnant days until everyone dies / what did we suffer on the battlefield for / was it worth losing our friends; rips out new AR eyes at the climax; blind swordsman trope going forward).
- Albrecht "Cao Cao" leg-fix happens at Opiconsivia (`07.`), and Tank did work on Phoroneus's leg eventually (canon §10 update still pending Wasu OK on Beat 17 reunion).
- Ty Ge vs Albrecht: love-hate; they worked together, and Ty Ge was caught in the crossfire as a soldier when Albrecht tripped his conspiracy.
- Langley: she's a merc, so she can come and go taking contracts as she pleases (optional future drama if her company didn't want her leaving, parked for now).
- Keno's brawl trigger: Ty Ge cogent & eloquent for one night stirs Aysel's ire (Albrecht–Terpsichore connection) → crowd mocks Aysel with Opiconsivia opposite-day logic ("queen = slave") → drunk soldier spills sour satyrion / soma / Falernian wine ("lap it up for me, dog!") → "slave war dog on Phobos" jeer → flashes her → Aysel kicks him in the groin → brawl erupts.
- Debt numbers ($16.5k gross -> 80% Ministry cut -> $3.3k -> $2.3k tax -> $1k loan vs compounding $100k) approved ("they sound fine to me").

### Done
- Backed up pre-reorder Chip tab JSON to `scratch/backup_gdoc_chip_2026-12-03_before_reorder.json`.
- Reordered live Google Doc Chip tab (`1QdW9UXBso-h3bhZ4nNmt3XYDHkKXyW6AaFJrSQ8rw5M`, tab `t.16hs052js5f5`) into `01.`–`10.` + `Parked / Old Cuts` (`Cake walk`, `The Canteen`, `Hangover Days`) + `Unplaced`; moved `Io Colony News` into `08. Keno's`. Verified 0 original paragraphs lost and 0 style leaks.
- Injected short inspiration tidbits and cleaned-up versions of Wasu's Aysel brawl & Ty Ge lament notes inside `=== ... ===` blocks in muted red (`#A33333`).

- Beat 17 ("Too Deep — Albrecht's Rescue" in Act 2): confirmed OK as a second meeting / reunion after Opiconsivia.
- Opiconsivia whisper ("I'm sorry, old friend"): settled — Phoroneus (and even nearby crowd members) hears it and interprets it as respect for old soldiers who fought under Albrecht after the invasion pushed him into the role.
- Distance units: use **klicks** (neutral between metric and imperial), not yards/miles.

### Still open
- Canon §10 (`docs/canon/10_props.md`) update for Tank working on the leg + logging today's rulings in `claude/decisions.md` (pending next pruning/commit pass).

## Session 2026-12-03 (evening, Segment A writing chat) — notes for later

### Done
- Canon §10 (staged, not committed — git has no identity on the agent side): the rig is **Arion** (Tank jokes Phaeton first, then names it Arion and burns it on the hull; Chip says Big Chip, P says Isabella). **Isabella** = P's Chaac Cheiro; P tipped Tank to the wreck, Langley salvaged its blast engine on a merc job; it now sits in Arion. chaac_run_spec.md line 120 updated to match. Stale `.git/stale-index-lock` can be deleted.
- Garage stream: stage-tag → narration rewrite in the Chip tab was STOPPED; the doc is unchanged. Rerun only if Wasu asks.

### Flag when writing the Langley portion (Segment B)
- Keep Langley as a hybrid (enlisted E-4 who mercs off-rotation): mirrors P's revenge enlistment, the satire (army underpays, soldiers moonlight), explains her access to the Chaac salvage, rotation explains her absences.
- AWOL idea, parked: her search for her father at the Watcher wreck in Lerna could run past her leave. Options: small/offscreen (docked pay); a ticking clock ("late" → "deserter"); wrong place, wrong time (a deserter at a classified crash site looks like a spy, suspicion on the crew); Chip's stream puts her face on the Feed with a timestamp. Her camera-shyness in the garage reads as hiding in hindsight. Alt: no AWOL — a merc contract takes her to Lerna.
- Her merc company: canon names none. Suggested **Vulkan Security** (she already says "Vulkan Security contracts…" at Keno's). Not decided.
- Open: Wasu said her father's Watcher duties weren't military (his military service was when younger); canon 08 and 15 say he is Vigla, military. Decide: ex-military civilian at the station, or civilian contractor inside the Vigla.

### Later the same evening (Segment A chat, cont.)
- Canon §10 also gained (staged, uncommitted): Tank breaks into Latin now and then (*Audentes fortuna iuvat*), from her father; P catches the famous tags and myth names, her Latin runs deeper.
- Garage (04): Langley drops the stutter when talking tech ("Cheiro blast engine, army surplus but Nemean refit"); she gives P a look (Chip just named him Nemean) and turns back to the engine. Langley wears unit stripes (red/orange) + a clear plastic cagoule with a Vulkan patch. Rank: E-4 has no in-world name yet; suggested *immunis* (not decided).
- Myth acronyms for gear (suggestions, not decided): PHTN (Phaeton-series blast engine — would make Tank's "Phaeton" joke a reading of the spec plate), PELTA (shield), TALARIA (boost), PITHOS (cap bank). One or two on the page; the rest in dossiers.
- Words: ~1,250+ added/rewritten in 01–04 since mid-afternoon (01–04 now ~2,430 words).
- Next: 05. End of the Run (X press → Isabella's engine + shield save them; rig name), then set up Opiconsivia and the paid interview offer.

## Heavy editing pass — 07 Opiconsivia (noted 2026-12-05)
The songs and the litanies share one form: **commands, call and response, pointing in opposite directions.** Aysel's march = the star commands the crowd ("Step when I tell you, turn when I say" / "Io! Terpsichore!"). The rite = the crowd commands the ruler ("KNEEL!", "Disrobe!", "What do you see?" / "A MAN!"). Same form, reversed direction: Opiconsivia's inversion carried by the verse. Lean into it in the heavy pass:
- **Already in the doc (red, with why notes, 2026-12-05):** the crowd's couplet after the sulfur cross ("Ash on his forehead, slag on his sleeves! / Kneel when we tell you, rise when we please!"), mirroring Aysel's opening couplet; its payoff before the vows ("E: JUNO! Are you pleased with him?" / "J: RISE!" / "Albrecht rises."). Wasu fixed "He focuses" → "Ty Ge focuses" himself.
- **Match the chant's beat:** "Io! Ter-psi-cho-re!" and "Have pity on thy city, Juno!" are both four-beat crowd stomps. Keep the litany's crowd lines on that stomp so the march sounds inside the prayer.
- **Consider one shared phrase** between Aysel's song and the Logothete's commands (e.g. Eirene borrowing "when I say"). Wasu's call.
- **Keno's (08) closes the loop:** the drunk throws Aysel's lyric back at her ("Dance when I tell you, dog!"): the same command form turned on her by the festival's logic.
- **07B, Chip's "War Idol", as the third answer:** Aysel commands the crowd, the crowd commands Albrecht, Chip does neither: call and response between equals, a crowd that sings *with* her. Gives her song its place in the pattern before its lyrics exist.
- **Game tie:** call and response is how the rhythm charts work (`claude/concert_spec.md`).
- **The recruiter (R:)** now spins Albrecht's whispered "Sorry… old friend" into doctrine and calls the omen ("HE'S CRIED!…WE'RE GOING TO GET OUR SKY!"): canon §13's "the recruiter quotes, Albrecht argues". Keep the omen on R:, not J:.
- **Litany source check (Wasu: fine as is):** the litany lines adapt an English translation of the Akitu prayer; reword further only if the source translation turns out to be modern.
