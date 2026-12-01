# Chapter K4b – Script of the Side Quests

**Status:** 2026-11-28 · English version of `docs/kapitel/K4b-Drehbuch-Nebenquests.md` · *Proposal (Claude).* Mirrors the German line for line (same rule as K4a). Characters without a canon entry stay unnamed: the widow, the son, the pensioner, the granddaughter, the collector, Jonas's mother, the colleague, the customer.

---

## Procurement Jobs (`art_beschaffung`)

### The Wedding Car (`nq_hochzeitsauto`)

**Trommer bakery · 6:10 a.m.** *Elfi has already packed the bag of rolls and holds on to it until she's finished talking.*

**Elfi:** My daughter's getting married in June. In Lindhafen, with a hall. The two of them want a convertible, light coloured, and afterwards it's to be their summer car. Eight and a half thousand, that's all they've got. And it has to last, or I'll hear about it till their silver wedding.

▸ "When should I buy?"
**Elfi:** You're the dealer. I just bake.

⟶ Take the brief, find and inspect a convertible, sell it with disclosure.

*First decision `zeitpunkt`, with the search order:*

▸ `zeitpunkt=winter` **Buy in winter and keep it until May.**
*Cheap to buy. The convertible stands under a cover for about twenty game days; storage costs run per K1.*
**Elfi** *(in February, at the window):* Is that my wedding car over there under the blanket? I'm not saying anything.

▸ `zeitpunkt=fruehjahr` **Buy in spring, when there's plenty of choice.**
*More expensive to buy, right in convertible season; hardly any storage costs.*

*Second decision `modellwahl`, when two offers are on the table:*

*Two offers: a shiny Torrek Serafel, cheaper, and a Torrek Grevin.*

**Bruno** *(looking at the Serafel):* The roof. Listen to the linkage creak. That series has a mechanism that gives up in the second summer. In the first, if they're unlucky.

▸ `modellwahl=grevin` **Take the Grevin and explain it to the couple.**
**Elfi:** The dearer one? And you tell me why, too? *(Pause.)* I'll pass that on. That the yard talks people out of things when it has to.

▸ `modellwahl=serafel` **Take the Serafel, disclose the trap, adjust the price.**
*The contract has a sentence about the roof mechanism. If the roof breaks in the first summer, the yard is covered.*
**Elfi:** If it's in there, it's in there. Your grandfather used to say that. Sometimes.

▸ `modellwahl=serafel_still` **Take the Serafel and say nothing.**
*Not a word in the contract. If the roof fails, the whole neighbourhood hears it word for word from Elfi, and she never recommends the yard again.*

*After the sale, in June, a photo goes into the yard chronicle: the couple in the convertible outside the hall in Lindhafen, roof down.*

### The Cheap Car (`nq_hanne_billig`)

**Dornegg Yard · Morning.** *Hanne Pries, bunch of keys on her belt, a note with measurements in her hand. She looks into a boot first.*

**Hanne:** A new carer starts on Monday and has no car. I've got three and a half thousand. And one condition: it has to start at six in January.
**Hanne:** She does twelve rounds a day, all in Walbek and Seegrund. She has to park in driveways where nobody has room.

⟶ Find out the needs, check battery, starter and cold start, negotiate with Hanne.

*Decision `nachlass`, at the negotiating table:*

**Hanne:** Two hundred off and I'll tell the whole district. That's my offer, and it's a good one.

▸ `nachlass=annehmen` **Accept.**
**Hanne:** Thank you. Next time I'll bring a colleague.

▸ `nachlass=winterraeder` **No discount, but winter wheels from Jandt thrown in.** *(€180 outlay.)*
**Hanne** *(does the sums on her note, for a long time):* Winter wheels cost more than two hundred at Jandt's. *(She nods.)* Well worked out. By you, not by me.

▸ `nachlass=hart_bleiben` **Stand firm.**
**Hanne:** Fine, then. *(She signs.)* I'll still buy. But I won't tell anyone until next month.
*The second stage of the chain moves back by a month.*

### The Reliable Car (`nq_hanne_zuverlaessig`)

**Dornegg Yard · Afternoon.** *Hanne arrives with a younger woman in work clothes. Two service cars sit on the tow truck behind them.*

**Hanne:** This is my colleague. Those two back there can't be saved. I need two that can.
**The colleague:** At ours they say what's wrong with the car is written down here. Is that true?

⟶ Take one of the old service cars in part exchange, deliver two reliable small cars.

*Decision `altwagen`, after inspecting the second old car:*

*The second old car: chassis rail rotten through, gearbox loud. Scrap value.*

▸ `altwagen=ehrlich` **Say honestly that it's only worth scrap.**
**Hanne** *(sits on the edge of the desk):* Scrap. *(Pause.)* Then I'll tell you something. We're not doing well. Two insurers pay late, and I've got eleven staff. That's why I haggle like this.
*Hanne tells how things really stand at the service. That's the door to the framework contract.*

▸ `altwagen=schoenrechnen` **Credit it at 300 euros and hide it in the price.**
*The contract looks friendly. A week later Hanne does the sums.*
**Hanne** *(on the phone, politely):* I've worked it out. Thank you for the cars. *(Hangs up.)*
*The framework contract is never offered.*

### The Framework Contract (`nq_hanne_rahmenvertrag`)

**Office · Morning.** *Hanne Pries with a folder in which every vehicle of the service has its own page, with mileage and workshop dates.*

**Hanne:** Three vehicles, fixed servicing, one dealer I trust. I know you won't get rich on it. I also know you'll have work on the lift every month.

⟶ Price an offer for three vehicles plus servicing, deliver, do the first service round.

*Decision `zahlungsziel`, at the signing:*

**Hanne:** One more request. Thirty days to pay. The insurers pay late, I can't do it any other way.

▸ `zahlungsziel=gewaehren` **Grant it.**
**Hanne:** Thank you. I won't forget that.
**Sibel** *(at the next appointment, looking at the curve):* You've given thirty days' credit. To a care service. I can see it here, in week three.

▸ `zahlungsziel=ueber_bank` **Have it financed through the regional bank.**
**Hanne:** With interest. *(She signs.)* That's all right. That's correct. *(She thanks you anyway, a little shorter than usual.)*
*The yard gets the commission per K1. Hanne is a little cooler.*

*Afterwards carers from the service come to the yard as private customers (within the K1 cap on customer flow).*

### Paula Renk's Fleet (`nq_paula_flotte`)

**Renk building yard · 7:15 a.m.** *Paula Renk, hi-vis jacket, clipboard, walking as she talks. Behind her eleven vans, three of them with chalk marks on the windscreen.*

**Paula:** Four identical vans, by the 14th, one invoice. Sixty days to pay, I don't negotiate on that.
**Paula:** I don't care what colour. I do care whether one's standing here on the 15th. There's a bonus in the contract for on time.

⟶ Weigh 60 days of tied-up capital against the margin, buy four identical vans, prepare them for the roadworthiness test, deliver.

*First decision `finanzierung`, after Lena's sums:*

**Lena** *(on the phone):* Four vans, sixty days. That's a hole in the till the size of two monthly instalments. Just saying.

▸ `finanzierung=rahmen` **Ask Sibel for a higher credit line.**
**Sibel:** I can raise your credit line. I'm just telling you beforehand that you'll use it up. *(She says it once, not twice.)*

▸ `finanzierung=absagen` **Deliver only two and say so openly.**
**Paula:** Two. *(She writes it on the clipboard.)* No bonus, then. But you told me beforehand. I'll remember that.

*Second decision `rahmenvertrag`, after delivery:*

**Paula:** I'm offering you the whole fleet. Servicing, replacements, swaps. Sixty days as always.

▸ `rahmenvertrag=annehmen` **Accept: steady work, tied-up capital.**
**Paula:** Good. Thanks. *(An honest thanks, short.)*
*Paula becomes a regular with sixty days to pay. If her building work collapses, the cancellation comes without warning from her, but with warning from Sibel.*

▸ `rahmenvertrag=ablehnen` **Decline: freedom with empty weeks.**
**Paula:** Fine too. Then I'll buy one at a time when it suits. *(She never asks about a framework contract again.)*

---

## Rescues (`art_rettung`)

### His Mother's Car (`nq_jonas_mutterauto`)

**Immen scrapyard · Morning.** *The certificate of destruction is the last page in a car's history.*

*An old Vorlander Kurant with a test failure report under the wiper. Jonas stands next to it and kicks a tyre, not hard.*

**Jonas:** Failed its test. My mum needs it for the night shift, there's no bus at that time. I said I'd ask. So: I'm asking.

⟶ Inspect the car at Immen's, plan the repair, get it through the retest.

*Decision `reparatur`, after the diagnosis:*

**Bruno** *(knocks on the sill underneath):* Rotten through. Doing it properly: nine hundred. Patching: three hundred and fifty, holds two years, then it's back.

▸ `reparatur=richtig` **Do it properly: his mother pays for the parts, the yard does the labour.**
**Jonas:** Seriously? *(He is quiet for a while, which he never is otherwise.)* Then I'll do the work properly. Like, really properly.
*From now on Jonas works more carefully; his error rate drops measurably (K10, work history).*
**Jonas's mother** *(a week later, in the gateway with a cake):* He explained to me what a sill is. Twice. I understood it the first time, but I let him talk.

▸ `reparatur=flicken` **Patch it and say openly that it'll hold for two years.**
**Jonas:** Two years is fine. In two years I'll have passed the exam. *(He says it as if it were certain.)*
*A stopgap with disclosure; in two game years the car comes back.*

▸ `reparatur=ablehnen` **Decline: not worth it.**
*The car is scrapped. Jonas says nothing. The next day he's late.*

### The Barn at Schartenhof (`nq_scheune_schartenhof`)

**Oberdorne classics hall · Afternoon.** *Everyone here knows whose car that was. Nobody tells you on your first visit.*

**Norbert:** The car stood in the barn at Schartenhof. Deregistered in 1994, nothing since. A Berghauer Trutz, last series. The son wants it gone, and on Friday the scrap man comes.
**Norbert:** I'm not saying no. I'm saying: drive out once, have a coffee and don't ask about the price.

⟶ Drive out, have a coffee, check frame, cavities and papers, come to terms with the son.

**The son** *(in the barn door, with a coffee mug):* Every Sunday my father took the cover off and put it back on. Thirty years. He never drove it again. I just want the space cleared.

*Decision `zukunft`, once the Trutz is at the yard:*

▸ `zukunft=erhalten_verkaufen` **Preserve it and sell it to an enthusiast in the basin.**
**Norbert** *(comes by on handover day, walks once round the car, says nothing, then):* Good. *(He puts a thick folder on the desk.)* That's the register. Everything in the basin that's still standing in barns.

▸ `zukunft=museum` **Keep it and display it in the showroom.**
*The Trutz stands in the showroom, capital tied up (K3, collector's vehicle). On Saturdays people come who buy nothing and stay a long time.*
**Norbert:** In the showroom. *(Pause.)* Another way of preserving it.

▸ `zukunft=teile` **Sell it in parts – that brings the most.**
*More revenue. Norbert never gives another tip. He doesn't say why.*

### Bruno's First Workshop Van (`nq_bruno_werkstattwagen`)

**Kessel workshop · Morning.** *Outside the door a 1989 Berghauer Lastwang, test sticker expired. Bruno wipes the windscreen with his sleeve.*

**Bruno:** Won't get through any more. Don't need it anyway. *(He keeps wiping.)*
**Bruno:** Bought it in 1989 when I opened the workshop. It's got more miles on it than I've got hair.

⟶ Go through the van with Bruno, replace a part that's no longer available, get it through the test.

**Bruno** *(going through it):* Listen. That's not a bearing, that's a driveshaft. A bearing sings, a shaft clacks.

*Decision `besitz`, after it passes the test:*

▸ `besitz=bruno_behaelt` **Bruno keeps it, you pay for the parts.**
**Bruno** *(coughs, for a long time):* Then I owe you. *(Pause.)* Three evenings. I'll show you how to listen. Then you can skip half the inspections.
*Bruno offers the course of his own accord; his third level comes sooner.*

▸ `besitz=hofwagen` **You buy it as the yard van.**
**Bruno:** At least it'll be driven. *(He puts the key on the table and doesn't take his hand away straight off.)*
*A van for deliveries. Bruno comes round every week to look in on it.*

---

## Inheritance and Estates (`art_erbschaft`)

### The Car in the Garage (`nq_nachlass_nachbarin`)

**Flat above the yard · Evening.** *Greta with an older woman at the kitchen table. On the table a registration document and a box of keys.*

**Greta:** She sings with me in the choir. Her husband died in the summer. In the garage there's his estate car and thirty years of tools.
**The widow:** I don't know what it's worth. I only know it was washed every Saturday.
**Greta:** Give her a fair price. *(She looks at the player, not at the widow.)*

⟶ Inspect and value the estate car, make an offer.

*Decision `preis`, at the kitchen table:*

*Greta is sitting next to her.*

▸ `preis=fair` **Offer market value minus reconditioning and storage costs, and show the sums.**
*The player writes three lines on a slip of paper: market value, reconditioning, storage. Below it the offer.*
**The widow:** Nobody's ever written it down for me that precisely.
**Greta** *(on Sunday after choir):* I told them. Two of the sopranos have something in the garage too.

▸ `preis=niedrig` **Offer low. She'll take any offer.**
**The widow:** Yes. If you think so.
*Greta gets up and goes into the kitchen. She doesn't come back while the player is there. Her kitchen-table scenes are off for a quarter.*

▸ `preis=vermitteln` **Don't buy it yourself; broker it for a small fee.**
**The widow:** So I get more?
*The player nods:* "Yes. I get less."
**Greta** *(quietly, to the widow):* That's how he used to do it too. Sometimes.

### Walter's Car (`nq_walters_privatwagen`)

**Dornegg Yard · Evening.** *Car 1, the Nirako Yurano. Lena stands with her laptop on the bonnet, Greta at the window upstairs.*

**Lena:** Cash for the next four weeks. *(She turns the laptop.)* Per K1 the car brings {erloes} gross profit. That's one instalment.
**Greta** *(from upstairs, through the open window):* It stays.
**Lena:** Gran, it's a car.
**Greta:** It's his.

⟶ Inspect the car and establish the market value, look at the next four weeks' cash with Lena.

*Decision `verbleib`:*

▸ `verbleib=verkaufen` **Sell.**
*Cash plus gross profit per K1. Greta doesn't look out of the window for a week. Elfi notices first.*
**Elfi:** Greta wasn't at the window today. I'm not saying anything.

▸ `verbleib=privatwagen` **Keep it as your own private car.**
*No revenue. The Yurano stands in the yard view. On Sundays Greta comes along, to the lake, and hardly says a word on the way.*

▸ `verbleib=greta` **Give it to Greta.**
**Greta:** I don't have a licence any more. *(Pause.)* Thank you.
**Lena:** That's nonsense. *(She says it once and never again.)*

### The Twelve Spaces (`nq_lenkeit_zwoelf_plaetze`)

**Autohaus Lenkeit · Morning.** *Oak desk, cake on a plate, a 1998 price list under glass. Udo Lenkeit stands up when the player comes in.*

**Udo:** I want to stop. I sell twelve cars a month and sleep well. I'd like a lie-in, just once.
**Udo:** Nordkranz has made me an offer. I've done the sums. My pension depends on it. *(Pause.)* I'm asking you first. Your grandfather and I spent twenty years pinching the same customers off each other. That was the best part of the job.

⟶ Value Udo's twelve vehicles, work through a Grauthal-Mitte site with Sibel, negotiate with Udo.

*Decision `uebernahme`:*

▸ `uebernahme=uebernehmen` **Take it over as the Grauthal branch.**
**Udo:** Then I got it right. *(He pushes a card index box across the desk.)* Thirty years of customers. Half of them are dead, the other half will buy from you if you treat them decently.
*A second site, only covering its costs under your own management (guardrail: no passive income).*

▸ `uebernahme=absagen` **Decline and advise Udo to go to Nordkranz.**
**Udo:** Honest. *(He cuts the cake.)* Then we stay friends, and I'll go to Vera Halm.
*From then on Nordkranz has two sites in town. Udo keeps coming to the dealers' table.*

▸ `uebernahme=druecken` **Push the price down, because he has no choice.**
**Udo** *(stands up before the player has finished):* Thank you for coming.
*Udo sells to Nordkranz and never speaks to the player again.*

---

## Fraud Cases (`art_betrugsfall`)

### The Odometer Series (`nq_tacho_serie`)

**Grauthal test centre · Afternoon.** *Ilka has laid three surveys side by side on a bonnet.*

**Ilka:** Three surveys, same pattern. Private sellers from Walbek, mileage too round. Sixty-eight thousand, seventy-one thousand, sixty-nine thousand. On cars whose brake discs look like two hundred thousand.
**Ilka:** One of them might be standing in your yard. *(She taps a number plate.)*

⟶ Compare the history with workshop records, cross-check the control unit memory, prove the tampering.

*Decision `vorgehen`, once the proof is in:*

▸ `vorgehen=anzeige` **Report the seller to the police, return the car.**
**Ilka:** Good. *(She writes down a number.)* Your next two surveys at half rate. Not as a reward. Because you saved me work.
**Mila** *(at the next appointment):* I saw your report. Properly filled in. I don't see that often.

▸ `vorgehen=zurueck_still` **Return it quietly, no report.**
*The money comes back. The seller carries on.*
**Ilka:** *(She says nothing about it. She packs the three surveys together.)*

▸ `vorgehen=weiterverkaufen` **Sell it on with the false reading.**
*An own deception in the save. Ilka has the survey.*
**Ilka** *(on the phone, a week later):* I saw the plate on the portal. With the old reading. *(Pause.)* Don't call me again.
*Ilka breaks off contact for good.*

### The Prepayment Ads (`nq_fake_inserate`)

**Registration office · 7:05 a.m.** *A notice is taped to the counter, crooked: "Warning: ads demanding prepayment. The vehicles don't exist."*

**Mila:** Three people this week. Transferred money for cars that don't exist. One of them was a teacher. *(Pause.)* Do dealers spot that sort of thing? I'm only asking.

⟶ Spot two fake ads and report them with evidence.

*Decision `melden`:*

*Reporting costs an hour of paperwork.*

▸ `melden=melden` **Report.**
**Mila** *(takes the two printouts, stamps them):* Properly done. *(Pause.)* I have a counter just for dealers. From next week it's yours too.

▸ `melden=ignorieren` **Ignore.**
*No consequence. The notice stays up a week longer.*

### The Chain of Owners (`nq_teichmann_kette`)

**Dornegg Yard · Morning.** *Teichmann is standing in the yard again. This time he looks at the player, not at the ground.*

**Teichmann:** I called the colleague. He sold the estate car in 2014. Who to, he doesn't remember. *(Pause.)* Is it still on the road? I need to know.

⟶ Trace the chain of keepers through the registration office, find today's keeper, get a survey of the old repair, close the case.

**Mila** *(on Thursday at seven, with a printout):* Four keepers. The last one since 2016. A pensioner on Kranweg. *(She slides the sheet across.)* You didn't get this from me, you got it from the form.

**Ilka** *(under the estate car, with a lamp):* The chassis rail was only straightened back then, not replaced. And now it's rusting from the inside. Unroadworthy. That's what I'll write.

**The pensioner** *(in the garage door, hat on):* But it runs. Every Wednesday to the market.

*Decision `halter`:*

▸ `halter=tausch` **Offer him a safe car at cost price and scrap the estate car.**
**The pensioner:** At cost price? Why?
**Teichmann** *(next to the player):* Because it's a long story. I'll tell you.
*The chain is closed. Teichmann shakes the player's hand.*
**Derya** *(a week later, on the phone):* I heard about an estate car that had damage through four keepers. May I write about it?

▸ `halter=informieren` **Tell him and give him the survey.**
**The pensioner** *(reading, slowly):* Unroadworthy. *(He folds the survey and puts it in his jacket.)* I'll have it done.
*Whether he does, the player never sees.*

▸ `halter=ruhen` **Let it rest.**
*Teichmann doesn't come any more. The case stays open in the file "T. 2008", with a date and no end.*

### The Fake Service Book (`nq_kuell_papiere`)

**Lindhafen auction hall · Midday.** *Küll with two phones, one of them ringing. He rejects the call.*

**Küll:** Last week's lot. The service book. *(He glances aside.)* The stamps are fake. I didn't know. I'm telling you now.
**Küll:** Two hundred compensation, and we settle it quietly. The consignor is a client of mine.

⟶ Check the stamps against the workshop records, talk to Küll.

*Decision `loesung`:*

▸ `loesung=leise` **Take the 200 euros and sell the car with disclosure.**
**Küll:** Good. *(He counts out two notes.)* Then I owe you one. I don't forget that sort of thing.
*Küll owes the yard a favour. The consignor carries on.*

▸ `loesung=melden` **Report it to the auction hall, unwind the sale.**
**Küll** *(after a long pause):* Then my commission's gone. *(He pockets the phone.)* Respect. Honestly. I wouldn't have.
*Küll respects the yard more afterwards, not less.*

---

## Favours for Neighbours (`art_gefallen`)

### The Bakery Van (`nq_elfi_lieferwagen`)

**Trommer bakery · 4:40 a.m.** *First frost. Elfi's delivery van stands outside the bakehouse and only clicks when she turns the key.*

**Elfi** *(knocks on the yard gate, flour on her hands):* Are you awake? Course you are, your light's on. It won't start. At five the rolls have to go to the care home, or eighty people breakfast on rusks.

⟶ Inspect the van, repair it or find a replacement.

*Decision `leihwagen`, until it's sorted:*

▸ `leihwagen=bestand` **Lend a car from stock.**
*Mileage and days on the lot run on the stock car (K1).*
**Elfi** *(the next morning, to every customer):* The yard lent me their car. At quarter to five. I'm not saying anything, I'm just saying.

▸ `leihwagen=tarek` **Ask Tarek whether the haulage firm has a vehicle.**
**Tarek** *(half asleep on the phone):* For Elfi? Sure. She gave me cake when I was twelve whenever my mum was on nights.
*Counts with Tarek as a favour, not a job.*

▸ `leihwagen=nein` **No loan car.**
*Elfi goes by bicycle, two baskets on the handlebars. Her morning sentence is shorter for a week.*

### Tarek's Car (`nq_tarek_eigener_wagen`)

**Walbek haulage yard · Evening.** *Tarek leans against a well-kept compact. Sunglasses in his hair, hands in his pockets.*

**Tarek:** Can you sell this? Quick. Don't ask.
▸ "Why so quick?"
**Tarek:** I said. Don't ask.

*Tarek looks at the loading ramp. He waits to see if anything else is coming.*

▸ "Tarek. Why?"
**Tarek** *(after a while, quieter):* I borrowed money. From people you don't pay late. That's all I'm saying.

*Whoever asks only once doesn't learn the reason. The scene goes on, Tarek stays friendly.*

⟶ Value the car honestly, choose a way.

*Decision `weg`:*

▸ `weg=ankauf_fair` **Buy it yourself at a fair trade price.**
**Tarek:** Thanks. *(He doesn't count the money.)* I'll be in touch.
*Tarek has money, the yard has a car with a normal margin.*

▸ `weg=kommission` **Sell it on commission; takes longer, gets him more.**
**Tarek:** Longer? *(Pause.)* Then I'll stay two weeks. Haven't done that in ages.
*A parking space is taken, no capital tied up. Tarek stays in town for two weeks.*

▸ `weg=ausnutzen` **Buy it cheap, he has no choice.**
**Tarek:** Okay. *(He takes the money and the key off the board.)* Okay.
*Tarek doesn't get in touch again. The character is lost for this save.*

### Parking for the Harbour Festival (`nq_hafenfest_hof`)

**Trommer bakery · Thursday.** *A poster in the window: Walbek Harbour Festival, Saturday and Sunday.*

**Elfi:** There's never enough parking for the harbour festival. Your grandfather opened the yard on the Saturday, for the neighbours. Then there's no selling. Bratwurst instead. Will you do it too?

⟶ Move the stock around to make room.

*Decision `samstag`:*

▸ `samstag=oeffnen` **Open the yard.**
*No sales this Saturday. In the evening thirty cars that belong to nobody stand in the yard, and Bruno is grilling.*
**Elfi** *(on Sunday morning):* Mrs Pries asked if you'll open again next year. I said yes. I'm not saying anything.

▸ `samstag=verkaufen` **Sell as normal.**
*Normal turnover.*
**Elfi** *(the following June, at the same window):* There's never enough parking for the harbour festival. Same as every year.

---

## Competing with Nordkranz (`art_wettbewerb_nordkranz`)

### The Price War (`nq_preiskampf`)

**Office · Morning.** *On the listings portal Nordkranz's small cars are six percent below the yard. Lena has printed the list and gone over it with a highlighter.*

**Lena:** Four months, she said. I've worked it out. With the same buying we can't hold that for four months. We can hold it for ten weeks.

⟶ Read the market report, adjust the buying, get through four weeks without a liquidity warning.

*Decision `antwort`:*

▸ `antwort=nische` **Sidestep: vehicles under 3,000 euros, vans with a history, classics.**
*The yard becomes known for niches.*
**Vera** *(after four months, at the Hebebock, in passing):* I've put the prices back up. You're not selling anything I sell any more.

▸ `antwort=zugestaendnisse` **Hold with extras instead of discounts: winter wheels, handover, warranty.**
*Smaller margin, same customers; negotiating mastery grows faster.*
**Hanne** *(when buying):* It's cheaper over there. Here the winter wheels are included. *(She does the sums.)* I'm staying.

▸ `antwort=mitgehen` **Match them and sell below margin.**
*The yard loses money every month. That's allowed, just expensive.*
**Sibel** *(letter, two weeks later):* I'm hereby letting you know what you'll see in six weeks. Call me before it gets that far.

### The Shared Auction (`nq_geteilte_auktion`)

**Lindhafen auction hall · 8:30 a.m.** *A lease return, eight vehicles, only as a package. Vera Halm stands next to the player, not opposite.*

**Vera:** Eight cars, one lot. Five interest me, three interest you. I suggest we split it. I bid, you pay your share.
**Küll** *(from behind, quietly):* Don't do that without a limit.

⟶ Value your own share and set a limit, answer Vera's offer.

*Decision `angebot`:*

▸ `angebot=annehmen` **Accept.**
**Vera:** Good. I'll handle transport for all eight.
*Less risk. Vera covers the transport and knows afterwards exactly what the yard buys.*

▸ `angebot=nachverhandeln` **Accept, but demand the three best lots.**
**Vera** *(laughs, short and genuine):* The three best. *(She marks two on her list.)* Two. No more. Respect.

▸ `angebot=ablehnen` **Decline and bid alone.**
**Vera:** Fine too. See you in a minute, then. *(She goes to the other side of the hall.)*
*The yard bids against Nordkranz. Whoever told Küll something beforehand is bidding against someone who knows.*

### The Offer to Jonas (`nq_jonas_abwerbung`)

**Own workshop · End of the day.** *Jonas isn't washing. He sits on a stack of tyres holding a letter in Nordkranz blue.*

**Jonas:** They wrote to me. More money. Fixed hours. No Saturdays. *(He holds out the letter.)* What would you do? In my place?

⟶ Negotiate pay and responsibilities with Jonas.

*Decision `antwort`:*

▸ `antwort=verantwortung` **Reconditioning under his own responsibility.**
**Jonas:** So … I decide what gets done? *(Pause.)* Then I'll tell you straight away: the blue one doesn't need polishing, it needs the rims cleaned. And that's not negotiable.
*Jonas stays and contradicts you on a technical point for the first time. Days on the lot drop (K10).*

▸ `antwort=geld` **More pay.**
**Jonas:** Okay. Yeah. Okay. *(He folds the letter small.)*
*Jonas stays; staff costs rise per K1.*

▸ `antwort=ziehen_lassen` **Advise him to go.**
**Jonas:** Really? *(He looks at the letter.)* Yeah. That's probably right.
*Jonas goes to Nordkranz and still waves across the street. The yard looks for a reconditioner (K10).*

### The Blind-Bid Lot (`nq_kuell_blindgebot`)

**Lindhafen auction hall · Morning.** *A blind-bid lot, six compacts. Küll holds the catalogue so the player can see the page.*

**Küll:** Went well up front, I'm telling you. Nordkranz is bidding too. *(Pause.)* How high are you going? Just so I know whether to call you if it gets tight.

⟶ Set a limit from the purchase limit, bid.

*Decision `kuell_info`:*

▸ `kuell_info=wahr_knapp` **A true but vague number.** "Somewhere around my limit. Not over."
**Küll** *(grins):* Honest and says nothing. Good. *(Next lot, he calls before anyone else knows about it.)*

▸ `kuell_info=falsch` **A false number, to mislead Nordkranz.**
*It works once. Nordkranz bids too low.*
**Küll** *(next time, without a grin):* I've got something else here. Nobody else wants it.
*From now on the yard only gets lots from Küll that he can't shift otherwise.*

▸ `kuell_info=nichts` **Say nothing and bid yourself.**
**Küll:** That's an answer too. *(He writes nothing down.)*
*No information flows; the yard bears the half day's drive.*

### Two Branches, Not One (`nq_sibel_andeutung`)

**Grauthal regional bank · Morning.** *Sibel Arlan leafs through a twelve-week liquidity plan. She reads every line, even the empty ones.*

**Sibel:** Neat. *(She leafs back.)* You're calculating with Walbek. That's right. *(Pause.)* Seegrund is getting interesting. For several people.
▸ "For whom?"
**Sibel:** I said, for several. *(She drinks her tea.)* Work it through if you like. I'll have a look.

⟶ Present a twelve-week liquidity plan, work through a Seegrund site.

*Decision `seegrund`:*

▸ `seegrund=zuvorkommen` **Open a Seegrund branch.**
**Sibel:** Then I'll raise the credit line once without a guarantee. Once. *(She writes it in her notebook, not on the computer.)*
*A second site, only covering its costs under your own management. Nordkranz doesn't build there.*

▸ `seegrund=abwarten` **Wait.**
*Half a year later Nordkranz opens in Seegrund. The convertible season at the lake gets tighter.*
**Elfi:** The blue lot have got something at the lake now too. I'm not saying anything.

---

## Trouble with the Authorities (`art_behoerde`)

### The Short-Term Plate (`nq_kurzzeitkennzeichen`)

**Office · Morning.** *In the post an envelope from the public order office. Jonas is standing in the doorway and sees it too.*

*Fine notice: journey on a short-term plate for an impermissible purpose (shopping). Driver: Wiegand, Jonas.*

**Jonas:** I only popped to the wholesale market. In the green one, because it needed moving anyway. I thought that was the same thing.
**Mila** *(on the phone, when the player calls):* Short-term plates are for testing, transfer, registration. Not for bread rolls. *(Pause.)* I didn't write it. I only stamped it.

⟶ Read the notice and check the logbook, set a rule for transfers.

*Decision `umgang`:*

▸ `umgang=hof_zahlt` **The yard pays, Jonas keeps the logbook from now on.**
**Jonas:** Me? The whole book? *(He takes it as if it were heavy.)* Okay. Then everything goes in there from now on.
*Jonas becomes more reliable; at the next transaction Mila sees a clean logbook.*

▸ `umgang=jonas_zahlt` **Jonas pays himself.**
**Jonas:** Can I pay in instalments? *(He counts something off on his fingers.)* I'll tell my mum. She'll find out anyway.
*No further consequence.*

▸ `umgang=einspruch` **Appeal with an excuse.**
**Mila** *(at the next appointment, without looking up):* Your appeal has been received. *(She makes a small note on a slip of paper that doesn't belong to the file.)*
*Mila puts the yard on her little list; the next transaction gets checked.*

### Diesel Before the Deadline (`nq_umweltzone_tausch`)

**Autohaus Lenkeit · Afternoon.** *Five diesels in Udo's yard in Grauthal-Mitte. On the office window a cutting from the Anzeiger: low-emission zone review in 28 days.*

**Udo:** Nobody in town wants them any more. In Walbek people drive diesel because they tow trailers. *(He puts down a list.)* I'm proposing a swap. My diesels to you, your petrol cars to me.
**Udo:** I've got time until the deadline. After that I haven't.

⟶ Value Udo's diesels, swap: diesels to Walbek, petrol cars to Mitte.

*Decision `tausch`:*

▸ `tausch=fair` **Swap at market value per region.**
**Udo:** Fair. *(He adds a small envelope.)* The balance. And these. *(A folder.)* My comparison prices, every week, for a year. I've never given them to anyone else.

▸ `tausch=ausnutzen` **Exploit his pressure.**
**Udo:** Hm. *(He signs.)* You've learned it. Just not from your grandfather.
*More gross profit. Udo stops coming to the dealers' table when the player is there.*

### The Inspection (`nq_betriebspruefung`)

**Office · Monday, 8:00 a.m.** *Two people from the public order office with briefcases. Mila isn't with them; her name is at the bottom of the letter.*

*Whoever stands out three times gets inspected. It wasn't announced.*

**Lena** *(the evening before, with a folder under her arm):* I hear the inspection's coming tomorrow. Elfi told me. *(Pause.)* Of course Elfi told me. Give me the receipts for the last three months.

⟶ Put the receipts together, get through the inspection.

*Decision `haltung`:*

▸ `haltung=offen` **Disclose everything, admit mistakes.**
*A small fine. The inspectors leave at half eleven.*
**Mila** *(at the next appointment):* I've taken you off my list. *(Pause.)* Don't ask which list.

▸ `haltung=lena` **Lena does the talking.**
**Lena:** Fine. You make coffee and say nothing. *(She handles it, factually, in two hours.)*
**Lena** *(for a quarter, on every visit):* Receipts. *(She says only that one word.)*

---

## Press Appointments (`art_presse`)

### One Sentence for the Series (`nq_serie_ein_satz`)

**Anzeiger newsroom · Morning.** *An open-plan office with four desks, three empty. Derya Kolbe with recorder and notepad.*

**Derya:** I've spoken to four dealers. Three say history is a side issue. What do you say?
**Derya:** One sentence. Voluntary. I quote word for word, the clumsy bits too.

⟶ Show a case with a complete history as proof, say the sentence.

*Decision `satz`:*

▸ `satz=mit_beleg` **The sentence with the proof.** *The player puts a vehicle folder on the table: every keeper, every invoice, one gap, closed.*
**Derya** *(leafing through, slowly):* May I photograph this? *(She photographs it.)* I'll be back. For the cross-check. That isn't mistrust, that's work.

▸ `satz=werbung` **An advertising line without proof.** "Every car here is inspected."
**Derya:** Noted. *(She writes an addition after it.)* With the note "no proof given". That's how it'll appear.

### The Letter to the Editor (`nq_leserbrief`)

**Anzeiger newsroom · Afternoon.** *Derya has a printout in front of her. A reader's letter, three paragraphs, lots of exclamation marks.*

**Derya:** A customer of yours. Complaint, and he's angry. The letter goes to print the day after tomorrow. I'd like your statement first. If you don't give one, I'll write that too.
**The customer** *(in the letter):* "… and then they tell me it's a wear part! After six weeks!"

⟶ Look up the case: contract, disclosure, warranty. Reply.

*Decision `antwort`:*

▸ `antwort=fakten` **Factually, with facts, and offer the customer a solution.**
*Three sentences: what was in the contract, what the warranty covers, what the yard offers anyway.*
**Derya:** I'll print that right underneath. *(Pause.)* He'll still be angry. But readers read both.
*The letter appears with the reply; the complaint has half the effect (K6).*

▸ `antwort=schweigen` **Don't reply.**
**Derya:** "Declined to comment." *(She types it.)* That's a sentence readers understand.
*The complaint has its full effect.*

▸ `antwort=angreifen` **Attack the customer publicly.**
**Derya:** You want me to print that? *(She holds out the recorder, without comment.)* Fine.
*Derya prints it word for word. The neighbourhood talks about that, not about the defect.*

### Open Lift Day (`nq_offene_hebebuehne`)

**Grauthal trade guild · Evening.** *Twelve dealers, eleven opinions and a list your name isn't on yet.*

**Udo:** In January the guild invites the public into the workshops. Derya writes about it. Are you in? And what will you show? *(He doesn't wait for an answer.)* I always show my vintage car. People come for the coffee.
**Bruno** *(from the corner):* Show them something they don't see at home.

⟶ Prepare a vehicle on the lift, show the visitors something.

*Decision `vorfuehrung`, on the day itself:*

▸ `vorfuehrung=mangel` **A real defect and how to spot it.**
*On the lift, a compact with a rotted-through sill. The player knocks, the visitors knock after.*
**Derya** *(taking notes):* "From above every car lies." May I quote that?
*The visitors learn something. Two job applications come in, and there's a paragraph in the Anzeiger.*

▸ `vorfuehrung=glanz` **The nicest car, freshly polished.**
*Lots of coffee, few questions. Udo nods approvingly.*

---

## Helping a Beginner (`art_hilfe_anfaenger`)

### The Scratch (`nq_jonas_kratzer`)

**Own workshop · Evening.** *Re-checking a reconditioning job: under the raking light of the lamp a patch on the rear wing, duller than the rest. Polished away, not reported.*

**Jonas** *(sees where the player is looking):* That was … that was already there. I think. *(Pause.)* Nah. It wasn't already there. The machine slipped.

⟶ Re-check the reconditioning, talk to Jonas.

*Decision `reaktion`:*

▸ `reaktion=erklaeren` **Explain why it matters and make reporting mandatory.** "A scratch costs fifty euros. A scratch I don't know about costs a customer."
**Jonas:** Okay. *(He writes it on a slip of paper and sticks it to the polishing machine.)*
*From now on Jonas reports everything, even the embarrassing things.*

▸ `reaktion=abmahnen` **Give him a formal warning.**
**Jonas:** Understood. *(He says nothing more for the rest of the evening.)*
*From now on Jonas no longer reports anything he caused himself.*

▸ `reaktion=uebergehen` **Let it pass.**
*The player re-polishes the patch and says nothing.*
*Jonas learns that it doesn't matter.*

### The Exam (`nq_jonas_pruefung`)

**Own workshop · End of the day.** *Jonas sits on a bonnet with a theory booklet. The booklet is torn in three places.*

**Jonas:** If I get Thursday off, I'll pass the exam. If not, then not.
**Jonas** *(quieter):* I don't get the lambda sensor thing. I don't dare ask at college. The others don't ask either.

⟶ Give him three Thursdays off, do three jobs together with Jonas, the exam.

*Decision `lehrer`:*

▸ `lehrer=bruno` **Bruno, in noises.**
**Bruno:** Lambda sensor. Listen. When it's playing up, it idles as if it's thinking. *(He lets the engine run.)* Hear that? It's thinking.
*Later Jonas diagnoses by ear.*

▸ `lehrer=ilka` **Ilka, with readings.**
**Ilka:** Voltage between nought point one and nought point nine. If it doesn't jump, it's dead. Write it down. *(Jonas writes it down. Then he photographs the meter.)*
*From now on Jonas photographs everything.*

▸ `lehrer=selbst` **You yourself, in the evenings.**
*Three evenings go to work, not to rest. On the third evening Jonas explains it back to the player, almost right.*
*Jonas stays at the yard longer.*

### Tarek Stays (`nq_tarek_lehrzeit`)

**Dornegg Yard · Evening.** *Tarek is standing in the yard without a bag. For the first time without a bag.*

**Tarek:** Can I work here? I know drivers, yards, who sleeps in which lay-by. I don't know a single inspection step. *(Pause.)* I don't want to drive any more. I told you.

⟶ Take Tarek along to three viewings, let him do one purchase himself.

**Tarek** *(after the third viewing):* You all look under the sill first. Why not at the roof?

*Decision `bleiben`:*

▸ `bleiben=einstellen` **Yes, as a buyer on probation.**
**Tarek:** Seriously? *(He takes off his sunglasses.)* Then I need a key. And a locker. And no idea what else.
*An employee with contacts and no experience; his mistakes are the player's lessons. Wages per K1.*

▸ `bleiben=abraten` **Advise against it and help him look.**
**Tarek:** Okay. *(Pause.)* Okay. Then I'll look for something else. But you help.
*Tarek keeps driving and calls more often.*

---

## Car 3 (`art_fahrzeugreihe`)

### Car 3 (1): Where From (`nq_coupe_herkunft`)

**Office · Evening.** *The folder for Car 3, the 1991 Valtor Orventa. Empty except for a date: 1 June 2006. On the back, small, a name and a place: Oberdorne.*

**Greta** *(with the customer file, glasses on their chain):* He never sold that one. Twenty years. I asked him once why. He said: it's not properly mine.
**Greta** *(leafing through, finds a card from 2004):* Here. The country doctor from Oberdorne. That's all it says. No price.

⟶ Check the papers against Walter's note, look in Greta's customer file.

*Afterwards there is a new slot in the album: decades of manufacture, the 1990s.*

### Car 3 (2): The First Owner (`nq_coupe_erstbesitzer`)

**Oberdorne classics hall · Morning.** *Norbert Sahm with two cups and a thermos. He walks once round the coupé and says nothing while he does.*

**Norbert:** I know that one. The country doctor bought it new in 1991. In 2004 he gave it to your grandfather. Didn't sell it. Gave it. For a favour nobody wrote down.
**Norbert:** What favour, I don't know. The doctor's dead, so's your grandfather. *(Pause.)* The granddaughter's still alive. In Lindhafen.

⟶ Close the history, record the condition in a full check.

*Decision `zustand`:*

*The car is honest, but tired.*

▸ `zustand=restaurieren` **Restore it.**
**Norbert:** Then do it properly. Not quickly.
*The series continues. Capital and the lift are tied up.*

▸ `zustand=so_verkaufen` **Sell it as it is, with the complete history.**
*A collector pays for the story (K1, history premium). The series ends here.*
**Norbert** *(on handover day):* With the folder. *(He nods.)* That's more than most people hand over.

### Car 3 (3): The Part That No Longer Exists (`nq_coupe_restaurierung`)

**Kessel workshop · Afternoon.** *The coupé on Bruno's lift. The door trim lies on the workbench, brittle as old bread.*

**Bruno:** You can get the head gasket new. Not the trim. Nowhere. *(He turns the piece over in his hands.)* Mrs Pahl on Leinengasse can sew one up. Three weeks, expensive, like the original. Or Grasnick's got one. Different colour.

⟶ Do the mechanics with Bruno, find a solution for the interior trim, sign-off in a full check.

*Decision `verkleidung`:*

▸ `verkleidung=pahl` **Have it remade at Pahl's: three weeks, expensive, original.**
*The album slot in best condition; 21 market days more storage costs (K1).*
**Bruno** *(fitting it, running his thumb along the seam):* You can't see that. You can feel it.

▸ `verkleidung=teilehof` **Used from the Grasnick parts yard: immediate, cheap, different colour.**
*Must be disclosed; collectors pay less.*
**Bruno:** It's honest if it's in the contract. It's just not pretty.

### Car 3 (4): Homecoming (`nq_coupe_heimkehr`)

**Dornegg Yard · Saturday.** *The coupé stands at the front in space 1. Derya wrote about it, with a photo. Since then two people have called.*

**The granddaughter:** My grandfather talked about this car when I was little. He said he gave it to a dealer who once helped him when nobody else would. That's all he ever said.
**The collector** *(an hour later, with a business card from the Lindhafen motor show):* I'll pay what you ask. And something on top.
**Greta** *(from the window):* It's not properly his, he said.

⟶ Receive both interested parties, decide and close the deal.

*Decision `kaeufer`:*

▸ `kaeufer=enkelin` **The granddaughter, at a fair market price.**
**The granddaughter:** I don't know if I can drive it. *(Pause.)* I just want to look at it for now.
**Norbert** *(a week later, all over the basin):* The Orventa's back in the family. Dornegg's gave it back. At market price.
*Hall of fame entry: "Car 3".*

▸ `kaeufer=sammler` **The collector, to the highest bid.**
*More gross profit. The car leaves the basin.*
**The collector:** Thank you. It's going into a good hall. *(He means it.)*

▸ `kaeufer=behalten` **Neither. It stays in the showroom.**
*A museum piece. The revenue forgone goes into the chronicle, with a date.*
**Greta:** Then now it's nobody's properly. *(Pause.)* Maybe that's an answer too.
