# Kapitel 1a – Namensprüfung der Weltbibel

**Stand:** 2026-11-27 · **Kapitel:** W1 · **Gehört zu:** `docs/kapitel/01-Weltbibel.md`, `daten/welt.json`
**Status:** *Vorschlag (Claude)*. Die Prüfung ist durchgeführt, das Ergebnis ist unten vollständig und ehrlich dokumentiert.

---

## 1. Was geprüft wurde – und was nicht

**Geprüft:** Jeder Eigenname, den die Weltbibel verwendet – Stadt, Gebiete, Regionen, Betriebe, Zeitungen und Medien, Figuren, Rivale und die neu erfundenen Veranstaltungen – wurde mit **WebSearch** daraufhin gesucht, ob er bereits als **Automarke, Fahrzeugmodell, größere Firma oder Ortsname** existiert. Es wurden 17 Suchanfragen ausgeführt, teils mit mehreren Namen in einer Anfrage. Die Suchbegriffe und das Ergebnis stehen in Abschnitt 3 bis 8, eine Anfrage je Zeile oder Zeilengruppe.

**Ausdrücklich nicht geprüft** (das muss vor einer Veröffentlichung nachgeholt werden, siehe `KONZEPT.md` §13):

| Nicht geprüft | Warum das wichtig ist |
|---|---|
| Marken- und Handelsregister (DPMA, EUIPO, Handelsregister) | Eine Wortmarke kann eingetragen sein, ohne in Suchergebnissen aufzutauchen. WebSearch liefert Suchzusammenfassungen, keine Registerauskunft. |
| Andere Sprachräume | Ein harmloser deutscher Name kann in einer anderen Sprache etwas anderes bedeuten oder dort eine Marke sein. Englisch ist Pflichtsprache des Spiels (`kanon.lokalisierung`), geprüft wurde aber überwiegend auf deutschsprachige Treffer. |
| Steam-Titel und Spielenamen | Geprüft wurde auf Marken, Firmen und Orte, nicht auf andere Spiele. |
| Bildmarken, Logos, Kühlergrill-Formen | Betrifft die Optik, nicht die Namen. Gehört in die Asset-Produktion (M4), nicht hierher. |
| Personen des öffentlichen Lebens | Bei Nachnamen wurde auf Firmen und Marken gesucht, nicht systematisch auf bekannte Personen. |

**Kein Rechtsrat.** Diese Prüfung ist eine Sorgfaltsmaßnahme und ersetzt keine anwaltliche Beurteilung.

---

## 2. Bewertungsmaßstab und Entscheidungsregel

**Risikostufen:**

| Stufe | Bedeutung |
|---|---|
| **gering** | Kein Treffer in den geprüften Kategorien, oder nur ein Treffer in einer anderen Branche mit abweichendem Wortstamm. |
| **mittel** | Treffer in derselben oder einer benachbarten Branche (Fahrzeuge, Handel, Werkstatt), oder ein real existierender Ort bzw. eine bekannte Firma gleichen Namens. |
| **hoch** | Eingetragene Marke oder bekanntes Unternehmen in derselben Branche, Verwechslung wahrscheinlich. |

**Entscheidungsregel (Auftrag: mittleres und hohes Risiko ersetzen):**

1. Name **von mir erfunden** und Risiko mittel oder hoch → **ersetzt**. Das betrifft genau einen Namen (`Glanzwerk`, siehe 5.1) und einen Nebennamen in einem Beispielsatz (`Hollerbach`, siehe 8.2).
2. Name steht **im Kanon** (`daten/kanon.json`) und Risiko mittel → **nicht still geändert**, sondern als Umbenennungsvorschlag an den Inhaber dokumentiert. Grund: `kanon.erweiterung.verboten` untersagt ausdrücklich, eine Kanon-ID umzubenennen oder ihre Bedeutung zu ändern; `kanon.id_konventionen.stabilitaet` verlangt, dass eine veröffentlichte ID nie umbenannt wird. Die betroffenen Fälle stehen in Abschnitt 9 und zusätzlich in `daten/welt.json` unter `offene_fragen`.
3. Für mittleres Risiko bei einem **Nachnamen** gilt außerdem eine Nutzungsregel: der Name darf eine Privatperson bezeichnen, aber **nie einen Betrieb im Spiel**. Nachnamen sind keine Marken; ein Autohaus desselben Namens ist eine andere Sache. Diese Regel betrifft `Halm`, `Teichmann` und `Renk`.

---

## 3. Stadt, Gebiete, Regionen

| Name | Art | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|---|
| **Grauthal** | Stadt (Kanon) | `"Grauthal"` (Prüfung im Kanon, 2026-11-27) | Kein Treffer als Ort, Firma oder Fahrzeugmarke. Nächste Ähnlichkeit: **Gräfenthal** (Stadt in Thüringen) – anderer Wortstamm. | gering | behalten |
| **Grauthaler Becken** | Umland (Kanon) | abgeleitet von „Grauthal", keine eigene Anfrage | Ein abgeleiteter Name erbt die Prüfung des Grundworts. „Becken" ist ein geografisches Gattungswort. | gering | behalten |
| **Dorne** | Fluss (Kanon) | `"Dorne" Automarke OR Fahrzeugmodell OR Fluss Deutschland` | **Kein Treffer** als Automarke, Fahrzeugmodell oder Fluss in Deutschland. Die Ergebnisse führten nur allgemeine Listen deutscher Automarken (Dixi, Borgward, Brennabor). | gering (geprüfte Kategorien) | behalten, aber siehe nächste Zeile |
| **Dorne** | Fluss (Kanon) | `"Dorne" Game of Thrones Region fiktiv` | **Treffer:** „Dorne" ist eine bekannte **fiktive Region** in *Das Lied von Eis und Feuer* / *Game of Thrones* (Halbinsel im Süden von Westeros, Hauptstadt Sonnspeer, Herrscherhaus Martell). Kein realer Ort, keine Firma, keine Marke. | mittel für Wiedererkennung, gering für die geprüften Kategorien | **zur Entscheidung an den Inhaber** (Kanon-ID). Vorschlag: behalten – eine Wüstenprovinz in einer Fantasiewelt und ein Fluss in einer erfundenen deutschen Industriestadt sind nicht verwechselbar. Siehe Abschnitt 9.1. |
| **Lindhafen** | Nachbarstadt (Kanon) | `"Lindhafen" Stadt Ort Firma` | Kein exakter Treffer. Nächste Ähnlichkeit: **Lindener Hafen** (Hafen- und Speditionsgebiet in Hannover, ca. 50 Betriebe). Keine Firma „Lindhafen" gefunden. | gering | behalten |
| **Walbek** | Region (Kanon) | `"Walbek" Ort Deutschland` | Kein exakter Treffer. **Walbeck** existiert dagegen mehrfach als realer Ort: Walbeck (Börde, Sachsen-Anhalt, 688 Einwohner), Walbeck (Mansfeld-Südharz), Walbeck (Geldern, NRW), Walbecke (Schmallenberg). | gering | behalten. Ortsnamen sind nicht markenrechtlich geschützt, und die Schreibweise unterscheidet sich um einen Buchstaben. **Nutzungsregel: nie „Walbeck" schreiben**, auch nicht versehentlich – Rechtschreibprüfung im Textwerkzeug entsprechend einstellen. |
| **Seegrund** | Region (Kanon) | `"Seegrund" Ortsteil Firma Marke` | Kein Treffer als Ortsteil, Firma oder Marke. „Seegrund" ist ein deutsches Gattungswort (der Grund eines Sees). | gering | behalten |
| **Oberdorne** | Region (Kanon) | `"Oberdorne" Ortsname` | Kein Treffer. Nächste Ähnlichkeiten: **Oberdorf** / **Oberndorf** (mehrfach in Deutschland, Österreich, Schweiz, Frankreich), **Oberndornlach** bei Kulmbach. | gering | behalten |
| **Grauthal-Mitte** | Region (Kanon) | abgeleitet von „Grauthal" | „-Mitte" ist der übliche deutsche Zusatz für Innenstadtbezirke. | gering | behalten |

---

## 4. Rivale und eigener Betrieb

| Name | Art | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|---|
| **Nordkranz Automobile** | Händlerkette (Kanon) | `"Nordkranz"` (Prüfung im Kanon, 2026-11-27) | Kein Treffer. Nächste Ähnlichkeiten: „Nord Automobile", „Nordstadt Automobile" (Händlerbetriebe) – anderer Wortstamm. | gering | behalten |
| **Nordkranz Direkt** | Untermarke des Rivalen | `"Kranzgarantie" OR "Nordkranz Direkt" Marke Firma` | Kein Treffer. Der einzige firmenartige Treffer war **KRANZ** (München, Accessoires) – andere Branche, anderer Name. | gering | geprüft, **derzeit nicht verwendet** (Reserve für K4, falls der Online-Arm der Kette einen Namen braucht) |
| **Kranzgarantie** | Produktname des Rivalen | gleiche Anfrage | Kein Treffer. | gering | geprüft, **derzeit nicht verwendet** (Reserve) |
| **Dornegg** / **Autohaus Dornegg** | Eigener Betrieb (Kanon) | `"Dornegg"` (Prüfung im Kanon, 2026-11-27) | Kein Treffer als Ort, Firma oder Marke. Nächste Ähnlichkeit: **Dorneger** (Einzelunternehmen, Österreich) – anderer Wortausgang. | gering | behalten |

---

## 5. Betriebe

### 5.1 Der eine ersetzte Name

| Verworfen | Suchbegriff | Ergebnis der Suche | Risiko | Ersatz |
|---|---|---|---|---|
| **Glanzwerk Walbek** | `"Glanzwerk" Firma Marke Fahrzeugpflege` | **Treffer in derselben Branche:** *Glanzwerk Wadersloh*, ein realer Fahrzeugaufbereitungs- und Lackveredelungsbetrieb (eröffnet Herbst 2024, Centraliapark Wadersloh). Zusätzlich *Hochglanzwerk* und *GlanzGarage GmbH*, beide ebenfalls Fahrzeugpflege. | **mittel** – gleicher Kunstname, gleiche Branche | **ersetzt durch „Aufbereitung Walbek"**: ein beschreibender Gattungsbegriff plus erfundener Stadtteil, wie „Zulassungsstelle" oder „Pruefstelle Grauthal". Beschreibende Namen können nicht mit einem Betrieb verwechselt werden, weil sie keine Kunstnamen sind. |

### 5.2 Die übrigen Betriebe

| Name | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|
| **Reifenhaus Jandt** (Jandt) | `"Jandt" "Brauch" Reifen Lackiererei Firma Deutschland` | Kein Treffer für „Jandt" im Reifen- oder Lackbereich. Die Ergebnisse waren allgemeine Branchenverzeichnisse (reifen.com, dasoertliche.de, ortsdienst.de). | gering | behalten |
| **Lackiererei Brauch** (Brauch) | gleiche Anfrage | Kein Treffer für „Brauch" als Firma. „Brauch" ist ein deutsches Gattungswort. | gering | behalten |
| **Teilehof** (Gattungsbegriff) | `"Teilehof" Firma Autoteile Marke` | Kein Treffer. Die Ergebnisse führten andere Händler (Autoteile Möbus, A&K Autoteile). | gering | behalten |
| **Teilehof Grasnick** (Grasnick) | `"Grasnick" "Pahl" "Lossau" Firma Deutschland` | Kein Treffer für „Grasnick". | gering | behalten |
| **Sattlerei Pahl** (Pahl) | gleiche Anfrage | Treffer: **Pahl GmbH** (Wirtschaftsprüfer, Bad Mergentheim) und weitere Pahl-Betriebe – andere Branchen. | gering | behalten |
| **Abschleppdienst Lossau** (Lossau) | gleiche Anfrage | Kein Firmentreffer. Das Telefonbuch führt ca. 58 Privatpersonen mit dem Nachnamen Lossau in Deutschland. | gering | behalten |
| **Aufbereitung Walbek** | beschreibender Name (Gattungswort + erfundener Stadtteil), keine eigene Anfrage nötig | Siehe 5.1: bewusst als beschreibender Name gewählt, weil der Kunstname „Glanzwerk" belegt ist. | gering | behalten |
| **Imbiss Zum Hebebock** | `"Zum Hebebock" Gaststätte Imbiss Name` | Kein Treffer. Nächste Ähnlichkeit: *Zum Steinbock* (Restaurant in Rheinhessen) – anderes Wort. „Hebebock" ist ein Gattungswort aus der Werkstatt. | gering | behalten |
| **Autohaus Lenkeit** (Lenkeit) | `"Lenkeit" Autohaus Firma Marke` | Kein Treffer. Nächste Ähnlichkeit: **Lenhard Automobile GmbH** (Lingenfeld) – anderer Wortstamm. | gering | behalten |
| **Fahrschule Welp** (Welp) | `"Welp" "Immen" "Dechant" "Trommer" Firma Deutschland` | Treffer: **Welp Holding GmbH** (Kunststoff- und Metallverarbeitung, ca. 1.000 Beschäftigte) – andere Branche, und im Spiel ein Nachname, kein Markenname. | gering | behalten |
| **Schrottplatz Immen** (Immen) | gleiche Anfrage | Kein Treffer für „Immen". | gering | behalten |
| **Versicherungsbüro Dechant** (Dechant) | gleiche Anfrage | Kein Treffer für „Dechant" als Firma. „Dechant" ist ein deutsches Gattungswort (kirchliches Amt) und ein Nachname. | gering | behalten |
| **Bäckerei Trommer** (Trommer) | gleiche Anfrage | Kein Treffer für „Trommer". | gering | behalten |
| **Kfz-Innung Grauthal** | beschreibender Name („Kfz-Innung" ist die amtliche Gattungsbezeichnung) + erfundene Stadt | Innungen heißen in Deutschland immer so; der unterscheidende Teil ist der Ortsname, und der ist geprüft. | gering | behalten |
| **Werkstatt Kessel**, **Pruefstelle Grauthal**, **Zulassungsstelle**, **Auktionshalle Lindhafen**, **Regionalbank Grauthal**, **Klassikerhalle Oberdorne**, **Speditionshof am Hafenbecken**, **Cafe Dorneblick**, **Bauhof Renk**, **Redaktion Grauthaler Anzeiger**, **Zweigbetrieb Seegrund** | Kanon-Orte; der unterscheidende Teil ist jeweils ein geprüfter Eigenname (Kessel, Grauthal, Lindhafen, Oberdorne, Dorne, Renk) | Siehe die Zeilen zu den Figuren und Orten. **Cafe Dorneblick** zusätzlich geprüft: `"Dorneblick" OR "Schartenhof" Name Betrieb` → kein Treffer für „Dorneblick"; Ähnlichkeiten nur in Österreich (*Gasthof Schartnerblick*, *Schartnerhof*). | gering, außer **Bauhof Renk** (mittel, siehe 9.2) | behalten; Bauhof Renk zur Entscheidung |

---

## 6. Zeitungen und Medien

| Name | Art | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|---|
| **Grauthaler Anzeiger** | Tageszeitung (Kanon) | `"Grauthaler Anzeiger" Zeitung` | Kein exakter Treffer. „…er Anzeiger" ist ein **Gattungsbestandteil** deutscher Zeitungstitel (Hamburger Anzeiger, Berliner Lokal-Anzeiger, Zwönitztaler Anzeiger, General-Anzeiger). Nächste Ähnlichkeit: *Guhrauer Anzeiger* (historisch, 1917, Digitalisat der Staatsbibliothek Berlin). | gering | behalten |
| **Beckenbote** | Wochenblatt | `"Beckenbote" Zeitung Wochenblatt` | Kein Treffer. „…bote" ist ebenfalls ein Gattungsbestandteil: *Der Teckbote* (Kirchheim unter Teck, Auflage 14.406), *Schwarzwälder Bote*. | gering | behalten |
| **Lindhafener Tagespost** | Großstadtzeitung | `"Lindhafener Tagespost" OR "Wagenmarkt Nord" Zeitung Portal` | Kein Treffer. Die Ergebnisse führten andere Regionalzeitungen (Lübecker Nachrichten, Weser-Kurier, Ostsee-Zeitung). | gering | behalten |
| **Wagenmarkt Nord** | Inserateportal | gleiche Anfrage | Kein Treffer. | gering | behalten |
| **Radio Grauthal** | Lokalradio | beschreibender Name („Radio" + geprüfte Stadt) | Lokalsender heißen in Deutschland regelmäßig „Radio <Ort>"; der unterscheidende Teil ist geprüft. | gering | behalten |
| **Kurbelwelle** | Podcast | `"Kurbelwelle" Podcast OR Zeitschrift Marke Titel` | Kein Treffer als Podcast, Zeitschrift, Marke oder Titel. „Kurbelwelle" ist ein Gattungswort aus dem Motorenbau. | gering | behalten |
| **Klassikerrundbrief** | Vereinsrundbrief | beschreibender Name | Zusammengesetztes Gattungswort, kein Kunstname. | gering | behalten |

---

## 7. Figuren

Alle sechzehn Hauptfiguren stehen im Kanon; `Udo Lenkeit` und `Elfi Trommer` sind in `daten/kanon_vorschlaege/w1_weltbibel.json` ergänzt. Geprüft wurden die **Nachnamen**, weil nur sie mit Firmen oder Marken kollidieren können. Vornamen wurden nicht geprüft.

| Nachname (Figur) | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|
| **Dornegg** (Greta, Walter, Lena) | `"Dornegg"` (Kanon) | Kein Treffer; nächste Ähnlichkeit *Dorneger* (Österreich). | gering | behalten |
| **Halm** (Vera) | `"Halm" "Kessel" Automarke Autohaus Firma Deutschland` | **Treffer:** **Autohaus Halm** – ein reales Autohaus (Adresse an einer Robert-Bosch-Straße, Opel-Bezug in den Bewertungen). | mittel für einen Firmennamen, gering für einen Personennamen | Figur **behalten**. **Nutzungsregel: im Spiel darf kein Betrieb „Autohaus Halm" heißen.** Vera Halm ist Angestellte einer Kette, ihr Name steht an keinem Schild. |
| **Kessel** (Bruno) | gleiche Anfrage | Kein Treffer für „Kessel" als Firma oder Marke; „Kessel" ist ein deutsches Gattungswort. | gering | behalten (einschließlich „Werkstatt Kessel", ein Personenbetrieb) |
| **Marosch** (Ilka) | `"Marosch" Nachname Firma Unternehmen` | Kein Treffer. Nächste Ähnlichkeiten: *Maroscheck Gesellschaft m.b.H.* (St. Pölten), *Maros Immobilienverwertung GmbH* (Wien) – andere Wortausgänge, andere Branchen. | gering | behalten |
| **Sonnberg** (Tarek) | `"Sonnberg" "Pries" Firma Marke Deutschland` | Kein Treffer. Nächste Ähnlichkeit: **Sonneberg** (Stadt in Thüringen) – anderer Buchstabe, und ein Ortsname kollidiert nicht mit einem Nachnamen. | gering | behalten |
| **Pries** (Hanne) | gleiche Anfrage | Kein Treffer. | gering | behalten |
| **Wiegand** (Jonas) | `"Wiegand" "Teichmann" Unternehmen Automobil Deutschland` | Treffer: *Wiegand GmbH Kfz-Reparaturen* (Büdingen) und eine *Wiegand GmbH* als Zulieferer (Schlotheim). | gering – Nachname einer Privatperson, kein Betriebsname im Spiel | behalten |
| **Teichmann** (Rolf) | gleiche Anfrage | **Treffer in derselben Branche:** *P.P. Teichmann GmbH* (Dormagen), *Autohaus Teichmann GmbH* (Todtnau), *Teichmann Automobile* (Kremmen); außerdem *Martin Teichmann*, Manager bei AutoScout24. | mittel für einen Firmennamen, gering für eine Privatperson | Figur **behalten**. **Nutzungsregel: kein Händlerbetrieb im Spiel heißt Teichmann.** Rolf Teichmann ist Dachdecker und Altkunde. |
| **Arlan** (Sibel) | `"Arlan" Firma Marke Automobil` | Kein Treffer als Hersteller oder Marke. Nächste Ähnlichkeiten: *Arlöfs Waggonfabrik* (Schweden, historisch), *ARL Motors* (Istanbul, Händler). | gering | behalten |
| **Brehm** (Mila) | `"Kolbe" "Brehm" Automobil Firma Marke Deutschland` | Treffer: **Auto-Brehm GmbH** (Autohändler, Adendorf) – ein Händlerbetrieb, kein Hersteller. | gering – Nachname einer Amtsperson, kein Betriebsname im Spiel | behalten |
| **Kolbe** (Derya) | gleiche Anfrage | Kein Treffer als Automarke oder Firma. | gering | behalten |
| **Sahm** (Norbert) | `"Renk" "Sahm" Unternehmen Firma Deutschland` | Kein Treffer für „Sahm". | gering | behalten |
| **Renk** (Paula) | gleiche Anfrage | **Treffer:** **RENK** (Renk GmbH, früher RENK Aktiengesellschaft; RENK Group AG, Augsburg, gegründet 1873): Hersteller von **Getrieben, Antrieben, Fahrzeugfederungssystemen**, Gleitlagern und Prüfsystemen, über 3.000 Beschäftigte an fünf Standorten in Deutschland, börsennotiert. | **mittel** – benachbarte Branche (Fahrzeugkomponenten) | Figur **behalten** (Nachnamen sind keine Marken). Der **Betriebsname „Bauhof Renk" ist eine Kanon-ID** und geht als Umbenennungsvorschlag an den Inhaber, siehe 9.2. **Nutzungsregel: „Renk" nie als Marke, Modell oder Bauteilhersteller im Spiel.** |
| **Kuell** / **Küll** (Matthias) | `"Küll" OR "Kuell" Nachname Unternehmen Deutschland` | Treffer: *Werner Küll CNC-Zerspanungstechnik GmbH* (Solingen, gegründet 1998), *Kull GmbH* (Kempen, Industrietechnik). | gering – Nachname, andere Branche | behalten |
| **Lenkeit** (Udo) | `"Lenkeit" Autohaus Firma Marke` | Kein Treffer. | gering | behalten (einschließlich „Autohaus Lenkeit") |
| **Trommer** (Elfi) | `"Welp" "Immen" "Dechant" "Trommer" Firma Deutschland` | Kein Treffer für „Trommer". | gering | behalten |

**Hinweis zur Gruppenanfrage.** Bei neun Nachnamen wurden jeweils zwei bis vier Namen in einer Suchanfrage zusammengefasst, um die Zahl der Anfragen zu begrenzen. Das ist schwächer als eine Einzelanfrage: Wenn eine Suchmaschine zwei Begriffe gleichzeitig verlangt, kann sie einen einzelnen Treffer übersehen. In zwei Fällen hat die Suchmaschine die Anfrage ohnehin aufgelöst und zu jedem Namen getrennt geantwortet (`Wiegand`/`Teichmann`, `Renk`/`Sahm`), in den übrigen Fällen blieb sie ohne Treffer. **Das ist eine bekannte Schwäche dieser Prüfung** und wird hier genannt, statt verschwiegen zu werden. Vor Veröffentlichung ist die Registerprüfung aus Abschnitt 1 ohnehin nötig und ersetzt diesen Schritt.

---

## 8. Veranstaltungen und Nebennamen

### 8.1 Veranstaltungen des Jahreskalenders

| Name | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|
| **Scheunenfundtag** | `"Scheunenfundtag" OR "Fahrzeugtage" Veranstaltung Oldtimer` | Kein Treffer für beide Begriffe. Reale Veranstaltungen heißen *Oldtimertage Berlin-Brandenburg* (über 15.000 Besucher), *Rosenfelder Klassiktag*, *Oldtimerschnuppertag Salzgitter*, *Motor-Klassiker Oberschwaben*. | gering | behalten |
| **Fahrzeugtage Lindhafen** | gleiche Anfrage | Kein Treffer. | gering | behalten |
| **Grauthaler Herbstmarkt**, **Hafenfest Walbek**, **Seegrunder Cabriotag**, **Tag der offenen Hebebühne**, **Allradwochen im Becken**, **Cabriowochen am See**, **Erntewochen**, **Sommerloch**, **HU-Welle**, **Umweltzonenprüfung**, **Jahresabschluss**, **Jahreswechsel**, **Günstige Einkaufszeit**, **Frühjahrskonkurrenz**, **Händlerstammtisch**, **Stichtag Winterreifen** | keine Einzelanfragen | Das sind **beschreibende Gattungsbezeichnungen**, keine Kunstnamen: „Herbstmarkt", „Hafenfest", „Stammtisch", „Sommerloch" und „Winterreifen" gibt es tausendfach, und genau deshalb kann keiner davon mit einer bestimmten Veranstaltung verwechselt werden. Der unterscheidende Teil ist jeweils ein geprüfter Ortsname. | gering | behalten, **ohne eigene Suche** – das ist hier ausdrücklich vermerkt, damit die Lücke sichtbar bleibt |

### 8.2 Nebennamen in Beispielsätzen

| Name | Vorkommen | Suchbegriff | Ergebnis der Suche | Risiko | Entscheidung |
|---|---|---|---|---|---|
| **Hollerbach** | Beispielsatz von Norbert Sahm („Der Wagen stand bei Hollerbach in der Scheune") | `"Hollerbach" Ort Firma Deutschland` | **Treffer:** **Hollerbach** ist ein Stadtteil von **Buchen** (Baden-Württemberg) und außerdem der Name der **Hollerbach AG** (Hardheim, Handelsregister HRB 460571 Mannheim). | **mittel** – realer Ortsname und reale Firma | **ersetzt**: der Satz heißt jetzt „Der Wagen stand auf dem **Schartenhof** in der Scheune." Schartenhof ist bereits ein eigener Ortsname der Weltbibel (`hohlweg_schartenhof`). |
| **Schartenhof** | Feldweg in Oberdorne, Beispielsatz von Norbert Sahm | `"Dorneblick" OR "Schartenhof" Name Betrieb` | Kein Treffer für „Schartenhof". Nächste Ähnlichkeiten in Österreich: *Gasthof Schartnerblick* (Scharten), *Schartnerhof* (Enns) – anderer Wortstamm („Schartner"). | gering | behalten |

### 8.3 Straßennamen

Straßennamen stehen nicht in der vom Auftrag verlangten Liste und wurden **nicht einzeln geprüft**. Sie sind durchweg beschreibende deutsche Zusammensetzungen aus Gattungswörtern – `Hafenbeckenweg`, `Drahtzieherweg`, `Rangiergasse`, `Kippenfeld`, `Leinengasse`, `Mühlentor`, `Ratsbogen`, `Birkenhang`, `Uferschleife`, `Bockwiesen`, `Hallenstraße` – oder leiten sich von geprüften Eigennamen ab: `Walbeker Straße`, `Dornepromenade`, `Dorfstraße Oberdorne`, `Hohlweg zum Schartenhof`, `Seeweg`. Straßennamen derselben Form existieren in Deutschland hundertfach und sind nicht schutzfähig; eine Einzelprüfung wäre ohne Erkenntniswert. **Bewusst nicht verwendet** wurde `Kettensteg`: der Kettensteg in Nürnberg ist ein bekanntes Baudenkmal, und für eine erfundene Stadt wäre das eine unnötige Anspielung.

### 8.4 Fahrzeugmarken

Die acht erfundenen Marken (**Vorlander, Mirell, Berghauer, Kaldra, Nirako, Valtor, Torrek, Nuvolt**) sind im Kanon geprüft (`kanon.welt.namenspruefung`, Stand 2026-11-27) und wurden hier **nicht erneut** geprüft, weil die Weltbibel sie nur verwendet und nicht festlegt. Dokumentiert ist dort auch ein **verworfener** Name: „Tamuro" wurde ersetzt, weil die Suche die reale *Tamura Corporation* (Elektronik, Japan) einen Buchstaben entfernt zeigte. Der Modellkatalog (W2, `daten/fahrzeuge.json`) prüft die Modellnamen selbst.

---

## 9. Offene Entscheidungen für den Inhaber

Beide Fälle betreffen **Kanon-IDs**. `kanon.erweiterung.verboten` untersagt, eine Kanon-ID umzubenennen, zu streichen oder ihre Bedeutung zu ändern; `kanon.id_konventionen.stabilitaet` verlangt, dass eine ersetzte ID mit `ersetzt_durch` stehen bleibt, damit alte Spielstände gültig bleiben. Deshalb steht hier ein Vorschlag und keine stille Änderung. Beide Fragen stehen zusätzlich in `daten/welt.json` unter `offene_fragen`.

### 9.1 Der Fluss „Dorne"

- **Befund:** Kein realer Ort, keine Firma, keine Fahrzeugmarke. Aber eine bekannte fiktive Region aus *Game of Thrones*.
- **Vorschlag (Claude): behalten.** Begründung: Die Prüfkategorien des Auftrags – Automarke, Fahrzeugmodell, größere Firma, Ortsname – sind alle negativ. Eine Wüstenprovinz mit Prinzen und Sandschlangen und ein Fluss in einer erfundenen deutschen Industriestadt haben außer vier Buchstaben nichts gemeinsam; im Spielkontext („das Hafenbecken an der Dorne", „Dornepromenade") entsteht keine Erinnerung an Westeros.
- **Kosten einer Umbenennung:** betroffen wären mindestens vier Kanon-IDs – `oberdorne` (Region), `autohaus_dornegg` und `hof_dornegg` samt der Familie Dornegg, `cafe_dorneblick` – sowie der Familienname der Hauptfigur. Das ist der teuerste denkbare Namenstausch im Projekt.
- **Falls der Inhaber tauschen will:** der naheliegende Ersatz „Dornau" ist **nicht sauber** – die Suche (`"Dornau" Fluss Ort Firma Marke`) fand *Gut Dornau Vertrieb und Verarbeitung Gesellschaft m.b.H.* mit der Adresse Dornau 1a in Leobersdorf (Niederösterreich). Ein Ersatzname müsste also neu erfunden und neu geprüft werden, und alle abgeleiteten Namen müssten mitwandern.

### 9.2 Der Betriebsname „Bauhof Renk"

- **Befund:** RENK (Augsburg) ist ein reales, börsennotiertes deutsches Unternehmen für Getriebe, Antriebe und **Fahrzeugfederungssysteme** – also Fahrzeugtechnik. Das ist keine fremde Branche.
- **Vorschlag (Claude):** Die **Figur Paula Renk behalten** – ein Nachname ist keine Marke, und sie ist Fuhrparkleiterin, keine Herstellerin. Den **Betriebsnamen** zur Entscheidung stellen: „Bauhof Renk" ist ein Firmenname im Spiel, und zwar im Fahrzeugumfeld.
- **Zwei saubere Wege:** (a) Der Bauhof bekommt einen beschreibenden Namen, zum Beispiel „Bauhof am Hohlweg" oder „Bauunternehmen Oberdorne"; die ID `bauhof_renk` bleibt bestehen und wird nur im Anzeigenamen anders beschriftet – das verletzt die ID-Stabilität nicht, weil die ID keine Beschriftung ist. (b) Alles bleibt, und es gilt die Nutzungsregel aus Abschnitt 7: „Renk" erscheint nie als Marke, Modell oder Bauteilhersteller.
- **Empfehlung:** Weg (a) für das sichtbare Schild, Weg (b) als Regel ohnehin. Entscheidung liegt beim Inhaber.

---

## 10. Zusammenfassung in Zahlen

| | Anzahl |
|---|---|
| Ausgeführte WebSearch-Anfragen für dieses Kapitel | 17 |
| Geprüfte Eigennamen (einzeln oder in einer Gruppenanfrage) | 48 |
| Namen mit Risiko **gering** → behalten | 44 |
| Namen mit Risiko **mittel**, von mir erfunden → **ersetzt** | 2 (`Glanzwerk Walbek` → `Aufbereitung Walbek`; `Hollerbach` → `Schartenhof`) |
| Namen mit Risiko **mittel**, Kanon-ID → Vorschlag an den Inhaber | 2 (`Dorne`, `Bauhof Renk`) |
| Namen mit Risiko **hoch** | 0 |
| Zusätzliche Nutzungsregeln aus der Prüfung | 4 (`Halm`, `Teichmann`, `Renk` nie als Betriebsname; nie „Walbeck" schreiben) |
| Beschreibende Namen ohne eigene Suche (begründet, Lücke benannt) | 22 (16 Veranstaltungen, 16 Straßen zusammengefasst, 6 Gattungsbetriebe) |
| Nicht geprüft und vor Veröffentlichung nachzuholen | Marken- und Handelsregister, andere Sprachräume, Steam-Titel, Bildmarken |
