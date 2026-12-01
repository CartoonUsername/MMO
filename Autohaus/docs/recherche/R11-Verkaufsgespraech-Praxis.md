# R11 – Wie ein Autoverkauf in der Praxis wirklich abläuft

**Stand:** 2026-11-27. **Auftrag:** Vertiefung zur verbindlichen Inhabervorgabe **V9** („Das Verkaufen muss realistischer
gestaltet werden, auch das Verhandeln", `docs/INHABER-VORGABEN.md`). Grundlage für Kapitel **K2**.
**Ziel:** So genau beschreiben, wie ein Gebrauchtwagenverkauf im Autohaus abläuft, dass daraus ein Spielsystem gebaut
werden kann, in dem sich jedes Gespräch wie ein echtes anfühlt – statt wie ein Schieberegler oder ein Ja/Nein-Rätsel.

## 0. Methodik, Belegstufen und harte Grenzen

**Erhebung:** 25 WebSearch-Anfragen (deutsch und englisch, überwiegend `mode: extended`) am 2026-11-27. Direkte
Seitenabrufe waren in dieser Umgebung nur zu `store.steampowered.com` und `api.steampowered.com` erlaubt. Alle Angaben
stammen daher aus Suchergebnissen und ihren Zitatausschnitten, **nicht aus dem Volltext** der Seiten.
**Belegstufen:** **A** = Primärquelle (Gesetz, Gericht, Behörde, Verband, Studie, Verbandsmuster) · **B** = seriöse
Sekundärquelle (Fachpresse, große Verbraucherorganisation, Hochschule) · **C** = Ratgeber-, Anbieter-, Trainer- oder
Forenquelle mit Eigeninteresse oder ohne Datenbasis.

**Vier Grenzen, die man mitlesen muss:**

1. **Der deutsche Autohandel veröffentlicht seinen Verkaufsprozess nicht.** R2 §14 stellte fest: keine
   autohausspezifische Prozessquelle. R11 bestätigt das. Der Schritt-für-Schritt-Ablauf stammt deshalb aus zwei
   Richtungen: deutschen Verkaufsratgebern (Phasenmodelle, Stufe C) und **US-Händlerquellen** („road to the sale",
   Stufe C), die den Prozess genau beschreiben, aber anderen Markt, anderes Recht, andere Verkaufskultur abbilden.
2. **Verkaufstrainer-Literatur ist Werbung für Seminare.** Die Techniken sind branchenüblich, die Wirkungsbehauptungen
   sind nicht belegt. Keine gefundene deutsche Quelle zur Einwandbehandlung hat eine Datenbasis.
3. **Die Wortlaute der Einwände in Abschnitt 3 sind überwiegend meine Formulierung eines belegten Musters.** Belegt ist
   je Einwand, dass der Typ existiert und wie er behandelt wird; der konkrete deutsche Satz ist **Formulierung
   (Claude)**. Für ein Spiel ist das richtig – wir brauchen spielbare Sätze –, darf aber nicht als Quellenaussage gelten.
4. **Die einzige belastbare Zahlenreihe zur Verhandlungspraxis ist ein ADAC-Test – und der betraf Neuwagen.** Das ist
   der wichtigste Einzelfund (2.4) und zugleich die wichtigste Einschränkung dieser Recherche.

R11 liefert **keinen Rechtsrat**. Rechtsangaben verdichten R2; bei Widerspruch gilt R2.

---

## 1. Der vollständige Ablauf aus Händlersicht

### 1.1 Übersicht mit typischen Zeiten

Die Spalte „Zeit" ist, wo nicht anders vermerkt, **Schätzung (Claude)** aus den belegten Einzelangaben – eine Quelle, die
die Dauer der Schritte im deutschen Autohaus misst, wurde nicht gefunden (Lücke L3).

| # | Schritt | Zeit | Belegt / Herkunft |
|---|---|---|---|
| 1 | **Erstkontakt** (Portal, E-Mail, Telefon, Laufkundschaft) | Antwort **unter 60 Min** als Zielwert; Branchenrealität **9–12,5 Arbeitsstunden** | [40] C Ziel, [39] C zitiert Iskander-Studie |
| 2 | **Empfang und Beziehungsaufbau** | 2–5 Min | [2][4] C (US: „meet and greet", gilt als der am häufigsten übereilte Schritt) |
| 3 | **Bedarfsermittlung** | 10–20 Min, Kunde redet ca. **70 %** der Zeit | [8] C Redeanteil, [7][9] C Fragengruppen, [2] C Einstiegsfragen |
| 4 | **Fahrzeugpräsentation und Unterlagen** | 10–25 Min | [4] C „walk-around"; R2 §7 (ZB I/II, Serviceheft, Gutachten) |
| 5 | **Probefahrt** | **30–60 Min** (andere Quellen: mind. 45, mind. 30) | [10] B, [12] C, [31] C |
| 6 | **Inzahlungnahme-Bewertung vor Ort** | 15–30 Min | [42] C Rundgang „jeder Kratzer"; [4][5] C US: Bewertung **vor** dem Zahlengespräch |
| 7 | **Preisgespräch** | 10–40 Min, bis zu **3 Nachfragerunden** | [15][16] A/B ADAC-Stufenbefund |
| 8 | **Finanzierung und Zusatzprodukte** | 20–45 Min | R2 §10; [45][46] B/C (US-Benchmarks) |
| 9 | **Vertrag und Abschluss** | 20–40 Min | [34] B Anzahlung, [35] C Finanzierungsvorbehalt |
| 10 | **Übergabe** | 30–60 Min (einzige belegte Zahl: 15–20 Min, aber aus dem Mietwagenbereich) | [33] C Umfang, [32] C Protokoll |
| 11 | **Nachbetreuung, Bewertung, Gewährleistungsfall** | Tage bis 24 Monate | R2 §2, §18; Lücke L7 |

**Summe eines vollständigen, erfolgreichen Gesprächs: grob 2,5 bis 4,5 Stunden** *(Schätzung Claude, Summe der Zeilen)*,
oft verteilt auf zwei Besuche. Das ist die wichtigste Zahl für das Spiel: Ein Verkauf ist kein Klick, er ist ein
**Nachmittag**. Damit wird Zeit zur eigentlichen Ressource – wie in R2 §16, wo die Standzeit, nicht der Aufschlag, der
größte Kostenblock ist.

### 1.2 Die Schritte im Einzelnen

**1 Erstkontakt.** Vier Kanäle mit unterschiedlichem Charakter. Die Portalanfrage ist der Massenkanal; mobile.de bewirbt
eigene Lead-Werkzeuge damit, kürzere Reaktionszeit erhöhe die Abschlussquote „erfahrungsgemäß spürbar" [41] C – eine
Werbeaussage ohne Zahl. Belastbarer ist der Negativbefund: Nach einer von einem Anbieter zitierten Iskander-Studie
brauchen deutsche Autohändler im Schnitt **9 bis 12,5 Arbeitsstunden** für die Antwort auf eine Kundenanfrage [39] C;
die Studie selbst war nicht auffindbar. mobile.de gibt an, **45 %** aller schriftlichen Antworten entstünden inzwischen
über seine KI-Funktion [38] B. Telefonanfragen sind heißer, aber flüchtig; nur bei Laufkundschaft sind alle Schritte an
einem Tag möglich. Der Kanal bestimmt also, wie viel der Spieler weiß, bevor der Kunde vor ihm steht.

**2 Empfang.** US-Quellen nennen dies einen der wichtigsten und meist übereilten Schritte [4] C; deutsche Ratgeber
beginnen die Phasenkette mit „Begrüßung und Aufbau einer Beziehung" [3] C. Mehr ist nicht belegt.

**3 Bedarfsermittlung.** Beste Quellenlage, weil allgemeine Verkaufsliteratur sie ausführlich behandelt. Belegte
Struktur: offene Einstiegsfrage → Ist-Situation → Problem-/Schmerzfragen → Soll-/Wirkungsfragen →
Priorisierungs-/Entscheidungsfragen; geschlossene Fragen erst am Ende zur Bestätigung [7] C. Faustregel: Der Kunde redet
**70 %** der Zeit [8] C. Formulierungswarnung: „Warum?" klingt vorwurfsvoll, „Was war der Grund dafür?" freundlicher
[8] C. **Autospezifisch** nennt eine Quelle vier Themenfelder – aktuelles Fahrzeug (Alter, Ausstattung),
Wunschfahrzeug (Modell, Motorisierung), Person und Kaufmotive, Kaufprozess (Liefertermin, Entscheidungszeitpunkt)
[9] C; eine Autohaus-Quelle drei Einstiegsfragen: welches Fahrzeug, wann kaufen, gibt es ein Budget [2] C.
**Kaufsignale, an denen Praktiker einen echten Interessenten erkennen:** ein konkretes Fahrzeug, ein Zeitpunkt,
Inzahlungnahme, Finanzierungsfragen, Probefahrtwunsch [6] C.

**4 Präsentation und Unterlagen.** Der „walk-around" gilt in US-Quellen als der Schritt, der „Preisjäger von Käufern
unterscheidet" [4] C. Beim deutschen Gebrauchtwagen sind die **Unterlagen** das eigentliche Argument (R2 §7/§8):
ZB I und II, HU-/AU-Prüfbericht, Serviceheft, Reparaturrechnungen, ggf. Gutachten. Belegt: Das **Fehlen** des
Original-Schecksheftes ist beim Händler **hinweispflichtig**, sonst liegt ein Mangel vor [30] C.

**5 Probefahrt.** Dauer: keine gesetzliche Vorgabe [11] B; Empfehlungen 30–60 Min auf verschiedenen Straßentypen [11] B,
mindestens 45 Min [12] C, mindestens 30 Min [31] C. Absicherung beim Händler: Probefahrzeuge sind in der Regel über das
Autohaus versichert, oft mit spürbarer Selbstbeteiligung [10] B. Nach herrschender Auffassung gilt eine stillschweigende
Haftungsfreistellung; bei **leichter** Fahrlässigkeit reguliert die Händler-Vollkasko [13] C, und der Fahrer haftet in
der Regel nicht, sofern er nicht ausdrücklich auf ein volles Haftungsrisiko hingewiesen wurde [11] B.
**Widerspruch W2** zur Selbstbeteiligung: „wenige hundert bis über 1.000 €" [10] B gegen „meist 1.000–2.000 €" [12] C.
Die **Probefahrtvereinbarung** ist nicht vorgeschrieben, aber übliche Absicherung; typischer Inhalt: Fahrer- und
Fahrzeugdaten, Zeitraum, Route, Hinweis auf Versicherung und Selbstbeteiligung, Haftungsregelung, beide Unterschriften –
Führerschein- und Ausweisdaten unterliegen der DSGVO [14] C. Im Privatverkauf ist das Risiko höher: Das ADAC-Muster
lässt den Probefahrer Selbstbeteiligung **und Rückstufungsschaden** ersetzen [17] A.

**6 Inzahlungnahme vor Ort.** Siehe Abschnitt 6. Für den Ablauf wichtig: US-Praxis bewertet den Altwagen **vor** dem
Zahlengespräch, damit am „desk" mit einer echten Zahl statt einer Schätzung gearbeitet wird [4] C. Eine
Trainingsunterlage beschreibt einen **„silent walk around"**: Der Verkäufer umrundet den Altwagen, ohne zu sprechen
[5] C. Der deutsche Ratgeber beschreibt dasselbe aus Kundensicht: „Sie umrunden Ihr Auto und notieren jeden Kratzer"
[42] C.

**9 Vertrag.** Es gibt **kein allgemeines Rücktrittsrecht** beim Autokauf [27] B. Eine verbindliche Bestellung mit
Auftragsbestätigung ist in der Regel ein wirksamer Kaufvertrag (§ 433 BGB); eine Zahlung ist dann **Anzahlung** auf den
Kaufpreis, keine Reservierungsgebühr [34] B. Eine **Reservierungsgebühr** vergütet eine gesonderte Leistung und ist nur
geschuldet, wenn wirksam vereinbart [35] C. Ein **Finanzierungsvorbehalt** muss aus dem Vertrag oder einer eindeutigen
Nebenabrede hervorgehen; fehlt er, begründet eine gescheiterte Finanzierung für sich genommen keinen Rücktritt [35] C.
Wird die Finanzierung **beim Händler** abgeschlossen, liegen verbundene Verträge vor und es gilt ein **14-tägiges
Widerrufsrecht**, das den Kaufvertrag mit erfasst [27] B – bei Finanzierung über eine fremde Bank nicht.

**10 Übergabe.** Pflichtumfang: ZB I und II, gültiger HU-/AU-Prüfbericht, Serviceheft, **alle** Schlüssel [33] C; Zahlung
vor Herausgabe von Papieren und Schlüsseln [32] C. Ein **Übergabeprotokoll** ist nicht vorgeschrieben, verhindert aber
Streit – Inhalt: Datum, Uhrzeit, Kilometerstand, Schlüsselzahl, bekannte Mängel, beidseitige Unterschrift [32] C.
Zugesagte Nacharbeiten gehören **mit Termin** schriftlich in die Unterlagen [32] C.

**11 Nachbetreuung.** Zur Praxis des Nachfassanrufs und der Bewertungsbitte wurde **keine** Quelle gefunden (Lücke L7).
Belegt ist nur der Pflichtteil: Sachmängelhaftung, Reklamation, Schiedsstelle (R2 §2, §18).

### 1.3 Welche Schritte über Abschluss oder Absage entscheiden

Eine Quelle, die den Beitrag einzelner Schritte zur Abschlussquote **misst**, existiert für Deutschland nicht (L2). Die
Gewichtung ist **Schätzung (Claude)**, begründet aus den belegten Einzelbefunden: (1) **Bedarfsermittlung** – ohne
Kaufmotiv kein Argument, alle Phasenmodelle setzen sie vor die Präsentation [1][3][7][9]; (2) **Reaktionszeit beim
Erstkontakt** – der größte belegte Schwachpunkt der Branche, 9–12,5 Arbeitsstunden gegen Zielwert 60 Minuten [39][40];
(3) **Probefahrt** – der einzige Schritt, der Begeisterung erzeugt und Mängel hörbar macht [11][13]; (4) **Unterlagen
und Historie** – fehlendes Scheckheft ist hinweispflichtig [30], „unfallfrei" ohne Beleg ist Streitquelle [29];
(5) **Inzahlungnahme** – Kunden wichtig, jeder vierte Händler hat Probleme bei der Preisfindung (R2 §9);
(6) **Preisgespräch** – entscheidet über die Marge, aber selten über das Ja, weil fast 90 % ohnehin etwas bekommen [15].

---

## 2. Verhandlungspraxis

### 2.1 Wer nennt zuerst eine Zahl – und warum

Beim Gebrauchtwagen nennt in Deutschland faktisch **der Händler zuerst**, weil das Inserat den Preis trägt; ein
Verhandlungsratgeber empfiehlt das ausdrücklich [23] C. Die Forschung stützt den Vorteil des ersten Angebots: Galinsky
und Mussweiler (2001, „First Offers as Anchors") ließen MBA-Studierende über den Verkauf einer fiktiven Pharmafabrik
verhandeln – gab die **Käuferseite** das erste Gebot ab, lag der Einigungspreis im Schnitt bei **19,7 Mio. $**, gab die
**Verkäuferseite** das erste Gebot ab, bei **24,8 Mio. $** [21] B. Northcraft und Neale (1987) zeigten, dass selbst
erfahrene Immobilienmakler höher bewerteten, wenn ihnen vorher ein hoher Anker genannt wurde; Loschelder, Stuppi und
Trötschel (2014) fanden, dass **Präzision** die Ankerwirkung verstärkt [22] C. Gegenregel aus derselben Literatur: Wer
selbst keine Vorstellung vom angemessenen Preis hat, sollte das erste Angebot der Gegenseite überlassen [20] B.

Wichtiger für das Spiel als die Ankerzahlen ist ein zweiter Befund: Verhandler beurteilen ihren Erfolg **subjektiv**
daran, wie weit sie sich von der Ausgangsforderung der Gegenseite entfernt haben, nicht am objektiven Ergebnis [24] C.
Ein Kunde, der 400 € von 18.400 € heruntergehandelt hat, ist also zufriedener als einer, der 18.000 € als Festpreis
zahlt – bei identischem Ergebnis für beide.

> **Achtung, Werbezahl:** Ein Verhandlungsportal behauptet, der Ankereffekt verzerre Ergebnisse „um 30 bis 50 Prozent".
> Durch keine Primärstudie belegt, nicht übernehmen.

### 2.2 Übliche Verhandlungsspannen beim Gebrauchtwagen (Widerspruch W1)

| Angabe | Quelle | Stufe |
|---|---|---|
| **5–10 %** gut verhandelbar beim Händler, Einzelfälle bis **15 %** | [18] | C |
| **5–15 %** beim Gebrauchtwagen | [19] | C |
| **2–6 %** vom Inserat als Normalfall, **8–10 %** als Ausnahme | R1 §3.6 *(Schätzung, aus Rohertrag und Rendite abgeleitet)* | – |
| „bis 30 %" plus „Barzahlungsrabatt bis 15 %" | R1 [Q30] | C, **unglaubwürdig** |
| Barzahlungsrabatt konservativ **bis 5 %** | R1 [Q32] | C |

**Auflösung:** Die hohen Prozentangaben sind mit der belegten Branchenrendite von 1,1 % und dem Rohertrag unter 7 % des
Verkaufspreises (R2 §16) nicht vereinbar. Maßgeblich bleibt die R1-Schätzung **2–6 % Normalfall, bis 10 % Ausnahme**;
die 10–15-%-Angaben beziehen sich erkennbar auf Standfahrzeuge und Sonderlagen. Belegt ist: Steht ein Fahrzeug länger,
ist mehr drin [18] C; umgekehrt ist bei frisch eingestellten Fahrzeugen der Listenpreis „relativ wenig verhandelbar"
[25] C (Forum).

### 2.3 „Letzter Preis" und Festpreis-Strategie

Der Festpreis ist real, nicht nur Behauptung: Manche Angebote seien als Festpreis deklariert und „da ist oft wirklich
keine Luft"; dann lohne es, nach kostenlosen Extras zu fragen oder weiterzusuchen [26] C. Forenbeiträge stützen die
Begründung – der Markt ist „transparent wie nie zuvor", überhöhte Listenpreise sind seltener, und Werkstatt-, Personal-
und Platzkosten müssen gedeckt sein [25] C. Ein Forenhinweis ist für die Spielwirtschaft wichtig: Die DAT- und
Schwacke-Zahlen, die Kunden zitieren, sind **Händlereinkaufspreise**, nicht Verkaufspreise [25] C.
**Spielfolgerung:** „Festpreis" muss ein **wählbarer Betriebsstil** sein, nicht eine Schwäche – höhere Absagequote,
aber kürzere Gespräche, bessere Reputation bei ehrlichkeitsorientierten Kunden und volle Marge.

### 2.4 Der stärkste belegte Befund: die Stufen der Nachfrage (ADAC)

| Stufe | Ergebnis | Quelle |
|---|---|---|
| Ohne besondere Verhandlungstricks | in **fast 90 %** der Gespräche gab es einen Rabatt | [15] A, [16] B |
| **Zweite** Nachfrage | nur noch **13 %** der Verkäufer gaben weiteren Nachlass, Beträge kleiner | [16] B |
| **Dritte** Nachfrage | nur noch **6 %** | [16] B |
| Ausreißer nach oben | bei einem BMW-Händler senkte die zweite Nachfrage den Preis im Schnitt um **über 700 €**; bei einem Renault-Händler gab es **erst** auf die zweite Nachfrage überhaupt Rabatt | [16] B |
| Wo der Nachlass entsteht | die größten Nachlässe kamen meist beim **ersten Angebot oder der ersten Nachfrage** | [16] B |

**Widerspruch W5 (Methodik):** Eine Quelle nennt **100 Verhandlungsgespräche für zehn Modelle** [16] B, die
ADAC-Pressemeldung **14 online vorkonfigurierte Fahrzeuge mit acht Gesprächen je Modell** [15] A – das wären 112.
**Wichtigste Einschränkung: Der Test betraf Neuwagen, nicht Gebrauchtwagen.** Die Stufenlogik (viel beim ersten Mal,
wenig beim zweiten, fast nichts beim dritten) ist dennoch der am besten belegte Verhandlungsbefund dieser Recherche und
direkt verwendbar – mit vertauschten Rollen, weil im Spiel der **Kunde** nachfragt.

### 2.5 Verhandeln über Zugaben statt über den Preis

Das ist der von V9 geforderte Kern – und er ist belegt. Begründung aus den Quellen: Der Händler ist beim Preis manchmal
tatsächlich am Limit, und Zugaben kosten ihn **oft weniger, als sie dem Käufer bringen** [28] C.

| Zugabe | Belegter Kundenwert | Quelle |
|---|---|---|
| Kompletter Winterreifensatz | **500–1.000 €** | [37] C |
| Inspektion beim Markenhändler | „schnell vierstellig" | [36] B |
| Frische HU / neue Prüfplakette | – (HU-Kosten ca. 163 €, R2 §6) | [19][28] C |
| Garantieerweiterung, kostenlose Tankfüllung | – | [23] C |
| Anmeldung/Zulassung durch den Händler | – | [28] C |
| Kleine Reparaturen, frischer Ölwechsel, Reifen | – | [19][28] C |
| **Lieferung an die Haustür** | **keine Quelle gefunden** | – |

Alle Quellen betonen: Zugesagte Zugaben **schriftlich in den Kaufvertrag** [23] C.

### 2.6 Barzahler, Konkurrenzangebote, Abschlusstechniken

**Barzahler.** Der Barzahlungsrabatt ist kleiner als sein Ruf (konservativ bis 5 %, R1 [Q32]). Entscheidend ist für den
Händler nicht der Rabatt, sondern der **Verwaltungsaufwand**: Gewerbliche Kfz-Händler müssen bei Barzahlungen ab
**10.000 €** die Identität feststellen und die GwG-Sorgfaltspflichten erfüllen [47] A; auch wer gar keine Barzahlung
annimmt, muss die Regeln kennen, weil Beträge **aufgesplittet** werden können [47] A, [48] B. Viele Händler lehnen
Barzahlungen über diesem Betrag wegen des Aufwands ganz ab [49] C. Ab **10. Juli 2027** gilt die EU-weite Obergrenze von
10.000 € für gewerbliche Barzahlungen (Art. 80 AMLR), Privatgeschäfte ausgenommen [50] B.
**Widerspruch W4:** Eine Fachzeitschrift schreibt, im Autohandel seien Identitätsprüfungen **ab 3.000 €** verpflichtend
[51] B, während ein Faktencheck genau diese Behauptung als prüfbedürftig führt [50] B. **Nicht aufgelöst.**

**Konkurrenzangebot.** Einheitliche Ratgeberlinie: den Einwand **öffnen, nicht abwehren** – fragen, womit genau
verglichen wird, weil oft Äpfel mit Birnen verglichen werden [43] C; die Differenz in einen Euro-Betrag umrechnen und
gegen Zusatzleistungen verrechnen [44] C; nicht sofort nachgeben [44] C. Und: Kunden nennen häufig einen niedrigeren
Preis, als sie tatsächlich zu zahlen bereit wären, weshalb man sich nicht vorschnell festlegen soll [44] C.

**Abschlusstechniken und die Grenze zum Aufdringlichen.** Belegte Punkte: Wer sich gedrängt fühlt, verteidigt seine
Entscheidungsfreiheit – **Reaktanz** [45] C. Zu früh zu closen gilt als einer der verbreitetsten Fehler und gefährdet
entstandenes Vertrauen [45] C. Einwände zu überhören ist ein häufiger Fehler; der Abschluss soll sich aus dem
Gesprächsverlauf ergeben, nicht forciert werden [45] C. Die Grenze liegt dort, wo **künstlicher Druck** aufgebaut wird
[45] C. Als sanftere Mittel gelten **Alternativfragen** (Farbe, Servicepaket) und offene statt Ja/Nein-Fragen: nicht
„Wollen Sie jetzt kaufen?", sondern „Was brauchen Sie noch, um entscheiden zu können?" [45] C. Ausdrücklich abgelehnt
wird **fiktive Dringlichkeit** – besser ein konkreter, nachvollziehbarer Termin [45] C. Aus Käufersicht beschreiben
Verbrauchermedien dieselben Techniken als Tricks; genannt wird das Lenken auf die **Monatsrate** statt den Gesamtpreis
[53] B/C.

---

## 3. Die häufigsten Kundeneinwände

**Lesehinweis (0, Punkt 3):** Belegt ist je Zeile der **Einwandtyp** und die **Behandlungsmethode**. Der Wortlaut ist –
außer bei E1, E19, E20, E21 und E27 – **Formulierung (Claude)** nach belegtem Muster. Spalte „Wirkt / wirkt nicht" ist
meine Einordnung aus den Quellen, also Vorschlag.

### 3.1 Preis und Geld

| Nr | Einwand (Wortlaut) | Übliche Antwort | Wirkt / wirkt nicht |
|---|---|---|---|
| E1 | „Das ist zu teuer." | Gegenfrage: „Zu teuer im Vergleich zu was?" [54] C | **Wirkt**, weil sie klärt, ob ein fremdes Angebot, das Budget oder der erwartete Nutzen gemeint ist. Sofortiger Rabatt wirkt **nicht**: Der Kunde wertet den ersten Preis dann als nicht ernst gemeint [54] C |
| E2 | „Geht da nicht noch was?" | Einmal etwas geben oder begründet nichts; bei Wiederholung standhalten | Belegte Grundlage: 90 % geben beim ersten Mal, 13 % beim zweiten, 6 % beim dritten [15][16]. Standhalten ist der **Normalfall** |
| E3 | „Was ist Ihr letzter Preis?" | Festpreis benennen und mit Kosten begründen, statt eine Zahl zu würfeln | **Wirkt** mit nachprüfbarer Begründung (Standzeit, Aufbereitung, Garantie); als Floskel nicht, weil der Markt transparent ist [25] C |
| E4 | „Bei Barzahlung gibt es doch Rabatt?" | Barzahlung ist kein Vorteil, sondern Aufwand (GwG) | Sachlich belegbar [47] A, **wirkt** weil überprüfbar; realer Erwartungswert bis 5 % (R1 [Q32]) |
| E5 | „Ich habe online einen 1.500 € günstigeren gesehen." | Öffnen: Ausstattung, Kilometer, Historie, Garantie, Händlerpflichten gegenüberstellen; Differenz in Euro gegen Leistungen rechnen | **Wirkt** bei konkretem Vergleich [43][44] C; als bloßes „Das kann nicht sein" **nicht** |
| E6 | „Die Rate ist zu hoch." | Laufzeit, Anzahlung, Schlussrate ändern – nicht den Preis | **Wirkt** rechnerisch, ist aber die von Verbrauchermedien kritisierte Verschiebung weg vom Gesamtpreis [53] C. Ehrliche Variante: beide Zahlen zeigen |
| E7 | „Ich zahle den Preis, wenn Sie die Winterräder dazugeben." | Annehmen und **Gegenleistung** verlangen (heute unterschreiben, Verzicht auf Nachlass) | **Wirkt** doppelt: Zugabe kostet weniger als ihr Wert [28] C, und auf eine Konzession soll eine Gegenkonzession folgen [55] B |
| E8 | „Warum ist der günstiger als vergleichbare Fahrzeuge?" | Grund offenlegen (Standzeit, Vorbesitzer, Nachlackierung) | **Wirkt**; ein zu niedriger Preis ohne Erklärung ist in Betrugsratgebern ein Warnzeichen [57] C und erzeugt Misstrauen statt Freude |

### 3.2 Zustand, Technik, Historie

| Nr | Einwand (Wortlaut) | Übliche Antwort | Wirkt / wirkt nicht |
|---|---|---|---|
| E9 | „Gab es Unfälle oder Nachlackierungen?" | Vollständig und **schriftlich** beantworten | **Muss wirken**: mündliche Zusagen sind kaum beweisbar; „unfallfrei" wird oft nur als „kein größerer Schaden" gemeint [29] C, und ein Pauschalhinweis genügt nicht (R2, LG Köln) |
| E10 | „Warum fehlt das Scheckheft?" | Ersatzbelege zeigen, Fehlen offen benennen | Fehlendes Original-Scheckheft ist beim Händler **hinweispflichtig**, sonst Mangel [30] C. Ausweichen wirkt **nicht** |
| E11 | „Ist der Kilometerstand echt?" | Abgleich mit den bei der HU erfassten Ständen und der Historie anbieten | **Wirkt**, weil nachprüfbar (R2 §17); rund 40 % der Interessenten halten Manipulation ohnehin für wahrscheinlich (R2) |
| E12 | „Wie viele Vorbesitzer, und wie lange hatten Sie ihn?" | ZB II zeigen, kurze Besitzzeiten erklären | **Wirkt**; auffällig kurze Besitzdauer ist in Käuferratgebern ausdrücklich Nachfragepunkt [28a] B |
| E13 | „Wie lange steht der schon bei Ihnen?" | Ehrlich antworten; Standzeit als Grund für den Preis darstellen, nicht als Schwäche | Gefährlichster Einwand für die Marge: Standfahrzeuge gelten als verhandelbarer [18] C. Lügen wirkt **nicht** – das Inseratsdatum ist öffentlich |
| E14 | „Was ist mit der HU – wie lange läuft die noch?" | Neue HU als Zugabe anbieten | **Wirkt** gut: niedrige Kosten (ca. 163 €, R2 §6), hoher wahrgenommener Wert, Einwand vollständig weg |
| E15 | „Kann ich einen eigenen Gutachter mitbringen?" | Immer ja sagen | **Wirkt** stark: Ablehnung gilt in Käuferratgebern als Indiz für verschwiegene Schäden [29] C; ADAC-Check kostet den Kunden ca. 100–150 € [18] C |
| E16 | „Die Werkstatt hat das gemacht – aber wo ist die Rechnung?" | Belege vorlegen oder das Fehlen zugeben | Belegte Schwachstelle: ohne Rechnung und Umfangsangabe bleibt die Arbeit ungeklärt [28a] B |
| E17 | „Was passiert, wenn in drei Monaten der Motor kaputtgeht?" | Sachmängelhaftung erklären, Garantie als Produkt anbieten | **Wirkt**; in der Reklamationsstatistik dominieren genau diese technischen Mängel (R2 §18). Verharmlosen wirkt **nicht** |
| E18 | „Lackieren Sie mir die Stoßstange noch?" | Smart Repair als Zugabe, Kosten gegen Nachlass rechnen | **Wirkt**: beseitigt den Einwand, statt ihn zu bezahlen |

### 3.3 Zeit, Entscheidung, Vorwände

| Nr | Einwand (Wortlaut) | Übliche Antwort | Wirkt / wirkt nicht |
|---|---|---|---|
| E19 | „Ich schau mich nur um." | Zustimmen, dann **eine** eingrenzende Frage (Größe, Bauart) [52] C | **Wirkt**, weil es Freiheit lässt und Information bringt. Sofort verkaufen wollen löst Reaktanz aus [45] C |
| E20 | „Ich muss darüber nachdenken." | Fragen, **was genau** zu überlegen ist: Fahrzeug, Zahlen oder Zeitpunkt [52] C | **Wirkt**, weil der Vorwand zum bearbeitbaren Einwand wird. Wörtlich nehmen und ziehen lassen verliert das Geschäft [52] C |
| E21 | „Ich muss erst mit meiner Frau reden." | Als Kaufsignal behandeln; fragen, was beide sehen müssten; gemeinsamen Termin vereinbaren [52] C | **Wirkt**; Druck wirkt **nicht**, weil der Entscheider nicht im Raum ist |
| E22 | „Ich kaufe heute auf keinen Fall." | Akzeptieren und den nächsten Schritt konkret terminieren [52] C | **Wirkt**; die Branche hält „be-backs" für überwiegend verloren [4a] C – ein Termin ist das einzige Gegenmittel |
| E23 | „Ich will nur mal fahren, kaufen will ich nicht." | Probefahrt mit Vereinbarung und Zeitrahmen gewähren | **Wirkt** begrenzt; Dauerprobefahrer („stroker") sind in US-Quellen ein eigener Typ [4a] C. Vereinbarung schützt (1.2) |
| E24 | „Kann ich ihn übers Wochenende mitnehmen?" | Nein, oder nur mit Vereinbarung, Kaution und Selbstbeteiligungsregel | **Wirkt**, wenn die Regel vorher steht; ohne schriftliche Regelung trägt der Händler das Risiko (W2) |
| E25 | „Nehmen Sie ihn zurück, wenn er mir nicht gefällt?" | Klar sagen: kein gesetzliches Rückgaberecht; freiwillige Zusage nur, wenn sie wirklich gilt | **Wirkt** durch Klarheit; es gibt kein allgemeines Rücktrittsrecht [27] B, [31] C. Vage Zusagen erzeugen später Reklamation |
| E26 | „Ich habe schon eine Anzahlung woanders geleistet." | Rechtslage erklären, nicht überreden | Anzahlung auf einen wirksamen Kaufvertrag ist nicht frei rückholbar [34] B |
| E27 | „Woanders ist es billiger." | Siehe E5; nach dem Vergleichsgegenstand fragen, Preis nicht senken [43][44] C | **Wirkt** als Frage; Preissenkung wirkt **nicht**, weil sie den Anker entwertet [54] C |
| E28 | „Mein Auto ist aber mehr wert als das, was Sie bieten." | Bewertung Posten für Posten zeigen, beide Preise getrennt verhandeln | Siehe Abschnitt 6. **Wirkt** nur mit offener Rechnung |

---

## 4. Kundentypen aus Verkäufersicht

**Quellenlage:** Eine belastbare, aktuelle deutsche **Verkäufer**-Typologie wurde nicht gefunden (L5). Belegt sind: eine
Käufertypologie nach Kaufmotiv, nach der Neuwagenkäufer als rational und pflichtbewusst, **Gebrauchtwagenkäufer dagegen
als erlebnisorientiert, trendaffin und hedonistisch** gelten – Quelle ca. sechs Jahre alt und räumt selbst ein, eine
genaue Typologie sei „oftmals nur schwer" zu erstellen [1a] B; eine Trainerin, die **19 Kundentypen** in der
Automotive-Branche unterscheidet, deren Beispiele aber Werkstattkunden betreffen [1b] B; und ein ausgeprägtes
**US-Händlervokabular**, das Typen präzise benennt [4a] C. Die Spalte „Typischer Fehler" ist **Vorschlag (Claude)**.

| # | Typ | Erkennungsmerkmale | Verhalten | Typischer Fehler des Verkäufers |
|---|---|---|---|---|
| K1 | **Der Rechner** | bringt Ausdrucke, nennt Vergleichsinserate, fragt nach der FIN | argumentiert mit Zahlen, nicht mit Gefühl | Ihn emotional ansprechen. Er will Belege; wer keine hat, verliert ihn |
| K2 | **Der Ratenkäufer** (*payment shopper*) | fragt zuerst nach der Monatsrate, nicht nach dem Preis | vergleicht Raten, nicht Fahrzeuge | Die Rate drücken, ohne die Gesamtkosten zu zeigen – genau der kritisierte Trick [53] C |
| K3 | **Der Zermürber** (*grinder*, *chisler*) | verhandelt jedes Detail: Preis, Altwagen, Finanzierung, Zubehör, Rate | „will immer mehr für weniger" [4a] C | Stückweise nachgeben. Jede Konzession ohne Gegenleistung erzeugt die nächste Forderung [55] B |
| K4 | **Der Reifentreter** (*tire kicker*) | kein konkretes Fahrzeug, kein Zeitpunkt | Frühphase der Recherche – nicht zwingend unseriös [4a] C | Ihn abschreiben. Er ist der Kunde von übermorgen |
| K5 | **Der Komm-ich-wieder** (*be-back*) | „Ich überleg's mir", geht ohne Termin | kommt nach Branchenüberzeugung meist nicht zurück [4a] C | Ihn ohne konkreten nächsten Schritt gehen lassen |
| K6 | **Der Dauerprobefahrer** (*stroker*) | fährt alles, fragt alles, will heute nichts [4a] C | bindet Zeit und Fahrzeuge | Unbegrenzte Probefahrten ohne Vereinbarung |
| K7 | **Der Entscheider ohne Partner** | „Ich muss mit meiner Frau reden" [52] C | echtes Kaufsignal, aber halbe Entscheidungsmacht | Abschlussdruck auf jemanden, der nicht entscheiden kann |
| K8 | **Der Angstkäufer** | fragt nach Garantie, Gewährleistung, Wiederverkaufswert | **72 % der Autokäufer zweifeln am Wiederverkaufswert** (DAT) [61] B | Beschwichtigen statt belegen. Er kauft Sicherheit, nicht Preis |
| K9 | **Der Altwagenbesitzer mit Wunschpreis** | nennt den Wert seines Autos, bevor er nach dem neuen fragt | überschätzt den Restwert systematisch [58] C | Den Altwagen klein reden. Besser: getrennt rechnen und offenlegen |
| K10 | **Der Barzahler** | bringt oder verspricht Bargeld, erwartet Rabatt dafür | erwartet bis 5 % (R1 [Q32]) | Den GwG-Aufwand ab 10.000 € unterschätzen [47] A |
| K11 | **Der Händlerkollege** | kennt Einkaufspreise, fragt nach dem Netto | will den Einkaufs-, nicht den Endkundenpreis | Ihn wie einen Endkunden behandeln |
| K12 | **Der Reklamationsroutinier** | fragt früh nach Rückgabe und Kulanz | nutzt Gewährleistung und Kulanz offensiv | Vage Zusagen. Kulanz ist freiwillig und ohne Rechtsanspruch [62] C |
| K13 | **Der Erlebnisorientierte** | reagiert auf Optik, Farbe, Sound, Ausstattung | laut Typologie der häufige GW-Käufer [1a] B | Ihn mit Technikdaten erschlagen |
| K14 | **Der Scheckheft-Pflichtbewusste** | fragt zuerst nach Historie und Wartung | will Lückenlosigkeit | Lücken überspielen – siehe E10 [30] C |
| K15 | **Der Zeitknappe** | „Ich habe 20 Minuten", will heute abschließen | hohe Abschlusswahrscheinlichkeit, kurze Geduld | Den vollen Prozess durchziehen und ihn damit verlieren |

---

## 5. Wann Verkäufer ein Geschäft ablehnen

**Ehrlich:** Zu Händlern, die Kunden gezielt ablehnen, wurde **keine** Quelle gefunden (L6). Belegt sind nur Warnzeichen
und zwei konkrete Gründe.

| Grund | Belegtes Warnzeichen / Pflicht | Quelle |
|---|---|---|
| **Zahlungs- und Geldwäscherisiko** | Barzahlung ≥ 10.000 € löst Identifizierungs- und Sorgfaltspflichten aus; viele Händler lehnen deshalb ganz ab; Aufsplittung zu beachten | [47] A, [49] C |
| **Betrugsverdacht beim Zukauf** | Kontakt nur per E-Mail, Anbieter schwer erreichbar, Preis deutlich unter Markt, keine Besichtigung, kein oder falsches Impressum, Verkäufer im Ausland | [57] C, [56] A |
| **Datenabschöpfung** | „Interessenten", die nur Name, Anschrift, Versicherungsdaten erfragen; Aufforderung zu Ausweiskopien | [57] C, [56] A |
| **Kostenpflichtige Fake-Fahrzeugberichte** | Interessent verlangt einen Bericht von einer unseriösen Seite | [59] B |
| **Unrentabler Kunde** | **nicht belegt** – kein Beleg, dass deutsche Händler aus Rentabilitätsgründen absagen | – |

Eine Quelle hält ausdrücklich fest, dass die **Mehrheit der Interessenten seriös** ist und Ablehnung nur bei konkreten
Warnzeichen sinnvoll ist, nicht pauschal [60] C. **Wie** abgelehnt wird, ist nirgends dokumentiert.
**Vorschlag (Claude):** drei Stufen – (a) Bedingung stellen („nur mit Finanzierung", „nur Überweisung", „nur mit
Vereinbarung"), (b) sachlich absagen, (c) Hausverbot. Jede Stufe kostet Reputation, (c) am meisten; (a) ist fast immer
die wirtschaftlich richtige.

---

## 6. Inzahlungnahme

### 6.1 Wie der Händler bewertet und welche Spielräume er hat

Aus R2 §9 (gilt weiter): Der Händler **muss nicht** in Zahlung nehmen und keinen bestimmten Preis zahlen; der Preis
hängt am Verhandlungsgeschick. Kalkuliert werden Wertverlust bis zum Wiederverkauf, Standkosten, Instandsetzung und
Handelsspanne. **Jeder vierte Händler** hat Probleme bei der Preisfindung (DEKRA), obwohl Kunden die Inzahlungnahme
wichtig ist. R11 ergänzt die Abschlagshöhe – mit **Widerspruch W3**:

| Angabe | Quelle | Stufe |
|---|---|---|
| Angebot typisch **80–90 %** des Privatmarktwerts | [42] (Autohaus) | C |
| Angebot oft **20–30 % unter** Marktwert | [63] (Ankaufdienst) | C |
| Bei Fahrzeugen um 3.000 € oft **etwa die Hälfte** des Werts | R2 [58] | B |

**Auflösung (Vorschlag):** Die drei Angaben widersprechen sich nur scheinbar – sie beschreiben verschiedene Preisbänder.
Aufbereitung (250–750 €), Standkosten (25–30 €/Tag) und Gewährleistungsrücklage sind **absolute** Beträge: bei einem
3.000-€-Auto die halbe Marge, bei einem 30.000-€-Auto Kleingeld. Für das Spiel also **eine Formel, kein Prozentsatz**:
`Angebot = Marktwert − (Aufbereitung + erwartete Standkosten + Gewährleistungsrücklage + Zielrohertrag)`. Das ergibt
automatisch 10–20 % Abschlag oben und bis 50 % unten. Die von Händlern genannte Begründung deckt sich damit:
Aufbereitung, Gewährleistungsrücklagen, Marge, Lagerhaltung [42][63] C.

### 6.2 Warum Kunden den Wert ihres Autos überschätzen

Eine Studie, die genau diese Abweichung beziffert, wurde **nicht** gefunden (L4). Die nächstliegenden Zahlen:

| Befund | Zahl | Quelle |
|---|---|---|
| Autobesitzer unterschätzen die **Gesamtkosten** ihres Pkw systematisch | um ca. **221 €/Monat**; die Schätzung entspricht nur **52 %** der tatsächlichen Kosten | [64] A (RWI / Uni Mannheim / Yale, in *Nature*) |
| Anteil, der den Wertverlust überhaupt mitrechnet | **29 %** | [64] A |
| Wertverlust als größter Einzelposten | ungenutztes Auto ca. **4.401 €/Jahr**, davon größter Anteil Wertverlust | [65] B (Carwow-Analyse) |
| Unsicherheit beim Verkauf | **17 %** von über 1.100 Befragten fürchten, keinen angemessenen Preis zu erzielen | [65] B |
| Zweifel am Wiederverkaufswert | **72 %** der Autokäufer | [61] B (DAT) |
| Direkte Aussage | „Viele Autobesitzer überschätzen den verbliebenen Wert ihrer Gebrauchtwagen" und glauben kaum, wie wenig er noch wert ist | [58] C |

**Einordnung:** *Dass* Kunden überschätzen, ist belegt (Stufe C direkt, Stufe A indirekt über den nicht mitgerechneten
Wertverlust). *Wie stark*, ist nicht belegt. **Schätzung (Claude):** Kundenerwartung **10–30 % über** dem realistischen
Händlereinkaufspreis, unter 4.000 € bis zu **100 %** darüber – weil dort der absolute Kostenblock durchschlägt.

### 6.3 Wie das Gespräch läuft

Belegte Praxis: Der Händler umrundet das Auto und notiert jeden Kratzer, um den Ankaufspreis zu begründen [42] C; die
Bewertung findet idealerweise **vor** dem Zahlengespräch statt [4] C; der „silent walk around" ist dokumentierte
Trainingspraxis [5] C. Die Kopplung ist die eigentliche Verhandlungsfalle, und beide Seiten kennen sie: Händler locken
mit hohem Nachlass auf das neue Fahrzeug, zahlen aber wenig für das alte – oder umgekehrt, bei hohem Altwagenpreis gibt
es nicht alle Rabatte [66] C. Käuferratgeber empfehlen daher ausdrücklich, **beide Preise getrennt** zu verhandeln und
vorher den Marktwert über Online-Bewertung, Inseratsmedian und ein zweites Händlerangebot zu kennen [42][66] C. Dass
eine Bewertung **schriftlich** fixiert sein muss, zeigt ein Forenfall, in dem ein Händler den Altwagenwert nach
Vertragsabschluss nachträglich deutlich senkte [67] C (Einzelfall, ohne rechtliche Einordnung).

---

## 7. Finanzierung

**Für Deutschland gilt R2 §10:** Finanzierung läuft fast immer über Händler- oder Herstellerbank; die Bank zahlt
**Provision an den Verkäufer**, das Autohaus kann einen Herausgabeanspruch haben. Drei-Wege-/Vario-Finanzierung ist eine
Ballonfinanzierung; die Gesamtkosten liegen meist **über** dem klassischen Ratenkredit (Beispiel 26.320 € gegen
26.028 €). Die **Provisionshöhe je Vertrag ist nicht belegt**; R2 schätzt 200–600 € je finanziertem Fahrzeug, einmalig
beim Abschluss, nie laufend.

**R11 ergänzt die Größenordnung – aus den USA, und das ist der entscheidende Vorbehalt:**

| Kennzahl (USA, Franchise-Händler) | Wert | Quelle |
|---|---|---|
| F&I-Rohertrag je verkauftem Fahrzeug (börsennotierte Gruppen) | **2.515 $** (Q1 2025), **2.534 $** (Q3 2025, +5,2 % z. Vj.) | [68] B |
| Spanne gut geführter Einzelbetriebe | **1.800–2.800 $** | [69] C |
| Anteil der Zinsmarge („rate markup") am F&I-Ertrag | **60–70 %** | [70] C |
| Zielwerte Durchdringung: Garantieverlängerung (VSC) / GAP bei finanzierten Geschäften | **40–60 %** / **70–80 %** | [70] C |
| Tatsächliche VSC-Durchdringung Q4/2025 | **45 %**, je Vertrag typisch **1.100–1.400 $+** Rohertrag | [70] C |

**Widerspruch W6:** Die Werte stammen aus unterschiedlichen Erhebungsbasen (Durchschnitt börsennotierter Gruppen gegen
Einzelbetrieb) und sind nicht direkt vergleichbar; mehrere Quellen verkaufen F&I-Schulungen, eine weist selbst auf
inkonsistente Datumsangaben hin.

**Warum das zählt – und wo die Leitplanke liegt.** Die US-Zahl ist **größer als der deutsche Fahrzeug-Rohertrag**; würde
man sie übernehmen, kippte die Wirtschaft Richtung „nur noch Finanzierung verkaufen". Es bleibt bei **200–600 € je
Vertrag, einmalig** *(Schätzung R2)*. Die US-Struktur ist trotzdem nutzbar: Finanzierung ist nicht nur Provision, sie
verändert das **Kaufverhalten** (Ratenkäufer K2) und eröffnet Zusatzprodukte (Garantieverlängerung), die gleichzeitig
das eigene Gewährleistungsrisiko senken. Rechtlicher Haken fürs Spiel: Händlerfinanzierung erzeugt ein **14-tägiges
Widerrufsrecht**, das den Kaufvertrag mit erfasst [27] B – ein finanzierter Verkauf ist zwei Wochen lang **nicht sicher**.

---

## 8. Die andere Seite: was Käuferratgeber empfehlen

Eine offizielle Gebrauchtwagen-Checkliste von Stiftung Warentest oder Verbraucherzentrale war über die Suche **nicht**
erreichbar; die Linie der Käuferseite lässt sich aus ADAC-Material, einer Stiftung-Warentest-Meldung und
Verbraucherpresse zusammensetzen.

| Empfehlung an Käufer | Quelle |
|---|---|
| Marktpreise auf mehreren Portalen vergleichen, realistische Spanne notieren | [18][19] C |
| Mängel als Hebel sammeln: Verschleiß an Lenkrad und Sitzen, Kratzer, Rost, defekte Scheinwerfer; Modellschwächen vorher recherchieren | [18][19] C |
| Unabhängige Prüfung: ADAC-Gebrauchtwagencheck ca. **100–150 €**, liefert Einschätzung von Technik, Zustand, realistischem Marktwert | [18] C |
| **Nur bei Tageslicht und trockenem Wetter** besichtigen | [31] C, [71] B |
| Inseratsfloskeln misstrauen: „läuft einwandfrei", „gepflegter Zustand" ohne Servicehistorie | [71] B |
| FIN am Fahrzeug muss mit den Papieren übereinstimmen; frische HU-Plakette sagt nichts über Unfall oder echte Laufleistung | [71] B |
| Händler erkennen, die als Privatverkäufer auftreten (rote Kennzeichen, Verkäufer nicht im Brief) | [71] B |
| Probefahrt **selbst** fahren, mind. 30 Minuten, gemischte Strecke | [31] C |
| Zusagen wie „unfallfrei" **schriftlich** in den Vertrag; Haftungsausschluss schützt bei arglistigem Verschweigen nicht | [29] C |
| **Mehrfach nachfragen** – die zweite Nachfrage lohnt sich, auch wenn nur 13 % nachgeben | [15][16] A/B |
| Wenn der Preis nicht mehr sinkt: nach Extras fragen (Inspektion, Zulassung, Garantieverlängerung, Winterräder) | [19][23][28] C |
| Bei Inzahlungnahme beide Preise getrennt betrachten, mehrere Angebote einholen | [42][66] C |
| Monatsrate sagt nichts über die wahren Finanzierungskosten | [72] C |

**Fehler, die Käufer laut denselben Quellen machen:** emotional oder beleidigt reagieren; nur auf Vergleichspreise
pochen, ohne konkrete Mängel zu nennen; einen ausgehandelten Preis wieder infrage stellen [18] C; den Kaufvertrag
unterschreiben, ohne alle Details zu prüfen, obwohl er über die Durchsetzbarkeit von Ansprüchen entscheidet [72] C;
vage Reparaturauskünfte („die Werkstatt hat das gemacht") ohne Rechnung akzeptieren [28a] B.

> **Warnhinweis zu einer verbreiteten Zahl:** „47 % aller Käufer erzielen keinen einzigen Euro Nachlass" stammt aus
> einem Autohaus-Blog, ist **nicht belegt** und widerspricht dem ADAC-Befund von fast 90 % [15]. Nicht verwenden.

---

## 9. Was im Verkauf schiefgeht

| Thema | Belegter Inhalt | Quelle |
|---|---|---|
| **Reklamationsschwerpunkt** | technische Mängel dominieren klar, dann verschwiegener Unfallschaden; falscher Gesamtkilometerstand mit 26 von 1.980 Fällen (≈ 1,3 %) fast bedeutungslos | R2 §18 |
| **Kein Rückgaberecht** | kein allgemeines Rücktrittsrecht; lässt ein Händler die Rückgabe zu, ist das meist nur Kulanz | [27] B, [31] C |
| **Kulanz ist freiwillig** | „kein rechtlicher Anspruch, sondern eine freiwillige Leistung ohne rechtlichen Grund" – grundsätzlich kein Anspruch darauf | [62] C |
| **Kulanz kann zurückgezogen werden** | dokumentierter Fall: Autohaus widerrief eine bereits zugesagte Kulanzleistung nach Abrechnung | [62] C |
| **Rat an Kunden** | Kulanzzahlung erst annehmen, wenn klar ist, dass kein Folgeschaden vorliegt | [62] C |
| **Nacherfüllung vor Rücktritt** | Anspruch auf Nachbesserung; Rücktritt regelmäßig erst, wenn die Nachbesserung zweimal verweigert bzw. fehlgeschlagen ist | [62] C |
| **Rücknahme „aus Kulanz"** | auch die freiwillige Rücknahme hat prozessuale Folgen (einheitlicher Erfüllungsort, § 29 ZPO) | [73] B |
| **Rückabwicklung als Alltag** | eigener Verbandsleitfaden des Kfz-Gewerbes zur Rückabwicklung | [74] A |
| **Verschwiegener Unfall** | Pauschalhinweis genügt nicht; Schaden über Bagatellniveau macht das Auto zum Unfallwagen (nicht behebbarer Sachmangel) | R2 §2 |
| **Schlechte Bewertungen** | **keine Quelle gefunden** – wie Händler auf negative Google-Bewertungen reagieren, ist nicht belegbar (L8) | – |

**Spielrelevante Kernlehre:** Der Fehler passiert im **Gespräch** (etwas verschwiegen, etwas vage zugesagt), die Rechnung
kommt **Wochen später** als Reklamation, Kulanzkosten und Reputationsverlust. Genau diese Verzögerung fehlt den
Vorbildern und ist nach R6 deren größte Lücke.
