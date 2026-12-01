# Kapitel 06 – Produktion, Meilensteine und Veröffentlichung auf Steam

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Engine:** Godot 4 (Grundgerüst gebaut mit 4.5.1, Ziel 4.7.2)
**Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`)*. Bestätigt vom Projektinhaber sind nur V1 bis V9 in `docs/INHABER-VORGABEN.md`. Die Meilensteinnamen M1 bis M6 stammen aus `KONZEPT.md` §15 (Entwurf). F14 (Name), F15 (Preis), F16 (Early Access) und F17 (Telemetrie) aus `ENTSCHEIDUNGEN-OFFEN.md` sind **nicht** umentschieden: Dieses Kapitel plant mit ihren Standardvorschlägen und sagt, wo sie den Plan verändern würden.
**Zahlen:** Jede Zahl ist **Platzhalter** mit Herkunft (Quelle mit Abrufdatum, Projektdokument oder *Schätzung*). Jeder **kostenpflichtige** Posten trägt das Wort „kostenpflichtig“ in seiner Zeile.
**Kein Rechts- und kein Steuerrat.** Abschnitte 9 und 10 benennen, was eine Fachperson prüfen muss.

**Zugehörige Dateien:** `daten/meilensteine.json` (Meilensteine, Arbeitspakete, Abnahmekriterien, Steam-Termine, Kosten, Szenarien, Risiken), `tools/validate_meilensteine.py` und `tools/test_validate_meilensteine.py`.

---

## 0. Kurzfassung

1. **Heute** gibt es ein sauberes Konzept mit 17 Kapiteln, einen geprüften Kanon (360 Ereignisse, 333 Statistiken, gezählt am 2026-11-28) und ein Godot-Grundgerüst, das einen Hof mit 22 Autos zeigt und die V8-Rechnung je Fahrzeug anzeigt – aber **nichts spielen lässt**: kein Kaufen, kein Verkaufen, kein Verhandeln, keine Zeit, keine Einleitung. Der Inhaber hat das zu Recht „sehr raw“ genannt.
2. **Der nächste Schritt ist nicht mehr Konzept, sondern Code.** Die ersten elf Arbeitspakete (M1) bauen den Regelkern, der Kaufen, Reparieren, Verhandeln und Verkaufen deterministisch rechnet. Der erste Spieltag mit Oberfläche und geführtem Einstieg ist M2.
3. **Aufwand (Schätzung):** 59,5 Personenwochen zu 40 Stunden im Mittel, Spanne 37 bis 91,5. Bei 20 Wochenstunden und 25 % Puffer sind das rund **149 Kalenderwochen (knapp drei Jahre)** bis 1.0, bei 40 Wochenstunden rund 74 Kalenderwochen.
4. **Erster spielbarer Kern** (Ende M2) liegt bei 20 Wochenstunden nach rund 56 Kalenderwochen, bei 40 Wochenstunden nach rund 28.
5. **Steam:** Steam-Direct-Gebühr 100 USD je Spiel, rückholbar ab 1.000 USD bereinigtem Umsatz; 30 Tage zwischen Gebühr und Release; Coming-soon-Seite mindestens zwei Wochen sichtbar; Inhaltsfragebogen mit KI-Abschnitt und Altersfreigabe (für Deutschland kostenlos über Steams eigenen Fragebogen) – alles gesucht am 2026-11-28, Quellen in §15.
6. **Strategie:** Store-Seite zu Beginn von M4 (bei 20 Wochenstunden rund elf Monate vor Release), Wunschlisten-Test als Stoppstelle (Ziel ≥ 1.500 nach sechs Wochen), kostenlose Demo und Next Fest in M5, **kein Early Access** (F16-Standard), Einmalkauf 19,99 € (F15-Standard), Release erst ab 10.000 Wunschlisten.
7. **Geld, ehrlich:** Je verkauftem Exemplar bleiben nach Umsatzsteuer, Regionalpreisen, Rabatten, Rückerstattungen und Steam-Anteil rund **7,57 €** von 19,99 € (Schätzung, §9.2). Im ersten Jahr ergibt das je nach Szenario 6.900 €, 37.700 € oder 98.100 € nach Steuern – bei rund 3.000 Arbeitsstunden **2,33 €, 12,67 € oder 32,97 € je Stunde**. Pflichtkosten bis Release: rund 120 €; empfohlene Kosten zusammen rund 2.500 €.
8. **Größte Risiken:** voller Markt, Zeitbedarf, Bewertungseinbruch beim 1.0-Start. Gegenmittel: zwei Entscheidungsstellen mit Messwerten (nach M1 und M4), Demo statt Early Access, Release-Tor mit automatischen Prüfungen.

---

## 1. Ausgangslage heute

### 1.1 Was es gibt (gelesen am 2026-11-28)

| Bereich | Bestand | Zustand |
|---|---|---|
| Konzept | `KONZEPT.md`, `INHABER-VORGABEN.md`, `ENTSCHEIDUNGEN-OFFEN.md` (F1–F17), Kapitel 00–04a, K1–K6, K8–K10, Recherche R1–R12 | vollständig als Vorschlag |
| Daten | 16 JSON-Dateien in `daten/` (einschließlich `meilensteine.json`) und 12 Vorschlagsdateien in `daten/kanon_vorschlaege/` | geprüft: `kanon_check.py` 0 Fehler (§14) |
| Referenz-Simulationen | `tools/preissim.py` (K1), `tools/verhandlungssim.py` (K2) mit Tests | laufen; **K1 liefert zu hohe Margen** (siehe 1.3) |
| Godot | `godot/project.godot`, `szenen/hof.tscn` + `hof.gd`, `skripte/daten.gd`, `fahrzeug_bauer.gd`, `hof_bauer.gd`, `karosserie.gd`, `kalkulation.gd`, `oberflaeche.gd`; Daten `godot/daten/hof.json`, `fahrzeuge_graubox.json` | Hof-Modell zum Anschauen; Befunde G1–G12 in 04 §2.3 |

### 1.2 Was fehlt, damit es ein Spiel ist

Aus `godot/README.md` („Es gibt noch keine Spiellogik“) und 04 §2.3:

- keine **Zeit** (kein Tag, keine Phasen, kein Zeitraffer);
- kein **Einkauf** (keine Angebote, keine Prüfung), keine **Werkstatt-Aufträge**;
- kein **Kunde**, kein **Verkaufsgespräch** (V9), keine **Abrechnung am Abend** (V8, zweite Ebene);
- kein **Speichern**, kein **Hauptmenü**, keine **Einleitung** (der Minutenplan in 03 §12 ist nur Papier);
- Rechnung in der Darstellungsschicht (`kalkulation.gd`, G4), Zustandsskala umgekehrt (G1), Texte fest im Code (G9), 2.428 Draw Calls bei 22 Autos (G10, gemessen in 04 §2.1).

### 1.3 Bekannte offene Befunde, die den Plan bestimmen

| Nr | Befund | Folge für die Produktion |
|---|---|---|
| B1 | K1/K2-Simulation ergibt Handelsspanne 29,5 %, Rohertrag 14,1 %, Umsatzrendite 3,32 % – gegen V8 (Spanne um 10 %, Rendite um 1 %) | Arbeitspaket `ap_v8_kalibrierung` steht **vor** den Golden-Vektoren; die Abnahme von M1 misst die V8-Korridore, nicht die heutigen Simulationswerte |
| B2 | Winterlager-Konflikt in K1 (Saison im Kalender, Standkosten in Marktzeit) | im selben Paket zu klären; ohne Klärung keine Golden-Vektoren für Saisonfälle |
| B3 | Grundgerüst ist ein Hof-Modell ohne Handel und Einleitung | M1 baut den Handel im Kern, M2 macht ihn spielbar |

### 1.4 Charakter- oder Aufbauspiel? Was das für die Produktion heißt

Antwort an den Inhaber (ausführlich in K6 §2): **Mischung.** Der Charakter wächst aus seinen Taten (Historie, Ruf, Meisterschaft), der Hof wird ausgebaut wie in einem Aufbauspiel – aber **ohne Angreifen und ohne Wartezeiten**. Für die Produktion folgt daraus die Reihenfolge: zuerst der Handel (das, was der Charakter *tut*), dann der Ausbau (wo es *sichtbar* wird). Ein Aufbauspiel ohne guten Handel wäre ein weiterer Klon; ein guter Handel ohne Ausbau verliert nach zwei Stunden den Sog (K6 §9, „Erste Vergrößerung“). Darum liegt der Ausbau in M3, nicht später.

---

## 2. Planungsgrundlagen

### 2.1 Einheiten

- **Personenwoche (PW):** 40 Arbeitsstunden einer Person mit KI-Unterstützung. Darin steckt: Code schreiben lassen und prüfen, Tests ausführen, spielen, Texte lesen, Daten pflegen. *Schätzung.*
- **Kalenderwoche:** PW × 40 / Wochenstunden × (1 + Puffer). Standard: **20 Wochenstunden** (Nebenprojekt) und **25 % Puffer** – also 2,5 Kalenderwochen je Personenwoche. Beides steht in `meilensteine.json` → `planung` und ist dort änderbar; der Prüfer rechnet den Kalender neu.
- Die Wochenstunden des Inhabers sind **nicht bekannt** (offener Punkt O1, §13).

### 2.2 Warum diese Größenordnung

Eine KI schreibt Code schnell, aber **Prüfen, Spielen und Entscheiden** bleiben Menschenzeit. Die teuren Stellen sind nicht das Tippen, sondern: Python und GDScript auf den Cent gleich bekommen (04 §19, Wahrscheinlichkeit „hoch“), Oberflächen so lange ändern, bis Fremde sie ohne Hilfe bedienen (RITE-Runden, R5 §4.4), und Optik, die auf einer Store-Seite besteht. Die Spannen in den Arbeitspaketen (min bis max) bilden das ab. *Es gibt in den Quellen R1–R12 keine belastbare Zahl, wie lange ein Ein-Personen-Simulationsspiel braucht; die Werte sind Schätzung und werden nach M1 an der echten Geschwindigkeit nachkalibriert.*

### 2.3 Gesamtbild

| Meilenstein | PW min | PW mittel | PW max | Kalenderwochen (20 h) | Ende (20 h, ab 2026-11-28) | Kalenderwochen (40 h) |
|---|---|---|---|---|---|---|
| M0 Konzept | 0 | 0 | 0 | 0 | erledigt | 0 |
| M1 Regelkern | 7,5 | 11,5 | 18,5 | 28,8 | Mitte Juni 2027 | 14,4 |
| M2 Spielbarer Kern | 6,5 | 11,0 | 17,0 | 27,5 | Ende Dezember 2027 | 13,8 |
| M3 Tiefe | 8,5 | 13,0 | 18,5 | 32,5 | August 2028 | 16,3 |
| M4 Vertical Slice | 6,0 | 10,0 | 17,0 | 25,0 | Anfang Februar 2029 | 12,5 |
| M5 Demo | 5,0 | 8,0 | 12,0 | 20,0 | Ende Mai 2029 | 10,0 |
| M6 Release | 3,5 | 6,0 | 8,5 | 15,0 | September 2029 (Release Anfang Sept.) | 7,5 |
| **Summe** | **37,0** | **59,5** | **91,5** | **148,8** | | **74,4** |

Berechnet von `tools/validate_meilensteine.py` (Ausgabe in §14). Die Daten sind **keine Zusage**; sie zeigen, was die Schätzung bedeutet, wenn man sie ernst nimmt.

---

## 3. Die Meilensteine M0 bis M6

Jeder Meilenstein hat in `meilensteine.json`: Ziel, Abhängigkeiten, Arbeitspakete mit Dateien und Wochen (min/mittel/max), Abnahmekriterien (Messgröße, Vergleich, Zielwert, Einheit, Messmethode), Risiken. Der Prüfer verlangt, dass jedes Kriterium **messbar** ist und kein reines Adjektiv („stabil“, „flüssig“, „intuitiv“) – ein weiches Wort ist nur mit einer Zahl daneben erlaubt.

### 3.1 M0 Konzept – erledigt

Abnahme: `kanon_check.py` 0 Fehler, `validate_daten.py` 0 Fehler (beides am 2026-11-28 erfüllt, §14). **Risiko:** Das Konzept wächst weiter, ohne dass Code entsteht. **Gegenmaßnahme:** Konzeptarbeit ab jetzt nur noch, wenn ein Arbeitspaket sie braucht.

### 3.2 M1 Regelkern (11,5 PW, Spanne 7,5–18,5)

**Ziel:** Deterministischer Regelkern für Einkauf, Reparatur, Verkauf mit Verhandlung und Tagesablauf, ohne Grafik testbar; Python und Godot rechnen gleich.

| Paket | Inhalt | Dateien | PW |
|---|---|---|---|
| `ap_godot_47` | auf Godot 4.7.2 heben; Bildmodus liefert dieselbe `FERTIG`-Zeile | `godot/project.godot`, `szenen/hof.gd`, `README.md` (G11) | 0,5 |
| `ap_datenkopie` | Kopie von `daten/` nach `godot/daten/kern/` mit Manifest und SHA-256; `daten.gd` liest nur die Kopie (G8, G12) | `tools/baue_godot_daten.py` (neu), `skripte/daten.gd` | 1 |
| `ap_testlaeufer` | eigener Testläufer, Kernreinheitsprüfung (04 §3.1, §12.2) | `godot/tests/laeufer.gd`, `tools/pruefe_kernreinheit.py` (neu) | 0,5 |
| `ap_kern_basis` | Kalender, Zufallsstrom über SHA-256, Ereignisprotokoll, Statistik, Trigger | `godot/kern/zeit/`, `zufall/`, `ereignisse/` | 1,5 |
| `ap_v8_kalibrierung` | Preismodell auf V8 kalibrieren (B1), Winterlager (B2) | `daten/preismodell.json`, `tools/preissim.py` | 1 |
| `ap_golden_wirtschaft` | Golden-Vektoren, V8-Musterrechnung als Fall 1; `kalkulation.gd` wird reine Anzeige | `tools/erzeuge_golden.py`, `godot/kern/wirtschaft/*.gd` | 1,5 |
| `ap_graubox_kanon` | Zustandsskala drehen, Typ-IDs und Bauformen nach Kanon, „Tag 6 · 42 Markttage“ (G1–G3, G7) | `godot/daten/fahrzeuge_graubox.json`, `karosserie.gd`, `hof.gd`, `oberflaeche.gd` | 0,5 |
| `ap_handel_kern` | `befehl()` und `schritt()`; drei Angebote, Sichtprüfung, eine Reparatur, Kunde, Abrechnung | `godot/kern/spiel.gd`, `kern/einkauf/`, `kern/werkstatt/`, `kern/verkauf/` | 2 |
| `ap_verhandlung_kern` | Verkaufsgespräch als Spiegel von `verhandlungssim.py`: Einwand, Beleg, Zugabe, Inzahlungnahme | `godot/kern/verhandlung/`, `daten/verhandlung.json` | 1,5 |
| `ap_textmodus` | Textmodus auf der Python-Referenz, damit Inhaber und Tester die Regeln ohne Grafik spielen | `tools/spiele_text.py` (neu) | 0,5 |
| `ap_replays_bots` | drei Pflicht-Replays, Bot-Händler 100 Tage, Speichern-Laden-Gleichheit (04 §12.4) | `godot/tests/replays/`, `tools/bot_haendler.py` (neu) | 1 |

**Abnahmekriterien** (alle in `meilensteine.json`, je mit Messmethode):

| ID | Kriterium | Ziel |
|---|---|---|
| `ak_m1_golden` | Abweichung Golden-Vektoren Python ↔ Godot | = 0 Cent |
| `ak_m1_replay` | Replays mit gleicher SHA-256-Prüfsumme | = 3 |
| `ak_m1_laden` | Abweichung „Tag 50 speichern, laden, bis 100“ gegen „durchgespielt“ | = 0 |
| `ak_m1_rohertrag` | Rohertrag je Fahrzeug, ehrlicher Bot, Mittel über 20 Seeds | ≤ 18 % (V8: 10–18 %) |
| `ak_m1_rendite` | Umsatzrendite nach allen Kosten, Median | ≤ 2 % (V8: 1,0–1,4 %) |
| `ak_m1_betrug` | Vorsprung des ehrlichen Bots vor dem Betrugs-Bot | ≥ 5 % (F6-Standard) |
| `ak_m1_reinheit` | verbotene Aufrufe in `godot/kern/` | = 0 |
| `ak_m1_t1` | Tester, die nach 20 Minuten Textmodus Rohertrag und „Bleibt übrig“ richtig erklären | ≥ 4 von 5 |

**Stand M1 (2026-11-28, gebaut und getestet):**
- **Erledigt:** `ap_godot_47`, `ap_datenkopie`, `ap_testlaeufer`, `ap_kern_basis`, `ap_v8_kalibrierung`, `ap_golden_wirtschaft`, `ap_graubox_kanon`, `ap_handel_kern` und `ap_verhandlung_kern`.
- **`ap_graubox_kanon`:**
  - Zustandsskala gedreht (1 = neuwertig … 5 = nicht fahrbereit, G1).
  - Typen und Bauformen folgen dem Kanon (G2, G3).
  - Standzeit heißt `standzeit_markttage` und wird überall als „Tag 6 · 42 Markttage“ gezeigt (G7).
  - Der Validator meldet ein altes `standtage` oder einen Zustand außerhalb von 1 bis 5 als Fehler.
- **`ap_golden_wirtschaft`:** `godot/kern/wirtschaft/` (`markt.gd`, `bewertung.gd`, `kalkulation.gd`) spiegelt `tools/preissim.py`; dafür nutzt `preissim._samen` jetzt SHA-256 statt BLAKE2b, weil Godot BLAKE2b nicht kennt.
- **Golden-Datei `godot/tests/golden/wirtschaft.json`:**
  - 388 Marktursachen, 64 Indexfälle und 60 gestreute Fahrzeuge;
  - je Fahrzeug Marktwert, alle Teilfaktoren, Einkaufsgrenze, Standkosten, Gewährleistung, HU und Steuer;
  - dazu die V8-Musterrechnung (VK 18.000 €, EK 15.300 € → USt 431,09 €).
- **Ergebnis:** Godot trifft alles auf 0 Cent (`ak_m1_golden` erfüllt), und eine Gegenprobe mit einem verfälschten Cent wird erkannt.
- **`ap_handel_kern`:**
  - `tools/spiel_ref.py` (Python-Referenz) und `godot/kern/spiel.gd` mit `befehl()` und `schritt()` in der Reihenfolge aus 04 §6.3.
  - Die Kette: drei Angebote je Spieltag, Sichtprüfung, Kauf, Reparatur in der eigenen Werkstatt, Inserat, Kunde, Abrechnung mit 19/119 auf die Marge, Gewährleistungsrücklage, Tagesabschluss, `liquiditaetswarnung`.
  - Golden-Datei `handel.json`:
    - 60 Angebote mit Verkaufschance und Zahlungsbereitschaft;
    - 40 Nachlassfälle;
    - ein Bot-Replay über 40 Spieltage (280 Markttage, 698 Ereignisse, 23 Verkäufe).
  - Ergebnis: Godot trifft das Replay mit derselben SHA-256-Prüfsumme und Kasse auf den Cent; ein um 1 Cent verfälschter Kauf wird erkannt.
  - *Vorschlag (Claude), in `KONFIG` änderbar:*
    - Kauf zum geforderten Preis (Feilschen folgt mit `ap_verhandlung_kern`);
    - der Kunde zahlt den Inseratspreis minus den K1-Nachlass;
    - die Kasse darf ins Minus (Kontokorrent);
    - die Warnung kommt unter 14 Markttagen laufender Kosten.
  - **Noch nicht in der Kette:** Fixkosten, Löhne, Aufbereitung, Zinsen (K10). Darum liegt der Rohertrag des Bots mit rund 25 % über V8 – das ist kein Kalibrierfehler von K1, die Abnahme `ak_m1_rohertrag` gilt erst mit der vollen Kette.
- **`ap_verhandlung_kern`:**
  - `godot/kern/verhandlung/lage.gd` (Kunde, Posten, Einwände, Belege, Untergrenze) und `gespraech.gd` (Einwand, Beleg, Zugabe, Kundenforderung, Zusatzgeschäft samt Inzahlungnahme) spiegeln `tools/verhandlungssim.py`.
  - Die Züge sind einzeln aufrufbar (so spielt der Spieler); `spielen(vorgehen)` ist der Bot.
  - `verhandlungssim._samen` nutzt jetzt denselben SHA-256-Zufall; K2 bleibt danach in allen Prüfungen grün (Abstand Meisterschaft zu Lehrbuch 16,3 %, Grenze 20 %).
  - Golden-Datei `verhandlung.json`: 120 Gesprächslagen mit allen 11 Vorgehen, also 1.320 Gespräche. Godot trifft Preis, Nachlass, Deckungsbeitrag, Gründe und Zugzahlen exakt bzw. auf den Cent; eine Gegenprobe mit drei verfälschten Werten wird erkannt.
  - **Damals noch nicht verdrahtet (inzwischen erledigt, siehe unten):** Das Gespräch war noch nicht an `KernSpiel` angeschlossen. Dort zahlt der Kunde weiter den K1-Nachlass; die Kanon-Ereignisse `verhandlung_*` schreibt erst der Anschluss.
- **Geschichte mit dem Spiel verbunden (2026-11-29, Vorschlag Claude):**
  - Der Kern (`spiel_ref.py` und `spiel.gd`, gleich gerechnet) übernimmt den Hof mit den vier geerbten Fahrzeugen.
  - Neue Spielschritte: Papiere prüfen, Gutachten, Altlast, Woche und Quartal, Reklamation, Preiskampf.
  - Entscheidungen werden geprüft, kosten Geld und wirken.
  - Kapitel beginnen und enden nach den Triggern aus `quests.json`.
  - `faellige_szenen()` meldet die Szenen, deren Auslöser eingetreten ist.
  - Ein Story-Replay über 45 Spieltage ist in Python und Godot gleich: Prüfsumme, Kasse, Entscheidungen, fällige Szenen jeden Tag; eine Gegenprobe mit geänderter Entscheidung wird erkannt.
  - `szenen/spiel.tscn` ist jetzt die Startszene (damals spielbar bis Kapitel 3; Nachtrag unten).
- **Verkaufsgespräch und Auktion im Spiel (2026-11-29, Vorschlag Claude):**
  - Mit `verkaufsgespraech = "spieler"` wartet ein Kunde bis zu 14 Markttage; der Spieler führt das Gespräch Zug für Zug (`befehl` `gespraech`: bedarf, praesentation, antwort, uebergehen, zugabe, forderung, annehmen, halten, abschliessen, aufgeben). Die Lage entsteht aus dem echten Fahrzeug (Einkauf, Reparatur, Standzeit, Schildpreis); die Kanon-Ereignisse `kunde_erschienen`, `verhandlung_*`, `einwand_*`, `zugestaendnis_gemacht`, `kunde_abgesprungen` werden geschrieben.
  - Händlerauktion Lindhafen: einmal je Woche vier Lose, Limit gegen ein verdecktes Feld (Händler, Nordkranz bei Klein- und Kompaktwagen), Zuschlag = Feld + 100 €, dazu Kommission (250 € + 1 %) und Transport (150 €). Die Zahlen für Feld und Schritt sind Schätzung Claude.
  - Python-Referenz und Godot sind gleich: ein Replay über 100 Spieltage mit 116 Gesprächsabschlüssen, 21 Geboten und allen sechs Kapiteln stimmt auf den Cent; eine Gegenprobe mit geänderter Kasse wird erkannt.
  - Oberfläche: `GespraechFenster`, `AuktionFenster`; der Bildmodus `--spiel-bilder` zeigt beide.
- **Inzahlungnahme im Gespräch (2026-11-29, Vorschlag Claude):** Hat der Kunde einen Altwagen, bewertet der Spieler ihn offen (K1-Einkaufsgrenze ohne Aufbereitung) und bietet einen Betrag; der Kunde nimmt an, wenn der Betrag seine verdeckte Erwartung (55–80 % des Marktwerts, Schätzung) erreicht. Beim Abschluss wird angerechnet, der Altwagen kommt mit diesem Einkaufspreis in den Bestand (`inzahlungnahme_angeboten`, `inzahlungnahme_abgeschlossen`). Python und Godot gleich; im Bot-Vergleich über 8 Seeds × 60 Tage bringt sie leicht mehr Abschlüsse (51,9 statt 49,3) und etwas mehr Betriebswert.
- **Testläufer:** zählt jetzt Skriptfehler während eines Tests als Fehler (Logger), eine Gegenprobe mit absichtlichem Absturz schlägt an.
- **Prüfung „Geprüftes Haus“ (2026-11-29, Vorschlag Claude):** Befehl `zertifizierung` ab Kapitel 5, Gebühr und Dauer aus `betrieb.json` (2.400 €, 14 Tage), Ergebnis mit benannten Mängeln (`zertifizierung_geprueft`, bei Erfolg `zertifikat_erworben`). Die Ausbau-Voraussetzung (Schauraum, Historienarchiv) wartet auf `ap_ausbau_hof` (M3). Das Franchise-Audit bleibt die laufende Kennzahl `mittlere_standtage` ≤ 70. Python und Godot gleich; der Story-Bot besteht die Prüfung.
- **`ap_v8_kalibrierung` im Spielkern (2026-11-29, Vorschlag Claude):** Das Preismodell war schon auf V8 kalibriert (`preissim`); dem Spielkern fehlten drei Teile, die jetzt per `konfig` eingeschaltet werden (im Spiel an, in den alten Replays aus, deren Golden-Vektoren unverändert gelten):
  - `fixkosten`: Betrieb und Inhaberentnahme des Hinterhofs je Markttag (2.160 € je Marktmonat → 77,14 € je Markttag), ohne Angestellte;
  - `stellplaetze`: 7 (Hinterhof); Kauf, Auktion und Inzahlungnahme brauchen einen freien Platz;
  - `wettbewerb`: wie `preissim._schon_weg` – je weiter die Forderung unter der Einkaufsgrenze liegt, desto eher war ein anderer Händler schneller (Ereignis `kauf_abgelehnt`, Grund `schon_verkauft`).
  - Der Story-Bot senkt im Spielmodus den Preis an den Standtagsschwellen (4 % je Schwelle, wie die Lehrbuch-Strategie).
  - Ergebnis über 8 Seeds × 100 Spieltage mit Geschichte: Rohertrag nach preissim-Definition 14,2 % (V8: 10–18 %), mittlere Standzeit 44 Markttage (Ziel 30–70), Umsatzrendite 2,1 % (−0,3 bis 3,9 %; Branche 1,0–1,4 %, Warnschwelle 6 %). Vorher ohne diese drei Teile: Bestand 13–15 Wagen, Standzeit 52–72, und mit Fixkosten allein wurde der Hof unprofitabel (−1 bis −9 %).
  - Ein Test prüft die drei Kennzahlen über drei Seeds.
- **`kalkulation.gd` ist reine Anzeige (2026-11-29):** Steuer, Standkosten, Gewährleistung und Fixkosten der 3D-Graubox kommen aus `KernKalkulation` (K1, golden-geprüft); das Graubox-Fahrzeug wird dafür als Kernfahrzeug gelesen (Typ = Segment, Alter = 2026 − Baujahr). Die eigene Näherung (Steueranteil 0,1596, Standkosten 8 € + 0,09 %, Fixkosten 12.600 € je 30 Tage) rechnet nicht mehr; ihre Werte bleiben in `fahrzeuge_graubox.json` als Geschichte stehen. Die Bildmodus-Zeile ist jetzt `Fixkosten/Monat=2160 noetige_Verkaeufe=4.4`.
- **`ap_textmodus` (2026-11-29):** `tools/spiele_text.py` spielt das Spiel als Text auf `spiel_ref` (Spielmodus wie in Godot): Handel, Szenen mit Entscheidungen (`tools/drehbuch_leser.py`, Spiegel des Godot-Lesers), Verkaufsgespräch mit Inzahlungnahme, Auktion, Innungsprüfung, Reklamationen. `--aufzeichnung` schreibt die Befehle mit; ein Test spielt sie nach und vergleicht die Prüfsumme.
- **`ap_replays_bots` (2026-11-29):** Die drei Pflicht-Replays aus 04 §12.4 liegen in `godot/tests/replays/` (erzeugt von `tools/erzeuge_replays.py`, `--pruefe` wie bei den Golden-Vektoren) und laufen in Python (`tools/test_replays.py`) und Godot (`tests/test_replays.gd`) mit gleichen Prüfwerten (Kasse, Bestand, Ereignisse je ID, SHA-256):
  - `erste_woche`: Prolog, Sichtprüfung, Inserate, ein Kauf, die ersten Gespräche;
  - `pleite_mit_vorwarnung`: zu viel Bestand ohne Verkauf, drei Liquiditätswarnungen, dann `zahlungsunfaehigkeit_eingetreten` (neu im Kern, Grenze aus `preismodell.finanzierung`, nur im Spielmodus); danach lehnt der Kern Befehle ab;
  - `hundert_tage_bot`: der Story-Bot über 100 Spieltage.
  - **Speichern–Laden:** `schnappschuss()` / `aus_schnappschuss()` in beiden Kernen mit gleichem Format. Gespeichert wird ab Spieltag 50 mitten in einem Verkaufsgespräch; Laden und Weiterspielen ergibt dieselbe Prüfsumme wie ohne Unterbrechung – in Python, in Godot (über JSON) und **über die Sprachgrenze**: Godot lädt Pythons Stand und rechnet gleich weiter. Gegenproben (Kasse +1 Cent, Vertrauen des wartenden Kunden) werden erkannt.
  - Die Spielmodus-Konfiguration steht jetzt an einer Stelle (`SPIELMODUS` in `spiel_ref.py` und `KernSpiel`).
  - Mit der Zahlungsunfähigkeit fiel ein Bot-Fehler auf: Er plante alle Käufe eines Tages mit demselben Kassenstand (an einem Tag drei Wagen für 31.000 €) und ging in 2 von 12 Läufen pleite. Behoben; dazu im Spielmodus eine Bot-Reserve von 8.000 € (rund 15 Tage Betriebskosten). Ergebnis über 20 Seeds × 100 Spieltage: keine Pleite, alle bis Kapitel 6, Rohertrag 13,9 %, Standzeit 43 Markttage, Umsatzrendite 1,1 % im Mittel (−4,0 bis 4,3 %) – im V8-Band 1,0–1,4 %.
- **M1 ist damit abgeschlossen** (Stand 2026-11-29). *Korrektur 2026-11-30:* zwei Abnahmepunkte fehlten noch – `tools/bot_haendler.py` und der Betrugs-Bot (`ak_m1_betrug`); nachgeholt, siehe nächster Punkt.
- **`ap_replays_bots` vollständig (2026-11-30, Vorschlag Claude):** `tools/bot_haendler.py` spielt den ehrlichen Story-Bot und den Betrugs-Bot (nimmt im Verkaufsgespräch jede verschweigende oder beschönigende Antwort aus K2) auf denselben 20 Seeds je 100 Spieltage. Damit Täuschung Folgen hat, kennt der Kern jetzt (Python und Godot gleich): **verschwiegene Mängel** (`mangel_verschwiegen`; aufgedeckt nach Kundenwissen, Kundentyp und Technikzustand wie in `verhandlungssim`, kein Würfel) mit **Rückabwicklung** nach sieben Spieltagen (18 % des Preises, `gespraechskern.rueckabwicklung_kostenanteil_vom_preis`, Ablehnen nicht möglich) und den **Ruf bei Käufern** (Kanon-Achse `kaeufer`, `reputation_geaendert`): die `ruf_kaeufer`-Werte der gewählten Antworten, −4 bei Rückabwicklung, +1 je 28 Spieltage Richtung 0, Grenzen ±15; er wirkt als Reputationsfaktor 1 + Punkte/100 auf die Verkaufschance (K1 `reputationsfaktor_grenzen` 0,85–1,15) und steht im Spielkopf. Messung (Messmethode abweichend von „100 Markttage“: 100 Spieltage, weil 100 Markttage nur zwei Wochen sind): **Rohertrag 13,6 %** (`ak_m1_rohertrag` ≤ 18), **Umsatzrendite 0,6 % im Median** (`ak_m1_rendite` ≤ 2), **Vorsprung des ehrlichen Bots 19,5 % im Median** (`ak_m1_betrug` ≥ 5). Vor dem Ruf lag der Vorsprung bei 0 % – die Rückabwicklung allein traf zu selten. Neues Replay `betrugs_bot` (Python = Godot inklusive Ruf). Ergebnisse je Kriterium stehen in `daten/meilensteine.json`.
- **Offen für M1:** nur `ak_m1_t1` – der Spieltest mit fünf Menschen (Protokollbogen `docs/SPIELTEST-T1.md`). Alle Arbeitspakete von M1 sind erledigt.

**Nachtrag „Region Grauthal“ (2026-11-29, Inhaberentscheidung V10 – F2/F3 zugunsten der offenen Welt):**
- **Weltkarte als Daten** (`daten/weltkarte.json`, Vorschlag Claude): Lage der vier Regionen und Lindhafens, Dorne, See und Hafenbecken, alle 16 Kanon-Straßen als Linienzüge, fünf unbenannte Verbindungen (`verbindung_*`, kein neuer Kanon-Name), alle 32 Orte an ihren Straßen. Verdichtet etwa 1:3; Lindhafen („zwei Fahrstunden“) liegt rund 3,5 km entfernt. `tools/validate_weltkarte.py` prüft gegen `welt.json`: alle Orte und Straßen vorhanden, nichts im Wasser, Netz vom Hof aus zusammenhängend (fand beim Bau zwei abgehängte Feldstraßen).
- **Welt in Godot** (`szenen/welt.tscn`, `WeltBauer`): Gelände je Region, Fluss, See und Becken mit Ufersperren (Brücke frei), Straßen mit Mittelstreifen, beschriftete Orte, der echte Hof Dornegg an der Walbeker Straße, 386 Gebäude und 1.400 Bäume über MultiMesh mit Kollision, Kartenansicht (M). Anzeige: Region, Straße, nahe Orte, Tempo, „Was du spürst“.
- **Fahrbare Autos** (`FahrbaresAuto`, VehicleBody3D): Masse und Geometrie aus dem Fahrzeugtyp, Schwerpunkt tief, Luft- und Rollwiderstand; die Autos kommen aus dem Spielstand mit ihrem Zustand. Mängel sind spürbar: Bremsen schwächer, Motor schwächer und langsamer, Getriebe ruckt, Fahrwerk zieht und federt schwammig, Reifen rutschen früher. Fahren ändert keinen Spielstand. Bildmodus: 85 km/h nach zehn Sekunden Vollgas, Wagen bleibt aufrecht.
- **Schönere Modelle** (`FahrzeugModell`): geglättete Karosserie mit weichen Normalen, Fensterband, Grill, Scheinwerfer, Rückleuchtenband, Spiegel, Türfugen und -griffe, Kennzeichen, Speichenfelgen; gilt für die Welt und den 3D-Hof.
- **Verkehr** (2026-11-30, V11; Werte Vorschlag Claude, einstellbar in `weltkarte.json` → `verkehr`): `Strassennetz` macht aus den Linienzügen einen gerichteten Graphen (Kreuzungen auch dort, wo eine Straße auf einer anderen endet oder sie schneidet; Feldwege unter 6 m ohne Verkehr), je Richtung eine rechte Fahrspur. `VerkehrSim` fährt die Autos exakt auf der Spur mit Bézier-Bögen an Knoten, Tempo je Straßenart (Stadt 50, schmal 30, Platz 20, Landstraße 70 km/h), bremst vor Kurven, wendet in Sackgassen, hält Abstand zum Vordermann und zum Spielerauto und fährt in eine Kreuzung nur, wenn sie und die Ausfahrt frei sind (wer am längsten wartet, zuerst). 40 Autos bleiben im Umkreis von 450 m um das aktive Auto; was zurückfällt, taucht 250–450 m entfernt wieder auf. Kleinteile der Modelle ab 90 m ausgeblendet. Geprüft in der Simulation: 10 Minuten mit 34 und mit 90 Autos bei vier Startwerten ohne Stau und ohne Berührung; Tests in `tests/test_welt.gd`; Validator W6.
- **Probefahrt als Prüfstufe** (2026-11-30, V12; Vorschlag Claude): Im Spielmodus (`pruefstufen_getrennt`) deckt die Sichtprüfung nur noch ihre Baugruppen auf (K9: Karosserie, Lack, Reifen, Bremsen, Innenraum); Motor, Getriebe, Fahrwerk und Elektrik bleiben sichtbar „nicht geprüft“, bis die Probefahrt sie prüft (K9 Kaltstart und Probefahrt). Neuer Kernbefehl `probefahrt` in Python und Godot: ohne `selbst` die Runde des Verkäufers – jede Baugruppe mit ihrer K9-Trefferwahrscheinlichkeit (75 %, Elektrik 65 %) aus festem Seed, der Rest bleibt offen; mit `selbst` (die Fahrt in der Welt) genau die getesteten Baugruppen plus Elektrik beim Anlassen. Ohne gültige HU kostet sie ein Kurzzeitkennzeichen (K1: 90 €); Auktionen, Insolvenzposten und Import haben keine Probefahrt (K9 einkaufsquellen). Ereignis `probefahrt_durchgefuehrt` (Kanon), Schätzung danach mit Prüfstufe „probefahrt“. In der Besichtigung: „Probefahrt“ öffnet die Welt mit genau diesem Auto beim Verkäufer und einer Prüfliste (Kaltstart; aus dem Stand auf 50; vier Sekunden Vollgas über 30; Vollbremsung aus über 50 und 25 km/h abbauen; sechs Sekunden geradeaus über 60), zählt ab 300 m; Esc beendet und meldet das Ergebnis an den Kern. „Befund ohne Fahren übernehmen“ ist die Runde des Verkäufers. Alte Golden-Vektoren und die drei M1-Replays laufen unverändert mit `SPIELMODUS_V1`; neues Replay `probefahrt_woche` (Python = Godot). Alte Spielstände werden beim Laden in den neuen Modus gehoben (schon Geprüftes gilt als vollständig geprüft). Textmodus: `probefahrt a3`.
- **Weitere Prüfstufen am Angebot** (2026-11-30, V13; Vorschlag Claude): Kernbefehl `pruefauftrag` (Python und Godot) für Technikprüfung (49 €), Vollcheck (89 €) und Gutachten (299 €, K1 `einkauf.pruefstufen`). Bezahlt wird sofort, das Ergebnis kommt nach der Wartezeit in Marktzeit (1, 1 und 3 Markttage). Jede Baugruppe der Stufe ist mit ihrer K9-Trefferwahrscheinlichkeit geprüft (Technik 85 % auf Motor, Getriebe, Fahrwerk, Bremsen, Karosserie; Vollcheck 92 %, Gutachten 97 % auf alle neun; fester Seed, Rest bleibt offen). Das Gutachten nennt Zustandsnote, verschwiegenen Unfall und Tachomanipulation. Ein Angebot mit laufendem Auftrag hält der Verkäufer über den Tageswechsel und noch einen Tag nach dem Ergebnis; wer für eine Werkstattprüfung oder ein Gutachten bezahlt hat, wird nicht mehr von einem schnelleren Händler ausgestochen. Onlineauktion und Import: kein Zugriff aufs Auto. Ereignisse aus dem Kanon (`technikpruefung_durchgefuehrt`, `vollcheck_durchgefuehrt` mit 80 Prüfpunkten, `gutachten_beauftragt`/`gutachten_erhalten`), Tagebuch, Schätzung mit der erreichten Stufe, „Nächste Stufe“-Satz ab der erreichten Stufe. Neues Replay `pruefauftraege` (Python = Godot); `test_replays.gd` prüft jetzt, dass jede Replay-Datei einen Godot-Test hat (vorher lief `probefahrt_woche` dort nicht mit). Textmodus: `auftrag a3 technik|vollcheck|gutachten`.
- **Orte mit Spielwirkung** (2026-11-30, V14; Vorschlag Claude): Vier Orte der Weltbibel tragen in der Welt einen leuchtenden Haltekreis (`weltkarte.json` → `ortsaktionen`, Validator W7); wer darin anhält, bekommt ein Feld mit der Handlung (Maus oder E), die auf den echten Spielstand wirkt und ihn speichert. **Prüfstelle Grauthal:** neuer Kernbefehl `hu_vorfuehren` mit dem gefahrenen Auto, wenn die HU fehlt, überfällig ist oder in drei Marktmonaten abläuft; 163 €, Nachprüfung innerhalb eines Marktmonats 20 € (K1 hu); Bestehen nach der schlechtesten technischen Baugruppe (K1 Durchfallquote, fester Seed je Fahrzeug und Versuch); bestanden hebt den Marktwert (frische HU), durchgefallen nennt die Mängel. **Aufbereitung Walbek:** neuer Kernbefehl `aufbereiten` (basis, standard, premium; K1 aufbereitung: Kosten mal Segmentfaktor, Dauer in Marktzeit); das Auto steht so lange dort, wird nicht verkauft und nicht repariert, danach sind Lack, Innenraum (und bei Standard/Premium Reifen, Karosserie) gehoben, die Technik nie. **Auktionshalle Lindhafen:** selbst hingefahren (`auktion_betreten` mit `selbst_angereist`) fährt das ersteigerte Auto mit Kurzzeitkennzeichen (90 €) heim statt per Transporter (150 €); die Spielszene öffnet danach das Auktionsfenster. **Kfz-Innung:** Antrag „Geprüftes Haus“ vor Ort. Kanon-Ereignisse `hu_vorgefuehrt`, `aufbereitung_begonnen`, `aufbereitung_abgeschlossen`. Bestandsliste: „HU fällig: zur Prüfstelle Grauthal fahren“. Neues Replay `ortsbesuche` (Python = Godot), Bildmodus `--orte-bilder`, Textmodus `hu f2`, `aufbereiten f2 basis`.
- **Weitere Orte** (2026-11-30, V15; Vorschlag Claude): Kernbefehl `fremdreparatur` für drei Fremdbetriebe mit Stundensätzen aus K1 (`reparatur.stundensatz_eur`): **Werkstatt Kessel** (Technik und Karosserie, 95 €/h, halbe Durchlaufzeit der eigenen Werkstatt), **Reifenhaus Jandt** (Reifen, 95 €/h, sofort fertig), **Lackiererei Brauch** (Lack und Karosserie, 150 €/h, Zielstufe 1 statt 2, 21 Markttage Wartezeit – „Teuer, gut, immer drei Wochen“). Das Auto bleibt bis zur Fertigstellung am Ort und steht beim nächsten Besuch der Welt auch dort (gilt jetzt auch für die Aufbereitung). **Regionalbank Grauthal:** Kernbefehle `kredit_aufnehmen` und `kredit_tilgen`; Rahmen 60 % des Bestandswerts (K1 `finanzierung.kreditlinie_anteil_bestandswert`, Fahrzeugbriefe als Sicherheit), 8,9 % im Jahr, Zinsen je Markttag aufgelaufen und am Ende jedes Marktmonats abgebucht; Ablehnung mit Grund, Ablösung samt offener Zinsen; Kreditschuld im Spielkopf. Kanon-Ereignisse `fremdwerkstatt_beauftragt`, `kredit_angefragt`/`_gewaehrt`/`_abgelehnt`, `kreditrate_gezahlt`, `kredit_abgeloest`. Der Kredit steht nur dann im Spielstand, wenn es einen gibt (ältere Stände bleiben byte-gleich). Neues Replay `weitere_orte` (Python = Godot). Korrektur: `aufbereitung_abgeschlossen.preiswirkung_prozent` steht jetzt wie im Kanon vorgeschrieben in Hundertsteln (Replay `ortsbesuche` neu erzeugt). Textmodus: `fremd f2 kessel motor`, `kredit 5000`, `tilgen 5000`.
- **Teilehof und Spedition** (2026-11-30, V16; Vorschlag Claude): **Teilehof Grasnick** – Kernbefehl `gebrauchtteil`: Teil zu einem Zehntel des Teilepreises („Das Teil kostet ein Zehntel. Ob es hält, weiß hier niemand.“), Einbau in der eigenen Werkstatt zum eigenen Stundensatz; beim Einbau hält es mit 60 % (Stufe 2), sonst Stufe 3 und eine Notlösung mehr am Fahrzeug (fester Seed je Auftrag); Lack und Reifen gibt es dort nicht. **Speditionshof am Hafenbecken** – Kernbefehl `an_grosshandel`: Abgabe an Export/Großhandel nach K1 (82 % des Marktwerts minus 150 €, jederzeit), der garantierte Ausgang für Standfahrzeuge; das Auto verschwindet aus der Welt. Kanon-Ereignisse `teil_bestellt`, `werkstattauftrag_erstellt` (Qualität „gebrauchtteil“), `fahrzeug_an_grosshandel_abgegeben`. Neues Replay `teilehof_spedition` (Python = Godot). Textmodus: `gebraucht f2 motor`, `export f2`.
- **Marktbeobachtung** (2026-11-30, V17; Vorschlag Claude): Kernbefehl `markt_beobachten` an der **Nordkranz-Filiale Walbek** (Kleinwagen, Kompakte, Mittelklasse, SUV; Preise drei Prozent unter Inseratsniveau, ab dem Preiskampf in Akt 3 bei Kleinwagen und Kompakten weitere sechs Prozent darunter – K4a 3.2) und beim **Autohaus Lenkeit** (Kompakte, Mittelklasse, obere Mittelklasse; „ehrlicher Vergleichspreis“ = Inseratsniveau). Der Bericht nennt je Segment den Preis eines Referenzautos (sechs Jahre, 84.000 km, Standardzustand), den Marktindex und dessen benannte Ursachen (K1 marktindex); im Feld stehen darunter deine eigenen Inserate desselben Segments. Kanon-Ereignis `marktbericht_gelesen`; reines Lesen, der Spielstand ändert sich sonst nicht. Neues Replay `marktbeobachtung` mit Bericht-für-Bericht-Vergleich (Python = Godot). Textmodus: `markt nordkranz`, `markt lenkeit`.
- **Wegzeit als Kostenfaktor** (2026-11-30, V18; Vorschlag Claude): Schalter `tagesuhr` im Spielmodus. Der Arbeitstag geht von 7 bis 19 Uhr (K6 Zeitmodell: Tagphase). Handlungen außer Haus kosten Minuten (Sichtprüfung 20, Probefahrt 30, Prüfauftrag 30, Kauf 20, HU 60, Aufbereitung 15, Fremdwerkstatt 15, Gebrauchtteil 30, Export 20, Marktbericht 20, Kredit 30, Tilgung 10, Auktion 120, Innungsantrag 30); beim ersten Besuch eines Angebots kommt die Wegzeit dazu (K9 `einkaufsquellen.zeitaufwand_minuten`, 60 bis 150 Minuten, fester Seed je Angebot; Kanon-Ereignis `besichtigung_vereinbart`). Was nicht mehr in den Tag passt, wird mit „Feierabend“ abgelehnt; Arbeit auf dem eigenen Hof (Inserieren, Werkstatt, Gespräche) kostet keine Uhrzeit. Fahren in der Welt lässt die Uhr laufen (1 Sekunde Fahrt = 1 Spielminute, Kernbefehl `zeit_vergeht`, gebucht vor jeder Ortshandlung und beim Verlassen der Welt). Der neue Tag beginnt wieder um 7 Uhr. Uhr im Spielkopf, in der Welt und im Textmodus. Die Replays vom Vormittag laufen unverändert mit `SPIELMODUS_V2`; neues Replay `tagesuhr` (Python = Godot); alte Spielstände bekommen die Uhr beim Laden.
- **Noch nicht:** Fußgänger, Ampeln und Vorfahrtsschilder (die Kreuzungsregel ist unsichtbar), Blinker und Bremslichter des Verkehrs, Reaktion des Verkehrs auf Zusammenstöße, Tag-Nacht, Aussteigen und zu Fuß gehen, Prüfschritte unterhalb der Stufen (Lackschichtmessung, Fehlerspeicher, Historienabgleich), Diagnose-Meisterschaft und Prüfroutinen (K9), weitere Orte (Zulassungsstelle, Schrottplatz; dafür fehlen Kanon-Ereignisse), Abendphase und Sonntag als Kurztag (K6), Kreditrahmen mit Auslastungszuschlag und Fahrzeugbriefeinbehalt (K1), Leistungsmessung auf Zielhardware.

**Stand M2:**
- **Rendite nachkalibriert (2026-11-30, Vorschlag Claude):** Messung über 20 Seeds mit allen eingefrorenen Spielmodi: Prüfstufen und Tagesuhr ändern die Rendite des ehrlichen Bots nicht (V1 = V2 = V3, Median 0,64 %); die frühere Angabe 1,1 % stammte aus anderen Seeds. Der Ruhetag senkte sie auf 0,06 %, weil sonntags keine Angebote kommen (75 → 70 Verkäufe). Gegenmittel: **montags kommen die Inserate vom Wochenende dazu** (doppelte Angebotszahl, Teil der Ruhetagsregel). Ergebnis über **60 Seeds: Rendite 1,3 % im Median (V8 1,0–1,4 %), Rohertrag 13,9 %, Vorsprung des ehrlichen Bots 23,2 %**; über die 20 Abnahme-Seeds 0,8 % – der Median über 20 Seeds schwankt um rund ±0,6 Punkte, darum `bot_haendler.py --seeds 60` für Kalibrierungen. Verworfen: mehr Angebote nach dem Einstieg (03 nennt 5–8 je Morgen) – mit 5 bis 6 liegt die Rendite bei 1,6–1,9 % und damit über dem Band; das bleibt eine Stellschraube für den Ausbau (mehr Stellplätze).
- **Mehr Leben auf der Straße (AP16, 2026-11-30, Vorschlag Claude):** `VerkehrSim` hat Ampeln an jeder Kreuzung mit einer Straße ab 10 m Breite (zwei Phasen nach Zufahrtsachse, je 20 s grün, dann 3 s alle rot); bei Rot hält ein Wagen an der Haltelinie und fragt die Kreuzung nicht an. Verkehrsautos zeigen Brems-, Blink- (35 m vor dem Abbiegen) und Warnlichter; ein vom Spielerauto mit mehr als rund 10 km/h Relativtempo angefahrener Wagen bleibt 6 s mit Warnblinker stehen, das HUD meldet es. 40 Fußgänger (Kapseln, nur Darstellung) gehen auf den Gehwegen der Ortsstraßen und bleiben um das Spielerauto. Tests: Halt bei Rot an der Haltelinie mit Bremslicht und Weiterfahrt bei Grün, 10 Minuten Verkehr mit Ampeln ohne Berührung und ohne Stau über 2 Minuten (10,1 m/s im Mittel), Rempler mit Warnblinker. Bildlauf: 631 Draw Calls (vorher 463; die Leuchten sind eigene kleine Meshes mit Sichtweite 160 m).
- **Diagnose-Meisterschaft und Prüfroutinen (AP17, 2026-11-30, Vorschlag Claude):** Schalter `diagnose` im Spielmodus (`SPIELMODUS_V4` friert den Stand davor ein; der Schalter steht nicht in der Grundkonfiguration, damit alte Spielstände byte-gleich bleiben). Verkäufer verschweigen Unfälle ab „leicht“ mit der Rate aus K9 je Quelle; Tachomanipulation kommt wie bisher aus K1. Jeder Prüfschritt zeigt die K9-Hinweise seines Musters mit Erkennbarkeit plus Diagnosebonus (feste Würfe je Angebot); ein messbarer Hinweis (Lackschicht, Fehlerspeicher, Historienabgleich) oder zwei Hinweise auf einen Unfall gelten als Nachweis, zwei Hinweise auf den Tacho als Verdacht. Nachweis vor dem Kauf: offengelegt, Forderung und Marktwert sinken mit dem K1-Historienfaktor. Neue Befehle `pruefschritt` (Papiere 0 €, Historie 15 €, Lackschicht 29 €, Fehlerspeicher 25 €) und `pruefroutine` (Kurzrunde ab 10 Besichtigungen, 21 Minuten; Hausrunde ab 30 Besichtigungen und Stufe 3, 54 Minuten). Stufen 2 bis 4 verlangen 5/10/20 Käufe und eine Hinweisquote von 50/70/80 Prozent über die letzten 20 Käufe, Stufe 5 dazu zehn Käufe in Folge ohne übersehenen Betrug; Bonus 0/6/12/18/24 Punkte, höchstens 97; die Stufe fällt nie. Neues Kanon-Vorschlagsereignis `meisterschaftsstufe_erreicht`. Replay `diagnose` (28 Tage: Stufe 3, Hinweisquote 90 Prozent, 13 Betrugsfälle vor dem Kauf nachgewiesen), Godot gleich bis auf den Cent. Der Story-Bot prüft mit Diagnose wie ein umsichtiger Händler (ansehen, bei Hinweisen Papiere, Historie, Lackschicht und Fehlerspeicher, dann entscheiden; drei Durchgänge am Tag): über die V8-Seeds 14,4 Prozent Rohertrag und +1,6 Prozent Umsatzrendite, Diagnosestufe 5 nach 100 Tagen (Hinweisquote 86 bis 90 Prozent) – ob Stufe 5 so früh kommen soll, gehört in den Spieltest T2. Nebenbei: zwei Tests an die Montagsregel aus AP15 angepasst (Ruhetagstest erwartet sechs Angebote, Textmodus-Skript mit Seed probe-2).
- **Zulassungsstelle und Schrottplatz (AP18, 2026-11-30, Vorschlag Claude):** Kanon-Ergänzung `daten/kanon_vorschlaege/w3_orte_zulassung_schrott.json` mit den Ereignissen `haendlerkennzeichen_erteilt` und `fahrzeug_verschrottet` (ergänzt, ändert nichts). Zulassungsstelle: rotes Händlerkennzeichen für 600 € (60 € Gebühr, 540 € Haftpflicht, 45 Minuten), gilt zwölf Marktmonate; solange es gilt, kosten Probefahrten ohne HU und die Selbstabholung von der Auktion kein Kurzzeitkennzeichen (sonst 90 €). Schrottplatz Immen: zahlt den Schrottwert aus K1 `bodenwert` (250 bis 1.500 €, 30 Minuten), das Fahrzeug verlässt den Bestand; das Ortsfeld zeigt das Exportgebot daneben. Beide Orte als Ortsaktionen in `weltkarte.json` (Validator W7 kennt `zulassung` und `schrott`), Textmodus `kennzeichen` und `schrott f2`. Zustand `haendlerkennzeichen_bis` steht nur im Spielstand, wenn es gesetzt ist. Replay `zulassung_schrott`, Godot gleich bis auf den Cent; Python-Tests für Ablauf nach einem Jahr und Schrottwert.
- **Dialoge kürzer (AP19, V19):** Regeln und Quellen in `docs/DIALOGREGELN.md`; Kurzfassung im Spiel (ohne Regie, Ort nur als Name, Reden in Häppchen bis 130 Zeichen; rund ein Drittel weniger Text), eine Zeile zur Zeit mit Einlauf, S spult vor; Langfassung über „Geschichte nachlesen“, Einstellung und `--ausfuehrlich`.
- **Charakter-Editor (AP20, V20, Vorschlag Claude):** „Neues Spiel“ führt in `szenen/charakter.tscn`: Vor- und Nachname (Vorgabe Dornegg, der Hof ist ein Erbe), Anrede, Hautton, Haarfarbe, Jacke (Paletten in `skripte/spielfigur.gd`), Herkunft und Startauto mit Farbe, rechts die Figur neben dem Auto in 3D. Kernbefehl `spielfigur` (Python und Godot gleich, nur vor dem ersten Markttag): Herkunft Werkstatt = Diagnose ab Stufe 2, Verkauf = Ruf bei Käufern +5, Büro = 3.000 € Erspartes. Name und Aussehen stehen im Spielstand (`charakter`, nur wenn gesetzt), das Protokoll bekommt `spielfigur_festgelegt` (Kanon-Ergänzung w3). Der Name steht vorn in der Kopfzeile. Replay `spielfigur` (Herkunft Verkauf), Godot gleich bis auf den Cent.
- **Anreise zum Hof (AP21, V20, Vorschlag Claude):** Nach dem Charakter-Editor beginnt das Spiel in der Welt: die Spielfigur sitzt im eigenen Startauto auf einer Straße rund 600 m vor dem Hof, Blick Richtung Hof; eine 80 m hohe Lichtsäule mit Ring markiert die Einfahrt, das HUD zeigt Ziel und Entfernung. Im Ring anhalten (unter 8 km/h) startet das Spiel mit Prolog; Esc springt direkt hin. Danach steht das eigene Auto bei jedem Besuch der Welt vor dem Hoftor, die Hofautos auf ihren Plätzen (Tab wechselt). Bildlauf `--anreise-bilder` prüft Start (598 m) und Ankunft.
- **Zum Verkäufer fahren (AP22, V20, Vorschlag Claude):** In der Besichtigung sind Sichtprüfung, Prüfschritte, Routinen, Probefahrt und Kauf gesperrt, bis man vor Ort war; „Hinfahren“ speichert und öffnet die Welt mit dem eigenen Auto. Der Wagen des Verkäufers steht an seiner Straße (fest je Angebot, wie bei der Probefahrt), daneben der Verkäufer, darüber die Lichtsäule. Im Ring anhalten: die Fahrzeit ist als Spielzeit gebucht, der neue Kernbefehl `angebot_besuchen` (Python und Godot gleich) hält den Besuch fest, danach fällt keine pauschale Wegzeit mehr an, und die Spielszene öffnet sofort die Besichtigung. Ohne Fahrt: Onlineauktion und Import (nur Fotos), Inzahlungnahme (steht schon auf dem Hof); Prüfaufträge in der Werkstatt gehen weiter ohne Besuch. Der Textmodus und die Bots bleiben bei der pauschalen Wegzeit. Bildlauf `--verkaeufer-bilder` (210 m Fahrt, Ankunft, besucht).
- **Gesichter und Namen in Dialogen (AP23, V21, Vorschlag Claude):** Die Spielfigur (Editor, Verkäufer in der Welt) hat ein Gesicht: Augen mit Pupillen, Brauen in Haarfarbe, Nase, Mund, Ohren, Haar auch am Hinterkopf. Das Drehbuch spricht die Figur an elf Stellen an (deutsch und englisch gleich, K4a): wer duzt, mit Vornamen (Elfi, Greta, Lena, Bruno), wer siezt, mit Anrede und Nachnamen (Jonas, Mila Brehm, Vera Halm), Veras Brief mit Briefanrede nach der Anrede-Wahl. Ohne Spielfigur (alter Stand, Textmodus ohne `figur`) fällt die Anrede samt Komma weg, der Brief beginnt wie vorher. Textmodus: `figur Ada Dornegg frau verkauf`. Die Fußgänger bleiben einfache Figuren (40 Gesichter kosteten rund 500 Draw Calls).
- **Fahrphysik mit Antriebsstrang (AP24, V22, Vorschlag Claude):** `skripte/antrieb.gd` rechnet Motor (Drehmomentkurve, Leistungsgrenze, Begrenzer; Leistung, Drehmoment, Nenndrehzahl und Antriebsart je Segment), Automatik mit fünf Gängen und Rückwärtsgang, Achsübersetzung und Kupplungsschlupf beim Anfahren; `FahrbaresAuto` gibt die Radkraft an VehicleBody3D (das selbst keine Gänge kennt), mit Front-, Heck- oder Allradantrieb, Motorbremse, Traktionshilfe, Bremsbalance 60/40 mit ABS je Rad und Handbremse hinten. Die Godot-Pauschaldämpfung (wirkte wie 3.000 N Bremse) ist abgeschaltet. Getriebemangel heißt jetzt zähes Schalten (Stufe 3/4/5: 0,7/1,1/1,6 s ohne Kraft). HUD zeigt Gang und Drehzahl. Prüfstand `szenen/fahrtest.tscn` (`--headless --fixed-fps 60`): Kompaktklasse 0–100 km/h in 7,8 s, 186 km/h, Bremsweg aus 100 km/h 38 m; Kleinstwagen 13,1 s / 145 km/h; Sportwagen 4,6 s / 254 km/h; Transporter 11,7 s / 158 km/h; mit Motor Stufe 5 22,2 s / 124 km/h, Bremsen Stufe 5 141 m Bremsweg.
- **Laufen zu Fuß (AP25, V22, Vorschlag Claude):** `skripte/zu_fuss.gd` (CharacterBody3D) mit der Spielfigur samt Gesicht; Beine und Arme schwingen beim Gehen. F steigt aus dem stehenden Auto aus (links neben der Fahrertür) und in das nächste Auto bis 3,5 m wieder ein; WASD gehen relativ zur Kamera (1,6 m/s), Shift rennen (5,2 m/s), Q/E drehen den Blick. Der Verkehr hält vor der Figur, Orte und Fahrziele (Hof, Verkäufer) gehen auch zu Fuß, Werkstatthandlungen nur mit Auto. Gehzeit zählt wie Fahrzeit (1 s = 1 Spielminute). Bildlauf `--lauf-bilder`: 4,7 m in 3 s gehen, 9,8 m in 2 s rennen, Einsteigen nur nah am Auto.
- **Bau-Engine im Kern (AP26, V23, Vorschlag Claude auf Grundlage K10):** Schalter `ausbau` im Spielmodus (`SPIELMODUS_V5` friert den Stand davor ein). Die 40 Ausbaustufen aus `daten/betrieb.json` (Kosten, Bauzeit, Voraussetzungen, Platzbedarf, Gebäude) liest Python direkt; für den Godot-Kern, der keine Dateien lesen darf, erzeugt `tools/ausbau_daten.py` die Konstanten `godot/kern/wirtschaft/ausbau_daten.gd` (Test prüft Aktualität). Befehl `ausbauen`: bezahlt sofort, höchstens zwei Baustellen, fertig nach der Bauzeit in Spieltagen. Flächenprüfung: Grundstück minus Gebäudegrundflächen minus belegte Außenfläche; sie trifft alle sieben K10-Ausbaustände auf den Zehntel-Quadratmeter (der Zukauf zählt nur als Grundstückswachstum, nicht zusätzlich als negative Fläche). Wirkungen im Kern: Stellplätze (Hofgrenze), Hebebühnen (je Bühne ein Werkstattauftrag zugleich; vorher liefen alle parallel), Kundenstrom (Verkaufschance), Grundstück. Ereignisse aus der K10-Ergänzung (`ausbau_geplant`, `ausbau_abgeschlossen`, `flaeche_erschoepft`) und aus dem Kanon (`stellplatz_gebaut`, `hebebuehne_gebaut`). Replay `ausbau`; die Replays `diagnose`, `zulassung_schrott` und `spielfigur` laufen auf V5 weiter. Die V8-Rendite des Bots hält auch mit einer Hebebühne.
- **Bau-Engine in 3D und Ausbau-Fenster (AP27, V23, Vorschlag Claude):** Der `HofBauer` bekommt den Ausbaustand aus dem Kern und baut jede Stellplatzreihe (platzgenau nach K10 `hof_json_bezug`), jedes Gebäude, jede Hebebühne und jede Einrichtung als fertig, als Baustelle oder gar nicht; dazu Zusatzbauteile, die `hof.json` nicht kennt (Altgarage bis zur Werkstatthalle, Nachbarfläche 46 × 13,5 m, Werkstattanbau, Nebengebäude, drei Nachbarreihen). Baustellen: Bodenplatte, Wände wachsen mit dem Baufortschritt, Gerüst mit Bohlen, Bauzaun, ab 100 m² ein Turmdrehkran, Stellplätze geschottert mit Leitkegeln, Schild „Baustelle: …, noch N Tage“. Kollisionen nur für stehende Gebäude (vorher feste Kästen für alle). Welt und Hof-Szene zeigen den Stand des Spielstands. Ausbau-Fenster (Knopf „Ausbauen“): Lage mit Grundstück, freier Fläche, Stellplätzen, Hebebühnen, Kundenstrom und Baustellen, gezeichneter Grundriss (fertig blau, im Bau gelb, frei grau, Nachbarfläche), Stufen nach Gruppen mit Kosten, Bauzeit, sichtbarer Veränderung, Wirkung und Grund, wenn es noch nicht geht. Bildlauf `hof.tscn -- --ausbau-bilder`: in allen vier geprüften Ausbauständen baut der 3D-Hof genau so viele Stellplätze wie der Kern rechnet (7, 14, 31, 44).
- **Grundstücks- und Immobilien-Engine (AP28, V23, Vorschlag Claude nach Recherche):** Schalter `immobilien` (`SPIELMODUS_V6` friert den Stand davor ein). Vier Gewerbegrundstücke in `weltkarte.json` (`grundstuecke`): Lagerplatz am Hafenbecken (650 m², 95 €/m², 20 Abstellplätze), Freifläche Bockwiesen (1.800 m², 55 €/m², 50), Baulücke Leinengasse (780 m², 210 €/m², Bauland ohne Plätze), Alte Halle Lindhafen (1.200 m², 140 €/m² plus 60.000 € Halle, 24 überdacht); der Kern hält dieselben Werte (Test auf Gleichheit). Befehl `grundstueck` mit kaufen (Preis plus 6,5 % Nebenkosten: Grunderwerbsteuer 5, Notar und Grundbuch 1,5; Spanne laut Recherche 3,5–6,5 und 1,5–2), verkaufen (minus 3,6 % Makler), pachten (5 % des Werts im Jahr, monatlich), pacht_beenden, verpachten (4,5 %) und verpachtung_beenden; eigene, nicht verpachtete und gepachtete Flächen erweitern die Stellplatzgrenze, aufgeben geht nur, wenn die Autos noch Platz haben. Je Marktjahr Grundsteuer 0,3 % und neue Bewertung (+2,5 %, gestreut −0,5 bis +6,5 %, fest je Grundstück und Jahr); Hof Dornegg (1.564 m² × 95 €) zählt mit und wächst mit dem Nachbargrundstück. Beleihung: 60 % von 80 % des Grundbesitzes erhöhen die Kreditlinie (Recherche: Beleihungswert 70–90 % des Verkehrswerts, Realkredit bis 60 %). Ereignisse `grundstueck_zugekauft` (K10) und die Ergänzung `w4_immobilien` (Verkauf, Pacht, Abrechnung, Bewertung, Grundsteuer). In der Welt: eingezäunte Flächen mit Tor und Schild („Zu verkaufen oder zu verpachten“ bzw. „Autohaus Dornegg“), die Halle als Gebäude, Ring zum Anhalten mit Kaufen/Pachten/Verpachten/Verkaufen; im Spiel das Fenster „Grundstücke“; Textmodus `grundstuecke`, `grundstueck id aktion`, `ausbau`, `bauen stufe`. Replay `immobilien` über ein Marktjahr (alle sieben Aktionen, zwölf Pachtabrechnungen, Grundsteuer, zwei Bewertungen), Godot gleich bis auf den Cent. Die Welt hebt geladene ältere Stände wie die Spielszene auf den Spielmodus.
- **Zweigbetriebe (AP29, V24, Vorschlag Claude nach K10 `standorte`):** Schalter `zweigbetriebe` (`SPIELMODUS_V7` friert den Stand davor ein, das Replay `immobilien` läuft darauf weiter). Drei Standorte aus K10 mit Kosten, Bauzeit und Voraussetzung: Grauthal (340.000 €, 120 Spieltage, nach der Glasfront des Schauraums; 22 Plätze, Nachfrage 1,12, Stellplatz 11 € gegen 7 € am Hof), Oberdorne (165.000 €, 90 Tage, nach Grauthal; 30 Plätze, 0,74, 6 €), Seegrund (295.000 €, 100 Tage, nach Oberdorne; 18 Plätze, 0,82, 9 €); gebaut wird einer zugleich. Leitplanke „kostendeckend, nie gewinnbringend“: ein Zweigbetrieb verkauft nur Autos, die der Spieler selbst kauft und hinstellt, und kostet je Marktmonat das Gehalt der Hofleitung (K10 Vollkosten 4.148 €, Test gegen `betrieb.json`); keine Einnahme ohne Handel. Befehle `zweigbetrieb` (bauen) und `ueberstellen` (Hof ↔ Zweigbetrieb; selbst gefahren kostenlos und ohne Uhrzeit, sonst Überführung 90 € und eine Stunde, mit rotem Kennzeichen kostenlos; die Kosten zählen zu den Aufwendungen des Autos). Jeder Standort hat eigene Plätze, der Hof zählt nur seine Autos; Verkaufschance mal Nachfrage des Standorts, bei Schwerpunkt-Segment zusätzlich mal 1,1 (der Kundenstrom des Hofs gilt dort nicht); Standkosten im Verhältnis Stellplatzkosten Standort zu Hof. Repariert und aufbereitet wird nur am Hof (`nicht_am_hof`). Ereignisse `ausbau_geplant` und `zweigbetrieb_eroeffnet` (K10) und die Ergänzung `w5_zweigbetriebe` (`fahrzeug_ueberstellt`, `zweigbetrieb_abgerechnet`). Im Spiel das Fenster „Zweigbetriebe“ (Status, Belegung, Nachfrage, Schwerpunkt, Bauen, Autos hin und zurück); in der Welt an allen drei Standorten ein Ring mit „Hier abstellen“, Autos im Zweigbetrieb stehen dort vor dem Haus; Textmodus `zweige`, `zweig grauthal`, `umstellen f2 grauthal|hof`. Replay `zweigbetriebe` (Hof bis zum Schauraum ausbauen, Grauthal bauen, Autos selbst und per Überführung umstellen, sechs Monatsabrechnungen; 2.086 Markttage), Godot gleich bis auf den Cent. Offen: Saisonwirkung in Seegrund, Zweigbetrieb verkaufen.
- **Mitarbeiter (AP30, V25, Vorschlag Claude nach K10 `mitarbeiter` und K1 `fixkosten.loehne`):** Schalter `mitarbeiter` (`SPIELMODUS_V8` friert den Stand davor ein, das Replay `zweigbetriebe` läuft darauf weiter). Einstellbar sind Mechaniker, Werkstattmeister, Verkäufer und Aufbereiter (Einkäufer, Buchhaltung, Auszubildende folgen). Befehle `ausschreiben` (Anzeige im Anzeiger 120 €; 1 bis 3 Bewerber, unter dem Gehaltsband höchstens einer), `einstellen` (ab Gehaltswunsch; Mechaniker nur mit freier Hebebühne, der Inhaber arbeitet an einer; Aufbereiter nur mit Waschplatz; höchstens ein Meister, zwei Verkäufer, zwei Aufbereiter), `gehalt_aendern`, `kuendigen` (28 Markttage Frist). Bewerber haben einen lesbaren Lebenslauf (Vorgänge, Nacharbeiten, Vielfalt), keine verborgenen Werte; der erste Aufbereiter-Bewerber ist Jonas Wiegand aus dem Kanon. Lohn je Marktmonat: Fixum anteilig nach Markttagen, 22 % Arbeitgeberaufschlag, Verkäufer dazu 10 % vom Rohertrag, mindestens 100 € je Verkauf (alles K1); Ereignis `lohn_gezahlt`. Lernen nur aus eigener Arbeit (K10 Schwellen 25/80/200/450 Vorgänge mit Gütetor Nacharbeitsquote und Vielfalt; höchstens ein Vorgang je Fahrzeug und Bauteil, sechs je Markttag); 14 Markttage Einarbeitung mit halber Leistung und doppelter Fehlerwahrscheinlichkeit. Stimmung je Marktmonat: Gehalt unter dem Band −2, darüber +1, Sozialraum +1, angeordnete Notlösung an Technik −2 für Mechaniker und Meister; über einen Marktmonat kündigungsbereit heißt Kündigung. Wirkung: jeder Mechaniker arbeitet einen Werkstattauftrag (bis zur Zahl der Hebebühnen), Fehler nach K10 `nacharbeit_noetig`; der Werkstattmeister fängt sie ab (Kosten und Zusatztage), ohne ihn bleibt das Bauteil auf Stufe 3; Verkäufer heben die Verkaufschance am Hof um 25 %, zusammen höchstens 50 % (K1); Aufbereiter bereiten im Haus auf (nur Material, 30 % des Fremdpreises; Fehler `politur_durchgeschliffen`). Freie Mechaniker-Tage gehen in Kundenaufträge (K10 Werkstattbeitrag), die höchstens die eigenen Kosten decken – nie Gewinn, keine passive Geldquelle (Ergänzung `w6_mitarbeiter`, Ereignis `kundenwerkstatt_abgerechnet`). Jeder eröffnete Zweigbetrieb bekommt eine Hofleitung als Mitarbeiterin (K1 3.400 €, mit Aufschlag die bisherigen 4.148 €), die Pauschale entfällt dann. Fenster „Personal“ (Mitarbeiter mit Stufe, Stimmung, Gehalt im Band, Gehalt ±100 €, Kündigen; Anzeigen; Bewerbungen; Aufbereitung im Haus); Textmodus `personal`, `ausschreiben`, `einstellen`, `gehalt`, `kuendigen`, `hausaufbereitung`. Replay `mitarbeiter` (60 Spieltage: Ablehnungen, vier Einstellungen, Kundenaufträge, Fehler mit und ohne Meister, Aufbereitung im Haus, Gehalt unter dem Band mit Kündigung durch den Mitarbeiter, Kündigung durch den Inhaber), Godot gleich bis auf den Cent. Messung über 60 Spieltage (Story-Bot, zwei Seeds): Mechaniker +1.800 € bzw. −12.200 € gegen ohne, Verkäufer −13.700 € bzw. −4.300 € bei 4 bis 9 Verkäufen mehr – früh eingestellt tragen sie sich knapp nicht, wie K10 für den Hinterhof vorsieht. Offen: Urlaub und Krankheit, Konflikte, Fortbildung, Delegation an den Verkäufer, Einkäufer, Buchhaltung, Auszubildende, Mitarbeiter in der 3D-Welt.
- **Kundenfinanzierung, Leasing und Zusatzprodukte (AP31, V26, Vorschlag Claude nach K1):** Schalter `verkaufsprodukte` (`SPIELMODUS_V9`; die eingefrorenen Spielmodi stehen in Python jetzt als `SCHALTER_FOLGE`). Befehl `bankpartner`: ab fünf Verkäufen wird die Regionalbank Partner (auch in der Welt an der Bank). Dann finanziert jeder vierte Käufer (K1 `vermittlungsquote` 0,25), junge Autos bis vier Jahre zu 40 % als Leasing; Provision einmalig 200 bis 600 € (K1); die Verkaufschance steigt um 8 %, weil mehr Kunden sich das Auto leisten können. Befehl `zusatzprodukt`: Gebrauchtwagengarantie (K1 `garantieprodukt`: 150–600 €, 60 % Aufwand, 35 % nehmen sie), Zulassungsservice (110 €, 30 % Aufwand, 60 %), Winterräder nur Oktober bis Februar (480–900 €, 70 % Aufwand, 20 %); Ertrag nur mit einem Verkauf. Ereignisse `finanzierung_vermittelt`, `leasing_vermittelt`, `zusatzprodukt_verkauft` (Kanon) und `bankpartner_vereinbart`, `verkaufsangebot_geaendert` (Ergänzung `w7_verkauf`). Fenster „Verkauf und Bank“; die Betriebsbereiche (Ausbau, Grundstücke, Zweigbetriebe, Personal, Verkauf) liegen jetzt hinter einem Knopf „Betrieb“. Textmodus `verkauf`, `bank`, `zusatz produkt an|aus`. Replay `verkaufsplus` (40 Spieltage: 28 Verkäufe, 9 Vermittlungen, 28 Zusatzprodukte, rund 7.000 € Zusatzertrag, also etwa 250 € je Verkauf), Godot gleich bis auf den Cent.
- **Inserate und Werbung (AP32, V26, Vorschlag Claude nach K1 `sichtbarkeit` und K10 `fotoplatz`):** Schalter `inserate` (`SPIELMODUS_V10`). Neu gekaufte Autos stehen erst nur auf dem Hof, ohne Fotos und Beschreibung (Sichtbarkeit 16 von 100; geerbte Autos behalten Walters Inserat). Befehl `inserat_gestalten`: Kanäle Hof, Onlinebörse (22 €/Marktmonat, K1), Anzeigenblatt (12 €); Fotos keine, Handy (5, 5 Min.), sorgfältig (12, 15 Min.), Profi (20, 25 Min., nur mit Fotoplatz: 15 % mehr Anfragen nach K10); Beschreibung 10 Min.; Grundaufwand 5 Min. (Referenzinserat 30 Min.; mit 45 Min. fiel die Bot-Rendite aus dem Zielband, weil der Arbeitstag nicht reichte) Das Referenzinserat (Hof, Onlinebörse, sorgfältige Fotos, Beschreibung) hat genau die Sichtbarkeit 100 wie bisher. Gebühren je Marktmonat für jedes inserierte Auto. Befehl `werbung` in drei Stufen, anteilig nach Markttagen: Anzeiger 250 € (+5 % Kunden), Online oben 600 € (+10 %), Kampagne 1.200 € (+15 %). Ereignisse `fotos_erstellt` (Kanon) und `inserat_gestaltet`, `werbung_geaendert`, `werbung_abgerechnet`, `inseratsgebuehren_gezahlt` (Ergänzung `w8_inserate`). Im Auszeichnen-Fenster der Bereich Inserat mit Sichtbarkeit, im Fenster Verkauf und Bank die Werbung; Textmodus `inserat`, `werbung`. Der Story-Bot gestaltet im neuen Modus das Referenzinserat und holt es am nächsten Tag nach, wenn die Zeit fehlte. Replay `inserate` (40 Spieltage), Godot gleich bis auf den Cent.
- **Einkäufer und Paketkauf (AP33, V26, Vorschlag Claude nach K10 `einkaeufer`):** Schalter `einkauf` (`SPIELMODUS_V11`). Der Einkäufer ist jetzt einstellbar (K1 3.600 €). Befehl `einkaufsauftrag` (Segmente, Höchstpreis, Höchst-km, Reserve auf dem Konto, Vorgabe 5.000 €; `aus` hebt ihn auf). Jeden Spieltag prüft der Einkäufer passende Angebote per Sichtprüfung, lässt sichtbare schwere Schäden (Stufe 4) stehen, kauft nur unter der Top-down-Grenze (K1) und höchstens 1 + Stufe/2 Autos am Tag, im Wettbewerb wie der Spieler (keine Sonderrechte, K10); in der Einarbeitung nur jeden zweiten Tag. Fehler nach K10 `zu_teuer_eingekauft` (200–2.200 € zu viel, je Stufe 28 % bis 2 %). Montags bietet die Leasinggesellschaft ein Paket aus 3 bis 5 Rückläufern (2 bis 4 Jahre, ein Vorbesitzer, Scheckheft, HU neu) an, nur zusammen, 8 % unter der Summe der Einzelforderungen, eine Woche gültig; Befehl `paket_kaufen` braucht Platz für alle Autos, der Preis wird nach den Einzelforderungen verteilt. Ereignisse `fahrzeug_gekauft`, `arbeitsvorgang_verbucht`, `mitarbeiter_fehler` (Kanon) und `einkaufsauftrag_erteilt`, `paket_angeboten`, `paket_gekauft` (Ergänzung `w9_einkauf`). Fenster „Einkauf“ im Betrieb-Menü; Textmodus `einkauf`, `einkaufsauftrag`, `paket`. Replay `einkauf` (36 Spieltage: Paket erst am vollen Hof abgelehnt, nach dem Pachten des Lagerplatzes gekauft), Godot gleich bis auf den Cent.
- **Kundenwerkstatt (AP34, V26, Vorschlag Claude nach K1 `servicegeschaeft`):** Schalter `kundenwerkstatt` (`SPIELMODUS_V12`; wirkt mit der Mitarbeiter-Engine). Je Spieltag fragen Kunden Arbeiten an (zufällig 0 bis 2 je Hebebühne: Inspektion, Reifenwechsel, Bremsen, HU-Vorbereitung, Zahnriemen, Kupplung, 1 bis 4 Markttage); unbeantwortete verfallen am nächsten Tag. Befehl `kundenauftrag` (annehmen oder ablehnen). Angenommene Aufträge belegen einen Arbeiter (Inhaber oder Mechaniker) und eine Hebebühne wie eigene Reparaturen und gehen vor, weil sie einen Abholtermin haben (Arbeit plus ein Spieltag). Erlös als Deckungsbeitrag nach K1: 250 € je Hebebühne und Markttag, gestreut 80 bis 120 %. Zu spät fertig: 30 % Nachlass und Ruf bei Käufern −1. Fehler des Mechanikers wie bei eigenen Autos: mit Meister Nacharbeit vor der Abholung (Kosten, Zusatztage), ohne Meister kommt der Kunde zurück (Kosten, Ruf −1). Die Kostendeckungs-Pauschale freier Mechaniker aus AP30 entfällt in diesem Modus. Ereignisse `kundenauftrag_angefragt`, `_angenommen`, `_abgelehnt`, `_abgeschlossen` (Ergänzung `w10_kundenwerkstatt`). Fenster „Kundenwerkstatt“ im Betrieb-Menü; Textmodus `kundenwerkstatt`, `annehmen`, `ablehnen`. Replay `kundenwerkstatt` (36 Spieltage: 47 Aufträge, rund 26.700 € Deckungsbeitrag, also etwa 3.000 € je Marktmonat), Godot gleich bis auf den Cent.
- **Händlerrang als Fortschritt (AP35, V26, Vorschlag Claude nach K1 `fortschritt_referenz`):** Schalter `rangaufstieg` (`SPIELMODUS_V13`). Die Zahlen stehen erstmals in einer eigenen Datendatei `daten/fortschritt.json` (mit `_quelle`, in `validate_daten` und 04a eingetragen); Eigenkapital, Stellplätze und Hebebühnen des Zielrangs kommen aus K1, die Rangschwelle der Zweigbetriebe aus K10 `standorte.ab_stufe`. Je Spieltag prüft der Kern die Nachweise für den nächsten Rang: Eigenkapital (Kasse minus Kredit plus Marktwert des Bestands, wie im Abendbericht) ab K1 `aufstieg_bei_eigenkapital`, Verkäufe (15, 50, 120, 250, 450, 800), Ruf bei Käufern mindestens neutral, Stellplätze und Hebebühnen des Zielrangs, Angestellte und Standorte so viele, wie der bisherige Rang in K1 hat. Sind alle erfüllt, steigt der Betrieb auf (`haendlerrang_erreicht` mit Nachweisen und Freischaltungen); der Rang gilt dann für Fixkosten, Kundenstrom und Wettbewerb (K1). Freischaltungen: Festanstellung und Leasingpakete ab Kleinhändler (K10 Delegation), Zweigbetriebe Grauthal ab Spezialist, Oberdorne ab Haus mit Namen, Seegrund ab Institution. Fenster „Händlerrang“ mit Balken je Nachweis im Betrieb-Menü; Textmodus `rang`. Replay `rang` (45 Spieltage: drei Ablehnungen als Hinterhof, Lagerplatz gepachtet, Aufstieg an Tag 24, danach Mechaniker eingestellt), Godot gleich bis auf den Cent. Datenschuld AP29 bis AP34: am 2026-12-01 beglichen (siehe unten).
- **Markenvertrag (AP36, V26, Vorschlag Claude):** Schalter `markenvertrag` (`SPIELMODUS_V14`); Zahlen in `daten/fortschritt.json` `markenvertrag` mit `_quelle`. Befehl `markenvertrag` (schließen oder kündigen): ab Fachhändler (Freischaltung) und mit 10 verkauften Gebrauchten dieser Marke, Einstieg 25.000 € für Diagnosetechnik, Schilder und Schulung. Danach je Marktmonat CI-Gebühr 600 € und ein Kontingent aus drei Tageszulassungen der Marke (0,1 Jahre, 20 km, alles Stufe 1) zum Händlerpreis: Marktwert minus 8 % (mit Verkauf zum Inseratsniveau und Bonus rund 16 % Spanne, im K1-Band). Befehl `neuwagen_kaufen`. Je Marktquartal Ziel vier verkaufte Neuwagen: erreicht 3 % Bonus auf den Neuwagenumsatz, verfehlt eine Abmahnung, zwei Abmahnungen beenden den Vertrag. Gebrauchte und neue Autos der Vertragsmarke verkaufen sich 10 % besser (Markenvertrauen). Der Vertrag ist Pflichtnachweis für den Rang Vertragspartner. Ereignisse in der Ergänzung `w11_markenvertrag` (geschlossen, beendet, Kontingent, Neuwagen übernommen, Gebühr, Bonus, Ziel verfehlt). Fenster „Markenvertrag“ im Betrieb-Menü; Textmodus `marken`, `markenvertrag`, `neuwagen`. Replay `marke` (70 Spieltage ohne Rangsperre: erst abgelehnt, dann Vertrag mit Nirako, 29 Neuwagen, zwei Boni, eine Abmahnung), Godot gleich bis auf den Cent.
- **Saison und Marktwellen (AP37, V26, nach K1 `saison`, `marktindex` und `winterlager`):** Saison und benannte Marktursachen rechnete der Kern schon in Preise und Nachfrage ein; neu sind Planung und Sicht. Schalter `saisonplanung` (`SPIELMODUS_V15`). Winterlager genau nach K1 (bisher nur Festlegung, nicht gebaut): Befehle `einlagern` und `auslagern`; eingelagerte Autos sind abgemeldet, nicht inseriert, stehen nicht auf dem Hof, zahlen keine Standkosten, sondern je Spieltag Lagerplatz 3 € und 7,5 % Zins im Jahr auf den Einkaufspreis; Ein- und Auslagern 150 €, frühestens nach 28 Spieltagen zurück, Plätze je Rang (Hinterhof 2 bis Institution 12), kein Verkauf aus dem Lager. Je Spieltag eine Meldung, wenn eine Marktursache beginnt oder endet (`marktlage_geaendert` mit betroffenen Segmenten und voraussichtlichem Ende). Fenster „Marktkalender“: Saison je Segment für die nächsten zwölf Monate und Marktindex heute (über 100 grün, unter 97 rot), laufende Ursachen, Winterlager mit Ein- und Auslagern; Werte als gerundete Promille, weil `cos` je Plattform in der letzten Stelle abweicht. Ereignisse `fahrzeug_eingelagert`, `fahrzeug_ausgelagert` (K1-Ergänzung) und `lagerkosten_verbucht`, `marktlage_geaendert` (Ergänzung `w12_saison`). Textmodus `kalender`, `einlagern`, `auslagern`. Replay `saison` (60 Spieltage: Einlagern im Oktober, zwei Ablehnungen, Auslagern nach 37 Tagen, sechs Marktmeldungen), Godot gleich bis auf den Cent.
- **Rivalen-Autohäuser (AP38, V26, Vorschlag Claude):** Schalter `rivalen` (`SPIELMODUS_V16`); Zahlen in der neuen Datendatei `daten/rivalen.json` (mit `_quelle`, in `validate_daten` und 04a eingetragen). Die zwei Konkurrenten der Weltkarte handeln als eigene Akteure: Nordkranz Automobile (Vera Halm; Kleinwagen, Kompakte, Mittelklasse, SUV; kauft ab 14 % unter Marktwert) und Autohaus Lenkeit (Kompakte, Mittelklasse, Obere Mittelklasse; ab 12 %). Montags kauft jeder das beste echte Schnäppchen seiner Segmente weg (nie ein Angebot mit Prüfauftrag oder Besuch). Verkauft der Spieler in zwei Spielwochen sieben (Nordkranz) beziehungsweise sechs (Lenkeit) Autos in ihren Segmenten, startet eine Preisaktion: 15 % beziehungsweise 10 % weniger eigene Kundschaft dort für 14 beziehungsweise 10 Spieltage, danach 28 Tage Pause. Für Langsteher ab 90 Markttagen bietet der passende Rivale einen Ankauf 5 % über dem Großhandelsgebot an, drei Spieltage gültig; Befehl `rivalenangebot` (annehmen oder ablehnen). Ereignisse `rivale_aufgetreten`, `rivalenangebot_erhalten` (Kanon) und `rivalenankauf_angenommen`, `rivalenangebot_abgelehnt` (Ergänzung `w13_rivalen`). Kalibrierung mit dem Story-Bot (3 Seeds, 100 Spieltage): mit der ersten Schwelle (vier beziehungsweise drei Verkäufe) fiel die Umsatzrendite auf −2,4 % (ohne Rivalen +0,1 %), der Wegkauf allein war unschädlich; mit sieben beziehungsweise sechs liegt sie bei −0,1 %, im Zielband. Fenster „Konkurrenz“ im Betrieb-Menü; Textmodus `konkurrenz`, `rivalenangebot`. Replay `rivalen` (70 Spieltage), Godot gleich bis auf den Cent.
- **Stand nach AP31 bis AP38 (2026-11-30):** Alle acht Punkte aus V26 sind gebaut, jeder hinter einem eigenen Schalter mit eingefrorenem Spielmodus davor (`SPIELMODUS_V9` bis `V16`), jeder mit Python-Referenz, Godot-Spiegel, centgenauem Replay, Fenster im Betrieb-Menü und Textmodus. Bewusst klein gehalten (V26): Privatleben, Urlaub, Krankheit und Konflikte der Mitarbeiter. **Datenschuld (am 2026-12-01 beglichen):** Die Zahlen aus AP29 bis AP34 (Zweigbetrieb, Personal, Verkaufsprodukte, Inserate, Einkauf, Kundenwerkstatt) standen als Konstanten im Python- und Godot-Kern; siehe den Eintrag „Datenschuld AP29 bis AP34 beglichen“. **Offen für den Spieltest T1:** ob die Vielzahl der Systeme im Frühspiel überfordert (alles liegt hinter dem Betrieb-Knopf, vieles erst ab Kleinhändler), und wie sich Rivalen, Werbung und Markenvertrag zusammen anfühlen.
- **Steam-Erfolge als Upload-Liste (AP46, Vorbereitung für `ap_steam_einrichtung` und `ap_inhaltsabschluss`, 2026-12-01):** `tools/steam_erfolge.py` schreibt aus `erfolge.json` die Datei `docs/steam/erfolge.csv` mit 96 Einträgen: API-Name (`ACH_` plus Erfolgs-ID), Name und Beschreibung auf Deutsch und Englisch, verborgen ja oder nein, Gruppe und Symbolhinweis. Ein Test hält die Liste aktuell und die API-Namen gültig und eindeutig. Einspielen im Steamworks-Backend und die Meldung über GodotSteam brauchen das Steam-Konto des Inhabers (nur du).
- **Farbschema „Hof bei Abend“ (AP45, Teil von `ap_optik_slice`, 2026-12-01, Vorschlag Claude mit den Skills frontend-design und autohaus-oberflaeche):** zentrale Palette `skripte/farben.gd` statt verstreuter Farbwerte in sieben Oberflächen-Skripten. Grund Asphalt (#262B2F) statt Nachtblau, Text Kreide (#ECE7DC), die einzige Akzentfarbe ist das Gelb des Preisschilds hinter der Windschutzscheibe (#F2C230, Fensterrahmen, Überschriften, Tastaturfokus); gut wie die Prüfplakette (#7BC47F), schlecht wie der Stempel (#E8705E), Warnung Bernstein (#F0A04B). Jede Farbe hat gegen den Grund mindestens 4,5:1 Kontrast (03 Abschnitt 10). Ein gemeinsames Theme gibt allen Knöpfen dieselbe kantige Form, einen gelben Strich beim Überfahren, einen gelben Fokusrahmen für Tastatur und Controller und einen sichtbar matten gesperrten Zustand. Die 3D-Welt ist unverändert; handgebaute Karosserien, Licht und Schriften bleiben im Paket offen.
- **Lokale Messdatei und Absturzmeldung (AP44, `ap_telemetrie_absturz`, 2026-12-01, nach dem Vorschlag zu F17):** neuer Dienst `dienste/messung.gd` (kein Kern). Nichts verlässt den Rechner. Die Messdatei `user://messung/messung.jsonl` wird nur geschrieben, wenn der Spieler in den Einstellungen „Spielverlauf auf diesem Rechner aufzeichnen“ ausdrücklich einschaltet (getrennte Frage, Vorgabe aus); je gespeichertem Abend eine Zeile mit Spieltag, Kasse, Kapitel, Bestand und Verkäufen, dazu Sitzungsbeginn und -ende, keine Namen oder Kennungen, auf 2 MB begrenzt. Absturzerkennung als technisch nötiger Merker ohne Inhalt (`user://laeuft.merker`): beim Start gesetzt, beim normalen Beenden entfernt; lag er noch, zeigt das Hauptmenü „Das Spiel wurde beim letzten Mal nicht normal beendet. Dein Spielstand vom letzten Abend ist gesichert.“ mit einem Knopf zu den Protokollen. Eine Übermittlung gibt es nicht; sie bliebe eine eigene Entscheidung des Inhabers (F17, fachlich prüfen lassen). Test: ohne Erlaubnis keine Datei, mit Erlaubnis genau eine Zeile, Merker wird beim normalen Ende entfernt.
- **Standorte in 3D (AP49, 2026-12-01, V29, Vorschlag Claude):** neuer `StandortBauer` in der befahrbaren Welt, gebaut nach dem Spielstand und nach jedem Grundstücksbefehl neu. Zweigbetriebe aus K10: das Stadthaus steht erst, wenn der Zweigbetrieb eröffnet ist (vorher ausgeblendet, ohne Kollision, mit Schild „Bauplatz für …“); im Bau Bauzaun mit Einfahrt, Bodenplatte, wachsende Wand, Turmdrehkran und Schild mit den Resttagen; offen mit gelbem Standortschild. Eigene Grundstücke: Baustelle wie oben, fertiger **Verkaufsplatz** mit Bürocontainer, vier Lichtmasten und Wimpelkette, fertiges **Autohaus** mit Glasfront zur Straße, Dachkante und gelbem Schriftband; Ausbaustufen sichtbar als Werbepylon an der Straße und gläserner Schauraum. Autos an eigenen Standorten stehen in Reihen auf dem Grundstück. Bildmodus `welt.tscn -- --standort-bilder <ordner>` (fünf Bilder: Zweigbetrieb offen mit Pylon, Zweigbetrieb im Bau, Autohaus mit Pylon und Schauraum, Verkaufsplatz, Baustelle), geprüft.
- **Immobilienmarkt erweitert (AP50, 2026-12-01, V29, Vorschlag Claude):** Schalter `immobilienmarkt` (`SPIELMODUS_V21`). Sechs weitere Grundstücke in `weltkarte.json` (Kennzeichen `markt`, Kern-Konstante `GRUNDSTUECKE_MARKT`, Test auf Gleichheit), jedes erst ab seinem Spieltag zu haben: Alte Tankstelle Seegrund (1.020 m², 110 €/m², Halle 35.000 €, ab Tag 1), Schotterplatz Lindhafen (900 m², 80 €/m², 30 Plätze, ab Tag 1), Grundstück mit Seeblick (840 m², 240 €/m², Bauland, ab Tag 30), Ehemaliges Autohaus Weidner in Oberdorne (1.584 m², 65 €/m², Halle 90.000 €, ab Tag 60), Gewerbefläche Drahtzieherweg in Walbek (1.440 m², 85 €/m², Bauland, ab Tag 120), Eckgrundstück am Mühlentor in Grauthal (840 m², 230 €/m², Bauland, ab Tag 200). Kaufen, pachten, verpachten, bewerten und bebauen wie die vier ersten; eine Halle wird zum Autohaus umgebaut (40 % billiger), ein Verkaufsplatz geht dort nicht. Vor ihrem Spieltag sind sie in der Welt eingezäunt mit dem Schild „Noch nicht zu haben“. Immobilien-Fenster zeigt die Grundstücke aus dem Kern statt einer festen Liste. Replay `immobilienmarkt` (75 Spieltage: Tankstelle gekauft und zum Autohaus umgebaut, Schotterplatz gepachtet, Weidner erst abgelehnt, ab Tag 60 gekauft, Verkaufsplatz in der Halle abgelehnt, Autohaus begonnen), Godot gleich bis auf den Cent.
- **Bot mit Saisonplanung (AP51, 2026-12-01, Linear AUT-5, Vorschlag Claude):** nur Messung, keine Spielregel, kein Replay geändert. `tools/lasttest.py --saison`: liegt der Saisonfaktor eines Segments in den nächsten zwei Monaten im Mittel unter 1,0, kauft der Bot dieses Segment nur, solange der Hof höchstens halb voll ist. Gemessen je 5 Seeds (last-a bis last-e) über drei Jahre (1.008 Spieltage): ohne Saisonplanung 2 pleite (last-c, last-e), Umsatzrendite im Median 1,42 % (2,86 / 2,22 / −11,26 / 1,42 / −9,98); mit Saisonplanung 1 pleite (last-e), Median 1,32 % (1,33 / 2,41 / 1,32 / 0,82 / −2,95). Die Saisonplanung macht den Betrieb stabiler, kostet aber Umsatz in guten Seeds; der Bot steigt in drei Jahren nie über den Rang Hinterhof, das bleibt offen.
- **Bestleistungen und Serien im Erfolgsbuch (AP52, 2026-12-01, Linear AUT-7):** `rekorde_ansicht(erfolge)` in Python und Godot rechnet die Bestleistungen und Serien aus K3 (`erfolge.json`) aus dem Protokoll; nur lesen wie das Erfolgsbuch, nach dem Laden sofort vollständig. Das Erfolgsbuch zeigt sie oben unter der Gesamtzeile. `beste_treffergenauigkeit` steht mit `im_buch: false` nicht im Buch, weil die Statistik als Maximum der Abweichung (also schlechteste Schätzung) definiert ist (Vorschlag Claude, Korrektur offen). Neues Replay `rekorde` (Befehle des Betrugs-Replays), Godot gleich; alle alten Replays byte-gleich.
- **Ereignisse für weitere Nebenquests (AP53, 2026-12-01, Linear AUT-6, Vorschlag Claude):** Schalter `nebenquest_ereignisse` (`SPIELMODUS_V22`). Der Kern schreibt jetzt sieben Kanon-Ereignisse, die bisher fehlten: nach jedem Spieltag `liquiditaet_aktualisiert` (Kasse und Tagesergebnis) und `bestand_bewertet` (Fahrzeuge, gebundenes Kapital), nach jedem Monat zu 28 Spieltagen `monatsabschluss_erstellt` aus dem Protokoll des Monats (Umsatz, Rohertrag, Kosten = Standkosten plus Fixkosten, Steuer, Ergebnis = Rohertrag minus Kosten; nur Ereignis, kein Geld), dazu `hu_ergebnis` nach der HU, `auktionsgebot_abgegeben` beim Bieten, `werkstattauftrag_begonnen` beim Anlegen eines Auftrags und `fahrzeug_umgestellt` beim Ein- und Auslagern. Damit sind drei weitere Nebenquests spielbar (`quests.json` → `nebenquests_spielbar_ereignisse`): Walters Privatwagen, Kuells Blindgebot, Sibels Andeutung. `nq_betriebspruefung` bleibt draußen, weil ihre Freischaltung (Buchungsfehler, Bußgelder, eigene Täuschungen) im Kern nie eintritt. Nebenbei rechnet die Bestleistung „Bester Monatsgewinn“ jetzt. Replay `nebenquest_ereignisse` (90 Spieltage, Walters erfüllt), Godot gleich bis auf den Cent; alle alten Replays byte-gleich (das Immobilienmarkt-Replay läuft jetzt auf `SPIELMODUS_V22`).
- **Mangelarten mit eigenen Hinweisen (AP54, 2026-12-01, Linear AUT-8, K9, Vorschlag Claude):** Schalter `mangelhinweise` (`SPIELMODUS_V23`). Hinter jeder Baugruppe ab Zustandsstufe 3 steckt jetzt eine konkrete Mangelart aus `inspektion.json` (42 Mangelarten, fest je Angebot und Baugruppe gewürfelt; Daten über `ausbau_daten.py` als `MANGELARTEN` auch in Godot). Jede Mangelart hat ihre eigenen Hinweise aus K9 mit Prüfschritt und Erkennbarkeit; Sichtprüfung, Probefahrt (mit Kaltstart) und jeder Einzelprüfschritt finden sie wie die Betrugshinweise (Erkennbarkeit plus Diagnosebonus). Der erste Hinweis eines Mangels schreibt `mangel_entdeckt`. Das Besichtigungsfenster zeigt unter „Hinweise auf Mängel“ den vermuteten Mangel, die gefundenen Hinweise im Wortlaut und den Lehrsatz. Die Preiswirkung bleibt die der Zustandsstufe, die Mangelart erklärt nur, was man findet. Replay `mangelhinweise` (30 Spieltage), Godot gleich; alle alten Replays byte-gleich.
- **Sammlungen im Erfolgsbuch (AP55, 2026-12-01, K3, Vorschlag Claude):** Schalter `sammlungen` (`SPIELMODUS_V24`). Vier Alben aus `erfolge.json` füllt der Kern beim Verkauf aus den Fahrzeugdaten (`sammlungen_spielbar`): Antriebsarten (7 Felder), Marken (8), Segmente (10), Baujahrzehnte (8; Referenzjahr minus Alter, aufs Jahrzehnt abgerundet). Jedes Feld einmal (`albumfeld_gefuellt`), das letzte schließt das Album (`albumset_abgeschlossen`, Belohnung Dekoration); kein Geld (K3 Leitplanke, Test: Kasse mit und ohne Schalter gleich). Damit werden die Erfolge mit Albumbedingungen erreichbar. Das Erfolgsbuch zeigt die Alben mit gefüllten Feldern. Offen: Stufen notiert, tadellos, ausgestellt und die Alben Karosserieformen, Besonderheiten, Berufsfahrzeuge, Fundliste, Kultmodelle (brauchen Fahrzeugdaten oder Ereignisse, die der Kern noch nicht hat). Replay `sammlungen` (80 Spieltage), Godot gleich; alle alten Replays byte-gleich.
- **Export für Windows und Linux, Demo-Build (AP56, 2026-12-01, Linear AUT-12):** Export-Vorlagen 4.7.2 (offizielles Release-Paket von github.com/godotengine, nur Linux x86_64 und Windows x86_64 entpackt, liegen außerhalb des Repos unter `~/.local/share/godot/export_templates/4.7.2.stable`). `export_presets.cfg` hat neben Web jetzt Windows, Linux, Windows Demo und Linux Demo (eine Datei mit eingebettetem Paket, ohne `tests/`, alle JSON-Daten dabei; Ausgabe nach `Autohaus/build/`, nicht im Repo). Die Demo-Presets setzen den Feature-Tag `demo`: nach den Spieltagen aus `pacing.json` → `demo.spieltage` (3, nach 06 §3.6) endet die Demo mit einer Meldung, der Spielstand bleibt für das Vollspiel. Größen: Linux 77 MB, Windows 113 MB. Geprüft: Linux-Demo startet unter xvfb ohne Skriptfehler ins Hauptmenü (Bildschirmfoto). **Nicht geprüft:** Windows-Build auf echtem Windows, Steam Deck, die Demo-Grenze im Export selbst (nur im Code), Symbol und Versionsangaben der .exe.
- **Fahrzeugakte und Gespräch neu gestaltet (AP57, 2026-12-01, Inhaberwunsch „nicht einfach in Fenster reingeklatscht“, Vorschlag Claude):** Neue Bausteine `skripte/ui_bausteine.gd` (Karte mit Zustandsstreifen, Kennzahl-Kachel, Kopf, Sprechblase, Kennzeichen, Geduldsbalken) und `skripte/fahrzeugschema.gd` (gezeichnete Seitenansicht mit den neun Baugruppen als Marker: Ring offen, Haken ohne Befund, Raute Befund – Form statt nur Farbe; die Textliste bleibt daneben). Einkaufsbörse: Kopf mit Modell und Herkunft, drei Kennzahlen (Forderung, Marktwert, höchster sinnvoller Einkaufspreis), Anzeige als Karte mit anklickbaren Floskeln, Risiko als Warnkarte. Besichtigung: Kopf mit Kennzahlen, Prüfplan, Prüfschritte als ruhige Liste, „Was du weißt“ als Notizkarten je Quelle, Entscheidungsleiste unten. Verkaufsgespräch: Kunde mit Stimmung und Geduldsbalken im Kopf, Preis und Budget als Kennzahlen, Verlauf als Sprechblasen (Kunde links, du rechts), Antworten nummeriert, Fahrzeugordner zweispaltig, Handelsspanne und Bleibt übrig nebeneinander (V8), Handschlag groß und ohne Scrollen erreichbar. Überschriften in normaler Schreibweise statt Großbuchstaben. Keine Regeländerung. Bilder in `docs/bilder/akte/`. Nicht geprüft: englische Fassung im Bild, Steam Deck mit Controller.
- **Spielbarkeitsprüfung des ganzen Spiels (AP58, 2026-12-01, Inhaberwunsch „überprüf das ganze Spiel, sodass es bei jeder Funktion gut spielbar ist“):** Neuer Klicklauf `skripte/klicklauf.gd` (`spiel.tscn -- --klicklauf <tage> --neu`, Stufe `pruefe.sh klick [tage]`): spielt Tage, öffnet alle 20 Fenster, drückt mit festem Seed jeden aktiven Knopf und meldet Skriptfehler, Fenster größer als 1280×720, fehlende Texte, verletzte Invarianten, abweichendes Laden, Knöpfe ohne Wirkung und aktive Knöpfe, deren Befehl der Kern ablehnt. Speichert nie, wechselt keine Szene, legt bei Bedarf Testgeld nach (nur im Lauf). Ergebnis über 60 Spieltage: 5.383 Klicks auf 376 Knöpfe, 0 Skriptfehler, 0 Invarianten, Laden immer gleich. Behoben: (1) die Einkaufsbörse wurde mit langen Angebotszeilen breiter als der Bildschirm (Zeilen brechen jetzt um); (2) 125 Ablehnungsgründe des Kerns erschienen als Code („Geht nicht: liquiditaet“, auf Englisch ebenso) – jetzt je ein ganzer Satz in Deutsch und Englisch (`grund.<code>.meldung`, `T.grund`), Meldung bricht um statt abzuschneiden; (3) die Werkstatt sagte noch „Hebebühnen und Mitarbeiter kommen mit K10“, obwohl es beides gibt. (4) Aktive Knöpfe, deren Befehl der Kern sicher ablehnt, sind jetzt gesperrt und nennen den Grund vorher (03: „gesperrte Knöpfe nennen den Grund“): Stellen ausschreiben und Einstellen unter dem nötigen Rang, Leasingpaket unter dem Rang, Verkaufen und Verpachten bebauter Grundstücke, Kaufen bei vollem Hof, Auszeichnen eines eingelagerten Autos, Profifotos ohne Fotoplatz, Einlagern bei vollem Lager, Auslagern vor der Mindestdauer; im Gespräch steht unter dem Handschlag, wenn ein harter Einwand offen ist. Weitere 17 Begründungen aus Gespräch und Markenvertrag als Sätze. Bleibende Hinweise des Klicklaufs sind erwartbar: Ruhetag am Sonntag, ein Rivale war schneller, Schätzung mit 0. Geprüft und bewusst nicht geändert: Spieldaten schreiben ae/oe/ue/ss (Kanon-Regel, eigener Test); eine Umwandlung in echte Umlaute wurde versucht und zurückgenommen – das braucht eine Entscheidung (z. B. Umwandlung erst bei der Anzeige).
- **Grafik, Durchgang 1: Licht, Fassaden, Boden (AP59, 2026-12-01, Inhaber „jetzt gehen wir in die Grafik rein“, Kap. 05 „Modellhof“, Vorschlag Claude):** (1) Licht: tiefer stehende warme Sonne, Himmel mit warmem Horizont, leichter neutraler Dunst für Tiefe, ACES-Farbkurve, kühlere Schatten, SSAO und dezentes Glühen (SSAO wirkt nur mit Forward+, nicht im Kompatibilitätsmodus). (2) Neuer Shader `shader/fassade.gdshader`: Fenster je Stockwerk aus der Weltposition, Erdgeschoss ohne Fenster, dunkler Sockel, dunkleres Dach; gilt für Einzelhäuser und die MultiMesh-Blöcke; das frühere Fensterband ist jetzt ein Eingang. (3) Neuer Shader `shader/boden.gdshader`: groß- und kleinflächige Farbvariation für Wiesen, Flächen und Asphalt (Asphalt ohne Sandton, beidseitig gezeichnet wie das alte Material). Keine fremden Assets, keine Kosten. Draw Calls an der Kreuzung 660 → 721 (Budget 600 war schon vorher überschritten; Schattenweite 180 → 160 m). Vorher-nachher-Bilder in `docs/bilder/grafik/`. Nächster Durchgang: Autos (Silhouette, Räder, Lack und Glas).
- **Grafik, Durchgang 2: Autos (AP60, 2026-12-01, Inhaber: Grafik wie im gespielten Vergleichsspiel; umgesetzt sind dessen Techniken – PBR-Lack mit Klarlack, spiegelndes Glas, sichtbare Räder –, nicht dessen Aussehen; Vorschlag Claude):** (1) **Fehler behoben:** Beim Backen (Verkehr, Hof, eigenes Auto) ging die Karosserie verloren, weil das Loft nicht indiziert war und im selben Material mit indizierten Teilen zusammengefügt wurde; seit es Autos auf der Straße gibt, fuhren sie ohne Karosserie (`loft()` indiziert jetzt). (2) Lack als farbige Grundschicht unter Klarlack statt fast metallisch; Glas spiegelt den Himmel; Dach in Wagenfarbe über dem Glas. (3) Zwei Rückleuchten mit Gehäuse statt Leuchtband, Kennzeichen mit Rahmen, gedämpfte Scheinwerfer; Stoßfänger in Wagenfarbe mit dunklem Streifen. (4) 40 statt 26 Querschnitte und feinere Schulter für glatte Spiegelungen. (5) Sichtbare Räder etwas nach außen versetzt (nur Optik, Physik unverändert), Radkasten als dünner Ring. Neues Autostudio `szenen/autostudio.tscn -- --auto-bilder <ordner> [--gebacken]`; Licht gemeinsam in `skripte/licht.gd`. Draw Calls 721 → 757 (vorher fehlte die Karosserie ganz), Flächen je Verkehrsauto 29 → 30. Bilder in `docs/bilder/grafik/`.
- **Grafik, Durchgang 3: Umgebung (AP61, 2026-12-01, Inhaber: "mach mit der Umgebung weiter"; Vorschlag Claude):** (1) Gehwege (2,4 m) mit Bordsteinkante an Ortsstraßen, je Ort zu einem Mesh zusammengefasst; an Kreuzungen, Plätzen, Brücken, Feldwegen und Landstraßen ausgespart. (2) Laternen alle 28 m als ein MultiMesh. (3) Bäume mit Krone aus vier Kugeln, zufälliger Drehung und eigener Grünstufe je Baum (Instanzfarbe). (4) Fehler behoben: Gehwegflächen einer Straßenseite waren falsch herum gewickelt und wirkten dunkel; `_viereck` dreht die Reihenfolge jetzt nach der Normalen. Nur Optik, keine Regelwirkung; Draw Calls 757 → 767 (Budget 600 auf echter GPU noch nicht gemessen). Bilder `docs/bilder/grafik/*-gehwege-vorher-nachher.png`.
- **Grafik, Durchgang 4: Hof Dornegg (AP62, 2026-12-01, Inhaber: "mach mit dem Hof weiter"; Vorschlag Claude):** (1) Neuer Shader `shader/hof_belag.gdshader`: Hofasphalt mit leichten Flicken und Ölflecken, Stell- und Ausstellungsplätze als Betonsteinpflaster im Läuferverband (`hof.json` belag.stellflaeche), Fugen blenden mit der Entfernung aus. (2) Grünstreifen mit Hecke zur Straße (`hof.json` belag.gruenstreifen_tiefe), offen an der Einfahrt. (3) Stabmattenzaun an Seiten und Rückseite, eine Box je Seite, Stäbe aus `shader/gitter.gdshader`; nach dem Kauf des Nachbargrundstücks wandert der hintere Zaun mit. (4) Wimpelketten an vier Masten über der Ausstellungsreihe, alle Wimpel in einem MultiMesh. (5) Verkaufsraum mit getöntem Schaufenster, Sprossen und Blende mit Schriftzug „AUTOHAUS DORNEGG“; Werkstatt mit Sektionaltoren; Sockel an allen Gebäuden, Fensterband am Büro. (6) Die Hof-Szene nutzt jetzt dasselbe Licht wie Welt und Autostudio (`Licht.baue`). Der Ausbau-Bildlauf (`hof.tscn -- --ausbau-bilder`) hat zwei neue Blicke auf Straßenhöhe; Stellplätze 3D und Kern bleiben in allen Ständen gleich. Nur Optik, keine Regelwirkung. Bilder `docs/bilder/grafik/hof-*.png`.
- **Welt, Runde 1 der 100 Objekte (AP63, 2026-12-01, Inhaber: "bau die Welt weiter auf, zuerst alle 100 Objekte auflisten"; Vorschlag Claude):** Die Liste steht in `docs/kapitel/05b-Weltobjekte.md` (100 Objekte in acht Gruppen, mit Stand und Bauplan in fünf Runden). Gebaut: Linden in Baumscheiben an den Durchgangsstraßen, Bänke mit Mülleimer, Poller an den Plätzen, Bushaltestellen mit Wartehäuschen, Zebrastreifen vor Kreuzungen, Leitpfosten und Ortstafeln außerhalb der Orte, Holzstrommasten mit durchhängenden Leitungen, Heuballen in Oberdorne. Meshes in `skripte/welt_requisiten.gd` mit Vertexfarben, je Objektart ein Material. **Fehler behoben:** Ein MultiMesh über die ganze Welt hat seine Mitte weit weg; Godot misst die Sichtweite von dort und blendete es ganz aus. So waren die Laternen aus AP61 nie zu sehen. Jetzt liegen alle Kleinteile in 200-m-Kacheln (`_kacheln`). Draw Calls 767 → 835 (Budget 600, echte GPU weiter ungemessen); der Weltlauf meldet die Stückzahlen in `WELT-REQUISITEN`. Nur Optik, keine Regelwirkung. Bilder `docs/bilder/grafik/*-requisiten-vorher-nachher.png`.
- **Eigene Autohäuser auf eigenem Grund und Ausbau aller Standorte (AP48, 2026-12-01, Inhaber: „bau und real estate der autohäuser bauen“, Vorschlag Claude):** Schalter `standortbau` (`SPIELMODUS_V20`), Zahlen in der neuen Datei `daten/standortbau.json` (mit `_quelle`, in `validate_daten` und 04a eingetragen, für Godot erzeugt als `KernAusbauDaten.STANDORTBAU`). Auf einem eigenen, nicht verpachteten Grundstück baut der Spieler einen **Verkaufsplatz mit Container** (18.000 € plus 45 € je m², 20 Spieltage, ein Platz je 25 m², höchstens 40, Nachfrage 85 % des Bautyps; auf Bauland und Abstellfläche) oder ein **Autohaus mit Schauraum** (180.000 € plus 60 € je m², 60 Spieltage, ein Platz je 30 m², höchstens 32, Nachfrage 105 %; in einer vorhandenen Halle 40 % billiger). Die Nachfrage ergibt sich aus Bautyp mal Region (Grauthal, Oberdorne und Seegrund wie K10, Walbek 90 %, weil der Hof dort die Kundschaft hat, Lindhafen 95 %); Beispiel Baulücke Leinengasse: Autohaus 226.800 €, 26 Plätze, Nachfrage 117,6 %. Fertig ist es ein eigener Standort wie ein Zweigbetrieb: Überstellen, eigene Standkosten, Hofleitung je Marktmonat, verkauft nur Autos, die der Spieler hinstellt, zählt als Standort für den Händlerrang. Ein bebautes Grundstück kann nicht verkauft oder verpachtet werden und zählt nicht mehr als Abstellfläche. **Jeder offene Standort**, auch die drei Zweigbetriebe aus K10, lässt sich in vier Stufen ausbauen: zweimal acht Stellplätze (24.000 und 30.000 €), Werbepylon (+5 % Nachfrage, 12.000 €), Schauraum mit Glasfront (+10 %, 60.000 €, nach dem Pylon); eine Baustelle je Standort. Ereignisse aus K10 (`ausbau_geplant`, `ausbau_abgeschlossen`, `zweigbetrieb_eroeffnet`). Fenster „Bauen auf eigenem Grund“ im Betrieb-Menü mit Bautypen je Grundstück (Kosten, Plätze, Nachfrage, Bauzeit), Baustellen und Stufen je Standort, dazu Zurückholen der Autos; das Zweigbetrieb-Fenster nennt eigene Standorte beim Namen. Textmodus `standorte`, `bauen`, `standortstufe`. Replay `standortbau` (110 Spieltage: ohne Eigentum abgelehnt, Autohaus Grauthal und Verkaufsplatz Walbek gebaut, Verkauf des bebauten Grundstücks abgelehnt, Schauraum vor dem Pylon abgelehnt, vier Stufen gebaut, sechs Autos überstellt), Godot gleich bis auf den Cent.
- **Startkapital 90.000 € (AP47, `ap_lasttest_balance`, 2026-12-01, Inhaber: „setz deinen Vorschlag für die Wirtschaft um“):** Ursache aus dem Lasttest eingegrenzt, je eine Größe gemessen: mehr Angebote je Spieltag (3 → 4, 5, 6) änderten nichts (5 von 5 Seeds pleite), mehr Startkapital schon. Der Engpass ist das Umlaufvermögen: ein voller Hof mit 7 Autos bindet rund 60.000 €, mit 48.500 € trägt die Kasse nur 3 bis 4 Autos, der Hof bleibt halb leer und deckt die Fixkosten (rund 15.100 € je Spielmonat) nicht. Gemessen je 5 Seeds über ein Spieljahr: 48.500 € alle pleite, 65.000 € und 75.000 € je 2 pleite, **90.000 € keiner pleite, Umsatzrendite +0,4 bis +3,4 %**. Über drei Jahre mit 90.000 €: 3 von 5 Seeds stabil bei +1,4 bis +2,9 %, 2 kippen im zweiten Winter; dort kauft der Bot im Saisontief weiter ein, obwohl kaum verkauft wird (Bot-Verhalten; ein Spieler sieht das im Marktkalender kommen; die Kreditnutzung des Bots änderte daran nichts). Umgesetzt als Zahl in `daten/betriebsfuehrung.json start.kasse_eur` mit `_quelle`, im Spielmodus als `startkasse_cent` (`SPIELMODUS_V19` beginnt weiter mit 48.500 €, alle Replays unverändert). Bot-Händler mit 20 Seeds über 100 Spieltage: Rohertrag 12,6 %, Umsatzrendite 0,5 % im Median, ehrlicher Bot 15,5 % vor dem Betrugs-Bot, alle M1-Kriterien erfüllt. Offen: ein Bot, der Saisontiefs einplant, und danach erneut drei Jahre messen; die Story-Texte nennen keine Startsumme.
- **Lasttest über drei Spieljahre (AP43, `ap_lasttest_balance`, 2026-12-01) – Befund, noch keine Kalibrierung:** Neues Werkzeug `tools/lasttest.py` spielt je Seed 1.008 Spieltage mit dem Story-Bot (dieselbe Schleife wie `spiele_bot`, dazu Nebenaufträge), misst je Quartal Kasse, Betriebsvermögen, Umsatzrendite (Definition wie im Kalibrierungstest), Bestand, Protokolllänge und Rechenzeit und prüft am Ende Invarianten und verlustfreien Schnappschuss. **Technisch stabil:** 3 Jahre in 15 bis 20 Sekunden je Seed, rund 14.000 Ereignisse, keine Invariante verletzt, Schnappschuss immer gleich. **Wirtschaftlich nicht tragfähig für den ehrlichen Bot:** mit 5 Seeds geht er im Spielmodus vor den Rivalen (V16) in 4 von 5 Seeds pleite, mit Rivalen (V17) in 5 von 5, im heutigen Modus mit Betrugsmustern ebenfalls 5 von 5, meist im zweiten oder dritten Quartal. Rohertrag (13 bis 15 Prozent) und Standzeit (42 bis 60 Markttage) liegen dabei im K1-Zielband; es fehlt Durchsatz: der Bot verkauft im Hinterhof rund 1,7 Autos je Marktmonat bei rund 860 € Betriebs-Fixkosten je Marktmonat plus Stellplätzen, und sobald die Kasse unter seine Reserve fällt, kauft er nicht mehr nach (Abwärtsspirale; den Betriebsmittelkredit nutzt er nicht). Der 100-Tage-Kalibrierungstest mittelt über drei Seeds und sieht das nicht. **Vorschlag (Claude), nicht umgesetzt, weil jede Zahl in `preismodell.json` alte Replays verändern würde und darum einen eigenen Schalter mit eingefrorenem Spielmodus braucht:** (1) Bot nutzt die Kreditlinie, wenn die Kasse unter die Reserve fällt und Bestand da ist; (2) mehr Durchsatz im Hinterhof über mehr Angebote je Spieltag oder kürzere Standzeiten; (3) erst danach Fixkosten oder Betrugsfolgen anfassen. Nachmessung mit Kreditnutzung (`tools/lasttest.py --kredit`, nur Messung): weiter 5 von 5 pleite, nur ein bis zwei Quartale später. Der Verlauf je Quartal zeigt den Kern des Problems: im ersten Quartal trägt der Verkauf der vier geerbten Autos (ohne Einkaufspreis) das Ergebnis auf rund null, ab dem zweiten Quartal liegt die Umsatzrendite des reinen Handels bei etwa −20 bis −30 Prozent. Der 100-Tage-Kalibrierungstest enthält diesen Erbschaftseffekt und wirkt darum gesund. Ziel für die Abnahme: kein Pleite-Seed in 5 Seeds über drei Jahre, Umsatzrendite im Zielband auch ohne die geerbten Autos. **Für T1 unkritisch** (Spieltests dauern 20 bis 40 Spieltage, die Spirale beginnt ab etwa Spieltag 85), vor Demo und Balance-Runde aber zu lösen.
- **Nebenquests (AP41, `ap_quests_akte`, 2026-12-01, Vorschlag Claude nach K4):** Die Hauptquest-Akte 1 bis 6 liefen schon als Kapitel mit Triggern und Entscheidungen; neu ist die Auftrags-Engine für die Nebenquests, Schalter `nebenquests` (`SPIELMODUS_V18`). Je Spieltag wird ein Auftrag angeboten, sobald Händlerrang (`rang_min`) und seine Freischaltung aus `quests.json` erfüllt sind (`auftrag_angeboten`); unbeantwortet verfällt das Angebot nach 7 Spieltagen. Angenommen (`auftrag_angenommen`, Befehl `nebenquest`) zählen Schritte und Abschluss nur mit Ereignissen ab der Annahme (`auftragsschritt_erfuellt`, `auftrag_erfuellt`), nach der Frist `dauer_spieltage` ist er gescheitert. Entscheidungen einer Nebenquest gehen nur, solange sie angenommen ist. Prämie höchstens der Belohnungsdeckel aus K4 (fast alle 0 €, keine Geldquelle neben dem Handel). Angeboten werden nur die elf Aufträge aus `quests.json nebenquests_spielbar`, deren Schritt- und Abschlussereignisse der Kern schon schreibt (ein Test prüft das gegen den Code); die übrigen 25 folgen, wenn ihre Ereignisse gebaut sind (unter anderem Kundennamen, HU-Ergebnis, Jahresereignisse, Beziehungsstufen). Fenster „Aufträge“ im Betrieb-Menü: Angebot mit Anlass und Frist, laufend mit Schritten und Entscheidungsknöpfen, erledigt mit Ausgang; Textmodus `auftraege`, `auftrag`. Replay `nebenquests` (120 Spieltage: Preiskampf erfüllt, Vorkasse-Auftrag abgelehnt), Godot gleich bis auf den Cent. Gemessen: 200 Spieltage Bot plus Engine in 4 Sekunden.
- **Spielstand-Migration (AP42, `ap_migration`, 2026-12-01, Vorschlag Claude):** Schema 1 → 2 in `dienste/spielstand.gd`: ein älterer Stand wird beim Laden Schritt für Schritt gehoben; die erste Migration schaltet die Spielmodus-Schalter ein, die seit dem Speichern dazugekommen sind (ihr Zustand beginnt leer und wirkt erst ab jetzt), die Geschichte und ihre Prüfsumme bleiben unverändert. Der Bericht (`migrationen`) wird mitgespeichert, das Manifest vermerkt `migration_notwendig`. Danach prüfen Invarianten jeden geladenen Stand (kein Fahrzeug doppelt, Fahrzeugzähler nicht hinter den Nummern, kein Angebot doppelt, kein Werkstattauftrag ohne Fahrzeug, kein Ereignis aus der Zukunft); ein verletzter Stand wird nicht gespielt (`invariante_verletzt`). Eingefroren: `godot/tests/spielstaende/schema1.json` (Spielmodus vor den Rivalen, Spieltag 21); Test: laden, migrieren, 14 Tage weiterspielen, wieder speichern ohne zweite Migration; Gegenprobe mit doppeltem Fahrzeug.
- **Erfolgsbuch (AP40, `ap_erfolgsbuch`, 2026-12-01, Vorschlag Claude nach K3):** `erfolge_ansicht(erfolge)` in beiden Kernen wertet die 96 Erfolge aus `erfolge.json` mit dem Trigger-Grundgerüst aus AP4 (Formen ereignis, statistik, und, oder, nicht, folge, zeitfenster) gegen das Ereignisprotokoll aus. Nur lesen: Erfolge ändern nichts am Spiel (K3 Leitplanke), schreiben nichts ins Protokoll und brauchen darum keinen neuen Spielmodus; weil sie aus dem Protokoll abgeleitet werden, ist das Buch nach dem Laden sofort nachgetragen. Erfolge, deren Statistik das Grundgerüst nicht rechnet (heute zwei: `drei_tage_fertig`, `fuenf_prozent`), werden als nicht auswertbar geführt statt still falsch. Fenster „Erfolgsbuch“ im Betrieb-Menü: Stand gesamt, je Gruppe Name und Zähler, erreichte Erfolge grün, offene grau mit Beschreibung, verborgene erst nach dem Erreichen (nur ihre Zahl). Messung: der Story-Bot erreicht in 100 Spieltagen 23 Erfolge, die Auswertung dauert in Python unter 20 ms. Godot gleich wie Python im Replay `betrug`. Steam-Anbindung (GodotSteam) folgt mit `ap_steam_einrichtung` (nur mit dem Konto des Inhabers).
- **Betrugsmuster (AP39, `ap_inspektion_betrug`, 2026-12-01, Vorschlag Claude nach K9):** Schalter `betrugsmuster` (`SPIELMODUS_V17`). Zu Tachomanipulation und verschwiegenem Unfall (AP17) kommen die vier übrigen Muster aus K9 `betrugsmuster`, jedes mit seinen K9-Hinweisen (mindestens zwei, Text aus `inspektion.json`) und der K9-Häufigkeit je Einkaufsquelle: **Wasserschaden** (der K1-Wasserschaden wird verschwiegen, der Marktwert sieht ihn erst nach dem Nachweis, dann Faktor 0,7), **gefälschte Papiere** (Nachweis: Meldung und Anzeige, das Angebot verschwindet), **Strohmann-Händler** (Nachweis: die Gewährleistungsrücklage aus K1, 220 bis 600 €, geht von der Forderung ab), **Scheinangebot mit Vorkasse** (40 Prozent und mehr unter Markt; jeder Schritt vor Ort deckt es sicher auf, Kaufen ohne Besichtigung kostet das ganze Geld). Nachweis: ein messbarer Hinweis oder zwei Hinweise. Neue Prüfschritte aus K9: Anzeige lesen und Nachfrage (kostenlos, vom Schreibtisch), Teppich und Reserveradmulde (vor Ort), Unterbodenprüfung (20 €, nicht bei Online-Auktion und Import; jetzt auch für den dritten Unfallhinweis). Übersehene Folgen nach K9 und R2 20.4: Wasserschaden zeigt sich nach 14 bis 60 Spieltagen (am Hof Wertverlust, verkauft 30 Prozent Rückzahlung und Ruf −5), gefälschte Papiere nach 3 bis 10 Spieltagen (am Hof sichergestellt, verkauft voller Kaufpreis zurück und Ruf −8). Rivalen kaufen keine Schein- oder Hehlerware. Regeln in `inspektion.json betrug_spielregeln`, für Godot erzeugt als `KernAusbauDaten.BETRUG`. Ereignisse aus dem Kanon (`wasserschaden_entdeckt`, `papiere_gefaelscht_entdeckt`, `anzeige_erstattet`, `fake_inserat_erkannt`, `vorkasse_verloren`, `angebot_angefragt`). Besichtigung zeigt die vier Schritte (Anzeige und Nachfrage auch ohne Besuch), das Tagebuch die neuen Ereignisse; dabei behoben: die Rivalenzeile im Tagebuch nannte immer Nordkranz, jetzt den echten Rivalen und was er tut. Textmodus `schritt a3 anzeige|nachfrage|teppich|unterboden`. Replay `betrug` (60 Spieltage: Vorkasse verloren, Papiere blind gekauft und von der Polizei geholt, Wasserschaden und Strohmann nachgewiesen), Godot gleich bis auf den Cent. Bot-Messung (2 Seeds, 100 Spieltage): je Seed 2 bis 6 gefälschte Papiere, 4 bis 8 Scheinangebote und 6 bis 7 Wasserschäden erkannt; Zielband der Umsatzrendite unverändert grün. Offen aus K9: Mangelarten mit eigenen Hinweisen.
- **Datenschuld AP29 bis AP34 beglichen (2026-12-01):** Alle Zahlen der Betriebsführung stehen jetzt in `daten/betriebsfuehrung.json`, je Bereich mit `_quelle` (K1, K10 oder Vorschlag Claude); in `validate_daten` und 04a eingetragen. Python liest sie über `tools/ausbau_daten.py`, das sie für den Godot-Kern als `KernAusbauDaten.BETRIEBSFUEHRUNG` erzeugt; `spiel.gd` hat keine eigenen Zahlen mehr dafür. Die Werte sind unverändert übernommen (Vergleich alter gegen neuer Konstanten: alle gleich, auch im Typ), alle 30 Replays und Golden-Vektoren bleiben byte-gleich, darum kein neuer Spielmodus. Test `test_betriebsfuehrung_aus_daten_mit_quelle`.
- **`ap_fahrzeug_backen` (2026-11-30):** `FahrzeugModell.backe()` fasst ein Auto zu einem Mesh mit einer Fläche je Material zusammen, jedes Rad zu einem eigenen (Räder drehen sich weiter); gleiche Materialien werden über alle Autos geteilt (`geteiltes_material`). Gilt für Verkehr und fahrbare Autos; der 3D-Hof bleibt ungebacken, weil er die Karosserie je Auto umfärbt. Messmodus im Welt-Bildlauf (`WELT-MESSUNG`, Vergleich mit `--ohne-backen`): Flächen je Verkehrsauto 66 → 23, Draw-Calls an der Kreuzung 756 → 463 (−39 %). Die Bildzeit im Container (rund 300 ms) stammt aus Software-Rendering ohne Grafikkarte und ist kein Leistungswert; **eine Messung auf Zielhardware (Mac des Inhabers) steht noch aus** – dafür reicht der Welt-Bildlauf mit `-- --welt-bilder <ordner>`.
- **`ap_hauptmenue` (2026-11-30, Vorschlag Claude):** neue Startszene `szenen/hauptmenue.tscn`: Wiedereinstiegszeile („Letztes Mal: Tag n“), Weiterspielen, Neues Spiel (Rückfrage, wenn ein Stand existiert; der alte bleibt als Generation), Spielstand laden (die letzten acht Generationen), Einstellungen, Beenden. Ein beschädigter Stand wird nicht mehr still ersetzt: das Menü fragt, ob der vorige geladen werden soll (04 Abschnitt 9.4). Einstellungen (`EinstellungenFenster`, gespeichert in `user://einstellungen.cfg`): Sprache, Lautstärke, Vollbild, geführten Einstieg wieder zeigen. Pause mit Esc in der Spielszene: weiter, Einstellungen, speichern und zum Hauptmenü, speichern und beenden. Kommandozeilen-Starts (`--seed`, `--neu`, `--spiel-bilder`, `--screenshots`) gehen weiter direkt ins Spiel; Bildmodus `--menue-bilder`.
- **`ap_onboarding` (2026-11-30, Vorschlag Claude):** gefuehrter Einstieg in acht Schritten (`skripte/einstieg.gd`): Gretas Zettel, geerbte Wagen aufnehmen, auszeichnen (die zwei Ebenen), erstes Angebot ansehen, Befund und Probefahrt, Tag beenden, erster Kunde, raus in die Region. Der Stand wird allein aus dem Ereignisprotokoll abgeleitet (nach dem Laden sofort richtig, in beliebiger Reihenfolge erledigbar); erscheint als Leiste unter dem Spielkopf mit „Einstieg n von 8“, Nebenhinweis zur Inzahlungnahme, sobald ein wartender Kunde einen Altwagen hat (03: neue Entscheidungsart). Überspringbar mit Rückfrage (`einstieg.ueberspringen.frage`), gemerkt in `user://einstellungen.cfg` (`skripte/einstellungen.gd`). Abweichung von 03 Abschnitt 12: die Reihenfolge folgt dem echten Spielbeginn mit vier geerbten Wagen statt einem Einkauf zuerst; das Messereignis `neue_entscheidungsart_eingefuehrt` mit Spielminute folgt mit der Telemetrie.
- **`ap_abendabschluss` (2026-11-30, Vorschlag Claude):** `abendbericht(tag)` in beiden Kernen (Python und Godot gleich, Replay `abende` vergleicht 21 Abende Feld für Feld): die fünf Zahlen aus 03 Abschnitt 5.3 / K3 10.4 – Handelsspanne aus Verkäufen (gegenüber gestern), Nach Standkosten und Steuer (gegenüber dem Wochenmittel), Kasse in sieben Tagen ohne Verkäufe, Markttage im Bestand mit Langstehern (über 70 Markttage, K1 Zielband), letzte Schätzung (besser/schlechter als die vorige); höchstens eine Ursache (Zugaben oder Langsteher-Standkosten), eine Vorschau (Ruhetag, Prüfergebnisse, Werkstatt fertig, Auktion, neue Angebote), ein nahes Ziel (Betriebsvermögen bis zum nächsten Händlerrang aus `fortschritt_referenz`), nach einem roten Tag der Rückschlag-Hinweis. Neues `AbendFenster` nach „Tag beenden“ mit „Nächster Tag“ und „Speichern und beenden“ gleich groß; Textmodus zeigt den Abend nach `tag`. **Sonntag als Ruhetag** (Kanon `kalender.ruhetag`, K6; Schalter `ruhetag` im Spielmodus): keine neuen Angebote, keine Kunden, Orte geschlossen; die Nachfrage der Woche verteilt sich auf die sechs offenen Tage (Verkaufschance × 7/6). Die Replays mit Tagesuhr laufen unverändert mit `SPIELMODUS_V3`. Die Privatentscheidung am Abend kommt mit `ap_privatleben` (M3).
- **`ap_spielstand` (2026-11-29):** `godot/dienste/spielstand.gd` speichert Generationen (`gen-NNNNNN.json.zst`, Zstandard), schreibt atomar (`.tmp` → zurücklesen → SHA-256 → mit dem echten Lader probeladen → umbenennen → Manifest → `AKTUELL`), räumt auf (neueste 5 plus je Spielmonat die letzte für 3 Monate) und lädt nur mit passender Prüfsumme; ein beschädigter Stand wird gemeldet und der vorige angeboten. Die Spielszene speichert jeden Abend (`Tag beenden`) und setzt beim Start den letzten Stand fort (`--neu` oder „Neues Spiel“ beginnt neu, der alte Stand bleibt als Generation). Tests (`tests/test_spielstand.gd`): verlustfrei hin und zurück, Generationen, Beschädigung mit Ersatz, neuere Version abgelehnt, **0 verlorene Spielstände in 100 Abbruchversuchen** (Abnahmekriterium M2). Projekt: `config/version` 0.3.0, eigener Benutzerordner „Autohaus“.
- **`ap_texte_tr` (2026-11-29):** `godot/skripte/t.gd` lädt `ui_texte.json` in Godots TranslationServer (`T.t`, `T.tn` mit Mehrzahl, `T.eur`, `T.km`, `T.dezimal` nach dem Formatblock der Sprache). Spielszene, Gesprächs-, Auktions- und Drehbuchfenster sowie die 3D-Graubox zeigen keinen Klartext mehr: 239 neue Schlüssel (jetzt 532, Deutsch und Englisch, 0 Warnungen). Die Taste L im Drehbuchfenster schaltet die ganze Oberfläche um. Neu: `validate_ui_texte.py --streng` findet Klartext in `godot/szenen` und `godot/skripte` (Knotennamen und Entwicklermeldungen ausgenommen, `# text-ok` für bewusste Ausnahmen) – Abnahmekriterium „0 fehlende Textschlüssel“ erfüllt; `tests/test_texte.gd` prüft die dynamisch gebauten Schlüssel (Gesprächszüge, Kundentypen, Kalender, Tagebuch).
- **`ap_bildschirme_handel` (2026-11-29, Vorschlag Claude):** Vier Bildschirme nach 03 über einer gemeinsamen Basis (`FensterBasis`):
  - **Einkaufsbörse** (4.1): Liste mit Quelle, Fahrzeug, Preis; Anzeige im Wortlaut aus den 20 Floskeln von K9 (Klick erklärt am Ort); Grenzpreis (K1); genau ein sichtbares Risiko; Quelle, Wegzeit, Prüfmöglichkeit; Merken, Besichtigen, Nicht interessant.
  - **Besichtigung** (4.2): neun Baugruppen mit drei Formen (○ offen, ◆ Befund, ✓ ohne), Prüfschritte mit Kosten, Hinweise, der eine Satz zur nächsten Stufe (Prüfgrenze aus K9), eigene Schätzung, Kaufen oder Gehen.
  - **Werkstatt** (4.5): Brett der laufenden Aufträge über sieben Markttage, Auftragszettel mit Kosten, Stunden, Teilen und Dauer **vor** der Entscheidung, Teilequalität Notlösung/Standard/Neuteil mit Pfusch-Warnung, gesammelte Rückmeldungen.
  - **Auszeichnen** (12, „die zwei Ebenen“): Preis wählen, Preislage und Marktspanne, Handelsspanne und „Bleibt übrig“ nach Steuer, Standkosten bis zur Zielstandzeit und Gewährleistung.
  - **Kern (Python und Godot gleich):** nur lesend `angebot_info`, `werkstatt_angebot`, `auszeichnung`, `naechste_pruefstufe`; neue Befehle `ablehnen`, `schaetzen` (die Schätzung wird nach dem Kauf mit `wertschaetzung_aufgeloest` aufgelöst, K9 §11) und `reparieren` mit `qualitaet` (Notlösung: Stufe 3, eine Notlösung mehr am Fahrzeug, `nacharbeit_noetig`). Ein Paritätsvektor (`handel.json → anzeige`, 221 Einträge) stimmt; Gegenprobe erkannt. Alte Golden-Vektoren und Replays unverändert.
  - **Bewusst noch nicht:** weitere Prüfstufen, Verhandeln mit dem Verkäufer und Betrugsmuster (K9, `ap_inspektion_betrug`, M3), Hebebühnen und Personal (K10, M3), Ziehen auf dem Werkstattbrett; die Wegzeit wird gezeigt, verbraucht aber noch keine Zeit. Floskel- und Segmentnamen aus den Kapiteldaten schreiben teils noch ae/oe/ue.
- **`ap_bildschirm_verhandlung` (2026-11-29, Vorschlag Claude):** Das Gesprächsfenster folgt jetzt 03 §4.4 mit allen sieben Bereichen: A Kopf (Kunde erst nach der Bedarfsfrage, Stimmung als Wort, Geduld als Punkte und Zahl), B Gegenüber (was er sucht, Budget als Spanne ±25 %, nach der Bedarfsfrage ±8 %, offener Einwand mit Antworten), C Verlauf aus dem Protokoll mit „hat gewirkt“ oder „bleibt offen“, D Fahrzeugordner mit elf Belegarten und sichtbaren Lücken, E Züge mit den Kosten der nächsten Zugabe **vor** dem Zug, F beide Ebenen beim aktuellen Preis und die eigene Untergrenze, G Handschlag immer sichtbar. Kein Preisregler, keine verdeckte Würfelprobe.
  - **Kern (Python und Godot gleich):** `gespraech_ansicht` (nur lesen) und `naechste_zugabe` (die bisherige Zugabe-Regel, nur ohne Wirkung; die Refaktorierung ist verhaltensgleich, alle Vektoren unverändert). Der Paritätsvektor `anzeige` enthält jetzt auch Gesprächsansichten vor und nach Bedarfsfrage und Zugabe.
  - **Anrede vereinheitlicht:** Die Sprachdatei duzt den Spieler; sieben gesiezte Texte (Auktion, Altwagen, Tagebuch) sind auf „du“ umgestellt. „Was bieten Sie?“ bleibt: Dort spricht der Spieler den Kunden an.
  - **Bewusst noch nicht:** Finanzierung (Knopf sichtbar, gesperrt), Belege einzeln vorlegen als eigener Zug – sie wirken bisher über die Antworten, die einen Beleg verlangen; Stimmungsanimation.
  - **Offen:** Datentexte aus den Kapiteldateien (z. B. Aufgaben in `quests.json`, Antworten in `verhandlung.json`) schreiben Umlaute noch als ae/oe/ue und haben teils kein Englisch (Erkennungsmerkmale der Kundentypen); die 3D-Graubox liest ihre Fahrzeuge weiter aus `fahrzeuge_graubox.json` statt aus dem Kern (G4/G9-Teil des Pakets). Dateien, Generationen und Autospeichern (04 §9.1–9.4) folgen mit `ap_spielstand` in M2.

**Risiken:** Python und GDScript runden verschieden (hoch; Gegenmittel Cent-Ganzzahlen, ein Rundungsort, SHA-256 beidseitig, 04 §6.4/§7.3). V8-Kalibrierung macht das Spiel vergeblich (mittel; Gegenmittel: Standzeit als sichtbarer Hebel, Schwierigkeit als Regelsatz).

**Entscheidungsstelle 1:** Der Inhaber spielt Textmodus und Graubox: weitermachen, ändern oder stoppen (KONZEPT §15). Spätestens hier sollte F2 (Perspektive) beantwortet sein – sonst bleibt es bei A mit einer Kamera, die B später erlaubt.

### 3.3 M2 Spielbarer Kern (11 PW, Spanne 6,5–17)

**Ziel:** Ein Spieltag mit Kaufen, Reparieren, Verhandeln, Verkaufen und Abendabschluss in Godot; geführter Einstieg; Speichern und Laden. **Das ist der „erste spielbare Kern“.**

| Paket | Inhalt | PW |
|---|---|---|
| `ap_spielstand` | Generationen, atomares Schreiben, SHA-256, Autospeichern am Abend (04 §9) | 1 |
| `ap_texte_tr` | alle Texte über `tr()` aus `daten/ui_texte.json`; `oberflaeche.gd` liest nur noch den Kern (G4, G9) | 1 |
| `ap_bildschirme_handel` | Einkaufsbörse, Besichtigung, Werkstattzettel, Auszeichnen (03 §4.1, §4.2, §4.5) | 2 |
| `ap_bildschirm_verhandlung` | Stimmung als Wort, Belege, Zugaben, Inzahlungnahme (03 §4.4, K2) | 1,5 |
| `ap_abendabschluss` | fünf Zahlen mit Ursache, zwei Ebenen, Vorschau (03 §5.3) | 1 |
| `ap_onboarding` | Einstieg 15 Minuten nach 03 §12 | 1,5 |
| `ap_hauptmenue` | Hauptmenü, Einstellungen, Pause, Spielstandauswahl | 1 |
| `ap_fahrzeug_backen` | ein Mesh je Fahrzeug, geteilte Materialien, Messmodus (G10) | 1 |
| `ap_spieltest_t2` | T2 und T3 mit je 5 Fremden, Änderungen nach RITE | 1 |

**Abnahmekriterien:** Zeit bis zur ersten Handlung im Median ≤ 30 s; Inzahlungnahme im Median vor Minute 12 (gemessen über `neue_entscheidungsart_eingefuehrt`); ≥ 4 von 5 Fremden schließen Tag 1 ohne Hilfe ab (`tag_abgeschlossen`, Erfolg `erster_tagesabschluss`); ≤ 2 „nervt“-Marker in 30 Minuten im Mittel; Hofübersicht mit 25 Autos ≤ 600 Draw Calls; 0 fehlende Textschlüssel (`validate_ui_texte.py --streng`); 0 verlorene Spielstände in 100 Abbruchversuchen.

**Risiken:** Rechenlogik sickert in die Oberfläche (hoch bei KI-Unterstützung, 04 §19). Stimmung kippt trotz Plan nach Minute 12 (mittel; F1 bleibt offen).

### 3.4 M3 Tiefe (13 PW, Spanne 8,5–18,5)

**Ziel:** Tiefe für die ersten zehn Stunden.

| Paket | Inhalt | Kapitel | PW |
|---|---|---|---|
| `ap_inspektion_betrug` | Prüfstufen, Mangelarten, Betrugsmuster mit je zwei Hinweisen | K9, F6 | 2 |
| `ap_werkstatt_personal` | Kapazität, Mitarbeiter mit Arbeitshistorie, fünf Delegationsstufen | K10 | 2 |
| `ap_ausbau_hof` | Ausbau in Stufen ohne Wartezeit, achter Stellplatz an Tag 2 bezahlbar | K10, K6 §9 | 1,5 |
| `ap_erfolgsbuch` | Erfolge aus Triggern, Sammlungen, Nachtragen beim Laden | K3 | 1,5 |
| `ap_quests_akte` | Hauptquest Akte 1–3, erste Nebenquests | K4, F11 | 2 |
| `ap_privatleben` | Minimalmodell: Abendentscheidung, Wohnung, drei Personen | K5, F12 | 1 |
| `ap_migration` | erste Spielstand-Migration, Invarianten im Tagesabschluss | 04 §9.5, §13 | 1 |
| `ap_lasttest_balance` | drei Spieljahre headless, Balance-Bots über alle Systeme | 04 §12.5 | 1 |
| `ap_spieltest_t4` | 8–10 Fremde je zwei Stunden | R5 §4.4 | 1 |

**Abnahmekriterien:** ≥ 7 von 10 Testern erreichen in zwei Stunden alle vier Punkte aus R5 §3.2 (voller Spieltag, versteckter Mangel selbst gefunden, Verhandlung gewonnen, Spezialisierung gesehen) – das ist die **Rückerstattungsgrenze** von Steam; 0 Sonderabfragen im Erfolgs-/Quest-/Privatcode; Migration eines eingefrorenen Stands mit 0 Invariantenfehlern; Tagesabschluss bei 200 Fahrzeugen ≤ 50 ms; ein untätiger Bot **verliert** Geld (keine passive Geldquelle, Leitplanke); ≥ 69 % erreichen den ersten Tagesabschluss (Ziel aus K6 §9).

**Risiken:** Umfang wächst schneller als die Zeit (hoch; Gegenmittel: nach Haltekurve kürzen, Rest in Updates). Betrug lohnt sich doch (mittel; Betrugs-Bot in jedem Balancelauf).

### 3.5 M4 Vertical Slice, Store-Seite, Wunschlisten-Test (10 PW, Spanne 6–17)

**Ziel:** Vertical Slice in Zieloptik, öffentliche Steam-Seite, Wunschlisten-Test als Datenbasis.

Pakete: Spielname festlegen und prüfen (`ap_name_marken`, F14; vor der Store-Seite, weil ein späterer Namenswechsel Reichweite kostet), Zieloptik (`ap_optik_slice`, 3 PW, die größte Unsicherheit: Spanne 2–5), Ton (`ap_ton`), Englisch gegengelesen (`ap_lokalisierung_en`), Steamworks-Einrichtung mit Gebühr, Inhaltsfragebogen und GodotSteam-Spiegel (`ap_steam_einrichtung`), Store-Seite mit Kapselbildern, fünf Screenshots, Trailer und KI-Angabe (`ap_store_seite`), Marketingstart (`ap_marketing_start`), Leistungsmessung GTX 1060 und Steam Deck (`ap_leistung_messung`), Mehrtagestest T5 (`ap_spieltest_t5`).

**Abnahmekriterien:** ≥ 1.500 Wunschlisten nach ≥ 6 Wochen öffentlicher Seite; ≥ 60 fps (5-%-Perzentil) in der Hofübersicht auf GTX 1060 bei 1080p (KONZEPT §10); ≥ 30 fps auf dem Steam Deck; 100 % der fehlenden Steam-Erfolge beim Laden nachgetragen (04 §15.3); `validate_daten.py --streng` 0 Befunde; ≥ 6 von 10 Testern spielen an einem zweiten Tag freiwillig weiter.

**Die 1.500 sind eine Schätzung**, keine Branchennorm. Begründung: Die oberen 5 % des Next Fest im Februar 2026 gewannen etwa 7.000 Wunschlisten während des Festivals (GameDiscoverCo, §15 Q9); wer *ohne* Festival in sechs Wochen nicht einmal ein Viertel davon sammelt, hat ein Problem mit Seite, Trailer oder Thema, das ein Festival nicht löst.

**Entscheidungsstelle 2:** Wunschlisten, T5 und Leistung entscheiden: weiter zu M5, ändern (Seite, Trailer, Zielgruppe) oder stoppen. **F16 (Early Access) spätestens hier** – nach diesem Punkt ist die Wahl praktisch nicht umkehrbar.

### 3.6 M5 Demo und Next Fest (8 PW, Spanne 5–12)

**Ziel:** Kostenlose Demo, Next Fest, Rückmeldungen eingearbeitet, Kampagne vollständig.

Pakete: Demo als eigene App, erster Spieltag plus Tag 2–3, Spielstand ins Vollspiel übernehmbar (04 §15.4); Hauptquest Akte 4–6 mit Wegwahl; Rückmeldungen und Fehler; Next Fest (Anmeldung, Livestream, Demo-Update); lokale Messdatei mit getrenntem Opt-in (F17) und Absturzmeldung beim Neustart; Balance-Runde.

**Abnahmekriterien:** < 1 Absturz je 20 Spielstunden (KONZEPT §10); ≥ 3.000 Wunschlisten Zuwachs während des Next Fest; Demo im Median ≥ 25 Minuten gespielt; ≥ 10.000 Wunschlisten vor Festlegung des Release-Termins; 0 offene Fehler der Schwere „Absturz“ oder „Spielstandverlust“.

**Risiken:** Demo verbraucht das Spiel (mittel; Demo endet nach Tag 3 mit offener Vorschau). Next Fest bringt wenig, weil tausende Demos konkurrieren (hoch; eigene Kurzvideos und Streamer-Ansprache *vor* dem Festival; Release erst nach erreichtem Ziel).

### 3.7 M6 Release (6 PW, Spanne 3,5–8,5)

**Ziel:** Version 1.0 als Einmalkauf, stabil, vollständig Deutsch und Englisch.

Pakete: Restinhalte und Steam-Erfolge, Release-Tor (alle Tests, Migration über alle Demo- und Beta-Stände, Lokalisierung streng), Build-Review bei Valve, Preis und Launch-Rabatt, Pressekeys, Launchwoche mit zwei Wochen Korrekturen.

**Abnahmekriterien:** 0 fehlgeschlagene Tests; jeder eingefrorene Demo-/Beta-Stand lädt mit 0 Fehlern; nach 30 Tagen ≥ 80 % positive Rezensionen; Rückerstattungsquote ≤ 10 % (Schätzung, Steamworks-Finanzbericht); ≥ 71 % erreichen den ersten Verkauf (Steam-Erfolgsquote wie in R7, Ziel aus K6 §9).

**Risiken:** Bewertungseinbruch im Release-Monat wie beim Vorbild (−26 Punkte, R6 §4.2); Termin in einer Woche mit großen Genre-Neuheiten.

---

## 4. Der Weg vom heutigen Stand zum ersten spielbaren Kern

Die Reihenfolge folgt den Abhängigkeiten in `meilensteine.json` (zyklenfrei geprüft). Jeder Schritt endet mit etwas, das man **sehen oder ausführen** kann – sonst ist er nicht fertig (Arbeitsregel aus `CLAUDE.md`: Tests zusammen mit der Umsetzung, echtes Ergebnis berichten).

### 4.1 Die ersten vier Wochen, Schritt für Schritt

| Nr | Schritt | Dateien | Fertig, wenn … |
|---|---|---|---|
| 1 | Godot 4.7.2 installieren, Projekt öffnen, `config/features` auf 4.7 heben | `godot/project.godot` | Bildmodus `--screenshots` druckt `FERTIG Datenfehler=0 Fahrzeuge=22 …` wie unter 4.5.1 |
| 2 | README angleichen (sieben Bilder, aktuelle `FERTIG`-Zeile, G11) | `godot/README.md` | Text und Ausgabe stimmen überein |
| 3 | Datenkopie: Skript kopiert die benötigten Dateien aus `daten/` nach `godot/daten/kern/`, schreibt `manifest.json` mit SHA-256 je Datei | `tools/baue_godot_daten.py`, Test dazu | zweimal laufen ergibt dasselbe Manifest; geänderte Quelle ergibt andere Prüfsumme |
| 4 | Lader: `daten.gd` liest die Kopie, prüft das Manifest, wandelt Zahlen nach Schema in `int` (G12), keine Ersatzwerte (G5) | `godot/skripte/daten.gd` | fehlender Pflichtwert erzeugt sichtbaren Fehler statt stiller Annahme |
| 5 | Testläufer: lädt `tests/test_*.gd`, zählt, Exit 0/1 | `godot/tests/laeufer.gd` | `godot --headless -s tests/laeufer.gd` endet von selbst mit Exit-Code |
| 6 | Kernreinheit: verbotene Wörter in `godot/kern/**` | `tools/pruefe_kernreinheit.py` + Test | ein absichtlich eingebautes `randi()` wird gefunden |
| 7 | Kalender und Uhr: Spieltag, Phase, Markttag, 28-Tage-Monat (G6) | `godot/kern/zeit/kalender.gd`, `uhr.gd` | Test: Tag 1 Morgen → Abend → Tag 2; 56 Markttage = 8 Spieltage bei Faktor 7 |
| 8 | Zufallsstrom `hash(seed, strom, objekt, tag, zaehler)` mit SHA-256 auf beiden Seiten | `godot/kern/zufall/strom.gd`, Gegenstück in Python | dieselben 1.000 Werte in Python und Godot |
| 9 | Ereignisprotokoll, Statistik, Trigger nach `trigger_schema` | `godot/kern/ereignisse/*.gd` | Trigger-Beispiele aus dem Kanon werten in Godot gleich aus wie `kanon_lib.pruefe_trigger` sie zulässt |
| 10 | V8-Kalibrierung (B1, B2) in K1 – **eigene Aufgabe, nicht in diesem Kapitel gelöst** | `daten/preismodell.json`, `tools/preissim.py` | Bot-Händler im Python-Modell trifft Rohertrag 10–18 % und Rendite um 1 % |

### 4.2 Danach bis Ende M1

11. **Golden-Vektoren** (`tools/erzeuge_golden.py` → `godot/tests/golden/autohaus_regeln_v1.json`): Fall 1 ist die V8-Musterrechnung (Verkauf 18.000 €, Einkauf 15.300 €, Rohertrag 2.700 €, Differenzsteuer 431 €). Godot-Kern `kern/wirtschaft/bewertung.gd`, `steuer.gd`, `standkosten.gd` muss sie auf den Cent treffen. `kalkulation.gd` ruft danach nur noch den Kern auf.
12. **Graubox an den Kanon:** Zustand 1 = neuwertig (G1), Typ-IDs `suv_gelaendewagen`, `sportwagen_coupe`, `cabrio_roadster` (G2), Bauformen `schraegheck`, `kastenwagen` (G3); Anzeige „Tag 6 · 42 Markttage“ (G7). Prüfung: `validate_daten.py` meldet die Abgleichwarnungen nicht mehr.
13. **Handel im Kern:** `kern/spiel.gd` mit `befehl()` und `schritt()`; Befehle `angebot_ansehen`, `pruefen` (Sichtprüfung), `fahrzeug_kaufen`, `werkstattauftrag_erstellen`, `preis_setzen`, `kunde_bedienen`. Jeder Befehl schreibt Kanon-Ereignisse (`fahrzeug_gekauft`, `werkstattauftrag_erstellt`, `fahrzeug_verkauft`, `tag_abgeschlossen`).
14. **Verhandlung im Kern:** Einwand, Beleg, Zugabe, Inzahlungnahme aus `daten/verhandlung.json`; Spiegeltest gegen `tools/verhandlungssim.py` mit denselben Seeds.
15. **Textmodus** (`tools/spiele_text.py`): ein Tag im Terminal – damit der Inhaber zum ersten Mal **handeln** kann, Wochen bevor es Bildschirme gibt. Das beantwortet seine Frage „wird das ein Charakter- oder ein Aufbauspiel?“ am lebenden Objekt.
16. **Replays und Bots:** „erste Woche nach Onboarding“, „Pleite mit Vorwarnung“, „100 Tage Bot-Händler“; Bots: ehrlich, Betrüger, Schnellverkäufer, Lagerhalter, untätig.

### 4.3 Danach bis zum ersten spielbaren Kern (M2)

17. Spielstand (Generationen, Prüfsumme) → 18. Texte über `tr()` → 19. Einkaufsbörse und Besichtigung → 20. Werkstattzettel und Auszeichnen mit den zwei Ebenen → 21. Verhandlungsbildschirm → 22. Abendabschluss → 23. Einstieg nach dem Minutenplan 03 §12 → 24. Hauptmenü → 25. Fahrzeug backen und Messmodus → 26. Spieltests T2/T3.

**Was der Inhaber nach Schritt 23 sieht:** Hof in unter 30 Sekunden, Gretas Zettel, drei Angebote, ein Reifenhinweis, ein Gespräch mit Einwand und Beleg, der Kauf rollt auf den Platz, eine Reparatur mit Kosten vorher, die zwei Ebenen beim Auszeichnen, der erste Kunde mit Inzahlungnahme in Minute 11, Abendabschluss in Minute 13. Das ist die „genaue Einleitung“, die heute fehlt.

### 4.4 Was bewusst **nicht** vor dem spielbaren Kern gebaut wird

Mitarbeiter, Ausbau, Privatleben, Hauptquest, Erfolgsbuch, Steam-Anbindung, Zieloptik, Musik. Alles das ist in M3/M4 eingeplant. Begründung: Wenn der Handel in Spieltest T2 nicht trägt, ändert sich alles darüber; vorher gebaut wäre es Wegwerfarbeit.

---

## 5. Testplan

### 5.1 Automatische Tests (laufen bei jeder Änderung)

| Ebene | Werkzeug | Ab | Tor |
|---|---|---|---|
| Datenprüfung | `tools/kanon_check.py`, `tools/validate_*.py` (heute 13 Prüfer einschließlich `validate_meilensteine.py`) | heute | 0 Fehler; vor Release `--streng` |
| Python-Referenz | `unittest` in `tools/` | heute | alle grün |
| Golden-Vektoren | `erzeuge_golden.py` → Python und Godot | M1 | 0 Cent Abweichung |
| Spiegeltests Kern | `godot/tests/laeufer.gd` | M1 | alle grün |
| Replays | gleiche Befehlsliste in Python und Godot | M1 | gleiche SHA-256 |
| Kernreinheit | `pruefe_kernreinheit.py` | M1 | 0 Fundstellen |
| Lasttest | drei Spieljahre headless | M3 | ≤ 5 ms je Markttag, ≤ 50 ms je Abschluss (04 §12.5) |
| Bildvergleich | Bildmodus + Referenzbilder | M2 | ≤ 2 % mittlere Abweichung (04 §12.6) |
| Leistung | Messmodus auf Referenzrechner und Steam Deck | M4 | 60 fps / 30 fps |
| Migration | eingefrorene alte Spielstände | M3 | 0 Fehler |

### 5.2 Bot-Simulation (Balance ohne Menschen)

Fünf Bots spielen je 20 Seeds über 100 Markttage, ab M3 über drei Spieljahre:

| Bot | Verhalten | Muss gelten |
|---|---|---|
| ehrlich | prüft, legt Mängel offen, preist nach Markt | Rohertrag je Fahrzeug 10–18 %, Umsatzrendite um 1 % (V8) |
| Betrüger | verschweigt Mängel, kauft ohne Prüfung | mindestens 5 % schlechter als ehrlich (F6) |
| Schnellverkäufer | verkauft mit Abschlag nach kurzer Standzeit | besser als Lagerhalter (V8 Regel 1: Standzeit ist der wichtigste Hebel) |
| Lagerhalter | hält auf hohen Preis | Standkosten fressen die Marge sichtbar |
| untätig | tut nichts | Kasse **sinkt** (keine passive Geldquelle) |

Ausgabe je Lauf: Kennzahlen je Bot als JSON, Abweichung von den Korridoren als Fehler. Das ist zugleich die Prüfung, die Befund B1 schließt.

### 5.3 Spieltests mit Fremden (aus R5 §4.4, ergänzt)

| Runde | Wann | Wer | Dauer | Gemessen |
|---|---|---|---|---|
| T1 | Ende M1 | 4–5 Genre-Kenner | 20 min Textmodus | Verständnis der zwei Ebenen, Laut-Denken |
| T2 | M2 | 5 Personen, davon 2 genre-fremd | 30 min | Minute-für-Minute-Marker (gut/Idee/nervt), Abbruchpunkt, Zeit bis erste Handlung |
| T3 | M2 | dieselben 5 nach Änderung | 30 min | hat die Behebung gewirkt (RITE) |
| T4 | Ende M3 | 8–10 Personen | 2 h | vier Punkte aus R5 §3.2 in zwei Stunden |
| T5 | M4 | 10+ Personen | mehrere Tage | Wiederaufnahme, Abbruchstellen, Tagebuch |
| Demo | M5 | öffentlich | frei | Spielzeit-Median (Steamworks), Rückmeldungen |

**Wo Tester herkommen (kostenlos):** Bekanntenkreis für T1–T3, Godot- und Simulationsspiel-Communities für T4/T5, Steam-Playtest-Funktion ab M4. *Ob Steam Playtest eine eigene Gebühr kostet, wurde in dieser Sitzung nicht geprüft (offener Punkt O6).*

### 5.4 Messgrößen und wie sie entstehen

| Messgröße | Quelle | Ziel |
|---|---|---|
| Abbruchpunkt (Minute, in der ein Tester aufhört oder abschaltet) | Beobachtung T2–T5, lokale Messdatei | Median > 30 min in T2 |
| Zeit bis zur ersten Handlung | Aufnahme | ≤ 30 s |
| Minute der ersten neuen Entscheidungsart | Ereignis `neue_entscheidungsart_eingefuehrt` | < 12 |
| „nervt“-Marker in 30 min | Markerverfahren des Inhabers | ≤ 2 im Mittel |
| Erfolgsquoten (Haltekurve) | lokal ab M2, Steam-Schnittstelle ab Release | Zielwerte aus K6 §9: `hof_angetreten` 89 %, `erster_verkauf` 71 %, `erster_tagesabschluss` 69 %, `platz_acht` 66 %, `kapitel_eins` 56 % |
| Zwei-Stunden-Punkte | T4 | ≥ 7 von 10 |
| Rückerstattungsquote | Steamworks | ≤ 10 % |
| Absturzrate | Neustartmeldung, Opt-in | < 1 je 20 h |

Die lokale Messdatei verlässt den Rechner nicht; Übermittlung nur mit getrenntem Opt-in (F17-Standard). Nach Release liefern die Steam-Erfolgsquoten die Haltekurve ohne Einwilligungsproblem (R10 §S.3).

---

## 6. Steam-Bedingungen, geprüft am 2026-11-28

`partner.steamgames.com` war aus dieser Umgebung **nicht** direkt abrufbar (Netzwerksperre); die Aussagen stammen aus der Websuche über Valves Seiten und Fachpresse. Vor jedem kostenpflichtigen Schritt erneut auf Steamworks prüfen.

| Punkt | Stand | Quelle | Belegstärke |
|---|---|---|---|
| Steam-Direct-Gebühr | 100 USD je Spiel, nicht erstattbar, aber mit der Auszahlung verrechnet, sobald das Spiel 1.000 USD bereinigten Bruttoumsatz erreicht – **kostenpflichtig** | Q1 (Steamworks App-Fee-Seite) | hoch |
| Wartezeit | 30 Tage zwischen Zahlung der Gebühr und Release, damit Valve die Angaben prüfen kann | Q2 (Steam-Direct-Seite) | hoch |
| Store-Seite | „Coming soon“ mindestens zwei Wochen öffentlich vor Release | Q2 | hoch |
| Prüfung der Seite | Spanne 1–5 Werktage in Leitfäden, Empfehlung: mindestens 7 Tage einplanen | Q3 (Sekundärquellen) | mittel |
| Inhaltsfragebogen | Pflicht vor Prüfung von Seite und Build; Abschnitte allgemeine Inhalte, Inhalte für Erwachsene, KI-Nutzung; erzeugt Altersfreigaben für mehrere Länder | Q4 | hoch |
| Altersfreigabe Deutschland | seit 15.11.2024 Pflicht, sonst für deutsche Kunden unsichtbar; über Steams Fragebogen **kostenlos**; USK-Siegel nur eintragen, wenn die Fassung wirklich von der USK geprüft wurde | Q5, Q6 | hoch |
| KI-Angabe | seit Januar 2026 neu gefasst: offenzulegen sind KI-Inhalte, die Spieler sehen (im Spiel, auf der Store-Seite, in Community-Material); interne Werkzeuge wie Code-Assistenten sind ausgenommen; vorab erzeugte Inhalte werden wie andere geprüft, live erzeugte brauchen Schutzmaßnahmen | Q7 | mittel bis hoch (Fachpresse zur Valve-Änderung) |
| Next Fest | dreimal jährlich; Februar 2027: 22.02.–01.03., Anmeldeschluss 10.01.2027; Juni 2027: 14.–21.06., Anmeldung bis 25.04., Unterlagen bis 31.05.; Oktober 2027 genannt, nicht gesichert | Q8 | hoch |
| Wunschlisten-Umwandlung | Median erste Woche 0,15 × Wunschlisten (Spiele > 25.000 Wunschlisten, 09/2024–09/2025), bei Preis > 10 USD 0,10 ×; Streuung 0,1- bis 10-fach | Q9 (GameDiscoverCo) | mittel |
| Next-Fest-Wirkung | obere 5 % gewannen im Februar 2026 rund 7.000 Wunschlisten (Vorjahr rund 10.000); Ertrag je Impression gefallen | Q9b | mittel |
| Early Access | keine Versprechen über die Zukunft; nicht ohne spielbares Spiel starten; Spielstand-brechende Updates vorher ankündigen | Q10 (Steamworks-EA-Seite, Fachpresse) | hoch, Text teils älter |
| Rückerstattung | innerhalb 14 Tagen nach Kauf und unter 2 Stunden Spielzeit, aus jedem Grund; bei Early Access zählt Spielzeit vor 1.0 auf die 2 Stunden | R5 §3.2 (Abruf 2026-11-27) | hoch |
| Umsatzanteil | 30 % bis 10 Mio. USD, 25 % bis 50 Mio., darüber 20 % (Stand der Änderung Dezember 2018; ob stufenweise oder ab Schwelle für alles, sagen Quellen unterschiedlich) | Q11 | mittel (nicht auf 2026 geprüft) |
| Umsatzsteuer | Steam-Preise in der EU enthalten die Umsatzsteuer; Valve führt sie in der EU ab | Q12 (Tax-FAQ, zweite Hand) | mittel |
| Demo | eigene App-ID, kostenlos für Spieler; ob eine Demo eine eigene Direct-Gebühr kostet: **nicht geprüft**, nach Wissensstand nein | – | offen (O5) |

**Genrepreise** (R6 §2, Steam-Abruf 2026-11-27): Autohandel 7,79–16,49 € (*Car For Sale Simulator* 16,49 €); bestbewertete Nachbarn höher – *Supermarket Simulator* 19,99 €, *TCG Card Shop Simulator* 20,49 €, *Car Mechanic Simulator 2021* 24,50 €, *PowerWash Simulator* 24,99 €.

---

## 7. Steam-Strategie

### 7.1 Zeitplan relativ zu den Meilensteinen

Termine stehen in `meilensteine.json` → `steam.termine`, Abstandsregeln in `steam.regeln`; der Prüfer rechnet sie im Kalender nach (Pflichtregel verletzt = Fehler, Empfehlung verletzt = Warnung).

| Termin | Bezug | Woche (20 h) | Regel |
|---|---|---|---|
| Steamworks-Konto, Steuer- und Bankangaben | M3 Ende − 8 | 80,8 | ≥ 2 Wochen vor Gebühr (Schätzung) |
| Steam-Direct-Gebühr (kostenpflichtig) | M3 Ende − 4 | 84,8 | ≥ 30 Tage vor Release (Pflicht) |
| Store-Seite öffentlich | M4 Beginn + 6 | 94,8 | ≥ 2 Wochen vor Release (Pflicht), ≥ 26 Wochen (Empfehlung) |
| Wunschlisten-Test | M4 Ende | 113,8 | ≥ 6 Wochen nach Seite |
| Next-Fest-Anmeldung | M5 Beginn | 113,8 | ≥ 6 Wochen vor Festival (Pflicht nach Februar-2027-Fristen) |
| Demo öffentlich | M5 Beginn + 6 | 119,8 | ≥ 2 Wochen vor Festival |
| Next Fest | M5 Ende − 4 | 129,8 | ≥ 4 Wochen vor Release |
| Release-Termin ankündigen | M6 Beginn + 2 | 135,8 | ≥ 4 Wochen vorher |
| **Release 1.0** | M6 Ende − 4 | 144,8 | – |
| erstes kostenloses Inhaltsupdate | M6 Ende + 8 | 156,8 | ≥ 4 Wochen nach Release |

**Wichtig bei schnellerer Arbeit:** Mit 40 Wochenstunden schrumpfen die Meilensteine, die festen Versätze nicht. Der Prüfer meldet dann drei Warnungen (geprüft am 2026-11-28): Store-Seite nur 20 statt 26 Wochen vor Release, Demo nicht vor dem Festival, Ankündigung nur 1,5 Wochen vorher. In dem Fall: Store-Seite schon am Ende von M3 öffentlich machen, Demo zu Beginn von M5. Das Next Fest liegt auf festen Daten (Februar, Juni, Oktober); man nimmt die nächste Ausgabe, die die Regeln erfüllt.

### 7.2 Store-Seite früh – aber nicht zu früh

**Vorschlag:** Seite öffentlich, sobald Kapselbild, fünf Screenshots und ein 30–60-Sekunden-Trailer in Zieloptik existieren (M4, nach `ap_optik_slice`). Früher (Graubox) würde Wunschlisten mit schwacher Klickrate kosten; später verschenkt Sammelzeit. Bei 20 Wochenstunden liegen damit rund **50 Kalenderwochen** zwischen Seite und Release.

Inhalt der Seite: Kurzbeschreibung, die V8 und V9 in einem Satz trägt („Jedes Auto hat eine nachprüfbare Geschichte – und am Abend siehst du, was wirklich übrig bleibt.“), Hinweis „Keine Mikrotransaktionen, keine Zufallskisten, große Updates kostenlos“ als nachprüfbare Tatsache (R5 §5.3), Sprachen Deutsch und Englisch vollständig, Steam-Deck-Ziel, KI-Angabe (§10.5).

### 7.3 Wunschlisten-Ziele

| Zeitpunkt | Ziel | Herkunft | Wenn verfehlt |
|---|---|---|---|
| 6 Wochen nach Seite (M4-Tor) | ≥ 1.500 | Schätzung (§3.5) | Seite/Trailer ändern, erneut 6 Wochen; zweites Verfehlen = Stopp-Vorschlag an den Inhaber |
| Zuwachs im Next Fest | ≥ 3.000 | Schätzung, unter den 7.000 der oberen 5 % (Q9b) | Release verschieben, weiter sammeln |
| vor Festlegung des Release-Termins | ≥ 10.000 | Schätzung; bei 0,10 × Umwandlung rund 1.000 Käufe in Woche 1 | Termin nicht festlegen |
| Release (Szenario mittel) | 25.000 | §9 | – |

### 7.4 Demo statt Early Access

**Vorschlag: kein Early Access** – das ist der Standard aus F16, hier nur begründet für die Produktion:

1. Der 1.0-Übergang ist im Genre die gefährlichste Stelle: −26 Prozentpunkte beim Vorbild im Release-Monat, zwei Jahre ohne Erholung (R6 §4.2).
2. In Early Access zählt die Spielzeit vor 1.0 auf das Zwei-Stunden-Fenster der Rückerstattung (R5 §3.2) – frühe Käufer verbrauchen es, bevor das Spiel fertig ist.
3. Fleißige Updates heben die Bewertung nicht automatisch: *Car Dealership Simulator 2*, 26 Ankündigungen in 14 Monaten, kein Monat über 80 % (R6 §7 Befund 8).
4. Valves eigene Regel – nicht ohne spielbares Spiel starten, keine Zukunftsversprechen (Q10) – würde ein Ein-Personen-Projekt auf einen festen Plan verpflichten, den es nicht garantieren kann.

**Gegenseite, ehrlich:** Early Access bringt früheres Geld. Wenn dem Inhaber nach M4 die Zeit oder die Motivation ausgeht, kann frühes Geld der Unterschied zwischen Weitermachen und Aufhören sein; *TCG Card Shop Simulator* zeigt, dass ein guter EA-Weg möglich ist (−7 Punkte, volle Erholung, R6 §4.3). **Bedingung, falls doch EA:** Spielstand-Migrationstest grün, Änderungsliste vorab veröffentlicht (F16), mindestens M5-Inhalt.

### 7.5 Preis

**19,99 € als Einmalkauf** (F15-Standard), kein DLC zum Start, keine Mikrotransaktionen. Begründung: Der Genre-Durchschnitt im Autohandel liegt niedriger, aber die bestbewerteten Nachbarn liegen bei 19,99–24,99 € (§6); Qualität trägt mehr als der Durchschnitt (R6 §2.4). Die Umwandlung ist bei Preisen über 10 USD niedriger (Q9: 0,10 statt 0,15) – das ist in den Szenarien eingerechnet. **Launch-Rabatt** 10–15 % in der ersten Woche (Vorschlag), Regionalpreise nach Steams Empfehlung. Der Preis wird zu M4 festgelegt, endgültig vor M5 (F15).

---

## 8. Marketing ohne Budget

**Grundsatz:** Kein bezahltes Werbebudget (`kp_werbung` = 0 €, jede Ausgabe bräuchte Zustimmung des Inhabers). Was Marketing kostet, ist **Zeit**: geplant sind rund 10 % der Arbeitszeit ab M4 (bei 20 Wochenstunden etwa 2 Stunden je Woche) und das Paket `ap_marketing_start` (1 PW). *Schätzung.*

| Kanal | Inhalt | Rhythmus | Kosten |
|---|---|---|---|
| Entwicklertagebuch auf der Steam-Seite (Ankündigungen) | ein Thema je Beitrag: „Warum 10 % Spanne realistisch ist“, „Wie ein zurückgedrehter Tacho im Spiel auffliegt“, „Was am Abend übrig bleibt“ | alle 2–4 Wochen ab Seitenstart | 0 € |
| Kurzvideos (15–45 s) | eine Szene, ein Aha: Mangel entdeckt, Einwand mit Beleg gekontert, Abendabschluss im Minus wegen Standzeit; aufgenommen mit OBS aus dem Bildmodus | wöchentlich ab M4 | 0 € (OBS frei) |
| Plattformen für Kurzvideos | YouTube Shorts, TikTok, Reddit (Simulations- und Tycoon-Gemeinschaften, Godot), Bluesky/Mastodon | Querverwendung desselben Clips | 0 € |
| Godot-Gemeinschaft | technische Beiträge (deterministischer Kern, Golden-Vektoren) – dort ist das Projekt selbst interessant | monatlich | 0 € |
| Streamer und Videomacher im Genre | persönliche Mail mit Schlüssel, nur wer das Genre spielt; Demo als Einstieg | ab Demo | 0 €; Vermittlungsdienste mit Bezahlstufen wären **kostenpflichtig** und sind nicht geplant |
| Presse | Pressekit (Text, Bilder, Fakten) auf eigener Seite oder als Steam-Ankündigung | zu Seite, Demo, Release | Domain 15 €/Jahr optional, **kostenpflichtig** |
| Discord oder Steam-Forum | ein Ort für Rückmeldungen; Steam-Forum reicht zum Start | ab Demo | 0 € |

**Was wir nicht tun:** künstliche Knappheit („nur heute“), gekaufte Wunschlisten oder Bewertungen, Gewinnspiele mit Wunschlisten-Pflicht, Versprechen über Funktionen, die nicht gebaut sind. Das folgt aus den Leitplanken und aus der Early-Access-Regel „keine Zukunftsversprechen“ (Q10).

**Messung:** je Beitrag Wunschlisten am Tag danach (Steamworks-Statistik), Klickrate der Store-Seite. Ein Kanal, der in acht Wochen keine messbare Wirkung zeigt, wird eingestellt.

---

## 9. Kosten und Einnahmen

Alle Posten stehen in `meilensteine.json` → `kostenposten` mit Betrag, Art und Herkunft; der Prüfer verlangt, dass jeder Betrag über 0 € als kostenpflichtig markiert ist.

### 9.1 Kosten bis zum Release

| Posten | € | Art | kostenpflichtig | Herkunft |
|---|---|---|---|---|
| Steam-Direct-Gebühr (100 USD, rückholbar ab 1.000 USD Umsatz) | 92 | Pflicht | ja | Q1; Kurs 0,92 €/USD Schätzung |
| Gewerbeanmeldung | 30 | Pflicht | ja | Schätzung, 15–60 € je Gemeinde |
| Wortmarke DPMA online, bis drei Klassen | 290 | empfohlen | ja | Wissensstand, vor Anmeldung prüfen |
| Anwaltliche Erstberatung (Name, Impressum, Datenschutz, Steam-Vertrag) | 500 | empfohlen | ja | Schätzung, 250–1.500 € |
| Steuerberatung erstes Jahr | 600 | empfohlen | ja | Schätzung, 300–1.500 € |
| Englisch-Lektorat | 800 | empfohlen | ja | Schätzung; volle Übersetzung 1.400–2.800 USD je Sprache bei 20.000 Wörtern (R4 §4.2) |
| Ton- und Musiklizenzen, falls CC0 nicht reicht | 150 | optional | ja | Schätzung; Asset-Liste in `daten/assets.json` (Kapitel 05) |
| Domain für Pressekit | 15 | optional | ja | Schätzung |
| Steam Deck zum Testen | 450 | optional | ja | Schätzung, Preis nicht geprüft; Alternative: Tester mit eigenem Gerät |
| Zwei weitere Sprachen nach Release | 4.000 | optional | ja | R4 §4.2, gerundet |
| Godot, GodotSteam, Blender, Krita, OBS, Python | 0 | Pflicht | nein | freie Lizenzen |
| KI-Abo des Inhabers | 0 angesetzt | vorhanden | **ja** | bereits vorhanden; wird es eigens gebucht, kommt Monatstarif × Projektmonate dazu |
| Bezahlte Werbung | 0 | nicht geplant | ja | bewusst kein Budget |

**Summe Pflicht:** 122 €. **Pflicht + empfohlen + kleine Optionen** (Szenario-Basis): 2.477 €. Mit Steam Deck 2.927 €, mit zwei weiteren Sprachen 6.927 €.

**Nicht eingerechnet:** eigene Hardware und Strom, Kranken- und Sozialversicherung bei Selbstständigkeit im Haupterwerb, Zeit. Der größte Kostenposten ist **die Arbeitszeit**: rund 3.000 Stunden (59,5 PW × 40 h × 1,25).

### 9.2 Was von einem Verkauf übrig bleibt

| Schritt | Faktor | € je Exemplar | Herkunft |
|---|---|---|---|
| Listenpreis Deutschland | – | 19,99 | F15-Standard |
| ohne Umsatzsteuer (19 % als Näherung für die EU) | ÷ 1,19 | 16,80 | Valve führt EU-Umsatzsteuer ab (Q12) |
| Regionalpreise, Launch-Rabatt, ein Saisonrabatt im ersten Jahr | × 0,70 | 11,76 | Schätzung |
| Rückerstattungen | × 0,92 | 10,82 | Schätzung 8 % |
| Steam-Anteil | × 0,70 | **7,57** | 30 % (Q11) |

### 9.3 Drei Szenarien für das erste Jahr

Einheiten = Wunschlisten zum Release × Umwandlung erste Woche × 3 (erstes Jahr gleich dreimal erste Woche, Schätzung).

| | vorsichtig | mittel | gut |
|---|---|---|---|
| Wunschlisten zum Release | 7.000 | 25.000 | 50.000 |
| Umwandlung erste Woche | 0,07 | 0,10 (Q9, Preis > 10 USD) | 0,15 (Q9, Gesamtmedian) |
| Verkaufte Exemplare Jahr 1 | 1.470 | 7.500 | 22.500 |
| Auszahlung von Steam | 11.131,84 € | 56.795,12 € | 170.385,35 € |
| Kosten | 2.477 € | 2.927 € | 6.927 € |
| **Gewinn vor Steuern** | **8.654,84 €** | **53.868,12 €** | **163.458,35 €** |
| Gewerbesteuer (Freibetrag 24.500 €, Messzahl 3,5 %, Hebesatz 400 % Schätzung) | 0 € | 4.102 € | 19.446 € |
| Einkommensteuer-Durchschnittssatz (Schätzung) | 20 % | 30 % | 40 % |
| Steuern gesamt (Gewerbesteuer bei Hebesatz 400 % voll angerechnet, § 35 EStG) | 1.730,97 € | 16.160,44 € | 65.383,34 € |
| **Nach Steuern** | **6.923,87 €** | **37.707,68 €** | **98.075,01 €** |
| je Arbeitsstunde (2.975 h) | **2,33 €** | **12,67 €** | **32,97 €** |

Nachgerechnet von `tools/validate_meilensteine.py` (Toleranz 2 Cent). **Ohne** Solidaritätszuschlag, Kirchensteuer und Sozialversicherung; die Einkommensteuer ist in Wahrheit progressiv und hängt vom übrigen Einkommen ab.

### 9.4 Ehrliche Einordnung

- **Das vorsichtige Szenario ist nicht das schlechteste.** Die Streuung der Wunschlisten-Umwandlung reicht laut Q9 bis auf ein Zehntel des Medians, und viele Spiele auf Steam erreichen keine 7.000 Wunschlisten. Ein Ergebnis unter 1.000 Exemplaren ist möglich. Darum die Stoppstelle in M4: Bis dahin sind rund 120 € Pflichtkosten ausgegeben, nicht 2.500 €.
- **Das mittlere Szenario** bezahlt die Arbeitszeit ungefähr wie eine Aushilfe; das „gute“ wie eine Fachkraft. Es ist ein Projekt, das man wegen des Spiels macht, mit der Chance auf mehr – keine sichere Einnahmequelle.
- **Was nach Jahr 1 kommt,** ist nicht eingerechnet: Rabattaktionen und Updates verkaufen weiter, typischerweise mit fallender Kurve. Bewusst nicht als Zahl angegeben, weil die Quellen dafür fehlen.
- **Spiegel zu V8:** So wie im Spiel die Handelsspanne nicht der Gewinn ist, ist der Listenpreis nicht die Einnahme. Von 19,99 € bleiben 7,57 € vor Kosten und Steuern – das gehört genauso offen auf den Tisch.

### 9.5 Steuerliche Punkte, die eine Fachperson klären muss (kein Steuerrat)

1. **Umsatzsteuer:** Leistung an Valve – Ort der Leistung und ob Umsatzsteuer anfällt, muss geklärt werden. Kleinunternehmerregelung (§ 19 UStG, seit 2025: Vorjahr ≤ 25.000 €, laufendes Jahr ≤ 100.000 €, Überschreiten beendet sie sofort; Q13) im Blick behalten.
2. **US-Quellensteuer:** Steams Steuerformular (W-8BEN) und das Doppelbesteuerungsabkommen Deutschland–USA; nach Wissensstand 0 % auf Lizenzzahlungen, **nicht geprüft**.
3. **Gewerbe:** Spieleverkauf mit Gewinnerzielungsabsicht ist in der Regel gewerblich; Freibetrag 24.500 € für natürliche Personen (§ 11 GewStG, Wissensstand, nicht in dieser Sitzung geprüft).
4. **Gewinnermittlung:** Einnahmenüberschussrechnung; Abschreibung von Hardware.

---

## 10. Rechtliche Punkte (kein Rechtsrat)

### 10.1 Erfundene Marken und Namensprüfung

V4 verlangt erfundene Marken. Die Prüfungen liegen in `01a-Namenspruefung.md` (Figuren, Orte) und `02a-Markenpruefung.md` (acht Automarken, 64 Modelle). Vor der Store-Seite zusätzlich: **Spielname** (F14) bei DPMA, EUIPO und in der Steam-Suche prüfen, dann als Wortmarke anmelden (kostenpflichtig, 290 €). Formen: keine echten Logos, Kühlergrills oder Karosserielinien (KONZEPT §13); die stilisierten Karosserien aus `karosserie.gd` sind dafür ein Vorteil.

### 10.2 Impressum

Wer geschäftsmäßig Telemedien anbietet (eigene Webseite, Pressekit), braucht ein Impressum nach § 5 DDG (Digitale-Dienste-Gesetz, Nachfolger des § 5 TMG seit Mai 2024; Wissensstand). Auf Steam zeigt der Store den Entwicklernamen; ob Valve für EU-Kunden zusätzlich Händlerangaben (Name, Anschrift) öffentlich anzeigt, wurde in dieser Sitzung **nicht geprüft** (offener Punkt O7). Folge für den Inhaber: Eine ladungsfähige Anschrift kann öffentlich werden. Gegenmittel, falls unerwünscht: Geschäftsadresse (Dienstleister, **kostenpflichtig**) – nicht eingeplant.

### 10.3 Datenschutz

- **Im Spiel:** keine Telemetrie, die den Rechner verlässt, ohne getrenntes Opt-in (F17-Standard; § 25 TDDDG verlangt Einwilligung, Opt-out genügt nicht, R5 §4.5). Lokale Messdatei, Absturzbericht lokal. Kein Fremd-SDK.
- **Steam:** Kauf- und Kontodaten verarbeitet Valve; das Spiel liest über GodotSteam nur Erfolge und Cloud-Spielstände.
- **Webseite, Discord:** brauchen eine Datenschutzerklärung; ohne eigene Webseite entfällt das weitgehend.

### 10.4 Lizenzen fremder Inhalte

Jedes fremde Asset steht mit Quelle und Lizenz in `daten/assets.json` (Kapitel 05). Godot (MIT) verlangt den Lizenzhinweis im Spiel (Abspann oder „Über“-Bildschirm); GodotSteam ebenfalls MIT. Schriften nur mit OFL oder gekaufter Lizenz.

### 10.5 KI-Kennzeichnung

Nach der Fassung vom Januar 2026 (Q7) ist im Inhaltsfragebogen anzugeben, was Spieler an KI-erzeugten Inhalten **sehen oder hören**. Für dieses Projekt heißt das (Vorschlag):

| Inhalt | KI beteiligt? | Angabe |
|---|---|---|
| Programmcode | ja (Claude) | nicht anzugeben (Werkzeug hinter den Kulissen) |
| Spieltexte, Dialoge, Quests, Übersetzung | ja, von Menschen gegengelesen | **angeben** als vorab erzeugt |
| Bilder, Ton, Musik | je nach `daten/assets.json` | angeben, wenn KI-erzeugt |
| Inhalte, die im laufenden Spiel erzeugt werden | **nein** – alle Texte kommen aus Datendateien, nichts wird zur Laufzeit generiert | „nein“; das vermeidet die Pflicht zu Schutzmaßnahmen für Live-Inhalte |

Formulierung für die Store-Seite (Vorschlag): „Texte und Teile der Inhalte wurden mit KI-Unterstützung erstellt und von Menschen geprüft. Das Spiel erzeugt während des Spielens keine KI-Inhalte.“ Leitplanke aus `CLAUDE.md`: keine frei generierten Inhalte ohne Designerregeln – das deckt sich.

### 10.6 Altersfreigabe

Über Steams Inhaltsfragebogen, kostenlos, auch für Deutschland (Q5, Q6). Erwartet ist eine niedrige Stufe: keine Gewalt, keine Glücksspieldarstellung, keine Käufe im Spiel. Zwei Punkte ehrlich beantworten: Betrug als Spielhandlung (F6) und Auktionen mit Spannungsdarstellung (R5 §5.3, offen, ob das als „Glücksspielthematik“ zählt). Die Stufe ergibt sich aus den Antworten, nicht aus unserem Wunsch.

### 10.7 Verbraucherrecht

Einmalkauf ohne Mikrotransaktionen, ohne Zufallskäufe, ohne Spielwährung mit Echtgeldbezug: Die CPC-Leitprinzipien zu virtuellen Währungen und der Vorschlag zum Digital Fairness Act vom 11.11.2026 treffen uns praktisch nicht (R5 §5.4). Die zehn verbotenen Oberflächenmuster dienen trotzdem als Prüfliste für die eigenen Menüs.

---

## 11. Nach dem Start

### 11.1 Die ersten 30 Tage

- Woche 1–2: Fehler beheben, täglich Rezensionen und Forum lesen, Spielstand-Migration bei jedem Patch testen (`ap_launchwoche`).
- Woche 3–4: erste Auswertung der Steam-Erfolgsquoten gegen die Haltekurve aus K6 §9; die größte Abweichung wird das erste Update.

### 11.2 Kostenlose Updates (Vorschlag, Reihenfolge nach Daten)

| Update | Inhalt | Herkunft |
|---|---|---|
| 1.1 | größte Verluststelle der Haltekurve beheben, Komfort aus Rückmeldungen | K6 §9 |
| 1.2 | Quartalsziele mit neuer Regel, Wochenherausforderung mit festem Seed (gleiche Lage für alle) | KONZEPT §6.8, K4, K8 |
| 1.3 | Oldtimer und Youngtimer als Spezialisierung (eigene Preislogik, keine sichere Geldanlage) | F9-Standard |
| später | weitere Sprachen, Mod-Laden für Daten, Steam Workshop | 04 §14 |

### 11.3 Kostenpflichtige Erweiterungen – nur mit echten neuen Inhalten

Nach F15-Standard: Fahrzeugpakete oder ein großer Standort **nur** gegen echte neue Inhalte und erst lange nach Release; nie ein Vorteil, der das Grundspiel schwerer macht (kein Pay-to-win), nie Zufallsinhalte, nie Zeitersparnis gegen Geld. Mehrspieler/Koop (F8) wird erst nach dem Wunschlisten-Test entschieden; der deterministische Kern hält die Tür offen.

---

## 12. Risiken und Gegenmaßnahmen

| Risiko | Wahrscheinlichkeit | Wirkung | Gegenmaßnahme | ID |
|---|---|---|---|---|
| Genre voller Klone | hoch | kaum Verkäufe | V8/V9 in den ersten 10 s des Trailers; Wunschlisten-Test als Stoppstelle | `ri_markt_voll` |
| Aufwand doppelt so hoch | hoch | Release ein Jahr später | 25 % Puffer, Umfang nach Haltekurve kürzen, nach M4 nur noch Fehlerbehebung | `ri_zeit` |
| KI-Code oder -Text mit versteckten Fehlern | mittel | Fehler erst bei Spielern | Tests mit jeder Änderung, Golden-Vektoren, menschliches Gegenlesen aller Spielertexte | `ri_ki_qualitaet` |
| Ausfall der einzigen Person | mittel | Stillstand | kleine Schritte mit `FERTIG`-Zeile, Kapitel als Karte, feste Wochenstunden statt Sprints | `ri_einzelperson` |
| Name kollidiert mit fremdem Recht | niedrig | Umbenennung nach Wunschlisten-Start | Prüfung vor der Seite, Wortmarke | `ri_recht_name` |
| Steam ändert Gebühr, Anteil, KI-Regeln | niedrig | Kosten/Kennzeichnung ändern sich | vor M4 und M6 erneut prüfen | `ri_steam_regeln` |
| Steuer falsch eingeschätzt | mittel | Nachzahlung | Steuerberatung vor der ersten Auszahlung | `ri_steuer` |
| Python ≠ GDScript | hoch | Golden-Vektoren rot | Cent-Ganzzahlen, SHA-256 | `ri_m1_rundung` |
| Logik in der Oberfläche | hoch | nicht testbar | Kernreinheitsprüfung | `ri_m2_ui_logik` |
| Zu wenige Wunschlisten | hoch | Release sinnlos | Entscheidungsstelle 2 | `ri_m4_wunschlisten` |
| Bewertungseinbruch zu 1.0 | mittel | dauerhaft weniger Sichtbarkeit | Demo statt EA, Migrationstest, Patchplan | `ri_m6_einbruch` |

Weitere je Meilenstein in `meilensteine.json`; technische Risiken in 04 §19.

---

## 13. Offene Punkte für den Projektinhaber

| Nr | Frage | Standard ohne Antwort | Wirkt auf |
|---|---|---|---|
| O1 | Wie viele Stunden je Woche stehen zur Verfügung? | 20 | ganzer Kalender (§2.3) |
| O2 | F16 Early Access oder Demo? | Demo (§7.4) | M5, Geldfluss |
| O3 | F15 Preis | 19,99 € | Szenarien |
| O4 | F14 Spielname | Arbeitstitel intern, drei Vorschläge zu M4 | Store-Seite, Marke |
| O5 | Kostet eine Demo-App eine eigene Gebühr? | nach Wissensstand nein; vor M5 auf Steamworks prüfen | Kosten |
| O6 | Steam Playtest für T5 nutzen? | ja, falls kostenlos; vor M4 prüfen | Testplan |
| O7 | Öffentliche Anschrift auf Steam akzeptabel? | ja; sonst Geschäftsadresse (kostenpflichtig) | Recht |
| O8 | Gewerbe, Kleinunternehmerregelung, Steuerform | Steuerberatung vor erster Auszahlung | §9.5 |
| O9 | Darf die Store-Seite schon in M3 live gehen, wenn schneller gearbeitet wird? | ja, sobald Zieloptik für Kapselbild und Trailer reicht | §7.1 |

---

## 14. Daten und Prüfung: was wirklich gelaufen ist

### 14.1 `daten/meilensteine.json`

Kopf (`kapitel` 06, `version`, `regelversion`, `stand`, `_hinweis`, `_status`), `planung`, `summe_aufwand_wochen`, `meilensteine` (7, mit 48 Arbeitspaketen und 39 Abnahmekriterien), `steam` (10 Termine, 10 Regeln), `kostenposten` (13), `einnahmen_annahmen` mit Herkunft je Annahme, `einnahmen_szenarien` (3), `risiken` (7 übergreifend, 13 je Meilenstein). Texte nur Deutsch (Arbeitsdokument, kein Spielinhalt; darum keine `_de`/`_en`-Paare). IDs mit Präfixen `m0_`–`m6_`, `ap_`, `ak_`, `ri_`, `st_`, `sr_`, `kp_`, `ez_` – vor dem Anlegen gegen Kanon, Vorschlagsdateien und alle Datendateien geprüft (`sz_` war schon in `sog.json` belegt, darum `ez_`). Keine Kanon-Ergänzung nötig; die Abnahmekriterien verweisen auf vorhandene Ereignisse (`neue_entscheidungsart_eingefuehrt`, `tag_abgeschlossen`, `mangel_verschwiegen` …), Statistiken (`rohertrag_mittel`, `umsatzrendite` …) und Erfolge aus `erfolge.json`.

### 14.2 Was `tools/validate_meilensteine.py` prüft

UTF-8 ohne BOM, LF, JSON, Kopf und Pflichtblöcke; ID-Konvention, Eindeutigkeit, keine Kollision mit Kanon und anderen Datendateien; jede Abhängigkeit existiert, keine Zyklen (Meilensteine und Arbeitspakete), kein Paket hängt an einem späteren Meilenstein; jedes Abnahmekriterium hat Text mit mindestens sechs Wörtern, ist kein reines Adjektiv, nennt ein weiches Wort nur mit Zahl, hat Messgröße, Vergleich, Zahl, Einheit und Messmethode; Kanon-Ereignisse, -Statistiken und Erfolge existieren; Aufwand je Meilenstein = Summe der Pakete (min, mittel, max), Gesamtsumme; Steam-Termine gegen den berechneten Kalender mit Pflicht- und Empfehlungsregeln; Kostenposten mit Herkunft und Kennzeichnung; Szenarien nachgerechnet; Risiken vollständig.

### 14.3 Ergebnisse (2026-11-28, wirklich ausgeführt)

- `python3 tools/validate_meilensteine.py` → `IN ORDNUNG: 0 Fehler, 0 Warnungen, 0 Hinweise.` mit Kalender und Szenarien wie in §2.3 und §9.3.
- `python3 tools/test_validate_meilensteine.py` → `Ran 58 tests … OK`.
- Gegenprobe mit 40 Wochenstunden → drei Warnungen (§7.1), wie beabsichtigt.
- `python3 tools/kanon_check.py` und `python3 tools/validate_daten.py`: Ergebnis im Abschlussbericht dieser Aufgabe; `meilensteine.json` steht noch nicht in der Landkarte von `validate_daten.py` und `04a-Datenformate.md` und erscheint dort als Hinweis (diese Dateien gehören nicht zu dieser Aufgabe; Nachtrag offen).

---

## 15. Quellen (gesucht am 2026-11-28)

| Nr | Inhalt | Fundstelle |
|---|---|---|
| Q1 | Steam-Direct-Gebühr 100 USD, rückholbar ab 1.000 USD | https://partner.steamgames.com/doc/gettingstarted/appfee |
| Q2 | 30 Tage Wartezeit, Coming soon mindestens zwei Wochen | https://partner.steamgames.com/steamdirect |
| Q3 | Prüfzeit der Store-Seite 1–5 Tage (Sekundärquellen) | https://xsolla.com/blog/self-publish-on-steam-the-ultimate-guide · https://ziva.sh/blogs/publish-game-steam |
| Q4 | Inhaltsfragebogen mit KI-Abschnitt, Altersfreigaben | https://partner.steamgames.com/doc/gettingstarted/contentsurvey |
| Q5 | Altersfreigabe Deutschland ab 15.11.2024, Steam-Fragebogen oder USK | https://partner.steamgames.com/doc/gettingstarted/contentsurvey/germany |
| Q6 | Fragebogen in Minuten, ohne USK-Kosten | https://heise.de/-9964057 |
| Q7 | KI-Offenlegung, Neufassung Januar 2026 | https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/ · https://gamingonlinux.com/2026/01/valve-tweak-steam-ai-disclosure-form-for-developers-to-clarify-its-for-content-consumed-by-players |
| Q8 | Next Fest Februar und Juni 2027 mit Fristen | https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/feb_2027 · https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027 |
| Q9 | Wunschlisten-Umwandlung 2024–2025 (0,15 / 0,10) | https://newsletter.gamediscover.co/p/the-state-of-steam-wishlist-conversions · https://gamedevreports.substack.com/p/gamediscoverco-the-state-of-steam |
| Q9b | Next Fest Februar 2026: obere 5 % rund 7.000 Wunschlisten | Suchergebnis zu GameDiscoverCo, Zusammenfassung über https://recognizingpatterns.substack.com/p/steam-next-fest-june-2026-communities |
| Q10 | Early-Access-Regeln | https://partner.steamgames.com/doc/store/earlyaccess |
| Q11 | Umsatzanteil 30/25/20 % (Dezember 2018) | https://www.pcgamer.com/valves-new-revenue-sharing-favours-big-budget-games-and-indie-devs-arent-happy |
| Q12 | Umsatzsteuer in der EU durch Valve (zweite Hand) | https://partner.steamgames.com/doc/finance/taxfaq |
| Q13 | Kleinunternehmerregelung ab 2025 | https://www.ihk-muenchen.de/ratgeber/steuern/umsatzsteuer/kleinunternehmerregelung/ |
| – | Projektquellen: KONZEPT §10/§12/§15, ENTSCHEIDUNGEN-OFFEN F1–F17, 03 §12, 04 §2/§12/§18/§19, K6 §9, R4 §4.2, R5 §3.2/§4.4/§5, R6 §2/§4/§7 | Repository |

**Belegstärke:** Q1, Q2, Q4, Q5, Q8, Q10 sind Valve-Seiten (über Suche gelesen, nicht direkt abgerufen, weil `partner.steamgames.com` in dieser Umgebung gesperrt ist). Q7 und Q11 sind Fachpresse über Valve-Änderungen; Q11 ist von 2018 und vor Release erneut zu prüfen. Q9/Q9b sind Branchenauswertungen mit großer Streuung. Gewerbesteuer-Freibetrag, Anrechnung nach § 35 EStG, DPMA-Gebühr, § 5 DDG und Quellensteuer nach DBA sind Wissensstand und **nicht** in dieser Sitzung geprüft.
