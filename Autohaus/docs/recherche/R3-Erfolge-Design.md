# R3 – Erfolge (Achievements) gut gestalten

**Stand:** 2026-11-27. **Auftrag:** Recherche R3 zum Projekt „Autohaus“ (Arbeitstitel), Gebrauchtwagenhändler-Simulation, Steam/PC, Godot 4, Einzelspieler zuerst.
**Status aller Gestaltungsvorschläge in diesem Dokument:** *Vorschlag (Claude)*. Alle Spielzahlen sind **Platzhalter**. Bestätigt vom Projektinhaber sind nur die in `docs/KONZEPT.md` genannten Punkte (Steam/PC, Genre, Einzelspieler zuerst, Prototyp, Godot 4, erfundene Marken, Ziel „viel besser“, Suchtfaktor über Erfolge/Fortschritt/Meisterschaft statt Glücksspiel).

---

## 0. Methode, Datenbasis und Grenzen dieser Recherche

### 0.1 Was ich gemacht habe

**25 WebSearch-Anfragen** (deutsch und englisch, eine im Modus *extended*) und eine **eigene Primärmessung (Stufe A)**: zwei offene Steam-Schnittstellen, die in dieser Sitzung erreichbar waren, am 2026-11-27 selbst abgerufen für 45 App-IDs → **33 Spiele mit vollständigen Erfolgsdaten, 2.419 ausgewertete Einzelerfolge**.

- `api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2/` – je Erfolg der Anteil **aller Besitzer weltweit**. Dieselbe Zahl, die Steam öffentlich anzeigt, aber für *alle* Erfolge eines Spiels, nicht nur die ersten zehn.
- `store.steampowered.com/api/appdetails` – Erfolgsanzahl, Erscheinungsdatum, Preis, DLC-Liste.

Auswertungsskript und Rohdaten liegen im Scratchpad (`.../scratchpad/steam_ach.py`, `steam_ach.json`, `steam_ach2.json`) und können gelöscht werden; das Skript ist mit reiner Standardbibliothek wiederholbar.

### 0.2 Bestätigung der Angaben aus der Aufgabenstellung

Die eigene Messung bestätigt die in der Aufgabe genannten Steam-Zahlen zu *Car For Sale Simulator* **exakt**: 57 Erfolge, mittlere Freischaltquote 38,5 %, häufigster Erfolg `fraud` 88,4 %, `buycar_1` 87,9 %, `sellcar_1` 82,4 %; seltenste `stole_10car` 0,9 %, `washcar_100` 1,0 %, `auction_10PutCar` 1,6 %, `washcar_50` 2,0 %, `gascar_100` 4,3 %. Abweichung nur bei `auction_10PutCar` (gemessen 1,6 %, in der Aufgabe 1,7 %) – das ist normale Tagesschwankung der Steam-Statistik. Die Datenbasis der Aufgabenstellung ist damit geprüft und belastbar.

### 0.3 Was nicht ging – ehrlich benannt

- **`partner.steamgames.com` (Steamworks-Entwicklerdokumentation) war nicht abrufbar** (DNS-Auflösung verweigert; der Host ist in den Netzwerkeinstellungen dieser Sitzung nicht freigegeben). Alle Steamworks-Angaben in Abschnitt 1 stammen deshalb aus **Suchzusammenfassungen mit wörtlichen Zitaten der Originalseiten** oder aus Zweitquellen: inhaltlich Herstellerdokumentation (Stufe A), Übertragungsweg aber nur Stufe B. **Vor der Umsetzung ist jede Zahl aus Abschnitt 1 direkt im Steamworks-Backend zu prüfen.** `arxiv.org` und `www.gamedeveloper.com` waren ebenfalls gesperrt; von der einzigen quantitativen Fachstudie (Q10) liegen nur Kurzfassung und Zitate vor.
- **Keine belastbare Umfrage** dazu gefunden, welcher Anteil der Spieler Erfolge überhaupt wichtig findet. Quantic Foundry erhebt ein Motiv „Achievement“ über 400.000 Befragte, veröffentlicht aber keinen Anteilswert dazu (Q42, Stufe B); alles andere waren Einzelzahlen aus Foren und Blogs (Stufe C), die ich nicht als Beleg verwende. Lücke bleibt offen.
- **Zeit bis zum ersten/fünften Erfolg und bis 100 %** ist aus öffentlichen Steam-Daten **nicht messbar** (nur Quoten, keine Zeitstempel). Alle Zeitangaben sind als **Schätzung** mit Spannweite gekennzeichnet.
- **Zuordnung Erfolg → DLC** ist über die offene Schnittstelle nicht abfragbar. Die Erklärung in 4.4 ist eine gut gestützte **Hypothese**, kein Beweis.

## 1. Steamworks: Regeln und Technik

> Herkunft: Steamworks-Dokumentation, zitiert über Suchzusammenfassungen (Q3, Q4, Q5), ergänzt um Drittanbieter-Dokumentationen (Q46–Q48, Q52) und Fachpresse (Q23, Q49).
> **Alle Zahlen hier vor Umsetzung direkt im Steamworks-Backend nachprüfen** (Begründung in 0.3).

### 1.1 Mengen und Grenzen

| Gegenstand | Wert | Quelle | Stufe |
|---|---|---|---|
| Erfolge je App | **5.000** | Q3 | A (über B übertragen) |
| Erfolge je App **vor** Prüfung durch Valve | **100** | Q3, Q49 | A/B |
| Erfolgs-Sets je App | **40**, inklusive Set des Hauptspiels | Q3 | A |
| Archivierte Erfolge | zählen **weiter** gegen die Obergrenze | Q3 | A |
| Übliche Anzahl (Marktrealität) | **Verteilung logarithmisch normal, Gipfel bei ca. 10**; ca. 75 % der Spiele ≤ 40 Erfolge; **95 % der Spiele < 100 Erfolge** | Q10 (16.806 Steam-Spiele, Stand Feb. 2021) | A (nur Kurzfassung) |
| Übliche Anzahl im Simulations-/Tycoon-Umfeld | **Median 60** (eigene Messung, 33 Spiele), Spanne 13–293 | Q1 | A |

**Hintergrund der 100er-Grenze:** Valve hat sie 2018 gegen „Fake-Games“ eingeführt, die nur zum Punktefarmen existierten; Erfolge nicht geprüfter Apps zählen nicht zur Profilsumme und erscheinen nicht in der Profil-Vitrine (Q49, Stufe B). **Folgerung:** Die harten Obergrenzen sind für uns irrelevant – 5.000 erreichen wir nie. Relevant sind allein die 100er-Grenze vor der Prüfung und die Marktrealität (95 % der Spiele unter 100).

### 1.2 Symbole (Icons)

- Jeder Erfolg hat **zwei** Symbole: „erreicht“ und „nicht erreicht“ (Q3, Stufe A).
- Das „nicht erreicht“-Symbol muss **nicht selbst gezeichnet** werden: im Erfolgs-Editor erzeugt die Schaltfläche *Generate* bzw. beim Massen-Upload die Option *Automatically generate unachieved icons* eine Graustufenfassung (Q3, Stufe A).
- **Pixelmaße: unsicher.** Die amtliche Seite war nicht abrufbar. Zwei unabhängige Drittquellen nennen **64 × 64 Pixel** (Q47 Corona-Labs-Dokumentation; Q50 Nutzerbeobachtung im Steam-Forum). Die 256 × 256 / 512 × 512 aus manchen Fundstellen gehören zum **App-Icon bzw. Verknüpfungssymbol**, nicht zu Erfolgssymbolen (Q3, Stufe A). **Spannweite der Annahme: 64 × 64 als Pflichtmaß, bis 256 × 256 möglicherweise akzeptiert.** Begründung der Unsicherheit: nur Drittquellen, teils veraltet.
- **Gestaltungshinweis aus GDC-Berichterstattung:** „eine Liste identischer Bilder kann potenzielle Spieler schnell langweilen“ – Erfolgssymbole sind auch Werbefläche auf der Steam-Seite (Q16, Stufe B).

### 1.3 Versteckte Erfolge

- Ein als *hidden* markierter Erfolg erscheint auf der Community-Seite des Nutzers **gar nicht**, bis er ihn erreicht hat (Q4, Stufe A); über die API ist das Merkmal als Schlüssel `hidden` mit Wert `0`/`1` lesbar (Q4/Q47). Übliche Verwendung: geheime oder story-bezogene Ziele (Q50, Stufe C).
- **Wichtige Einschränkung:** „Versteckt“ heißt nicht „unsichtbar“. Die **Beschreibung** ist verborgen, die **Existenz** ist über die Gesamtzahl und über Drittseiten (TrueAchievements, Exophase) sofort sichtbar und wird dort binnen Stunden veröffentlicht. Verstecken schützt gegen versehentliche Spoiler, nicht gegen Nachschlagen.

### 1.4 Fortschritts-Statistiken

- Erfolge können an **Statistiken** (ganzzahlig oder Gleitkomma) gekoppelt werden; Steam führt diese Werte je Nutzer (Q4, Stufe A).
- `IndicateAchievementProgress(achName, curProg, maxProg)` zeigt eine **Zwischenmeldung** mit dem Fortschritt. Die Dokumentation empfiehlt den Aufruf „an bedeutenden Punkten“ – also nicht bei jedem Zähler-Schritt (Q46, Stufe B; Q3, Stufe A). Er liefert `false`, wenn `RequestCurrentStats` nicht abgeschlossen ist, der Erfolg nicht existiert bzw. unveröffentlichte Änderungen hat, **oder bereits freigeschaltet ist** (Q46).
- Pflichtreihenfolge: `RequestCurrentStats` → Erfolg setzen → `StoreStats`. Ohne `StoreStats` erreicht die Freischaltung den Server nicht und die Overlay-Meldung erscheint nicht (Q52, Stufe B).
- **Nutzerbeschwerde zur Beachtung:** Fortschrittsmeldungen lassen sich clientseitig nicht einzeln abschalten, nur zusammen mit dem gesamten Overlay (Q50, Stufe C) – wer zu oft meldet, kann nicht „weggeklickt“ werden. **Genau der Fehler, den der Projektinhaber an den Vorbildern als „holprige Hinweis-Pop-ups“ markiert hat.**

### 1.5 Lokalisierung

- Der **Display Name** eines Erfolgs ist der Text in Client-Benachrichtigungen und in der Community und „kann lokalisiert werden“ (Q3, Stufe A); Gleiches gilt für die Beschreibung. **Nicht belegt:** ob über den Anzeigenamen hinaus weitere Teile der Fortschrittsmeldung (etwa Zahlenformate) lokalisierbar sind – offene Frage.
- Bei einem **anderen** Steam-System (Spielbenachrichtigungen) gilt: nicht übersetzte Zeichenketten werden auf Englisch ausgegeben (Q5, Stufe A). Ob das identisch für Erfolge gilt, ist **nicht belegt**, aber die wahrscheinliche Voreinstellung.
- **Folgerung für unser Qualitätsziel „0 gemischtsprachige Texte“ (KONZEPT.md §10):** Erfolgstexte gehören in den automatischen Test auf fehlende Lokalisierungsschlüssel – sonst entsteht genau der Mischmasch, den der Inhaber an den Vorbildern bemängelt.

### 1.6 Offline und Synchronisierung

- Steam hält einen **lokalen Zwischenspeicher** für Statistiken und Erfolge, damit die Schnittstellen offline normal nutzbar sind; nicht übertragbare Werte werden für die nächste Online-Sitzung gespeichert. Bei Änderungen auf mehreren Rechnern führt Steam Erfolge zusammen und behält den Statistiksatz mit dem **höheren Fortschritt** (Q51 zitiert Steamworks-Dokumentation, Stufe A über B). Von Spielservern setzbare Erfolge können Clients offline **nicht** setzen (Q4) – für uns irrelevant, solange Einzelspieler.
- **Widerspruch zur Praxis:** Mehrere Spielerberichte beschreiben, dass offline erreichte Erfolge in bestimmten Spielen *nicht* nachgetragen wurden (u. a. *Satisfactory*); eine Anleitung nennt Offline-Betrieb ein „Glücksspiel, ob die Erfolge richtig erfasst werden“ (Q50, Stufe C). **Bewertung:** Die Dokumentation beschreibt die Soll-Funktion; die Abweichungen sind wahrscheinlich Umsetzungsfehler der Spiele, nicht von Steam – belegt ist das nicht.
- **Folgerung (wichtig für unsere Architektur):** Die Erfolgs-Wahrheit gehört in **unseren** deterministischen Regelkern (KONZEPT.md §11), nicht in Steam; Steam ist nur Spiegel. Dann funktionieren Erfolge offline, im Replay-Test und in einer späteren Nicht-Steam-Fassung, und ein Synchronisierungsfehler kostet keinen Fortschritt.

### 1.7 Erfolge nachträglich hinzufügen, trennen, archivieren

- Nachträgliches Hinzufügen ist möglich. Das Problem war bisher: **DLC-Erfolge landeten in derselben Liste wie die des Hauptspiels** und zerstörten damit abgeschlossene 100-%-Stände. Spieler fordern seit Jahren eine Trennung wie bei PlayStation (Q22, Stufe B; Q50, Stufe C).
- **Neu und für uns zentral: Steam „Achievement Sets“.** Seit **15. Oktober 2026** in Beta. Entwickler gruppieren Erfolge in benannte Sets, jedes mit eigener Fortschrittsleiste und eigener Trophäe. Sets des Hauptspiels zählen zum Gesamtfortschritt (blau dargestellt), DLC-Sets bleiben außen vor, bis der Spieler den Inhalt besitzt (violett). Die Aufteilung muss **nicht** der Trennung Hauptspiel/DLC folgen – Entwickler entscheiden Zahl und Inhalt der Sets frei. Sets oder einzelne Erfolge lassen sich nach Ende einer Saison oder eines Ereignisses **archivieren**. **Kein SDK-Update nötig:** bestehende Erfolge, API-Namen und Freischalt-Aufrufe funktionieren unverändert weiter. (Q23, Stufe B – mehrere unabhängige Fachmedien.)
- **Widerspruch in den Quellen:** Die meisten Berichte, auch einer vom 12.11.2026, bezeichnen die Funktion als **weiterhin in Beta**; eine Quelle behauptet, sie sei aus der Beta heraus. Ein Termin für die Vollveröffentlichung ist nicht genannt. **Bewertung:** Für die Planung von „Beta, Stand November 2026“ ausgehen und vor Release erneut prüfen.

**Folgerung:** Unsere Erfolgsliste wird **von Anfang an in Sets geplant**, auch wenn wir zum Start nur ein Set veröffentlichen. Jede spätere Erweiterung (KONZEPT.md §12: Fahrzeugpakete) bekommt ihr eigenes Set. Damit bleibt ein 100-%-Stand des Hauptspiels für immer ein 100-%-Stand – der Punkt, den die Vorbilder falsch machen.

## 2. Was Spieler an Erfolgen schätzen oder hassen

### 2.1 Belegqualität vorweg

Die Beleglage ist **schwach bis mittel**. Es gibt keine große, repräsentative Spielerumfrage zu Erfolgen. Was es gibt: eine ethnografische Langzeitstudie (Q6/Q7), eine quantitative Datenstudie (Q10), mehrere GDC-Vorträge (Q8, Q9, Q16), psychologische Grundlagenforschung ohne Spielbezug (Q11, Q12) und viel Fachpresse und Forenmeinung (Stufe B/C). Ich benenne die Stufe bei jeder Aussage.

### 2.2 Was belegt geschätzt wird

| Was | Beleg | Stufe |
|---|---|---|
| **Erfolge als Wegweiser und Quest-Ersatz.** Jakobsson: Erfolge wirken weniger als Belohnung und mehr als „Quests“; sie prägen vor allem *Verhalten*, nicht Zufriedenheit. Das Erfolgssystem funktioniert „nur teilweise als Belohnungssystem“. | Q6 (Game Studies 11(1), 2011, Zweijahresstudie: Spieler, Fachpresse, Microsoft-Mitarbeiter), Q7 (DiGRA 2009), Q16 | A |
| **Orientierung: was bleibt noch offen.** Erfolge markieren, welche Ziele offen sind, welche Geheimnisse es gibt, welche Herausforderungen noch zu meistern sind. | Q20 (PC Games, Fachpresse) | B |
| **Messbarer Fortschritt statt reiner Abschlussmeldung.** Empfehlung: „Measurement achievements“ statt „Completion achievements“, weil Rückmeldung über den Fortschritt die innere Motivation stützt. | Q14 (Game Developer, auf Studien gestützt) | B |
| **Wahrgenommene Kompetenz.** Erfolge können das Kompetenzerleben heben, was einen Teil des Schadens durch übermäßige Belohnung ausgleichen kann. | Q14 | B |
| **Entdeckung und Humor.** Geheime, witzige Erfolge werden als Entdeckung erlebt (Beispiele in 4.3). | Q38, Q20 | B/C |

### 2.3 Was belegt gehasst wird

| Was | Beleg | Stufe |
|---|---|---|
| **Reiner Zähl-Grind.** „Viele Steam-Erfolge sind kaum mehr als zähe Grind-Orgien“; typisch: 500 Online-Partien in einem Spiel ohne Spielerbasis. | Q20 (PC Gamer) | B |
| **Langeweile ≠ Schwierigkeit.** Forenaussage, die die Trennung sauber macht: „Hart und langweilig sind aber nicht dasselbe.“ | Q50 | C |
| **Verpassbare Erfolge** („missable“) – Kategorie, die „immer schlimmer wird“, weil ein verpasster Punkt einen kompletten Neudurchlauf erzwingt. | Q21 | C |
| **Online-Zwang.** Online-Erfolge „tauchen überall auf, wo sie gar nicht nötig wären“; nach Serverabschaltung sind sie endgültig unerreichbar. | Q21, Q50 | C |
| **Abhängigkeit von Fremden.** Erfolg hängt nicht nur am eigenen Können, sondern auch an anderen Spielern – führt zu Verabredungsgruppen und „Boosting“. | Q21 | C |
| **Fehler, die Erfolge blockieren.** „Nichts ist frustrierender, als die Bedingungen zu erfüllen und den Erfolg trotzdem gesperrt zu sehen.“ Microsoft hat deshalb in einem Einzelfall erstmals einen durch Fehler unerreichbaren Erfolg **gelöscht** und seine Punkte umverteilt. *Stardew Valley* hatte umgekehrt einen Fehler, bei dem „Master Angler“ **zu früh** auslöste. | Q24 (TechRadar/GamesRadar), Q27 (Stardew-Wiki), Q50 | B |
| **DLC-Erfolge in der Hauptliste**, die einen fertigen 100-%-Stand entwerten. | Q22 | B |
| **Erfolge, die gegen das Spiel arbeiten.** Jakobsson nennt den *Turok*-Erfolg für das Töten eines Teamkameraden als Beispiel dafür, dass Erfolge dem Spiel in die Quere kommen. | Q6/Q16 | A/B |

### 2.4 Die Forschungslage zu extrinsischer Belohnung – fair dargestellt

**Der Kern-Einwand.** Chris Hecker, GDC 2010 („Achievements Considered Harmful?“): Starke extrinsische Belohnung kann die innere Motivation untergraben. Sein Schreckensszenario beginnt damit, ein an sich interessantes Spiel zu bauen, und endet damit, die innere Motivation zum Spielen zu zerstören. Er hielt innere Motivation für „überlegen“ und forderte mehr Forschung (Q8, Stufe A/B). Der psychologische Unterbau ist der Überrechtfertigungs-Effekt (*overjustification*): eine erwartete äußere Belohnung senkt die innere Motivation für eine Tätigkeit; klassische Referenz Lepper, Greene, Nisbett 1973 (Q11, Stufe A).

**Die Einschränkungen – und sie sind groß.**

1. Eine Metaanalyse von 2001: Belohnungen können die innere Motivation bei Aufgaben **erhöhen**, die zu Beginn kaum innerlich interessant sind (Q12, Stufe B).
2. Entscheidend ist, ob die Belohnung **kontrollierend** oder **informierend** wirkt: Spiegelt sie Kompetenz, steigt mit ihrer Höhe die innere Motivation; spiegelt sie keine Kompetenz, sinkt sie (Q12, Stufe B).
3. **Für Spiele ist der Effekt nicht belegt** – im Kontext von Spielen und Gamification „nicht ausreichend untersucht“ (Q13, Stufe C). Die einzige Arbeit mit Spielbezug, die einen Nachteil behauptet, ist eine **unbegutachtete Studentenarbeit** (Q17, Stufe C) – als Beleg zu schwach.
4. **Gegenzahl aus der Branche, die ich nicht verwende:** EEDAR berichtete, Spiele mit online-bezogenen Erfolgen hätten **50 % mehr Verkäufe** (Q43, Stufe B) – Korrelation ohne Kausalnachweis, große Studios mit Online-Infrastruktur verkaufen ohnehin mehr.

**Mein Fazit für dieses Projekt (Vorschlag, Claude).** Die saubere Lesart der Forschung ist nicht „Erfolge sind schädlich“, sondern:

> Belohnungen schaden, wenn sie **steuernd** sind und an Tätigkeiten hängen, die ohne sie schon Spaß machen. Sie helfen, wenn sie **Kompetenz zurückmelden** und Ziele sichtbar machen, die der Spieler sonst nicht gefunden hätte.

Daraus folgt die Leitregel für unser Spiel: **Erfolge sind Landkarte und Spiegel, nie Bezahlung.** Kein Erfolg darf Spielstärke geben (sonst wird er steuernd), und kein Erfolg darf eine Tätigkeit belohnen, die ohne ihn niemand täte (sonst ist er Grind).

## 3. Taxonomie guter Erfolge und Verteilungsempfehlung

### 3.1 Zehn Arten (Vorschlag, Claude – Begriffe aus Q6, Q14, Q16, Q20 zusammengeführt)

| Art | Zweck | Gefahr | Beispielmuster |
|---|---|---|---|
| **1 Einstieg** | Erste Rückmeldung „ich habe verstanden, wie das geht“ | Belanglos, wenn es nur „Spiel gestartet“ ist | Erstes Auto gekauft, erster Kunde bedient |
| **2 Meilenstein** | Abschnitt der Hauptschleife markieren | Zu weit auseinander → gefühlte Leere | Erster Monat abgerechnet, zweiter Standort eröffnet |
| **3 Serie mit Stufen** | Sichtbare Steigerung | **Hauptquelle für Grind** (Beweis in 4.3) | Stufen, die jeweils eine neue Entscheidung freischalten |
| **4 Meisterschaft** | Können belohnen, nicht Zeit | Zu streng → nur 1 % erreichen | Zehn Wagen ohne Reklamation verkauft |
| **5 Entdeckung** | Neugier belohnen | Unfindbar ohne Nachschlagen | Versteckten Mangel ohne Gutachten erkannt |
| **6 Humor** | Charakter, Erzählstoff | Albern ohne Bezug | Mit dem teuersten Wagen an der Zapfsäule liegengeblieben |
| **7 Herausforderung** | Spitze für Könner | Darf nie Pflicht sein | Gewinnziel mit halbem Startkapital |
| **8 Sammlung** | Breite erkunden | Vollständigkeitszwang | Von jedem Fahrzeugtyp einen verkauft |
| **9 Story** | Hauptquest verankern | Spoiler → versteckt setzen | Kapitelabschlüsse |
| **10 Meta** | Alles zusammenbinden | Nur sinnvoll, wenn der Weg Spaß macht | Alle Sets eines Bereichs |

### 3.2 Verteilung – gemessener Ist-Zustand im Genre

Eigene Messung, 33 Spiele, 2.419 Erfolge, Stand 2026-11-27 (Q1, Stufe A):

| Kennzahl | Median über 33 Spiele |
|---|---|
| Erfolge je Spiel | **60** (Spanne 13–293) |
| **Medianquote** eines Erfolgs | **15,5 %** |
| Mittlere Quote | 23,1 % |
| Höchste Quote im Spiel | **82,3 %** → ca. **18 % der Besitzer holen nicht einmal den leichtesten Erfolg** |
| Anteil Erfolge unter 5 % | **22,9 %** |
| Anteil Erfolge unter 2 % | 8,8 % |
| Anteil Erfolge ab 25 % | 35,2 % |
| Anteil Erfolge ab 50 % | 9,1 % |

Die Zahl „18 % holen nicht einmal den leichtesten Erfolg“ ist für die Planung wichtig: Ein knappes Fünftel der Käufer spielt praktisch nicht. Der erste Erfolg muss daher **sehr früh** kommen, sonst messen wir unseren eigenen Einstieg nie. Zum Vergleich der Abbruchquoten in anderen Genres: eine Auswertung von 19 Spielen nennt einen Median von ca. 36 % der Besitzer, die ein Spiel beenden (Spanne 17 % bis 74 %, kleine und nicht zufällige Stichprobe – Q45, Stufe C); Plattformdaten nannten unter 30 % für GTA IV und ca. 45 % für Fable-II-Erfolge (Q44, Stufe B/C).

### 3.3 Empfohlene Soll-Verteilung für unser Spiel *(Vorschlag, Claude – Platzhalter)*

| Quotenband | Genre-Median (gemessen) | **Unser Ziel** | Begründung |
|---|---|---|---|
| ≥ 50 % | 9 % | **20–25 %** | Einstieg und frühe Meilensteine müssen die Mehrheit erreichen |
| 25–50 % | 26 % | **25–30 %** | Kern der Hauptschleife |
| 10–25 % | 24 % | **20–25 %** | Mittlere Meisterschaft, Sammlungen |
| 5–10 % | 13 % | **10–15 %** | Fortgeschrittene Meisterschaft |
| 2–5 % | 15 % | **5–8 %** | Echte Herausforderungen |
| < 2 % | 9 % | **≤ 5 %** | Spitze – aber kein Grind-Keller |

**Zeitziele (Schätzung, nicht gemessen – siehe 0.3).**

| Ziel | Vorschlag | Begründung / Anker |
|---|---|---|
| Erster Erfolg | **≤ 3 Minuten** | Muss innerhalb des geführten Einstiegs liegen (KONZEPT.md §9: erstes Auto kaufen); 18 % der Besitzer spielen kaum länger |
| Fünfter Erfolg | **≤ 25 Minuten** | Soll die ersten 15 Minuten des Einstiegs abdecken und einen Schritt darüber hinausreichen |
| 100 % (alle Sets des Hauptspiels) | **80–120 Stunden** | Spannweite, weil nicht messbar. Anker: Projektinhaber hat in *Car For Sale Simulator* 41/57 Erfolge (72 %) in **62,8 h**; TrueAchievements schätzt *Supermarket Simulator* auf 60–80 h bei nur 12–15 Erfolgen (Q18, Stufe C). Untergrenze 80 h, damit 100 % kein Wochenendziel ist; Obergrenze 120 h, damit es erreichbar bleibt, ohne Grind |

**Prüfregel:** Jede dieser Zahlen ist nach dem ersten Spieltest mit echten Spielern zu korrigieren. Vorher sind sie Platzhalter.

## 4. Erfolge in Tycoon-, Simulations-, Shop- und Management-Spielen

### 4.1 Eigene Messung: 33 Spiele im Vergleich

Alle Werte selbst am 2026-11-27 über die Steam-Schnittstellen erhoben (Q1, Q2, Stufe A). „<5 %“ = Anzahl Erfolge mit Quote unter 5 Prozent.

| Spiel | Erfolge | Median | Mittel | Max | Min | <5 % | ≥50 % |
|---|---|---|---|---|---|---|---|
| Gas Station Simulator | 101 | 54,6 | 48,8 | 93,9 | 0,8 | 15 | 53 |
| Schedule I | 13 | 51,8 | 44,6 | 95,8 | 5,7 | 0 | 7 |
| Internet Cafe Simulator | 15 | 48,7 | 43,7 | 70,0 | 16,9 | 0 | 7 |
| **Car For Sale Simulator** | **57** | **41,1** | **38,5** | **88,4** | **0,9** | **7** | **18** |
| Internet Cafe Simulator 2 | 23 | 34,9 | 34,6 | 85,1 | 4,9 | 1 | 5 |
| DAVE THE DIVER | 56 | 34,0 | 38,7 | 87,3 | 3,7 | 2 | 16 |
| PowerWash Simulator | 100 | 31,8 | 33,5 | 82,3 | 3,8 | 2 | 30 |
| Game Dev Tycoon | 35 | 27,7 | 34,6 | 97,9 | 1,6 | 8 | 10 |
| TCG Card Shop Simulator | 50 | 23,6 | 34,3 | 92,7 | 0,2 | 9 | 15 |
| Potion Craft | 29 | 21,6 | 26,9 | 74,7 | 6,4 | 0 | 4 |
| Car Mechanic Simulator 2021 | 46 | 20,9 | 23,1 | 74,3 | 1,9 | 8 | 5 |
| Satisfactory | 44 | 20,8 | 25,9 | 57,2 | 2,4 | 4 | 4 |
| Transport Fever 2 | 61 | 20,3 | 24,0 | 64,0 | 1,0 | 12 | 9 |
| House Flipper 2 | 60 | 19,2 | 26,7 | 87,8 | 1,4 | 9 | 11 |
| Project Hospital | 61 | 18,7 | 26,4 | 88,0 | 0,9 | 14 | 10 |
| Stardew Valley | 49 | 16,4 | 21,2 | 62,6 | 1,3 | 12 | 3 |
| Planet Zoo | 38 | 15,5 | 24,5 | 98,3 | 0,4 | 10 | 7 |
| Factorio | 88 | 15,0 | 20,0 | 64,4 | 1,1 | 9 | 5 |
| Supermarket Simulator | 15 | 14,0 | 23,9 | 91,5 | 3,1 | 4 | 2 |
| Euro Truck Simulator 2 | 114 | 10,8 | 17,9 | 83,1 | 0,2 | 16 | 8 |
| Graveyard Keeper | 125 | 10,4 | 16,7 | 93,2 | 2,1 | 16 | 9 |
| Car Mechanic Simulator 2018 | 60 | 7,7 | 14,5 | 51,5 | 0,9 | 22 | 1 |
| Surviving Mars | 80 | 6,6 | 9,3 | 46,9 | 0,7 | 37 | 0 |
| Moonlighter | 67 | 5,9 | 11,7 | 50,4 | 1,2 | 33 | 2 |
| Sea of Thieves (2026) | 293 | 4,0 | 11,7 | 93,9 | 0,0 | 156 | 15 |
| Big Ambitions | 126 | 3,6 | 11,3 | 76,3 | 0,1 | 69 | 4 |
| My Summer Car | 77 | 3,4 | 10,5 | 73,8 | 0,3 | 45 | 3 |
| Motor Town | 25 | 3,0 | 10,8 | 60,5 | 0,1 | 14 | 1 |
| Supermarket Together | 55 | 2,5 | 6,2 | 42,1 | 0,0 | 42 | 0 |
| Two Point Hospital | 61 | 2,0 | 8,1 | 94,2 | 0,3 | 42 | 2 |
| House Flipper | 96 | 2,0 | 5,4 | 90,0 | 0,3 | 75 | 1 |
| Cities: Skylines | 135 | 1,6 | 6,6 | 74,2 | 0,0 | 105 | 5 |
| Software Inc. | 15 | 0,4 | 1,2 | **7,8** | 0,1 | 14 | 0 |

**Sofort ablesbare Lehren.**

- **Mehr Erfolge heißt nicht mehr Fortschrittsgefühl.** *Software Inc.* hat 15 Erfolge, und der **häufigste** wird nur von 7,8 % erreicht – es gibt dort praktisch keinen Einstiegserfolg. *Schedule I* hat 13 Erfolge mit Median 51,8 %. Gleiche Anzahl, entgegengesetzte Wirkung. **Die Anzahl ist nicht das Problem, die Platzierung der leichten Erfolge ist es.**
- **Zwei Vorbilder zeigen, wie man es nicht macht:** *Two Point Hospital* (48 % aller Erfolge unter 2 %) und *Cities: Skylines* (55 % unter 2 %). Bei *Two Point Hospital* passt dazu die Nutzerkritik, die Erfolge hingen fast alle an Sternen auf Ebenen, man müsse „jede einzelne Ebene zu Ende drücken“; der Rezensent gab den Erfolgen 1 von 5 Sternen (Q40, Stufe C). PCWorld leitete aus der Erfolgsliste ab, dass „mindestens fünfzehn Krankenhäuser“ nötig sind, und nannte das Tempo hektisch (Q39, Stufe B). Die allgemeine Kritik am Spiel lautete „repetitiv“ (Q41, Stufe B).
- ***Sea of Thieves* ist die Warnung schlechthin:** 293 Erfolge, Median 4,0 %, **156 Erfolge unter 5 %**. Rare hat die „absurd zeitaufwendigen“ Erfolge später entschärfen müssen (Q50, Stufe C). Eine große Liste erzeugt nicht Bindung, sondern Resignation.

### 4.2 Die beste Einzelbeobachtung: drei Nachfolger, die es korrigiert haben

Dies ist der stärkste Befund dieser Recherche, weil er dieselben Entwickler mit demselben Spielkonzept vergleicht (Q1, Stufe A):

| Spiel | Erfolge | Median | Mittel | Erfolge unter 5 % |
|---|---|---|---|---|
| House Flipper | 96 | 2,0 % | 5,4 % | **75 (78 %)** |
| **House Flipper 2** | **60** | **19,2 %** | **26,7 %** | **9 (15 %)** |
| Car Mechanic Simulator 2018 | 60 | 7,7 % | 14,5 % | 22 (37 %) |
| **Car Mechanic Simulator 2021** | **46** | **20,9 %** | **23,1 %** | **8 (17 %)** |
| Internet Cafe Simulator | 15 | 48,7 % | 43,7 % | 0 (0 %) |
| Internet Cafe Simulator 2 | 23 | 34,9 % | 34,6 % | 1 (4 %) |

**Muster:** Beide großen Nachfolger haben die Erfolgsanzahl **gesenkt** (96→60, 60→46) und die Medianquote **vervielfacht** (×9,6 bzw. ×2,7); der Anteil der Keller-Erfolge fiel von 78 % auf 15 % bzw. von 37 % auf 17 %.

**Was das belegt und was nicht.** Belegt ist das *Ergebnis*. Dass es eine bewusste Designentscheidung war, ist **nicht belegt** – keine Entwickleraussage gefunden. Teilweise erklärbar ist es auch durch Alter: ein älteres Spiel sammelt mehr DLC-Erfolge an und hat eine längere Besitzerhistorie mit vielen Nicht-Spielern. **Die Richtung ist in drei von drei Fällen dieselbe, die Ursache bleibt offen.**

### 4.3 Der Grind-Beweis: Zählserien in *Car For Sale Simulator*

Vollständige eigene Messung aller 57 Erfolge des wichtigsten Vorbilds (Q1, Stufe A). **51 von 57 Erfolgen (89 %) sind reine Zählserien** nach dem Muster 1 / 10 / 50 / 100.

| Serie | Stufen und Quoten | Abfall je Stufe | Gesamtabfall |
|---|---|---|---|
| `washcar` (Autowäsche) | 1: 55,9 % → 10: 14,6 % → 50: 2,0 % → 100: 1,0 % | /3,8 → /7,3 → /2,0 | **56×** |
| `auction` (Auktion) | 1: 20,8 % → 10: 1,6 % | /13,0 | 13× |
| `gascar` (tanken) | 1: 40,8 % → 10: 8,7 % → 50: 4,6 % → 100: 4,3 % | /4,7 → /1,9 → /1,1 | 9× |
| `stole` (stehlen) | 1: 6,8 % → 10: 0,9 % | /7,6 | 8× |
| `paintcar` (lackieren) | 1: 69,9 % → 10: 42,0 % → 50: 17,8 % → 100: 8,7 % | /1,7 → /2,4 → /2,0 | 8× |
| `repaircar` (reparieren) | 1: 80,0 % → 10: 56,8 % → 50: 28,5 % → 100: 12,9 % | /1,4 → /2,0 → /2,2 | 6× |
| `sellmetal` (verschrotten) | 10: 18,0 % → 100: 4,3 % | /4,2 | 4× |
| `sellcar` (verkaufen) | 1: 82,4 % → 10: 61,5 % → 50: 44,0 % → 100: 28,6 % | /1,3 → /1,4 → /1,5 | 3× |
| `buycar` (kaufen) | 1: 87,9 % → 10: 63,8 % → 50: 45,1 % → 100: 30,5 % | /1,4 → /1,4 → /1,5 | 3× |
| `tuningcar` | 1: 67,5 % → 10: 58,9 % → 50: 41,1 % → 100: 30,4 % | /1,1 → /1,4 → /1,4 | 2× |
| `decoration` | 1: 59,4 % → 10: 46,5 % → 100: 35,1 % | /1,3 → /1,3 | 2× |
| `bargain` (verhandeln) | 1: 75,8 % → 10: 71,1 % → 50: 57,9 % → 100: 49,9 % | /1,1 → /1,2 → /1,2 | **2×** |

**Die Lehre liegt im Vergleich der Serien, nicht in einer Einzelzahl.**

- `bargain` (verhandeln) fällt über vier Stufen nur um Faktor 2. `washcar` (waschen) fällt um Faktor **56**.
- Beides sind Zählserien mit identischen Schwellen. Der Unterschied ist **die Tätigkeit**: Verhandeln ist der Kern des Spiels und passiert bei jedem Geschäft von selbst. Autowaschen ist eine Nebentätigkeit, die niemand hundertmal freiwillig macht.
- **Regel daraus (Vorschlag, Claude):** Eine Zählserie ist nur zulässig, wenn die gezählte Handlung **ohnehin** im Kern der Schleife liegt. Für Nebentätigkeiten gibt es keine Serie, sondern höchstens **einen** Erfolg.

**Zweiter, unbequemer Befund.** Der **häufigste Erfolg des ganzen Spiels ist `fraud` mit 88,4 %** – häufiger als „erstes Auto gekauft“ (87,9 %) und deutlich häufiger als „erstes Auto verkauft“ (82,4 %). Fast jeder Spieler betrügt, und zwar **bevor** er sein erstes Auto verkauft hat. Dazu passt: `busted` (erwischt) nur 10,5 %.

Das heißt: Im Vorbild ist Betrug der **Standardweg mit geringem Risiko**, und das Spiel belohnt ihn mit dem sichtbarsten Erfolg. Für unser Konzept (KONZEPT.md §6.5: „Grauzone erlaubt, aber mit Risiko“) ist das die **wichtigste Einzellehre dieser Recherche**: Wenn die unehrliche Linie einen früheren, leichteren Erfolg gibt als die ehrliche, entscheiden die Erfolge die Spielweise – nicht der Spieler.

### 4.4 Warum manche Listen so tief liegen – DLC als Teilerklärung

Eigene Messung der DLC-Struktur (Q2, Stufe A):

| Spiel | Erfolge | DLC gesamt | davon kostenlos | davon kostenpflichtig | Median |
|---|---|---|---|---|---|
| PowerWash Simulator | 100 | 15 | **8** | 7 | **31,8 %** |
| Gas Station Simulator | 101 | 7 | – (nicht geprüft) | – | **54,6 %** |
| Two Point Hospital | 61 | 13 | 2 | **11** | **2,0 %** |
| House Flipper | 96 | 10 | 2 | **8** | **2,0 %** |
| Car For Sale Simulator | 57 | 5 | – (nicht geprüft) | – | 41,1 % |

**Hypothese (gut gestützt, nicht bewiesen):** Erfolge, die an **kostenpflichtige** DLC gebunden sind und in der Hauptliste stehen, drücken die Quoten der ganzen Liste, weil die meisten Besitzer das DLC nicht haben. *PowerWash Simulator* hat mit 15 DLC die meisten von allen, davon aber **8 kostenlose** – und behält trotz 100 Erfolgen einen Median von 31,8 %. *Two Point Hospital* und *House Flipper* haben überwiegend kostenpflichtige DLC und liegen bei 2,0 %. **Gegenbeobachtung, die ich nicht wegerklären kann:** *Cities: Skylines* liegt mit 1,6 % noch tiefer, hat dort aber zusätzlich eine sehr lange Besitzerhistorie mit vielen Nicht-Spielern. Da die Zuordnung Erfolg → DLC nicht abfragbar ist (0.3), bleibt es eine Hypothese – sie genügt aber für unsere Entscheidung: **Erweiterungen bekommen eigene Sets (1.7), fertig.**

### 4.5 Zwölf Spiele – gute und schlechte Beispiele mit Lehre

| Nr | Spiel | Gutes Beispiel | Schlechtes Beispiel | Lehre für uns |
|---|---|---|---|---|
| 1 | **Car For Sale Simulator** (Hauptvorbild) | Verhandeln als Serie funktioniert (Abfall nur 2×), weil es Kerntätigkeit ist | 89 % Zählserien; `washcar_100` bei 1,0 %; `fraud` ist der häufigste Erfolg überhaupt | Serien nur auf Kerntätigkeiten; ehrliche Linie muss den früheren Erfolg bieten |
| 2 | **Two Point Hospital** | Humor im ganzen Spiel | 48 % der Erfolge unter 2 %; Erfolge hängen fast alle an Sternen auf Ebenen (Q40) | Erfolge nicht an eine lineare Kampagnenkette hängen |
| 3 | **Planet Zoo** | Breite Spreizung: höchster Erfolg 98,3 %, also fast jeder bekommt den Einstieg | 21 % unter 2 %; „25 Franchise-Zoos“ bei ca. 1,9 %, „Zoo auf jedem Kontinent“ ca. 2,4 % (Q36) | Einstieg sehr leicht, aber die Spitze nicht ins Unerreichbare schrauben |
| 4 | **Game Dev Tycoon** | Vorbildliche Entdeckungs- und Humorerfolge: *Admirer* (Entwickleranekdote), *Turn it up to 11* (11/10-Wertung), *Detective* (ein Osterei finden), *Inception* (das Spiel im Spiel entwickeln) (Q38) | „Pirate Mode“ war absichtlich fast unschaffbar – weniger Spieler als bei den Geheimerfolgen (Q38) | Entdeckung und Humor sind billig zu bauen und wirken stark; absichtlich unschaffbare Erfolge nicht |
| 5 | **Supermarket Simulator** | Nur 15 Erfolge, keiner unter 2 % | Zwei Erfolge brauchen fast die gesamte Zeit (Stufe 88, „Biggest in Town“); Walkthrough nennt das Spiel „very grindy“, 60–80 h (Q18); Rezension nennt den Anfang „brutally grindy“ (Q19) | Kurze Liste schützt nicht vor Grind, wenn zwei Erfolge die Zeit fressen |
| 6 | **Car Mechanic Simulator 2018 → 2021** | Nachfolger: 60→46 Erfolge, Median 7,7 %→20,9 % | Vorgänger: 22 von 60 Erfolgen unter 5 % | Weniger, erreichbarere Erfolge sind ein Fortschritt, kein Verlust |
| 7 | **Stardew Valley** | Erfolge decken verschiedene Lebensbereiche ab, inkl. Beziehung („Full House“) | „Master Angler“ verlangt *jeden* Fisch; Perfektions-Anzeige verändert das Spiel ins Gegenteil des Entspannten (Q28); PC Gamer: „den optimalen Weg zu suchen ist das Gegenteil von Stardew Valley“ (Q29); ein Fehler löste „Master Angler“ zu früh aus (Q27) | Vollständigkeits-Sammlungen („jeder X“) nur dort, wo Sammeln selbst der Spaß ist – und gründlich testen |
| 8 | **Recettear** (Laden-Simulation, Vorläufer des Genres) | – | **Keine Steam-Erfolge** (Schnittstelle liefert 403, Erfolgsanzahl leer; Q1/Q2) | Das Genre-Urgestein kommt ohne Erfolge aus: Erfolge sind Verstärker, nicht Fundament |
| 9 | **House Flipper → House Flipper 2** | Nachfolger: 96→60 Erfolge, Median 2,0 %→19,2 %, Keller-Erfolge 78 %→15 % | Vorgänger: der schlechteste gemessene Fall neben Cities: Skylines | Deutlichster Beleg, dass Kürzen und Erreichbarmachen zusammengehören |
| 10 | **PowerWash Simulator** | **Das beste Gesamtbild der Messung bei großer Liste:** 100 Erfolge, Median 31,8 %, nur 2 unter 5 %, 30 über 50 %. Dazu 8 kostenlose DLC, Erfolge auch an Kosmetik gekoppelt („irgendeine Kosmetik kaufen und anlegen“) | Sequel-Guide zählt nur noch 40 Erfolge – Begründung unbekannt | **Viele Erfolge sind möglich, wenn fast alle erreichbar sind und Erweiterungen kostenlos bleiben.** Deckt sich mit KONZEPT.md §12 (kostenlose große Updates) |
| 11 | **Gas Station Simulator** | Höchster Median der Messung (54,6 %), 53 von 101 Erfolgen über 50 % | 10 Erfolge unter 2 % trotzdem vorhanden | Eine sehr „freundliche“ Verteilung ist machbar, ohne die Spitze aufzugeben |
| 12 | **Cities: Skylines** und **Sea of Thieves** | – | *Cities*: 135 Erfolge, Median 1,6 %, **105 unter 5 %**, 74 unter 2 %, dazu Genrekritik „alles ist langatmig“, „unnötig überkompliziert“ (Q55). *Sea of Thieves*: 293 Erfolge, 156 unter 5 %; Rare musste „absurd zeitaufwendige“ Erfolge entschärfen (Q50) | Der Negativ-Maßstab. Eine Liste, die zu 78 % im Keller liegt, erzeugt keine Bindung; ab ca. 150 Erfolgen kippt sie ins Unübersichtliche |
| 14 | **Big Ambitions** (direkter Nachbar: Wirtschaftssimulation) | 126 Erfolge als Breitenangebot | Median 3,6 %, **69 unter 5 %**, 47 unter 2 % | Wirtschaftssimulationen verfallen besonders leicht in Zahlen-Grind |
| 15 | **Software Inc.** | – | 15 Erfolge, **höchste Quote nur 7,8 %** – es gibt keinen Einstiegserfolg | Ohne leichten Einstiegserfolg ist die Liste wirkungslos, egal wie kurz sie ist |
| 16 | **Project Hospital** | Mittelweg: 61 Erfolge, Median 18,7 %, höchster 88,0 % | 7 Erfolge unter 2 % | Guter Richtwert für ein Management-Spiel mit Tiefe |

### 4.6 Was die Spitzenreiter gemeinsam haben

Die vier Spiele mit dem höchsten Median (*Gas Station Simulator* 54,6, *Schedule I* 51,8, *Internet Cafe Simulator* 48,7, *Car For Sale Simulator* 41,1) sind alle **Betriebs-Simulationen mit kurzer Kernschleife** – also direkt unser Genre. Die mit dem niedrigsten Median (*Software Inc.* 0,4, *Cities: Skylines* 1,6, *House Flipper* 2,0, *Two Point Hospital* 2,0) sind entweder **Aufbauspiele mit langen Zielen** oder **DLC-schwer**. **Folgerung:** In unserem Genre ist eine **freundliche Verteilung die Norm, nicht die Ausnahme**. Wir müssen nichts erfinden, um besser zu sein als *Two Point Hospital* oder *Cities: Skylines* – wir müssen nur nicht schlechter werden als *Car For Sale Simulator*, und das heißt: dessen Zählserien ersetzen.

## 5. Erfolge für Privatleben, Beziehungen und Story

Der Projektinhaber hat Erfolge „auch zum Privatleben der Spielfigur“ ausdrücklich gewünscht. Beleglage dazu: **dünn.** Es gibt kein gefundenes Fachmaterial zur Gestaltung von Privatleben-Erfolgen. Was es gibt, sind zwei brauchbare Vorbilder aus Spielen.

### 5.1 *Die Sims 4*: Bestrebungen und Meilensteine – zwei getrennte Systeme

Das ist das durchdachteste gefundene Vorbild, und zwar weil es **zwei verschiedene Dinge trennt** (Q30 Hersteller, Stufe A; Q31/Q32 Fan-Dokumentation, Stufe C):

| System | Was es ist | Wie es wirkt |
|---|---|---|
| **Bestrebungen** (Aspirations) | Lebensziele, in Aufgaben zerlegt, die Stufen („Milestones“) freischalten. Meist **vier Stufen**. Abschluss gibt eine Belohnungs-Eigenschaft | Gewählte, aktive Ziele – der Spieler entscheidet sich dafür |
| **Meilensteine** (aus *Growing Together*) | **Ereignisbasierte Erinnerungen**, nicht Ziele: „man muss nichts Bestimmtes tun, sie entstehen im Lebenslauf“. Können **negativ** sein (Feuer, Scheidung) | Erzählte Biografie – entsteht von selbst, auch aus Misserfolg |

Beispiel für eine Beziehungs-Bestrebung („Love: Soulmate“): erste Stufe verlangt 10 erfolgreiche Küsse und 2 Verabredungen, spätere Stufen eine Charisma-Stufe und gleichzeitig starke romantische Beziehungen zu mehreren Sims. **Zur Anzahl widersprechen sich die Quellen:** 77 Bestrebungen insgesamt vs. 25 im Grundspiel über 9 von 15 Kategorien (Q31, Stufe C). Beide können stimmen (Grundspiel vs. alle Erweiterungen); für uns ist nur die **Struktur** relevant.

**Die wichtige Beobachtung:** Beziehungs-Bestrebungen bei den Sims sind **Zählaufgaben mit Beziehungs-Anstrich** („10 Küsse“). Genau das wollen wir nicht – siehe den `washcar`-Beweis in 4.3. Übernehmen sollten wir die **Trennung** zwischen gewählten Zielen und erzählten Erinnerungen, nicht die Zählmechanik.

### 5.2 *Stardew Valley*: Privatleben als Erfolg

*Stardew Valley* hat Beziehungserfolge („Full House“). **Widerspruch in den Quellen:** Steam beschreibt ihn als „heiraten und zwei Kinder haben“, das Wiki als „den Ehepartner küssen“ (Q27, Stufe B). **Ungelöst** – vor einer Übernahme in der aktuellen Fassung nachsehen. Dass es überhaupt widersprüchlich dokumentiert ist, ist selbst eine Lehre: **Erfolgstexte müssen genau beschreiben, was sie verlangen.** Kritik, die uns betrifft: Die Perfektions-Anzeige verändert das Spiel „ins Gegenteil des Entspannten“, und das Ende kann sich „hohl“ anfühlen, wenn die Gegenstände einmal zusammengesucht sind (Q28, Stufe C); PC Gamer: „Stardew Valley muss entdeckt werden, nicht abgeschlossen“ (Q29, Stufe B).

### 5.3 Vorschlag für unser Spiel: drei getrennte Ebenen *(Vorschlag, Claude)*

Übernommen wird die Sims-Trennung, ergänzt um unsere eigene Historien-Idee aus KONZEPT.md §6.1:

| Ebene | Vorbild | Umsetzung bei uns | Steam-Erfolg? |
|---|---|---|---|
| **1 Lebensziele** (gewählt) | Sims-Bestrebungen | Spieler wählt am Anfang ein Lebensziel: *Familienbetrieb*, *Der ehrliche Händler*, *Der Kenner*, *Freiheit mit 40*. Je 3–4 Stufen | ja, als Set |
| **2 Lebenserinnerungen** (entstehen) | Sims-Meilensteine | Ereignisbasierte Einträge in der **Lebenshistorie der Spielfigur** – dieselbe verkettete, nachprüfbare Struktur wie die Fahrzeughistorie. Auch negativ: erster Kredit, erste Reklamation, erste Kündigung eines Mitarbeiters, erste Beinahe-Insolvenz | **nein** – nur im Spiel. Kein Steam-Erfolg für Misserfolg |
| **3 Erfolge** | Steam | Nur die Teilmenge aus 1 und 2, die eine echte Leistung ist | ja |

**Konkrete Privatleben-Erfolge (Platzhalter, je 1 Satz):**
- *Erster Feierabend* – einen Tag ohne Überstunden abschließen (Einstieg, Ziel ≥ 60 %)
- *Zuhause* – die erste eigene Wohnung beziehen (Meilenstein, ≥ 40 %)
- *Nicht auf Kosten der Familie* – vier Wochen in Folge jeden Sonntag freihalten und dabei im Plus bleiben (Meisterschaft, Ziel 8–15 %)
- *Der ehrliche Händler* – 25 Wagen mit vollständig offengelegter Historie verkaufen, ohne eine einzige Reklamation (Meisterschaft, Ziel 5–10 %)
- *Hochzeitsauto* – den Sonderauftrag aus KONZEPT.md §6.8 erfüllen (Story)
- *Dein Vater hätte das gemocht* – den Wagentyp wiederverkaufen, mit dem das Spiel begann (Entdeckung/Humor, versteckt)

**Harte Grenze (Vorschlag, Claude):** Kein Erfolg für etwas, das die Spielfigur **erleidet**. Beziehungs- und Krisenereignisse gehören in die Lebenshistorie (Ebene 2), nicht in die Steam-Liste. Begründung: Ein Steam-Erfolg ist öffentlich und dauerhaft; ihn für „erste Scheidung“ zu vergeben macht aus einem erzählten Moment eine Aufgabenliste. Die Sims lösen das genau so – Meilensteine sind keine Ziele.

## 6. Erfolge als Motor für langfristige Bindung – ohne Grind, ohne Glücksspiel

Dies ist der vom Inhaber ausdrücklich gewünschte „Suchtfaktor über Erfolge, Fortschritt und Meisterschaft“.

### 6.1 Was die Quellen zu Langzeitbindung sagen

| Aussage | Quelle | Stufe |
|---|---|---|
| Häufige, erreichbare **Kurzziele** wirken besser als ein einzelnes fernes Ziel; sie sollen aufeinander aufbauen und in ein Langzeitziel münden | Q54 (Game Developer) | B |
| **Meisterschaft über die Mechanik** kann stärker motivieren als ausdrückliche Fortschrittssysteme | Q54 | B |
| In vielen Spielen erreicht das **Wissen** des Spielers die Meisterschaft, **bevor** der Spielfortschritt es tut – zu langsames wie zu schnelles Tempo vertreibt Spieler | Q54 | B |
| **Falle:** Aufwertungen, die nur Zahlen erhöhen, erzwingen Gegner-Inflation und erzeugen Grind. Gegenmittel: **waagerechter Fortschritt**, der das Werkzeug des Spielers erweitert, und Schranken nach Können statt nach Zeit | Q54 | B |
| Spieler bevorzugen Spiele, die **mittlere** Ausdauer verlangen – weder sehr hohe noch sehr niedrige; der Anteil der Spieler, die weiter Erfolge freischalten, fällt mit steigender Erfolgszahl **exponentiell** | Q10 (16.806 Spiele) | A (nur Kurzfassung/Zweitzusammenfassung) |
| Jakobsson: Erfolge wirken als **spielübergreifendes Metagame**, nicht als Einzelbelohnung | Q6 | A |

**Widerspruch benennen:** Q54 empfiehlt gestaffelte Kurzziele, Q8 (Hecker) warnt vor genau dieser Belohnungsstaffelung. **Auflösung über Q12/Q14:** Der Unterschied liegt darin, ob die Staffel **Kompetenz zurückmeldet** (hilfreich) oder **Verhalten steuert** (schädlich). Eine Stufe, die eine neue *Entscheidung* freischaltet, meldet Kompetenz. Eine Stufe, die nur einen Zähler hochsetzt, steuert Verhalten.

### 6.2 Drei Bauformen, die tragen *(Vorschlag, Claude)*

**A. Meisterschaftsleiter statt Zählserie.** Jede Stufe verlangt ein **besseres Ergebnis**, nicht eine höhere Zahl. Beispiel Einkauf:

| Stufe | Bedingung | Zielquote |
|---|---|---|
| 1 | Ein Auto unter Marktwert kaufen | ≥ 55 % |
| 2 | Ein Auto kaufen, dessen versteckten Mangel du **vor** dem Kauf erkannt hast | 25–35 % |
| 3 | Fünf Autos in Folge kaufen, bei denen die Werkstattkosten unter deiner Schätzung lagen | 10–15 % |
| 4 | Einen zurückgedrehten Kilometerstand allein aus der Historie nachweisen, ohne Gutachten | 4–8 % |

Abfall von Stufe zu Stufe: Faktor ca. 2 (wie `bargain`), nicht 7 (wie `washcar`). **Regel: maximal vier Stufen, Abfall je Stufe höchstens Faktor 4, und jede Stufe muss etwas Neues verlangen – nicht mehr vom Gleichen.**

**B. Sammlungen, die Wissen sammeln, nicht Zahlen.** Nicht „100 Autos verkauft“, sondern „von jedem Fahrzeugtyp einen mit Gewinn verkauft“ oder „alle sieben Mangelarten mindestens einmal korrekt diagnostiziert“. Der Spieler lernt dabei das Spiel – das ist der Unterschied zwischen Sammlung und Grind.

**C. Sets, die nicht verfallen.** Steam kann Sets archivieren (1.7). **Wir archivieren nicht**, sondern nutzen Sets nur zur Gliederung. Begründung in Abschnitt 7.

### 6.3 Die Verbindung zur Kernschleife – Pflicht, nicht Zierde

Aus 4.3 folgt eine prüfbare Regel: **Bevor ein Erfolg in die Liste kommt, muss die Frage beantwortet sein: „Würde ein Spieler diese Handlung auch ohne den Erfolg so oft tun?“** Lautet die Antwort nein, ist der Erfolg Grind und wird gestrichen oder auf eine Stufe reduziert. Das ist der einzige Test, der `washcar_100` (1,0 %) von `bargain_100` (49,9 %) trennt, und er ist ohne Spielertest anwendbar.

---

## 7. Gefahren und Gegenmittel

| Nr | Gefahr | Beleg | Gegenmittel für unser Spiel *(Vorschlag, Claude)* |
|---|---|---|---|
| 1 | **Grind-Pflichtgefühl** – Erfolge machen eine Nebentätigkeit zur Hausaufgabe | 4.3 (`washcar`: 56× Abfall); Q20, Q21 | Test aus 6.3 bei jedem Erfolg; Serien nur auf Kerntätigkeiten; max. 4 Stufen, Abfall ≤ 4× |
| 2 | **Überrechtfertigung** – die Belohnung verdrängt den Spaß | Q8, Q11, Q12, Q14 | **Kein Erfolg gibt Spielstärke.** Belohnungen nur Titel, Deko, Komfort (8.4) |
| 3 | **FOMO durch zeitlich begrenzte Erfolge** | Q25, Q26, Q50 | **Kein einziger zeitlich begrenzter Erfolg.** Die Wochenherausforderung (KONZEPT.md §6.8) bekommt eine **Rangliste, aber keinen Erfolg** – oder einen, der jede Woche gleich erreichbar ist |
| 4 | **Verpassbare Erfolge** erzwingen Neudurchläufe | Q21 | **Kein Erfolg darf durch eine Entscheidung dauerhaft unerreichbar werden.** Prüfung über Replay-Tests des Regelkerns (KONZEPT.md §11): für jeden Erfolg ein Testlauf, der ihn aus einem Spielstand erreicht, in dem er „verpasst“ wäre |
| 5 | **Online-Zwang** | Q21, Q50 | Alle Erfolge des Hauptspiels im Einzelspieler offline erreichbar. Mehrspieler (KONZEPT.md §6.9) bekommt ein **eigenes Set**, nie Pflichterfolge |
| 6 | **Fehler blockieren Erfolge** – der am härtesten bestrafte Fehlertyp | Q24, Q27 | Erfolgszustand im eigenen Regelkern (1.6) mit Prüfsumme im Spielstand; **nachträgliche Vergabe**: beim Laden prüft das Spiel alle Bedingungen gegen die Historie und trägt Versäumtes nach. Das ist mit unserer ereignisbasierten Historie machbar und bei zählerbasierten Spielen nicht |
| 7 | **DLC entwertet 100 %** | Q22, 4.4 | Von Anfang an Sets (1.7); Erweiterungen nie ins Hauptset |
| 8 | **Versteckte Pflichten** – Spieler merken zu spät, dass etwas nötig war | Q21, Q28 | Fortschritt **im Spiel** sichtbar (8.5), nicht nur in Steam. Versteckte Erfolge nur für Story und Humor, **nie** für Meisterschaft |
| 9 | **Pop-up-Störung** – vom Inhaber an den Vorbildern markiert; clientseitig nicht einzeln abschaltbar | Q50, 1.4 | `IndicateAchievementProgress` **nur** bei Stufenwechsel einer Serie, nie bei jedem Zähler. In unseren Einstellungen eine eigene Option „Erfolgsmeldungen: alle / nur Freischaltungen / keine“ für die **spieleigene** Anzeige |
| 10 | **Vollständigkeitszwang verdirbt das Spiel** – „Perfektion ist das Gegenteil des Entspannten“ | Q28, Q29 | Keine Erfolgsliste in der Spieloberfläche ohne Ausschalter. Ein **Meta-Erfolg je Set**, kein globaler Perfektionszwang. Keine Statusanzeige „x % perfekt“ auf dem Startbildschirm |
| 11 | **Erfolge, die gegen das Spiel arbeiten** (Turok-Beispiel: Teamkameraden töten) | Q6, Q16 | Kein Erfolg darf zu einer Handlung verleiten, die der Spielabsicht widerspricht. **Betrugs-Erfolge nie früher oder leichter als die ehrliche Entsprechung** (siehe `fraud` 88,4 % in 4.3) |
| 12 | **Zu große Liste erzeugt Resignation** | *Sea of Thieves* 293/156 unter 5 %; *Cities: Skylines* 135/105 unter 5 %; Q10 (exponentieller Abfall) | Obergrenze 80 Erfolge im Hauptset (8.1) |

---

## 8. Folgerungen für das Spiel

Alles in diesem Abschnitt ist *Vorschlag (Claude)*, konfigurierbar zu bauen und jederzeit änderbar. Alle Zahlen sind **Platzhalter**.

### 8.1 Anzahl

**68 Erfolge im Hauptset zum Release** (Spanne 60–80). Begründung: Genre-Median der eigenen Messung ist **60** (4.1); die beiden erfolgreichen Nachfolger im Genre landeten bei 60 und 46 (4.2); 95 % aller Steam-Spiele haben unter 100 Erfolge (Q10); ab ca. 150 kippt es (*Sea of Thieves*, *Cities: Skylines*); mehr als 100 wäre vor der Prüfung durch Valve ohnehin nicht erlaubt (1.1). Das beste gemessene Vorbild bei großer Liste (*PowerWash Simulator*, 100) funktioniert nur dank 8 kostenloser DLC (4.4).

### 8.2 Kategorien und Mengengerüst

| Art | Anzahl | Steam-sichtbar | Zielquote |
|---|---|---|---|
| Einstieg | 6 | ja | ≥ 55 % |
| Meilenstein (Betrieb) | 10 | ja | 30–60 % |
| Meisterschaftsleitern (3 Leitern × 4 Stufen: Einkauf, Diagnose, Verkauf) | 12 | ja | 55 % → 4 % je Leiter |
| Serie mit Stufen (nur Kerntätigkeiten: Kauf, Verkauf, Verhandlung – **max. 3 Stufen**) | 9 | ja | 80 % → 25 % |
| Entdeckung (Historie, Mängel, Marktmuster) | 8 | 4 versteckt | 10–35 % |
| Sammlung (Fahrzeugtypen, Mangelarten, Kundentypen) | 6 | ja | 10–30 % |
| Herausforderung (Startkapital, Zeitdruck, Spezialisierung) | 6 | ja | 2–10 % |
| Humor | 5 | versteckt | 5–30 % |
| Story / Hauptquest | 6 | versteckt | 20–50 % |
| Privatleben (Abschnitt 5.3) | 7 | 2 versteckt | 8–60 % |
| Meta (ein Abschluss-Erfolg je Bereich) | 3 | ja | 1–4 % |
| **Summe** | **68** | | |

**Bewusst nicht enthalten:** kein Erfolg für Autowäsche, Tanken, Dekoration oder Verschrotten als Zählserie – das sind genau die vier Serien, die im Vorbild am steilsten abfallen (4.3). Je ein Einzelerfolg ist zulässig.

### 8.3 Sets von Anfang an

| Set | Inhalt | Farbe bei Steam |
|---|---|---|
| **Autohaus** (Hauptset) | die 68 Erfolge aus 8.2 | blau, zählt zum Gesamtfortschritt |
| *später:* Fahrzeugpaket-Sets | je Erweiterung ein eigenes Set | violett, zählt nur bei Besitz |
| *später:* Mehrspieler | eigenes Set | eigenes |

Damit bleibt ein 100-%-Stand des Hauptspiels dauerhaft gültig (1.7). Zu prüfen ist vor Release, ob Achievement Sets die Beta verlassen haben (Widerspruch in 1.7).

### 8.4 Belohnungen – ausdrücklich ohne Spielstärke

Regel: **Kein Erfolg verändert Geld, Preise, Reparaturzeiten, Kundenverhalten, Marktwerte oder Mitarbeiterfähigkeiten.** Begründung: Überrechtfertigung (2.4), Leitplanke „kein Pay-to-win“ und KONZEPT.md §7.

Erlaubt sind drei Arten:

| Art | Beispiele | Warum unbedenklich |
|---|---|---|
| **Titel** | Schild am Hofeingang: „Der ehrliche Händler“, „Kenner“, „Familienbetrieb“. Nur **einer** gleichzeitig sichtbar | Reine Anzeige, wie in Guild Wars 2 ausdrücklich „rein kosmetisch, ohne Vorteil“ (Q34) und in MTG Arena als Erfolgsbelohnung (Q35). Die Beschränkung auf einen Titel macht aus der Wahl selbst eine kleine Entscheidung – Muster aus LOTRO (Q33) |
| **Dekoration** | Pokale, Urkunden, Fotos im Büro; Lackfarben, Hofschilder | KONZEPT.md §6.6 sagt, Dekoration beeinflusse „Wirkung“. **Achtung:** Erfolgs-Deko darf diese Wirkung **nicht** erhöhen, sonst ist es Spielstärke. Erfolgs-Deko ist rein kosmetisch und getrennt von gekaufter Deko. Vorbild: *PowerWash Simulator* koppelt Erfolge an Kosmetik (4.5) |
| **Komfort** | Zusätzliche Filter in der Fahrzeugliste, ein Notizbuch für Kundenwünsche, Schnellzugriff auf Werkstattaufträge | **Grenzfall, bewusst benannt.** Komfort kann als Spielstärke wirken, wenn er Information liefert, die vorher Arbeit war. **Regel: Komfort-Belohnungen dürfen nur Dinge schneller machen, die der Spieler ohnehin schon kann und sieht – nie neue Information.** Ein Filter ist erlaubt, eine Mangel-Anzeige nicht |

**Offene Entscheidung für den Inhaber:** Sollen Komfort-Belohnungen überhaupt an Erfolge gekoppelt werden, oder von Anfang an für alle verfügbar sein? **Standardvorschlag: von Anfang an für alle**, weil das jeden Streit über Spielstärke erledigt. Dann bleiben als Erfolgsbelohnung nur Titel und Deko – was für die Leitplanken die sicherste Lösung ist.

### 8.5 Anzeige und Fortschritts-Verfolgung im Spiel

Das ist der Punkt, an dem wir die Vorbilder am leichtesten überholen, weil sie dort praktisch nichts anbieten.

| Element | Inhalt | Begründung |
|---|---|---|
| **Erfolgsbuch** (eigene Oberfläche, nicht nur Steam) | Nach Art gegliedert (8.2), mit Fortschrittsleiste je Serie und Leiter, Suchfeld, Filter „offen / erreicht / ausgeblendet“ | Q14: messbarer Fortschritt stützt Motivation. Steam zeigt nur Prozentzahlen |
| **„Nächste drei Ziele“** | Ein kleines Feld in der Abendabrechnung (KONZEPT.md §5), das drei **nahe** offene Erfolge nennt – nach Fortschritt sortiert, nie nach Seltenheit | Q54: gestaffelte Kurzziele. Abendabrechnung ist der natürliche Ort, weil der Spieler dort ohnehin Bilanz zieht |
| **Ausblenden statt aufgeben** | Jeder Erfolg kann vom Spieler dauerhaft ausgeblendet werden; ausgeblendete zählen in der spieleigenen Anzeige nicht mehr mit | Gegenmittel zu Gefahr 10 (Vollständigkeitszwang) |
| **Keine Prozentzahl auf dem Startbildschirm** | Kein „37 % perfekt“ beim Start | Q28/Q29: Perfektionsanzeige verändert das Spiel ins Gegenteil |
| **Meldungen** | Freischaltung: kurze, unaufdringliche Einblendung. Stufenfortschritt: **nur** bei Stufenwechsel. Einstellung „alle / nur Freischaltungen / keine“ | 1.4 und Gefahr 9; der Inhaber hat die Pop-ups der Vorbilder als Störung markiert |
| **Globale Quote anzeigen** | Bei jedem erreichten Erfolg die weltweite Freischaltquote (über die Steam-Schnittstelle, die wir in dieser Recherche selbst genutzt haben) | Kostet fast nichts, liefert Kompetenz-Rückmeldung („du gehörst zu den 8 %“) – genau die Wirkung, die Q12/Q14 als unbedenklich beschreiben |
| **Lebenshistorie getrennt** | Eigene Ansicht für die Biografie der Spielfigur (5.3, Ebene 2), inkl. negativer Ereignisse, **ohne** Erfolgscharakter | Sims-Trennung zwischen Zielen und Erinnerungen |

### 8.6 Technische Folgerungen für Godot 4

| Punkt | Festlegung *(Vorschlag)* |
|---|---|
| Wahrheit über Erfolge | Im **deterministischen Regelkern** (KONZEPT.md §11), nicht in Steam. Steam ist Spiegel (Begründung 1.6) |
| Bedingungen | Als **Daten** (JSON) mit Bezug auf Historien-Ereignisse, nicht als Code je Erfolg. Damit sind Erfolge im Regelkern **ohne Grafik testbar** und moddbar (KONZEPT.md §11) |
| Nachträgliche Vergabe | Beim Laden eines Spielstands alle Bedingungen gegen die Historie prüfen und Versäumtes nachtragen (Gegenmittel zu Gefahr 6) |
| Regelversion | Erfolgsdefinitionen sind versioniert wie die Regeln. Alte Freischaltungen bleiben gültig (Analogie zu „Golden Vectors“ im MMORPG-Projekt) |
| Steam-Anbindung | Reihenfolge `RequestCurrentStats` → Erfolg setzen → `StoreStats` (1.4, Q52). In Godot 4 über GodotSteam (Q48); **noch zu prüfen**, da nicht selbst getestet |
| Texte | Erfolgsnamen und -beschreibungen in dieselben Lokalisierungsdateien wie der Rest; **in den automatischen Test auf fehlende Schlüssel aufnehmen** (1.5, KONZEPT.md §10) |
| Tests | Je Erfolg mindestens ein Replay-Test, der ihn erreicht, und einer, der die nachträgliche Vergabe prüft |

### 8.7 Was wir damit gegenüber den Vorbildern messbar besser machen

| Maß | *Car For Sale Simulator* (gemessen) | *Two Point Hospital* (gemessen) | **Unser Ziel** |
|---|---|---|---|
| Erfolge | 57 | 61 | 68 |
| Anteil Zählserien | **89 %** | – | **≤ 15 %** |
| Medianquote | 41,1 % | 2,0 % | **≥ 25 %** |
| Erfolge unter 2 % | 3 (5 %) | 29 (48 %) | **≤ 3 (≤ 5 %)** |
| Steilster Serienabfall | **56×** (`washcar`) | – | **≤ 4× je Stufe** |
| Häufigster Erfolg | **`fraud` (88,4 %)** | – | ein **Einstiegs**erfolg, nicht ein Betrugserfolg |
| DLC-Erfolge im Hauptset | ja | ja | **nein** (eigene Sets) |
| Fortschrittsanzeige im Spiel | nein | nein | **ja** (Erfolgsbuch + „nächste drei Ziele“) |
| Zeitlich begrenzte Erfolge | – | – | **keine** |

Diese Tabelle ist nach dem Vorbild von KONZEPT.md §10 gebaut: Wir sagen erst „besser“, wenn wir es messen. Die linke Spalte ist bereits gemessen, die rechte ist Zielvorgabe.

---

## 9. Offene Punkte und Widersprüche – zusammengefasst

| Nr | Offener Punkt / Widerspruch | Was fehlt | Wie zu klären |
|---|---|---|---|
| 1 | **Steamworks-Dokumentation nicht abrufbar.** Alle Zahlen in Abschnitt 1 nur über Suchzusammenfassungen | Direkter Abruf | `partner.steamgames.com` in den Netzwerkeinstellungen der Sitzung freigeben, oder Prüfung im Steamworks-Backend bei Kontoeröffnung |
| 2 | **Pixelmaße der Erfolgssymbole unsicher** (64 × 64 laut zwei Drittquellen, 256/512 gehören zu anderen Bildern); **Lokalisierung der Fortschrittsmeldung** über den Anzeigenamen hinaus nicht belegt | Amtliche Angabe | wie 1 |
| 4 | **Achievement Sets: Beta oder nicht?** Mehrzahl der Quellen sagt Beta (Stand 12.11.2026), eine Quelle sagt veröffentlicht | Amtliche Angabe | wie 1; vor Release erneut prüfen |
| 5 | **Offline-Synchronisierung:** Dokumentation sagt „funktioniert“, Spielerberichte widersprechen | Belastbare Fehleranalyse | Eigener Test ab M2; Erfolgs-Wahrheit ohnehin im eigenen Kern (1.6) |
| 6 | **Keine belastbare Spielerumfrage** zu Erfolgen gefunden | Repräsentative Daten | Eigene Erhebung in der Demo (M5): optionale Frage im Spiel |
| 7 | **Überrechtfertigungs-Effekt in Spielen nicht erforscht** – alle Belege sind Laborpsychologie, Meinung oder eine unbegutachtete Studentenarbeit | Begutachtete Spielstudie | Nicht in unserer Macht. Wir handeln nach der vorsichtigen Lesart (2.4) |
| 8 | **Zeit bis zum ersten/fünften Erfolg und bis 100 %** nicht messbar | Telemetrie | Eigene Messung im Spieltest ab M2 |
| 9 | **Zuordnung Erfolg → DLC** nicht abfragbar; Erklärung in 4.4 bleibt Hypothese | Daten | Nicht nötig – die Folgerung (eigene Sets) gilt unabhängig davon |
| 10 | **Kürzung der Erfolgslisten in Nachfolgern:** Ergebnis belegt, Absicht nicht | Entwickleraussage | Interviews suchen; derzeit kein Fund |
| 11 | ***Stardew Valley* „Full House“** (Steam- vs. Wiki-Text) und **Anzahl der Sims-Bestrebungen** (77 vs. 25) widersprüchlich | Prüfung im Spiel | Für uns nur als Lehre relevant: Erfolgstexte müssen genau sein; von den Sims wird nur die Struktur übernommen |
| 12 | **GodotSteam-Anbindung nicht selbst getestet** | Test | Ab M2 im Prototyp |
| 13 | **Komfort-Belohnungen:** Grenzfall zur Spielstärke, Entscheidung offen | Entscheidung des Inhabers | Standardvorschlag in 8.4: von Anfang an für alle freigeben |

---

## 10. Quellentabelle

Stufen: **A** = amtlich / Hersteller / Studie / Primärdaten · **B** = Fachpresse / Branchenbericht · **C** = Blog / Forum / Affiliate / unklar.
Alle Abrufe am **2026-11-27**, sofern nicht anders angegeben.

| Nr | Titel / URL | Datum | Stufe | Was sie belegt |
|---|---|---|---|---|
| Q1 | **Eigene Messung:** `api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2/` | Abruf 2026-11-27 | **A** | Globale Freischaltquoten aller Erfolge von 33 Spielen (2.419 Erfolge). Grundlage für 3.2, 4.1–4.3, 4.6, 8.7 |
| Q2 | **Eigene Messung:** `store.steampowered.com/api/appdetails` | Abruf 2026-11-27 | **A** | Erfolgsanzahl, Erscheinungsdatum, Preis, DLC-Listen (4.4) |
| Q3 | Steamworks, Achievement Guide, `partner.steamgames.com/doc/features/achievements/ach_guide` | laufend | A (nicht direkt abrufbar) | 5.000 Erfolge je App, 100 vor Prüfung, 40 Sets, archivierte zählen mit, zwei Symbole, Generate-Funktion, lokalisierbarer Display Name |
| Q4 | Steamworks, Stats and Achievements, `partner.steamgames.com/doc/features/achievements` | laufend | A (nicht direkt abrufbar) | Versteckte Erfolge, `hidden`-Merkmal, Statistiken, Offline-Zwischenspeicher, serverseitige Erfolge |
| Q5 | Steamworks, Store Localization, `partner.steamgames.com/doc/store/localization` | laufend | A (nicht direkt abrufbar) | Nicht übersetzte Zeichenketten werden englisch ausgegeben (für ein anderes System belegt) |
| Q6 / Q7 | Jakobsson, *The Achievement Machine: Understanding Xbox 360 Achievements in Gaming Practices*, Game Studies 11(1), `gamestudies.org/1101/articles/jakobsson`; DiGRA-Vorfassung 2009, `dl.digra.org/index.php/dl/article/view/454` | 2011 / 2009 | **A** | Zweijahresstudie (Spieler, Fachpresse, Microsoft-Mitarbeiter; Blogs, Foren, YouTube, Teilnahmebeobachtung, Interviews); Erfolgssystem wirkt „nur teilweise“ als Belohnung, vor allem auf Verhalten; Erfolge als Metagame; Turok-Beispiel |
| Q8 | Hecker, *Achievements Considered Harmful?*, GDC 2010, `chrishecker.com/Achievements_Considered_Harmful`, `gdcvault.com/play/1012290` | 2010 | A/B | Schreckensszenario: extrinsische Belohnung zerstört innere Motivation; Forderung nach mehr Forschung |
| Q9 | Rigby, *Intrinsic and Extrinsic Player Motivation*, `gdcvault.com/play/1015985` | o. D. | B | Selbstbestimmungstheorie (Autonomie, Verbundenheit, Meisterschaft); manche Belohnungen schaden der Langzeitbindung |
| Q10 | da Cunha, Mendes, Mendes, *Complexity of Popularity and Dynamics of Within-Game Achievements in Computer Games*, arXiv:2404.15295 / IJMPC, `arxiv.org/abs/2404.15295` | 2024 | A (nur Kurzfassung) | 16.806 Steam-Spiele (Feb. 2021); Erfolgsanzahl logarithmisch normal, Gipfel ca. 10, 75 % ≤ 40, **95 % < 100**; mittlere Ausdauer bevorzugt; exponentieller Abfall |
| Q11 | Lepper, Greene, Nisbett, *Undermining Children's Intrinsic Interest with Extrinsic Reward* | 1973 | **A** | Klassischer Beleg des Überrechtfertigungs-Effekts |
| Q12 | *Overjustification effect*, `en.wikipedia.org/wiki/Overjustification_effect` | laufend | B | Metaanalyse 2001: Belohnung kann bei wenig interessanten Aufgaben Motivation **erhöhen**; kontrollierend vs. informierend |
| Q13 | *The Overjustification Effect and Game Achievements*, `psychologyofgames.com/2016/10/...` | 2016 | C | Der Effekt ist für Spiele und Gamification **nicht ausreichend untersucht** |
| Q14 / Q15 | *The Cake Is Not a Lie: How to Design Effective Achievements* und *Hidden Costs of Extrinsic Rewards*, `gamedeveloper.com/design/...` (nicht direkt abrufbar) | o. D. | B | „Measurement“ statt „Completion“-Erfolge; Belohnungen erzeugen künstliche Leistungsobergrenze; Erfolge heben wahrgenommene Kompetenz; Trophäen/Abzeichen/Erfolge als extrinsische Belohnungen |
| Q16 | *GDC Europe: Achievements – they're a mixed bag*, `gamedeveloper.com/game-platforms/...` | o. D. | B | Erfolge sind eher Quests; „Liste identischer Bilder langweilt“ |
| Q17 | *Exploring the intrinsic nature of video game achievements*, Aalborg-Abschlussarbeit, `projekter.aau.dk/.../201935913/...pdf` | 2014 | C | Unbegutachtete Studentenarbeit: Spielspaß motiviert besser als Belohnung. **Als Beleg zu schwach** |
| Q18 | TrueAchievements, Walkthrough *Supermarket Simulator*, `trueachievements.com/walkthroughfull.aspx?walkthroughid=4483` | o. D. | C | „very grindy“, 60–80 h; 2 von 12 Erfolgen fressen fast die ganze Zeit (Stufe 88) |
| Q19 | Game Tyrant, Rezension *Supermarket Simulator*, `gametyrant.com/news/...` | o. D. | C | Frühphase „brutally grindy“ |
| Q20 | PC Gamer, *The most obscure Steam achievements*; PC Games, *Achievement unlocked!*, `pcgamer.com/the-most-obscure-steam-achievements`, `pcgames.de/...-1392673/` | o. D. | B | „zähe Grind-Orgien“, 500 Online-Partien ohne Spielerbasis; Erfolge als Wegweiser zu offenen Zielen und Geheimnissen |
| Q21 | *7 Types of Video Game Achievements That Absolutely Suck*, `outof.games/news/8571-...`; Twinfinite, *The 5 worst kinds of trophies* | o. D. | C | Verpassbare Erfolge, Online-Zwang, Abhängigkeit von Mitspielern, Boosting |
| Q22 | OpenCritic, *Steam Players Are Once Again Begging Valve For Separate DLC Achievements*, `opencritic.com/news/12376/` | o. D. | B | Dauerbeschwerde: DLC-Erfolge in der Hauptliste entwerten 100-%-Stände |
| Q23 | Steam Achievement Sets Beta: `gameshub.com`, `godisageek.com/2026/10/steam-achievement-sets-beta/`, `finalweapon.net/2026/11/12/...`, `insider-gaming.com/steam-achievements-overhaul-now-available-in-beta/` | Okt.–Nov. 2026 | B | Beta ab 15.10.2026; benannte Sets mit eigener Fortschrittsleiste; blau = Hauptspiel, violett = DLC; Archivierung; kein SDK-Update nötig. **Widerspruch zum Beta-Status** |
| Q24 | TechRadar / GamesRadar / GamingBible zur Löschung eines unerreichbaren Xbox-Erfolgs | 2023 | B | Erstmalige Löschung eines durch Fehler unerreichbaren Erfolgs, Punkte umverteilt |
| Q25 | CBR, *Timed rewards bad for players*, `cbr.com/timed-rewards-bad-for-players/` | o. D. | C | Zeitlich begrenzte Belohnungen halten Spieler über FOMO, nicht über Inhalt |
| Q26 | Massively OP, *Massively Overthinking: the one about FOMO*, `massivelyop.com/2023/03/09/...` | 2023 | C | Gegenstimme: „zeitlich begrenzt ist schlecht“ ist nicht belegt |
| Q27 | Stardew Valley Wiki, *Achievements* / *Master Angler*, `stardewvalleywiki.com/achievements` | laufend | B | „Master Angler“ verlangt jeden Fisch; Fehler in 1.4 löste ihn zu früh aus; Widerspruch zum Steam-Text von „Full House“ |
| Q28 | GameRant, *Stardew Valley perfection tracker*, `gamerant.com/stardew-valley-perfection-tracker-...` | o. D. | C | Perfektions-Anzeige verändert das Spiel ins Gegenteil des Entspannten; Ende fühlt sich „hohl“ an |
| Q29 | PC Gamer, *Why Stardew Valley needs to be discovered, not beaten*, `pcgamer.com/why-stardew-valley-needs-to-be-discovered-not-beaten` | o. D. | B | Optimierung widerspricht dem Spiel; manche Erfolge prüfen kein Können |
| Q30 | EA, *Whims, Aspirations, Goals*, `ea.com/games/the-sims/the-sims-4/news/whims-aspirations-goals` | o. D. | **A** | Bestrebungen als Lebensziele mit Stufen, Belohnungs-Eigenschaft, Zufriedenheitspunkte |
| Q31 | Carl's Sims 4 Guide / ProGameGuides / GamePressure, Bestrebungslisten | o. D. | C | Meist vier Stufen; „Love: Soulmate“ (10 Küsse, 2 Verabredungen); **Anzahl widersprüchlich: 77 vs. 25** |
| Q32 | SimsCommunity, *Growing Together: Milestones Guide*, `simscommunity.info/?p=137924` | o. D. | C | Meilensteine sind ereignisbasierte Erinnerungen, keine Ziele; können negativ sein |
| Q33 | TV Tropes, *Cosmetic Award* / *Not Actually Cosmetic Award*, `tvtropes.org/pmwiki/pmwiki.php/Main/CosmeticAward` | laufend | C | Kosmetik als Nachweis ohne Spielwirkung; Gegenbeispiel Vindictus (Titel mit Werteffekt); LOTRO: ein Titel gleichzeitig |
| Q34 | Guild Wars 2 Wiki, *Title*, `wiki.guildwars2.com/wiki/Title` | laufend | B | Titel ausdrücklich rein kosmetisch, ohne Vorteil |
| Q35 | Wizards of the Coast, *Introducing Achievements* (MTG Arena), `magic.wizards.com/news/mtg-arena/introducing-achievements` | o. D. | **A** | Titel als kosmetische Erfolgsbelohnung, im Spiel anzeigbar |
| Q36 | Exophase, *Planet Zoo* Erfolge, `exophase.com/game/planet-zoo-steam/achievements/` | laufend | B | 25 Franchise-Zoos ca. 1,9 %; jeder Kontinent ca. 2,4 %; jedes Biom ca. 2,7 %; Karriere auf Schwer ca. 1,4 % |
| Q37 / Q55 | Insider Gaming, *Planet Zoo 2 Achievement/Trophy List*, `insider-gaming.com/planet-zoo-2-achievement-trophy-list/`; God is a Geek, Rezension *Planet Zoo*, `godisageek.com/reviews/planet-zoo-review/` | o. D. | C / B | Nachfolger mit 39 Erfolgen; „alles ist langatmig“, „unnötig überkompliziert“ (zum Spiel, nicht zu den Erfolgen) |
| Q38 | TV Tropes, *Game Dev Tycoon*, `tvtropes.org/pmwiki/pmwiki.php/Videogame/GameDevTycoon` | laufend | C | Humor- und Entdeckungserfolge: *Admirer*, *Turn it up to 11*, *Detective*, *Inception*, *Fan*; Pirate Mode absichtlich fast unschaffbar |
| Q39 | PCWorld, Rezension *Two Point Hospital*, `pcworld.com/article/3302157/two-point-hospital-review.html` | 2018 | B | Erfolgsliste verlangt „mindestens fünfzehn Krankenhäuser“; Tempo hektisch |
| Q40 | TrueAchievements, Nutzerrezension *Two Point Hospital*, `trueachievements.com/game/Two-Point-Hospital/reviews` | o. D. | C | Erfolge hängen an Sternen auf Ebenen; „jede Ebene zu Ende drücken“; Erfolge 1/5 Sterne |
| Q41 | Wikipedia, *Two Point Hospital*, `en.wikipedia.org/wiki/Two_Point_Hospital` | laufend | B | Lob für Stil und Humor, Kritik an Wiederholung |
| Q42 | Quantic Foundry, *Gamer Motivation Model Reference*, `quanticfoundry.com/wp-content/uploads/2019/04/Gamer-Motivation-Model-Reference.pdf` | 2019 | B | Motivationsmodell mit 12 Motiven (über 400.000 Befragte). **Liefert keinen Anteil „Erfolge wichtig“** |
| Q43 | *Q&A: EEDAR's Zatkin On The Theory Of Achievements*, `gamedeveloper.com/game-platforms/...` | o. D. | B | Spiele mit Online-Erfolgen: 50 % mehr Verkäufe. **Korrelation, nicht Kausalität – nicht verwendet** |
| Q44 | Escapist, *Less Than 30% of Gamers Ever Finished GTA4*, `escapistmagazine.com/less-than-30-of-gamers-ever-finished-gta4/` | o. D. | B/C | Plattformdaten: unter 30 % beendeten GTA IV; Fable-II-Erfolge ca. 45 % |
| Q45 | *Game achievement completion*, `rec0ded88.com/statistics/game-achievement-completion/` | 2026-06 | C | 19 Spiele: Median ca. 36 % der Besitzer beenden; Spanne 17 % (Cuphead) bis 74 % (Stanley Parable). Kleine, nicht zufällige Stichprobe |
| Q46 | Facepunch Steamworks Wiki, *SteamUserStats.IndicateAchievementProgress*, `wiki.facepunch.com/steamworks/SteamUserStats.IndicateAchievementProgress` | laufend | B | Signatur, Pop-up mit Fortschritt, Rückgabe `false` bei bereits freigeschaltetem Erfolg; „an bedeutenden Punkten“ aufrufen |
| Q47 | Corona Labs, Steamworks-Plugin, `docs.coronalabs.com/plugin/steamworks/...` | laufend | C | Nennt **64 × 64 Pixel** für Erfolgssymbole; `hidden`, `localizedDescription` |
| Q48 | GodotSteam, *Achievement Icons*, `godotsteam.pages.dev/tutorials/godotsteamkit/achievement_icons/` | laufend | B/C | Anbindung von Erfolgssymbolen in Godot. **Nicht selbst getestet** |
| Q49 | Kotaku / PC Gamer zur 100er-Grenze gegen „Fake Games“ | 2018 | B | Hintergrund der 100-Erfolge-Grenze; Erfolge zählen nicht zur Profilsumme |
| Q50 | Steam-Community-Foren (Offline-Synchronisierung, DLC-Trennung, Erfolgssymbolgröße, Grind), diverse `steamcommunity.com/discussions/...` | diverse | C | „Hart und langweilig sind nicht dasselbe“; Offline-Erfolge fehlen in Einzelfällen (u. a. Satisfactory); Fortschrittsmeldungen nicht einzeln abschaltbar; Symbole 64 px; Rare entschärfte Sea-of-Thieves-Erfolge |
| Q51 | Unreal-Forum, *Best Practices for Achievements when Offline?*, `forums.unrealengine.com/t/best-practices-for-achievements-when-offline/2068556` | o. D. | B (zitiert A) | Wörtliches Zitat der Steamworks-Dokumentation zu Zwischenspeicher, Nachtragen und Zusammenführen bei mehreren Rechnern |
| Q52 / Q53 | luasteam `user_stats.rst`, `github.com/uspgamedev/luasteam/blob/v1.0.1/docs/user_stats.rst`; Xbox Dev Docs, Steam Porting Guide, `devdocs.xbox.com/build/steam-porting-guide/features/stats-and-achievements` | v1.0.1 / laufend | B | `requestCurrentStats` zuerst, `storeStats` nötig für Server und Overlay-Meldung; eigene Statistikverwaltung mit Steam synchron halten |
| Q54 | *Short vs long term progression in game design*; *The Hallmark of Perfect Video Game Progression*; *Motivating Mechanics*; *Designing progression that feels like play not grind* (gamedeveloper.com, hackernoon) | diverse | B | Gestaffelte Kurzziele; Meisterschaft motiviert stärker als Fortschrittssysteme; waagerechter Fortschritt statt Zahleninflation; Wissen erreicht Meisterschaft vor dem Fortschritt |

**Verweise auf Projektunterlagen:** `/home/user/MMO/Autohaus/docs/KONZEPT.md` – Konzept v0.1, nur gelesen und nicht verändert (§5 Tagesablauf, §6.1 Fahrzeughistorie, §6.5 Grauzone, §6.8 Wochenherausforderung, §7 Fortschritt ohne Wiederholen, §9 Onboarding, §10 Qualitätsziele, §11 Technik, §12 Geschäftsmodell). Die parallel laufenden Recherchen R1, R2, R6–R10 waren zum Zeitpunkt dieser Bearbeitung noch nicht vorhanden; Querbezüge sind daher nicht eingearbeitet.
