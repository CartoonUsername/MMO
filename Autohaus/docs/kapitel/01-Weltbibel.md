# Kapitel 1 – Weltbibel: Grauthal, die Menschen und das Jahr

**Stand:** 2026-11-27 · **Kapitel:** W1 · **Regelversion:** `autohaus_regeln_v1`
**Dateien:** `daten/welt.json`, `daten/kanon_vorschlaege/w1_weltbibel.json`, Prüfskript `tools/validate_welt.py`
**Namensprüfung:** `docs/kapitel/01a-Namenspruefung.md`

**Status:** *Vorschlag (Claude), autorisiert.* Bestätigt sind nur die Vorgaben V1 bis V9 in `docs/INHABER-VORGABEN.md`. **Alle Zahlen sind Platzhalter.** Was aus dem Kanon kommt, ist als solches gekennzeichnet; was ich ergänze, steht in der Vorschlagsdatei und ist jederzeit änderbar.

**Was dieses Kapitel benutzt:** `kanon.welt` (Stadt, Regionen, eigener Hof, Rivale, Kalender, Startdatum), `kanon.personen` (16 Figuren), `kanon.orte` (19 Orte), `kanon.segmente` (10 Segmente), `kanon.kundentypen`, `kanon.leitplanken`.
**Was dieses Kapitel ergänzt:** 4 Ereignisse, 3 Statistiken, 13 Orte, 2 Nebenfiguren (alles in `daten/kanon_vorschlaege/w1_weltbibel.json`), dazu die Weltdaten in `daten/welt.json`.
**Was dieses Kapitel ausdrücklich nicht festlegt:** Preise, Kurven, Faktoren (→ K1), Erfolge (→ K3), Questinhalte und Dialoge (→ K4), Privatleben-Regeln (→ K5), Betriebszahlen (→ K6), Oberflächentexte (→ K7/U1).

---

## 1. Grundidee und Tonalität

### 1.1 Der eine Satz

Ein Mann oder eine Frau übernimmt den heruntergewirtschafteten Hof des Großvaters in einem Arbeiterviertel und muss lernen, dass man in diesem Geschäft nicht am Aufschlag verdient, sondern an Standzeit, Ehrlichkeit und daran, dass die Nachbarn weitererzählen.

### 1.2 Die Tonalität: bodenständig, warm, mit trockenem Humor

Drei Wörter, und jedes hat einen Grund.

**Bodenständig** heißt: Die Welt ist aus Dingen gemacht, die man anfassen kann. Backstein, Streusalz, Kopfsteinpflaster mit Gleisresten, ein Aktenschrank, dessen Schlüssel niemand mehr hat. Niemand hält Reden, niemand hat eine Vision. Die Leute reden über Termine, Kilometerstände und darüber, wer gegrüßt hat. **Begründung:** Das Spiel verlangt vom Spieler, 56 Standtage gegen 300 Euro Aufschlag abzuwägen (V8). Das ist eine nüchterne Rechnung, und eine nüchterne Rechnung braucht eine nüchterne Welt, sonst glaubt sie niemand.

**Warm** heißt: Niemand in dieser Welt ist schlecht, weil er schlecht ist. Der Rivale hat Vorgaben aus einer Zentrale, der Betrüger hat Not, die Amtsperson ist langsam, aber freundlich. Der Spieler darf unehrlich sein, und das Spiel wird ihn nicht beschimpfen — es wird nur zeigen, wer danach nicht mehr grüßt. **Begründung:** R5 und R4 §5 verlangen, Geldsorgen und Scheitern „ernst, aber nicht ausbeutend" zu zeigen, und R10 §O belegt, dass das Gefühl, kontrolliert oder belehrt zu werden, Spieler stärker vertreibt als Schwierigkeit.

**Mit trockenem Humor** heißt: Die Welt ist komisch, ohne Witze zu machen. Die Komik liegt in der Sache: die Innung lädt Bürger zum „Tag der offenen Hebebühne", und sie kommen wirklich. An der Wand des Imbiss „Zum Hebebock" hängt eine Hebebühnenkurbel als Zierde. Im Teilelager sind alle Regale beschriftet, und zwei Beschriftungen stimmen. **Begründung:** Trockener Humor hält einen ernsten Gegenstand aushaltbar, ohne ihn kleinzureden — und er kostet nichts: er steckt in Beschriftungen, Nebensätzen und Requisiten, nicht in geschriebenen Gags.

### 1.3 Gegenbeispiele: der Ton, den dieses Spiel nicht hat

| Falscher Ton | Wie er klingen würde | Warum er hier nicht geht |
|---|---|---|
| **Albern** | „Hihi, der Motor ist explodiert! +500 Spaßpunkte!" | Der Spieler soll lernen, dass ein verschwiegener Mangel in zwei Monaten als Rückgabe zurückkommt. Wer den Schaden lustig findet, lernt nichts. |
| **Zynisch** | „Alle Kunden sind dumm, nimm ihr Geld." | Das ist die Haltung, die die Vorbilder transportieren: in *Car For Sale Simulator* ist `fraud` mit 88,4 Prozent der häufigste Erfolg (R4 §6.5). Wir machen Betrug möglich, aber nie zur Pointe. |
| **Kitschig** | „Opas Hof, ein Ort voller Liebe und Erinnerungen." | Walter Dornegg hat einen Unfallschaden verschwiegen und nie aufgeklärt. Der Hof ist ein Erbe mit einem Fehler darin, kein Heimatfilm. |
| **Düster** | Schulden, Krankheit, Niedergang, graue Filter. | R4 §5 und R10 §O: Belastung ohne Ausweg erzeugt keinen Sog, sondern Abschaltung. Es gibt immer einen Weg, und er ist sichtbar. |
| **Belehrend** | „Unehrlichkeit lohnt sich nicht! Sei fair!" | Das Spiel zeigt die Rechnung und schweigt. Wer trickst, verdient kurzfristig mehr — und verliert Ilka Marosch. Das ist die ganze Moral. |
| **Pathetisch** | „David gegen Goliath — kämpfe für die kleinen Händler!" | Nordkranz ist in jeder Kennzahl besser, und das ist nicht ungerecht, sondern Größe. Keine Heldengeschichte, eine Handwerksgeschichte. |
| **Politisch** | Parteien, Lager, Stadtratsdebatten als Spielsystem. | Ausdrücklich ausgeschlossen, siehe Abschnitt 11. Der Stadtrat erscheint ausschließlich als Stichtag im Kalender. |

### 1.4 Prüffrage für jeden geschriebenen Satz

Drei Fragen, die jede Textzeile des Spiels bestehen muss:

1. **Könnte ein Mensch das so sagen, der morgen um sechs arbeiten muss?** Wenn nein: kürzen.
2. **Behauptet der Satz ein Gefühl, oder zeigt er eine Sache?** „Du bist stolz" ist falsch. „Zwei Fahrzeuge auf sechs Plätzen" ist richtig.
3. **Steht am Ende eine Zahl, eine Entscheidung oder ein Name?** Wenn nichts davon: ist der Satz nötig?

---

## 2. Grauthal: die Stadt

### 2.1 Lage und Größe

**Grauthal**, 182.000 Einwohner, an der **Dorne**. Hafenbecken im Westen, der **Grauthaler See** im Süden, bäuerliches **Grauthaler Becken** im Norden. Zwei Fahrstunden nordwestlich liegt die Großstadt **Lindhafen** (740.000 Einwohner, Platzhalter) mit der Auktionshalle und der Zentrale der Rivalenkette.

Die Stadt ist bewusst **mittelgroß**: groß genug, dass vier Regionen vier verschiedene Nachfragen haben, klein genug, dass die Nachbarschaft von vierhundert Metern Straße das Geschäft trägt. Eine Dorfhandlung hätte keinen Markt, eine Millionenstadt keine Nachbarschaft.

### 2.2 Geschichte in fünf Sätzen

Um 1180 eine Fährstelle an der Dorne, dann ein Umschlagplatz. Ab 1870 Industrie: Drahtziehereien und eine Waggonfabrik in Walbek. Ab 1950 Zulieferwerke und Wohnblöcke, ab 1995 der langsame Rückzug der Industrie nach Lindhafen. Geblieben sind die Hallen, die Gleise im Pflaster, die Verwaltung, das Krankenhaus — und sehr viele Autos, die zwischen Dorf, Werk und Stadt fahren müssen. Wer in Grauthal arbeitet, wohnt oft nicht in Grauthal, und wer in Grauthal wohnt, arbeitet oft nicht dort.

### 2.3 Wirtschaft

Größte Arbeitgeber: **öffentliche Verwaltung** und **Krankenhaus**. Dazu Zulieferbetriebe, Handwerk, Bau, Logistik am Hafenbecken, Landwirtschaft im Norden. Mittlere Kaufkraft, hohe Fahrzeugdichte, viele Zweit- und Drittwagen, lange Arbeitswege, wenig Nahverkehr.

### 2.4 Warum sich hier Autohandel lohnt — drei nachrechenbare Gründe

1. **Pendlerstadt ohne dichtes Nahverkehrsnetz.** Wer hier zur Arbeit will, braucht ein Auto. Wer wenig verdient, braucht ein gebrauchtes. Das ist die Grundnachfrage, und sie hört nie auf.
2. **Vier Nachfragen auf fünfzehn Kilometern.** Derselbe Kombi ist in Walbek ein Ladenhüter und in Seegrund ein Zweitwagen; derselbe Geländewagen ist in der Umweltzone unverkäuflich und in Oberdorne im November heiß begehrt. Das macht **Standortwissen zum Werkzeug** — die Fähigkeit, die R1 §2.10 belegt (regionale Streuung von 5 bis 10 Prozent) und die kein Vorbild spielbar macht.
3. **Lindhafen ist nah und doch weit.** Zwei Stunden zur Auktion sind machbar, aber sie kosten einen halben Arbeitstag und Transport. Dieselben zwei Stunden kosten der Kette ihre Ortskenntnis: Nordkranz kann in Walbek kaufen, aber nicht wissen, wessen Auto das war.

### 2.5 Klima, Stadtbild, Geräusch

**Klima:** Feuchtes Binnenklima. Nasse Herbste, Frost und **Streusalz** im Januar und Februar, kurze heiße Sommer. Streusalz ist kein Wetterdetail, sondern ein Wertargument: es erklärt Rost am Unterboden, und es erklärt, warum im November jemand in Oberdorne Allrad sucht.

**Stadtbild:** Rotbrauner Backstein, verzinkte Hallendächer, Kopfsteinpflaster mit Gleisresten, Linden an den Durchgangsstraßen, zu viele Laternen, zu wenige Bänke. Die Stadt sieht abends besser aus als mittags.

**Geräusch:** Morgens Diesel und Bäckerei. Mittags Flex, Radio, Rangierlärm vom Hafenbecken. Abends ein Zug, der nicht mehr fährt. Sonntags ist wirklich Sonntag (`kanon.welt.kalender.ruhetag`).

---

## 3. Die vier Regionen

Die Regionen stehen im Kanon (`kanon.welt.regionen`) und sind hier ausgearbeitet. Die Nachfragewerte in `daten/welt.json` sind **Platzhalter**: `1,00` ist das Stadtmittel, `1,40` heißt „rund 40 Prozent mehr Nachfrager", **nicht** „40 Prozent teurer". Die Umrechnung von Nachfrage in Preis gehört nach K1.

**Anbindung an den Regionsfaktor aus R1.** R1 §2.10 belegt eine regionale Streuung von **rund 5 bis 10 Prozent** und sagt ausdrücklich, dass „Stadt teurer als Land" **nicht** belegt ist. Deshalb liegen die `preisniveau_faktor`-Werte nur zwischen **0,94 und 1,08** — die eigentliche Regionalwirkung steckt nicht im Preisniveau, sondern im **Nachfrageprofil je Segment**. Das ist der ehrlichere Hebel: er ist belegbar, er ist lernbar, und er erzeugt Handel statt Rechenarbeit. `tools/validate_welt.py` warnt, wenn ein Faktor diese Spanne verlässt.

### 3.1 Grauthal-Mitte — Innenstadt, Umweltzone

Verwaltung, Krankenhaus, Kanzleien, Cafés an der Dornepromenade. Hohe Kaufkraft, kleine Grundstücke, die teuerste Stellplatzmiete der Stadt. Kunden kommen zu Fuß, vergleichen auf dem Telefon und erwarten eine Antwort in Minuten. Die **Umweltzone** ist die harte Regel: Diesel ist hier schwer verkäuflich, und am Mühlentor steht die Kamera.

- **Stark:** Kompaktklasse (1,25), Oberklasse und obere Mittelklasse, Kleinstwagen für Innenstadtparker.
- **Schwach:** Transporter (0,70), SUV und Geländewagen (0,80).
- **Preisniveau:** 1,06 · **Kaufkraft:** 4 von 5
- **Erzählerisch:** Die Region, in der der Spieler am meisten verdient und am wenigsten dazugehört. Hier sitzen die Behörden, die Bank, die Zeitung und die Innung: vier Termine in Gehweite am Ratsbogen.

### 3.2 Walbek — Hafenbecken, Gewerbe, der eigene Hof

Arbeiter- und Gewerbeviertel im Westen, günstige Flächen, viel Durchgangsverkehr. Die alten Drahtziehereien sind heute Wohnungen, die Waggonfabrik ist ein Lager. Hier ist der Hof, hier ist Nordkranz 300 Meter weiter, hier wird hart und direkt verhandelt — und wer einmal zufrieden war, kommt mit seinem Schwager wieder.

- **Stark:** Kleinwagen (1,35), Kleinstwagen (1,30), Transporter (1,40) für Handwerksbetriebe.
- **Schwach:** Oberklasse (0,40), Cabrio (0,55), Sportwagen (0,60).
- **Preisniveau:** 0,94 · **Kaufkraft:** 2 von 5
- **Erzählerisch:** Die Heimat. Knappe Budgets heißen harte Verhandlungen und kleine Margen — und es heißt, dass **Zugeständnisse mehr wert sind als Preisnachlass** (V9): ein Satz Winterräder von Jandt kostet 180 Euro und rettet 500.

### 3.3 Seegrund — Seeufer, Saison, Ansprüche

Villenvorort am Grauthaler See. Hecken, Kies, Bootsanhänger, Doppelgaragen. Kunden haben Geld, Zeit und Ansprüche: sie wollen abgeholt, beraten und nicht gedrängt werden. Ein schlechter Eindruck kostet hier nicht einen Verkauf, sondern den Zugang zu einer ganzen Straße.

- **Stark:** Cabrio und Roadster (1,60), Oberklasse (1,45), Sportwagen (1,45), SUV (1,30).
- **Schwach:** Transporter (0,55), Kleinstwagen (0,70).
- **Preisniveau:** 1,08 · **Kaufkraft:** 5 von 5
- **Erzählerisch:** Die Region mit der stärksten **Saisonwirkung**. Im Mai stehen die Verdecke offen, im November sind die Garagen zu. Wer im Winter billig ein Cabrio kauft und es im Mai an der Uferschleife vorführt, hat die erste echte Marktstrategie des Spiels verstanden (R1 §2.9).

### 3.4 Oberdorne — Land im Norden, Klassiker, Allrad

Ländliches Umland: Höfe, Feuerwehr, Gasthaus, Vereine, der Klassikerkreis in der alten Maschinenhalle. Erzählerisch ist das das **Grauthaler Becken**; spieltechnisch ist es die Region Oberdorne, weil der Kanon vier Regionen kennt und eine fünfte zu erfinden eine stille Kanonänderung wäre. Lange Anfahrten, Anhängerkupplung immer, im Winter der lehmige Hohlweg zum Schartenhof.

- **Stark:** SUV und Geländewagen (1,45), Transporter (1,30), Kleinwagen (1,05).
- **Schwach:** Oberklasse (0,55), Cabrio (0,70), Sportwagen (0,75).
- **Preisniveau:** 0,96 · **Kaufkraft:** 3 von 5
- **Erzählerisch:** Hier zählt, was hält, und wer es gesagt hat. Ein Wort von Norbert Sahm wirkt stärker als jedes bezahlte Inserat. Hier liegen auch die Orte, an denen Fahrzeuge aufhören, Fahrzeuge zu sein: Teilehof und Schrottplatz in Bockwiesen.

### 3.5 Lindhafen — die Nachbarstadt

Keine Region zum Handeln, sondern ein **Markt und ein Gegengewicht**: Auktionshalle, Zollhof, Nordkranz-Zentrale, Lenas Steuerbüro. Zwei Fahrstunden, eine andere Welt. Wer dorthin fährt, verliert einen halben Tag und gewinnt Zugang zu 300 Fahrzeugen auf einmal.

| Region | Kaufkraft | Preisniveau | Stärkstes Segment | Schwächstes Segment | Besonderheit |
|---|---|---|---|---|---|
| Grauthal-Mitte | 4 | 1,06 | Kompaktklasse / Oberklasse | Transporter | Umweltzone, teure Miete |
| Walbek | 2 | 0,94 | Transporter / Kleinwagen | Oberklasse | Standort des Hofs, Nordkranz 300 m |
| Seegrund | 5 | 1,08 | Cabrio und Roadster | Transporter | starke Saison, Lieferung erwartet |
| Oberdorne | 3 | 0,96 | SUV und Geländewagen | Oberklasse | Allrad im Winter, Klassikerszene |

---

## 4. Die Ausgangslage des Spielers

### 4.1 Der Hof

**Autohaus Dornegg**, Walbeker Straße 12, Walbek. Gegründet 1974 mit einem Stellplatz, gebaut 1981. Sieben Stellplätze auf geflicktem Asphalt, ein Schauraum für sechs Fahrzeuge, in dem zwei stehen, eine Hebebühne, ein Teilelager mit Regalen aus Winkeleisen, ein Büro mit drei Aktenschränken — einer verschlossen, Schlüssel unbekannt.

Start: **Montag, 1. Oktober, Jahr 1** (`kanon.welt.startdatum`). Der Monat ist bewusst gewählt: der Spieler beginnt kurz vor der günstigen Einkaufszeit (November bis Februar, R1 §2.9) und erlebt im Frühjahr den Saisonanstieg. Die erste lernbare Marktstrategie liegt also gleich am Anfang, ohne dass sie jemand erklären muss.

### 4.2 Die Vorgeschichte

Zweiundfünfzig Jahre lang war das Autohaus Dornegg die Adresse in Walbek, an der man ein Auto kaufte, weil man den Händler kannte. Walter Dornegg war ein großartiger Verkäufer und ein nachlässiger Buchhalter; Greta hat die Bücher geführt und die Namen behalten. Dann wurde Walter älter. Die Papiere wurden schlampiger. **2008 verschwieg er bei einem Verkauf einen Unfallschaden**, und weil nichts passierte, wurde daraus Gewohnheit.

2019 hörte Greta mit der Buchhaltung auf. Danach lief der Hof vier Jahre auf Erinnerung: alte Kunden, keine neuen, kein Internetauftritt. Vor zwei Jahren baute Nordkranz 300 Meter weiter. Im Frühjahr ist Walter gestorben. Lena wollte verkaufen, Greta nicht, Nordkranz schickte ein Angebot. Der Spieler hat übernommen.

### 4.3 Was schiefgelaufen ist

| Baustelle | Was genau |
|---|---|
| **Papiere** | Vier geerbte Fahrzeuge mit unklarer Historie, zwei mit Notizen von Walter, die den Papieren widersprechen. Der verschlossene Aktenschrank ist der Anfang der Hauptquest. |
| **Geld** | Ein offener Kredit bei der Regionalbank (Platzhalter 38.000 €), die Rate läuft weiter, die Kasse reicht wenige Wochen (Platzhalter 9.500 €). |
| **Vertrauen** | Rolf Teichmann steht am zweiten Spieltag auf dem Hof. Er hat achtzehn Jahre gewartet und will kein Geld. |
| **Markt** | Nordkranz, 300 Meter, vierzig Stellplätze, gedruckte Preise, eigene Finanzierung. |
| **Betrieb** | Eine Hebebühne für sieben Stellplätze. Kein Inserateprofil, kein Aufbereiter, ein Auszubildender im zweiten Jahr, der schnell und schlampig arbeitet. |
| **Familie** | Lena hätte verkauft und hat dafür Gründe. Greta wohnt eine Tür weiter und hat Erwartungen. |

### 4.4 Warum der Spieler hier anfängt

Nicht aus Romantik und nicht aus Zwang. Verkaufen würde 240.000 Euro bringen und Greta das Zuhause nehmen. Weitermachen heißt: vier Fahrzeuge, sieben Plätze, ein Kredit und ein Name, der in Walbek noch etwas wert ist — und der genau **einen Skandal weit** von der Wertlosigkeit entfernt steht. Das ist die Spannung, aus der alles andere folgt.

### 4.5 Die vier Antriebe auf einmal

R4 §6.2 verlangt, dass der Rahmen alle vier Antriebe gleichzeitig liefert. Hier tun sie das:

- **eine Zahl** — der offene Kredit und die Rate;
- **eine Person** — Rolf Teichmann und seine offene Beschwerde;
- **ein Gegenspieler** — Vera Halm und Nordkranz;
- **ein Rätsel** — die Historien der vier geerbten Fahrzeuge.

Der Leitsatz des Großvaters hängt gerahmt im Büro und ist die Themenzeile des ganzen Spiels: **„Ein Auto verkauft man zweimal: einmal an den Kunden und einmal an seinen Nachbarn."**

---

## 5. Der Rivale: Nordkranz Automobile

### 5.1 Geschichte

1998 als zwei Höfe in Lindhafen gegründet. 2009, nach der Absatzkrise, von einem Fondsinvestor übernommen. Seit 2011 auf Zukauf ausgerichtet: heute **elf Standorte**, davon **sieben ehemalige Familienbetriebe**. Wo Nordkranz einen Hof kauft, bleibt meistens eine Abholstation mit zwei Mitarbeitern und ohne Werkstatt.

Das Geschäftsmodell ist nicht Betrug, sondern **Größe**: Einkauf in Posten, Finanzierung im Haus, Garantie als Produkt, Standzeit als Kennzahl. Die Regionalleiterin **Vera Halm** bezahlt ihre Leute nach Standzeit und Kundenbewertung, nicht nach Marge — und das ist, gemessen an V8, die betriebswirtschaftlich richtige Entscheidung.

### 5.2 Methoden und Gegenmittel

| Methode | Was sie tut | Gegenmittel des Spielers |
|---|---|---|
| **Gezielte Unterbietung** | Zwei Segmente unter Marge, um den Kundenstrom zu drehen. Die Kette hält das vier Monate aus, ein Hof mit sieben Plätzen nicht. | In die Segmente ausweichen, die die Kette nicht bedient: Klassiker, Transporter mit Historie, Fahrzeuge unter 3.000 €. |
| **Finanzierung im Haus** | Null-Prozent-Angebote, die der Hof nicht darstellen kann. Für Kunden mit knapper Kasse der entscheidende Unterschied — ein echter Vorteil, kein Trick. | Vermittelte Finanzierung über die Regionalbank, langsamer und ehrlicher; Inzahlungnahme als Hebel (V9). |
| **Garantie als Produkt** | Zwei Jahre gegen Aufpreis, zentral abgewickelt, mit Bedingungen im Kleingedruckten. Stark in der Werbung, oft enttäuschend im Schadensfall. | Gewährleistung ehrlich erklären und selbst eintreten. Ein kulant gelöster Fall wirkt stärker als die Werbung. |
| **Abwerbung** | Mehr Geld und geregelte Arbeitszeiten für Mechaniker und Aufbereiter. Jonas bekommt im Spätspiel ein Angebot. | Arbeitshistorie, Verantwortung, Freistellung für die Prüfung — Dinge, die eine Kette schlechter geben kann. |
| **Zukauf kleiner Höfe** | Angebote an alle Betriebe im Umkreis. Lenkeit hat eines, der Spieler bekommt eines. | Keines. Das ist eine Entscheidung, keine Bedrohung. |
| **Marktinformation** | Matthias Küll arbeitet auch für Nordkranz. Was der Spieler ihm über sein Gebot erzählt, weiß Vera Halm am selben Abend. | Küll prüfend benutzen: Informationen geben, die stimmen, aber nichts verraten. Oder selbst zur Auktion fahren. |
| **Werbebudget** | Zwei Seiten in der Lindhafener Tagespost, erste Zeile im Inserateportal, Radiospots. | Presse statt Werbung: ein Bericht von Derya Kolbe kostet nichts — und ist nur zu haben, wenn die Arbeit ihn hergibt. |

### 5.3 Warum er gefährlich ist

Nicht weil die Kette böse ist, sondern weil sie in **jeder einzelnen Kennzahl** besser ist: mehr Kapital, kürzere Standzeiten, billigerer Einkauf, eigene Finanzierung, Werbebudget. Der Hof hat genau drei Dinge, die Nordkranz nicht kaufen kann: **Ortskenntnis, Fahrzeughistorie und den Namen an der Walbeker Straße.** Das Spiel ist die Frage, ob drei genug sind.

### 5.4 Schwächen — jede davon bespielbar

1. **Vorgaben aus der Zentrale.** Vera Halm muss Fristen halten, die mit dem Markt nichts zu tun haben. Im Jahresabschluss (Dezember) verhandelt sie deshalb schlechter als der kleine Hof.
2. **Personalwechsel.** Die Beratung in der Filiale ist jedes halbe Jahr eine andere. Kunden, die beraten werden wollen, kommen zurück.
3. **Keine Ortskenntnis.** Nordkranz weiß nicht, wessen Auto das war, und kann Historien nicht lesen.
4. **Standardsortiment.** Nichts unter 3.000 Euro, keine Klassiker, keine Einzelstücke.
5. **Keine Werkstatt in Walbek.** Jeder Gewährleistungsfall geht nach Lindhafen und dauert.

### 5.5 Wie er sich im Spiel bemerkbar macht

| Stufe | Auftritt |
|---|---|
| 1 — Die Visitenkarte | Kapitel 1: ein höflicher Brief in der Post, mit einer Zahl. Ablehnung hat keine Folgen. |
| 2 — Der Preisvergleich | Ab Kapitel 2 steht Nordkranz im Inserateportal eine Zeile über dem Spieler. Sichtbar, nachprüfbar, ärgerlich. |
| 3 — Die Auktion | Kapitel 4: Nordkranz bietet auf dasselbe Los — mit denselben Funktionen wie der Spieler und nicht unendlich (`kanon.welt.rivale.spielt_nach_denselben_regeln`). |
| 4 — Das Angebot | Kapitel 5: Franchise oder Unabhängigkeit. Keine gute und keine böse Seite. |
| 5 — Danach | Nordkranz bleibt Marktkraft — und Vera Halm bleibt eine Figur, die anruft, wenn ihre eigene Zentrale ihr in den Rücken fällt. |

### 5.6 Was der Rivale nicht ist

**Keine Karikatur.** Nordkranz zündet keine Hallen an, dreht keine Kilometerstände zurück und bedroht niemanden. Jede Methode in 5.2 ist legal und wird von echten Ketten so eingesetzt. Wenn der Spieler verliert, verliert er **gegen bessere Zahlen**, nicht gegen Bösartigkeit — und genau das macht die Niederlage lehrbar. `tools/validate_welt.py` erzwingt das auf Datenebene: fehlt die Liste der Schwächen oder steht `spielt_nach_denselben_regeln` nicht auf `true`, ist das ein Fehler.

---

## 6. Die Figuren

Sechzehn Figuren stehen im Kanon (`kanon.personen`), zwei ergänzt dieses Kapitel. **Mehr sind nicht erlaubt und auch nicht gewollt:** `kanon_lib.MINDESTMENGEN` setzt die Obergrenze auf 18, und R4 §4 warnt ausdrücklich davor, mehr Figuren anzulegen, als man mit Qualität schreiben kann. Vier Inhaber von Lieferbetrieben bleiben deshalb absichtlich unbenannt (siehe Abschnitt 13.3).

Jede Figur hat drei **Entwicklungsstufen** mit je einer geschriebenen Szene — kein Zuneigungszähler, keine Geschenke als Zählerfüller (R4 §6.4). Figuren können **ablehnen**, wenn der Spielstil ihren Werten widerspricht, und sie **fangen selbst an** (Anruf, Einladung, Bitte). Die genannten Quests und Privatleben-Stränge sind **Arbeitstitel für K4 und K5**, keine festgelegten IDs.

### 6.1 Greta Dornegg — Großmutter, 74, wohnt über dem Hof (privat)

**Aussehen.** Klein, aufrecht, kurze weiße Haare. Strickjacke mit Werkstattflecken, die sie nicht herauswäscht. Brille an einer Kette. Hände, die vierzig Jahre Quittungen sortiert haben.
**Herkunft und Beruf.** In Walbek geboren, zwei Straßen weiter. Kam mit zwanzig als Buchhalterin auf den Hof und heiratete den Chef, was sie für den schlechteren Teil der Geschichte hält. Bis 2019 Buchhaltung, Empfang und Gedächtnis des Betriebs; heute offiziell nichts, praktisch das Archiv.
**Wie sie spricht.** Kurze Sätze, trockene Pointe am Ende, nie laut. Redet über Menschen, nicht über Zahlen, und merkt sich, wer gegrüßt hat.
> „Der Teichmann hat achtzehn Jahre nichts gesagt. Das heißt nicht, dass es weg ist."
> „Setz dich hin und iss. Der Hof läuft dir nicht weg, der steht da seit zweiundfünfzig Jahren."

**Was sie will.** Dass der Hof weitergeht und dass dabei niemand belogen wird.
**Was sie verbirgt.** Sie wusste von dem Vorgang Teichmann. Sie hat damals geschwiegen, weil Walter sie gebeten hat, und trägt das seit achtzehn Jahren. Sie erzählt es erst, wenn der Spieler von selbst die richtige Frage stellt — nie auf Druck.
**Verhältnis zum Spieler.** Rückhalt ohne Bedingungen, aber mit Erwartung. Sie gibt Hinweise auf Altkunden, alte Fahrzeuge und Vorbesitzer, wenn man Zeit mit ihr verbringt, und zieht sich zurück, wenn man wiederholt Mängel verschweigt.
**Entwicklung.** (1) *Küchentisch*: sie erzählt vom Hof und nennt zwei Altkunden mit Namen. (2) *Chronik*: sie öffnet das Fotoalbum und die Kundenkartei von 1998 bis 2012. (3) *Der Brief*: sie gibt den Schlüssel zum verschlossenen Aktenschrank und erzählt, warum sie geschwiegen hat.
**Tritt auf in.** Kampagne 1, 2, 6 · Quests: Chronik des Hofs, Historienfall Teichmann · Privatleben: Familie, Rückhalt.

### 6.2 Walter Dornegg — Großvater und Gründer, verstorben (beides)

**Aussehen.** Nur auf Bildern: breite Schultern, Hemd mit aufgerollten Ärmeln, immer ein Kugelschreiber in der Brusttasche. Auf dem letzten Foto von 2019 sitzt er auf einem Stapel Winterräder und lacht.
**Herkunft und Beruf.** Sohn eines Fährarbeiters, Lehre als Schlosser, 1974 erster Stellplatz, 1981 der Hof. Händler mit Handschlagkultur, Papierkram als Feindbild.
**Wie er spricht.** Er erscheint nur schriftlich: Notizen in Großbuchstaben, Randbemerkungen in Fahrzeugmappen, zwei Briefe. Knapp, warm, manchmal ausweichend.
> „Ein Auto verkauft man zweimal: einmal an den Kunden und einmal an seinen Nachbarn."
> „Wagen 4: Papiere nicht vollständig. Später klären." (Notiz vom 11. März, nie geklärt.)

**Was er wollte.** Nichts mehr — aber seine Handschrift steht noch auf vier Fahrzeugmappen.
**Was er verbirgt.** Den Vorgang Teichmann: ein verschwiegener Unfallschaden, 2008, aus Not und dann aus Gewohnheit nicht aufgeklärt. Er war kein Betrüger, sondern jemand, der einen Fehler weggelegt und nie zurückgeholt hat.
**Verhältnis zum Spieler.** Abwesende Hauptfigur: das Maß, an dem sich der Spieler messen soll, und die Warnung, dass Nachlässigkeit Generationen überdauert. Seine Notizen sind Spielinhalt — jede gefundene Randbemerkung ist ein Hinweis in der Fahrzeughistorie.
**Entwicklung.** (1) *Handschrift*: der Spieler lernt, Walters Notizen zu lesen. (2) *Lücken*: zwei Notizen widersprechen den Papieren. (3) *Der zweite Brief*: Walters eigene Erklärung, weder Entschuldigung noch Ausrede.
**Tritt auf in.** Kampagne 1, 2, 5 · Quests: Historienfall Teichmann, Die vier geerbten Fahrzeuge · Privatleben: Chronik.

### 6.3 Lena Dornegg — Schwester, 38, Steuerberaterin in Lindhafen (beides)

**Aussehen.** Dunkler Mantel, flache Schuhe, Laptoptasche, die zu schwer ist. Haare zusammengebunden, weil Zeit fehlt. Sitzt im Café immer mit dem Rücken zum Fenster.
**Herkunft und Beruf.** Dieselbe Wohnung über dem Hof, dieselben vierzehn Stufen. Mit zwanzig nach Lindhafen gegangen und nicht zurückgeschaut, bis der Hof zur Erbschaft wurde. Steuerberaterin mit Schwerpunkt kleine Betriebe: kennt Differenzbesteuerung, Liquidität und den Satz „das haben wir immer so gemacht".
**Wie sie spricht.** Präzise, schnell, ungeduldig. Stellt Fragen, auf die sie die Antwort schon hat. Wird nur beim Thema Vater weich und sofort wieder hart.
> „Du hast 2.700 Rohertrag. Nach Differenzbesteuerung, Standkosten und Aufbereitung bleiben 320. Das ist kein Gewinn, das ist ein Trinkgeld."
> „Ich mache dir die Bücher gratis. Was ich nicht mache, ist sie schönrechnen."

**Was sie will.** Dass ihr Bruder nicht denselben Fehler macht wie ihr Vater.
**Was sie verbirgt.** Sie hat vor der Übernahme ein Kaufangebot von Nordkranz eingeholt, ohne zu fragen, und die Zahl nie genannt. Nicht aus Verrat, sondern aus Sorge — und sie weiß, dass das kaum besser ist.
**Verhältnis zum Spieler.** Öffnet ordentliche Buchführung, Quartalsabschluss und die **zweite Zahl aus V8**: die Betriebsbilanz nach allen Kosten. Streit am Küchentisch, wenn Liquiditätswarnungen ignoriert oder Kunden belogen werden.
**Entwicklung.** (1) *Kassenprüfung*: sie richtet die Buchhaltung ein und erklärt die zwei Zahlen. (2) *Quartalsgespräch*: sie bringt eine Auswertung mit, die niemand bestellt hat. (3) *Das Angebot auf dem Tisch*: sie legt das alte Nordkranz-Schreiben offen und erklärt sich.
**Tritt auf in.** Kampagne 1, 3, 5 · Quests: Die erste Bilanz, Quartalsziel · Privatleben: Familie, Streit und Versöhnung.

### 6.4 Vera Halm — Regionalleiterin Nordkranz, 46 (Geschäft)

**Aussehen.** Dunkelblauer Blazer in Hausfarbe, Sicherheitsschuhe im Kofferraum, Telefon in der Hand — aber weggelegt, sobald sie mit jemandem spricht. Kurzer Handschlag, direkter Blick.
**Herkunft und Beruf.** Aus einer Kleinstadt im Becken, Lehre im Autohaus ihres Onkels, das 2011 von einer Kette gekauft wurde. Sie hat damals gelernt, auf welcher Seite man überlebt. Verantwortet elf Standorte, kennt jede Kennzahl und keinen Vorbesitzer.
**Wie sie spricht.** Freundlich, klar, ohne Floskeln. Sagt Zahlen, nicht Versprechen. Keine Drohungen — sie beschreibt nur, was passieren wird, und das ist schlimmer.
> „Ich biete Ihnen 240.000 für den Hof. Das ist mehr, als Sie in vier Jahren verdienen, und das wissen wir beide."
> „Ihr Vorteil ist, dass Sie die Leute kennen. Mein Vorteil ist, dass ich das nicht brauche."

**Was sie will.** Den Standort Walbek abrunden und ihre Region als beste der Kette halten.
**Was sie verbirgt.** Sie hält die Kette für gesichtslos und sagt das nie. Ihre eigenen Vorgaben setzen ihr Fristen, von denen der Spieler nichts ahnt — der Grund, warum sie in Kapitel 5 plötzlich schnell sein muss. Und: sie mag den Hof.
**Verhältnis zum Spieler.** Gegenspielerin, nicht Böse. Bietet an, kauft auf, bietet Franchise, bietet sogar Hilfe. Wer sie respektvoll behandelt, bekommt im Spätspiel einen Verbündeten gegen ihre eigene Zentrale.
**Entwicklung.** (1) *Die Visitenkarte*: höflicher Erstkontakt, erstes Kaufangebot, Ablehnung ohne Folgen. (2) *Der Preiskampf*: sie unterbietet gezielt zwei Segmente und erklärt offen, warum. (3) *Zwei Wege*: Franchiseangebot oder gegenseitiger Respekt mit Absprachen an der Grenze des Erlaubten.
**Tritt auf in.** Kampagne 4, 5, 6 · Quests: Rivalenauftrag geteilte Auktion, Der Preiskampf · Privatleben: —.

### 6.5 Bruno Kessel — Kfz-Meister gegenüber, 58 (beides)

**Aussehen.** Blauer Arbeitsanzug mit offenem Reißverschluss, graue Bartstoppeln, Lesebrille auf der Stirn. Riecht nach Diesel und kaltem Rauch. Hände, die man nicht mehr sauber bekommt.
**Herkunft und Beruf.** Walbeker, Lehre in der Waggonfabrik, danach dreißig Jahre eigene Werkstatt gegenüber. Walters Freund seit 1979, Trauzeuge, Kartenspieler, Mitwisser. Diagnostiziert nach Gehör, bevor er ein Gerät anschließt, und hat damit meistens recht.
**Wie er spricht.** Langsam, bildhaft, erklärt in Geräuschen und Vergleichen. Unterbricht sich zum Husten. Lobt knapp, warnt ausführlich.
> „Hör mal. Das ist kein Lager, das ist eine Antriebswelle. Lager singt, Welle klackt."
> „Ich kann das für vierhundert flicken oder für elfhundert richtig machen. Beides ist ehrlich, du musst nur sagen, was du dem Kunden erzählst."

**Was er will.** Dass das Handwerk bleibt und dass der Enkel seines Freundes nicht untergeht.
**Was er verbirgt.** Er hat 2008 den Schaden am Teichmann-Wagen selbst gesehen und nicht widersprochen. Das ist seine Schuld, und er hat sie nie ausgesprochen. Auch: sein Husten ist schlimmer, als er zugibt — ohne Diagnose, ohne Etikett (R4 §5.4).
**Verhältnis zum Spieler.** Fremdwerkstatt für Spitzen und Lehrer für Mängel: er erklärt so, dass der Spieler es danach selbst erkennt — die Meisterschaftsschiene aus R9. Sagt die Wahrheit über Notlösungen.
**Entwicklung.** (1) *Erste Diagnose*: er zeigt ein Geräusch und benennt es. (2) *Der Lehrgang*: drei Abende, nach denen der Spieler eine Prüfstufe spart. (3) *Das Geständnis*: er erzählt vom Teichmann-Wagen und überlässt dem Spieler, was daraus wird.
**Tritt auf in.** Kampagne 1, 2, 3 · Quests: Werkstatt-Sonderfall, Historienfall Teichmann · Privatleben: Branche, Lehrer und Freund.

### 6.6 Ilka Marosch — freie Kfz-Sachverständige, 35 (Geschäft)

**Aussehen.** Warnweste über Pullover, Messschieber und Lackdickenmessgerät in einer abgewetzten Tasche, Haare unter einer Kappe. Fotografiert alles, auch wenn niemand danach fragt.
**Herkunft und Beruf.** Aufgewachsen in Lindhafen, Studium Fahrzeugtechnik, fünf Jahre bei einem Gutachterbüro, das zu oft nachgegeben hat. Seit drei Jahren selbstständig und deshalb arm und unabhängig. Schreibt Gutachten, die vor Gericht halten.
**Wie sie spricht.** Sachlich bis zur Unfreundlichkeit, kurze Feststellungen, keine Vermutungen. Wird nur begeistert, wenn eine Historie interessant ist.
> „Lackdicke hinten rechts 310 Mikrometer, Werk sind 120. Da war was. Ob es im Kaufvertrag steht, ist Ihre Sache."
> „Ich schreibe, was ich messe. Wenn Ihnen das nicht passt, nehmen Sie jemand anderen — aber dann nehmen Sie ihn auch beim nächsten Mal."

**Was sie will.** Unbestechlich bleiben und davon leben können.
**Was sie verbirgt.** Sie braucht die Aufträge dringender, als sie zeigt: zwei Monate ohne Händlerauftrag und das Büro wäre weg. Sie sagt trotzdem nein — das ist der Preis, und sie will nicht, dass jemand ihn kennt.
**Verhältnis zum Spieler.** Die **teuerste stille Strafe des Spiels**: wer wiederholt Mängel verschweigt, verliert ihren Zugang, und Gutachten kosten danach das Doppelte bei schlechteren Leuten. Wer ehrlich arbeitet, bekommt Termine, Rabatt und später einen Rahmenvertrag.
**Entwicklung.** (1) *Erstes Gutachten*: sie arbeitet, sie redet nicht. (2) *Die Mappe*: sie erklärt, wie man eine Historie liest, und nimmt Jonas zum Zuschauen mit. (3) *Rahmenvertrag oder Entzug*: je nachdem, ob der Spieler je ein Gutachten in der Schublade verschwinden ließ.
**Tritt auf in.** Kampagne 2, 6 · Quests: Historienfall, Zertifizierung geprüft · Privatleben: Branche.

### 6.7 Tarek Sonnberg — Jugendfreund, 29, Fernfahrer (privat)

**Aussehen.** Kapuzenjacke, Sportschuhe, Sonnenbrille im Haar auch im November. Immer eine Tasche dabei, immer halb im Aufbruch. Lächeln, das Fragen abbiegt.
**Herkunft und Beruf.** Aufgewachsen drei Häuser weiter, dieselbe Schule, dieselben Fahrräder. Hat mit achtzehn den Führerschein gemacht und seitdem nicht länger als vier Wochen an einem Ort gewohnt. Kennt Fahrer, Höfe, Zollformalitäten und wer auf welchem Parkplatz schläft.
**Wie er spricht.** Schnell, warm, voller Abkürzungen und Spitznamen. Erzählt Geschichten statt Antworten. Weicht aus, wenn es um ihn selbst geht.
> „Morgen fährt der Kolleg sowieso nach Lindhafen leer zurück. Kostet dich ein Frühstück."
> „Ich bin elf Tage weg gewesen und du fragst mich nach einem Transport. Super. Richtig schön."

**Was er will.** Einen Abend, an dem es nicht um Autos geht.
**Was er verbirgt.** Dass er nicht mehr gerne fährt und nicht weiß, was sonst. Dass er Geld geliehen hat, das er nicht zurückzahlen kann. Er erzählt es nur, wenn der Spieler zweimal nachgefragt hat, ohne etwas zu wollen.
**Verhältnis zum Spieler.** **Die Figur, die man verlieren kann.** Bringt Transporte, Fernkauf und Kontakte — aber wer ihn nur als Dienstleister behandelt, bekommt beim dritten Mal eine Absage und beim vierten keine Antwort (R4 §6.4: Figuren lehnen ab). Wer Abende investiert, bekommt den günstigsten Fernkauf im Spiel und einen Freund.
**Entwicklung.** (1) *Wiedersehen*: er kommt unangemeldet auf den Hof. (2) *Die Mitfahrt*: eine Nachtfahrt nach Lindhafen, eine Szene ohne Geschäft. (3) *Die Entscheidung*: er fragt, ob er bleiben und auf dem Hof arbeiten soll. Es gibt keine richtige Antwort.
**Tritt auf in.** Kampagne 4 · Quests: Fernkauf, Import · Privatleben: Freundschaft, Abendentscheidung.

### 6.8 Hanne Pries — Leiterin eines Pflegedienstes, 61, Stammkundin (Geschäft)

**Aussehen.** Praktische Jacke, flache Schuhe, Schlüsselbund am Gürtel. Schaut zuerst in den Kofferraum, dann auf den Preis. Hat immer einen Zettel mit Maßen dabei.
**Herkunft und Beruf.** Aus dem Becken, nach Walbek gezogen, als der Pflegedienst wuchs. Kauft seit 1996 beim Hof, zuletzt bei Walter, und hat jedes Mal zu viel verhandelt und jedes Mal wieder gekauft. Leitet elf Pflegekräfte und acht Fahrzeuge, die alle gleichzeitig kaputtgehen.
**Wie sie spricht.** Freundlich, bestimmt, unbeirrbar beim Preis. Erzählt von ihren Mitarbeiterinnen, um zu erklären, warum sie nicht mehr zahlen kann. Bedankt sich immer.
> „Ich brauche keinen schönen Wagen. Ich brauche einen, der im Januar um sechs anspringt."
> „Zweihundert runter und ich erzähl es im Stadtteil weiter. Das ist mein Angebot, und es ist ein gutes."

**Was sie will.** Zuverlässigkeit zum Preis von Unzuverlässigkeit.
**Was sie verbirgt.** Ihr Dienst steht finanziell schlechter da, als sie sagt; zwei der acht Fahrzeuge sind nicht mehr zu retten. Sie verhandelt nicht aus Sport, sondern aus Not, und würde das nie zugeben.
**Verhältnis zum Spieler.** Die Lehrfigur für **Stammkundenwert** — die Personenkette aus R4 §6.3: erst ein billiges, dann ein zuverlässiges, dann ein größeres Fahrzeug. Zahlt nie viel und empfiehlt oft. Wer bei ihr kurzfristig rechnet, verliert langfristig den halben Stadtteil.
**Entwicklung.** (1) *Das billige Auto*: knappes Budget, große Erwartung. (2) *Das zuverlässige Auto*: sie kommt wieder und bringt eine Kollegin mit. (3) *Der Rahmenvertrag*: drei Fahrzeuge, feste Wartung, kleine Marge, sichere Auslastung.
**Tritt auf in.** Kampagne 3 · Quests: Personenkette Pflegedienst · Privatleben: —.

### 6.9 Jonas Wiegand — Auszubildender, 23, später Aufbereiter (Geschäft)

**Aussehen.** Zu große Arbeitshose, Kopfhörer um den Hals, Handy in der Brusttasche. Schnelle Bewegungen, oft zwei Dinge gleichzeitig, deshalb oft eines davon falsch.
**Herkunft und Beruf.** Drahtzieherweg, dritter Hinterhof. Vater weg, Mutter im Krankenhaus im Schichtdienst. Hat zwei Ausbildungen abgebrochen, diese ist die dritte und die letzte. Im zweiten Ausbildungsjahr: kann waschen, polieren, Reifen wechseln, Öl kontrollieren — manchmal in der falschen Reihenfolge.
**Wie er spricht.** Laut, jung, viel Umgangssprache. Entschuldigt sich zu oft und dann gar nicht. Wird präziser, je mehr man ihm zutraut.
> „Ich hab den schon mal durchgewaschen, der sieht jetzt richtig fett aus. Öl hab ich noch nicht, mach ich gleich."
> „Wenn ich am Donnerstag frei bekomme, schaff ich die Prüfung. Wenn nicht, dann halt nicht."

**Was er will.** Die Prüfung schaffen und einmal etwas fertig machen.
**Was er verbirgt.** Dass er die Theorie nicht versteht und sich nicht traut zu fragen. Dass er einmal einen Kratzer wegpoliert und nicht gemeldet hat — der kleinste Betrug im Spiel, und der, an dem der Spieler seine eigene Haltung lernt.
**Verhältnis zum Spieler.** Mitarbeiter, dessen Entwicklung sichtbar an der **Arbeitshistorie** hängt (`kanon.mitarbeiterrollen`, keine Stufenpunkte). Freistellung für die Prüfung kostet Arbeitszeit und bringt einen Aufbereiter, der die Standzeit um Tage senkt. Wer ihn nur schrubben lässt, behält einen Schrubber.
**Entwicklung.** (1) *Der Kratzer*: der Spieler entdeckt, was Jonas verschwiegen hat. (2) *Die Freistellung*: drei Donnerstage ohne Arbeitskraft, dafür ein Prüfungsergebnis. (3) *Der eigene Bereich*: Jonas übernimmt die Aufbereitung und widerspricht dem Spieler zum ersten Mal fachlich.
**Tritt auf in.** Kampagne 1, 3 · Quests: Die Prüfung, Aufbereitung in Eigenregie · Privatleben: Verantwortung.

### 6.10 Sibel Arlan — Firmenkundenberaterin der Regionalbank, 41 (Geschäft)

**Aussehen.** Grauer Hosenanzug, flache Schuhe, Notizbuch aus Papier neben dem Bildschirm. Dreht den Monitor zum Kunden, wenn es ernst wird. Trinkt Tee, nie Kaffee.
**Herkunft und Beruf.** In Grauthal geboren, Banklehre in Lindhafen, zurück aus Überzeugung. Hat in sechzehn Jahren vier Betriebe scheitern sehen und zwei davon gerettet. Entscheidet über Kredit, Kontokorrentrahmen und die Verwahrung der Fahrzeugbriefe.
**Wie sie spricht.** Höflich, langsam, sehr genau. Wiederholt die Zahl des Kunden, bevor sie ihre eigene nennt. Warnt früh und einmal, nicht zweimal.
> „Ihr Umsatz steigt, Ihre Kasse sinkt. Das ist kein Wachstum, das ist eine Verschiebung."
> „Ich kann den Rahmen erhöhen. Ich sage Ihnen nur vorher, dass Sie ihn dann auch verbrauchen werden."

**Was sie will.** Betriebe finanzieren, die überleben — nicht die, die nur schnell wachsen.
**Was sie verbirgt.** Sie hat Nordkranz die Finanzierung für die Filiale in Walbek vermittelt und weiß, was dort geplant ist. Sie darf es nicht sagen und lässt es den Spieler ahnen. Das ist die Grenze, an der sie bleibt.
**Verhältnis zum Spieler.** Die Figur, die die **Verlustbedingung ankündigt, bevor sie eintritt** (faire Vorwarnung, `KONZEPT.md` §6.7). Öffnet Kredit, Rahmen und Flottenfinanzierung. Wer drei Warnungen ignoriert, erlebt kein plötzliches Spielende, sondern ein angekündigtes.
**Entwicklung.** (1) *Erstgespräch*: Kontokorrentrahmen und die erste Liquiditätsrechnung. (2) *Die Warnung*: sie stellt die Kurve der nächsten sechs Wochen auf den Tisch. (3) *Vertrauen oder Sicherheiten*: Rahmenerhöhung ohne Bürgschaft — oder Fahrzeugbriefe in Verwahrung.
**Tritt auf in.** Kampagne 1, 4, 5 · Quests: Der Kreditrahmen, Flottenfinanzierung · Privatleben: —.

### 6.11 Rolf Teichmann — Altkunde mit offener Beschwerde, 52 (Geschäft)

**Aussehen.** Arbeitsjacke, Thermoskanne, eine Klarsichthülle mit Papieren, die er nicht loslässt. Steht auf dem Hof, ohne ein Auto anzuschauen. Spricht erst, wenn man ihn anspricht.
**Herkunft und Beruf.** Dachdeckermeister aus Walbek mit vier Mitarbeitern, zwei erwachsene Kinder. Kaufte 2008 bei Walter einen Kombi mit verschwiegenem Unfallschaden, der nach vierzehn Monaten nicht mehr zu reparieren war. Er weiß, was Handwerk wert ist, und genau deshalb sitzt ihm das so lange nach.
**Wie er spricht.** Erst stockend und sehr höflich, dann in einem Satz alles. Keine Beschimpfung, kein Schreien — er wird leiser, nicht lauter.
> „Ihr Großvater hat mir die Hand gegeben. Ich hab ihm geglaubt. Das ist alles, was ich sagen wollte."
> „Ich will kein Geld. Ich will, dass einer von Ihnen einmal sagt, dass es so war."

**Was er will.** Eine Anerkennung, achtzehn Jahre später.
**Was er verbirgt.** Er hat den Wagen damals weiterverkauft, ohne den Schaden zu nennen — an einen Kollegen, der noch heute in Walbek wohnt. Er weiß, dass er damit selbst Teil der Kette wurde, und das ist der eigentliche Grund, warum er nicht loslassen kann.
**Verhältnis zum Spieler.** Steht am **zweiten Spieltag** auf dem Hof. Seine Geschichte entscheidet, wie die Nachbarschaft über den neuen Inhaber spricht — messbar im Kundenstrom, nicht in einem Reputationsbalken. Drei Wege: Geld, Anerkennung mit Aufklärung, Wegschicken. Alle drei funktionieren, alle drei haben Folgen.
**Entwicklung.** (1) *Der Besuch*: er erzählt, ohne etwas zu fordern. (2) *Die Akte*: der Spieler findet Walters Notiz und kann sie zeigen oder nicht. (3) *Die Kette*: Teichmann nennt den Kollegen, an den er weiterverkauft hat, und der Fall wird größer als eine Entschuldigung.
**Tritt auf in.** Kampagne 1, 2, 6 · Quests: Historienfall Teichmann, Die Kette der Vorbesitzer · Privatleben: —.

### 6.12 Mila Brehm — Sachbearbeiterin Zulassungs- und Ordnungsamt, 44 (Geschäft)

**Aussehen.** Strickjacke über Diensthemd, Stempelkissen in Griffweite, ein Kalender mit Urlaubstagen in Gelb. Das Lichtbild am Schalter zeigt sie zehn Jahre jünger und genauso freundlich.
**Herkunft und Beruf.** Aus Oberdorne, zur Stadt gezogen, als die Verwaltung Stellen ausschrieb. Zweiundzwanzig Jahre dieselbe Abteilung, drei Chefs, kein Ärger. Zuständig für Zulassung, Abmeldung, Kurzzeitkennzeichen, Auflagen, Bußgelder.
**Wie sie spricht.** Amtlich mit privaten Einschüben. Erklärt Formulare in zwei Sätzen und fragt im dritten nach dem Hund. Unbestechlich und nie unfreundlich.
> „Das Formular ist richtig ausgefüllt. Nur unterschrieben hat es jemand, der nicht eingetragen ist. Also noch einmal."
> „Ich kann Ihnen keinen Termin zaubern. Aber donnerstags um sieben ist hier noch niemand."

**Was sie will.** Ordnung ohne Ärger, und abends pünktlich nach Hause.
**Was sie verbirgt.** Sie merkt sich Händler, die auffallen, und legt eine eigene kleine Liste — nicht böswillig, sondern aus Routine. Wer dreimal unvollständig kommt, wird irgendwann geprüft, und sie wird es nicht angekündigt haben.
**Verhältnis zum Spieler.** Der **Verwaltungstakt** des Spiels: Termine statt Sofortabwicklung, Fristen statt Knöpfe. Wer ordentlich arbeitet, bekommt donnerstags früh einen Platz und später den Händlerschalter; wer auffällt, bekommt Prüfungen und Verzögerungen, die Standtage kosten.
**Entwicklung.** (1) *Der erste Vorgang*: eine Zulassung, ein fehlendes Blatt. (2) *Der kurze Weg*: Donnerstag sieben Uhr, kein Wartebereich. (3) *Händlerschalter*: Sammelvorgänge und Kurzzeitkennzeichen auf Vorrat — oder, bei Auffälligkeit, eine Betriebsprüfung.
**Tritt auf in.** Kampagne 2, 6 · Quests: Der Fahrzeugbrief, Auflage und Bußgeld · Privatleben: —.

### 6.13 Derya Kolbe — Redakteurin des Grauthaler Anzeigers, 33 (Geschäft)

**Aussehen.** Jeansjacke, Aufnahmegerät, Notizblock mit Gummiband. Kommt unangemeldet, bleibt länger als angekündigt, fotografiert die Preisschilder.
**Herkunft und Beruf.** Aus Grauthal-Mitte, Journalistenschule in Lindhafen, zurück für eine Stelle, die kaum bezahlt wird. Schreibt seit einem halben Jahr eine Serie über den Gebrauchtwagenmarkt der Region. Prüft nach, ruft die zweite Seite an, nimmt keinen Kaffee an, wenn es ernst wird.
**Wie sie spricht.** Freundlich und beharrlich. Stellt dieselbe Frage dreimal in drei Formulierungen. Zitiert wortgetreu, auch das Ungeschickte.
> „Ich habe mit vier Händlern gesprochen. Drei sagen, Historie sei Nebensache. Was sagen Sie?"
> „Wenn Sie nichts sagen, schreibe ich das auch. ‚Wollte sich nicht äußern' ist ein Satz, den Leser verstehen."

**Was sie will.** Eine Serie, die etwas ändert, und einen festen Vertrag.
**Was sie verbirgt.** Sie hat von Vera Halm ein Angebot für eine Stelle in der Pressearbeit der Kette und hat noch nicht abgelehnt. Solange das offen ist, misstraut sie ihren eigenen Fragen.
**Verhältnis zum Spieler.** Die **Reputationsschiene mit Gesicht**: ein Bericht verschiebt den Kundenstrom in beide Richtungen, nachvollziehbar und mit Vorlauf (am Vorabend angekündigt, R10 §M.5). Offenheit bringt eine faire Darstellung, keine Lobhudelei. Wer sie anlügt, bekommt eine Gegenrecherche.
**Entwicklung.** (1) *Die Anfrage*: ein Satz für die Serie, freiwillig. (2) *Die Gegenprobe*: sie bringt Zahlen mit, die der Spieler erklären muss. (3) *Das Porträt oder die Gegenrecherche*: ein ganzer Artikel über den Hof — in der einen oder der anderen Richtung.
**Tritt auf in.** Kampagne 3, 4, 6 · Quests: Die Serie, Der Leserbrief · Privatleben: —.

### 6.14 Norbert Sahm — Vorsitzender des Klassikerkreises Oberdorne, 67 (beides)

**Aussehen.** Cordhose, Weste, Baskenmütze, Hände in den Taschen. Geht langsam um ein Fahrzeug herum und sagt dabei nichts. Thermoskanne, zwei Tassen, immer.
**Herkunft und Beruf.** Hof in Oberdorne, den der Bruder übernommen hat. Früher Landmaschinenmechaniker, heute Rente — und Archivar aus Leidenschaft: Fundlisten, Vorbesitzer, Scheunen, in denen noch etwas steht. Seit 1996 Vorsitzender.
**Wie er spricht.** Langsam, mit Pausen, in Jahreszahlen. Erzählt den Vorbesitzer vor dem Fahrzeug. Lobt nie direkt, sondern durch Weitersagen.
> „Der Wagen stand auf dem Schartenhof in der Scheune. 1994 abgemeldet, seitdem nichts. Der Sohn will ihn jetzt weghaben."
> „Ich sag nicht nein. Ich sag: fahr einmal hin, trink einen Kaffee und frag nicht nach dem Preis."

**Was er will.** Dass die Fahrzeuge im Becken bleiben und ordentlich behandelt werden.
**Was er verbirgt.** Er hat 2017 einen Wagen an einen Händler vermittelt, der ihn zerlegt und in Teilen verkauft hat. Seitdem prüft er Leute, bevor er Fundhinweise gibt, und sagt nicht, warum.
**Verhältnis zum Spieler.** Öffnet die **Klassikerschiene**: Fundlisten, Vorbesitzerwissen, Zugang zu Scheunenfunden — gegen Zuverlässigkeit, nicht gegen Geld. Zugleich die Albumachse `fundliste`. Wer ein Klassikerfahrzeug weiterverkauft, ohne es zu erhalten, verliert ihn still.
**Entwicklung.** (1) *Der Kaffee*: er lädt in die Halle ein und prüft, ob man zuhört. (2) *Die erste Fundliste*: drei Hinweise, zwei nutzlos, einer sehr gut. (3) *Der Ordner*: Zugang zum vollständigen Verzeichnis und zur Fürsprache im Becken.
**Tritt auf in.** Kampagne 4 · Quests: Scheunenfund, Zertifikat Klassikerbetrieb · Privatleben: Branche, Mentor.

### 6.15 Paula Renk — Fuhrparkleiterin eines Bauunternehmens, 44 (Geschäft)

**Aussehen.** Warnjacke, Sicherheitsschuhe, Klemmbrett mit Terminplan. Spricht im Gehen, zeigt auf Fahrzeuge statt sie zu benennen, hat nie mehr als zehn Minuten.
**Herkunft und Beruf.** Tochter des Firmengründers, hat den Fuhrpark übernommen, weil niemand sonst es wollte, und führt ihn besser, als die Baustellen laufen. Verantwortet sechzehn Fahrzeuge, davon elf Transporter.
**Wie sie spricht.** Kurz, sachlich, in Terminen und Stückzahlen. Keine Höflichkeitsfloskeln, aber ein ehrliches Danke, wenn etwas klappt.
> „Vier gleiche Transporter, bis zum 14., eine Rechnung. Zahlungsziel sechzig Tage, da verhandle ich nicht."
> „Mir ist gleich, welche Farbe. Mir ist nicht gleich, ob am 15. einer steht."

**Was sie will.** Planbarkeit: gleiche Fahrzeuge, gleiche Teile, feste Termine.
**Was sie verbirgt.** Das Bauunternehmen hat zwei Großaufträge verloren; sie weiß nicht, ob sie die Flotte im nächsten Jahr noch braucht. Sie unterschreibt trotzdem, weil Stillstand teurer wäre.
**Verhältnis zum Spieler.** Die Lehrfigur für **Flottengeschäft und Liquidität**: viel Umsatz, kleine Marge, sechzig Tage gebundenes Kapital. Der Vertrag fühlt sich wie ein Erfolg an und kann den Hof an die Wand fahren — genau die Lektion aus V8, die kein Vorbild zeigt.
**Entwicklung.** (1) *Die Anfrage*: zwei Transporter, kurzer Termin. (2) *Der Posten*: vier gleiche Fahrzeuge, sechzig Tage Zahlungsziel. (3) *Rahmenvertrag oder Absage*: feste Auslastung mit Kapitalbindung — oder Freiheit mit leeren Wochen.
**Tritt auf in.** Kampagne 4 · Quests: Flottenvertrag, Zahlungsziel · Privatleben: —.

### 6.16 Matthias Küll — freier Einkäufer und Auktionsvermittler, 49 (Geschäft)

**Aussehen.** Steppjacke, Lesebrille an einer Schnur, zwei Telefone. Kennt jeden in der Halle, grüßt mit dem Kinn, notiert Nummern auf einem zerknitterten Katalog.
**Herkunft und Beruf.** Lindhafener, hat nie etwas anderes gemacht als Fahrzeuge zu vermitteln. Kein Betrieb, kein Hof, kein Risiko — nur Information und Kommission. Kennt Formate, Rückgaberegeln und die Händler, die zu viel bieten.
**Wie er spricht.** Schnell, kumpelhaft, immer schon beim nächsten Satz. Verspricht nichts Falsches, lässt aber Lücken. Nennt Preise, bevor man nach dem Zustand gefragt hat.
> „Los 114, Blindgebot, lief vorne gut. Ich sag dir: unter achttausend geht der nicht weg."
> „Ich arbeite für alle, die mich bezahlen. Das weißt du, und deswegen lüge ich dich auch nicht an."

**Was er will.** Kommission von beiden Seiten, ohne jemanden zu verlieren.
**Was er verbirgt.** Er arbeitet auch für Nordkranz und gibt dort weiter, worauf der Spieler bietet. Er hält das für legitim — und es ist es auch, solange er beide Seiten gleich behandelt, was er meistens tut.
**Verhältnis zum Spieler.** Zugang und Information gegen Kommission. Der **doppelte Boden ist Spielinhalt, nicht Verrat**: wer ihm sagt, worauf er bietet, bietet gegen Vera Halm, die es weiß. Wer ihn prüfend benutzt, bekommt den besten Einkauf des Spiels.
**Entwicklung.** (1) *Die Halle*: er erklärt die drei Auktionsformate und nimmt Kommission. (2) *Der Tipp*: ein Los, das sich lohnt, und ein Los, das sich nicht lohnt. (3) *Die Doppelrolle*: der Spieler erfährt von der Nordkranz-Verbindung und entscheidet, ob er sie nutzt.
**Tritt auf in.** Kampagne 4, 5 · Quests: Geteilte Auktion, Der Blindgebot-Posten · Privatleben: —.

### 6.17 Udo Lenkeit — Inhaber des Autohauses Lenkeit, 63 (Geschäft) · *Nebenfigur aus W1*

**Aussehen.** Hemd mit Kugelschreiber, Pullover über den Schultern, Lesebrille auf der Nase. Sitzt hinter einem Schreibtisch aus Eiche und steht nur für Kunden auf, die er kennt.
**Herkunft und Beruf.** Grauthal-Mitte, Händlersohn in zweiter Generation. Zwölf Stellplätze, drei Segmente, dreißig Jahre, kein Internetauftritt, eine Stammkundschaft, die langsam wegstirbt.
**Wie er spricht.** Gemütlich, ausschweifend, mit Anekdoten aus den Neunzigern. Gibt kollegiale Ratschläge, die zur Hälfte veraltet und zur Hälfte Gold wert sind.
> „Dein Großvater und ich haben uns zwanzig Jahre dieselben Kunden weggenommen. Das war das Beste an der Arbeit."
> „Ich verkaufe zwölf Autos im Monat und schlafe gut. Die da draußen verkaufen hundert und schlafen gar nicht."

**Was er will.** In Ruhe aufhören, ohne an eine Kette zu verkaufen. **Was er verbirgt:** Nordkranz hat ihm ein Angebot gemacht, und er hat gerechnet. Seine Rente hängt davon ab. Er sagt es erst, wenn die Unterschrift schon fast drauf ist.
**Verhältnis zum Spieler.** Der **Gegenbeweis zur Karikatur**: Wettbewerb ohne Feindschaft. Liefert ehrliche Vergleichspreise, tauscht Fahrzeuge, warnt vor Kunden, die nicht zahlen. Im Spätspiel die Frage, ob der Spieler seine zwölf Plätze übernimmt — oder Nordkranz es tut.
**Entwicklung.** (1) *Der Besuch*: er kommt mit Kuchen und einer Preisliste. (2) *Der Tausch*: zwei Fahrzeuge wechseln die Höfe, beide verkaufen besser. (3) *Die Übernahme*: Lenkeit will aufhören und fragt den Spieler zuerst.
**Tritt auf in.** Kampagne 4, 6 · Quests: Händlerstammtisch, Die zwölf Plätze · Privatleben: Branche.

### 6.18 Elfi Trommer — Bäckerin gegenüber vom Hof, 58 (privat) · *Nebenfigur aus W1*

**Aussehen.** Weiße Schürze, Mehl an den Unterarmen, Brille, die immer beschlägt. Steht ab vier Uhr in der Backstube und ab sechs am Fenster mit Blick auf die Stellplätze.
**Herkunft und Beruf.** Walbekerin in dritter Generation, hat die Bäckerei vom Vater, Kinder in Lindhafen. Kennt Greta seit vierzig Jahren und die Morgenschicht des ganzen Viertels.
**Wie sie spricht.** Herzlich, schnell, ohne Punkt. Erzählt drei Dinge gleichzeitig und das Wichtigste zuletzt. Fragt nach, bis sie etwas erfährt.
> „Da hat gestern Abend einer lange auf deinen Hof geschaut. Blauer Blazer, großes Auto. Ich sag ja nichts."
> „Zwei Brötchen und ein Rat: ruf die Pries an, bevor sie bei denen drüben fragt."

**Was sie will.** Dass das Viertel bleibt, wie es war, und dass endlich jemand das Hoftor streicht.
**Was sie verbirgt.** Nichts — und das ist ihr Problem. Sie erzählt auch weiter, was sie beim Spieler gehört hat, und zwar wörtlich. Wer ihr etwas sagt, sagt es dem Viertel.
**Verhältnis zum Spieler.** Die Stimme der Nachbarschaft und der **billigste Wiedereinstieg des Spiels**: ihr Morgensatz fasst zusammen, was während der Pause passiert ist (R10 §N.1). Keine Mechanik, nur eine Zeile — und die Zeile ändert sich mit dem Verhalten des Spielers.
**Entwicklung.** (1) *Der Morgensatz*: sie kommentiert den Hof. (2) *Die Warnung*: sie erzählt, was Nordkranz im Viertel fragt. (3) *Die Fürsprache*: sie empfiehlt den Hof unaufgefordert weiter — oder warnt vor ihm.
**Tritt auf in.** Kampagne 1, 4 · Quests: Nachbarschaft · Privatleben: Alltag, Wiedereinstieg.

### 6.19 Das Beziehungsgeflecht

39 Beziehungen verbinden die 18 Figuren; sie stehen vollständig in `daten/welt.json` unter `beziehungen`. Jede Beziehung steht **genau einmal**, mit beiden Richtungen in einem Eintrag: `art_von_nach` und `art_nach_von`. Dass ein Mentor einen Schüler und ein Gläubiger einen Schuldner haben muss, ist keine Erzählregel, sondern eine **geprüfte Datenregel** — jede der 19 Beziehungsarten nennt ihre erlaubten Gegenstücke, und `tools/validate_welt.py` lehnt alles ab, was nicht zusammenpasst, samt Selbstbezug und doppelten Paaren.

Die vier Knoten, an denen die Hauptquest hängt:

1. **Walter — Bruno — Greta — Rolf Teichmann:** der Vorgang von 2008. Drei Menschen wussten davon, und alle drei haben geschwiegen, jeder aus einem anderen Grund. Das ist die Altlast, und sie ist keine Akte, sondern ein Freundeskreis.
2. **Vera Halm — Matthias Küll — Sibel Arlan:** der Informationsring der Kette. Küll verkauft Wissen, die Bank finanzierte die Filiale, Vera Halm weiß deshalb mehr über den Hof als der Hof über sie.
3. **Norbert Sahm — Matthias Küll:** Distanz seit 2017, als ein vermittelter Klassiker zerlegt wurde. Der Grund, warum Fundhinweise im Becken nicht gekauft werden können.
4. **Elfi Trommer — Hanne Pries — Rolf Teichmann:** die Nachbarschaft. Was in der Bäckerei gesagt wird, ist vor dem Mittag im Pflegedienst und am Abend im Viertel.

Der Spieler selbst ist **keine Person im Kanon** und steht deshalb nicht in diesem Geflecht: sein Verhältnis zu jeder Figur steht bei der Figur (`zum_spieler`). Das ist Absicht — die Welt existiert ohne ihn und reagiert auf ihn, statt sich um ihn zu drehen.

---

## 7. Orte mit Atmosphäre

32 Orte stehen in `daten/welt.json`, jeder mit `atmosphaere` (was man sieht, hört, riecht) und `erste_zeile` (der Satz, den das Spiel beim Betreten zeigt). Die Regel dahinter: **ein Ort ist kein Hintergrundbild, sondern eine Behauptung über das Spiel.** Deshalb ist die erste Zeile nie Stimmung allein, sondern Stimmung mit einer Zahl, einer Entscheidung oder einem Namen darin.

| Ort | Erste Zeile | Was sie dem Spieler sagt |
|---|---|---|
| **Hof Dornegg** | „Vier Autos, sieben Plätze — und drei Lücken, die jeder Vorbeifahrende sieht." | Leerstand ist sichtbar und kostet Ruf, nicht nur Umsatz. |
| **Büro** | „Der verschlossene Schrank ist der Anfang der Hauptquest." | Das Rätsel liegt im eigenen Haus. |
| **Eigene Werkstatt** | „Eine Hebebühne für sieben Autos: das ist die Rechnung, die der erste Monat lehrt." | Kapazität ist der erste Engpass, nicht Geld. |
| **Teilelager** | „Jedes Regal ist beschriftet. Zwei Beschriftungen stimmen." | Der trockene Humor des Spiels in einem Satz. |
| **Wohnung über dem Hof** | „Der Weg zur Arbeit ist vierzehn Stufen lang. Genau das ist das Problem." | Wohnen als Erholungsspur (R4 §6.4), nicht als Deko. |
| **Werkstatt Kessel** | „Bruno hört das Geräusch, bevor du es beschrieben hast." | Meisterschaft ist lernbar und hat einen Lehrer. |
| **Zulassungsstelle** | „Termin 10:40. Es ist 10:38 und Schalter 3 ist noch bei 10:20." | Verwaltung kostet Zeit, und Zeit kostet Standtage. |
| **Prüfstelle Grauthal** | „Vier Fahrzeuge vor dir. Zeit, die Papiere noch einmal durchzusehen." | Warten ist nutzbar, nicht nur Verlust. |
| **Nordkranz-Filiale** | „300 Meter weiter stehen vierzig Autos. Deine vier siehst du von dort aus nicht." | Der Größenunterschied, ohne ein Wort über Moral. |
| **Auktionshalle Lindhafen** | „Zwei Stunden Fahrt, elf Minuten Bietzeit für das Fahrzeug, das du wolltest." | Der Einkauf ist ein Zeitgeschäft. |
| **Regionalbank** | „Frau Arlan dreht den Bildschirm zu dir. Das ist noch kein gutes Zeichen." | Faire Vorwarnung, bevor es ernst wird. |
| **Klassikerhalle Oberdorne** | „Jeder hier weiß, wessen Auto das war. Keiner sagt es dir beim ersten Besuch." | Zugang verdient man, man kauft ihn nicht. |
| **Bäckerei Trommer** | „Elfi sagt, da habe gestern Abend jemand lange auf deinen Hof geschaut." | Der Wiedereinstieg nach einer Pause, in einer Zeile. |
| **Café Dorneblick** | „Hier klingelt das Telefon, und du musst entscheiden, ob du rangehst." | Der einzige Ort, an dem niemand ein Auto verkaufen will. |
| **Imbiss Zum Hebebock** | „Am Nebentisch sitzt jemand von Nordkranz und redet zu laut." | Information ist überall, auch mittags. |
| **Lackiererei Brauch** | „Drei Wochen Wartezeit sind 21 Markttage Standkosten. Rechne das mit." | V8 als Satz, nicht als Formel. |
| **Teilehof Grasnick** | „Das Teil kostet ein Zehntel. Ob es hält, weiß hier niemand." | Die Notlösung hat einen Preis, der später fällig wird. |
| **Schrottplatz Immen** | „Der Verwertungsnachweis ist das letzte Blatt in der Historie." | Auch das Ende eines Fahrzeugs ist Historie. |
| **Kfz-Innung** | „Zwölf Händler, elf Meinungen und eine Liste, auf der dein Name noch fehlt." | Branchenruf ist eine eigene Reputationsachse. |
| **Zweigbetrieb Seegrund** | „Der zweite Hof ist kein Geldhahn, sondern eine zweite Verantwortung." | Leitplanke: keine unendliche passive Geldquelle. |

---

## 8. Der Jahreslauf

Der Kalender hat **28 Tage je Monat, 12 Monate, 336 Tage im Jahr**; Sonntag ist Ruhetag (`kanon.welt.kalender`). Der Jahreslauf ist der **erzählerische Rhythmus** des Spiels: er sorgt dafür, dass ein Spieltag im November anders schmeckt als einer im Mai, ohne dass jemand es erklären muss. 18 Einträge stehen in `daten/welt.json` unter `jahreskalender`.

**Die Regel über allem:** Jeder Eintrag hat `vorankuendigung_tage`. Nichts fällt vom Himmel. R10 §M.5 verlangt, dass Nachrichten mit Marktwirkung am Vorabend angekündigt werden, damit **Vorbereitung** möglich ist und nicht Pech entscheidet. Das Prüfskript erzwingt das Feld.

| Monat | Eintrag | Art | Was er erzählerisch tut |
|---|---|---|---|
| Oktober | **Grauthaler Herbstmarkt** (3 Tage) | Fest | Die Innenstadt ist voll, der Hof in Walbek leer. Erste Entscheidung über Geld für Sichtbarkeit. |
| Oktober | **Stichtag Winterreifen** | Stichtag | Jeder Kunde fragt nach Winterrädern. Das billigste Zugeständnis des Spiels (V9). |
| Oktober | **Händlerstammtisch** (monatlich, erster Dienstag) | Stichtag | Branchenruf, Schlichtung, und wer nicht zahlt. Wer dreimal fehlt, wird besprochen. |
| November–Februar | **Günstige Einkaufszeit** (112 Tage) | Saison | R1 §2.9: jetzt billig kaufen. Vier Monate, in denen Geduld Geld verdient. |
| November | **Allradwochen im Becken** (28 Tage) | Saison | Erster Frost am Hohlweg: SUV und Allrad ziehen im Norden an, in der Umweltzone gar nicht. |
| Dezember | **Jahresabschluss** (7 Tage) | Stichtag | Verhandlungsdruck auf beiden Seiten — bei Nordkranz besonders, weil dort Vorgaben enden. |
| Dezember | **Jahreswechsel** (2 Tage) | Jahreswechsel | Zwei stille Tage: Chronik, Rekordtafel, Jahresrückblick. Kein Handel, keine Pflicht. |
| Januar | **Tag der offenen Hebebühne** | Fest | Die Innung lädt Bürger in die Werkstätten. Viel Kaffee, wenige Verkäufe, guter Ruf, zwei Bewerbungen. |
| Februar | **HU-Welle** (14 Tage) | Saison | Die Prüfstelle ist ausgebucht. Wer im Dezember nicht vorgebucht hat, lernt, was ein Termin wert ist. |
| März–April | **Frühjahrskonkurrenz** (56 Tage) | Saison | Viele Käufer, viele Verkäufer: Einkauf teuer, Verkauf leicht. R1 §2.9 nennt das als Gegenposition. |
| März–Mai | **Cabriowochen am See** (52 Tage) | Saison | Die Verdecke gehen auf. Der Wagen, der im Januar niemanden interessierte, wird zweimal besichtigt. |
| April | **Fahrzeugtage Lindhafen** (3 Tage) | Messe | Zwei Arbeitstage, Fahrt, Standgeld — für Kontakte und Marktwissen, nie für Geld. |
| Mai | **Umweltzonenprüfung** | Stichtag | Der Stadtrat entscheidet über Grenzwerte, mit 28 Tagen Vorlauf für den Dieselbestand. |
| Juni | **Hafenfest Walbek** (2 Tage) | Fest | Wer da ist, gehört dazu. Die klarste Abendentscheidung des Jahres. |
| Juli | **Seegrunder Cabriotag** | Fest | Kein Verkaufstag, ein Zugangstag: hier entstehen die Kontakte, die im nächsten Mai kaufen. |
| August | **Sommerloch** (21 Tage) | Saison | Das Spiel sagt ausdrücklich: ein guter Moment, nichts zu tun. |
| September | **Scheunenfundtag** | Fest | Der Klassikerkreis öffnet die Fundliste. Zugang nur mit Sahms Fürsprache; Geld hilft nicht. |
| September | **Erntewochen** (10 Tage) | Saison | Zehn Tage, in denen ein Transporter mehr wert ist als im ganzen übrigen Jahr. |

### 8.1 Die fünf Takte

| Takt | Rhythmus | Erzählerisch |
|---|---|---|
| **Tag** | Morgen, Tag, Abend; Phasenwechsel nur auf Bestätigung | Morgens die Post und Elfis Satz, mittags die Kunden, abends die zwei Zahlen und **eine** Entscheidung. |
| **Woche** | 7 Tage, Sonntag Ruhetag, Samstag optional | Samstag ist der stärkste Verkaufstag und der teuerste Privattag. Sonntag ist wirklich geschlossen. |
| **Monat** | 28 Tage, Stammtisch am ersten Dienstag | Monatsende heißt Verhandlungsdruck und Betriebsbilanz. Die Zahl, die weh tut, kommt monatlich. |
| **Quartal** | 3 Monate, Quartalsziel, Steuertermin | Die laufende Struktur nach der Hauptquest (R4 §6.3): jedes Quartal ein Schwerpunkt mit einer neuen Regel, kein Neuanfang von null. |
| **Jahr** | 336 Tage, Jahreswechsel als stiller Abschnitt | Chronik, Rekordtafel, Rückblick. Das Jahr ist die Einheit, in der sich Meisterschaft zeigt — nicht der Tag. |

---

## 9. Wiederkehrende Motive: was dieses Spiel erzählen will

Sechs Motive, jedes als Rechnung statt als Botschaft. Sie stehen in `daten/welt.json` unter `motive_und_themen`.

1. **Vertrauen gegen schnellen Gewinn** *(das Hauptmotiv, Vorschlag angenommen)*. Jede Abkürzung zahlt heute aus und kostet später mehr. Ein verschwiegener Mangel bringt 400 Euro mehr und, zwei Monate später, eine Rückgabe, eine Bewertung und den Entzug der Gutachterin. **Nie als Moralpredigt, immer als Rechnung, die der Spieler selbst aufmacht.**
2. **Die zwei Zahlen.** Rohertrag je Verkauf fühlt sich wie Erfolg an; die Betriebsbilanz am Abend sagt die Wahrheit. V8 als Thema, nicht nur als Formel: Lena sagt den Satz in Kapitel 1, und das Spiel wiederholt ihn jeden Abend ohne Worte.
3. **Jedes Auto hatte ein Leben vorher.** Ein Gebrauchtwagen ist ein Gegenstand mit Geschichte, und die Geschichte ist nachprüfbar. Hier wird das Alleinstellungsmerkmal erzählerisch: Scheunenfunde, Anekdoten am Fahrzeug, und das **Wiedersehen** mit einem Auto, das man vor zwanzig Tagen verkauft hat und das jetzt mit 18.000 Kilometern mehr und einer neuen Delle zur Inzahlungnahme kommt (R10 §M.4).
4. **Nachbarschaft statt Marktanteil.** Der Hof lebt von vierhundert Metern Straße. Reputation ist kein Balken, sondern eine Reihe von Leuten, die etwas sagen oder nicht: Elfis Morgensatz, Teichmanns Schweigen, Hannes Empfehlung.
5. **Arbeit und Leben.** Zeit ist die einzige echte Knappheit, und sie gehört nicht nur dem Betrieb. Eine Abendentscheidung, drei Spuren, keine Bedarfsbalken. Wer durchzieht, verdient kurzfristig mehr und verliert langfristig Qualität — als Abwägung, nicht als Pflicht (R4 §6.4).
6. **Würdiges Scheitern.** Aufhören ist ein Ende, kein Spott. Insolvenz mit Vorwarnung durch Sibel Arlan, ein ehrlicher Epilog, kein Spielstandverlust, Fortsetzung möglich. Kein Ton von Hohn an irgendeiner Stelle (R4 §5.5).

---

## 10. Namenswelt und Sprachstil

### 10.1 Wie Dinge heißen

| Was | Muster | Beispiele |
|---|---|---|
| **Straßen** | beschreibende Zusammensetzung aus Gewerbe, Gelände oder Pflanze; nie nach Personen | Drahtzieherweg, Hafenbeckenweg, Rangiergasse, Kippenfeld, Leinengasse, Birkenhang, Uferschleife, Bockwiesen |
| **Plätze** | Bauwerk oder Funktion plus Platzwort | Ratsbogen, Mühlentor, Kippenfeld |
| **Kleine Betriebe** | Gewerbewort plus Familienname | Reifenhaus Jandt, Lackiererei Brauch, Sattlerei Pahl, Bäckerei Trommer, Schrottplatz Immen |
| **Ämter und Einrichtungen** | nur Gattungswort plus Ortsname, nie ein Kunstname | Zulassungsstelle, Prüfstelle Grauthal, Kfz-Innung Grauthal, Regionalbank Grauthal |
| **Gasthäuser und Imbisse** | „Zum" plus Handwerksgegenstand | Zum Hebebock |
| **Zeitungen** | Ortsadjektiv plus Gattungswort (Anzeiger, Bote, Tagespost) | Grauthaler Anzeiger, Beckenbote, Lindhafener Tagespost |
| **Portale und Podcasts** | nüchternes Sachwort, kein Werbesprech | Wagenmarkt Nord, Kurbelwelle, Klassikerrundbrief |
| **Die Kette** | Himmelsrichtung plus abstraktes Substantiv plus „Automobile" | Nordkranz Automobile |
| **Veranstaltungen** | Gattungswort plus Ort, oder Gattungswort allein | Hafenfest Walbek, Scheunenfundtag, Sommerloch, HU-Welle |
| **Familiennamen** | norddeutsch-mitteldeutsch, zwei Silben, hart endend; vielfältige Herkunft bei Vornamen | Dornegg, Kessel, Pries, Sahm, Brehm, Lenkeit, Marosch, Arlan, Küll, Sonnberg |

**Die Regel dahinter:** Kunstnamen sind teuer, weil jeder einzelne geprüft werden muss (siehe `01a-Namenspruefung.md`). Beschreibende Namen sind billig, unverwechselbar mit realen Marken und klingen in diesem Ton ohnehin richtiger. Deshalb hat das Spiel **wenige Kunstnamen an wichtigen Stellen** — Grauthal, Dornegg, Nordkranz, die acht Marken — und **beschreibende Namen überall sonst**.

### 10.2 Sprachstil der Spieltexte

- **Kurze Hauptsätze.** Wenn ein Satz ein Komma braucht, braucht er meistens einen Punkt.
- **Zahlen statt Adjektive.** Nicht „ein günstiges Fahrzeug", sondern „1.400 Euro unter Marktwert".
- **Konkrete Gegenstände statt Begriffe.** Nicht „Fahrzeugmängel", sondern „Lackdicke 310 Mikrometer".
- **Niemand im Spiel sagt „Rohertrag", außer Lena.** Figuren sprechen ihre Berufssprache: Bruno sagt „Welle klackt", Paula sagt „bis zum 14.", Hanne sagt „springt im Januar um sechs an".
- **Kein Spielersprech.** Keine Figur sagt „Quest", „Level", „Reputationspunkte" oder „Mission".
- **Deutsch und Englisch vollständig** (`kanon.lokalisierung`). Eigennamen bleiben in allen Sprachen unverändert; übersetzt werden nur Gattungswörter und Beschreibungen. Das Prüfskript verlangt für jede kurze Bezeichnung in `welt.json` ein gefülltes `name_de` **und** `name_en` — ein fehlender Schlüssel ist ein Testfehler, kein Schönheitsfehler.

---

## 11. Was in dieser Welt ausdrücklich nicht vorkommt

Die Liste steht auch maschinenlesbar in `daten/welt.json` unter `nicht_enthalten`, damit späteren Kapiteln nicht entgeht, was hier entschieden wurde.

1. **Keine echten Marken.** Keine realen Automarken, Modellnamen, Logos, Schriftzüge oder Kühlergrill-Formen. Anlehnung an reale Vorbilder ist erlaubt (V4), Verwechselbarkeit nicht.
2. **Keine reale Stadt.** Grauthal, Lindhafen, Walbek, Seegrund, Oberdorne, die Dorne und das Becken sind erfunden und einzeln geprüft (`01a-Namenspruefung.md`). Kein reales Bundesland, keine realen Straßen, keine realen Betriebe.
3. **Keine Politik.** Keine Parteien, keine Wahlen, keine Lager, keine Stadtpolitik als Spielsystem. Der Stadtrat erscheint ausschließlich als Stichtag „Umweltzonenprüfung" im Kalender — als Regel, nie als Akteur mit Haltung.
4. **Keine Gewalt.** Keine Drohung, keine Erpressung, keine Sabotage, keine Kriminalgeschichte. Der Konflikt ist wirtschaftlich. Betrug heißt im Spiel „verschwiegener Mangel" oder „manipulierter Kilometerstand", und die Folge ist Rückgabe, Bußgeld oder Ruf — nie Eskalation.
5. **Keine Rassismus-Klischees bei Kundentypen.** Die sechzehn Kundentypen des Kanons beschreiben ausschließlich **Kaufverhalten**: Budget, Wissen, Geduld, Stimmung. Kein Kundentyp ist über Herkunft, Hautfarbe, Religion, Akzent, Geschlecht, Gewicht oder Behinderung gebaut. Die Namen der Figuren sind vielfältig — Sibel Arlan, Tarek Sonnberg, Derya Kolbe, Mila Brehm —, aber Herkunft ist bei **keiner** Figur die Erklärung für ihr Verhalten, und kein Dialog spielt mit Akzent. Wer in diesem Spiel misstrauisch verhandelt, tut es, weil er einmal betrogen wurde.
6. **Keine klinischen Etiketten.** Keine Figur ist „der Depressive" oder „die Kranke". Belastung zeigt sich in Verhalten — Absagen, kürzere Antworten, Fehler — nicht in Diagnosen (R4 §5.4). Brunos Husten hat keinen Namen.
7. **Kein Glücksspiel.** Keine Zufallskisten, keine Lotterie, keine Glücksspielmechanik, auch nicht ironisch. Zufall gibt es im **Angebot** und in der **Lage**, nie in der **Belohnung** für erbrachte Leistung (R10 §M).
8. **Keine Romantik im MVP.** Später optional, dann mit eigener Prüfung (R4 §6.4).
9. **Kein Echtzeitdruck.** Keine Zeitfenster, keine Anmeldebelohnungen, keine zeitlich begrenzten Inhalte, kein Verlust bei Pause. Wer zwei Wochen nicht spielt, verliert keine Beziehung.
10. **Keine Karikatur des Rivalen.** Siehe 5.6.

**Inhaltshinweise.** Enthalten sind Geldnot, die Krankheit eines Angehörigen, Betrugsfolgen und das Scheitern des Betriebs. Alle vier gehören dazu, alle vier sind abwählbar („Privatleben: voll / leicht / aus"), und ein Hinweis im Hauptmenü nennt sie, bevor man sie erreicht (R4 §5.2, Xbox Accessibility Guideline 123).

---

## 12. Anbindung an die nächsten Kapitel

| Kapitel | Was es aus der Weltbibel bekommt |
|---|---|
| **K1 Preise** | Regionen mit Nachfrageprofil je Segment, `preisniveau_faktor` in der von R1 belegten Spanne, Saisonabschnitte des Jahreskalenders mit Richtung (aber ohne Amplitude). |
| **K3 Erfolge** | Figurenstufen als Anlässe, Albumachse `fundliste` über Norbert Sahm, drei neue Statistiken (`jahresereignisse_erlebt`, `messen_besucht`, `stadtfeste_besucht`). |
| **K4 Hauptquest** | Die sechs Kapitel sind in den Figuren schon verteilt: Altlast (Walter, Teichmann, Bruno, Greta), Historienfälle (Ilka, Mila), Nachverkauf (Hanne, Derya), Rivale (Vera, Matthias, Udo), Wegwahl (Vera, Lena), Epilog. Jede Figur nennt unter `tritt_auf_in`, wo sie gebraucht wird. |
| **K5 Privatleben** | Die drei Spuren haben Gesichter: **Familie** Greta und Lena, **Freund** Tarek, **Branche** Bruno, Ilka und Norbert. Wohnen: `wohnung_ueber_dem_hof` → `wohnung_seeweg`. Abendentscheidung: Hafenfest gegen zwei Kunden am Samstag. |
| **K6 Betrieb** | Betriebe mit Rolle und Zahlungsweise, Zweigbetrieb Seegrund mit der Leitplanke „nur kostendeckend", Lieferanten als Engpässe (Brauch drei Wochen, Grasnick langsam, Jandt sofort). |
| **K7/U1 Oberfläche** | Namen in `de` und `en`, erste Zeilen der Orte, Elfis Morgensatz als Wiedereinstiegskarte, Medien als Inseratekanäle. |
| **W2 Fahrzeugkatalog** | Regionale Nachfrage je Segment als Zielbild für die Modellverteilung der acht Marken. |

---

## 13. Was offen ist

Diese Punkte brauchen eine Entscheidung des Inhabers. Sie stehen auch in `daten/welt.json` unter `offene_fragen`.

### 13.1 Der Fluss „Dorne"
„Dorne" ist eine bekannte fiktive Region aus *Game of Thrones*. Kein realer Ort, keine Firma, keine Fahrzeugmarke — die geprüften Kategorien sind alle negativ. **Vorschlag: behalten.** Eine Umbenennung würde die Familie Dornegg, die Region Oberdorne, das Café Dorneblick und die Dornepromenade mitziehen. Ausführlich in `01a-Namenspruefung.md` §9.1.

### 13.2 Der Betriebsname „Bauhof Renk"
RENK (Augsburg) ist ein reales börsennotiertes Unternehmen für Getriebe und **Fahrzeugfederungssysteme** — benachbarte Branche. **Vorschlag:** die Figur Paula Renk behalten (ein Nachname ist keine Marke), das Schild am Bauhof beschreibend umbenennen und „Renk" nie als Marke oder Bauteilhersteller verwenden. Ausführlich in `01a-Namenspruefung.md` §9.2.

### 13.3 Das Figurenbudget
`kanon_lib.MINDESTMENGEN` erlaubt höchstens 18 Personen; mit diesem Kapitel sind es 18. Vier Inhaber von Lieferbetrieben (Reifenhaus Jandt, Teilehof Grasnick, Sattlerei Pahl, Versicherungsbüro Dechant) bleiben deshalb **absichtlich unbenannt** und stehen nur als Rolle in `welt.json`. **Vorschlag:** so lassen, bis K4 geschrieben ist. Erst dann zeigt sich, ob Lieferanten Dialoge brauchen; R4 §4 warnt ausdrücklich vor zu vielen Figuren bei zu wenig Schreibzeit. Wenn der Inhaber die Grenze auf 22 hebt, sind die vier Namen fertig und geprüft.

### 13.4 Reicht der Privatleben-Schalter bis in die Welt?
Soll „Privatleben: aus" auch Elfis Morgensatz und Gretas Küchentischszenen abschalten? **Vorschlag: nein.** Bei „aus" entfallen die Abendszenen, nicht die Welt. Elfis Satz bleibt, weil er Information trägt (Wiedereinstieg) und keine Pflicht erzeugt.

### 13.5 Sensible Themen
Enthalten sind Geldnot, Krankheit eines Angehörigen (Brunos Husten, Jonas' Mutter), Betrugsfolgen und das Scheitern des Betriebs. **Vorschlag:** alle vier enthalten, mit Inhaltshinweis und abwählbaren Strängen, ohne klinische Etiketten — der Standard aus R4 §6.7, Frage 5.

### 13.6 Was dieses Kapitel bewusst nicht entschieden hat
Preisamplituden der Saison (K1), die Wirkung eines Presseberichts in Zahlen (K6), die Länge der Hauptquest-Kapitel (K4), welche Erfolge an Figurenstufen hängen (K3), Dialogtexte (K4/K5) und die Vertonung (nicht vor dem Vertical Slice). Die Weltbibel liefert Namen, Menschen, Orte und Rhythmus — **und keine Zahl, die Balance festlegt.**

---

## 14. Prüfung

```
cd /home/user/MMO/Autohaus
python3 tools/validate_welt.py            # prüft daten/welt.json gegen den Kanon
python3 tools/test_validate_welt.py       # 67 Tests für den Prüfer selbst
```

**Letzter Lauf am 2026-11-27:** `validate_welt.py` meldet **0 Fehler**, 1 Warnung (sie betrifft eine fremde Vorschlagsdatei eines anderen Kapitels, nicht die Weltbibel); `test_validate_welt.py` läuft mit **67 Tests grün**. `tools/validate_daten.py` meldet für `welt.json` und `w1_weltbibel.json` ebenfalls **0 Fehler**.

Geprüft wird: gültiges UTF-8 und JSON, vollständiger Kopf, ID-Konventionen des Kanons und keine doppelten IDs, **jede Figuren-ID im Kanon** und jede Kanon-Person in der Weltbibel, **vollständiges Nachfrageprofil je Region** über alle zehn Segmente mit positiven Zahlen, **beidseitige Stimmigkeit jeder Beziehung** über die erlaubten Gegenstücke samt Selbstbezug und doppelten Paaren, **de und en** bei allen Pflichtfeldern und bei jedem Feldpaar auf `_de`/`_en`, dazu alle Querverweise auf Orte, Regionen, Straßen, Personen, Segmente, Ereignisse, Monate und Gebiete — und kein Widerspruch zum Kanon bei der Region eines Ortes.
