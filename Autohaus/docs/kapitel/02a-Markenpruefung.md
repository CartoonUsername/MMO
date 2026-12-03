# Kapitel 2a – Markenprüfung: jeder erfundene Name einmal nachgeschlagen

**Stand:** 2026-11-27 · **Gehört zu:** `docs/kapitel/02-Fahrzeugkatalog.md`, `daten/fahrzeuge.json`
**Status:** *Vorschlag (Claude)*. Diese Datei ist **kein Rechtsrat** und **keine Registerrecherche**. Sie protokolliert, was eine Websuche am 2026-11-27 zu jedem erfundenen Namen gezeigt hat – nicht mehr.

---

## 1. Warum diese Datei existiert

Vorgabe **V4** des Projektinhabers: erfundene Marken statt Lizenzen, „angelehnt an reale Vorbilder, aber eigenständig". Die Arbeitsanweisung schärft das: keine Namen, Wortmarken, Logos, Schriftzüge, Kühlergrill-Formen oder Modellbezeichnungen, die **mit einer realen Marke verwechselbar** sind. Jeder erfundene Name wird deshalb einmal gesucht und das Ergebnis aufgeschrieben – auch dann, wenn nichts gefunden wurde. Ein Katalog mit 8 Marken und 64 Modellen ist 72 Namen; ohne Protokoll wüsste später niemand, welche geprüft sind.

Der Katalog verwendet **keinen** realen Marken- oder Modellnamen. Alle Orte (Grauthal, Walbek, Seegrund, Oberdorne) und Personen stammen aus dem Kanon und sind dort geprüft (`daten/kanon.json`, `welt.namenspruefung`).

---

## 2. Verfahren, und was es nicht kann

| Punkt | Inhalt |
|---|---|
| **Werkzeug** | Websuche (`WebSearch`), eine Abfrage je Name, Suchbegriff in Anführungszeichen plus Kontextwörter (`car model brand`, `company`, `Automarke Firma Ort`). |
| **Bewertet wurde** | Gibt es den Namen als **Automarke**, **Fahrzeugmodell**, **größere Firma** oder **Ortsname**? |
| **Datum** | 2026-11-27, alle Abfragen am selben Tag. |
| **Was das Verfahren nicht ist** | Keine Abfrage beim DPMA, EUIPO oder WIPO. Kein Handels- oder Firmenregister. Keine Prüfung in anderen Schriftsystemen. Keine Bildzeichen- oder Logoprüfung. Keine Prüfung auf Klangähnlichkeit nach markenrechtlicher Methode. |
| **Fehlerrichtung** | Die Suche findet **zu wenig**, nicht zu viel: kleine, regionale oder sehr neue Marken tauchen in Suchzusammenfassungen oft nicht auf. Ein „kein Treffer" in der Tabelle heißt deshalb **„in dieser Suche nicht gefunden"**, nicht „existiert nicht". |
| **Konsequenz** | Vor einer Veröffentlichung (Steam-Seite, Trailer, Store-Text) ist eine echte Markenrecherche nötig – mindestens DPMA und EUIPO für die acht Markennamen, Klasse 12 (Fahrzeuge) und Klasse 28 (Spiele). Das steht so auch in `KONZEPT.md` Abschnitt 13. |

**Risikostufen in den Tabellen**

| Stufe | Bedeutung | Folge |
|---|---|---|
| **niedrig** | Kein Treffer, oder nur Namen aus einer anderen Branche mit abweichender Schreibweise. | behalten |
| **mittel** | Exakte oder fast exakte Namensgleichheit mit einer echten Firma oder einem echten Ort, aber **keine Automarke und kein Fahrzeugmodell**. | behalten, Ersatzname in Reserve, vor Veröffentlichung erneut prüfen |
| **hoch** | Treffer als **Automarke oder Fahrzeugmodell**. | umbenennen |

---

## 3. Die acht Markennamen

Die Markennamen stehen im Kanon (`daten/kanon.json`, Liste `marken`) und sind dort schon einmal geprüft worden (`welt.namenspruefung`, 2026-11-27). Sie wurden hier **ein zweites Mal unabhängig** gesucht – und dabei sind zwei Treffer aufgetaucht, die die erste Prüfung nicht gezeigt hat.

| Marke | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|
| **Vorlander** | `"Vorlander" car brand automobile manufacturer` | Kein Treffer. Nächste Namen in den Trefferlisten deutscher Marken: Voisin, Vauxhall, Brennabor, Wanderer – alle anders im Wortstamm. | niedrig | behalten |
| **Mirell** | `"Mirell" car brand automobile company` | Kein Treffer. Nächste: **Auto Mirage** (Italien, 1974–1987, Rastignano/Bologna), **Magneti Marelli** (Zulieferer). Beide deutlich anders geschrieben. | niedrig | behalten |
| **Berghauer** | `"Berghauer" Automarke Firma Ort` | Keine Automarke. Gefunden: **Kai Berghäuser** (Autohändler, Oberbiel bei Wetzlar), **Autohaus Berghaus** (Remscheid), **Autohaus Berghorn**. Alles Händler, keine Hersteller; alle mit Umlaut oder anderem Stamm. | niedrig | behalten |
| **Kaldra** | `"Kaldra" brand company car` | Kein Treffer. Nächste: **Kalmar Automotive** (Karosseriebauer, anderes Wort). | niedrig | behalten |
| **Nirako** | `"Nirako" company brand` | Kein Treffer. Nächste: **Niraku Co., Ltd.** (Markeninhaberin, Telekommunikation), **Niroka** (Marke, Vietnam), **Nira Natural**. Alle aus anderen Branchen. | niedrig | behalten |
| **Valtor** | `"Valtor" car brand company` | **TREFFER.** **Valtor Company**, Argentinien: Kleinserienhersteller, erstes Modell **Eaglon** (V8-Supersportwagen, Verbundwerkstoff-Karosserie, rund 100 geplante Exemplare), vorgestellt auf der Autoclásica 2026, Vorgänger-Konzept „Azor GT" 2025, Geschäftsführer Sergio Arias. Dazu **Valtor Energy** (Ventile, Energietechnik). | **hoch** | **Umbenennung vorgeschlagen** – siehe Abschnitt 5 |
| **Torrek** | `"Torrek" brand company` | Kein Treffer. Nächste: **Torrey** (Marke von Tor Rey Refrigeration, Waagen und Fleischereimaschinen). Andere Schreibweise, andere Branche. | niedrig | behalten |
| **Nuvolt** | `"Nuvolt" company brand electric` | **TREFFER (keine Automarke).** **Nuvolt Ltd** (Cardiff: Solar, Batteriespeicher, Ladepunkte), **Nuvolt Corp Inc** (börsennotiert, mit Tochter Agrivolt), **Nuvolt Electrical Services** (Georgia, USA), **NuVolt Electrical** (Australien). Kein Fahrzeughersteller, aber exakte Namensgleichheit – und eine der Firmen arbeitet an **Ladeinfrastruktur**, also im Umfeld unserer Elektromarke. | **mittel** | **Umbenennung vorgeschlagen** – siehe Abschnitt 5 |

---

## 4. Die 64 Modellnamen

Alle Modellnamen sind in diesem Durchgang neu erfunden und einzeln gesucht worden. Spalte „Ergebnis" nennt den nächsten gefundenen Namen, nicht den besten Treffer der Suchmaschine.

### 4.1 Vorlander (10)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Kurant | `"Kurant" car model brand automobile` | Kein Treffer. Nächste: **Durant** (US-Hersteller 1921–1932, erloschen). | niedrig | behalten |
| Veldo | `"Veldo" car model brand` | Kein Treffer. Nächste: **Velie** (US 1908–1928), **VELAM** (Isetta-Lizenz 1956), „Velos XR" (3D-Modell, kein Fahrzeug). | niedrig | behalten |
| Marnot | `"Marnot" brand company car place` | Kein Treffer. Nächste: **Marot-Gardon** (Frankreich 1899–1904), **Marmon** (USA 1902–1933), **Maridet**. | niedrig | behalten *(Ersatz für „Marnet", siehe 5)* |
| Kastral | `"Kastral" brand company name` | Kein Treffer. Nächste: **Kästle** (Ski), **Kastel srl** (Möbel), **Kastra Elion** (Wodka). | niedrig | behalten |
| Brondt | `"Brondt" car model brand company` | Kein Treffer. Nächste: **Brandt** (Frankreich 1948–1950), **Brons** (Motoren, NL), **Brennabor**. | niedrig | behalten |
| Tilmar | `"Tilmar" car model brand company` | Kein Treffer. Nächste: **Bilmar** (GB 1971–1972, Kleinserie). | niedrig | behalten |
| Welmar | `"Welmar" brand company car` | Kein Treffer. Nächste: **Weltmeister / WM Motors** (China, Elektro) – gleiche Anfangssilbe, anderes Wort. | niedrig | behalten |
| Hespen | `"Hespen" place company car` | Kein Treffer. Nächste: **Hespert** (Ortsname in einem Mietwagen-Verzeichnis). | niedrig | behalten |
| Orbin | `"Orbin" car model brand company` | Kein Treffer. Nächste: **Corbin** (USA 1904–1912), **Orbit** (USA, erloschen), **Orbis Wheels** (Räder). | niedrig | behalten |
| Dalmen | `"Dalmen" car model brand place` | Kein Treffer. Nächste: **Dalziel/DLM** (GB 1913–1920), **Dalat** (Vietnam 1969–1975), **Dallas** (F 1981–2009), Ortsnamen „Dalem"/„Dalen". | niedrig | behalten |

### 4.2 Mirell (8)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Velmara | `"Velmara" brand company car model` | Kein Treffer. Nächste: **VELAM**, **Velie**, **Vencer** (NL, Sportwagen). | niedrig | behalten |
| Ondrav | `"Ondrav" brand company name` | Kein Treffer. Nächste: **Ondrives US Corp** (Zerspanung), **ORRAV LLC**, Marke **ONDAVI** (Klasse 5). | niedrig | behalten |
| Serafel | `"Serafel" brand company name` | Kein Treffer. Nächste: Marken **SERABEL** (Kosmetik, angemeldet), **SARFEL** (Kleidung), **Serafini** (Schuhe, Italien). | niedrig | behalten |
| Castrade | `"Castrade" brand company name` | Kein exakter Treffer. Nächste: **Castrads Ltd** (Gusseisen-Heizkörper, Stockport, 65 Beschäftigte) – andere Endung, andere Branche. | niedrig | behalten |
| Malvoit | `"Malvoit" name brand` | Kein Treffer. Nächste: **Mauvilac**, **Malvi & Co.**, Marke **MALVAC**. | niedrig | behalten |
| Lirande | `"Lirande" brand company name` | Kein Treffer. Nächste: **Leranda** (Shenzhen, Leuchten), **Lirene**, **Lierac** (Kosmetik). | niedrig | behalten |
| Celvora | `"Celvora" brand company name` | Kein Treffer. Nächste: Marken **CELORA**, **CELVORI**, **CELVORO**, **KELVORA** – alle kleine Anmeldungen in Kosmetik, Spielwaren oder Haushalt. | niedrig | behalten |
| Solvarde | `"Solvarde" brand company name` | Kein Treffer. Nächste: **Solgaard** (Gepäck, New York), **Solvalt Inc.**, **Solvis** (Kroatien, Solar). | niedrig | behalten |

### 4.3 Berghauer (8)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Trutz | `"Trutz" Marke Fahrzeug Firma` | Keine Fahrzeugmarke. Nächste: **Tautz** (Leipzig 1921–1923, Motorroller), **Trupp Automobile** (Händler). | niedrig | behalten |
| Felsgang | `"Felsgang" Marke Firma Ort` | Kein Treffer, weder Firma noch Ort. Nächster Ortsname: **Felsberg** (Schweiz/Sachsen). | niedrig | behalten |
| Kargstein | `"Kargstein" Ort Firma Marke` | Kein Treffer. Nächste: Ort **Karlstein** (bei Frankfurt), Firma **Karg Bau GmbH** (Alzenau). | niedrig | behalten |
| Haldrik | `"Haldrik" brand company name` | Kein Treffer. Nächste: **HALDRUP GmbH** (Ilshofen, Maschinen, Marke 2015 gelöscht), **HALD Products**, **HALDI Inc.**, **Haldex**. | niedrig | behalten |
| Urwang | `"Urwang" place company name` | Kein Treffer. Nächste: **URWIZARDS** (Marke), **Urvin**, „Uwang Young". | niedrig | behalten |
| Stollgrat | `"Stollgrat" Marke Firma Ort` | Kein Treffer. Nächste: **Stollen Bergbau und Vortriebs GmbH** (Leoben), **Almenland Stollenkäse**. | niedrig | behalten |
| Grobach | `"Grobach" Ort Firma Marke` | Keine Marke, kein Ort. Gefunden: **„In der Grobach"** als Straßenname in Florstadt (Hessen), Sitz der Firma etimark; ähnlich: **Gronbach** (Zulieferer, Neumarkt). | niedrig | behalten – Straßenname, keine Marke |
| Lastwang | `"Lastwang" Marke Firma` | Kein Treffer. Die Suche lieferte nur allgemeine Erklärungen zu Firma und Marke. | niedrig | behalten |

### 4.4 Kaldra (8)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Vispen | `"Vispen" brand company name` | Kein Treffer. Nächste: Marken **VISEN** (Haushalt), **RISPEN**, **VISPRONET**. | niedrig | behalten |
| Minko | `"Minko" car model brand` | Kein Treffer. Nächste: **Minikraft Models** (Modellautos), **MINI GT** (Modellautos), **MINI** (BMW) – „Mini" ist eine reale Marke, „Minko" ein anderes Wort. | niedrig | behalten |
| Tavo | `"Tavo" car model brand company` | Kein Treffer. Nächste: **TAMO** (Tata-Submarke, 2017 eingestellt), **Cupra Tavascan** (reales Modell, anderer Name). | niedrig | behalten |
| Rilko | `"Rilko" brand company name` | Kein Treffer. Nächste: **Railko Limited** (Lagerwerkstoffe, 1957), **RILKONE**, **RYLKO** (Schuhpflege). | niedrig | behalten |
| Pindo | `"Pindo" brand company car model` | Kein Treffer. Nächste: **Pardo Cars** (Mexiko, Kleinstwagen), **Pininfarina**. | niedrig | behalten |
| Zamber | `"Zamber" brand company name` | Kein exakter Treffer. Nächste: **Zamberg Corp** (Onlinehandel, gegründet 2005), **ZAMBCO**, **ZAMBERLAN** (Bergschuhe). | niedrig | behalten |
| Flinka | `"Flinka" brand company name` | Kein Treffer. Nächste: **Flink SE** (Lebensmittel-Lieferdienst, Berlin), **Fliink ApS** (Dänemark). | niedrig | behalten |
| Nosko | `"Nosko" brand company car` | Keine Fahrzeugmarke. Gefunden: **Nosko Manufacturing Inc.** (Schiller Park, Illinois, Zerspanung, über 40 Jahre), **Nosco Plastics**. | niedrig | behalten – andere Branche |

### 4.5 Nirako (9)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Sakuno | `"Sakuno" brand company name` | Kein Treffer. Nächste: **Sakunohana Shuzo** (Sake-Brauerei, Nagano, 1892), **SUKENO**, **Sakurao**. | niedrig | behalten |
| Tomaki | `"Tomaki" brand company name` | **Zwei kleine Marken** mit genau diesem Namen, beide Klasse 28 (Spielwaren/Sport), Inhaber Einzelpersonen in Fujian und Jiangxi. Keine Automarke, keine größere Firma. | niedrig | behalten – andere Klasse, Kleinstanmeldung |
| Yurano | `"Yurano" brand company name` | Kein Treffer. Nächste: **YURANDA**, **YORAN**, **YURANM**, **YURANA** – alle Kosmetik- oder Haushaltsmarken. | niedrig | behalten |
| Hokaze | `"Hokaze" brand company name` | **Produktname gefunden:** „HOKAZE – Session IPA" der **Kyoto Nude Brewery** (Craft-Bier, Japan). Keine Firma dieses Namens, keine Automarke. | niedrig | behalten – anderes Produkt, kein Unternehmensname |
| Meiryu | `"Meiryu" brand company name` | Kein Treffer. Nächste: Marke **MEIRYO** (Meiryo Product Lab LLC), **Meiri Shurui** (Sake, Ibaraki), **MEIRITZ**. | niedrig | behalten |
| Shirano | `"Shirano" brand company car` | Kein Treffer. Nächste: Ort **Shirasu**, Zulieferer **Shiroki**. | niedrig | behalten |
| Akizuna | `"Akizuna" brand company name` | Kein Treffer. Nächste: **Akishika Shuzo** (Sake, Osaka), **Kizuna Consulting**, **Akita Food**. | niedrig | behalten |
| Ryomi | `"Ryomi" brand company name` | Kein exakter Treffer als Firma. Nächste: Marke **RYOMA** (Haushalt, Shenzhen), **RYOMI SEIKATU** (aufgegebene Anmeldung), **Ryoma Golf** (Tokio). | niedrig | behalten |
| Kuroma | `"Kuroma" brand company name` | **Eine Marke** mit genau diesem Namen: KUROMA, Shenzhen, Klasse 5 (Insektenschutzmittel), registriert 2026. Keine Automarke. | niedrig | behalten – andere Klasse |

### 4.6 Valtor (9)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Regenta | `"Regenta" brand company car` | Kein Treffer. Nächste: **Opel Regent** (1928–1929, erloschen, „kein Regent hat überlebt"), **Regent Motor Company** (GB, Hochzeitsautos auf Taxi-Chassis), **Regent Car Sales** (Australien). Ähnlich, aber anderes Wortende. | mittel | behalten, Reserve: „Rondeta" |
| Imperon | `"Imperon" brand company car` | Kein Treffer. Nächste: **Impéria** (Belgien 1904–1958), **Imperial** (Chrysler 1955–1975, 1981–1983), „Imperion Motors" (Spielforum, kein Hersteller). | niedrig | behalten |
| Senvoir | `"Senvoir" brand company name` | Kein Treffer. Nächste: **SENVIET** (Marke, Vietnam), **Sensoire**, **Senvee Inc.** | niedrig | behalten |
| Nobila | `"Nobila" brand company car` | Kein Treffer. Nächste: **Nobel Automotive** (Zulieferer, Toljatti), **Noble** (GB, Sportwagen, seit 1999), **Nobe** (Dreirad-Elektroauto). | niedrig | behalten |
| Castellis | `"Castellis" brand company name` | Kein exakter Treffer. Nächste: Marke **CASTELLS** (Lebensmittel, USA), **Castelli** (Radbekleidung, Italien), **Paolo Castelli**, **De Castelli**. | niedrig | behalten |
| Tribun | `"Tribun" Automodell Marke Auto` | Kein Treffer als Modell oder Marke. Die Suche lieferte nur allgemeine deutsche Fahrzeugportale. | niedrig | behalten |
| Legat | `"Legat" Automodell Automarke` | Kein Treffer. Nächste: **Auto Léger** (Frankreich 1904–1907), **US Legend Cars**, **Legacy Automotive Group**. | niedrig | behalten |
| Rondale | `"Rondale" brand company car` | Kein Treffer. Nächste: **Kia Rondo** (reales Modell, anderes Wort), Marke **RONDO**, Ortsname **Rhondda**. | niedrig | behalten *(Ersatz für „Corvent", siehe 5)* |
| Orventa | `"Orventa" brand company name` | Kein Treffer. Nächste: **Orventra Ltd**, Marken **ORVANTA** (Spielwaren), **ORVONTA**, **ORIVANTA**. | niedrig | behalten *(Ersatz für „Veritor", siehe 5)* |

### 4.7 Torrek (6)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Falkar | `"Falkar" brand company car` | Kein Treffer. Nächste: **Fal-Car / F.A.L. Motor Company** (Chicago 1909–1914), **Falcon** (mehrere erloschene Marken), **Falke** (Deutschland), **Falcomotive** (belgischer Händler). | niedrig | behalten |
| Grevin | `"Grevin" brand company car` | Kein Treffer. Nächste: **Automobiles Grégoire** (F, ab 1902), **Gruau** (F, Fahrzeugumbau). | niedrig | behalten *(Ersatz für „Spiran", siehe 5)* |
| Zendar | `"Zendar" brand company car` | Kein Treffer. Nächste: **Zenith** (britischer Dienstwagen-Anbieter), **Zipcar**. | niedrig | behalten |
| Ravell | `"Ravell" brand company car` | Kein Treffer. Nächste: **Ravel** (Besançon, ab 1922, erloschen), „Ravellon" (Spiel-Asset, erklärt ausdrücklich erfunden), **Ravon**. | niedrig | behalten |
| Duvent | `"Duvent" brand company name` | Kein Treffer. Nächste: **DuraVent / Duravent Group** (Lüftungstechnik), **Duovent**, **DUO-VENT**, **DUAL-VENT**. | niedrig | behalten |
| Nevril | `"Nevril" brand company name` | Kein Treffer. Nächste: Marken **NEVTRIL** (Klasse 5), **NEOTRIL**, **NEOVILI** (Kosmetik). | niedrig | behalten |

### 4.8 Nuvolt (6)

| Modell | Suchbegriff | Ergebnis | Risiko | Entscheidung |
|---|---|---|---|---|
| Amperis | `"Amperis" brand company name` | Kein Treffer in dieser Suche. Nächste: **Amperics Inc.** (Energiespeicher, Kalifornien), **Ampere Computing** (Halbleiter), **Amperon**, **Ampericon**, **Amper Technologies**, **Amperus** (Ladepunkte). Das Wortfeld „Amper…" ist in der Elektrobranche dicht besetzt. | mittel | behalten, Reserve: „Tarnix" (geprüft, frei) |
| Celvan | `"Celvan" brand company name` | Kein Treffer. Nächste: Marken **CEVAN** (gelöscht), **Célav** (aufgegeben), **CELVÉE**, **Celvivo** (Biotechnik, Dänemark). | niedrig | behalten |
| Elenta | `"Elenta" brand company name` | Kein Treffer. Nächste: **Elentic LLC** (Beratung), **Elementa** (Norwegen, Innenarchitektur), **ELENELEN SRL**. | niedrig | behalten |
| Neovan | `"Neovan" brand company name` | Kein Treffer. Nächste: Marke **NEOVN** (Nagelpflege), **Neova** (Finnland), **Neavan Tech** (Shanghai), **Neovendis** (Frankreich). | niedrig | behalten |
| Ostral | `"Ostral" brand company car` | Kein Treffer. Nächste: „ostaralab.com" (Branche unklar), Ortsname **Ostra**. | niedrig | behalten *(Ersatz für „Pulsan", siehe 5)* |
| Bevano | `"Bevano" brand company name` | Kein Treffer. Nächste: **Bevana** (Getränkebranche, Lakeland/Florida), **Bevcanna**, **Bevanda LLC**. | niedrig | behalten *(Ersatz für „Kinetis", siehe 5)* |

---

## 5. Verworfene Namen – und warum

Das ist der wichtigste Teil dieser Datei: zehn Namen sind **wegen eines Treffers ausgetauscht** worden. Sie stehen hier, damit niemand sie versehentlich wieder einführt.

| Verworfener Name | war gedacht als | Treffer, der ihn verworfen hat | Ersatz |
|---|---|---|---|
| **Saleon** | Mirell-Limousine | **Saleen** (USA, Corona/Kalifornien, seit 1983, Steve Saleen; Modelle S7, S1, 302 Mustang). Ein Buchstabe Unterschied zu einer aktiven Sportwagenmarke. | entfallen, ersetzt durch **Lirande** |
| **Cordant** | Mirell-Limousine | **Cord** (USA, Auburn Automobile Company, 1929–1937, L-29 und 810/812; 2017 Wiederbelebungsversuch). „Cord" ist als Wortanfang enthalten. | entfallen, ersetzt durch **Celvora** |
| **Bellune** | Mirell-Cabrio | **Belluno** (Stadt und Provinz in Italien) und **Belluna** (Modemarke, NL). Ortsname mit einem Buchstaben Abstand. | entfallen, ersetzt durch **Solvarde** |
| **Kosen** | Nirako-Kompaktwagen | **Cos Kosai 3 / Kosai 5** – reale Modellnamen der Changan-Submarke Cos. Modellname mit einem Buchstaben Abstand. | **Hokaze** |
| **Veritor** | Valtor-Oberklasse | **BD Veritor** – lebende Wortmarke von **Becton, Dickinson and Company** (Medizindiagnostik, Franklin Lakes). Exakte Namensgleichheit mit dem Produkt eines Großunternehmens. | **Orventa** |
| **Corvent** | Valtor-SUV | **CorVent Medical Inc.** (Fargo, Beatmungsgeräte, Marke CORVENT seit 2024) und **Corvent International Ltd.** | **Rondale** |
| **Spiran** | Torrek-Sportwagen | **Spira** (realer Kleinwagen mit Schaumstoffkarosserie) und **Oullim Spirra** (koreanischer Sportwagen). Beides dieselbe Fahrzeuggattung wie unser Modell. | **Grevin** |
| **Pulsan** | Nuvolt-Kompaktwagen | **Nissan Pulsar** (weltbekanntes Modell, in Europa als Alfa Romeo Arna umgelabelt) und **Pulsar EV Inc.** Ein Buchstabe Unterschied zu einem bekannten Fahrzeugmodell. | **Ostral** |
| **Kinetis** | Nuvolt-Kompaktwagen | **Kinetis** – Mikrocontroller-Familie von **NXP** (vormals Freescale), über 600 Bausteine, aktive Produktlinie mit Automotive-Serien (E, EA). Exakte Namensgleichheit mit einer Produktlinie im Fahrzeugumfeld. | **Bevano** |
| **Solvar** | Nuvolt-Modell | **Solvar Limited** (ASX: SVR, vormals Money3, Bundoora/Victoria) – **Fahrzeug- und Privatkredite**. Exakte Namensgleichheit mit einem börsennotierten Unternehmen, das Autofinanzierung betreibt, also direkt in unserem Themenfeld. | entfallen (Nuvolt hat 6 Modelle) |
| **Marnet** | Vorlander-Mittelklasse | **Autohaus Marnet GmbH & Co. KG** (Bad Nauheim, Volkswagen-Händler, seit 2023 Teil der Händlergruppe AVEMO; Geschäftsführer Niels Marnet). Exakte Namensgleichheit mit einem real existierenden Autohaus – in einem Spiel über Autohäuser besonders unglücklich. | **Marnot** |
| **Tamuro** | Importmarke (Kanon) | **Tamura Corporation** (Elektronik, Japan). Schon vor dieser Prüfung im Kanon verworfen (`welt.namenspruefung`). | **Nirako** |

---

## 6. Die zwei offenen Markennamen

Markennamen stehen im Kanon, und `docs/kapitel/00-Kanon.md` Abschnitt 14 verbietet, eine Kanon-ID still zu ändern: *„Vorschläge zur Umbenennung oder Streichung – als Textvorschlag im eigenen Kapitel, nie als stille Änderung des Kanons."* Deshalb benutzt `daten/fahrzeuge.json` weiterhin `valtor` und `nuvolt`. Die Umbenennung ist eine **Entscheidung des Projektinhabers**, und sie ist billig, solange der Katalog nur aus Daten besteht.

### 6.1 Valtor – Risiko hoch, Umbenennung empfohlen

| Punkt | Inhalt |
|---|---|
| **Fund** | Valtor Company, Argentinien, baut den Supersportwagen **Eaglon** in rund 100 Exemplaren; Vorstellung auf der Autoclásica 2026. |
| **Warum das zählt** | Es ist eine **echte, aktive Automarke mit genau diesem Namen**. Dass sie klein und südamerikanisch ist, ändert nichts an der Gattung: Automobilhersteller. Unser Valtor ist eine Premiummarke mit Sportwagen – also dasselbe Feld. |
| **Vorschlag** | **Valdorn**. Geprüft am 2026-11-27 (`"Valdorn" brand company name`): kein Treffer; nächste Namen sind **VALDORENA** (Marke, Leuchten), **VALDOR** (zwei gelöschte Marken, Lebensmittel und Elektronik), **Valdor Fiber Optics**, **VALDOTEK**. Risiko niedrig. |
| **Alternativen, falls „Valdorn" nicht gefällt** | müssten einzeln geprüft werden; der Kanon-Charaktertext („Premiummarke mit hohem Neupreis, steilem Wertverlust, teuren Teilen") bleibt unberührt. |
| **Aufwand der Umbenennung** | Eine Zeile in `kanon.json` (`marken[].id`, `name`), die Modell-IDs in `fahrzeuge.json` (9 Stück), die Tabellen in `02-Fahrzeugkatalog.md`. Nach der ID-Regel `stabilitaet` bleibt die alte ID mit `ersetzt_durch` stehen, falls schon Spielstände existieren – das ist hier noch nicht der Fall. |

### 6.2 Nuvolt – Risiko mittel, Umbenennung empfohlen

| Punkt | Inhalt |
|---|---|
| **Fund** | Mehrere Firmen heißen genau so, darunter **Nuvolt Ltd** (Cardiff: Solar, Speicher, **Ladepunkte**) und **Nuvolt Corp Inc** (börsennotiert). Keine davon baut Fahrzeuge. |
| **Warum das zählt** | Keine Verwechslung mit einer Automarke, aber eine der Firmen arbeitet an Ladeinfrastruktur – das ist das Umfeld einer Elektroauto-Marke, und dort ist eine Verwechslung denkbar. |
| **Vorschlag** | **Nuvaris**. Geprüft am 2026-11-27 (`"Nuvaris" brand company name`): kein Treffer; nächste Namen **Nuvara** (Medizintechnik), **NUVARX**, **NUVAR**, **Nuvera Medical**. Risiko niedrig. |
| **Wenn der Inhaber ablehnt** | Dann bleibt „Nuvolt" mit dem Vermerk, dass vor der Veröffentlichung eine Markenrecherche in Klasse 12 und 28 nötig ist. Das Risiko ist tragbar, aber es ist bekannt – und das ist der Unterschied. |

---

## 7. Was noch zu tun ist

| Nr | Aufgabe | Wann |
|---|---|---|
| 1 | Entscheidung des Inhabers zu **Valtor** und **Nuvolt**. | vor dem nächsten Kapitel, das Marken benutzt |
| 2 | **DPMA- und EUIPO-Abfrage** für die acht Markennamen, Klasse 12 (Fahrzeuge) und Klasse 28 (Spiele). Kostenlos möglich, dauert pro Name Minuten. | vor der Steam-Seite (M4) |
| 3 | Dieselbe Abfrage für die Namen mit Risiko **mittel**: Regenta, Amperis. | vor der Steam-Seite (M4) |
| 4 | Prüfung der **Bildzeichen**: Logo, Schriftzug, Kühlergrill-Silhouette. Diese Datei prüft nur Wörter. Für Formen gilt dieselbe Regel: angelehnt ja, verwechselbar nein. | sobald Optik entsteht (M4) |
| 5 | Prüfung in **anderen Sprachräumen** (unbeabsichtigte Bedeutungen, besonders bei „Tavo", „Minko", „Trutz", „Nosko"). | vor dem Release |
| 6 | Diese Datei bei **jedem neuen Modellnamen** fortschreiben. `tools/validate_fahrzeuge.py` warnt, wenn ein Modellname aus `fahrzeuge.json` hier fehlt. | laufend |

---

## 8. Zusammenfassung in Zahlen

| Größe | Wert |
|---|---|
| Geprüfte Namen insgesamt | **74** (8 Marken, 64 Modelle, 2 Ersatz-Markennamen) |
| Davon Risiko niedrig | 70 |
| Davon Risiko mittel | 3 (Nuvolt, Regenta, Amperis) |
| Davon Risiko hoch | 1 (Valtor) |
| Namen wegen eines Treffers verworfen | **11** in diesem Durchgang (plus „Tamuro" aus der Kanon-Prüfung) |
| Treffer als reale **Automarke** | 1 (Valtor) |
| Treffer als reales **Fahrzeugmodell** | 4 (Saleon→Saleen, Kosen→Kosai, Spiran→Spira/Spirra, Pulsan→Pulsar) |
| Treffer als **größere Firma** | 5 (Veritor→BD, Corvent→CorVent Medical, Kinetis→NXP, Solvar→Solvar Ltd, Marnet→Autohaus Marnet) |
| Treffer als **Ortsname** | 1 (Bellune→Belluno) |
| Suchanfragen insgesamt | 76 (einzelne Namen, teils mit Wiederholung für Ersatznamen) |

**Lehre für künftige Kapitel:** Von 76 Suchen haben 11 einen Treffer gebracht, der zum Umbenennen führte – das sind **14 Prozent**. Erfundene Namen sind also keineswegs automatisch frei. Besonders anfällig waren drei Muster: (1) kurze Wörter mit einem Buchstaben Abstand zu einem bekannten Modell (Pulsan/Pulsar, Saleon/Saleen), (2) lateinisch klingende Kunstwörter, die als Pharma- oder Medizintechnikmarke schon existieren (Veritor, Corvent), (3) Wortfelder, die in der Elektrobranche dicht besetzt sind (Amper…, …volt). Wer neue Namen erfindet, sollte diese drei Muster meiden – oder von vornherein mit Prüfung rechnen.

---

## 9. Nachtrag AP115 (2026-12-03): zwei Marken für die Spitze

Neue Segmente bis zum Hypercar (V30) brauchen Marken, die es dort geben kann. Gleiches Verfahren wie oben (Websuche, ein Name je Abfrage, 2026-12-03), **Vorschlag (Claude, autorisiert)**. Zusätzlich geprüft: **Klangnähe zu einer bekannten Sportwagen- oder Luxusmarke**, weil dieses Feld besonders dicht besetzt ist.

| Marke | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|
| **Morvanti** | `"Morvanti" car brand company` | Kein Treffer. Nächste: **Moretti Motor Company** (Italien, 1925–1989), **Morgan Motor Company** (Großbritannien), **Moto Morini**. Anderer Wortstamm. | niedrig | behalten (Supersportler und Hypercar) |
| **Halvaren** | `"Halvaren" brand company car` | Kein Treffer. Nächste: **Halvorsen Bilverksted AS** (Werkstatt, Norwegen), **Hallgren Biler** (Händler, Dänemark). Keine Hersteller, anderer Stamm. | niedrig | behalten (Luxuslimousine) |

| Verworfener Name | war gedacht als | Grund | Ersatz |
|---|---|---|---|
| **Vescari** | Supersportmarke | Suche ohne Treffer, aber Rhythmus und Endung „-ari“ liegen zu nah an der bekanntesten italienischen Sportwagenmarke (Klangnähe, Muster 1 oben). | **Morvanti** |
| **Corvenne** | Luxusmarke | Suche ohne Treffer, aber „Corve…“ liegt zu nah am Namen eines bekannten amerikanischen Sportwagenmodells. | **Halvaren** |

### 9.1 Die 16 Modellnamen des Startsatzes

Gleiches Verfahren, ein Name je Abfrage, 2026-12-03 (Recherche-Agent und eigene Suche). Geprüft auch gegen die **eigenen** 64 Namen aus Abschnitt 4: Zwei fast gleiche Namen im selben Spiel verwirren beim Handeln genauso wie ein echter Anklang. **Vorschlag (Claude, autorisiert)**.

| Name | Marke, Segment | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|---|
| Sabrena | Morvanti, Supersportler (1971–80) | `"Sabrena" car` | Kein Auto. Nächste: Sabrina (Austin-Special 1959), Sabra (israelischer Sportwagen), Sabre Sprint (Bausatz). Alle obskur oder historisch. | niedrig | behalten |
| Fervida | Morvanti, Supersportler (1989–98) | `"Fervida" car` | Kein Auto. Nächste: Ferves (italienischer Kleinhersteller 1965–70). „Fer-“ erinnert entfernt an die bekannteste italienische Sportwagenmarke, ist aber ein italienisches Wort („glühend“). | niedrig | behalten *(Ersatz für „Ventaro“)* |
| Serravento | Morvanti, Supersportler (2003–12) | `"Serravento" car` | Kein Auto. Nächste: Serenissima (Kleinserie 1960er), Sera (Paris 1959), Ortsname Serravalle. | niedrig | behalten *(Ersatz für „Ostrale“)* |
| Brivenza | Morvanti, Supersportler (2014–23) | `"Brivenza" car` | Kein Auto. Nächste: Italdesign Brivido (Konzept 2012), Fiat Brava/Bravo. Nur entfernt ähnlich. | niedrig | behalten *(Ersatz für „Calidra“)* |
| Ardore | Morvanti, Hypercar (2013–16) | `"Ardore" car model` | Kein Auto. Nächste: „Ardent“ (Auto in einer großen Open-World-Spielreihe), Ariel (britischer Kleinhersteller). Anderer Wortausgang. | niedrig | behalten *(Ersatz für „Ignara“)* |
| Nerovolo | Morvanti, Hypercar (2024–26) | `"Nerovolo" car` | Kein Auto. Nächste: „Nero“ (Auto in derselben Spielreihe), Bertone Nivola (Konzept 1990). | niedrig | behalten |
| Aldmoor | Halvaren, Luxuslimousine (1962–76) | `"Aldmoor" car` | Kein Auto. Nur Händler in Aldridge, der Aldon AL3. | niedrig | behalten |
| Kestrane | Halvaren, Luxuslimousine (1977–90) | `"Kestrane" car` | Kein Auto. Nächste: Kestrel (Riley, Austin, Jowett; historisch, eingestellt). | niedrig | behalten |
| Hollinsby | Halvaren, Luxuslimousine (1991–2002) | `"Hollinsby" car` | Kein Auto. Nächste: Hollier (Michigan 1915–21), Holly Motor Company (historisch), Ortsname Hollinsclough. | niedrig | behalten *(Ersatz für „Ellesford“)* |
| Marbrook | Halvaren, Luxuslimousine (2003–13) | `"Marbrook" car` | Kein Auto. Nächste: Marlborough (historische Marke 1906–26). | niedrig | behalten |
| Corlhaven | Halvaren, Luxuslimousine (2012–22) | `"Corlhaven" car` | Kein Treffer. Nur entfernt: Ford Corsair, Chevrolet Corvair, Bentley Corniche. „Corl“ ist nicht „Corv“. | niedrig | behalten *(Ersatz für „Vantleigh“)* |
| Brennick | Halvaren, Luxuslimousine elektrisch (2021–26) | `"Brennick" car` | Kein Treffer. Nächste: Brennabor (deutsche Marke, historisch), Brennan. Leichter Anklang an „brennen“. | niedrig | behalten *(Ersatz für „Sovrane“)* |
| Schurf | Berghauer, Pick-up (1998–2026) | `"Schurf" car` | Kein Auto. Nur Comic-Treffer zu einem englischen Figurennamen. Bergbauwort (Schurf = Probegrabung), passt zu Berghauer. | niedrig | behalten |
| Iwakaze | Nirako, Pick-up (2006–26) | `"Iwakaze" car` | Kein Auto. Nur japanische Ortsnamen und der Mazda Hakaze (Konzeptstudie). Kein Anklang an bekannte Pick-ups. | niedrig | behalten |
| Tessmar | Vorlander, Großraum-Van (2004–24) | `"Tessmar" car` | Keinerlei Auto-Treffer. | niedrig | behalten |
| Pavonne | Mirell, Großraum-Van (1996–2014) | `"Pavonne" car` | Kein Auto. Nur Mietwagenseiten zum Ort Pavane. | niedrig | behalten |

| Verworfener Name | war gedacht als | Grund | Ersatz |
|---|---|---|---|
| **Ventaro** | Morvanti 1989–98 | Der Vauxhall Ventora (1968–76) ist fast gleich; „Venta-“ klingt zudem nach einem bekannten italienischen Supersportwagen. | **Fervida** |
| **Calidra** | Morvanti 2014–23 | Ein Buchstabe Unterschied zum Opel Calibra, in Deutschland sehr bekannt. | **Brivenza** |
| **Ignara** | Morvanti Hypercar | Markenrechtlich frei, aber italienisch „ignara“ heißt „ahnungslos“: für das teuerste Auto im Spiel ungewollt komisch. | **Ardore** („Glut, Leidenschaft“) |
| **Ostrale** | Morvanti 2003–12 | Suche frei, aber fast gleich mit dem eigenen Nuvolt **Ostral** (Abschnitt 4.8): im Händleralltag verwechselbar. | **Serravento** |
| **Ellesford** | Halvaren 1991–2002 | Die Endung „-ford“ liest sich wie eine echte Marke im Modellnamen einer fremden Marke. | **Hollinsby** |
| **Vantleigh** | Halvaren 2012–22 | Rhythmus einer bekannten britischen Luxusmarke, „Vant-“ zugleich Anfang eines bekannten britischen Sportwagenmodells. | **Corlhaven** |
| **Sovrane** | Halvaren elektrisch | Nah an Sterling Sovran und praktisch der Name einer bekannten britischen Luxuslimousine im selben Segment. | **Brennick** |
| **Tremonte** | Ersatz für „Ostrale“ | Suche frei, aber zu nah an Tramontana (spanischer Sportwagenhersteller seit 2007) – gleiches Feld. | – |

Geprüfte, noch unbenutzte Ersatznamen (alle ohne Treffer, Risiko niedrig): **Kluftweg** (Berghauer), **Doroyama** (Nirako), **Sippel** (Vorlander), **Ambrelle** (Mirell). Sie stehen für AP116–AP118 bereit.

Mit diesem Nachtrag sind **10 Markennamen und 80 Modellnamen** geprüft. Die Einschränkungen aus Abschnitt 2 gelten unverändert: keine Registerrecherche (DPMA, EUIPO, USPTO), vor dem Verkauf bleibt eine anwaltliche Prüfung nötig.
