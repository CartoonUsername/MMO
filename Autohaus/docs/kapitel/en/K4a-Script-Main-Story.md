# Chapter K4a – Script of the Main Story "The Inheritance on Walbeker Strasse"

**Status:** 2026-11-28 · English version of `docs/kapitel/K4a-Drehbuch-Hauptgeschichte.md` · *Proposal (Claude), authorised under `CLAUDE.md`.*

**Rule for this file:** It mirrors the German script line for line: same scenes, same IDs, same speakers, same number of entries in the same order. `tools/baue_drehbuch.py` merges both into `daten/drehbuch.json` and refuses to build if they drift apart. Change the German first, then this file.

**Tone (World Bible §1):** grounded, warm, dry humour. Plain sentences someone with a six o'clock start would say. Things, not feelings. Each section ends on a number, a decision or a name. Proper names stay German (Walbek, Grauthal, Nordkranz, Hebebock); the player is addressed as "you" and has no fixed gender.

---

## Prologue – Monday, 1 October, Year 1 (`prolog`)

*The prologue is the introduction before Act 1. It takes under three minutes and can be skipped; everything it says is also found in the yard afterwards.*

### P1 · The Gate (`p_tor`)

**Dornegg Yard · 6:40 a.m.** *Four cars, seven spaces – and three gaps everyone driving past can see.*

*Drizzle on patched asphalt. The yard gate sticks at the bottom left; you have to lift it. Above the office the old sign: AUTOHAUS DORNEGG · SINCE 1974. The second O is just a screw now.*

*Across the street the light goes on in the bakery. A window slides open.*

**Elfi:** About time, {vorname}. That gate's been squeaking since April, I've heard it every morning. Since April it's been squeaking for nobody.
**Elfi:** Two rolls are on the house. The third one isn't, or you'll get used to it.

▸ "Thanks, Elfi."
▸ "I'll pay for all three."

**Elfi** *(after either answer):* And paint the gate. Everyone round here says so, just not out loud.

### P2 · The Handover (`s1_uebergabe`, first part)

**Flat above the yard · 7:05 a.m.** *The commute is fourteen steps long. That is exactly the problem.*

*Kitchen with an oilcloth. A plate with two slices of bread, already buttered. Greta stands at the window looking down at the yard, not at the door.*

**Greta:** Sit down and eat, {vorname}. The yard won't run away, it's been standing there for fifty-two years.
*She puts a bunch of keys on the table, the size of a fist.*
**Greta:** Gate, office, workshop, stores, showroom. The lift has no key, it has a trick. Bruno will show you.
**Greta:** Four cars downstairs. Your grandfather kept a folder for each one. In three of them he wrote something.

▸ "And the fourth?"
**Greta:** Car 4. The front says "sort out later". He sorted it out much later.

▸ "What should I do first?"
**Greta:** Look. Don't sell, look. Whoever sells first doesn't know afterwards what they sold.

*She counts the keys off with her thumb, once, and stops at an empty ring.*

**Greta:** One's missing. The one for the third filing cabinet.
▸ "Do you know where it is?"
**Greta** *(looks out of the window again):* Eat your bread.

*She doesn't say that she knows. The game doesn't say it either.*

### P3 · The Apprentice (`p_jonas`)

**Own workshop · 7:30 a.m.** *One lift for seven cars: that is the sum the first month teaches.*

*Loud music from a phone on the workbench. A young man in work trousers that are too big polishes a wing that is already shining.*

**Jonas:** Oh. Morning, {name_sie}. I'm Jonas, second year. I've already washed the blue one, it looks properly sick now.
**Jonas:** Haven't done the oil yet. Doing it in a sec.
▸ "Oil first, then wash."
**Jonas:** Yeah. Yeah, obviously. Your grandfather always said that too. Well: said.
▸ "Looks good."
**Jonas:** That's what I'm saying.

*A hint without words: the dipstick lies on the workbench, unused.*

### P4 · The Office (`p_buero`)

**Office · 7:50 a.m.** *The locked cabinet is where the main story begins.*

*Three grey filing cabinets. Two open. On the desk a pile: post, bank statements, a letter from the regional bank, four vehicle folders. On the wall, framed, in Walter's capitals:*

> YOU SELL A CAR TWICE:
> ONCE TO THE CUSTOMER AND ONCE TO THE NEIGHBOUR.

*The bank letter, top line:* Outstanding loan €38,000. Monthly instalment, interest running. *The statement underneath:* €{kasse}.

*The phone rings once and stops. On the display: Lindhafen. Lena.*

⟶ The work starts here: take the four folders, go out into the yard, inspect.

---

## Act 1 – The Pile on the Desk (`akt_1`)

**New rule:** buy, inspect, sell, settle – and the two numbers.

### 1.1 The Four Folders (`s1_mappen`, continuation of `s1_uebergabe`)

*Shown when the first vehicle folder is opened, once per car. It is Walter's handwriting, always in capitals.*

| Car | Folder, first page |
|---|---|
| Car 1 · Nirako Yurano, 2011 | "MINE. DON'T SELL BEFORE GRETA SAYS YES." |
| Car 2 · Vorlander Kurant, 1999 | "FIRST SERIES. NO CAVITY PROTECTION. TELL THE BUYER, THEN IT SELLS ANYWAY." |
| Car 3 · Valtor Orventa, 1991 | *Empty except for a date:* "1 JUNE 2006." *Not a word about it.* |
| Car 4 · Vorlander Veldo, 2010 | "PAPERS NOT COMPLETE. SORT OUT LATER. 11 MARCH." |

**Bruno** *(suddenly in the gateway, reading glasses on his forehead):* The folders. So he still kept them.
**Bruno:** On the Kurant you look front right under the sill. Not from above. From above every car lies.
▸ "And Car 4?"
**Bruno** *(coughs, longer than he needs to):* He got that one from a dealer out in the basin. Ask Greta.

⟶ Four visual inspections (`sichtpruefung_durchgefuehrt` ×4).

### 1.2 The Lift (`s1_hebebuehne`, extra scene)

*At the first visual inspection that needs the lift.*

**Bruno:** The trick. Pull the lever till it clicks, then back, then again. Two clicks. One click means: goes up and comes down on its own.
**Bruno:** Listen. *(He knocks on the Kurant, bottom right.)* Hollow. That's not metal any more, that's the memory of metal.
**Bruno:** You can sell it open about it. Costs you a few hundred. You can fill it, too. Costs you everything later.

### 1.3 The Man with the Plastic Folder (`s1_teichmann`)

*On the second game day, mid-morning, whatever the player is doing.*

**Dornegg Yard · Tuesday.** *A man in a work jacket stands next to Car 2. He isn't looking at any car. In his hand a clear plastic folder, a thermos under his arm.*

▸ "Can I help you?"
▸ "Looking for a particular car?"

**Teichmann** *(after either answer, quietly):* Teichmann. Rolf. Teichmann Roofing, Kranweg.
*He holds on to the folder and doesn't open it.*
**Teichmann:** Your grandfather shook my hand. I believed him. That's all I wanted to say.

*He leaves. He doesn't turn round at the gate.*

**Elfi** *(from the window, later that day):* Teichmann came to see you. He hasn't walked down this street in years. I'm not saying anything.

*Afterwards there is an index card in the office, added to by Greta in old handwriting: "Teichmann, Rolf. Estate car, May 2008. File ⟶ ?"*

### 1.4 The Letter with the Number (`s1_visitenkarte`)

*On the third game day, in the post.*

*An envelope in Nordkranz blue, watermarked paper. Not a flyer, a letter.*

> {anrede_brief},
>
> first, my condolences on the death of Mr Walter Dornegg. I saw him at two dealers' get-togethers. Both times he had the last word.
>
> Nordkranz Automobile is interested in acquiring the site at Walbeker Strasse 12. Our offer: **€240,000** for land, buildings and stock, including assumption of the loan with the regional bank.
>
> I know you have only just started. The offer won't stand forever, but for a while. Declining has no consequences. We are neighbours and will remain so.
>
> Kind regards
> Vera Halm, Regional Management North

**Decision `nordkranz_brief`** (from `quests.json`):

▸ `nordkranz_brief=hoeflich_ablehnen` **Decline politely.** *The player writes two sentences. The game shows them before they go:* "Thank you for the offer and the condolences. The yard stays as it is for now." *(Vera Halm remembers the tone.)*
▸ `nordkranz_brief=nicht_antworten` **Don't answer.** *The letter goes into the desk drawer with the bank statements. It stays there, in plain sight.*

### 1.5 The Two Numbers (`s1_kassenpruefung`)

*Triggered by `woche_abgeschlossen` after the first sale. Friday evening.*

**Office · 7:20 p.m.** *Lena comes in with a laptop bag that's too heavy and doesn't hang up her coat.*

**Lena:** I've got the half-eight train. Show me this week's receipts.
*She types. For a long time. Then she turns the laptop round.*
**Lena:** You've got {rohertrag_woche} gross profit. *(Example case: 2,700.)* Sounds good, doesn't it?
**Lena:** Now margin scheme VAT, nineteen out of a hundred and nineteen on the margin. Then the days on the lot, every day costs. Reconditioning. Warranty reserve. The instalment.
*Second number next to it.*
**Lena:** {betriebsergebnis_woche}. *(Example case: 320.)* That's not a profit, that's a tip.

▸ "So what am I doing wrong?"
**Lena:** Nothing. That's the worst part. The number is normal. Dealers live on one percent of turnover. Anyone who tells you otherwise is selling seminars.

▸ "Then I have to sell more."
**Lena:** Selling more means buying more means more days on the lot. You have to sell faster, not more. Learn the second number, {vorname}.

**Lena:** I'll do your books. For free. What I won't do is make them look nice.
*She gets up, takes her coat, stops in the doorway.*
**Lena:** Has Gran shown you the cabinet?
▸ "The key's missing."
**Lena:** Of course it is.

*From now on the evening view shows both numbers (reward `akt_1`). A cardboard sign hangs over the yard gate: UNDER NEW MANAGEMENT.*

**Elfi** *(the next morning):* "Under new management." Did you write that yourself? The N's backwards.

⟶ From here the completion of Act 1 applies: four inspections, two sales, one purchase, one week.

---
## Act 2 – The Gap in the Papers (`akt_2`)

**New rule:** read the history, find contradictions, commission a survey.

### 2.1 The Note (`s2_notiz`)

*Triggered by the first paperwork check on Car 4 (`papiere_geprueft`).*

**Office.** *Car 4's folder is thicker than the others. Inside:*
- *a purchase contract from 2019, seller a dealer from the basin, name only as a stamp, no accident declared;*
- *two service entries, then six years of nothing;*
- *a roadworthiness test from 2023 with no defects.*

*And loose in between, a carbon copy that doesn't belong here, yellow and soft with age:*

> KESSEL WORKSHOP · INVOICE 0418 · 14.05.2008
> Estate car, rear right, straightening jig, paint. Cash.
> Customer: W. D. for T.

*In the margin of the copy someone has written in ballpoint, in Walter's capitals:* "T. 2008 – NOT IN THE FOLDER."

*It's in a folder anyway. The wrong one.*

▸ "W. D. for T. – Walter Dornegg for Teichmann."
*The game opens a new file in the office:* **T. 2008.** *From now on it doesn't go away (world change `akt_2`).*

⟶ Find the gap in Car 4's service book (`historienluecke_gefunden`).

### 2.2 The Kitchen Table (`s2_kuechentisch`)

*Offered when the player goes up to Greta in the evening (rest evening, K5). Greta, level one.*

**Flat above the yard · Evening.** *Potato soup. The radio is on low, traffic news from the basin.*

**Greta:** In 1981 the yard was a field with a fence. Your grandfather sold the first two cars on bricks because he had no wheels.
**Greta:** Ask Mrs Pries from the care service if you need a customer who comes back. And Lenkeit if you need someone who tells you the truth about prices. He only lies about himself.

▸ "Who's Teichmann?"
**Greta:** A roofer. A good one. *(She gets up and fetches bread that's already on the table.)*

▸ "Tell me about Car 4."
**Greta:** He bought that one when he couldn't see properly any more. More soup?

▸ "What was Grandpa like as a dealer?"
**Greta:** Brilliant. He could sell an estate car to a man who wanted a convertible, and the man would thank him.
**Greta:** He hated paperwork. Paperwork was my job. Until 2019.

*At Car 4 and at Teichmann she changes the subject. That is the scene.*

⟶ Greta's customer file is in the office afterwards (leads to two old customers).

### 2.3 The First Survey (`s2_erstes_gutachten`)

*Triggered by `gutachten_beauftragt` for Car 4.*

**Grauthal test centre · Morning.** *Four vehicles ahead of you. Time to go through the papers once more.*

*Ilka Marosch, hi-vis vest over a jumper, cap. She says good morning and then nothing for twenty minutes. She measures, photographs, writes. The gauge beeps quietly at every panel.*

**Ilka:** Rear right.
*She turns the display towards the player.*
**Ilka:** Paint thickness rear right 310 micrometres. Factory is 120. Tailgate gap two millimetres wider than on the left. Spot welds on the wheel arch not original.
**Ilka:** Something happened there. Done properly, but something happened.

▸ "Is any of that in the papers?"
**Ilka:** Not in yours. Whether it goes in the sales contract when you sell it is your business. I write what I measure.

▸ "How expensive was the damage?"
**Ilka:** Back then or for your customer? Back then maybe two thousand. For your customer it's a question of whether they'll still believe you afterwards.

▸ "Can that be left out?"
**Ilka** *(packing up the gauge):* You can leave anything out. Then next time you hire someone else. And the time after that.

*She hands over the survey, six pages, fourteen photos. At the bottom, the "Remarks" field, one sentence:* Repair carried out professionally, not documented. Workshop probably local (jig marks, older type).

### 2.4 Thursdays at Seven (`s2_schalter`)

*At the first registration or change of keeper in the act.*

**Registration office · 10:38 a.m.** *Appointment 10:40. Counter 3 is still on 10:20.*

**Mila Brehm** *(looks at the form, then over her glasses):* The form is filled in correctly. It's just signed by someone who isn't registered. So, once more.
▸ "My grandfather signed that."
**Mila:** Exactly. He isn't registered any more. My condolences, {name_sie}. Do you have a dog?
*The player shakes their head.*
**Mila:** Shame. Dogs make waiting times shorter, for the people behind you.
**Mila:** I can't conjure up an appointment for you. But on Thursdays at seven nobody's here yet.

*From now on the calendar shows every Thursday: 7:00 registration office, no waiting area (reward `akt_2`).*

### 2.5 What Happens to Car 4 (`s2_wagen_vier`, decision `wagen_vier`)

*Triggered when the survey and the history gap are both found and the player puts Car 4 up for sale or closes the folder.*

**Office · Evening.** *Survey on the left, sales contract template on the right. Box 7 of the contract: "Accident damage according to seller: ☐ none ☐ as follows:".*

*Before the choice the game shows the sums, not a moral (guiding rule 5):*

| Route | What it costs | Who finds out |
|---|---|---|
| disclose | about €600 less revenue (K1, accident deduction) | the buyer and Ilka |
| wholesale | loss after K1 wholesale discount | nobody |
| conceal | nothing today | maybe everyone, later |

▸ `wagen_vier=offenlegen` **Disclose.** *The player ticks the second box and writes:* "Rear damage right, repaired professionally, Marosch survey attached."
**Ilka** *(phone call, two days later):* I hear you put my survey into the contract. Not many people do that. You'll get your next appointment in two days instead of two weeks. *(Hangs up.)*

▸ `wagen_vier=grosshandel` **Sell to wholesale.** *A collection truck comes in the morning. The driver signs without looking.*
**Elfi:** The grey one's gone. Get a good price? *(She doesn't wait for the answer.)*

▸ `wagen_vier=verschweigen` **Conceal.** *The player ticks "none". The survey goes into the drawer, next to Vera Halm's letter.*
*No comment from the game. The next morning Greta is standing in the office, looks at the drawer, says nothing and goes back upstairs.*
*[Consequence per `quests.json`: own deception in the save; if it comes out, Ilka is gone for good. Greta's third level waits for a later disclosure.]*

### 2.6 The Old Case (`s2_altlast`, event `altlast_entdeckt`)

*Triggered once the file "T. 2008" has been opened and Ilka's remark "workshop probably local" has been read.*

*The player lays the carbon copy next to the survey. Straightening jig, rear right, 2008. On Car 4: rear right, jig of older type, not documented.*

*The game writes into the yard chronicle, without judgement:*

> Two cars, twelve years apart, same damage, same workshop, no paper. Once is a mistake. Twice is a habit.

*Across the street, through the door of Bruno Kessel's workshop, you can see the old straightening jig under a tarpaulin.*

⟶ Act 2 is complete once the gap, the survey, the decision and the old case are all there.

---

## Act 3 – The Customer Who Comes Back (`akt_3`)

**New rule:** after-sales – complaints, warranty, reputation in the neighbourhood. The chain undercuts selectively.

### 3.1 The First Complaint (`s3_reklamation`)

*Triggered by the first `reklamation_eingegangen`. If the case involves a customer from Greta's file, Hanne Pries speaks; otherwise the customer with the same lines.*

**Dornegg Yard · Morning.** *A small car with a care-service sticker is parked at an angle in the gateway. Hazard lights on.*

**Hanne Pries:** Good morning. I don't need a pretty car. I need one that starts at six in January. This one doesn't start at half six in October.
**Hanne:** I've bought from your grandfather since 1996. I haggled too much every time and bought again every time. I'd like to buy again.

▸ "We'll look at it right away. You'll get a courtesy car in the meantime."
*(Warranty per K10; Hanne stays a regular, customer chain `nq_pries_*` is offered.)*
**Hanne:** Thank you. I'll tell the whole district. That isn't an offer, that's a threat.

▸ "The battery is a wear part."
*(Legally defensible; K10 decides the case by the burden-of-proof period.)*
**Hanne** *(after a pause):* Your grandfather sometimes said that too. To other people.

*Afterwards the after-sales file (function `akt_3`) has its first entry, with a date.*

### 3.2 The Price War (`s3_preiskampf`)

*Triggered by `rivale_aufgetreten(anlass=preiskampf)`, at the earliest three game days after Act 3 begins.*

**Nordkranz branch Walbek.** *300 metres away stand forty cars. From there you can't see your four.*

*Glass, blue flags, a coffee machine that says cappuccino. On the wall this week's days-on-lot as a big number: 31.*

`[if akt_1.nordkranz_brief = hoeflich_ablehnen]`

**Vera Halm** *(comes out of the glass office, puts her phone away before shaking hands):* You declined politely, {name_sie}. I'll remember that.

`[else]`

**Vera Halm** *(comes out of the glass office, puts her phone away before shaking hands):* You didn't answer. That's an answer too.

`[end]`

**Vera:** I'm telling you what happens from Monday so you don't hear it from your baker. Small cars and compacts, minus six percent. Ours, not yours.
▸ "Why are you telling me this?"
**Vera:** Because it'll be on the portal anyway. And because I don't lie when there's nothing in it.
▸ "That's below your margin."
**Vera:** Yes. I can hold that for four months. Can you?

*She walks the player to the door. Outside, more quietly:*
**Vera:** Your advantage is that you know the people. My advantage is that I don't need to.

*From now on Nordkranz is permanently one line above the yard on the listings portal.*

⟶ Buy two vehicles in segments Nordkranz isn't undercutting (`fahrzeug_gekauft` ×2): vans, classics, under €3,000.

### 3.3 The Right Question (`s3_schluessel`)

*Offered when the player takes the file "T. 2008" up to Greta. Greta, level three.*

`[if akt_2.wagen_vier = verschweigen and no later disclosure yet]`
**Flat above the yard.** *Greta opens the door, but not wide.*
**Greta:** I've got a headache. Come another time.
*The scene ends. It is offered again as soon as the player writes a known defect openly into a sales contract (`fahrzeug_verkauft` with disclosed defect). It then begins with:* "I heard you put the rust into the contract on the {modell}. Come in."

`[else]`
**Flat above the yard · Evening.** *Greta has the photo album on the table, closed. She was expecting the player.*

*Three questions to choose from. Any of them can be asked; only one opens the scene. The others get an honest answer that gives nothing away.*

▸ "Give me the key."
**Greta:** I'm seventy-four. Nobody gives me orders any more, you neither.

▸ "What's in the cabinet?"
**Greta:** Paper. What else would be in a filing cabinet.

▸ "Did you know?"
*A long pause. The radio is switched off.*
**Greta:** Yes.
**Greta:** In May 2008 he had Teichmann's estate car fixed at Bruno's, cash, no invoice to the yard. And then he sold it to Teichmann as if nothing had happened. We were in a bad way that year. The bank had called.
**Greta:** I saw it because I did the books. Cash isn't invisible to me.
**Greta:** He said: Greta, leave it. I'll sort it out. And I left it. For eighteen years.
*She pulls a cord out of her cardigan. On it, a small key.*
**Greta:** Teichmann said nothing for eighteen years. That doesn't mean it's gone.
**Greta:** You do it better, {vorname}. But don't do it for me. Do it for the yard.

*From now on the third filing cabinet stands open (world change `akt_3`).*

### 3.4 The First Letter (`s3_erster_brief`)

*Triggered by opening the third cabinet.*

**Office · Night.** *Hanging files sorted by year, up to 2019. Right at the front a brown envelope with no address. Inside, not a letter but an index card, Walter's capitals:*

> TEICHMANN. ESTATE CAR. 14 MAY 2008.
> DAMAGE REAR RIGHT. NOT TOLD.
> 2,900 BACK WHEN THE TILL ALLOWS IT.

*Nothing else in the envelope. No money, no receipt. Below it, in a different pen, added later:*

> THE TILL NEVER ALLOWS IT.

*At the very back of the cabinet, a second envelope, sealed, labelled:* "FOR WHOEVER TAKES THE YARD. DO NOT OPEN BEFORE THE OFFER." *It can't be opened until Act 5 begins. The game doesn't say so; the envelope is simply sealed.*

### 3.5 The Confession (`s3_gestaendnis`)

*Triggered when the player takes the index card over to the Kessel workshop.*

**Kessel workshop · Evening.** *Bruno hears the noise before you've described it.*

*Bruno is lying under a van. He sees the index card from below, reads it, doesn't come out.*

**Bruno:** Pass me the thirteen.
*He keeps working. Then he coughs, for a long time, and rolls out.*
**Bruno:** I fixed that estate car. I saw where it was going. I said nothing.
**Bruno:** Walter was my best man. You don't say anything against your best man. That's what I thought. Stupid sentence when you say it out loud.

▸ "And Car 4?"
**Bruno:** I did the Veldo too. 2019. I thought, this time he'll write it down. He didn't. I didn't ask. That's the same as saying nothing, just with more excuse.

▸ "Why are you telling me now?"
**Bruno:** Because you've got the card in your hand. And because I don't want the lad over there thinking this is normal. *(He nods towards the yard, where Jonas is locking the gate.)*

**Bruno:** I can tell you what I saw. What you make of it is your yard, {vorname}.

### 3.6 Settling with Teichmann (`s3_teichmann_loesung`, decision `teichmann`)

*Triggered once the letter and the confession are both there and the player visits the roofing firm on Kranweg (or asks Teichmann to the yard).*

**Teichmann Roofing · Midday.** *A yard with stacks of tiles, a van with a ladder. Teichmann drinks from his thermos. The plastic folder lies on the dashboard.*

**Teichmann:** You found the card. *(He doesn't look at it.)* I know what's on it. He told me once in 2010, at the snack bar. Two beers. Then never again.
**Teichmann:** I don't want money. I want one of you to say once that that's how it was.

*He opens the plastic folder for the first time. Inside, the 2008 contract and a second contract, 2009, Teichmann to a colleague, box "accident damage": none.*

**Teichmann:** I sold it on too. Without saying anything. To a colleague from Kranweg. He doesn't drive it any more, but he still lives there.
**Teichmann:** That's why I can't let it go. Not because of your grandfather. Because of me.

*The choice (from `quests.json`), with the sums first:*

▸ `teichmann=bezahlen` **Pay.** *(Cost €2,500.)* "Here's the money. More than the card says."
**Teichmann** *(takes the envelope after a long hesitation):* Thank you. *(He puts it in his jacket, not in the folder.)* So that's settled, then.
*He says it like a question. The follow-up quest "The Chain of Owners" is never offered.*

▸ `teichmann=anerkennen` **Acknowledge.** *(Cost €299: a service for Teichmann's van, at the yard, with an invoice.)* "That's how it was. My grandfather kept damage from you, and Bruno and Greta knew about it. I'll write it down for you, with the date, and sign it."
*The player writes three lines on yard letterhead. Teichmann reads them twice.*
**Teichmann:** I'll put that with the other papers. *(Into the plastic folder.)*
**Teichmann:** And I'll call the colleague. I've owed him that for seventeen years.
*Follow-up quest "The Chain of Owners" is offered. Customer flow in Walbek rises for 28 game days.*
**Elfi** *(the next morning):* Teichmann was in here. Bought two rolls and said everything's in order at Dornegg's now. Word for word: in order. I'm not saying anything.

▸ `teichmann=wegschicken` **Send him away.** "That was eighteen years ago. I wasn't there."
**Teichmann** *(puts the contracts back in the folder):* True. You weren't.
*He screws the thermos shut and walks to the van. The next morning Elfi has the sentence word for word. Teichmann's colleagues never buy at the yard again. Greta's third level can no longer be reached in this save.*

*Whatever the choice, the game writes a sentence into the yard chronicle (reward `akt_3`):*

| Route | Chronicle |
|---|---|
| pay | "Teichmann case: paid. More than the card asked, less than the question." |
| acknowledge | "Teichmann case: written down and signed. Eighteen years, three lines." |
| send away | "Teichmann case: not settled. The card is back in the cabinet." |

*Walter's motto in the office: with "acknowledge" it stays on the wall. With "send away" it is in the drawer the next morning. The game doesn't say who put it there.*

---

## Act 4 – The Rival (`akt_4`)

**New rule:** auction with an opponent and a limit; market information is a commodity.

### 4.1 The Hall (`s4_halle`)

*Triggered by the first trip to the auction hall (`auktion_betreten`).*

**Lindhafen auction hall · 8:10 a.m.** *Two hours' drive, eleven minutes of bidding for the car you wanted.*

*Neon light, the smell of diesel, a loudspeaker calling lot numbers. A man in a quilted jacket greets you with his chin and already has a crumpled catalogue in his hand.*

**Küll:** Küll. Matthias. I knew your grandfather. Never bid with a limit and was mostly right anyway. Don't copy that.
**Küll:** Three formats. Live: you see who's bidding. Blind: you see nothing and bid once. Buy now: price is set, first click wins.
**Küll:** Lot 114, compact, blind bid, went well up front. I'm telling you: it won't go under eight thousand.

▸ "What's the condition?"
**Küll:** Good question. Nobody here asks it first. *(He flicks through.)* Brakes at the back, new tyres. That's all it says.

▸ "What does this cost me?"
**Küll:** Commission. Two hundred and fifty flat, one percent on top. I'll do the first lot for free, because of your grandfather. *(Reward `akt_4`.)*

*The game now shows the K1 purchase limit for lot 114. The player sets the bid limit (`auktionslimit_gesetzt`).*

### 4.2 The Same Lot (`s4_gleiches_los`)

*Triggered at the first live lot that Nordkranz is also bidding on.*

*On the other side of the hall stands Vera Halm with a young buyer. She doesn't bid herself; she nods, he raises the card.*

*Bidding runs per K1 with the rules from `kanon.welt.rivale`: Nordkranz has a limit and stops there.*

`[if the player stops at their own limit and loses]`
*Vera looks across and nods once. No smile, a nod.*
**Küll** *(next to the player, quietly):* You stopped where you wanted to stop. She saw that. That's worth more than the car.

`[if the player wins, at or below their own limit]`
*The buyer lowers his card. Vera looks at her phone, then at the player, and nods.*

`[if the player goes over their own limit and wins]`
*Vera doesn't nod. She types something into her phone.*
**Küll:** Won. Congratulations. *(Pause.)* The invoice comes anyway.

### 4.3 The Drive Back (`s4_mitfahrt`)

*Offered when a purchased lot has to come to Walbek. Tarek, level two (K5), if the player has had two private evenings with him beforehand; otherwise as a reunion.*

**Walbek haulage yard · Evening.** *An articulated lorry with an empty trailer. A man with sunglasses pushed up in his hair, in November.*

**Tarek:** A mate's driving back empty to Lindhafen tomorrow anyway. Costs you a breakfast. Or I drive myself, then it costs you two.

*The drive back at night. Motorway, wipers, a radio station getting lost between two cities. The game shows no numbers, only the road.*

**Tarek:** Remember the bike on Drahtzieherweg? The one where you put the axle in backwards?
▸ "You held the bike."
**Tarek:** I laughed. Holding's something else.

*For an hour neither of them talks about cars. The game doesn't skip the hour, it fades it out: lights, exits, a service area.*

**Tarek** *(at the Walbek exit, quieter):* I don't like driving any more. Don't tell anyone.
▸ "What would you do instead?"
**Tarek:** Dunno. That's the problem.
▸ "Thanks for driving."
**Tarek:** Yeah. Sure. *(He looks out of the window.)*

*The second answer isn't wrong. It's just the one he expected.*

### 4.4 The Curve (`s4_kurve`)

*Triggered as soon as the liquidity forecast (core, `liquiditaetswarnung` or six-week forecast below threshold) tips for the first time – at the latest on the eighth game day of the act, as a first meeting.*

**Grauthal regional bank.** *Mrs Arlan turns the screen towards you. That isn't a good sign yet.*

**Sibel Arlan:** Your turnover is rising. Your cash is falling. That isn't growth, that's a shift.
*On the screen the cash for the next six weeks, a line that touches zero in week five.*
**Sibel:** Week five. That's when the instalment comes, and you'll have {fahrzeuge_ueber_56} vehicles over fifty-eight days on the lot.
**Sibel:** I can raise your credit line. I'm just telling you beforehand that you'll use it up.

▸ "What would you do?"
**Sibel:** Let two long-standers go, even at a loss. And buy nothing for a week. I'll tell you that once. The second time I won't say it, it'll be in the letter.

▸ "I'll manage."
**Sibel:** Everyone says that. I've seen four of them fail. I saved two of them. *(She turns the screen back.)*

### 4.5 Küll and the Phone (`s4_kuell`, decision `kuell_doppelrolle`)

*Triggered at the Zum Hebebock snack bar, after the second auction.*

**Zum Hebebock snack bar · Midday.** *At the next table someone from Nordkranz is talking too loudly.*

**Nordkranz buyer** *(to his colleague, over a currywurst):* … and Küll says Dornegg's lot never go over seven on compacts. So we just bid seven-two.

*At the last auction the player stopped at seven. Küll knew because the player told him.*

▸ `kuell_doppelrolle=pruefend_nutzen` **Use him, carefully.** *Keep hiring Küll, but only tell him what Nordkranz may know too.*
**Küll** *(next time, a week later):* You've been asking me more than you tell me lately. *(He grins.)* Good. Lot 233, I'll tell you something I won't tell them over there.

▸ `kuell_doppelrolle=offen_ansprechen` **Raise it openly.** "You work for Nordkranz too."
**Küll:** I work for everyone who pays me. Now you know, and that's why I don't lie to you either. *(Pause.)* Half commission for you from now on. Because you asked instead of talking.
*That same evening Vera Halm knows that the player knows.*

▸ `kuell_doppelrolle=fallen_lassen` **Drop him.** *No more calls to Küll.*
*From now on the player drives to the hall themselves: half a day's drive per auction. Küll greets them in the hall with his chin, like everyone else.*

### 4.6 The Old Offer (`s4_altes_angebot`)

*Triggered once the decision `kuell_doppelrolle` has been made. Lena invites you to the café.*

**Café Dorneblick · Afternoon.** *The phone rings here, and you have to decide whether to answer.*

*Lena sits with her back to the window. In front of her an envelope in Nordkranz blue, older than the one from Act 1.*

**Lena:** There's something I didn't say. I'm saying it now, before someone else does.
*She pushes the letter across. Date: 3 April. Three weeks after the funeral.*
> … we offer for the site at Walbeker Strasse 12 **€225,000** …
**Lena:** I called Vera Halm, not the other way round. Before you took over. Without asking Gran. Without asking you.
**Lena:** I wanted to know what it was worth before one of us turned out like Grandpa. And then you took over, and I put the letter in my bag.

▸ "Why are you telling me now?"
**Lena:** Because Küll talks. And because Vera's about to make you a new offer, and I don't want her telling you I'd already asked.

▸ "You'd have sold."
**Lena:** Yes. I'd have sold. That's not an excuse, it's a calculation. It was right in April. I don't know if it still is.

▸ "Thanks for telling me."
**Lena** *(looking at the table):* Don't thank me. I just didn't want to do what he did. Put something away and hope.

*The phone on the table rings. Nordkranz, Walbek.*

▸ Answer.
**Vera Halm:** Halm. I didn't mean to disturb you. I'd like to talk to you, not about buying. About something else. Next week, here at the Dorneblick, if you like. *(`rivalenangebot_erhalten`, person = `vera_halm`.)*
▸ Don't answer.
*Two minutes later a message with the same wording. Same event.*

**Lena** *(stands up, leaves money for both coffees):* If she shows you numbers, call me. Before you nod.

*From now on Vera Halm says hello in the hall. At the Hebebock, Nordkranz people talk about the yard.*

---

## Act 5 – The Offer (`akt_5`)

**New rule:** the big choice of route, franchise or independent. No good side and no bad side.

### 5.1 Franchise Instead of a Sale (`s5_angebot`)

**Café Dorneblick · Morning.** *Vera Halm is ten minutes early. Two coffees are already there. Her phone lies face down.*

`[if akt_1.nordkranz_brief = hoeflich_ablehnen]`

**Vera:** You wrote me two sentences back then. So I'm starting one step higher.

`[end]`

**Vera:** I don't want to buy the yard any more.
**Vera:** I'm offering you this: it stays your yard and carries our sign.
*A folder, blue, twelve pages. She opens it at page three, not page one.*
**Vera:** In-house finance, your customers get zero percent. Bulk buying, central advertising. In return: a fee on gross profit, days on the lot at most forty-five market days, nothing under three thousand in stock. And an audit first: average days on the lot under seventy.
▸ "Why not buy any more?"
**Vera:** Because a yard we buy becomes a pick-up point. Two staff, no workshop. I've got seven of those. I don't want an eighth.
▸ "What's in it for you?"
**Vera:** A region without a hole on Walbeker Strasse. And a site that can read vehicle histories. Nobody at ours can.

*Her phone vibrates twice on the table. She doesn't turn it over. Small print on the spine of the folder:* Head office template, signature by month end.

**Vera:** Take your time. *(She says it as if it costs her something.)*

*The offer doesn't expire (guiding rule 3). If the player waits past the end of the month, Vera says at the next meeting:* "I'd have liked it last month. Now my head office has it on the desk. The offer still stands."

⟶ Prepare two routes, both optional: for the audit, bring average days on the lot under 70 market days (`mittlere_standtage` ≤ 70), or pass the "Certified House" inspection (`zertifizierung_geprueft`).

### 5.2 The Sums (`s5_zahlen`)

**Office · Evening.** *Lena has both screens on. Blue on the left, grey on the right.*

**Lena:** I've worked out both routes. With fee, without fee, with in-house finance, without. Based on your last twelve weeks.
*Two columns. The bottom line, "operating result per week", side by side:* Franchise €{wochenergebnis_franchise} · independent €{wochenergebnis_unabhaengig}.
**Lena:** The difference is smaller than either of us thought. Much smaller.
**Lena:** Franchise is safer. The finance brings you customers you wouldn't get otherwise. But Vera counts in days on the lot, and then you count in days on the lot too, whether you want to or not.
**Lena:** Independent is more expensive in a bad month and better in a good one. And Nordkranz stays three hundred metres away and cuts prices whenever it likes.

▸ "What would you do?"
**Lena:** In April I'd have told you. *(She half closes the laptop.)* Now I'm telling you: both work. The number doesn't decide it. That's new for me.

▸ "And Gran?"
**Lena:** Gran only wants nobody to be lied to. That works with either sign. Or with none.

*The effects of both routes are rules in `quests.json`; the columns in the game are calculated by the core from the save. Target per K4 §3.6: both routes within ±5 % of each other in weekly profit.*

### 5.3 Two Branches (`s5_bank`)

**Grauthal regional bank.** *Sibel Arlan is drinking tea. This time the screen stays turned towards her.*

**Sibel:** I'm not allowed to tell you what other customers are planning. You know that.
**Sibel:** I'll only tell you how I'd calculate in your place. *(She writes a number on her paper pad and turns the pad over.)* Calculate with two branches, not one.
▸ "Nordkranz is building a second one?"
**Sibel:** I said how I would calculate. That's all I said.
**Sibel:** With franchise, the chain finances your customers, not me. Independent, I arrange it, more slowly. I can stand behind both. I don't say that to everyone.

### 5.4 The Second Letter (`s5_zweiter_brief`)

*The sealed envelope from the third cabinet can be opened once Act 5 begins. The game doesn't remind you; the envelope has been lying visibly on the desk since Lena was in the office.*

**Office · Night.** *The yard is dark, only the lamp over space 7. The envelope, Walter's capitals, blue ballpoint, pressed harder in two places.*

> FOR WHOEVER TAKES THE YARD.
>
> IF YOU'RE READING THIS, SOMEONE HAS MADE AN OFFER. THERE'S ALWAYS ONE.
>
> IN 1981 I BOUGHT A FIELD WITH A FENCE. IN 2008 I SOLD A MAN AN ESTATE CAR THAT HAD BEEN STRAIGHTENED AT THE REAR RIGHT, AND DIDN'T SAY. BOTH WERE ME.
>
> I THOUGHT I'D SORT IT OUT WHEN THE TILL ALLOWED IT. THE TILL NEVER ALLOWS IT. YOU KNOW THAT BY NOW.
>
> I'M NOT WRITING TO TELL YOU WHAT TO DO. FOR FIFTY-TWO YEARS I TOLD PEOPLE WHAT TO BUY. ONCE IT WAS WRONG. ONCE THAT I KNOW OF.
>
> SELL THE YARD IF THE NUMBERS SAY SO. KEEP IT IF THE PEOPLE SAY SO. IF THEY SAY DIFFERENT THINGS, ASK GRETA. SHE HAS THE NUMBERS AND THE PEOPLE.
>
> THE SIGN OVER THE GATE HAS HUNG CROOKED SINCE 1994. I LEFT IT THAT WAY SO PEOPLE STOP AND LOOK.
>
> W.

*No comment from the game. Under the letter, in the envelope, is a photo: the 1994 sign, crooked, and below it a man sitting on a stack of winter wheels.*

`[if akt_3.teichmann = anerkennen]`

*Someone has added something to the back of the photo later, in pencil, in Greta's handwriting:* "Teichmann is settled. On {datum_anerkennung}."

### 5.5 The Choice (`s5_wegwahl`, decision `wegwahl`)

*Offered once the offer, the sums and the letter have all been seen – or, without the story, from rank 2 with a Nordkranz offer (`ohne_geschichte_ueber`).*

**Dornegg Yard · Early morning.** *Fog. Across the street the light goes on in the bakery. Two papers on the desk: Vera's blue folder, page twelve, signature box. Next to it the trade guild's application form "Certified House".*

*The game shows both columns once more, without a recommendation, without a colour for right or wrong:*

| | Franchise | Independent |
|---|---|---|
| Sign | Nordkranz blue | "Autohaus Dornegg – Certified House" |
| Finance | in-house, zero percent | arranged through the regional bank |
| Buying | bulk lots through the chain | yourself, auctions, contacts |
| Ties | fee on gross profit, 45 market days, nothing under €3,000 | none |
| Nordkranz | superior and ally | rival with respect |
| Classics circle | no tips until the classics certificate | open |

▸ `wegwahl=franchise` **Franchise.** *The player signs page twelve.*
**Vera** *(on the phone, an hour later):* Thank you. *(Pause.)* I'll tell you one thing I don't tell anyone else: in your place I'd have thought about it for a long time. *(Hangs up.)*
**Greta** *(at the window as the player comes upstairs):* Blue. *(She nods.)* As long as nobody lies. That isn't in any contract.
**Elfi** *(the next morning, as two people in blue measure up the sign):* Well, at least the gate's getting painted now.

▸ `wegwahl=unabhaengig` **Independent.** *The player fills in the guild form and puts Vera's folder back in the blue envelope.*
**Vera** *(on the phone):* Shame. Really. *(Pause.)* Then I'll see you at the auction. I'll keep bidding with a limit. I hope you will too.
**Greta:** Your grandfather would have done exactly the same. *(Pause.)* Not because of the sign. Out of spite. Don't you do it out of spite.
**Elfi:** Certified House. Do I have to write that on the bread bags now? I'll do it. I'm not saying anything.

*The yard sign changes for good (world change `akt_5`). Either way the crooked old sign comes down. Jonas asks if he can keep it.*

▸ "Yes."
**Jonas:** Seriously? I'm hanging that in the wash bay. Crooked.

---

## Act 6 – Reckoning (`akt_6`)

**New rule:** consequences of the choice in the first quarter after it; quarterly goals as the structure after the story.

### 6.1 The Call (`s6_zentrale`)

*Triggered in the second month after the choice. Vera calls, on either route, in the evening, from a car park – you can hear rain on a car roof.*

`[if wegwahl = franchise]`
**Vera:** Halm. Have you got five minutes? I haven't, but I'm taking them.
**Vera:** Head office is cutting my region. Four sites go to Lindhafen-South. Walbek stays with me because your days on the lot are the best in the region. *(Pause.)* That wasn't the plan. I had you down as a filler site.
**Vera:** Next week someone from head office is coming and wants to lower the floor to two and a half thousand and raise the fee. I'll say no. For that I need your numbers. The real ones, not the nice ones.
▸ "You'll get them."
**Vera:** Thank you. *(Pause.)* Your grandfather would have given me the nice ones.
▸ "Why are you helping me?"
**Vera:** My uncle had a yard like yours. A chain bought it in 2011. Afterwards I learned which side you survive on. *(Pause.)* I just wanted to stand on both, once.

`[if wegwahl = unabhaengig]`
**Vera:** Halm. I'm not calling as Nordkranz. Or I am, but not like that.
**Vera:** Head office has approached Lenkeit. Twelve spaces in Grauthal-Mitte. He's done the sums. His pension depends on it. *(Pause.)* He'll ask you before he signs. If he doesn't, I'll wonder why I'm telling you this.
▸ "Why are you telling me this?"
**Vera:** Because I know Lenkeit's numbers and not yours. And because I prefer a market with two yards and a chain to one with a chain and two pick-up points. That's not in any target.
*The open thread `nq_lenkeit_zwoelf_plaetze` becomes visible, playable from the rank of franchise partner.*

### 6.2 Numbers for the Paper (`s6_portrait`, decision `derya_portrait`)

**Office · Afternoon.** *Derya Kolbe, denim jacket, recorder on the desk, notepad with an elastic band. She photographed the price tags in the yard before she knocked.*

**Derya:** I've spoken to four dealers. Three say history is a side issue. What do you say?
**Derya:** And then I've got this. *(She puts down a printout: days on the lot from the listings portal, the yard against Nordkranz, twelve weeks.)* You're at {mittlere_standtage} days, the chain at thirty-one. How do you explain that to your readers? I mean: mine.

`[if akt_3.teichmann = anerkennen]`

**Derya:** And a roofer from Kranweg told me a story that I won't write if you don't want me to. He wanted me to know it.

`[end]`

▸ `derya_portrait=buecher_offen` **Open books.** *The player shows the two numbers, gross profit and operating result, twelve weeks, the bad ones too.*
**Derya** *(writes fast, then slowly):* One percent of turnover. Nobody writes that. *(Pause.)* I'll write it.
*The article appears three days later, announced the evening before (R10 §M.5): "What's left of a car – a yard in Walbek does the sums." Effect like a press report per K6.*

▸ `derya_portrait=nur_erfolge` **Only the successes.** *The player shows the three best sales and the certificates.*
**Derya:** Nice. *(She doesn't switch the recorder off.)* And the other forty-eight?
*She checks. The article names the gap, factually, without malice. Customer flow stays the same; the trade reputation axis drops.*

▸ `derya_portrait=ablehnen` **Decline.** "I'd rather not comment."
**Derya:** If you say nothing, I'll write that too. "Declined to comment" is a sentence readers understand.
*That exact sentence appears in the article. No further consequence.*

*In all three cases, as she leaves:*
**Derya:** Nordkranz has offered me a job. Press office. *(She pulls the elastic band over the notepad.)* I haven't said no yet. You should know that before you read the article.

### 6.3 The Framework (`s6_rahmen`)

**Grauthal test centre.** *Four vehicles ahead of you. Time to go through the papers once more.*

`[if akt_2.wagen_vier ≠ verschweigen and the player never concealed a survey]`
**Ilka:** I've brought you something. *(A contract, two pages, no small print.)* Framework contract. Surveys at a fixed rate, appointment within two days, and I'll take Jonas along to watch, if he wants.
**Ilka:** In spring I had two months without a dealer job. You don't know that, and it stays that way.
▸ "Thank you."
**Ilka:** Don't thank me. You put my survey into a sales contract. That's the whole reason.

`[if the player concealed a survey and it came out]`
**Ilka** *(packing up the gauge before the player says anything):* I don't have time for the yard any more.
**Ilka:** I write what I measure. What happened to my paper after that was your business. You made your choice. Now I've made mine.
*She leaves. From now on surveys cost double, from worse people (K4 §6, irreversible).*

`[if concealed, but it never came out]`
**Ilka:** Appointment is Thursday. *(She measures, she doesn't talk.)*
*No framework contract, no withdrawal. Ilka stays a surveyor who works and knows nothing. The game doesn't say whether that's luck.*

### 6.4 The Last Page (`s6_chronik`)

*Triggered by `quartal_abgeschlossen` after the choice. The last scene of the main story.*

**Flat above the yard · Sunday afternoon.** *Sunday is closed. Coffee, cake from Elfi. Greta has opened the photo album at the last page. Next to it a fresh photo: the yard seen from across the street, taken from Elfi's window, with the new sign.*

**Greta:** The first page is from 1974. One parking space and an Opel we couldn't afford.
**Greta:** The last one was empty. I kept it for whoever took the yard. I didn't know if anyone would come.

*She sticks the photo in. Four corners, carefully. Underneath she writes one line with a fountain pen, in small bookkeeper's handwriting.*

*[What it says is the epilogue piece `eb_greta` (below).]*

**Greta:** There. *(She doesn't close the album.)* Now you'll have to start a new one, {vorname}. Elfi has them in the shop, third drawer, between the candles. I don't know why she keeps them there.

*The main story ends here (`epilog_erreicht`). The game goes on.*

---

## The Two Endings (`enden`)

*The epilogue is shown after `s6_chronik`: one text, in the yard, over a still image. It is put together from the ending text of the route and the six pieces, in this order: route · Teichmann · Ilka · Jonas · Tarek · honesty · Greta. No number in it is estimated; each comes from the save.*

### Ending A – Blue on Walbeker Strasse (`ende_franchise`)

> The yard is safer, and smaller in spirit.
>
> The sign is blue, the gate is painted, and finance is now handled by a department in Lindhafen that has never seen the customers. You sell faster than any Dornegg before you: {mittlere_standtage} market days on average, the target is 45.
>
> Anything under 3,000 euros goes to the wholesaler, even when you know who would have needed it. Once a month you send the real numbers to Lindhafen-South.
>
> Vera calls when head office pushes. You are the site she defends.

### Ending B – Certified House (`ende_unabhaengig`)

> The yard is riskier, and better known.
>
> Over the gate it says "Autohaus Dornegg – Certified House", hung straight this time. Nordkranz is three hundred metres away and one line above you on the portal. In a bad month you notice. In a good one too, just differently.
>
> The customers who come to you ask for the folder before they ask for the price. Norbert Sahm has given you the first find list: three tips, two useless, one very good.
>
> Everyone in the neighbourhood knows whose car that was.

### The Epilogue Pieces (`epilog_bausteine`)

**`eb_teichmann` – The Teichmann case (from `akt_3.teichmann`)**

| Route | Sentence |
|---|---|
| acknowledge | In spring Rolf Teichmann re-roofs the Kessel workshop. He takes no money from Bruno, only the drinks. |
| pay | Rolf Teichmann waves when he drives past. He never stops. |
| send away | Rolf Teichmann takes a detour via Kranweg so he doesn't pass Walbeker Strasse. Elfi says so, and she says it to everyone. |

**`eb_ilka` – Ilka Marosch (from `akt_2.wagen_vier` and every concealed survey)**

| State | Sentence |
|---|---|
| Framework contract | Ilka Marosch has bought a second gauge and pressed it into Jonas's hand. "Rear right," she says. "Always rear right first." |
| Withdrawal | Surveys are now done by an office from Lindhafen. They cost double and take nine days. Ilka Marosch is sometimes seen at the test centre. She doesn't say hello. |
| Neither | Ilka Marosch comes on Thursdays, measures and leaves. She knows nothing. You do. |

**`eb_jonas` – Jonas Wiegand (from `nq_jonas_pruefung`)**

| State | Sentence |
|---|---|
| with certificate | Jonas passed the exam at the second attempt. The certificate hangs in the wash bay, next to the crooked sign. Last week he contradicted you for the first time. He was right. |
| without certificate | Jonas is still washing. He does the oil first now. Whether he'll try the exam again he hasn't said, and you haven't asked. |

**`eb_tarek` – Tarek Sonnberg (from `nq_tarek_lehrzeit` and K5)**

| State | Sentence |
|---|---|
| at the yard | Tarek does the deliveries now, no more articulated lorries. He sleeps in the same bed every night. He says that's the strangest part. |
| on the road | Tarek is driving again. Every eleven days he turns up at the yard unannounced and eats at Greta's. Nobody asks him about a transport any more. |
| unreachable | Tarek's number still exists. He doesn't answer. Elfi says he was seen in Lindhafen, with a lorry that wasn't his. |

**`eb_ehrlichkeit` – Honesty rate (share of known defects disclosed, from the log)**

| Band | Sentence |
|---|---|
| over 90 % | Of {verkaeufe} cars you sold {offengelegt} with everything you knew. In Walbek they say: at Dornegg's it's in the contract. |
| 60 to 90 % | Of {verkaeufe} cars you sold {offengelegt} with everything you knew. Only you know about the others. |
| under 60 % | Of {verkaeufe} cars you sold {offengelegt} with everything you knew. The till hasn't noticed. Not yet. |

**`eb_greta` – Greta's last album page (from Greta's relationship level)**

| Level | What is written under the photo |
|---|---|
| 3 | "The yard. With papers." |
| 2 | "The yard. Onwards." |
| 1 or 0 | *Nothing. The photo is stuck in, the line underneath is empty. Greta has put the pen down next to it.* |

### After the Story (`nach_der_kampagne`)

*The morning after the epilogue. The game returns to the normal day.*

**Elfi** *(from the window):* And now? Is that the end of the story, or is there more?
▸ "Now we trade."
**Elfi:** Well then, {vorname}. Two rolls. You pay for the third.

*In the office lies Lena's first quarterly report, ordered by nobody. On top, a note:*

> First quarterly goal? Suggestion: days on the lot under {ziel_standtage}. Or something of your own. – L.

*From now on the game is carried by:*
- **Quarterly goals, each with one new rule** (K3, K8).
- **The open threads:**
  - Lenkeit's twelve spaces (`nq_lenkeit_zwoelf_plaetze`, from franchise partner);
  - Sibel's hint about Seegrund (`nq_sibel_andeutung`, from specialist dealer);
  - the coupé series around Car 3 (`nq_coupe_*`; Walter's empty folder dated 1 June 2006 is where it starts);
  - Paula's framework contract.
- **Nordkranz** remains a market force with the same rules, and Vera calls.
