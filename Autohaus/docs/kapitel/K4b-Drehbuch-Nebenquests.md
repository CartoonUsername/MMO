# Kapitel K4b – Drehbuch der Nebenquests

**Stand:** 2026-11-28 · **Gehört zu:** K4 (`daten/quests.json → nebenquests`) · **Status:** *Vorschlag (Claude), autorisiert nach `CLAUDE.md`.*

**Was hier steht:** je Nebenquest eine Szene mit derselben ID wie in `quests.json`:
- der Anlass als Gespräch;
- jede Entscheidung mit allen Optionen und der Reaktion der Figur;
- die Folgen genau so, wie `quests.json` sie festlegt.

Format und Regeln wie in K4a; die englische Fassung steht in `docs/kapitel/en/K4b-Script-Side-Quests.md`. Figuren ohne Kanon-Eintrag bleiben ohne Namen (Weltbibel §6): die Witwe, der Sohn, der Rentner, die Enkelin, der Sammler, Jonas' Mutter, die Kollegin, der Kunde.

---

## Beschaffungsaufträge (`art_beschaffung`)

### Das Hochzeitsauto (`nq_hochzeitsauto`)

**Bäckerei Trommer · 6:10 Uhr.** *Elfi hat die Brötchentüte schon gepackt und hält sie fest, bis sie fertig geredet hat.*

**Elfi:** Meine Tochter heiratet im Juni. In Lindhafen, mit Saal. Die zwei wollen ein Cabrio, hell, und danach soll's ihr Sommerauto bleiben. Achttausendfünfhundert, mehr haben sie nicht. Und es soll halten, sonst hör ich das bis zur Silberhochzeit.

▸ „Wann soll ich kaufen?"
**Elfi:** Du bist der Händler. Ich back nur.

⟶ Wunsch aufnehmen, ein Cabrio finden und prüfen, mit Offenlegung verkaufen.

*Erste Entscheidung `zeitpunkt`, beim Suchauftrag:*

▸ `zeitpunkt=winter` **Im Winter kaufen und bis Mai stehen lassen.**
*Der Einkauf ist billig. Das Cabrio steht rund zwanzig Spieltage unter einer Plane; die Standkosten laufen nach K1.*
**Elfi** *(im Februar, am Fenster):* Steht da drüben mein Hochzeitsauto unter der Decke? Ich sag ja nichts.

▸ `zeitpunkt=fruehjahr` **Im Frühjahr kaufen, wenn die Auswahl groß ist.**
*Der Einkauf ist teurer, mitten in der Cabriosaison; Standkosten fallen kaum an.*

*Zweite Entscheidung `modellwahl`, wenn zwei Angebote vorliegen:*

*Zwei Angebote: ein glänzender Torrek Serafel, billiger, und ein Torrek Grevin.*

**Bruno** *(beim Blick auf den Serafel):* Das Verdeck. Hör mal, wie das Gestänge knackt. Die Serie hat eine Mechanik, die im zweiten Sommer aufgibt. Im ersten, wenn sie Pech haben.

▸ `modellwahl=grevin` **Den Grevin nehmen und es dem Paar erklären.**
**Elfi:** Der Teurere? Und du sagst mir auch, warum? *(Pause.)* Das erzähl ich weiter. Dass der Hof abrät, wenn's sein muss.

▸ `modellwahl=serafel` **Den Serafel nehmen, die Falle offenlegen, Preis anpassen.**
*Im Vertrag steht ein Satz zur Verdeckmechanik. Geht das Verdeck im ersten Sommer kaputt, ist der Hof entlastet.*
**Elfi:** Steht drin, ist drin. Hat dein Großvater auch gesagt. Manchmal.

▸ `modellwahl=serafel_still` **Den Serafel nehmen und nichts sagen.**
*Kein Satz im Vertrag. Fällt das Verdeck aus, erfährt es das ganze Viertel wörtlich über Elfi, und sie empfiehlt den Hof nie mehr.*

*Nach dem Verkauf, im Juni, kommt ein Foto in die Hofchronik: das Paar im Cabrio vor dem Saal in Lindhafen, Verdeck offen.*

### Das billige Auto (`nq_hanne_billig`)

**Hof Dornegg · Vormittag.** *Hanne Pries, Schlüsselbund am Gürtel, ein Zettel mit Maßen in der Hand. Sie schaut zuerst in einen Kofferraum.*

**Hanne:** Am Montag fängt eine neue Pflegekraft an und hat kein Auto. Ich hab dreitausendfünfhundert. Und eine Bedingung: Im Januar um sechs muss er anspringen.
**Hanne:** Sie fährt zwölf Touren am Tag, alles in Walbek und Seegrund. Parken muss sie in Hofeinfahrten, wo keiner Platz hat.

⟶ Bedarf ermitteln, Batterie, Anlasser und Kaltstart prüfen, mit Hanne verhandeln.

*Entscheidung `nachlass`, am Verhandlungstisch:*

**Hanne:** Zweihundert runter und ich erzähl es im Stadtteil weiter. Das ist mein Angebot, und es ist ein gutes.

▸ `nachlass=annehmen` **Annehmen.**
**Hanne:** Danke. Beim nächsten Mal bring ich eine Kollegin mit.

▸ `nachlass=winterraeder` **Kein Nachlass, dafür Winterräder von Jandt dazu.** *(180 € Aufwand.)*
**Hanne** *(rechnet auf ihrem Zettel nach, lange):* Winterräder kosten bei Jandt mehr als zweihundert. *(Sie nickt.)* Gut gerechnet. Von Ihnen, nicht von mir.

▸ `nachlass=hart_bleiben` **Hart bleiben.**
**Hanne:** Dann eben so. *(Sie unterschreibt.)* Ich kauf trotzdem. Aber erzählen tu ich's erst nächsten Monat.
*Die zweite Stufe der Kette verschiebt sich um einen Monat.*

### Das zuverlässige Auto (`nq_hanne_zuverlaessig`)

**Hof Dornegg · Nachmittag.** *Hanne kommt mit einer jüngeren Frau in Dienstkleidung. Zwei Dienstwagen stehen auf dem Abschleppwagen dahinter.*

**Hanne:** Das ist meine Kollegin. Die zwei da hinten sind nicht mehr zu retten. Ich brauche zwei, die es sind.
**Die Kollegin:** Bei uns sagt man, hier steht drin, was am Auto ist. Stimmt das?

⟶ Einen der alten Dienstwagen in Zahlung nehmen, zwei zuverlässige Kleinwagen liefern.

*Entscheidung `altwagen`, nach der Prüfung des zweiten Altwagens:*

*Der zweite Altwagen: Längsträger durch, Getriebe laut. Schrottwert.*

▸ `altwagen=ehrlich` **Ehrlich sagen, dass er nur noch Schrottwert hat.**
**Hanne** *(setzt sich auf die Kante des Schreibtischs):* Schrottwert. *(Pause.)* Dann sag ich Ihnen was. Uns geht's nicht gut. Zwei Kassen zahlen zu spät, und ich hab elf Leute. Deswegen verhandle ich so.
*Hanne erzählt, wie es um den Dienst wirklich steht. Das ist die Tür zum Rahmenvertrag.*

▸ `altwagen=schoenrechnen` **Ihn mit 300 Euro anrechnen und im Preis verstecken.**
*Der Vertrag sieht freundlich aus. Eine Woche später rechnet Hanne nach.*
**Hanne** *(am Telefon, höflich):* Ich hab's nachgerechnet. Danke für die Autos. *(Legt auf.)*
*Der Rahmenvertrag wird nie angeboten.*

### Der Rahmenvertrag (`nq_hanne_rahmenvertrag`)

**Büro · Vormittag.** *Hanne Pries mit einer Mappe, in der jedes Fahrzeug des Dienstes eine Seite hat, mit Kilometern und Werkstattterminen.*

**Hanne:** Drei Fahrzeuge, feste Wartung, ein Händler, dem ich traue. Ich weiß, dass Sie daran nicht reich werden. Ich weiß auch, dass Sie damit jeden Monat Arbeit auf der Bühne haben.

⟶ Ein Angebot für drei Fahrzeuge plus Wartung rechnen, liefern, die erste Wartungsrunde machen.

*Entscheidung `zahlungsziel`, bei der Unterschrift:*

**Hanne:** Eine Bitte noch. Dreißig Tage Zahlungsziel. Die Kassen zahlen spät, ich kann's nicht anders.

▸ `zahlungsziel=gewaehren` **Gewähren.**
**Hanne:** Danke. Das vergess ich nicht.
**Sibel** *(beim nächsten Termin, mit Blick auf die Kurve):* Sie haben dreißig Tage Kredit gegeben. An einen Pflegedienst. Ich sehe es hier, in Woche drei.

▸ `zahlungsziel=ueber_bank` **Über die Regionalbank finanzieren lassen.**
**Hanne:** Mit Zinsen. *(Sie unterschreibt.)* Ist in Ordnung. Ist korrekt. *(Sie bedankt sich trotzdem, etwas kürzer als sonst.)*
*Der Hof bekommt die Provision nach K1. Hanne ist etwas kühler.*

*Danach kommen Pflegekräfte des Dienstes als Privatkunden auf den Hof (innerhalb des K1-Deckels für den Kundenstrom).*

### Flotte Paula Renk (`nq_paula_flotte`)

**Bauhof Renk · 7:15 Uhr.** *Paula Renk, Warnjacke, Klemmbrett, im Gehen. Hinter ihr elf Transporter, drei davon mit Kreidezeichen auf der Scheibe.*

**Paula:** Vier gleiche Transporter, bis zum 14., eine Rechnung. Zahlungsziel sechzig Tage, da verhandle ich nicht.
**Paula:** Mir ist gleich, welche Farbe. Mir ist nicht gleich, ob am 15. einer steht. Für pünktlich steht eine Prämie im Vertrag.

⟶ Kapitalbindung für 60 Tage gegen die Marge rechnen, vier gleiche Transporter einkaufen, zur HU vorbereiten, liefern.

*Erste Entscheidung `finanzierung`, nach Lenas Rechnung:*

**Lena** *(am Telefon):* Vier Transporter, sechzig Tage. Das ist ein Loch in der Kasse, so groß wie zwei Monatsraten. Ich sag's nur.

▸ `finanzierung=rahmen` **Sibel um eine Rahmenerhöhung bitten.**
**Sibel:** Ich kann den Rahmen erhöhen. Ich sage Ihnen nur vorher, dass Sie ihn dann auch verbrauchen werden. *(Sie sagt es einmal, nicht zweimal.)*

▸ `finanzierung=absagen` **Nur zwei liefern und es offen sagen.**
**Paula:** Zwei. *(Sie schreibt es aufs Klemmbrett.)* Dann ohne Prämie. Aber Sie haben's mir vorher gesagt. Das merk ich mir.

*Zweite Entscheidung `rahmenvertrag`, nach der Lieferung:*

**Paula:** Ich biete Ihnen die ganze Flotte an. Wartung, Ersatz, Tausch. Sechzig Tage wie immer.

▸ `rahmenvertrag=annehmen` **Annehmen: feste Auslastung, gebundenes Kapital.**
**Paula:** Gut. Danke. *(Ein ehrliches Danke, kurz.)*
*Paula wird Dauerkundin mit sechzig Tagen Zahlungsziel. Bricht ihr Bau ein, kommt die Absage ohne Vorwarnung von ihr, aber mit Vorwarnung von Sibel.*

▸ `rahmenvertrag=ablehnen` **Ablehnen: Freiheit mit leeren Wochen.**
**Paula:** Auch gut. Dann kauf ich einzeln, wenn's passt. *(Sie fragt nie wieder nach einem Rahmenvertrag.)*

---

## Rettungen (`art_rettung`)

### Das Auto seiner Mutter (`nq_jonas_mutterauto`)

**Schrottplatz Immen · Vormittag.** *Der Verwertungsnachweis ist das letzte Blatt in der Historie.*

*Ein alter Vorlander Kurant mit HU-Mängelbericht unter dem Scheibenwischer. Jonas steht daneben und tritt gegen einen Reifen, nicht fest.*

**Jonas:** Ist durch die HU gefallen. Meine Mutter braucht den für die Nachtschicht, der Bus fährt um die Zeit nicht. Ich hab gesagt, ich frag mal. Also: ich frag mal.

⟶ Den Wagen bei Immen prüfen, die Reparatur planen, durch die Nachprüfung bringen.

*Entscheidung `reparatur`, nach der Diagnose:*

**Bruno** *(klopft unten an den Schweller):* Durch. Richtig machen: neunhundert. Flicken: dreihundertfünfzig, hält zwei Jahre, dann ist er wieder da.

▸ `reparatur=richtig` **Richtig machen: Teile zahlt die Mutter, Arbeit der Hof.**
**Jonas:** Echt jetzt? *(Er schweigt eine Weile, was er sonst nie tut.)* Dann mach ich die Arbeit aber ordentlich. Also wirklich ordentlich.
*Jonas arbeitet ab jetzt sorgfältiger; seine Fehlerquote sinkt messbar (K10, Arbeitshistorie).*
**Jonas' Mutter** *(eine Woche später, mit Kuchen im Tor):* Er hat mir erklärt, was ein Schweller ist. Zweimal. Ich hab's beim ersten Mal verstanden, aber ich hab ihn reden lassen.

▸ `reparatur=flicken` **Flicken und offen sagen, dass es zwei Jahre hält.**
**Jonas:** Zwei Jahre ist gut. In zwei Jahren hab ich die Prüfung. *(Er sagt es, als wäre es sicher.)*
*Eine Notlösung mit Offenlegung; in zwei Spieljahren kommt der Wagen zurück.*

▸ `reparatur=ablehnen` **Ablehnen: lohnt sich nicht.**
*Der Wagen wird verwertet. Jonas sagt nichts. Am nächsten Tag kommt er zu spät.*

### Die Scheune am Schartenhof (`nq_scheune_schartenhof`)

**Klassikerhalle Oberdorne · Nachmittag.** *Jeder hier weiß, wessen Auto das war. Keiner sagt es dir beim ersten Besuch.*

**Norbert:** Der Wagen stand auf dem Schartenhof in der Scheune. 1994 abgemeldet, seitdem nichts. Ein Berghauer Trutz, letzte Serie. Der Sohn will ihn weghaben, und am Freitag kommt der Verwerter.
**Norbert:** Ich sag nicht nein. Ich sag: fahr einmal hin, trink einen Kaffee und frag nicht nach dem Preis.

⟶ Hinfahren, Kaffee trinken, Rahmen, Hohlräume und Papiere prüfen, mit dem Sohn einig werden.

**Der Sohn** *(in der Scheunentür, mit Kaffeebecher):* Mein Vater hat jeden Sonntag die Plane abgemacht und wieder draufgelegt. Dreißig Jahre. Gefahren ist er nie mehr. Ich will nur, dass der Platz frei wird.

*Entscheidung `zukunft`, wenn der Trutz auf dem Hof steht:*

▸ `zukunft=erhalten_verkaufen` **Erhalten und an einen Liebhaber im Becken verkaufen.**
**Norbert** *(kommt am Tag der Übergabe vorbei, geht einmal um den Wagen, sagt nichts, dann):* Gut. *(Er legt einen dicken Ordner auf den Schreibtisch.)* Das ist das Verzeichnis. Alles, was im Becken noch in Scheunen steht.

▸ `zukunft=museum` **Behalten und im Schauraum ausstellen.**
*Der Trutz steht im Schauraum, Kapital gebunden (K3, Sammlerfahrzeug). Samstags kommen Leute, die nichts kaufen und lange bleiben.*
**Norbert:** Im Schauraum. *(Pause.)* Auch eine Art, ihn zu erhalten.

▸ `zukunft=teile` **In Teilen verkaufen – das bringt am meisten.**
*Mehr Erlös. Norbert gibt nie wieder einen Hinweis. Er sagt nicht, warum.*

### Brunos erster Werkstattwagen (`nq_bruno_werkstattwagen`)

**Werkstatt Kessel · Morgen.** *Vor dem Tor ein Berghauer Lastwang von 1989, HU-Plakette abgelaufen. Bruno wischt mit dem Ärmel die Scheibe.*

**Bruno:** Kommt nicht mehr durch. Brauch ich auch nicht. *(Er wischt weiter.)*
**Bruno:** Den hab ich 1989 gekauft, als ich die Werkstatt aufgemacht hab. Hat mehr Kilometer als ich Haare.

⟶ Den Wagen mit Bruno durchgehen, ein nicht lieferbares Teil ersetzen, durch die HU bringen.

**Bruno** *(beim Durchgehen):* Hör mal. Das ist kein Lager, das ist eine Antriebswelle. Lager singt, Welle klackt.

*Entscheidung `besitz`, nach der bestandenen HU:*

▸ `besitz=bruno_behaelt` **Bruno behält ihn, du zahlst die Teile.**
**Bruno** *(hustet, lange):* Dann schuld ich dir was. *(Pause.)* Drei Abende. Ich zeig dir, wie man hört. Dann sparst du dir die Hälfte der Prüfungen.
*Bruno bietet den Lehrgang von sich aus an; seine dritte Stufe kommt früher.*

▸ `besitz=hofwagen` **Du kaufst ihn als Hofwagen.**
**Bruno:** Dann fährt er wenigstens. *(Er legt den Schlüssel auf den Tisch und zieht die Hand nicht gleich weg.)*
*Ein Transporter für Überführungen. Bruno kommt jede Woche vorbei und sieht nach ihm.*

---

## Erbschaft und Nachlass (`art_erbschaft`)

### Der Wagen in der Garage (`nq_nachlass_nachbarin`)

**Wohnung über dem Hof · Abend.** *Greta mit einer älteren Frau am Küchentisch. Auf dem Tisch ein Fahrzeugbrief und eine Schachtel mit Schlüsseln.*

**Greta:** Sie singt bei mir im Chor. Ihr Mann ist im Sommer gestorben. In der Garage steht sein Kombi und dreißig Jahre Werkzeug.
**Die Witwe:** Ich weiß nicht, was der wert ist. Ich weiß nur, dass er jeden Samstag gewaschen wurde.
**Greta:** Nenn ihr einen fairen Preis. *(Sie sieht den Spieler an, nicht die Witwe.)*

⟶ Den Kombi prüfen und schätzen, ein Angebot machen.

*Entscheidung `preis`, am Küchentisch:*

*Greta sitzt daneben.*

▸ `preis=fair` **Den Marktwert minus Aufbereitung und Standkosten bieten und vorrechnen.**
*Der Spieler schreibt drei Zeilen auf einen Zettel: Marktwert, Aufbereitung, Standkosten. Darunter das Angebot.*
**Die Witwe:** So genau hat mir das noch keiner aufgeschrieben.
**Greta** *(am Sonntag nach dem Chor):* Ich hab's erzählt. Zwei aus dem Sopran haben auch noch was in der Garage.

▸ `preis=niedrig` **Niedrig bieten. Sie nimmt jedes Angebot.**
**Die Witwe:** Ja. Wenn Sie meinen.
*Greta steht auf und geht in die Küche. Sie kommt nicht wieder, solange der Spieler da ist. Ihre Küchentischszenen fallen für ein Quartal aus.*

▸ `preis=vermitteln` **Nicht selbst kaufen, sondern gegen kleine Gebühr vermitteln.**
**Die Witwe:** Dann bekomme ich mehr?
*Der Spieler nickt:* „Ja. Ich bekomme weniger."
**Greta** *(leise, zur Witwe):* So hat er's früher auch gemacht. Manchmal.

### Walters Wagen (`nq_walters_privatwagen`)

**Hof Dornegg · Abend.** *Wagen 1, der Nirako Yurano. Lena steht mit dem Laptop auf der Motorhaube, Greta am Fenster oben.*

**Lena:** Die Kasse für die nächsten vier Wochen. *(Sie dreht den Laptop.)* Der Wagen bringt nach K1 {erloes} Rohertrag. Das ist eine Rate.
**Greta** *(von oben, durchs offene Fenster):* Der bleibt.
**Lena:** Oma, das ist ein Auto.
**Greta:** Das ist seins.

⟶ Den Wagen prüfen und den Marktwert ermitteln, mit Lena die Kasse der nächsten vier Wochen ansehen.

*Entscheidung `verbleib`:*

▸ `verbleib=verkaufen` **Verkaufen.**
*Kasse plus Rohertrag nach K1. Greta schaut eine Woche nicht aus dem Fenster. Elfi merkt es zuerst.*
**Elfi:** Greta war heute nicht am Fenster. Ich sag ja nichts.

▸ `verbleib=privatwagen` **Als eigenen Privatwagen behalten.**
*Kein Erlös. Der Yurano steht in der Hofansicht. Sonntags fährt Greta mit, zum See, und sagt unterwegs fast nichts.*

▸ `verbleib=greta` **Greta schenken.**
**Greta:** Ich hab keinen Führerschein mehr. *(Pause.)* Danke.
**Lena:** Das ist Unsinn. *(Sie sagt es einmal und dann nie wieder.)*

### Die zwölf Plätze (`nq_lenkeit_zwoelf_plaetze`)

**Autohaus Lenkeit · Vormittag.** *Eichenschreibtisch, Kuchen auf einem Teller, eine Preisliste von 1998 unter Glas. Udo Lenkeit steht auf, als der Spieler hereinkommt.*

**Udo:** Ich will aufhören. Ich verkaufe zwölf Autos im Monat und schlafe gut. Ich will einmal ausschlafen.
**Udo:** Nordkranz hat mir ein Angebot gemacht. Ich hab gerechnet. Meine Rente hängt dran. *(Pause.)* Ich frag dich zuerst. Dein Großvater und ich haben uns zwanzig Jahre dieselben Kunden weggenommen. Das war das Beste an der Arbeit.

⟶ Udos Bestand von zwölf Fahrzeugen bewerten, mit Sibel einen Standort in Grauthal-Mitte durchrechnen, mit Udo verhandeln.

*Entscheidung `uebernahme`:*

▸ `uebernahme=uebernehmen` **Übernehmen als Zweigbetrieb Grauthal.**
**Udo:** Dann hab ich's richtig gemacht. *(Er schiebt einen Karteikasten über den Tisch.)* Dreißig Jahre Kunden. Die Hälfte ist tot, die andere Hälfte kauft bei dir, wenn du sie anständig behandelst.
*Ein zweiter Standort, nur kostendeckend unter eigener Verwaltung (Leitplanke: keine passive Geldquelle).*

▸ `uebernahme=absagen` **Absagen und Udo zu Nordkranz raten.**
**Udo:** Ehrlich. *(Er schneidet Kuchen.)* Dann bleiben wir Freunde, und ich geh zu Vera Halm.
*Nordkranz hat ab dann zwei Standorte in der Stadt. Udo kommt weiter zum Stammtisch.*

▸ `uebernahme=druecken` **Den Preis drücken, weil er keine Wahl hat.**
**Udo** *(steht auf, bevor der Spieler fertig ist):* Danke für den Besuch.
*Udo verkauft an Nordkranz und spricht nie wieder mit dem Spieler.*

---

## Betrugsfälle (`art_betrugsfall`)

### Die Tachoserie (`nq_tacho_serie`)

**Prüfstelle Grauthal · Nachmittag.** *Ilka hat drei Gutachten nebeneinander auf die Motorhaube gelegt.*

**Ilka:** Drei Gutachten, dasselbe Muster. Privatverkäufer aus Walbek, Kilometerstand zu glatt. Achtundsechzigtausend, einundsiebzigtausend, neunundsechzigtausend. Bei Autos, deren Bremsscheiben nach zweihunderttausend aussehen.
**Ilka:** Eins davon steht vielleicht auf Ihrem Hof. *(Sie tippt auf ein Kennzeichen.)*

⟶ Die Historie mit Werkstattbelegen vergleichen, die Gegenprobe über den Steuergerätespeicher machen, die Manipulation nachweisen.

*Entscheidung `vorgehen`, wenn der Nachweis steht:*

▸ `vorgehen=anzeige` **Anzeige gegen den Verkäufer, Wagen zurückgeben.**
**Ilka:** Gut. *(Sie schreibt eine Nummer auf.)* Die nächsten zwei Gutachten zum halben Satz. Nicht als Belohnung. Weil Sie mir Arbeit erspart haben.
**Mila** *(beim nächsten Termin):* Ich hab Ihre Anzeige gesehen. Ordentlich ausgefüllt. Das sehe ich selten.

▸ `vorgehen=zurueck_still` **Still zurückgeben, keine Anzeige.**
*Das Geld kommt zurück. Der Verkäufer macht weiter.*
**Ilka:** *(Sie sagt dazu nichts. Sie packt die drei Gutachten zusammen.)*

▸ `vorgehen=weiterverkaufen` **Mit dem falschen Stand weiterverkaufen.**
*Eine eigene Täuschung im Spielstand. Ilka hat das Gutachten.*
**Ilka** *(am Telefon, eine Woche später):* Ich hab das Kennzeichen im Portal gesehen. Mit dem alten Stand. *(Pause.)* Rufen Sie mich nicht mehr an.
*Ilka bricht den Kontakt dauerhaft ab.*

### Die Vorkasse-Inserate (`nq_fake_inserate`)

**Zulassungsstelle · 7:05 Uhr.** *Am Schalter hängt ein Zettel, mit Tesafilm, schief: „Vorsicht: Inserate mit Vorkasse. Fahrzeuge existieren nicht."*

**Mila:** Drei Leute diese Woche. Haben Geld überwiesen für Autos, die es nicht gibt. Eine davon war Lehrerin. *(Pause.)* Sehen Händler so was? Ich frag nur.

⟶ Zwei Fake-Inserate erkennen und mit Indizien melden.

*Entscheidung `melden`:*

*Melden kostet eine Stunde Papier.*

▸ `melden=melden` **Melden.**
**Mila** *(nimmt die zwei Ausdrucke, stempelt sie):* Ordentlich. *(Pause.)* Ich hab für Händler einen eigenen Schalter. Der ist ab nächster Woche auch für Sie.

▸ `melden=ignorieren` **Ignorieren.**
*Keine Folge. Der Zettel hängt eine Woche länger.*

### Die Kette der Vorbesitzer (`nq_teichmann_kette`)

**Hof Dornegg · Morgen.** *Teichmann steht wieder auf dem Hof. Diesmal schaut er den Spieler an, nicht den Boden.*

**Teichmann:** Ich hab den Kollegen angerufen. Er hat den Kombi 2014 verkauft. An wen, weiß er nicht mehr. *(Pause.)* Fährt der noch? Ich muss das wissen.

⟶ Die Halterkette über die Zulassungsstelle nachvollziehen, den heutigen Halter finden, ein Gutachten über die alte Reparatur, den Fall schließen.

**Mila** *(am Donnerstag um sieben, mit einem Ausdruck):* Vier Halter. Der letzte seit 2016. Ein Rentner im Kranweg. *(Sie schiebt das Blatt hinüber.)* Sie haben das nicht von mir, Sie haben das vom Formular.

**Ilka** *(unter dem Kombi, mit Lampe):* Der Längsträger ist damals nur gerichtet worden, nicht ersetzt. Und jetzt rostet er von innen. Verkehrsunsicher. Ich schreib das so.

**Der Rentner** *(im Garagentor, Hut auf):* Der fährt doch. Jeden Mittwoch zum Markt.

*Entscheidung `halter`:*

▸ `halter=tausch` **Ihm einen sicheren Wagen zum Einkaufspreis anbieten und den Kombi verwerten.**
**Der Rentner:** Zum Einkaufspreis? Warum?
**Teichmann** *(neben dem Spieler):* Weil's eine lange Geschichte ist. Ich erzähl sie Ihnen.
*Die Kette ist geschlossen. Teichmann gibt dem Spieler die Hand.*
**Derya** *(eine Woche später, am Telefon):* Ich hab von einem Kombi gehört, der vier Halter lang einen Schaden hatte. Darf ich darüber schreiben?

▸ `halter=informieren` **Ihn informieren und das Gutachten schenken.**
**Der Rentner** *(liest, langsam):* Verkehrsunsicher. *(Er faltet das Gutachten und steckt es in die Jacke.)* Ich lass das machen.
*Ob er es tut, sieht der Spieler nie.*

▸ `halter=ruhen` **Es ruhen lassen.**
*Teichmann kommt nicht mehr. Der Fall bleibt in der Akte „T. 2008" offen, mit einem Datum ohne Ende.*

### Das falsche Serviceheft (`nq_kuell_papiere`)

**Auktionshalle Lindhafen · Mittag.** *Küll mit zwei Telefonen, eins davon klingelt. Er drückt es weg.*

**Küll:** Das Los von letzter Woche. Das Serviceheft. *(Er sieht kurz zur Seite.)* Die Stempel sind falsch. Hab ich nicht gewusst. Sag ich Ihnen jetzt.
**Küll:** Zweihundert Ausgleich, und wir regeln das leise. Der Einlieferer ist ein Kunde von mir.

⟶ Die Stempel gegen die Werkstattdaten prüfen, mit Küll sprechen.

*Entscheidung `loesung`:*

▸ `loesung=leise` **Die 200 Euro nehmen und den Wagen mit Offenlegung verkaufen.**
**Küll:** Gut. *(Er zählt zwei Scheine ab.)* Dann schulde ich Ihnen was. Ich vergesse so was nicht.
*Küll schuldet dem Hof einen Gefallen. Der Einlieferer macht weiter.*

▸ `loesung=melden` **Der Auktionshalle melden, Rückabwicklung.**
**Küll** *(nach einer langen Pause):* Dann ist meine Kommission weg. *(Er steckt das Telefon ein.)* Respekt. Ehrlich. Hätte ich nicht gemacht.
*Küll respektiert den Hof danach mehr, nicht weniger.*

---

## Gefallen für Nachbarn (`art_gefallen`)

### Der Lieferwagen der Bäckerei (`nq_elfi_lieferwagen`)

**Bäckerei Trommer · 4:40 Uhr.** *Erster Frost. Elfis Lieferwagen steht vor der Backstube und macht beim Anlassen nur ein Klicken.*

**Elfi** *(klopft ans Hoftor, Mehl an den Händen):* Bist du wach? Natürlich bist du wach, du hast ja Licht. Der springt nicht an. Um fünf müssen die Brötchen ins Pflegeheim, sonst frühstücken achtzig Leute Zwieback.

⟶ Den Lieferwagen prüfen, reparieren oder Ersatz finden.

*Entscheidung `leihwagen`, bis die Lösung steht:*

▸ `leihwagen=bestand` **Ein Fahrzeug aus dem Bestand leihen.**
*Kilometer und Standtage laufen auf dem Bestandswagen (K1).*
**Elfi** *(am nächsten Morgen, zu jedem Kunden):* Der vom Hof hat mir sein Auto geliehen. Um Viertel vor fünf. Ich sag ja nichts, ich sag's nur.

▸ `leihwagen=tarek` **Tarek fragen, ob die Spedition einen Wagen hat.**
**Tarek** *(verschlafen am Telefon):* Für Elfi? Klar. Die hat mir mit zwölf Kuchen geschenkt, wenn meine Mutter Nachtschicht hatte.
*Zählt bei Tarek als Gefallen, nicht als Auftrag.*

▸ `leihwagen=nein` **Keinen Leihwagen.**
*Elfi fährt mit dem Fahrrad, zwei Körbe am Lenker. Ihr Morgensatz ist eine Woche lang kürzer.*

### Tareks Auto (`nq_tarek_eigener_wagen`)

**Speditionshof Walbek · Abend.** *Tarek lehnt an einem gepflegten Kompakten. Sonnenbrille im Haar, die Hände in den Taschen.*

**Tarek:** Kannst du den verkaufen? Schnell. Frag nicht.
▸ „Warum so schnell?"
**Tarek:** Hab ich doch gesagt. Frag nicht.

*Tarek sieht auf die Laderampe. Er wartet, ob noch etwas kommt.*

▸ „Tarek. Warum?"
**Tarek** *(nach einer Weile, leiser):* Ich hab Geld geliehen. Von Leuten, bei denen man nicht zu spät zahlt. Mehr will ich nicht erzählen.

*Wer nur einmal fragt, erfährt den Grund nicht. Die Szene läuft weiter, Tarek bleibt freundlich.*

⟶ Den Wagen ehrlich bewerten, einen Weg wählen.

*Entscheidung `weg`:*

▸ `weg=ankauf_fair` **Zum fairen Händlereinkaufspreis selbst kaufen.**
**Tarek:** Danke. *(Er zählt das Geld nicht.)* Ich meld mich.
*Tarek hat Geld, der Hof ein Auto mit normaler Marge.*

▸ `weg=kommission` **In Kommission verkaufen; dauert länger, bringt ihm mehr.**
**Tarek:** Länger? *(Pause.)* Dann bleib ich halt zwei Wochen. Hab ich lange nicht gemacht.
*Ein Stellplatz ist belegt, kein Kapital gebunden. Tarek bleibt zwei Wochen in der Stadt.*

▸ `weg=ausnutzen` **Billig kaufen, er hat keine Wahl.**
**Tarek:** Okay. *(Er nimmt das Geld und den Schlüssel vom Brett.)* Okay.
*Tarek meldet sich nicht mehr. Die Figur ist für diesen Spielstand verloren.*

### Parkplatz zum Hafenfest (`nq_hafenfest_hof`)

**Bäckerei Trommer · Donnerstag.** *Ein Plakat im Fenster: Hafenfest Walbek, Samstag und Sonntag.*

**Elfi:** Zum Hafenfest fehlen Parkplätze, wie jedes Jahr. Dein Großvater hat samstags den Hof aufgemacht, für die Nachbarn. Dann ist kein Verkauf. Dafür Bratwurst. Machst du das auch?

⟶ Den Bestand umstellen, damit Platz wird.

*Entscheidung `samstag`:*

▸ `samstag=oeffnen` **Den Hof öffnen.**
*Kein Verkauf an diesem Samstag. Am Abend stehen dreißig Autos auf dem Hof, die keinem gehören, und Bruno grillt.*
**Elfi** *(am Sonntagmorgen):* Die Pries hat gefragt, ob du nächstes Jahr wieder aufmachst. Ich hab ja gesagt. Ich sag ja nichts.

▸ `samstag=verkaufen` **Normal verkaufen.**
*Normaler Umsatz.*
**Elfi** *(im nächsten Juni, am selben Fenster):* Zum Hafenfest fehlen Parkplätze. Wie jedes Jahr.

---

## Wettbewerb gegen Nordkranz (`art_wettbewerb_nordkranz`)

### Der Preiskampf (`nq_preiskampf`)

**Büro · Morgen.** *Im Inserateportal stehen die Kleinwagen von Nordkranz sechs Prozent unter dem Hof. Lena hat die Liste ausgedruckt und mit Textmarker angestrichen.*

**Lena:** Vier Monate, hat sie gesagt. Ich hab's ausgerechnet. Wir halten das bei gleichem Einkauf nicht vier Monate. Wir halten das zehn Wochen.

⟶ Den Marktbericht lesen, den Einkauf anpassen, vier Wochen ohne Liquiditätswarnung überstehen.

*Entscheidung `antwort`:*

▸ `antwort=nische` **Ausweichen: Fahrzeuge unter 3.000 Euro, Transporter mit Historie, Klassiker.**
*Der Hof wird für Nischen bekannt.*
**Vera** *(nach vier Monaten, im Hebebock, im Vorbeigehen):* Ich hab die Preise wieder hochgesetzt. Sie verkaufen ja nichts mehr, was ich auch verkaufe.

▸ `antwort=zugestaendnisse` **Halten mit Zugeständnissen statt Nachlass: Winterräder, Übergabe, Gewährleistung.**
*Kleinere Marge, gleiche Kunden; die Verhandlungsmeisterschaft wächst schneller.*
**Hanne** *(beim Kauf):* Bei denen drüben ist es billiger. Bei Ihnen sind die Winterräder dabei. *(Sie rechnet.)* Ich bleib.

▸ `antwort=mitgehen` **Mitgehen und unter Marge verkaufen.**
*Der Hof verliert jeden Monat Geld. Das ist erlaubt, nur teuer.*
**Sibel** *(Brief, zwei Wochen später):* Ich kündige Ihnen hiermit an, was Sie in sechs Wochen sehen werden. Rufen Sie mich an, bevor es so weit ist.

### Die geteilte Auktion (`nq_geteilte_auktion`)

**Auktionshalle Lindhafen · 8:30 Uhr.** *Ein Leasingrücklauf, acht Fahrzeuge, nur als Paket. Vera Halm steht neben dem Spieler, nicht gegenüber.*

**Vera:** Acht Autos, ein Los. Für mich sind fünf interessant, für Sie drei. Ich schlage vor, wir teilen. Ich biete, Sie zahlen Ihren Teil.
**Küll** *(von hinten, leise):* Machen Sie das nicht ohne Limit.

⟶ Den eigenen Anteil bewerten und ein Limit setzen, Veras Angebot beantworten.

*Entscheidung `angebot`:*

▸ `angebot=annehmen` **Annehmen.**
**Vera:** Gut. Ich übernehme den Transport für alle acht.
*Weniger Risiko. Vera trägt den Transport und weiß danach genau, was der Hof kauft.*

▸ `angebot=nachverhandeln` **Annehmen, aber die drei besten Lose fordern.**
**Vera** *(lacht, kurz und echt):* Die drei besten. *(Sie streicht zwei auf ihrer Liste an.)* Zwei. Mehr nicht. Respekt.

▸ `angebot=ablehnen` **Ablehnen und allein bieten.**
**Vera:** Auch gut. Dann sehen wir uns gleich. *(Sie geht auf die andere Seite der Halle.)*
*Der Hof bietet gegen Nordkranz. Wer Küll vorher etwas gesagt hat, bietet gegen jemanden, der es weiß.*

### Das Angebot an Jonas (`nq_jonas_abwerbung`)

**Eigene Werkstatt · Feierabend.** *Jonas wäscht nicht. Er sitzt auf einem Reifenstapel und hält einen Brief in Nordkranz-Blau.*

**Jonas:** Die haben mir geschrieben. Mehr Geld. Feste Zeiten. Kein Samstag. *(Er hält den Brief hin.)* Was würden Sie machen? An meiner Stelle?

⟶ Mit Jonas über Lohn und Aufgaben verhandeln.

*Entscheidung `antwort`:*

▸ `antwort=verantwortung` **Die Aufbereitung in eigener Verantwortung.**
**Jonas:** Also … ich entscheide, was gemacht wird? *(Pause.)* Dann sag ich Ihnen gleich: Der Blaue braucht keine Politur, der braucht eine Felgenreinigung. Und das ist nicht verhandelbar.
*Jonas bleibt und widerspricht zum ersten Mal fachlich. Die Standzeit sinkt (K10).*

▸ `antwort=geld` **Mehr Gehalt.**
**Jonas:** Okay. Ja. Okay. *(Er faltet den Brief klein.)*
*Jonas bleibt; die Personalkosten steigen nach K1.*

▸ `antwort=ziehen_lassen` **Ihm raten zu gehen.**
**Jonas:** Echt? *(Er sieht auf den Brief.)* Ja. Wahrscheinlich ist das richtig.
*Jonas geht zu Nordkranz und grüßt weiter über die Straße. Der Hof sucht einen Aufbereiter (K10).*

### Der Blindgebot-Posten (`nq_kuell_blindgebot`)

**Auktionshalle Lindhafen · Vormittag.** *Ein Posten im Blindgebot, sechs Kompakte. Küll hält den Katalog so, dass der Spieler die Seite sieht.*

**Küll:** Lief vorne gut, sag ich Ihnen. Nordkranz bietet auch. *(Pause.)* Wie hoch gehen Sie? Nur damit ich weiß, ob ich Sie anrufen soll, wenn's knapp wird.

⟶ Ein Limit aus der Einkaufsgrenze setzen, bieten.

*Entscheidung `kuell_info`:*

▸ `kuell_info=wahr_knapp` **Eine wahre, aber ungenaue Zahl.** „Irgendwo um die Grenze. Nicht drüber."
**Küll** *(grinst):* Ehrlich und nichtssagend. Gut. *(Beim nächsten Posten ruft er an, bevor ein anderer davon weiß.)*

▸ `kuell_info=falsch` **Eine falsche Zahl, um Nordkranz in die Irre zu führen.**
*Es klappt einmal. Nordkranz bietet zu niedrig.*
**Küll** *(beim nächsten Mal, ohne Grinsen):* Ich hab hier noch was. Will sonst keiner.
*Ab jetzt bekommt der Hof von Küll nur noch Lose, die er sonst nicht loswird.*

▸ `kuell_info=nichts` **Nichts sagen und selbst bieten.**
**Küll:** Auch eine Antwort. *(Er notiert nichts.)*
*Keine Information fließt; der Hof trägt den halben Tag Fahrt.*

### Zwei Filialen, nicht eine (`nq_sibel_andeutung`)

**Regionalbank Grauthal · Vormittag.** *Sibel Arlan blättert in einem Liquiditätsplan über zwölf Wochen. Sie liest jede Zeile, auch die leeren.*

**Sibel:** Ordentlich. *(Sie blättert zurück.)* Sie rechnen mit Walbek. Das ist richtig. *(Pause.)* Seegrund wird interessant. Für mehrere.
▸ „Für wen?"
**Sibel:** Ich habe gesagt, für mehrere. *(Sie trinkt Tee.)* Rechnen Sie es durch, wenn Sie mögen. Ich schaue es mir an.

⟶ Einen Liquiditätsplan über zwölf Wochen vorlegen, einen Standort Seegrund durchrechnen.

*Entscheidung `seegrund`:*

▸ `seegrund=zuvorkommen` **Zweigbetrieb Seegrund eröffnen.**
**Sibel:** Dann erhöhe ich den Rahmen einmal ohne Bürgschaft. Einmal. *(Sie schreibt es in ihr Notizbuch, nicht in den Rechner.)*
*Ein zweiter Standort, nur kostendeckend unter eigener Verwaltung. Nordkranz baut dort nicht.*

▸ `seegrund=abwarten` **Abwarten.**
*Ein halbes Jahr später eröffnet Nordkranz in Seegrund. Die Cabriosaison am See wird enger.*
**Elfi:** Die Blauen haben jetzt auch am See was. Ich sag ja nichts.

---

## Behördenärger (`art_behoerde`)

### Das Kurzzeitkennzeichen (`nq_kurzzeitkennzeichen`)

**Büro · Morgen.** *In der Post ein Umschlag vom Ordnungsamt. Jonas steht in der Tür und sieht ihn auch.*

*Bußgeldbescheid: Fahrt mit Kurzzeitkennzeichen zu einem nicht zulässigen Zweck (Einkauf). Fahrer: Wiegand, Jonas.*

**Jonas:** Ich war nur kurz beim Großmarkt. Mit dem Grünen, weil der eh überführt werden musste. Ich dachte, das ist dasselbe.
**Mila** *(am Telefon, als der Spieler anruft):* Kurzzeitkennzeichen sind für Prüfung, Überführung, Zulassung. Nicht für Brötchen. *(Pause.)* Ich hab's nicht geschrieben. Ich hab's nur gestempelt.

⟶ Den Bescheid lesen und das Fahrtenbuch prüfen, eine Regel für Überführungen festlegen.

*Entscheidung `umgang`:*

▸ `umgang=hof_zahlt` **Der Hof zahlt, Jonas führt ab jetzt das Fahrtenbuch.**
**Jonas:** Ich? Das ganze Buch? *(Er nimmt es, als wäre es schwer.)* Okay. Dann steht da ab jetzt alles drin.
*Jonas wird zuverlässiger; Mila sieht beim nächsten Vorgang ein sauberes Fahrtenbuch.*

▸ `umgang=jonas_zahlt` **Jonas zahlt selbst.**
**Jonas:** In Raten geht? *(Er zählt etwas an den Fingern ab.)* Ich sag's meiner Mutter. Die erfährt das sowieso.
*Keine weitere Folge.*

▸ `umgang=einspruch` **Einspruch mit einer Ausrede.**
**Mila** *(beim nächsten Termin, ohne aufzusehen):* Ihr Einspruch ist eingegangen. *(Sie macht eine kleine Notiz auf einem Zettel, der nicht zum Vorgang gehört.)*
*Mila setzt den Hof auf ihre kleine Liste; der nächste Vorgang wird geprüft.*

### Diesel vor dem Stichtag (`nq_umweltzone_tausch`)

**Autohaus Lenkeit · Nachmittag.** *Fünf Diesel auf Udos Hof in Grauthal-Mitte. An der Scheibe des Büros ein Ausschnitt aus dem Anzeiger: Umweltzonenprüfung in 28 Tagen.*

**Udo:** In der Stadt will die keiner mehr. In Walbek fahren die Leute Diesel, weil sie Anhänger ziehen. *(Er legt eine Liste hin.)* Ich schlag einen Tausch vor. Meine Diesel zu dir, deine Benziner zu mir.
**Udo:** Ich hab Zeit bis zum Stichtag. Danach hab ich keine mehr.

⟶ Udos Diesel bewerten, tauschen: Diesel nach Walbek, Benziner nach Mitte.

*Entscheidung `tausch`:*

▸ `tausch=fair` **Zum Marktwert je Region tauschen.**
**Udo:** Fair. *(Er legt einen kleinen Umschlag dazu.)* Der Ausgleich. Und die hier. *(Ein Ordner.)* Meine Vergleichspreise, jede Woche, ein Jahr lang. Ich hab sie sonst keinem gegeben.

▸ `tausch=ausnutzen` **Seinen Druck ausnutzen.**
**Udo:** Hm. *(Er unterschreibt.)* Du hast es gelernt. Nur nicht von deinem Großvater.
*Mehr Rohertrag. Udo kommt nicht mehr zum Stammtisch, wenn der Spieler dort ist.*

### Die Betriebsprüfung (`nq_betriebspruefung`)

**Büro · Montag, 8:00 Uhr.** *Zwei Leute vom Ordnungsamt mit Aktentaschen. Mila ist nicht dabei; ihr Name steht unten auf dem Schreiben.*

*Wer dreimal auffällt, wird geprüft. Angekündigt wurde es nicht.*

**Lena** *(am Abend davor, mit einem Ordner unter dem Arm):* Ich hab gehört, morgen kommt die Prüfung. Elfi hat's mir erzählt. *(Pause.)* Natürlich hat Elfi es mir erzählt. Gib mir die Belege der letzten drei Monate.

⟶ Belege zusammenstellen, die Prüfung durchstehen.

*Entscheidung `haltung`:*

▸ `haltung=offen` **Alles offenlegen, Fehler zugeben.**
*Ein kleines Bußgeld. Die Prüfer gehen um halb zwölf.*
**Mila** *(beim nächsten Termin):* Ich hab Sie von meiner Liste gestrichen. *(Pause.)* Welche Liste, fragen Sie jetzt nicht.

▸ `haltung=lena` **Lena führt das Gespräch.**
**Lena:** Gut. Du kochst Kaffee und sagst nichts. *(Sie regelt es, sachlich, in zwei Stunden.)*
**Lena** *(ein Quartal lang, bei jedem Besuch):* Belege. *(Sie sagt nur dieses Wort.)*

---

## Pressetermine (`art_presse`)

### Ein Satz für die Serie (`nq_serie_ein_satz`)

**Redaktion Anzeiger · Vormittag.** *Ein Großraumbüro mit vier Schreibtischen, drei leer. Derya Kolbe mit Aufnahmegerät und Notizblock.*

**Derya:** Ich habe mit vier Händlern gesprochen. Drei sagen, Historie sei Nebensache. Was sagen Sie?
**Derya:** Ein Satz. Freiwillig. Ich zitiere wörtlich, auch das Ungeschickte.

⟶ Einen Fall mit geschlossener Historie als Beleg zeigen, den Satz sagen.

*Entscheidung `satz`:*

▸ `satz=mit_beleg` **Den Satz mit dem Beleg.** *Der Spieler legt eine Fahrzeugmappe auf den Tisch: alle Halter, alle Rechnungen, eine Lücke, geschlossen.*
**Derya** *(blättert, langsam):* Das darf ich fotografieren? *(Sie fotografiert.)* Ich komme wieder. Für die Gegenprobe. Das ist kein Misstrauen, das ist Arbeit.

▸ `satz=werbung` **Einen Werbesatz ohne Beleg.** „Bei uns ist jedes Auto geprüft."
**Derya:** Notiert. *(Sie schreibt einen Zusatz dahinter.)* Mit dem Hinweis „ohne Beleg". So steht's dann auch drin.

### Der Leserbrief (`nq_leserbrief`)

**Redaktion Anzeiger · Nachmittag.** *Derya hat einen Ausdruck vor sich. Ein Leserbrief, drei Absätze, viele Ausrufezeichen.*

**Derya:** Ein Kunde von Ihnen. Reklamation, und er ist wütend. Der Brief geht übermorgen in Druck. Ich möchte vorher Ihre Stellungnahme. Wenn Sie keine geben, schreibe ich das auch.
**Der Kunde** *(im Brief):* „… und dann sagt man mir, das sei ein Verschleißteil! Nach sechs Wochen!"

⟶ Den Fall nachlesen: Vertrag, Offenlegung, Gewährleistung. Antworten.

*Entscheidung `antwort`:*

▸ `antwort=fakten` **Sachlich mit Fakten, und dem Kunden eine Lösung anbieten.**
*Drei Sätze: was im Vertrag stand, was die Gewährleistung deckt, was der Hof trotzdem anbietet.*
**Derya:** Das drucke ich direkt darunter. *(Pause.)* Er wird trotzdem wütend sein. Aber die Leser lesen beides.
*Der Brief erscheint mit der Antwort; die Beschwerde wirkt halb so stark (K6).*

▸ `antwort=schweigen` **Nicht antworten.**
**Derya:** „Wollte sich nicht äußern." *(Sie tippt es.)* Ist ein Satz, den Leser verstehen.
*Die Beschwerde wirkt voll.*

▸ `antwort=angreifen` **Den Kunden öffentlich angreifen.**
**Derya:** Das soll ich so drucken? *(Sie hält das Aufnahmegerät hin, ohne Kommentar.)* Gut.
*Derya druckt es wörtlich. Im Viertel spricht man darüber, nicht über den Mangel.*

### Tag der offenen Hebebühne (`nq_offene_hebebuehne`)

**Kfz-Innung Grauthal · Abend.** *Zwölf Händler, elf Meinungen und eine Liste, auf der dein Name noch fehlt.*

**Udo:** Im Januar lädt die Innung Bürger in die Werkstätten. Derya schreibt drüber. Machst du mit? Und was zeigst du? *(Er wartet nicht auf die Antwort.)* Ich zeig immer meinen Oldtimer. Die Leute kommen wegen dem Kaffee.
**Bruno** *(aus der Ecke):* Zeig ihnen was, das sie zuhause nicht sehen.

⟶ Ein Fahrzeug auf der Bühne vorbereiten, den Besuchern etwas zeigen.

*Entscheidung `vorfuehrung`, am Tag selbst:*

▸ `vorfuehrung=mangel` **Einen echten Mangel und wie man ihn erkennt.**
*Auf der Bühne ein Kompakter mit durchgerostetem Schweller. Der Spieler klopft, die Besucher klopfen nach.*
**Derya** *(schreibt mit):* „Von oben lügt jedes Auto." Darf ich das zitieren?
*Die Besucher lernen etwas. Zwei Bewerbungen kommen, und im Anzeiger steht ein Absatz.*

▸ `vorfuehrung=glanz` **Das schönste Auto, frisch poliert.**
*Viel Kaffee, wenige Fragen. Udo nickt anerkennend.*

---

## Hilfe für einen Anfänger (`art_hilfe_anfaenger`)

### Der Kratzer (`nq_jonas_kratzer`)

**Eigene Werkstatt · Abend.** *Beim Nachprüfen einer Aufbereitung: unter dem Streiflicht der Lampe eine Stelle am hinteren Kotflügel, matter als der Rest. Wegpoliert, nicht gemeldet.*

**Jonas** *(sieht, wohin der Spieler schaut):* Der war … der war schon da. Glaub ich. *(Pause.)* Nee. Der war nicht schon da. Ich bin mit der Maschine abgerutscht.

⟶ Die Aufbereitung nachprüfen, mit Jonas reden.

*Entscheidung `reaktion`:*

▸ `reaktion=erklaeren` **Erklären, warum es zählt, und die Meldung zur Pflicht machen.** „Ein Kratzer kostet fünfzig Euro. Ein Kratzer, den ich nicht kenne, kostet einen Kunden."
**Jonas:** Okay. *(Er schreibt es auf einen Zettel und klebt ihn an die Poliermaschine.)*
*Jonas meldet ab jetzt alles, auch das Peinliche.*

▸ `reaktion=abmahnen` **Abmahnen.**
**Jonas:** Verstanden. *(Er sagt danach den Rest des Abends nichts mehr.)*
*Jonas meldet ab jetzt nichts mehr, was er selbst verursacht hat.*

▸ `reaktion=uebergehen` **Übergehen.**
*Der Spieler poliert die Stelle nach und sagt nichts.*
*Jonas lernt, dass es egal ist.*

### Die Prüfung (`nq_jonas_pruefung`)

**Eigene Werkstatt · Feierabend.** *Jonas sitzt mit einem Theorieheft auf der Motorhaube. Das Heft ist an drei Stellen eingerissen.*

**Jonas:** Wenn ich am Donnerstag frei bekomme, schaff ich die Prüfung. Wenn nicht, dann halt nicht.
**Jonas** *(leiser):* Ich versteh das mit der Lambdasonde nicht. Ich trau mich nicht, in der Schule zu fragen. Da fragen die anderen nicht.

⟶ Drei Donnerstage freistellen, mit Jonas drei Aufträge gemeinsam machen, die Prüfung.

*Entscheidung `lehrer`:*

▸ `lehrer=bruno` **Bruno, in Geräuschen.**
**Bruno:** Lambdasonde. Hör mal. Wenn die spinnt, läuft er im Leerlauf so, als würde er überlegen. *(Er lässt den Motor laufen.)* Hörst du? Der überlegt.
*Jonas diagnostiziert später nach Gehör.*

▸ `lehrer=ilka` **Ilka, mit Messwerten.**
**Ilka:** Spannung zwischen null Komma eins und null Komma neun. Springt sie nicht, ist sie tot. Schreiben Sie es auf. *(Jonas schreibt es auf. Dann fotografiert er das Messgerät.)*
*Jonas fotografiert ab jetzt alles.*

▸ `lehrer=selbst` **Du selbst, abends.**
*Drei Abende gehen an die Arbeit, nicht an die Erholung. Am dritten Abend erklärt Jonas es dem Spieler zurück, fast richtig.*
*Jonas bleibt länger auf dem Hof.*

### Tarek bleibt (`nq_tarek_lehrzeit`)

**Hof Dornegg · Abend.** *Tarek steht ohne Tasche auf dem Hof. Zum ersten Mal ohne Tasche.*

**Tarek:** Kann ich hier arbeiten? Ich kenne Fahrer, Höfe, wer auf welchem Parkplatz schläft. Ich kenne keinen einzigen Prüfschritt. *(Pause.)* Ich will nicht mehr fahren. Hab ich dir ja gesagt.

⟶ Tarek bei drei Besichtigungen mitnehmen, ihn einen Einkauf selbst machen lassen.

**Tarek** *(nach der dritten Besichtigung):* Ihr guckt alle zuerst unter den Schweller. Wieso eigentlich nicht aufs Dach?

*Entscheidung `bleiben`:*

▸ `bleiben=einstellen` **Ja, als Einkäufer auf Probe.**
**Tarek:** Echt? *(Er setzt die Sonnenbrille ab.)* Dann brauch ich einen Schlüssel. Und einen Spind. Und keine Ahnung, was noch.
*Ein Mitarbeiter mit Kontakten und ohne Erfahrung; seine Fehler sind die Lehrstunden des Spielers. Lohn nach K1.*

▸ `bleiben=abraten` **Ihm abraten und beim Suchen helfen.**
**Tarek:** Okay. *(Pause.)* Okay. Dann such ich halt was anderes. Aber du hilfst.
*Tarek fährt weiter und ruft öfter an.*

---

## Wagen 3 (`art_fahrzeugreihe`)

### Wagen 3 (1): Woher (`nq_coupe_herkunft`)

**Büro · Abend.** *Die Mappe von Wagen 3, dem Valtor Orventa von 1991. Leer bis auf ein Datum: 1. Juni 2006. Auf der Rückseite, klein, ein Name und ein Ort: Oberdorne.*

**Greta** *(mit der Kundenkartei, die Brille an der Kette):* Den hat er nie verkauft. Zwanzig Jahre. Ich hab ihn einmal gefragt, warum. Er hat gesagt: Der gehört mir nicht richtig.
**Greta** *(blättert, findet eine Karte von 2004):* Hier. Der Landarzt aus Oberdorne. Mehr steht nicht drauf. Kein Preis.

⟶ Die Papiere gegen Walters Notiz prüfen, in Gretas Kundenkartei nachsehen.

*Danach steht im Album ein neues Feld: Baujahrzehnte, die 1990er.*

### Wagen 3 (2): Der erste Besitzer (`nq_coupe_erstbesitzer`)

**Klassikerhalle Oberdorne · Vormittag.** *Norbert Sahm mit zwei Tassen und einer Thermoskanne. Er geht einmal um das Coupé herum und sagt dabei nichts.*

**Norbert:** Den kenn ich. Der Landarzt hat ihn 1991 neu gekauft. 2004 hat er ihn deinem Großvater gegeben. Nicht verkauft. Gegeben. Gegen einen Gefallen, den keiner aufgeschrieben hat.
**Norbert:** Was für ein Gefallen, weiß ich nicht. Der Arzt ist tot, dein Großvater auch. *(Pause.)* Die Enkelin lebt noch. In Lindhafen.

⟶ Die Historie schließen, den Zustand im Vollcheck festhalten.

*Entscheidung `zustand`:*

*Der Wagen ist ehrlich, aber müde.*

▸ `zustand=restaurieren` **Restaurieren.**
**Norbert:** Dann mach's richtig. Nicht schnell.
*Die Reihe geht weiter. Kapital und Hebebühne sind gebunden.*

▸ `zustand=so_verkaufen` **So verkaufen, mit vollständiger Historie.**
*Ein Sammler zahlt für die Geschichte (K1, Historienzuschlag). Die Reihe endet hier.*
**Norbert** *(am Tag der Übergabe):* Mit Mappe. *(Er nickt.)* Das ist mehr, als die meisten mitgeben.

### Wagen 3 (3): Das Teil, das es nicht mehr gibt (`nq_coupe_restaurierung`)

**Werkstatt Kessel · Nachmittag.** *Das Coupé auf Brunos Bühne. Die Türverkleidung liegt auf der Werkbank, brüchig wie altes Brot.*

**Bruno:** Zylinderkopfdichtung gibt's neu. Die Verkleidung nicht. Nirgends. *(Er dreht das Stück in den Händen.)* Die Pahl in der Leinengasse kann so was nachnähen. Drei Wochen, teuer, wie original. Oder der Grasnick hat eine. Andere Farbe.

⟶ Die Mechanik mit Bruno machen, für die Innenverkleidung eine Lösung finden, Abnahme im Vollcheck.

*Entscheidung `verkleidung`:*

▸ `verkleidung=pahl` **Nachfertigen bei Pahl: drei Wochen, teuer, original.**
*Das Albumfeld im Bestzustand; 21 Markttage mehr Standkosten (K1).*
**Bruno** *(beim Einbau, mit dem Daumen über die Naht):* Das sieht man nicht. Das fühlt man.

▸ `verkleidung=teilehof` **Gebraucht vom Teilehof Grasnick: sofort, billig, andere Farbe.**
*Offenlegungspflichtig; Sammler zahlen weniger.*
**Bruno:** Ist ehrlich, wenn's im Vertrag steht. Ist nur nicht schön.

### Wagen 3 (4): Heimkehr (`nq_coupe_heimkehr`)

**Hof Dornegg · Samstag.** *Das Coupé steht vorne auf Platz 1. Derya hat darüber geschrieben, mit Foto. Seitdem haben zwei angerufen.*

**Die Enkelin:** Mein Großvater hat von dem Auto erzählt, als ich klein war. Er hat gesagt, er hat es einem Händler gegeben, der ihm einmal geholfen hat, als es keiner tat. Mehr hat er nicht erzählt.
**Der Sammler** *(eine Stunde später, mit Visitenkarte von den Fahrzeugtagen Lindhafen):* Ich zahle, was Sie aufrufen. Und noch was drauf.
**Greta** *(vom Fenster):* Der gehört ihm nicht richtig, hat er gesagt.

⟶ Beide Interessenten empfangen, entscheiden und abschließen.

*Entscheidung `kaeufer`:*

▸ `kaeufer=enkelin` **Die Enkelin, zum fairen Marktpreis.**
**Die Enkelin:** Ich weiß nicht, ob ich ihn fahren kann. *(Pause.)* Ich will ihn erst mal nur angucken.
**Norbert** *(eine Woche später, im ganzen Becken):* Der Orventa ist wieder in der Familie. Der Dornegg hat ihn zurückgegeben. Zum Marktpreis.
*Eintrag in der Ruhmeshalle: „Wagen 3".*

▸ `kaeufer=sammler` **Der Sammler, zum Höchstgebot.**
*Mehr Rohertrag. Der Wagen verlässt das Becken.*
**Der Sammler:** Danke. Der kommt in eine gute Halle. *(Er meint es so.)*

▸ `kaeufer=behalten` **Keiner. Er bleibt im Schauraum.**
*Ein Museumsstück. Der entgangene Erlös steht in der Chronik, mit Datum.*
**Greta:** Dann gehört er jetzt keinem richtig. *(Pause.)* Vielleicht ist das auch eine Antwort.

---

## Anhang – Prüfliste

| Regel | Wo eingehalten |
|---|---|
| Jede Nebenquest aus `quests.json` hat eine Szene mit derselben ID | 36 Szenen, geprüft von `tools/test_baue_drehbuch.py` |
| Jede Entscheidung hat alle Optionen aus `quests.json` mit Reaktion | Folgen wörtlich nach `quests.json` |
| Keine neue benannte Figur | Unbenannte Sprecher haben feste IDs ohne Kanon-Person (`ohne_kanonperson`) |
| Keine Frist ohne Ausweg | Termine (Paula, Udo) kosten höchstens eine Prämie, nie die Quest |
