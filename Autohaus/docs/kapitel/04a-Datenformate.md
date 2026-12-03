# Kapitel 04a – Datenformate: die Landkarte der Daten

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`)*. Diese Datei beschreibt, was **ist**; sie ändert keine Datendatei. Gezählt wurde aus den Dateien selbst am 2026-11-28, nicht geschätzt. Andere Kapitel schreiben parallel weiter – Mengenangaben sind deshalb ein Stand, keine Zusage.

**Wozu.** Eine Person, die eine Zahl ändern will, soll in einer Minute wissen: in welcher Datei, wer sie sonst noch liest und mit welchem Befehl sie prüft, ob noch alles stimmt. Die Architektur dazu steht in `04-Architektur.md` §8.

---

## 1. Gemeinsame Regeln für alle Dateien

| Regel | Inhalt | Geprüft von |
|---|---|---|
| Kodierung | UTF-8 ohne BOM, Zeilenende LF | `validate_daten.py` (BOM, CRLF als Warnung; ungültiges UTF-8 als Fehler) |
| Aufbau | gültiges JSON, oberste Ebene ein Objekt | `validate_daten.py` |
| Kopf | `version`, `regelversion`, `stand`; dazu meist `kapitel`, `_hinweis`, `status` | `validate_daten.py` (fehlend = Hinweis, abweichende Regelversion = Warnung) |
| IDs | `^[a-z][a-z0-9_]{0,47}$`, keine Umlaute, einmalig je Liste, nie umbenannt (Kanon §13) | `validate_daten.py`, `kanon_lib.py` |
| Sprache | jedes `*_de` hat ein gefülltes `*_en` und umgekehrt; Sprachobjekte `{"de": …, "en": …}` | `validate_daten.py`: im Kanon und in Vorschlagsdateien Fehler, in Inhaltsdateien Warnung, mit `--streng` Fehler |
| Kommentare | Schlüssel mit `_` am Anfang (`_hinweis`, `_quelle`, `_kennung`) werden von keiner Logik gelesen | Konvention |
| Verweise | Felder wie `segment`, `marke`, `bauteil`, `ereignis`, `statistik`, `person`, `ort`, `region` zeigen auf Kanon-IDs | `validate_daten.py` (45 Verweisfelder) |
| Bedingungen | nur unter `trigger`, `bedingung`, `bedingungen` und nur nach `trigger_schema` | `kanon_lib.pruefe_trigger` über `validate_daten.py` |
| Zahlen | sind **Platzhalter** mit `_quelle`, solange nichts bestätigt ist; Geld im Kern später in Cent (04 §4.3) | Einzelvalidatoren je Kapitel |
| Godot | JSON-Zahlen kommen in Godot immer als `float` an; der Lader wandelt nach Schema (04 §2.3 G12) | ab M1 im Autoload `Daten` |

**Ein Befehl für alles:**

```
cd /home/user/MMO/Autohaus
python3 tools/validate_daten.py            # alle Dateien, Exit 0 oder 1
python3 tools/validate_daten.py --streng   # Release-Tor: Warnungen zaehlen als Fehler
python3 tools/validate_daten.py --landkarte
python3 tools/validate_daten.py --alle     # gleichartige Befunde nicht zusammenfassen
python3 tools/kanon_check.py               # Kanon samt Vorschlagsdateien
```

Ergebnis am 2026-11-28 (letzter Lauf): `IN ORDNUNG: 0 Fehler, 52 Warnungen, 7 Hinweise (19 Dateien geprueft, 5 geplante Dateien fehlen noch)`.

---

## 2. Überblick

| Datei | Kapitel | Größe | Hauptinhalt (gezählt) | Eigener Prüfer |
|---|---|---|---|---|
| `daten/kanon.json` | K0 | 218 KB | 238 Ereignisse, 196 Statistiken, 32 Schnittstellen, 33 Listen | `kanon_check.py` |
| `daten/kanon_vorschlaege/*.json` | je Kapitel | 6–22 KB | zusammen +94 Ereignisse, +118 Statistiken; `w14_fahrzeugvielfalt.json` +5 Segmente, +2 Marken hinter dem Schalter `fahrzeugvielfalt` (AP115) | `kanon_check.py` |
| `daten/preismodell.json` | K1 | 65 KB | 42 Abschnitte: Kurven, Kosten, Steuern, Markt | `preissim.py` (Tests `test_preissim.py`) |
| `daten/welt.json` | W1 | 145 KB | 4 Regionen, 16 Straßen, 32 Orte, 18 Figuren, 39 Beziehungen | `validate_welt.py` |
| `daten/fahrzeuge.json` | W2 | 414 KB | 80 Modelle (AP115: +16 in den fünf neuen Segmenten) | `validate_fahrzeuge.py` |
| `daten/fahrzeug_formen.json` | 05 §5.7 | 17 KB | 5 Epochen, 10 Markengesichter, 80 Baupläne | `validate_fahrzeug_formen.py` |
| `daten/zustand_optik.json` | 05 §6.5 | 4 KB | 3 Bauteile je 5 Stufen, 2 Alterskurven, 3 Aufbereitungen | `validate_zustand_optik.py` |
| `daten/ui_texte.json` | 03 / U1 | 62 KB | 291 Schlüssel, 21 Bildschirme, 26 Bereiche | `validate_ui_texte.py` |
| `daten/erfolge.json` | K3 | 230 KB | 96 Erfolge, 12 Gruppen, 9 Sammlungen, 14 Bestleistungen, 13 Serien | `validate_erfolge.py` |
| `daten/verhandlung.json` | K2 | 196 KB | 9 Gesprächsschritte, 35 Einwände, 38 Züge, 16 Kundentypen | `verhandlungssim.py` |
| `daten/inspektion.json` | K9 | 165 KB | 15 Prüfschritte, 42 Mangelarten, 6 Betrugsmuster, 12 Einkaufsquellen | `validate_inspektion.py` |
| `daten/betrieb.json` | K10 | 230 KB | 41 Reparaturarten, 15 Aufbereitungsschritte, 40 Ausbaustufen | `validate_betrieb.py` |
| `daten/quests.json` | K4 | 240 KB | Hauptquest in 6 Akten, 36 Nebenquests, 4 geerbte Fahrzeuge | `validate_quests.py` |
| `daten/drehbuch.json` | K4a/K4b | rund 280 KB | Szenentexte der Hauptgeschichte (40 Szenen) und der 36 Nebenquests, Deutsch und Englisch; erzeugt aus den Drehbuch-Kapiteln | `baue_drehbuch.py --pruefe`, `test_baue_drehbuch.py` |
| `daten/privatleben.json` | K5 | 79 KB | 4 Wohnstufen, 6 Beziehungen, 6 Hobbys, 10 Privatausgaben, 24 Erfolge | `validate_privatleben.py` |
| `daten/pacing.json` | K6 | 115 KB | 3 Tagesphasen, 66 Freischaltungen, 12 Haltekurven, 9 Leerlaufregeln, 4 Härtegrade | `validate_pacing.py` |
| `daten/fortschritt.json` | 06 | 2 KB | Nachweise je Händlerrang (Verkäufe, Ruf, Personal, Standorte), Freischaltungen; Eigenkapital und Ausbau aus K1 | `validate_daten.py` |
| `daten/rivalen.json` | 06 | 2 KB | Zwei Rivalen mit Segmenten, Einkaufsabschlag, Preisaktion; Ankaufangebote für Langsteher | `validate_daten.py` |
| `daten/betriebsfuehrung.json` | 06 | 4 KB | Zahlen aus AP29 bis AP34: Hofleitung und Überführung, Personal (Anzeige, Fristen, Lohnaufschlag, Provision, Stimmung, Bewerbernamen), Bank und Zusatzprodukte, Inserate und Werbung, Einkäufer und Paketkauf, Kundenwerkstatt | `validate_daten.py` |
| `daten/standortbau.json` | 06 | 3 KB | Bautypen für eigene Autohäuser (Kosten, Bauzeit, Plätze, Nachfrage), Nachfrage je Region, Ausbaustufen aller Standorte | `validate_daten.py` |
| `daten/sog.json` | K8 | 116 KB | 14 Antriebe, 26 Mechanismen mit Ethik, 30 Chronik-Typen, 12 Herausforderungen, 9 Szenarien | `validate_sog.py` |
| `daten/funktionen.json` | K7 | 142 KB | 188 Funktionen, 28 Widersprüche, 33 Entscheidungen, 28 Vorbild-Vergleiche | `validate_funktionen.py` |
| `daten/assets.json` | 05 | 30 KB | 53 Assets mit Herkunft, Lizenz, Aufwand, Kosten | `validate_assets.py` |
| `daten/meilensteine.json` | 06 | 61 KB | 7 Meilensteine, 13 Kostenposten, 3 Einnahmeszenarien, 7 Risiken | `validate_meilensteine.py` |
| `godot/daten/hof.json` | Graubox | 5 KB | 5 Reihen, 5 Stellplatztypen, 3 Gebäude, 2 Werkstattplätze | `daten.gd`, `validate_daten.py` (Spiegel) |
| `godot/daten/fahrzeuge_graubox.json` | Graubox | 22 KB | 15 Typen (AP115: +5), 10 Farben, 25 Fahrzeuge im Bestand | `daten.gd`, `validate_daten.py` (Spiegel) |

Geplant, noch nicht vorhanden (nur Hinweis, kein Fehler): `kunden.json` (K2/K6). Die Kundentypen stehen bis dahin in `verhandlung.json`.

---

## 3. Die Dateien einzeln

### 3.1 `daten/kanon.json` – Wörterbuch und Adressbuch (Pflichtdatei)

- **Zweck:** legt fest, welche Dinge es gibt und wie sie heißen; keine Balancezahlen (Ausnahme: Neupreis-Anker der Segmente mit Quelle). Siehe `00-Kanon.md`.
- **Pflichtfelder oben:** `version`, `regelversion`, `stand`, `leitplanken`, `welt`, alle Listen (`marken`, `segmente`, `antriebe`, `bauteile`, `zustandsstufen`, `pruefstufen`, … `ereignisse`, `statistiken`, `schnittstellen`), `trigger_schema`, `id_konventionen`, `lokalisierung`, `erweiterung`.
- **Pflichtfelder je Eintrag:** Listen: `id`, `name_de`, `name_en`. Ereignis: `id`, `bereich`, `beschreibung`, `parameter` (Name → Datentyp aus `datentypen`). Statistik: `id`, `beschreibung`, `bereich`, `einheit`, `art`, `aus_ereignissen`. Schnittstelle: `name`, `kapitel`, `parameter`, `rueckgabe`.
- **Schreibt:** nur Kapitel 0, von Hand. Andere Kapitel ergänzen über Vorschlagsdateien (3.2).
- **Liest:** alle Prüfer, `preissim.py`, später der Godot-Kern (Protokoll, Statistik-Rechner, Trigger-Auswerter, 04 §5).
- **Prüfung:** `kanon_check.py` (über `kanon_lib.pruefe_kanon`), dazu `validate_daten.py` (Sprachpaare als Fehler). Fehlt die Datei, ist das der einzige harte Fehler „Pflichtdatei“.

### 3.2 `daten/kanon_vorschlaege/<kennung>.json` – Ergänzungen der Kapitel

| Datei | Kapitel | ergänzt |
|---|---|---|
| `k1_preismodell.json` | K1 Preise | 12 Ereignisse, 9 Statistiken, 7 Schnittstellen, 1 Ort, 1 Einheit |
| `k2_verhandlung_kunden.json` | K2 Verhandlung | 26 Ereignisse, 36 Statistiken |
| `k3_erfolge.json` | K3 Erfolge | 6 Ereignisse, 6 Statistiken |
| `k9_einkauf_inspektion.json` | K9 Einkauf | 11 Ereignisse, 18 Statistiken, 3 Einkaufsquellen, 1 Einheit |
| `k10_werkstatt_betrieb.json` | K10 Betrieb | 21 Ereignisse, 31 Statistiken, 8 Schnittstellen, 2 Orte, 2 Einheiten, 1 Qualitätsstufe |
| `u1_bedienkonzept.json` | 03 Bedienkonzept | 10 Ereignisse, 8 Statistiken |
| `k4_kampagne_quests.json` | K4 Quests | 4 Ereignisse, 3 Statistiken |
| `k5_privatleben.json` | K5 Privatleben | 12 Ereignisse, 9 Statistiken, 2 Orte |
| `k6_spielschleifen.json` | K6 Spielschleifen | 5 Ereignisse, 4 Statistiken |
| `k8_sog.json` | K8 Sog | 5 Ereignisse, 3 Statistiken |
| `w1_weltbibel.json` | W1 Welt | 4 Ereignisse, 3 Statistiken, 2 Personen, 13 Orte |
| `w2_fahrzeugkatalog.json` | W2 Katalog | 4 Ereignisse, 7 Statistiken, 3 Albumachsen |
| `w14_fahrzeugvielfalt.json` | 02 Katalog (AP115) | 5 Segmente (Supersportwagen, Hypercar, Luxuslimousine, Pick-up, Großraum-Van), 2 Marken (Morvanti, Halvaren); jeder Eintrag mit `schalter`, Segmente mit `marken_zusatz` |

- **Pflichtfelder:** nur Listen aus `kanon_lib.ZUSAMMENFUEHRBARE_SCHLUESSEL` (u. a. `ereignisse`, `statistiken`, `personen`, `orte`, `schnittstellen`, `statistik_einheiten`, `einkaufsquellen`, `albumachsen`, `reparatur_qualitaetsstufen`); Kopf `version`, `regelversion`, `stand`, `kapitel`; alles andere mit `_` beginnen lassen. **Ein einziger fremder Schlüssel bricht `lade_kanon` für alle Kapitel.**
- **Schreibt:** jedes Kapitel seine eigene Datei, nie eine fremde.
- **Liest:** `kanon_lib.lade_kanon` mischt sie in den Kanon (Feld `_herkunft` je Eintrag).
- **Schalter (AP115):** Ein Segment oder eine Marke mit `"schalter": "<name>"` sieht der Regelkern nur, wenn dieser Schalter im Spielmodus an ist (`spiel_ref.kanon_sicht`, `KernBewertung.kanon_tabellen`); ohne ihn bleibt alles wie vorher, auch die Reihenfolge der Marken. `marken_zusatz` an einem Segment nennt bestehende Marken, die es mit dem Schalter zusätzlich bauen; ihr eigener Eintrag bleibt unverändert. Der Katalog und `validate_fahrzeuge.py` sehen alle Schalterstände.
- **Prüfung:** `kanon_check.py`; `validate_daten.py` prüft zusätzlich jede Datei einzeln auf erlaubte Schlüssel und nennt den Verursacher. Der Fall vom 2026-11-27 (`kennung` in `u1_bedienkonzept.json`) ist behoben: dort steht jetzt `_kennung`.

### 3.3 `daten/preismodell.json` – Preise, Kosten, Steuern (K1)

- **Zweck:** alle Kurven und Faktoren hinter den K1-Schnittstellen `marktwert`, `standkosten`, `differenzbesteuerung` … (Kanon §12).
- **Pflichtfelder:** Kopf; Abschnitte `zeit` (Marktzeit-Faktor 7, was in Markt- und was in Spielzeit läuft), `niveau`, `alterskurve`, `kilometer`, `zustand`, `saison`, `region`, `nachfrage`, `marktindex`, `standkosten`, `reparatur`, `aufbereitung`, `gewaehrleistung`, `steuern`, `fixkosten`, `finanzierung`, `exploitschutz`, `belohnungsdeckel`, `offene_kalibrierung`. Jeder Abschnitt trägt `_quelle`.
- **Schreibt:** K1. Das Kapiteldokument `K1-Preise-und-Verkaeufe.md` lag am 2026-11-28 noch nicht vor.
- **Liest:** `preissim.py`, `verhandlungssim.py`, `validate_betrieb.py`, `validate_inspektion.py`; später `godot/kern/wirtschaft/`. `godot/skripte/kalkulation.gd` verweist im Kommentar darauf, liest es aber noch nicht.
- **Prüfung:** `test_preissim.py`; `validate_daten.py` allgemein. Hinweis (kein Fehler): `saison.form = "kosinus"` ist eine Kurvenform, keine Bedingung.
- **AP115:** Abschnitt `fahrzeugvielfalt` (Segmentgewichte für alle 15 Segmente, Preisklassen-Stützpunkte über 120.000 EUR bis 3 Mio. EUR) wirkt nur mit dem Schalter `fahrzeugvielfalt` (`spiel_ref.modell_sicht`, `KernSpiel.modell_sicht`); die Tabellen je Segment (`reparatur.segment_teilefaktor`, `aufbereitung.segment_kostenfaktor`, `nachfrage.markttiefe_je_marktmonat`, `bodenwert.nutzwertfaktor`, `marke.preisfaktor`) haben Einträge für die neuen Segmente und Marken, die ohne Schalter nie nachgeschlagen werden.

### 3.4 `daten/welt.json` – Weltbibel (W1)

- **Zweck:** Grauthal, Regionen, Straßen, Orte, Figuren mit Sprechweise und Entwicklung, Beziehungen, Jahreskalender, Medien, Betriebe.
- **Pflichtfelder je Figur:** `id`, `name_de`, `name_en`, `rolle_de`, `rolle_en`, `bereich`, `region`, `ort`, `will_de`, `will_en`, `tritt_auf_in`. Je Ort: `id`, `name_de`, `name_en`, `region`, `art_de`, `art_en`.
- **Schreibt:** W1. **Liest:** Quests (K4), Privatleben (K5), Texte; Kern ab M3.
- **Prüfung:** `validate_welt.py`, `validate_daten.py`.

### 3.5 `daten/fahrzeuge.json` – Modellkatalog (W2)

- **Zweck:** 80 Modelle der zehn erfundenen Marken (64 seit W2, 16 seit AP115 in den Segmenten hinter dem Schalter `fahrzeugvielfalt`; Ziel V30 bis zu 300).
- **Pflichtfelder je Modell:** `id`, `marke`, `name`, `segment`, `karosserieformen`, `bauzeitraum`, `neupreis_eur_damals`, `antriebe`, `wertverlust_klasse`, `zuverlaessigkeit`, `typische_maengel`, `seltenheit`, `rollen`.
- **Schreibt:** W2. **Liest:** `validate_inspektion.py` (Mängel ↔ Modelle), K1 (Wertverlust), K9 (Angebote), später der Kern und die Fahrzeugdarstellung (Karosserieform → Modell, 04 §10).
- **Prüfung:** `validate_fahrzeuge.py`, `validate_daten.py`.

### 3.5a `daten/fahrzeug_formen.json` – Bauplan je Modell (AP113)

- **Zweck:** Aussehen jedes Katalogmodells nach Designerregeln: Epoche (nach Baujahr) < Markengesicht < Marke je Epoche < eigene Werte des Modells. Nur Optik, keine Spielregel.
- **Pflichtfelder:** `teile` (erlaubte Grills, Scheinwerfer, Rückleuchten, Spoiler, Stoßfänger, Felgen, Anbauten), `grenzen` (Faktoren je Maß und Form, Mindestüberhang, Kabinenhöhe), `bauform_je_karosserie`, `epochen` (aufsteigend nach `bis`), `marken`, `modelle` (je Katalog-id, optional `basis`, `masse`, Teile, `extras`, `_gestalt`).
- **Schreibt:** 05 (Vorschlag Claude). **Liest:** `godot/skripte/fahrzeug_formen.gd` (Verkehr, Parkplätze, Hof, Autostudio).
- **Prüfung:** `validate_fahrzeug_formen.py` (B1–B6, auch Baubarkeit und Unterscheidbarkeit).

### 3.5b `daten/zustand_optik.json` – Zustand am Modell sichtbar (AP114)

- **Zweck:** übersetzt den Zustand eines Fahrzeugs (Bauteilstufen 1–5 aus K9 für `lack`, `karosserie`, `reifen`; Alter; Standzeit; Aufbereitung) in Werte für den Lackshader. Nur Optik, keine Spielregel.
- **Pflichtfelder:** `lack` (glanz, schmutz, kratzer je Stufe), `karosserie` (rost, dellen), `reifen` (abgefahren, `platt` nur Stufe 5), `rost_nach_alter`, `bleiche_nach_alter` (Stützpunkte [Jahre, Wert]), `bleiche_je_lackstufe`, `standzeit_schmutz`, `aufbereitung` (Umfänge aus `betrieb.json`), `parkend` und `verkehr` (Stufengewichte, Altersspanne), `bezugsjahr`, `_quelle`.
- **Schreibt:** 05 (Vorschlag Claude). **Liest:** `godot/skripte/fahrzeug_zustand.gd` (eigener Bestand, Angebot, Probefahrt, Hof, Verkehr, Parkplätze, Autostudio).
- **Prüfung:** `validate_zustand_optik.py` (Z1–Z7: Stufen vollständig, Grenzen, höhere Stufe nie besser, Stufe 1 makellos, Kurven steigend, Aufbereitung bekannt, Verkehr ohne Stufe 5, ASCII).

### 3.6 `daten/ui_texte.json` – Sprachdatei der Oberfläche (03)

- **Zweck:** alle Oberflächentexte als Schlüssel `<bereich>.<id>.<feld>` mit `de` und `en`; Formate (Währung, Datum, Zahl), Mehrzahlformen, Eigennamen. Erschien am 2026-11-28 während dieser Arbeit und ersetzt `ui_texte_beispiel.json`, das Kapitel 03 noch am selben Tag entfernt hat (aus der Landkarte gestrichen).
- **Pflichtfelder:** `format`, `regelversion`, `stand`, `sprachen`, `bereiche`, `bildschirme`, `formate`, `schluessel`; je Schlüssel `de`, `en`, `bildschirm`.
- **Schreibt:** Kapitel 03. **Liest:** Godot über `tr()` (ab M2, 04 §2.3 G9).
- **Prüfung:** `validate_ui_texte.py` (prüft auch die Verwendung), `validate_daten.py` (Hinweis: Kopffeld `version` fehlt; die Datei nutzt `format`).

### 3.7 `daten/erfolge.json` – Erfolge, Sammlungen, Meisterschaft (K3)

- **Zweck:** 96 Erfolge in 12 Gruppen (= Steam-Sets), Sammlungen, Meisterschaftsstufen, Bestleistungen, Serien, Tages- und Wochenziele; Block `steam` mit Hauptset und Regeln für Fortschrittsmeldungen.
- **Pflichtfelder je Erfolg:** `id`, `gruppe`, `name_de`, `name_en`, `beschreibung_de`, `beschreibung_en`, `bedingung` (Trigger), `erwartete_quote_prozent`, `zeitpunkt`, `verborgen`.
- **Schreibt:** K3. **Liest:** Trigger-Auswerter im Kern, Erfolgsbuch, `SteamSpiegel` (04 §15).
- **Prüfung:** `validate_erfolge.py`, `validate_daten.py` (Trigger gegen Kanon). Offene Warnung: `meisterschaftsstufen[].bereich` = `diagnose`/`historie` sind keine Kanon-IDs.

### 3.8 `daten/verhandlung.json` – Verkaufsgespräch (K2)

- **Zweck:** Gesprächsschritte, Stimmungsstufen, Kundentypen (Verhandlungsseite), Einwände mit Antworten, Zuschläge und Abzüge, Verhandlungszüge, Zusatzgeschäfte, Reklamationen, Nachweise (V9).
- **Pflichtfelder:** je Einwand `id`, `gruppe`, `text_de`, `text_en`, `ausloeser`, `antwortoptionen`; je Zug `id`, `name_de`, `name_en`, `seite`, `voraussetzung`, `wirkung`.
- **Schreibt:** K2. **Liest:** `verhandlungssim.py`; Kern ab M3.
- **Prüfung:** `test_verhandlungssim.py`, `validate_daten.py`. Die Datei wurde während dieser Arbeit fortgeschrieben.

### 3.9 `daten/inspektion.json` – Einkauf und Prüfung (K9)

- **Zweck:** Hinweisarten, Prüfschritte mit Kosten und Dauer, Mangelarten mit Prüfstufe, Betrugsmuster (je mindestens zwei Hinweise, Kanon-Leitplanke), Einkaufsquellen, Anzeigenfloskeln, Auktion.
- **Pflichtfelder:** je Mangelart `id`, `bauteil`, `name_de`, `name_en`, `schwere`, `pruefbar_ab_stufe`; je Prüfschritt `id`, `name_de`, `name_en`, `kosten_eur`, `dauer_minuten`, `kanon_pruefstufe`, `deckt_auf`.
- **Schreibt:** K9. **Liest:** Kern (Angebote, Strom `angebote`), Werkstatt (K10).
- **Prüfung:** `validate_inspektion.py`, `validate_daten.py`.

### 3.10 `daten/betrieb.json` – Werkstatt und Betrieb (K10)

- **Zweck:** Arbeitsplätze, Teilequalitäten, Reparaturarten mit Qualitätsstufen, Aufbereitung, Mitarbeiter, Gebäude, Ausbaustufen, Standorte, laufende Kosten, Deckungsrechnung.
- **Pflichtfelder:** je Reparaturart `id`, `bauteil`, `mangel`, `name_de`, `reparatur_klasse`, `pruefbar_ab_stufe`, `qualitaetsstufen`; je Ausbaustufe `id`, `name_de`, `name_en`, `gruppe`, `kosten_eur`, `wirkung`.
- **Schreibt:** K10. **Liest:** Kern ab M3; `ausbaustufen[].hof_json_bezug` zeigt auf `godot/daten/hof.json`.
- **Prüfung:** `validate_betrieb.py`, `validate_daten.py`. **Offene Warnung:** alle 41 Reparaturarten haben `name_de`, aber kein `name_en`.

### 3.11 `godot/daten/hof.json` – Hof der Graubox

- **Zweck:** Grundstück 46 × 34 m, Belag, Stellplatztypen mit Maßen (Standard 2,50 × 5,00 m …), Fahrgasse, Reihen (Ursprung, Richtung, Anzahl), Gebäude, Werkstattplätze, Einrichtung, Kamera.
- **Pflichtfelder:** `grundstueck.breite`, `grundstueck.tiefe`, `stellplatz_typen.<typ>.breite/laenge/farbe_markierung`, je Reihe `id`, `typ`, `anzahl`, `ursprung`, `richtung`, `ausrichtung_grad`, je Werkstattplatz `id`, `position`, `breite`, `laenge`, `kamera.min_abstand/max_abstand`.
- **Schreibt:** von Hand (Graubox). **Liest:** `daten.gd`, `hof_bauer.gd`, `hof.gd`, `validate_betrieb.py`.
- **Prüfung:** `daten.gd` beim Start; `validate_daten.py` mit demselben Regelwerk in Python.

### 3.12 `godot/daten/fahrzeuge_graubox.json` – Fahrzeuge der Graubox

- **Zweck:** Fahrzeugtypen mit echten Maßen, aus denen `karosserie.gd` die Form baut; Lackfarben; Zustandsoptik; 25 Fahrzeuge im Beispielbestand; vorläufiges Rechenmodell `kaufmaennisch` (V8); Startwerte `betrieb`.
- **Pflichtfelder je Typ:** `laenge`, `breite`, `hoehe`, `radstand`, `spurweite`, `raddurchmesser`, `radbreite`, `hoehe_unterbau` (ohne sie bricht der Aufbau ab), dazu `bauform`, `bodenfreiheit`. Optional `karosserie` (AP115): die Kanon-Karosserieform, wenn `bauform` eine eigene Darstellung ist (Pick-up `pickup` zu `pritsche`, Großraum-Van `hochdach` zu `hochdachkombi`); Katalogmodelle mit dieser Karosserie übernehmen dann die Darstellung des Grundtyps, `validate_daten.py` gleicht `karosserie` mit dem Kanon ab. Je Bestandsfahrzeug `id`, `platz` (`reihe:nummer` oder `werkstatt:<id>`), `typ`, `farbe`, `zustand`, `preis_eur`, `einkauf_eur`, `standtage`. In `kaufmaennisch` die sieben Rechenwerte, die `kalkulation.gd` liest.
- **Schreibt:** von Hand. **Liest:** `daten.gd`, `fahrzeug_bauer.gd`, `hof_bauer.gd`, `kalkulation.gd`, `oberflaeche.gd`.
- **Prüfung:** `daten.gd`; `validate_daten.py` (Spiegel plus Kanon-Abgleich). **Offene Warnungen, gegen Kanon abzugleichen:** Zustandsskala umgekehrt (hier 5 = wie neu, im Kanon 1 = neuwertig); Typen `suv`, `sportwagen`, `cabrio` statt Kanon-Segmenten; Bauformen `fliessheck`, `kasten` statt `schraegheck`, `kastenwagen`. **Gegen K1 abzugleichen:** `kaufmaennisch` (Standkosten 8 € + 0,09 % des Einkaufs je Tag, Monat = 30 Tage) wird durch `preismodell.json` ersetzt.

---

## 4. Geplante und erzeugte Dateien (noch nicht vorhanden)

| Datei | Kapitel / Stufe | Zweck | Prüfung |
|---|---|---|---|
| `daten/kunden.json` | K2/K6 | Kundentypen mit Budget, Wissen, Geduld (bis dahin in `verhandlung.json`) | `validate_daten.py` |
| `daten/szenarien/start_dornegg.json` | M1, *Vorschlag* | Startbestand und Startkasse statt `bestand` in der Graubox | `validate_daten.py` |
| `godot/daten/kern/*.json` + `manifest.json` | M1, erzeugt | geprüfte Kopie aus `daten/` mit SHA-256 je Datei | `baue_godot_daten.py`, Autoload `Daten` |
| `godot/tests/golden/*.json` | M1, erzeugt | Golden-Vektoren aus Python | Python und Godot |
| `godot/tests/replays/*.json` | M1 | Seed plus Befehlsliste, erwartete Prüfsumme | Python und Godot |
| `user://spielstaende/<platz>/gen-NNNNNN.json.zst` | M2 | Spielstand (Kopf, Schnappschuss, Protokoll) | Autoload `Spielstand`, 04 §9 |
| `user://mods/<mod_id>/mod.json` | M5 | Daten-Mods, nur Ergänzungen | Mod-Lader, 04 §14 |

---

## 5. Wer schreibt, wer liest – auf einen Blick

```
                 kanon.json  <-- kanon_vorschlaege/* (K1 K2 K3 K9 K10 03 W1 W2)
                     |
   +-----------+-----+------+------------+-------------+------------+
   v           v            v            v             v            v
preismodell  welt.json  fahrzeuge.json  erfolge.json  verhandlung  inspektion  betrieb  ui_texte
  (K1)        (W1)        (W2)            (K3)         (K2)         (K9)       (K10)    (03)
   |                        |                            |
preissim.py            validate_inspektion        verhandlungssim.py
   |
   +----------> (M1) godot/daten/kern/  --> Autoload Daten --> godot/kern/  --> Darstellung

godot/daten/hof.json + fahrzeuge_graubox.json --> daten.gd --> hof_bauer / fahrzeug_bauer / kalkulation / oberflaeche
                                              \-> validate_daten.py (Spiegel + Kanon-Abgleich)
```

---

## 6. Wenn du eine Datei hinzufügst

1. Kopf schreiben (`version`, `regelversion`, `stand`, `kapitel`).
2. Eintrag in `LANDKARTE` (oder `GODOT_LANDKARTE`) in `tools/validate_daten.py` und hier in Abschnitt 2 und 3. Bis dahin meldet die Prüfung die Datei als „steht nicht in der Landkarte“ (Hinweis) und prüft sie trotzdem vollständig.
3. Neue IDs, die andere Kapitel brauchen, in eine eigene Vorschlagsdatei unter `daten/kanon_vorschlaege/`.
4. `python3 tools/validate_daten.py` und `python3 tools/kanon_check.py` laufen lassen, bis beide Exit 0 melden.
