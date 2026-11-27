# R12 – Verhandlungs- und Verkaufssysteme in Spielen: was funktioniert und was nicht

**Stand:** 2026-11-27. **Anlass:** Vorgabe V9 des Inhabers – „Das Verkaufen muss realistischer gestaltet werden, auch das Verhandeln." Kein Schieberegler-Feilschen, kein Ja/Nein-Rätsel, sondern ein nachvollziehbares Verkaufsgespräch mit Einwänden, Argumenten samt Belegen, Zugeständnissen, Inzahlungnahme, Finanzierung, Abschluss und Nachbetreuung (INHABER-VORGABEN.md V9).
**Ziel dieser Datei:** das beste spielbare Verhandlungssystem für unser Autohaus finden und an vorhandenen Spielen belegen. Die Datei endet mit drei konkurrierenden Entwürfen, einer begründeten Empfehlung und einer Liste von Prüfkriterien.
**Status:** Zahlen und Zitate sind mit Quelle und Sicherheitsstufe genannt. Alle Entwürfe, Werte und Formeln sind **Vorschlag (Claude, autorisiert)** und jederzeit änderbar.

---

## 0. Methodik, Datenbasis und harte Grenzen

### 0.1 Was ich gemacht habe

| Schritt | Umfang |
|---|---|
| WebSearch-Anfragen | **28** (deutsch und englisch, 3 davon im Modus `extended`) |
| Eigene Steam-Primärabrufe (`store.steampowered.com/api/appdetails`) | 15 Spiele, Stammdaten, Preis, Beschreibung, Erfolgsanzahl |
| Eigene Steam-Primärabrufe (`api.steampowered.com/.../GetGlobalAchievementPercentagesForApp`) | **19 Spiele, 919 Erfolge** mit Quote |
| Steam-Store-Suche (`api/storesearch`) | 7 Suchbegriffe, zur Prüfung der Appids |
| Gelesene Vorrecherchen | R1 (3.5, 3.6, 3.9), R2 (9, 10, 14, 15, 16, 20.1), R4 (2.2, 2.3, 4), R6 (4.4, 8), R7 (1, 5, 8), R8, R9 (3, 5) |

### 0.2 Sicherheitsstufen

**A** – eigene Primärdaten (Steam-API, Steam-Store-Seite, Abruf 2026-11-27) oder Entwickleraussage auf eigener Seite · **B** – Fachpresse, bezahlte Rezension, begutachtete Forschung · **C** – Spielerforen, Nutzerrezensionen, Fan-Wikis, Ratgeber, Werbetexte Dritter.

### 0.3 Ehrliche Grenzen – bitte zuerst lesen

1. **Rezensionstexte sind weiterhin gesperrt.** `store.steampowered.com/appreviews/<id>` antwortet bei allen 13 geprüften Spielen mit **HTTP 302**, die Erfolgs- und Stammdaten-Endpunkte dagegen mit 200. Der Befund aus R6 (Abschnitt 0.3) gilt unverändert: **kein einziger Steam-Rezensionstext wurde ausgewertet.** Alles, was in dieser Datei „Spieler kritisieren" heißt, stammt aus Fachpresse, Foren oder Rezensionsaggregatoren – nicht aus einer Vollerhebung.
2. **Erfolgsnamen sind oft nur interne Kürzel.** Ich kenne die angezeigten Namen nur für die zehn „highlighted" Erfolge je Spiel; die Beschreibungen fehlen (dafür braucht es einen Steam-Schlüssel, R7 Abschnitt 9). Wo ich aus einem Namen auf eine Bedeutung schließe, steht **(abgeleitet)**.
3. **Erfolgsquoten haben Steams Nenner.** Nenner sind alle Besitzer mit Statistik, nicht alle Spieler – alle Quoten sind systematisch zu niedrig (R7 Abschnitt 3.1). Vergleiche zwischen Spielen sind nur in der Richtung, nicht in der Höhe belastbar.
4. **Neue und kleine Spiele sind verzerrt.** *Pawnbroker Simulator* (11.03.2026, 27 Erfolge) hat eine kleine, selbst ausgewählte Käuferschaft. Seine hohen Quoten sind ein Hinweis, kein Beweis.
5. **Eingabezahlen und Gesprächsdauern sind fast nirgends veröffentlicht.** Nur für *Potionomics* gibt es eine belegte Zeitangabe (PC Gamer: ein Zug dauert unter zehn Sekunden). Alle anderen Werte in Tabelle 1.20 sind als **Schätzung (Claude)** gekennzeichnet und aus Mechanikbeschreibungen abgeleitet.
6. **Für *Car For Sale Simulator* fand ich keine einzige Beschreibung der Verhandlungsmechanik** – weder in Presse noch in Ratgebern. Die Beschreibung in Abschnitt 1.8 stützt sich auf die Steam-Seite, die Erfolgsnamen und die Spielaufnahme des Inhabers (KONZEPT.md Abschnitt 2). Das ist eine echte Lücke, denn es ist unser Hauptvorbild.
7. **Sid Meier's Pirates** ließ sich nicht belegen: keine Quelle beschreibt ein Handelsgespräch. Was gefunden wurde, steht in 1.15 – es ist weniger, als die Aufgabe erwartet hat.

---

## 1. Tiefenanalyse: 21 Spiele mit Handels- oder Verhandlungssystem

### 1.1 Potionomics (2022, 24,99 €) – der Maßstab, an dem wir uns messen

**Was genau passiert.** Jeder Verkauf ist ein kurzes, rundenbasiertes Kartenspiel über den Preis eines Tranks. Der Spieler baut vorher ein **20-Karten-Deck** [8]. Zwei Zahlen stehen gegeneinander:

- **Geduld des Kunden** (unten am Bildschirm): bezahlt die meisten Karten. Dazu kostet *jeder Rundenwechsel* Geduld, und zwar **steigend** – erste Runde 1, zweite 2, dritte 3 [9]. Geht die Geduld auf null, platzt das Geschäft [8].
- **Stress der Spielfigur** (Sylvia): ein Prozentwert, der die Wahrscheinlichkeit bestimmt, unspielbare „Stresskarten" mit schädlichen Effekten zu ziehen. Bei 100 % platzt das Geschäft ebenfalls. Stress sinkt, indem man Zeit mit Figuren verbringt – und genau dadurch schaltet man neue Karten frei [10].
- **Abschlusskarten („Closer")** beenden die Verhandlung und geben **+5 %** auf den Preis plus ihren eigenen Effekt [8].
- Interesse („Interest") ist gedeckelt: ist es voll, endet die Verhandlung automatisch – eine harte Obergrenze für den Erlös [11].

**Was gelobt wird.** PC Gamer (87 %) nennt die Verhandlung „leicht, flott und trotzdem charmant" und hebt hervor, dass **ein Zug unter zehn Sekunden** dauert; das Spiel vermeide „die Mühsal prozentlastiger Kartenminispiele" [5][6]. Mehrere Tests loben die Spannung zwischen Kundengeduld und eigenem Stress als lohnend [1][14].

**Was kritisiert wird.**
- **Dominante Strategien, früh gefunden.** Nutzer: Brau- und Verhandlungsminispiel hätten „klare dominante Strategien, die fast sofort zur Routine werden" [13]. Zwei Spieleranleitungen beschreiben ein Deck, das „auf jeder Verhandlung das theoretische Maximum erreicht" und bei dem „der Kunde nie einen Zug bekommt" – mit einer Endloskarten-Schleife ab 20 Karten und einem vermuteten Fehler, der Geduld ins Negative und damit zurück ins Positive dreht [11][12]. Beides ist Spielerbehauptung (Stufe C), aber die Richtung ist eindeutig.
- **Ermüdung zur Mitte.** PC Gamer selbst: das Spiel werde „auf der Hälfte abgestanden und wiederholt" und sei zu lang [6]. RPGFan: „nach etwa zwanzig Stunden enden die Überraschungen und der Grind beginnt" [7].
- **Zeitdruck.** Siehe R4 Abschnitt 2.2: The Guardian nennt die Struktur „unnötig strafend"; der „Cozy"-Modus kam erst zwei Jahre später nach.

**Eigene Primärdaten (Stufe A, Abruf 2026-11-27).** 30 Erfolge, höchster 97,7 %, Median 24,1 %, seltenster 5,1 %. Interessant ist genau ein Erfolg: **`Haggle_StressGameOver` 14,0 %** – nur jeder siebte Besitzer hat überhaupt je eine Verhandlung durch Stress verloren.
**Deutung (Schätzung):** Das System ist **nachsichtig**. Scheitern ist selten, also ist der Einsatz niedrig. Das erklärt beide Rezensionslager gleichzeitig: in Stunde 1 angenehm leicht, in Stunde 20 ohne Spannung.

**Übertragbarkeit auf uns.** Die Zweiwertstruktur (Geduld des Gegenübers / eigene Belastung) ist das Beste, was das Genre hat, und sie passt zum Autohaus: Geduld = Kundengeduld, eigene Belastung = **Zugeständnisbudget**, das aus dem Rohertrag kommt (V8). **Nicht** übertragbar ist das Deck: es bringt Zufall in die Karte­nhand und erlaubt gelöste Decks. Unser Ersatz: die „Hand" sind die **Belege am Fahrzeug** – endlich, sichtbar, von vorheriger Arbeit verdient statt gezogen.

### 1.2 Recettear: An Item Shop's Tale (2010, 14,99 €) – das Urgestein

**Mechanik.** Der Kunde nennt oder zeigt eine Vorstellung; der Spieler nennt einen Preis; das Spiel gibt **Gesprächshinweise**, wie weit man noch nachgeben muss. Überteuert geht der Kunde; liegt man nahe dran, beginnt das eigentliche Feilschen [17]. Erfolgreiche Verkäufe steigern den **Händlerrang**, und jeder Rangaufstieg schaltet eine neue Mechanik oder einen Bonus frei [17].

**Lob.** Funktioniert gut, gilt in Spielerrückmeldungen als Höhepunkt des Spiels [17][18].
**Kritik.** „Feilschen ist keine Herausforderung mehr, sobald man weiß, was jeder Kundentyp hinnimmt"; komplexere Verkäufe seien „nur eine Variation desselben Feilschens" [17]. Hardcore Gaming 101 nennt die reinen Verkaufsphasen „etwas langweilig" (R4 Abschnitt 2.2).
**Keine Steam-Erfolge** (R3 Abschnitt 3.3) – das Genre-Urgestein braucht keine.

**Lehre.** Recettear beweist zwei Dinge: (a) **Rang als Freischalter** ist ein starker Antrieb über viele Gespräche hinweg; (b) ein reines Preisraten ist **nach dem Lernen der Archetypen gelöst**. Genau deshalb hat Potionomics' Entwickler diese Mechanik verworfen: sie habe sich „ziemlich wiederholt und einschränkend angefühlt, weil Potionomics kein Dungeon in der Kernschleife hat, das sie ausgleicht" [5] – eine Entwickleraussage, die wir uns unbedingt merken müssen, **denn wir haben auch kein Dungeon.**

### 1.3 Moonlighter (2018, 19,99 €) – Preisfindung über Kundenreaktion

**Mechanik.** Der Spieler legt einen Preis fest und liest die Mienen der Kunden – zu teuer, zu billig, richtig [20]. Es gibt kein Gespräch, nur ein Nachjustieren.
**Lob.** Game Informer: „der puzzleartige Vorgang, den Idealpunkt zu finden" [20]. PC Gamer: der befriedigendste Moment sei, „wenn ein Kunde nach mehreren Preissenkungen endlich gut reagiert und zur Kasse geht" [21].
**Kritik.** „Das Verkaufen der Beute wird zur mühsamen Pflicht, weil es keine nennenswerte Strafe für zu hohe oder zu niedrige Preise gibt" [22]. PC Gamer: „nachdem ich einen akzeptablen Satz gefunden hatte, hatte ich keinen Anreiz, ihn je zu ändern" [21]. Nutzerkritik: „man hat keine Ahnung, ob man etwas für 100 Gold auszeichnet, das 8 wert ist", und man könne die Preise nicht je Kunde anpassen [23].

**Eigene Primärdaten (A).** 67 Erfolge, Median 5,9 %. Die Preisfindung ist messbar: `SELL_ITEMS_PERFECT_TIMES` **50,4 %**, `SELL_ITEMS_CHEAP` 25,1 %, `SELL_ITEMS_EXPENSIVE` 21,6 %, `SELL_ITEMS_OVERPRICED` **14,5 %**.
**Deutung:** Der „richtige" Preis ist der häufigste Erfolg – die Spieler lernen also wirklich. Aber der Wert, der Fehler zählt, ist der seltenste: Fehler zu machen lohnt sich nicht und wird vermieden. Ohne Kosten für Fehler gibt es keine Spannung.

**Lehre für uns.** Rückmeldung **ohne Einsatz** erzeugt Routine. Unsere Fehlpreise müssen etwas kosten: zu hoch = Standzeit (25 €/Tag, R1 3.3), zu niedrig = Rohertrag weg (V8).

### 1.4 Winkeltje: The Little Shop (2022, 14,79 €) – der Schieberegler, den V9 verbietet

**Mechanik.** Ein Feilsch-Minispiel mit **Schiebebalken**. Kunden haben „Stimmungen, die Verhalten und/oder Preisspanne ändern" (Entwicklernotizen); ein Spieler beschreibt es als „mehrere Runden Feilschen, in denen man den Kunden so tief drückt, wie es geht, ohne ihn zu verlieren" [25].
**Kritik, und sie ist für uns die wichtigste im ganzen Dokument.** Spieler schreiben, sie hätten „nicht herausfinden können, wie die Feilsch-Mechanik funktioniert", und könnten nicht sagen, ob sie finanziell vorne oder hinten lägen; „nicht jeder mag die kleine stressige Rechnerei beim Feilschen"; mehrere ziehen es vor, Preise beim **Auslegen** festzulegen, statt jeden einzelnen Verkauf zu verhandeln [25].

**Eigene Primärdaten (A).** 24 Erfolge, **höchster nur 53,4 %** (`IRON_PRICE`), Median 9,3 %, seltenster 2,2 %.
**Vorbehalt (W5):** Ob `IRON_PRICE` der Einstiegserfolg ist, weiß ich nicht – der Name legt es nicht fest. Falls ja, wäre das die niedrigste Einstiegsquote aller hier gemessenen Handelsspiele (Vergleich: *Pawnbroker* 93,3 %, *Supermarket* 91,5 %, *Car For Sale* 82,4 %). Als Beweis taugt das nicht, als Warnung schon.

**Lehre.** Ein Regler erzeugt **Zahlen ohne Gründe**. Der Spieler sieht Bewegung, aber nicht Ursache. Genau das meint V9 mit „kein Schieberegler-Feilschen".

### 1.5 Dealer's Life (2018) und Dealer's Life 2 (2022, 4,49 €) – Pfandleiher, am nächsten an uns dran

**Mechanik.** Verfahrensgenerierte Kunden, jeder „mit eigener Persönlichkeit und eigenem Aussehen"; die Steam-Seite des ersten Teils sagt ausdrücklich, Kunden verhielten sich in Verhandlungen **nach psychologischen Merkmalen, die man am Aussehen erkennt** [26]. Der **wahre Wert eines Gegenstands wird nie gezeigt** – das Spiel arbeitet mit „wahrgenommenem Wert"; die Fertigkeit „Insight" verbessert die eigene Einschätzung *während* der Verhandlung [26]. Gegenstände können **gefälscht** sein; man kann das vermeiden oder ausnutzen [26]. Ein Tester beschreibt den Ablauf: Besuchsgrund lesen → Gegenstand → Persönlichkeit → Beschreibung → dann ein Angebot machen [27].
**Lob.** GameGrin 7,5/10, Feilschen gelobt [27]; Softpedia lobt die Mechanik, nennt das Spiel „solide, aber wiederholend" [28].
**Kritik.** Derselbe Tester: die KI sei „dumm genug, dass ich Kunden ständig betrügen konnte, ohne Gegenwehr"; Zufallsereignisse seien schlecht umgesetzt [27].

**Eigene Primärdaten (A), Dealer's Life 2: 51 Erfolge, Median 27,7 %** (Deutung aus den internen Namen abgeleitet): `CUSTOMERS_100` 65,0 % · `ITEMS_SOLD_100` 55,5 % · `AUCTION_BUY_10` **52,4 %** · `AUCTION_SELL_10` **47,9 %** · `ITEMS_SOLD_FAKE_10` **26,4 %** · `ITEMS_SOLD_STOLEN_10` 2,3 % · `ITEMS_SOLD_10000` 0,40 %.

**Zwei Befunde, die für uns zählen.**
1. **Auktionen werden hier wirklich benutzt** (52,4 % / 47,9 %) – im Autohandels-Vorbild dagegen nur von 20,8 %, und zehnmal einstellen schaffen 1,6 % (siehe 1.8). Der Unterschied ist nicht das Thema, sondern die Einbettung: bei Dealer's Life ist die Auktion ein **zweiter Kanal für dieselbe Entscheidung** (Wert schätzen), im Autospiel ein separates Untermenü.
2. **Jeder vierte verkauft bewusst Fälschungen** (26,4 %) – aber nur 2,3 % Hehlerware. Die Grauzone wird genutzt, wenn sie bequem und folgenlos ist, und gemieden, wenn sie wirklich riskant wirkt. Passt zu R6 Befund 7 (`fraud` 88,4 % bei 10,5 % Entdeckung).

### 1.6 Pawnbroker Simulator (11.03.2026, 8,99 €) – Feilschen als Hauptsache, und es funktioniert

**Mechanik.** Steam: „jedes Geschäft, jede Schätzung und jede Entscheidung"; Schwerpunkt auf Schätzen, Talenten, Pfandkrediten und Diebstahl [29]. Berichte nennen das Feilschen das Herzstück: „jeder Kunde hat eigene Persönlichkeit und eigenen Verhandlungsstil" [31][32].
**Lob.** Die „ehrliche Schwierigkeit" des Schätzsystems und die humorvolle, sprunghafte Kunden-KI [31]; ein Test: „nicht übermäßig komplex, aber eine schöne Note im Tagesgeschäft" [30]. Die Demo erreichte im Next Fest **91 % positiv** [31].
**Kritik.** Technik und Balance, nicht die Verhandlung: schlechte Optimierung, Stabilität; „grindig, aber unterhaltsam" [31].

**Eigene Primärdaten (A).** 27 Erfolge, **Median 47,5 %** (gepoolter Genre-Median 10,0 %, R7 3.1): `First Sale` **93,3 %** · `Bargain Hunter` 76,2 % · `Haggler` **65,0 %**.

**Das ist der stärkste einzelne Befund dieser Recherche.** Unser Vorbild *Car For Sale Simulator* bringt **82,4 %** zum ersten Verkauf (R6 4.4). Ein Spiel, dessen Kern **ausschließlich** das Verhandeln ist, bringt **93,3 %** dorthin – **10,9 Prozentpunkte mehr**. Verhandeln ist also keine Hürde vor dem Spiel, sondern kann das Spiel sein.
**Vorbehalt (W6):** kleine, neue, selbst ausgewählte Käuferschaft (laut Suchergebnis zum Abrufzeitpunkt nur rund 41 Steam-Rezensionen). Die **Richtung** ist belastbar, die **Höhe** nicht.

### 1.7 Haggle Battle (noch nicht erschienen) – die Konkurrenz baut genau das, was wir wollen

Steam-Seite (A): „Pfandleiher-Simulator mit rundenbasierten Duellen um Gegenstandsverhandlungen. Als Erbe eines Familienladens wird **jeder Kunde zu einem strategischen Verhandlungskampf**. Führe perfekte ‚Angriffe' aus, um Preise zu deinen Gunsten zu biegen" – die genannten „Angriffe" sind *Rabatte, überzeugende Vorträge und mehr*. Dazu ein **Gegenstands-Index** als Sammlung („jede erfolgreiche Verhandlung fügt ein Stück hinzu"), tägliche Miete und Insolvenzgefahr. Die Kurzbeschreibung nennt ausdrücklich: „**Lies deine Gegner**, bleib fair zu deiner Gemeinschaft, sonst verlierst du deinen Ruf, **setze deine Züge im richtigen Moment**" [33].

**Warum das hier steht.** Erstens ist es die Bestätigung, dass „Verhandeln als Hauptmechanik" gerade als eigenes Genre entsteht – wir sind nicht früh dran. Zweitens ist die Wortwahl eine Warnung: „Angriffe", „Duelle", „Kämpfe". Ein Kampfsystem mit Preis-Etikett ist **nicht** das, was V9 verlangt. Unser Unterschied muss sein: **Argumente mit Belegen** statt Angriffe mit Schaden.

### 1.8 Car For Sale Simulator (01.11.2024, 13,19 €) – unser Hauptvorbild, und die große Lücke

**Was belegt ist.** Steam (A): „Kaufe Gebrauchtwagen und Motorräder, **verhandle mit Verkäufern** und entdecke den wahren Wert jedes Fahrzeugs" [35]. Mehr sagt der Hersteller nicht. **Keine Presse- oder Ratgeberquelle beschreibt die Mechanik** (Grenze 0.3 Nr. 6).

**Eigene Primärdaten (A), 57 Erfolge, Median 41,1 %:**

| Erfolg | Quote | Verbleib bis zur letzten Stufe |
|---|---|---|
| `bargain_1` → `bargain_10` → `bargain_50` → `bargain_100` | 75,8 → 71,1 → 57,9 → **49,9 %** | **65,8 %** |
| `sellcar_1` → `sellcar_10` → `sellcar_50` → `sellcar_100` | 82,4 → 61,5 → 44,0 → **28,6 %** | **34,7 %** |
| `auction_1PutCar` → `auction_10PutCar` | 20,8 → **1,6 %** | **7,7 %** |
| `sellmetal_10` → `sellmetal_100` | 18,0 → 4,3 % | 23,9 % |

**Drei Folgerungen.**
1. **Verhandeln ist die haltbarste Tätigkeit des Spiels** (65,8 % Verbleib gegen 34,7 % beim Verkaufen selbst). Das bestätigt R7 Abschnitt 5 und R10 Abschnitt D: Spieler wiederholen Entscheidungen, nicht Pflichtarbeit.
2. **Mehr Leute verhandeln 100-mal (49,9 %), als 100 Autos verkaufen (28,6 %).** Eine Verhandlung ist also **nicht** deckungsgleich mit einem Verkauf – entweder zählt der Zähler auch Einkaufsverhandlungen, oder ein Auto braucht mehrere Versuche, oder beides. Welches, ist **nicht belegt** (W8).
3. **Die Auktion ist praktisch tot**: 1,6 % stellen zehn Autos ein. Bei *Dealer's Life 2* sind es 47,9 % für zehn Auktionsverkäufe. Eine Auktion ist kein Selbstläufer; sie muss in dieselbe Entscheidung eingebettet sein wie der Normalverkauf.

**Dazu die Spielaufnahme des Inhabers** (28 Marker in 17:46 min, KONZEPT.md 2): Stimmung kippt nach Minute 12, 7 von 10 „nervt"-Markern danach. Ursachen offen. Für die Verhandlung heißt das: **das System muss in Minute 12 eine neue Entscheidungsart liefern**, nicht die dritte Wiederholung derselben.

### 1.9 Car Dealer Simulator (2025, 19,62 €) und Car Dealership Simulator 1 / 2 – kein Maß, und die Leiter bricht sofort

**Car Dealer Simulator.** Steam (A): „Spüre Geschäfte auf, kaufe billig, baue um, verkaufe teuer" [36]. Ein Test lobt **„das Verhandeln mit Kunden" als herausragendes Merkmal, bei dem man „Menschen lesen und standhaft bleiben muss, ohne den Verkauf zu verlieren"** [37]; ein Ratgeber ergänzt, Feilschen habe eine **begrenzte Anzahl Versuche** [38]. Kritik: der Spätverlauf werde monoton und grindig, die Mechaniken seien schlicht [37].
**Eigene Primärdaten (A):** **212 Erfolge, Median 1,7 %** – der Warnfall aus R9 Abschnitt 1.5. `Sold` 92,1 %, `SleazySalesman` **77,3 %**, `LegendarySalesman` 66,6 %, `DealToCryFor` 4,3 %, `JackofAllTrades1/2/3` 0,1 / 0,1 / 0,0 %. *Deutung unsicher* (Namen ohne Beschreibung): falls `SleazySalesman` den schmierigen Weg zählt, gehen 77,3 % diesen Weg – dieselbe Schieflage wie R6 Befund 7.

**Car Dealership Simulator 1 und 2.** Über das Verhandeln sagen beide Steam-Seiten nichts (A). Primärdaten: Teil 1 12 Erfolge, Median 26,8 %; Teil 2 **`SellTenCars` 51,8 % → `SellOneHundredCars` 2,5 %, Verbleib 4,8 %**. Zehn Autos schafft die Hälfte, hundert jeder Vierzigste – eine Leiter von 10 auf 100 ist im Genre belegt tödlich (R7 Abschnitt 8.3).

### 1.11 Mount & Blade II: Bannerlord – Überzeugen mit Argumenten, aber als Würfel

**Anspruch des Entwicklers (A).** TaleWorlds beschreibt Überzeugen als „fortgeschritteneres Dialogsystem", mit dem man Nichtspielerfiguren zu etwas bewegt, und nennt es „einen der Hauptwege, auf denen Persönlichkeits- und Reputationssystem ins Spiel kommen" [39][40].
**Was Spieler erleben.** „Komplett ZUFÄLLIG" [41]; eine Mod-Beschreibung: das System sei „selbst bei hohen Charme-Werten extrem hart gegenüber dem Spieler" und dadurch frustrierend [42]; die angezeigten Prozentzahlen seien „von geringer Bedeutung" (Spielertheorie, unbelegt) [44]; PCInvasion nennt Diplomatie und Dialog „äußerst dürftig" [43].
**Eigene Primärdaten (A).** 50 Erfolge, höchster 54,7 %, Median 6,5 %. **Kein einziger Erfolg zum Überzeugen** – die Fertigkeit wird nicht gemessen.

**Lehre, und sie ist präzise.** Bannerlord macht formal alles richtig (Argumente, Persönlichkeit, Reputation, sichtbare Prozentzahl) und scheitert an einer Stelle: **am Ende entscheidet ein Würfel, und der Spieler erkennt den Zusammenhang zwischen seinem Argument und dem Ergebnis nicht.** Das ist der Unterschied zwischen „nachvollziehbar" und „zufällig" – und genau die Grenze, die V9 zieht.

### 1.12 Disco Elysium – sichtbare Gründe, und das Scheitern gehört dazu

**Mechanik (A, Entwicklerblog).** **Weiße Proben** sind wiederholbar, sobald die Fertigkeit steigt oder man neue Information findet; **rote Proben** nur ein einziges Mal, „hier und jetzt" [45]. Das Spiel nennt die Erfolgsaussicht vor der Probe; Doppel-1 und Doppel-6 entscheiden immer [47]. Vor allem: Der Bildschirm **listet alle Modifikatoren mit Grund auf** – jeder Punkt Erfolgsaussicht hat eine Herkunft (Fertigkeit, Kleidung, Wissen, Gedanke).
**Lob.** PC Gamer: Scheitern sei „die erfrischendste Änderung im Rollenspieldesign seit Jahren" [46]. Entwickler: es sei „lohnend, in manchen Dingen schlecht zu sein", weil interessante rote Fehlschläge entstehen [45].
**Kritik.** Wo eine Probe eine Quest sperrt, kippt es: „schlechtes Design, es gibt null Möglichkeiten weiterzukommen" [Steam-Forum, C].
**Eigene Primärdaten (A).** 45 Erfolge, höchster 32,6 %, Median 2,5 %; `ACH_PRICELESS` 0,7 %.

**Das ist die wichtigste Einzelübernahme für unser Spiel:** nicht der Würfel, sondern die **Modifikatorenliste mit Gründen**. Übertragen: „Käufer zahlt bis 17.400 € — lückenloses Serviceheft +600, frische HU +250, Unfall im Gutachten −900, zwei Vorbesitzer −150, Winterreifen fehlen −200." Der Spieler sieht, **warum**, und lernt daraus für den nächsten Einkauf.

### 1.13 Fallout New Vegas / Fallout 3 / Fallout 4 – sichtbare Schwelle gegen verborgenes Gefühl

**Was die Quellen sagen – und wo sie sich widersprechen (W2).** Fallout 3 zeigte eine Prozentzahl; New Vegas habe daraus „eine glatte Rechnung statt einer Prozentzahl" gemacht, also **feste Mindestschwellen statt Würfel** [52]. Das Serien-Wiki beschreibt dagegen Proben in der Form `[Speech 25%]` mit Erfolgsformel [48]. Beides konnte ich nicht auflösen; möglicherweise beschreibt das Wiki die älteren Teile.
**Fallout 4** verzichtete auf Zahlen zugunsten einer „instinktiveren Darstellung mit unterschiedlichem Ergebnis"; ein Beispiel: eine schwere Probe mit 10 % Aussicht, die dem Spieler **nicht** gezeigt wird [50]. Kritik: Sprachproben hätten sich „nie besonders interessant oder bedeutsam angefühlt" [49].
**Was der Regisseur von New Vegas sagt (B).** Josh Sawyer: „Es geht um Gefühle, aber man benutzt Zahlen, um zu diesem Gefühl zu kommen" [51].
**Gegenargument, das man kennen muss.** Mehrere Spieler verteidigen das Verbergen: sichtbare Prozentzahlen „verwandelten die Fertigkeit in eine Speichern-und-Laden-Angelegenheit" [52].

**Folgerung für uns.** Die Schwelle gehört sichtbar gemacht, der **Würfel** gehört weg. Dann gibt es nichts mehr zu laden – denn das Ergebnis ist keine Ziehung, sondern eine Rechnung. Das löst beide Lager gleichzeitig und ist zugleich die Leitplanke „deterministisch mit Seed".

### 1.14 Papers, Please (2013) – Prüfen und Entscheiden unter Zeitdruck

**Mechanik und Entwicklerabsicht (B).** Lucas Pope: Die Bürokratie war „bequem, weil Regeln sich Tag für Tag ändern lassen, um den Druck zu erhöhen oder die Geschichte zu lenken" [54]; die Tagesstruktur habe es leicht gemacht, „einen komplexen, spielorientierten Satz Regeln und Vorschriften auszufüllen" [53]. PC Gamer: Das Spiel halte Langeweile fern, indem es **allmählich Anreize einführt, Regeln zu verbiegen oder zu brechen** [55]. Die wirtschaftliche Klemme trägt den moralischen Druck: „Um die Familie zu ernähren, brauchst du Geld. Um Geld zu bekommen, musst du so viele Grenzgänger wie möglich abarbeiten" [PopMatters-Analyse, B].
**Eigene Primärdaten (A).** 13 Erfolge, höchster 57,4 %, Median 15,0 %. **Kein Erfolg für Prüfgenauigkeit** – auch hier wird Können nicht gemessen.

**Vier Bauteile, die wir direkt übernehmen können.**
1. **Ein Regelwerk, das sich jeden Tag um genau eine Zeile ändert** (bei uns: Marktbericht, neue Umweltzone, neue Gewährleistungsregel, Rückruf).
2. **Widersprüche zwischen Papieren als Kernaufgabe** – bei uns: Historie gegen Tachostand gegen Serviceheft (KONZEPT 6.1).
3. **Zeitdruck aus Geld, nicht aus einer Uhr.** Bei uns: Standkosten 25 €/Tag, nicht ein Countdown im Gespräch.
4. **Nichtwissen als Reiz.** Nicht Zufall, sondern verborgene Information, die man prüfen *kann* (vgl. 2.1).

### 1.15 Sid Meier's Pirates! und Port Royale 4 – Handelsgespräch: wenig belegt, viel Warnung

**Pirates!** Ich fand **keine Beschreibung eines Handelsgesprächs**. Das Fan-Wiki nennt nur: in jedem Hafen gibt es einen Händler; angezeigt werden die verfügbaren Waren, der Preis je Warentyp und **das Geld, das der Händler für Waren des Spielers ausgeben kann** [58]. Diese Obergrenze ist mechanisch interessant (ein Käufer hat ein Budget und kann nicht beliebig viel aufnehmen) – belegt ist sie nur über ein Fan-Wiki (C).
**Port Royale 4.** Kritik: die automatisierten Handelsrouten, die Kleinarbeit abnehmen sollen, „haben genau diese mühsame Kleinarbeit schon beim Anlegen der Route" [59]; „solides Handels- und Verwaltungsspiel, das mit der Zeit einfach wiederholend wird und am Ende ein Warten darauf ist, dass Zahlen langsam größer werden" [60]; die Oberfläche sei „einfach problematisch und unintuitiv" [59]. Gegenstimme: das Routensystem sei „sehr intuitiv" [60].

**Lehre.** Wer das Verhandeln automatisiert, ohne die **Entscheidung** zu behalten, bekommt Verwaltung statt Spiel. Automatisierung ist richtig für **Routine**, falsch für den **Kern** (siehe Abschnitt 4).

### 1.16 TCG Card Shop Simulator (2026, 20,49 €) – Preissetzen mit Werkzeugen

**Mechanik.** Kein Gespräch, sondern Preisauszeichnung. Ein Fan-Wiki nennt die Faktoren: **Seltenheit, Nachfrage, Markttrend, Ladenruf** – und: ein höherer Ruf erlaubt leicht höhere Preise, ohne Kunden zu verärgern [63]. Ein Test: das Spiel gebe „genug Werkzeuge, dass man nicht blind auszeichnet" [64].
**Lob.** Mehrere Tests nennen es süchtig machend; der Reiz liegt im Päckchen-Öffnen [62][64]. **Kritik.** Die Bewertung („grading") sei zu glückslastig [64].
**Eigene Primärdaten (A).** 50 Erfolge, Median 23,6 %. `ACH_SellCard1/2/3` 70,4 → 23,9 → **15,0 %**; `ACH_Profit1/2/3` 65,6 → 23,3 → 13,0 %; `ACH_CustomerPlay1/2/3` 81,5 → 35,4 → 12,1 %.
**Befund:** Selbst beim bestbewerteten Nachbarn des Genres (95,9 % Zustimmung, R6 Abschnitt 3) fällt jede Dreierleiter auf etwa ein Fünftel. **Dreistufige Leitern sind kein Fortschrittssystem.**

### 1.17 Supermarket Simulator – die Preiskurve, von Spielern vermessen

Es gibt keine Verhandlung, nur Preissetzung gegen einen Marktpreis; Kunden beschweren sich über „zu teuer". Spieler haben die Kurve selbst vermessen – und **widersprechen sich (W4)**: ein Aufschlag von 4 % kostete einen Verkauf; 8–10 % gelten als sicher; bei +15 % stiegen die Beschwerden (12 bei +10 %, 45 bei +15 %), der Rohertrag war aber bei den niedrigeren Aufschlägen am höchsten; ein Spieler berichtet, der Bruttoumsatz habe von Marktpreis bis **doppeltem** Marktpreis nur um ein paar hundert Dollar geschwankt [65]. Eine Mod modelliert es offen: Kaufwahrscheinlichkeit steigt entlang einer Kurve von 0 % bei Maximalpreis bis 100 % bei Marktpreis [66].
**Eigene Primärdaten (A).** 15 Erfolge; `50_CHECKOUTS` 91,5 % → `100_CHECKOUTS` 87,9 % = **96,1 % Verbleib** – der beste Wert des ganzen Feldes.
**Lehre.** Eine Preis-Nachfrage-Kurve muss **im Spiel sichtbar** sein, sonst vermessen sie die Spieler im Forum. Unsere Antwort: Preiselastizität als Kurve im Inserat anzeigen (R1 Abschnitt 5.5, Platzhalter k = 10).

### 1.18 Drei Randfälle: House Flipper, Big Ambitions, Dave the Diver

**House Flipper 1 / 2 – Verhandeln als Randnotiz.** Spielerkritik (C): „völlig kaputt", es gebe „keine Möglichkeit, ein Gegenangebot zu machen, die einzige Option ist Abbrechen"; einer nahm nach mehreren Ablehnungen einfach den Erstpreis; in Teil 2 trifft die Kritik die **fehlende Rückmeldung** („Renovieren ist langweilig ohne die Seitenleiste, die sagt, was die Leute wollen") [68]. Primärdaten (A): 96 Erfolge, Median 2,0 %, **`Negotiator` 1,7 %** (Bedingung laut Ratgeber: 50.000 € über dem Einkauf verhandeln [69]). **Lehre:** Verhandeln ohne Gegenangebot ist das Ja/Nein-Rätsel, das V9 verbietet – und 1,7 % ist, was es an Beteiligung erzeugt.

**Big Ambitions – starke Schleife, kein Gespräch.** Prima Games: „vollkommen durchschnittlich, nichts hebt es heraus **außer der ungeheuer fesselnden Spielschleife**"; Kritik an zähem Beginn, Tabellenverwaltung, „innerhalb von 30 Minuten alles gesehen" [70][71]. Primärdaten (A): **0 öffentliche Erfolge**, keine Kundenverhandlung. **Lehre:** Eine fesselnde Schleife braucht kein Gespräch – also darf unsere Verhandlung die Schleife nicht aufhalten, sondern muss **Teil** davon sein.

**Dave the Diver – Verkaufen als Menüarbeit.** Speisekarte setzen, Preise anheben, Personal zuweisen. Kritik: das Restaurant habe „überfrachtet, was Speisekarte, Rezeptforschung, eine Instagram-Nachbildung und Personalzuweisung betrifft" [73]; „ein flaches Tauch-Minispiel neben einem flachen Gastro-Minispiel" [72]; Game8 6/10, „künstlich verlängert" (R4 Abschnitt 2.3). Primärdaten (A): 56 Erfolge, Median 34,0 % – und **kein einziger** Erfolg zu Verkauf, Preis, Kunde oder Handel. Verkaufen ist hier keine gemessene Tätigkeit.

### 1.19 Double Dealers (13.10.2026, 7,79 €) – Auktion mit verborgener Wahrheit

Steam (A): 3–6 Spieler; jede Runde ist einer **Verkäufer und kennt allein die ganze Wahrheit** über das Angebot. Er sieht den echten Marktwert und **zwei verborgene Klauseln**, die Käufer nicht. In Echtzeit wird verhandelt, gedrängt, geblufft und überboten; läuft der Zeitgeber ab, wird verkauft und die Wahrheit aufgedeckt. Die Klauseln können nützlich oder schädlich sein [34]. Steam-Bewertung laut Suchtreffer „Mostly Positive (75 % von 81)" (C, nicht selbst verifiziert).
**Lehre.** Die saubere Bauform für „mehrere Interessenten": **asymmetrische Information plus Aufdeckung am Ende**. Für unseren Einzelspieler-Fall heißt das: mehrere Interessenten mit verschiedenen verborgenen Zahlungsbereitschaften, und die Wahrheit kommt **nach** dem Zuschlag heraus (Abschnitt 5).

### 1.20 Vergleichstabelle: Eingaben, Dauer, Zehnter-Mal-Test

Eingabezahl und Dauer sind, wo nicht anders gekennzeichnet, **Schätzung (Claude)** aus der Mechanikbeschreibung. Nur die Potionomics-Zeit ist belegt [5].
„Spaß beim zehnten Mal?" ist mein Urteil aus Kritik plus Erfolgsquoten, nicht eine Messung.

| Spiel | Verhandlungsform | Eingaben je Verhandlung | Dauer | Beim zehnten Mal noch Spaß? |
|---|---|---|---|---|
| Potionomics | Kartenduell, Geduld gegen Stress | 5–10 Klicks | 20–60 s (Zug < 10 s, belegt) | **Ja**, bis zum gelösten Deck; dann nein [11][13] |
| Recettear | Preisvorschlag mit Gesprächshinweisen | 2–5 | 10–25 s | Teilweise – gelöst, sobald Archetypen bekannt [17] |
| Moonlighter | Preis setzen, Miene lesen, anpassen | 1–3 je Ware, viele Waren | 5–15 s | **Nein** – ohne Strafe reizlos [21][22] |
| Winkeltje | **Schieberegler**, mehrere Runden | 3–8 | 15–40 s | **Nein** – Wirkung unlesbar [25] |
| Dealer's Life 2 | Angebot, Gegenangebot, Persönlichkeit lesen | 3–6 | 15–40 s | Ja, solange die KI nicht durchschaut ist [27] |
| Pawnbroker Simulator | Schätzen, dann feilschen je Kunde | 3–6 | 20–45 s | **Ja** – Median 47,5 %, Haggler 65,0 % (A) |
| Haggle Battle | rundenbasierte „Angriffe" | unbekannt | unbekannt | offen (unveröffentlicht) |
| Car For Sale Simulator | nicht belegt; Erfolge zeigen mehrere Versuche | 2–5 (geschätzt) | 10–30 s | **Ja**, relativ: 65,8 % Verbleib (A) |
| Car Dealer Simulator | Feilschen mit begrenzten Versuchen [38] | 2–4 | 10–25 s | Ja am Anfang, Spätverlauf monoton [37] |
| Car Dealership Sim 2 | nicht belegt | – | – | Nein: 10 → 100 Autos = 4,8 % Verbleib (A) |
| Bannerlord | Argumente wählen, Würfel entscheidet | 2–4 | 20–40 s | **Nein** – Wirkung nicht erkennbar [41][42] |
| Disco Elysium | Probe mit sichtbaren Modifikatoren | 1 (plus Vorbereitung) | 5–10 s | **Ja** – Fehlschlag erzählt weiter [46] |
| Fallout 3/NV | Sprachprobe mit Schwelle | 1 | 3–5 s | Ja, wenn Schwelle statt Würfel [52] |
| Papers, Please | Papiere prüfen, Widerspruch finden | 5–15 | 30–90 s | **Ja** – Regeln wachsen täglich [54][55] |
| Pirates! / Port Royale 4 | Warenkauf an Preistabelle, Händlerbudget [58] | 2–4 | 10–20 s | Nein – „Warten, bis Zahlen größer werden" [60] |
| TCG Card Shop Sim | Preis auszeichnen, 4 sichtbare Faktoren [63] | 1–2 je Ware | 5–10 s | Ja, trägt aber über das Päckchen-Öffnen [62] |
| Supermarket Sim | Preis gegen Marktpreis | 1 je Ware | 3–8 s | Ja – 96,1 % Verbleib, aber Kurve unsichtbar (A) |
| House Flipper | Angebot annehmen oder abbrechen | 1 | 3–5 s | **Nein** – `Negotiator` 1,7 % (A) |
| Big Ambitions | keine Verhandlung | 0 | – | – |
| Dave the Diver | Preis im Menü | 1 je Gericht | 3–5 s | Nein – 0 von 56 Erfolgen zum Verkauf (A) |
| Double Dealers | Echtzeit-Auktion mit Bluff | viele, Mehrspieler | 60–120 s | Ja, aber nur gegen Menschen [34] |

**Das Muster über alle 21 Fälle:** Verhandlungen, die beim zehnten Mal noch tragen, haben **verborgene Information, die man durch Arbeit aufdecken kann**, und **sichtbare Gründe für das Ergebnis**. Verhandlungen, die abfallen, haben entweder nichts zu entdecken (Moonlighter, House Flipper) oder keine erkennbare Ursache-Wirkung (Winkeltje, Bannerlord).

---

## 2. Die Bauteile guter Verhandlung

### 2.1 Verborgene Information, schrittweise aufgedeckt – und Lesbarkeit der Gegenseite

Die Kernzahl – was der Kunde höchstens zahlt – muss verborgen sein, aber **erschließbar**. *Dealer's Life* nennt das „wahrgenommener Wert" und zeigt den echten Wert nie; die Fertigkeit „Insight" verbessert die eigene Einschätzung während des Gesprächs [26]. Ein Fachbeitrag zu Informationsasymmetrie trennt drei Fragen, die wir beantworten müssen: **wer** hält die Information, **wann** wird sie offengelegt, und **können die Beteiligten Fragen stellen**, die etwas offenlegen oder täuschen [84].
**Für uns:** Vier Aufdeckstufen, jede mit Preis und Zeit, wie beim Einkauf (KONZEPT 6.2): Blick (frei) → Frage (kostet Geduld) → Probefahrt (kostet Zeit) → Gutachten (kostet Geld). Jede Stufe verengt die Spanne, keine liefert die Zahl.

„Tells" sind Fälle, in denen jemand verborgene Information **versehentlich durch eine Gewohnheit** verrät – und damit ein gestaltbarer Kanal, nicht nur eine Spielerfähigkeit [84]. *Dealer's Life* macht Merkmale am **Aussehen** erkennbar [26]; *Winkeltje* arbeitet mit Stimmungen, die Verhalten und Preisspanne ändern [25]; *Haggle Battle* bewirbt „Lies deine Gegner" als erstes Merkmal [33].
**Für uns, und das ist der Kern von V9:** Ein Tell darf nie „Zufallshinweis" sein, sondern muss aus dem Fahrzeug oder der Person **folgen**. Beispiel: Wer zuerst nach der Rate fragt, hat ein Budgetproblem, nicht ein Preisproblem – also hilft Laufzeit, nicht Nachlass (R2 Abschnitt 10). Das ist ein Tell mit Ursache, und er ist lernbar.

### 2.2 Entscheidungen mit Zielkonflikt

Ohne Zielkonflikt wird jede Verhandlung zur Rechenaufgabe. Der Konflikt muss aus unserer Wirtschaft kommen, nicht erfunden sein – und V8 liefert ihn frei Haus: **Nachlass frisst Rohertrag, Standzeit frisst ihn auch.** 56 Tage × 25 €/Tag = 1.400 € gegen 2.700 € Rohertrag bei 15 % (INHABER-VORGABEN.md, Musterrechnung). Daraus folgt der Satz, der das Spiel trägt: **Schneller verkaufen schlägt teurer verkaufen** – aber nur, bis der Nachlass den Rohertrag auffrisst. Diesen Punkt muss der Spieler selbst finden.
Zweiter Konflikt, ebenfalls aus den Daten: *Zugeständnis gegen Preisnachlass.* Winterreifen kosten uns den Einkaufspreis, dem Kunden sind sie den Einzelhandelspreis wert. Ein Euro Nachlass ist ein Euro weg. Das macht Zugeständnisse mechanisch überlegen – genau wie es R2 Abschnitt 20.1 fordert („Verhandlungsknöpfe neben dem Preis").

### 2.3 Risiko und Abbruch

Ein Gespräch, das nicht scheitern kann, hat keinen Einsatz – siehe Potionomics: nur **14,0 %** haben je durch Stress verloren (A). Umgekehrt darf Scheitern nicht Verlust sein: Disco Elysium beweist, dass ein Fehlschlag **weitererzählen** kann [45][46].
**Für uns:** Ein geplatztes Gespräch ist kein verlorenes Auto, sondern **ein Tag mehr Standzeit, eine schlechtere Ausgangslage beim Wiederkommen und ein Eintrag in der Kundenhistorie**. Der Kunde kommt in 2–5 Tagen wieder, mit Erinnerung. Das ist Risiko ohne Spielstandverlust (R5: Aufhören darf nie Verlust bedeuten).

### 2.4 Wiederholbarkeit ohne Ermüdung

Hier sitzt die Hauptgefahr. Potionomics ermüdet, weil das Deck nach einigen Stunden gelöst ist [11][13]; Recettear, weil die Archetypen bekannt sind [17]. Papers, Please ermüdet nicht, weil **jeden Tag eine Regel dazukommt** [54] und weil Anreize zum Regelbrechen allmählich eingeführt werden [55].
**Für uns, drei Mittel:**
1. **Neue Einwandart statt neuer Zahl.** Der Einwandkatalog ist endlich und handgeschrieben (R4 Abschnitt 2.2: kein Zielgenerator), öffnet sich aber in Stufen: Kapitel 1 drei Einwände, Kapitel 3 sieben, Kapitel 5 zwölf.
2. **Neue Abschlussart.** Barkauf → Inzahlungnahme → Finanzierung → Flottengeschäft. Jede bringt eine neue Zahl ins Gespräch.
3. **Delegieren.** Ab Kapitel 3 übernimmt ein angestellter Verkäufer Routinegespräche nach den **gleichen Regeln** (KONZEPT 6.6: keine Sonderrechte für die KI), mit sichtbar schlechterem Ergebnis als der geübte Spieler.

### 2.5 Tempo und Eingabeaufwand

Die einzige belegte Zahl des Feldes ist PC Gamers Lob, ein Zug dauere **unter zehn Sekunden** [5]. Dem gegenüber steht das Urteil über das Vorbild-Genre: zu viele Pop-ups, Zeitraffer, Hektik (R2 Abschnitt 20.1; Spielaufnahme).
**Zielwerte (Vorschlag):** Routinegespräch **≤ 4 Eingaben und ≤ 45 Sekunden**; schwieriges Gespräch (mehrere Einwände, Inzahlungnahme, Finanzierung) **≤ 9 Eingaben und ≤ 120 Sekunden**; Schnellverkauf **1 Eingabe**. Bei 6–10 Verkäufen je Spieltag von 8–12 Minuten (R10 Abschnitt Q) darf die Verhandlung höchstens die Hälfte des Tages kosten.

### 2.6 Fortschritt und Meisterschaft: wie wird der Spieler **nachweislich** besser?

Das ist der Teil, in dem **kein** gemessenes Spiel etwas anzubieten hat: In keinem der 19 erfolgsgemessenen Spiele gibt es einen Erfolg für Verhandlungsqualität, Schätzgenauigkeit oder Fehlervermeidung (eigene Stichwortprüfung über 919 Erfolge). Bannerlord misst Überzeugen nicht, Papers, Please misst Prüfgenauigkeit nicht, Potionomics misst nur das Scheitern.

Die Forschung sagt, woran das liegt und was hilft:
- Fertigkeit wächst aus Übung **mit sofortiger, genauer Rückmeldung auf Teilfertigkeiten**, nicht aus Wiederholung an sich [87].
- Eine Längsschnittstudie an über 40.000 Chess.com-Spielern fand, dass über 90 % der Zeit in Partien fließen, **bewusst übende Tätigkeit** aber einen **3,61-fachen Lernvorteil** je Zeiteinheit hatte [86].
- Spiellogdaten machen Verbesserung messbar: eine Auswertung von StarCraft-2-Wiederholungen zeigte, dass in ruhigen Lagen eingeübte Gewohnheiten später unter Druck getragen werden [85].
- Warnung: „Das Design klassischer ‚Casual'-Spiele kann den Grundsätzen des Fertigkeitserwerbs durch bewusstes Üben widersprechen" [87]. Genau diese Falle steht uns offen.

**Übertragung (Vorschlag), drei Bauteile:**
1. **Trefferquote der eigenen Schätzung** über die letzten 20 Gespräche, als Verlauf, nie überschrieben (R9 Rang 1 und M20). Vor jedem Gespräch schätzt der Spieler die Zahlungsbereitschaft; danach zeigt das Spiel die Abweichung in Prozent.
2. **Abweichungsanzeige mit Begründungsliste** nach jedem Abschluss, im Stil von Disco Elysiums Modifikatoren – nicht „gut gemacht", sondern „du hast 380 € über deiner Untergrenze abgeschlossen, 220 € davon kamen aus dem Serviceheft, 160 € aus der frischen HU; 300 € hast du liegengelassen, weil du die Winterreifen nicht angeboten hast."
3. **Übungsmodus ohne Geldfolgen** (die „bewusste Übung" aus [86]): ein Gesprächsarchiv, in dem alte Gespräche mit festem Seed wiederholbar sind, mit Zielwert „schlage dein eigenes Ergebnis". Keine Belohnung, keine Erfolge, kein Geld – nur die eigene Bestleistung.

---

## 3. Häufige Fehler und die bekannten Gegenmittel

| Fehler | Belegt an | Warum er schadet | Gegenmittel |
|---|---|---|---|
| **Schieberegler-Feilschen** | Winkeltje: „konnte nicht herausfinden, wie die Mechanik funktioniert" [25]; höchster Erfolg 53,4 % (A) | Der Spieler sieht Zahlen, aber keine Gründe; Lernen unmöglich | Jede Preisbewegung braucht einen **benannten Grund** (Einwand, Beleg, Zugeständnis). Kein freier Regler. |
| **Zufall statt Können** | Bannerlord: „komplett ZUFÄLLIG" [41], „extrem hart selbst bei hohem Charme" [42] | Argument und Ergebnis sind nicht verknüpft; Üben bringt nichts | **Deterministische Schwelle** statt Würfel (Fallout-NV-Modell [52]); Seed nur für die Zusammensetzung des Kunden, nie für den Ausgang des Arguments |
| **Dieselben drei Knöpfe** | Potionomics' dominantes Deck [11][12]; Recettear „Variation desselben Feilschens" [17] | Nach wenigen Stunden gelöst | Endlicher, **handgeschriebener** Einwandkatalog, stufenweise geöffnet; keine zwei Einwände mit derselben Antwort |
| **Zu lange Dialoge** | Dave the Diver „künstlich verlängert" (R4 2.3); Port Royale „Warten, bis Zahlen größer werden" [60] | Bricht das Tempo der Tagesschleife | Harte Deckel: ≤ 4 Eingaben im Routinefall, ≤ 9 im schweren Fall; jeder Text ≤ 2 Zeilen |
| **Belohnung fürs Spam-Klicken** | Potionomics: Endlosschleife, „der Kunde bekommt nie einen Zug" [11] | Optimale Strategie ist mechanisch, nicht gedanklich | Jede Eingabe kostet **Geduld**, und Geduldkosten steigen je Runde (Potionomics' eigene gute Idee [9]); Interesse gedeckelt |
| **„Laden, bis es passt"** | Fallout: sichtbare Prozentzahlen „verwandelten die Fertigkeit in eine Speichern-und-Laden-Angelegenheit" [52]; Disco Elysium: Spieler laden bei Fehlschlag [78] | Zerstört jeden Einsatz | Kein Würfel im Ausgang ⇒ Laden ändert nichts. Zusätzlich: Angebot und Zahlungsbereitschaft des Kunden sind **beim Betreten des Hofs** festgelegt und bleiben über Laden hinweg gleich (Seed) |
| **Verhandeln ohne Gegenangebot** | House Flipper: „keine Möglichkeit für ein Gegenangebot, einzige Option Abbrechen" [68]; `Negotiator` 1,7 % (A) | Ja/Nein-Rätsel – von V9 ausdrücklich verboten | Immer mindestens drei Antwortwege: Beleg, Zugeständnis, Preis |
| **Rückmeldung ohne Einsatz** | Moonlighter: „keine nennenswerte Strafe für falsche Preise" [22]; „kein Anreiz, den Satz zu ändern" [21] | Lernen ohne Grund | Fehlpreis kostet messbar: Standkosten je Tag, Rohertrag je Nachlass |
| **Kurve nur im Forum** | Supermarket Simulator: Spieler vermessen Preisschwellen selbst, mit widersprüchlichen Ergebnissen [65]; eine Mod liefert die Kurve nach [66] | Wissen bleibt außerhalb des Spiels | Preis-Anfragen-Kurve **im Inserat anzeigen** |
| **Grauzone als bequemster Weg** | Dealer's Life 2: `ITEMS_SOLD_FAKE_10` 26,4 % (A); Car Dealer Sim `SleazySalesman` 77,3 % (A, Deutung unsicher); R6 Befund 7 | Unehrlichkeit wird Standard | Entdeckungsrate steigt mit Häufigkeit und Höhe; Zielverhältnis 3:1 (Synthese Abschnitt 5) |
| **Leitern von 10 auf 100** | Car Dealership Sim 2: 51,8 % → 2,5 % (A); CFSS `sellcar` 82,4 % → 28,6 % (A) | 95 von 100 sehen das Ende nie | Höchstens Verdopplung je Stufe, höchstens drei Stufen (R7 8.3) |

---

## 4. Barrierefreiheit und Tempo: Überspringen und Automatisieren

**Was die Richtlinien sagen.** Die *Game Accessibility Guidelines* fordern: „Herausforderungen, die außerhalb der Kernmechanik liegen, optional machen – über eine kontextbezogene Überspring-Möglichkeit, über Einstellungen oder als Teil der Schwierigkeitswahl" [74]. Das Muster „Bypass" von accessible.games greift, wenn ein Spieler einen Teil selbst nach Anpassungen nicht bewältigen kann; Beispiel: *Marvel's Spider-Man* erlaubt es, Rätsel zu überspringen, auch handlungspflichtige, und Reaktionssequenzen automatisch zu lösen [75]. In *Life is Strange: True Colors* gibt das Überspringen sogar das **bessere** Ergebnis – „ein Minispiel wird automatisch gewonnen" [75]. Eine Speedrun-Gemeinschaft bewertete eine Auto-Minispiel-Einstellung als zulässig, weil sie nur Schwierigkeit senkt, ohne Wettbewerbsvorteil [75]. Entwickler lösen es oft so: überspringbar **nach dem ersten Mal**, oder Auto-Auflösung nach mehreren Fehlversuchen [75].

**Wann Überspringen gut ist – und wann es das Spiel zerstört.** *Port Royale 4* ist die Warnung: Automatisierung, die die **Entscheidung** mitnimmt, hinterlässt Verwaltung [59][60]. Umgekehrt: *Winkeltje*-Spieler wünschen sich ausdrücklich, Preise beim Auslegen zu setzen statt jeden Verkauf zu verhandeln [25] – also Automatisierung für den Routinefall.

**Vorschlag für uns, drei Stufen, jederzeit in den Einstellungen umschaltbar:**

| Stufe | Was passiert | Ergebnis | Für wen |
|---|---|---|---|
| **Schnellverkauf** (1 Eingabe) | Das Spiel nimmt das aktuelle Kundenangebot an, sofern es über der Untergrenze liegt | Ergebnis = Untergrenze + 25 % der Spanne; **nie** besser als ein geführtes Gespräch | Routine, Zeitnot, Barrierefreiheit |
| **Kurzgespräch** (2–4 Eingaben) | Nur die Hauptsorge des Kunden wird verhandelt, Nebeneinwände entfallen | Untergrenze + 55 % der Spanne | Standardfall |
| **Vollgespräch** (4–9 Eingaben) | Alle Einwände, Inzahlungnahme, Finanzierung, Zusatzprodukte | bis Untergrenze + 100 % der Spanne | Wichtige Autos, Meisterschaftswertung |

Drei Regeln dazu: **(a)** Der Schnellverkauf ist nie die beste Wahl, aber immer eine ehrliche – er zeigt vorher an, was er kostet („Schnellverkauf: 16.900 € · geführtes Gespräch: bis 17.600 € möglich"). **(b)** Erfolge und die Meisterschaftsleiste laufen in allen drei Stufen, aber die Schätzwertung nur, wenn der Spieler vorher geschätzt hat. **(c)** Delegieren an einen angestellten Verkäufer ist die vierte Stufe und arbeitet nach demselben Regelwerk, nur mit dessen Werten (KONZEPT 6.6).

---

## 5. Mehrere Interessenten gleichzeitig: Bieterwettbewerb und Auktionen

**Was das Genre zeigt.** Im Autohandels-Vorbild ist die Auktion abgewählt: `auction_1PutCar` 20,8 %, `auction_10PutCar` **1,6 %** (A) – und *Car Dealership Simulator 2* baute sein Auktionssystem 2026 erst nachträglich ein (R6 Abschnitt 8). Beim Pfandleiher dagegen nutzen sie 47,9 % bis 52,4 % (A, Dealer's Life 2). Der Unterschied liegt in der Einbettung, nicht im Thema.

**Was das Auktionsdesign lehrt.** Ein Entwerferbericht: eine Auktion belebte eine Handlung, die kaum gewählt wurde; Gleichstände gewinnt der Punktärmste (leichter Aufholeffekt). Warnung desselben Textes: **Geld geht meist vor den Arbeitern aus, deshalb sind Gebote schwer zu bewerten** – mit Arbeitern zu bieten (wie *Caylus*) ist sauberer [81]. In einer echten Auktion hat man **viel** Information: wie viele Mitbieter auf welcher Stufe dabei sind und wo sie aussteigen [82] – das ist der eigentliche Reiz, nicht das Geld. Ein Formatkatalog unterscheidet gleichzeitiges und rundenweises Bieten samt Gleichstandsrunden [80]. Bei eBay fallen viele Gebote in den letzten Sekunden [83] – echter Zeitdruck, aber mit unserer Leitplanke „keine Hektik-Pflicht" schlecht vereinbar. *Double Dealers* zeigt die stärkste Bauform: **einer kennt die Wahrheit, die anderen nicht, und sie kommt am Ende heraus** [34].

**Vorschlag für unseren Einzelspieler-Fall: „Mehrfachinteresse" statt Auktion.**
Wenn ein inseriertes Auto in einem Tag mehr als eine Anfrage bekommt (abhängig von Preis und Nachfrage, R1 Abschnitt 5.5), bekommt der Spieler nicht eine Auktion, sondern **eine Wahl**:

```
Drei Anfragen zum Kombi (Inserat 17.400 €) – du kannst heute mit ZWEI sprechen.
  Frau Behrend      Pendlerin    will ihn bis Freitag   fragt zuerst nach der Rate
  Herr Kotzur       Schnäppchen  schon zweimal da       bringt Vergleichsangebot mit
  Fuhrpark Dahlmann Flotte       will drei gleiche      zahlt erst in 30 Tagen
  [Behrend]   [Kotzur]   [Dahlmann]   [Alle auf morgen verschieben]
```

Die Knappheit ist **Zeit, nicht Geld**: zwei Gespräche je Tagesphase. Daraus entstehen die Entscheidungen, die eine Auktion sonst erzeugt – ohne Würfel, ohne Hektik, ohne Glücksspielgefühl. Wer alle auf morgen verschiebt, zahlt einen Tag Standkosten und riskiert, dass einer wegbleibt (deterministisch: Behrend braucht ihn bis Freitag, also wartet sie nicht).
**Die echte Auktion** bleibt da, wo sie hingehört: beim **Einkauf** (Händlerauktion, Blindgebot, Sofortkauf, Rückläufer – R2 Abschnitt 11). Das Blindgebot ist dort ausdrücklich als faire Spannung ohne Glücksspiel benannt: es zählt die eigene Bewertung, nicht ein Würfel.

---

## 6. Widersprüche in den Quellen, ausdrücklich benannt

| Nr | Widerspruch | Beide Seiten | Umgang |
|---|---|---|---|
| **W1** | Potionomics' Verhandlung: gut oder dünn? | PC Gamer 87 %, „leicht, flott, charmant" [5][6] · Nutzer: „dominante Strategien, fast sofort Routine" [13] · RPGFan: „nach 20 h Grind" [7] · PC Gamer selbst: „auf der Hälfte abgestanden" [6] | Beides stimmt, zu verschiedenen Zeitpunkten. Für uns: **die Stunde 20 ist der Prüfstein**, nicht die Stunde 1 |
| **W2** | Zeigt Fallout New Vegas Prozentzahlen? | Serien-Wiki: `[Speech 25%]` mit Erfolgsformel [48] · Foren: „glatte Rechnung, keine Prozentzahl", „feste Mindestschwellen" [52] | **Ungeklärt.** Unsere Entscheidung hängt nicht davon ab: wir nehmen die Schwelle, nicht den Würfel |
| **W3** | Bannerlord: Überzeugen oder Glücksspiel? | Entwickler: Persönlichkeit und Reputation kommen hier ins Spiel [39][40] · Spieler: „komplett ZUFÄLLIG" [41], Prozentzahlen „von geringer Bedeutung" [44] | Kann beides stimmen: sichtbare Prozentzahl **plus** Würfel fühlt sich zufällig an. Genau das vermeiden |
| **W4** | Supermarket Simulators Preistoleranz | +4 % kostete einen Verkauf · 8–10 % „sicher" · +15 % mit Beschwerden, aber hoher Gewinn · Umsatz von Marktpreis bis doppeltem fast gleich [65] | Aus Forenangaben **nicht auflösbar**; zeigt nur, dass eine unsichtbare Kurve Verwirrung erzeugt |
| **W5** | Winkeltjes höchster Erfolg 53,4 % | Falls `IRON_PRICE` der Einstiegserfolg ist, ist das die schlechteste Einstiegsquote des Feldes; der Name belegt das nicht (A, Deutung offen) | Als **Warnung** verwendet, nicht als Beweis |
| **W6** | Pawnbroker 93,3 % gegen CFSS 82,4 % erster Verkauf | Beides eigene Primärdaten (A) · aber Pawnbroker ist 9 Monate alt mit kleiner, selbst ausgewählter Käuferschaft | **Richtung** übernehmen, **Höhe** nicht. Zielwert bleibt ≥ 92 % aus der Synthese |
| **W7** | Moonlighters Preisfindung: Puzzle oder Pflicht? | Game Informer „puzzleartig" [20], PC Gamer „befriedigendster Moment" [21] · Nutzer „mühsame Pflicht ohne Strafe" [22], „kein Anreiz, den Satz zu ändern" [21] | Auflösung: **beides, je nachdem ob Fehler etwas kosten.** Unsere Fehler kosten |
| **W8** | Warum liegt `bargain_100` (49,9 %) über `sellcar_100` (28,6 %)? | Entweder zählt der Zähler Einkaufsverhandlungen mit, oder ein Auto braucht mehrere Versuche, oder beides (A, abgeleitet) | **Nicht belegt.** Für uns ohnehin richtig: Verhandeln gehört auf **beide** Seiten |
| **W9** | Überspringen: hilfreich oder Entwertung? | Richtlinien fordern Bypass [74][75] · Life-is-Strange-Beispiel gibt beim Überspringen das **bessere** Ergebnis [75] · Port Royale zeigt, dass Automatisierung die Entscheidung mitnimmt [59][60] | Unsere Regel: Überspringen ist immer möglich, aber **nie besser** als das Gespräch, und sagt vorher, was es kostet |

---

## 7. Drei konkurrierende Entwürfe

Allen drei gemeinsam (aus Abschnitt 2 und 3 abgeleitet, daher nicht je Entwurf wiederholt): deterministisch über Seed · keine Prozentwürfel im Ausgang · Zahlungsbereitschaft und Einwände stehen fest, bevor der Kunde den Hof betritt · jede Preisbewegung hat einen benannten Grund · jederzeit pausierbar und abbrechbar · Schnellverkauf immer verfügbar.

### 7.1 Entwurf A – „Einwandhand" (Kartenbauform, Potionomics-Erbe)

**Ablauf.** Der Spieler hat eine Hand von 5 Karten aus einem Stapel, der sich aus **Belegen am Auto** und **gelernten Techniken** zusammensetzt (nicht aus Zufall: der Stapel ist der Fahrzeugordner). Der Kunde hat Geduld; Rundenwechsel kostet steigend Geduld. Karten erhöhen Vertrauen oder entkräften Einwände; eine Abschlusskarte beendet das Gespräch.

**Bildschirm (Textskizze).**
```
Kombi Nordvik 2.0, 2019, 78.400 km · Schild 17.400 € · Herr Kotzur, Schnäppchen, 2. Besuch
Geduld ████████░░ 8   Vertrauen ███░░░░░░░ 3   Zugeständnisbudget 620 €
Offene Einwände:  [zu teuer]  [Reifen abgefahren]
Hand: (1) Serviceheft lückenlos   1 Geduld   gegen [zu teuer]
      (2) Vergleichspreise zeigen 2 Geduld   gegen [zu teuer]
      (3) Winterreifen dazu −320 € 1 Geduld  gegen [Reifen]
      (4) Nachlass 300 €    −300 € 0 Geduld  Vertrauen +4
      (5) ABSCHLUSS: Vertrag
```
**Eingaben:** 4–7. **Dauer:** 40–80 s.
**Vorteile:** bewährte Spannungskurve (Potionomics); Belege als Hand macht Vorarbeit sichtbar wertvoll; leicht zu balancieren.
**Nachteile:** Die Kartenform ist **Spielsprache, nicht Autohaussprache** – sie riecht nach Duell und arbeitet V9 entgegen; Handgröße lädt zum gelösten Deck ein (Potionomics' belegter Fehler [11][12]); „5 Karten aus einem Stapel" braucht eine Ziehregel und damit doch wieder Zufall oder eine künstliche Sortierung.
**Aufwand:** **M** (Kartendaten, Stapellogik, Balance über ca. 40 Karten).

### 7.2 Entwurf B – „Der Verhandlungsbogen" (Einwandliste mit Belegen)

**Ablauf.** Fünf Schritte, alle sichtbar und jederzeit pausiert: **Bedarf** (3 Fragen, zeigen Typ und Tells) → **Präsentation** (Belege vorlegen) → **Einwände** (2–4 aus dem Katalog, als Liste, jeder mit drei Antwortwegen: Beleg / Zugeständnis / Preis) → **Abschlussblatt** (Barkauf, Inzahlungnahme, Finanzierung) → **Nachbetreuung** (Eintrag in die Kundenhistorie, Garantiefenster läuft an). Nach jedem Schritt steht eine **Begründungsliste** im Disco-Elysium-Stil: jeder Euro Zahlungsbereitschaft hat eine Herkunft.

**Bildschirm (Textskizze).**
```
┌─ VERHANDLUNGSBOGEN ─ Kombi Nordvik 2.0 · Schild 17.400 € ──────────────────────────────┐
│ Frau Behrend · Pendlerin · Budget unklar · fragte zuerst nach der Rate   ⚑ Tell        │
│                                                                                        │
│ Deine Schätzung: 17.000 €        Geduld ███████░░░ 7      Zugeständnisbudget 620 €     │
│                                                                                        │
│ EINWÄNDE                                   ANTWORTEN                                   │
│ 1. „Die Rate wäre mir zu hoch."            › Finanzierung: 48 statt 36 Monate          │
│                                            › Anzahlung senken                          │
│                                            › Preis −400 €                              │
│ 2. „Zwei Vorbesitzer in vier Jahren?"      › Historie vorlegen  (Beleg vorhanden ✓)    │
│                                            › Gutachten zeigen   (kostet 120 €)         │
│ 3. „Die HU läuft im Februar ab."           › Frische HU dazu   (−150 €)                │
│                                                                                        │
│ WARUM SIE ZAHLT, WAS SIE ZAHLT:  Serviceheft +600 · ein Halter weniger als erwartet    │
│   +150 · Unfall im Gutachten −900 · Winterreifen fehlen −200                           │
│                                                                                        │
│ [Antworten]   [Abschlussblatt]   [Auf morgen verschieben]   [Schnellverkauf 16.900 €]  │
└────────────────────────────────────────────────────────────────────────────────────────┘
```
**Eingaben:** 4–9. **Dauer:** 50–110 s (Routinefall mit einem Einwand: 3 Eingaben, 30 s).
**Vorteile:** spricht **Autohaussprache** und entspricht V9 Wort für Wort; die Begründungsliste ist das belegt wirksamste Einzelelement des ganzen Feldes [45][46] und liefert gleichzeitig die Meisterschaftsmessung (2.6); Einwände sind handgeschrieben und damit erweiterbar, ohne Balance zu brechen; skaliert sauber von einem auf vier Einwände und damit über Kapitel hinweg.
**Nachteile:** Textlastig – braucht gutes Schreiben und strikte Zeilendeckel, sonst droht Dave-the-Diver-Überfrachtung [73]; drei Antwortwege je Einwand sind viel Inhalt (bei 12 Einwänden rund 36 Antworten plus Varianten je Kundentyp); die Spannung entsteht aus Rechnen, nicht aus Tempo – wer Hektik sucht, findet sie hier nicht.
**Aufwand:** **M bis L** (Datenmodell klein, Textmenge groß: Schätzung 4.000–7.000 Wörter je Sprache für den vollen Katalog).

### 7.3 Entwurf C – „Das Vier-Felder-Blatt" (das echte Werkzeug der Branche, ehrlich gewendet)

**Grundlage.** Händler arbeiten real mit einem Blatt aus vier Zahlen: **Inzahlungnahme, Fahrzeugpreis, Anzahlung, Monatsrate** [90]. Die Kritik daran ist dokumentiert: die Zahlen werden während des Gesprächs hin- und hergeschoben, und das Blatt wird so gefaltet, dass der Kunde nur Anzahlung und Rate sieht [90][91]. Gegenmittel der Verbraucherseite: Finanzierung vorher klären, jede Zahl einzeln verhandeln, auf den Endpreis schauen [90][91][92].

**Ablauf.** Der Spieler sitzt **auf der Händlerseite** des Blattes. Vier Felder, jedes mit einer Zahl; wer an einem zieht, verschiebt die anderen. Kunden haben je nach Typ ein **Leitfeld**: der Pendler schaut auf die Rate, der Schnäppchenjäger auf den Preis, die Familie auf die Inzahlungnahme. Einwände hängen an Feldern, nicht am Gespräch. Die Entscheidung des Spiels: **falten oder offen hinlegen.** Falten (nur Rate zeigen) bringt heute mehr Geld und kostet Reputation und Reklamationsrisiko – ein Grauzonenweg mit Folge, genau wie in Abschnitt 3 gefordert.

**Bildschirm (Textskizze).**
```
┌─ ABSCHLUSSBLATT ─ Kombi Nordvik 2.0 ───────────────────────────────────────────────────┐
│                                                                                        │
│    INZAHLUNGNAHME            FAHRZEUGPREIS          Rohertrag jetzt   2.310 €          │
│    Golfkombi, 11 J.          17.400 €               Untergrenze      15.090 €          │
│    sie erwartet  3.000 €     Nachlass  −400 €       Diff.besteuerung   −369 €          │
│    du bietest    2.100 €                            Standkosten bisher −900 €          │
│                                                                                        │
│    ANZAHLUNG                 MONATSRATE                                                │
│    2.000 €                   48 Monate · 268 €      Provision Bank    +380 €           │
│                                                                                        │
│    Frau Behrend schaut auf: ► MONATSRATE  (ihr Ziel: unter 280 €)                      │
│                                                                                        │
│    [Blatt offen hinlegen]   [Blatt falten – nur Rate zeigen]   ⚠ Ruf −3, Rückgabe +8 % │
└────────────────────────────────────────────────────────────────────────────────────────┘
```
**Eingaben:** 3–6 (je Feld eine Anpassung plus Abschluss). **Dauer:** 40–70 s.
**Vorteile:** das ehrlichste Stück Branchenrealität im ganzen Entwurfsfeld, und zugleich die **Lehrmaschine für V8** – der Spieler sieht Rohertrag, Differenzbesteuerung und Standkosten in derselben Ansicht, in der er verhandelt; Inzahlungnahme und Finanzierung sind nicht Zusatzknöpfe, sondern konstruktiv eingebaut (R2 Abschnitt 9 und 10); „falten" liefert eine Grauzone, die ihren Preis hat.
**Nachteile:** vier verkoppelte Zahlen sind **anspruchsvoll** – ohne gute Erklärung ist es Winkeltjes „stressige Rechnerei" mit mehr Feldern; es ist ein **Abschluss**-Werkzeug, kein Gesprächssystem: Einwände, Argumente und Belege haben hier keinen natürlichen Platz, und damit fehlt die Hälfte von V9; die Branchenkritik („Abzocke") könnte in Rezensionen gegen uns gewendet werden, wenn die Anzeige nicht ausdrücklich ehrlich bleibt.
**Aufwand:** **L** (Kopplungslogik der vier Felder, Finanzierungsrechnung, Inzahlungnahme-Bewertung, Erklärungsschicht).

---

## 8. Empfehlung

**Entwurf B als Kern, erweitert um das Abschlussblatt aus Entwurf C als letzten Schritt. Entwurf A wird nicht gebaut.**

Begründung, in der Reihenfolge der Belegstärke:

1. **B ist die einzige Form, die V9 vollständig abdeckt.** Einwände, Argumente mit Belegen, Zugeständnisse statt Preisnachlass, Inzahlungnahme, Finanzierung, Abschluss, Nachbetreuung – das sind sieben Anforderungen, und B hat für jede einen Schritt. A hat vier, C hat drei.
2. **Die Begründungsliste ist das belegt stärkste Einzelelement des Feldes.** Disco Elysiums sichtbare Modifikatoren sind der einzige Mechanismus in 21 untersuchten Spielen, den Presse als Designfortschritt feiert [46], und gleichzeitig die Voraussetzung dafür, dass Übung zu Können wird [87]. Sie löst außerdem drei Fehler auf einmal: Schieberegler ohne Gründe, Zufall statt Können, Rückmeldung ohne Einsatz.
3. **A ist belegt anfällig.** Die Kartenform ist in ihrem eigenen Vorbild gelöst worden („der Kunde bekommt nie einen Zug" [11]), und Nutzer nennen dominante Strategien, die „fast sofort zur Routine" werden [13]. Dazu: *Haggle Battle* baut genau diese Form gerade mit Kampfvokabular [33] – ein Markt, in dem wir der zweite wären, mit der Form, die V9 ablehnt.
4. **C allein wäre ein halbes System**, als Abschluss von B dagegen genau richtig: Der Zielkonflikt aus Abschnitt 2.2 (Nachlass gegen Standzeit, Zugeständnis gegen Preis) braucht eine Ansicht, in der Rohertrag, Steuer und Standkosten gleichzeitig sichtbar sind. Das ist Vorgabe V8, Regel 3 („zwei Zahlen in der Oberfläche"), und C erfüllt sie.
5. **Das Tempo trägt.** Routinefall 3 Eingaben in 30 Sekunden, schwerer Fall 9 Eingaben in 110 Sekunden, Schnellverkauf 1 Eingabe. Bei 6–10 Verkäufen je Spieltag bleibt die Verhandlung unter der Hälfte der Tagesphase.
6. **Das Risiko ist bekannt und beherrschbar:** B ist textlastig. Gegenmaßnahme: harter Deckel von zwei Zeilen je Einwand und zwei Zeilen je Antwort, Katalog zuerst mit **drei** Einwänden im Prototyp, Erweiterung erst nach dem Markerverfahren des Inhabers am spielbaren Kern (M2).

**Was ausdrücklich nicht gebaut wird:** ein Schieberegler für den Preis · ein Würfel im Gesprächsausgang · eine Kartenhand mit Ziehzufall · eine Verhandlung ohne Gegenangebot · eine Zählleiter über 25 Gesprächen hinaus · eine Echtzeituhr im Gespräch.

---

## 9. Prüfkriterien: woran wir später messen, ob unser System gut ist

Zu messen ab M1 in der Bot-Simulation, ab M2 im Markerverfahren des Inhabers, ab M5 in der Demo.

| Nr | Kriterium | Zielwert | Wie gemessen | Vergleichswert aus der Recherche |
|---|---|---|---|---|
| P1 | Spieler erreichen den ersten geführten Verkauf | **≥ 92 %** | Erfolgsquote | CFSS 82,4 %, Pawnbroker 93,3 % (A) |
| P2 | Verbleib vom ersten bis zum zehnten Gespräch | **≥ 90 %** | Erfolgsleiter, zwei Stufen | CFSS `bargain` 65,8 %, `sellcar` 34,7 % (A) |
| P3 | Eingaben im Routinegespräch | **≤ 4** | Protokoll im Regelkern | Potionomics 5–10 (geschätzt) |
| P4 | Dauer im Routinegespräch | **≤ 45 s** | Protokoll | Potionomics Zug < 10 s [5] |
| P5 | Anteil Gespräche, in denen mindestens ein **Zugeständnis** statt Preisnachlass gewählt wird | **≥ 50 %** | Protokoll | kein Vergleichswert – neue Kennzahl |
| P6 | Anteil Gespräche, die **scheitern** | **8–15 %** | Protokoll | Potionomics: nur 14,0 % der Spieler **je** gescheitert (A) |
| P7 | Trefferquote der Spielerschätzung, Stunde 1 gegen Stunde 10 | **Verbesserung ≥ 30 %** relativ | Schätzverlauf im Spiel | kein Spiel im Feld misst das (A, 919 Erfolge geprüft) |
| P8 | Zweites Gespräch mit demselben Kunden fühlt sich anders an | Einwandüberschneidung **≤ 50 %** | Katalogprüfung | Recettear: „Variation desselben Feilschens" [17] |
| P9 | „Laden, bis es passt" bringt nichts | **0 €** Erwartungswert durch Neuladen | Replay-Test mit festem Seed | Fallout-Kritik [52] |
| P10 | Keine dominante Strategie | Bestes Bot-Vorgehen liegt **≤ 15 %** über dem zweitbesten | Bot-Simulation über 1.000 Gespräche | Potionomics: Deck erreicht „theoretisches Maximum" [11] |
| P11 | Schnellverkauf ist nie besser als das Gespräch | Abstand **≥ 10 %** der Spanne | Bot-Simulation | Life is Strange: Überspringen gibt das bessere Ergebnis [75] |
| P12 | Unehrlicher Weg lohnt über 20 Spielstunden nicht mehr als der ehrliche | Verhältnis Entdeckung **3:1** | Bot-Simulation | CFSS `fraud` 88,4 % bei 10,5 % Entdeckung (R6 4.4); Dealer's Life 2 `FAKE_10` 26,4 % (A) |
| P13 | Mehrfachinteresse wird genutzt | **≥ 40 %** wählen zehnmal zwischen Interessenten | Erfolgsquote | CFSS `auction_10PutCar` 1,6 %; Dealer's Life 2 `AUCTION_SELL_10` 47,9 % (A) |
| P14 | Reine Mengenschwellen in Verhandlungs-Erfolgen | **0 %** | Erfolgskatalog | Vorbild 82–89 % (R7 Abschnitt 1) |
| P15 | Markerverfahren am Verhandlungssystem | **kein** „nervt"-Marker im Gespräch nach Minute 12 | Aufnahme des Inhabers an M2 | Spielaufnahme: 7 von 10 „nervt" nach Minute 12 |

---

## 10. Folgerungen für das Spiel

### 10.1 Zustände des Verhandlungssystems

Alles verdeckt Markierte wird beim Betreten des Hofs aus dem Seed festgelegt und ändert sich durch Neuladen **nicht**.

| Feld | Typ / Bereich | sichtbar? | Herkunft |
|---|---|---|---|
| `schildpreis` | € | ja | Spielerentscheidung |
| `untergrenze` | € = Einkauf + Aufbereitung + bisherige Standkosten + Gewährleistungsrücklage + Mindestrohertrag | ja | V8-Musterrechnung |
| `zahlungsbereitschaft` | € | **nein**, nur als Spanne nach Aufdeckung | Modell + Markt + Belege + Kundentyp |
| `kunde.typ` | Schnäppchen / Familie / Pendler / Enthusiast / Flotte / Händler / Rückgabe-Trickser | ja (nach Bedarfsfragen) | KONZEPT 6.4 |
| `kunde.leitfeld` | Preis / Rate / Inzahlungnahme / Zeitpunkt | ja (als Tell) | R2 Abschnitt 10, [90] |
| `kunde.geduld` | 0–12, vier Anzeigestufen über Körpersprache und Text | ja | Potionomics-Vorbild [8][9] |
| `kunde.vertrauen` | 0–10 | ja | eigene Gestaltung |
| `kunde.wissen` | 0–3 (erkennt Mängel ab 2, Historienlücken ab 3) | ja (nach Bedarfsfragen) | KONZEPT 6.4 |
| `kunde.einwaende[]` | 1–4 aus Katalog (10.2) | ja | — |
| `zugestaendnisbudget` | € ≈ 25 % des Rohertrags | ja | V8 |
| `belege[]` | Historie · Serviceheft · HU · Gutachten · Vergleichspreise · Reifensatz · Vorbesitzerzahl | ja | KONZEPT 6.1, R2 Abschnitt 7 und 8 |
| `abschlussart` | Barkauf / Inzahlungnahme / Finanzierung / Flotte | ja | R2 Abschnitt 9 und 10 |
| `gespraech.schritt` | Bedarf → Präsentation → Einwände → Abschlussblatt → Nachbetreuung | ja | R2 Abschnitt 14 |

### 10.2 Einwandkatalog für den Prototyp (Platzhalter, handgeschrieben, erweiterbar)

Kapitel 1 öffnet die Nummern 1–3, Kapitel 3 die 4–8, Kapitel 5 die 9–12. Jede Zeile hat drei Antwortwege, keine zwei Einwände haben dieselbe beste Antwort.

| Nr | Einwand (Kundenwort) | Beleg-Antwort | Zugeständnis-Antwort | Preis-Antwort |
|---|---|---|---|---|
| 1 | „Dafür ist der mir zu teuer." | Vergleichspreise aus dem Marktbericht | — | Nachlass |
| 2 | „Die Reifen sind doch runter." | Restprofil messen | Winterreifensatz −320 € | Nachlass |
| 3 | „Die HU läuft im Februar ab." | HU-Bericht vorlegen | frische HU −150 € | Nachlass |
| 4 | „Zwei Vorbesitzer in vier Jahren – warum?" | Historie vorlegen | — | Nachlass (wirkt schwach) |
| 5 | „War der mal im Unfall?" | Gutachten / Lackmessung −120 € | Garantie 12 Monate −220 € | Nachlass (wirkt schwach) |
| 6 | „Der Kilometerstand ist hoch." | Serviceheft lückenlos | Service neu −280 € | Nachlass |
| 7 | „Beim Händler nebenan kostet der 800 € weniger." | Ausstattungsvergleich | Überführung und Zulassung −180 € | Nachlass |
| 8 | „Und wenn gleich was kaputtgeht?" | Reklamationsquote des Hauses | Garantie 12 Monate −220 € | — |
| 9 | „Nehmen Sie meinen alten in Zahlung?" | Bewertung offenlegen | Inzahlungnahme (Abschlag 15–35 %, unter 4.000 € bis 50 %) | — |
| 10 | „Die Rate wäre mir zu hoch." | Gesamtkostenvergleich | Laufzeit 36 → 48 Monate; Schlussrate | Anzahlung senken |
| 11 | „Ich muss das mit meiner Frau besprechen." | — | Reservierung 48 h, kostenlos | — |
| 12 | „Ich überlege es mir noch." | — | Nachfassen am Folgetag anbieten | — |

### 10.3 Werte: warum Zugeständnisse besser sind als Nachlass

Platzhalter, in JSON konfigurierbar, gegen die Zielgrößen aus V8 zu kalibrieren.

| Mittel | Kosten für uns | Wirkung auf `zahlungsbereitschaft` | Wirkung auf `vertrauen` | Wirkungsgrad |
|---|---|---|---|---|
| Preisnachlass 100 € | **100 €** | — (senkt nur den Preis) | +1 | **1,0** (Bezugswert) |
| Winterreifensatz | 320 € | +520 € | +3 | **1,6** |
| Frische HU | 150 € | +260 € | +2 | **1,7** |
| Garantie 12 Monate | 220 € | +400 € (Verkaufspreis 300 €, R1 3.5) | +3 | **1,8** |
| Service neu | 280 € | +420 € | +2 | 1,5 |
| Überführung und Zulassung | 180 € | +250 € | +1 | 1,4 |
| Tankfüllung | 90 € | +90 € | +2 | 1,0 (reine Geste) |
| Finanzierung vermitteln | 0 € | +0 €, senkt aber die Rate | +2 | — (**plus 200–600 € Provision**, R2 Abschnitt 10) |

Daraus der Lehrsatz, den der Spieler selbst finden soll: **Ein Euro Nachlass ist ein Euro weg. Ein Euro Zugeständnis ist 1,4 bis 1,8 Euro wert.** Darum steht der Nachlassknopf nicht in der Mitte, sondern am Rand.

### 10.4 Drei Beispieldialoge

**(a) Routinefall, drei Eingaben, etwa 30 Sekunden**
> **Frau Behrend:** „Der Kombi sieht gut aus. Die Rate wäre mir allerdings zu hoch."
> → *[Laufzeit 36 → 48 Monate]*
> **Frau Behrend:** „268 statt 341 – das geht. Und die Reifen?"
> → *[Winterreifensatz dazu, −320 €]*
> **Frau Behrend:** „Dann machen wir das."
> → *[Abschlussblatt: 17.400 € · Finanzierung 48 Monate · Winterreifen]*
> **Abrechnung:** Rohertrag 2.310 € · Differenzbesteuerung −369 € · Standkosten bisher −900 € · Reifen −320 € · Bankprovision +380 € ⇒ **Deckungsbeitrag 1.101 €**
> **Begründungsliste:** *Serviceheft +600 · frische HU +250 · ein Halter weniger als erwartet +150 · Zugeständnis Reifen +520 · Nachlass 0 €.* Du hast 0 € Nachlass gegeben und 520 € Zahlungsbereitschaft gekauft.

**(b) Schwerer Fall mit Inzahlungnahme, sieben Eingaben, etwa 100 Sekunden**
> **Herr Kotzur** (2. Besuch, Schnäppchenjäger): „Beim Händler in Lohbrügge kostet der gleiche 800 € weniger."
> → *[Ausstattungsvergleich zeigen]*
> **Kotzur:** „Hm. Der hat kein Navi, stimmt. Trotzdem: zwei Vorbesitzer in vier Jahren, da wird mir unwohl."
> → *[Historie vorlegen]* — Historie zeigt: erster Halter Leasing 3 Jahre, zweiter Halter 11 Monate, keine Lücke.
> **Kotzur:** „Gut. Nehmen Sie meinen Golf in Zahlung? Der ist 3.000 wert."
> → *[Bewertung offenlegen: 2.100 €, weil 11 Jahre, HU in 2 Monaten, Standzeiterwartung 70 Tage]*
> **Kotzur:** „2.100 ist eine Frechheit."
> → *[Zugeständnis: HU für seinen Golf übernehmen, −150 €, Angebot bleibt 2.100 €]*
> **Kotzur:** „Dann 2.100 und Sie machen die HU. Aber beim Preis müssen Sie mir entgegenkommen."
> → *[Nachlass 300 €]* → *[Abschluss]*
> **Begründungsliste:** *Vergleich entkräftet +400 · Historie +350 · Inzahlungnahme-Zugeständnis +180 · Nachlass −300.* Liegengelassen: **Garantie nicht angeboten (+400 € möglich).**

**(c) Geplatztes Gespräch, drei Eingaben – und was danach passiert**
> **Fuhrpark Dahlmann:** „Wir brauchen drei gleiche Kombis bis Monatsende. Was geht beim Preis?"
> → *[Nachlass 900 €]*
> **Dahlmann:** „Und Zahlung in 30 Tagen."
> → *[Ablehnen: nur Vorkasse]*
> **Dahlmann:** „Dann wird das nichts. Schade." *(Geduld 0)*
> **Folgen, sichtbar:** Kundenhistorie: „Dahlmann, Flotte, abgebrochen an Zahlungsziel, Tag 31." · Die drei Kombis bleiben stehen: **3 × 25 € = 75 € je weiterer Tag.** · Dahlmann kommt in 4 Tagen wieder, mit demselben Wunsch und **einem Punkt weniger Vertrauen**. · Freigeschaltet: Kapitel-3-Entscheidung „Zahlungsziel für Firmenkunden" – mit Liquiditätsrisiko (R2 Abschnitt 19: Pleitegrund ist Liquidität, nicht Umsatz).

### 10.5 Was davon in welches Kapitel gehört

| Ziel | Inhalt |
|---|---|
| **K2 (Verkauf und Verhandlung)** | Entwurf B samt Abschlussblatt, Einwandkatalog 10.2, Werte 10.3, Zustände 10.1, Beispieldialoge 10.4 |
| **K1 (Wirtschaft)** | Wirkungsgrad-Tabelle 10.3 als Begründung für V8; Standkosten als Gesprächsdruck |
| **K3 (Fortschritt)** | Schätzverlauf, Begründungsliste, Übungsmodus, Händlerrang als Freischalter (Recettear-Modell [17]) |
| **Prototyp M1** | Nur Schritte „Einwände" und „Abschlussblatt", drei Einwände, zwei Kundentypen, Schnellverkauf. Alles andere später. |
| **Offene Entscheidung für den Inhaber** | (1) Soll „Blatt falten" (Entwurf C, Grauzone) überhaupt gebaut werden? *Standard: ja, mit Ruf- und Rückgaberisiko.* (2) Soll der Übungsmodus Erfolge geben? *Standard: nein, nur Bestleistungen.* |

---

## 11. Quellentabelle

Abrufdatum aller eigenen Abrufe: **2026-11-27**. „o. D." = kein Datum auf der Seite erkennbar.

| Nr | Titel / URL | Datum | Stufe | Was sie belegt |
|---|---|---|---|---|
| 1 | Eigener Abruf `store.steampowered.com/api/appdetails` (15 Spiele) | 2026-11-27 | A | Stammdaten, Preise, Erscheinungsdaten, Beschreibungen, Erfolgsanzahl |
| 2 | Eigener Abruf `api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2` (19 Spiele, 919 Erfolge) | 2026-11-27 | A | alle Erfolgsquoten in dieser Datei |
| 3 | Eigener Abruf `store.steampowered.com/appreviews/<id>` – **HTTP 302 bei 13 von 13 Spielen** | 2026-11-27 | A | Rezensionstexte weiterhin gesperrt (bestätigt R6 Abschnitt 0.3) |
| 4 | Eigener Abruf `store.steampowered.com/api/storesearch` (7 Begriffe) | 2026-11-27 | A | Prüfung aller verwendeten Appids |
| 5 | pcgamer.com, „I wish every shop sim made ruthless capitalism this relaxing" | o. D. | B | Potionomics: Zug < 10 s; Entwicklerzitat zum verworfenen Recettear-Modell |
| 6 | pcgamer.com/potionomics-review | o. D. | B | 87 %; „leicht, flott"; „auf der Hälfte abgestanden" |
| 7 | rpgfan.com/review/potionomics | o. D. | B | „nach etwa 20 Stunden beginnt der Grind" |
| 8, 9, 10 | neoseeker.com „Potionomics – Selling Potions & Haggling"; gamepur.com „How haggling works in Potionomics"; sirusgaming.com „Potionomics Haggling and How it Works" | o. D. | C | 20-Karten-Deck; Geduldkosten je Rundenwechsel +1; Abschlusskarte +5 %; Stress als Prozentwert mit Stresskarten, Niederlage bei 100 % |
| 11, 12 | gameplay.tips und kosgames.com, „Potionomics – Roflstomp Haggling Deck" | o. D. | C | dominantes Deck, „theoretisches Maximum", „der Kunde bekommt nie einen Zug", Endlosschleife ab 20 Karten, vermuteter Geduld-Fehler, Interesse gedeckelt |
| 13, 15 | grouvee.com Nutzerrezensionen; metacritic.com/game/potionomics | o. D. | C | „dominante Strategien, fast sofort Routine"; aggregiert „stale and repetitive really quickly" |
| 14 | nintendoworldreport.com, Potionomics Masterwork Review | 2024 | B | Lob der Spannung Geduld gegen Stress |
| 16, 17 | rpgsite.net, „Recettear: An Item Shop's Tale Review" (zwei URLs derselben Rezension) | o. D. | B | Feilschen mit Gesprächshinweisen; Händlerrang schaltet Mechaniken frei; „keine Herausforderung mehr, sobald Archetypen bekannt"; „Variation desselben Feilschens" |
| 18, 19 | hardcoregaming101.net „Recettear"; gamedeveloper.com „Saving the world through profit: Recettear analysis" | o. D. | B | reine Verkaufsphasen „etwas langweilig"; Mechanikanalyse des Urtyps |
| 20, 21, 22 | gameinformer.com (2018-05-31), pcgamer.com und gameskinny.com, Moonlighter Reviews | 2018 | B | „puzzleartiger Vorgang, den Idealpunkt zu finden"; „befriedigendster Moment"; „kein Anreiz, den Satz zu ändern"; „mühsame Pflicht, keine Strafe für falsche Preise" |
| 23 | backloggd.com, Nutzerrezension Moonlighter | o. D. | C | „keine Ahnung, ob 100 statt 8 Gold"; Preise nicht je Kunde anpassbar |
| 24 | store.steampowered.com/app/949290 (Winkeltje) | eigener Abruf | A | Stammdaten; 24 Erfolge, höchster 53,4 % |
| 25 | itch.io- und Steam-Forenbeiträge zu Winkeltje | o. D. | C | Schiebebalken; „konnte Mechanik nicht verstehen"; „stressige Rechnerei"; Wunsch nach Preis beim Auslegen |
| 26 | store.steampowered.com/app/982270 und /app/1343670 (Dealer's Life 1 und 2) | eigener Abruf | A | Merkmale am Aussehen, wahrgenommener Wert, Fertigkeit „Insight", Fälschungen |
| 27, 28 | gamegrin.com und softpedia.com, Dealer's Life 2 Reviews | o. D. | B | 7,5/10, Feilschen gelobt; „KI dumm genug, ständig zu betrügen"; „solide, aber wiederholend" |
| 29 | store.steampowered.com/app/3997360 (Pawnbroker Simulator) | eigener Abruf | A | Erscheinen 11.03.2026, 8,99 €, 27 Erfolge |
| 30, 31, 32 | gaming.net Review; dlcompare.com; virus.hr, alle zu Pawnbroker Simulator | 2026 | B / C / C | „nicht übermäßig komplex, schöne Note im Tagesgeschäft"; Feilschen als Herzstück; Demo 91 % im Next Fest; „ehrliche Schwierigkeit" des Schätzsystems; Optimierungskritik |
| 33 | store.steampowered.com/app/3952520 (Haggle Battle) | eigener Abruf | A | rundenbasierte Verhandlungsduelle, „Angriffe", Gegenstands-Index, „Lies deine Gegner" |
| 34 | store.steampowered.com/app/4218620 (Double Dealers) | eigener Abruf | A | Verkäufer kennt die Wahrheit, zwei verborgene Klauseln, Zeitgeber, Aufdeckung am Ende |
| 35 | store.steampowered.com/app/2248760 (Car For Sale Simulator) | eigener Abruf | A | „verhandle mit Verkäufern"; 57 Erfolge; `bargain_*`, `sellcar_*`, `auction_*` |
| 36 | store.steampowered.com/app/2404880 (Car Dealer Simulator) | eigener Abruf | A | 212 Erfolge, Median 1,7 %; `SleazySalesman` 77,3 % |
| 37, 38 | sirusgaming.com Review; gamepressure.com, beide Car Dealer Simulator | o. D. | B / C | Verhandeln als herausragendes Merkmal, „Menschen lesen"; Spätverlauf monoton; Feilschen mit begrenzter Versuchszahl |
| 39, 40 | taleworlds.com Dev Blog 10/01/19 „Persuasion System"; pcgamer.com „Bannerlord will let you talk your way out of trouble" | 2019 | A / B | Entwickleranspruch: Überzeugen bringt Persönlichkeits- und Reputationssystem ins Spiel |
| 41, 42, 44 | steamcommunity.com-Diskussion; nexusmods.com Mod-Beschreibung; gamepressure.com „Percentages May be Irrelevant" | o. D. | C | „komplett ZUFÄLLIG"; „extrem hart selbst bei hohem Charme"; Spielertheorie zu den Prozentzahlen |
| 43 | pcinvasion.com, Bannerlord Early-Access-Test | o. D. | B | Diplomatie und Dialog „äußerst dürftig" |
| 45 | discoelysium.com/devblog, „Active skill checks" | 2016-10-06 | A | weiße und rote Proben; „lohnend, in manchem schlecht zu sein" |
| 46, 47 | pcgamer.com „Why I love failing in Disco Elysium"; gamepressure.com „Disco Elysium: Skill checks" | o. D. | B / C | „erfrischendste Änderung im Rollenspieldesign seit Jahren"; Erfolgsaussicht wird vor der Probe genannt |
| 48, 49, 50 | fallout.fandom.com „Speech"; gamingbolt.com „15 Features Fallout 3 Did Better"; gamesradar.com „Diplomacy: the final frontier" | o. D. | C / C / B | `[Speech XXX%]` mit Formel (W2); FO3 zeigte Prozentzahl, FO4-Proben „nie interessant"; FO4 „instinktivere Darstellung", Beispiel 10 % ohne Anzeige |
| 51, 52 | pcgamer.com, New-Vegas-Regisseur zur Überzeugungsgestaltung; forums.nexusmods.com und forums.obsidian.net | o. D. | B / C | „Es geht um Gefühle, aber man benutzt Zahlen"; „glatte Rechnung statt Prozentzahl"; „Speichern-und-Laden-Angelegenheit" |
| 53, 54, 55 | gamedeveloper.com „Designing the bleak genius of Papers, Please"; gameinformer.com „Papers, Please 10 years later" (2024-01-02); pcgamer.com Review | 2013–2024 | B | Pope: komplexes Regelwerk je Tag, Regeln ändern sich täglich, um Druck zu erhöhen; Anreize zum Regelbrechen halten Langeweile fern |
| 56, 57 | media.gdcvault.com, Skaggs „Papers, Please" Game Narrative Review (2015); gamedeveloper.com „Engagement layers of Papers, Please" | 2015 | B | Mitläuferschaft, Unsicherheit als Wirkmechanismus; geschichtete Bindung, innerer Konflikt |
| 58 | sidmeierspirates.fandom.com, „Merchant" | o. D. | C | Händler zeigt Waren, Preise **und sein verfügbares Geld** |
| 59, 60 | primagames.com „Port Royale 4 review – Rudderless boats"; opencritic.com und gamingtrend.com | 2020 | B | automatisierte Routen bringen die Mühsal beim Anlegen zurück; Oberfläche „problematisch"; „Warten, bis Zahlen größer werden"; Gegenstimme „sehr intuitiv" |
| 61 | store.steampowered.com/app/3070070 (TCG Card Shop Simulator) | eigener Abruf | A | Stammdaten; 50 Erfolge; Dreierleitern 70,4 → 23,9 → 15,0 % |
| 62, 63, 64 | pcgamer.com „What keeps people coming back"; upcomer-Wiki „Card Pricing Strategies"; gamespew.com Review | 2026 | B / C / B | Päckchen-Öffnen als Haupthaken; Seltenheit, Nachfrage, Markttrend, Ruf; „genug Werkzeuge, dass man nicht blind auszeichnet"; Bewertung zu glückslastig |
| 65, 66, 67 | steamcommunity.com-Preisfäden; nexusmods.com Mod „Dynamic Automatic Pricing"; dotesports.com Preisratgeber, alle Supermarket Simulator | o. D. | C | widersprüchliche Toleranzschwellen 4 % bis 100 % (W4); Kaufwahrscheinlichkeitskurve 0–100 %; Empfehlung leicht unter Marktpreis |
| 68, 69 | steamcommunity.com-Fäden House Flipper 1 und 2; trueachievements.com Walkthrough | 2020–2023 | C | „kein Gegenangebot möglich, nur Abbrechen"; fehlende Rückmeldung in Teil 2; `Negotiator` verlangt 50.000 € über Einkauf |
| 70, 71 | primagames.com „Big Ambitions Review" (2026); gameskinny.com Early-Access-Test (2023) | 2023–2026 | B | „durchschnittlich, außer der ungeheuer fesselnden Spielschleife"; Fahren hakelig, Überlebensanteile fehl am Platz |
| 72, 73 | backloggd.com Nutzerrezension; destructoid.com „Review: Dave the Diver" | o. D. | C / B | „flaches Tauch-Minispiel neben flachem Gastro-Minispiel"; Restaurant „überfrachtete mich" |
| 74, 75, 76 | gameaccessibilityguidelines.com „Offer a means to bypass …"; accessible.games Challenge Pattern „Bypass"; gamedeveloper.com „How devs can approach a skip combat button" | o. D. | B | Überspringen über Kontext, Einstellungen oder Schwierigkeit; Spider-Man-Rätselüberspringen und QTE-Automatik; Life-is-Strange gibt beim Überspringen das bessere Ergebnis; „überspringbar nach dem ersten Mal" |
| 77, 78, 79 | Tim-Cain-Notizen „Randomness in Games"; pcgamer.com BG3-Autor zu Save-Scumming; gamedeveloper.com „Design proposal to prevent savescumming" | o. D. | B / B / C | Speicherpunkte begrenzen, „deterministisch je Spielfigur"; „Scheitern interessanter machen"; weitere Gegenmittel |
| 80, 81, 82, 83 | hackmd.io „Auction Design Guide"; cephalofair.com „Art Auction"; red-gate.com „Understanding Auctions"; Ockenfels & Roth, eBay-Bietverhalten (2006) | 2006–o. D. | C / C / C / B | gleichzeitiges gegen rundenweises Bieten, Gleichstandsrunden; Auktion belebt eine kaum gewählte Handlung, Geld schwer zu bewerten; echte Auktionen zeigen Mitbieterzahl und Ausstiegspreise; viele Gebote in den letzten Minuten |
| 84 | rpg.net, „Thinking Virtually #65: Designing Strategy: Hidden Information" | o. D. | C | wer hält Information, wann aufdecken, Fragen als Kanal; „Tells" als gestaltbare Lecks |
| 85, 86, 87 | Huang u. a., Topics in Cognitive Science 9 (2017); Psychological Science, Chess.com-Längsschnitt (2026); Kristjánsson, Frontiers in Psychology 5:161 (2014) | 2014–2026 | B | Spiellogdaten machen Verbesserung messbar, Gewohnheiten tragen unter Druck; bewusstes Üben mit **3,61-fachem** Lernvorteil; sofortige Rückmeldung auf Teilfertigkeiten, Casual-Design kann dem widersprechen |
| 88, 89 | vwfs.de „Einwandbehandlung"; cloudtalk.io „Die 8 häufigsten Einwände im Verkauf" (2026-04-17) | 2026 | B / C | Rückfragemethode, hypothetische Frage, „zu teuer im Vergleich zu was?"; Preiseinwand als häufigster; „das muss ich überlegen" |
| 90, 91, 92 | capitalone.com/cars „4 Square Method"; consumerreports.org „Beat the four square"; kbb.com „Car negotiation playbook" | o. D. | B / B / C | vier Felder Inzahlungnahme, Preis, Anzahlung, Rate; Zahlen werden verschoben; Blatt wird gefaltet, nur Anzahlung und Rate sichtbar; jede Zahl einzeln verhandeln, auf den Endpreis achten |

---

## 12. Lücken, Ungeprüftes und nächste Schritte

### 12.1 Ausdrücklich fehlend

1. **Die Verhandlungsmechanik unseres Hauptvorbilds ist unbeschrieben.** Keine Quelle erklärt, was in *Car For Sale Simulator* beim Verhandeln passiert. **Schließbar in einer Stunde:** Der Inhaber hat das Spiel und hat schon einmal aufgezeichnet – eine zweite, gezielte Aufnahme von **fünf Verhandlungen** mit Zählung der Eingaben und Messung der Dauer würde die größte Lücke dieser Datei schließen und Tabelle 1.20 von Schätzung auf Messung heben.
2. **Keine Steam-Rezensionstexte** (HTTP 302 bei 13 von 13). Alles, was hier „Spieler kritisieren" heißt, kommt aus Presse, Foren und Aggregatoren. Vor Umsetzungsentscheidungen echte Spielerstimmen selbst erheben (M5).
3. **Erfolgsbeschreibungen fehlen.** 919 Erfolge, aber nur die zehn „highlighted" je Spiel mit Anzeigenamen. Mit einem kostenlosen Steam-Schlüssel wäre `GetSchemaForGame` abrufbar und alle „(abgeleitet)"-Markierungen würden zu belegten Aussagen – insbesondere `SleazySalesman` (77,3 %) und Winkeltjes `IRON_PRICE` (53,4 %, W5).
4. **Eingabezahlen und Gesprächsdauern** sind für 19 von 21 Spielen Schätzung. Nur eine eigene Messung hilft.
5. **Potionomics' Kartenbalance nach dem Masterwork-Update** (22.10.2024) ist unbelegt; der behauptete Geduld-Fehler [11] könnte längst behoben sein. Für unsere Folgerung ist das unerheblich (wir bauen keine Karten), für die Fairness gegenüber dem Spiel nicht.
6. **Haggle Battle ist unveröffentlicht.** Sobald es erscheint, ist es der direkteste Wettbewerber zu unserem Verhandlungskern und sollte nachgemessen werden (Erfolgsquoten, Monatszustimmung).
7. **Durchschnittlich gewährter Nachlass im deutschen Gebrauchtwagenhandel** bleibt offen (R1 Abschnitt 3.6: nur Obergrenzen, „bis 30 %" mit der Branchenrendite unvereinbar). Unsere Werte in 10.3 sind daran **nicht** kalibriert, sondern an V8.
8. **Keine Forschung zu Verhandlungsmechaniken in Wirtschaftssimulationen.** Die Fertigkeitsforschung ([85][86][87]) stammt aus Schach, StarCraft und Laborversuchen. Alles in Abschnitt 2.6 ist **Übertragung**, nicht Befund.

### 12.2 Nächste Schritte (Vorschlag)

1. **Zweite Spielaufnahme des Inhabers**, gezielt auf fünf Verhandlungen im Vorbild (Lücke 1 und 4).
2. **Entwurf B als Papierprototyp** mit drei Einwänden und zwei Kundentypen – auf Papier spielbar, bevor eine Zeile Code entsteht.
3. **Steam-Schlüssel holen** und `GetSchemaForGame` für die 19 gemessenen Spiele abrufen (Lücke 3; nützt auch R3 und R7).
4. **Bot-Simulation für P10 und P11** (keine dominante Strategie, Schnellverkauf nie besser) sobald der Regelkern aus M1 steht.
5. **Entscheidung des Inhabers** zu den zwei Fragen in 10.5 einholen; ohne Antwort gilt der Standardvorschlag.
