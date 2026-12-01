# Kapitel K9 – Einkauf, Inspektion und Mängeldiagnose

**Stand:** 2026-11-27 · **Regelversion:** `autohaus_regeln_v1` · **Daten:** `daten/inspektion.json`
**Prüfung:** `tools/validate_inspektion.py`, Tests `tools/test_validate_inspektion.py`
**Kanon-Ergänzungen:** `daten/kanon_vorschlaege/k9_einkauf_inspektion.json`

**Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`)*. Bestätigt durch den Projektinhaber sind
nur die Vorgaben V1 bis V9 in `docs/INHABER-VORGABEN.md`. **Alle Zahlen in diesem Kapitel sind
Platzhalter.** Jede nennt ihre Herkunft: *belegt* (Quelle aus R1, R2, R11, R12 oder eigener WebSearch
vom 2026-11-27), *abgeleitet* (aus `daten/fahrzeuge.json` oder `daten/preismodell.json` gerechnet) oder
*Schätzung* – und dann steht das Wort da.

---

## 1. Worum es in diesem Kapitel geht

Hier entscheidet sich das Geschäft. Wer gut einkauft, hat die Marge schon verdient, bevor der erste Kunde den Hof betritt; wer schlecht einkauft, kann sie im Verkauf nicht mehr zurückholen. Darum ist der Einkauf im Spiel kein Menü mit einem Kaufknopf, sondern das Teilsystem mit der höchsten Dichte an Entscheidungen.

**Der Vorsprung vor den Vorbildern in einem Satz:** Dort wird ein Auto angeklickt, der Zustand steht
als Zahl daneben, und man kauft oder nicht. Hier **liest** man ein Auto – und das Lesen ist eine Fähigkeit, die wächst.

Drei Regeln, aus denen alles andere folgt:

1. **Kein Würfel über den Mangel, nur Unsicherheit über das Wissen.** Welche Mängel ein Fahrzeug hat,
   wird einmal bei seiner Erzeugung aus dem Seed festgelegt (`daten/fahrzeuge.json`,
   `wahrscheinlichkeit_lesart`). Ab dann ist es ein feststehender Gegenstand. Unsicher ist nur, was
   **der Spieler** davon weiß. Jede Prüfung verschiebt diese Grenze – nie den Gegenstand.
2. **Jeder Mangel hat eine Hinweiskette.** Zu jeder der 42 Mangelarten gehören drei Hinweise
   mit Art (sichtbar, hörbar, Geruch, Fahrverhalten, im Papier, messbar, tastbar), mit dem Prüfschritt,
   in dem sie auftauchen, und mit einer Erkennbarkeit. Wer die Kette kennt, findet den Mangel – ohne
   Glück. Das ist die verbindliche Fairnessregel aus R2 §20.4, hier auf jeden Einzelmangel ausgedehnt.
3. **Prüfen kostet, und die Rechnung ist sichtbar.** Zeit, Geld, Wegstrecke. Vollständige Prüfung ist
   bei einem 1.000-Euro-Auto Unsinn (595 Euro, also 59,5 Prozent des Fahrzeugwerts) und bei einem
   40.000-Euro-Auto selbstverständlich (1,5 Prozent). Diese Abwägung ist das Spiel, nicht das Hindernis
   davor.

**Was dieses Kapitel nicht festlegt:** Was ein konkretes Fahrzeug am Stichtag wert ist (→ K1,
`daten/preismodell.json`), wie die Verhandlung über den Preis abläuft (→ K2), was die Werkstatt aus
einem Befund macht (→ K6/K7), welche Erfolge es gibt (→ K3).

### 1.1 Die Dateien dieses Kapitels

| Datei | Inhalt |
|---|---|
| `daten/inspektion.json` | 15 Prüfschritte, 3 Prüfroutinen, 42 Mangelarten mit 126 Hinweisen, 6 Betrugsmuster, 12 Einkaufsquellen, 20 Anzeigenfloskeln, Prüfgrenzen, Auktionssystem, Meisterschaftsstufen |
| `tools/validate_inspektion.py` | Prüfer: IDs, Kanon-Verweise, Abgleich mit `fahrzeuge.json` und `preismodell.json`, Fairnessregeln, Prozentwerte, Prüfgrenzen-Nachrechnung |
| `tools/test_validate_inspektion.py` | 93 Tests, davon 72 mit absichtlich eingebautem Fehler |
| `daten/kanon_vorschlaege/k9_einkauf_inspektion.json` | 11 neue Ereignisse, 18 neue Statistiken, 3 neue Einkaufsquellen, 1 neue Statistik-Einheit – Begründung je Eintrag in Abschnitt 16 |

```
cd /home/user/MMO/Autohaus
python3 tools/validate_inspektion.py            # Prüfung mit Tabellen, Exit 0 = in Ordnung
python3 tools/validate_inspektion.py --streng   # Warnungen zählen wie Fehler
python3 -m unittest tools.test_validate_inspektion
```

**Am 2026-11-27 wirklich ausgeführt** (nicht behauptet, sondern gelaufen): `validate_inspektion.py`
meldet `0 Fehler – IN ORDNUNG`, die Testsuite `Ran 93 tests – OK`. Die beiden Hinweise des Prüfers
sind Absicht: sie sagen, dass vollständige Prüfung bei 1.000 und 3.000 Euro Fahrzeugwert
unwirtschaftlich ist – genau die Lehre aus Abschnitt 9. Die eine Warnung betrifft eine fremde Datei;
der genaue Stand steht in Abschnitt 19.

---

## 2. Die Einkaufsquellen

Zwölf Quellen, jede mit eigenem Entscheidungsproblem. Die Spalte **Preisfaktor** ist ein Faktor auf
den Marktwert aus K1 (`marktwert`), abgeleitet aus `preismodell.json`
(`einkauf.abschlag_erwartet`, Mitte = 1 − Abschlag, Breite = Streuung 0,10). Die Spalte **Risiko** ist
ein Faktor auf die Mangelwahrscheinlichkeit des Katalogs, **verdeckt** der Anteil der Mängel, die ohne
den passenden Prüfschritt nicht einmal als Hinweis auftauchen.

| Quelle | Preisfaktor | Risiko | verdeckt | Auswahl/Marktwoche | Zeit | Freischaltung |
|---|---|---|---|---|---|---|
| Privatinserat | 0,68–0,88 | 1,00 | 35 % | 6–30 | 60–150 min | von Anfang an |
| Zeitungsanzeige | 0,55–0,90 | 1,15 | 55 % | 1–5 | 70–170 min | von Anfang an |
| Händlerauktion | 0,68–0,88 | 1,10 | 45 % | 4–46 | 180–300 min | Rang *Kleinhändler* |
| Onlineauktion | 0,62–0,88 | 1,25 | 70 % | 10–60 | 20–40 min | Rang *Kleinhändler* |
| Insolvenzposten | 0,58–0,78 | 1,30 | 60 % | 0–3 | 120–240 min | Ruf in der Branche |
| Behördenverkauf | 0,61–0,81 | 0,90 | 30 % | 0–4 | 90–180 min | von Anfang an |
| Leasingrücklauf | 0,72–0,92 | 0,75 | 20 % | 0–12 | 60–120 min | Rang *Fachhändler* |
| Händlerkollege | 0,79–0,99 | 0,85 | 25 % | 0–6 | 30–60 min | Ruf in der Branche ab 3 |
| Import | 0,70–0,90 | 1,35 | 65 % | 2–20 | 120–300 min | Zertifikat *Importhandel* |
| Inzahlungnahme | 0,61–0,81 | 1,00 | 30 % | 0–5 | 20–45 min | aus Verkaufsgesprächen (K2) |
| Nachlass | 0,63–0,83 | 1,20 | 40 % | 0–2 | 90–200 min | Ruf in der Nachbarschaft |
| Tipp aus dem Bekanntenkreis | 0,62–0,82 | 0,80 | 15 % | 0–2 | 40–90 min | Beziehungsstufe 2 (K5) |

> **V8-Kalibrierung 2026-11-28:** Die Preisfaktoren der Quellen mit K1-Bezug sind nachgezogen. K1 hat alle Angebotsabschläge mit 0,9 multipliziert, weil der Händler nach V8 im Schnitt 10 bis 18 Prozent Spanne erzielt und nicht 30 Prozent. Die Mitte jedes Bands ist 1 minus K1-Abschlag, die Breite unverändert. Zeitungsanzeige, Onlineauktion und Bekanntenkreis haben keinen K1-Wert und bleiben, wie sie sind.

### 2.1 Privatinserat

**Ablauf:** Marktliste am Morgen → Anzeige lesen → anfragen → Termin vereinbaren → hinfahren → besichtigen → verhandeln (K2) → kaufen oder liegen lassen. **Zeit:** 60 bis 150 Minuten je Fahrzeug mit Wegzeit. **Freischaltung:** von Anfang an.
**Preisniveau:** 15 bis 35 Prozent unter Händlerverkauf (R2 §9, R1 §5.3). Unter 9.000 Euro Marktwert fällt der Faktor steiler, weil Prüfung, Transport, Gewährleistungsrücklage und Fläche bei einem 3.000-Euro-Auto fast dasselbe kosten wie bei einem 30.000-Euro-Auto (K1 `kleinbetrag_abschlag_max`; belegter Einzelpunkt: bei 3.000-Euro-Fahrzeugen bietet der Händler oft nur rund die Hälfte, R2 §9).
**Risiko und Fallen:** mittel, aber breit gestreut – vom gepflegten Erstbesitz bis zum Blender. Der sture Verkäufer mit dem Portalpreis (Kanon `sturer_privatverkaeufer`); der Händler, der als Privatmann auftritt, um die Gewährleistung loszuwerden (Abschnitt 7.5); das vorgewärmte Auto, das den Kaltstart verschweigt.

### 2.2 Zeitungsanzeige

**Ablauf:** wie Privatinserat, aber die Anzeige hat vier Zeilen und kein Foto. Der Informationsmangel **ist** die Mechanik: Man fährt hin und sieht erst dort, was man hat – dafür steht man allein davor. **Zeit:** 70 bis 170 Minuten. **Freischaltung:** von Anfang an, die Quelle für Spieler ohne Rang und ohne Geld.
**Preisniveau:** breiteste Streuung aller Quellen (0,55 bis 0,90), weil weder Verkäufer noch Käufer einen Portalpreis vor sich haben. *Schätzung (Claude); keine Quelle nennt Zahlen für Printanzeigen.*
**Risiko und Fallen:** Faktor 1,15, verdeckter Anteil 55 Prozent, dazu Fahrtwege ins Leere. Darum zählt hier die Fähigkeit, am Telefon die drei richtigen Fragen zu stellen (Prüfschritt `nachfrage_telefon`), mehr als überall sonst.

### 2.3 Händlerauktion

**Ablauf:** Besichtigungstag → Limit setzen → Saal → Gebote → Zuschlag → Kommission und Transport; ausführlich in Abschnitt 10. **Zeit:** 180 bis 300 Minuten, ein halber Spieltag für mehrere Fahrzeuge – die Halle liegt nach Kanon in Lindhafen, zwei Fahrstunden entfernt. **Freischaltung:** Rang *Kleinhändler* und Gewerbenachweis.
**Preisniveau:** 0,66 bis 0,86. Die Händlerauktion ist der Ort, an dem Händler zum Händlereinkaufspreis kaufen (R2 §9: Schwacke nennt genau diesen Preis neben dem Händlerverkaufspreis) – veröffentlicht ist der Abstand nicht, die 24 Prozent sind K1s Festlegung innerhalb der belegten Bandbreite.
**Risiko und Fallen:** keine Probefahrt, dafür Besichtigung (Faktor 1,10). Der Zuschlag ist nicht der Einkaufspreis: 250 Euro Kommission plus 1 Prozent (R2 §11, Quelle 66) und Transport kommen obendrauf; wer mit dem Zuschlag kalkuliert, rechnet bei einem 6.000-Euro-Fahrzeug um rund 5 Prozent falsch.

### 2.4 Onlineauktion

**Ablauf:** Liste mit Zustandsbericht und Fotos → Blindgebot oder Sofortkauf → Transport. **Keine Besichtigung** – ein anderes Entscheidungsproblem als die Saalauktion, deshalb eine eigene Quelle (belegt: Blind Bid bei AUTOproff und Carwow, R2 §11 Quelle 69). **Zeit:** 20 bis 40 Minuten, die schnellste Quelle des Spiels. **Freischaltung:** Rang *Kleinhändler*.
**Preisniveau:** 0,62 bis 0,88, im Mittel wie die Saalauktion – man bezahlt die Unkenntnis nicht im Preis, sondern im Risiko.
**Risiko und Fallen:** höchster verdeckter Anteil nach dem Import (70 Prozent); der Zustandsbericht des Anbieters nennt nie alles. Wer den Grenzpreis aus K1 ohne Abschlag für Unwissen übernimmt, verliert über viele Käufe zuverlässig Geld (Rechenbeispiel in Abschnitt 10.3).

### 2.5 Insolvenzposten (Konkursverwertung)

**Ablauf:** Hinweis über den Ruf in der Branche → Kontakt zum Insolvenzverwalter (Figur aus der Weltbibel) → ein Besichtigungstermin → Angebot auf den **Posten**, nicht auf das Einzelfahrzeug. **Zeit:** 120 bis 240 Minuten. **Freischaltung:** Ruf in der Branche.
**Preisniveau:** niedrigster Faktor aller Quellen (0,58 bis 0,78; K1-Abschlag 0,324 nach der V8-Kalibrierung vom 2026-11-28, vorher 0,36).
**Risiko und Fallen:** Faktor 1,30, Verkauf wie besehen, keine Gewährleistung, Historie oft unvollständig. Man kauft auch die zwei Autos mit, die niemand will – Kapitalbindung für Fahrzeuge, die man nie wollte. Und „Fahrzeuge aus Insolvenzmasse" ist eine belegte **Betrugsmasche**, teils mit vorgetäuschten Anwaltskanzleien (R2 §17, Quelle 104): Der echte Posten hat einen namentlich bekannten Verwalter und einen Besichtigungstermin, das Scheinangebot hat beides nicht.

### 2.6 Behördenverkauf

**Ablauf:** feste Termine, feste Verfahren, kein Verhandeln – Gebot abgeben oder nicht. **Zeit:** 90 bis 180 Minuten. **Freischaltung:** von Anfang an, aber nur zu den Terminen.
**Preisniveau:** 0,58 bis 0,78.
**Risiko und Fallen:** niedrigster Mängelfaktor nach Leasing und Bekanntenkreis (0,90), weil Dienstfahrzeuge nach Plan gewartet werden und das Wartungsheft vollständig ist. Die Falle ist die hohe Laufleistung: Die Rechnung geht nur auf, wenn man die Zielgruppe kennt (Pendler, Handwerk) und die Standzeit im Griff hat.

### 2.7 Leasingrücklauf

**Ablauf:** Posten junger Fahrzeuge mit Rückgabeprotokoll, feste Preise, Besichtigung am Standort. **Zeit:** 60 bis 120 Minuten. **Freischaltung:** Rang *Fachhändler* und Liquiditätsnachweis.
**Preisniveau:** 0,70 bis 0,90 – die kleinste Spanne nach dem Händlerkollegen.
**Risiko und Fallen:** niedrigster Mängelfaktor (0,75), lückenlose Historie, nur 20 Prozent verdeckt. Die Falle ist die **Liquidität**: Drei Leasingrückläufer binden mehr Kapital, als ein kleiner Hof tragen kann – und die Verlustbedingung des Spiels ist nicht zu wenig Umsatz, sondern zu wenig Liquidität (R2 §19, belegte Insolvenzfälle).

### 2.8 Händlerkollege

**Ablauf:** Anruf, Besichtigung, Handschlag. **Zeit:** 30 bis 60 Minuten. **Freischaltung:** Ruf in der Branche ab Stufe 3.
**Preisniveau:** 0,78 bis 0,98 – fast kein Abschlag, der Kollege kennt den Marktwert genauso gut. Besonderheit: Regelbesteuerung mit Vorsteuerabzug möglich (K1 `steuern.regelbesteuerung_moeglich_bei`), der einzige Einkaufsweg mit anderer Steuerrechnung.
**Risiko und Fallen:** Spanne klein, Risiko klein (Faktor 0,85). Gut für Liquidität und Standzeit, schlecht für Rendite: Wer nur hier kauft, überlebt – und wächst nie.

### 2.9 Import

**Ablauf:** Vermittler → Fahrzeug aus Fotos wählen → COC ja oder nein → Transport → Prüfung → Zulassung. Ein Schalter mit drei Folgen (Prüfkosten, Zeitverlust, Durchfallrisiko), kein Zollformular (R2 §12, bewusste Spielvereinfachung). **Zeit:** 120 bis 300 Minuten. **Freischaltung:** Zertifikat *Importhandel*.
**Preisniveau:** 0,68 bis 0,88; Nebenkosten 150 Euro mit COC, 350 Euro ohne (K1 `nebenkosten`), Transport 100 Euro selbst oder ab 400 Euro per Dienstleister.
**Risiko und Fallen:** höchster Faktor (1,35), 65 Prozent verdeckt. **Es fehlen genau die zwei Gegenproben, die im Inland gegen Tachobetrug wirken** – deutsche HU-Kilometerstände und deutsche Werkstattbelege. Darum trägt der Import die höchste Tachomanipulationsrate (16 Prozent; *Schätzung*, aufbauend auf K1s 12 Prozent beim Privatinserat).

### 2.10 Inzahlungnahme

**Ablauf:** Teil des Verkaufsgesprächs (K2) – der Kunde fährt vor, man prüft auf dem eigenen Hof, nennt einen Preis und rechnet ihn gegen den Verkaufspreis des neuen Fahrzeugs. **Zeit:** 20 bis 45 Minuten. **Freischaltung:** ergibt sich aus dem Verkauf.
**Preisniveau:** 0,58 bis 0,78, unter 9.000 Euro steiler fallend. Besonderheit: der bequemste Prüfort des Spiels – eigene Hebebühne, eigenes Diagnosegerät, eigene Zeit. Die Prüfkosten sind hier am niedrigsten, also lohnt gründliche Prüfung am ehesten.
**Risiko und Fallen:** Zwei Preise in einem Gespräch. Wer zu viel anrechnet, verschenkt die Marge am Neuverkauf – und merkt es erst in der Monatsabrechnung. Jeder vierte Händler hat Probleme bei der Preisfindung (R2 §9, belegt); im Spiel ist das eine eigene Fehlerquelle, keine Hintergrundzahl.

### 2.11 Nachlass

**Ablauf:** Hinweis über Nachbarschaft oder Bekanntenkreis → Garage → Papiere im Karton → ein Erbe, der das Fahrzeug nicht kennt. **Zeit:** 90 bis 200 Minuten. **Freischaltung:** Ruf in der Nachbarschaft oder ein Tipp.
**Preisniveau:** 0,60 bis 0,80.
**Risiko und Fallen:** Faktor 1,20, vor allem wegen **Standschäden** – Stehen schadet dem Auto: Reifen nutzen einseitig ab, das Fahrwerk setzt sich, Benzinmotoren rosten von innen (AutoBild, WebSearch 2026-11-27). „Stand acht Jahre abgemeldet in der Garage" ist also kein Pluspunkt. Dazu Gelegenheit und Verantwortung zugleich: Der Erbe weiß nicht, was er hat; das Spiel bietet beide Wege an und merkt sich, welchen man geht (Rufachsen *Käufer* und Nachbarschaft).

### 2.12 Tipp aus dem Bekanntenkreis

**Ablauf:** Eine Figur aus dem Privatleben (K5) erzählt von einem Auto – kein Inserat, keine Konkurrenz, Vorgeschichte aus erster Hand. **Zeit:** 40 bis 90 Minuten. **Freischaltung:** Beziehungsstufe 2 zu einer Figur; diese Quelle hängt am Privatleben, nicht am Geld – die Verbindung, die V5 verlangt und die beim Vorbild vollständig fehlt.
**Preisniveau:** 0,62 bis 0,82.
**Risiko und Fallen:** niedrigster Faktor (0,80) und nur 15 Prozent verdeckt, weil jemand die ganze Geschichte des Fahrzeugs kennt. Die Falle liegt nicht am Auto, sondern am Verhältnis: Wer den Bekannten hart drückt, verliert die Quelle. *Eigene Quelle (Vorschlag Claude)*, getragen von R4 (Personenketten) und R9 M16 (Fundliste mit Hinweisen statt Würfeln).

---

## 3. Die Anzeige als Informationsquelle: zwanzig Floskeln und was sie bedeuten

Die Anzeige kostet nichts und entscheidet, welche Besichtigung sich lohnt. Im Spiel ist sie kein
Datenblatt, sondern ein Text mit Lücken: Pflichtangaben, Fotos, Formulierungen – und das, was nicht
dasteht.

**Mechanik:** Der Spieler markiert Formulierungen als Warnzeichen (Ereignis
`warnzeichen_im_inserat_erkannt`). Bei der Besichtigung löst das Spiel auf, ob das Warnzeichen
zutraf (Statistik `warnzeichen_treffer_quote`). Nur markierte Floskeln zählen – Hinterherwissen gibt
nichts. Das ist bewusstes Üben nach R8: Vorhersage, dann Rückmeldung.

**Belegstärke:** A = Rechtsprechung oder Behörde · B = Fachpresse, Verband oder Automobilclub ·
C = Ratgeber · **S = Schätzung ohne Quelle, ausdrücklich benannt**. Quellenangaben im Langtext stehen
in `daten/inspektion.json` je Eintrag.

| Floskel | Was sie wirklich heißt | Beleg |
|---|---|---|
| „Bastlerfahrzeug" | Soll die Haftung ausschließen. Gerichte lesen das Wort gegen den Rest der Anzeige: Wer ein fahrbereites Auto beschreibt und es „Bastlerfahrzeug" nennt, schließt die Haftung **nicht** aus. Bei sehr niedrigem Preis darf man dagegen auf erhebliche Mängel schließen. | **A** – OLG München, 20 Jahre altes Fahrzeug für 10.500 € |
| „Zum Ausschlachten", „Schrottwagen", „ohne Garantie" | Vertragsformeln gegen die Mängelhaftung. Meist heißt es wirklich: nur noch Teilespender. | **B** – Europäisches Verbraucherzentrum |
| „Gekauft wie gesehen" | Schließt nur Mängel aus, die bei üblicher Besichtigung erkennbar waren. Versteckte Mängel bleiben beim Verkäufer; bei arglistigem Verschweigen hilft die Klausel ihm gar nicht. | **C** + R11 §8 |
| „Kilometerstand laut Tacho / abgelesen" | Der Verkäufer sagt zu, dass die Zahl **auf dem Tacho steht** – nicht, dass sie stimmt. Genau dafür ist die Formulierung da. | **B** – ADAC |
| „Scheckheftgepflegt" | Erlaubt nur, wenn alle Wartungen nach Herstellervorgabe erfolgt sind und keine Inspektion fehlt. Heißt nicht, dass alle fälligen Arbeiten gemacht wurden. Fehlt beim Händlerkauf das Original-Scheckheft, muss er darauf hinweisen. Gefälschte Hefte sind ein bekannter Trick. | **B** – ADAC, Bußgeldkatalog |
| „Patina" | Bei echten Klassikern ein Pluspunkt – inzwischen ein missbrauchter Begriff: oft wird Verschleiß als Charme verkauft. | **B** – Dekra-Sachverständiger in AutoBild: „Auch der Begriff Patina wird inzwischen missbraucht" |
| „Stand x Jahre abgemeldet in der Garage" | Klingt beruhigend, ist das Gegenteil: Reifen nutzen einseitig ab, das Fahrwerk setzt sich, Benzinmotoren rosten von innen. | **B** – AutoBild |
| „Fahrzeug steht noch in …, Versand per Spedition" | Das Auto ist nicht dort, wo die Anzeige steht. Ehrlich: Transportkosten. Unehrlich: der Vorwand, der die Besichtigung verhindert. | **B** – AutoBild, dpa/tmn über ADAC |
| „TÜV sollte kein Problem sein", „fahrbereit" | Eine Aussage ohne Prüfung. Rund jedes fünfte Fahrzeug fällt mit erheblichen Mängeln durch. | **C** + R2 §6 (20 % Durchfallquote, belegt) |
| „Läuft einwandfrei", „gepflegter Zustand" | Bewertung ohne Belege. Käuferratgeber empfehlen ausdrücklich Misstrauen, wenn keine Servicehistorie dabei ist. | **B** – R11 §8 |
| „Das ist bei diesen Modellen immer so" | Floskel als Antwort auf eine konkrete Frage – vom ADAC ausdrücklich als Warnzeichen genannt, ebenso der Drang zur schnellen Entscheidung. | **B** – ADAC |
| „Der wurde ein paar Tage nicht gefahren" | Die Standardausrede für schlechtes Anspringen. | **B** – ADAC-Checkliste |
| „Unfallfrei laut Vorbesitzer" | Eine Zusicherung, die niemandem gehört. „Unfallfrei" muss schriftlich in den Vertrag; ein Pauschalhinweis wirkt nicht. | **A** – R2 §2, §20.3 |
| „Preis weit unter Markt", „Schnäppchen, nur schnell" | Das klarste Betrugszeichen im Markt. Zu gut, um wahr zu sein, ist meistens Betrug – häufig mit Reservierungsgebühr. | **B** – ADAC, R2 §17 |
| „Zahlung über Treuhandkonto", „Reservierungsgebühr" | Gilt als **sicheres** Betrugszeichen. Vorkasse heißt: gezahlt, nicht geliefert, Geld weg. | **A** – R2 §17 Quelle 105 |
| „Fahrzeug aus Insolvenzmasse" | Als Rahmen für Scheinangebote belegt, teils mit vorgetäuschten Anwaltskanzleien. Echte Posten laufen über einen namentlich bekannten Verwalter mit Besichtigungstermin. | **B** – R2 §17 Quelle 104 |
| „Verkauf im Auftrag / für einen Bekannten" | Der Verkäufer steht nicht im Brief. Kann harmlos sein – oder der Versuch eines Gewerbetreibenden, die Gewährleistung zu vermeiden. Prüfbar in einem Schritt. | **S** – keine Quelle gefunden (Suche 2026-11-27 ohne Treffer); Einordnung aus R11 §8 |
| „Alle Papiere vorhanden" (und auffällig neu) | Papiere, die für ein älteres Auto zu neu aussehen oder Schreibfehler enthalten, sind ein Warnsignal; Ausweis des Verkäufers und beide Schlüssel gehören dazu. | **C** – carVertical |
| „Liebhaberfahrzeug / Liebhaberstück" | Soll Preis und Zustand rechtfertigen, sagt aber nichts Nachprüfbares. Es gilt dieselbe Logik wie beim Bastlerfahrzeug. | **S** – zu diesem Begriff ausdrücklich **keine** Quelle gefunden |
| „VB / Festpreis / letzter Preis" | „VB" lädt zur Verhandlung ein; „Festpreis" ist eine Position, kein Naturgesetz. Belegt ist nur die Gegenseite: ein Festpreis wirkt, wenn er mit Kosten begründet wird – als Floskel nicht. | **C** – R11 §6 (Einwand E3) |

**Ehrlich zur Quellenlage:** 18 der 20 Floskeln haben eine Quelle (A, B oder C), zwei sind als
Schätzung gekennzeichnet. Die Suche nach „Liebhaberstück" lief ins Leere; das steht so in der Datei,
statt eine Bedeutung zu erfinden. Zwei Seiten (AutoBild-Artikel im Volltext) waren aus dieser Sitzung
nicht erreichbar – die Inhalte stammen aus den Suchzusammenfassungen, nicht aus dem Volltext. Wer das
Kapitel vor Veröffentlichung prüft, sollte die Volltexte nachlesen.

**Spielwirkung:** Jede Floskel hat eine `warnstaerke_prozent` (45 bis 95). Sie steuert, wie stark das
Warnzeichen die Erwartung verschiebt – nicht, ob der Mangel existiert. Eine Anzeige mit „Treuhandkonto"
(95) macht das Fake-Inserat fast sicher; „Liebhaberfahrzeug" (45) ist nur ein Hinweis, genauer zu lesen.

---

## 4. Der Besichtigungsablauf als Spielsystem

Fünfzehn Prüfschritte, vom kostenlosen Anzeigenlesen bis zum Gutachten für 299 Euro. **Kanon-Stufe**
ordnet jeden Schritt einer der fünf Prüfstufen des Kanons zu; „–" heißt Vorfeld oder Zusatzgerät, das
der Kanon nicht als eigene Stufe führt.

| Prüfschritt | Kosten | Zeit | Kanon-Stufe | Zuverlässigkeit | deckt auf |
|---|---|---|---|---|---|
| Anzeige lesen | 0 € | 3 min | – | 55 % | Floskeln, Pflichtangaben, Preislage, Betrugsindizien |
| Nachfrage beim Verkäufer | 0 € | 6 min | – | 45 % | ausweichende Antworten, Weigerungen, Papierlage |
| Sichtprüfung | 0 € | 20 min | Sichtprüfung | 70 % | Karosserie, Lack, Reifen, Bremsen, Innenraum |
| Teppich und Reserveradmulde | 0 € | 10 min | Sichtprüfung | 75 % | Feuchtigkeit, Geruch, Rost an Sitzschienen |
| Kaltstart | 0 € | 5 min | Probefahrt | 65 % | Startverhalten, Rauch, Kettenrasseln, Kontrollleuchten |
| Probefahrt | 0 € | 30 min | Probefahrt | 75 % | Getriebe, Fahrwerk, Bremsen, Motor unter Last |
| Papiere gegeneinander lesen | 0 € | 15 min | – | 80 % | Widersprüche, Lücken, Halterzahl, Rubbelfeld |
| Historienabgleich | 15 € | 10 min | – | 70 % | gemeldete km-Stände, Schadenfälle, Herkunft |
| Lackschichtmessung | 29 € | 15 min | Vollcheck | 90 % | Nachlackierung, Spachtel, Unfallumfang |
| Fehlerspeicher auslesen | 25 € | 15 min | Vollcheck | 85 % | Elektronik, gelöschte Speicher, km aus Steuergeräten |
| Unterbodenprüfung (Hebebühne) | 20 € | 25 min | Technikprüfung | 85 % | Rost, Öl, Bremsleitungen, Schweißnähte |
| Technikprüfung | 49 € | 60 min | Technikprüfung | 85 % | Motor, Getriebe, Fahrwerk, Bremsen mit Befund |
| Hochvoltbatterie prüfen | 69 € | 45 min | Vollcheck | 90 % | Restkapazität, Zellabweichung, Ladehistorie |
| Werkstatt-Vollcheck | 89 € | 150 min | Vollcheck | 92 % | alle neun Baugruppen |
| Gutachten | 299 € | 180 min | Gutachten | 97 % | alles, plus Historie und merkantiler Minderwert |

**Summe:** 595 Euro und 589 Minuten für alle fünfzehn Schritte. Die sieben kostenlosen Schritte
zusammen kosten 89 Minuten und finden den größten Teil – das ist Absicht und in Abschnitt 9
nachgerechnet.

**Kostenanker, belegt (R2 §8):** TÜV Rheinland Proficheck ca. 29,90 €, DEKRA Technik-Check ab 49 €,
TÜV NORD Gebrauchtwagencheck 89 € mit 80 Prüfpunkten und Lackschichtmessung, ADAC Premium bis 299 €.
Die Werte für Technikprüfung, Vollcheck und Gutachten stehen **identisch** in K1
(`preismodell.json`, `einkauf.pruefstufen`); der Prüfer vergleicht sie und meldet jede Abweichung als
Fehler. **Die Dauern sind in keiner Quelle belegt** (R2 §8 nennt das ausdrücklich als Lücke) – sie sind
Schätzung.

### 4.1 Vier Regeln, die aus den Prüfschritten ein Spiel machen

1. **„Nicht geprüft" ist nicht „nicht gefunden".** Die Fahrzeugkarte zeigt je Baugruppe drei Zustände:
   *geprüft und ohne Befund*, *geprüft mit Befund*, *nicht geprüft*. Das Vorbild zeigt eine
   Zustandszahl; wir zeigen, woher sie kommt – und wo sie fehlt.
2. **Bedingungen zählen.** Bei Dunkelheit oder Regen verliert die Sichtprüfung 20 Prozentpunkte
   Erkennbarkeit, bei Tageslicht und trockenem Wetter gewinnt sie 10 (R11 §8, belegte Empfehlung). Der
   Kaltstart ist nur am Morgen möglich: wer nachmittags kommt, hat ihn verschenkt. Erschöpfung (Kanon
   `erholungszustaende`) kostet 10 bis 20 Punkte – die **einzige** Stelle, an der das Privatleben in
   die Diagnose wirkt (K5 `privatleben_wirkung`).
3. **Reihenfolge ist eine Entscheidung.** Erst die kostenlosen Schritte, dann die Entscheidung, ob sich
   Geld lohnt. Wer das Gutachten vor der Sichtprüfung bestellt, hat 299 Euro für eine Information
   bezahlt, die er umsonst bekommen hätte.
4. **Abbruch ist erlaubt.** Jede Prüfung lässt sich abbrechen, bezahlt wird, was gelaufen ist. Kein
   Pflichtweg über den Hof, kein Fortschrittsbalken ohne Entscheidung (R10 §K.1).

---

## 5. Mängeldiagnose als lernbares Können

**42 Mangelarten, 126 Hinweise.** Die Mangelarten deckeln sich genau mit dem Fahrzeugkatalog: alle 39
Paare aus `daten/fahrzeuge.json` sind erfasst, dazu drei weitere, die der Kanon nennt und noch kein
Modell führt (Spaltmaßabweichung, Unfallspuren, Getriebeölverlust), und der Hochvolt-Fall aus den
`zusatz_maengel`. Der Prüfer erzwingt diese Deckung in beide Richtungen.

| Baugruppe | Mangelarten | Hinweise | Modelle im Katalog | Reparatur von | bis | HU-relevant |
|---|---|---|---|---|---|---|
| Bremsen | 4 | 12 | 43 | 160 € | 4.800 € | 4 |
| Elektrik | 6 | 18 | 74 | 110 € | 19.000 € | 3 |
| Fahrwerk | 4 | 12 | 25 | 160 € | 5.200 € | 3 |
| Getriebe | 4 | 12 | 21 | 280 € | 6.200 € | 1 |
| Innenraum | 5 | 15 | 42 | 70 € | 3.400 € | 0 |
| Karosserie | 5 | 15 | 31 | 0 € | 14.000 € | 2 |
| Lack | 5 | 15 | 23 | 0 € | 2.600 € | 0 |
| Motor | 5 | 15 | 42 | 260 € | 5.600 € | 3 |
| Reifen | 4 | 12 | 19 | 280 € | 3.200 € | 3 |

**Hinweise nach Art:** sichtbar 49 · messbar 24 · im Papier 15 · Fahrverhalten 13 · hörbar 10 ·
tastbar 9 · Geruch 6. Die Verteilung ist Absicht: Der Einstieg geht über die Augen, die Tiefe über
Papier, Gerät und Nase.

### 5.1 Wie eine Hinweiskette aussieht

Drei Beispiele, wörtlich aus `daten/inspektion.json`. Format je Hinweis: *Art · Prüfschritt · Erkennbarkeit*.

**Steuerkette gelängt** (Motor, schwer, Reparatur 950–1.700 €, Wertminderung 8–18 %):
* hörbar · Kaltstart · 70 % – „Metallisches Rasseln in den ersten Sekunden, das mit steigender Drehzahl verschwindet."
* im Papier · Papierprüfung · 40 % – „Problemjahrgang des Modells im Katalog, kein Kettenwechsel in den Rechnungen."
* messbar · Fehlerspeicher · 75 % – „Eingetragene Abweichung der Nockenwellenposition, auch ohne Warnlampe."
* **Lehrsatz (im Spiel sichtbar):** „Die Kette rasselt in den ersten drei Sekunden nach dem Kaltstart – danach schweigt sie. Wer mit warmem Motor prüft, hört nichts."

**Feuchtigkeitsschaden** (Elektrik, schwer, 220–1.900 €, 10–30 %):
* Geruch · Teppich und Reserveradmulde · 75 % – „Muffiger Geruch, der nach wenigen Minuten im geschlossenen Auto stark wird."
* tastbar · Teppich und Reserveradmulde · 80 % – „Dämmung unter dem Teppich feucht, Reserveradmulde mit Schlammrand."
* messbar · Fehlerspeicher · 70 % – „Mehrere nicht zusammenhängende Steuergeräte melden Fehler."
* **Lehrsatz:** „Feuchtigkeit in der Elektrik ist der Hinweis mit der größten Hebelwirkung: dahinter steckt oft ein Wasserschaden."

**Rost am Radlauf** (Karosserie, mittel, 380–5.200 €, 5–15 %):
* sichtbar · Sichtprüfung · 80 % – „Blasen im Lack an der Radlaufkante, Kante blättert."
* tastbar · Sichtprüfung · 70 % – „Hinter dem Radlauf gibt das Blech unter dem Daumen nach."
* sichtbar · Unterbodenprüfung · 90 % – „Von innen ist der wahre Umfang zu sehen, oft dreifach so groß."
* **Lehrsatz:** „Rost am Radlauf blüht von innen. Was außen zwei Zentimeter groß ist, ist innen eine Handfläche."

### 5.2 Wie aus Hinweisen Können wird

Die Anzeigewahrscheinlichkeit eines Hinweises ist
`p_sichtbar = min(97, erkennbarkeit_prozent + diagnosebonus(bauteil) + bedingungsbonus)`:
`erkennbarkeit_prozent` steht am Hinweis (30 bis 92); der `diagnosebonus` kommt aus der
Meisterschaftsleiste *Diagnose* (Stufe 1 bis 5 ergibt 0, 6, 12, 18, 24 Punkte, dazu bis 10 Punkte je
Baugruppe aus der Enzyklopädie – R9 M14: Wissen, das nützt; *Schätzung, in Balancetests zu prüfen*);
der `bedingungsbonus` kommt aus Abschnitt 4.1.

**Wichtig:** Diese Wahrscheinlichkeit entscheidet, ob der Hinweis **angezeigt** wird – nie, ob der
Mangel existiert. Der Spieler wird nicht glücklicher, sondern aufmerksamer. Und er sieht es:

* Nach jeder Besichtigung löst das Spiel auf, wie viele sichtbare Hinweise es gab und wie viele er
  gefunden hat (Ereignis `besichtigung_abgeschlossen`, Statistik `hinweisquote`).
* Übersehene Hinweise werden **nachträglich gezeigt**, mit der Stelle, an der sie gestanden hätten
  (Ereignis `hinweis_uebersehen`) – nicht als Tadel, sondern als Lehrstoff; R9 M10 verlangt
  ausdrücklich informierenden statt belehrenden Ton.
* Wer alle Hinweise einer Baugruppe mindestens einmal **selbst** gefunden hat, hat deren Checkliste
  voll (Ereignis `pruefcheckliste_vervollstaendigt`). Danach zeigt das Spiel diese Hinweise dauerhaft
  an – aus Wissen wird Komfort, nicht Stärke (R9 M37).

### 5.3 Was Können wert ist

*Anfänger, Stufe 1, Regen, erschöpft:* Rost am Radlauf, Hinweis „Blasen im Lack" 80 − 20 − 10 = 50
Prozent. Er kauft ein Auto mit bis zu 5.200 Euro Rostschaden in jedem zweiten Fall blind.
*Erfahren, Stufe 4, Tageslicht, ausgeruht:* 80 + 18 + 10 = 97 Prozent (Deckel). Derselbe Wagen wird
praktisch immer erkannt – in einer kostenlosen Sichtprüfung von 20 Minuten.

Dazwischen liegt kein Zahlenschloss, sondern Übung. Genau das ist der Unterschied zu einer
Zufallsmechanik: Der Anfänger verliert nicht, weil der Würfel schlecht fiel, sondern weil er bei Regen
besichtigt hat, müde war und die Radlaufkante nicht angefasst hat. Alle drei Fehler kann er abstellen.

---

## 6. Die Fairnessregel für Mängel, die man nicht finden kann

Manche Mängel sind vor dem Kauf nicht beweisbar: ein Lagerschaden, der erst unter Last auftritt, ein
Steuergerät, das in drei Wochen ausfällt, Korrosionsfolgen eines Wasserschadens, die sich zeitverzögert
zeigen (belegt: R2 §17 Quelle 99). Ohne Regel wären das Würfel. Mit Regel sind es Lernfälle.

1. **Kein Mangel ohne Vorzeichen.** Jeder Mangel, der nach dem Kauf auftritt, hatte vorher mindestens
   einen wahrnehmbaren Hinweis in der Datei – auch wenn der Mangel selbst nicht nachweisbar war
   (Ereignis `verborgener_mangel_aufgetreten` mit `vorzeichen` und `vorzeichen_erkannt`). Der Prüfer
   erzwingt, dass jede Mangelart mindestens einen Hinweis hat.
2. **Mindestens ein Vorzeichen ist kostenlos wahrnehmbar.** Diagnose und Betrugserkennung dürfen nicht
   am Geldbeutel hängen: Der Prüfer meldet jede Mangelart, deren Hinweise alle Geld kosten, als
   Warnung; bei Betrugsmustern sind zwei kostenlose Hinweise Pflicht (Fehler).
3. **Wer gründlich geprüft hat, zahlt weniger.** Tritt ein verborgener Mangel auf, obwohl die
   zuständige Prüfstufe bezahlt war, trägt die Prüfstelle einen Teil: Das Spiel zieht die Prüfkosten
   vom Schaden ab und senkt die Gewährleistungsrücklage (K1 `gewaehrleistungsrisiko`). Gründlichkeit
   darf sich nicht wie Pech anfühlen.
4. **Kein Rückschlag ohne vorherige Sichtbarkeit, keiner, der Fortschritt löscht** (R8 §H). Ein
   verborgener Mangel kostet Geld und Zeit – nie eine Stufe, nie eine Statistik, nie eine Serie.
5. **Die Auflösung ist immer nachvollziehbar.** Nach jedem verborgenen Mangel zeigt das Spiel die
   Kette: welches Vorzeichen da war, in welchem Schritt es gestanden hätte, was es gekostet hätte.
   Statistik `vorzeichen_erkannt_quote` misst, wie gut der Spieler darin wird.

**Was ausdrücklich nicht passiert:** Es gibt keinen Mangel, der aus dem Nichts entsteht; keine Prüfung,
die zufällig versagt, obwohl sie bezahlt wurde; keinen Hinweis mit Erkennbarkeit 0 (der Prüfer lehnt
das als Fehler ab, Test `test_hinweis_mit_erkennbarkeit_null`).

---

## 7. Betrugserkennung

Sechs Muster. Jedes hat **mindestens drei Hinweise**, davon mindestens zwei in kostenlosen
Prüfschritten und mindestens einen mit 50 Prozent Erkennbarkeit oder mehr, dazu **eine Gegenprobe**
mit mindestens 60 Prozent Sicherheit. Diese vier Bedingungen prüft `validate_inspektion.py` und
lehnt jede Verletzung als Fehler ab – damit ist die Gestaltungsregel aus R2 §20.4 nicht nur
aufgeschrieben, sondern erzwungen.

**Häufigkeit in Prozent der Angebote je Quelle** (Platzhalter; Herkunft je Zeile in der Datei):

| Muster | Privat | Zeitung | Auktion | Online | Inzahl. | Insolv. | Behörde | Leasing | Kollege | Import | Nachlass | Bekannte |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tachomanipulation | 12 | 14 | 2 | 4 | 8 | 3 | 1 | 1 | 3 | **16** | 4 | 2 |
| Unfall verschwiegen | 10 | 11 | 6 | 8 | 9 | 7 | 3 | 4 | 5 | **14** | 5 | 3 |
| Wasserschaden | 3 | 3 | 2 | 5 | 2 | 6 | 1 | 0 | 2 | **9** | 1 | 1 |
| Gefälschte Papiere | 2 | 3 | 0 | 2 | 1 | 1 | 0 | 0 | 1 | **5** | 1 | 0 |
| Strohmann-Händler | 8 | **10** | 0 | 3 | 0 | 2 | 0 | 0 | 0 | 6 | 4 | 1 |
| Scheinangebot/Vorkasse | 5 | 2 | 0 | 7 | 0 | **8** | 0 | 0 | 0 | 10 | 0 | 0 |

**Ehrlich zur unsichersten Zahl des ganzen Kapitels:** Die Tachomanipulationsquote. Die Quellen
reichen von 1,99 Prozent (Stichprobe geprüfter Fahrzeuge) über 11,5 Prozent (Diagnosedaten-Verdacht)
bis rund 30 Prozent (Polizeischätzung von 2011) – Faktor 15 (R1 §2.8). R1 §5.8 schlägt 4 Prozent vor,
R2 §20.4 und K1 setzen 12 Prozent. Dieses Kapitel folgt K1, damit nur **eine** Zahl im Spiel gilt. Sie
bleibt offener Parameter, und sie ist keine Realitätsbehauptung.

### 7.1 Tachomanipulation

**Hinweise:** km-Stand im letzten HU-Bericht höher als am Tacho (Papier, 75 %) · Lenkrad, Pedalgummis und Fahrersitz stärker abgenutzt, als die Laufleistung erklärt (sichtbar, 65 %) · zwei Jahre fehlen im Serviceheft, danach steigt der Stand langsamer als vorher (Papier, 60 %) · ein zweites Steuergerät nennt einen anderen Stand (messbar, 80 %) · auffällig neues Lenkrad in gebrauchtem Innenraum (sichtbar, 45 %).
**Gegenprobe:** HU-Stände, Steuergeräte und Historienabgleich gegeneinander – 40 Euro, 90 Prozent Sicherheit. Drei unabhängige Quellen für denselben Kilometerstand; zwei genügen für den Nachweis, eine allein ist nur ein Verdacht.
**Folgen:** Vor dem Kauf erkannt ablehnen oder zum echten Stand verhandeln; nach dem Kauf fällt der Marktwert auf Faktor 0,8 (K1); selbst verschwiegen Rückgabe, Bußgeld und Ruf bei Käufern und Behörden.
**Belegter Prüfweg:** Abgleich mit Fahrzeughistorie und den bei der HU erfassten Kilometerständen (R2 §17 Quelle 95; HU-Stände seit Mai 2018, R2 §7). Zusätzlich belegt: Lenkrad, Pedale, Fahrersitz und Schaltknauf müssen zum Stand passen (TÜV Nord); moderne Manipulationen betreffen mehrere Steuergeräte gleichzeitig, und **kein Fahrzeug gilt als vollständig manipulationssicher** (ADAC, WebSearch 2026-11-27).

### 7.2 Verschwiegener Unfallschaden

**Hinweise:** ungleiche Spaltmaße auf einer Seite, eine Tür schließt schwerer (sichtbar, 60 %) · Schichtdicke weit über Werkswert an mehreren Nachbarteilen (messbar, 90 %) · Richtspuren oder frische Schweißnaht am Längsträger, Serienschweißpunkte fehlen (sichtbar, 80 %) · im Vertrag nur „unfallfrei laut Vorbesitzer" (Papier, 55 %).
**Gegenprobe:** Lackschichtmessung rundum plus Unterboden – 49 Euro, 92 Prozent. Erst der **Umfang** entscheidet, ob es eine Bagatelle ist (Reparaturkosten unter 750 Euro; Grenzwert ist Schätzung, R2 §20.3) oder ein offenbarungspflichtiger Schaden.
**Folgen:** Preis um den Unfallfaktor verhandeln (K1: 0,92 bis 0,75 je Schwere) oder ablehnen. Nach dem Kauf bleibt ein dauerhafter Abschlag – nicht reparierbar (R2 §20.3). Selbst verschwiegen: das höchste Reklamationsrisiko des Spiels, zweithäufigster Streitgrund der Schiedsstellen (R2 §18).

### 7.3 Hochwasserfahrzeug

**Hinweise:** muffiger Geruch, der im geschlossenen Auto stärker wird (Geruch, 80 %) · feuchte Dämmung, Schlammrand in der Reserveradmulde, Rost an Sitzschienen (tastbar, 85 %) · mehrere elektrische Verbraucher fallen aus – Fensterheber, Spiegel, Türschloss, Infotainment (sichtbar, 65 %) · Fehler in Steuergeräten, die technisch nichts miteinander zu tun haben (messbar, 70 %) · Herkunft aus einer Hochwasserregion, Halterwechsel in Folge (Papier, 55 %).
**Gegenprobe:** Teppich heraus, Reserveradmulde auf, Fehlerspeicher lesen – 25 Euro, 88 Prozent. *Der Verkäufer, der das verweigert, hat die Frage schon beantwortet.*
**Folgen:** Finger weg, außer als bewusster Teileposten; Faktor 0,7 deckt die Spätfolgen nicht. Korrosion, Schimmel und Kontaktfehler zeigen sich 14 bis 60 Tage später – also nach dem Verkauf an den eigenen Kunden. Ein Wasserschaden **muss** beim Verkauf angegeben werden (R2 §17 Quelle 102).

### 7.4 Gefälschte Fahrzeugpapiere

**Hinweise:** Sicherheitsfeld („Rubbelfeld") der ZB II beschädigt oder freigerubbelt (sichtbar, 70 %) · Papiere auffällig neu für ein zehn Jahre altes Auto, Schreibfehler im Formular (sichtbar, 65 %) · Fahrzeugidentnummer am Fahrzeug passt nicht zu den Papieren (sichtbar, 75 %) · zur Fahrzeugidentnummer sind andere Daten gespeichert (Papier, 60 %).
**Gegenprobe:** Nummer am Fahrzeug gegen Papiere, Ausweis gegen ZB II – 15 Euro, 85 Prozent. *Drei Namen müssen zusammenpassen: der am Fahrzeug, der im Papier, der im Ausweis.*
**Folgen:** Im schlimmsten Fall ist das Fahrzeug gestohlen – kein Eigentum, kein Geld, Anzeige. Der härteste Rückschlag des Spiels, und einer mit drei vorab erkennbaren Hinweisen. Belegt: bei Zulassungen wurden seit Anfang 2020 in über 100 Fällen vermeintliche Schnäppchen als gestohlene Fahrzeuge erkannt (dpa/tmn über ADAC, WebSearch 2026-11-27).

### 7.5 Händler als Privatverkäufer (Strohmann)

**Hinweise:** Verkäufer steht nicht in der ZB II, verkauft „für einen Bekannten" (Papier, 75 %) · rote Händlerkennzeichen, mehrere Autos am selben Ort, Werkstattrechnungen auf einen Gewerbenamen (sichtbar, 70 %) · dieselbe Telefonnummer in mehreren Anzeigen (sichtbar, 60 %) · auf die Frage nach dem Namen im Brief kommt eine Erklärung statt einer Antwort (Papier, 55 %).
**Gegenprobe:** Name im Brief gegen Ausweis, Telefonnummer gegen andere Anzeigen – 0 Euro, 80 Prozent.
**Folgen:** Kein Grund zum Abbruch, ein Grund zum Nachrechnen – entweder Gewährleistung verlangen oder den Preis um die Risikorücklage senken. Der Sinn der Masche ist der Gewährleistungsausschluss, den ein Gewerbetreibender nicht hat, ein Privatmann schon (R2 §2). Belegt als Erkennungsmerkmal: rote Kennzeichen, Verkäufer nicht im Brief (R11 §8 Quelle 71).

### 7.6 Scheinangebot mit Vorkasse

**Hinweise:** Preis 40 Prozent und mehr unter vergleichbaren Angeboten (sichtbar, 85 %) · keine Besichtigung möglich, Fahrzeug „steht noch im Ausland", Versand per Spedition (sichtbar, 75 %) · Zahlung auf Treuhand- oder Auslandskonto, Reservierungsgebühr vor der Besichtigung (Papier, 80 %) · nur E-Mail-Kontakt, kein oder falsches Impressum, Fotos aus einer anderen Anzeige (sichtbar, 65 %).
**Gegenprobe:** Besichtigung verlangen, Zahlung erst bei Übergabe – 0 Euro, **100 Prozent**. Die einzige Gegenprobe im Spiel, die sicher wirkt: Wer nicht besichtigen lässt, verkauft nichts. Ohne Vorkasse ist der Schaden null.
**Folgen:** Melden lässt den Betrüger aus der Marktliste verschwinden und hebt den Ruf in der Branche. Bei Zahlung ohne Besichtigung ist das Geld zu 100 Prozent verloren (R2 §20.4) – dieser Rückschlag ist also vollständig vermeidbar. **Der Spieler selbst kann keine Scheinangebote einstellen.** Ausdrückliche Leitplanke.

---

## 8. Die Fahrzeughistorie als Beweismittel

Hier liegt das Alleinstellungsmerkmal aus `KONZEPT.md` §6.1 – und das Schöne ist: die echte Papierlage ist **lückenhaft**, und diese Lücken sind die Mechanik.

**Was die Papiere wirklich hergeben (belegt, R2 §7):**

| Dokument | Was drinsteht | Was fehlt |
|---|---|---|
| Zulassungsbescheinigung I | technische Daten, aktueller Halter, wird mitgeführt | jede Vorgeschichte |
| Zulassungsbescheinigung II | Eigentumsnachweis, **nur aktueller und vorheriger Halter** | alle früheren Halter – die müssen im Kaufvertrag stehen |
| Serviceheft | Wartungen mit Datum und km, Stempel der Werkstatt | alles, was nicht eingetragen wurde; Hefte sind fälschbar |
| HU-Berichte | Mängel und **erfasste Kilometerstände, in Deutschland seit Mai 2018** | alles vor 2018 |
| Rechnungen | konkrete Arbeiten, konkrete Teile, konkrete Preise | was bar und ohne Rechnung gemacht wurde |

Die Historienansicht zeigt deshalb bewusst **Lücken statt vollständiger Daten** – realistischer *und* spannender (R2 §20.6 Punkt 3).

### 8.1 Drei Analysen, die der Spieler lernt

**Lückenanalyse.** Zwischen zwei Belegen fehlt ein Lebensabschnitt (Ereignis
`historienluecke_gefunden` mit `von_datum`, `bis_datum`, `fehlende_belege`). Eine Lücke allein ist
harmlos – jemand hat zwei Jahre selbst geschraubt. Eine Lücke **plus** ein Widerspruch ist ein Befund. K1 rechnet je Lücke Faktor 0,97 auf den Marktwert, Untergrenze 0,88.

**Widersprüchliche Kilometerstände.** Die Stände müssen über die Jahre nachvollziehbar steigen.
Typisch für Manipulation ist ein stetiger Anstieg, bis der Stand kurz vor dem Verkauf plötzlich sinkt (carVertical, WebSearch 2026-11-27). Im Spiel zeichnet die Historienansicht die Stände als Linie: ein Knick ist sofort sichtbar – aber nur, wenn man die HU-Berichte eingesehen hat.

**Zu viele Halter.** Die ZB II nennt nur zwei; die wahre Zahl steht im Kaufvertrag oder ergibt sich aus
den Belegen. Fünf Halter in sechs Jahren bei einem unauffälligen Mittelklassewagen heißt: Jemand hat jedes Mal ein Problem weitergegeben. **Wichtig, und ausdrücklich gegen den eigenen ersten Instinkt:** Die Vorbesitzerzahl wirkt in K1 **nicht** auf den Preis (R1 §5.7 empfiehlt das ausdrücklich), sondern auf Vertrauen, Nachfrage je Kundentyp und die Hinweisliste. Sie ist ein Lesezeichen, kein Rechenwert.

### 8.2 Die Historie schließen

Eine Lücke lässt sich schließen: Vorbesitzer anrufen, Werkstatt anschreiben, Belege nachkaufen (Ereignis `historie_geschlossen` mit Kosten). Das ist Arbeit mit Ertrag – ein lückenlos belegtes Fahrzeug verkauft sich besser und trägt im Verkaufsgespräch (K2) ein echtes Argument statt einer Floskel. Das Zertifikat *Historienprüfer* (Kanon) öffnet Historienfälle als eigene Auftragsart und die Zusammenarbeit mit der Sachverständigen.

---

## 9. Entscheidung unter Unsicherheit: wie viel Prüfung lohnt sich?

Die zentrale Rechnung des Kapitels. Grundlage ist der **Schätzfehler je Prüfstufe** aus K1 (`einkauf.schaetzfehler_ohne_pruefung`): Wer nur hingesehen hat, liegt im Mittel 25 Prozent neben dem wahren Wert; nach dem Gutachten 1,5 Prozent.

| Erreichte Stufe | Schätzfehler | Kosten der Stufe |
|---|---|---|
| Sichtprüfung | 25 % | 0 € |
| Probefahrt | 16 % | 0 € |
| Technikprüfung | 9 % | 49 € |
| Vollcheck | 4 % | 89 € |
| Gutachten | 1,5 % | 299 € |

**Regel:** Die nächste Stufe lohnt, wenn der vermiedene Schätzfehler mehr wert ist, als sie kostet:

```
(Schätzfehler vorher − Schätzfehler nachher) × Marktwert  >  Kosten der Stufe
Grenze = Kosten / (Schätzfehler vorher − Schätzfehler nachher)
```

**Daraus die Prüfgrenzen** (von `validate_inspektion.py` nachgerechnet, Abweichung = Fehler):

| Stufe | Rechnung | Grenze |
|---|---|---|
| Probefahrt | kostenlos | immer |
| Technikprüfung | 49 / 0,07 | **ab 700 €** |
| Vollcheck | 89 / 0,05 | **ab 1.780 €** |
| Gutachten | 299 / 0,025 | **ab 11.960 €** |

### 9.1 Drei Rechenbeispiele

**Ein 1.500-Euro-Auto**, Zielrohertrag nach K1 **195 Euro** (Deckel 13 Prozent): Technikprüfung
0,07 × 1.500 = 105 Euro vermiedener Fehler gegen 49 Euro Kosten → **lohnt**, frisst aber ein Viertel des Rohertrags. Vollcheck 0,05 × 1.500 = 75 Euro gegen 89 Euro → **lohnt nicht**, Gutachten erst recht nicht. *Lehre:* In dieser Klasse entscheiden die kostenlosen Schritte. Wer hier Geld in Prüfung steckt, verkauft mit Verlust; wer gar nicht prüft, kauft Schrott.

**Ein 8.000-Euro-Auto**, Zielrohertrag **740 Euro**: Technikprüfung 560 gegen 49 → lohnt. Vollcheck
400 gegen 89 → lohnt. Gutachten 200 gegen 299 → **lohnt nicht**. Technikprüfung plus Vollcheck kosten zusammen 138 Euro = 18,6 Prozent des Rohertrags. *Lehre:* Die Mittelklasse ist die Klasse des Vollchecks.

**Ein 25.000-Euro-Auto**, Zielrohertrag **1.675 Euro**: Gutachten 0,025 × 25.000 = 625 Euro gegen
299 Euro → **lohnt deutlich**. Alle 15 Schritte kosten 595 Euro = 2,4 Prozent des Fahrzeugwerts und 36 Prozent des Rohertrags – immer noch weniger als ein einziger Fehlkauf. *Lehre:* Je teurer das Auto, desto selbstverständlicher das Gutachten; es liefert zusätzlich den merkantilen Minderwert schriftlich, also ein verwertbares Argument im Verkaufsgespräch (K2).

### 9.2 Die Ausnahme, die man kennen muss

Bei **Betrugsverdacht** gilt die Faustformel nicht. Dort ist der Schaden nicht der Schätzfehler, sondern der ganze Kaufpreis: Ein gestohlenes Fahrzeug ist kein 20-Prozent-Problem, sondern ein 100-Prozent-Problem. Eine Gegenprobe für 40 Euro an einem 3.000-Euro-Auto ist deshalb richtig, auch wenn die Prüfgrenze „nein" sagt. Das Spiel schreibt diese Ausnahme in den Hilfetext, damit die Faustformel nicht zur Falle wird.

### 9.3 Was die Oberfläche daraus macht

Ein Satz je Fahrzeug, immer an derselben Stelle: *„Nächste Stufe Vollcheck: 89 € – lohnt ab 1.780 €, dieses Fahrzeug 6.400 €."* Keine Tabelle, keine Rechnung im Spielfluss: Die Rechnung steht im Hilfetext, die Entscheidung in einem Satz.

---

## 10. Die Auktion als eigenes System

### 10.1 Ablauf

Besichtigungstag (bei der Saalauktion) → **Limit setzen** → Bieten → Zuschlag oder nicht → Kommission 250 Euro plus 1 Prozent → Transport → Fahrzeug im Bestand. Vier Formate:

| Format | Ablauf | Information |
|---|---|---|
| Offene Auktion | Besichtigungstag, dann Saal, Gebote sichtbar | vollständige Besichtigung, keine Probefahrt |
| Blindgebot | ein verdecktes Gebot, keine Nachbesserung | Zustandsbericht und Fotos |
| Sofortkauf | Festpreis, erster Zugriff gewinnt | wie Blindgebot |
| Rückläufer | nicht verkaufte Lose der Vorwoche, Startpreis gesenkt | wie offene Auktion, plus eigene Beobachtung |

Alle vier Formate sind belegt (R2 §11: offene Auktion, Blind Bid bei AUTOproff und Carwow, Sofortkauf, erneutes Einstellen nicht verkaufter Fahrzeuge).

### 10.2 Die KI-Händler

Vier Typen, deren Verhalten lesbar ist – *Vorschlag (Claude)*, weil keine Quelle Bieterverhalten auf deutschen Händlerauktionen beschreibt:

| Typ | Anteil | Verhalten | Wie man gegen ihn gewinnt |
|---|---|---|---|
| Der Rechner | 40 % | bietet bis zu seinem Grenzpreis, keinen Euro darüber | nur, wenn man günstiger reparieren kann |
| Der Aufkäufer | 25 % | braucht Menge, nicht Marge; bietet früh hoch, gibt bei engen Posten früh auf | Geduld: er steigt zuerst aus |
| Der Exporteur | 20 % | interessiert sich nur für bestimmte Segmente, ignoriert Zustand und HU | sein Segment meiden oder ihm die Diesel lassen |
| Der Rivale (Nordkranz) | 15 % | bietet gegen den Spieler auch über den Grenzpreis, wenn er ihn erkannt hat | sein Limit nicht verraten |

Die Rivalenregel ist die einzige, die den Spieler persönlich nimmt – und sie ist lernbar: Wer immer genau bis zum eigenen Limit bietet und dort aussteigt, zeigt sein Limit. Wer unregelmäßig bietet, nicht.

### 10.3 Limit setzen – und warum das Blindgebot kein Glücksspiel ist

**Vor dem ersten Gebot** verlangt das Spiel ein Limit (Ereignis `auktionslimit_gesetzt`), vorbelegt mit
`max_einkaufspreis` aus K1 minus Kommission und Transport. Überschreiten ist erlaubt, wird aber gezählt
(`auktionslimit_ueberschritten`, Statistik `limitueberschreitungen`, Serie `serie_auktionen_im_limit`). Keine Strafe, keine Sperre – eine Messung der eigenen Disziplin.

Das Blindgebot wäre ein Lotterielos, wenn der Spieler raten müsste. Er muss nicht: Er kennt (1) seinen
**eigenen Grenzpreis** genau (K1 `max_einkaufspreis`, aufgeschlüsselt nach Reparatur, Aufbereitung,
Standkosten, Zielrohertrag), (2) die **Verteilung der letzten Zuschläge** derselben Klasse aus der eigenen Historie – jeder verlorene Zuschlag nennt den Endpreis (Kanon-Ereignis `auktion_verloren` mit
`zuschlag_eur`), zehn verlorene Auktionen sind zehn Marktdaten –, und (3) den **verdeckten Anteil** der
Quelle (Onlineauktion 70 Prozent), den er einpreisen kann. Damit ist das Blindgebot eine Rechenaufgabe mit Unsicherheit – fairer Spannungsbogen ohne Glücksspiel, genau wie R2 §11 es nennt: *es zählt die eigene Bewertung, nicht ein Würfel.*

**Rechenbeispiel.** Fahrzeug mit Marktwert 7.000 Euro, Onlineauktion, kein Besichtigungsrecht.
Grenzpreis nach K1: 5.400 Euro. Der verdeckte Anteil von 70 Prozent heißt: höherer erwarteter Reparaturbedarf als bei besichtigten Fahrzeugen, also ein Unwissensabschlag (Vorschlag: Schätzfehler der Stufe *Sichtprüfung ohne Sicht* = 25 Prozent von 7.000 = 1.750 Euro, davon die Hälfte als Risikoabschlag = 875 Euro). Limit: **4.500 Euro**. Wer stattdessen 5.400 bietet, gewinnt mehr Auktionen und verdient weniger Geld – und sieht das nach zehn Käufen in der Statistik
`mittlerer_einkaufsabschlag`.

---

## 11. Meisterschaft: woran der Spieler merkt, dass er besser wird

Abgestimmt auf R9 (M06 bis M11, M20, M23) und auf die Kanon-Bereiche `einkauf`, `diagnose` und
`historie`. Fünf Stufen, jede mit einem **nachprüfbaren** Merkmal und einer spürbaren Folge:

| Stufe | Name | Woran man es merkt | Bonus | Routine |
|---|---|---|---|---|
| 1 | Anfänger | Das Spiel markiert Hinweise, **nachdem** sie übersehen wurden, und erklärt sie | 0 | – |
| 2 | Eingearbeitet | Die Checkliste eines Bauteils ist voll; dessen Hinweise werden dauerhaft angezeigt | +6 | Kurzrunde |
| 3 | Sicher | Hinweisquote über 70 %; die Kurve der letzten 20 Besichtigungen steigt sichtbar | +12 | Hausrunde |
| 4 | Erfahren | Schätzabweichung unter 8 %; Diagnosen werden in der Werkstatt bestätigt | +18 | Große Runde |
| 5 | Einkäufer | Serie von 10 Käufen ohne übersehenen Betrug; Vorzeichen werden vorher benannt | +24 | Große Runde |

**Woraus die Stufen wachsen** – alles aus Ereignissen, nichts aus Punkten:
`hinweise_erkannt` gegen `hinweise_uebersehen` (Hinweisquote) · `mittlere_schaetzabweichung` und
`beste_treffergenauigkeit` · `diagnosetreffer_quote` (Vorhersage gegen Werkstattbefund) ·
`serie_betrug_vor_kauf_erkannt` und `vorzeichen_erkannt_quote` · `pruefchecklisten_voll`.

**Wie das Spiel es zeigt:**

* **Kurve statt Punktestand** (R9 M11): die letzten 20 Besichtigungen als Linie. Sie darf auch fallen –
  und ist nie mit einer Strafe verbunden.
* **Sofortige Abweichungsanzeige** (R9 M10): nach jeder Schätzung „du 8.200, Marktwert 9.050, 9 Prozent
  zu niedrig". Zahl **und** Einordnung, informierend, nicht belehrend.
* **Persönliche Bestwerte** (R9 M20): beste Hinweisquote, beste Treffergenauigkeit, größter
  Einkaufsabschlag – mehrere gleichwertige Marken, damit sich das Spiel nicht auf eine Kennzahl
  verengt.
* **Serien, die nichts wegnehmen** (R9 M23): „14 Besichtigungen ohne übersehenen Hinweis" bleibt als
  Bestmarke stehen, auch wenn die laufende Serie reißt. Begründung: Serienabbruch wirkt zwei- bis
  dreimal stärker negativ als der Fortschritt positiv (R8 §N.3).
* **Keine globale Prozentzahl** (R9 M18, R3 §4.5): Vollständigkeit nur je Set.

**Kein Grind, ausdrücklich.** Keine Stufe entsteht aus Menge allein; jede verlangt eine Quote oder eine
Serie. 200 Sichtprüfungen ohne Treffer bringen nichts. Die Gegenprobe steht in R7: 13 der 16 seltensten
Erfolge des Vorbilds sind Grind-Stufen an Nebensystemen – das ist der Fehler, den wir nicht wiederholen.

---

## 12. Verbindung zu Erfolgen und Sammlung

Nur Anschlusspunkte; die Erfolgsliste selbst gehört in K3.

* **Prüfcheckliste je Bauteil:** 9 Bauteile mit je 3 bis 5 Hinweisen – 42 kleine Felder statt einer
  großen Leiter (R9 M12, kleine Sets wegen der belegten Steilabbrüche).
* **Enzyklopädie, die sich durch Arbeit füllt** (R9 M14): Jeder bestätigte Mangel trägt Reparaturkosten
  und Hinweise in die Modellseite ein. Dieses Wissen **nützt** beim nächsten Kauf – der sauberste
  Ersatz für Zufallsreize im ganzen Katalog.
* **Fundliste** (R9 M16, Kanon-Albumachse `fundliste`): Hinweise aus Anzeigen, Historienlücken und
  Ortsgerüchten führen zu benannten Fahrzeugen. **Kein Zufallsfund** – das wäre Glücksspiel im Gewand
  des Sammelns.
* **Erfolgsanschlüsse** (Arbeitstitel, Bedingungen in K3): *Kilometerdetektiv* – 10 Tachomanipulationen
  vor dem Kauf nachgewiesen · *Papierprüfer* – 5 lückenhafte Papiersätze erkannt · *Trockenlegung* –
  ein Hochwasserfahrzeug entlarvt · *Blindgebot* – eine Auktion im eigenen Limit gewonnen ·
  *Nichts übersehen* – 20 Besichtigungen in Folge ohne übersehenen sichtbaren Hinweis.
* **Harte Regel:** Kein Erfolg für eigene Täuschung darf früher oder leichter erreichbar sein als seine
  ehrliche Entsprechung (R3 §7 Nr. 11). Beim Vorbild ist `fraud` mit 88,4 Prozent der häufigste Erfolg
  überhaupt, erwischt werden 10,5 Prozent – das ist der klarste belegte Fehler, den wir besser machen.

---

## 13. Tempo: Routineprüfung in einem Klick

R10 §K verlangt: **keine 30 Sekunden ohne Entscheidung.** Eine Besichtigung mit fünfzehn Einzelklicks
verletzt das sofort. Darum:

| Routine | Schritte | Freischaltung | Zeitgewinn |
|---|---|---|---|
| Kurzrunde | Anzeige, Sichtprüfung, Kaltstart | ab 10 Besichtigungen | 25 % |
| Hausrunde | + Teppich, Probefahrt, Papiere | ab 30 Besichtigungen, Diagnosestufe 3 | 35 % |
| Große Runde | + Historie, Lackmessung, Fehlerspeicher, Unterboden | Rang *Fachhändler*, eigene Hebebühne und Messgerät | 40 % |

Die Routine läuft als **ein** Schritt ab (Ereignis `pruefroutine_angewendet`). Angezeigt wird nur, was
gefunden wurde – nicht jeder Einzelschritt. **Die Routine ersetzt Klicks, nicht Können:** Gefunden
werden dieselben Hinweise, die der Spieler mit seiner Diagnosestufe auch einzeln gefunden hätte.

**Zielwerte:** 3 bis 6 Minuten Echtzeit je Besichtigung, 4 bis 8 Entscheidungen darin. Technikprüfung,
Vollcheck und Gutachten laufen in Marktzeit weiter, während der Spieler anderes tut (Parallelität,
R10 §K.1) – Wartezeit verschwindet aus der Wahrnehmung, statt als Balken dazustehen.

---

## 14. Was die Oberfläche zeigt

1. **Die Hinweisliste statt einer Zustandszahl.** Je Baugruppe: geprüft ohne Befund, geprüft mit
   Befund, nicht geprüft. Dazu die gefundenen Hinweise im Wortlaut.
2. **Ein Satz zur nächsten Stufe** (Abschnitt 9.3).
3. **Die Auflösung nach der Besichtigung:** gefunden *x* von *y* sichtbaren Hinweisen, mit den
   übersehenen im Klartext.
4. **Keine Pop-ups im Spielfluss.** Befunde sammeln sich; die Abendabrechnung fasst zusammen
   (R2 §20.6 Punkt 4).
5. **Vollständig deutsch und englisch.** Jeder der 126 Hinweise hat `text_de` und `text_en`; der
   Prüfer lehnt einen fehlenden Text als Fehler ab. Das Qualitätsziel „0 gemischtsprachige Texte"
   (`KONZEPT.md` §10) gilt ab der Datenbasis, nicht erst in der Oberfläche.

---

## 15. Schnittstellen zu anderen Kapiteln

| Richtung | Schnittstelle | Was K9 braucht oder liefert |
|---|---|---|
| K1 → K9 | `marktwert`, `max_einkaufspreis`, `reparaturkosten`, `standkosten` | Grundlage jeder Einkaufsentscheidung und jeder Prüfgrenze |
| K9 → K2 | `aufdeckbarkeit`, `hinweisliste` | welche Mängel eine Prüfstufe sicher zeigt und welche Hinweise vorher sichtbar waren – die Munition für das Verkaufsgespräch |
| K9 → K6/K7 | `mangel_entdeckt`, `diagnose_bestaetigt` | Werkstattauftrag und Bestätigung der eigenen Vorhersage |
| K9 → K3 | Ereignisse und Statistiken dieses Kapitels | Erfolgsbedingungen |
| K9 → K8 | `meisterschaft` (Bereiche `einkauf`, `diagnose`, `historie`) | Stufen und Kurven |
| K5 → K9 | `privatleben_wirkung` | Erschöpfung senkt die Erkennbarkeit (10 bis 20 Punkte) |
| K4 → K9 | `quest_anlass` | Historienfälle, Fundliste, Hochwasserposten als Auftragsanlässe |

**Noch nicht abgeglichen:** Das Kapitel K1 als Dokument (`docs/kapitel/K1-Preise-und-Verkaeufe.md`)
lag bei Abschluss dieser Arbeit noch nicht vor; abgeglichen ist gegen `daten/preismodell.json`, und zwar maschinell: Prüfkosten, Schätzfehler je Stufe, Auktionskommission und die Preisfaktoren aller Einkaufsquellen werden von `validate_inspektion.py` gegen K1 verglichen. Weicht K1 später ab, schlägt der Prüfer an. **Gegen den K1-Text abzugleichen** bleiben: die Zielrohertrags-Beispiele in Abschnitt 9.1 und die Behandlung des Unwissensabschlags bei der Onlineauktion (Abschnitt 10.3).

---

## 16. Kanon-Ergänzungen dieses Kapitels

In `daten/kanon_vorschlaege/k9_einkauf_inspektion.json`, mit Begründung je Eintrag. Der Kanon selbst wurde **nicht** geändert.

**3 neue Einkaufsquellen:** `zeitungsanzeige` (vom Auftrag verlangt; der Informationsmangel ist die
Mechanik) · `onlineauktion` (eigenes Entscheidungsproblem: Blindgebot ohne Besichtigung, R2 §11) ·
`bekanntenkreis` (vom Auftrag verlangt; trägt die Personenketten aus R4 und die Fundliste aus R9 M16).

**11 neue Ereignisse:** `warnzeichen_im_inserat_erkannt` · `papiere_geprueft` · `hinweis_erkannt` ·
`hinweis_uebersehen` · `besichtigung_abgeschlossen` · `pruefroutine_angewendet` ·
`gegenprobe_durchgefuehrt` · `verborgener_mangel_aufgetreten` · `pruefcheckliste_vervollstaendigt` ·
`auktionslimit_gesetzt` · `auktionslimit_ueberschritten`.

**18 neue Statistiken**, darunter `hinweisquote`, `beste_hinweisquote`,
`serie_besichtigungen_ohne_uebersehenen_hinweis`, `vorzeichen_erkannt_quote`, `pruefzeit_gesamt`,
`limitueberschreitungen`, `serie_auktionen_im_limit`.

**1 neue Statistik-Einheit:** `minuten`. Begründung: Der Kanon kennt `tage` und `monate`, aber keine
Minuten; K9 rechnet Prüfzeit in Minuten des Tagesbudgets (3 bis 150 Minuten je Schritt). Ohne die Einheit müsste `pruefzeit_gesamt` als „Stück" geführt werden – das wäre falsch beschriftet.

**Was ausdrücklich nicht ergänzt wurde:** keine neuen Bauteile (der Kanon legt 9 fest, und der
Hochvolt-Fall ist über `zusatz_maengel` in `fahrzeuge.json` abgedeckt) und keine neuen Prüfstufen. Die 15 Prüfschritte sind eine **feinere Schicht unter** den fünf Kanon-Stufen; jeder Schritt nennt seine Kanon-Stufe, und der Prüfer verlangt, dass jede der fünf Stufen von mindestens einem Schritt getragen wird.

---

## 17. Zahlen, Herkunft und was unsicher bleibt

**Belegt (Quelle vorhanden):** Prüfkosten der drei kostenpflichtigen Stufen (R2 §8, identisch mit K1) ·
HU-Intervall, HU-Kosten und Durchfallquote rund 20 Prozent (R2 §6) · Auktionskommission 250 Euro plus 1 Prozent (R2 §11) · Importkosten mit und ohne COC (R2 §12) · Erkennungsmerkmale von Wasserschaden, Tachobetrug, Fake-Inseraten (R2 §17) · Papierlage ZB I/II, HU-Stände seit Mai 2018 (R2 §7) · Bedeutung von 18 der 20 Anzeigenfloskeln (WebSearch 2026-11-27 und R11 §8).

**Abgeleitet (gerechnet, nicht erfunden):** alle Reparaturkosten-Spannen der 42 Mangelarten (aus
`fahrzeuge.json`, 39 Paare mit 320 Modellnennungen) · alle Preisfaktoren der Einkaufsquellen (aus K1
`abschlag_erwartet`) · alle drei Prüfgrenzen (aus Kosten und Schätzfehler) · die Kennzahlen am Ende der
Datei.

**Schätzung (ausdrücklich benannt):** alle Dauern der Prüfschritte (R2 §8 nennt die Lücke selbst) ·
alle Erkennbarkeitswerte der 126 Hinweise · alle Wertminderungen je Einzelmangel (nirgends quantifiziert) · die Häufigkeiten der Betrugsmuster je Quelle außer den vier Werten, die K1 nennt · der Diagnosebonus je Stufe · die Bedeutung von zwei Floskeln.

**Die vier unsichersten Stellen, in dieser Reihenfolge:**

1. **Tachomanipulationsquote** – Spannweite 2 bis 30 Prozent, keine Zahl belastbar (R1 §2.8, §5.8).
   Offener Parameter; das Spiel folgt K1 mit 12 Prozent beim Privatinserat.
2. **Erkennbarkeitswerte** – frei gesetzt. Sie entscheiden, ob Diagnose sich wie Können oder wie
   Raten anfühlt. Nur im Balancetest zu kalibrieren: Zielwert ist eine Hinweisquote von 40 bis
   50 Prozent beim Anfänger und 80 bis 90 Prozent beim erfahrenen Spieler.
3. **Dauern der Prüfschritte** – nicht belegt. Sie bestimmen, wie viele Besichtigungen in einen
   Spieltag passen (Zielwert nach R10: 3 bis 6 Minuten Echtzeit je Besichtigung).
4. **Schätzfehler je Stufe** – aus K1 übernommen; belegt ist nur, dass jeder vierte Händler Probleme
   bei der Preisfindung hat (R2 §9). Die Höhe ist Schätzung, und sie bestimmt alle drei Prüfgrenzen.

**Widersprüche, die bewusst stehen bleiben:** Standzeit 55/56 Tage im Inserat gegen 72 bis 100 Tage im
Bestand (R2 W4) · Rohertrag 10 bis 20 Prozent (R1 §3.1) gegen „unter 7 Prozent" (R2 §20.2); V8 löst das auf · Tachomanipulationsschaden 1 Milliarde gegen 6 Milliarden Euro (R2 W7).

---

## 18. Offene Entscheidungen für den Projektinhaber

Keine davon blockiert den Bau; überall gilt der Standardvorschlag, und alles ist konfigurierbar.

1. **Wie weit darf der Spieler selbst betrügen?** Dieses Kapitel baut die **Erkennung** vollständig,
   die eigene Täuschung nur als Anschluss (`eigene_taeuschung_begangen`). Standard nach F6: möglich,
   aber nie leichter als der ehrliche Weg. Schalter „Grauzone aus" vorgesehen.
2. **Soll die Probefahrt gefahren werden?** Das Kapitel ist so gebaut, dass beides geht: Die
   Probefahrt liefert ihre Hinweise auch ohne eigenes Fahren (Standard nach F3). Wenn der Inhaber die
   Fahrstrecke will, werden aus den 13 Fahrverhalten-Hinweisen fühlbare Ereignisse statt Textzeilen.
3. **Härte der Prüfgrenzen.** Mit höheren Schätzfehlern wird Prüfung wichtiger und das Spiel
   kleinteiliger; mit niedrigeren wird es schneller und oberflächlicher. Standard: K1-Werte.
4. **Zeitungsanzeige und Bekanntenkreis** sind eigene Erfindungen dieses Kapitels (Kanon-Ergänzung).
   Wenn sie nicht gewollt sind, fallen sie ohne Folgen für den Rest weg.
5. **Wie viel Automatik beim Prüfen?** Die Routinen (Abschnitt 13) nehmen Klicks weg. Wer mehr
   Handarbeit will, schaltet sie ab; wer weniger will, bekommt ab Stufe 4 eine vierte Routine mit
   allen 15 Schritten. Standard: drei Routinen wie beschrieben.

---

## 19. Was wirklich geprüft wurde

```
$ python3 tools/validate_inspektion.py               → 0 Fehler, 1 Warnung, 2 Hinweise · IN ORDNUNG (Exit 0)
$ python3 -m unittest tools.test_validate_inspektion → Ran 93 tests – OK
$ python3 tools/kanon_check.py                       → FEHLER beim Laden: k1_preismodell.json: doppelte ID 'hu_ergebnis'
```

**Ehrlich zur einen Warnung und zum gescheiterten Kanon-Lauf:** Beides kommt **nicht** aus diesem
Kapitel. Während dieser Arbeit hat ein parallel laufendes Kapitel die Datei
`daten/kanon_vorschlaege/k1_preismodell.json` abgelegt, die das Kanon-Ereignis `hu_ergebnis` ein zweites Mal
vergibt; `kanon_lib` lehnt doppelte IDs zu Recht ab, und deshalb scheitert `kanon_check.py`, bis K1
seine Datei bereinigt hat. `validate_inspektion.py` fällt dann absichtlich auf „`kanon.json` plus die
eigene K9-Ergänzung" zurück, meldet den Grund als Warnung und prüft weiter – K9 darf nicht an der
Baustelle eines anderen Kapitels hängen. Mit `--streng` zählt diese Warnung wie ein Fehler und der Lauf
endet mit Exit 1; vor dem Auftauchen von `k1_preismodell.json` meldete derselbe Lauf `0 Fehler, 0 Warnungen`
(Exit 0 auch mit `--streng`). Die eigenen Daten sind in beiden Fällen unverändert fehlerfrei, und die
zwei Hinweise sind Absicht (Abschnitt 9).

**Was der Prüfer wirklich nachrechnet** (nicht nur formal prüft): dass **alle 39** Mangelpaare aus
`fahrzeuge.json` eine Mangelart haben und die Spannen die Katalogwerte umschließen · dass **jede** der
42 Mangelarten mindestens einen Hinweis und mindestens einen Prüfschritt hat, der das Bauteil abdeckt,
mindestens so gründlich ist wie die Katalogstufe und überhaupt trifft · dass **kein** Betrugsmuster
praktisch unerkennbar ist (drei Hinweise, einer ab 50 Prozent, zwei kostenlos, Gegenprobe ab
60 Prozent) · dass alle 126 Hinweise deutschen **und** englischen Text haben · dass alle Prozentwerte
zwischen 0 und 100 liegen und kein Hinweis Erkennbarkeit 0 hat · dass die drei Prüfgrenzen exakt der
Rechnung „Kosten geteilt durch vermiedenen Schätzfehler" entsprechen (Toleranz 5 Prozent) · dass
Prüfkosten, Schätzfehler, Auktionskommission und Preisfaktoren mit K1 übereinstimmen · dass die
Kennzahlen am Ende der Datei stimmen, nachgezählt statt abgeschrieben.

**72 der 93 Tests bauen absichtlich einen Fehler ein** und prüfen, ob er gefunden wird: vertauschte
Spannen, Umlaut in einer ID, Hinweis ohne englischen Text, Betrugsmuster mit lauter
20-Prozent-Hinweisen, Prüfschritt, der das Bauteil nicht abdeckt, Prüfgrenze, die nicht zur Rechnung
passt, Prüfkosten, die von K1 abweichen. Ein Prüfer, der nie etwas findet, wäre wertlos.

**Ehrlich zu den Grenzen:** Geprüft ist die **Widerspruchsfreiheit**, nicht die Spielbarkeit. Ob sich
eine Hinweisquote von 50 Prozent beim Anfänger gut anfühlt, ob 3 bis 6 Minuten je Besichtigung richtig
sind und ob die Betrugsraten das Spiel spannend oder lästig machen, kann kein Prüfskript beantworten.
Das muss der Prototyp zeigen (M1); die Zielwerte dafür stehen in Abschnitt 17.
