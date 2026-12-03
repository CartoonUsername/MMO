# Kapitel 05 – Kunst, Ton und Atmosphäre: die Stilbibel

**Stand:** 2026-11-28 · **Status:** VORSCHLAG (Claude). Nichts in diesem Kapitel ist vom Inhaber bestätigt. Alle Stunden und Euro sind **SCHÄTZUNGEN** ohne Messung, wo nicht anders vermerkt. · **Daten:** `daten/assets.json` · **Prüfung:** `tools/validate_assets.py`, `tools/test_validate_assets.py`

**Für wen.** Eine einzelne Person, die mit KI-Unterstützung und kleinem Budget ein Steam-Spiel baut. Jede Regel hier muss sich mit Blender, Godot, einem Mikrofon und einem Abend umsetzen lassen. Was Geld kostet, steht als **[KOSTENPFLICHTIG]** markiert da und ist **nie** gesetzt, sondern Option.

**Verbindlich darüber:** `docs/INHABER-VORGABEN.md`. Für dieses Kapitel besonders: V2 (Platzhalter-Optik, spielbarer Kern zuerst), V3 (Godot 4), V4 (erfundene Marken), V6 (Sog über Meisterschaft, nicht Glücksspiel), V8 (zwei Zahlen sichtbar). Offene Inhaberfragen werden hier nicht umentschieden: **F2 Perspektive ist offen**; dieses Kapitel baut auf dem Standard „Verwaltungsansicht A, Kamera so, dass B Hof zu Fuß später geht" auf und sagt in jedem Abschnitt, was sich bei B ändern würde.

**Bezüge.** 03 (Oberfläche, Rückmeldung §6, Barrierefreiheit §10), 04 (Architektur), 04a (Datenlandkarte), K2 (Stimmungsstufen als Körpersprache), K9 (Zustand je Baugruppe), K10 (Ausbaustufen, Gebäude, Werkstatt), R6 (Wettbewerber), R10 §L (Juice).

---

## 0. Kurzfassung

1. **Stil: „Modellhof"** – stilisierte 3D-Welt wie ein liebevoll gebautes Modell, weiche Kanten, warme Abendfarben, klare Silhouetten, keine Fotorealistik. Er wächst direkt aus dem vorhandenen Graubox-Hof und kostet am wenigsten pro Wiedererkennungswert (Abschnitt 2).
2. **Fahrzeuge: das Loft-Verfahren trägt bis M3 sicher und bis zum Release als Grundlage** – wenn es zu „Loft 2.0" wird (mehr Querschnittspunkte, Radhäuser, getrennte Baugruppen) und durch handgebaute Markenfronten, Hecks und Räder ergänzt wird. Für Kapselbild und Trailer werden sechs Leitmodelle von Hand verfeinert. Keine gekauften Autopakete, keine KI-Autos (Abschnitt 5).
3. **Zustand ohne Texturflut:** ein einziger Lackshader mit prozeduralem Schmutz, Rost, Kratzern und Ausbleichen, gesteuert je Baugruppe aus K9; Dellen über den Vertex-Shader (Abschnitt 6).
4. **Figuren sparsam:** im Hof kleine gesichtslose Figuren mit sechs Bewegungen; im Verkaufsgespräch 2D-Brustbilder aus einem Baukasten mit fünf Haltungen je Stimmungsstufe (Abschnitt 8).
5. **Ton:** selbst aufgenommene Handlungsgeräusche (Schlüssel, Unterschrift, Handschlag), Umgebung aus freien Bündeln, **keine Sprachausgabe**, nur wortlose Laute (Abschnitte 10–12).
6. **Musik:** bis M3 CC0-Platzhalter; danach Entscheidung des Inhabers zwischen Stock-Lizenz **[KOSTENPFLICHTIG]** und Auftrag **[KOSTENPFLICHTIG]**. KI-Musik nicht im Spiel (Abschnitt 11).
7. **Asset-Liste M1–M3:** 49 Einträge, gesetzt **647 Stunden, 0 Euro**; vier kostenpflichtige Optionen bis M4 summieren sich auf 4.100 Euro und sind nicht gesetzt (Abschnitt 16).
8. **Barrierefreiheit:** Textkontrast mindestens 4,5:1 maschinell geprüft (kleinster Wert heute 5,29:1), drei Farbmodi, nachweislich nötig: im Standardmodus trennen Grün und Rot bei Deuteranopie nur mit einem Farbabstand von 14,2 statt der geforderten 20 (Abschnitt 13).

---

## 1. Ausgangslage: was das Grundgerüst heute zeigt

### 1.1 Wie geprüft wurde

Am 2026-11-28 mit Godot 4.7.2 (Compatibility-Renderer, OpenGL 3) im virtuellen Bildschirm 1600 × 900 gerendert:

```
xvfb-run -a -s "-screen 0 1600x900x24" Godot_v4.7.2-stable_linux.x86_64 --rendering-driver opengl3 \
  --resolution 1600x900 --path Autohaus/godot -- --screenshots <scratchpad>/k05shots
```

Ergebnis: sieben Bilder (`ui-1-uebersicht` bis `ui-7-vogelperspektive`), Ausgabe `FERTIG Datenfehler=0 Fahrzeuge=22 Bestandswert=223350 Fixkosten/Monat=2160 noetige_Verkaeufe=4.4 ueber90Tage=2` (seit 2026-11-29: `kalkulation.gd` ist reine Anzeige und nimmt die Fixkosten des Hinterhofs je Marktmonat aus K1; vorher 12600 und 18.8 aus der alten Pauschale). Die Bilder liegen im Scratchpad und sind **nicht** eingecheckt; sie lassen sich mit demselben Befehl jederzeit neu erzeugen.

### 1.2 Was trägt

| Nr | Befund | Bedeutung für die Kunst |
|---|---|---|
| A1 | **Silhouetten lesen sich.** Kleinwagen, Limousine, SUV, Transporter, Coupé und Cabrio sind aus 20 Metern unterscheidbar, obwohl ein Wagenkörper nur rund 140 Dreiecke hat (9 Querschnitte × 8 Punkte). | Das Loft-Verfahren erzeugt die wichtigste Eigenschaft eines Spielautos: die Form auf einen Blick. |
| A2 | **Fensterband als dunkler Streifen.** | Liefert sofort „Auto" statt „Kiste"; Grundlage für getönte Scheiben mit Innenraumandeutung. |
| A3 | **Maße sind echt.** Stellplätze 2,50 × 5,00 m, Werkstatthöhe 4,60 m. | Die Welt hat stimmige Proportionen; Figuren und Gebäude können sich daran halten. |
| A4 | **Schatten und Nebel** sind an, Filmic-Tonemapping ist gesetzt. | Die Grundlage für Licht je Tageszeit ist da (`szenen/hof.gd` Zeile 53–85). |
| A5 | **Alles kommt aus JSON.** | Farben, Lichtwerte und Zustand lassen sich als Daten pflegen – passt zu 04a. |

### 1.3 Was fehlt oder stört

| Nr | Befund | Folge | Antwort in diesem Kapitel |
|---|---|---|---|
| B1 | **Der Hof schwebt im Leeren**: hellgrüne Fläche bis zum Horizont, keine Straße, keine Nachbarn. | Wirkt wie ein Testlabor, nicht wie ein Ort; auf Steam-Bildern nicht verkaufbar. | Umgebungskulisse (§7.4) |
| B2 | **Pastell- und Bonbonfarben** (Gelb, Rosa, Mint) und viele Weißtöne. | Spielzeughaft; echte Gebrauchtwagenhöfe sind grau, schwarz, weiß, silber mit einzelnen Farbtupfern. | Lackpalette nach Häufigkeit (§5.6) |
| B3 | **Kein sichtbarer Zustandsunterschied.** Der Mirell Fio mit Zustand 2 sieht aus der Übersicht aus wie ein Wagen mit Zustand 4; Schmutz wirkt nur als leichte Graufärbung. | Der Kern des Spiels (Zustand erkennen) ist unsichtbar. | Zustandsshader (§6) |
| B4 | **Flaches Mittagslicht**, keine Tageszeit. | Die Phasen Morgen/Tag/Abend (F4-Standard) haben keine Stimmung. | Licht je Tageszeit (§4.2) |
| B5 | **Gebäude sind leere Quader** ohne Fenster, Material oder Beschriftung, 3D-Beschriftungen („Werkstatt") sind bei 1600 × 900 unlesbar klein. | Gebäude erzählen nichts; Beschriftung im Raum funktioniert nicht. | Gebäudebaukasten (§7.2), Beschriftung nur in der Oberfläche |
| B6 | **Die Oberfläche verdeckt rund 60 Prozent des Bilds** (Liste links 535 px, Karte rechts 575 px bei 1600 px Breite). | Die 3D-Welt ist kaum zu sehen, wenn man arbeitet. | 03 F7 und §9 hier: einklappbare Leisten, Kamera rückt nach |
| B7 | **Harte Kanten überall**, alle Fahrzeuge im selben Glanz. | Wirkt wie Graubox – gewollt (Kommentar in `karosserie.gd`), für den Release aber zu roh. | Loft 2.0 mit Kantenwinkel (§5.3) |
| B8 | **Bauformen weichen vom Kanon ab.** Das Grundgerüst kennt `fliessheck`, `kasten`, `limousine`, `kombi`, `suv`, `coupe`, `cabrio`; der Kanon hat zehn Formen, darunter `schraegheck`, `kastenwagen`, `gelaendewagen`, `pritsche`, `hochdachkombi`. | Drei Kanon-Formen haben kein Profil, zwei heißen anders. | Asset `fahrzeug_profile_10_formen` |
| B9 | **Niemand ist da.** Keine Figur, kein Kunde, kein Mitarbeiter. | Der Inhaber nannte das Grundgerüst „sehr raw"; ein leerer Hof bestätigt das. | Figuren (§8) |
| B10 | **Kein einziger Ton.** Im Testlauf meldet Godot nur den Ersatz-Audiotreiber (virtueller Bildschirm ohne Soundkarte); es gibt auch keine Tondateien im Projekt. | Rückmeldung nach 03 §6 ist unmöglich. | Ton (§10) |

**Zur Frage des Inhabers „Charakter- oder Aufbauspiel?"** Die Kunst muss beides tragen: Der **Hof** ist das sichtbare Aufbauprotokoll (jede Ausbaustufe verändert das Bild, §7.3), die **Figur** zeigt sich über Gegenstände und Orte, die sie geprägt haben (Walters Werkzeugschrank, die Chronikwand im Büro), nicht über einen Avatar. Kein Angriff, keine Wartezeit-Uhren über Gebäuden: Bauzeiten zeigen sich als Baustelle mit Datum, nicht als Countdown mit Beschleunigen-Knopf.

---

## 2. Stilentscheidung

### 2.1 Was der Stil leisten muss

| Kriterium | Gewicht | Warum |
|---|---|---|
| Aufwand für eine Person | hoch | Einzelentwicklung mit KI-Hilfe; jede Stunde in Kunst fehlt im Regelkern. |
| Leistung | hoch | R6: 36 Prozent der Mitteilungen zu *Car For Sale Simulator* betreffen Abstürze, 20 Prozent die Leistung (F2-Beleg). Steam Deck soll laufen (03 §9.4). |
| Lesbarkeit von Zustand und Form | hoch | Das Spiel dreht sich um Erkennen: Zustand, Bauform, Marke, Standzeit. |
| Wiedererkennbarkeit | mittel | Auf einer Steam-Seite voller fotorealistischer Simulatoren muss das Bild in einer Sekunde anders aussehen. |
| Eignung für Kapselbilder | mittel | Das kleine Kapselbild ist 462 × 174 px, Steam erzeugt daraus 184 × 69 und 120 × 45; das Logo muss auch dort lesbar sein (Steamworks-Dokumentation „Store Graphical Assets", Abruf 2026-11-28). |
| Altern | mittel | Ein Stil, der nicht nach Realismus strebt, veraltet langsamer. |

### 2.2 Drei Richtungen

**Richtung A – „Modellhof" (stilisierte 3D-Welt).** Reduzierte Formen mit weichen Kanten, matte Farbflächen mit wenig Textur, warmes, gerichtetes Licht, leicht erhöhte Kamera wie über einem Modellbautisch. Die Autos sind erkennbare Typen, nicht Kopien echter Modelle. Vorbild in der Haltung, nicht im Aussehen: *Two Point Hospital*.

**Richtung B – „Realistisch reduziert" (PBR wie das Genre).** Physikalisch basierte Materialien, fotografische Texturen, realistische Proportionen – die Richtung von *Car Mechanic Simulator* und *Car For Sale Simulator*.

**Richtung C – „Flache Grafik" (2D oder 3D ohne Schatten, Symbolsprache).** Draufsicht oder Isometrie mit flachen Farben und starken Symbolen, ein Hof wie ein Plan. Vorbild: *Mini Motorways*.

### 2.3 Vergleich

| | A Modellhof | B Realistisch reduziert | C Flache Grafik |
|---|---|---|---|
| **Aufwand bis M3** (Schätzung) | rund 650 h; baut auf vorhandenem Code auf | 1.500 h und mehr: Texturen je Fahrzeug, Beleuchtung, Materialbibliothek; realistisch nur mit Kaufpaketen | rund 450 h; aber Neubau der Darstellung, das 3D-Grundgerüst wird größtenteils verworfen |
| **Leistung** | sehr gut: wenige Dreiecke, kaum Texturen, ein Shader | kritisch: genau das Problem der Vorbilder (R6) | bestens |
| **Lesbarkeit Zustand** | gut über Farbe, Glanz, Silhouette | sehr gut im Nahbild, schlecht aus der Übersicht | nur über Symbole; „Rost sehen" geht verloren |
| **Wiedererkennbarkeit** | hoch: hebt sich vom fotografischen Genre ab | niedrig: sieht aus wie die Konkurrenz, nur schlechter | sehr hoch |
| **Kapselbild** | gut: klare Silhouette, Abendlicht, Handschlag | mittel: braucht starke Nachbearbeitung | gut für Logo, schwach für „Auto-Gefühl" |
| **Altern** | gut | schlecht: Realismus wird an AAA gemessen | sehr gut |
| **Passt zu F2-Standard (A, später B)** | ja, auch zu Fuß tragfähig | ja | nein: Hof zu Fuß wäre ein zweites Spiel |
| **Risiko** | „wirkt wie Spielzeug" – Gegenmittel ist gedämpfte Palette (§4) | Erwartung „sieht schlechter aus als CMS" | F2-Gegenargument „wirkt weniger nach Auto" verschärft sich |

### 2.4 Belege aus erfolgreichen Titeln (Abruf aller Quellen: 2026-11-28)

| Titel | Stil | Ergebnis | Quelle |
|---|---|---|---|
| *Two Point Hospital* (2018) | stilisiertes 3D, von den Entwicklern als „intentionally 'naive', and almost very low-detail" beschrieben; bewusst gewählt, damit die Grafik nicht veraltet | mehr als 5 Millionen Spieler (Spieler, nicht Verkäufe; Datum der Meldung nicht ermittelt) | Game Developer, „How Two Point Studios carved its simulation game niche"; PCGamesInsider, „Two Point Hospital has hit 5m players" |
| *Mini Motorways* (2021) | minimalistisch, flach, Symbolsprache | Platz 1 der Steam-Topseller im Juli 2021; über 500.000 verkaufte Einheiten auf Steam laut Entwickler (VGChartz, Datum unklar) | VGChartz „Mini Motorways Sales Top 500,000 Units"; ThumbCulture, März 2022 |
| *Supermarket Simulator* (2024) | einfaches 3D mit schlichten Modellen, kein Fotorealismus | rund 2,1 Millionen Exemplare, 22,2 Millionen US-Dollar Umsatz (Schätzung GameDiscoverCo); Median des Untergenres 5.000–7.000 Exemplare | Game World Observer, 2024-07-02, nach GameDiscoverCo |
| *Car Mechanic Simulator 2018 / 2021* | fotorealistisch beworben | CMS 2021: 132.000 Exemplare zum Start (GameDiscoverCo); Schätzung später rund 839.000 auf Steam (Raijin, ungeprüft) | Game Developer / GameDiscoverCo „Data dive: inside a successful sequel launch"; raijin.gg |
| *Car For Sale Simulator 2023* | realistisch angestrebt | Nutzerkritik „graphics and animations are subpar … not matching the expectations set by promotional materials" | Gamebrain-Zusammenfassung der Nutzerbewertungen |

**Lesart.** Realismus funktioniert im Genre nur mit Studio-Umfang (PlayWay-Reihe). Wer ihn mit wenig Mitteln versucht, wird an der eigenen Werbung gemessen und verliert (*Car For Sale Simulator 2023*). Der größte Erfolg der jüngeren Jobsimulationen (*Supermarket Simulator*) kam mit schlichter Optik und klarer Spielschleife. *Two Point* zeigt, dass ein bewusst naiver Stil im Wirtschaftsgenre Millionen erreicht. Keiner dieser Belege beweist, dass Richtung A erfolgreich wird – sie zeigen nur, dass der Stil kein Hindernis ist und Richtung B ein Risiko.

### 2.5 Empfehlung: Richtung A „Modellhof"

**VORSCHLAG (Claude).** Begründung in einem Satz: A ist die einzige Richtung, die den vorhandenen Code weiterverwendet, auf dem Steam Deck läuft, sich vom Genre abhebt und „Auto" zeigt.

Was **Modellhof** bedeutet – fünf Sätze, die jede Grafikentscheidung bestehen muss:

1. **Form vor Fläche.** Was ein Ding ist, sagt die Silhouette; Farbe sagt, wie es ihm geht; Textur sagt fast nichts.
2. **Weich, nicht rund.** Kanten sind abgeschrägt (Fase 2–5 cm im Modellmaßstab 1:1), nicht glatt poliert und nicht scharf.
3. **Gedämpfte Welt, klare Akzente.** Die Welt bleibt in Grau-, Beige- und Grüntönen; Sättigung gehört Dingen, die Aufmerksamkeit verdienen: Preisschild, Lack eines frisch aufbereiteten Autos, Hofschild.
4. **Licht erzählt die Zeit.** Morgen kühl und klar, Tag neutral, Abend warm und lang – man erkennt die Phase am Bild, bevor man die Kopfleiste liest.
5. **Ehrliche Abnutzung.** Rost, Kratzer, Schmutz sind sichtbar und lesbar, nie eklig, nie grotesk; ein schlechtes Auto sieht müde aus, nicht verseucht.

---

## 3. Technische Stilregeln

| Regel | Wert (PLATZHALTER, Schätzung) | Begründung |
|---|---|---|
| Renderer | **Forward+** für Windows/Linux/Steam Deck; alles muss auch im **Compatibility**-Renderer lesbar bleiben | Web-Export und schwache Rechner nutzen Compatibility; Godot-Decals laufen nur in Forward+ und Mobile, nicht in Compatibility (Godot-Doku „Using decals", 4.5). Darum: Zustand über Shader, nicht über Decals. |
| Dreiecke je Fahrzeug | Übersicht ≤ 1.500, Nahansicht ≤ 6.000, Leitmodell ≤ 12.000 | 40 Autos auf dem Hof × 1.500 = 60.000; Puffer für Gebäude |
| Dreiecke je Szene | ≤ 350.000 | Steam Deck mit Reserve; vor M2 messen |
| Zeichenaufrufe | ≤ 600 | Fahrzeuge teilen Shader und Materialinstanzen |
| Texturen | eine gemeinsame Rauschtextur 512² für Schmutz und Rost, eine Palette 256 × 16 für Gebäude, sonst keine | „ohne Texturflut" |
| Kantenwinkel für weiche Normalen | 30° | Fasen wirken weich, Kanten bleiben lesbar |
| Maßstab | 1 Einheit = 1 Meter (wie heute) | 04, `hof.json` |
| Kamera | Standard 35–55° Neigung, 20–60 m Abstand, leichte Perspektive (Brennweite entsprechend 50–70 mm) | Modellbautisch-Gefühl; für B (zu Fuß) Augenhöhe 1,70 m ohne neue Assets, weil die Modelle von allen Seiten fertig sind |
| Beschriftung | nie als Text im 3D-Raum, außer Schilder mit großer Schrift (Hofschild) | Befund B5 |
| Bewegungsunschärfe | aus, nicht einmal Option | 03 §10, R10 §L Juice-Fehler 3 |

---

## 4. Farbe und Licht

### 4.1 Grundpalette der Welt

Alle Werte sind Zielwerte für die Albedo (vor Licht), PLATZHALTER aus eigener Abstimmung an Fotos (Asset `konzept_moodboard_fotos`).

| Marke | Hex | Verwendung |
|---|---|---|
| asphalt | `#55595E` | Hoffläche, leicht bläulich, damit Lacke davor stehen |
| asphalt_nass | `#3A3E44` | Regen, Glanz 0,15 → 0,55 |
| pflaster | `#8E8A82` | Ausstellungsfläche, Gehweg |
| markierung | `#E9E5D8` | Stellplatzlinien, nie reines Weiß |
| markierung_gelb | `#D9B44A` | Fahrgasse, Werkstattbereich |
| gras | `#7A9A58` | Randstreifen, Sommer |
| hecke | `#4F6B3E` | |
| klinker | `#8F6150` | Altgarage – die Herkunft der Familie Dornegg |
| putz | `#D8CFBE` | Büro, Nebengebäude |
| wellblech | `#8A949C` | Werkstatthalle |
| glas | `#2E3A44` mit 0,85 Deckkraft | Schauraum, Autoscheiben |
| holz | `#9A7B58` | Zaun, Wimpelstange |
| akzent_hof | `#C8432E` | Hofschild, Wimpel – die „Hausfarbe" des Hofs; später vom Spieler wählbar |

**Sättigungsregel.** Kein Flächenmaterial (Boden, Wand, Dach, Pflanzen im Sommer) über 45 Prozent Sättigung (HSV); alle Werte dieser Tabelle außer `markierung_gelb` und `akzent_hof` liegen bei höchstens 0,45 (eigene Rechnung). Ausnahmen: `akzent_hof`, Signalmarkierungen, Herbstlaub, Rost und Lacke. Damit bleibt das Auge auf den Autos.

### 4.2 Licht je Tageszeit

Die Tagesphasen folgen dem F4-Standard (Morgen, Tag, Abend; Wechsel auf Bestätigung). Die Nacht ist kein Spielabschnitt, sondern das Bild hinter dem Abendabschluss.

| Phase | Sonnenhöhe | Lichtfarbe | Energie Sonne / Umgebung | Himmel oben / Horizont | Nebel | Besonderes |
|---|---|---|---|---|---|---|
| **Morgen** | 15–20° aus Osten | `#FFE6C7` (≈ 4.500 K) | 1,0 / 0,7 | `#7FA6CF` / `#E7D9C6` | 0,004, kühl `#C9D3DC` | lange Schatten, Tau-Glanz auf Lack (+0,1 Glanz für 1 Spielstunde) |
| **Tag** | 45–55° aus Süden | `#FFF6EA` (≈ 5.800 K) | 1,25 / 0,9 | `#5C88BF` / `#BFCFDD` | 0,0015 | heutiger Stand des Grundgerüsts, nur wärmer |
| **Abend** | 6–10° aus Westen | `#FFB877` (≈ 3.200 K) | 0,9 / 0,45 | `#4A5E86` / `#F0A86A` | 0,003, warm `#E8B48A` | Laternen an, Schauraum-Innenlicht an, Gegenlichtkanten an Dächern |
| **Nacht** (Abschlussbild) | – | Mond `#9FB4D9` | 0,15 / 0,12 | `#141C2B` / `#2A3448` | 0,002 | Laternen `#FFC982` mit Lichtkegel, Glasfront leuchtet (K10 „Glasfront") |

**Übergang.** Beim Phasenwechsel blendet das Licht in 2 s über; mit „Bewegung reduzieren" (03 §10) springt es. Die Werte gehören als Daten in eine geplante Datei `daten/licht.json` (M2; noch nicht angelegt, in 04a nachzutragen).

**Lesbarkeit geht vor Stimmung.** Im Abendlicht muss der Zustandsunterschied zwischen Stufe 2 und Stufe 4 noch erkennbar sein. Prüfung in M2: Bildschirmfoto derselben zwei Autos bei allen vier Lichtern, Testpersonen sollen den schlechteren benennen.

### 4.3 Jahreszeiten

Die sichtbare Jahreszeit folgt dem **Kalender** (Spieltage), nicht der Marktzeit. **Achtung, bekannter Konflikt:** K1 rechnet die Saison im Kalender, Standkosten aber in Marktzeit (offener Befund „Winterlager"). Die Optik entscheidet diesen Konflikt nicht; sie zeigt nur, welche Jahreszeit der Kalender meldet, und hat keine Regelwirkung.

| Jahreszeit | Boden und Pflanzen | Licht | Lack und Autos | Ton (§10.1) |
|---|---|---|---|---|
| **Frühling** | Gras `#8DB065`, Hecke blühend (helle Punkte im Shader) | Tag wie oben | Pollen-Schleier: Schmutz +0,05 gelblich | Vögel dicht |
| **Sommer** | Gras `#9AA45A` (trockener), harte Schatten | Sonne +10° höher, Energie +10 % | Staub +0,05 | Grillen am Abend |
| **Herbst** | Laub `#B5652E` / `#C9993A` am Boden in Ecken und an Rädern, Bäume gefärbt | Sonne −10°, Nebel morgens ×3 | nasse Flecken, Laub auf Motorhauben langstehender Autos (Standzeit sichtbar!) | Regen, Wind |
| **Winter** | Schneeränder am Zaun und auf Dächern, nicht auf der Fahrfläche (geräumt); Gras `#7C8466` | Abend beginnt früher: Abendlicht schon im späten Tag | Salzschleier `#D9D6CC` an Schwellern, Schnee auf Dächern langstehender Autos | Wind, gedämpfte Stille, Schneeschieber |

**Der beste Gag ist kostenlos:** Laub und Schnee auf dem Dach eines Autos, das lange steht, machen die Standzeit (V8-Regel 1) **ohne Zahl** sichtbar. Die Menge folgt den Markttagen des Fahrzeugs.

---

## 5. Fahrzeuge

### 5.1 Was das Loft-Verfahren heute ist

`skripte/karosserie.gd` spannt ein Mesh über Querschnitte auf: neun Stützstellen entlang der Länge, je acht Punkte (unten, Schulter, Dachkante), harte Kanten, keine UVs. `profil_aus_massen` leitet die Stützstellen aus echten Maßen ab (Länge, Breite, Höhe, Radstand, A- und C-Säule). `fahrzeug_bauer.gd` setzt Fensterband, Schweller, Stoßfänger, Räder (Zylinder), Leuchten und Kennzeichen als einfache Körper dazu. Zustand steuert Schmutzfarbe und Glanz.

### 5.2 Kann es bis zum Release tragen?

| Anforderung | heute | mit Loft 2.0 | Grenze |
|---|---|---|---|
| Bauform erkennbar | ja (A1) | ja | – |
| Marke erkennbar (V4: acht erfundene Marken) | nein, alle Fronten gleich | ja, über austauschbare Front- und Heckteile | Teile müssen sich an jede Bauform anpassen (Skalierung entlang der Stützstellen) |
| Modell innerhalb der Marke erkennbar (64 Katalogmodelle) | nur über Maße | über Maße plus Teilevarianten plus Proportionen | zwei Modelle gleicher Klasse und Marke sehen sich ähnlich – **wie in der Wirklichkeit**; der Name steht in der Oberfläche |
| Radhäuser, Kotflügelwölbung | nein (Räder stehen neben einem Kasten) | ja, als eingezogene Ringpunkte über den Achsen | Ausschnitt ist angedeutet, nicht ausgeschnitten |
| Zustand je Baugruppe (K9) | nein | ja, wenn Haube, Türen, Klappe, Stoßfänger eigene Flächen sind | – |
| Nahansicht (Inspektion, Verhandlung) | grob | brauchbar mit Leitmodellen | Detail wie Türgriffe, Scheibenwischer nur als Teile |
| Kapselbild und Trailer | nein | **nein** – dafür sechs Leitmodelle von Hand (Asset `fahrzeug_leitmodelle_feinschliff`) | |
| Leistung | sehr gut | sehr gut (≤ 1.500 Dreiecke) | – |

**Antwort: Ja, als Grundlage – nein, als einziges Werkzeug.** Das Verfahren trägt die Masse (64 Modelle, beliebig viele Farb- und Zustandsvarianten, Mods über JSON), aber nicht das Schaufenster. Daraus folgt der Hybrid:

### 5.3 Empfohlener Weg: Hybrid „Loft plus Teile"

1. **Loft 2.0** (M2, 40 h): 14 statt 8 Punkte je Querschnitt (zusätzliche Punkte an Schweller, Gürtellinie, Dachkante), 12–14 Stützstellen, weiche Normalen mit 30° Kantenwinkel, Radhauspunkte über den Achsen, **getrennte Flächen** für Haube, Kotflügel, Türen, Klappe, Dach (je eine Oberfläche mit eigener Zustandsmaske), UV-Abwicklung entlang der Länge für den Shader.
2. **Profile für alle zehn Kanon-Formen** (M2, 18 h) und Umbenennung auf Kanon-IDs.
3. **Räder als Modellsatz** (M2, 12 h): ein Reifen, acht Felgen in Blender, je drei Detailstufen; Godots Zylinder entfallen.
4. **Markenteile** (M2 Fronten 28 h, M3 Hecks 20 h): je Marke Grill, Scheinwerfer, Zeichen und Leuchtenform als kleines Modell, das an der vordersten bzw. hintersten Stützstelle sitzt und mit deren Breite und Höhe skaliert. **Das ist die Wiedererkennung der Marken** und muss zu `01a-Namenspruefung` und `02a-Markenpruefung` passen: keine Form, die einen echten Grill nachbildet (die Niere, das Dreieck im Kreis, der Stern sind tabu).
5. **Leitmodelle** (M3, 48 h): sechs Fahrzeuge aus dem Loft nach Blender exportiert (Godot kann Meshes als glTF speichern) und von Hand verfeinert – Startauto, Familienkombi, Transporter, Sportwagen, Oldtimer, E-Auto. Sie dienen Kapselbild, Trailer und Nahansicht.

**Summe Fahrzeuge M2–M3:** 176 h (aus `assets.json`, `art = modell_fahrzeug` ohne vorhandenes Grundgerüst).

### 5.4 Die anderen Wege – geprüft und warum nicht

| Weg | Lizenz | Kosten | Bewertung |
|---|---|---|---|
| **Alle 64 Modelle von Hand in Blender** | eigen | 0 € | 64 × 10–15 h = 640–960 h (Schätzung). Bester Detailgrad, aber das ganze Kunstbudget allein für Autos. Nicht für eine Person. |
| **Kenney Car Kit** | CC0, kommerziell frei, Nennung freiwillig (kenney.nl, itch.io, Abruf 2026-11-28); Version 2.0 vom Mai 2024, rund 45 Modelle in glTF | 0 € | Spielzeugstil mit großen Rädern; passt nicht zu echten Maßen und Händlerwirklichkeit. **Gut als Platzhalter**, falls Loft 2.0 sich verzögert. |
| **Quaternius LowPoly Cars** | CC0 laut itch.io und OpenGameArt; ein Modell nur für Patreon-Unterstützer (Abruf 2026-11-28) | 0 € | Wenige Modelle, eigener Stil; nur als Requisiten (Kundenautos am Straßenrand). |
| **Synty POLYGON City Pack** **[KOSTENPFLICHTIG]** | Synty One Time Purchase Licence: für Spiele kommerziell nutzbar; generative KI, Weiterverkauf und Auftragsarbeit brauchen eine Sonderlizenz (Synty, Abruf 2026-11-28) | 19,99 USD laut Synty-Shop, Unity-Store zeitweise 10 USD (Abruf 2026-11-28) | Kantiger Stil, im Genre weit verbreitet (geringe Wiedererkennbarkeit). Höchstens für Straßenmöbel. Als Option `requisiten_synty_option` geführt, **nicht gesetzt**. |
| **KI-3D-Werkzeuge** (Meshy, Tripo) **[KOSTENPFLICHTIG für kommerzielle Nutzung ohne Nennung]** | Meshy: freier Tarif CC BY 4.0 (Nennung nötig), bezahlte Tarife privat mit voller kommerzieller Nutzung (Meshy-Doku „Pricing & Credits", Abruf 2026-11-28). Tripo: kommerziell nur in bezahlten Tarifen (Tripo-Hilfe, Abruf 2026-11-28) | Monatsabo, Preis vor Abschluss prüfen | **Für Fahrzeuge nein:** (1) Ein Text- oder Bildmodell neigt dazu, bekannte echte Autos nachzubilden – Verstoß gegen V4 und Risiko bei Design- und Markenrechten; (2) unsaubere Topologie verträgt sich nicht mit dem Zustandsshader je Baugruppe; (3) Steam verlangt Offenlegung (§15). **Für Kleinteile vielleicht:** Kanister, Werkzeugkoffer, Kaffeemaschine – Option `requisiten_ki3d_option`, nicht gesetzt. |
| **Fotogrammetrie echter Autos** | Rechte am Design des Herstellers | 0 € | Verstößt gegen V4. Ausgeschlossen. |

### 5.5 Detailstufen

| Stufe | Abstand | Inhalt |
|---|---|---|
| LOD0 | < 12 m | Loft 2.0 voll, Markenteile, Felgen mit Speichen, Innenraumandeutung (M3) |
| LOD1 | 12–40 m | Loft mit 8 Punkten, Markenteile vereinfacht, Felge als Scheibe |
| LOD2 | > 40 m | 6 Stützstellen, Räder als Achtecke, keine Teile |

Godot erzeugt LODs beim Import von glTF selbst; für Loft-Meshes setzt der Bauer die Stufen selbst (Daten statt Import).

### 5.6 Lackfarben

**Regel:** Der Hof muss aussehen wie ein deutscher Gebrauchtwagenhof – überwiegend Grau, Schwarz, Weiß und Silber, dazwischen Blau und Rot, selten Gelb oder Grün. Die genaue Verteilung soll aus der KBA-Statistik der Fahrzeugfarben kommen (Kraftfahrt-Bundesamt, Neuzulassungen nach Farbe); **die Zahlen sind noch nicht abgerufen** und vor M2 einzutragen. Bis dahin PLATZHALTER: Grau/Silber 40 %, Schwarz 22 %, Weiß 18 %, Blau 9 %, Rot 6 %, Sonstige 5 %.

Lackmaterial: Grundfarbe aus 24 Lacken (Uni, Metallic, Perleffekt als Glanz- und Flake-Parameter, keine Textur). Ausbleichen verschiebt Rot und Schwarz am stärksten (Shader §6). Seltene Farben sind Sammlerstücke (K3 Album) und sollen in der Übersicht leuchten – sie sind die einzige Stelle, an der Sättigung über 60 Prozent erlaubt ist.

### 5.7 Bauplan je Modell (AP113, gebaut 2026-12-03, Vorschlag Claude)

Umgesetzt ist Schritt 4 aus §5.3 in prozeduraler Form, ohne Blender-Teile. Jedes der 64 Katalogmodelle hat einen Bauplan in `daten/fahrzeug_formen.json`. Er entsteht nach Designerregeln, nicht frei:

| Ebene | Was sie festlegt | Beispiel |
|---|---|---|
| Grundtyp | Maße aus `fahrzeuge_graubox.json`, je Modell mal Faktor (Länge, Breite, Höhe, Radstand, Rad, Schulterlinie) in festen Grenzen | Kurant: Länge × 0,94, Rad × 0,92 |
| Epoche (Baujahr) | Scheinwerferform, Rückleuchten, Stoßfänger, Scheibenneigung, Nase | bis 1979 rund und Chrom, Achtziger rechteckig und schwarz, heute schmale Lichtleisten |
| Markengesicht | Grill, Rückleuchten, Felgen, Anbauten | Vorlander Leisten, Mirell Chromrahmen, Berghauer Gitter und Beplankung, Kaldra Schlitz, Nirako Trapez, Valtor hoher Rahmengrill, Torrek tiefer Lufteinlass, Nuvolt geschlossene Front mit Lichtband |
| Modell | wenige eigene Werte | Reserverad, Dachreling, Heckflügel, Zierleiste, schwarzes Dach, Nebelleuchten, Endrohre |

Dazu drei neue Bauformen: Pritsche mit Einzelkabine, Hochdachkombi, kastenförmiger Geländewagen. Keine Form bildet einen echten Grill nach (§5.3). Der Prüfer `validate_fahrzeug_formen.py` verlangt, dass zwei Modelle mit gleichem Grundtyp und gleicher Bauform sich in mindestens zwei Merkmalen unterscheiden, und dass jedes Ergebnis baubar ist (Überhang, Kabinenhöhe, Radlauf unter der Schulter). So trägt dasselbe Gerüst später bis zu 300 Modelle (V30). Ohne Bauplan baut `FahrzeugModell` wie am 2026-12-01.

---

## 6. Abnutzung und Zustand sichtbar machen

### 6.1 Grundsatz

**Ein Shader, keine Texturen je Auto.** Der Zustand jedes Fahrzeugs ist Zahl (K9: Bauteile und Zustandsstufen). Der Shader übersetzt diese Zahlen in Bild. So kostet ein neuer Zustand keine neue Datei, und 40 Autos teilen sich ein Material mit unterschiedlichen Parametern (Instanzuniforms).

### 6.2 Die Schichten

| Schicht | Steuergröße | Bildregel | Technik |
|---|---|---|---|
| **Schmutz** | Kanon-Bauteil `lack` und Aufbereitungsstand (K10 §4) | sammelt sich unten (Schweller, Radhäuser, Stoßfänger) und in Vertiefungen; Farbe je Jahreszeit (Staub, Pollen, Salz) | Höhenmaske aus Objekt-Y plus Rauschtextur 512² in Weltkoordinaten (triplanar) |
| **Ausbleichen** | Alter und Standzeit draußen | Dach, Haube, Kofferraum stärker; Rot wird rosa, Schwarz wird grau | Normalen-Y-Maske (nach oben gerichtete Flächen), Entsättigung plus Aufhellung |
| **Kratzer** | `karosserie`, `lack` | feine helle Linien an Türkanten, Stoßfängerecken, um Türgriffe | prozedurale gestreckte Rauschlinien, maskiert auf die Baugruppe |
| **Rost** | `karosserie`, Alter, Winterjahre | beginnt an Radläufen, Schwellern, Türunterkanten, Heckklappenkante; erst Punkte, dann Flecken mit Blasen | Kantenmaske (Krümmung aus Ringposition) × Rauschen, Farbe `#7A3B1E` → `#B5622E`, Rauheit hoch |
| **Dellen** | Schadensbild aus K9 | bis vier Stellen je Auto, Lichtreflex bricht dort | Vertex-Verschiebung plus Normalenstörung (Asset `shader_dellen`, M3) |
| **Glanz** | Aufbereitung, Politur | stumpf bis spiegelnd | Rauheit 0,85 → 0,15 |
| **Teile in anderem Ton** | getauschte Baugruppe (Unfallhinweis!) | leicht abweichender Farbton oder Glanz einer Tür | Farbversatz je Baugruppe ±2 Prozent – **Inspektionshinweis** nach R2 §20.4 („zwei vorab erkennbare Hinweise") |

### 6.3 Lesbarkeitsregeln

1. **Aus der Übersicht** (40 m) muss man Zustand 1–2 von 4–5 unterscheiden: über Glanz und Schmutz.
2. **Aus der Nähe** (Inspektion) erkennt man das *Warum*: Rost am Radlauf, Kratzer an der Tür, abweichender Farbton.
3. **Nie nur Farbe:** Für Farbsehschwäche bleiben Glanz (stumpf) und Muster (Rostpunkte, Kratzlinien) als zweites Merkmal.
4. **Kein Ekel:** keine Schimmel-, Blut- oder Müllbilder. Ein Auto in Stufe `nicht_fahrbereit` sieht verlassen aus (platter Reifen, Laub, Staub), nicht verwest.
5. **Die Aufbereitung ist sichtbar:** Nach K10-Paket „Komplett" ist der Glanz da, Kratzer bleiben (Smart Repair entfernt sie). So zeigt das Bild die Kosten-Nutzen-Entscheidung.

### 6.4 Was das kostet

Asset `shader_zustand` 24 h (M2) und `shader_dellen` 12 h (M3). Eine Rauschtextur, kein weiteres Bild. Zum Vergleich: Ein Texturansatz mit je drei Zustandsvarianten für 64 Modelle wären 192 Texturensätze.

### 6.5 Umgesetzt (AP114, gebaut 2026-12-03, Vorschlag Claude)

Gebaut ist §6.2 ohne Textur und ohne Decals im Lackshader `godot/shader/autolack.gdshader`; die Zahlen stehen in `daten/zustand_optik.json`, die Übersetzung macht `FahrzeugZustand` (Godot). Je Auto zwei Instanz-Werte (`instance uniform`), darum können Kopien eines Vorbilds (parkende Autos) verschieden alt aussehen, ohne eigenes Material.

| Schicht | Steuergröße im Spiel | so gebaut |
|---|---|---|
| Schmutz | Stufe `lack`, Standzeit auf dem Hof (+0,08 je 30 Markttage, höchstens +0,3), Aufbereitung | unten stärker, mit Rauschflecken; Aufbereitung `basis`/`standard`/`premium` mal 0,3/0,2/0,1 |
| Glanz | Stufe `lack`, Aufbereitung (+0,05/+0,15/+0,2) | Rauheit, Metall und Klarlack wie `FahrzeugModell.lackmaterial` |
| Ausbleichen | Alter (ab 8 Jahren, bis 0,55 mit 25 Jahren) plus Stufe `lack` | oben stärker, blasser und heller: Rot wird rosa |
| Kratzer | Stufe `lack` | feine helle Striche an den Seiten zwischen Schweller und Schulter und an den Stoßfängerecken; verblassen mit der Entfernung |
| Rost | Stufe `karosserie` × Alterskurve | Flecken an Radläufen, Schwellern und Heckkante, heller Blasenrand, Farbe `#7A3B1E` → `#B5622E`, matt |
| Dellen | Stufe `karosserie` (Stufe 3: 1, Stufe 4: 2, Stufe 5: 4) | Mulden an den Seiten, die Normale kippt, der Lichtreflex bricht (nur Normalen, keine Vertex-Verschiebung) |
| Reifen | Stufe `reifen` | Gummi grauer und rauer; Stufe 5 ein platter Reifen (nur stehende Modelle) |

Stufe 1 hat weder Kratzer noch Rost noch Dellen, die Aufbereitung lässt Kratzer und Rost stehen (§6.3 Regel 5). Wer kein Fahrzeug des Regelkerns ist, bekommt Stufe und Alter aus Gewichten: parkende Autos auch Stufe 5, fahrende nie (nicht fahrbereit). Ohne Zustandsdaten sind alle Schichten 0 und der Shader rechnet genau wie vorher. Prüfansicht `autostudio.tscn -- --zustand --auto-bilder <ordner>`, Montage `docs/bilder/grafik/ap114-zustand.png`.

**Bewusst noch nicht:** „Teile in anderem Ton" (verschwiegener Unfall) verriete verborgenes Wissen des Regelkerns vor der Sichtprüfung und gehört zu den Inspektionsregeln (K9, R2 §20.4); Laub und Jahreszeitfarbe des Schmutzes; platter Reifen an fahrbaren und kopierten parkenden Autos; das Fernmodell (ab 35–40 m) zeigt nur Schmutz, keine Instanz-Schichten. Folge für das Spiel: Verkäufer- und Probefahrtauto zeigen ihren Zustand jetzt schon vor der Sichtprüfung, so wie ein echtes Auto auf dem Hof.

---

## 7. Hof, Gebäude und Ausbaustufen

### 7.1 Der Hof als Modulbaukasten

Alles auf dem 1-m-Raster aus `hof.json`: Bodenkacheln (Asphalt, Pflaster, Schotter, Gras), Bordsteine, Markierungen, Rinnen. Flecken (Öl, Reifenspuren) über denselben Rauschshader wie die Autos, gesteuert durch Nutzung: Wo viel rangiert wird, wird der Boden dunkler. Asset `hof_bodenkit` 12 h.

### 7.2 Gebäude aus einem Wand- und Dachbaukasten

Wandsegmente 1 m und 3 m breit, je in Klinker, Putz, Wellblech, Glas; Tore (Rolltor, Sektionaltor), Fenster, Türen, drei Dachformen (Flach mit Attika, Pult, Satteldach für die Altgarage). Die Maße aus K10 §7.3 bestimmen die Zahl der Segmente – der Baukasten setzt die Gebäude aus Daten zusammen wie der Hofbauer heute die Quader. Innenansicht: Dach und Vorderwand blenden bei Kameranähe aus (Schnittmodell), damit man in Werkstatt und Schauraum sieht.

### 7.3 Ausbau als sichtbare Veränderung (Bezug K10 §7.2)

**Regel:** Keine Ausbaustufe ohne sichtbares Zeichen am Hof. R10 Regel 15 (viele kleine Stufen) wirkt nur, wenn man jede Stufe sieht.

| Stufe (K10) | sichtbare Veränderung | Asset |
|---|---|---|
| Achter Ausstellungsplatz (180 €, 1 Tag) | frische, hellere Markierung (`markierung` ohne Abnutzung), ein Auto mehr vorn | `ausbau_kleinstufen` |
| Hofschild an der Straße (900 €, 2 Tage) | 2 m breites Schild in `akzent_hof`, abends beleuchtet; zeigt den Hofnamen des Spielers | `ausbau_kleinstufen` |
| Aktenablage im Büro | durch das Bürofenster: Ordnerregal statt Schuhkarton | `ausbau_kleinstufen` |
| Teileregal | Regal hinter der Garage statt Teilehaufen | `ausbau_kleinstufen` |
| Werkstatthalle (70 Tage) | 70 Tage Baustelle: Bauzaun, Bodenplatte, Stahlgerüst, Wände, Tore – in fünf Bildstufen nach Baufortschritt | `baustelle_kit`, `gebaeude_werkstatthalle` |
| Schauraum (120 Tage) | Baustelle, dann Glasfront; abends Innenlicht | `gebaeude_schauraum` |
| Nachbargrundstück | der Zaun fällt, neuer Asphalt in frischerem Grau, alte Zaunpfosten-Stümpfe bleiben eine Woche | `hof_bodenkit` |
| Glasfront | Schauraum leuchtet abends auf die Straße – das Nachtbild (§4.2) | `gebaeude_schauraum` |
| Wartebereich | Sitzgruppe und Kaffeemaschine sichtbar, ein Auto weniger innen | `ausbau_kleinstufen` |
| Altgarage umgebaut | fünfte Hebebühne, **Walters Werkzeugschrank bleibt an der Wand** | `werkstatt_einrichtung` |

**Baustelle statt Countdown.** Eine Bauzeit wird als Baustelle mit Fortschrittsbild und Fertigstellungsdatum gezeigt, nie als Sanduhr mit Beschleunigen-Angebot (Leitplanke: keine Wartezeit gegen Geld).

**Vorher/Nachher.** 03 §6 verlangt beim Ausbau eine Überblendung am echten Hof (2 s, überspringbar). Technik: Bildschirmfoto vor der Änderung, Überblendung mit Wischkante.

### 7.4 Umgebung

Gegen Befund B1: eine Straße mit Gehweg und Laternen vor dem Hof, gegenüber eine Tankstelle als Andeutung, links und rechts Gewerbehallen als einfache Silhouetten (eine Farbe, keine Fenster), dahinter Bäume als Kulisse. Kein befahrbarer Raum, kein Verkehr außer gelegentlich einem vorbeifahrenden Auto (aus den Loft-Fahrzeugen). Asset `hof_umgebung_kulisse` 16 h, `hof_baeume_hecken` 4 h (Kenney Nature Kit, CC0).

---

## 8. Figuren und Kunden

### 8.1 Wie viel Darstellung brauchen sie wirklich?

Die Entscheidung im Spiel fällt im **Gespräch** (V9), und dort zählt Körpersprache: K2 und `verhandlung.json` definieren fünf Stimmungsstufen mit sichtbarer Anzeige („verschränkte Arme, kurze Antworten" bis „fragt nach dem Übergabetermin"). Im **Hof** dagegen zählt nur: Wer ist da, wo steht er, welches Auto interessiert ihn.

| Ort | Bedarf | Darstellung | Aufwand |
|---|---|---|---|
| Hof (Übersicht) | Anwesenheit, Ziel, Typ ungefähr | 3D-Figur ohne Gesicht, 1,60–1,90 m, Kleidungsfarbe nach Kundentyp, sechs Bewegungen: gehen, stehen, zeigen, Arme verschränken, nicken, Handschlag | `figur_kunde_grundkoerper` 14 h |
| Verkaufsgespräch | Stimmung, Persönlichkeit, Reaktion auf Argumente | **2D-Brustbild** aus Baukasten: 6 Kopfformen, 10 Frisuren, 8 Kleidungen, 5 Haltungen (eine je Stimmungsstufe), flache Vektorflächen im Modellhof-Ton | `portraet_baukasten_kunden` 36 h |
| Kanon-Personen (16) | wiedererkennbare Gesichter: Greta, Walter, Lena Dornegg usw. | eigene Brustbilder, drei Haltungen | `portraet_personen_16` 40 h |
| Mitarbeiter | Rolle erkennbar, Tätigkeit sichtbar | Grundkörper mit Arbeitskleidung, Haltungen „schrauben", „wischen", „telefonieren" | `figur_mitarbeiter_varianten` 14 h |

**Warum 2D im Gespräch.** Gesichtsanimation in 3D ist teuer und fällt schnell ins Unheimliche. Ein Brustbild mit fünf klaren Haltungen zeigt die Stimmung lauter als jede Mimik und ist mit einer Person machbar. Die Haltung wechselt mit einer kurzen Überblendung, wenn ein Argument wirkt – das ist der stärkste Juice des Spiels (03 §6, R10 Regel 21).

**Bei Perspektive B (zu Fuß)** reichen dieselben Hoffiguren; das Gespräch bleibt eine Szene mit Brustbild. Kein Mehraufwand außer Augenhöhen-Animationen (Kopf dreht zum Spieler), Schätzung 6 h.

### 8.2 Gestaltungsregeln für Figuren

1. **Keine Karikatur nach Herkunft, Alter oder Geschlecht.** Kundentypen unterscheiden sich durch Kleidung, Gegenstände (Kindersitz, Werkzeuggürtel, Aktenmappe) und Haltung, nie durch Gesichtsmerkmale, die Gruppen zuschreiben.
2. **Der Rückgabe-Trickser und der misstrauische Prüfer** sind Verhaltenstypen, keine Gesichter: Man erkennt sie am Verhalten im Gespräch (K2), nicht am Aussehen. Sonst wäre das Erkennen geschenkt.
3. **Vielfalt aus dem Baukasten:** 6 × 10 × 8 = 480 Kombinationen plus Hautton und Haarfarbe; Startwert aus dem Kunden-Seed (deterministisch).

### 8.3 Herkunft des Grundkörpers

Erste Wahl: ein CC0-Figurenpaket mit Animationen von Quaternius (quaternius.com). **Vor der Übernahme die Lizenz des konkreten Pakets auf der Anbieterseite prüfen**; die Asset-Liste führt das als Bedingung. Falls kein passendes CC0-Paket vorliegt: eigener Körper in Blender mit eigener Animation, Schätzung +16 h.

---

## 9. Oberflächenstil (Bezug 03)

03 legt Aufbau, Bildschirme und Rückmeldung fest. Die Kunst ergänzt nur das Aussehen.

| Element | Regel | Bezug |
|---|---|---|
| Grund | dunkle, fast deckende Panels `#0E131B` (93 %) und `#1A2129` – Werte aus `oberflaeche.gd` übernommen | 03 G6 |
| Schrift | **Inter** (SIL OFL 1.1) mit Ziffern fester Breite für alle Geldspalten; Einstellung „leicht lesbar" mit **Atkinson Hyperlegible** (OFL) | 03 §10 „Ziffern mit fester Breite" |
| Ecken | 6 px Radius, 1 px Rand in `#2A3440`; der Fokusrahmen 2 px in `akzent` | 03 F5 (Fokusführung) |
| Symbole | eine Strichstärke (1,5 px bei 24 px), runde Enden, einfarbig; jedes Symbol hat ein Wort daneben oder als Tooltip | 03 Ä3, Ä5 |
| Zahlen | Plus/Minus vor jedem Betrag, Handelsspanne in `positiv`, Kosten in `negativ`, „Bleibt übrig" in `text` – **ruhig, ohne Effekt** | V8, 03 §6 |
| Bewegung | Zahlen zählen in 0,4–0,8 s hoch, Panels gleiten 120 ms; nichts blinkt | 03 §6, R10 §L |
| Glücksspiel-Formsprache | verboten: keine Walzen, kein Aufdecken mit Trommelwirbel, kein Konfetti, kein Goldregen | 03 §6, R5 §5.3 |
| Leisten und 3D | Liste und Karte einklappbar; die Kamera rückt den gewählten Gegenstand in die freie Bildmitte | Befund B6 |
| Papier-Momente | Kaufvertrag, Gutachten, Fahrzeugakte als helles „Papier" `#F2EEE4` mit dunkler Schrift `#22262B` (Kontrast 13,1:1, eigene Rechnung mit dem Prüfer) – die einzigen hellen Flächen der Oberfläche | V9 (Belege), K9 |

**Die Farbmarken** stehen in `daten/assets.json` unter `ui_farben` (drei Modi) und werden vom Prüfer gemessen (§13).

---

## 10. Ton

### 10.1 Umgebung je Tageszeit und Jahreszeit

Ein Grundteppich je Phase, leise (−28 bis −22 LUFS als Zielbereich, Schätzung), mit zufällig gestreuten Einzelereignissen (Startwert aus dem Tages-Seed – deterministisch und wiederholbar).

| Phase | Teppich | Einzelereignisse (Abstand 8–40 s) |
|---|---|---|
| Morgen | Vögel, ferner Berufsverkehr, leichter Wind | Rolltor der Nachbarhalle, Lieferwagen, Kaffeemaschine im Büro |
| Tag | Gewerbegebiet: entfernte Maschinen, Verkehr gleichmäßig | Hupe weit weg, Flugzeug, Telefon im Büro, Schlagschrauber nebenan |
| Abend | Verkehr nimmt ab, Grillen (Sommer), Amsel | Laterne summt beim Einschalten, Schritte auf Kies |
| Nacht | fast still, ferner Zug | ein Hund, Wind am Zaun |

Jahreszeiten legen eine Schicht darüber: Frühling dichte Vögel, Sommer Grillen und Rasenmäher, Herbst Regen auf Blech und Laubrascheln, Winter Wind und gedämpfte Stille (Schnee schluckt Hall: weniger Nachhall im Mix).

**Kamera bestimmt Mischung:** In der Werkstatt-Ansicht kommen Werkstattgeräusche nach vorn, in der Übersicht die Straße. Bei Perspektive B ist das echte 3D-Positionierung; bei A reicht ein Überblenden zwischen drei Mischungen.

### 10.2 Rückmeldegeräusche

Rangfolge wie 03 §6: Verhandlung > Verkauf > Kauf > Reparatur > Erfolg > Pflicht. Jede hörbare Rückmeldung hat ein sichtbares Gegenstück.

| Ereignis | Klang | Varianten | Charakter | Herkunft |
|---|---|---|---|---|
| **Kauf** | Schlüsselbund aufnehmen, Türschlag | je 3 | dinglich, trocken | eigen (`ton_rueckmeldung_kern`) |
| **Argument wirkt** | kurzer warmer Ton, zwei Noten aufwärts | 3 Tonhöhen | musikalisch, in der Tonart der Musik | eigen (`ton_rueckmeldung_signale`) |
| **Argument verpufft** | gedämpfter Einzelton | 2 | nicht strafend | eigen |
| **Handschlag** | Hautkontakt, kurzes Klatschen, dumpf | 3 | menschlich, der Höhepunkt | eigen |
| **Verkauf** | Unterschrift (Kugelschreiber auf Papier), Schlüsselübergabe, **ein** Kassenklang (mechanische Registrierkasse, leise) – dann 1 s Stille | je 3 | Abschluss, nicht Jackpot | eigen |
| **Reparatur fertig** | Werkzeug ablegen, Motorstart | je 3 | Arbeit getan | eigen (`ton_werkstatt`) |
| **Mangel entdeckt** | Stift auf Papier, kurz | 3 | Notiz, kein Alarm | eigen |
| **Erfolg** | heller Ton, drei Noten | 1 je Seltenheitsstufe | warm, nie Fanfare | eigen |
| **Ausbau fertig** | kurzer Baustellenklang, dann Vogelgezwitscher | 2 | Ruhe nach Arbeit | eigen + frei |
| **Rückschlag** | tiefer kurzer Ton | 2 | ernst, kein Alarm | eigen |
| **Oberfläche** | Klick, Hover, Bestätigen, Fehler | je 2 | leise, unaufdringlich | CC0 Kenney Interface Sounds |

**Regeln.** Keine Münzregen, keine Spielautomaten-Klänge, kein steigender Ton bei wiederholtem Erfolg (Sucht-Formsprache, R5 §5.3). Lautheit: Rückmeldung 6–10 dB über dem Umgebungsteppich, nie darüber hinaus. Alle Geräusche ab dem fünften Mal kürzer, wenn die zugehörige Animation kürzer wird (03 §6).

### 10.3 Werkstattgeräusche

Schlagschrauber, Ratsche, Hebebühne hoch und runter, Kompressor, Reifenmontiermaschine, Hochdruckreiniger, Ozongerät, Motor kalt und warm. **Für die Probefahrt-Befunde (F3-Standard)** Motorgeräusche gesund und krank: Klackern (Ventiltrieb), Schleifen (Bremse), Heulen (Lager), Ruckeln (Getriebe) – je mindestens zwei Ausprägungen, damit Mängel **lernbar hörbar** sind (R2 §20.4: zwei vorab erkennbare Hinweise). Jeder hörbare Mangel bekommt ein Symbol im Befund (Barrierefreiheit).

**Aufnahme:** in einer befreundeten Werkstatt mit schriftlicher Einwilligung (Asset `ton_werkstatt`, 14 h). Gerät: Smartphone mit externem Mikrofon genügt für Nahaufnahmen; ein Handrekorder ist besser **[KOSTENPFLICHTIG, falls nicht vorhanden; Schätzung 100–200 €]** – nicht in der Asset-Liste, weil Werkzeug, nicht Asset.

### 10.4 Freie Tonquellen und ihre Bedingungen

| Quelle | Lizenz | Bedingungen | Verwendung |
|---|---|---|---|
| Sonniss GameAudioGDC-Bündel | lizenzfrei, kommerziell, jährlich neu (zuletzt GDC 2026 mit 7,47 GB laut Bedroom Producers Blog, 2026-03-16) | Rohdateien nicht weitergeben; seit dem Bündel 2024 **kein KI-Training** (GameFromScratch); Lizenz je Jahrgang ablegen | Umgebung, Werkstatt-Ergänzung |
| Kenney Audio | CC0 | keine | Oberfläche, Platzhalter |
| Freesound | gemischt: CC0, CC BY, CC BY-NC | **je Datei prüfen**; nur CC0 und CC BY, nie NC | Einzelstücke |
| Eigene Aufnahmen | eigen | Einwilligung der Mitwirkenden | alles Menschliche |

---

## 11. Musik

### 11.1 Konzept

**Feierabend-Funk mit Werkstattgefühl:** Gitarre mit wenig Verzerrung, E-Piano, Bass, gebürstetes Schlagzeug, gelegentlich Orgel; 80–100 Schläge je Minute; Dur mit Septakkorden. Leicht, nicht albern; erwachsen, nicht kühl. Instrumental.

| Situation | Musik |
|---|---|
| Morgen (Planung) | ruhig, wenige Instrumente, Raum für Gedanken |
| Tag (Hof, Werkstatt) | Grundschleife in drei Schichten (Rhythmus, Harmonie, Melodie); die Melodieschicht nur, wenn nichts zu entscheiden ist |
| **Verkaufsgespräch** | **keine Musik oder nur ein leiser Grundton** – das Gespräch ist die Musik; Stimmungswechsel klingen als Signal (§10.2) |
| Abend (Abschluss) | langsamer, wärmer, ein wiederkehrendes Motiv („Dornegg-Thema") |
| Ausbau fertig | 8 Takte mit dem Motiv, dann zurück |
| Menü | das Motiv vollständig |

Umfang bis zum Release: 20–30 Minuten Musik in Schichten (Schätzung). Lautheit unter dem Umgebungston einstellbar; Standard Musik 60 %, Umgebung 80 %, Effekte 90 %.

### 11.2 Lizenzwege

| Weg | Lizenz | Kosten | Wiedererkennbarkeit | Risiko | Wann |
|---|---|---|---|---|---|
| **CC0-Platzhalter** (OpenGameArt, Filter CC0) | CC0 | 0 € | niedrig | keins | **M2, gesetzt** (`musik_platzhalter_cc0`) |
| **CC BY** (z. B. Kevin MacLeod, incompetech.com) | CC BY (Version je Titel prüfen; Seiten nennen 3.0 und 4.0) | 0 €, Nennung Pflicht; nennungsfreie Lizenz gegen Gebühr | **sehr niedrig** – millionenfach in Videos und Spielen gehört | gering | nur Notlösung |
| **Eigene Musik** | eigen | 0 € plus Zeit | hoch | Können | wenn der Inhaber oder jemand aus seinem Umfeld komponiert – **Frage an den Inhaber** |
| **Stock-Lizenz** **[KOSTENPFLICHTIG]** | Einzellizenz je Spiel | Schätzung 240 € für 6–8 Stücke | mittel | Content-ID-Ansprüche gegen Streamer prüfen | Option `musik_stock_option` (M3) |
| **Auftragskomposition** **[KOSTENPFLICHTIG]** | Vertrag mit Rechteeinräumung | SCHÄTZUNG ohne Quelle 3.000 € für 20–30 min; Angebote einholen | sehr hoch | Vertrag | Option `musik_auftrag_option` (M4, nach Wunschlisten-Test) |
| **KI-Musik** (Text-zu-Musik-Dienste) | je Dienst, Rechtslage im Fluss | Abo | mittel | Offenlegung auf Steam (§15), unklare Rechte an Trainingsdaten | **nicht im Spiel**, auch nicht als Platzhalter (Gefahr, dass ein Platzhalter bleibt) |

**Vorschlag:** Bis M3 CC0-Platzhalter. Vor M4 entscheidet der Inhaber zwischen eigener Musik, Stock und Auftrag – das ist die erste Stelle, an der Geld sinnvoll ist, weil Musik in Trailer und Steam-Seite das Gefühl am stärksten trägt.

---

## 12. Sprache: vertont oder nicht?

**Vorschlag: nicht vertont.** Nur wortlose Laute („Hm", „Na ja", „Aha", Lachen, Seufzen) je Kundentyp.

| Grund | Erläuterung |
|---|---|
| **Gespräche sind Systeme, keine Drehbücher** | V9 verlangt ein Gespräch aus Einwänden, Belegen und Zugeständnissen. Die Sätze entstehen aus Bausteinen (K2) – Tausende Kombinationen. Vertonen hieße entweder Bausteinsätze mit hörbaren Schnitten oder ein Bruchteil der Vielfalt. |
| **Zwei Sprachen von Anfang an** | 03 §11: Deutsch und Englisch. Vertonung verdoppelt Aufnahme, Regie und Prüfung. |
| **Kosten** | Professionelle Sprecher **[KOSTENPFLICHTIG]** sind für eine Person mit kleinem Budget nicht drin; schlechte Laien-Vertonung schadet mehr als keine. |
| **KI-Stimmen** | technisch möglich, aber: Offenlegungspflicht auf Steam, Einwände vieler Spieler gegen KI-Stimmen, Rechte der Stimmen hinter den Modellen ungeklärt. **Nicht verwenden.** |
| **Lesen ist Teil des Spiels** | Wer verhandelt, will zurücklesen (03 §4.4 Bereich C). |
| **Barrierefreiheit** | ohne Sprachausgabe gibt es keine Untertitelpflicht; jede Information ist Text (03 §10). |

**Die Laute** nimmt der Inhaber mit sechs bis acht Mitwirkenden auf (Asset `ton_kundenlaute`, 10 h), mit schriftlicher Einwilligung für kommerzielle Nutzung. Drei Laute je Stimmung und Stimme, Tonhöhe leicht variiert. Sie unterstreichen die Haltung im Brustbild, ersetzen sie nicht.

**Option für später** (nicht gesetzt): Kanon-Personen bekommen in Schlüsselszenen der Hauptquest (K4) einzelne gesprochene Sätze – nur, wenn der Wunschlisten-Test das trägt.

---

## 13. Barrierefreiheit von Bild und Ton

### 13.1 Kontrast (maschinell geprüft)

`tools/validate_assets.py` rechnet für jede Textfarbe jedes Farbmodus gegen beide Panelgründe das Kontrastverhältnis nach WCAG 2.x und verlangt mindestens 4,5:1.

| Marke | Standard | auf `#0E131B` | auf `#1A2129` |
|---|---|---|---|
| text | `#E6EDF7` | 15,80 | 13,78 |
| text_leise | `#9EADBF` | 8,14 | 7,10 |
| akzent | `#4AA3FF` | 7,07 | 6,16 |
| positiv | `#6BD185` | 9,83 | 8,57 |
| negativ | `#F26661` | 6,07 | **5,29** (kleinster Wert) |
| warnung | `#F5D173` | 12,64 | 11,02 |
| hinweis | `#FAB347` | 10,29 | 8,97 |

Die Werte auf `#0E131B` decken sich mit der eigenen Messung in 03 G6 (15,8 / 8,2 / 6,1 / 7,1).

### 13.2 Farbsehschwäche (maschinell geprüft)

Der Prüfer simuliert Protanopie, Deuteranopie und Tritanopie nach **Machado, Oliveira und Fernandes (2009)**, Schweregrad 1,0, und verlangt für die Statuspaare (positiv/negativ, warnung/negativ, positiv/warnung) einen Farbabstand ΔE76 von mindestens 20 unter der Zielschwäche des jeweiligen Modus. Ergebnis 2026-11-28:

* **Standardmodus** positiv/negativ: Protan 29,6, **Deutan 14,2**, Tritan 110,7. Grün gegen Rot reicht für Deuteranopie nicht. Das ist kein Fehler des Standards, sondern der Beleg, dass die Modi nötig sind – und die Ampel trägt immer zusätzlich Form und Wort (03 Ä5).
* **Modus Rot-Grün** (positiv Blau `#5AB0FF`, negativ Orange `#FF9E3D`, Warnung Weiß): alle Paare über 20 für Protan und Deutan.
* **Modus Blau-Gelb** (positiv Türkis `#4FD6C4`, negativ Rot `#FF6B6B`, Akzent Rosa): alle Paare über 20 für Tritan.

Die Schwelle 20 ist eine eigene Festlegung (Schätzung, „deutlich unterscheidbar"); sie steht als Konstante im Prüfer und ist änderbar.

### 13.3 In der 3D-Welt

| Thema | Maßnahme |
|---|---|
| Zustand | Glanz und Muster zusätzlich zur Farbe (§6.3); Prüfhilfe-Modus „Zustand einfärben" (heute Taste Z) bleibt als Einstellung mit Farbmodus |
| Ausgewähltes Fahrzeug | Bodenrahmen plus Pfeil (heute vorhanden), Rahmen mit Muster statt nur Farbe |
| Lichtstimmung | Einstellung „gleichmäßiges Licht" hält das Tageslicht, Phasen nur in der Kopfleiste |
| Flackern | keine Lichtblitze, kein Flackern über 3 Hz (Laternen schalten weich ein) |
| Ton | jede hörbare Rückmeldung mit sichtbarem Gegenstück (03 §10); Motorgeräusch-Mängel mit Symbol; getrennte Regler für Musik, Umgebung, Effekte, Laute; Mono-Schalter |
| Schrift | Inter und Atkinson Hyperlegible; Größe 80–200 % (03 §10) |

---

## 14. Wiedererkennbarkeit und Steam-Kapselbilder

**Die Szene des Kapselbilds** (Vorschlag): Abendlicht von links, ein frisch aufbereitetes Leitmodell im Vordergrund, dahinter der Hof mit Hofschild in `akzent_hof`, zwei Brustbilder beim Handschlag als Ausschnitt. Der Titel liegt auf ruhigem Himmel.

| Regel | Begründung |
|---|---|
| Ein Auto, eine Geste, ein Titel | Das kleine Kapselbild (462 × 174, Steam verkleinert auf 120 × 45) erträgt nicht mehr. |
| Silhouette des Autos vor hellem Abendhimmel | Lesbar ohne Farbe – Test: Bild in Graustufen und auf 120 × 45 verkleinert, Titel und Auto müssen bleiben. |
| Keine Zahlen, keine Oberfläche | Steam-Regeln für Kapselbilder erlauben nur Spielgrafik, Titel und genehmigte Zusätze (Steamworks „Store Graphical Assets"; Wortlaut vor M4 prüfen). |
| Nicht wie die Konkurrenz | Die Vorbilder zeigen fotorealistische Autos vor Fotohimmel. Modellhof-Licht und Brustbilder unterscheiden das Bild in der Liste. |
| Ehrlich | Das Kapselbild zeigt Spielgrafik in bester Pose – nicht mehr. Kritik an *Car For Sale Simulator 2023* (§2.4): Werbung versprach mehr als das Spiel. |

Herstellung: Asset `steam_kapselbilder` (M4, 24 h) aus einer gestellten Szene in Godot oder Blender; eine gemalte Überarbeitung durch eine Illustratorin oder einen Illustrator ist Option `steam_kapsel_auftrag_option` **[KOSTENPFLICHTIG, SCHÄTZUNG 800 €, nicht gesetzt]**.

---

## 15. KI-Einsatz: wo, wo nicht, und was Steam verlangt

**Steam-Regel.** Seit Januar 2024 fragt Valve in der Inhaltsumfrage nach KI-Einsatz; im Januar 2026 wurde die Regel überarbeitet: Offenzulegen sind KI-erzeugte Inhalte, die Spieler zu sehen oder zu hören bekommen (vorgefertigt oder zur Laufzeit erzeugt); Entwicklungswerkzeuge wie Code-Assistenten fallen nicht darunter. Die Angabe erscheint auf der Shopseite unter „AI Generated Content Disclosure" (VGC, PC Gamer, GamingOnLinux, 2026-01; **Steamworks-Wortlaut vor Veröffentlichung prüfen**). Das KONZEPT (§ Preis) sieht die Offenlegung ohnehin vor.

| Einsatz | Erlaubt? | Bedingung |
|---|---|---|
| Code, Shader, Werkzeuge mit KI-Hilfe | ja | keine Offenlegung nötig (Entwicklungshilfe) |
| Konzeptskizzen, Moodboards | ja, als Option | nicht ausgeliefert, nicht nachgezeichnet, keine echten Marken im Prompt (`konzept_ki_skizzen`, `ki_ohne_auslieferung`) |
| Kleinteile in 3D | Option | bezahlter Tarif oder CC BY mit Nennung; Offenlegung; Asset trägt `steam_ki_offenlegung: true` |
| Fahrzeugmodelle | **nein** | V4-Risiko; der Prüfer warnt |
| Figuren, Porträts | **nein** | Wiedererkennbarkeit echter Personen, Stilnähe zu lebenden Künstlern |
| Musik | **nein** | §11 |
| Stimmen | **nein** | §12 |
| Texte im Spiel | nur als Entwurf, menschlich überarbeitet | gilt als Inhalt, wenn ausgeliefert – dann offenlegen |

Der Prüfer erzwingt: Jedes Asset mit Herkunft `ki` und `im_spiel: true` muss `steam_ki_offenlegung: true` tragen; jedes KI-Asset nennt sein Werkzeug.

---

## 16. Asset-Liste M1 bis M3 (mit Ausblick M4)

Quelle: `daten/assets.json`. Herkunft: eigen, ki, gekauft, cc0, frei (fremde freie Lizenz mit Bedingungen – **Ergänzung** zu den vier Werten der Aufgabe, weil OFL-Schriften und das Sonniss-Bündel weder CC0 noch gekauft sind). Stunden und Euro sind Schätzungen.

| MS | ID | Art | Herkunft | Lizenz | h | € | Status |
|---|---|---|---|---|---|---|---|
| M1 | `schrift_ui_inter` | schrift | frei | ofl_1_1 | 1,5 | 0 | geplant |
| M1 | `schrift_lesbar_atkinson` | schrift | frei | ofl_1_1 | 1 | 0 | geplant |
| M1 | `symbol_ampelformen` | symbol | eigen | eigen | 3 | 0 | geplant |
| M1 | `symbol_baugruppen_9` | symbol | eigen | eigen | 6 | 0 | geplant |
| M1 | `ui_farbmarken_theme` | ui_grafik | eigen | eigen | 4 | 0 | geplant |
| M1 | `ton_ui_klicks_kenney` | ton_effekt | cc0 | cc0_1_0 | 1,5 | 0 | geplant |
| M1 | `konzept_moodboard_fotos` | konzept | eigen | eigen | 3 | 0 | geplant |
| M1 | `fahrzeug_graubox_loft` | modell_fahrzeug | eigen | eigen | 0 | 0 | vorhanden |
| M2 | `fahrzeug_loft_v2` | modell_fahrzeug | eigen | eigen | 40 | 0 | geplant |
| M2 | `fahrzeug_profile_10_formen` | modell_fahrzeug | eigen | eigen | 18 | 0 | geplant |
| M2 | `fahrzeug_raeder_satz` | modell_fahrzeug | eigen | eigen | 12 | 0 | geplant |
| M2 | `fahrzeug_markenfronten_8` | modell_fahrzeug | eigen | eigen | 28 | 0 | geplant |
| M2 | `shader_zustand` | shader | eigen | eigen | 24 | 0 | geplant |
| M2 | `hof_bodenkit` | modell_hof | eigen | eigen | 12 | 0 | geplant |
| M2 | `hof_umgebung_kulisse` | modell_hof | eigen | eigen | 16 | 0 | geplant |
| M2 | `hof_baeume_hecken` | modell_hof | cc0 | cc0_1_0 | 4 | 0 | geplant |
| M2 | `gebaeude_altgarage` | modell_gebaeude | eigen | eigen | 10 | 0 | geplant |
| M2 | `gebaeude_buerocontainer` | modell_gebaeude | eigen | eigen | 6 | 0 | geplant |
| M2 | `hof_requisiten_start` | modell_requisite | eigen | eigen | 14 | 0 | geplant |
| M2 | `licht_tageszeiten` | licht | eigen | eigen | 10 | 0 | geplant |
| M2 | `figur_kunde_grundkoerper` | modell_figur | cc0 | cc0_1_0 | 14 | 0 | geplant |
| M2 | `portraet_baukasten_kunden` | bild_portraet | eigen | eigen | 36 | 0 | geplant |
| M2 | `ui_theme_panels` | ui_grafik | eigen | eigen | 20 | 0 | geplant |
| M2 | `ui_symbole_spiel` | symbol | eigen | eigen | 16 | 0 | geplant |
| M2 | `ton_rueckmeldung_kern` | ton_effekt | eigen | eigen | 10 | 0 | geplant |
| M2 | `ton_rueckmeldung_signale` | ton_effekt | eigen | eigen | 6 | 0 | geplant |
| M2 | `ton_umgebung_tag` | ton_umgebung | frei | sonniss_gdc | 8 | 0 | geplant |
| M2 | `musik_platzhalter_cc0` | musik | cc0 | cc0_1_0 | 3 | 0 | geplant |
| M2 | `konzept_ki_skizzen` | konzept | ki | ki_ohne_auslieferung | 4 | 0 | option |
| M3 | `shader_dellen` | shader | eigen | eigen | 12 | 0 | geplant |
| M3 | `fahrzeug_markenhecks_8` | modell_fahrzeug | eigen | eigen | 20 | 0 | geplant |
| M3 | `fahrzeug_innenraum_andeutung` | modell_fahrzeug | eigen | eigen | 10 | 0 | geplant |
| M3 | `fahrzeug_leitmodelle_feinschliff` | modell_fahrzeug | eigen | eigen | 48 | 0 | geplant |
| M3 | `ausbau_kleinstufen` | modell_requisite | eigen | eigen | 40 | 0 | geplant |
| M3 | `gebaeude_werkstatthalle` | modell_gebaeude | eigen | eigen | 16 | 0 | geplant |
| M3 | `gebaeude_schauraum` | modell_gebaeude | eigen | eigen | 18 | 0 | geplant |
| M3 | `gebaeude_anbau_buero_neben` | modell_gebaeude | eigen | eigen | 20 | 0 | geplant |
| M3 | `baustelle_kit` | modell_requisite | eigen | eigen | 8 | 0 | geplant |
| M3 | `werkstatt_einrichtung` | modell_requisite | eigen | eigen | 22 | 0 | geplant |
| M3 | `jahreszeiten_varianten` | licht | eigen | eigen | 14 | 0 | geplant |
| M3 | `wetter_partikel` | shader | eigen | eigen | 8 | 0 | geplant |
| M3 | `figur_mitarbeiter_varianten` | modell_figur | eigen | eigen | 14 | 0 | geplant |
| M3 | `portraet_personen_16` | bild_portraet | eigen | eigen | 40 | 0 | geplant |
| M3 | `ton_werkstatt` | ton_effekt | eigen | eigen | 14 | 0 | geplant |
| M3 | `ton_umgebung_jahreszeiten` | ton_umgebung | frei | sonniss_gdc | 6 | 0 | geplant |
| M3 | `ton_kundenlaute` | ton_stimme | eigen | eigen | 10 | 0 | geplant |
| M3 | `musik_stock_option` | musik | gekauft | musik_stock_einzel | 8 | 240 | option **[KOSTENPFLICHTIG]** |
| M3 | `requisiten_synty_option` | modell_requisite | gekauft | synty_einmalkauf | 6 | 20 | option **[KOSTENPFLICHTIG]** |
| M3 | `requisiten_ki3d_option` | modell_requisite | ki | ki_tarif_privat | 10 | 40 | option **[KOSTENPFLICHTIG]** |
| M4 | `steam_kapselbilder` | steam_grafik | eigen | eigen | 24 | 0 | geplant |
| M4 | `steam_trailer` | video | eigen | eigen | 30 | 0 | geplant |
| M4 | `steam_kapsel_auftrag_option` | steam_grafik | gekauft | auftrag_rechteuebertragung | 6 | 800 | option **[KOSTENPFLICHTIG]** |
| M4 | `musik_auftrag_option` | musik | gekauft | auftrag_rechteuebertragung | 10 | 3000 | option **[KOSTENPFLICHTIG]** |

### 16.1 Summen (vom Prüfer gerechnet, 2026-11-28)

| Meilenstein | gesetzt | Stunden | Euro | mit Optionen | Stunden | Euro | Budget (Vorschlag) |
|---|---|---|---|---|---|---|---|
| M1 | 8 | 20,0 | 0 | 8 | 20,0 | 0 | 20 h, 0 € |
| M2 | 20 | 307,0 | 0 | 21 | 311,0 | 0 | 380 h, 0 € |
| M3 | 17 | 320,0 | 0 | 20 | 344,0 | 300 | 420 h, 0 € |
| **M1–M3** | **45** | **647,0** | **0** | **49** | **675,0** | **300** | |
| M4 (Ausblick) | 2 | 54,0 | 0 | 4 | 70,0 | 3.800 | 120 h, 0 € |

**Einordnung.** 647 Stunden sind bei 15 Stunden Kunstarbeit je Woche rund zehn Monate. Das ist viel für eine Person und der Hauptgrund, warum Richtung B ausscheidet. Die größten Posten: Fahrzeuge 176 h, Porträts 76 h, Gebäude 70 h, Ausbau-Requisiten 70 h. **Erste Kürzung, falls nötig:** Leitmodelle auf drei (−24 h), Personenporträts mit zwei statt drei Haltungen (−13 h), Jahreszeiten nur Sommer und Winter (−7 h).

**Budget 0 € bis M3 ist Absicht** (VORSCHLAG): Geld fließt erst nach dem Wunschlisten-Test in M4 (KONZEPT §15), dann zuerst in Musik und Kapselbild, weil beide auf der Steam-Seite wirken.

---

## 17. Werkzeuge – kostenlos und kostenpflichtig

| Werkzeug | Zweck | Kosten | Status |
|---|---|---|---|
| Godot 4 | Engine | kostenlos (MIT) | gesetzt (V3) |
| Blender | Modelle, Leitmodelle, Räder, Markenteile | kostenlos (GPL; erzeugte Modelle gehören dem Urheber) | Vorschlag |
| Inkscape oder Krita | Symbole, Brustbilder | kostenlos | Vorschlag |
| Audacity oder Ardour | Tonschnitt | kostenlos | Vorschlag |
| Smartphone mit Mikrofon | Aufnahmen | vorhanden (Annahme) | Vorschlag |
| Handrekorder | bessere Aufnahmen | **[KOSTENPFLICHTIG]** Schätzung 100–200 € | Option, nicht gesetzt |
| Meshy oder Tripo | KI-3D für Kleinteile | **[KOSTENPFLICHTIG]** Abo, Preis vor Abschluss prüfen | Option, nicht gesetzt |
| Synty-Pakete | Straßenmöbel | **[KOSTENPFLICHTIG]** 19,99 USD je Paket | Option, nicht gesetzt |
| Stock-Musik | Musik | **[KOSTENPFLICHTIG]** Schätzung 240 € | Option, nicht gesetzt |
| Auftrag Musik / Kapselbild | Musik, Kapselbild | **[KOSTENPFLICHTIG]** Schätzung 3.000 € / 800 € | Option, nicht gesetzt |

Der Prüfer verhindert, dass eine kostenpflichtige Zeile ohne Freigabe des Inhabers (`freigabe_inhaber` mit Datum) einen anderen Status als `option` bekommt.

---

## 18. Offene Punkte und Widersprüche

| Nr | Punkt | Wer entscheidet | Bis |
|---|---|---|---|
| O1 | **Stilrichtung A „Modellhof"** bestätigen oder ablehnen | Inhaber | vor M2 |
| O2 | **F2 Perspektive** bleibt offen; dieses Kapitel ist für A gebaut und für B vorbereitet (Modelle von allen Seiten fertig, Figuren mit Augenhöhe). Bei C (offene Welt) wäre die Asset-Liste neu zu schätzen. | Inhaber | Ende M1 |
| O3 | **Musikweg:** eigene Musik möglich? Sonst Stock oder Auftrag | Inhaber | vor M4 |
| O4 | **Hausfarbe des Hofs** (`akzent_hof` Rot) fest oder vom Spieler wählbar | Inhaber / 03 | M2 |
| O5 | **Winterlager-Konflikt** (K1): Optik folgt dem Kalender und hat keine Regelwirkung; die Regel selbst entscheidet K1 | K1 | offen |
| O6 | **KBA-Farbstatistik** abrufen und Lackverteilung ersetzen | Claude | vor M2 |
| O7 | **Bauform-Namen** im Grundgerüst (`fliessheck`, `kasten`) auf Kanon-IDs umstellen – betrifft `godot/daten/fahrzeuge_graubox.json` und `karosserie.gd`, nicht dieses Kapitel | 04 / M1 | M1 |
| O8 | **Herkunftswert `frei`** ergänzt die vier Werte der Aufgabe (eigen, ki, gekauft, cc0) – bestätigen oder auf `cc0`/`gekauft` zurückführen | Inhaber | M1 |
| O9 | **`daten/licht.json`** ist geplant, aber noch nicht angelegt und noch nicht in 04a eingetragen | 04a | M2 |
| O10 | **Godot-Bildschirmleser** (03 §10): unverändert offen | 03 | M2 |
| O11 | **CC0-Status der Quaternius-Figuren** je Paket prüfen | Claude | vor Übernahme |
| O12 | **README des Grundgerüsts** nennt Godot 4.5; geprüft wurde mit 4.7.2 ohne Fehler | 04 | M1 |

---

## 19. Prüfung: was wirklich gelaufen ist (2026-11-28)

| Schritt | Befehl | Ergebnis |
|---|---|---|
| Bildschirmfotos | Godot 4.7.2, `--screenshots` (§1.1) | 7 Bilder, `FERTIG Datenfehler=0 Fahrzeuge=22 …` |
| Asset-Prüfer | `python3 tools/validate_assets.py` | `IN ORDNUNG: 0 Fehler, 0 Warnungen, 8 Hinweise (53 Assets)`; der erste Lauf fand einen echten Fehler (fehlende Namensnennung bei `musik_auftrag_option`), behoben |
| Tests | `python3 tools/test_validate_assets.py` | 45 Tests, OK |
| Kanon | `python3 tools/kanon_check.py` | `IN ORDNUNG: keine Fehler gefunden.` |
| Alle Daten | `python3 tools/validate_daten.py` | `IN ORDNUNG: 0 Fehler, 52 Warnungen, 5 Hinweise (29 Dateien geprueft, 2 geplante Dateien fehlen noch)`; `assets.json` wird gelesen und als „steht nicht in der Landkarte" gemeldet (Hinweis) – Eintrag in `LANDKARTE` und 04a steht aus (gehört nicht zu den Dateien dieser Aufgabe) |
| Gesamte Testsuite | `cd tools && python3 -m unittest discover -s . -t .` | 1.273 Tests, 1 Fehlschlag: `test_validate_daten.TestLandkarteNeu.test_jede_landkartendatei_steht_in_04a` – `sog.json` (K8) fehlt in 04a; vorbestehend, nicht durch dieses Kapitel verursacht |

Dieses Kapitel legt **keine** Kanon-Ergänzungen an: Es führt keine Ereignisse, Statistiken, Personen oder Orte ein. Asset-IDs sind eine eigene Liste in `assets.json`.

---

## 20. Quellen (alle abgerufen 2026-11-28)

**Genre und Stil**
* Game Developer: „How Two Point Studios carved its simulation game niche" – gamedeveloper.com/business/how-two-point-studios-carved-its-simulation-game-niche
* PCGamesInsider: „Two Point Hospital has hit 5m players" – pcgamesinsider.biz/news/73074/two-point-hospital-has-hit-5m-players/
* VGChartz: „Mini Motorways Sales Top 500,000 Units" – vgchartz.com/article/451807/
* ThumbCulture, 2022-03-11 (Mini Motorways, Downloads)
* Game World Observer, 2024-07-02: „Simulator games trend …" (GameDiscoverCo-Zahlen zu *Supermarket Simulator*)
* Game Developer / GameDiscoverCo: „Data dive: inside a successful sequel launch" (*Car Mechanic Simulator 2021*)
* raijin.gg: Car Mechanic Simulator 2021 (Schätzung, ungeprüft)
* Gamebrain: Zusammenfassung Nutzerbewertungen *Car For Sale Simulator 2023*

**Lizenzen und Werkzeuge**
* Kenney Car Kit – kenney.nl/assets/car-kit; kenney-assets.itch.io/car-kit (CC0)
* Quaternius LowPoly Cars – quaternius.itch.io/lowpoly-cars (CC0)
* Synty POLYGON City Pack – syntystore.com/products/polygon-city-pack; Lizenz syntystore.com/pages/one-time-purchase-licence
* Meshy „Pricing & Credits" – docs.meshy.ai/pricing; Meshy-Hilfe „Can I use my generated assets for commercial projects"
* Tripo „How to Use Tripo Models Commercially" – tripo3d.ai/help
* Sonniss GDC-Lizenz – sonniss.com/gdc-bundle-license; Bedroom Producers Blog 2026-03-16 (GDC 2026); GameFromScratch (KI-Trainingsverbot 2024)
* Incompetech FAQ – incompetech.com/music/royalty-free/faq.html
* SIL Open Font License – openfontlicense.org

**Plattform und Technik**
* Steamworks „Store Graphical Assets" – partner.steamgames.com/doc/store/assets/standard
* Steam KI-Offenlegung: VGC „Valve has significantly rewritten Steam's rules …" (2026-01); PC Gamer; GamingOnLinux 2026-01
* Godot-Dokumentation „Using decals" (4.5) – docs.godotengine.org/en/4.5/tutorials/3d/using_decals.html
* Machado, G. M.; Oliveira, M. M.; Fernandes, L. A. F. (2009): „A Physiologically-based Model for Simulation of Color Vision Deficiency", IEEE TVCG 15(6)
* W3C WCAG 2.x, Kontrastverhältnis (Erfolgskriterium 1.4.3)

**Projektintern:** INHABER-VORGABEN V2–V9, ENTSCHEIDUNGEN-OFFEN F2–F4, KONZEPT §8 und §15, Kapitel 03, 04a, K1, K2, K9, K10, R2 §20.4, R5 §5.3, R6 §5 und §7, R10 §L.
