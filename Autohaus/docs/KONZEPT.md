# Autohaus (Arbeitstitel) – Konzept

**Stand:** Entwurf v0.1, 2026-11-27. **Status aller Aussagen:** *Vorschlag (Claude)*, solange nicht ausdrücklich *bestätigt* steht. Alle Zahlen sind **Platzhalter**. Bestätigt durch den Projektinhaber ist bisher nur: Spiel für **Steam/PC**, Genre **Autohändler-Simulation**, **Einzelspieler zuerst**, **Prototyp mit Platzhalter-Optik**, **Engine Godot 4** (B32 im MMORPG-Projekt, hier übernommen), **erfundene Marken statt Lizenzen**, und der Wunsch, es „**viel besser**“ zu machen als die vorhandenen Spiele. Was der Inhaber an den Vorbildern für falsch hält, steht in Abschnitt 14 (noch auszufüllen) und bestimmt die Gewichtung.

## 1. Kernversprechen (ein Satz)
Du baust dir aus einem kleinen Hof ein Autohaus auf, in dem jedes Auto eine **nachprüfbare Geschichte** hat, der Markt auf dich reagiert und man Kunden **lesen** muss, statt nur Preise zu schieben.

## 2. Was die Vorbilder zeigen (Fakten, Quellen: Steam-Seiten, Aufnahmen vom 2026-11-27)
- *Car For Sale Simulator* (Red Axe Games, 1.11.2024): 16,49 €, ca. 20.500 Rezensionen (deutsch „Ausgeglichen“, neuere „Sehr positiv“), 5 DLC je ca. 2–3 €, Motorrad-Update, eigenes Motorrad-Spiel (7 €), Mehrspieler-Nachfolger *Car For Sale Together* (Early Access, 2027). Viele Nachahmer („… for Sale“).
- Gesehen im Spiel (Menü, Ladebild, Einstellungen, 4,8 Mio. $ im Spielstand): Hauptmenü mit Continue/New Game/Multiplayer/My Cars/Profile/News; Ladebildschirm mit Hintergrundtext; Fahren in offener Welt mit Minikarte; Spieltag läuft schnell (ca. 1 Spielminute je Echtsekunde); Bewegungsunschärfe standardmäßig stark; Menüs **teils englisch, teils deutsch**; holpriger Hinweistext; Spiel ruckelt auf dem Testrechner (Ursache offen).
- Aufnahme des Inhabers (28 Marker in 17:46 min: 3× gut, 15× Idee, 10× nervt): Die Stimmung kippt nach Minute 12 (7 von 10 „nervt“ danach). **Ursachen offen**, bis der Inhaber die Zeitpunkte erklärt.
- Genre-Lehre: Nachfrage ist belegt, der Markt ist voll, Erfolg hängt an Qualität, Marketing und Wunschlisten. Wer nur kopiert, geht unter.

## 3. Zielgruppe und Plattform *(Vorschlag)*
- Spieler, die Tycoon/Handels-Simulationen mögen (Gebrauchtwagen, Pfandleiher, Supermarkt-Simulatoren), 16+, PC/Steam, später evtl. Steam Deck.
- Sitzungen von 30–90 Minuten, Spielstand jederzeit sicher.
- Sprachen von Anfang an: **Deutsch und Englisch vollständig** (kein Mischmasch), weitere später.

## 4. Perspektive und Spielgefühl *(Vorschlag, dem Inhaber zur Entscheidung)*
| Variante | Inhalt | Aufwand/Risiko |
|---|---|---|
| **A Verwaltungsansicht** | Hof von oben (3D-Diorama), Menüs, Kundengespräche als Dialogszenen; Probefahrt als kurze Sequenz | niedrig, wenig Lag, gut testbar |
| **B Hof zu Fuß** | wie A, plus Spaziergang in Ich-Perspektive auf dem eigenen Hof/in der Werkstatt | mittel |
| **C Offene Welt mit Fahren** | wie die Vorbilder | hoch (Welt, Fahrphysik, Streaming), bei den Vorbildern Quelle von Lag/Fehlern |

**Empfehlung: A, mit B als späterer Ausbaustufe; C nur als „Probefahrt-Strecke“.** Begründung: Das Spiel soll auch auf mittelstarken PCs flüssig laufen (siehe Qualitätsziele) und die Tiefe im Handel liegen, nicht im Fahren. *Hängt davon ab, wie wichtig dem Inhaber das freie Fahren ist.*

## 5. Tagesablauf und Kernschleife
Ein Tag hat Phasen (Länge einstellbar, jederzeit pausierbar, keine Hektik-Pflicht):
1. **Morgen – Markt:** Angebote von Verkäufern, Auktionen, Inserate. Auswahl, Inspektion, Verhandlung, Kauf.
2. **Tag – Hof und Werkstatt:** Autos aufbereiten, reparieren, bewerten, auszeichnen, platzieren; Kunden kommen, schauen, fragen, verhandeln.
3. **Abend – Abrechnung:** Verkäufe, Kosten, Reputation, Beschwerden, Ereignisse des Folgetags (Marktbericht).
Der Spaß entsteht aus dem **Abwägen**: Kaufe ich das billige Auto mit dem fragwürdigen Motor? Repariere ich, oder verkaufe ich mit Abschlag? Welcher Kunde passt zu welchem Auto?

## 6. Systeme

### 6.1 Fahrzeuge und Fahrzeughistorie *(Alleinstellungsmerkmal, Vorschlag)*
- Jedes Auto: Marke (erfunden), Modell, Typ, Baujahr, Kilometerstand, Bauteile (Motor, Getriebe, Karosserie, Fahrwerk, Reifen, Innenraum, Elektrik), Ausstattung, Farbe.
- **Ereignisbasierte Historie** je Auto (wie beim Charakter im MMORPG-Projekt): Besitzerwechsel, Inspektionen, Unfälle, Reparaturen, Kilometerstände mit Datum; als verkettete, nachprüfbare Einträge. Aus der Historie ergeben sich Wert, Glaubwürdigkeit und Prüfergebnisse.
- **Mängel und Betrug:** versteckte Defekte, zurückgedrehter Kilometerstand, verschwiegener Unfall. Aufdeckbar durch Inspektion, Gutachter oder Historienvergleich (Lücken, widersprüchliche Stände). Kein Zufallsrätsel: Hinweise sind fair und lernbar.
- Tuning/Umbauten (kosmetisch und technisch) ändern Wert und Zielgruppe.

### 6.2 Einkauf
- Quellen: private Verkäufer (Inserate), Händlerauktion, Konkurs-/Behördenverkauf, Inzahlungnahme beim Kunden, später Importe.
- **Inspektion in Stufen** (Sichtprüfung kostenlos, Probefahrt, Werkstattcheck, Gutachten) mit Kosten und Zeit.
- **Verhandlung:** Verkäufer haben Typ (eilig, stur, unwissend, Betrüger), Geduld und Schmerzgrenze; Gegenangebote statt Ja/Nein-Rätsel.

### 6.3 Werkstatt
- Aufträge je Bauteil mit Kosten, Dauer, Qualitätsstufe (Notlösung/Standard/Neuteil). Kapazität begrenzt (Hebebühnen, Mechaniker).
- Aufbereitung (Wäsche, Politur, Innenraum) steigert den Eindruck, nicht die Technik. Ehrlich bleibt: Politur ersetzt keinen Motor.

### 6.4 Verkauf und Kunden
- **Kundentypen:** Schnäppchenjäger, Familie, Berufspendler, Enthusiast, Firma/Flotte, Händler-Konkurrent, Betrüger/Rückgabe-Trickser. Jeder mit Budget, Wunschliste, Wissen (erkennt Mängel oder nicht), Geduld, Stimmung.
- **Verhandlung als lesbares Spiel:** sichtbare Stimmungshinweise (Körpersprache/Text), Argumente (Historie, Gutachten, Garantie), **Zugeständnisse statt nur Preis** (Winterreifen, Service, Garantie, Finanzierung, Inzahlungnahme).
- **Nachverkauf:** Garantiefälle, Rückfragen, Weiterempfehlungen, Bewertungen. Gute Arbeit zahlt sich langfristig aus.

### 6.5 Reputation und Recht
- Reputation entsteht aus Verkäufen, Ehrlichkeit, Reklamationen, Bewertungen (getrennt: Käufer, Verkäufer, Branche).
- **Grauzone erlaubt, aber mit Risiko:** Verschweigen oder Tricksen kann kurzfristig Gewinn bringen, wird aber über Historie, Kunden und Behörden zurückkommen (Rückgabe, Bußgeld, Ruf). Kein Zwang zur Unehrlichkeit.

### 6.6 Autohaus ausbauen
- Stellplätze, Showroom, Werkstatt, Lager, Büro; Layout frei platzierbar; Beleuchtung, Dekoration, Schilder beeinflussen Wirkung, nicht nur Optik.
- Standorte (Kleinstadt → Stadt → Küste), Spezialisierungen (Kleinwagen, Transporter, Sport, Klassiker), Zertifikate/Lizenzen.
- **Mitarbeiter** (Verkäufer, Mechaniker, Einkäufer, Buchhalter): entwickeln sich **nur aus ihrer eigenen Arbeitshistorie** (gleiche Idee wie beim Charakter, keine Stufenpunkte), haben Gehalt, Launen, Kündigung. Verhalten nach denselben Regeln wie der Spieler (keine Sonderrechte für die KI).

### 6.7 Wirtschaft und Markt
- Preise entstehen aus **Angebot und Nachfrage je Typ und Region**, saisonalen Mustern (Cabrio im Sommer, Allrad im Winter), Spritpreisen, Zinsen, Ereignissen (Messe, Rückruf, Umweltzone). Spielerhandlungen bewegen den Markt spürbar, aber begrenzt (kein Aufkaufen-und-Monopol als Dauergewinn).
- Geldkreislauf: Quellen (Verkauf, Service, Finanzierung) und Senken (Miete, Löhne, Steuern, Versicherung, Reparaturen, Zinsen). **Ziel: keine unendliche passive Geldquelle**, kein Idle-Verdienen im Ausgeschalteten.
- Kredite (Bank, Zinsen), Rücklagen, Insolvenzrisiko mit fairer Vorwarnung.

### 6.8 Ereignisse und Aufträge
Marktberichte, Sonderaufträge (Hochzeitsauto, Firmenflotte, Klassiker-Suche), Wochenherausforderung mit **festem Startwert** (alle Spieler gleiche Lage, Ranglisten ohne Pay-to-win).

### 6.9 Mehrspieler *(später, nicht im Prototyp)*
Koop im gemeinsamen Autohaus, Handel zwischen Spielern über einen Markt, Wettbewerbswochen. Serverautoritative Regeln und Sicherung können aus dem MMORPG-Server (`reference/python`, Markt/Handel/Firmen, Backups) übernommen werden. Erst nach belegtem Interesse am Einzelspieler.

## 7. Fortschritt ohne sinnloses Wiederholen
- Fortschritt durch **neue Entscheidungen** (neue Standorte, Kundengruppen, Spezialisierungen, Verträge), nicht durch Zahlen-Grind.
- Skalierende Belohnungen mit Deckel pro Tag, wiederholte gleiche Aktion bringt abnehmende Erträge (Marktsättigung).
- Keine Echtgeld-Abkürzungen, keine Zufallskisten, kein Offline-Geld.

## 8. Optik, Ton, Oberfläche *(Vorschlag)*
- **Stilisierte 3D-Optik** (klar lesbare Autos, warme Farben, keine Fotorealismus-Falle), einheitlicher Stil.
- Oberfläche: aufgeräumt, große Schrift, Tastatur/Maus und Controller, vollständig übersetzt, Tooltips für jeden Wert, Zusammenfassung vor Kaufentscheidungen.
- Ton: dezente Musik, Werkstattgeräusche, Kundenstimmen als Text/Soundeffekte. Nur lizenzierte oder selbst erzeugte Inhalte, Lizenzliste führen.
- Standard ohne starke Bewegungsunschärfe; Grafikvoreinstellungen mit automatischer Erkennung.

## 9. Onboarding (erste 15 Minuten)
Geführter, überspringbarer Einstieg: erstes Auto kaufen → eine Sache reparieren → inserieren → ersten Kunden bedienen → Abrechnung. Danach freies Spiel. Kein Textwand-Tutorial, kein Pflicht-Depot-Hinweis.

## 10. Qualitätsziele („viel besser“ messbar machen)
| Ziel | Messung (Platzhalter) |
|---|---|
| Flüssig | stabile 60 fps auf Mittelklasse-PC (z. B. GTX 1060/RX 580, 16 GB RAM), Steam Deck spielbar |
| Schnell geladen | Hauptmenü < 10 s, Laden eines Spielstands < 15 s (SSD) |
| Stabil | keine Spielstandverluste (versionierte Speicherstände, automatische Sicherung, Steam Cloud), Absturzrate < 1 pro 20 Spielstunden |
| Vollständig lokalisiert | 0 gemischtsprachige Texte im Release (automatischer Test auf fehlende Schlüssel) |
| Zugänglich | Textgröße, Farbenblind-Modi, Tastenbelegung frei, Controller |
| Fair | kein Pay-to-win, keine Zufallskisten; Preismodell siehe 12 |
Diese Ziele ersetzen Werbeaussagen: Wir sagen erst „besser“, wenn wir es messen.

## 11. Technik *(Vorschlag)*
- **Godot 4** (Entscheidung B32), Code GDScript (oder C# bei Bedarf), Regeln und Wirtschaft in einem **eigenständigen, deterministischen Regelkern** (Daten in JSON, Seed pro Spiel), der ohne Grafik testbar ist: gleiche Eingaben ergeben gleichen Verlauf (Replay-Tests), Regelversion im Speicherstand.
- Speicherstände: Format versioniert, Migration, automatische Sicherung (mehrere Generationen), Prüfsumme. Gleiche Prinzipien wie `docs/BACKUP_AND_RESTORE.md` im MMORPG-Projekt.
- Autos als Daten + wenige modulare 3D-Karosserien mit Farb-/Teilvarianten (statt hunderter Einzelmodelle), Performance-Budgets je Szene.
- Zufall nur über den Seed; Ereignisse nachvollziehbar protokolliert (Debug-Protokoll).
- Mod-Möglichkeit (Fahrzeug- und Kundenlisten als Daten) als späteres Ziel.

## 12. Geschäftsmodell *(Entscheidung offen, Vorschlag)*
Einmalkauf (Platzhalter 14,99–19,99 €), keine Mikrotransaktionen. Inhaltserweiterungen (Fahrzeugpakete) nur gegen echte neue Inhalte, **kostenlose große Updates** als Differenzierung zur DLC-Praxis der Vorbilder. Steam-Gebühr (ca. 100 $ pro Spiel) trägt der Inhaber. KI-Einsatz bei sichtbaren Inhalten (Bilder, Ton, Texte) wird bei Steam angegeben.

## 13. Recht und Marken
Erfundene Marken und Modellnamen, eigene Karosserieformen; keine zu nahe Anlehnung an echte Logos, Grills, Karosserielinien. Eigene Prüfung vor Veröffentlichung (kein Rechtsrat). Lizenzliste für alle Assets (CC0/gekauft/selbst/KI mit Kennzeichnung).

## 14. Offen – hier fehlt dein Wissen (bitte ausfüllen, die Antwort ändert das Konzept)
Wenn du nichts sagst, gilt der Standardvorschlag.
1. **Was läuft in den Vorbildern falsch?** (Stichpunkte: Technik, Wirtschaft, Spielgefühl, Inhalte, Mehrspieler, Preis.) *Ohne Antwort: Annahmen aus Abschnitt 2.*
2. **Wie wichtig ist freies Fahren?** (Standard: Variante A, Fahren nur als Probefahrt.)
3. **Wie realistisch soll die Wirtschaft sein?** (Standard: nachvollziehbar, nicht mit echten Börsendaten.)
4. **Ist Mehrspieler Pflicht zum Start?** (Standard: nein, später.)
5. **Betrug und Grauzone** als Spielstil gewollt? (Standard: ja, mit Risiko.)
6. **Preis und DLC-Politik**? (Standard: Einmalkauf, kostenlose Updates.)
7. **Zielstil der Optik** (stilisiert/realistisch)? (Standard: stilisiert.)
8. **Name** des Spiels? (Standard: Arbeitstitel „Autohaus“.)
9. **Mehr als Autos?** (Motorräder, Boote, Oldtimer als spätere Erweiterung.)

## 15. Meilensteine
- **M0 Konzept:** dieses Dokument, Entscheidungen aus 14, Datenmodell, Regelentwurf (Dokumentstand).
- **M1 Regelkern:** Fahrzeuge, Markt, Einkauf, Reparatur, Verkauf, Tagesablauf als testbarer Kern mit Konsolen-/Browser-Prototyp (Platzhalter-Optik), Replay-Tests, Bots für Balance.
- **M2 Spielbarer Kern in Godot:** Hof-Ansicht, Menüs, Kundengespräche, Speichern/Laden, Onboarding.
- **M3 Tiefe:** Historie und Betrug, Mitarbeiter, Ausbau, Ereignisse, Finanzierung.
- **M4 Vertical Slice:** Optik, Ton, Lokalisierung, Steam-Seite mit Trailer, **Wunschlisten-Test** (Datenbasis für die Entscheidung, ob weitergebaut wird).
- **M5 Early Access / Demo:** Steam-Demo, Feedbackschleife, Leistungsmessung, Fehlerbehebung.
- **M6 Release.**
Nach M1 und M4 gibt es jeweils eine **Entscheidungsstelle**: weitermachen, ändern oder stoppen, nach Messwerten (Tester-Rückmeldung, Wunschlisten).

## 16. Risiken
| Risiko | Gegenmaßnahme |
|---|---|
| Markt voll, Klone | klares Alleinstellungsmerkmal (Historie, Verhandlung, Markt), früher Wunschlisten-Test |
| Umfang (Autos, 3D) | modulare Fahrzeuge, Verwaltungsansicht, Platzhalter zuerst |
| Wirtschaft kippt (Inflation, Exploits) | Bot-Simulationen, Deckel, Senken, Replay-Tests (wie im MMORPG-Projekt) |
| Rechtliche Nähe zu echten Marken | eigene Formen/Namen, Prüfung |
| Lag/Instabilität wie bei Vorbildern | Performance-Budget ab M2, Messungen je Meilenstein |
| Alleinentwicklung/KI-Qualität | kleine Etappen, automatische Tests, ehrliche Berichte |
| Steam-Erfolg ungewiss | Datenbasierte Entscheidungsstellen, Geld/Aufwand begrenzen |

## 17. Entscheidungsprotokoll
| Nr | Entscheidung | Status |
|---|---|---|
| A1 | Autohaus-Spiel für Steam als nächstes Projekt | bestätigt (Inhaber, 2026-11-27) |
| A2 | Prototyp mit Platzhalter-Optik, spielbarer Kern zuerst | bestätigt (Inhaber, 2026-11-27) |
| A3 | Godot 4 | übernommen (B32 MMORPG-Projekt) |
| A4 | Erfundene Marken | bestätigt (Inhaber) |
| A5 | Verwaltungsansicht statt offener Welt als Startvariante | Vorschlag (Claude) |
| A6 | Fahrzeughistorie als Kernmerkmal | Vorschlag (Claude) |
| A7 | Einzelspieler zuerst, Mehrspieler später | Vorschlag (Claude) |
| A8 | Einmalkauf, kostenlose große Updates | Vorschlag (Claude), offen |
