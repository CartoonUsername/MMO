# Kapitel 04 – Technische Architektur

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Engine:** Godot 4.5.1 (im Projekt gebaut und geprüft), Ziel 4.7.x
**Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`)*. Bestätigt vom Projektinhaber sind nur V1 bis V9 in `docs/INHABER-VORGABEN.md`; für dieses Kapitel tragen **V2** (Platzhalter-Optik, spielbarer Kern zuerst), **V3** (Godot 4), **V6** (Sog ohne Glücksspiel), **V8** (Rohertrag und Betriebsergebnis getrennt sichtbar) und **V9** (Verhandeln als nachvollziehbares Gespräch). Alle Zahlen hier sind **Platzhalter** mit Herkunft oder als *Schätzung* markiert. Wo eine Messung vorliegt, steht „gemessen am 2026-11-28“ dabei.

**Wofür dieses Kapitel da ist.** Es ist eine Bauanleitung für **eine Person mit KI-Unterstützung**. Jede Regel hier soll eine Klasse von Fehlern unmöglich machen, die ein Einzelentwickler sonst erst nach Wochen findet: Spielstände, die nach einem Update nicht mehr laden; Erfolge, die durch einen Fehler verloren gehen; eine Wirtschaft, die beim Neuladen anders würfelt; Ruckeln, das niemand gemessen hat. Die Vorbilder scheitern belegt genau daran – 36 % aller Mitteilungen zu *Car For Sale Simulator* betreffen Abstürze, 20 % die Leistung (R6 §7 Befund 1).

**Benutzte Kanon-Teile:** Ereignisse und Statistiken (alle Bereiche, besonders `meta` und `zeit`), `trigger_schema`, `welt.spieltag`, `welt.marktzeit`, `welt.kalender`, `id_konventionen`, `lokalisierung`, `leitplanken`, die Schnittstellen aus §12 des Kanons. **Ergänzt:** nichts. Die Architektur braucht keine neuen Ereignisse – die zwölf Meta-Ereignisse (`spiel_begonnen`, `spiel_geladen`, `spielstand_gespeichert`, `spielstand_migriert`, `replay_geprueft`, `fehlerbericht_erzeugt` …) und `erfolg_nachgetragen` decken Speichern, Migration, Replay und Fehlerbericht bereits ab. Steam erzeugt bewusst **keine** Spielereignisse (Abschnitt 15).

**Zugehörige Dateien:** `docs/kapitel/04a-Datenformate.md` (Landkarte aller Datendateien), `tools/validate_daten.py` und `tools/test_validate_daten.py` (gemeinsame Datenprüfung).

---

## 1. Kurzfassung in zwölf Sätzen

1. Das Spiel besteht aus drei Schichten: **Regelkern** (rechnet, kennt keine Grafik), **Dienste** (Speichern, Laden, Steam, Einstellungen) und **Darstellung** (Szenen, Oberfläche). Abhängigkeiten zeigen nur nach unten.
2. Der Regelkern ist reines GDScript aus `RefCounted`-Klassen ohne Szenenbaum und ohne Autoload-Zugriff. Er läuft headless, in Tests und im Lasttest.
3. Für jede Regel gibt es eine **Python-Referenz** in `tools/` (wie heute `preissim.py` und `verhandlungssim.py`). Python erzeugt Golden-Vektoren, Godot muss sie Cent für Cent treffen.
4. Der Spielzustand ist ein **Ereignisprotokoll plus Schnappschuss**. Alles andere – Statistiken, Erfolge, Ruf, Bilanzen – ist abgeleitet und kann jederzeit aus dem Protokoll neu berechnet werden.
5. Erfolge, Quests und Privatleben-Meilensteine prüfen **nur** Ereignisse und Statistiken über das `trigger_schema`. Sonderabfragen im Code sind verboten.
6. Die Zeit läuft in **ganzen Schritten** (Markttag, Phase), nie in Bildschirmbildern. Pause heißt „keine Schritte“, Zeitraffer heißt „mehr Schritte je Sekunde“.
7. Zufall entsteht nur aus `hash(seed, strom, objekt, tag, zaehler)`. Es gibt keinen fortlaufenden Zufallsgenerator, den das Neuladen verschieben könnte.
8. Geld ist eine Ganzzahl in **Cent**. Gleitkomma nur in Kurven, gerundet an festgelegten Stellen.
9. Speicherstände sind versioniert, werden atomar geschrieben, behalten mehrere Generationen, tragen eine SHA-256-Prüfsumme und werden vor jeder Migration gesichert.
10. Die JSON-Dateien in `Autohaus/daten/` sind die Wahrheit. Godot bekommt eine erzeugte, geprüfte Kopie. Fehlt ein Pflichtwert, gibt es eine klare Fehlermeldung statt eines eingebauten Ersatzwerts.
11. Steam **spiegelt** nur: Der Regelkern entscheidet, ob ein Erfolg erreicht ist. Beim Laden werden fehlende Steam-Erfolge nachgetragen.
12. Das vorhandene Grundgerüst trägt als Darstellung weiter. Bevor es wächst, müssen aber Rechenlogik und Daten aus ihm heraus (Abschnitt 2.4).

---

## 2. Bewertung des vorhandenen Grundgerüsts

Angesehen wurden alle Dateien in `godot/`. Godot 4.5.1 liegt in dieser Umgebung unter `/opt/godot/` und wurde für die Messungen unten wirklich gestartet (virtueller Bildschirm, Software-Renderer llvmpipe).

### 2.1 Was gemessen wurde

| Prüfung | Ergebnis am 2026-11-28 | Bedeutung |
|---|---|---|
| Bildmodus `--screenshots` | 7 Bilder, Zeile `FERTIG Datenfehler=0 Fahrzeuge=22 Bestandswert=223350 Fixkosten/Monat=2160 noetige_Verkaeufe=4.4 ueber90Tage=2` (seit 2026-11-29: `kalkulation.gd` ist reine Anzeige und nimmt die Fixkosten des Hinterhofs je Marktmonat aus K1; vorher 12600 und 18.8 aus der alten Pauschale) | läuft, Daten fehlerfrei nach `daten.gd` |
| Hofszene nach 120 Bildern, Übersichtsblick | **2.428 Draw Calls**, 3.296 gezeichnete Objekte, 117.404 Primitive, 1.278 Knoten, **863 MeshInstance3D**, **459 verschiedene Materialien** | siehe 2.3 und Abschnitt 10 |
| Python-Spiegel der Prüfung aus `daten.gd` (`validate_daten.py`) | 0 Fehler, 8 Abgleichwarnungen | Godot und Python sind sich einig; die Warnungen kennt `daten.gd` nicht |

Die Bildrate aus dieser Umgebung (3 fps) ist **nicht** aussagekräftig, weil ohne Grafikkarte in Software gerendert wird. Aussagekräftig sind Draw Calls, Objekte, Knoten und Materialien – sie hängen nicht vom Rechner ab. Das Messskript lag außerhalb des Projekts (Scratchpad, `godot -s messung.gd`); Abschnitt 11 macht daraus einen festen Messmodus.

### 2.2 Was trägt

| Baustein | Warum er trägt | Weiterverwendung |
|---|---|---|
| `project.godot` mit Autoload `Daten` | Ein Einstiegspunkt für Daten, Ladefehler werden gesammelt und angezeigt statt verschluckt | Autoload bleibt, wird zum **Datenlader** mit Schema (Abschnitt 8) |
| Szene aus JSON gebaut (`hof_bauer.gd`, `fahrzeug_bauer.gd`) | Zahlen ändern, Ergebnis sofort sehen – genau der Zweck von V2 | bleibt bis M3 als Werkzeug, ab M4 Ersatz durch gebackene Modelle (Abschnitt 10) |
| Echte Maße in Metern, Prüfung „passt auf den Stellplatz“ | Fehler, die sonst erst im Bild auffallen, werden zu Datenfehlern | Regel wandert in den Kern (`hof.platz_passt`) und in den Python-Validator (schon geschehen) |
| Bildmodus mit `FERTIG`-Zeile | Headless prüfbar, maschinenlesbar, ohne Editor | wird zum **Regressionstest** (Abschnitt 12.6) |
| Oberfläche zeigt V8: Rohertrag je Fahrzeug **und** „bleibt übrig“ | Das Kernversprechen ist schon sichtbar (Bild `ui-3-fahrzeug-gewaehlt.png`: Rohertrag 11,4 %, bleibt übrig 4,2 %) | Aufbau bleibt; Zahlen kommen künftig aus dem Kern |
| Web-Export ohne Threads (`variant/thread_support=false`) | Seit Godot 4.3 der empfohlene Standard; kein SharedArrayBuffer, keine Sonderheader nötig [Q5] | bleibt für Vorschau-Builds |

### 2.3 Was nicht stimmt (Befunde)

| Nr | Befund | Wo | Folge | Gegenmaßnahme |
|---|---|---|---|---|
| G1 | **Zustandsskala umgekehrt.** Graubox: 1 = „mangelhaft“, 5 = „wie neu“. Kanon: Stufe 1 = `neuwertig`, 5 = `nicht_fahrbereit`. | `fahrzeuge_graubox.json` `zustand_optik`, `bestand[].zustand`, `hof.gd::_zustandsfarben` | Jede spätere Kopplung an K1 liefert den falschen Preis | beim Umbau in M1 drehen; Validator warnt bis dahin |
| G2 | **Drei Typ-IDs sind keine Kanon-Segmente** (`suv`, `sportwagen`, `cabrio` statt `suv_gelaendewagen`, `sportwagen_coupe`, `cabrio_roadster`), obwohl die Datei das behauptet | `fahrzeuge_graubox.json` `typen` | Verweise brechen beim Zusammenführen | umbenennen; Validator warnt mit Vorschlag |
| G3 | **Bauformen weichen ab** (`fliessheck`, `kasten` statt `schraegheck`, `kastenwagen`) | `typen[].bauform`, `karosserie.gd` | dito | dito |
| G4 | **Rechenlogik in der Darstellungsschicht.** `kalkulation.gd` liest den Autoload `Daten` direkt und rechnet mit `float` | `kalkulation.gd` | nicht ohne Szene testbar, nicht Cent-genau, nicht gegen Python prüfbar | Rechnung wandert in den Kern (`kern/wirtschaft/`), `kalkulation.gd` wird reine Anzeige |
| G5 | **Stille Ersatzwerte.** `k.get("differenzbesteuerung_anteil", 0.1596)` und acht weitere – fehlt ein Wert, rechnet das Spiel unbemerkt weiter. Das widerspricht dem eigenen Grundsatz in `daten.gd` („keine stillen Annahmen“) | `kalkulation.gd` | falsche Zahlen ohne Fehlermeldung | Pflichtwerte über Schema, kein `get(…, ersatz)` im Kern |
| G6 | **Monat = 30 Tage** (`fix_monat / 30.0`); der Kanon hat 28-Tage-Monate und Marktzeit-Faktor 7 | `kalkulation.gd::betrieb` | Fixkosten je Tag 7 % zu niedrig | Kalender aus `welt.kalender`, Kosten in Marktzeit (K1 `zeit.in_marktzeit`) |
| G7 | **Unklar, ob „Standtage“ Spiel- oder Markttage sind.** Die Karte zeigt „35 Tage × 23 EUR“ ohne Uhr | `fahrzeuge_graubox.json`, `oberflaeche.gd` | widerspricht Kanon §6 „nichts versteckt umrechnen“ | Anzeige immer „Tag 6 · 42 Markttage“ |
| G8 | **Zwei Datenorte.** `daten.gd` lädt nur `godot/daten/`, nie `Autohaus/daten/` | `daten.gd` | zwei Wahrheiten | erzeugte Kopie mit Prüfsumme (Abschnitt 8) |
| G9 | **Texte fest im Code**, nur deutsch (`"BESTAND"`, `"Kasse"` …), kein `tr()` | `oberflaeche.gd` | Mischsprache – genau der Fehler der Vorbilder (KONZEPT §2) | Schlüssel nach Kanon §13, Prüfung auf fehlende Schlüssel |
| G10 | **Ein Material je Bauteil je Fahrzeug**, rund 26 MeshInstance3D je Auto | `fahrzeug_bauer.gd::_material` | 2.428 Draw Calls bei 22 Autos (gemessen) | Materialien teilen, Fahrzeug zu einem Mesh backen (Abschnitt 10) |
| G11 | **README veraltet:** nennt „fünf Bilder“ und eine andere `FERTIG`-Zeile; der Code macht sieben | `godot/README.md` | kleine Vertrauenslücke | beim nächsten Umbau angleichen (nicht in diesem Kapitel geändert) |
| G12 | **JSON-Zahlen sind in Godot immer `float`** (seit 4.4 auch in Arrays) [Q11] | `daten.gd` | `int`-Vergleiche und Cent-Rechnung kippen | Lader wandelt nach Schema in `int` |

### 2.4 Bevor es wächst: die vier Pflichtumbauten

1. **Kern herauslösen** (G4, G5, G6): `kalkulation.gd` wird zu `kern/wirtschaft/bewertung.gd` ohne Autoload-Zugriff; die Daten kommen als Parameter.
2. **Daten an den Kanon binden** (G1, G2, G3, G8): Graubox-Typen nach Kanon-Segmenten, Zustand nach Kanon-Stufen, Ladepfad aus `Autohaus/daten/`.
3. **Texte über Schlüssel** (G9): vor dem ersten neuen Bildschirm, weil Nachrüsten teurer ist als gleich richtig bauen.
4. **Fahrzeug backen** (G10): ein Mesh, wenige gemeinsame Materialien. Erst dann mehr als 25 Autos auf den Hof.

Alles andere am Grundgerüst darf so bleiben, wie es ist.

---

## 3. Schichten: Regelkern und Darstellung trennen

### 3.1 Das Bild

```
+---------------------------------------------------------------+
|  DARSTELLUNG  (Node, Control, Node3D, Signale, Eingaben)        |
|  szenen/  ui/  darstellung/   – liest Kern, schickt Befehle     |
+------------------------------^--------------------------------+
                               | Befehle rein, Ereignisse raus
+------------------------------+--------------------------------+
|  DIENSTE  (Autoloads, duerfen Dateien und Steam anfassen)       |
|  Daten (Lader)  Spielstand  SteamSpiegel  Einstellungen  Log    |
+------------------------------^--------------------------------+
                               | reine Daten (Dictionary, Arrays)
+------------------------------+--------------------------------+
|  REGELKERN  (RefCounted, kein Szenenbaum, kein Autoload)        |
|  kern/zeit  kern/zufall  kern/ereignisse  kern/wirtschaft ...   |
+---------------------------------------------------------------+
```

**Die eine Regel:** Nichts in `kern/` darf `Node`, `get_tree()`, `Input`, `OS`, `FileAccess`, `Time`, `randi()`/`randf()` oder einen Autoload-Namen benutzen. Ein Prüfskript (`tools/pruefe_kernreinheit.py`, Stufe M1) durchsucht `godot/kern/**/*.gd` nach diesen Wörtern und bricht mit Exit 1 ab. *Vorschlag (Claude).*

### 3.2 Wie die Schichten reden

- **Befehle nach unten:** Die Darstellung ruft `Spiel.befehl({"art": "fahrzeug_kaufen", "angebot": "…", "preis_cent": 1530000})`. Der Kern prüft, rechnet, schreibt Ereignisse ins Protokoll und gibt `{"ok": true, "ereignisse": […]}` oder `{"ok": false, "grund": "liquiditaet"}` zurück. Kein Befehl ändert etwas außerhalb des Kerns.
- **Ereignisse nach oben:** Der Dienst `Spiel` (Autoload) reicht neue Ereignisse als Godot-Signal `ereignis_eingetreten(ereignis: Dictionary)` an die Darstellung weiter. **Signale gibt es nur oberhalb des Kerns.** Im Kern ist die Reihenfolge eine Liste, kein Signalnetz – Signale haben keine zugesicherte Reihenfolge über mehrere Empfänger hinweg, und genau die braucht ein deterministischer Kern.
- **Lesen:** Die Darstellung darf den Kernzustand lesen (`Spiel.zustand.bestand`), aber nicht verändern. In GDScript ist das nicht erzwingbar; der Kern gibt deshalb nur Kopien (`duplicate(true)`) oder schreibgeschützte Sichten heraus. *Kosten:* bei 200 Fahrzeugen unkritisch (Schätzung).

### 3.3 GDScript oder C#?

| Merkmal | GDScript | C# (.NET) |
|---|---|---|
| Web-Export | ja | **nein** in stabilen Versionen; Prototyp vorgestellt, kein Termin [Q4] |
| Einrichtung für eine Person | im Editor enthalten | eigenes .NET-SDK, eigener Godot-Build |
| Geschwindigkeit | langsamer bei schwerer Rechnung | schneller |
| Ganzzahl 64 Bit, Gleitkomma IEEE double | ja | ja |
| KI-Hilfe | gut, aber Godot-3-Altlasten in Beispielen | sehr gut |

**Vorschlag: GDScript.** Begründung: Das Grundgerüst ist GDScript, der Web-Export dient als schnelle Vorschau für den Inhaber, und die Rechenlast ist klein – ein Spieltag mit 200 Fahrzeugen sind einige tausend Rechenschritte, keine Physik. Gegenseite: Wenn der Lasttest (Abschnitt 12.5) zeigt, dass ein Tagesabschluss länger als 50 ms dauert, wird **nur** der betroffene Kernteil als GDExtension oder C# nachgebaut – die Golden-Vektoren sichern dann die Gleichheit. *Typisierung ist Pflicht:* jede Variable und jeder Rückgabewert mit Typ, Warnung „untyped declaration“ als Fehler im Projekt.

### 3.4 Warum zusätzlich Python?

Python ist hier **Referenz, nicht Laufzeit**. Die Wirtschaft (K1) und die Verhandlung (K2) existieren schon als Python-Simulationen mit Tests. Python ist schnell zu schreiben, schnell zu prüfen und läuft ohne Godot in jeder Umgebung. Der Weg einer Regel ist daher immer:

```
Kapitel (Text) -> daten/*.json -> tools/<sim>.py + test_*.py -> golden/*.json -> godot/kern/*.gd + Spiegeltest
```

Weicht Godot von Python ab, ist **einer von beiden falsch** – nie „ungefähr gleich“. Bei Geld gilt Gleichheit auf den Cent, bei Kurvenwerten auf festgelegte Nachkommastellen (Abschnitt 6.4).

---

## 4. Zustandsmodell: was ist Zustand, was ist abgeleitet

### 4.1 Grundsatz

Der Kanon sagt: „Das Spiel merkt sich nicht Zustände, sondern was passiert ist.“ Technisch heißt das: **Ereignisprotokoll ist die Wahrheit**, der Schnappschuss ist ein Zwischenspeicher, und alles, was sich aus beiden berechnen lässt, wird **nie** gespeichert, sondern beim Laden neu berechnet. Damit kann ein Rechenfehler in einer Statistik mit einem Update geheilt werden, ohne den Spielstand anzufassen.

### 4.2 Die Tabelle

| Gehört zu | Beispiele | Gespeichert? | Warum |
|---|---|---|---|
| **Kopf** | Seed, Regelversion, Spielversion, Schemaversion, Härtegrad, Einstellungen mit Regelwirkung (Marktzeit-Faktor, Spieltaglänge) | ja | ohne ihn ist nichts reproduzierbar |
| **Ereignisprotokoll** | jedes Kanon-Ereignis mit Tag, Phase, laufender Nummer, Parametern | ja | Wahrheit, Grundlage für Erfolge und Replay |
| **Schnappschuss** | Kasse in Cent, Bestand mit Fahrzeugzustand je Baugruppe, Fahrzeughistorien, offene Angebote, Kredite, Mitarbeiter, Beziehungsstufen, Uhrzeit (Tag, Phase, Markttag), Zähler der Zufallsströme | ja | Laden ohne alles neu abzuspielen |
| **Abgeleitet** | alle 196 Statistiken (mit Vorschlägen 314), Erfolgsstand, Ruf, Marktwerte, Preislabels, Bilanzen, Zielstapel, Standzeit-Ampel | **nein** | entsteht aus Protokoll und Daten |
| **Darstellung** | Kamera, gewählte Liste, Sortierung, offene Fenster | getrennt in `einstellungen.cfg` | kein Spielzustand; darf verloren gehen |

### 4.3 Regeln für Werte

- **Geld:** `int` in Cent. 18.000 € sind `1800000`. Differenzbesteuerung 19/119 der Marge wird als `marge_cent * 19 / 119` mit Rundung „kaufmännisch auf ganze Cent“ gerechnet, an genau einer Stelle (`kern/wirtschaft/steuer.gd`). *Herkunft:* R2 §25a; die Rundungsregel ist Festlegung dieses Kapitels.
- **Zeit:** `int` Spieltag ab 1, `int` Markttag ab 1, Phase als ID (`morgen`, `tag`, `abend`). Nie `Time.get_unix_time_from_system()` im Kern.
- **IDs:** Texte nach Kanon §13. Neue Laufzeit-IDs (Fahrzeug, Kunde, Angebot) sind `<art>_<zaehler>` aus einem Zähler im Schnappschuss, z. B. `fz_000123`. Nie Zufall, nie Zeitstempel.
- **Reihenfolge:** Dictionaries werden im Kern nie über ihre Schlüssel iteriert, wenn die Reihenfolge das Ergebnis beeinflusst; stattdessen sortierte ID-Listen. GDScript-Dictionaries behalten zwar die Einfügereihenfolge, aber Einfügen nach dem Laden kann anders verlaufen als im laufenden Spiel.

### 4.4 Größe des Protokolls (Schätzung)

Rund 150 Ereignisse je Spieltag × 336 Tage = rund 50.000 Ereignisse je Spieljahr; bei 150 Byte im JSON rund 7,5 MB unkomprimiert, mit Godots `FileAccess.open_compressed` (Zstandard) erfahrungsgemäß ein Zehntel. *Schätzung, im Lasttest messen.* Wird es zu groß, kommt ein Monatsabschluss hinzu: Ereignisse älter als zwölf Spielmonate werden zu Statistik-Ständen verdichtet – **aber nur**, wenn alle Trigger, die sie brauchen, schon ausgewertet sind. Bis zum Beweis durch Messung: kein Verdichten.

---

## 5. Ereignisbus und die Rolle der Kanon-Ereignisse

### 5.1 Was ein Ereignis ist

```json
{"nr": 18233, "tag": 47, "phase": "tag", "markttag": 323,
 "id": "fahrzeug_verkauft",
 "p": {"fahrzeug": "fz_000123", "segment": "kompaktklasse", "preis_eur": 18000, "rohertrag_eur": 2700}}
```

`nr` ist fortlaufend und lückenlos. `id` muss im Kanon stehen, `p` muss genau die dort deklarierten Parameter mit dem deklarierten Datentyp tragen. Der Kern prüft das beim Schreiben (Debug-Build) – ein unbekanntes Ereignis ist ein Absturz im Test, kein stilles Weiterlaufen.

### 5.2 Zahlen aus dem Kanon (gezählt am 2026-11-28)

| | Kanon allein | mit allen Vorschlagsdateien |
|---|---|---|
| Ereignisse | 238 | 332 |
| Statistiken | 196 | 314 |
| Vorschlagsdateien | – | 8 (K1, K2, K3, K9, K10, U1, W1, W2) |

Die Architektur muss also mit der wachsenden Zahl leben, nicht mit „238“. Deshalb werden Ereignisse und Statistiken **nicht** als Code geschrieben, sondern aus dem Kanon gelesen.

### 5.3 Drei generische Maschinen statt hunderter Sonderfälle

1. **Protokoll** (`kern/ereignisse/protokoll.gd`): `schreibe(id, parameter)` prüft gegen den Kanon und hängt an.
2. **Statistik-Rechner** (`kern/ereignisse/statistik.gd`): liest aus dem Kanon für jede Statistik `art` (zaehler, summe, verhaeltnis, maximum, serie), `aus_ereignissen` und Filter. Er baut beim Start eine Tabelle „Ereignis-ID → betroffene Statistiken“. Jedes neue Ereignis aktualisiert nur diese. *Eine* Implementierung je Art, nicht 314 Funktionen.
3. **Trigger-Auswerter** (`kern/ereignisse/trigger.gd`): wertet die sieben Bausteine aus Kanon §11 aus (`ereignis`, `statistik`, `und`, `oder`, `folge`, `zeitfenster`, `nicht`). Er wird benutzt von Erfolgen (K3), Quests (K4), Privatleben (K5), Zielen (K8) – und vom Nachtragen beim Laden.

**Die Regel ohne Ausnahme:** Jede Bedingung für Erfolg, Quest, Ziel oder Privatleben steht als Trigger in einer Datendatei. Braucht eine Bedingung eine Information, die kein Ereignis trägt, bekommt das Kapitel eine **Vorschlagsdatei mit einem neuen Ereignis** – nicht eine Abfrage wie `if Spiel.zustand.kasse > 100000`. Grund: Nur so ist jede Bedingung nachträglich aus der Historie prüfbar (K3 L14) und ohne Grafik testbar. Die Python-Seite prüft Trigger heute schon (`kanon_lib.pruefe_trigger`, `validate_daten.py`).

### 5.4 Auswertung effizient halten

- Ein Trigger wird nur neu ausgewertet, wenn ein Ereignis eintrifft, das in ihm vorkommt (Index „Ereignis-ID → Trigger“ beim Start).
- `zeitfenster` und `folge` brauchen Ereignisse mit Tag. Der Auswerter hält dafür je Trigger einen kleinen Zustand; beim Laden wird dieser Zustand **aus dem Protokoll neu aufgebaut**, nie gespeichert (er ist abgeleitet).
- Ziel im Lasttest: Tagesabschluss inklusive aller Trigger unter 50 ms auf dem Referenzrechner (Platzhalter).

### 5.5 Wer darf Ereignisse schreiben?

Nur der Kern. Die Darstellung sendet Befehle; Dienste schreiben nur Meta-Ereignisse über eine eigene Kern-Funktion (`spielstand_gespeichert`, `spiel_geladen`, `fehlerbericht_erzeugt`). Steam schreibt nie (Abschnitt 15).

---

## 6. Zeit und Tick: deterministische Reihenfolge

### 6.1 Uhren

| Uhr | Einheit | Quelle | Läuft wann |
|---|---|---|---|
| Echtzeit | Sekunden | Godot `_process(delta)` | nur in der Darstellung |
| Spielzeit | Spieltag, Phase | Kanon `welt.spieltag`, `welt.kalender` | auf Befehl „Phase beenden“ |
| Marktzeit | Markttag | Kanon `welt.marktzeit`, K1 `zeit` (Faktor 7, einstellbar 3 bis 10) | in Schritten innerhalb der Tag-Phase |

Kanon §6 legt fest: Spieltag standardmäßig 10 Echtzeitminuten (3 bis 30), jederzeit pausierbar, Phasenwechsel nur auf Bestätigung, 28-Tage-Monate. K1 legt fest, was in Marktzeit gerechnet wird (Standzeit, Standkosten, Löhne, Miete …) und was in Spielzeit (Kalender, Saison, Fahrzeugalter).

### 6.2 Der Schritt

Der Kern kennt keine Sekunden. Er kennt **`schritt()`** = ein Markttag. Die Darstellung entscheidet, wann sie ihn aufruft:

- Standard: 10 Minuten Tag-Phase ÷ 7 Markttage ≈ ein Schritt alle 86 Sekunden *(abgeleitet aus Kanon-Standardwerten)*.
- **Pause:** keine Schritte. Kunden, Angebote und Uhr stehen.
- **Zeitraffer:** Schritte schneller auslösen. Das Ergebnis eines Tages ist bei jedem Tempo **gleich**, weil der Kern nur Schritte zählt.
- Ein Befehl des Spielers zwischen zwei Schritten wird an den nächsten Schritt gebunden (`markttag` im Ereignis), nicht an eine Sekunde.

### 6.3 Feste Reihenfolge innerhalb eines Schritts

```
schritt(markttag):
  1. zeit:        marktzeit_fortgeschritten
  2. markt:       Marktindex, Nachfrage (K1)                -> Strom "markt"
  3. bestand:     Standkosten verbuchen, Standtage-Schwellen  (nach Fahrzeug-ID sortiert)
  4. werkstatt:   Auftraege fortschreiben                     (nach Auftrags-ID)
  5. angebote:    neue Einkaufsangebote                       -> Strom "angebote"
  6. kunden:      Anfragen und Besuche                        -> Strom "kunden"
  7. mitarbeiter: Arbeitsvorgaenge                            (nach Mitarbeiter-ID)
  8. finanzen:    Zinsen, Liquiditaetsvorschau, Warnungen
  9. statistik + trigger: nur fuer die neuen Ereignisse dieses Schritts
phase_beenden("abend"): Tagesabschluss, Bilanz, Privatentscheidung, Autospeichern
```

Die Reihenfolge ist Teil der Regelversion. Wer sie ändert, erzeugt `autohaus_regeln_v2` und neue Golden-Vektoren (CLAUDE.md Regel 3); alte Spielstände rechnen mit ihrer Version weiter oder werden migriert.

### 6.4 Gleitkomma und Plattformgleichheit

Python und GDScript rechnen beide in IEEE-754-double. Grundrechenarten und `sqrt` sind damit gleich. **Nicht garantiert gleich** sind `sin`, `cos`, `exp`, `pow`, `log` über Plattformen und Bibliotheken hinweg. K1 benutzt eine Saisonkurve der Form `kosinus` (`preismodell.json` `saison.form`). **Vorschlag:** Kurven mit Winkelfunktionen werden beim Laden einmal in eine Tabelle mit 336 Einträgen (je Spieltag) umgerechnet und auf 6 Nachkommastellen gerundet; der Kern liest nur die Tabelle. Golden-Vektoren vergleichen Kurven auf 6 Stellen, Geld auf den Cent. *Gegen K1 abzugleichen*, weil `preissim.py` die Kurve heute direkt berechnet.

---

## 7. Zufall: nur über den Seed, getrennte Ströme

### 7.1 Das Prinzip

Ein klassischer Zufallsgenerator liefert eine **Folge**. Wer einmal mehr zieht – weil er ein Fenster öffnet, neu lädt oder eine Animation läuft –, verschiebt alles Folgende. Das ist der Grund für „Speichern und Neuladen, bis das Angebot gut ist“.

Darum zieht der Kern Zufall **zählerbasiert**: Jede Zufallszahl ist eine Funktion ihres Anlasses.

```
u = hash(seed, strom, anlass_id, markttag, zaehler) -> Zahl in [0, 1)
```

Die Python-Simulationen machen das bereits so (`preissim._gleichverteilt`, `verhandlungssim._gleichverteilt`, Hash über die Teile). Neuladen ändert nichts: Das Angebot am Markttag 323 für Quelle `auktion_lindhafen` ist immer dasselbe, egal wie oft man lädt.

### 7.2 Ströme

| Strom | Wofür | Anlass-ID |
|---|---|---|
| `markt` | Marktindex-Ursachen, Nachfragewellen (K1) | Segment, Ursache |
| `angebote` | Einkaufsangebote, versteckte Mängel, Verkäufertyp (K9) | Einkaufsquelle |
| `kunden` | Anfragen, Kundentyp, Budget, Wunsch (K2) | Kanal |
| `verhandlung` | Stimmungsschwankung im Gespräch (K2) | Gesprächs-ID |
| `werkstatt` | Spätfolgen von Notlösungen, Teilelieferzeit (K10) | Auftrags-ID |
| `mitarbeiter` | Fehlerrisiko, Kündigung | Mitarbeiter-ID |
| `ereignisse` | Weltereignisse, Briefe, Presse (W1, K4) | Ereignisart |
| `privat` | nur Abendvarianten (K5); wirkt nach Kanon-Leitplanke nie auf Geld | Person |
| `darstellung` | Farben, Kamerawackeln – **außerhalb des Kerns**, darf echten Zufall nutzen | – |

Getrennte Ströme heißen: Ein neues Kundensystem in M3 verschiebt die Marktpreise von M1 **nicht**. Damit bleiben die Golden-Vektoren der Wirtschaft gültig, während andere Teile wachsen.

### 7.3 Welche Hashfunktion?

Die Python-Simulationen nutzen BLAKE2b. **Godot bietet BLAKE2b nicht an**; `HashingContext` kennt MD5, SHA-1 und SHA-256. **Vorschlag:** Für den Kern gilt SHA-256 auf beiden Seiten (Python `hashlib.sha256`, Godot `HashingContext.HASH_SHA256`), Eingabe ist der UTF-8-Text `"teil1|teil2|…"`, Ergebnis die ersten 8 Bytes als vorzeichenlose Ganzzahl, davon `% 10_000_000 / 10_000_000.0`. GDScript-`int` ist vorzeichenbehaftet 64 Bit, deshalb werden nur 7 Bytes gelesen (56 Bit, immer positiv). *Gegen K1 und K2 abzugleichen:* `preissim.py` und `verhandlungssim.py` müssen vor M1 umgestellt werden; das ändert ihre Zufallswerte, ist also eine **neue Regelversion der Simulation**, nicht des Spiels (das Spiel gibt es noch nicht).

**Leistung:** Ein SHA-256 je Zufallszahl kostet in GDScript grob einige Mikrosekunden (*Schätzung*). Bei einigen hundert Zufallszahlen je Markttag ist das vernachlässigbar; der Lasttest misst es.

### 7.4 Was der Spielstand vom Zufall speichert

Nur den **Seed** und die Zähler, die innerhalb eines Anlasses hochlaufen (etwa „drittes Angebot dieser Quelle an diesem Tag“). Keinen Generatorzustand. Die Kanon-Leitplanke „Zufall nie ohne benannte Ursache“ ist damit auch technisch abgebildet: jede Zufallszahl hat einen Anlass mit Namen.

---

## 8. Datenhaltung: die JSON in `Autohaus/daten/` sind die Wahrheit

### 8.1 Ladepfad

```
Autohaus/daten/*.json                     (von Kapiteln gepflegt, von Python geprueft)
        |  tools/baue_godot_daten.py  (Stufe M1)
        v
Autohaus/godot/daten/kern/*.json          (ERZEUGT, nicht von Hand aendern)
Autohaus/godot/daten/kern/manifest.json   (Dateiname -> SHA-256, Regelversion, Erzeugungszeit)
        |  Autoload "Daten" beim Start
        v
Kern bekommt ein unveraenderliches Daten-Objekt
```

Warum eine Kopie? Godot exportiert nur, was unter `res://` liegt. Ein Symlink wäre bequemer, ist aber unter Windows und im Web-Export unzuverlässig. Die Kopie wird **erzeugt**, trägt einen Kopfkommentar „erzeugt aus …, nicht ändern“ und eine Prüfsumme; der Datenlader vergleicht die Prüfsumme und meldet eine von Hand veränderte Datei.

Die Graubox-Dateien `godot/daten/hof.json` und `fahrzeuge_graubox.json` bleiben bis zum Umbau, wo sie sind. Sobald der Kern rechnet, wandert `kaufmaennisch` in K1 (`preismodell.json`) und `bestand` in ein Startszenario (`daten/szenarien/start_dornegg.json`, *Vorschlag*).

### 8.2 Prüfung beim Start

| Ebene | Wer | Was | Wann |
|---|---|---|---|
| 1 | `tools/validate_daten.py` + Einzelvalidatoren | alles: UTF-8, JSON, IDs, Sprachpaare, Trigger, Querverweise, Kanon | vor jedem Export, im Entwicklungsalltag |
| 2 | `baue_godot_daten.py` | nur Dateien mit 0 Fehlern werden kopiert | beim Erzeugen |
| 3 | Autoload `Daten` (GDScript) | Datei da, JSON gültig, Prüfsumme passt, Regelversion passt, Pflichtfelder nach kleinem Schema, `float`→`int` wo das Schema `ganzzahl` oder `betrag_cent` sagt | bei jedem Start, auch im veröffentlichten Spiel |

Die Python-Prüfung ist gründlich, die Godot-Prüfung ist **schnell und hart**. Im veröffentlichten Spiel kann eine Datei nur durch Beschädigung oder Mods falsch sein.

### 8.3 Fehlerverhalten

- **Pflichtdatei fehlt oder ist beschädigt:** Startbildschirm „Spieldaten beschädigt – bitte über Steam die Dateien prüfen lassen“ mit Dateiname, kein Weiterspielen. Kein Ersatzwert.
- **Mod-Datei fehlerhaft:** Mod wird abgeschaltet, Meldung mit Datei und Zeile, Spiel startet ohne ihn.
- **Unbekannte Felder:** Warnung im Protokoll, kein Abbruch (Vorwärtsverträglichkeit).
- **Fehlender Übersetzungsschlüssel:** im Entwicklungsbuild sichtbar als `‹schluessel›`, im Release-Test ein Fehler (Kanon §13).

### 8.4 Was die Prüfung heute schon findet

`python3 tools/validate_daten.py` am 2026-11-28 (letzter Lauf): **0 Fehler, 52 Warnungen, 7 Hinweise, 19 Dateien geprüft, 5 geplante fehlen**, Exit 0. Während dieser Arbeit kam `daten/ui_texte.json` (Kapitel 03) neu hinzu und `ui_texte_beispiel.json` fiel weg; die Landkarte ist angepasst. Die Warnungen sind echte Befunde aus fremden Kapiteln, die dieses Kapitel nicht ändert:

| Befund | Datei (Eigentümer) | Bewertung |
|---|---|---|
| 41 Reparaturarten haben `name_de`, aber kein `name_en` | `betrieb.json` (K10) | Lokalisierungslücke; vor M4 schließen. In Inhaltsdateien eine Warnung, mit `--streng` (Release-Tor) ein Fehler |
| `bereich` = `diagnose` und `historie` sind keine Kanon-Ereignisbereiche | `erfolge.json` (K3), `betrieb.json` (K10) | dort ist „Meisterschaftsbereich“ gemeint; Kanon-Liste `meisterschaftsbereiche` hat andere IDs. Abgleich K3/K8 |
| 8 Abgleichwarnungen der Graubox | `godot/daten` | G1 bis G3 oben |
| `saison.form = "kosinus"` | `preismodell.json` (K1) | **kein Fehler**: eine Kurvenform, keine Bedingung. Der Prüfer behandelt nur Objekte unter `trigger`/`bedingung`/`bedingungen` oder mit bekannter Triggerform als Bedingung und meldet fremde Formen als Hinweis |
| Schlüssel `kennung` in `u1_bedienkonzept.json` | Vorschlagsdatei (U1) | **bereits behoben**: steht jetzt als Kommentar `_kennung`; die neue Vorprüfung meldet einen solchen Schlüssel künftig mit Dateinamen, bevor `lade_kanon` für alle abbricht |

---

## 9. Speicherstände

Vorbild ist `docs/BACKUP_AND_RESTORE.md` aus dem MMORPG-Projekt (nur gelesen): Generationen statt Überschreiben, Zeiger auf die aktuelle Generation, Prüfsumme und Manifest, Prüfen mit dem **echten Lader**, alter Stand bleibt bei Wiederherstellung erhalten. Übernommen wird das Prinzip, nicht der Serverbetrieb.

*Stand 2026-11-29 (M2, `ap_spielstand`): umgesetzt in `godot/dienste/spielstand.gd` – Ablage, Format, Schreiben ohne Verlust (9.3, Aufräumen 5 + 3 Monate) und Laden mit Prüfsumme und Ersatzangebot (9.4 Schritte 1–3). Abweichung, **Vorschlag (Claude):** `spielstand_gespeichert` und `spiel_geladen` stehen im Laufprotokoll des Manifests, nicht im Spielprotokoll – sonst änderte schon das Speichern die Prüfsumme, und ein geladener Stand wiche vom durchgespielten ab. Offen: Erfolge nachtragen (9.4.4, mit `ap_erfolgsbuch`), Migration (9.5, `ap_migration`), gründliches Laden mit Replay (9.4.6), ein Python-Prüfer für `.json.zst` (Godots Kompression hat einen eigenen Blockcontainer; Python bräuchte dafür eine zusätzliche Bibliothek).*

### 9.1 Ablage

```
user://spielstaende/<platz>/            Platz = "platz_1" … "platz_8"
    gen-000041.json.zst                 vollstaendiger Stand (Kopf, Schnappschuss, Protokoll)
    gen-000042.json.zst
    gen-000043.json.zst                 neueste
    AKTUELL                             Textdatei: "gen-000043"
    manifest.json                       je Generation: SHA-256, Groesse, Tag, Regelversion, Spielversion
    vor_migration/gen-000040.json.zst   Kopie vor jeder Migration, nie automatisch geloescht
user://einstellungen.cfg                Darstellung, Tasten, Sprache (kein Spielzustand)
user://protokolle/                      Laufprotokolle, Fehlerberichte (lokal, Abschnitt 13)
```

`project.godot` setzt `application/config/use_custom_user_dir=true` mit eigenem Ordnernamen, damit der Pfad stabil und für Steam Auto-Cloud eindeutig ist. *Vorschlag.*

### 9.2 Format

```json
{"format": "autohaus_spielstand", "schema": 1,
 "regelversion": "autohaus_regeln_v1", "spielversion": "0.3.0",
 "daten_manifest": "sha256-…", "seed": "…", "erstellt_spieltag": 47,
 "kopf": {…}, "schnappschuss": {…}, "protokoll": [ … ]}
```

JSON, mit Zstandard komprimiert (`FileAccess.open_compressed`). Begründung: lesbar beim Entpacken, mit Python prüfbar (Replay-Test liest denselben Stand), keine Godot-Ressourcenklasse, die sich zwischen Engine-Versionen ändern könnte. **Nicht** `ResourceSaver`/`.tres`: Ressourcen können Skripte referenzieren, und eine fremde Spielstand-Datei mit Skriptreferenz wäre ein Einfallstor.

### 9.3 Schreiben ohne Verlust

1. Stand im Speicher serialisieren (Hauptthread, Kern ist dann zwischen zwei Schritten in Ruhe).
2. In `gen-NNNNNN.json.zst.tmp` schreiben, schließen.
3. Datei wieder lesen, SHA-256 vergleichen, **mit dem echten Lader** probeweise laden (nur Kopf und Schnappschuss, ohne Replay).
4. Umbenennen in den endgültigen Namen, dann `AKTUELL` über eine eigene `.tmp`-Datei ersetzen.
5. Manifest fortschreiben, Ereignis `spielstand_gespeichert` (mit `pruefsumme` und `generation`).
6. Aufräumen: die neuesten **5** Generationen behalten, dazu je die letzte jedes Spielmonats für 3 Monate (Platzhalter, Vorbild: „14 Tage + 8 Wochen“).

Bricht der Rechner zwischen 2 und 4 ab, bleibt die alte Generation gültig. Autospeichern: am Ende jedes Abends (Tagesabschluss) und vor jeder Migration. Kein Speichern mitten im Schritt.

### 9.4 Laden

1. `AKTUELL` lesen; Prüfsumme gegen Manifest. Passt sie nicht: nächstältere Generation anbieten („Der letzte Stand ist beschädigt. Stand von Tag 46 laden?“), nie stillschweigend.
2. Schema und Regelversion prüfen. Neuere Version als das Spiel: ablehnen mit Klartext (wie ADR-0014 im MMORPG-Projekt). Ältere: Migration (9.5).
3. Schnappschuss laden, abgeleitete Werte aus dem Protokoll neu berechnen (Statistiken, Trigger-Zustände).
4. **Erfolge nachtragen:** alle Trigger gegen die Historie prüfen; was erfüllt, aber nicht vermerkt ist, wird mit `erfolg_nachgetragen` verbucht (K3 L14). Danach Steam-Abgleich (Abschnitt 15).
5. `spiel_geladen` schreiben.
6. Optional (Einstellung „gründlich laden“, im Test immer): **Replay** vom Spielbeginn bis zum Schnappschuss und Vergleich. Abweichung → `replay_geprueft` mit `abweichungen > 0`, Fehlerbericht, Spiel lädt trotzdem den Schnappschuss.

### 9.5 Versionierung und Migration

- **Schemaversion** (Aufbau der Datei) und **Regelversion** (Wirkung der Regeln) sind getrennt.
- Je Schemasprung eine Funktion `migriere_1_nach_2(stand) -> stand` in `dienste/migration/`, die nur Daten umformt, nie rechnet. Ketten werden der Reihe nach angewendet.
- Je Migration ein **Testfall mit einem echten alten Spielstand** aus `tests/spielstaende/` (eingefroren, nie verändert). F16 verlangt für Early Access ausdrücklich einen Spielstand-Migrationstest.
- Ein Regelwechsel (v1 → v2) migriert den Spielstand **nicht** automatisch, wenn er die Vergangenheit anders bewerten würde: alte Stände spielen mit v1 weiter, bis der Spieler zustimmt. Ein Wechsel, der nur Zukünftiges betrifft, darf beim Laden erfolgen; das Ereignis `spielstand_migriert` nennt die Änderungen. *Vorschlag (Claude).*

### 9.6 Steam Cloud

**Auto-Cloud** statt Cloud-API: Im Steamworks-Backend wird der Pfad `user://spielstaende/` (aufgelöst je Betriebssystem) mit Quote eingetragen; Steam gleicht nach Spielende ab, ohne Code im Spiel [Q9]. Zu beachten:
- Der Abgleich passiert **nach dem Beenden** [Q9]. Wer abstürzt, gleicht beim nächsten regulären Ende ab – deshalb ist die lokale Generationenkette die erste Sicherung, nicht die Cloud.
- Getrennte Wurzeln je Betriebssystem trennen die Stände je Plattform [Q9]. Für Steam Deck und Windows gemeinsam: Wurzel-Übersetzung im Backend einrichten (vor M5 prüfen, *offen*).
- Quote: 8 Plätze × 5 Generationen × geschätzt 1 MB = 40 MB; Platzhalter-Quote 200 MB, 400 Dateien.
- `einstellungen.cfg` wird **nicht** synchronisiert (Grafikeinstellungen sind rechnerabhängig).

---

## 10. Darstellung der Fahrzeuge

### 10.1 Das Loft-Verfahren in `karosserie.gd`

`profil_aus_massen()` legt neun Querschnitte entlang der Länge, jeder ein Sechseck mit abgeschrägter Schulter; `baue()` verbindet sie zu einem Mantel mit Deckeln. Dazu Fensterband als zweiter Loft, Schweller und Stoßfänger als Quader, vier Räder aus je drei Zylindern, Radkästen, Leuchten, Kennzeichen.

**Stärken:** Maße aus dem Katalog bestimmen die Form; 64 Modelle aus 10 Segmenten kosten null Modellierarbeit; Zustand ist sichtbar (Schmutz, Glanz); gut für Tests, weil die Form aus Daten folgt.

**Grenzen:**
- **Silhouette:** Sechs Punkte je Ring geben keine Radhäuser, keine Lichtkanten, keinen Grill. Auf Steam-Bildern (M4) wirkt das wie ein Prototyp – das ist bei V2 gewollt, für die Vermarktung nicht. R6 §7 Befund 14 nennt schwache Fahrzeugmodelle als Kritikpunkt der Vorbilder, allerdings mit schwacher Belegstärke.
- **Markenunterschied:** Alle Marken derselben Bauform sehen gleich aus. Kanon §7.1 gibt jeder Marke einen Charakter; die Form zeigt ihn nicht.
- **Zeichenkosten:** gemessen 863 MeshInstance3D und 459 Materialien für 22 Fahrzeuge plus Hof – rund 26 Teile je Fahrzeug, jedes mit eigenem Material. Das sind die **2.428 Draw Calls**.

Dreiecke sind dagegen kein Problem: Je Fahrzeug rund 1.600 Dreiecke (Zylinder mit 20 Segmenten à 80 Dreiecke × 16, Loft rund 110, Glas rund 70, Quader 12 je Stück; *gerechnet aus dem Code*).

### 10.2 Urteil

**Das Loft trägt bis einschließlich M3 – nicht bis zum Release.** *Vorschlag (Claude).*

| Stufe | Fahrzeugdarstellung |
|---|---|
| M1–M2 | Loft wie heute, aber **gebacken**: ein `ArrayMesh` je Fahrzeugtyp und Bauform (einmal erzeugt, zwischengespeichert), Räder als ein gemeinsames Mesh, **ein gemeinsames Material je Rolle** (Lack über Instanzparameter `instance_shader_parameter`, Schmutz/Glanz ebenso). Ziel: 3 bis 5 Draw Calls je Fahrzeug |
| M3 | Loft bekommt mehr Ringpunkte (12 statt 6) und Radausschnitte; Markenmerkmale als aufgesetzte Teile (Grill, Leuchtenform) aus einer kleinen Teilebibliothek |
| M4 | **Echte, handgebaute Karosserien:** je Kanon-Karosserieform (10) ein stilisiertes Grundmodell mit 2 bis 3 Varianten, Marken über austauschbare Front-/Heckteile und Farben – genau das, was KONZEPT §11 („wenige modulare 3D-Karosserien“) und F13 (stilisiert) vorsehen. Das Loft bleibt als Testwerkzeug und als Rückfall bei fehlenden Modellen |

Warum nicht sofort echte Modelle? Weil V2 Platzhalter-Optik verlangt, weil der Wunschlisten-Test (M4) erst zeigt, ob das Spiel weitergebaut wird, und weil Modelle Geld oder Zeit kosten, die vor dieser Entscheidungsstelle verloren sein könnten.

### 10.3 Budget (Platzhalter, Ziel GTX 1060 / RX 580, 1080p, aus KONZEPT §10)

| Größe | je Fahrzeug LOD0 | je Fahrzeug LOD1 (> 25 m) | Hof gesamt | Herkunft |
|---|---|---|---|---|
| Dreiecke | 8.000–15.000 | 2.000–4.000 | ≤ 1,0 Mio. sichtbar | *Schätzung* für stilisierte Modelle |
| Materialien | ≤ 3 (Lack, Glas/Dunkelteile als Atlas, Leuchten) | 2 | ≤ 40 verschiedene im Bild | *Schätzung* |
| Draw Calls | ≤ 5 | ≤ 3 | **≤ 600** in der Hofübersicht | *Schätzung*; heute gemessen 2.428 |
| Texturen | 1 gemeinsamer Atlas 2048² für Details | – | ≤ 256 MB Grafikspeicher | *Schätzung* |
| Fahrzeuge gleichzeitig | – | – | 60 (Ausbau mit Zweigbetrieb) | K10 Ausbaustufen, *gegen K10 abzugleichen* |

Für viele gleiche Kleinteile (Räder, Pylonen, Leuchten) ist `MultiMeshInstance3D` das Mittel: viele Instanzen in einem Draw Call, aber Sichtbarkeit nur als Ganzes – also je Stellplatzreihe ein MultiMesh [Q10].

---

## 11. Leistungsziele je Bildschirm und wie man sie misst

### 11.1 Ziele (Platzhalter, aus KONZEPT §10)

| Bildschirm | Bildzeit | Draw Calls | Ladezeit | Bemerkung |
|---|---|---|---|---|
| Hauptmenü | ≤ 16,6 ms (60 fps) | ≤ 200 | < 10 s nach Start | KONZEPT §10 |
| Hof, Übersicht | ≤ 16,6 ms | ≤ 600 | – | schwerster Bildschirm |
| Hof, Einzelfahrzeug mit Karte | ≤ 16,6 ms | ≤ 400 | – | |
| Werkstatt | ≤ 16,6 ms | ≤ 500 | – | |
| Verkaufsgespräch | ≤ 16,6 ms | ≤ 250 | – | Text und eine Figur |
| Tagesabschluss | ≤ 16,6 ms, Rechnung ≤ 50 ms | – | – | Rechnung im Kern |
| Spielstand laden | – | – | < 15 s (SSD) | KONZEPT §10 |
| Steam Deck | ≤ 33,3 ms (30 fps) bei 800p | wie oben | – | „spielbar“ |

### 11.2 Messung

- **Messmodus** `--messung <ordner>` in `szenen/hof.gd` (Stufe M2), gebaut wie der Bildmodus: feste Blicke abfahren, je Blick 300 Bilder warten, dann `Performance.get_monitor()` für `TIME_PROCESS`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `OBJECT_NODE_COUNT`, `MEMORY_STATIC` als CSV schreiben [Q12]. Einige Monitore aktualisieren nur einmal je Sekunde und manche sind im Release-Export 0 [Q12] – deshalb wird im **Debug-Export** gemessen und zusätzlich die Bildzeit selbst über 300 Bilder gemittelt (Median und 99. Perzentil).
- **Zwei Arten von Zahlen:** rechnerunabhängige (Draw Calls, Objekte, Knoten, Dreiecke) werden in jeder Umgebung geprüft, auch in dieser ohne Grafikkarte; rechnerabhängige (fps, ms) nur auf dem **Referenzrechner** des Inhabers und auf einem Steam Deck, je Meilenstein einmal, Ergebnis in `docs/messungen/`.
- **Grenzwert als Test:** Überschreitet ein Blick sein Draw-Call-Budget um mehr als 10 %, ist der Test rot.

---

## 12. Teststrategie

### 12.1 Pyramide

| Ebene | Werkzeug | Läuft wo | Anzahl heute |
|---|---|---|---|
| Datenprüfung | `tools/validate_*.py`, `kanon_check.py` | überall, Sekunden | 8 Prüfskripte |
| Kern in Python (Referenz) | `unittest` in `tools/` | überall | 922 Tests in `tools/` beim Gesamtlauf am 2026-11-28 (davon 5 rot in fremden, gerade entstehenden Kapiteln, siehe §20) |
| Golden-Vektoren | Python erzeugt `godot/tests/golden/*.json` | überall | ab M1 |
| Spiegeltests Kern in Godot | eigener Testläufer `godot -s tests/laeufer.gd --headless` | überall mit Godot | ab M1 |
| Replay-Tests | Python und Godot spielen dieselbe Befehlsliste | überall | ab M1 |
| Lasttest | Godot headless, 3 Spieljahre | Referenzrechner | ab M2 |
| Bildvergleich | Bildmodus + Vergleich | überall mit Godot | ab M2 |
| Leistung | Messmodus | Referenzrechner, Steam Deck | je Meilenstein |

### 12.2 Testläufer in Godot: eigen statt Erweiterung

GUT und gdUnit4 laufen beide headless und geben JUnit-XML aus; gdUnit4 v6 verlangt mindestens Godot 4.5 [Q6]. **Vorschlag:** Für den Kern zuerst ein **eigener kleiner Testläufer** (rund 150 Zeilen GDScript, `extends SceneTree`): lädt alle `tests/test_*.gd`, ruft Methoden `test_*`, zählt, Exit-Code 0 oder 1. Grund: CLAUDE.md Regel 5 „keine unnötigen Abhängigkeiten“, und Kern-Tests brauchen weder Szenen noch Attrappen. gdUnit4 kommt erst dazu, wenn Szenentests mit simulierten Eingaben nötig werden (M2, Bedienwege). Wichtig bei jedem Läufer: `--headless`, und der Läufer muss sich selbst beenden, sonst hängt die Prüfung [Q6].

### 12.3 Golden-Vektoren der Wirtschaft

```json
{"regelversion": "autohaus_regeln_v1", "quelle": "tools/preissim.py", "erzeugt": "2026-…",
 "faelle": [{"name": "muster_v8", "eingabe": {"vk_cent": 1800000, "ek_cent": 1530000, "standtage": 56, …},
             "erwartet": {"rohertrag_cent": 270000, "steuer_cent": 43109, "deckungsbeitrag_cent": …}}]}
```

- Die **Musterrechnung aus V8** (Verkauf 18.000 €, Einkauf 15.300 €, Rohertrag 2.700 €, Differenzsteuer 431 € …) ist Fall Nummer 1. Ein Spiel, das sie nicht trifft, darf nicht gebaut werden.
- Je Regelversion eine Datei; alte Dateien werden **nie** geändert (CLAUDE.md Regel 3).
- Erzeugt aus Python, geprüft in Python **und** Godot. Abweichung = roter Test.
- Abdeckung je Schnittstelle aus Kanon §12 mindestens: Normalfall, Grenzfall (0 €, sehr alt, sehr teuer), Fall aus jeder Quelle in R1, je ein Fall pro Segment.

### 12.4 Replay-Tests

*Stand 2026-11-29: umgesetzt – `godot/tests/replays/` (drei Pflicht-Replays), `tools/test_replays.py`, `godot/tests/test_replays.gd`; Speichern-Laden auch über die Sprachgrenze geprüft (06, M1).*

Eine **Befehlsliste** (`tests/replays/<name>.json`) mit Seed und Befehlen je Markttag wird abgespielt; am Ende werden Prüfwerte verglichen: Kasse, Bestandsliste, Zahl der Ereignisse je ID, SHA-256 über das kanonisch sortierte Protokoll. Drei Pflicht-Replays ab M1: „erste Woche nach Onboarding“, „Pleite mit Vorwarnung“, „100 Tage Bot-Händler“. Dieselbe Liste läuft in Python und Godot – gleiche Prüfsumme oder Fehler. Zusätzlich: Speichern an Tag 50, Laden, weiterspielen bis Tag 100 muss dieselbe Prüfsumme ergeben wie ohne Unterbrechung (**Neuladen spielt nichts aus**, Abschnitt 7).

### 12.5 Lasttest

Headless, drei Spieljahre (1.008 Spieltage, 7.056 Markttage), Bestand bis 200 Fahrzeuge, alle Systeme an. Gemessen: Zeit je Markttag (Ziel ≤ 5 ms), je Tagesabschluss (≤ 50 ms), Größe des Spielstands (≤ 5 MB komprimiert), Ladezeit (≤ 3 s für den Kern), Speicher (≤ 500 MB gesamt). Alle Ziele *Platzhalter*. Der Lasttest findet auch Endlosschleifen und wachsende Listen.

### 12.6 Der Bildmodus als Regressionstest

Heute: `--screenshots <ordner>` macht 7 Bilder und druckt die `FERTIG`-Zeile. Ausbau (M2):
1. Die `FERTIG`-Zeile wird gegen eine gespeicherte Erwartung verglichen (Datenfehler, Fahrzeuge, Bestandswert, nötige Verkäufe) – das ist ein Integrationstest der ganzen Kette Daten → Kern → Anzeige.
2. Bilder werden gegen Referenzbilder verglichen: mittlere Pixelabweichung ≤ 2 % und keine zusammenhängende Fläche > 1 % des Bilds mit großer Abweichung (Python mit reiner Standardbibliothek: PNG lesen über `zlib`; *Vorschlag*). Referenzbilder nur mit demselben Renderer (`opengl3` im virtuellen Bildschirm), weil Forward+ und Compatibility verschieden aussehen.
3. Absichtliche Optikänderung = neue Referenzbilder, im Changelog genannt.

### 12.7 Automatische Prüfung aller Datendateien

`tools/validate_daten.py` ist der gemeinsame Pförtner (Landkarte in 04a). Was es prüft: UTF-8 ohne BOM, LF, gültiges JSON, Objekt auf oberster Ebene, doppelte IDs, ID-Konvention, Sprachpaare `_de`/`_en`, Trigger nach `trigger_schema`, Verweise auf Kanon-IDs, Kopffelder, erlaubte Schlüssel in Vorschlagsdateien, Spiegel der Godot-Prüfung (`daten.gd`) für die Graubox, Abgleich Graubox ↔ Kanon. Fehlende geplante Dateien werden nur gemeldet. Exit 0 oder 1; `--streng` ist das Release-Tor (Warnungen zählen als Fehler).

---

## 13. Fehlerbehandlung und Absturzsicherheit

| Fall | Verhalten | Ereignis |
|---|---|---|
| Befehl ungültig (zu wenig Geld, Fahrzeug verkauft) | Kern gibt `{"ok": false, "grund": …}`, Oberfläche erklärt | keines |
| Invariante verletzt (Kasse ≠ Summe der Buchungen, Fahrzeug an zwei Orten) | Prüfung am Tagesende im Kern; Spiel speichert in `quarantaene/`, zeigt Meldung, spielt weiter vom letzten gültigen Abend | `fehlerbericht_erzeugt` |
| Skriptfehler in der Darstellung | Godot protokolliert; eigener Logger (seit 4.5 möglich [Q1]) schreibt nach `user://protokolle/` | `fehlerbericht_erzeugt` beim nächsten Start |
| Absturz | beim nächsten Start: „Das Spiel wurde unerwartet beendet. Letzter Stand: Abend von Tag 46.“ Bericht lokal, **Übermittlung nur nach Opt-in** (F17) | – |
| Speichern schlägt fehl (Platte voll) | alte Generation bleibt, deutliche Meldung, Spiel läuft weiter | – |
| Spielstand beschädigt | ältere Generation anbieten (9.4) | – |

**Invarianten** (Auswahl, als Kern-Tests und als Laufzeitprüfung im Tagesabschluss): Summe aller Buchungen = Kasse; jedes Fahrzeug genau einmal in Bestand, Werkstatt oder verkauft; Standtage monoton; kein Geldbetrag kleiner als −Kreditrahmen ohne `zahlungsunfaehigkeit_eingetreten`; Erfolge und Privatleben haben keine Buchung (Kanon-Leitplanke 6).

**Threads:** Der Kern läuft **einthreadig**. Erlaubt sind Hintergrund-Threads nur für (a) das Schreiben der fertig serialisierten Datei, (b) das Backen von Fahrzeug-Meshes außerhalb des Szenenbaums, die dann im Hauptthread eingehängt werden. Der Szenenbaum ist nicht threadsicher; Containergrößen über Threads hinweg nur mit Mutex [Q7]. Der Web-Export hat ohnehin keine Threads.

---

## 14. Modding

**Ziel:** Fahrzeuge, Kundentypen, Szenarien und Übersetzungen als **Daten** erweiterbar (KONZEPT §11 „späteres Ziel“). **Kein Code-Modding im ersten Schritt.**

- Mods liegen in `user://mods/<mod_id>/` mit `mod.json` (ID, Name de/en, Version, Spielversion, Regelversion, Liste der Dateien).
- Ein Mod darf nur **ergänzen**, nach denselben Regeln wie Vorschlagsdateien im Kanon (Kanon §14): neue IDs, keine Umbenennung, keine Löschung. Prüfung mit derselben Logik wie `validate_daten.py` (in GDScript nachgebaut, schmaler Umfang).
- **Keine `.pck`-Mods** zu Beginn: Ressourcenpakete können Skripte enthalten und vorhandene Dateien überschreiben; die Godot-Dokumentation warnt selbst vor Schadcode in heruntergeladenen Paketen [Q8].
- **Mods und Erfolge:** Mods, die nur Inhalte ergänzen (neues Fahrzeug, Übersetzung), ändern nichts an Steam-Erfolgen. Mods, die **Zahlen** ändern (Preise, Kurven), setzen im Spielstand den Vermerk `regeln_veraendert`; das Erfolgsbuch im Spiel zählt weiter, **Steam wird nicht gespiegelt**. *Vorschlag (Claude), offene Frage an den Inhaber.*
- Steam Workshop: erst nach Release (M6+), wenn es eine Mod-Gemeinde gibt.

---

## 15. Steam-Anbindung: Der Kern hält die Wahrheit, Steam spiegelt

### 15.1 Werkzeug

**GodotSteam als GDExtension** (Ausgabe „4.4+“ für Godot ab 4.4; Repository inzwischen auf Codeberg) [Q3]. Die GDExtension-Ausgabe braucht keinen eigenen Engine-Build. Aktuelle Version vor dem Einbau prüfen (*offen*: die Suche fand 4.19.1 mit Steamworks SDK 1.64 und einen undatierten Hinweis auf 4.23.2). Erfolge und Statistiken werden seit GodotSteam 4.14 beim Start automatisch synchronisiert; nach `setAchievement` muss `storeStats` folgen [Q3b].

### 15.2 Aufbau

```
Kern  --(Erfolg erreicht: erfolg_freigeschaltet)-->  Dienst "SteamSpiegel"  --> Steam.setAchievement / storeStats
Kern  <-- nichts --                                   Steam
```

- `SteamSpiegel` ist ein Autoload, der **nur** lauscht. Fehlt GodotSteam oder läuft Steam nicht (Web-Export, Entwicklung, DRM-freie Ausgabe), tut er nichts. Das Spiel ist ohne Steam vollständig spielbar.
- **Nie** liest der Kern einen Erfolg oder eine Statistik von Steam. Steam ist Anzeige, nicht Speicher.
- Die Abbildung Kanon-Erfolgs-ID → Steam-API-Name steht in `erfolge.json` (K3, Block `steam`), nicht im Code.
- Fortschrittsanzeige (`indicateAchievementProgress`) nur bei Stufenwechsel einer Leiter, nie je Zählerschritt (K3 L12).

### 15.3 Nachtragen beim Laden

1. Kern lädt und prüft alle Trigger gegen die Historie (9.4 Schritt 4). Ergebnis: Menge **E_kern** der erreichten Erfolge.
2. `SteamSpiegel` fragt Steam nach jedem Erfolg in E_kern (`getAchievement`). Fehlt einer bei Steam, wird er gesetzt.
3. Am Ende **ein** `storeStats`.
4. Erfolge, die Steam hat, der Kern aber nicht (anderer Spielstand, anderer Rechner), bleiben bei Steam unangetastet. Steam-Erfolge sind kontoweit, Spielstände nicht – der Spiegel nimmt nie etwas weg.
5. Statistiken für Steam (falls K3 welche verlangt) werden als **Höchstwert über alle Spielstände** gespiegelt: Steam bekommt `max(steam_wert, kern_wert)`.

Damit gilt K3 L14: Ein Fehler, der einen Erfolg verhindert hat, wird mit dem Update geheilt, das ihn behebt – beim nächsten Laden.

### 15.4 Weiteres

- **Steam Cloud:** Auto-Cloud (9.6).
- **Demo** (F16): eigene App-ID, eigene Erfolge oder keine; Spielstände der Demo sind mit dem Vollspiel ladbar, wenn Schema und Regelversion passen (*Vorschlag*).
- **Steam Deck:** Linux-Export oder Windows-Export über Proton; beides im Messplan (Abschnitt 11).
- **Achievement Sets** (Gruppen = Sets) sind laut K3 noch in Beta; vor Release prüfen (K3 offener Punkt 7).

---

## 16. Exportziele

| Ziel | Zweck | Besonderheiten |
|---|---|---|
| Windows x86_64 | Hauptplattform Steam | Export-Vorlagen der benutzten Godot-Version; Forward+ Standard, Compatibility als Rückfall in den Grafikeinstellungen |
| Linux x86_64 | Steam Deck, Linux-Spieler | gleiche Vorlage; Messung auf Steam Deck |
| Web | Vorschau für den Inhaber und Tester, später evtl. Demo-Seite | ohne Threads (Standard seit 4.3 [Q5]); kein C# [Q4]; kein Steam; Spielstände im Browser-Speicher, nur zum Ausprobieren |
| macOS | offen | Inhaber spielt laut `SPIELEN-AUF-DEM-MAC.md` auf dem Mac; Signierung und Notarisierung kosten Aufwand, Entscheidung zu M4 |

**Godot-Version:** Gebaut und gemessen mit 4.5.1. Aktuell sind 4.6 (Januar 2026) und 4.7 (Juni 2026, Wartungsversion 4.7.2 im August 2026) [Q2]. **Vorschlag:** Zu Beginn von M1 auf die dann neueste 4.7.x wechseln und für den Rest bis M6 nur Wartungsversionen nehmen. Ein Wechsel der Hauptversion nach M4 nur mit Grund, weil er Bildvergleich, Leistung und Migrationen neu prüfen lässt.

---

## 17. Projektstruktur in Godot

```
Autohaus/
  daten/                         Wahrheit (Kapitel pflegen, Python prueft)
    kanon.json  kanon_vorschlaege/  preismodell.json  ...   -> 04a
  tools/                         Python: Referenz, Pruefung, Erzeugung
    kanon_lib.py  validate_daten.py  preissim.py  verhandlungssim.py
    baue_godot_daten.py          (M1) Kopie + Manifest nach godot/daten/kern/
    erzeuge_golden.py            (M1) Golden-Vektoren
    pruefe_kernreinheit.py       (M1) verbotene Woerter in godot/kern/
  godot/
    project.godot                Autoloads: Daten, Spiel, Spielstand, SteamSpiegel, Einstellungen
    daten/
      kern/                      ERZEUGT aus ../daten (nicht von Hand aendern)
      hof.json  fahrzeuge_graubox.json        (Graubox, bis Umbau)
    kern/                        REGELKERN, RefCounted, kein Node
      zeit/kalender.gd  zeit/uhr.gd
      zufall/strom.gd
      ereignisse/protokoll.gd  statistik.gd  trigger.gd
      wirtschaft/bewertung.gd  steuer.gd  standkosten.gd  markt.gd     (K1)
      einkauf/  werkstatt/  verkauf/  verhandlung/  personal/  privat/  (K9, K10, K2, K5)
      spiel.gd                   Zustand + befehl() + schritt()
    dienste/                     Autoloads und ihre Helfer
      daten.gd                   Lader, Schema, Pruefsumme  (heute skripte/daten.gd)
      spielstand.gd  migration/migriere_1_nach_2.gd
      steam_spiegel.gd  einstellungen.gd  protokoll_logger.gd
    darstellung/                 3D-Bausteine
      karosserie.gd  fahrzeug_bauer.gd  hof_bauer.gd   (heute skripte/)
    ui/                          Bildschirme, Themes, Texte nur ueber tr()
      oberflaeche.gd  fahrzeugkarte.gd  tagesabschluss.gd
    szenen/                      .tscn + kleine Steuerskripte
      hof.tscn  hof.gd (Bild- und Messmodus)  hauptmenue.tscn
    texte/                       Uebersetzungen (CSV oder .po), aus Kanon-Schluesseln
    tests/
      laeufer.gd  test_*.gd  golden/  replays/  spielstaende/  bilder_referenz/
  docs/kapitel/04-Architektur.md  04a-Datenformate.md
```

Die heutigen Dateien bleiben bis zum Umbau unter `skripte/`; der Umzug ist ein eigener Schritt mit eigenem Test („Bildmodus liefert dieselbe `FERTIG`-Zeile“).

---

## 18. Bauplan in Stufen, abgestimmt auf M1 bis M6

| Meilenstein (KONZEPT §15) | Architektur-Arbeit | Fertig, wenn … |
|---|---|---|
| **M1 Regelkern** | Datenkopie mit Manifest; Kern-Grundgerüst (Zeit, Zufall SHA-256, Protokoll, Statistik, Trigger); Wirtschaft aus K1 nach GDScript; eigener Testläufer; Golden-Vektoren V8-Muster + K1; drei Replays; Kernreinheitsprüfung; Graubox an Kanon angleichen (G1–G3, G6) | alle Golden-Vektoren grün in Python und Godot; Replay-Prüfsummen gleich; Speichern/Laden/Weiterspielen gleich wie durchgespielt |
| **M2 Spielbarer Kern** | Spielstand mit Generationen, Prüfsumme, Autospeichern; Oberfläche liest Kern (G4, G5); Texte über `tr()` (G9); Fahrzeuge gebacken (G10); Messmodus; Bildvergleich; Lasttest | Hofübersicht ≤ 600 Draw Calls; Lasttest-Ziele eingehalten; kein Text ohne Schlüssel |
| **M3 Tiefe** | K2, K9, K10, K5 im Kern; Erfolgsbuch aus Triggern; erste Migration mit echtem alten Spielstand; Invariantenprüfung im Tagesabschluss; Loft verfeinert | 0 Sonderabfragen (Suche nach `Spiel.zustand` in Erfolgs-/Questcode leer); Migrationstest grün |
| **M4 Vertical Slice** | handgebaute Karosserien; Budget aus 10.3; GodotSteam-Spiegel mit Testkonto; Auto-Cloud im Backend; Fehlerberichte lokal; Release-Tor `validate_daten.py --streng` | Steam-Erfolge werden beim Laden nachgetragen; Messung auf Referenzrechner und Steam Deck im Ziel |
| **M5 Demo** | Demo-App-ID; Telemetrie nur lokal, Opt-in-Dialog (F17); Mod-Laden für Daten; Crash-Meldung beim Neustart | Absturzrate gemessen (Ziel < 1 je 20 Spielstunden) |
| **M6 Release** | Hauptversion einfrieren, nur Wartungsversionen; Spielstand-Migrationstest über alle Demo- und Beta-Stände | alle Tests, Messungen und das Release-Tor grün |

Nach M1 und M4 entscheidet der Inhaber nach Messwerten (KONZEPT §15).

---

## 19. Risiken und Gegenmaßnahmen

| Risiko | Wahrscheinlichkeit | Wirkung | Gegenmaßnahme |
|---|---|---|---|
| Python und GDScript rechnen verschieden (Rundung, Winkelfunktionen, Hash) | hoch | Golden-Vektoren rot, Misstrauen gegen die Wirtschaft | Cent-Ganzzahlen, Tabellen statt `cos`, SHA-256 auf beiden Seiten, ein Rundungsort (6.4, 7.3) |
| Logik sickert in die Oberfläche („nur schnell hier rechnen“) | hoch bei KI-Unterstützung | nicht testbar, Erfolge nicht nachtragbar | Kernreinheitsprüfung, Regel 5.3, Review-Frage „steht das im Kern?“ |
| Spielstand nach Update nicht ladbar | mittel | schlechte Bewertungen wie beim Vorbild (−26 Punkte im Release-Monat, R6 §4.2) | Schema + Migration + eingefrorene alte Spielstände als Tests (9.5) |
| Erfolg geht durch Fehler verloren | mittel | „am härtesten bestrafter Fehlertyp“ (R3 §2.3) | Nachtragen beim Laden aus der Historie (15.3) |
| Draw Calls explodieren mit mehr Fahrzeugen | **gemessen** (2.428 bei 22 Autos) | Ruckeln wie bei den Vorbildern | backen, Materialien teilen, MultiMesh, Budget als Test (10, 11) |
| Ereignisprotokoll wird zu groß | niedrig bis mittel | lange Ladezeiten | komprimieren, Lasttest, Verdichtung erst bei Bedarf (4.4) |
| Godot-Versionswechsel bricht etwas (z. B. JSON-Zahlen seit 4.4 immer `float` [Q11]) | mittel | stille Typfehler | Schema-Umwandlung im Lader, Hauptversion nach M4 einfrieren |
| GodotSteam veraltet oder Steam-API ändert sich | niedrig | Erfolge werden nicht gespiegelt | Spiegel ist optional, Kern unberührt; Nachtragen heilt später |
| Kanon wächst schneller als Code (heute 332 Ereignisse statt 238) | sicher | Code hinkt hinterher | generische Maschinen statt Einzelcode (5.3) |
| Fremde Kapitel liefern unvollständige Daten (z. B. 41 fehlende `name_en`) | sicher | Mischsprache | Warnung jetzt, Fehler im Release-Tor (8.4) |
| Einzelentwickler verliert Überblick | mittel | Stillstand | kleine Stufen, jeder Schritt mit Test und `FERTIG`-Zeile, dieses Kapitel als Karte |

---

## 20. Offene Punkte und was gegen andere Kapitel abzugleichen ist

1. **Gegen K1 abzugleichen:** Das Kapiteldokument `K1-Preise-und-Verkaeufe.md` lag am 2026-11-28 **nicht** vor; vorhanden waren `daten/preismodell.json` und `tools/preissim.py` (gelesen, nicht geändert). Offen: Saisonkurve als Tabelle (6.4), Hash BLAKE2b → SHA-256 (7.3), Rundungsregel der Differenzbesteuerung auf Cent (4.3), Monatslänge in `kalkulation.gd` (G6).
2. **Gegen K2 abzugleichen:** `verhandlungssim.py` nutzt ebenfalls BLAKE2b (7.3).
3. **Gegen K3/K8 abzugleichen:** `bereich` = `diagnose`/`historie` in `erfolge.json` und `betrieb.json` sind keine Kanon-IDs (8.4).
4. **Gegen K10 abzugleichen:** 41 fehlende englische Namen in `betrieb.json`; Höchstzahl gleichzeitiger Fahrzeuge für das Budget (10.3).
5. **Mods und Steam-Erfolge** (14): Steam-Spiegel aus bei zahlenändernden Mods? *Standardvorschlag: ja, aus.* Entscheidung des Inhabers.
6. **Steam-Cloud-Wurzeln** für gemeinsame Stände Windows/Steam Deck: vor M5 im Steamworks-Backend prüfen.
7. **macOS-Export**: Entscheidung zu M4.
8. **Kapitel 03 entsteht parallel:** `docs/kapitel/03-Bedienkonzept.md` und `daten/ui_texte.json` erschienen während dieser Arbeit. Die Sprachdatei ist der richtige Ort für G9 (Texte über Schlüssel); `ui_texte_beispiel.json` war ihr Vorläufer und ist entfernt.
10. **Rote Tests in fremden Kapiteln beim Gesamtlauf am 2026-11-28** (nicht von diesem Kapitel verursacht, nicht geändert): `test_kanon` meldet eine Ziffer in der Schnittstelle `inseratsniveau` und einen abweichenden Bereich der Statistik `belegung_mittel`; `test_validate_ui_texte` erwartet drei Schlüssel, die es in der neuen Sprachdatei nicht mehr gibt. Beides sieht nach laufender Arbeit an K1/K10 und Kapitel 03 aus.
9. **Messungen auf echter Hardware** fehlen: Alle fps- und ms-Ziele sind Platzhalter, bis der Referenzrechner gemessen ist.

---

## 21. Quellen (abgerufen am 2026-11-28)

| Nr | Inhalt | Fundstelle |
|---|---|---|
| Q1 | Godot 4.5 stabil (September 2025): Bildschirmleser-Unterstützung, Stencil-Puffer, Shader Baker, eigene Logger und Backtraces | https://godotengine.org/releases/4.5/ · https://itsfoss.com/news/godot-4-5-release/ |
| Q2 | Godot 4.6 (26.01.2026), Wartungsversionen bis 4.6.3 (Mai 2026); Godot 4.7 (Juni 2026), 4.7.1 (Juli), 4.7.2 (August 2026) | https://godotengine.org/releases/4.6/ · https://godotengine.org/article/maintenance-release-godot-4-6-3/ · https://godotengine.org/releases/4.7/ · https://godotengine.org/article/maintenance-release-godot-4-7-2/ |
| Q3 | GodotSteam GDExtension „4.4+“ in der Asset-Bibliothek, Version 4.19.1 / Steamworks SDK 1.64; Hinweis auf Codeberg | https://www.godotengine.org/asset-library/asset/2445 · https://codeberg.org/godotsteam/godotsteam |
| Q3b | GodotSteam-Anleitung Statistiken und Erfolge: automatische Synchronisierung ab 4.14, `setAchievement` + `storeStats` | https://godotsteam.pages.dev/tutorials/stats_achievements |
| Q4 | C#-Web-Export in stabilen Versionen nicht unterstützt, Prototyp auf der GodotCon Boston 2025 | https://godotengine.org/article/live-from-godotcon-boston-web-dotnet-prototype/ · https://forum.godotengine.org/t/is-there-an-update-on-exporting-c-projects-to-web/128821 |
| Q5 | Web-Export ohne Threads seit 4.3, empfohlen und Standard; keine Cross-Origin-Header nötig | https://godotengine.org/article/progress-report-web-export-in-4-3/ · https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html |
| Q6 | GUT und gdUnit4: headless, JUnit-XML; gdUnit4 v6 ab Godot 4.5 | https://github.com/bitwes/Gut · https://godot-gdunit-labs.github.io/gdUnit4/latest |
| Q7 | Threadsichere APIs: Szenenbaum nicht threadsicher, Aufbau außerhalb des Baums erlaubt, Mutex bei Größenänderung von Containern | https://docs.godotengine.org/en/4.5/tutorials/performance/thread_safe_apis.html |
| Q8 | Packs, Patches und Mods: `ProjectSettings.load_resource_pack`, Überschreiben, Warnung vor Schadcode | https://docs.godotengine.org/en/stable/tutorials/export/exporting_pcks.html |
| Q9 | Steam Cloud und Auto-Cloud: Pfade im Backend, Abgleich nach Spielende, Quoten, Wurzeln je Betriebssystem | https://partner.steamgames.com/doc/features/cloud |
| Q10 | MultiMesh: viele Instanzen in einem Draw Call, Sichtbarkeit nur als Ganzes | https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html |
| Q11 | JSON in Godot: Zahlen werden als `float` gelesen, seit 4.4 auch in Arrays | https://docs.godotengine.org/en/4.4/classes/class_json.html · https://forum.godotengine.org/t/can-someone-help-me-understand-why-json-is-handled-differently-in-4-4/110729 |
| Q12 | `Performance.get_monitor`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `TIME_PROCESS`; Aktualisierung bis 1 s verzögert, manche Monitore nur im Debug-Build | https://docs.godotengine.org/en/stable/classes/class_performance.html |
| – | Eigene Messung: Godot 4.5.1, `xvfb-run`, `--rendering-driver opengl3`, llvmpipe; Bildmodus und Messskript am 2026-11-28 | diese Umgebung |
| – | Vorbild Sicherung: `docs/BACKUP_AND_RESTORE.md` (MMORPG-Projekt), ADR-0014/0037 dort | Repository |
| – | Projektquellen: KONZEPT §10/§11/§15, ENTSCHEIDUNGEN-OFFEN F2–F4, F13, F16, F17, Kanon §6/§9–§14, K3 L12/L14, R3, R5, R6 | Repository |

Belegstärke: Q1, Q2, Q5, Q7, Q8, Q10, Q12 sind Herstellerdokumentation oder offizielle Ankündigungen. Q3 und Q3b sind Projektseiten von GodotSteam; die genaue aktuelle Version ist **nicht** gesichert. Q4 und Q11 stützen sich teilweise auf Forenbeiträge, die Richtung ist aber durch offizielle Seiten bestätigt. Q9 ist Valve-Dokumentation, die Detailseite zu Auto-Cloud wurde nicht vollständig gelesen.
