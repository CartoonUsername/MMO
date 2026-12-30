# 05h · Meshy für die Spielgrafik: Plan (AP129)

**Status: Vorschlag (Claude). Nichts davon ist gebaut, kein Credit ist ausgegeben.** Auslöser: Inhaber am 2026-12-15: „meshy ist verbunden mit einem guten abo, da sind credits drauf. überleg was und wie du die grafik einbaust. fang an ausführlich zu planen“ (V35).

## 1. Ausgangslage, ehrlich

| Punkt | Stand |
|---|---|
| Was die Bilder am meisten drückt | Boxfiguren (am Hof und beim Verkäufer ab AP128 durch geriggte CC0-Statisten ersetzt; Wartende und Radfahrer in der Stadt noch Box), Baumkronen als Klumpen, dünnes Gras, leere Hofflächen ohne Requisiten, Fassaden ohne Kleinteile |
| Dreiecke je Bild am Hof | 3,03 Mio., Budget 350.000 (Kap. 05 §3); Drawcalls 908, Budget 600 |
| Folge für Meshy | Jedes Meshy-Teil muss **klein** sein und **wiederverwendet** werden (MultiMesh). Ein einzelner Baum mit 100.000 Dreiecken wie der Poly-Haven-Prototyp ist unbrauchbar. |
| Vorgabe V32 (2026-12-04) | „nur kostenlose Assets mit geprüfter CC0-Lizenz, keine bezahlten Konnektoren oder Abos“. V35 lockert das **nur für Meshy** und nur im Rahmen von §2. |
| Kap. 05 §15 (Regeln zu KI) | Kleinteile in 3D: Option mit Offenlegung. **Fahrzeuge: nein** (V4). **Figuren, Porträts: nein.** Musik, Stimmen: nein. |

## 2. Was Meshy darf und was nicht (Vorschlag)

| Kategorie | Meshy? | Begründung |
|---|---|---|
| Requisiten (Werkstatt, Hof, Straße): Reifenstapel, Ölfässer, Werkzeugwagen, Hebebühne, Kisten, Paletten, Mülltonnen, Bänke, Poller, Fahnenmast, Aufsteller, Blumenkübel | **ja** | Kap. 05 §15 „Kleinteile“, kein Markenrisiko, wiederholbar |
| Vegetation: 4 bis 6 Baumformen, Büsche, Hecken, Wiesenbüschel | **ja, mit Auflage** | Dreiecke per Smart-Topology hart begrenzen; Laub als Karten mit Alpha bleibt Plan B (eigen) |
| Gebäudedetails: Vordächer, Lüfter, Rollläden, Regenrinnen, Schornsteine, Antennen | **ja** | klein, hinter Fassadenebene |
| Prüfstand-Geräte für K11 (Reifenprofil-Messer, Lackdickenmesser, Prüflampe, Hebebühne) | **ja** | Kernstück der Spielschleife, braucht Wiedererkennung |
| Fahrzeuge | **nein** | V4, Kap. 05 §15; eigenes Loft-Verfahren bleibt |
| Menschen | **nein** (Entscheidung F28 offen) | Kap. 05 §15; wir haben 10 CC0-Statisten mit Skelett (AP128) |
| Schilder und Aufschriften | **nein** | KI-Texte auf Modellen sind unlesbar und könnten echte Marken nachahmen; Beschriftung macht unser Shader |

## 3. Technische Voraussetzungen (heute nicht erfüllt)

1. **Zugang.** Meshy-CLI 0.4.0 läuft über `npm exec --yes --package=meshy-cli@0.4.0 -- meshy …` (npm-Registry ist erlaubt). Die Anmeldung ist ein Gerätecode: Der Inhaber bestätigt **einmal im Browser**, er muss dafür keinen Terminalbefehl ausführen. Der Schlüssel bleibt im Konto der Sitzung, nie im Repository.
2. **Netz.** Die Sitzung erlaubt nur bestimmte Hosts. `api.meshy.ai` und der Download-Host der Modelle fehlen. Ich schlage die Freigabe genau dieser Hosts über `update_environment` vor (zeigt dem Inhaber einen Bestätigungsdialog); kein Wildcard.
3. **Kontostand.** `meshy balance` zeigt Credits, nicht den Preis. Preise kommen nur aus `meshy make --dry-run` (Kette Text → Modell) oder der veröffentlichten Preisliste (docs.meshy.ai/en/api/pricing). Jede Zahl, die ich nenne, kommt aus einer dieser beiden Quellen mit Datum.
4. **Lizenz.** Bezahlter Tarif = private Nutzung mit voller kommerzieller Nutzung (Kap. 05 §10, Stand 2026-11-28). Vor dem ersten Einbau prüfe ich die Bedingungen erneut, trage das Datum in `lizenz_geprueft` ein und lade **alle** Ergebnisse sofort in das Repository herunter, damit sie nicht vom laufenden Abo abhängen.

## 4. Ablauf je Asset (festes Muster)

1. **Prompt-Blatt** in `daten/meshy_prompts.json` (neue Datei, nur Texte, keine Schlüssel): Stilvorsatz („stilisiert, weiche Kanten, Modellhof, keine Beschriftung, keine Logos, keine Marke“), Gegenstand, Maße in Metern, Polygonziel, Palette. Damit ist jedes Teil **wiederholbar** und prüfbar.
2. **Vorab-Kosten** zeigen (`--dry-run` oder Preisliste), Credits vor dem ersten Lauf und nach jedem Stapel melden. Der Inhaber hat das Abo freigegeben; ich zeige trotzdem je Stapel die Summe (Regel „Kosten bezahlter Konnektoren vorher zeigen“).
3. **Erzeugen:** Text zu 3D (Vorschau), danach nur bei Gefallen Textur (PBR, 1k). Für Teile mit Polygongrenze Smart-Topology mit `--target-polycount` (Requisiten 300 bis 1.500, Bäume 1.500 bis 4.000, Gebäudedetails 100 bis 600).
4. **Eingangsprüfung (Tor, nicht verhandelbar):**
   - Maßstab und Ursprung (Fuß auf Boden, Blick nach +Z, 1 Einheit = 1 m)
   - Dreiecke und Materialanzahl (höchstens 2 je Teil)
   - Textur 1k, keine Schrift, keine erkennbare Marke
   - Sichtprüfung im Spiel aus den fünf Scheibenkameras, nicht nur im Vorschaubild
5. **Eintrag in `daten/assets.json` vor dem Einbau:** Herkunft `ki`, Werkzeug „Meshy“, Lizenz `ki_tarif_privat`, `steam_ki_offenlegung: true`, Prompt-ID, Datum, Credits (`consumed_credits` aus dem Ergebnis). Dann `python3 tools/validate_assets.py`.
6. **Einbau:** `godot/assets/meshy/<id>.glb`, Lader `Requisit3D` (analog `Statist`), Wiederholteile als MultiMesh in Kacheln (`welt_bauer.gd _kacheln`), Sichtweiten je Teil, keine Kollision außer an Wegen.
7. **Messung vorher und nachher** (Dreiecke, Drawcalls, Bildzeit) und Bild aus derselben Kamera.

## 5. Arbeitspakete (jeweils ein Schritt, höchstens drei Änderungen)

| AP | Inhalt | Credits | Abnahme |
|---|---|---|---|
| **AP129a** | Zugang prüfen (Anmeldung, Hosts), **ein** Probeteil (Reifenstapel), echte Credits messen | wenige | Teil im Hof sichtbar, Kosten bekannt, Lizenzprüfung eingetragen |
| **AP129b** | Hofrequisiten Satz A (10 Teile: Reifenstapel, Fässer, Werkzeugwagen, Paletten, Mülltonnen, Bank, Poller, Fahnenmast, Aufsteller, Kübel) | je Teil nach Probe | Vorher/Nachher Hofkamera; Dreiecke unter +30.000 |
| **AP129c** | Vegetation: 4 Baumformen, 2 Büsche, 1 Hecke; ersetzt die Klumpenkronen, Kachel-MultiMesh | höher (Texturen) | `welt-20-baum-*` neu aufgenommen; Dreiecke je Baum unter 4.000 |
| **AP129d** | Gebäudedetails (Vordach, Lüfter, Rollladenkästen) | klein | Fassadenbild Vorher/Nachher |
| **AP129e** | Prüfstand-Geräte für K11 (nur nach Abnahme V31) | klein | passt zu K11 §6 |

Reihenfolge nach Sichtwirkung (Licht, Silhouette, Material, Boden, Vegetation, Kleinteile laut Skill „welt-optik“): **c vor b**, weil die Baumkronen am Hof am stärksten auffallen; a ist die Voraussetzung für alles.

## 6. Risiken und Gegenmittel

| Risiko | Gegenmittel |
|---|---|
| Stilbruch zwischen realistischen CC0-PBR-Texturen und Meshy-Look | alle Meshy-Texturen durch unsere Palette und den Himmelsfarbton führen (Tönung im Shader), Probeteil zuerst |
| Dreiecks- und Drawcall-Budget (bereits 9fach überschritten) | Polygonziel hart, Instanzierung, Sichtweiten, vor jedem Stapel messen; Meshy-Teile ersetzen Vorhandenes statt dazuzukommen |
| Steam-Offenlegung („AI Generated Content Disclosure“) | `steam_ki_offenlegung` in assets.json, Hinweis im Steam-Skill, Credits-Liste (`--credits`) |
| Abo endet | alles heruntergeladen und committet, Prompts im Repository |
| Markenähnlichkeit | keine Schriften, keine Logos, Prompt-Vorsatz, Sichtprüfung |
| Zu viele Credits für wenig Wirkung | Probe, dann Stapel; Abbruch, wenn die Probe den Bildvergleich nicht besteht |
| Qualität der Topologie schwankt | Smart-Topology, Eingangsprüfung, bei Ausfall nachbessern in Blender (installiert auf dem Mac) |

## 7. Offene Entscheidungen (Vorschlag, Inhaber ändert jederzeit)

- **F27 Rahmen:** Meshy nur für Requisiten, Vegetation, Gebäudedetails und Prüfgeräte (§2). Vorschlag: ja.
- **F28 Figuren:** bleiben CC0-Statisten plus eigene Boxfiguren in der Ferne; Meshy-Figuren erst nach ausdrücklichem Ja. Vorschlag: nein.
- **F29 Hosts:** `api.meshy.ai` und der Download-Host dürfen für die Sitzung freigegeben werden. Vorschlag: ja, genau diese.

## 8. Nächster Schritt

Nach Ja zu F27 bis F29: AP129a (Zugang, Probeteil, echte Kosten). Vorher keine Credits, keine Anmeldung, kein Netzwerkzugriff auf Meshy.

## 9. AP128 Statisten (gebaut, nicht Meshy)

10 CC0-Figuren von Kayque Rotondo (`godot/assets/statisten/`, Asset `modell_statisten_crowd`, ohne die 16 Rally-Fahrer wegen KI-Gesichtern), Lader `Statist`; Verkäufer im Anzug und bis zu 5 Kunden und Mechaniker am Hof, Clips stehen und gehen. Messung Hofkamera: Dreiecke 3.028.289 auf 3.033.423, Drawcalls 908 auf 917; Kerntests 135/135. Bild: `docs/bilder/grafik/ap128/hof-statisten-nah.png`. Nicht geprüft: Compatibility-Renderer, Wartende und Radfahrer der Stadt, Animation in Bewegung.

## 10. AP129a Ergebnis (gebaut, gemessen)

Entscheidung V36 (F27 ja, F28 nein, F29 ja). Anmeldung per Gerätecode, Guthaben vorher 4.500 Credits, nachher 4.465.

| Stufe | Task | Credits (echt) |
|---|---|---|
| Vorschau (Geometrie) | 01a27af5-71cf-774d-bc9d-6497870e37e5 | 20 |
| Textur 2k PBR | 01a27af7-bfd3-7669-8780-970d786a5f5d | 10 |
| Remesh auf 1.500 Dreiecke | 01a27af9-5cb4-7652-b396-5a49991b0902 | 5 |
| **Summe Reifenstapel** | | **35** |

**Befund, der den Plan ändert:** Die Textur-Stufe liefert das Modell mit **5.923.562 Dreiecken** (GLB 178 MB). Ohne Remesh ist kein Teil nutzbar. Jedes Teil kostet also drei Stufen; Preis je Teil rund 35 Credits (Reifenstapel), 100 Teile wären rund 3.500 Credits. Das Remesh behielt die Textur (1 Material, 3 Texturen 2k, danach mit `tools/meshy_verkleinern.py` auf 1k, GLB 2,2 MB). Maße roh 1,48 × 1,89 × 1,47 m, Ursprung in der Mitte: `Requisit3D` skaliert auf Soll-Höhe und legt die Unterkante auf den Boden.

Eingebaut: 3 Stapel am Ende der Autoreihe (4.500 Dreiecke zusätzlich), Bild `docs/bilder/grafik/ap129/hof-reifenstapel-meshy.png`, Kerntests 135/135, Asset-Prüfer und Textprüfer grün. Netz: zusätzlich `assets.meshy.ai` freigegeben (Downloads liegen dort, nicht auf `cdn.meshy.ai`). Node braucht `NODE_USE_ENV_PROXY=1`.

**Nicht geprüft:** Meshy-Nutzungsbedingungen (docs.meshy.ai ist gesperrt; Annahme laut Kap. 05 §10, Inhaber gegenprüfen vor Steam-Build), Compatibility-Renderer, Messung der Bildzeit mit den Stapeln. Die Stapel stehen auf Parkmarkierungen; Feinplatzierung offen.

## 11. AP129c Probebaum (gebaut, gemessen)

| Stufe | Credits (echt) |
|---|---|
| erster Versuch mit Standscheibe (verworfen, Prompt-Fehler „on a plain base“) | 20 |
| Vorschau ohne Sockel (Task 01a27b01) | 20 |
| Textur 2k PBR | 10 |
| Remesh auf 3.000 Dreiecke | 5 |
| **Summe Probebaum** | **55** (Guthaben 4.465 auf 4.410) |

Ergebnis: 2.986 Dreiecke, 1 Material, GLB 4,8 MB (1k-Texturen), Maße roh 1,67 × 1,81 × 1,05 m, `Requisit3D` skaliert auf 7 m. Zwei Bäume stehen im Hof hinter der Hecke; Bild `docs/bilder/grafik/ap129/hof-baeume-meshy.png`. Messung Hofkamera (Forward+ nicht, Compatibility-Lauf wie bisher): Dreiecke 3.033.423 auf 3.066.311, Drawcalls 917 auf 937 (mit den Reifenstapeln).

**Befund:** Die Krone aus 3.000 Dreiecken wirkt kantig, aber als Baum klar lesbar; Stamm mit Wurzelanlauf und Ästen ist weit besser als die alten Klumpen. Das Grün ist etwas zu hell (Tönung fehlt noch). **Lehre:** Prompt ohne „base“, mit „no ground, no pedestal“.

**Noch nicht getan:** Die 1.400 Weltbäume (`_baeume()`) sind unverändert. Für einen Austausch braucht es zuerst Kachel-MultiMesh mit dem Meshy-Mesh, Tönung je Instanz und eine Dreiecksrechnung (1.400 × 2.986 sind rund 4,2 Mio. ohne Sichtweiten, deshalb nur nah am Hof und an Straßen, Ferne bleibt beim eigenen Klumpenbaum).

## 12. AP129d Stapel für die ganze Karte (gebaut, gemessen)

V37: 23 Teile in einem Stapel (4 parallel, Stufen Vorschau → Textur 2k → Remesh → GLB). 22 Teile eingebaut (`feldkreuz` erzeugt, aber ohne Aufrufer, nicht registriert): `baum_breit`, `baum_birke`, `baum_linde`, `baum_fichte`, `baum_kiefer`, `busch_rund`, `busch_bluete`, `schilf`, `findling_a/b`, `bank`, `poller`, `heuballen`, `paletten`, `weidezaun`, `grabstein`, `fahrradstaender`, `cafe_tisch`, `werkzeugwagen`, `oelfass`, `muelltonne`, `kuebelpflanze`. Jedes Teil 35 Credits, zusammen 805 Credits (Guthaben vorher 4.410, nach dem Stapel rund 3.600).

**Mechanik:** `MeshyForm.passend` passt das GLB in die Hüllbox der alten Form (Höhe oder Breite, Boden bei y=0); `_kacheln_m` setzt es als Nahschicht (100-m-Kacheln, Schatten) und lässt die alte Blobform als Fernschicht. Fehlt die Datei, bleibt die alte Form. Hof: Werkstattecke mit Werkzeugwagen, zwei Ölfässern, Mülltonne, Kübelpflanze (Bild `docs/bilder/grafik/ap129/hof-werkstattecke-meshy.png`).

**Messung (Hofkamera, Software-Rendering):** 2.974.578 Dreiecke (vorher 3.066.311), 988 Draw Calls (vorher 937), Bildzeit 0,81 s. Weiterhin über Budget (350.000 / 600); die Dreiecke sanken, weil die Nahschicht die alten Klumpen nur nah ersetzt.

**Lehre:** `text-to-3d wait` bricht bei der 2k-Textur manchmal ab (Status IN_PROGRESS, 99 %); die Aufgabe läuft weiter und ist bezahlt. `weiter.py` wartet mit Wiederholung, kein zweites Bezahlen.

## 13. AP129e Häuser und Autos (V38, Vorschlag Claude)

V38 öffnet Häuser und Autos für Meshy. Umsetzungsvorschlag und Preis:

| Gruppe | Teile | Credits |
|---|---|---|
| Häuser: Satteldach, Reihenhaus, Mehrfamilie, Fachwerk, Laden, Werkstatt, Halle, Amt, Autohaus, Scheune, Kirche, Garage | 12 | 420 |
| Autos für Verkehr und Parkplätze: Kleinwagen, Kompakt, Limousine, Kombi, SUV, Transporter, Pickup, Cabrio, Sportwagen, Lieferwagen, Bus, LKW | 12 | 420 |
| **Summe** | 24 | **840** (Stapel läuft, Guthaben danach rund 2.700) |

**Grenzen, die der Inhaber kennen soll:** (1) Die 80 Katalogautos im Hof behalten ihre gebauten Modelle: Rost, Dellen und Lack je Baugruppe (AP113/AP114) brauchen getrennte Bauteile, ein Meshy-Mesh ist ein Stück. Meshy-Autos gelten für Verkehr, Parkreihen am Straßenrand und Statisten. (2) Prompts nennen keine Marke und kein echtes Modell; Ergebnis je Auto auf Ähnlichkeit zu echten Autos prüfen (V4). (3) Straßen bleiben Daten (Netz, Markierungen, Kreuzungen), Meshy liefert nur Bodenbeläge und Kleinteile. (4) Offenlegung auf Steam: `steam_ki_offenlegung: true` für jedes Teil, Wortlaut vor Veröffentlichung prüfen.

## 14. AP129e Häuser und Autos eingebaut (V38, gemessen)

24 Teile, je 35 Credits, zusammen 840 (Guthaben vorher rund 3.600, danach rund 2.760; Stand mit `meshy balance` vor dem Commit prüfen). Alle 24 erzeugt, ein Fehlstart wie bei den Bäumen (Warten auf die 2k-Textur bricht ab, `weiter.py` setzt fort, nichts doppelt bezahlt).

**Eingebaut:**
- **Ortsgebäude** (`MESHY_ORT` in `welt_bauer.gd`): Wohnhaus, Laden, Werkstatt, Amt, Halle, Autohaus ersetzen die Kiste; Hüllbox bleibt Maß für Kollision und Bauplatz, das GLB wird in alle drei Maße gestreckt (`MeshyForm.passend(..., "kiste")`). Ausnahme `klassikerhalle_oberdorne` (Ortsbild färbt dort die Kiste mit Klinker-Shader um). Front zur Straße (Drehung 180°, Bild geprüft: Tür zur Straße).
- **Füllhäuser** (Radius inzwischen 2.000 m, also alle; Messung am Hof: 3.228.077 Dreiecke, 856 Draw Calls, kaum anders als bei 260 m): Flachdach = Mehrfamilienhaus, sonst Satteldach, Reihenhaus oder Fachwerk nach Hash der Lage; Dach, Sockel und Gauben der alten Form entfallen für diese Häuser (`meshy`-Marke in `_haus_details`), Kollision bleibt. Weiter weg bleibt die alte Kiste mit Dach. Sichtweite 800 m, Schatten an.
- **Autos** (`MeshyAuto`, neu): Verkehr und parkende Wagen, je Grundtyp ein bis zwei Modelle (`ID_JE_TYP`), eingepasst in die Maße des Bauplans, Lack mit 40 % Tönung nach Farbname. Die 80 Hof-Katalogautos bleiben gebaut (Zustand je Baugruppe). Ohne Datei bleibt das gebaute Modell. Front geprüft (Scheinwerfer und Grill in -Z). Verkehrsräder drehen sich bei Meshy-Autos nicht (ein Mesh).
- Nicht eingebaut, aber erzeugt und registriert (`im_spiel: false`): `haus_scheune`, `haus_kirche`, `haus_garage`, `auto_lieferwagen`, `auto_bus`, `auto_lkw`.

**Messung (Hofkamera, Software):** 3.224.068 Dreiecke, 889 Draw Calls, Bildzeit 1,1 s (vorher 2,97 Mio. / 988). Weiter über Budget (350.000 / 600); die größten Einzelposten sind Meshy-Häuser je Kachel (~90.000 Dreiecke) neben Wartenden und Nahgras.

**Prüfung:** Kerntests 135/135, Asset-Prüfer 0 Fehler, 12 Warnungen (KI-Fahrzeugmodell, V4, erwartet), Textprüfer grün. Bilder: `docs/bilder/grafik/ap129/ort-cafe-meshy.png`, `ort-werkstatt-meshy.png`, `parkende-autos-meshy.png`.

**Offen / nicht geprüft:** Ähnlichkeit der Autos mit echten Modellen (V4) vom Inhaber ansehen lassen; Hof-Autos und Straßennetz unverändert (V38 ließ sie offen, Straßen bleiben Daten); Compatibility-Renderer; Dreieckbudget (nächster Schritt: Sichtweiten der Häuser und Kachelgröße senken); Häuser mit mehreren Größen sind gestreckt, Ausreißer möglich; Schilder und Ortsschmuck (z. B. Nordkranz-Blenden) sitzen noch an den alten Kistenmaßen.

**Nachtrag:** Laub der Meshy-Bäume dunkler getönt (`LAUB_TON`, 0,80/0,88/0,74). Bilder des vollständigen Bildlaufs: `welt-mitte-meshy.png` (Fachwerk- und Mehrfamilienhäuser im Zentrum), `welt-oberdorne-meshy.png`. Die Kirche in Oberdorne ist noch die alte Form; `haus_kirche` liegt bereit.

## 15. AP130 Dreiecksbudget (V39, gemessen)

Vorschlag (Claude). Messung mit Ablation (`--scheibe-ablation auto`, blendet Knotengruppen nacheinander aus) an der Hofkamera: größte Posten waren `Leben_` (~1,13 Mio., ein globales MultiMesh mit allen Wartenden, das immer komplett gezeichnet wird, Schattendurchgänge zählen mit) und `Haus_M_` (~620.000).

**Drei Änderungen:**
1. Wartende und Statisten in 100-m-Kacheln `Leben_Wartende_<x>_<y>` mit Sichtweite (`welt_ortsbild.gd`, `menschen.gd` schreibt über `_ziel` in die Kachel).
2. Meshy-Häuser nur bis 320 m (`MESHY_HAUS_NAH`), danach die alte Kiste.
3. Linde nah von 140 auf 90 m.

**Ergebnis (Hofkamera, Software):** 3.228.077 → 1.646.685 Dreiecke (−49 %), Draw Calls 856 → 868. Kerntests 135/135, Textprüfer und Asset-Prüfer grün. Bild: Café mit Wartenden geprüft.

**Weiter über Budget (350.000 / 600).** Nächste Hebel: Nahgras (~174.000, `GRAS_ZELLE` 0,55), `Leben_Radfahrer` (~106.000, globales MultiMesh), Hügel (~100.000), Hafen_Container, Kulisse_Rotoren, Balkon; Grundstock ohne diese etwa 0,9–1,0 Mio.

## 16. AP131 Nahgras und Radfahrer (V40, gemessen)

Vorschlag (Claude). **Befund:** `Leben_Radfahrer` kostete ~106.000 Dreiecke für nur 24 Räder: Der Kopf war eine `SphereMesh` mit Standardauflösung (64 x 32, rund 4.000 Dreiecke je Rad). Dasselbe stand in den Windrad-Naben (`Kulisse_Rotoren`), Kübelpflanzen im Hof, Silo-Kuppel, Brunnen und Spielfigur.

**Änderungen:** (1) Kugelnetze auf 8 x 4 bis 16 x 8 Segmente (Radfahrer-Kopf, Windrad-Nabe, Kübelpflanze, Silo, Brunnen, Spielfigur). (2) Nahgras: `GRAS_ZELLE` 0,55 → 0,7 und Radius 40 → 34 m (~21.000 → ~9.600 Büschel), Büschel im Shader etwas größer (0,7 + 0,9 statt 0,6 + 0,8).

**Ergebnis (Hofkamera, Software):** 1.646.685 → 1.417.029 Dreiecke (−14 %), Draw Calls 868 unverändert. Kerntests 135/135, Textprüfer grün, Bild Café geprüft (Gras am Rand sichtbar).

**Weiter über Budget (350.000 / 600).** Nächste Hebel: Hügel (~100.000), Hafen_Container (~40.000), Balkon (~28.000), Meshy-Häuser je Kachel, Draw Calls (868) durch Zusammenlegen kleiner MultiMeshes.

## 17. AP132 Hausreihen nach deutschen Städten (V41)

Vorschlag (Claude), aus eigenem Wissen, ohne Kartendaten (Google Maps war nicht erreichbar und darf nicht als Vorlage dienen). **Vorher:** Füllhäuser standen zufällig im Abstand von 22 bis 70 m, ein Viertel fehlte, die Front zeigte mit der Schmalseite zur Straße.

**Neu** (`_reihen_strasse` in `welt_bauer.gd`, Masse in `weltkarte.json` unter `flaechen[].reihe`, je mit `_quelle`): Fassade an der Straße auf gemeinsamer Bauflucht; ein Block aus 2 bis 6 Häusern teilt Traufhöhe und Gehwegabstand.
- **Grauthal Mitte:** Blockrand, Wand an Wand (Lücke 0 bis 0,6 m), 13 bis 19 m hoch, Vorgarten 0,2 bis 0,9 m.
- **Walbek:** Kleinstadtzeilen, Lücken 0 bis 5 m, 7 bis 11 m.
- **Seegrund:** Einfamilienhaus-Zeile, Vorgarten 5 bis 8 m, Lücken 8 bis 15 m.
- **Oberdorne:** Straßendorf mit Höfen, Lücken 14 bis 40 m.
- Lindhafen bleibt bei der alten Verteilung (Hallen).
- **Meshy-Häuser** (auch Siedlungen und Lindhafen) stehen jetzt mit der Front zur Straße (`atan2(-zur_strasse)`, Modell-X entlang der Straße); vorher zeigte die Seitenwand zur Straße.

**Messung (Hofkamera, Software):** 1.417.029 → 1.725.808 Dreiecke (+22 %, dichtere Reihen), 868 → 869 Draw Calls. Kerntests 135/135, Textprüfer, Weltkarten-Prüfer grün. Bilder: `docs/bilder/grafik/ap132/` (Blockrand Mühlentor, Walbeker Straße, Seegrund, Oberdorne, Luftbild Mitte). Neues Debug-Flag `--scheibe-kamera "x,y,z,zx,zy,zz;..."`.

**Offen:** Querstraßen für echte Blöcke in Grauthal Mitte (würde das Straßennetz und den Verkehr ändern), Hinterhöfe, Eckhäuser, Kirche am Marktplatz; Dreiecksbudget wieder senken (z. B. `MESHY_HAUS_NAH` kleiner).

## 18. AP133 Dreiecksbudget nach den Hausreihen (V42, gemessen)

Vorschlag (Claude). **Befund (Ablation, Hofkamera):** Meshy-Mehrfamilienhäuser ~193.000, Linde nah ~80.000, Hügel ~100.000, Nahgras ~77.000. Sichtweiten laufen von der Kachelmitte; mit Rand 0,7 × 100 m zeigten Kacheln bis 200 m Abstand noch das Meshy-Haus.

**Änderungen:** (1) Nahschicht der Meshy-Häuser bis 130 m (vorher 320 m, `MESHY_HAUS_NAH`) und Kachelrand 0,4 statt 0,7 (`NAH_RAND`, gilt auch für Linden und Bäume mit Nahform); Linde nah 50 m, fern ab 420 m statt 600 m. (2) Hügel 14 x 7 statt 24 x 12 Segmente. (3) Nahgras Zelle 0,8 m, Radius 28 m, 6 statt 8 Halme je Büschel.

**Ergebnis (Hofkamera, Software):** 1.725.808 → 1.345.428 Dreiecke (−22 %), Draw Calls 869 → 851. Kerntests 135/135, Textprüfer grün, Straßenbild Mühlentor unverändert gut.

**Weiter über Budget (350.000 / 600).** Rest: Meshy-Häuser, Hafen_Container (~39.000), Balkone und Blumenkästen (~35.000), Wartende (~24.000), Grundstock Boden/Straßen ~0,9 Mio. Nächster Schritt: den Grundstock aufschlüsseln (Boden und Straßen als Gitter?), Draw Calls durch Zusammenlegen kleiner MultiMeshes.

## 19. AP134 Grundstock aufgeschlüsselt (V43, gemessen)

Vorschlag (Claude). **Werkzeug:** `--scheibe-nur 1` blendet alle Weltknoten aus, misst die Basis und blendet dann jede Gruppe (ab 3.000 statischen Dreiecken) allein ein; gewartet wird, bis zwei Bilder denselben Wert liefern (die frühere Ablation schwankte um 3.500 bis 14.000 je Schritt, weil sich Schattenstufen erst nach einigen Bildern setzen). `--scheibe-liste N` zeigt jetzt auch Szene und Hof, namenlose Netze mit Art und Lage.

**Befund:** Die zwei namenlosen Netze für Gehweg und Bordstein (je 21.516 Dreiecke, über die ganze Welt, 5 km) warfen Schatten: Jede Schattenstufe zeichnete sie erneut, zusammen rund 200.000 sichtbare Dreiecke. Basis ohne Weltknoten: ~500.000 (Hof, Szene, 58 Verkehrsautos mit je ~3.500 Dreiecken). 4.096 Dreiecke je Zielring kamen von einem `TorusMesh` mit Standardauflösung (64 x 32), ein Ring je Ort.

**Änderungen:** (1) Gehweg, Bordstein, Flächen- und Bandnetze (`_band`, `_flaeche`) ohne Schattenwurf. (2) Zielringe der Orte und der Zielring mit 32 bis 40 x 4 statt 64 x 32 Segmenten. (3) Messwerkzeug wie oben.

**Ergebnis (Hofkamera, Software):** 1.345.428 → 1.138.692 Dreiecke (−15 %), Draw Calls 851 → 828. Kerntests 135/135, Textprüfer grün, Straßenbild unverändert.

**Rest (sichtbar, grob):** Meshy-Mehrfamilienhäuser ~150.000, Linden nah ~60.000, Verkehr ~50.000 bis 100.000, Nahgras ~50.000, Wartende ~40.000, Hafen_Container ~30.000, Balkone und Blumenkästen. Nächste Hebel: Meshy-Autos im Verkehr nur nah (sonst gebautes Modell), Schatten der Meshy-Häuser ab 60 m aus, Balkone nur in der Nähe.

## 20. AP135 Verkehrsautos nur nah aus Meshy (V44, gemessen)

Vorschlag (Claude). `MeshyAuto.knoten(..., nah)`: Das Meshy-Netz (~3.500 Dreiecke, mit Schatten) erscheint nur bis `NAH_M` = 70 m (weiche Überblendung), darüber ein Fernmodell aus zwei Kisten (Unterbau und Kabine, 24 Dreiecke, ohne Schatten, Lack kräftiger getönt) bis zur Sichtweite. Gilt für Verkehr (`verkehr.gd`) und parkende Wagen (`welt_bauer.gd`); die Hof-Katalogautos bleiben gebaut.

**Ergebnis (Hofkamera, Software):** 1.138.692 → 1.086.432 Dreiecke (−5 %), Draw Calls 828 → 823. Kerntests 135/135, Textprüfer und Asset-Prüfer grün. Bild: Fernmodell geprüft (Kisten mit Kabine, mit `NAH_M` 1 m erzwungen), nahe Autos unverändert.

**Rest:** Meshy-Häuser (Schatten ab 60 m aus), Linden nah, Balkone nur nah, Nahgras, Wartende; Draw Calls (823) durch Zusammenlegen kleiner MultiMeshes.

## 21. AP136 Schatten der Meshy-Netze nur nah (V45, gemessen)

Vorschlag (Claude). `_kacheln_m` teilt die Nahschicht in drei: Meshy-Netz mit Schatten bis `SCHATTEN_M`, Meshy-Netz ohne Schatten bis zur Nahgrenze, dazu eine unsichtbare einfache Form (`SHADOWS_ONLY`, Kiste bzw. alte Form) als Schattenwerfer im selben Bereich, damit lange Abendschatten bleiben. Gilt für alle Meshy-Teile mit Nahform über 30 m (Häuser, Bäume).

**Messung (Hofkamera, Software), Ausgang 1.086.432:** `SCHATTEN_M` 60 m → 1.097.996 (kein Gewinn, zwei Schichten mehr), 30 m → 1.026.320 (−6 %), 20 m → 1.002.320 (−8 %), 1 m → 1.012.988. Der Auftrag nannte 60 m; wegen des fehlenden Gewinns stehen 30 m (Abweichung, jederzeit auf 60 stellbar). Draw Calls 823 → 821. Kerntests 135/135, Textprüfer grün, Straßenbild Mühlentor: Schatten der Häuser bleiben sichtbar.

**Rest:** Linden nah, Balkone nur nah, Nahgras, Wartende; Draw Calls durch Zusammenlegen kleiner MultiMeshes.

## 22. AP137 Balkone nur nah zeichnen (V46, gemessen)

Vorschlag (Claude). Balkone (`BALKON_SICHT` 150 m, vorher 420 m) und Blumenkästen (`KASTEN_SICHT` 90 m, vorher 240 m) liegen jetzt in 100-m-Kacheln (`NAH_KACHEL`) mit engem Rand (`NAH_RAND`); vorher reichten die 400-m-Kacheln effektiv bis rund 700 m.

**Messung (Hofkamera, Software):** 1.026.320 → 995.232 Dreiecke (−3 %), Draw Calls 821 → 812. Kerntests 135/135, Textprüfer grün. Bild Walbeker Straße: Balkone an den nahen Fassaden vorhanden, in der Ferne verschwunden.

**Rest:** Linden nah, Nahgras, Wartende, Hafen_Container; Draw Calls durch Zusammenlegen kleiner MultiMeshes.

## 23. AP138 Linden nah gemessen (V47, kein Gewinn übernommen)

Vorschlag (Claude). Die Hofkamera sieht keine Linde innerhalb von 50 m (Nahgrenze 50, 30 und 20 m ergaben dort denselben Wert 995.232). Deshalb gibt `--scheibe-kamera` jetzt je freier Kamera eine Zeile `SCHEIBE-KAMERA n DrawCalls=… Dreiecke=…` aus.

**Messung Walbeker Straße (Kamera 1 / Kamera 2):** Nahgrenze 50 m → 1.089.026 / 659.396 Dreiecke; 30 m → 1.062.821 / 646.806 (−2,4 % / −1,9 %); 15 m wie 30 m. Bild bei 30 m: der nächste Baum erscheint als grobe Kugelkrone (Sichtweite wird von der Kachelmitte gemessen, die Kachel misst 100 m). **Entscheidung:** Nahgrenze bleibt 50 m, der Gewinn rechtfertigt den Bildverlust nicht. Kerntests 135/135, Textprüfer grün.

**Rest:** Nahgras, Wartende, Hafen_Container; Draw Calls (812) durch Zusammenlegen kleiner MultiMeshes; für Linden hülfe nur eine Fernform mit weniger Dreiecken statt einer kürzeren Nahgrenze.

## 24. AP139 Nahgras senken (V48, gemessen)

Vorschlag (Claude). Das Nahgras ist ein MultiMesh mit festem Gitter um die Kamera; Godot zeichnet alle Instanzen, auch die am Rand weggeblendeten. Der Radius sinkt von 28 m auf 20 m (`GRAS_RADIUS`, Büschel 4.900 → ~2.500, voll sichtbar bis ~11 m statt ~15 m).

**Messung:** Hofkamera 995.232 → 980.832 (−1,4 %), Walbeker Straße Kamera 1 1.089.026 → 1.074.626, Kamera 2 659.396 → 644.996; Draw Calls unverändert. Kerntests 135/135, Textprüfer grün. Gras selbst nicht eigens im Bild geprüft (auf den Messbildern nicht zu sehen).

**Rest:** Wartende, Hafen_Container; Draw Calls (812); Fernform der Linden.

## 25. AP140 Wartende senken (V49, gemessen)

Vorschlag (Claude). Ablation: „Leben_Wartende“ kostet am Hof 25.874 Dreiecke und 24 Draw Calls (der Hof-Wert dieser Ablation ist 951.042). Zwei Hebel einzeln gemessen: Sichtweite `WARTENDE_SICHT` 140 m (vorher 260 m) bringt nur −776, die Leute stehen also nah; kein Schattenwurf der Figuren bringt −13.192. Beides steht jetzt.

**Messung (Hofkamera):** 980.832 → 966.864 Dreiecke (−1,4 %), Draw Calls 812 → 809. Kerntests 135/135, Textprüfer grün. Die Figuren stehen jetzt ohne eigenen Schatten auf dem Boden; im Bild nicht eigens geprüft.

**Nebenbefund:** `--scheibe-orte` macht zusätzlich ein Luftbild (`scheibe-7b-luft-…`). Das Luftbild des Hofs zeigt: Hof und Hausreihen überlappen nicht; die Hofkamera schaut nur an einem Nachbarhaus vorbei.

**Rest:** Hafen_Container; Draw Calls (809); Fernform der Linden.

## 26. AP141 Hafen_Container senken (V50, gemessen)

Vorschlag (Claude). Ein Container hatte 31 Kisten (Wand, 28 Rippen, Tür), also 372 Dreiecke, und war bis 1.500 m in 400-m-Kacheln sichtbar. Jetzt: Nahform mit Rippen nur bis `CONTAINER_NAH` 120 m (100-m-Kacheln), dahinter `container_fern()` aus einer Kiste (12 Dreiecke) bis 1.500 m.

**Messung (Hofkamera):** 966.864 → 929.064 Dreiecke (−3,9 %), Draw Calls 809 → 811 (zwei Kachelschichten mehr). Bilder am Kai (30 m, 190 m): Rippen nah sichtbar, in der Ferne gleiche Farben. Kerntests 135/135, Textprüfer grün.

**Credits:** kein Meshy-Aufruf, 0 Credits; reine Geometrie-Verringerung. Meshy-Container wären im Verhältnis teurer (ein Modell ~4.000 Dreiecke gegen 372 der Rippenform).

**Rest:** Draw Calls (811) durch Zusammenlegen kleiner MultiMeshes; Fernform der Linden.

## 27. AP142 Draw Calls senken (V51, gemessen)

Vorschlag (Claude). **Befund:** Die Ablation (mit 90 Frames Wartezeit, sonst steigen die Zähler noch) zeigt: alle Weltgruppen (Häuser, Bäume, Natur, Requisiten, Leben …) zusammen machen nur rund 170 der 805 Draw Calls an der Hofkamera aus (Häuser `Haus_M_` 78); der Rest sind Hof, Verkehr (38 Draw Calls, 263.580 Dreiecke) und vor allem die vier Schattenstufen der Sonne, die jedes Objekt erneut zeichnen.

**Änderung:** `licht.gd`: `SHADOW_PARALLEL_2_SPLITS` mit `directional_shadow_split_1` 0,12 (erste Stufe bis rund 19 m bei 160 m Schattenweite; vorher vier Stufen mit 16, 32, 80 m). Dazu Fernschichten ab Nahgrenze 100 m (Häuser) ohne Schatten (`FERN_OHNE_SCHATTEN_AB`).

**Messung (Hofkamera):** 929.064 → 595 Draw Calls (vorher 811) und 689.045 Dreiecke (−26 %); mit `split_1` 0,25 waren es 712 / 748.377 und nahe Schattenkanten sichtbar gröber, mit 0,12 sehen die Kanten an der nahen Fassade wie vorher aus. Walbeker Straße Kamera 1: 367 → 303 Draw Calls, 1.074.626 → 818.360 Dreiecke (−24 %). Das Draw-Call-Budget (600) ist an der Hofkamera erstmals erreicht. Kerntests 135/135, Textprüfer grün.

**Nicht geprüft:** Schatten in 20 bis 160 m sind gröber (eine Stufe statt drei); lange Abendschatten ferner Häuser nicht eigens im Bild verglichen; Einfluss auf die echte GPU-Bildzeit (nur Software-Renderer gemessen).

**Neue Messflags:** `--scheibe-dc 1` (geschätzte Zeichenaufrufe je Gruppe), `--scheibe-ablation autodc` (Knotenzahl je Gruppe), Ablation zeigt Draw-Call-Differenz je Gruppe und blendet auch Knoten direkt unter der Welt aus.

**Rest:** Verkehrsautos (263.580 Dreiecke am Hof, davon viele im Schattendurchgang), Hof (53 Knoten); Dreiecksbudget 350.000 weiter überschritten (689.045).

## AP153 Sechs weitere Haeuser (V71)

Vorschlag (Claude), Kosten vom Inhaber am 2026-12-30 freigegeben (hoechstens 280 Credits). Je Haus Vorschau 20, Textur 2k 10, Remesh auf 4.000 Dreiecke 5 = 35 Credits, zusammen 210; Guthaben vorher 2.765, nachher 2.555. Kein Fehlversuch. Task-IDs je Haus in `daten/assets.json`. Die Waende sind weiss erzeugt, damit `shader/meshy_haus.gdshader` je Haus eine Putzfarbe auftragen kann.
