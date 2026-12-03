# Kapitel 05b – Die Welt Grauthal: 100 Objekte und Umgebungen

**Stand:** 2026-12-01 · **Herkunft:** Inhaberwunsch „bau die Welt weiter auf, zuerst alle 100 Objekte auflisten“ · **Status der ganzen Liste:** Vorschlag (Claude), abgeleitet aus der Weltbibel (01 §2.5, §3) und der Stilbibel (05 §4.1, §7.4).

## Regeln für alle Objekte

- **Stil „Modellhof“ (05 §2.5):** einfache, klar lesbare Formen, keine Texturflut, Sättigung der Flächen höchstens 45 Prozent; die Autos bleiben das Bunteste im Bild.
- **Bauweise:** Kleinteile als MultiMesh (ein Zeichenaufruf je Objektart), Farben als Instanz- oder Vertexfarbe, Muster aus Shadern. Jede neue Objektart kostet höchstens einen bis zwei Draw Calls; kleine Dinge verschwinden ab 150 bis 400 m (`visibility_range_end`).
- **Nur Optik:** Kein Objekt dieser Liste ändert eine Spielregel. Was eine Regel braucht, geht über `autohaus-regelkern`.
- **Keine fremden Marken, keine KI-Fahrzeuge;** fremde Assets nur mit Eintrag in `daten/assets.json`.
- **Zufall mit festem Startwert:** dieselbe Welt bei jedem Start.

**Legende Stand:** ✅ vorhanden · ⏳ geplant (Runde 2 und später)

## A. Straße und Verkehr (1–20)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 1 | Fahrbahn mit Mittelstreifen | dunkler Asphalt mit Flicken, gestrichelte Mitte | ✅ |
| 2 | Gehwege mit Bordstein | 2,4 m hellgrau, Kante 7 cm, an Kreuzungen offen | ✅ (AP61) |
| 3 | Straßenlaternen | Mast mit Ausleger, alle 28 m wechselseitig | ✅ (AP61) |
| 4 | Zebrastreifen | weiße Balken vor Kreuzungen in den Orten | ✅ (AP63) |
| 5 | Leitpfosten | weiße Pfosten mit schwarzem Band alle 50 m an Straßen außerhalb der Orte | ✅ (AP63) |
| 6 | Ortstafeln | gelbe Tafel an jeder Ortseinfahrt, beidseitig | ✅ (AP63) |
| 7 | Bushaltestellen | Wartehäuschen aus Glas mit Dach, Haltestellenmast mit grünem Schild | ✅ (AP63) |
| 8 | Verkehrsschilder | Tempo 50, Vorfahrt, Halteverbot an Kreuzungen | ✅ teilweise (AP65: Fußgängerüberweg, Tempo an Ortseinfahrt) |
| 9 | Ampeln | an den zwei großen Kreuzungen in Grauthal-Mitte | ✅ (AP86: Ampelkopf mit Rot, Gelb, Grün, Blende und Schuten, weit sichtbar) |
| 10 | Umweltzonen-Schild und Blitzer | am Mühlentor, „die Kamera“ aus der Weltbibel | ✅ (AP83) |
| 11 | Parkende Autos am Straßenrand | in Walbek und Mitte, aus den Loft-Fahrzeugen | ✅ (AP65: Einfahrten und Walbeker Straße) |
| 12 | Parkbuchten und Parkstreifen | gepflasterte Buchten zwischen Straßenbäumen | ✅ (AP89: gepflasterte Buchten unter den Autos am Rand der Walbeker Straße) |
| 13 | Gleisreste im Pflaster | zwei Stahlstreifen quer über Walbeker Straße und Rangiergasse | ✅ (AP87: Rillenschienen schräg über die Walbeker Straße und die Rangiergasse entlang, 255 m) |
| 14 | Leitplanken | an der Landstraße nach Lindhafen und an Böschungen | ✅ (AP80) |
| 15 | Kreisverkehr mit Mittelinsel | am Übergang Ratsbogen | ✅ (AP86: Minikreisel mit überfahrbarer Pflasterinsel; dort keine Ampel) |
| 16 | Tankstelle | gegenüber dem Hof (05 §7.4): Dach, Zapfsäulen, Kassenhäuschen | ✅ (AP68) |
| 17 | Waschanlage | neben der Tankstelle, Portal mit Bürsten | ✅ (AP85) |
| 18 | Brückengeländer | an der Dornebrücke, grün gestrichen | ✅ (AP80) |
| 19 | Fahrbahnschäden | Schlaglöcher und geflickte Risse im Hohlweg und in Walbek | ✅ (AP87: 56 Schlaglöcher und 40 Flicken in Walbek, Pfützenmulden im Hohlweg; AP96: beim Überfahren spürbar) |
| 20 | Kanaldeckel und Gullys | dunkle Kreise und Gitter am Fahrbahnrand | ✅ (AP80) |

## B. Grauthal-Mitte (21–32)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 21 | Linden an den Durchgangsstraßen | Straßenbäume in Baumscheiben auf dem Gehweg | ✅ (AP63; AP94: Stamm mit Ästen, unregelmäßige Krone) |
| 22 | Bänke | Holzlatten auf Stahlfüßen, an Plätzen und Promenade | ✅ (AP63) |
| 23 | Mülleimer | grüne Rundbehälter neben Bänken und Haltestellen | ✅ (AP63) |
| 24 | Poller | dunkle Stahlpoller am Rand der Plätze | ✅ (AP63) |
| 25 | Rathaus am Ratsbogen | Backstein, Uhrturm, breite Treppe | ✅ (AP72: Uhrturm mit Kupferhelm) |
| 26 | Krankenhaus | großer heller Block mit roter Notaufnahme-Markierung | ✅ (AP86: Bettenhaus, Notaufnahme mit rotem Band ohne Rotes Kreuz, Landeplatz, Rettungswagen) |
| 27 | Cafés mit Außenbestuhlung | Markisen, Tische und Stühle an der Dornepromenade | ✅ (AP86: Markisen an allen Läden, Tische und Schirme an drei Cafés) |
| 28 | Ladenzeilen mit Schaufenstern | Erdgeschoss mit Glas und farbigen Markisen | ✅ teilweise (AP70: Schaufenster im Erdgeschoss) |
| 29 | Backsteinfassaden | rotbraune Häuser aus der Gründerzeit (01 §2.5) | ✅ (AP70: Backstein im Fassadenshader) |
| 30 | Brunnen am Ratsbogen | runde Schale mit Wasser | ✅ (AP86: Rathausplatz mit Brunnen, Wasserspiel im Winter aus) |
| 31 | Fahrradständer | Bügel vor Ämtern und Cafés | ✅ (AP86: 10 Ständer mit Rädern vor Ämtern und Läden) |
| 32 | Kopfsteinpflaster | auf Plätzen statt Asphalt | ✅ (AP86: Kopfsteinpflaster-Shader auf Ratsbogen und Kippenfeld) |

## C. Walbek – Hafen und Gewerbe (33–46)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 33 | Hof Dornegg | Pflaster, Hecke, Zaun, Wimpel, Schaufenster | ✅ (AP62) |
| 34 | Preisschilder hinter der Windschutzscheibe | weiße Karte mit großer Zahl | ✅ (AP68: Karte auf der Windschutzscheibe, ohne Ziffern) |
| 35 | Verkaufsraum innen | heller Boden, ein Auto auf Drehteller, Tresen | ✅ (AP78) |
| 36 | Werkstatt Kessel gegenüber | offene Tore, Reifenstapel, Werkzeugwagen | ✅ (AP87: offene Tore, Hebebühnen, Werkzeugwagen, Ölfässer) |
| 37 | Nordkranz-Filiale | großer Glasbau, Fahnen in Kettenfarbe, viel Licht | ✅ (AP83) |
| 38 | Hallen mit Sheddach | Sägezahndächer der alten Drahtziehereien | ✅ (AP74: Sheddächer) |
| 39 | Schornstein der Waggonfabrik | hoher Backsteinschlot als Wahrzeichen | ✅ (AP72) |
| 40 | Container | Stapel am Hafenbecken in gedeckten Farben | ✅ (AP74) |
| 41 | Hafenkran | Portalkran am Becken | ✅ (AP74) |
| 42 | Paletten und Gitterboxen | vor Hallen und Speditionshof | ✅ (AP74) |
| 43 | Lkw an Laderampen | Sattelzug rückwärts am Speditionshof | ✅ (AP77) |
| 44 | Reifenstapel | vor Reifenhaus Jandt und Werkstätten | ✅ (AP77) |
| 45 | Firmenschilder | große Schilder an Werkstätten, ohne echte Marken | ✅ (AP87: 14 Schilder mit großer Schrift, 05 §3 erlaubt das) |
| 46 | Gleisstumpf mit Prellbock | am Rangierweg, „der Zug, der nicht mehr fährt“ | ✅ (AP87: Schotter, Schwellen, Prellbock, alter Güterwagen) |

## D. Seegrund – Villen am See (47–56)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 47 | Villen mit Satteldach | helle Häuser mit Ziegeldach statt Flachdachblöcken | ✅ (AP65: Satteldächer) |
| 48 | Hecken vor den Grundstücken | geschnittene Hecken entlang der Straßen | ✅ (AP65) |
| 49 | Kieseinfahrten | helle Kiesflächen vor Doppelgaragen | ✅ (AP88: Kies vor Garagen und unter Stellplätzen) |
| 50 | Doppelgaragen | flache Garagen neben den Villen | ✅ (AP88: 92 Doppelgaragen mit Sektionaltoren) |
| 51 | Bootsstege | Holzstege in den See | ✅ (AP85) |
| 52 | Bootsanhänger | in Einfahrten, mit Plane | ✅ (AP88: 33 Anhänger mit Boot unter Plane) |
| 53 | Uferpromenade | Weg mit Geländer und Bänken an der Uferschleife | ✅ (AP88: 370 m Pflasterweg, Geländer, 15 Bänke, 19 Laternen) |
| 54 | Strandbad | Sandstreifen, Liegewiese, Badesteg | ✅ (AP85) |
| 55 | Segelboote | auf dem See, sanft schaukelnd | ✅ (AP85: schaukeln im Shader) |
| 56 | Gartenlaternen und Briefkästen | an den Einfahrten | ✅ (AP88: 92 Briefkästen mit Gartenlaterne, leuchtet abends) |

## E. Oberdorne – Land (57–68)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 57 | Strommasten aus Holz | entlang der Dorfstraße und Landwege, mit Leitungen | ✅ (AP63) |
| 58 | Heuballen | runde Ballen auf Wiesen, in Gruppen | ✅ (AP63) |
| 59 | Felder mit Furchen | Äcker in Streifen, je Jahreszeit anders | ✅ (AP77) |
| 60 | Weidezäune | Holzpfähle mit Draht um Weiden | ✅ (AP77) |
| 61 | Bauernhöfe | Wohnhaus, Scheune, Silo als Gruppe | ✅ (AP83: drei Höfe) |
| 62 | Feuerwehrhaus | rotes Tor, Schlauchturm | ✅ (AP83) |
| 63 | Gasthaus | Fachwerk, Biergarten | ✅ (AP83) |
| 64 | Kirche mit Turm | Wahrzeichen von Oberdorne | ✅ (AP72) |
| 65 | Klassikerhalle | alte Maschinenhalle mit Rundbogentor | ✅ (AP88: Backstein, Rundbogentor, Bogenfenster, Giebel zur Straße) |
| 66 | Traktoren auf Feldwegen | langsam fahrend | ✅ (AP88: zwei Traktoren im Hohlweg, Bewegung im Shader) |
| 67 | Feldkreuz und Wegweiser | an Abzweigen | ✅ (AP88: zwei Feldkreuze mit Bank, zwei Wegweiser ohne Schrift) |
| 68 | Hohlweg zum Schartenhof | lehmige Spurrinnen, Böschungen | ✅ (AP88: Spurrinnen mit Grasnarbe, Böschungen bis 1,9 m) |

## F. Lindhafen und Umland (69–76)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 69 | Auktionshalle | lange Halle mit Fahrzeugreihen davor | ✅ (AP83) |
| 70 | Hochhaus-Silhouette | Skyline am Horizont | ✅ (AP89: 34 Hochhäuser hinter Lindhafen als Kulisse, Fenster leuchten abends) |
| 71 | Zollhof | Schranke, Kontrollhäuschen | ✅ (AP89: Zaun, Kontrollhäuschen, Schranke, Fantasiefahne, Lkw, Container) |
| 72 | Nordkranz-Zentrale | Glasturm mit Logo in Kettenfarbe | ✅ (AP89: 66-m-Glasturm mit Ring-Logo in Kettenfarbe) |
| 73 | Autobahnauffahrt | Rampe an der Landstraße | ✅ (AP89: Autobahn auf 117 Pfeilern mit 56 fahrenden Autos, Auffahrt auf Erddamm, an der Landstraße gesperrt) |
| 74 | Lärmschutzwand | entlang der Landstraße vor Lindhafen | ✅ (AP85) |
| 75 | Windräder | am Horizont im Norden, langsam drehend | ✅ (AP85: Rotoren drehen) |
| 76 | Schrottplatz Immen | Autostapel, Presse, Kran mit Magnet | ✅ (AP85) |

## G. Natur und Landschaft (77–88)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 77 | Laubbäume | Krone aus vier Ballen, eigener Grünton | ✅ (AP61; AP94: drei Arten mit Ästen, Birken, Wind) |
| 78 | Nadelbäume | dunkle Kegel in Waldgruppen | ✅ (AP75) |
| 79 | Waldränder | dichte Baumgruppen statt Einzelbäumen | ✅ (AP75: 16 Waldstücke) |
| 80 | Büsche | niedrige Ballen an Wegrändern | ✅ (AP75) |
| 81 | Schilf am Ufer | Halme an See und Dorne | ✅ (AP75) |
| 82 | Wasser mit Bewegung | Wellen und Spiegelung im Shader | ✅ (AP73) |
| 83 | Hügel | sanfte Erhebungen in Oberdorne | ✅ (AP77: Hügelring am Horizont) |
| 84 | Wiesenblumen | Farbtupfer im Gras-Shader im Frühling | ✅ (AP75) |
| 85 | Steine und Findlinge | an Feldrändern | ✅ (AP75) |
| 86 | Böschungen | an Bahn und Brücke | ✅ (AP89: Widerlager der Dornebrücke, Damm der Auffahrt, Hohlweg) |
| 87 | Kleingärten | Lauben mit Zäunen am Stadtrand | ✅ (AP85) |
| 88 | Friedhof | Mauer, Bäume, Kapelle | ✅ (AP85) |

## H. Leben und Atmosphäre (89–100)

| Nr. | Objekt | So soll es aussehen | Stand |
|---|---|---|---|
| 89 | Verkehr | Autos auf den Straßen | ✅ |
| 90 | Fußgänger | einfache Figuren auf den Gehwegen | ✅ (AP90: Gelenkfiguren mit Gehbewegung, dazu Wartende an Haltestellen, Brunnen, Cafés und Promenade) |
| 91 | Radfahrer | auf Promenade und Seeweg | ✅ (AP80, im Bild noch nicht bestätigt) |
| 92 | Vögel | Schwärme über Feldern und Hafen | ✅ (AP80) |
| 93 | Tageszeiten | Morgen, Tag, Abend nach 05 §4.2 | ✅ (AP71) |
| 94 | Laternen leuchten abends | warmes Licht, Lichtkegel | ✅ (AP71: Leuchtköpfe glühen abends; AP92: warme Lichtflecken auf dem Boden) |
| 95 | Fenster leuchten abends | zufällige Fenster im Fassaden-Shader | ✅ (AP71; AP99: Räume mit Tiefe und Deckenlampe) |
| 96 | Regen und nasse Straßen | Glanz auf Asphalt, Pfützen | ✅ (AP79; AP95: Tropfenringe, Gischt) |
| 97 | Jahreszeiten | Laub im Herbst, Schneeränder im Winter (05 §4.3) | ✅ (AP79; AP97: Schneefall, Schneehaufen, Eis; AP98: Morgennebel) |
| 98 | Rauch aus Schornsteinen | im Winter über Oberdorne | ✅ (AP80) |
| 99 | Wolken | ziehende Wolken und Schatten | ✅ (AP76: stehende Wolken; AP100: ziehende Wolken mit Schatten auf dem Boden) |
| 100 | Umgebungsgeräusche | Diesel, Flex, Möwen am Hafen, Vögel (05 §10.1) | ✅ (AP81: selbst erzeugte Klänge; AP102: Glocken, Möwen, Grillen) |

## Bauplan

- **Runde 1 (AP63, gebaut 2026-12-01):** Nr. 4, 5, 6, 7, 21, 22, 23, 24, 57, 58 – Straßenmöbel und Land, alles als MultiMesh in 200-m-Kacheln. Gezählt im Weltlauf: 400 Linden, 102 Bänke mit Mülleimer, 450 Poller, 23 Haltestellen, 2 Ortstafeln, 66 Leitpfosten, 101 Strommasten, 144 Heuballen, dazu Zebrastreifen an den Kreuzungen.
- **Runde 2 (AP65, gebaut 2026-12-01):** Satteldächer (153) auf Wohnhäusern in Seegrund, Oberdorne und teils Walbek, Attika (205) mit Dachtechnik (220) in Mitte und Lindhafen, Sockel an jedem Haus, 96 Hecken in Seegrund, 90 parkende Autos (Einfahrten, Walbeker Straße; Klassen je Region), 72 Schilder Fußgängerüberweg, Tempo-Schilder an den Ortseinfahrten, Baumkronen mit Kugelnormalen. Tankstelle (16) und Preisschilder (34) folgten in AP68.
- **Runde 3 (AP70–AP73, gebaut 2026-12-02):** Fassaden neu (gerade, zentrierte Fenster mit Bank, Sturz und Laibung, Vorhänge, Gesims, Backstein, Schaufenster und Haustüren), Tageszeit mit Sonne nach Spieluhr und erleuchteten Fenstern und Laternen am Abend, Wahrzeichen Rathaus, Kirche und Schornstein, bewegtes Wasser. Dazu Walbeks Hafen (AP74): Sheddächer, Kai, Portalkräne, Container, Paletten. Noch offen: Lkw an Rampen (43), Reifenstapel (44).
- **Runde 4 (AP75, gebaut 2026-12-02):** 16 Waldstücke mit 683 Nadelbäumen, 448 Büsche, 1193 Schilfbüschel, 140 Findlinge, Wiesenblumen im Gras. Noch offen: Hügel (83), Böschungen (86), Felder und Zäune in Oberdorne (59, 60).
- **Runde 5 (AP76–AP78, gebaut 2026-12-02):** Wolkenhimmel, Hügel am Horizont, 34 Felder mit Furchen, Weidezäune, Lkw an Hallen, Reifenstapel, Verkaufsraum mit Innenleben. Runde 6 (AP79–AP80): Regen, Jahreszeiten, Rauch, Vögel, Radfahrer, Brückengeländer, Leitplanken, Kanaldeckel und Gullys. Noch offen u. a.: Ton (100).
- **Runde 7 (AP86–AP89, gebaut 2026-12-02):** die letzten 27 offenen Objekte – Grauthal-Mitte (Kopfsteinpflaster, Rathausplatz mit Brunnen, Minikreisel, neue Ampeln mit Gelb, Krankenhaus, Cafés mit Markisen, Fahrradständer), Walbek (Gleisreste, Gleisstumpf mit Güterwagen, Werkstatt Kessel, Firmenschilder, Schlaglöcher), Seegrund (Kies, Doppelgaragen, Briefkästen, Bootsanhänger, Uferpromenade), Oberdorne (Klassikerhalle, Hohlweg, Feldkreuze, Wegweiser, Traktoren), Lindhafen und Rand (Skyline, Zollhof, Nordkranz-Zentrale, Autobahn mit Auffahrt, Widerlager, Parkbuchten). Code in `skripte/welt_ortsbild.gd`. **Damit sind alle 100 Objekte gebaut** (einige als einfache Fassung, siehe Anmerkungen in der Tabelle). Draw Calls im Weltlauf 484 → 560 (Budget 600).
- **Runde 8 (AP90–AP93, gebaut 2026-12-02):** Feinschliff in der Nähe – Gelenkfiguren statt Kapseln für Fußgänger und Wartende (90), Nahgras mit Weltmaske, ruhigeres Kopfsteinpflaster in der Ferne, Böschungen mit Kollision, Abendprüfung in Forward+.
- **Runde 9 (AP94–AP96, gebaut 2026-12-02):** drei Laubbaumarten mit Ästen und unregelmäßiger Krone (auch die Straßenlinden), Wind im Laub, Tropfenringe in Pfützen, Gischt hinter dem Auto bei Regen, spürbare Schlaglöcher.
- **Runde 10 (AP97–AP99, gebaut 2026-12-03):** Winter (Schneefall, Schneehaufen am Bordstein, Eis auf dem Wasser, Boote und Strandschirme nur im Sommer), Morgennebel über See, Dorne und Land, Räume hinter allen Fenstern (Interior Mapping) mit Regalen in den Läden.
- **Runde 11 (AP100–AP102, gebaut 2026-12-03):** ziehende Wolken mit Wolkenschatten, Scheinwerfer mit Lichtkegeln im Verkehr und Spotlicht am eigenen Auto, Glocken zur vollen Stunde, Möwen am Hafen, Grillen an Sommerabenden.
- **Runde 12 (AP103–AP106, gebaut 2026-12-03):** gute Dächer (Walm- und Mansarddach, Gauben, Schornsteine, Ziegel-Shader mit Moos und Schnee), Siedlungen mit Wohnwegen, Wendehammern und Reihenhäusern, mehr Menschen (110 Fußgänger, Sitzende, Gruppen, Kinder; Figuren mit Knien), Leute drehen sich um und grüßen.
- **Runde 13 (AP107–AP109, gebaut 2026-12-03, Vorschlag Claude):** Vorgärten mit Plattenweg, Tor, Briefkasten und Mülltonnen, Hecken, Holz- und Metallzäune, Gärten mit Wäschespinne, Trampolin und Gerätehaus, Spielplätze hinter den Wendehämmern mit Kindern, Balkone und Blumenkästen im Fensterraster, Tagesablauf der Leute und Hunde an der Leine.
- **Runde 14 (AP110–AP112, gebaut 2026-12-03, Vorschlag Claude):** Wochenmarkt mittwochs und samstags auf dem gepflasterten Kippenfeld, Hafenfest im Juni mit Festzelt, Buden, Karussell und Lichterketten, Innungsstand im Januar, Baustellen mit Rohbau, Kran und Leitungsbau, Bauarbeiter in Warnkleidung zur Arbeitszeit.
