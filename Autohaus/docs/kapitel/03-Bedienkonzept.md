# Kapitel 03 – Bedienkonzept und Oberfläche

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Status:** *Vorschlag (Claude)*, soweit nicht ausdrücklich *bestätigt* steht. Alle Zahlen sind **Platzhalter** mit Herkunft oder als *Schätzung* gekennzeichnet.

**Worum es geht.** Ein erster Teil der Oberfläche ist gebaut und läuft (`godot/`, Godot 4.5). Dieses Kapitel beschreibt das Gebaute, bewertet es kritisch und denkt den Rest zu Ende: alle Bildschirme, den Tagesablauf in der Oberfläche, Rückmeldung, Tempo, Steuerung, Barrierefreiheit, Lokalisierung und die ersten 15 Minuten.

**Was dieses Kapitel nicht festlegt.** Keine Preise und Formeln (→ K1 `daten/preismodell.json`), keine Gesprächsmechanik (→ K2 `daten/verhandlung.json`), keine Prüfstufenkosten (→ K9 `daten/inspektion.json`), keine Werkstatt- und Ausbauzahlen (→ K10 `daten/betrieb.json`), keine Erfolgsliste (→ K3 `daten/erfolge.json`). Wo eine Zahl von dort gebraucht wird, steht sie mit Herkunft da.

**Hinweis zu K1.** `daten/preismodell.json` und `tools/preissim.py` liegen vor und wurden gelesen; das Kapiteldokument `K1-Preise-und-Verkaeufe.md` lag beim Schreiben **nicht** vor. Stellen, die an K1-Begriffen hängen, sind mit **„gegen K1 abzugleichen"** markiert.

**Benutzte Kanon-Teile:** Glossar (§3), Zeit und Marktzeit (§6), Händlerränge, Zustandsstufen, Erholungszustände, Mitarbeiterrollen, Personen, Ereignisbereich `meta` und `zeit`, Lokalisierungsregeln (§13). **Ergänzt** wird der Kanon über `daten/kanon_vorschlaege/u1_bedienkonzept.json` (zehn Ereignisse, acht Statistiken, Abschnitt 14).

**Dateien dieses Kapitels**

| Datei | Inhalt |
|---|---|
| `docs/kapitel/03-Bedienkonzept.md` | dieses Kapitel |
| `daten/ui_texte.json` | 291 Textschlüssel in Deutsch und Englisch, 27 mit Pluralformen, 90 mit Platzhaltern, 21 Bildschirme |
| `tools/validate_ui_texte.py` | Prüfung P1 bis P12 (Abschnitt 11.4) |
| `tools/test_validate_ui_texte.py` | Tests der Prüfung, auch mit absichtlich beschädigten Dateien |
| `daten/kanon_vorschlaege/u1_bedienkonzept.json` | Messereignisse für die Ziele dieses Kapitels (unverändert übernommen, Abschnitt 14) |

Die frühere Datei `daten/ui_texte_beispiel.json` ist durch `daten/ui_texte.json` ersetzt und gelöscht (Begründung in Abschnitt 11.5).

---

## 0. Kurzfassung

1. **Das Gebaute trifft den Kern:** Die Fahrzeugkarte rechnet von der Handelsspanne bis zur Zeile „Bleibt übrig" – genau die zwei Ebenen aus V8, die kein Vorbild zeigt. Sortierung nach Standzeit als Standard stellt den wichtigsten Hebel nach vorn.
2. **Dem Gebauten fehlt das Handeln:** Kein Knopf, keine Zeit, keine Pause, keine Tastatur- oder Controllerführung, keine Sprachdatei. Es ist ein Anzeigegerüst, noch keine Bedienung.
3. **Drei Dinge sind zu ändern, bevor darauf weitergebaut wird:** die Begriffe (heute heißt „Rohertrag", was Kanon und K1 „Handelsspanne" nennen), der Tagesabschluss (14 Zahlen statt 5, keine Vorschau, eigentlich eine Bestandsbewertung) und die fest eingebauten Texte ohne Umlaute.
4. **Ein Knotenpunkt, zwei Ebenen Tiefe:** Der Hof bleibt immer der Hauptbildschirm. Jede Arbeitsansicht ist mit **einer** Taste oder **einem** Klick erreichbar und mit Esc verlassen; nichts liegt tiefer als zwei Ebenen.
5. **Keine Pflicht-Pop-ups:** Ereignisse sammeln sich in einer Ereignisleiste und im Abendabschluss. Ein Fenster mitten im Spielfluss gibt es nur, wenn eine Entscheidung fällig ist.
6. **Der Tag in der Oberfläche:** Morgenbrief mit fünf Zeilen, Tag mit Kontextkarte, Abend mit genau fünf Zahlen, einer Vorschau, einem Ziel und einer Privatentscheidung (R10 §I.1, K3 §10.4).
7. **Gegen den Abbruch nach Minute 12:** Im Einstieg kommt in Minute 11 eine neue Entscheidungsart (Inzahlungnahme), in Minute 12:30 das erste sichtbare Ziel – vor dem Kipppunkt, nicht danach.
8. **Lokalisierung ist ein Test, kein Vorsatz:** Jeder Text ist ein Schlüssel mit Deutsch und Englisch; fehlende Schlüssel, ungleiche Platzhalter, Umlaut-Ersatz und zusammengesetzte Sätze brechen die Prüfung.

---

## 1. Leitgedanken

| Nr | Leitgedanke | Was das konkret heißt | Herkunft |
|---|---|---|---|
| L1 | **Jede Zahl steht dort, wo die Entscheidung fällt.** | Der Grenzpreis steht an der Anzeige, nicht im Rechner. Die Spanne steht im Verhandlungsfenster, live. Die Standkosten stehen am Fahrzeug und oben in der Kopfleiste. Kein Menüwechsel, um eine Entscheidung vorzubereiten. | KONZEPT §8, R10 §R 10:00 |
| L2 | **Höchstens zwei Klicks zur häufigsten Handlung.** | Die häufigsten Handlungen: Fahrzeug wählen, Preis ändern, in die Werkstatt, Angebot ansehen, Phase beenden. Jede ist vom Hof aus mit höchstens zwei Klicks oder einer Taste erreichbar. | Vorschlag (Claude) |
| L3 | **Keine Pflicht-Pop-ups.** | Kein Fenster, das man wegklicken muss, um weiterzuspielen. Meldungen sammeln sich; ein Dialog erscheint nur, wenn eine Entscheidung verlangt ist. | Inhaber-Beobachtung am Vorbild (R6 Befund 14, R5 H2), K9 §14 Punkt 4, K10 §11 |
| L4 | **Alles pausierbar.** | Leertaste hält die Zeit an, überall, auch im Kundengespräch und in der Auktion. Die Kanon-Prüfung schlägt fehl, wenn das je abschaltbar wäre. | Kanon §6, R10 §N.3 |
| L5 | **Zwei Ebenen getrennt sichtbar (V8).** | Je Fahrzeug und je Verkauf die Handelsspanne (Ebene 1, die Freude) und darunter, was bleibt (Ebene 2, die Wahrheit). Am Abend das Betriebsergebnis. Nie eine Zahl, die beides vermischt. | V8 (bestätigt) |
| L6 | **Ein Satz statt einer Tabelle im Spielfluss.** | „Nächste Stufe Vollcheck: 89 € – lohnt ab 1.780 €, dieses Fahrzeug 6.400 €." Die Rechnung dazu liegt eine Taste tiefer. | K9 §9.3 |
| L7 | **Ursache vor Zahl.** | Jede Zahl, die sich bewegt, hat einen Satz Ursache. Keine Preisbewegung ohne benannten Grund. | R10 Regel 5, Kanon §12 `marktindex` |
| L8 | **Entscheidung statt Pflichtarbeit.** | Tätigkeiten ohne Entscheidung werden Aufträge, Routinen oder Sammelaktionen. Juice gehört auf die Verhandlung, nicht aufs Waschen. | R10 Befund 1 (94 % gegen 21–26 %), Regel 10 und 21 |
| L9 | **Eine Sprache, vollständig.** | Kein sichtbarer Text ohne Schlüssel. Kein Umlaut-Ersatz. Englisch ist Pflicht, nicht Nacharbeit. | KONZEPT §10, Kanon §13 |
| L10 | **Gut verlassen können.** | Das Spiel nennt gute Ausstiegspunkte, speichert dort und zeigt beim Wiedereinstieg, was offen ist. | R10 Regel 26–28 |

---

## 2. Was bereits gebaut ist – und wie gut es ist

### 2.1 Bestand (gelesen am 2026-11-28)

| Teil | Datei | Was es tut |
|---|---|---|
| Kopfleiste | `godot/skripte/oberflaeche.gd` `_kopfleiste`, `aktualisiere_kopf` | Zwei Zeilen Text: Datum, Phase, Kasse, Bestand mit Verkaufswert, gebundenes Kapital; rechts Kosten heute, Langsteher über 56 und 90 Tagen, Kamerablick und Abstand |
| Bestandsliste links | `_bestandsliste`, `fuelle_liste` | Zeile je Fahrzeug: Farbbalken (Standzeit-Ampel), Modell, Baujahr, km, „Zustand 3", Preis, „x Tage"; sortierbar mit F1/F2/F3 nach Standzeit, Preis, Ertrag; B blendet aus |
| Fahrzeugkarte rechts | `_zeichne_karte` | Modell, Typ, Baujahr, km, Herkunft; Maße; Kalkulation: Einkauf, Reparatur, Aufbereitung, Verkaufspreis, „Rohertrag (x %)", Differenzbesteuerung, Standkosten, Gewährleistungsrücklage, „Bleibt uebrig (x %)"; ein Hinweissatz |
| Tagesabschluss | `zeige_bilanz` (Taste T) | Fenster in der Mitte: Bestand, Verkaufswert, gebundenes Kapital, Langsteher, Kosten je Tag, erwarteter Rohertrag und Deckungsbeitrag, Schnitt je Fahrzeug, nötige Verkäufe im Monat, ein Lehrabsatz |
| Hof | `godot/szenen/hof.gd` | 3D-Hof, Klickauswahl mit Bodenrahmen und Pfeil, fünf feste Blicke (1–5), Drehen mit Maus, Zoom mit Rad, WASD verschieben, Leertaste langsame Drehung |
| Prüfhilfen | `hof.gd` | M Messleiste 10 m, R Raster 5 m, Z Zustandsfarben, automatische Bildschirmfotos mit `--screenshots` |
| Rechnung | `godot/skripte/kalkulation.gd` | Rechenmodell nach V8; Standkosten 8 € fest plus 0,09 % des Einkaufs je Tag; Steuer 19/119 der Marge |

### 2.2 Was gut ist

| Nr | Befund | Warum es zählt |
|---|---|---|
| G1 | **Die Kalkulation läuft bis „Bleibt übrig".** Die Steuer wird korrekt auf die Marge gerechnet, Reparaturen mindern sie nicht. | Das ist V8 in einer Karte und R2 §4 richtig umgesetzt. Kein Vorbild zeigt das. |
| G2 | **Standzeit ist die Standardsortierung.** | Der wichtigste Hebel (V8 Regel 1) steht oben, ohne dass man ihn suchen muss. |
| G3 | **Gebundenes Kapital und Tageskosten in der Kopfleiste.** | Liquidität ist die echte Verlustbedingung (R2 §19); die Zahl ist immer da. |
| G4 | **Zwei Wege zur Auswahl, synchron.** Liste und Klick im Hof wählen dasselbe, mit Markierung am Boden. Ziehen unter 6 Pixeln gilt als Klick. | Ein räumlicher und ein listenförmiger Zugang – gut für Maus und später Controller. |
| G5 | **Kein Pop-up.** Meldungen laufen in der Fußzeile; der Tagesabschluss blendet Liste und Karte aus („ein Fenster, eine Aussage"). | Genau die Haltung aus L3. |
| G6 | **Kontrast ausreichend.** Gegen den Panelgrund gemessen (opak gerechnet, eigene Rechnung nach WCAG-Formel): Haupttext 15,8:1, leiser Text 8,2:1, Rot 6,1:1, Akzentblau 7,1:1. | Alle über 4,5:1. Das Panel ist zu 93 % deckend, der 3D-Hintergrund verschiebt die Werte nur wenig. |
| G7 | **Prüfbarkeit.** Daten aus JSON, Datenprüfung beim Start, Bildschirmfotos ohne Fenster. | Die Oberfläche lässt sich automatisch gegen Regeln testen – Grundlage für Abschnitt 11. |
| G8 | **Ursache im Klartext.** „Die Standkosten haben die Marge aufgefressen." | R10 Regel 5: ein Satz Ursache je Zahl. |

### 2.3 Was fehlt

| Nr | Lücke | Folge |
|---|---|---|
| F1 | **Keine Handlung.** Die Fahrzeugkarte hat keinen einzigen Knopf: kein Preis ändern, keine Werkstatt, kein Großhandel. | Die Zwei-Klick-Regel (L2) ist nicht prüfbar, weil es nichts zu klicken gibt. |
| F2 | **Keine Zeit.** Datum und Phase sind fester Text; es gibt keine Pause, keinen Phasenwechsel, keinen Zeitraffer. | Der Tagesablauf (Abschnitt 5) fehlt vollständig. |
| F3 | **Keine Sprachdatei.** Alle Texte stehen fest im Code, deutsch, **ohne Umlaute** („Bleibt uebrig", „laenger als 56 Tage", „Gewaehrleistungsruecklage"), kein Englisch. | Genau der Weg zum Sprachmischmasch der Vorbilder (R6 Befund 10). Wer später übersetzt, muss jede Zeile im Code suchen. |
| F4 | **Markttage fehlen.** Die Liste zeigt „x Tage". Der Kanon verlangt am Fahrzeug immer beides: Spieltag und Markttage. | Der Spieler kann nicht unterscheiden, ob 56 Tage acht Spieltage oder 56 sind (Faktor 7). |
| F5 | **Keine Fokusführung.** Die Listenknöpfe haben `focus_mode = FOCUS_NONE`; Tasten sind als feste Tastencodes in `hof.gd` verdrahtet statt als Eingabeaktionen. | Kein Controller, kein Steam Deck, keine freie Tastenbelegung, WASD falsch auf AZERTY-Tastaturen. |
| F6 | **Kein Vergleich, keine Vorschau, kein Ziel.** | Der Tagesabschluss ist keine Rückmeldung im Sinne von R10 §I.1. |
| F7 | **Keine Skalierung.** Feste Pixelpositionen und -größen (Liste 430 px, Karte 460 px, Schrift 11 bis 20 px). | Bei 1280 × 800 (Steam Deck) belegen beide Leisten mit Rändern rund 914 von 1280 Pixeln, also 71 % der Breite. Schrift 11 px liegt nahe an Valves Untergrenze (Abschnitt 9.4). |
| F8 | **Keine Mehrfachauswahl, keine Filter, keine Suche.** | Bei 30 Fahrzeugen wird jede Preisrunde zur Klickarbeit (Abschnitt 8). |

### 2.4 Was zu ändern ist

| Nr | Heute | Vorschlag | Warum |
|---|---|---|---|
| Ä1 | **Begriffe:** Die Karte nennt „Rohertrag" (Verkaufspreis minus Einkauf minus Reparatur minus Aufbereitung, im Beispiel 17,8 %). Der Kanon nennt Verkaufspreis minus Einkauf „Handelsspanne" und erst nach Aufbereitung, Transport, Garantie und Nebenkosten „Rohertrag" (unter 7 %); K1 führt Handelsspanne 10–20 %, Rohertrag 4–7 %, Deckungsbeitrag 1,5–4 %. | In der Oberfläche drei Zeilen mit festen Namen: **Handelsspanne** = Verkaufspreis − Einkauf (`fahrzeug.handelsspanne.beschriftung`), dann die Kosten, dann **Bleibt übrig** (`fahrzeug.bleibt_uebrig.beschriftung`). „Rohertrag" nur im Hilfetext, exakt wie im Kanon (`hilfe.rohertrag.erklaerung`). | K10 §14 Befund 9 hat die Verwechslung schon gemeldet. V8 schreibt „Rohertrag (Handelsspanne)" – die Oberfläche benutzt das zweite Wort, damit V8, Kanon und K1 dasselbe meinen. **Offen für den Inhaber** (Abschnitt 15, O1); gegen K1 abzugleichen. |
| Ä2 | **Tagesabschluss** mit 14 Zahlen und einem Lehrabsatz, alles als Hochrechnung („wenn alles zum aktuellen Preis weggeht"). | Aufteilen: Der **Abendabschluss** zeigt fünf Zahlen des Tages mit Vergleich und Ursache (Abschnitt 5.3). Die heutige Ansicht wird zur **Bestandsbewertung**, eine Taste tiefer (`abschluss.bestandsbewertung.knopf`). | R10 Regel 5 und K3 §10.4: höchstens fünf Zahlen. Eine Hochrechnung ist kein Tagesergebnis. |
| Ä3 | **Kopfleiste** als zwei Zeilen Fließtext mit Mittelpunkten; rechts Kamerablick und Abstand in Metern. | Feste Felder mit Beschriftung und Symbol: Tag und Phase, Pause, Kasse, gebunden, Standkosten heute, Langsteher, nächstes Ziel, Knopf „Phase beenden". Kamerawerte nur im Prüfmodus. | Fließtext muss man lesen, Felder kann man finden. Kamerawerte sind Entwicklerinformation. |
| Ä4 | **Hinweistexte mit festen Zahlen:** „Jeder weitere Tag kostet 25 Euro", obwohl die Standkosten wertabhängig sind (bei 2.000 € Einkauf rund 9,80 €). „Gute Spanne" ab 14 % ohne Rücksicht auf den Preis. | Zahlen nur über Platzhalter aus der Rechnung (`fahrzeug.langsteher.hinweis` mit `{satz}`). Die Bewertung „gute Spanne" kommt aus K1 je Preisklasse. | Der Text widerspricht sonst der eigenen Rechnung; die README sagt selbst, dass die Prozentspanne mit dem Preis fällt. |
| Ä5 | **Ampel nur als Farbe**; Gelb ab 0,55 × 56 = 30,8 Tagen ist abgeleitet, nicht belegt. | Farbe **plus** Form **plus** Wort: Kreis „Frisch", Dreieck „Beobachten", Raute „Über der mittleren Standzeit", Quadrat „Risikobestand". Schwellen aus K1 (`standzeit_markttage_ziel` 30–70, Großhandelsangebot ab 60, Risiko ab 90 Markttagen). | Rot-Grün-Schwäche (Abschnitt 10). Schwellen gegen K1 abzugleichen. |
| Ä6 | **Fixkosten je Tag = Monat / 30.** | Kanon: 28 Spieltage je Monat, K1: Löhne, Miete, Versicherung laufen in **Marktzeit**. Die Zahl „Kosten heute" kommt künftig aus K1. | Heute weicht die Kopfleiste von K1 ab; gegen K1 abzugleichen. |
| Ä7 | **Tastenbelegung:** Leertaste dreht die Kamera, F1–F3 sortieren, R/M/Z sind Prüfhilfen. | Leertaste = Pause. Sortieren per Klick auf den Spaltenkopf. Prüfhilfen in einen Prüfmodus (F8). R wird „letzten Vorgang wiederholen". Vollständige Belegung in Abschnitt 9. | Pause auf der Leertaste ist die stärkste Konvention des Genres; F1 ist unter Windows die Hilfetaste. |
| Ä8 | **Maße prominent in der Fahrzeugkarte.** | Maße in den Prüfmodus. An ihre Stelle: Zustand je Baugruppe, Historie, offene Mängel, Standzeit in Markttagen. | Maße sind Prüfinformation für den Hofbau, keine Kaufentscheidung. |
| Ä9 | **Fußzeile mit allen Tasten.** | Höchstens vier kontextabhängige Tastenhinweise mit Gerätesymbolen (Tastatur oder Controller, je nach letzter Eingabe). | Die Liste aller Tasten ist selbst Informationsflut. |
| Ä10 | **Meldung verschwindet nach 2,5 Sekunden.** | Ereignisleiste mit Verlauf (letzte 20 Meldungen, aufklappbar). | Wer gerade woanders hinsieht, verpasst sie sonst. |
| Ä11 | **„Zustand 3" als nackte Zahl.** | Stufe mit Namen aus dem Kanon (`fahrzeug.zustand_stufe.zeile`). | Eine Zahl ohne Wort muss man lernen. |

Nebenbefund: Die README nennt fünf Bildschirmfotos und „Fahrzeuge=25", der Code macht sieben und meldet den tatsächlichen Bestand (22). Das ist dem Grundgerüst zu melden, nicht hier zu ändern.

---

## 3. Bildschirmlandkarte

### 3.1 Aufbau in drei Schichten

```
Schicht 0 – immer da
  [Kopfleiste]  Tag/Phase · Pause · Kasse · gebunden · Standkosten heute · Langsteher · Ziel · [Phase beenden]
  [Ereignisleiste unten]  gesammelte Meldungen, nie modal

Schicht 1 – Hauptbildschirm HOF (3D)            Taste 1
  links:  Bestandsliste (Tab)      rechts: Kontextkarte (Fahrzeug, Kunde, Auftrag)

Schicht 2 – Arbeitsansichten, je eine Taste vom Hof
  2 Einkauf ── Anzeigenliste ──> Besichtigung ──> Verhandlung (Einkauf)
           └── Auktion ──> Los
  3 Werkstatt (Werkstattbrett, Aufträge, Aufbereitung)
  4 Mitarbeiter            5 Ausbau
  6 Werdegang (Erfolge, Sammlung, Statistik, Tagebuch)
  7 Auftragsbuch (Quests)  8 Privatleben (nur abends aktiv, sonst lesbar)
  Kunde auf dem Hof ──> Verhandlung (Verkauf)

Überblendungen (zur Phase oder auf Wunsch)
  Wiedereinstiegskarte (beim Laden) · Morgenbrief · Abendabschluss · Pause und Einstellungen (Esc) · Hilfe (F1)
```

### 3.2 Die Ansichten im Überblick

| Ansicht | Schicht | Erreichbar über | Bildschirm-ID | Kapitel |
|---|---|---|---|---|
| Hauptmenü | – | Spielstart | `hauptmenue` | 03 |
| Wiedereinstiegskarte | Überblendung | beim Laden | `wiedereinstieg` | 03, R10 §N.1 |
| Morgenbrief | Überblendung | Phasenbeginn Morgen | `morgen` | 03 |
| Hof mit Kopfleiste und Bestand | 1 | Taste 1, Esc aus jeder Ansicht | `hof` | 03 |
| Fahrzeugakte (Kontextkarte, groß) | 1 | Klick auf Fahrzeug, Enter für groß | `fahrzeug` | 03, K9 §8 |
| Einkaufsbörse und Anzeigenliste | 2 | Taste 2 | `boerse` | K9 §2–3 |
| Besichtigung und Prüfung | 2 | aus der Anzeige | `besichtigung` | K9 §4–9 |
| Auktion | 2 | Reiter in der Börse | `auktion` | K9 §10 |
| Verhandlung | 2 | aus Besichtigung oder Kunde am Hof | `verhandlung` | K2 |
| Werkstatt und Auftragsplanung | 2 | Taste 3 | `werkstatt` | K10 §3–4 |
| Mitarbeiter | 2 | Taste 4 | `mitarbeiter` | K10 §5 |
| Ausbau | 2 | Taste 5 | `ausbau` | K10 §7 |
| Werdegang: Erfolge, Sammlung, Statistik, Tagebuch | 2 | Taste 6 | `erfolg`, `statistik` | K3 §10 |
| Auftragsbuch (Quest-Log) | 2 | Taste 7 | `quest` | K4 (offen) |
| Privatleben | 2 | Taste 8, abends Teil des Abschlusses | `privat` | K5 (offen) |
| Abendabschluss | Überblendung | Phasenende Abend | `abschluss` | 03, K3 §10.4 |
| Einstellungen | Überblendung | Esc → Einstellungen | `einstellung` | 03 |
| Hilfe | Überblendung | F1, Fragezeichen an jeder Zahl | `hilfe` | 03 |
| Geführter Einstieg | Einblendung | erstes Spiel | `einstieg` | 03, Abschnitt 12 |

### 3.3 Regeln der Landkarte

1. **Der Hof ist der Knoten.** Jede Arbeitsansicht ist vom Hof mit einer Taste erreichbar und kehrt mit Esc dorthin zurück. Esc führt nie direkt ins Hauptmenü, sondern eine Ebene zurück; erst auf dem Hof öffnet Esc das Pausemenü.
2. **Nichts tiefer als zwei Ebenen.** Anzeige → Besichtigung → Verhandlung ist die längste Kette; sie ist ein Ablauf, kein Menübaum.
3. **Arbeitsansichten verdecken den Hof nicht ganz.** Börse und Werkstatt belegen die rechte Hälfte bis zwei Drittel; links bleibt die Bestandsliste wählbar. Ausnahme: Verhandlung und Abendabschluss, weil dort eine Sache im Mittelpunkt steht.
4. **Zahlen wandern mit.** Was in einer Ansicht entschieden wird, steht dort; die Kopfleiste zeigt sofort die Folge.

---

## 4. Die noch fehlenden Bildschirme

Jede Skizze ist eine Textskizze; die Buchstaben benennen die Bereiche. Schlüssel in Backticks stehen in `daten/ui_texte.json`.

### 4.1 Einkaufsbörse und Anzeigenliste

```
┌ Kopfleiste ───────────────────────────────────────────────────────────────┐
│ [A] Einkaufsbörse   5 Angebote heute   Tagesbudget 9.000 €   [Filter ▾]    │
├──────────────────────────────┬────────────────────────────────────────────┤
│ [B] Liste                    │ [C] Anzeige im Wortlaut                     │
│ ● Privat   Vorlander Kett    │  „Scheckheftgepflegt, TÜV neu, Bastler-     │
│   2011 · 148.000 km · 4.200  │   fahrzeug, nur Abholung." (Floskeln unter- │
│   Top-Preis · 40 min         │   strichen, Klick erklärt)                  │
│ ▲ Auktion  Torrek Falkar ... │ [D] Höchster sinnvoller Einkaufspreis 3.650 │
│ ...                          │ [E] Sichtbares Risiko: HU in 2 Monaten      │
│                              │ [F] Quelle · Entfernung · Prüfmöglichkeit   │
│                              │ [G] Merken   Termin zur Besichtigung   Nein │
└──────────────────────────────┴────────────────────────────────────────────┘
```

- **A** Titel `boerse.uebersicht.titel`, Zahl der Angebote `boerse.angebote_heute.zeile` (Plural), Tagesbudget, Filter nach Quelle, Segment, Preis.
- **B** Fünf bis acht Angebote je Morgen, nie vierzig (R10 §H.2). Je Zeile: Quellensymbol, Modell, Baujahr, km, Preis, Preislabel (Kanon, offene Schwellen), Wegzeit in Spielminuten (`boerse.entfernung.zeile`; K9 §2.1: 60–150 Minuten mit Weg).
- **C** Anzeigentext im Wortlaut. Die zwanzig Floskeln aus K9 §3 sind markiert; ein Klick öffnet die Erklärung (`boerse.floskel.hinweis`) am Ort, nicht in einem Handbuch.
- **D** Grenzpreis aus K1 `max_einkaufspreis` (Top-down-Rechnung), aufklappbar nach Reparatur, Aufbereitung, Standkosten, Zielspanne (`boerse.max_einkaufspreis.beschriftung`).
- **E** Genau **ein** sichtbares Risiko als ganzer Satz (`boerse.risiko_hu.zeile`, `boerse.risiko_preis.zeile`, `boerse.risiko_fern.zeile`).
- **F** Quelle, Wegzeit, welche Prüfstufen dort möglich sind (Auktion: keine Probefahrt).
- **G** Drei Knöpfe, gleich groß: `boerse.merken.knopf`, `boerse.besichtigen.knopf`, `boerse.ablehnen.knopf`.

**Begründung.** Begrenzte Auswahl mit klarem Preis und einem Risiko je Angebot ist die Morgenaufgabe aus R10 §H.2. Der Grenzpreis an der Anzeige ist L1 in Reinform: Er beantwortet die eine Frage, die der Spieler hier hat. Neue Quellen schalten sich nach K9 frei und erscheinen als neuer Filter – eine neue Entscheidung, keine neue Seite.

### 4.2 Besichtigung und Prüfung (K9)

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Besichtigung: Vorlander Kett, 2011 · Verkäufer: Privat, „eilig"        │
├────────────────────────┬────────────────────────────┬─────────────────────┤
│ [B] Baugruppen         │ [C] Prüfschritte           │ [D] Was du weißt     │
│ Motor      ○ offen     │ Sichtprüfung   0 €  5 min  │ 3 Hinweise gefunden  │
│ Getriebe   ◆ Befund    │ Kaltstart      0 € 10 min  │ „Getriebe klingt     │
│ Karosserie ✓ ohne      │ Probefahrt     0 € 20 min  │  rau beim Schalten"  │
│ ...9 Baugruppen        │ Lackmessung   15 € 15 min  │ Historie: Lücke      │
│                        │ [Prüfroutine anwenden]     │  Tag 120 bis 410     │
├────────────────────────┴────────────────────────────┴─────────────────────┤
│ [E] Nächste Stufe Vollcheck: 89 €, lohnt ab 1.780 €. Dieses Fahrzeug: 6.400 €│
│ [F] Deine Schätzung [ 5.900 € ]     [G] Mit dem Verkäufer sprechen   Gehen  │
└───────────────────────────────────────────────────────────────────────────┘
```

- **A** Fahrzeug und Verkäufertyp, sobald erkannt (Kanon: 12 Verkäufertypen).
- **B** Neun Baugruppen mit drei Zuständen: `besichtigung.baugruppe_ohne_befund.zeile`, `besichtigung.baugruppe_befund.zeile`, `besichtigung.baugruppe_offen.zeile` – jeder Zustand mit eigener Form, nicht nur Farbe (K9 §14 Punkt 1).
- **C** Prüfschritte mit Kosten und Zeit (`besichtigung.pruefschritt.zeile`). Ab 10 Besichtigungen die Routine als **ein** Knopf (`besichtigung.routine.knopf`, K9 §13).
- **D** Gefundene Hinweise im Wortlaut, nach Baugruppe geordnet (K3 Meisterschaft Diagnose Stufe 1–2).
- **E** Der eine Satz zur nächsten Stufe (`besichtigung.naechste_stufe.zeile`, K9 §9.3).
- **F** Eigene Schätzung (`besichtigung.schaetzung.frage`). Nach dem Kauf zeigt die Akte die Abweichung (`fahrzeug.abweichung.zeile`, K9 §11).
- **G** `besichtigung.verhandeln.knopf`, `besichtigung.gehen.knopf`; Probefahrt nach F3-Standard überspringbar mit `besichtigung.befund_ohne_fahren.knopf`.

**Begründung.** Die Hinweisliste statt einer Zustandszahl macht Prüfen zu Können (K9 §5). Nach der Besichtigung zeigt die Auflösung, was übersehen wurde (`besichtigung.aufloesung.zeile`) – in der Ereignisleiste, nicht als Pop-up.

### 4.3 Auktion

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Händlerauktion Lindhafen · 6 Lose noch offen · Saal · [Pause]          │
├───────────────────────┬───────────────────────────────────────────────────┤
│ [B] Lose              │ [C] Los 14: Berghauer Trutz, 2015, 96.000 km       │
│  12 ✓ verkauft 7.100  │     Zustandsbericht · Fotos · Besichtigungsnotizen │
│  13 ✗ an Nordkranz    │ [D] Mein Limit  4.500 €  (Vorschlag 4.500 €)       │
│▶ 14 läuft             │ [E] Höchstgebot 4.100 € · Bieter: Aufkäufer        │
│  15 …                 │ [F] Kommission 250 € plus 1 % vom Zuschlag         │
│                       │ [G] Deine Zuschläge dieser Klasse: 3.800–5.200 €   │
│                       │ [H] Gebot abgeben (+100)     Aussteigen            │
└───────────────────────┴───────────────────────────────────────────────────┘
```

- **A** Ort, offene Lose (`auktion.lose_offen.zeile`), Format. Die Auktion läuft in Spielzeit und ist pausierbar (L4).
- **B** Lose mit Ergebnis; verlorene Lose nennen Endpreis und Bieter (`auktion.verloren.meldung`).
- **D** Limit ist **Pflicht vor dem ersten Gebot**, vorbelegt aus K1 minus Kommission und Transport (`auktion.limit_setzen.frage`). Überschreiten erlaubt, wird gezählt (K9 §10.3).
- **E** Höchstgebot und, sobald gelernt, der Bietertyp (K9 §10.2).
- **F** Kommission als Platzhalter nach R2 §11 (`auktion.kommission.zeile`).
- **G** Zuschlagsverteilung aus der eigenen Historie – macht das verdeckte Gebot zur Rechenaufgabe statt zum Los (`auktion.blindgebot.beschriftung`).
- **H** `auktion.gebot_abgeben.knopf`, `auktion.aussteigen.knopf`; bei erreichtem Limit `auktion.limit_erreicht.hinweis`.

**Begründung.** Keine tickende Echtzeituhr: Spannung entsteht aus dem eigenen Limit gegen fremde Gebote, nicht aus Hektik (R10 Sog-Zerstörer 6). Keine Glücksspiel-Formsprache beim Zuschlag (R5 §5.3).

### 4.4 Verhandlungsbildschirm – Rahmen und Informationsbedarf

Die **Mechanik** entscheidet K2 auf Grundlage von R11 und R12 (`daten/verhandlung.json` liegt als Datenentwurf vor). Dieses Kapitel legt nur fest, **was der Spieler sehen muss**, damit V9 erfüllbar ist: ein nachvollziehbares Gespräch, kein Schieberegler, kein Ja/Nein-Rätsel.

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Gespräch · Familie Pries, Kombi gesucht · Stimmung: Sachlich · ●●●●○○  │
├──────────────────────┬────────────────────────────┬───────────────────────┤
│ [B] Gegenüber        │ [C] Gesprächsverlauf        │ [D] Fahrzeugordner     │
│ Sucht: Platz, sicher │  Du: „Der Zahnriemen ist    │  ▣ Serviceheft         │
│ Budget: 9–11 Tsd.    │   neu, hier die Rechnung."  │  ▣ HU-Bericht          │
│ Einwand offen:       │  Kunde: „Und die Kratzer    │  ▢ Gutachten (fehlt)   │
│  „Die Reifen sind    │   an der Tür?"              │  ▣ Vergleichspreise    │
│   alt."              │                             │                        │
├──────────────────────┴────────────────────────────┴───────────────────────┤
│ [E] Züge: Beleg vorlegen · Preis halten und begründen · Zugabe statt Rabatt │
│          · Inzahlungnahme prüfen · Finanzierung · Mangel offenlegen         │
│ [F] Deine Rechnung: Bei 10.400 €: Handelsspanne 1.650 €, bleiben 410 €.     │
│     Deine Untergrenze 9.700 €.                         [G] Handschlag       │
└───────────────────────────────────────────────────────────────────────────┘
```

| Bereich | Informationsbedarf | Woher |
|---|---|---|
| **A** Kopf | Wer, was gesucht, **Stimmung als Wort** (fünf Stufen von „Verschlossen" bis „Entschlossen"), Geduld als Punkte und Zahl (`verhandlung.geduld.zeile`) | `verhandlung.json` `stimmungsstufen`; K3 Meisterschaft Verhandlung Stufe 1 |
| **B** Gegenüber | Kundenwunsch, Budget als **Spanne**, bis Bedarfsfragen sie schärfen (`verhandlung.budget_spanne.zeile`); offene Einwände im Wortlaut (`verhandlung.einwand.beschriftung`, `verhandlung.einwaende_offen.zeile`) | R11 §1.2, §3 |
| **C** Verlauf | Was gesagt wurde, damit man zurücklesen kann; nach dem Gespräch: welches Argument gewirkt hat (`verhandlung.argument_gewirkt.meldung`, `verhandlung.argument_verpufft.meldung`) | K3 Meisterschaft Verhandlung Stufe 2 |
| **D** Fahrzeugordner | Die Belege am Fahrzeug sind die „Hand" des Spielers – fehlende Belege sichtbar als Lücke (`verhandlung.belege.titel`) | R12 §1.1, `verhandlungszuege` |
| **E** Züge | Mehrere Hebel neben dem Preis: Beleg, Preis halten, Zugabe mit ihren Kosten (`verhandlung.zugabe_kosten.zeile`), Inzahlungnahme, Finanzierung, Offenlegung | V9, R11 §2.5, §6, §7 |
| **F** Rechnung | **Beide Ebenen live** beim aktuellen Preis (`verhandlung.abschluss_vorschau.zeile`) und die eigene Untergrenze aus dem Kalkulationsblatt (`verhandlung.untergrenze.beschriftung`) | V8, L1 |
| **G** Abschluss | `verhandlung.abschliessen.knopf`, immer erreichbar, nie versteckt | R5 §9.4 |

**Was ausdrücklich fehlt:** kein Preisregler (V9, R12 §1.4), keine verborgene Würfelprobe ohne Anzeige (R12 §1.10), keine Echtzeituhr. Die Stimmung reagiert sichtbar auf jeden Zug – hier liegt der stärkste Juice des Spiels (R10 Regel 21, Abschnitt 6).

### 4.5 Werkstatt und Auftragsplanung (K10)

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Werkstatt · 1 Hebebühne frei · 3 Aufträge in Arbeit · Stundensatz 202 € │
├───────────────────────────────────────────────────────────────────────────┤
│ [B] Werkstattbrett, sieben Markttage                                       │
│          Mo   Di   Mi   Do   Fr   Sa   So                                  │
│ Bühne 1 [Kett: Zahnriemen ][Trutz: Bremsen]                                │
│ Bühne 2 [Falkar: HU-Vorb.][ frei            ]                              │
│ Waschpl.[Paket Basis ×3 ]                                                  │
├──────────────────────────────────┬────────────────────────────────────────┤
│ [C] Auftragszettel Vorlander Kett │ [D] Rückmeldungen (gesammelt)           │
│ Mangel: Getriebe rau              │ ✓ Diagnose bestätigt: Kett              │
│ Teilequalität: ○ Notlösung        │ ! Teil nicht lieferbar bis Mittwoch     │
│   ● Standard  ○ Neuteil ○ Nachbau │ ✓ Trutz fertig                          │
│ 6 Std. zu 202 €, Teile 340 €      │                                         │
│ Fertig in 2 Markttagen            │                                         │
│ [Auftrag erteilen] [Paket auf alle]│                                         │
└──────────────────────────────────┴────────────────────────────────────────┘
```

- **A** Kapazität (`werkstatt.hebebuehnen_frei.zeile`, `werkstatt.auftraege_offen.zeile`), Stundensatz als Platzhalter nach R2 (202 € Mechanik, Stand 2024).
- **B** Belegung der Arbeitsplätze für sieben Markttage (K10 §3.2). Ziehen verschiebt Aufträge; der Engpass ist sichtbar, bevor er eintritt (K3 Meisterschaft Werkstatt Stufe 3).
- **C** Auftragszettel mit Kosten und Dauer **vor** der Entscheidung (`werkstatt.kosten_dauer.zeile`, `werkstatt.fertig_in.zeile`), Teilequalität nach K10 §3.3; bei Notlösung die Warnung `werkstatt.pfusch.warnung`.
- **D** Rückmeldungen sammeln sich statt aufzuspringen (K10 §11); Fertigmeldung zusätzlich in der Ereignisleiste (`werkstatt.fertig.meldung`).

**Begründung.** Aufbereitung und Reparatur bleiben Aufträge mit Abwägung, nie Klickarbeit (R10 §S.1 Punkt 1, K10 Befund 1). Das Brett macht aus Wartezeit Planung (R10 §K.1).

### 4.6 Mitarbeiter

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Mitarbeiter · 2 von 3 Stellen besetzt · Vollkosten 6.900 € im Monat     │
├─────────────────────────┬─────────────────────────────────────────────────┤
│ [B] Liste               │ [C] Jonas Wiegand, Auszubildender                │
│  Jonas  Azubi  ☺        │  „41 Fahrzeuge aufbereitet, davon 3 Nacharbeiten" │
│  Bewerbung: Mechaniker  │  Entwicklung als Verlauf, nicht als Stufenzahl   │
│  [Stelle ausschreiben]  │ [D] Darf selbst entscheiden: Aufbereitung bis    │
│                         │     150 € je Vorgang     [ändern]                │
│                         │ [E] Zufriedenheit: zufrieden · Urlaub in 9 Tagen │
└─────────────────────────┴─────────────────────────────────────────────────┘
```

- **B** Mitarbeiter mit Rolle aus dem Kanon (acht Rollen) und Stimmung als Symbol **und** Wort.
- **C** Lebenslauf statt Zahl (`mitarbeiter.lebenslauf.zeile`, K10 §5.3); Vollkosten (`mitarbeiter.vollkosten.zeile`).
- **D** Delegationsrahmen (`mitarbeiter.delegation.beschriftung`, `mitarbeiter.delegation_grenze.zeile`, K10 §5.4) – hier wird Delegation als Fortschritt fühlbar (K10 §6).
- **E** Zufriedenheit, Urlaub, Krankheit (`mitarbeiter.krank.meldung` in der Ereignisleiste).

**Begründung.** „Kassierer einstellen" erreichen beim Vorbild 3,1 % (R10 §J.2). Der erste Helfer muss klein, früh und mit sichtbarem Nutzen kommen; Bewerbungsgespräch nach K10 §5.2 über `mitarbeiter.einstellen.knopf`.

### 4.7 Autohaus-Ausbau

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Autohaus ausbauen · Ruf: Stufe 2 von 10, Kleinhändler · Fläche 1.564 m² │
├─────────────────────────┬─────────────────────────────────────────────────┤
│ [B] Ausbaustufen        │ [C] Zweite Stellplatzreihe                      │
│  ✓ Schild am Tor        │  3 neue Stellplätze · einmalig 4.800 €,          │
│  ▶ Zweite Reihe         │  danach 60 € im Monat                            │
│  ○ Waschplatz           │  Trägt sich ab 1 zusätzlichen Verkauf im Monat   │
│  ○ Hebebühne 2          │  Freie Fläche 210 von 1.564 Quadratmetern        │
│  …                      │ [D] Vorher und nachher ansehen   [Bauen lassen]  │
└─────────────────────────┴─────────────────────────────────────────────────┘
```

- **A** Ruf als Dachleiter mit Rangnamen aus dem Kanon (`ausbau.ruf.zeile`; K3 §9.1, R10 Regel 16).
- **B** Viele kleine Stufen (K10 §7.2: vierzig) statt weniger großer (R10 Regel 15).
- **C** Kosten einmalig und laufend (`ausbau.kosten.zeile`), Deckungsrechnung als Satz (`ausbau.traegt_sich.zeile`, K10 §9), Fläche als harte Grenze (`ausbau.flaeche.zeile`, K10 §7.1).
- **D** Vorher/Nachher als kurze Kamerafahrt am echten Hof (`ausbau.vorher_nachher.knopf`, R10 Regel 17), dann `ausbau.bauen.knopf`.

**Begründung.** Die erste sichtbare Vergrößerung gehört vor Minute 30 (R10 Regel 14). Der Ausbau zeigt deshalb auf Tag 2 schon eine erreichbare Stufe.

### 4.8 Erfolge und Sammlung

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Werdegang › Erfolge und Sammlung        (keine Gesamtprozentzahl)      │
├───────────────────────┬───────────────────────────────────────────────────┤
│ [B] Gruppen           │ [C] Handel · 3 von 9 in dieser Gruppe              │
│  Einstieg   ▰▰▰▰▱     │  ✓ Erster Verkauf           (82 % aller Spieler)    │
│  Handel     ▰▰▱▱▱     │  ▶ Noch 2 bis „Ein Prozent"                        │
│  …12 Gruppen          │  ○ … Bedingung sichtbar, Fortschritt am Eintrag     │
│ [D] Album: 9 Achsen   │  [Diesen Erfolg ausblenden]                        │
└───────────────────────┴───────────────────────────────────────────────────┘
```

- **B** Zwölf Gruppen mit je eigener Leiste (`erfolg.gruppe_stand.zeile`), nie „37 % perfekt" (K3 L13).
- **C** Fortschritt am Eintrag: unter 50 % `erfolg.geschafft.zeile`, ab 50 % `erfolg.noch_uebrig.zeile` (R10 Regel 8); Weltquote `erfolg.weltquote.zeile`; Ausblenden `erfolg.ausblenden.knopf`.
- **D** Album mit neun Achsen, Lücken als Text (`sammlung.album_luecke.zeile`), Fundhinweise statt Würfel (`sammlung.fundhinweis.zeile`, K3 §5.5).

**Meldungen** beim Erreichen: kurze Einblendung ohne Unterbrechung (`erfolg.neu.meldung`), während eines Gesprächs zurückgehalten; Einstellung alle / nur Freischaltungen / keine (K3 §10.2).

### 4.9 Statistik und Tagebuch

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Werdegang                                    Zeitraum: [Woche ▾]        │
├──────────────────┬──────────────────┬──────────────────┬──────────────────┤
│ [B] Können       │ [C] Ziele        │ [D] Sammlung      │ [E] Geschichte    │
│ Schätzgenauigk.  │ fast fertig: …   │ 9 Achsen, x von y │ Bestmarken        │
│  ~~~~ Kurve      │ mittel: …        │ Fundliste         │ Chronik des Hofs  │
│ Diagnosetreffer  │ langfristig: …   │                   │ Lebensgeschichte  │
│ Umsatzrendite    │                  │                   │                   │
└──────────────────┴──────────────────┴──────────────────┴──────────────────┘
```

- Vier Spalten nach K3 §10.1 (`statistik.koennen.spalte`, `statistik.ziele.spalte`, `statistik.sammlung.spalte`, `statistik.geschichte.spalte`).
- **B** Kurven statt Einzelzahlen; die **Umsatzrendite des Betriebs** steht hier dauerhaft (`statistik.umsatzrendite.beschriftung`) – V8 Ebene 2 auf Betriebsebene. Jede Zahl nennt ihre Herkunft (`statistik.herkunft.hinweis`).
- **E** Zwei getrennte Bücher: Chronik des Hofs (`tagebuch.chronik.titel`) und Lebensgeschichte (`tagebuch.leben.titel`), Einträge wie `tagebuch.verkauf.zeile` und `tagebuch.wiedersehen.zeile`.

**Begründung.** Das Vorbild hat Statistik und Ranglisten technisch, zeigt sie aber kaum (K3 §10). Eine Taste (6), eine Seite.

### 4.10 Privatleben

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Abend · Erholung: Angespannt                                           │
│ [B] Wie verbringst du den Abend?                                           │
│     [Arbeiten]      [Ausruhen]      [Greta treffen]                         │
│ [C] Wirkt nur auf deinen Verhandlungsspielraum und dein Fehlerrisiko,       │
│     nie auf Geld.                                                           │
│ [D] Greta: Stufe 1 von 3 · Lena: Stufe 0 von 3 · Tarek: Stufe 1 von 3       │
└───────────────────────────────────────────────────────────────────────────┘
```

- **A** Erholungszustand als Wort aus dem Kanon (vier Zustände, kein Balken; `privat.erholung.beschriftung`).
- **B** Genau eine Entscheidung je Abend (`privat.abend.frage`, `privat.arbeiten.knopf`, `privat.ausruhen.knopf`, `privat.treffen.knopf`; F12 Standard).
- **C** Wirkung offen benannt (`privat.wirkung.hinweis`, Kanon §12 `privatleben_wirkung`).
- **D** Drei Personen, je drei Stufen, jede Stufe eine Szene (`privat.beziehung.zeile`). Welche drei, legt K5 fest; hier Platzhalter aus dem Kanon.

**Begründung.** Privatleben als Abendzeile, nicht als zweites Spiel (R10 §N.2). Schalter voll / leicht / aus in den Einstellungen (`privat.modus_voll.option`, `privat.modus_leicht.option`).

### 4.11 Quest-Log: das Auftragsbuch

```
┌───────────────────────────────────────────────────────────────────────────┐
│ [A] Auftragsbuch                                                           │
├─────────────────────────┬─────────────────────────────────────────────────┤
│ [B] Hauptgeschichte     │ [C] Der Fahrzeugbrief · Kapitel 1 von 6          │
│  ▶ Der Fahrzeugbrief    │  Wie es dazu kam: Greta findet Walters Ordner.   │
│ [B] Nebenaufträge       │  Nächster Schritt: Brief bei der Zulassung holen │
│  ○ Hochzeitsauto        │  Dieser Auftrag läuft nicht ab.                  │
│  ○ Flotte Paula Renk    │  [Im Zielstapel zeigen]                          │
└─────────────────────────┴─────────────────────────────────────────────────┘
```

- **B** Hauptgeschichte (`quest.hauptgeschichte.beschriftung`) und Nebenaufträge (`quest.nebenauftraege.beschriftung`); Kapitelstand `quest.kapitel.zeile` (F11 Standard: sechs Kapitel).
- **C** Anlass, nächster Schritt in **einem** Satz (`quest.anlass.beschriftung`, `quest.naechster_schritt.beschriftung`), keine Frist (`quest.ohne_frist.hinweis`), Übernahme in den Zielstapel (`quest.verfolgen.knopf`).

**Begründung.** Haken kommen aus der Tagesstruktur (Post am Morgen, Kunde am Hof), das Auftragsbuch ist nur das Gedächtnis (R10 §N.2). Questtexte schreibt K4.

### 4.12 Einstellungen

| Reiter | Inhalt | Standard | Herkunft |
|---|---|---|---|
| Spiel | Länge eines Spieltags (`einstellung.tageslaenge.zeile`), Tempo der Marktuhr, Hilfen einzeln, Grauzone, Privatleben voll/leicht/aus, Härtegrad | 10 min (3–30), Faktor 7 (3–10), Hilfen an, Grauzone an, Privatleben voll | Kanon §6, F4, F6, F10, F12 |
| Anzeige | Textgröße 80–200 %, Oberflächengröße, Farbmodus, Bewegungsunschärfe, Bewegung reduzieren, Bildrate | 100 %, automatisch, Standard, **aus**, aus | KONZEPT §8, F13 |
| Ton | Gesamt, Musik, Effekte, Oberfläche, Ton bei Ereignissen | mittel | Abschnitt 6 |
| Steuerung | Tastenbelegung, Controllerbelegung, Halten statt gedrückt halten, Mausempfindlichkeit, Kanteneinschub | Abschnitt 9 | Abschnitt 9 |
| Sprache | Sprache (`einstellung.sprache.beschriftung`), Zahlen- und Datumsformat getrennt (`einstellung.zahlenformat.beschriftung`) | Systemsprache, passendes Format | Abschnitt 11 |
| Meldungen | Erfolgsmeldungen alle / nur Freischaltungen / keine | alle | K3 §10.2 |
| Datenschutz | Übermittlung von Messwerten (`einstellung.telemetrie.frage`) | **aus**, getrennt gefragt | F17 |

Jede Einstellung wirkt sofort und ohne Neustart; jede hat einen Satz Erklärung daneben. Das Kanon-Ereignis `einstellung_geaendert` hält jede Änderung fest.

---

## 5. Tagesablauf in der Oberfläche

Kanon §6: drei Phasen, Wechsel nur auf Bestätigung, Standard 10 Minuten je Spieltag, jederzeit pausierbar. R10 §H.2: morgens **entscheiden**, tagsüber **umsetzen**, abends **verstehen**.

### 5.1 Morgen – entscheiden

Der **Morgenbrief** ist eine Überblendung mit höchstens fünf Zeilen, in zehn Sekunden gelesen (`morgen.brief.titel`):

1. **Post** (`morgen.post.beschriftung`): ein Brief, ein Haken der Hauptgeschichte oder eines Nebenauftrags.
2. **Marktbericht** (`morgen.marktbericht.beschriftung`): genau eine Bewegung mit Ursache, am Vorabend angekündigt.
3. **Heute fertig** (`morgen.heute_fertig.zeile`): was aus Werkstatt oder Gutachten zurückkommt.
4. **Wer etwas will**: ein Kunde, der zurückruft.
5. **Tagesziel**: das nahe Ziel aus dem Zielstapel.

Danach `morgen.tag_beginnen.knopf`: die Börse öffnet sich automatisch, das Werkstattbrett ist eine Taste entfernt.

### 5.2 Tag – umsetzen

Der Hof ist offen, die Zeit läuft. Kunden erscheinen als Figuren am Hof **und** als Eintrag in der Ereignisleiste mit Symbol. Zeitraffer (`zeit.zeitraffer.knopf`) hält bei jedem Ereignis an, das eine Entscheidung verlangt (`zeit.zeitraffer_halt.meldung`). Werkstatt, Gutachten und Transporte laufen in Marktzeit parallel (R10 §K.1). Ziel: **keine 30 Sekunden ohne Entscheidung** (R10 Regel 19); gemessen mit `entscheidungsanteil_gemessen` (Abschnitt 14).

„Phase beenden" (`kopf.naechste_phase.knopf`) zeigt offene Punkte als Liste (`zeit.offene_punkte.frage`) – als Erinnerung, nie als Sperre.

### 5.3 Abend – verstehen

```
┌ Tagesabschluss · Tag 6 ──────────────────────────────────────────────────┐
│ Handelsspanne aus Verkäufen       2.140 €   +620 € gegenüber gestern       │
│   Die Winterreifen als Zugabe haben 180 € gekostet und den Abschluss       │
│   gesichert.                                                              │
│ Nach Standkosten und Steuer         610 €   −90 € gegenüber dem Wochenmittel│
│ Kasse in sieben Tagen             8.400 €   Werkstattrechnung am Donnerstag │
│ Markttage im Bestand (Mittel)        38     2 Langsteher                   │
│ Deine letzte Schätzung        6 % daneben   besser als letzte Woche         │
├───────────────────────────────────────────────────────────────────────────┤
│ Morgen: Händlerauktion in Lindhafen, drei Kombis im Angebot.               │
│ Noch 2 Verkäufe bis Kleinhändler.                                          │
│ Abend: [Arbeiten] [Ausruhen] [Greta treffen]                               │
│ [Bestandsbewertung öffnen]        [Nächster Tag]   [Speichern und beenden] │
└───────────────────────────────────────────────────────────────────────────┘
```

- **Fünf Zahlen** nach K3 §10.4: `abschluss.handelsspanne.beschriftung`, `abschluss.deckungsbeitrag.beschriftung`, `abschluss.liquiditaet.beschriftung`, `abschluss.standzeit.beschriftung`, `abschluss.schaetzung.beschriftung`. Jede mit Vergleich (`abschluss.vergleich_vortag.zeile`, `abschluss.vergleich_woche.zeile`) und höchstens einem Ursachensatz (`abschluss.ursache_zugabe.zeile`, `abschluss.ursache_standkosten.zeile`).
- **Eine** Vorschau (`abschluss.vorschau.titel`), **ein** nahes Ziel (`abschluss.naechstes_ziel.zeile`); nach einem roten Tag `abschluss.rueckschlag.hinweis` (R10 Regel 6).
- **Eine** Privatentscheidung (Abschnitt 4.10).
- „Nächster Tag" und „Speichern und beenden" gleich groß (`abschluss.naechster_tag.knopf`, `allgemein.speichern_beenden.knopf`); darüber `abschluss.guter_ausstieg.hinweis`.
- Lesedauer unter 15 Sekunden, überspringbar, im Werdegang nachlesbar (R10 §I.1).

Die Werkstattzahlen aus K10 §11 (Durchlaufzeit, Nacharbeit, Werkstattanteil, Fixkostendeckung, Stimmung) stehen **nicht** auf der ersten Ebene, sondern im Werkstattreiter des Werdegangs – sonst wären es zehn Zahlen. *Widerspruch zu K10 §11, hier aufgelöst zugunsten von K3 §10.4; offen für den Inhaber (O3).*

### 5.4 Vorschau auf morgen und Wiedereinstieg

Die Vorschau nennt in der ersten Spielstunde **immer etwas Neues** (R10 Regel 4). Beim Laden eines Spielstands erscheint die **Wiedereinstiegskarte** mit fünf Zeilen (`wiedereinstieg.karte.titel`, `wiedereinstieg.stand.zeile`, `wiedereinstieg.offen.zeile`, `wiedereinstieg.wartet.zeile`, `wiedereinstieg.rueckblick.zeile`, `wiedereinstieg.weiterspielen.knopf`) – die offene Schleife zeigt sich beim Zurückkommen, nicht beim Aufhören (R10 §H.1, Regel 26). Sie ersetzt den Hintergrundtext auf dem Ladebildschirm des Vorbilds.

---

## 6. Rückmeldung und Spielgefühl

**Rangfolge des Juice:** Verhandlung > Verkauf > Kauf > Reparatur > Erfolg > Pflicht. Waschen und Ordnen bekommen keinen eigenen Effekt (R10 Regel 21).

| Ereignis | Sichtbar | Hörbar | Dauer | Überspringbar |
|---|---|---|---|---|
| **Kauf** | Fahrzeug rollt auf seinen Stellplatz; Kasse zählt in 0,6 s herunter; „gebunden" in der Kopfleiste leuchtet kurz auf; erster Historieneintrag erscheint in der Akte | Schlüsselbund, Türschlag (je 3 Varianten) | 1,5 s | ja; ab dem 5. Mal 0,5 s |
| **Argument wirkt** | Kunde nickt; Stimmungswort wechselt mit kleinem Pfeil; Geduldspunkt bleibt | kurzer, warmer Ton | 0,4 s | – |
| **Argument verpufft** | Kunde verschränkt die Arme; Geduldspunkt erlischt | gedämpfter Ton | 0,4 s | – |
| **Verkauf** | Handschlag; kurze Kamerafahrt auf Auto und Kunde; die **Handelsspanne** fliegt vom Auto zur Kasse und zählt in 0,4–0,8 s hoch; darunter, ruhig und ohne Effekt, „Bleibt übrig"; dann 1 s Stille; der Stellplatz wird leer | Unterschrift, Schlüsselübergabe, ein Kassenklang | 2 s | ja; ab dem 5. Mal ohne Kamerafahrt |
| **Reparatur fertig** | Fahrzeug fährt aus der Halle; Zustandsform in der Liste wechselt; Eintrag in der Ereignisleiste | Werkzeugablage, Motorstart | 1 s | ja |
| **Mangel entdeckt** | Hinweis wird in die Baugruppe „geschrieben" | Stift auf Papier | 0,3 s | – |
| **Erfolg** | Einblendung oben rechts, 3 s, ohne Unterbrechung; im Gespräch bis zum Ende zurückgehalten | ein heller Ton | 3 s | ja |
| **Ausbau** | Vorher/Nachher als Überblendung am echten Hof | Baustellenklang, kurz | 2 s | ja |
| **Rückschlag** (Reklamation, Fehlkauf) | ruhige Zeile mit Ursache, dahinter das nächste Ziel | tiefer, kurzer Ton, kein Alarm | – | – |

**Regeln.** Jede Animation über einer Sekunde ist abschaltbar und wird nach dem fünften Mal kürzer (R10 Regel 12, 22). Keine Glücksspiel-Formsprache: keine Walzen, kein Aufdecken mit Spannungspause, kein „fast gewonnen" (R5 §5.3). Jede hörbare Rückmeldung hat ein sichtbares Gegenstück (Abschnitt 10). Die Zahl, die aufsteigt, ist immer die echte Zahl – nie eine Spielwährung.

---

## 7. Die bekannten Fehler der Vorbilder – und je eine Gegenmaßnahme

| Fehler | Beleg | Gegenmaßnahme | Prüfkriterium |
|---|---|---|---|
| **Menüchaos** | R10 Sog-Zerstörer 8 | Ein Knoten (Hof), eine Taste je Ansicht, höchstens zwei Ebenen (Abschnitt 3.3) | Jede Ansicht in ≤ 1 Taste oder ≤ 2 Klicks vom Hof |
| **Informationsflut** | R5 H2, R10 Zerstörer 4 | Fünf Zahlen am Abend, ein Satz statt Tabelle, Werte gestaffelt freigeschaltet (Abschnitt 12) | Testspieler nennt nach Minute 12 drei Zahlen richtig (R5 H2) |
| **Wartezeiten** | R10 §K.1, Zerstörer 7 | Parallelität, Zeitraffer mit Halt, keine Ladebalken im Spielfluss | Keine Leerlaufzeit über 20 s (R10 §R 9:00) |
| **Wiederholungsklicks** | R10 Befund 1, Regel 12 | Routinen, Mehrfachauswahl, „Letzten Vorgang wiederholen" ab dem dritten Mal (Abschnitt 8) | Tag 2 dauert kürzer als Tag 1 (R10 §R 24:00) |
| **Pflichtwege** | KONZEPT §4, F2 Standard A | Verwaltungsansicht; Probefahrt überspringbar; kein Gang über den Hof, um etwas zu öffnen | 0 Pflichtwege ohne Entscheidung |
| **Unklare Zahlen** | R6 Befund 12 („prices feel random") | Jede Zahl mit Fragezeichen: Herleitung, Ursache, Herkunft; Preis als Aufschlüsselung | Jede Preiszahl hat einen erreichbaren Erklärtext |
| **Pop-up-Unterbrechungen** | Inhaber-Beobachtung, R6 Befund 14 | Ereignisleiste statt Fenster; ein Dialog nur bei fälliger Entscheidung (L3) | 0 modale Fenster ohne Entscheidung |
| **Gemischte Sprache** | Inhaber sah bei *Car For Sale Simulator* deutsche und englische Texte nebeneinander; R6 Befund 10 (8 % der Patchnotizen betreffen Sprache) | Schlüsselsystem, Prüfung auf fehlende Schlüssel, kein Rückfall in die andere Sprache (Abschnitt 11) | 0 gemischtsprachige Texte (KONZEPT §10) |
| **Hektik durch schnelle Uhr** | ca. 1 Spielminute je Echtsekunde im Vorbild (KONZEPT §2) | Phasen auf Bestätigung, 10 min je Tag, Pause überall | Pause in jeder Ansicht verfügbar |
| **Ladebildschirm statt Wiedereinstieg** | KONZEPT §2, R10 §N.1 | Wiedereinstiegskarte | Karte in < 10 s gelesen |
| **Kein Controller** | *Car Dealership Simulator 2* ohne Controllerunterstützung (R6 §5) | Volle Controllerbedienung ab M2 (Abschnitt 9) | Jede Ansicht ohne Maus bedienbar |

---

## 8. Tempo und Automatisierung

**Grundsatz:** Automatisierung ersetzt Klicks, nicht Entscheidungen. Was eine Entscheidung enthält, bleibt beim Spieler; was keine enthält, wird Routine, Sammelaktion oder Delegation (R10 Regel 10).

| Werkzeug | Wie es funktioniert | Grenze |
|---|---|---|
| **Routinefall in einem Klick** | Prüfroutinen (K9 §13: Kurzrunde ab 10, Hausrunde ab 30 Besichtigungen), Aufbereitungspakete (K10 §4.3), Standardauftrag je Mangelart | Findet nur, was die eigene Diagnosestufe auch einzeln fände (K9 §13) |
| **Mehrfachauswahl** | Strg+Klick und Umschalt+Klick in der Bestandsliste, auf dem Controller Auswahlmodus mit X; Zähler `allgemein.auswahl.zeile`; Aktionen: Preis senken (`hof.preis_senken.knopf`), Paket anwenden (`werkstatt.paket_alle.knopf`), an den Großhandel | Höchstens die Fahrzeuge im Bestand; Bestätigung bei Verkauf unter Selbstkosten (`allgemein.bestaetigen.frage`) |
| **Letzten Vorgang wiederholen** | Taste R, erscheint ab dem dritten gleichen Vorgang (`allgemein.wiederholen.knopf`), zeigt vorher, was er tut (`allgemein.wiederholen_vorschau.hinweis`) | Nur unverbindliche oder umkehrbare Vorgänge; Rückgängig in der laufenden Phase (`allgemein.rueckgaengig.knopf`) |
| **Schnellverkauf** | An den Großhandel abgeben (`hof.schnellverkauf.knopf`): Gebot 82 % des Marktwerts minus 150 €, ohne Gewährleistung, jederzeit verfügbar, angeboten ab 60 Markttagen (K1 `grosshandel`, *Schätzung*). Der Abschlag steht vorher da (`hof.schnellverkauf.hinweis`) | Nie der beste Weg; er verhindert nur, dass ein Fehlkauf den Spielstand blockiert |
| **Delegation** | Mitarbeiter entscheiden im Rahmen (K10 §5.4) | Betrag je Vorgang begrenzt; moralische Entscheidungen (Offenlegung) nie delegierbar |
| **Zeitraffer** | Taste F oder Controller RT halten | Hält bei jedem Entscheidungsereignis |

Gemessen wird das mit `abkuerzung_genutzt`, `sammelaktion_ausgefuehrt` und `schnellverkauf_genutzt` (Abschnitt 14). Zielwert nach K9 §13: 3–6 Minuten je Besichtigung mit 4–8 Entscheidungen.

---

## 9. Steuerung: Maus, Tastatur, Controller, Steam Deck

### 9.1 Technischer Grundsatz

Alle Eingaben laufen über **Eingabeaktionen** (Godot `InputMap`), nie über feste Tastencodes; Buchstabentasten als **physische** Tasten (`physical_keycode`), damit WASD auch auf AZERTY richtig liegt. Jede Aktion ist frei belegbar. Die angezeigten Tastenhinweise folgen dem zuletzt benutzten Gerät.

### 9.2 Maus und Tastatur (Vorschlag)

| Aktion | Taste | Maus |
|---|---|---|
| Pause | Leertaste | Pausesymbol in der Kopfleiste |
| Hof / Einkauf / Werkstatt / Mitarbeiter / Ausbau / Werdegang / Auftragsbuch / Privat | 1 bis 8 | Reiter am oberen Rand |
| Bestandsliste ein/aus | Tab | – |
| Zurück, Pausemenü | Esc | Rechtsklick auf leere Fläche |
| Phase beenden | N | Knopf in der Kopfleiste |
| Hauptaktion der Karte bestätigen | Enter | Knopf |
| Letzten Vorgang wiederholen | R | – |
| Zeitraffer | F (halten oder umschalten) | Symbol |
| Hilfe zur Zahl unter dem Zeiger | F1 | Fragezeichen |
| Kamera verschieben / drehen / Abstand | WASD, Q/E / Mausrad | rechte Taste ziehen / Rad |
| Feste Blicke | Umschalt+1 bis 5 | – |
| Prüfmodus (Messleiste, Raster, Zustandsfarben, Kamerawerte) | F8 | – |

### 9.3 Controller

| Taste | Wirkung |
|---|---|
| A / B | bestätigen / zurück |
| X | Auswahlmodus (Mehrfachauswahl) |
| Y | Kontextaktion der Karte (Preis, Werkstatt, Großhandel) |
| LB / RB | Ansicht wechseln (1 bis 8) |
| LT / RT | Kamera näher / Zeitraffer halten |
| linker Stick, Steuerkreuz | Fokus in Listen und Knöpfen |
| rechter Stick | Kamera drehen |
| Start / Ansicht | Pausemenü / Bestandsliste |

Fokusführung ist Pflicht: Jedes Bedienelement ist mit dem Steuerkreuz erreichbar, die Fokusreihenfolge ist je Ansicht festgelegt, der Fokus ist sichtbar (Rahmen plus Hintergrund, nicht nur Farbe). Über Steam Input werden drei Aktionssätze angeboten: Hof, Menü, Gespräch.

### 9.4 Steam Deck

- **Auflösung 1280 × 800** als Bezugsgröße; Valve empfiehlt 1280 × 800 oder 1280 × 720 und verlangt, dass das kleinste Schriftzeichen bei 1280 × 800 **nicht unter 9 Pixeln** Höhe liegt, empfohlen sind **12 Pixel**; Text muss auf 30 cm Abstand lesbar sein (Steamworks, Steam-Deck-Kompatibilität, abgerufen 2026-11-28). *Ob sich die 9 Pixel auf Versalhöhe oder Zeilenhöhe beziehen, nennt die Quelle nicht.*
- **Eigener Zielwert (Vorschlag):** kleinste Schrift 12 px Zeichenhöhe bei 1280 × 800, Fließtext 16 px. Das Grundgerüst nutzt heute 11 px Schriftgröße für Nebentexte – bei Godot ist das die Schriftgröße, nicht die Zeichenhöhe, also darunter. Muss vor der Deck-Prüfung angehoben werden.
- **Layout:** Leisten in Anteilen statt Pixeln (Liste 28 %, Karte 32 %), mindestens 40 % Hof sichtbar.
- **Berührung:** Tippen wirkt wie Klick, Ziehen dreht die Kamera; Zielgröße für Knöpfe mindestens 44 × 44 px bei 1280 × 800 (*Schätzung*).
- **Texteingabe** (Suche, Schätzung, Limit) über die eingeblendete Steam-Bildschirmtastatur; Zahlenfelder zusätzlich mit Plus/Minus auf LB/RB. *Die genaue Steamworks-Funktion ist vor dem Bau gegen die Dokumentation zu prüfen.*

---

## 10. Barrierefreiheit

| Bereich | Maßnahme | Standard |
|---|---|---|
| Lesbarkeit | Textgröße 80–200 %, Oberflächengröße getrennt; Ziffern mit fester Breite in Tabellen | 100 % |
| Kontrast | Text gegen Grund mindestens 4,5:1 (WCAG-AA-Richtwert); heute gemessen 6,1 bis 15,8 (G6); Modus „hoher Kontrast" mit deckendem Grund | an |
| Farbe | Keine Information nur über Farbe: Ampel mit Form und Wort (`hof.ampel_gruen.beschriftung` bis `hof.ampel_rot.beschriftung`), Plus/Minus vor jedem Betrag, Zustandsformen in der Besichtigung; drei Farbmodi für Rot-Grün- und Blau-Gelb-Schwäche | an |
| Bewegung | Bewegungsunschärfe aus, „Bewegung reduzieren" ersetzt Kamerafahrten durch Schnitte und Hochzählen durch Sofortanzeige | aus / aus |
| Zeit | Pause überall, kein Zeitdruck, Phasen auf Bestätigung; Option „Ohne Zeitdruck" schaltet Kundenungeduld in Echtzeit ab (`einstellung.zeitdruck_aus.option`) | – |
| Motorik | Alles mit einer Hand per Maus oder per Controller; Halten statt gedrückt halten (`einstellung.halten_umschalten.beschriftung`); keine Doppelklick-Pflicht; Tasten frei belegbar | – |
| Hören | Jede hörbare Rückmeldung hat ein sichtbares Gegenstück; es gibt keine gesprochenen Dialoge im MVP, falls doch, dann mit Untertiteln | – |
| Kognition | Ein Satz statt Tabelle, Hilfe an jeder Zahl, Hinweise im Einstieg nur einmal und später nachlesbar | – |
| Bildschirmleser | Godot 4.5 hat nach eigener Ankündigung erstmals Bildschirmleser-Unterstützung erhalten; **vor dem Bau prüfen**, wie weit sie für eigene Steuerelemente trägt. Die Schlüsselstruktur (Abschnitt 11) liefert für jedes Element einen Namen | offen |

---

## 11. Lokalisierung von Anfang an

### 11.1 Das Schlüsselsystem

- **Ein sichtbarer Text = ein Schlüssel.** Muster `<bereich>.<id>.<feld>`, genau drei Teile, klein, `a-z 0-9 _`, keine Umlaute im Schlüssel (Kanon §13). Beispiel: `kopf.standkosten_heute.beschriftung`.
- **Felder** sagen, was der Text ist: `titel`, `knopf`, `beschriftung`, `zeile`, `hinweis`, `warnung`, `meldung`, `option`, `erklaerung`, `feld`, `frage`, `spalte`. Der Übersetzer weiß damit, wie viel Platz er hat.
- Jeder Eintrag nennt seinen **Bildschirm** und, wo nötig, einen **Kommentar** für den Übersetzer.
- **Quelle der Wahrheit** ist `daten/ui_texte.json`. Godot liest sie über eine kleine Textschicht (`T.t(schluessel, werte)` und `T.tn(schluessel, anzahl, werte)`); benannte Platzhalter passen direkt zu `String.format` mit einem Wörterbuch. *Vorschlag (Claude); ob stattdessen PO-Dateien für Godots `TranslationServer` erzeugt werden, entscheidet der Bau in M2.*

### 11.2 Regeln für Texte

1. **Keine zusammengesetzten Sätze.** Falsch: „Verdacht bei {bauteil}. Eine {pruefstufe} würde das klären." – der Artikel hängt am Geschlecht der Prüfstufe („ein Vollcheck", „eine Probefahrt"). Richtig: `fahrzeug.mangel_verdacht.hinweis` „Verdacht in der Baugruppe {bauteil}. Klären lässt sich das mit der Prüfstufe {pruefstufe}." Platzhalter stehen für **Namen, Zahlen und Beträge**, nie für Satzteile, und nie mit Artikel oder Fall davor.
2. **Ursachen sind ganze Sätze.** Kein „{betrag}, weil {ursache}", sondern je Ursache ein eigener Schlüssel (`abschluss.ursache_zugabe.zeile`).
3. **Benannte Platzhalter**, nie nummeriert, weil sich die Wortstellung ändert („{anzahl} vehicles selected" gegen „{anzahl} Fahrzeuge ausgewählt").
4. **Pluralformen** nach CLDR: Deutsch und Englisch brauchen `one` und `other`; erlaubt sind `zero`, `one`, `two`, `few`, `many`, `other`, damit Polnisch oder Russisch später ohne Formatwechsel dazukommen. Der Zählplatzhalter (`zaehlt`) steht in jeder Form.
5. **Zahlen, Beträge, Prozent, Datum** kommen aus dem Formatblock je Sprache: `{betrag} €` gegen `€{betrag}`, `{wert} %` gegen `{wert}%`. Im Text steht nie ein €-, %- oder Tausenderzeichen.
6. **Eigennamen** (Grauthal, Dornegg, Nordkranz, Lindhafen, Greta) bleiben in allen Sprachen gleich (Kanon `lokalisierung.namen`).
7. **Echte Umlaute** in deutschen Texten; „ue" statt „ü" ist ein Fehler.
8. **Kein Rückfall in die andere Sprache.** Fehlt ein Schlüssel, zeigt der Entwicklungsbau `⟦schluessel⟧` und meldet `fehlender_textschluessel_erkannt`; der Release-Bau wird mit fehlendem Schlüssel gar nicht erst gebaut.
9. **Begriffe einheitlich:** Handelsspanne, Bleibt übrig, Standkosten, Markttage, Differenzbesteuerung. Eine Begriffsliste je Sprache wächst mit der Datei.

### 11.3 Bestand der Sprachdatei

`daten/ui_texte.json`: **291 Schlüssel**, Deutsch und Englisch vollständig, **27 mit Pluralformen**, **90 mit Platzhaltern**, 26 Bereiche, 21 Bildschirme, davon 20 Pflichtbildschirme mit mindestens einem Schlüssel. Alle Texte sind Platzhalter im Sinn des Kapitels: Wortlaut und Ton prüft der Inhaber.

### 11.4 Die Prüfung (`tools/validate_ui_texte.py`)

| Nr | Prüft | Art |
|---|---|---|
| P1 | Aufbau, Pflichtfelder, Formatblock je Sprache | Fehler |
| P2 | doppelte Schlüssel in der Rohdatei | Fehler |
| P3 | jeder Schlüssel hat Deutsch **und** Englisch | Fehler |
| P4 | Namenskonvention, Bereich und Feld aus der erklärten Liste | Fehler |
| P5 | Platzhalter gleich in allen Sprachen und Pluralformen, benannt, Klammern paarweise | Fehler |
| P6 | Pluralformen vollständig, Zählplatzhalter in jeder Form | Fehler |
| P7 | keine Satzfragmente (Rand-Leerzeichen, Bindewort am Rand, nur Platzhalter, Fragmentnamen wie `teil1`) | Fehler |
| P8 | kein €-, %- oder Tausenderzeichen im Text | Fehler |
| P9 | jeder Pflichtbildschirm hat Schlüssel | Fehler |
| P10 | kein Umlaut-Ersatz im deutschen Text | Fehler |
| P11 | Eigennamen im Englischen unverändert | Fehler |
| P12 | **jeder verwendete Schlüssel existiert**: Aufrufe `T.t`, `T.tn`, `tr`, `tr_n` in Godot-Skripten und Schlüssel in Backticks in diesem Kapitel | Fehler |
| W1–W5 | gleicher Text in beiden Sprachen, Überlänge, fehlender Zusammenhang, Verhältniswort am Ende, Knopftext über 40 Zeichen | Warnung |

P12 ist die geforderte **Prüfung auf fehlende Schlüssel als Test**: Sobald die Oberfläche Texte über `T.t(...)` holt, bricht jeder unbekannte Schlüssel die Prüfung. Heute findet sie im Godot-Code **null** Aufrufe, weil die Oberfläche noch feste Texte hat (F3) – ehrlich gesagt: Der Test ist scharf, hat aber im Code noch nichts zu prüfen. Im Kapiteltext prüft er jeden Schlüssel in Backticks.

### 11.5 Warum die Beispieldatei ersetzt wurde

`daten/ui_texte_beispiel.json` (125 Schlüssel) war als Format brauchbar und lief fehlerfrei durch die alte Prüfung. Ersetzt wurde sie aus vier Gründen: (1) Sie war als Beispiel gekennzeichnet und nannte sich „K3 Bedienkonzept", K3 ist aber das Erfolgskapitel. (2) Sie benutzte „Rohertrag" für die Ebene-1-Zahl (Ä1). (3) Sie enthielt zwei zusammengesetzte Sätze (`… Eine {pruefstufe} würde das klären`, `{betrag}, weil {ursache}`), die die alte Prüfung nicht fand. (4) Es fehlten Besichtigung, Mitarbeiter, Quest-Log, Morgenbrief, Kopfleiste und Einstieg. Alle brauchbaren Einträge sind in `daten/ui_texte.json` übernommen.

---

## 12. Onboarding: die ersten 15 Minuten

**Grundsätze.** Geführt, überspringbar (`einstieg.ueberspringen.frage`), kein Textwand-Tutorial. Jede Stufe bringt **genau ein** neues Element und verlangt eine Entscheidung. Die Kopfleiste füllt sich schrittweise: am Anfang nur Tag und Kasse, die übrigen Felder erscheinen, wenn sie zum ersten Mal Bedeutung haben (gegen Informationsflut, R5 H2). Der erste Tag dauert hier rund 15 Minuten statt der Standard-10, weil jedes Element einmal erklärt wird.

**Gegen den Abbruch nach Minute 12.** Die Hypothese aus R10 §O.2: In Minute 5 bis 12 wiederholen sich Handlungen ohne neue Entscheidung, ab Minute 12 erkennt der Spieler „das Nächste ist dasselbe, nur größer". Darum (1) wiederholt sich in den ersten 15 Minuten **keine** Handlung ohne neue Wendung, (2) kommt die neue Entscheidungsart in **Minute 11**, vor dem Kipppunkt statt in R10s spätester Zeile „≤ 14 min", (3) steht in **Minute 12:30** das erste Ziel mit Restweg sichtbar da, und (4) zeigt die Vorschau auf Tag 2 etwas, das es an Tag 1 nicht gab. *Die Ursache des Kippens ist nicht bewiesen (F1 offen); die Maßnahmen setzen an gemessenen Schwächen an und gelten unabhängig davon.*

| Minute | Was passiert | Neues Element | Entscheidung | Schlüssel |
|---|---|---|---|---|
| 0:00–0:30 | Bild auf dem Hof, kein Logo-Zwang. Gretas Zettel an der Tür. | Hof und Kopfleiste (nur Tag, Kasse) | – (Zeit bis zur ersten Handlung < 30 s) | `einstieg.greta_notiz.zeile` |
| 0:30–1:30 | Einkaufsbörse öffnet sich mit **drei** Angeboten | Anzeigenliste mit Preislabel und Grenzpreis | Welches Angebot ansehen? | `einstieg.erstes_angebot.hinweis` |
| 1:30–3:00 | Besichtigung, Sichtprüfung kostenlos; ein Hinweis an den Reifen | Baugruppenliste mit Befund | Weiter prüfen oder nicht? | `einstieg.erster_mangel.hinweis` |
| 3:00–4:30 | Gespräch mit dem Verkäufer | Gesprächsfenster: Stimmung als Wort, Beleg als Argument | Mangel ansprechen oder Preis drücken? (zwei Hebel, R10 §R 5:00) | `verhandlung.stimmung.beschriftung` |
| 4:30–5:00 | Kauf mit Juice; Fahrzeug rollt auf den Platz | Fahrzeugakte mit erstem Historieneintrag; „gebunden" erscheint oben | – | `fahrzeug.akte.titel` |
| 5:00–6:30 | Werkstatt: Reifen und eine Kleinigkeit | Auftragszettel mit Teilequalität, Kosten und Dauer vorher | Notlösung, Standard oder Neuteil? | `werkstatt.kosten_dauer.zeile` |
| 6:30–8:00 | Auszeichnen | **Die zwei Ebenen**: Handelsspanne und „Bleibt übrig"; „Standkosten heute" erscheint oben | Welcher Preis, gemessen an der Marktspanne? | `einstieg.zwei_ebenen.hinweis` |
| 8:00–9:00 | Zeitraffer bis zum ersten Kunden; währenddessen zweites Angebot ansehbar | Zeitraffer mit Halt, Marktuhr | Raffen oder parallel einkaufen? | `zeit.zeitraffer.knopf` |
| 9:00–11:00 | Erster Kunde: Bedarf erfragen, Beleg vorlegen, Einwand beantworten | Kundenkarte, Einwand, Zugabe statt Rabatt | Welche Fragen, welcher Beleg, welche Zugabe? | `verhandlung.zugestaendnis.knopf` |
| **11:00–12:00** | Der Kunde will seinen alten Wagen in Zahlung geben | **Neue Entscheidungsart: Inzahlungnahme** | Annehmen, zu welchem Wert, oder ablehnen? | `einstieg.inzahlungnahme_neu.hinweis` |
| 12:00–13:00 | Handschlag, Verkauf mit vollem Juice | Erstes Ziel mit Restweg, Balken **nicht** bei null (Tag 1 ist eingetragen) | – | `abschluss.naechstes_ziel.zeile` |
| 13:00–14:30 | Abendabschluss | Fünf Zahlen mit Ursache, eine Vorschau, Privatentscheidung | Wie den Abend verbringen? | `privat.abend.frage` |
| 14:30–15:00 | Guter Ausstiegspunkt, Autospeicherung | Vorschau: der eingetauschte Wagen hat eine Historienlücke, morgen Händlerauktion | Weiter oder aufhören? | `abschluss.guter_ausstieg.hinweis` |

**Messung.** Jede neue Entscheidungsart löst `neue_entscheidungsart_eingefuehrt` mit Spielminute aus; der Prototyp besteht, wenn die Inzahlungnahme im Median vor Minute 12 kommt und die drei Abbruchfragen aus R10 §R nach 15 Minuten mit Ja beantwortet werden. *Zeiten sind Platzhalter und nach den ersten Tests zu korrigieren.*

**Was danach kommt (Ausblick bis Minute 30):** Tag 2 beginnt mit der Wiedereinstiegs- oder Morgenkarte, die Prüfroutine steht noch nicht (erst ab 10 Besichtigungen), dafür die erste Auktion; der erste Ausbauschritt (Schild oder zweite Reihe) ist an Tag 2 bezahlbar (R10 Regel 14).

---

## 13. Zahlen, Herkunft und was unsicher bleibt

| Zahl | Wert | Herkunft |
|---|---|---|
| Tageslänge | 10 min (3–30) | Kanon §6; ENTSCHEIDUNGEN-OFFEN F4 nennt 5–20 als Regler – **Widerspruch**, hier gilt der Kanon |
| Marktzeit | Faktor 7 (3–10) | Kanon §6, K1 `zeit` |
| Angebote je Morgen | 5–8, im Einstieg 3 | R10 §H.2; Einstieg *Schätzung* |
| Zahlen im Abendabschluss | höchstens 5 | R10 Regel 5, K3 §10.4 |
| Lesedauer Abend / Wiedereinstieg | < 15 s / < 10 s | R10 §I.1, §N.1 |
| Großhandel | 82 % Marktwert − 150 €, ab 60 Markttagen | K1 `grosshandel`, *Schätzung* |
| Ampelschwellen | 30 / 56 / 90 Markttage | Grundgerüst, R1 §3.2; gegen K1 abzugleichen |
| Animationsdauern | 0,3–3 s | R10 §L (0,4–0,8 s Hochzählen, 1,5–2 s Kamerafahrt); übrige *Schätzung* |
| Schrift Steam Deck | min. 9 px, empfohlen 12 px bei 1280 × 800 | Steamworks-Dokumentation (Abschnitt 9.4) |
| Eigene Schriftziele | 12 px kleinste, 16 px Fließtext | *Schätzung (Claude)* |
| Knopfgröße Berührung | 44 × 44 px | *Schätzung (Claude)* |
| Kontrastziel | 4,5:1 | WCAG-AA-Richtwert für Text |
| Leerlaufziel | ≤ 25 % in den ersten 15 min | R5 H3 |

---

## 14. Messbarkeit: die Kanon-Ergänzungen dieses Kapitels

Ohne Messung bleiben die Ziele dieses Kapitels Behauptungen. `daten/kanon_vorschlaege/u1_bedienkonzept.json` ergänzt den Kanon um zehn Ereignisse und acht Statistiken; die Datei lag aus einem früheren Durchgang vor, wurde geprüft und **unverändert** übernommen (`tools/kanon_check.py` läuft fehlerfrei, Abschnitt 16).

| Ereignis | Misst | Ziel aus |
|---|---|---|
| `bildschirm_gewechselt` | Klickwege, Tastenanteil | L2, Abschnitt 3.3 |
| `wiedereinstiegskarte_gezeigt` | Wiedereinstieg, Überspringen | Abschnitt 5.4 |
| `tagesabschluss_gelesen` | Lesedauer, Überspringen | Abschnitt 5.3 |
| `hilfetext_geoeffnet` | welche Zahl unklar ist | Abschnitt 7 „Unklare Zahlen" |
| `abkuerzung_genutzt` | Wiederholen, Tastenkürzel | Abschnitt 8 |
| `sammelaktion_ausgefuehrt` | Mehrfachauswahl | Abschnitt 8 |
| `schnellverkauf_genutzt` | Großhandel mit Abschlag | Abschnitt 8 |
| `entscheidungsanteil_gemessen` | Anteil Zeit mit offener Entscheidung | Abschnitt 5.2, R10 Regel 19 |
| `neue_entscheidungsart_eingefuehrt` | Minute der neuen Entscheidungsart | Abschnitt 12 |
| `fehlender_textschluessel_erkannt` | fehlender Schlüssel zur Laufzeit | Abschnitt 11.2 Regel 8 |

Statistiken dazu: `bildschirmwechsel`, `abkuerzungen_genutzt`, `hilfetexte_geoeffnet`, `hoechster_entscheidungsanteil`, `tagesabschluesse_gelesen`, `wiedereinstiege`, `schnellverkaeufe`, `neue_entscheidungsarten`. Alle Messwerte bleiben lokal; Übermittlung nur nach Opt-in (F17 Standard).

---

## 15. Offene Punkte für den Projektinhaber

| Nr | Frage | Vorschlag (Claude) | Was ohne Antwort gebaut wird |
|---|---|---|---|
| O1 | **Begriff der Ebene-1-Zahl.** V8 schreibt „Rohertrag (Handelsspanne)", Kanon und K1 trennen beide Begriffe. | In der Oberfläche „Handelsspanne", „Rohertrag" nur im Hilfetext nach Kanon | „Handelsspanne"; umschaltbar über die Sprachdatei |
| O2 | **Tastenbelegung 1–8 für Ansichten** statt für Kamerablicke | ja, Kamerablicke auf Umschalt+1–5 | wie vorgeschlagen, frei belegbar |
| O3 | **Werkstattzahlen am Abend:** K10 §11 will fünf Werkstattzahlen, K3 §10.4 fünf Betriebszahlen | Betriebszahlen auf Ebene 1, Werkstatt im Werdegang | wie vorgeschlagen |
| O4 | **Erster Tag 15 statt 10 Minuten** | ja, nur im Einstieg | wie vorgeschlagen |
| O5 | **F1 „nervt"-Marker** (blockierend laut R5) | erklären lassen; die Minute-11-Maßnahme bleibt unabhängig davon | Standard aus ENTSCHEIDUNGEN-OFFEN |
| O6 | **Wortlaut und Ton** der 291 Texte | Duzen, kurz, sachlich | wie in `daten/ui_texte.json` |

**Weitere offene Punkte (nicht Inhaber):** K1-Kapiteltext fehlt, Begriffe und Ampelschwellen sind gegen K1 abzugleichen · `tools/validate_daten.py` führt `ui_texte.json` bereits in seiner Landkarte (parallel umgestellt), zwei Kommentare dort nennen noch den alten Dateinamen · Kanon `lokalisierung.beispiele` nennt `oberflaeche.abrechnung.standkosten` mit Pflichtfeld `text`; die Oberflächendatei benutzt Bildschirmbereiche statt `oberflaeche` – zu vereinheitlichen, wenn die Kanon-Datensätze ihre Texte bekommen · Bildschirmleser in Godot 4.5 prüfen · Steam-Bildschirmtastatur-Funktion prüfen.

---

## 16. Prüfung: was wirklich gelaufen ist

Ausgeführt am 2026-11-28 im Projektordner `Autohaus/`:

- `python3 tools/validate_ui_texte.py` – **IN ORDNUNG**: 291 Schlüssel, 27 mit Pluralformen, 90 mit Platzhaltern, 0 Fehler, 0 Warnungen; P12 hat 158 Schlüsselverwendungen in diesem Kapitel geprüft, alle vorhanden; im Godot-Code 0 Verwendungen (F3).
- `python3 -m unittest discover -s tools -t tools -p "test_validate_ui_texte.py"` – **86 Tests, alle grün**, darunter 54 mit absichtlich beschädigten Dateien und 9 Tests zur Schlüsselverwendung.
- `python3 tools/kanon_check.py` – **IN ORDNUNG**, Kanon mit allen acht Vorschlagsdateien einschließlich `u1_bedienkonzept.json`.
- `python3 tools/validate_daten.py` – 0 Fehler; `ui_texte.json` wird erkannt, ohne Warnung.
- `python3 -m unittest test_kanon` – zwei Fehlschläge, beide aus `kanon_vorschlaege/k1_preismodell.json` (Ziffern in der Schnittstelle `inseratsniveau`, Bereich der Statistik `belegung_mittel`), nicht aus diesem Kapitel; K1 zu melden. Die ganze Werkzeug-Testsammlung (`python3 -m unittest discover -s tools -t tools`): 947 Tests, genau diese zwei Fehlschläge.

Nicht geprüft: das Gebaute in Godot selbst (kein Godot im Prüflauf dieses Kapitels; Bewertung aus dem Quelltext), Lesbarkeit am echten Steam Deck, alle Zeitangaben des Einstiegs (Platzhalter bis zum ersten Test).
