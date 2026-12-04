# 05c · Vertikalscheibe des Hofs – Phase A: Analyse vor dem Bau

**Vorschlag (Claude), 2026-12-03.** Grundlage: Vorgabe **V31** des Inhabers („aktuell sieht es aus wie ein 25 jahre altes spiel ohne grafik“, `docs/INHABER-VORGABEN.md`). Dieses Kapitel ändert nichts am Spiel. Es hält fest, was die Bilder zeigen, was der Code wirklich tut, woran gute Steam-Simulationen gemessen werden, was der Inhaber auf seinem Mac aufnehmen soll, und welche fünf Pakete daraus folgen. Nachtrag vom selben Tag: Der Inhaber hat erlaubt, alles ohne weitere Rückfrage durchzuziehen; die offenen Entscheidungen in §8 sind deshalb als „Vorschlag (Claude, autorisiert)“ entschieden, bleiben aber jederzeit änderbar.

Bezug: `05-Kunst-und-Ton.md` (Stil „Modellhof“, Budgets §3, Licht §4.2, Fahrzeuge §5–6, Hof §7, Figuren §8), `04-Architektur.md` §10–11, `06-Produktion-und-Veroeffentlichung.md`.

## 0. Kurzfassung

1. **Der Satz des Inhabers stimmt.** Gesamtnote der Container-Bilder: **3 bis 4 von 10**. Nur das Licht liegt über 5 (Abendsonne, lange Schatten, Seespiegelung).
2. **Vier Ursachen, alle belegt:** (a) kein einziges Texturbild im Projekt, alle Flächen sind Einfarbflächen mit ein bis zwei Oktaven weichem Rauschen; (b) Umgebungslicht ist eine feste Farbe, keine Himmels- oder Bounce-Beleuchtung, keine globale Beleuchtung, Schattenseiten werden grau; (c) Gebäude sind Quader, Figuren sind Kästen und Kugeln, Baumkronen Kugelklumpen, alle Kanten hart; (d) der Hof selbst, den die Vertikalscheibe zeigen soll, hat die schwächsten Gebäude des Projekts: einfarbige Quader ohne den Fassaden-Shader der Welt.
3. **Oberfläche verstärkt den Eindruck:** fünf Textzeilen ohne Rahmen oben links, Ortsnamen schweben als 3D-Text im Himmel und überlappen das HUD, und im Hauptspiel sieht der Spieler sein Autohaus nie als Bild, nur als Tabelle.
4. **Vermutungen:** V1, V2, V5, V6, V11 bestätigt; V3, V4, V7, V9, V10 teilweise; V8 siehe §3 (19:35-Bilder).
5. **Vergleich:** Tiny Glade, Dorfromantik, Parkitect, Car Dealer Simulator und Car Mechanic Simulator 2021 wirken modern durch weiches indirektes Licht, Kontaktschatten, Materialien mit Mikrostruktur oder bewusst flache Farben mit gebackener Verschattung, runde Silhouetten und ein Bild ohne Textwüste. Nichts davon braucht Fotorealismus.
6. **Plan:** fünf Pakete, 0 €, zusammen etwa 15 bis 20 Arbeitstage (§7). Paket 1 (Licht und Himmel) liefert in ein bis zwei Tagen das erste Vorher/Nachher-Bild.

## 1. Wie geprüft wurde

### 1.1 Bildläufe im Container (2026-12-03, Godot 4.7.2, 1600×900)

Alle Bilder entstanden nacheinander, nie zwei Godot-Prozesse zugleich, mit `xvfb-run … --rendering-driver opengl3`. Das ist der **Compatibility-Renderer in Software-Rendering**. Er kennt weder SSIL noch SDFGI, VoxelGI, Decals, SMAA oder FSR (Godot-Doku, Tabelle „Renderers“, über Context7 geprüft). Auf dem Mac des Inhabers läuft das Spiel in **Forward+ (Metal)**. Aus den Phase-A-Bildern lässt sich deshalb **nichts über Forward+ sagen**; die Aufnahmeliste in §6 holt genau diese Bilder nach.

Korrektur beim Abschluss von Phase A: Im Container liegt zusätzlich **lavapipe** (Mesas Vulkan in Software, `/opt/lavapipe/lvp_icd.json`); R13 und AP64 haben damit schon Forward+-Prüfbilder mit `--rendering-driver vulkan` erzeugt. Ab Paket 1 entstehen Vorher/Nachher-Bilder deshalb **in beiden Renderern**: Compatibility über `opengl3`, Forward+ über lavapipe. Das ist langsam und keine Grafikkarte: Bildinhalt ja, Bildrate nein. Die Mac-Liste in §6 bleibt für Metal, Bildrate und das Urteil des Inhabers nötig.

Was trotzdem in beiden Renderern gleich ist und deshalb gültig bleibt: Geometrie (Quader, Kugeln, Kanten), fehlende Texturen, Farbgebung, Sonnenstand, Nebelwerte, HUD-Aufbau, Label3D-Schilder, Uhr.

| Lauf | Befehl (Kurzform) | Ergebnis |
|---|---|---|
| Hauptspiel | `pruefe.sh bilder` → `spiel.tscn --spiel-bilder` | 28 Bilder `spiel-1…28` |
| Welt Tag | `pruefe.sh bilder` (120-s-Deckel) | `welt-1-hof`, `welt-2-karte`; Rest kam nicht (ROT WELT-FERTIG kam nicht) |
| Welt Tag voll | `welt.tscn -- --welt-bilder` (ohne Deckel, Nachlauf) | siehe §2.5 |
| Modelle | `autostudio.tscn -- --modelle --auto-bilder` | 21 Bilder, alle Marken |
| Zustand | `autostudio.tscn -- --zustand --auto-bilder` | 5 Bilder |
| Studio | `autostudio.tscn -- --auto-bilder` | 3 Bilder |
| Hof (alte Szene) | `hof.tscn -- --screenshots` | 8 Bilder `ui-1…8` |
| Welt 18:30 | `welt.tscn -- --uhr 1110 --welt-bilder` | 17 Bilder, Lauf nach 900 s abgebrochen (Software-Rendering), Messzeile verloren |
| Welt 19:35 | `welt.tscn -- --uhr 1175 --welt-bilder` | siehe §3 (V8) |
| Figur, Laufen, Verkäufer | `charakter.tscn -- --charakter-bilder`, `welt.tscn -- --lauf-bilder`, `--verkaeufer-bilder` | siehe §2.4 |

Fehlerzeilen in den Läufen: je eine `ERR_CANT_OPEN` (Einstellungsdatei unter `user://` im Container), sonst keine Skriptfehler.

### 1.2 Code-Lesung

Acht Faktensammler (Workflow „Phase A Fakten“, je zwei parallel) haben Renderer/Licht, Materialien/Texturen, Figuren, Fahrzeuge, Vegetation/Boden, Gebäude/Hof, HUD/Spielstruktur und Leistung mit Datei:Zeile belegt; die Rohdaten liegen als `fakten_<gebiet>.json` in den Arbeitsnotizen. Alles, was hier als Beleg steht, wurde zusätzlich von Hand im Code nachgesehen. Godot-Fakten (welcher Renderer kann was) stammen aus der Godot-4-Dokumentation über Context7.

### 1.3 Notenschlüssel

1–10 je Kriterium: **Licht, Materialien, Modelle, Figuren, Vegetation, Boden, UI, Spielgefühl.** 10 = Steam-Store-Screenshot eines gut bewerteten Genre-Titels, 5 = sauber, aber austauschbar, 1 = Platzhalter. „–“ = im Bild nicht vorhanden. Die Noten gelten für die **Container-Bilder**; Forward+ hebt Licht und Kanten vermutlich um einen Punkt, nicht mehr, weil die Hauptursachen (Texturen, Geometrie) renderer-unabhängig sind.

## 2. Bilder und Noten

### 2.1 Kamera 1 · Hof bei Tag

Bilder: `bilder/welt/welt-1-hof.png` (7:00 Uhr, Hof des Autohauses Dornegg von der Straße, Spieler im Auto), `hof/ui-1…8` (alte Hofszene `hof.tscn`, feste Nachmittagssonne).

| Bild | Licht | Mat. | Modelle | Figuren | Veg. | Boden | UI | Gefühl |
|---|---|---|---|---|---|---|---|---|
| welt-1-hof (7:00) | 5 | 2 | 4 | 2 | 3 | 3 | 3 | 4 |
| hof/ui-1-uebersicht | 4 | 2 | 4 | 2 | 1 | 3 | 3 | 3 |
| hof/ui-2…8 (Ausstellung, Fahrzeug gewählt, Langsteher, Tagesabschluss, Werkstatt, Vogelperspektive, Drehbuch) | 4 | 2 | 4 | 2 | 1 | 3 | 2–3 | 3 |

Drei schlimmste Punkte: (1) Gebäude sind einfarbige Quader mit einem dunklen Fensterband, ohne Dachüberstand, Rahmen oder Material (`hof_bauer.gd:221`, `:257`; der Fassaden-Shader der Welt wird dort nicht geladen, `:51–53`). (2) Baumkronen sind Kugelklumpen, Figuren Stäbe mit Hund. (3) In `hof.tscn` decken Panels mehr als die Hälfte des Bildes, der Hof schwebt ohne Umgebung, das Licht ist flaches Nachmittagslicht ohne Tageszeit (`Licht.tageszeit` wird nur in `welt.gd` aufgerufen).

### 2.2 Kamera 2 · Hof am Abend

Bilder: `abend1830/welt-1-hof.png` (18:30), `abend1935/welt-1-hof.png` (19:35, §3).

| Bild | Licht | Mat. | Modelle | Figuren | Veg. | Boden | UI | Gefühl |
|---|---|---|---|---|---|---|---|---|
| abend1830/welt-1-hof | 6 | 2 | 3 | 2 | 3 | 3 | 3 | 4 |
| abend1935/welt-1-hof | 5 | 2 | 3 | 1 | 2 | 2 | 3 | 4 |
| abend1935/welt-9-verkehr-nah, welt-15-promenade | 5 | 2 | 3 | 1 | 2 | 2 | 3 | 4 |
| abend1935/welt-11-preisschild (Auto nah) | 6 | 4 | 5 | – | – | 4 | 1 | 5 |

Drei schlimmste Punkte: (1) Das warme Licht ist das Beste am Bild, aber es trifft auf Einfarbflächen, die nichts zurückgeben: kein Relief, keine Rauheitskarte, kein Bounce. (2) Schattenseiten sind gleichmäßig grau (18:30) bis schwarz (19:35), weil das Umgebungslicht eine feste Farbe ist (`licht.gd:25–27`), es keine globale Beleuchtung gibt und die Belichtung fest bleibt (`:31`); um 19:35 sind Figuren, Bäume und der Hofboden reine Silhouetten, nur Fenster und Laternenflecken tragen das Bild. (3) Schilder schweben als Text über dem Hof (`hof_bauer.gd:261/363/540/757`, `welt.gd:663`).

### 2.3 Kamera 3 · Auto aus 3 m

Bilder: `abend1830/welt-11-preisschild.png` (zwei Autos mit Preisschild, 3 m), `zustand/zustand-2-nah-stufe4.png`, `zustand-3-nah-stufe5.png`, `zustand-4-rot-nah.png`, `studio/studio-2-nah.png`, `studio-3-nah.png`.

| Bild | Licht | Mat. | Modelle | Boden | UI | Gefühl |
|---|---|---|---|---|---|---|
| welt-11-preisschild | 5 | 4 | 5 | 5 | 1 | 5 |
| zustand-2/3 nah | 4 | 4 | 5 | 2 | – | 4 |
| zustand-4-rot-nah | 4 | 4 | 5 | 2 | – | 4 |
| zustand-1-reihen, zustand-5-aus-40m | 4 | 3 | 4 | 2 | – | 4 |
| studio-1-reihe, studio-2/3-nah | 4 | 3 | 5 | 2 | – | 4 |

Drei schlimmste Punkte: (1) Lack wirkt wie Plastik: gleichmäßiger Glanz, Spiegelung nur vom Himmel, keine Umgebung, keine Kantenabnutzung; Rost und Kratzer (AP114) sind lesbar, bleiben aber Farbe ohne Relief (`autolack.gdshader:146` ändert die Normale nur für Dellen). (2) Spiegel, Griffe und Scheinwerfer sind Quader, Reifen ohne Profil, Felgen flach. (3) In `welt-11` überlappen zwei schwebende Label3D („Hof des Autohauses Dornegg“, „Oberdorne“) den HUD-Text, der Boden im Studio ist graues Rauschen ohne Umgebung.

### 2.4 Kamera 4 · Figur aus 3 m

Bilder: `charakter/charakter-1…2` (Figurenwahl mit Auto, 3–4 m), `lauf/lauf-1-ausgestiegen`, `lauf-2-gehen` (Spielfigur von hinten, 7:00 Uhr), `verkaeufer/verkaeufer-1-start`, `verkaeufer-2-ankunft`.

| Bild | Licht | Mat. | Modelle | Figuren | Veg. | Boden | UI | Gefühl | drei schlimmste Punkte |
|---|---|---|---|---|---|---|---|---|---|
| charakter-1, charakter-2 | 3 | 2 | 4 | 2 | – | 1 | 6 | 4 | Körper ein Kasten mit flachen Brettarmen, keine Hände, kein Hals, Kopf eine Kugel mit aufgemaltem Gesicht; Hintergrund graue Ebene vor blaugrauer Wand, weißes Licht ohne Tonemapping (eigenes Environment, `charakter.gd:194–209`); Knopfzeile „Dein eigenes Auto“ unten abgeschnitten |
| lauf-1, lauf-2 | 3 | 2 | 3 | 1 | 3 | 3 | 4 | 4 | **Die Spielfigur ist von hinten eine schwarze Silhouette**, die halbe Straße im Hausschatten schwarz (7:00, tiefe Sonne, kein Streulicht wie V8); Passanten Stabfiguren; HUD fünf Zeilen plus Hilfezeile |
| verkaeufer-1 | 5 | 2 | 4 | 2 | 3 | 3 | 4 | 5 | Verfolgerkamera brauchbar; linke Straßenhälfte schwarz; Wimpelkette und Bäume einfarbig |
| verkaeufer-2 | 3 | 2 | 3 | – | 3 | 2 | 5 | 2 | **Kamera steckt unter dem Vordach der Aufbereitung**: eine graue Fläche deckt das obere Drittel; Auto von oben ein dunkler Klumpen; Panel gut lesbar |

Drei schlimmste Punkte der Kamera 4: (1) Figuren sind Kästen und Kugeln ohne Hände, Gelenke oder Kleidungskanten (`spielfigur.gd`, `menschen.gd`, `figur.gdshader`; kein `Skeleton3D`, kein `AnimationPlayer` im Projekt), der Radfahrer in `welt-15` ist ein Stab auf zwei Scheiben. (2) Im Gegenlicht und im Schatten wird jede Figur schwarz, weil nichts Schatten aufhellt (Paket 1). (3) Die Kamera kennt keine Kollision mit Dächern: In `verkaeufer-2` filmt sie die Unterseite eines Vordachs (Paket 3, Kamera).

### 2.5 Kamera 5 · Hauptspiel-Fenster

Bilder: `bilder/spiel/spiel-1…28` (Prolog, Hof, Mappen, Woche, Gespräch, Auktion, Börse, Besichtigung, Gutachten, Werkstatt, Auszeichnen, Abend, Ausbau, Immobilien, Zweig, Personal, Verkauf, Betrieb, Einkauf, Kundenwerkstatt, Rang, Marke, Kalender, Rivalen, Betrieb voll, Erfolge, Aufträge, Bauen, Bauen läuft).

| Bild | UI | Gefühl | Anmerkung |
|---|---|---|---|
| spiel-2-hof | 5 | 3 | dunkle Panels, vier Spalten Text, sechs Knöpfe je Auto, kein Bild eines Autos |
| spiel-5-gespraech, spiel-16-verkauf | 5 | 4 | Verhandlung lesbar, aber Kunde und Auto nur als Zeile |
| spiel-6-auktion, spiel-7-boerse, spiel-18-einkauf | 5 | 3 | Listen mit Forderung in Euro; nichts, das man anschauen will |
| spiel-9-werkstatt, spiel-19-kundenwerkstatt, spiel-24-betrieb-voll | 4 | 3 | dichte Tabellen, graue Knopfreihen |
| übrige 20 Bilder | 4–5 | 3 | gleiche Bauart |

Drei schlimmste Punkte: (1) In 28 Bildern kommt kein einziges Auto als Bild vor; der Spieler verwaltet eine Tabelle. (2) Alles ist dieselbe dunkle Fläche ohne Hierarchie: Titelzeile, Panels, Knöpfe, Fußzeile. (3) Die 3D-Welt ist nur über „Hof in 3D“ und „Grauthal erkunden“ erreichbar, also eine Nebenfunktion (V1).

### 2.6 Weitere Bilder (Welt 18:30, Modelle, Orte)

| Bild | Licht | Mat. | Modelle | Figuren | Veg. | Boden | UI | Gefühl | drei schlimmste Punkte |
|---|---|---|---|---|---|---|---|---|---|
| abend1830/welt-2-karte | 5 | – | – | – | – | – | 4 | 4 | Karte flach; Ortsnamen Text; keine Orientierung am Hof |
| welt-3-fahrt | 6 | 2 | 3 | 2 | 3 | 3 | 3 | 4 | Einfarbfassaden; Kugelkronen; Asphalt glatt |
| welt-4-mitte | 6 | 2 | 3 | 2 | 3 | 3 | 2 | 4 | „Zulassungsstelle“ schwebt im Himmel; Kisten; Stabfiguren |
| welt-5-lindhafen, welt-6-oberdorne, welt-7-seegrund | 5–6 | 2 | 3 | 2 | 3 | 3 | 3 | 4 | wie welt-4 |
| welt-8-verkehr (Kreuzung, Vogel) | 5 | 2 | 3 | 2 | 3 | 2 | 2 | 3 | Kisten mit Fensterraster bis zum Horizont; grüne Ebene; HUD fünf Zeilen, Uhr 7:17 bei Abendlicht |
| welt-9-verkehr-nah | 6 | 3 | 4 | 2 | 4 | 4 | 3 | 5 | Asphalt ohne Struktur; Kugelkronen; Stabfiguren |
| welt-10-tankstelle | 6 | 2 | 4 | – | 2 | 2 | 2 | 4 | brauner Ackerplan; „Seegrund“ im Himmel; Quader |
| welt-13-hafen | 5 | 2 | 4 | – | 2 | 1 | 2 | 3 | leere braune Ebene; graues Wasser; „Lindhafen“ schwebt |
| welt-15-promenade | 6 | 2 | 3 | 2 | 3 | 3 | 3 | 4 | Kisten mit Balkonen ohne Rahmen; Radler als Stab; Asphalt glatt |
| welt-16-auktionshalle_lindhafen | 4 | 1 | 2 | – | 1 | 1 | 2 | 2 | weißer Quader mit Fensterband auf brauner Ebene, sonst nichts |
| welt-16-nordkranz_filiale_walbek | 6 | 2 | 4 | 2 | 3 | 2 | 2 | 4 | Schild unlesbar klein; Autos als Klumpenreihe; Ackerebene |
| welt-17-see | 7 | 3 | 3 | – | 2 | 3 | 3 | 5 | ein Baum, sonst leer; Wiese ohne Struktur; Häuser Kisten |
| modelle/studio-modelle-01…21 (je Marke) | 4 | 3 | 5 | – | – | 2 | – | 4 | Spielzeugwirkung; keine Spaltmaße; Rauschboden ohne Umgebung |

### 2.7 Gesamtnoten (Mittel über alle Container-Bilder)

| Licht | Materialien | Modelle | Figuren | Vegetation | Boden | UI | Spielgefühl |
|---|---|---|---|---|---|---|---|
| 5,3 | 2,4 | 3,7 | 2,0 | 2,6 | 2,7 | 2,9 | 3,8 |

Lesart: Das Licht ist die einzige Stärke und zugleich der billigste Hebel, weil es auf Material trifft, das nichts zurückgibt. Figuren und Materialien sind die schwächsten Bereiche.

## 3. Vermutungen V1–V11

| Nr | Vermutung | Urteil | Beleg (Datei:Zeile) | Bild |
|---|---|---|---|---|
| V1 | Hauptspiel meist 2D-Fenster | **bestätigt** | `szenen/spiel.tscn` ist reine Control-Szene; 3D nur über Knöpfe „Hof in 3D“ (`hof.tscn`) und „Grauthal erkunden“ (`welt.tscn`) | spiel-2-hof |
| V2 | keine Texturen, Gebäude Kästen mit flachem Fensterraster | **bestätigt** | einzige Bilddatei `godot/icon.svg`; kein `albedo_texture`/`normal_texture`/`NORMAL_MAP` im Projekt; Hof: `hof_bauer.gd:221` (`_box` Rauheit 0.85), `:257` (ein Fensterband); Welt: `welt_bauer.gd:1310–1325` (Einheitswürfel-MultiMesh + `fassade.gdshader`, Fenster nur als Farbe `:121–134`) | welt-8, welt-16a |
| V3 | Bäume mit Kugelkronen | **teilweise** | seit AP94 drei Laubbaumarten als MultiMesh; Kronen sind mehrere Kugelklumpen, keine Blattkarten | welt-9, welt-15 |
| V4 | Wiese flach ohne Gras | **teilweise** | Nahgras-Büschel bis 40 m × Sichtfaktor, ohne Schatten (`welt_bauer.gd:114`, `:134`); dahinter Rauschfläche (`boden.gdshader:57–82`); auf Stufe „niedrig“ gar kein Gras (`:85–88`) | welt-9 (nah gut), welt-8 (fern flach) |
| V5 | Kanten wie mit Lineal | **bestätigt** | Gelände ist Ebene; Feld-, Wiesen- und Hofgrenzen sind Polygonkanten ohne Rauschrand; Gebäude Quader | welt-10, welt-13, welt-16a |
| V6 | Kastenfiguren ohne Gesicht und Skelett | **bestätigt** | `spielfigur.gd`, `menschen.gd`: BoxMesh/SphereMesh; `grep Skeleton3D|AnimationPlayer godot/` leer; Bewegung prozedural in `figur.gdshader:5–6, :57` | welt-1-hof, welt-15 |
| V7 | kein GI, kein AO | **teilweise** | SSAO an ab Stufe „mittel“ (`licht.gd:37–42`, `einstellungen.gd:15–22`), SSIL nur „ultra“; **GI gibt es nicht** (`grep sdfgi|voxel_gi|LightmapGI` leer); Ambient = feste Farbe (`licht.gd:25–27`); eine ReflectionProbe über dem Hof (`hof_bauer.gd:406–417`) | alle Abendbilder (graue Schattenseiten) |
| V8 | Abend zu dunkel | **teilweise** | 18:30 warm und lesbar; 19:35 als Gesamtbild noch lesbar (Himmel, leuchtende Fenster, Laternenflecken), aber **alles ohne Sonne ist schwarz**: Bodenlicht rechnerisch ein Siebtel vom Mittag (Sonne 2,8°, Energie 0,75, Ambient 0,35; `licht.gd:106–131`), Belichtung fest 1,1 (`:31`), keine echten Lichter außer dem Spot am eigenen Auto (`welt.gd:1222–1243`), Lichtkegel beleuchten keine senkrechten Flächen; Kap. 05 §4.2 fordert 0,9/0,45 und Nebel 0,003 statt 0,00045 | abend1935/welt-1-hof, welt-9 (Bäume und Figuren als Silhouetten) |
| V9 | HUD-Entwicklertext oben links, überlappend | **teilweise** | Text ist Spielertext (Ort, Nähe, Fahrzeug, „Was du spürst“), aber fünf Zeilen ohne Panel in `welt.gd:1376–1403`; Überlappung nicht untereinander, sondern mit Label3D-Schildern | welt-11-preisschild |
| V10 | Uhr passt nicht zur Szene | **teilweise** | im Spiel gleiche Quelle, Licht alle zwei Minuten nachgeführt (`welt.gd:1509–1511`); in `--uhr`-Bildläufen friert `welt.gd:113–116` das Licht ein, HUD zeigt Spieluhr (7:17 bei 18:30-Licht); `hof.tscn` zeigt „Morgen“ bei Nachmittagslicht immer | welt-8 (7:17 Uhr) |
| V11 | Ortsnamen schweben als Text | **bestätigt** | Label3D an 14 Stellen (`welt_platzleben.gd:343`, `welt_bauer.gd:1187/1262/2857`, `standort_bauer.gd:31`, `menschen.gd:78`, `hof_bauer.gd:261/363/540/757`, `welt_ortsbild.gd:559`, `welt.gd:663`, `hof.gd:104`) | welt-4, welt-10, welt-11, welt-13, welt-16b |

### 3.1 Nachtrag 19:35 (V8)

Der Lauf `abend1935` (18 Bilder) zeigt: Der Himmel ist warm orange, Fenster leuchten, Laternen werfen Flecken, das Bild „liest“ sich. Aber die Hälfte jedes Bildes ist schwarz: Hausseiten ohne Sonne, Baumkronen, Figuren, Gras, Hofboden. Das ist nicht „zu dunkel“ im Sinne der Belichtung, sondern **fehlendes Streulicht**: nichts hellt Schatten auf (kein GI, kein Himmel-Ambient, kein Fülllicht), und die Belichtung regelt nicht nach. Die Abhilfe ist Paket 1 (Ambient aus dem Himmel, Belichtung je Tageszeit, SSIL/SDFGI in Forward+), nicht ein pauschal helleres Bild.

## 4. Was der Code wirklich tut (Auszug der Fakten mit Beleg)

**Renderer.** `project.godot:56–57`: `forward_plus` (Desktop), `gl_compatibility` (Mobile). MSAA 4×, SMAA, Debanding (`:58–60`); SMAA/FSR greifen nur außerhalb von Compatibility (`einstellungen.gd:39–45`). Schattenatlas 8192, weiche Filter Stufe 3, Sonne `shadow_blur 1.5`, Reichweite 160 m (`licht.gd:55–58`); kein PCSS.

**Licht.** Alles im Code, nicht in `daten/` (Kap. 05 §4.2 plant `daten/licht.json`, nicht angelegt). Ambient feste Farbe 0,75 (`licht.gd:25–27`), AgX Belichtung 1,1 ohne Nachführung (`:28–31`), Tiefennebel 0,00045 (`:32–36`), Glow 0,35 (`:43–45`), SSAO 1,6/1,6 (`:37–42`). Kein SDFGI, VoxelGI, LightmapGI, kein `volumetric_fog`. Abends nur Emission an Fenstern (`fassade.gdshader:167–171`) und Laternen (`requisit.gdshader:59–60`) plus additive Lichtkegel-Scheiben (`welt_ortsbild.gd:1382–1399`), die keine senkrechte Fläche beleuchten. Schauraumlicht brennt immer (`hof_bauer.gd:298–307`), auch mittags. `hof.gd:79–85` legt ein zweites, zeitloses Fülllicht über die Welt-Beleuchtung; `charakter.gd:194–209` baut ein eigenes flaches Environment ohne Tonemapping.

**Materialien.** Keine Texturen, keine Material-Ressourcen, rund 30 Stellen erzeugen `StandardMaterial3D` nur mit Farbe, Rauheit, Metall. 16 Shader, alle mit demselben Ein-Oktaven-Hash (`fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453)`), zwei Oktaven ergeben weiche Flecken, nie Körnung oder Risse. Normalen werden nur für Dellen, Regen und Wasser verändert. Pflaster: Fugen als Abdunkeln ×0,55, Wölbung als Farbe, ausgeblendet mit `fwidth` (`hof_belag.gdshader:62–90`). Putzkontrast ±6 % (`fassade.gdshader:106–107`). Fernmodell der Autos ab 35–40 m: ein Mesh mit Vertexfarben, Metallteile grau (`fahrzeug_modell.gd:1094–1123`). Kap. 05 §3 (`:136`) und §6 (`:282`) planten „eine Rauschtextur 512² triplanar“; gebaut wurde die texturfreie Variante (`autolack.gdshader:3`).

**Figuren.** Kein `Skeleton3D`, `AnimationPlayer`, `AnimationTree`, keine glTF-Datei im Projekt. Spielfigur: 23 einzelne `MeshInstance3D` mit je eigenem Material, also 23 Draw Calls je Figur, ohne Sichtweite (`spielfigur.gd:18–26`, `:65–90`); Gesicht aus Kugeln und Boxen (`:44–53`); Bewegung = vier Gelenke mit `sin` (`:94–100`), Verkäufer vor Ort stehen starr (`welt.gd:544–547`). Weltfiguren: ein ArrayMesh aus 14 Boxen plus Kugelkopf ohne Gesicht (`welt_requisiten.gd:907–943`), bewegt im Vertex-Shader (`figur.gdshader:23–56`), 110 Fußgänger als MultiMesh (`verkehr.gd:297–320`), Hunde aus 13 Boxen. Keine LOD-Stufe für Figuren. **Auf dem Hof gibt es keine einzige Figur** (`grep` in `hof.gd`/`hof_bauer.gd` leer; Kap. 05 §1.3 B9 „Niemand ist da“). Kap. 05 §8.3 nennt als erste Wahl ein CC0-Figurenpaket von Quaternius; nichts davon ist eingebaut.

**Fahrzeuge.** Komplett prozedural (Loft mit 73 Ringen × 17 Punkten plus Kabine 34 × 26), keine UVs, keine Texturen (`fahrzeug_modell.gd:467–515`). Die 17.786–20.660 Dreiecke stecken zu rund zwei Dritteln in **unsichtbarer Unterteilung**: zwei Stoßfänger-Kapseln mit Godot-Standard 64 × 8 Segmenten (≈ 6.900 Dreiecke, `:70`, `:940–965`) und Radzylinder mit Standard `rings = 4` (≈ 6.000, `:142–210`). Scheinwerfer und Rückleuchten haben eine konstante schwache Emission und kennen keine Tageszeit (`:626`, `:634`, `:667`; `abend` kommt im Lackshader nicht vor); nur Verkehrsautos bekommen abends Zusatzboxen und Lichtkegel (`verkehr.gd:163–182`), parkende und Hof-Autos nicht. Scheiben opak (`:38`), kein Innenraum, Reifen ohne Profil, keine Normal Maps; das Fernmodell ab 40 m hat dieselbe Dreieckszahl, nur einen Zeichenaufruf (`:1089–1131`). Kap. 04 (`:428`, 1.600 Dreiecke) und Kap. 05 (`:216`, ≤ 1.500) widersprechen der Messung in Kap. 06.

**Vegetation, Boden.** Bäume: 1.400 Laubbäume in drei Arten als MultiMesh ohne Sichtweite; jede Krone ein Kern-Ellipsoid plus 12–16 Ballen aus derselben Kugel mit 7 × 4 Segmenten (`welt_requisiten.gd:238–286`), keine Blattkarten. Busch drei Kugeln, Findling eine Kugel, Nadelbaum drei Kegel. Gras: 8-Halm-Büschel in einem mitlaufenden 0,55-m-Gitter bis 40 m (hoch), ohne Schatten, auf „niedrig“ aus (`welt_bauer.gd:79–134`). Gelände: vollständig eben, Bodenflächen auf festen Höhen, keine Höhenkarte (`welt_bauer.gd:9`, `:347–377`); Regionen sind Rechtecke mit hartem Farbsprung, Straßen gerade Bänder ohne Kurven und ohne Gehrung (`:311–328`), Bordstein eine senkrechte 7-cm-Fläche ohne Fase (`:1777–1838`), Wasser ohne Uferzone. Der Hof hat Asphalt-Shader mit Flicken und Ölflecken, das Umland der Hofszene ist eine Einheitsfarbe ohne Shader (`hof_bauer.gd:104–107`).

**Hof und Gebäude.** Zwei Hof-Fassungen: `hof.tscn` („Hof in 3D“) zeigt **Beispielautos aus `fahrzeuge_graubox.json`, nicht den Bestand des Spielstands** (`hof_bauer.gd:557–559`); nur `welt.tscn` stellt den echten Bestand mit Zustand und Preisschild auf den Hof (`welt.gd:338–369`). Verkaufsraum, Werkstatt und Büro sind Box-Quader mit Einfarbe und Rauheit 0,85, die Werkstatt hat außer zwei Toren keine Öffnung, nur das Büro ein dunkles Fensterband; Rinnen, Fallrohre, Rahmen, Attika fehlen (`hof_bauer.gd:216–259`). Der Fassaden-Shader mit Interior Mapping (AP99) hängt nur an Welthäusern, nicht am eigenen Hof (`fassade.gdshader:30–68`). Reifenstapel, Poller, Bänke gibt es als Welt-Requisiten, **auf dem Hof steht keins** (`welt_bauer.gd:1843 ff.`). Eine ReflectionProbe über dem Hof spiegelt Gebäude in Lack und Glas (`hof_bauer.gd:406–417`).

**Oberfläche.** Hauptspiel `spiel.tscn` ist ein einziger Control-Knoten: Kopfzeile, vier Spalten (Aufgaben, Angebote, Bestand, Protokoll), Bestand als Textzeile plus Knopfreihe je Auto (`spiel.gd:590–683`, `:896–953`); 22 Fenster 1100 × 640 als Overlay (`fenster_basis.gd:21–47`). **Es ist keine Schriftdatei eingebunden**, alles läuft in der Godot-Standardschrift; Kap. 05 plant Inter und Atkinson Hyperlegible (beide SIL OFL), Status „geplant“. Hauptmenü: Farbfläche mit zentrierten Knöpfen, kein Bild, keine Szene dahinter (`hauptmenue.gd:58–93`). Welt-HUD `welt.gd:1376–1407`: `hud_ort` 22 px, `hud_auto` 16, `hud_spuerbar` 15 gelb oben links ohne Panel; Uhr 22, Tempo 40, Gang 20 unten rechts; Hilfezeile 13 unten. Ortsnamen und Ortsaktionen als Label3D (§3 V11); Kap. 05 verlangt „Beschriftung nie als Text im 3D-Raum, außer große Schilder“. Uhr und Licht entkoppeln sich zusätzlich **während der Probefahrt**: dort wird weder Uhr noch Licht nachgeführt (`welt.gd:1503–1513`).

**Leistung (belegt).** AP114: 559 Draw Calls an der Kreuzung (Container), 40 Verkehrsautos; Mac 2026-11-30: rund 660 Draw Calls, 16,4 ms (60-Hz-Deckel, kein Leistungswert). Autos nah 17.786–20.660 Dreiecke gegen Budget 6.000 (Kap. 05 §5.5). Runden 7–14 brachten mehr Objekte, keine schöneren.

## 5. Vergleichsspiele: warum sie modern wirken

Auswahl mit Flockbay (Steam-Katalog, Abruf 2026-12-03); Rezensionszahlen und Stückzahl-Schätzungen von dort. Warum-Aussagen aus Rezensionen, Entwickler-Interviews und Artikeln (Websuche, Abruf 2026-12-03; Devlog-Seiten von texelraptor.com, 80.lv, foro3d.com und thumbculture.co.uk waren aus dem Container nicht erreichbar, es gelten die Suchzusammenfassungen). Kopiert wird nichts: keine Figuren, Modelle, Texte, Musik.

| Spiel | Jahr | Rezensionen | positiv | Preis | Stück (Schätzung) | Licht | Stil | Texturen | Figuren | UI |
|---|---|---|---|---|---|---|---|---|---|---|
| **Car Dealer Simulator** (Garage Monkeys) | 2025 | 10.453 | 88 % | 19,99 $ | 209–627k | UE5 mit globaler Beleuchtung, weiche Innenraumschatten | realistisch, aber aufgeräumt | PBR-Sets, „lighting is good, textures clean“ (Rezensionen) | Ego-Sicht, Kunden sprechen | wenig HUD, Tablet im Bild |
| **Car For Sale Simulator** | 2023 | 20.557 | 78 % | – | 822k–1,44M | Unity, Standardlicht | realistisch | PBR | einfache NPC | viel Menü |
| **Car Mechanic Simulator 2021** | 2021 | 37.889 | 95 % (R6) | 24,50 € | – | Werkstattlicht mit Spots | realistisch | Lack mit Klarlack und Spiegelung, Detailtexturen | kaum | Werkzeugleiste |
| **Tiny Glade** (Pounce Light) | 2024 | 23.221 | 97 % | 14,99 $ | 929k–1,63M | eigener Renderer (Rust/Bevy), raytraced GI, Licht von Himmel und Bounce, keine schwarzen Schatten | stilisiert, rund, Miniatur | einheitliche weiche Materialien, Kleindetail (Efeu, Kiesel) | keine | kein HUD im Bild |
| **Dorfromantik** (Toukana) | 2021 | 27.587 | 96 % | 13,99 $ | 1,1–1,9M | weiche Sonne, gebackene Verschattung | Minimalismus, wenige Farben je Kachel | Flachfarben plus AO-Karten | Miniaturen | ruhige Ränder |
| **Parkitect** (Texel Raptor) | 2016 | 6.862 | 94 % | 29,99 $ | 274–686k | SSAO, weiche Schatten, Farbkorrektur („Visuals Update“) | stilisiert, lesbar | Flachfarben mit Kantenverschleiß | klein, animiert | Werkzeugleiste unten |
| weitere Anker | | | | | | | | | | |
| Supermarket Simulator | 2024 | 80.365 | 92 % | – | 3,2–5,6M | Ausreißer; Reichweite ohne Grafik-Anspruch | | | | |
| Two Point Hospital | 2018 | 26.777 | 92 % | | | stilisiert, warm | | | | |
| Town to City, Minami Lane | 2025/2024 | 6.908 / 6.245 | 97 % | | | weiches Licht, Miniaturstil | | | | |

**Gemeinsamer Nenner, der auf „Modellhof“ passt:** (1) **weiches indirektes Licht**, echt (GI) oder gebacken (AO-Karten), nie flaches Grau im Schatten; (2) **Kontaktschatten** unter jedem Objekt; (3) **Materialien mit Mikrostruktur** oder bewusst flach, dann aber mit AO und Kantenverschleiß; (4) **runde Silhouetten**, keine Quader; (5) **das Bild bleibt frei**: wenig Text, kein schwebender Beschriftungs-Text. Der direkte Genre-Nachbar Car Dealer Simulator zeigt, dass Käufer „gutes Licht, saubere Texturen“ belohnen; Car For Sale Simulator zeigt, dass Grafik allein ohne Leistung und Stabilität nicht trägt (78 %).

## 6. Aufnahmeliste für den Mac des Inhabers

Zweck: dieselben Kameras in **Forward+ (Metal)** und in **ultra**, einmal als Gegenprobe in **Compatibility**, plus Leistungszahlen. Ohne diese Bilder bleibt jede Aussage über Forward+ eine Vermutung. Alles landet in `~/Desktop/phaseA-mac`; den Ordner danach als ZIP schicken oder ins Repo legen (`docs/bilder/phaseA-mac/`).

Vorbereitung im Terminal (einmal):

```bash
G="$HOME/Library/Application Support/Autohaus/Godot.app/Contents/MacOS/Godot"
P="$HOME/Autohaus-MMO/Autohaus/godot"
Z="$HOME/Desktop/phaseA-mac"; mkdir -p "$Z"
cd "$HOME/Autohaus-MMO" && git pull --ff-only
```

| Nr | Aufnahme | Befehl oder Handgriff | Erwartete Dateien |
|---|---|---|---|
| M1 | Welt bei Tag, Hof (Kamera 1), Kreuzung mit Messzeile | `"$G" --path "$P" --resolution 1600x900 res://szenen/welt.tscn -- --uhr 720 --welt-bilder "$Z/tag" 2>&1 \| tee "$Z/log_tag.txt"` | `tag/welt-1-hof.png`, `welt-8-verkehr.png` …, Zeile `WELT-MESSUNG DrawCalls=… Bildzeit=…` im Log |
| M2 | Welt 18:30 (Kamera 2) | wie M1 mit `--uhr 1110 --welt-bilder "$Z/abend1830"` | `abend1830/welt-1-hof.png`, `welt-11-preisschild.png` (Kamera 3) |
| M3 | Welt 19:35 (V8) | wie M1 mit `--uhr 1175 --welt-bilder "$Z/abend1935"` | `abend1935/welt-1-hof.png` |
| M4 | **Gegenprobe Compatibility** auf demselben Rechner | wie M2 mit zusätzlich `--rendering-method gl_compatibility` vor `res://…`, Ordner `"$Z/abend1830-compat"` | zeigt, ob Forward+ auf dem Mac wirklich besser aussieht als die Container-Bilder |
| M5 | Hofszene | `"$G" --path "$P" --resolution 1600x900 res://szenen/hof.tscn -- --screenshots "$Z/hof"` | `hof/ui-1…8` |
| M6 | Autos (Kamera 3) | `… res://szenen/autostudio.tscn -- --modelle --auto-bilder "$Z/modelle"` und `… -- --zustand --auto-bilder "$Z/zustand"` | 21 + 5 Bilder |
| M7 | Figur (Kamera 4) | `… res://szenen/charakter.tscn -- --charakter-bilder "$Z/charakter"` und `… res://szenen/welt.tscn -- --lauf-bilder "$Z/lauf"` | `charakter-*`, `lauf-*` |
| M8 | Hauptspiel (Kamera 5) | `… res://szenen/spiel.tscn -- --spiel-bilder "$Z/spiel"`; dazu **von Hand**: `start.command`, zwei Autos kaufen, dann `Cmd+Shift+4`, Leertaste, Fenster anklicken: Hof, Bestand, Verkauf | `spiel-*`, drei Handbilder |
| M9 | Stufe **ultra** | im Spiel Einstellungen → Grafik → ultra (speichert `einstellungen.cfg`), dann M2 erneut nach `"$Z/abend1830-ultra"`; danach zurück auf hoch | Vergleich hoch/ultra (SSIL, Schatten) |
| M10 | Leistung | `"$G" --path "$P" --resolution 1920x1080 --disable-vsync --print-fps res://szenen/welt.tscn 2>&1 \| tee "$Z/fps.txt"`; zur Kreuzung Mühlentor fahren, 30 s stehen bleiben, Esc | FPS-Zeilen im Log; dazu bitte Mac-Modell und Grafikchip (Apfel-Menü → Über diesen Mac) notieren |
| M11 | Eigene Sicht | im Spiel `C` (drei Kameras) und `F` (aussteigen), dann je ein Handbild: Auto aus 3 m, Figur aus 3 m, Hof von der Straße | `hand-auto.png`, `hand-figur.png`, `hand-hof.png` |

Hinweise: `--rendering-method gl_compatibility` ist der dokumentierte Schalter (Godot-Doku „Command line reference“); `--print-fps` und `--disable-vsync` sind Godot-Standardoptionen. Falls ein Befehl „Godot.app nicht gefunden“ meldet, einmal `start.command` laufen lassen, es lädt Godot 4.7.2 nach `~/Library/Application Support/Autohaus/`. Bilder entstehen im selben Format und mit denselben Kameras wie im Container, also direkt vergleichbar.

## 7. Plan: fünf Pakete

Vorschlag (Claude, autorisiert). Das Plan-Panel lieferte drei Entwürfe (nach Wirkung, nach Risiko, nach Aufwand); alle drei setzen das Licht an die erste Stelle. Der Agent für den Vergleich brach am Nutzungslimit ab, daher wurde die Reihenfolge von Hand zusammengeführt. Einzelheiten zu Bestand, Modellen und Pipeline stehen in `05d-Grafik-Grundlage.md`.

| Paket | Inhalt | Stand |
|---|---|---|
| 1 Licht (AP119) | Umgebungslicht aus dem Himmel, Belichtung je Tageszeit, `godot/daten/licht.json`, SSIL ab „hoch“ | umgesetzt 2026-12-03 |
| 5 Leistung (AP123) | Dreiecke der Autos (Kapsel- und Zylindersegmente), Sichtweiten, LOD; Ziel 600 Zeichenaufrufe und 350.000 Dreiecke an der Hofkamera | als Nächstes empfohlen, weil 11,27 Mio. Dreiecke jeden weiteren Schritt bremsen |
| 2 Materialien (AP120) | CC0-PBR für Belag und Fassade, Lack, Reifen und Leuchten | Belag, Wände, Sockel und Tore umgesetzt 2026-12-04 (`05e`); Lack, Reifen, Leuchten offen |
| 3 Hof als Hauptspielort (AP121) | Referenzszene im Endausbau, Bestand als 3D-Autos, HUD | offen |
| 4 Figuren und Vegetation (AP122) | geriggte CC0-Figuren nah, Blattkronen, Gras mit Wind | offen |

## 8. Entscheidungen des Inhabers (F18–F23)

Der Inhaber hat am 2026-12-03 erlaubt, alles durchzuziehen. Jede Entscheidung ist deshalb unten als **Vorschlag (Claude, autorisiert)** entschieden, konfigurierbar gebaut und jederzeit änderbar; die Langfassung steht in `docs/ENTSCHEIDUNGEN-OFFEN.md` F18–F23.

| Nr | Frage | Entscheidung (Vorschlag Claude, autorisiert) | Warum |
|---|---|---|---|
| F18 | Renderer | **Forward+ ist das Zielbild** (SDFGI und SSIL ab Stufe „hoch“, Ambient aus dem Himmel in allen Stufen); **Compatibility bleibt Fallback** und muss lesbar bleiben, nicht schön; endgültige Bestätigung nach den Mac-Bildern M1–M4 | SSIL/SDFGI/Decals gibt es nur in Forward+ (Godot-Doku); Steam-Zielgeräte (GTX 1060, Steam Deck) können Forward+ |
| F19 | Hof als Hauptspielort | **Ja:** der Bestand steht als 3D-Autos auf dem Hof in `welt.tscn`, Klick auf ein Auto öffnet das bestehende Fenster; die 2D-Fenster bleiben als Overlays | V1 bestätigt; alle Vergleichsspiele zeigen den Ort, nicht die Tabelle |
| F20 | Stil schärfen oder behalten | **„Modellhof“ behalten und schärfen:** weiche Kanten, warmes Licht, stilisiert, aber mit Mikrostruktur (Rauschtextur, Normal Maps dezent), AO, Kantenverschleiß; kein Fotorealismus | Tiny Glade, Dorfromantik, Parkitect beweisen die Richtung; Fotorealismus wäre mit eigenen Loft-Autos nicht zu halten |
| F21 | CC0-Pakete | **Ja**, nur CC0: ambientCG und Poly Haven (Texturen, HDRI), Kenney und Quaternius (Figuren, Natur), jedes Asset vor dem Einbau in `daten/assets.json` mit Lizenznachweis; **nein** zu Autopaketen, KI-Fahrzeugen, Inhalten anderer Spiele | Regel des Inhabers; Lizenz jedes Pakets wird auf der Herstellerseite geprüft, Drittlisten reichen nicht |
| F22 | Pause der Inhaltsrunden | **Ja**, AP116–AP118 und jede neue Markt-, Fest-, Garten- oder Modellrunde ruhen bis zur Abnahme der Vertikalscheibe | V31 |
| F23 | Budget | **0 €** für alle fünf Pakete; bezahlte Konnektoren (Meshy, Higgsfield, Spatial Compiler) werden nicht benutzt; sollte sich ein Fall ergeben, wird vorher der Preis gezeigt und auf das Ja gewartet | Regel des Inhabers; CC0 reicht für Texturen, Himmel und Figuren |

## 9. Was nicht geprüft wurde

- Forward+ auf echter Grafikkarte: nur über die Mac-Aufnahmen M1–M10 nachholbar. Forward+-Bildinhalt ist ab Paket 1 im Container über lavapipe prüfbar, die Bildrate nicht.
- Steam Deck und GTX 1060: keine Hardware; Zahlen bleiben Ziel, nicht Messung, bis jemand mit dem Gerät misst („nur du“).
- Lizenztexte von Kenney, Quaternius, Poly Haven, ambientCG: Websuche nennt sie als CC0 (Drittquellen); vor dem ersten Eintrag in `assets.json` wird die Herstellerseite gelesen.
- Devlog-Seiten der Vergleichsspiele konnten aus dem Container nicht geladen werden (DNS-Sperre); die Aussagen stützen sich auf Suchzusammenfassungen und Rezensionen.

## 10. Skills und Konnektoren in Phase A

Skills: `autohaus-welt-optik` (Vorgehen Vorher/Nachher, Budgets), `autohaus-pruefen` (`pruefe.sh bilder`), `workflow-authoring` (Faktensammler und Plan-Panel). Konnektoren: **Context7** (Godot-4-Doku: Renderer-Tabelle, GI-Optionen, Kommandozeile), **Flockbay** (Vergleichsspiele, Rezensionen, Stückzahlen), **WebSearch** (Warum-Aussagen zu den Vergleichsspielen, CC0-Lizenzen). Kein bezahlter Konnektor, 0 €.
