# R11 – Wie ein Autoverkauf in der Praxis wirklich abläuft

**Stand:** 2026-11-27. **Auftrag:** Vertiefung zur verbindlichen Inhabervorgabe **V9** („Das Verkaufen muss realistischer
gestaltet werden, auch das Verhandeln") aus `docs/INHABER-VORGABEN.md`. Grundlage für das späte Kapitel **K2**.

**Zweck:** So genau beschreiben, wie ein Gebrauchtwagenverkauf im Autohaus tatsächlich abläuft, dass daraus ein
Spielsystem gebaut werden kann, in dem sich jedes Gespräch wie ein echtes anfühlt – statt wie ein Schieberegler oder ein
Ja/Nein-Rätsel.

## 0. Methodik, Belegstufen und harte Grenzen

**Erhebung:** 25 WebSearch-Anfragen (deutsch und englisch, überwiegend `mode: extended`) am 2026-11-27. Direkte
Seitenabrufe waren in dieser Umgebung nur zu `store.steampowered.com` und `api.steampowered.com` erlaubt; alle übrigen
Angaben stammen daher aus den Suchergebnissen und ihren Zitatausschnitten, nicht aus dem Volltext der Seiten. Wo das die
Aussagekraft begrenzt, steht es dabei.

**Belegstufen:** **A** = Primärquelle (Gesetz, Gericht, Behörde, Verband, Studie, Musterformular eines Verbands) ·
**B** = seriöse Sekundärquelle (Fachpresse, große Verbraucherorganisation, Hochschulveröffentlichung) · **C** =
Ratgeber-, Anbieter-, Trainer- oder Forenquelle mit Eigeninteresse oder ohne Datenbasis.

**Vier Grenzen, die man beim Lesen mitdenken muss:**

1. **Der deutsche Autohandel veröffentlicht seinen Verkaufsprozess nicht.** Bereits R2, Abschnitt 14 stellte fest: Es
   gibt **keine autohausspezifische Prozessquelle**. R11 bestätigt das. Der detaillierte Schritt-für-Schritt-Ablauf
   stammt daher aus zwei Richtungen: deutschen Verkaufsratgebern (Phasenmodelle, Stufe C) und **US-amerikanischen
   Händlerquellen** („road to the sale", Stufe C), die den Prozess sehr genau beschreiben, aber einen anderen Markt,
   ein anderes Recht und eine andere Verkaufskultur abbilden. Jede Übernahme ist gekennzeichnet.
2. **Verkaufstrainer-Literatur ist Werbung für Seminare.** Die Techniken sind real und branchenüblich, die Wirkungs-
   behauptungen („funktioniert immer") sind nicht belegt. Keine der gefundenen deutschen Quellen zur Einwandbehandlung
   hat eine Datenbasis.
3. **Die Wortlaute der Kundeneinwände in Abschnitt 3 sind zum großen Teil meine Formulierung eines belegten Musters.**
   Belegt ist jeweils, dass dieser Einwandtyp existiert und wie er behandelt wird; der konkrete deutsche Satz ist
   Formulierung (Claude) und als solche gekennzeichnet. Das ist für ein Spiel das Richtige – wir brauchen spielbare
   Sätze, keine Zitatsammlung –, darf aber nicht als Quellenaussage gelesen werden.
4. **Die einzige belastbare Zahl zur Verhandlungspraxis in Deutschland ist ein ADAC-Test – und der betraf Neuwagen.**
   Das ist der wichtigste Einzelfund dieser Recherche (Abschnitt 2.4) und zugleich die wichtigste Einschränkung.

**Was R11 ausdrücklich nicht liefert:** Rechtsrat. Die Rechtsangaben wiederholen und verdichten R2; bei Widerspruch gilt
R2.

---

## 1. Der vollständige Ablauf aus Händlersicht

### 1.1 Übersicht mit typischen Zeiten

Die Spalte „Zeit" ist, wo nicht anders vermerkt, **Schätzung (Claude)** aus den belegten Einzelangaben – eine Quelle, die
die Dauer der Schritte im deutschen Autohaus misst, wurde nicht gefunden (Lücke L3).

| # | Schritt | Zeit | Belegt / Herkunft |
|---|---|---|---|
| 1 | **Erstkontakt** (Portalanfrage, E-Mail, Telefon, Laufkundschaft) | Antwort **unter 60 Min** als Zielwert; Branchenrealität **9–12,5 Arbeitsstunden** | [34] C Ziel, [33] C zitiert Iskander-Studie |
| 2 | **Empfang und Beziehungsaufbau** | 2–5 Min | [5][7] C (US: „meet and greet", gilt als der am häufigsten übersprungene Schritt) |
| 3 | **Bedarfsermittlung** | 10–20 Min, Kunde redet ca. **70 %** der Zeit | [24] C Redeanteil, [22][25][26] C Fragengruppen |
| 4 | **Fahrzeugpräsentation und Unterlagen** | 10–25 Min | [5][10] C („walk-around"), R2 §7 ZB I/II, Serviceheft |
| 5 | **Probefahrt** | **30–60 Min** (andere Quellen: mind. 45, mind. 30) | [15] B, [17] C, [49] C |
| 6 | **Inzahlungnahme-Bewertung vor Ort** | 15–30 Min | [28] C Rundgang „jeder Kratzer"; [5][9] C US: Bewertung **vor** dem Zahlengespräch |
| 7 | **Preisgespräch** | 10–40 Min, bis zu **3 Nachfragerunden** | [18][19][20][21] A/B ADAC-Stufenbefund |
| 8 | **Finanzierung und Zusatzprodukte** | 20–45 Min | R2 §10; [41][42][43] B/C (US-Benchmarks) |
| 9 | **Vertrag und Abschluss** | 20–40 Min | [51][52] B Anzahlung, Finanzierungsvorbehalt |
| 10 | **Übergabe** | 30–60 Min (nur belegte Zahl: 15–20 Min, aber aus dem Mietwagenbereich) | [47] C, [45][46] C Umfang |
| 11 | **Nachbetreuung, Bewertung, Gewährleistungsfall** | Tage bis 24 Monate | R2 §2, §18; Lücke L7 |

**Summe eines vollständigen, erfolgreichen Gesprächs: grob 2,5 bis 4,5 Stunden**, verteilt auf oft zwei Besuche
*(Schätzung Claude aus den Zeilen oben)*. Das ist für das Spiel die zentrale Zahl: Ein Verkauf ist kein Klick, er ist ein
**Nachmittag**. Damit wird Zeit zur eigentlichen Ressource – genau wie in R2 §16, wo die Standzeit, nicht der Aufschlag,
der größte Kostenblock ist.

### 1.2 Die Schritte im Einzelnen

**1 Erstkontakt.** Vier Kanäle mit unterschiedlichem Charakter. Die Portalanfrage ist der Massenkanal: mobile.de bewirbt
eigene Lead-Werkzeuge mit dem Argument, kürzere Reaktionszeit erhöhe die Abschlussquote „erfahrungsgemäß spürbar"
[31] C – eine Werbeaussage ohne Zahl. Belastbarer ist der Negativbefund: Nach einer von einem Anbieter zitierten
Iskander-Studie brauchen deutsche Autohändler im Schnitt **9 bis 12,5 Arbeitsstunden** für die Antwort auf eine
Kundenanfrage [33] C; die Studie selbst war nicht auffindbar. mobile.de gibt an, **45 Prozent** aller schriftlichen
Antworten entstünden inzwischen über seine KI-Funktion [32] B. Telefonanfragen sind heißer, aber flüchtig;
Laufkundschaft ist der einzige Kanal, bei dem alle Schritte 2–10 an einem Tag möglich sind.
**Spielrelevant:** Der Kanal bestimmt, wie viel der Spieler schon weiß, bevor der Kunde da ist.

**2 Empfang.** US-Quellen nennen dies einen der wichtigsten und meist übereilten Schritte [5] C. Deutsche Ratgeber
beginnen die Phasenkette mit „Begrüßung und Aufbau einer Beziehung" [4] C. Mehr ist nicht belegt.

**3 Bedarfsermittlung.** Hier ist die Quellenlage am besten, weil allgemeine Verkaufsliteratur sie ausführlich behandelt.
Belegte Struktur: offene Einstiegsfrage → Ist-Situation → Problem- und Schmerzfragen → Soll- und Wirkungsfragen →
Priorisierungs- und Entscheidungsfragen; geschlossene Fragen erst am Ende zur Bestätigung [22] C. Faustregel: Der Kunde
redet **70 Prozent** der Zeit [24] C. Warnung zur Formulierung: „Warum?" kann vorwurfsvoll klingen, „Was war der Grund
dafür?" wirkt freundlicher [24] C. **Autospezifisch** nennt eine Quelle vier Themenfelder: aktuelles Fahrzeug
(Alter, Ausstattung), Wunschfahrzeug (Modell, Motorisierung), Person und Kaufmotive, Kaufprozess (Liefertermin,
Entscheidungszeitpunkt) [25] C. Eine Autohaus-Quelle empfiehlt als Einstieg drei Fragen: welches Fahrzeug interessiert,
wann soll gekauft werden, gibt es ein Budget [3] C.
**Kaufsignale, an denen Praktiker einen echten Interessenten erkennen:** ein konkretes Fahrzeug, ein Zeitpunkt,
Inzahlungnahme, Finanzierungsfragen, Probefahrtwunsch [30] C.

**4 Präsentation und Unterlagen.** Der „walk-around" gilt in US-Quellen als der Schritt, der „Preisjäger von Käufern
unterscheidet" [10] C. Für den deutschen Gebrauchtwagen sind die Unterlagen das eigentliche Argument (R2 §7, §8):
Zulassungsbescheinigung I und II, HU-/AU-Prüfbericht, Serviceheft, Reparaturrechnungen, ggf. Gutachten. Belegt ist, dass
das **Fehlen** des Original-Schecksheftes beim Händler **hinweispflichtig** ist – sonst liegt ein Mangel vor [44] C.

**5 Probefahrt.** Dauer: keine gesetzliche Vorgabe [16] B; Empfehlungen 30–60 Min auf verschiedenen Straßentypen [16] B,
mindestens 45 Min [17] C, mindestens 30 Min [48] C. Absicherung beim Händler: Probefahrzeuge sind in der Regel über das
Autohaus versichert, oft mit spürbarer Selbstbeteiligung [15] B. Nach herrschender Auffassung gilt eine stillschweigende
Haftungsfreistellung; bei **leichter** Fahrlässigkeit reguliert die Vollkasko des Händlers [49] C, und der Fahrer haftet
in der Regel nicht, sofern er nicht ausdrücklich auf ein volles Haftungsrisiko hingewiesen wurde [16] B.
**Widerspruch W2** zur Höhe der Selbstbeteiligung: „wenige hundert bis über 1.000 €" [15] B gegen „meist 1.000 bis
2.000 €" [17] C. Die **Probefahrtvereinbarung** ist nicht vorgeschrieben, aber übliche Absicherung [50] C; typischer
Inhalt: Fahrer- und Fahrzeugdaten, Zeitraum, Route, Hinweis auf Versicherung und Selbstbeteiligung, Haftungsregelung,
beide Unterschriften; Führerschein- und Ausweisdaten unterliegen der DSGVO [50] C. Im Privatverkauf ist das Risiko
höher: Das ADAC-Muster lässt den Probefahrer Selbstbeteiligung **und Rückstufungsschaden** ersetzen [14] A.

**6 Inzahlungnahme vor Ort.** Siehe Abschnitt 6. Wichtig für den Ablauf: US-Praxis bewertet den Altwagen **vor** dem
Zahlengespräch, damit am „desk" mit einer echten Zahl statt einer Schätzung gearbeitet wird [5] C. Eine
Trainingsunterlage beschreibt einen **„silent walk around"**: Der Verkäufer umrundet den Altwagen, ohne zu sprechen
[8] C. Der deutsche Ratgeber beschreibt dasselbe aus Kundensicht: „Sie umrunden Ihr Auto und notieren jeden Kratzer"
[28] C.

**7 Preisgespräch.** Siehe Abschnitt 2.

**8 Finanzierung.** Siehe Abschnitt 7.

**9 Vertrag.** Es gibt **kein allgemeines Rücktrittsrecht** beim Autokauf [35] B. Eine verbindliche Bestellung mit
Auftragsbestätigung ist in der Regel ein wirksamer Kaufvertrag nach § 433 BGB; eine geleistete Zahlung ist dann
**Anzahlung** auf den Kaufpreis, keine Reservierungsgebühr [51] B. Eine **Reservierungsgebühr** vergütet eine gesonderte
Leistung und ist nur geschuldet, wenn sie wirksam vereinbart wurde [52] C. Ein **Finanzierungsvorbehalt** muss aus dem
Vertrag oder einer eindeutigen Nebenabrede hervorgehen; fehlt er, begründet eine gescheiterte Finanzierung für sich
genommen keinen Rücktritt [52] C. Wird die Finanzierung **beim Händler** abgeschlossen, liegen verbundene Verträge vor
und es gilt ein **14-tägiges Widerrufsrecht**, das den Kaufvertrag mit erfasst [35] B – bei Finanzierung über eine
fremde Bank nicht.

**10 Übergabe.** Pflichtumfang: ZB I und II, gültiger HU-/AU-Prüfbericht, Serviceheft, **alle** Schlüssel [45] C.
Zahlung vor Herausgabe von Papieren und Schlüsseln [46] C. Ein **Übergabeprotokoll** ist nicht vorgeschrieben, verhindert
aber Streit; Inhalt: Datum, Uhrzeit, Kilometerstand, Schlüsselzahl, bekannte Mängel, beidseitige Unterschrift [46][47] C.
Zugesagte Nacharbeiten gehören **mit Termin** schriftlich in die Unterlagen [47] C.

**11 Nachbetreuung.** Zur Praxis des Nachfassanrufs und der Bewertungsbitte wurde **keine** Quelle gefunden (Lücke L7).
Belegt ist nur der Pflichtteil: Sachmängelhaftung, Reklamation, Schiedsstelle (R2 §2, §18).

### 1.3 Welche Schritte über Abschluss oder Absage entscheiden

Eine Quelle, die den Beitrag einzelner Schritte zur Abschlussquote **misst**, existiert für Deutschland nicht (Lücke L2).
Die folgende Gewichtung ist **Schätzung (Claude)**, begründet aus den belegten Einzelbefunden:

| Rang | Schritt | Begründung aus den Quellen |
|---|---|---|
| 1 | **Bedarfsermittlung** | Ohne Kaufmotiv kein Argument; alle Phasenmodelle setzen sie vor die Präsentation [4][22][25] |
| 2 | **Reaktionszeit beim Erstkontakt** | Der größte belegte Schwachpunkt der Branche: 9–12,5 Arbeitsstunden gegen Zielwert 60 Minuten [33][34] |
| 3 | **Probefahrt** | Einziger Schritt, der Begeisterung erzeugt, und der einzige, der Mängel hörbar macht [16][49] |
| 4 | **Unterlagen und Historie** | Fehlendes Scheckheft ist hinweispflichtig [44]; „unfallfrei" ohne Beleg ist Streitquelle [43] |
| 5 | **Inzahlungnahme** | Kunden ist sie wichtig (DEKRA-Umfrage, R2 §9); jeder vierte Händler hat Probleme bei der Preisfindung |
| 6 | **Preisgespräch** | Entscheidet über die Marge, aber selten über das Ja: fast 90 % bekommen ohnehin etwas [18][19] |

---

## 2. Verhandlungspraxis

### 2.1 Wer nennt zuerst eine Zahl – und warum

Beim Gebrauchtwagen nennt in Deutschland faktisch **der Händler zuerst**, weil das Inserat den Preis trägt. Ein
Verhandlungsratgeber empfiehlt genau das auch ausdrücklich: Der Händler soll zuerst den Preis nennen [38] C.

Die Forschung stützt den Vorteil des ersten Angebots. Galinsky und Mussweiler (2001, „First Offers as Anchors") ließen
MBA-Studierende über den Verkauf einer fiktiven Pharmafabrik verhandeln: Gab die **Käuferseite** das erste Gebot ab,
lag der Einigungspreis im Schnitt bei **19,7 Mio. $**; gab die **Verkäuferseite** das erste Gebot ab, bei **24,8 Mio. $**
[23] B. Northcraft und Neale (1987) zeigten, dass selbst erfahrene Immobilienmakler Objekte höher bewerteten, wenn ihnen
vorher ein hoher Anker genannt wurde [53] C. Loschelder, Stuppi und Trötschel (2014) fanden, dass **Präzision** die
Ankerwirkung verstärkt [53] C. Gegenregel aus derselben Literatur: Wer selbst keine Vorstellung vom angemessenen Preis
hat, sollte das erste Angebot der Gegenseite überlassen [37] B.

Ein weiterer Befund ist für das Spiel wichtiger als die Ankerzahlen selbst: Verhandler beurteilen ihren Erfolg
**subjektiv** daran, wie weit sie sich von der Ausgangsforderung der Gegenseite entfernt haben, nicht am objektiven
Ergebnis [39] C. Das heißt: Ein Kunde, der 400 € von 18.400 € heruntergehandelt hat, ist zufriedener als einer, der
18.000 € als Festpreis zahlt – bei identischem Ergebnis für beide.

> **Achtung, Werbezahl:** Ein Verhandlungsportal behauptet, der Ankereffekt verzerre Ergebnisse „um 30 bis 50 Prozent".
> Das ist durch keine Primärstudie belegt und nicht zu übernehmen.

### 2.2 Übliche Verhandlungsspannen beim Gebrauchtwagen

Die Quellen widersprechen sich erheblich (**Widerspruch W1**):

| Angabe | Quelle | Stufe |
|---|---|---|
| **5–10 %** gut verhandelbar beim Händler, Einzelfälle bis **15 %** | [29] C | C |
| **5–15 %** beim Gebrauchtwagen | [27] C | C |
| **2–6 %** vom Inserat als Normalfall, **8–10 %** als Ausnahme | R1 §3.6 *(Schätzung, aus Rohertrag und Rendite abgeleitet)* | – |
| „bis 30 %" plus „Barzahlungsrabatt bis 15 %" | R1 [Q30] | C, **unglaubwürdig** |
| Barzahlungsrabatt konservativ **bis 5 %** | R1 [Q32] | C |

**Auflösung:** Die hohen Prozentangaben sind mit der belegten Branchenrendite von 1,1 % (R2 §16) und dem Rohertrag unter
7 % des Verkaufspreises nicht vereinbar. Für das Spiel bleibt die R1-Schätzung **2–6 % Normalfall, bis 10 %
Ausnahme** maßgeblich; die 10–15-%-Angaben beziehen sich erkennbar auf Standfahrzeuge und Sonderlagen. Belegt ist
außerdem: Steht ein Fahrzeug länger, ist mehr drin [29] C, und ein Forenbefund sagt umgekehrt, bei frisch eingestellten
Fahrzeugen sei der Listenpreis „relativ wenig verhandelbar" [39a] C.

### 2.3 „Letzter Preis" und Festpreis-Strategie

Der Festpreis ist real, nicht nur Behauptung: Ein Ratgeber hält fest, manche Angebote seien als Festpreis deklariert und
„da ist oft wirklich keine Luft"; dann lohne es, nach kostenlosen Extras zu fragen oder weiterzusuchen [36] C. Foren-
beiträge stützen die Begründung: Der Markt ist „transparent wie nie zuvor", überhöhte Listenpreise sind seltener
geworden, und Werkstatt-, Personal- und Platzkosten müssen gedeckt sein [39a][40] C. Ein Forenhinweis ist für die
Spielwirtschaft wichtig: Die DAT- und Schwacke-Zahlen, die Kunden zitieren, sind **Händlereinkaufspreise**, nicht
Verkaufspreise [40] C.

**Spielfolgerung:** „Festpreis" muss ein **wählbarer Betriebsstil** sein, nicht eine Schwäche – mit höherer
Absagequote, aber kürzeren Gesprächen, besserer Reputation bei ehrlichkeitsorientierten Kunden und voller Marge.

### 2.4 Der stärkste belegte Befund: die Stufen der Nachfrage (ADAC)

Der ADAC hat Testkäufe mit Verkaufsgesprächen durchgeführt und die Wirkung **mehrfachen Nachfragens** gemessen:

| Stufe | Ergebnis | Quelle |
|---|---|---|
| Ohne besondere Verhandlungstricks | in **fast 90 %** der Gespräche gab es einen Rabatt | [18] A, [19][20] B |
| **Zweite** Nachfrage | nur noch **13 %** der Verkäufer gaben weiteren Nachlass; Beträge kleiner | [20] B |
| **Dritte** Nachfrage | nur noch **6 %** | [20] B |
| Ausreißer nach oben | bei einem BMW-Händler senkte die zweite Nachfrage den Preis im Schnitt um **über 700 €**; bei einem Renault-Händler gab es **erst** auf die zweite Nachfrage überhaupt Rabatt | [20] B |
| Wo der Nachlass entsteht | die größten Nachlässe kamen meist beim **ersten Angebot oder der ersten Nachfrage** | [20] B |

**Widerspruch W5 (Methodik):** Eine Quelle spricht von **100 Verhandlungsgesprächen für zehn Modelle** [19] B, die
ADAC-Pressemeldung von **14 online vorkonfigurierten Fahrzeugen mit acht Gesprächen je Modell** [18] A – das wären 112.
**Wichtigste Einschränkung: Der Test betraf Neuwagen, nicht Gebrauchtwagen.** Die Stufenlogik (viel beim ersten Mal,
wenig beim zweiten, fast nichts beim dritten) ist dennoch der am besten belegte Verhandlungsbefund dieser Recherche und
für das Spiel direkt verwendbar – mit vertauschten Rollen, weil im Spiel der **Kunde** nachfragt.

### 2.5 Verhandeln über Zugaben statt über den Preis

Das ist der von V9 geforderte Kern – und er ist gut belegt. Begründung aus den Quellen: Der Händler ist beim Preis
manchmal tatsächlich am Limit, und Zugaben kosten ihn **oft weniger, als sie dem Käufer bringen** [26a] C.

| Zugabe | Belegter Kundenwert | Quelle |
|---|---|---|
| Kompletter Winterreifensatz | **500–1.000 €** | [43a] C |
| Inspektion beim Markenhändler | „schnell vierstellig" | [26] B |
| Frische HU / neue Prüfplakette | – (Kosten HU ca. 163 €, R2 §6) | [26a][27] C |
| Garantieerweiterung | – | [42a] C |
| Kostenlose Tankfüllung | – | [42a] C |
| Anmeldung/Zulassung durch den Händler | – | [26a] C |
| Kleine Reparaturen, frischer Ölwechsel, Reifen | – | [26a][27] C |
| **Lieferung an die Haustür** | **keine Quelle gefunden** | – |

Alle Quellen betonen: Zugesagte Zugaben **schriftlich in den Kaufvertrag** [42a] C.

### 2.6 Barzahler, Konkurrenzangebote, Abschlusstechniken

**Barzahler.** Der Barzahlungsrabatt ist kleiner als sein Ruf (konservativ bis 5 %, R1 [Q32]). Entscheidend für den
Händler ist nicht der Rabatt, sondern der **Verwaltungsaufwand**: Gewerbliche Kfz-Händler müssen bei Barzahlungen ab
**10.000 €** die Identität feststellen und die Sorgfaltspflichten des GwG erfüllen [54] A; auch wer gar keine Barzahlung
annimmt, muss die Regeln kennen, weil Beträge **aufgesplittet** werden können [54] A, [55] B. Viele Händler lehnen
Barzahlungen über diesem Betrag wegen des Aufwands ganz ab [57] C. Ab **10. Juli 2027** gilt die EU-weite Obergrenze von
10.000 € für gewerbliche Barzahlungen (Art. 80 AMLR); Privatgeschäfte sind ausgenommen [56] B, [58] B.
**Widerspruch W4:** Eine Fachzeitschrift schreibt, im Autohandel seien Identitätsprüfungen **ab 3.000 €** verpflichtend
[59] B, während ein Faktencheck genau diese Behauptung als prüfbedürftig führt [56] B. **Nicht aufgelöst.**

**Konkurrenzangebot.** Die Ratgeberlinie ist einheitlich: den Einwand **öffnen, nicht abwehren** – fragen, womit genau
verglichen wird, weil oft Äpfel mit Birnen verglichen werden [60] C; den Nachlass in einen Euro-Betrag umrechnen und die
Differenz gegen Zusatzleistungen verrechnen [61] C; nicht sofort nachgeben [62] C. Und: Kunden nennen häufig einen
niedrigeren Preis, als sie tatsächlich zu zahlen bereit wären, weshalb man sich nicht vorschnell festlegen soll [63] C.

**Abschlusstechniken und die Grenze zum Aufdringlichen.** Belegte Punkte: Wer sich gedrängt fühlt, verteidigt seine
Entscheidungsfreiheit – **Reaktanz** [64] C. Zu früh zu closen gilt als einer der verbreitetsten Fehler und gefährdet
entstandenes Vertrauen [65] C. Einwände zu überhören ist ein häufiger Fehler; der Abschluss soll sich aus dem
Gesprächsverlauf ergeben, nicht forciert werden [66] C. Die Grenze liegt dort, wo **künstlicher Druck** aufgebaut wird
[67] C. Als sanftere Mittel gelten **Alternativfragen** (Farbe, Servicepaket) und offene Fragen statt Ja/Nein: nicht
„Wollen Sie jetzt kaufen?", sondern „Was brauchen Sie noch, um entscheiden zu können?" [66][68] C. Ausdrücklich
abgelehnt wird **fiktive Dringlichkeit** – besser ein konkreter, nachvollziehbarer Termin [66] C.

Aus Käufersicht beschreiben Verbrauchermedien dieselben Techniken als Tricks: das Gespräch auf die **Monatsrate** statt
den Gesamtpreis lenken ist eine der genannten [70] C, [69] B.

---

## 3. Die häufigsten Kundeneinwände

**Lesehinweis (siehe Abschnitt 0, Punkt 3):** Belegt ist jeweils der **Einwandtyp** und die **Behandlungsmethode**. Der
deutsche Wortlaut in der ersten Spalte ist, außer bei „Zu teuer", „Ich muss darüber nachdenken", „Ich schau mich nur
um", „Ich muss mit meiner Frau reden" und „Woanders ist es billiger", **Formulierung (Claude)** nach belegtem Muster.
Die Spalte „Wirkt / wirkt nicht" ist meine Einordnung aus den Quellen und als Vorschlag zu lesen.

### 3.1 Preis und Geld

| Nr | Einwand (Wortlaut) | Übliche Antwort | Wirkt / wirkt nicht |
|---|---|---|---|
| E1 | „Das ist zu teuer." | Gegenfrage: „Zu teuer im Vergleich zu was?" [71][72] C | **Wirkt**, weil sie klärt, ob ein fremdes Angebot, das Budget oder der erwartete Nutzen gemeint ist. Sofortiger Rabatt wirkt **nicht**: der Kunde wertet den ersten Preis dann als nicht ernst gemeint [71] C |
| E2 | „Geht da nicht noch was?" | Einmal etwas geben oder begründet nichts; bei Wiederholung standhalten | Belegte Grundlage: fast 90 % geben beim ersten Mal, 13 % beim zweiten, 6 % beim dritten Mal [18][20]. Standhalten ist der **Normalfall**, nicht die Ausnahme |
| E3 | „Was ist Ihr letzter Preis?" | Festpreis benennen und mit Kosten begründen, statt eine Zahl zu würfeln | **Wirkt** bei nachprüfbarer Begründung (Standzeit, Aufbereitung, Garantie); wirkt **nicht** als Floskel, weil der Markt transparent ist [39a][40] C |
| E4 | „Bei Barzahlung gibt es doch Rabatt?" | Barzahlung ist kein Vorteil für den Händler, sondern Aufwand (GwG) | Sachlich belegbar [54] A; **wirkt**, weil überprüfbar. Der verbreitete Erwartungswert liegt real bei bis zu 5 % (R1 [Q32]) |
| E5 | „Ich habe online einen 1.500 € günstigeren gesehen." | Öffnen: Ausstattung, Kilometer, Historie, Garantie und Händlerpflichten gegenüberstellen; Differenz in Euro gegen Leistungen rechnen | **Wirkt**, wenn konkret verglichen wird [60][61] C; wirkt **nicht** als bloßes „Das kann nicht sein" |
| E6 | „Die Rate ist zu hoch." | Laufzeit, Anzahlung, Schlussrate verändern – nicht den Preis | **Wirkt** rechnerisch, ist aber die von Verbrauchermedien kritisierte Verschiebung weg vom Gesamtpreis [70] C. Ehrliche Variante: beide Zahlen zeigen |
| E7 | „Ich zahle den Preis, wenn Sie die Winterräder dazugeben." | Annehmen und **Gegenleistung** verlangen (heute unterschreiben, Verzicht auf Nachlass) | **Wirkt** doppelt: Zugabe kostet weniger, als sie wert ist [26a] C, und auf eine Konzession soll eine Gegenkonzession folgen [73][74] B/C |
| E8 | „Warum ist der günstiger als vergleichbare Fahrzeuge?" | Grund offenlegen (Standzeit, Vorbesitzerzahl, Nachlackierung) | **Wirkt**; ein zu niedriger Preis ohne Erklärung ist in Betrugsratgebern ein Warnzeichen [75] C und erzeugt Misstrauen statt Freude |

### 3.2 Zustand, Technik, Historie

| Nr | Einwand (Wortlaut) | Übliche Antwort | Wirkt / wirkt nicht |
|---|---|---|---|
| E9 | „Gab es Unfälle oder Nachlackierungen?" | Vollständig und schriftlich beantworten | **Muss wirken**: Zusagen gehören in den Vertrag, mündlich ist kaum beweisbar; „unfallfrei" wird von Verkäufern oft nur als „kein größerer Schaden" gemeint [43] C, und ein Pauschalhinweis genügt nicht (R2, LG Köln) |
| E10 | „Warum fehlt das Scheckheft?" | Ersatzbelege zeigen; Fehlen offen benennen | Fehlendes Original-Scheckheft ist beim Händler **hinweispflichtig**, sonst Mangel [44] C. Ausweichen wirkt **nicht** |
| E11 | „Ist der Kilometerstand echt?" | Abgleich mit den bei der HU erfassten Ständen und der Historie anbieten | **Wirkt**, weil nachprüfbar (R2 §17). Rund 40 % der Interessenten halten eine Manipulation ohnehin für wahrscheinlich (R2, TÜV Rheinland) |
| E12 | „Wie viele Vorbesitzer hatte er, und wie lange hatten Sie ihn?" | ZB II zeigen; kurze Besitzzeiten erklären | **Wirkt**; auffällig kurze Besitzdauer ist in Käuferratgebern ausdrücklich ein Nachfragepunkt [42] B |
| E13 | „Wie lange steht der schon bei Ihnen?" | Ehrlich antworten; Standzeit nicht als Schwäche, sondern als Grund für den Preis darstellen | Gefährlichster Einwand für die Marge: Standfahrzeuge gelten als verhandelbarer [29] C. Lügen wirkt **nicht** – das Inseratsdatum ist öffentlich |
| E14 | „Was ist mit der HU – wie lange läuft die noch?" | Neue HU als Zugabe anbieten | **Wirkt** gut: niedrige Kosten (ca. 163 €, R2 §6), hoher wahrgenommener Wert, und ein frischer Prüfbericht räumt den Einwand vollständig ab |
| E15 | „Kann ich einen eigenen Gutachter mitbringen?" | Immer ja sagen | **Wirkt** stark: Ablehnung gilt in Käuferratgebern als Indiz für verschwiegene Schäden [43] C. Ein ADAC-Gebrauchtwagencheck kostet den Kunden ca. 100–150 € [29] C |
| E16 | „Die Werkstatt hat das gemacht – aber wo ist die Rechnung?" | Belege vorlegen oder das Fehlen zugeben | Belegt als typische Schwachstelle: ohne Rechnung und Umfangsangabe bleibt die Arbeit ungeklärt [42] B |
| E17 | „Was passiert, wenn in drei Monaten der Motor kaputtgeht?" | Sachmängelhaftung erklären, Garantie als Produkt anbieten | **Wirkt**; in der Reklamationsstatistik dominieren genau diese technischen Mängel (R2 §18). Verharmlosen wirkt **nicht** |
| E18 | „Lackieren Sie mir die Stoßstange noch?" | Smart Repair als Zugabe, Kosten gegen Preisnachlass rechnen | **Wirkt**: beseitigt den Einwand vollständig statt ihn nur zu bezahlen |

### 3.3 Zeit, Entscheidung, Vorwände

| Nr | Einwand (Wortlaut) | Übliche Antwort | Wirkt / wirkt nicht |
|---|---|---|---|
| E19 | „Ich schau mich nur um." | Zustimmen, dann **eine** eingrenzende Frage (Größe, Bauart) [76] C | **Wirkt**, weil es Freiheit lässt und trotzdem Information bringt. Sofort verkaufen wollen löst Reaktanz aus [64] C |
| E20 | „Ich muss darüber nachdenken." | Fragen, **was genau** zu überlegen ist: das Fahrzeug, die Zahlen oder der Zeitpunkt [76] C | **Wirkt**, weil der Vorwand zu einem bearbeitbaren Einwand wird. Den Satz wörtlich nehmen und ziehen lassen verliert das Geschäft [77] C |
| E21 | „Ich muss erst mit meiner Frau reden." | Als Kaufsignal behandeln; fragen, was beide sehen müssten, um sich sicher zu sein; gemeinsamen Termin vereinbaren [78][79] C | **Wirkt**; Druck wirkt **nicht**, weil der Entscheider nicht im Raum ist |
| E22 | „Ich kaufe heute auf keinen Fall." | Akzeptieren und den nächsten Schritt konkret terminieren [79] C | **Wirkt**; die Branche hält „be-backs" für überwiegend verloren [6][81] C – ein Termin ist das einzige Gegenmittel |
| E23 | „Ich will nur mal fahren, kaufen will ich nicht." | Probefahrt mit Vereinbarung und Zeitrahmen gewähren | **Wirkt** begrenzt; Dauerprobefahrer („stroker") sind in US-Quellen ein eigener Typ [80] C. Vereinbarung schützt (Abschnitt 1.2) |
| E24 | „Kann ich ihn übers Wochenende mitnehmen?" | Nein, oder nur mit Vereinbarung, Kaution und Selbstbeteiligungsregel | **Wirkt**, wenn die Regel vorher steht; ohne schriftliche Regelung trägt der Händler das Risiko (W2) |
| E25 | „Nehmen Sie ihn zurück, wenn er mir nicht gefällt?" | Klar sagen: kein gesetzliches Rückgaberecht; freiwillige Zusage nur, wenn sie wirklich gilt | **Wirkt** durch Klarheit; es gibt kein allgemeines Rücktrittsrecht [35] B, [48] C. Eine vage Zusage erzeugt später Reklamation |
| E26 | „Ich habe schon eine Anzahlung woanders geleistet." | Rechtslage erklären, nicht überreden | Anzahlung auf einen wirksamen Kaufvertrag ist nicht frei rückholbar [51] B |
| E27 | „Woanders ist es billiger." | Siehe E5; nach dem Vergleichsgegenstand fragen, Preis nicht senken [60][62] C | **Wirkt** als Frage; Preissenkung wirkt **nicht**, weil sie den Anker entwertet [71] C |
| E28 | „Mein Auto ist aber mehr wert als das, was Sie bieten." | Bewertung Posten für Posten zeigen; beide Preise getrennt verhandeln | Siehe Abschnitt 6. **Wirkt** nur mit offener Rechnung |

---

## 4. Kundentypen aus Verkäufersicht

**Quellenlage:** Eine belastbare, aktuelle deutsche Verkäufertypologie wurde **nicht** gefunden (Lücke L5). Belegt sind:
eine Käufertypologie nach Kaufmotiv, nach der Neuwagenkäufer als rational und pflichtbewusst, **Gebrauchtwagenkäufer
dagegen als erlebnisorientiert, trendaffin und hedonistisch** gelten (Quelle ca. sechs Jahre alt, und sie räumt selbst
ein, eine genaue Typologie sei „oftmals nur schwer" zu erstellen) [11][12] B; eine Trainerin, die **19 Kundentypen** in
der Automotive-Branche unterscheidet, deren Beispiele aber Werkstattkunden betreffen [13] B; und ein ausgeprägtes
**US-Händlervokabular**, das Typen sehr präzise benennt [6][80][81][82] C. Die folgende Tabelle setzt beides zusammen;
die Spalte „Typischer Fehler" ist **Vorschlag (Claude)** aus den belegten Behandlungsregeln.

| # | Typ | Erkennungsmerkmale | Verhalten | Typischer Fehler des Verkäufers |
|---|---|---|---|---|
| K1 | **Der Rechner** | bringt Ausdrucke, nennt Vergleichsinserate, fragt nach der FIN | argumentiert mit Zahlen, nicht mit Gefühl | Ihn emotional ansprechen. Er will Belege; wer keine hat, verliert ihn |
| K2 | **Der Ratenkäufer** (*payment shopper*) | fragt zuerst nach der Monatsrate, nicht nach dem Preis | vergleicht Raten, nicht Fahrzeuge | Die Rate drücken, ohne die Gesamtkosten zu zeigen – genau der von Verbrauchermedien kritisierte Trick [70] C |
| K3 | **Der Zermürber** (*grinder*, *chisler*) | verhandelt jedes Detail: Preis, Altwagen, Finanzierung, Zubehör, Rate | „will immer mehr für weniger" [6][81] C | Stückweise nachgeben. Jede Konzession ohne Gegenleistung erzeugt die nächste Forderung [73] B |
| K4 | **Der Reifentreter** (*tire kicker*) | kein konkretes Fahrzeug, kein Zeitpunkt | Frühphase der Recherche – nicht zwingend unseriös [82] C | Ihn abschreiben. Er ist der Kunde von übermorgen |
| K5 | **Der Komm-ich-wieder** (*be-back*) | „Ich überleg's mir", geht ohne Termin | kommt nach Branchenüberzeugung meist nicht zurück [6][81] C | Ihn ohne konkreten nächsten Schritt gehen lassen |
| K6 | **Der Dauerprobefahrer** (*stroker*) | fährt alles, fragt alles, will heute nichts [80] C | bindet Zeit und Fahrzeuge | Unbegrenzte Probefahrten ohne Vereinbarung |
| K7 | **Der Entscheider ohne Partner** | „Ich muss mit meiner Frau reden" [78][79] C | echtes Kaufsignal, aber halbe Entscheidungsmacht | Abschlussdruck auf jemanden, der nicht entscheiden kann |
| K8 | **Der Angstkäufer** | fragt nach Garantie, Gewährleistung, Wiederverkaufswert | **72 % der Autokäufer zweifeln am Wiederverkaufswert** (DAT) [84] B | Beschwichtigen statt belegen. Er kauft Sicherheit, nicht Preis |
| K9 | **Der Altwagenbesitzer mit Wunschpreis** | nennt den Wert seines Autos, bevor er nach dem neuen fragt | überschätzt den Restwert systematisch [85] C | Den Altwagen klein reden. Besser: getrennt rechnen und offenlegen |
| K10 | **Der Barzahler** | bringt oder verspricht Bargeld, erwartet Rabatt dafür | erwartet bis 5 % (R1 [Q32]) | Den GwG-Aufwand ab 10.000 € unterschätzen [54] A |
| K11 | **Der Händlerkollege** | kennt Einkaufspreise, fragt nach dem Netto | will den Einkaufspreis, nicht den Endkundenpreis | Ihn wie einen Endkunden behandeln. Marge ist hier eine andere |
| K12 | **Der Reklamationsroutinier** | fragt früh nach Rückgabe und Kulanz | nutzt Gewährleistung und Kulanz offensiv | Vage Zusagen machen. Kulanz ist freiwillig und ohne Rechtsanspruch [86] C |
| K13 | **Der Erlebnisorientierte** | reagiert auf Optik, Farbe, Sound, Ausstattung | laut Typologie der häufige GW-Käufer [11][12] B | Ihn mit Technikdaten erschlagen |
| K14 | **Der Scheckheft-Pflichtbewusste** | fragt zuerst nach Historie und Wartung | will Lückenlosigkeit | Lücken überspielen – siehe E10 [44] C |
| K15 | **Der Zeitknappe** | „Ich habe 20 Minuten", will heute abschließen | hohe Abschlusswahrscheinlichkeit, kurze Geduld | Den vollen Prozess durchziehen und ihn damit verlieren |

---

## 5. Wann Verkäufer ein Geschäft ablehnen

**Quellenlage ehrlich:** Zu Händlern, die Kunden gezielt ablehnen, wurde **keine** Quelle gefunden (Lücke L6). Belegt
sind nur die **Warnzeichen** und zwei konkrete Ablehnungsgründe:

| Grund | Belegtes Warnzeichen / Pflicht | Quelle |
|---|---|---|
| **Zahlungs- und Geldwäscherisiko** | Barzahlung ≥ 10.000 € löst Identifizierungs- und Sorgfaltspflichten aus; viele Händler lehnen deshalb ganz ab; Aufsplittung ist zu beachten | [54] A, [57] C |
| **Betrugsverdacht beim Kauf durch den Händler** | Kontakt nur per E-Mail, Anbieter schwer erreichbar, Preis deutlich unter Markt, keine Besichtigung, kein oder falsches Impressum, Verkäufer im Ausland | [75] C, [87] A, [88] C |
| **Datenabschöpfung** | „Interessenten", die nur Name, Anschrift und Versicherungsdaten erfragen wollen; Aufforderung, Ausweiskopien herauszugeben | [88] C, [87] A |
| **Kostenpflichtige Fake-Fahrzeugberichte** | Interessent verlangt einen Bericht von einer unseriösen Seite | [89] B |
| **Unrentabler Kunde** | **nicht belegt** – kein Beleg dafür, dass deutsche Händler aus Rentabilitätsgründen absagen | – |

Eine Quelle hält ausdrücklich fest, dass die **Mehrheit der Interessenten seriös** ist und Ablehnung nur bei konkreten
Warnzeichen sinnvoll ist, nicht pauschal [90] C. **Wie** abgelehnt wird, ist nirgends dokumentiert.
**Vorschlag (Claude) für das Spiel:** drei Stufen – (a) Bedingung stellen („nur mit Finanzierung", „nur Überweisung",
„nur mit Vereinbarung"), (b) sachlich absagen („Das Fahrzeug passt nicht zu Ihnen"), (c) Hausverbot. Jede Stufe kostet
Reputation, Stufe (c) am meisten, und (a) ist fast immer die wirtschaftlich richtige.

---

## 6. Inzahlungnahme

### 6.1 Wie der Händler bewertet und welche Spielräume er hat

Aus R2 §9 (gilt weiter): Der Händler **muss nicht** in Zahlung nehmen und keinen bestimmten Preis zahlen; der Preis
hängt am Verhandlungsgeschick. Kalkuliert werden Wertverlust bis zum Wiederverkauf, Standkosten, Instandsetzung und
Handelsspanne. **Jeder vierte Händler** hat Probleme bei der Preisfindung (DEKRA-Umfrage), obwohl Kunden die
Inzahlungnahme wichtig ist.

R11 ergänzt die Abschlagshöhe – mit **Widerspruch W3**:

| Angabe | Quelle | Stufe |
|---|---|---|
| Inzahlungnahme-Angebot typisch **80–90 %** des Privatmarktwerts | [28] C (Autohaus) | C |
| Angebot oft **20–30 % unter** Marktwert | [91] C (Ankaufdienst) | C |
| Bei Fahrzeugen um 3.000 € oft **etwa die Hälfte** des Werts | R2 [58] B | B |

**Auflösung (Vorschlag):** Die drei Angaben widersprechen sich nur scheinbar – sie beschreiben verschiedene Preisbänder.
Aufbereitung (250–750 €), Standkosten (25–30 €/Tag) und Gewährleistungsrücklage sind **absolute** Beträge; bei einem
3.000-€-Auto sind sie die halbe Marge, bei einem 30.000-€-Auto Kleingeld. Für das Spiel also **eine Formel, kein
Prozentsatz**: Angebot = Marktwert − (Aufbereitung + erwartete Standkosten + Gewährleistungsrücklage + Zielrohertrag).
Das ergibt automatisch 10–20 % Abschlag oben und bis 50 % unten.

Begründung, die der Händler laut Quellen nennt: Die Differenz deckt Aufbereitung, Gewährleistungsrücklagen, Marge und
Lagerhaltung [28][91] C.

### 6.2 Warum Kunden den Wert ihres Autos überschätzen

Eine Studie, die genau diese Abweichung beziffert, wurde **nicht** gefunden (Lücke L4). Die nächstliegenden Zahlen:

| Befund | Zahl | Quelle |
|---|---|---|
| Autobesitzer unterschätzen die **Gesamtkosten** ihres Pkw systematisch | um ca. **221 €/Monat**; die Schätzung entspricht nur **52 %** der tatsächlichen Kosten | [92] A (RWI / Uni Mannheim / Yale, in *Nature*) |
| Nur ein kleiner Teil rechnet den Wertverlust überhaupt mit | **29 %** | [92] A |
| Wertverlust ist der größte Einzelposten | ungenutztes Auto ca. **4.401 €/Jahr**, davon größter Anteil Wertverlust | [93] B (Carwow-Analyse) |
| Unsicherheit beim Verkauf | **17 %** von über 1.100 Befragten fürchten, keinen angemessenen Preis zu erzielen | [93] B |
| Zweifel am Wiederverkaufswert | **72 %** der Autokäufer | [84] B (DAT) |
| Direkte Aussage | „Viele Autobesitzer überschätzen den verbliebenen Wert ihrer Gebrauchtwagen" und glauben kaum, wie wenig er noch wert ist | [85] C |

**Ehrliche Einordnung:** Dass Kunden überschätzen, ist belegt (Stufe C direkt, Stufe A indirekt über den nicht
mitgerechneten Wertverlust). **Wie stark**, ist nicht belegt. *Schätzung (Claude) für das Spiel:* Erwartung des Kunden
liegt **10–30 % über** dem realistischen Händlereinkaufspreis, bei Fahrzeugen unter 4.000 € bis zu **100 %** darüber –
weil dort der absolute Kostenblock durchschlägt.

### 6.3 Wie das Gespräch läuft

Belegte Praxis: Der Händler umrundet das Auto und notiert jeden Kratzer, um den Ankaufspreis zu begründen [28] C; die
Bewertung findet idealerweise **vor** dem Zahlengespräch statt [5] C; ein „silent walk around" ist dokumentierte
Trainingspraxis [8] C. Die Kopplung ist die eigentliche Verhandlungsfalle, und beide Seiten kennen sie: Händler locken
mit hohem Nachlass auf das neue Fahrzeug, zahlen aber wenig für das alte – oder umgekehrt, bei hohem Altwagenpreis gibt
es nicht alle Rabatte [33a] C. Käuferratgeber empfehlen daher ausdrücklich, **beide Preise getrennt** zu verhandeln und
vorher den Marktwert über Online-Bewertung, Inseratsmedian und ein zweites Händlerangebot zu kennen [28][33a] C. Dass
eine Bewertung **schriftlich** fixiert sein muss, zeigt ein Forenfall, in dem ein Händler den Altwagenwert nach
Vertragsabschluss nachträglich deutlich senkte [94] C (Einzelfall, ohne rechtliche Einordnung).

---

## 7. Finanzierung

**Für Deutschland gilt R2 §10:** Finanzierung läuft fast immer über Händler- oder Herstellerbank; die Bank zahlt
**Provision an den Verkäufer**, das Autohaus kann einen Herausgabeanspruch haben. Drei-Wege-/Vario-Finanzierung ist eine
Ballonfinanzierung; die Gesamtkosten liegen meist **über** dem klassischen Ratenkredit (Beispiel 26.320 € gegen
26.028 €). Die **Provisionshöhe je Vertrag ist nicht belegt**; R2 schätzt 200–600 € je finanziertem Fahrzeug, einmalig
beim Abschluss, nie laufend.

**R11 ergänzt die Größenordnung – aus den USA, und das ist der entscheidende Vorbehalt.** Die US-Zahlen zeigen, *warum*
Händler Finanzierung anbieten, taugen aber **nicht** als Spielwerte für einen deutschen Hof:

| Kennzahl (USA, Franchise-Händler) | Wert | Quelle |
|---|---|---|
| F&I-Rohertrag je verkauftem Fahrzeug (börsennotierte Gruppen) | **2.515 $** (Q1 2025), **2.534 $** (Q3 2025, +5,2 % z. Vj.) | [95] B, [96] B |
| Spanne gut geführter Betriebe | **1.800–2.800 $** | [97] C |
| Anteil der Zinsmarge („rate markup") am F&I-Ertrag | **60–70 %** | [98] C |
| Zielwerte Durchdringung: Garantieverlängerung (VSC) | **40–60 %** | [98] C |
| Zielwerte Durchdringung: GAP bei finanzierten Geschäften | **70–80 %** | [98] C |
| Tatsächliche VSC-Durchdringung Q4/2025 | **45 %**, je Vertrag typisch **1.100–1.400 $+** Rohertrag | [99] C |

**Widerspruch W6:** Die Werte stammen aus unterschiedlichen Erhebungsbasen (Durchschnitt börsennotierter Gruppen gegen
Einzelbetrieb) und sind nicht direkt vergleichbar; mehrere Quellen sind Anbieter von F&I-Schulungen. Eine der Quellen
weist selbst auf inkonsistente Datumsangaben hin.

**Warum das für das Spiel wichtig ist – und wo die Leitplanke liegt.** Die US-Zahl ist größer als der deutsche
Fahrzeug-Rohertrag; würde man sie übernehmen, kippt die Wirtschaft in Richtung „nur noch Finanzierung verkaufen". Genau
davor warnt R2 bereits. **Es bleibt bei 200–600 € je Vertrag, einmalig** *(Schätzung R2)*. Die US-Struktur ist trotzdem
nutzbar: Finanzierung ist nicht nur Provision, sie verändert auch das **Kaufverhalten** (Ratenkäufer, K2) und eröffnet
Zusatzprodukte (Garantieverlängerung), die gleichzeitig das eigene Gewährleistungsrisiko senken.

Rechtlicher Haken, der ins Spiel gehört: Händlerfinanzierung erzeugt ein **14-tägiges Widerrufsrecht**, das den
Kaufvertrag mit erfasst [35] B. Ein finanzierter Verkauf ist also zwei Wochen lang **nicht sicher**.

---

## 8. Die andere Seite: was Käuferratgeber empfehlen

Eine offizielle Gebrauchtwagen-Checkliste von Stiftung Warentest oder Verbraucherzentrale war über die Suche **nicht**
erreichbar; die Linie der Käuferseite lässt sich aber aus ADAC-Material, einer Stiftung-Warentest-Meldung und
Verbraucherpresse zusammensetzen.

**Was Käufern beigebracht wird:**

| Empfehlung | Quelle |
|---|---|
| Marktpreise auf mehreren Portalen vergleichen, realistische Spanne notieren | [27][29] C |
| Mängel als Hebel sammeln: Verschleiß an Lenkrad und Sitzen, Kratzer, Rost, defekte Scheinwerfer – Modellschwächen vorher recherchieren | [27][29] C |
| Unabhängige Prüfung: ADAC-Gebrauchtwagencheck, ca. **100–150 €**; liefert Einschätzung von Technik, Zustand und realistischem Marktwert | [29] C |
| **Nur bei Tageslicht und trockenem Wetter** besichtigen | [48] C, [100] C |
| Inseratsfloskeln misstrauen: „läuft einwandfrei", „gepflegter Zustand" ohne Servicehistorie | [100] C, [101] B |
| FIN am Fahrzeug muss mit den Papieren übereinstimmen; frische HU-Plakette sagt nichts über Unfall oder echte Laufleistung | [100] C |
| Händler, die als Privatverkäufer auftreten, erkennen (rote Kennzeichen, Verkäufer nicht im Brief) | [100] C |
| Probefahrt **selbst** fahren, mind. 30 Minuten, gemischte Strecke | [48] C |
| Zusagen wie „unfallfrei" **schriftlich** in den Vertrag; Haftungsausschluss schützt bei arglistigem Verschweigen nicht | [43] C |
| **Mehrfach nachfragen** – die zweite Nachfrage lohnt sich, auch wenn nur 13 % nachgeben | [18][20] A/B |
| Wenn der Preis nicht mehr sinkt: nach Extras fragen (Inspektion, Zulassung, Garantieverlängerung, Winterräder) | [26a][29][42a] C |
| Bei Inzahlungnahme beide Preise getrennt betrachten, mehrere Angebote einholen | [28][33a] C |
| Monatsrate sagt nichts über die wahren Finanzierungskosten | [101] C |

**Welche Fehler Käufer laut denselben Quellen machen:** emotional oder beleidigt reagieren; nur auf Vergleichspreise
pochen, ohne konkrete Mängel zu nennen; einen bereits ausgehandelten Preis wieder infrage stellen [29] C; den
Kaufvertrag unterschreiben, ohne alle Details zu prüfen, obwohl er darüber entscheidet, welche Ansprüche durchsetzbar
sind [101] C; vage Reparaturauskünfte („die Werkstatt hat das gemacht") ohne Rechnung akzeptieren [42] B.

> **Warnhinweis zu einer verbreiteten Zahl:** Die Behauptung, „47 % aller Käufer erzielen keinen einzigen Euro
> Nachlass", stammt aus einem Autohaus-Blog und ist **nicht belegt**. Sie widerspricht außerdem dem ADAC-Befund von
> fast 90 % [18]. Nicht verwenden.

---

## 9. Was im Verkauf schiefgeht

| Thema | Belegter Inhalt | Quelle |
|---|---|---|
| **Reklamationsschwerpunkt** | technische Mängel dominieren klar, dann verschwiegener Unfallschaden; falscher Gesamtkilometerstand ist mit 26 von 1.980 Fällen (≈ 1,3 %) fast bedeutungslos | R2 §18 |
| **Kein Rückgaberecht** | kein allgemeines Rücktrittsrecht; lässt ein Händler die Rückgabe zu, ist das meist nur Kulanz | [35] B, [48] C |
| **Kulanz ist freiwillig** | „kein rechtlicher Anspruch, sondern eine freiwillige Leistung ohne rechtlichen Grund" – es gibt grundsätzlich keinen Anspruch darauf | [86] C |
| **Kulanz kann zurückgezogen werden** | dokumentierter Fall: Autohaus widerrief eine bereits zugesagte Kulanzleistung nach Abrechnung | [102] C |
| **Rat an Kunden** | Kulanzzahlung erst annehmen, wenn klar ist, dass kein Folgeschaden vorliegt | [102] C |
| **Nacherfüllung vor Rücktritt** | Anspruch auf Nachbesserung; Rücktritt regelmäßig erst, wenn die Nachbesserung zweimal verweigert bzw. fehlgeschlagen ist | [103] C |
| **Rücknahme „aus Kulanz"** | auch die freiwillige Rücknahme hat prozessuale Folgen (einheitlicher Erfüllungsort, § 29 ZPO) | [104] B |
| **Rückabwicklung in der Praxis** | eigener Verbandsleitfaden des Kfz-Gewerbes zur Rückabwicklung – ein Zeichen dafür, wie alltäglich der Fall ist | [105] A |
| **Verschwiegener Unfall** | Pauschalhinweis genügt nicht; Schaden über Bagatellniveau macht das Auto zum Unfallwagen (nicht behebbarer Sachmangel) | R2 §2 |
| **Schlechte Bewertungen** | **keine Quelle gefunden** – wie Händler auf negative Google-Bewertungen reagieren, ist in dieser Recherche nicht belegbar (Lücke L8) | – |

**Spielrelevante Kernlehre:** Der Fehler passiert im **Gespräch** (etwas verschwiegen, etwas vage zugesagt), die
Rechnung kommt **Wochen später** als Reklamation, Kulanzkosten und Reputationsverlust. Genau diese Verzögerung fehlt den
Vorbildern und ist nach R6 deren größte Lücke.

---

## 10. Folgerungen für das Spiel

### 10.1 Das Gespräch als Zustandsmaschine (Vorschlag)

Elf Phasen, die dem belegten Ablauf aus Abschnitt 1 folgen. Jede Phase ist überspringbar – mit Folgen.

| Phase | Zustand | Spielerhandlungen | Wirkung |
|---|---|---|---|
| P0 | `ANBAHNUNG` | Anfrage beantworten (Kanal, Antwortzeit) | Antwortzeit setzt Startvertrauen |
| P1 | `EMPFANG` | begrüßen, Getränk, Zeitrahmen abfragen | kleiner Vertrauensbonus, ein Schritt Geduld |
| P2 | `BEDARF` | 3–6 Fragen aus dem Fragenkatalog stellen | deckt **Bedarfskarten** und das **Preisbild** auf |
| P3 | `PRAESENTATION` | Fahrzeug zeigen, Unterlagen vorlegen | Begeisterung nur bei Treffer auf Bedarfskarten |
| P4 | `PROBEFAHRT` | Vereinbarung, Route, Dauer wählen | größter Begeisterungshebel, macht Mängel hörbar |
| P5 | `INZAHLUNGNAHME` | Altwagen bewerten, Rechnung offenlegen | eigener Teilverhandlung mit eigenem Preisbild |
| P6 | `PREISGESPRAECH` | Einwände beantworten, Zugaben, Nachlass, Festpreis halten | der Kern (10.2) |
| P7 | `FINANZIERUNG` | Barkauf, Ratenkredit, Ballon, Zusatzprodukte | Rate statt Preis, Provision, 14-Tage-Widerruf |
| P8 | `ABSCHLUSS` | Vertrag, Zusagen schriftlich, Anzahlung | jede mündliche Zusage wird zur späteren Pflicht |
| P9 | `UEBERGABE` | Papiere, Schlüssel, Protokoll, Nacharbeiten mit Termin | Protokoll senkt späteres Reklamationsrisiko |
| P10 | `NACHBETREUUNG` | Nachfassen, Bewertung, Gewährleistungsfall | wirkt Tage bis 24 Monate später |
| – | `ABBRUCH_KUNDE` | – | Kunde geht; `be_back`-Chance nur mit Termin |
| – | `ABLEHNUNG_SPIELER` | Bedingung, Absage, Hausverbot | Reputationskosten je Stufe (Abschnitt 5) |

### 10.2 Die drei Zahlen, die das Gespräch tragen – und warum es kein Schieberegler ist

Sichtbar für den Spieler:

1. **Vertrauen** (0–100). Steigt durch Bedarfsfragen, belegte Aussagen, offengelegte Mängel, gewährte Prüfung durch
   einen Gutachter. Fällt durch Druck (Reaktanz [64]), ausgewichene Einwände [66], ertappte Lügen, zu frühes Closing [65].
2. **Begeisterung** (0–100). Steigt durch Präsentation auf getroffene Bedarfskarten, Probefahrt, Zugaben. Fällt durch
   Mängelfunde, lange Wartezeit, Vergleichsangebote.
3. **Geduld** (Schrittbudget, 8–24 je Typ). Jede Handlung kostet 1–3 Schritte. Bei 0 endet das Gespräch.

Verdeckt, aber aufdeckbar: **Preisbild** (Referenzpreis des Kunden), **Barbudget** und **Ratenobergrenze**,
**Entscheidungsmacht** (K7 hat 0,5).

**Abschlussregel – deterministisch, kein Würfel:**

```
abschluss = (vertrauen      >= schwelle_vertrauen[typ])
        AND (begeisterung   >= schwelle_begeisterung[typ])
        AND (offene_einwaende == 0)
        AND (zahlbar: angebot <= barbudget  ODER  rate <= ratenobergrenze)
        AND (|angebot - preisbild| <= toleranz)

toleranz = basis[typ]
         + k_vertrauen      * (vertrauen - 50)
         + k_begeisterung   * (begeisterung - 50)
         + k_reziprozitaet  * gewaehrte_zugeständnisse
         - k_druck          * druckhandlungen
```

**Die Regel, die den Schieberegler erledigt:** Ein Preisnachlass verändert **nur** den Term `|angebot - preisbild|`. Er
**räumt keinen Einwand ab.** Wer auf „Der Zahnriemen ist alt" mit 300 € Nachlass antwortet, hat den Einwand noch offen,
300 € Rohertrag verloren **und zusätzlich das Preisbild gesenkt** (`preisbild -= nachlass * anker_erosion`, Vorschlag
0,3–0,6) – belegt durch den Befund, dass ein sofortiger Rabatt den ersten Preis als nicht ernst gemeint entwertet
[71] C. Nachlass ist damit mechanisch die **schlechteste** Antwort auf fast jeden Einwand, ohne dass das Spiel es
verbieten müsste. Das ist die direkte Umsetzung von V9.

**Einwände als Karten.** Jeder Einwand (E1–E28) hat: Wortlaut, Typ, Auslöser aus dem Fahrzeug- oder Betriebszustand,
eine Liste **abräumender Belege** (Historie, HU-Bericht, Serviceheft, Rechnung, Gutachten, Vergleichspreisliste,
Garantieschein) und eine Liste abräumender **Zugaben**. Drei Ausgänge: *belegt beantwortet* (Einwand weg, Vertrauen +),
*ausgewichen* (Einwand bleibt, Vertrauen −), *mit Geld zugedeckt* (Einwand bleibt, Rohertrag −, Preisbild −).

**Argument ohne Beleg.** Der Spieler darf behaupten, was er will. Hat er den Beleg nicht in der Mappe, ist die Wirkung
halbiert – und wenn der Kunde selbst prüft (K1, K14, oder ein mitgebrachter Gutachter), kippt sie ins Negative und
erzeugt im schlimmsten Fall einen Reklamationsfall nach dem Verkauf.

### 10.3 Zugeständnisse: Kosten gegen Wirkung

Die Asymmetrie ist belegt [26a] und ist das eigentliche Spielmaterial. Kosten sind **Schätzung (Claude)** aus R2 §13
und den Zugabenquellen; „Wert" ist der Kundeneindruck.

| Zugeständnis | Kosten (Spieler) | Wert (Kunde) | Räumt ab |
|---|---|---|---|
| Winterräder aus dem Lager | 120–400 € | **500–1.000 €** [43a] | Preis-Einwände im Winter |
| Neue HU | ca. 163 € (R2 §6) | 150–250 € | E14 vollständig |
| Inspektion / Service | 120–350 € intern | 300 € bis vierstellig [26] | E16, E17 teilweise |
| Garantieverlängerung 12 Monate | 150–450 € Prämie | hoch bei K8 | E17 **und** senkt eigenes Gewährleistungsrisiko |
| Smart Repair einer genannten Macke | 80–250 € | ≈ Kosten | E18 vollständig |
| Tankfüllung | 60–120 € | ≈ Kosten | nichts – aber starke Abschlussgeste |
| Zulassung und Überführung | 100–200 € (R2 §5) | 100–200 € + Bequemlichkeit | Zeitknappe (K15) |
| Lieferung an die Haustür | nach Entfernung | *keine Quelle* | K15 |
| Preisnachlass | 1 : 1 | 1 : 1 | **nichts** (siehe 10.2) |

**Reziprozitätsregel:** Wer eine Zugabe gewährt, darf **eine Gegenleistung verlangen** – heute unterschreiben, auf
weiteren Nachlass verzichten, finanzieren, Bewertung schreiben. Belegt als Verhandlungsgrundsatz: „Auf eine Konzession
muss immer eine Gegenkonzession folgen" [73] B. Wer Zugaben ohne Gegenleistung streut, erzeugt K3 (den Zermürber).

### 10.4 Der Preisanker als echte Entscheidung

Zwei Wege in P6, beide belegt gestützt:

- **Selbst zuerst nennen** (Inseratspreis halten): Anker wirkt, `toleranz`-Mittelpunkt verschiebt sich um
  `anker_vorteil` (Vorschlag 0,15–0,25 der Lücke) zum Spieler – Grundlage: First-Offer-Advantage [23][37] B.
  **Präzise** Zahlen (18.350 € statt 18.000 €) verstärken die Wirkung [53] C: Vorschlag `+0,05` auf `anker_vorteil`.
- **Den Kunden fragen** („Was stellen Sie sich vor?"): deckt `preisbild` mit ±10 % auf, verschenkt aber den Anker.
  Richtig bei unbekanntem Marktwert [37] B – also bei Sonderfahrzeugen und Oldtimern.

**Die ADAC-Stufen als Kundenverhalten.** Der Kunde fragt bis zu dreimal nach. Erwartungswert des Kunden ist aus dem Test
abgeleitet: Beim ersten Nachfragen rechnet er fest mit etwas (fast 90 % der Verkäufer geben) [18]; beim zweiten rechnet
er kaum noch damit (13 %) [20]; beim dritten fast nicht mehr (6 %) [20]. **Folge im Spiel:** Standhalten ab der zweiten
Nachfrage kostet fast nichts an Begeisterung und ist der Normalfall der Branche. Der Spieler soll diese drei Zahlen im
Erfolgsprotokoll **sehen** – das ist der Lerneffekt, den die Vorbilder nicht liefern.

### 10.5 Sechs ausgeschriebene Beispielgespräche

Platzhaltertexte für den Prototyp; Marken erfunden (V4). Fahrzeug jeweils ein **Velora Corso 1.4**, Inserat 11.900 €,
Einkauf 10.200 €, Standtag 34, Rohertrag vor Zugaben 1.700 €.

**Gespräch 1 – K1 Der Rechner. Ausgang: Abschluss zum Inseratspreis, 0 € Nachlass, eine Zugabe.**
```
Kunde      Ich habe drei vergleichbare Corso gefunden, zwei davon unter 11.400.
Spieler    Zeigen Sie sie mir. Welche Laufleistung, welche Ausstattung?
Kunde      88.000, 92.000, einer mit 71.000 – der ist am teuersten.
Spieler    Unser Wagen hat 79.000, Scheckheft vollständig, zwei Vorbesitzer. Hier ist das Heft.
Kunde      (blättert) Zahnriemen bei 76.000 gewechselt. Original-Rechnung?
Spieler    Liegt dabei. 640 Euro, freie Werkstatt, mit Wasserpumpe.
Kunde      Und die HU?
Spieler    Läuft noch elf Monate. Ich kann sie neu machen lassen, dann haben Sie zwei Jahre Ruhe.
Kunde      Statt Nachlass?
Spieler    Statt Nachlass. Der Preis steht, er ist gerechnet, nicht gewürfelt.
Kunde      Dann rechnen Sie ihn mir vor.
Spieler    Einkauf, Aufbereitung, 34 Standtage zu 25 Euro, Gewährleistungsrücklage. Bleibt gut ein Prozent.
Kunde      (lange Pause) Neue HU, und wir sind uns einig.
Spieler    Abgemacht. Ich schreibe es in den Vertrag.
```
> Lehre: Belege statt Prozente. Vertrauen hoch, Nachlass null, Zugabe 163 € statt 400 € Nachlass.

**Gespräch 2 – K2 Der Ratenkäufer. Ausgang: Abschluss über Finanzierung, Gesamtpreis sichtbar gemacht.**
```
Kunde      Was kostet der im Monat?
Spieler    Das hängt an drei Zahlen. Darf ich sie Ihnen zeigen, statt nur eine zu nennen?
Kunde      Von mir aus.
Spieler    Preis 11.900. Mit 2.000 Anzahlung und 48 Monaten: 229 Euro. Ohne Anzahlung: 272.
Kunde      229 geht. 272 wird knapp.
Spieler    Dann nehmen wir 229. Und jetzt die Zahl, die Ihnen keiner gern zeigt.
Kunde      Welche?
Spieler    Was Sie am Ende insgesamt gezahlt haben: 12.992 Euro. Das sind 1.092 Zinsen.
Kunde      Ehrlich gesagt hat mir das noch kein Händler vorgerechnet.
Spieler    Wenn Sie bar zahlen, sparen Sie die. Wenn nicht, wissen Sie jetzt, was es kostet.
Kunde      Ich nehme die Finanzierung. Aber ich will die Zahl im Vertrag stehen haben.
Spieler    Steht sie. Und Sie haben vierzehn Tage Widerruf, der auch den Kauf erfasst.
Kunde      Gut. Dann machen wir es.
```
> Lehre: Rate **und** Gesamtkosten zeigen. Provision 200–600 €, Rohertrag unangetastet, 14 Tage Unsicherheit.

**Gespräch 3 – K3 Der Zermürber. Ausgang: Spieler lehnt ab (Stufe b).**
```
Kunde      11.000, dann nehme ich ihn.
Spieler    Nein. Der Preis ist 11.900.
Kunde      11.400 und die Winterräder.
Spieler    Die Winterräder kann ich machen. Dann bleibt der Preis bei 11.900.
Kunde      11.500 mit Winterrädern.
Spieler    Nein.
Kunde      11.600, Winterräder, Tankfüllung, und Sie melden ihn an.
Spieler    Das sind drei neue Forderungen in zwei Minuten. Wir kommen so nicht zusammen.
Kunde      Jeder andere Händler würde das machen.
Spieler    Dann ist das ein guter Weg für Sie. Ich halte den Preis, weil er gerechnet ist.
Kunde      Sie wollen also nicht verkaufen.
Spieler    Ich will verkaufen. Zu 11.900, mit Winterrädern, heute. Das ist mein Angebot.
Kunde      (geht)
```
> Lehre: Stückweises Nachgeben erzeugt die nächste Forderung. Abbruch kostet nichts außer Zeit und ist richtig.

**Gespräch 4 – K9 Altwagen mit Wunschpreis. Ausgang: Abschluss nach offener Rechnung.**
```
Kunde      Mein alter Kombi ist 5.000 wert, das sagt jedes Portal.
Spieler    Als Privatverkauf wahrscheinlich ja. Ich kann 3.600 bieten. Darf ich zeigen, warum?
Kunde      Bitte.
Spieler    Aufbereitung 450. Zwei Reifen 180. Sechzig Standtage zu 25 Euro: 1.500.
Kunde      1.500 nur fürs Dastehen?
Spieler    Platz, Kapital, Versicherung, Gewährleistungsrücklage. Das ist der größte Posten im Handel.
Kunde      Dann verkaufe ich ihn eben privat.
Spieler    Können Sie. Vier Wochen Inserat, Probefahrten mit Fremden, und Sie haften für Zusagen.
Kunde      Und wenn ich Ihnen den Kombi lasse – geht dann beim Corso was?
Spieler    Nein, und das ist Absicht. Zwei Preise, getrennt gerechnet. Sonst betrüge ich einen von beiden.
Kunde      Das ist das erste Mal, dass mir das jemand so sagt.
Spieler    3.600 für Ihren, 11.900 für unseren. Differenz 8.300.
Kunde      Machen wir. Schreiben Sie die 3.600 rein, bevor sich das wieder ändert.
Spieler    Steht im Vertrag, mit Kilometerstand von heute.
```
> Lehre: Getrennte Preise, offene Rechnung, schriftliche Bewertung. Belegt als Käuferempfehlung – und als Händlerstärke.

**Gespräch 5 – K8 Der Angstkäufer. Ausgang: Abschluss zum vollen Preis plus verkaufte Garantie.**
```
Kunde      Und wenn der Motor in vier Monaten hochgeht? Dann steh ich da.
Spieler    Nein. Ich hafte zwei Jahre für Mängel, die beim Kauf schon da waren.
Kunde      Das sagen alle, und dann heißt es Verschleiß.
Spieler    Deshalb der erste Zeitraum: Im ersten Jahr muss ich beweisen, dass es beim Kauf nicht da war.
Kunde      Im Ernst?
Spieler    Im Ernst. Und wenn Sie mehr Ruhe wollen: Garantie über die Haftung hinaus, 12 Monate.
Kunde      Was kostet die?
Spieler    389 Euro. Ich schlage sie Ihnen vor, weil Sie nach Sicherheit gefragt haben, nicht nach Preis.
Kunde      Was ist drin?
Spieler    Motor, Getriebe, Antriebsstrang. Nicht Verschleiß. Hier, lesen Sie es selbst.
Kunde      Und die Probefahrt? Ich höre bei Autos nichts.
Spieler    Dann nehmen Sie Ihren Schwager mit, oder einen Gutachter. 120 Euro, und ich warte.
Kunde      Das würden Sie zulassen?
Spieler    Immer. Wer das ablehnt, hat etwas zu verbergen.
Kunde      Dann brauche ich keinen Gutachter. Garantie dazu, und ich nehme ihn.
```
> Lehre: Angst wird mit Belegen und einem ehrlichen Produkt beantwortet, nicht mit Rabatt. Rohertrag + Garantiemarge.

**Gespräch 6 – K5 Der Komm-ich-wieder. Ausgang: kein Abschluss heute, Termin gesichert.**
```
Kunde      Schönes Auto. Ich muss darüber nachdenken.
Spieler    Natürlich. Worüber genau – das Auto, die Zahlen oder der Zeitpunkt?
Kunde      Ehrlich? Der Zeitpunkt. Mein alter läuft noch bis März.
Spieler    Dann ist heute die falsche Frage, ob Sie kaufen. Die richtige ist, was im März gelten soll.
Kunde      Steht der dann noch hier?
Spieler    Weiß ich nicht. Ich lüge Sie nicht an und sage „nur heute".
Kunde      Das höre ich sonst immer.
Spieler    Ich kann Ihnen zwei Dinge anbieten. Erstens: Ich rufe an, wenn jemand ernsthaft anfragt.
Kunde      Und zweitens?
Spieler    Zweitens: Wir setzen einen Termin. Samstag in zwei Wochen, 10 Uhr, mit Ihrer Frau.
Kunde      Warum mit meiner Frau?
Spieler    Weil Sie sie vorhin dreimal erwähnt haben. Sie entscheidet mit.
Kunde      (lacht) Stimmt. Samstag, 10 Uhr.
Spieler    Ich notiere es und halte den Preis bis dahin. Keine Tricks.
```
> Lehre: Kein künstlicher Druck, dafür ein konkreter Termin. Belegt: fiktive Dringlichkeit wird abgelehnt [66]; ohne
> Termin kommt der *be-back* meist nicht wieder [6][81].

**Gespräch 7 (Zusatz) – Nachbetreuung, Ausgang: Reklamation nach verschwiegenem Mangel.**
```
Kunde      (am Telefon, Tag 40) Der Wagen zieht nach rechts. Die Werkstatt sagt, da war ein Unfall.
Spieler    Was steht im Gutachten?
Kunde      Reparierter Seitenschaden, nachlackiert. Sie haben gesagt, „nichts Großes".
Spieler    Das habe ich gesagt, ja.
Kunde      Im Vertrag steht „nicht nachlackierungsfrei". Mein Anwalt sagt, das reicht nicht.
Spieler    Da hat er recht. Ein Pauschalhinweis genügt nicht.
Kunde      Ich will den Wagen zurück.
Spieler    Zwei Wege. Nachbesserung auf meine Kosten, oder Rückabwicklung. Ich schlage Rückabwicklung vor.
Kunde      Warum freiwillig?
Spieler    Weil ich den Fall verliere und es mich dann mehr kostet. Und weil Sie sonst zu Recht schlecht über mich reden.
```
> Lehre: Der Fehler war ein Satz im Gespräch (P6), die Rechnung kommt in P10. Kosten: Rückabwicklung, Standzeit von
> vorn, Reputationsschaden. Belegt: Pauschalhinweis genügt nicht (R2, LG Köln); Rückabwicklung ist Verbandsalltag [105].

### 10.6 Stellschrauben mit Wertebereichen

Alle Werte sind **konfigurierbar** und, wo nicht anders vermerkt, **Schätzung (Claude)** – Startwerte für die
Bot-Kalibrierung gegen die belegte Zielstandzeit von 56 Tagen (R2 §16), nicht Realitätsbehauptungen.

| Stellschraube | Wertebereich | Startwert | Herkunft |
|---|---|---|---|
| `antwortzeit_ziel_min` | 15–240 | 60 | [34] C Zielwert |
| `antwortzeit_branche_h` | 6–14 | 10 | [33] C (Iskander, nicht verifiziert) |
| `geduld_schritte` je Typ | 8–24 | 14 | Schätzung |
| `bedarfsfragen_bis_preisbild` | 2–6 | 4 | [22][25] C Fragengruppen |
| `kunde_redeanteil_ziel` | 0,5–0,8 | 0,70 | [24] C |
| `probefahrt_dauer_min` | 20–75 | 45 | [15][16][17] B/C |
| `probefahrt_selbstbeteiligung_eur` | 300–2.000 | 1.000 | **W2** [15] B gegen [17] C |
| `probefahrt_begeisterung_plus` | 10–30 | 20 | Schätzung |
| `nachlass_normal_pct` | 2–6 | 4 | R1 §3.6 *(Schätzung)* |
| `nachlass_ausnahme_pct` | 8–15 | 10 | **W1** [27][29] C gegen R1 |
| `barzahlungsrabatt_max_pct` | 0–5 | 2 | R1 [Q32] C |
| `kunde_nachfragen_max` | 1–3 | 3 | [18][20] A/B |
| `nachgeben_quote_stufe1` | 0,80–0,95 | **0,90** | [18] A **belegt** |
| `nachgeben_quote_stufe2` | 0,08–0,20 | **0,13** | [20] B **belegt** |
| `nachgeben_quote_stufe3` | 0,03–0,10 | **0,06** | [20] B **belegt** |
| `anker_vorteil` | 0,10–0,30 | 0,20 | [23][37] B abgeleitet |
| `anker_bonus_praezise_zahl` | 0,00–0,08 | 0,05 | [53] C |
| `anker_erosion_je_nachlass` | 0,2–0,7 | 0,45 | [71] C abgeleitet |
| `inzahlungnahme_abschlag_oben_pct` | 10–20 | 15 | **W3** [28] C |
| `inzahlungnahme_abschlag_unten_pct` | 30–50 | 40 | **W3** R2 [58] B |
| `kunde_wertueberschaetzung_pct` | 10–30 (unter 4.000 €: bis 100) | 20 | *Schätzung*, L4 |
| `finanzierungsprovision_eur` | 200–600 | 350 | R2 §10 *(Schätzung)* |
| `finanzierungsquote_ziel` | 0,25–0,60 | 0,40 | [98] C (US-Richtwert, abgesenkt) |
| `garantie_praemie_eur` | 150–450 | 389 | R2 §3 |
| `garantie_senkt_gewaehrleistungsrisiko` | 0,2–0,6 | 0,4 | Schätzung |
| `widerruf_tage_bei_finanzierung` | 14 | 14 | [35] B **belegt, fest** |
| `gwg_schwelle_bar_eur` | 10.000 | 10.000 | [54] A **belegt, fest** (W4 zu 3.000 €) |
| `reklamationsrisiko_ohne_protokoll` | 1,2–2,0 × | 1,5 × | Schätzung aus [46][47] C |
| `be_back_rueckkehr_ohne_termin` | 0,05–0,20 | 0,10 | [6][81] C („meist verloren") |
| `be_back_rueckkehr_mit_termin` | 0,40–0,75 | 0,60 | Schätzung |
| `druck_reaktanz_vertrauen_minus` | 5–20 | 12 | [64][65] C |
| `zugabe_wertfaktor` (Wert ÷ Kosten) | 1,5–3,0 | 2,2 | [26a][43a] C abgeleitet |

### 10.7 Was die Oberfläche zeigen muss

1. **Drei Balken** (Vertrauen, Begeisterung, Geduld) – sichtbar, mit Grund für die letzte Änderung als Tooltip.
2. **Offene Punkte** – die Einwandliste, die sich sichtbar leert. Das ist der Ersatz für den Schieberegler.
3. **Belegmappe** – was man wirklich besitzt. Ein Argument ohne Beleg ist erkennbar schwächer.
4. **Preiszeile** – Inserat, aktuelles Angebot, Rohertrag live, und das geschätzte Preisbild des Kunden als **Band**, das
   sich mit jeder Bedarfsfrage verengt.
5. **Zugabenschale** – jede Zugabe mit Kosten für mich und Wert für ihn. Die Asymmetrie muss man **sehen**.
6. **Gesprächsprotokoll nach dem Abschluss oder Abbruch** – in Klartext: warum es geklappt hat oder nicht, welche
   Handlung wie viel gekostet hat. Nach R8/R10 ist das die wirksame Rückmeldung.
7. **Zwei Zahlen am Abend** (V8): Rohertrag je Verkauf und Betriebsbilanz nach allen Kosten.

### 10.8 Was wir ausdrücklich nicht bauen

- Keinen Feilsch-Schieberegler und keinen Verhandlungs-Minispielwürfel.
- Keinen Erfolg für „Kunde übers Ohr gehauen". Grauzone bleibt möglich (Konzept §6.5), aber sie **kommt zurück** (P10).
- Keine fiktive Dringlichkeit im Mund des Spielers ohne Preis: Wer „nur heute" sagt und es ist nicht wahr, verliert
  Vertrauen, wenn der Kunde wiederkommt – belegt abgelehnte Technik [66] C.
- Keine US-F&I-Erträge. 2.500 $ je Fahrzeug würden die Wirtschaft kippen (Abschnitt 7).
- Keine erfundene Statistik in der Oberfläche. Die drei ADAC-Quoten dürfen stehen, weil sie belegt sind; „47 % erzielen
  keinen Nachlass" nicht.

---

## 11. Widersprüche, ausdrücklich benannt

| Nr | Widerspruch | Stand |
|---|---|---|
| **W1** | Verhandlungsspanne GW: 5–10 % bis 15 % [29] gegen 5–15 % [27] gegen 2–6 % (R1-Schätzung) gegen „bis 30 %" (R1 [Q30]) | **Teilweise aufgelöst:** hohe Werte sind mit 1,1 % Rendite unvereinbar; Standfahrzeuge erklären die Spitzen |
| **W2** | Probefahrt-Selbstbeteiligung: „wenige hundert bis über 1.000 €" [15] gegen „meist 1.000–2.000 €" [17] | **offen** – als Spanne 300–2.000 € führen |
| **W3** | Inzahlungnahme: 80–90 % des Privatmarktwerts [28] gegen 20–30 % unter Markt [91] gegen „etwa die Hälfte" bei 3.000 € (R2 [58]) | **aufgelöst über Preisband**: absolute Kosten, nicht Prozente (Abschnitt 6.1) |
| **W4** | GwG-Identitätsprüfung im Autohandel ab **10.000 €** [54][57] gegen **ab 3.000 €** [59], von einem Faktencheck als prüfbedürftig geführt [56] | **offen** – im Spiel 10.000 € verwenden, da Verbandsquelle (A) |
| **W5** | ADAC-Methodik: 100 Gespräche / 10 Modelle [19] gegen 14 Fahrzeuge × 8 Gespräche [18] | **offen**; die Stufenquoten selbst sind in allen Berichten gleich |
| **W6** | US-F&I: 2.515 $ / 2.534 $ (börsennotierte Gruppen) [95][96] gegen 1.800–2.800 $ (Einzelbetriebe) [97] | **erklärbar** durch verschiedene Erhebungsbasen; für DE ohnehin nicht verwendbar |
| **W7** | Lead-Reaktionszeit: Ziel unter 60 Min [34] gegen Realität 9–12,5 Arbeitsstunden [33] | **kein echter Widerspruch** (Ziel gegen Ist); beide Quellen sind Anbieter, Studie nicht verifiziert |
| **W8** | Festpreis: „oft wirklich keine Luft" [36] gegen „fast 90 % geben beim ersten Nachfragen" [18] | **erklärbar**: [18] betraf Neuwagen beim Vertragshändler, [36] Gebrauchtwagen im freien Handel |

## 12. Lücken – was R11 nicht belegen konnte

| Nr | Lücke | Wirkung auf das Spiel |
|---|---|---|
| **L1** | Kein veröffentlichter Verkaufsprozess eines deutschen Autohauses (bestätigt R2 §14) | Ablauf bleibt aus DE-Ratgebern + US-Praxis zusammengesetzt |
| **L2** | Keine deutsche Abschlussquote, keine Interessenten-pro-Verkauf-Zahl; nur ein Anbieter-Rechenbeispiel mit 12 % [33] | Konversion muss per Bot-Simulation kalibriert werden, nicht aus Quellen |
| **L3** | Keine Messung der **Dauer** der Gesprächsschritte im deutschen Autohaus | Zeiten in 1.1 sind Schätzung |
| **L4** | Keine Studie, die die Überschätzung des eigenen Restwerts **beziffert** (nur die *Nature*-Studie zur Unterschätzung der Gesamtkosten [92]) | `kunde_wertueberschaetzung_pct` bleibt Designparameter |
| **L5** | Keine belastbare, aktuelle deutsche **Verkäufer**-Kundentypologie; die gefundene Käufertypologie ist ca. 6 Jahre alt und räumt eigene Unschärfe ein [11][12] | Typen K1–K15 sind Konstruktion aus belegten Einzelmerkmalen |
| **L6** | Nichts dazu, **wie** deutsche Händler Kunden ablehnen | Ablehnungsstufen sind Vorschlag |
| **L7** | Nichts zur **Nachbetreuung** (Nachfassanruf, Bewertungsbitte) | P10 ist weitgehend konstruiert |
| **L8** | Nichts dazu, wie Händler auf **schlechte Bewertungen** reagieren | Reputationsschleife ohne Quellenbasis |
| **L9** | Keine deutsche Zahl zur **Finanzierungsprovision** je Vertrag (bestätigt R2 §10) | 200–600 € bleibt Schätzung |
| **L10** | Keine Quelle zur Zugabe **„Lieferung an die Haustür"** | als Zugabe trotzdem plausibel, aber gekennzeichnet |
| **L11** | Kein autospezifischer deutscher **Einwandkatalog im Wortlaut** | E1–E28 sind Formulierung nach belegtem Muster |
| **L12** | Keine Originalquelle für die ADAC-Studie im Volltext (nur Pressemeldung und Presseberichte), da direkte Abrufe gesperrt waren | Stufenquoten sind über drei unabhängige Berichte gestützt, aber nicht am Original geprüft |

---

## 13. Quellentabelle

Alle Links am **2026-11-27** über WebSearch ermittelt; Volltextabrufe waren nicht möglich (Abschnitt 0). „o. D." = die
Quelle wies in den Suchergebnissen kein Datum aus.

| Nr | Titel / URL | Datum | Stufe | Belegt |
|---|---|---|---|---|
| 1 | AUTOHAUS next – Die Kaufmotive kennen · https://www.autohaus.de/nachrichten/autohandel/die-kaufmotive-kennen-2482611 | o. D. | B | sechs Phasen des Verkaufsgesprächs (Neuwagen), eigener GW-Prozesszyklus |
| 2 | automobilverkaufsberater.de – Verkaufsgespräch · https://www.automobilverkaufsberater.de/Verkaufsgespr%C3%A4ch | o. D. | C | Phasenbegriffe im Automobilverkauf |
| 3 | assistent24 Blog – Verkaufsgespräche im Autohaus vorbereiten · https://assistent24.at/blog/verkaufsgespraech-autohaus-vorbereiten | o. D. | C | drei Einstiegsfragen: Fahrzeug, Zeitpunkt, Budget |
| 4 | yareto – Das Verkaufsgespräch · https://www.yareto.de/magazin/verkaufsgespraech | o. D. | C | Phasen Vorbereitung, Bedarfsanalyse, Präsentation, Verhandlung, Abschluss |
| 5 | AutoAlert – The Car Sales Process: All 10 Steps · https://www.autoalert.com/car-sales-process/ | o. D. | C | US-Ablauf; Bewertung vor dem „write up"; meet and greet oft übereilt |
| 6 | AutoAlert – Dealership Slang: 50+ Insider Terms · https://www.autoalert.com/dealership-slang/ | 2026 | C | be-back, grinder, Kundentypbegriffe |
| 7 | LeadLocate – What Is the Road to Sale · https://leadlocate.com/sales-leads/what-is-the-road-to-sale | o. D. | C | 8–10-stufiger Standardprozess |
| 8 | Automotive Sales Playbook (PDF) · https://thedigitalcarguy.com/gallery/Automotive%20Sales%20Playbook.pdf | 2023-09-11 | C | „silent walk around" beim Altwagen |
| 9 | insider-car-buying-tips.com – Steps to the Sale · https://www.insider-car-buying-tips.com/how_to_sell_cars.html | o. D. | C | Verkäufer-Schulungsablauf, T.O.-Praxis |
| 10 | DealerSpark – Dealership Glossary · https://dealerspark.ai/glossary | o. D. | C | walk-around als Unterscheidung Preisjäger/Käufer; chisler |
| 11 | AUTOHAUS – Käufertypologie · https://www.autohaus.de/nachrichten/gw-trends/kaeufertypologie-2718939 | ca. 2020 | B | NW-Käufer rational/pflichtbewusst, GW-Käufer erlebnisorientiert/hedonistisch |
| 12 | GW-trends – Käufertypologie · https://www.gw-trends.de/kaeufertypologie-676158.html | ca. 2020 | B | wie [11]; Typologie „oftmals nur schwer" erstellbar |
| 13 | schaden.news – Tipps im Umgang mit Kunden · https://schaden.news/de/article/link/42180/mit-welchen-tipps-werkstaetten-im-umgang-mit-kunden-punkten | o. D. | B | 19 Kundentypen in der Automotive-Branche (Werkstattbezug) |
| 14 | ADAC Nordrhein – Vereinbarung über die Probefahrt (PDF) · https://www.adac-nordrhein.de/wp-content/uploads/sites/49/2023/12/Vereinbarung-ueber-die-Probefahrt-mit-einem-gebrauchten-Fahrzeug.pdf | 2023-12 | A | Muster: Probefahrer ersetzt Selbstbeteiligung und Rückstufungsschaden; Ausweis als Pfand |
| 15 | mobile.de Magazin – Probefahrt: Ablauf, Versicherung, Vertrag · https://www.mobile.de/magazin/artikel/probefahrt-vertrag-versicherung-und-co-25006 | o. D. | B | Versicherung über das Autohaus, spürbare Selbstbeteiligung |
| 16 | t-online – Regeln für jede Probefahrt · https://www.t-online.de/mobilitaet/recht-und-verkehr/id_88263048/probefahrt-beim-autokauf-diese-regeln-schuetzen-vor-teuren-fehlern.html | o. D. | B | keine gesetzliche Dauer; 30–60 Min; keine Haftung bei leichter Fahrlässigkeit ohne Hinweis |
| 17 | bussgeldkatalog.org – Probefahrt · https://www.bussgeldkatalog.org/probefahrt/ | 2026 | C | mind. 45 Min; Selbstbeteiligung meist 1.000–2.000 € (W2); Polizei nach Unfall |
| 18 | ADAC Presse – Nachfragen kann tausende Euro sparen · https://presse.adac.de/meldungen/adac-ev/technik/nachfragen-kann-tausende-euro-sparen.html | 2026 (ca. 230 Tage alt) | A | fast 90 % Rabatt ohne Tricks; Methodik 14 Fahrzeuge × 8 Gespräche (W5); **Neuwagen** |
| 19 | t-online – ADAC hat 100 Verhandlungen geführt · https://www.t-online.de/mobilitaet/autos/id_100394378/rabatt-bei-autokauf-adac-hat-100-verhandlungen-gefuehrt-test.html | 2026 | B | Methodik 100 Gespräche / 10 Modelle (W5) |
| 20 | t-online – Rabatt beim Auto kaufen: mit diesem Trick · https://www.t-online.de/mobilitaet/aktuelles/id_101200810/rabatt-beim-auto-kaufen-mit-diesem-trick-holen-sie-beim-autokauf-mehr-raus.html | 2026 | B | **13 % bei 2. Nachfrage, 6 % bei 3.**; BMW > 700 € in Stufe 2; Renault erst in Stufe 2 |
| 21 | Volksstimme – ADAC-Test Rabatt · https://www.volksstimme.de/leben/auto/rabatt-beim-autokauf-nachfragen-kann-tausende-euro-sparen-4228820 | 2026 | B | Bestätigung der Stufenquoten |
| 22 | wie-verkaufen.de – Bedarfsermittlung im Verkaufsgespräch · https://wie-verkaufen.de/bedarfsanalyse-kundenverstaendnis/bedarfsermittlung-im-verkaufsgespraech/ | 2026 | C | fünf Fragengruppen in fester Reihenfolge; geschlossene Fragen nur zur Bestätigung |
| 23 | Schweizer – Der Einfluss des ersten Angebots (PDF) · https://www.markschweizer.ch/wp-content/uploads/2017/09/schweizer_ankereffekt.pdf | 2017-09 | B | Galinsky/Mussweiler 2001: 19,7 gegen 24,8 Mio. $ je nach erstem Gebot |
| 24 | philippeloosli.ch – Bedarfsanalyse: 15 Fragen · https://philippeloosli.ch/bedarfsanalyse-verkauf/ | o. D. | C | Kunde redet 70 % der Zeit; „Warum?" vermeiden |
| 25 | Dirk Kreuter – Bedarfsanalyse · https://www.dirkkreuter.com/blog/bedarfsanalyse | o. D. | C | vier Themenfelder für Autoverkäufer; 6-Punkte-Check (Video nicht geprüft) |
| 26 | auto motor und sport – Alles über Preisverhandlungen beim Gebrauchtkauf · https://www.auto-motor-und-sport.de/verkehr/alles-was-sie-ueber-preisverhandlungen-wissen-muessen/ | o. D. | B | Inspektion beim Markenhändler „schnell vierstellig" |
| 26a | AutoScout24 AT – Verhandlung beim Autokauf · https://www.autoscout24.at/informieren/ratgeber/verhandeln/verhandlung-beim-autokauf/ | o. D. | C | Zugaben kosten den Händler oft weniger, als sie dem Käufer bringen; Zugabenliste |
| 27 | Gutachter Keser – Preisverhandlung beim Gebrauchtkauf · https://www.gutachter-keser.de/post/auto-gebraucht-kaufen-tipps-und-tricks-f%C3%BCr-die-preisverhandlung | o. D. | C | 5–15 % beim GW (W1); Zugaben TÜV, Ölwechsel, Reifen |
| 28 | Autohaus Dethloff – Auto in Zahlung geben · https://www.autohaus-dethloff.de/blog/auto-in-zahlung-geben-bewertung-haendler/ | 2026 | C | 80–90 % des Privatmarktwerts (W3); Rundgang „jeder Kratzer"; beide Preise getrennt |
| 29 | Autohaus Dethloff – Gebrauchtwagen Preis verhandeln · https://www.autohaus-dethloff.de/blog/gebrauchtwagen-preis-verhandeln/ | 2026 | C | 5–10 %, Einzelfälle bis 15 %; Standfahrzeuge verhandelbarer; ADAC-Check 100–150 €; Käuferfehler |
| 30 | smokeandluck.de – Kaufinteressenten erkennen · https://smokeandluck.de/blog-kaufinteressenten-erkennen-autohaus | o. D. | C | Kaufsignale: Fahrzeug, Zeitpunkt, Inzahlungnahme, Finanzierung, Probefahrt |
| 31 | AUTOHAUS Advertorial – mobile.de: Schneller reagieren, mehr verkaufen · https://www.autohaus.de/advertorials/artikel/haendler-fragen-mobile-de-antwortet-schneller-reagieren-mehr-verkaufen-3781298 | 2026 | C | Werbeaussage: kürzere Reaktionszeit erhöht Abschlussquote „spürbar" |
| 32 | AUTOHAUS – mobile.de mit Update: KI, Lead-Bearbeitung · https://www.autohaus.de/nachrichten/gw-trends/mobile-de-mit-update-mehr-ki-lead-bearbeitung-preissteuerung-und-reichweite-3828083 | 2026 | B | 45 % der schriftlichen Antworten über die KI-Funktion |
| 33 | driveee.de – Leadmanagement im Autohaus · https://driveee.de/leadmanagement-im-autohaus-warum-du-50-deiner-leads-verlierst-und-wie-ki-das-in-60-sekunden-aendert/ | o. D. | C | zitiert Iskander-Studie: 9–12,5 Arbeitsstunden Reaktionszeit; Rechenbeispiel 12 % Abschlussquote |
| 33a | bussgeldkatalog.org – Inzahlungnahme eines Kfz · https://www.bussgeldkatalog.org/inzahlungnahme/ | 2026 | C | Rabattfalle: hoher NW-Nachlass gegen niedrigen Altwagenpreis; getrennt verhandeln |
| 34 | sw-business-solutions.de – Leadmanagement Autohaus · https://www.sw-business-solutions.de/blog/leadmanagement-autohaus | o. D. | C | Zielwert erste Antwort unter 60 Minuten |
| 35 | ADAC – Rücktritt vom Kaufvertrag · https://www.adac.de/rund-ums-fahrzeug/auto-kaufen-verkaufen/kauftipps/ruecktritt-vom-kaufvertrag/ | o. D. | B | kein allgemeines Rücktrittsrecht; Rückgabe oft nur Kulanz; 14-Tage-Widerruf bei verbundener Finanzierung |
| 36 | gebrauchtwagen-guide.de – Gebrauchtwagen Preis verhandeln · https://gebrauchtwagen-guide.de/gebrauchtwagen-preis-verhandeln/ | o. D. | C | Festpreise teils real („keine Luft"); dann Extras oder weitersuchen |
| 37 | in-mind.org – Der Verhandlungsbeginn · https://de.in-mind.org/article/der-verhandlungsbeginn-wer-startet-wann-nicht-und-wie-in-eine-verhandlung | o. D. | B | erstes Angebot setzt den Rahmen; bei unbekanntem Wert der Gegenseite den Vortritt lassen |
| 38 | pkw.de – Autokauf verhandeln · https://www.pkw.de/magazin/autokauf-verhandeln/ | o. D. | C | Händler nennt zuerst den Preis; Preislimit vorbereiten |
| 39 | businesscircle.at – Acht Regeln der Verhandlungsforschung · https://www.businesscircle.at/newsroom/acht-regeln-der-verhandlungsforschung | o. D. | C | Erfolg wird subjektiv an der Entfernung von der Ausgangsforderung gemessen |
| 39a | motor-talk – (Fast) Fixpreise bei Händler-Gebrauchtwagen? · https://www.motor-talk.de/forum/-fast-fixpreise-bei-haendler-gebrauchtwagen-t6643392.html | o. D. | C | Forum: frisch eingestellte Fahrzeuge „relativ wenig verhandelbar" |
| 40 | motor-talk – Kein Verhandeln mehr bei Händlern? · https://www.motor-talk.de/forum/kein-verhandeln-mehr-bei-haendlern-t6416014.html | o. D. | C | Forum: Markt „transparent wie nie"; DAT/Schwacke sind Einkaufspreise |
| 41 | Verbraucherpresse zu Verkäufertricks (AOL-Zusammenstellung) · https://www.aol.com/lifestyle/17-sneaky-car-salesman-tactics-101053590.html | o. D. | C | Lenkung auf die Monatsrate statt den Gesamtpreis als Technik |
| 42 | ADAC – Gebrauchtwagen kaufen (Checkliste) · https://www.adac.de/rund-ums-fahrzeug/auto-kaufen-verkaufen/gebrauchtwagenkauf/gebrauchtwagen-kaufen/ | o. D. | B | Fragen nach Unfall/Nachlackierung, Vorbesitzern, Besitzdauer, fehlendem Scheckheft; vage Reparaturauskünfte |
| 42a | pkw.de – Zugaben · (wie [38]) | o. D. | C | Garantieerweiterung, kostenlose Tankfüllung; schriftlich festhalten |
| 43 | kfzsachverstand.de – Wann ist ein Gebrauchtwagen unfallfrei · https://kfzsachverstand.de/wann-ist-ein-gebrauchtwagen-unfallfrei-fakten-zur-unfallfreiheit/ | o. D. | C | „unfallfrei" wird oft eng gemeint; Zusagen schriftlich; Ablehnung eines Gutachters als Indiz |
| 43a | Zurich AT – Autokauf verhandeln · https://www.zurich.at/blog/mobilitaet/autokauf-verhandeln-tipps | o. D. | C | Winterreifensatz 500–1.000 €; Servicepakete summieren sich |
| 44 | carspector Blog – Auto ohne Scheckheft kaufen · https://blog.carspector.de/auto-ohne-scheckheft-kaufen/ | o. D. | C | fehlendes Original-Scheckheft beim Händler hinweispflichtig, sonst Mangel |
| 45 | AutoScout24 – Checkliste für den Autokauf · https://www.autoscout24.de/informieren/ratgeber/kaufabwicklung/checkliste-fuer-den-autokauf/ | o. D. | C | Übergabeumfang: ZB I/II, HU-/AU-Bericht, Serviceheft, alle Schlüssel |
| 46 | Autohaus Dawud – Übergabeprotokoll Auto · https://www.autohaus-dawud.de/ratgeber-uebergabeprotokoll-auto.html | o. D. | C | Protokoll nicht vorgeschrieben, verhindert Streit; Zahlung vor Herausgabe |
| 47 | Yourenti – Fahrzeugübergabeprotokoll · https://yourenti.de/articles/fahrzeuguebergabeprotokoll | 2026 | C | 15–20 Min Übergabedauer (Mietbereich, nur eingeschränkt übertragbar) |
| 48 | bussgeldkatalog.org – Gebrauchtwagenkauf Checkliste · https://www.bussgeldkatalog.org/gebrauchtwagenkauf-checkliste/ | 2026 | C | Besichtigung nur bei Tageslicht; Probefahrt mind. 30 Min selbst fahren; kein Rückgaberecht |
| 49 | Autohaus Dethloff – GW-Probefahrt Checkliste · https://www.autohaus-dethloff.de/blog/gebrauchtwagen-probefahrt-checkliste-2/ | o. D. | C | stillschweigende Haftungsfreistellung; Händler-Vollkasko bei leichter Fahrlässigkeit |
| 50 | netconnection – Probefahrt im Autohaus · https://www.netconnection-gmbh.de/ratgeber/probefahrt-im-autohaus-was-kaufer-und-handler-wissen-sollten | o. D. | C | Inhalt der Probefahrtvereinbarung; DSGVO bei Ausweisdaten |
| 51 | juraforum – Kaufvertrag Auto mit Anzahlung · https://www.juraforum.de/lexikon/kaufvertrag-auto-mit-anzahlung | o. D. | B | verbindliche Bestellung = Kaufvertrag § 433 BGB; Anzahlung ≠ Reservierungsgebühr; § 346 BGB |
| 52 | carbuyally – Anzahlung und Reservierung absichern · https://carbuyally.de/ratgeber/angebot-unterschrift/anzahlung-reservierung-absichern/ | o. D. | C | Reservierungsgebühr nur bei wirksamer Vereinbarung; Finanzierungsvorbehalt muss im Vertrag stehen |
| 53 | geistmagazin – Ankereffekt · https://geistmagazin.de/lexikon/ankereffekt/ | o. D. | C | Northcraft/Neale 1987 (Makler); Loschelder u. a. 2014: Präzision verstärkt den Anker |
| 54 | ZDK – Bekämpfung von Geldwäsche im Kfz-Gewerbe (PDF, RP Gießen) · https://rp-giessen.hessen.de/sites/rp-giessen.hessen.de/files/2021-12/zdk_broschuere-gwg_02-2019_gesamt.pdf | 2019-02 | A | Identitätsfeststellung ab 10.000 € Bargeld; Gefahr der Aufsplittung |
| 55 | autoservicepraxis – Neues Geldwäschegesetz: Vorsicht bei Bargeschäften · https://www.autoservicepraxis.de/nachrichten/kfz-werkstatt/neues-geldwaeschegesetz-vorsicht-bei-bargeschaeften-2516452 | o. D. | B | Pflichten auch bei grundsätzlicher Ablehnung von Barzahlung |
| 56 | mimikama – Faktencheck EU-Bargeldgrenze · https://www.mimikama.org/bargeld-grenze-eu-geldwaeschepaket/ | 2026 | B | 10.000 € ab 10.07.2027 (Art. 80 AMLR), Privatgeschäfte ausgenommen; 3.000-€-Behauptung prüfbedürftig (W4) |
| 57 | AutoScout24 – Bezahlung beim Autokauf · https://www.autoscout24.de/informieren/ratgeber/sicherer-fahrzeugkauf/bezahlung-autokauf/ | o. D. | C | Ausweis ab 10.000 €; viele Händler lehnen höhere Barzahlung wegen Aufwands ab |
| 58 | anwalt.de – Bargeldobergrenze 10.000 € ab 2027 · https://www.anwalt.de/rechtstipps/bargeldobergrenze-10-000-eur-ab-2027-was-das-eu-geldwaeschepaket-fuer-sie-bedeutet-234499.html | o. D. | B | AMLR-Obergrenze, Geltungsbeginn |
| 59 | auto motor und sport – 10.000-Euro-Bargeldgrenze ab 2027 · https://www.auto-motor-und-sport.de/verkehr/10-000-euro-bargeldgrenze-ab-2027-die-auswirkungen-auf-den-autohandel/ | 2026 | B | behauptet Identitätsprüfung im Autohandel **ab 3.000 €** (W4) |
| 60 | wirtschaftswissen.de – „Die Konkurrenz ist billiger" · https://www.wirtschaftswissen.de/unternehmensfuehrung/marketing/vertrieb/die-konkurrenz-ist-billiger-wie-sie-ihren-hoeheren-preis-rechtfertigen/ | o. D. | C | Einwand öffnen statt abwehren; „oft Äpfel mit Birnen" |
| 61 | tom-martens.de – Konkurrenzargumente im Verkauf · https://www.tom-martens.de/vertrieb-lernen-ratgeber/der-richtige-umgang-mit-konkurrenzargumenten-im-verkauf | o. D. | C | Differenz in Euro umrechnen und gegen Leistungen verrechnen |
| 62 | Swiss Sales Academy – Preiseinwand „Der Wettbewerb ist billiger" · https://www.swiss-sales-academy.com/preiseinwand-behandeln-der-wettbewerb-ist-billiger-na-und/ | o. D. | C | nicht sofort nachgeben |
| 63 | stephanheinrich.com – Erkennen, ob bessere Preise vorliegen · https://stephanheinrich.com/preisverhandlung-und-abschluss/erkennen-ob-der-einkaeufer-bessere-preise-vorliegen-hat/ | o. D. | C | Kunden nennen niedrigere Preise, als sie zu zahlen bereit wären |
| 64 | Oliver Schumacher – Abschlusstechnik · https://oliver-schumacher.de/abschlusstechnik-so-gelingt-der-abschluss-im-verkauf/ | o. D. | C | Reaktanz: Gedrängte verteidigen ihre Entscheidungsfreiheit |
| 65 | Ulrike Knauer – Closing-Technik · https://www.ulrikeknauer.com/closing-technik/ | o. D. | C | zu frühes Closing als verbreitetster Fehler, gefährdet Vertrauen |
| 66 | clever-verkaufen-lernen.de – Closing-Techniken · https://clever-verkaufen-lernen.de/der-perfekte-abschluss-closing-techniken-fuer-den-erfolgreichen-verkauf/ | o. D. | C | Einwände nicht überhören; keine fiktive Dringlichkeit; konkreter Termin statt „nur heute" |
| 67 | alexanderverweyen.com – Die Abschlussfrage · https://www.alexanderverweyen.com/news/die-abschlussfrage-so-fragen-sie-richtig-nach-dem-abschluss/ | o. D. | C | Grenze bei künstlichem Druck; Authentizität schlägt Verkaufsdruck |
| 68 | Dirk Kreuter – Abschlusstechniken Verkauf · https://www.dirkkreuter.com/blog/abschlusstechniken-verkauf | o. D. | C | Alternativfragen; offene statt Ja/Nein-Fragen |
| 69 | CBC – car salesman tips · https://amp.cbc.ca/news/canada/manitoba/car-salesman-tips-1.3764283 | o. D. | B | journalistische Darstellung der Verkaufstechniken aus Käufersicht |
| 70 | (wie [41]) – Monatsraten-Lenkung | o. D. | C | siehe [41] |
| 71 | vertriebsakademie.de – Einwandbehandlung · https://vertriebsakademie.de/ratgeber/einwandbehandlung-verkaufsgespraech | o. D. | C | „Zu teuer im Vergleich wozu?"; **sofortiger Rabatt entwertet den ersten Preis**; Reframing |
| 72 | wie-verkaufen.de – Einwandbehandlung · https://wie-verkaufen.de/verkaufstechniken-ueberzeugung/einwandbehandlung/ | 2026 | C | Gegenfrage, Schweigen, Präzisierung des Einwands |
| 73 | Hohenheimer Working Paper hwp w&u 12 (PDF) · https://theology-ethics.uni-hohenheim.de/fileadmin/einrichtungen/theology-ethics/hhwpwue_12.pdf | o. D. | B | Reziprozität als Ergebnistaktik: „Auf eine Konzession muss eine Gegenkonzession folgen" (Putnam/Jones) |
| 74 | lotaro.de – Reziprozitätsprinzip (Cialdini) · https://www.lotaro.de/blogs/das-reziprozitatsprinzip-cialdini-psychologie-der-uberzeugung-fur-ethische-und-erfolgreiche-verhandlungen | o. D. | C | Door-in-the-Face: Rückzug einer überzogenen Forderung wirkt als Zugeständnis |
| 75 | AutoScout24 – Betrug beim Autoverkauf · https://www.autoscout24.de/informieren/ratgeber/sicherer-fahrzeugkauf/betrug-autoverkauf/ | o. D. | C | Warnzeichen: Preis deutlich unter Markt, keine Besichtigung, nur E-Mail, Ausland |
| 76 | dealspeak.ai – Car Sales Objections and Responses · https://www.dealspeak.ai/blog/car-sales-objections-and-responses | o. D. | C | „just looking" und „need to think about it": eingrenzende Frage, Präzisierung |
| 77 | Selling-Energy-Beitrag „I Need to Think About It" · https://www.goodreads.com/author_blog_posts/16790713-i-need-to-think-about-it | o. D. | C | den Satz wörtlich zu nehmen verliert Geschäfte |
| 78 | Quizlet – auto sales objections (Karteikarten) · https://quizlet.com/554121478/auto-sales-objections-flash-cards/ | o. D. | C | „talk to my wife" als Kaufsignal, Bedingungsfrage |
| 79 | RevDojo – Overcome „I'm Not Buying Today" · https://www.revdojo.com/overcome-im-not-buying-objection-in-car-sales | o. D. | C | „looking day" akzeptieren, nächsten Schritt setzen |
| 80 | autocheatsheet.com – Car Salesman Slang · https://www.autocheatsheet.com/car-salesman-slang/car-sales-slang-lingo-terms.html | o. D. | C | stroker, pipe smoker, chisler |
| 81 | rockhoundauto.com – Dealer Slang: What They Call You · https://rockhoundauto.com/blog/dealer-slang-dictionary-what-they-call-you | o. D. | C | be-back gilt branchenintern als verloren |
| 82 | toyotaautodealer.com – What Are Tire Kickers · https://toyotaautodealer.com/what-are-tire-kickers/ | o. D. | C | tire kicker nicht zwingend Zeitverschwendung, oft Frühphase |
| 83 | enradius.com – Car Dealership Slang Dictionary · https://www.enradius.com/car-dealership-slang-dictionary/ | o. D. | C | grinder: „will immer mehr für weniger" |
| 84 | AUTOHAUS – Remarketing von Elektroautos: Restwerttransparenz · https://www.autohaus.de/nachrichten/gw-trends/remarketing-von-elektroautos-wie-transparenz-ueber-den-restwert-entscheidet-3826319 | 2026 | B | DAT-Befragung: 72 % der Autokäufer zweifeln am Wiederverkaufswert |
| 85 | mannheim24 – Autoverkauf beim Händler · https://www.mannheim24.de/auto/autoverkauf-beim-haendler-macht-geschaeft-mannheim-8763105.html | o. D. | C | „Viele Autobesitzer überschätzen den verbliebenen Wert ihrer Gebrauchtwagen" |
| 86 | frag-einen-anwalt – Kulanz bei Gebrauchtwagenkauf · https://www.frag-einen-anwalt.de/Kulanz-bei-Gebrauchtwagenkauf--f315473.html | o. D. | C | Kulanz = freiwillige Leistung ohne Rechtsgrund, kein Anspruch |
| 87 | Polizei NRW Köln – Betrugsmasche beim Online-Gebrauchtwagenkauf · https://koeln.polizei.nrw/artikel/betrugsmasche-beim-online-gebrauchtwagenkauf | o. D. | A | Masche mit Ausweiskopien; Missbrauch der Dokumente |
| 88 | bussgeldkatalog.org – Betrug beim Autoverkauf · https://www.bussgeldkatalog.org/betrug-autoverkauf/ | 2026 | C | nur-E-Mail-Kontakt, schwer erreichbar; Abschöpfen von Name, Anschrift, Versicherungsdaten |
| 89 | Watchlist Internet – Betrug mit gefälschten Fahrzeugberichten · https://www.watchlist-internet.at/news/betrug-mit-gefaelschten-fahrzeugberichten/ | o. D. | B | Interessenten verlangen kostenpflichtige Berichte unseriöser Seiten |
| 90 | AutoScout24 AT – Sicherer Autoverkauf · https://www.autoscout24.at/informieren/ratgeber/sicherer-fahrzeugkauf/sicherer-autoverkauf/ | o. D. | C | Mehrheit der Interessenten seriös; Ablehnung nur bei konkreten Warnzeichen |
| 91 | autolos.de – Inzahlungnahme von Autos · https://www.autolos.de/inzahlungnahme-von-autos | o. D. | C | Angebote oft 20–30 % unter Marktwert (W3); Begründung Aufbereitung, Rücklage, Marge, Lager |
| 92 | idw / RWI, Uni Mannheim, Yale – Studie in *Nature* · https://idw-online.de/de/news745200 | o. D. | A | Unterschätzung der Pkw-Gesamtkosten um ca. 221 €/Monat (52 % der tatsächlichen Kosten); nur 29 % rechnen den Wertverlust mit |
| 93 | t-online – Diese Kosten unterschätzen viele Autofahrer · https://www.t-online.de/mobilitaet/aktuelles/id_101211768/auto-wertverlust-diese-kosten-unterschaetzen-viele-autofahrer.html | 2026 | B | Carwow: ungenutztes Auto ca. 4.401 €/Jahr, größter Posten Wertverlust; 17 % von 1.100+ Befragten fürchten unangemessenen Verkaufspreis |
| 94 | 123recht Forum – Inzahlungnahme, nachträgliche Wertsenkung · https://www.123recht.de/forum/auto-kauf-und-verkauf/Neuwagenkauf,-der-Gebrauchtwagen-wird-in-Zahlung-genommen-arglistige-Taeuschung-__f40098.html | alt | C | Einzelfall: Händler senkte den Altwagenwert nach Vertragsabschluss |
| 95 | Haig Partners – Q1 2025 Haig Report Insights · https://haigpartners.com/resources/q1-2025-haig-report-insights-fi-gross-profits-continue-climbing-in-q1-2025-approaching-historic-highs/ | 2025 | B | 2.515 $ F&I-Rohertrag je Fahrzeug (börsennotierte US-Gruppen) |
| 96 | Haig Partners – Q3 2025 Haig Report · https://haigpartners.com/resources/q3-2025-haig-report-fi-gross-profits-climb-toward-new-highs/ | 2025 | B | 2.534 $, +5,2 % z. Vj. |
| 97 | dealerint.com – How Much Do Car Dealerships Make · https://www.dealerint.com/blog/how-much-do-car-dealerships-make | 2026 | C | Spanne 1.800–2.800 $ bei gut geführten Betrieben (W6) |
| 98 | rework.com – F&I Per Vehicle Retail: Benchmarks · https://resources.rework.com/libraries/automotive-sales-growth/fi-per-vehicle-retail | 2026 | C | Zinsmarge 60–70 % des F&I-Ertrags; VSC-Ziel 40–60 %, GAP-Ziel 70–80 % |
| 99 | dealerre.com – Most Profitable F&I Products · https://dealerre.com/feeds/blog/most-profitable-f-i-products-auto-dealers-2025 | 2026 | C | VSC-Durchdringung 45 % (Q4/2025), 1.100–1.400 $+ je Vertrag |
| 100 | web.de / Stiftung Warentest – Gebrauchtwagenkauf: Vorsicht bei dieser Formulierung · https://web.de/magazine/ratgeber/finanzen-verbraucher/gebrauchtwagenkauf-vorsicht-formulierung-41863006 | o. D. | B | Inseratsfloskeln; FIN-Abgleich; HU-Plakette sagt nichts; Händler als Privatverkäufer |
| 101 | frinton.de – Welche Fehler beim Gebrauchtwagenkauf teuer werden · https://www.frinton.de/artikel/gebrauchtwagen-kaufen-welche-fehler-richtig-teuer-werden.html | o. D. | C | Kaufvertrag entscheidet über Ansprüche; Monatsrate verschleiert Finanzierungskosten |
| 102 | frag-einen-anwalt – Nachträgliche Kulanzablehnung VW-Autohaus · https://www.frag-einen-anwalt.de/Nachtraegliche-Kulanzablehnung-von-VW-Autohaus--f283579.html | o. D. | C | zugesagte Kulanz widerrufen; Rat: Kulanzzahlung erst bei geklärtem Folgeschaden annehmen |
| 103 | frag-einen-anwalt – Reklamation vom Gebrauchtwagen · https://www.frag-einen-anwalt.de/Reklamation-vom-Gebrauchtwagen--f398047.html | o. D. | C | Nacherfüllungsanspruch; Rücktritt erst nach zweimaliger Verweigerung |
| 104 | autokaufrecht.info – Rücknahme „aus Kulanz" (§ 29 ZPO) · https://autokaufrecht.info/2022/12/einheitlicher-erfuellungsort-bei-ruecknahme-der-kaufsache-aus-kulanz-29i-zpo/ | 2022-12 | B | auch freiwillige Rücknahme hat prozessuale Folgen |
| 105 | Kfz-Gewerbe Sachsen – Rückabwicklung eines Kaufvertrages (PDF) · https://www.kfz-sachsen.de/fileadmin/user_upload/Dossiers/Recht/Zivilrecht/Sachmangelhaftung/Handel/SMH_-_Rueckabwicklung_2019.pdf | 2019 | A | Verbandsleitfaden zur Rückabwicklung – Alltagsrelevanz des Falls |

---

## 14. Folgerungen für das Spiel – Übergabe an K2

Die zehn Punkte, die aus R11 unmittelbar in das Kapitel K2 gehören. Status aller Punkte: **Vorschlag (Claude,
autorisiert)** nach CLAUDE.md, konfigurierbar gebaut, jederzeit änderbar – mit Ausnahme der als belegt markierten Werte.

1. **Elf Phasen statt einer Preisabfrage** (10.1). Jede Phase überspringbar, jede mit Folgen. Ein Verkauf ist ein
   Nachmittag, nicht ein Klick.
2. **Drei sichtbare Zahlen – Vertrauen, Begeisterung, Geduld – und eine deterministische Abschlussformel** (10.2).
   Kein Würfel, kein verstecktes Rätsel; der Spieler kann die Regel lernen.
3. **Die Anti-Schieberegler-Regel:** Nachlass räumt keinen Einwand ab, kostet Rohertrag **und** senkt den Preisanker
   (`anker_erosion` 0,2–0,7). Damit ist Feilschen mechanisch die schlechteste Antwort – ohne Verbot. Das ist die
   Umsetzung von V9.
4. **28 Einwandkarten (E1–E28)** mit Wortlaut, abräumenden Belegen und abräumenden Zugaben. Drei Ausgänge je Einwand:
   belegt beantwortet, ausgewichen, mit Geld zugedeckt.
5. **Belegmappe als Spielgegenstand.** Argument ohne Beleg wirkt halb; wird es geprüft und war falsch, entsteht ein
   Reklamationsfall. Das verbindet 6.1 (Historie) direkt mit dem Gespräch.
6. **Neun Zugeständnisse mit asymmetrischem Wert** (10.3) plus Reziprozitätsregel: Wer etwas gibt, darf etwas verlangen.
7. **Die drei ADAC-Quoten als belegtes Kundenverhalten** (10.4): 90 % / 13 % / 6 %. Standhalten ab der zweiten
   Nachfrage ist der Normalfall – und „Festpreis-Händler" ist ein vollwertiger Spielstil.
8. **Inzahlungnahme als Formel, nicht als Prozentsatz** (6.1): Marktwert minus Aufbereitung, Standkosten, Rücklage,
   Zielrohertrag. Getrennte Preise, offene Rechnung, schriftliche Bewertung.
9. **Finanzierung mit deutscher Größenordnung** (200–600 € einmalig), nicht mit US-F&I-Erträgen – plus das belegte
   14-tägige Widerrufsrecht, das einen finanzierten Verkauf zwei Wochen lang unsicher macht.
10. **Die Verzögerung als Kern:** Was im Gespräch verschwiegen oder vage zugesagt wird, kommt in P10 als Reklamation,
    Kulanzkosten und Reputationsverlust zurück (Gespräch 7). Das ist genau die Lücke, die R6 bei den Vorbildern
    festgestellt hat – und der Grund, warum sich dieses Verkaufsgespräch echt anfühlen wird.
