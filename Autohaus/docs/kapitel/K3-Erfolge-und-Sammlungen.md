# Kapitel K3 – Erfolge, Sammlungen und Meisterschaft

**Stand:** 2026-11-27 · **Regelversion:** `autohaus_regeln_v1` · **Dateien:** `daten/erfolge.json`, `daten/kanon_vorschlaege/k3_erfolge.json`, `tools/validate_erfolge.py`, `tools/test_validate_erfolge.py`

**Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`).* Bestätigt vom Projektinhaber sind nur die Vorgaben V1 bis V9 in `docs/INHABER-VORGABEN.md`. Für dieses Kapitel ist **V6** die Leitvorgabe: starker Sog über Erfolge, Fortschritt und Meisterschaft – ausdrücklich **nicht** über Glücksspiel. **Alle Quoten in diesem Kapitel sind Platzhalter.** Sie sind aus eigenen Steam-Primärdaten von 39 bis 42 Vergleichsspielen begründet, aber sie sind **nicht gemessen** – gemessen werden kann das erst nach dem ersten Spieltest mit echten Spielern.

**Was dieses Kapitel aus dem Kanon benutzt:** 238 Ereignisse und 196 Statistiken, das `trigger_schema` mit seinen sieben Formen, die 7 Meisterschaftsbereiche, die 6 Albumachsen (plus 3 aus dem Fahrzeugkatalog), die 7 Händlerränge, die 6 Zertifikate, die 4 Reputationsachsen, die 4 Erholungszustände, die 16 Figuren und die 19 Orte.

**Was dieses Kapitel ergänzt:** 6 Ereignisse und 6 Statistiken in `daten/kanon_vorschlaege/k3_erfolge.json` – jede einzeln begründet in Abschnitt 14. Der Kanon selbst wird **nicht** geändert.

**Was dieses Kapitel ausdrücklich nicht festlegt:** keine Preise, keine Kurven, keine Wahrscheinlichkeiten (→ K1 `daten/preismodell.json`), keine Prüfstufenkosten (→ K9 `daten/inspektion.json`), keine Werkstattkapazität und keine Ausbaukosten (→ K10 `daten/betrieb.json`), keine Questtexte (→ K4), keine Szenen und Beziehungsstufen im Detail (→ K5), keine Bildschirmaufteilung (→ 03 Bedienkonzept). Wo dieses Kapitel eine Zahl aus einem anderen Kapitel braucht, nennt es sie als Platzhalter **mit** Herkunft.

---

## 1. Der Auftrag in einem Satz – und der Befund, der alles bestimmt

Der Projektinhaber will Bindung über Leistung, nicht über Glück. Die Recherche sagt, wo die Vorbilder genau daran scheitern, und sie sagt es mit Zahlen, die wir selbst erhoben haben.

| Befund | Zahl | Herkunft | Was hier daraus wurde |
|---|---|---|---|
| Im Hauptvorbild sind fast alle Erfolge Zählserien | **51 von 57** (89 %), nach Namensfamilien gruppiert **48 von 57** (84,2 %) | eigene Steam-Primärdaten, Abruf 2026-11-27 (R3 §4.3, R8 §J.3) | 12 von 96 Erfolgen (12,5 %) sind Leiterstufen, und jede trägt eine Qualitätsbedingung |
| Der Verbleib hängt nicht an der Schwelle, sondern an der **Tätigkeit** | `bargain` fällt über vier Stufen nur um Faktor **2**, `washcar` um Faktor **56**; Haltequote von Stufe 1 auf Stufe 2: Verhandeln 94 %, Waschen 26 %, Tanken 21 % | R3 §4.3, R7 §7.3, R10 §D | Zählleitern nur für Einkauf, Verkauf, Verhandlung und Prüfung – `tools/validate_erfolge.py` lässt nichts anderes zu |
| Der häufigste Erfolg des Vorbilds ist ein **Betrugserfolg** | `fraud` **88,4 %**, häufiger als „erstes Auto gekauft“ (87,9 %) und „erstes Auto verkauft“ (82,4 %); erwischt werden nur 10,5 % | R3 §4.3, R7 §7.1, R8 §J.1 | Der häufigste Erfolg bei uns ist `hof_angetreten` mit 89 % – ein Einstiegserfolg. Kein Grauzonen-Erfolg ist früher oder leichter als sein ehrlicher Gegenpart, und das ist die wichtigste Prüfung des Prüfskripts |
| Genre-Median 60 Erfolge bei Medianquote 15,5 %; über 39 Spiele und 2.563 Erfolge Median 10,0 % | 60 / 15,5 % bzw. 10,0 % | R3 §3.2, R7 §3.1 | 96 Erfolge bei Median **26,0 %** |
| Rund **18 %** der Besitzer holen nicht einmal den leichtesten Erfolg; im Median schaffen nur 76,3 % die leichteste Hürde | 82,3 % bzw. 76,3 % höchster Erfolg | R3 §3.2, R7 §3.4 | Der erste Erfolg fällt in den ersten drei Minuten und liegt bei 89 % |
| Drei Nachfolger haben die Erfolgszahl **gesenkt** und die Erreichbarkeit vervielfacht | House Flipper 96 / 2,0 % → House Flipper 2 60 / **19,2 %**; Car Mechanic Simulator 60 / 7,7 % → 2021 46 / **20,9 %** | R3 §4.2 | Die Zahl ist nicht das Stellrad (Korrelation Anzahl ↔ Mittelwert −0,06, R7 §3.3). Trotzdem gibt es eine **Kernauswahl von 54 Erfolgen**, falls der Inhaber die kleine Fassung will |
| Erfolge wirken auf **Leistung und Ausdauer**, nicht auf Spaß; Empfehlung der Autoren: hohe Schwierigkeit, geringe Anzahl | 3 Experimente, 245 Teilnehmende | R8 §F.2 (Groening & Binnewies 2019) | Erfolge sind hier Landkarte und Spiegel, nie Bezahlung: **kein** Erfolg verändert Geld, Preise, Marktwerte, Kundenverhalten oder Fertigkeiten |
| Rückschläge wirken **2- bis 3-mal** stärker negativ als Fortschritt positiv | Faktor 2–3 | R8 §D.2 (Stufe B, nur Sekundärquellen) | Kein Serienabbruch löscht eine Bestlänge; nach einem Rückschlag rückt bevorzugt ein nahes Ziel nach |
| Sammeln wird vom **Kontrollbedürfnis** getrieben, verstärkt durch sichtbare Struktur und Nähe zur Vollständigkeit – ohne jeden Zufall | 6 Studien | R8 §E.3 (Cao et al. 2025) | 76 Einlagestellen, alle von Anfang an sichtbar und benannt, in neun kleinen Sets |
| Der Sog „noch ein Tag“ kommt aus der **Tagesstruktur**, nicht aus der Erfolgsliste | Civ VI: Median 1,6 % trotz sprichwörtlichem Sog | R10 §G | Dieses Kapitel baut die Anzeige, nicht den Motor. Der Motor steht in K6 und 03; die Erfolge legen sich **entlang** der Tagesstruktur |

**Die unbequemste Stelle zuerst.** R3 §7 Gefahr 12 empfiehlt eine Obergrenze von 80 Erfolgen im Hauptset, R7 §8.2 empfiehlt 45 bis 55. Die Aufgabe für dieses Kapitel verlangt 80 bis 120. Das ist ein echter Widerspruch, und er wird hier nicht weggeredet, sondern so aufgelöst:

1. **Die Zahl ist belegt nicht das Problem.** Über 39 Spiele ist die Korrelation zwischen Erfolgsanzahl und mittlerer Quote **−0,06** (Pearson), also praktisch null (R7 §3.3). *PowerWash Simulator* hat 100 Erfolge bei Median 31,8 %, *Gas Station Simulator* 101 bei 54,6 %; *Software Inc.* hat 15 Erfolge und seine höchste Quote ist 7,8 %.
2. **Wir bleiben unter der harten Grenze.** 96 Erfolge liegen unter den 100, die Steam vor der Prüfung durch Valve erlaubt (R3 §1.1). Das Prüfskript meldet jede Überschreitung als Fehler.
3. **Die kleine Fassung ist mitgebaut.** Jeder Erfolg trägt ein Feld `kernauswahl`. Die 54 Erfolge mit `kernauswahl: true` sind eine in sich geschlossene Liste in der von R7 empfohlenen Größe – mit allen acht Einstiegserfolgen, ohne einen einzigen Grauzonen-Erfolg. Der Inhaber kann also mit einem Filter von 96 auf 54 gehen, ohne dass etwas umgeschrieben werden muss.
4. **Vollständig zum Release.** *Software Inc.* zeigt, was passiert, wenn Erfolge erst Jahre nach dem Start kommen: die Statistik ist dauerhaft kaputt (R7 §3.2). Alle 96 kommen zum Release; Erweiterungen bekommen eigene Sets.

---

## 2. (a) Leitregeln

Vierzehn Regeln. Die ersten acht sind die aus der Aufgabe, die übrigen sechs kommen aus den Belegen. Hinter jeder Regel steht, **wo sie geprüft wird** – eine Regel ohne Prüfung ist eine Absichtserklärung.

| Nr | Regel | Begründung | Geprüft durch |
|---|---|---|---|
| L1 | **Der erste Erfolg fällt innerhalb von drei Minuten.** Genau einer liegt dort: `hof_angetreten` (89 %). | 18 % der Besitzer holen nicht einmal den leichtesten Erfolg (R3 §3.2); wer später anfängt zu messen, misst den eigenen Einstieg nie. | `pruefe_verteilung`: mindestens ein Erfolg mit Zeitpunkt-Ordnung 1, und der muss in der Gruppe Einstieg liegen |
| L2 | **Der fünfte Erfolg fällt innerhalb von 25 Minuten.** Tatsächlich liegen 12 Erfolge in den ersten 25 Minuten. | Im Vorbild liegen die ersten acht Erfolge alle über 67 % – diese Dichte ist richtig und wird übernommen (R7 §7.6 Punkt 1). | `pruefe_verteilung`: mindestens fünf Erfolge mit Ordnung ≤ 2 |
| L3 | **Kein Erfolg für reines Warten oder Wiederholen.** Keine Bedingung nennt Echtzeit, Anmeldetage, Sitzungslänge oder ein Kalenderfenster. | Dunkle Muster: „Playing by appointment“ und Grinding sind belegte Schadmuster (R8 §G.4). Das Triggerschema des Kanons verbietet es ohnehin. | `kanon_lib.pruefe_trigger` (Zeitfenster nur in Spiel- oder Markttagen) plus ein Test, der die ganze Datei nach den Wörtern durchsucht |
| L4 | **Jeder Erfolg benennt eine Leistung, keine Anzahl – wo es geht.** 84 von 96 Erfolgen haben keine Mengenschwelle. Die 12 Leiterstufen tragen jede eine Qualitätsbedingung. | Mengen allein sind „extrem verbreitet, weil extrem leicht zu erfinden“ und machen das System weniger unterhaltsam (R8 §J.4). | `pruefe_zaehlleitern`: Leiteranteil ≤ 25 %, und jede Leiterstufe braucht eine verknüpfte Bedingung |
| L5 | **Keine verpassbaren Erfolge ohne Vorwarnung.** Jede Bedingung bleibt nach jeder Entscheidung erreichbar; die beiden Wege der großen Wegwahl haben je einen eigenen Erfolg plus einen neutralen gemeinsamen. | Verpassbare Erfolge sind die Kategorie, die „immer schlimmer wird“, weil ein verpasster Punkt einen Neudurchlauf erzwingt (R3 §2.3). | Abschnitt 16, Punkt 3: je Erfolg ein Replay-Test, der ihn aus einem Spielstand erreicht, in dem er „verpasst“ wäre. **Noch nicht gebaut** – ehrlich benannt |
| L6 | **Nichts zwingt zum Neustart.** Es gibt kein Prestige und keinen Generationswechsel; der Zweigbetrieb ersetzt beides. | Gemessen: 3,2 % beim Spiel, das die Dynastie als Hauptversprechen bewirbt; 0,9 / 0,3 / 0,1 % bei der Prestige-Kette des direkten Genre-Nachbarn (R9 §1.2, §5.1). | Abschnitt 13: ausdrücklich nicht gebaut |
| L7 | **Kein Erfolg gibt Spielstärke.** Belohnung ist Titel, Dekoration oder Chronikeintrag. | Aufgabenbezogene Belohnungen untergraben innere Motivation (d = −0,28 bis −0,40, 128 Experimente, R8 §F.1); Leitplanke „kein Pay-to-win“. | `pruefe_sammlungen`: Belohnungsart aus einer festen Liste, `keine_spielstaerke` muss ausdrücklich gesetzt sein |
| L8 | **Kein Betrugserfolg ist früher oder leichter als sein ehrlicher Gegenpart.** | `fraud` 88,4 % gegen `sellcar_1` 82,4 % im Vorbild: dort entscheiden die Erfolge die Spielweise (R3 §7 Nr. 11). | `pruefe_grauzone` – die wichtigste Prüfung der Datei, mit neun eigenen Tests |
| L9 | **Keine negativen Erfolge.** Nichts für etwas, das die Spielfigur erleidet. Lehrmomente sind erlaubt, dürfen aber nicht unter den zehn häufigsten stehen. | Negative Erfolge führen dazu, dass Spieler das Spiel beschuldigen statt sich selbst (R8 §K.3). Gegenbefund: im Vorbild ist genau ein Lehrmoment der häufigste Erfolg überhaupt – das ist der Widerspruch, siehe Abschnitt 16 Punkt 5. | `pruefe_verteilung`: Lehrmoment-Erfolge nicht in den Top 10 |
| L10 | **Verstecken nur für Geschichte und Scherz.** 11 von 96 Erfolgen sind verborgen, keiner davon in Meisterschaft oder Sammlung. | Versteckte Pflichten werden gehasst, und „versteckt“ heißt ohnehin nur „nicht in der eigenen Liste“ – Drittseiten veröffentlichen es binnen Stunden (R3 §1.3, §2.3). | `pruefe_erfolge`: `verborgen` nur in den Gruppen Geschichte und Kuriositäten |
| L11 | **Höchstens drei Stufen je Leiter, höchstens 25 Wiederholungen, Schwellensprung höchstens Faktor 2, Quotenabfall höchstens Faktor 2,5.** | Von sieben vierstufigen Serien im Vorbild halten fünf unter 35 %; die zweistufige hält 79,4 % (R7 §7.3, §8.3). Nicht die Tätigkeit allein entscheidet, sondern Tätigkeit **und** Schrittweite (R9 §4.1 W3). | `pruefe_zaehlleitern`, vier eigene Tests |
| L12 | **Fortschritt ist im Spiel sichtbar, nicht nur bei Steam.** Jede mehrstufige Bedingung hat eine Leiste im Erfolgsbuch; `IndicateAchievementProgress` nur bei Stufenwechsel. | Ein unsichtbarer Zähler ist eine versteckte Aufgabe (R7 §8.3 Punkt 4); Fortschrittsmeldungen sind clientseitig nicht einzeln abschaltbar – genau die Pop-up-Störung, die der Inhaber markiert hat (R3 §1.4). | Abschnitt 11; die Steam-Festlegungen stehen im Block `steam` der Datendatei |
| L13 | **Keine globale Vollständigkeitsprozentzahl.** Fortschritt nur je Set; kein „37 % perfekt“ auf dem Startbildschirm. | Die Perfektions-Anzeige verändert das Spiel „ins Gegenteil des Entspannten“ (R3 §4.5, §7 Gegenmittel 10). | Der einzige Meta-Erfolg verlangt 11 von 12 Gruppen und wird über eine Stückzahl geprüft, nie über Prozent |
| L14 | **Jede Bedingung ist nachträglich prüfbar.** Beim Laden eines Spielstands prüft der Regelkern alle Bedingungen gegen die Historie und trägt Versäumtes nach. | „Fehler blockiert Erfolg“ ist der am härtesten bestrafte Fehlertyp; Microsoft hat deshalb einmal einen Erfolg gelöscht (R3 §2.3, §7 Gegenmittel 6). Mit unserer ereignisbasierten Historie ist das machbar, bei zählerbasierten Spielen nicht. | Kanon-Ereignis `erfolg_nachgetragen`; Trigger sind Daten, kein Code |

**Was aus L1 bis L14 folgt, in einem Satz:** Der Katalog belohnt, was der Spieler **entschieden** hat, und nicht, wie lange er dabei geblieben ist.

---

## 3. Aufbau des Katalogs

**96 Erfolge in 12 Gruppen.** Die Gruppen sind gleichzeitig die Abschnitte des Erfolgsbuchs im Spiel **und** die Steam-Erfolgs-Sets (Beta seit 15.10.2026, R3 §1.7). Damit bleibt ein 100-Prozent-Stand des Hauptspiels dauerhaft gültig: jede Erweiterung bekommt ein eigenes Set und kommt nie ins Hauptset.

| Gruppe | Erfolge | Median | Spanne | Zweck |
|---|---|---|---|---|
| **Einstieg** | 8 | 74 % | 64–89 % | Die ersten fuenfundzwanzig Minuten. Jeder Erfolg hier ist eine Handlung, die der Spieler sowieso tut, und keiner verlangt eine Menge. |
| **Handel** | 9 | 31 % | 19–52 % | Einkauf und Verkauf. Hier liegen die beiden einzigen Mengenleitern des Katalogs, je dreistufig und je mit Qualitaetsbedingung. |
| **Verhandlung** | 8 | 35 % | 12–55 % | Das Gespraech. Gemessen wird, wie es gefuehrt wurde, nicht wie oft. |
| **Diagnose und Inspektion** | 9 | 28 % | 9–47 % | Vor dem Kauf hinsehen. Die dritte Mengenleiter sitzt hier, und sie zaehlt Pruefungen, weil jede Pruefung Geld kostet. |
| **Werkstatt** | 7 | 25 % | 8–61 % | Reparatur, Aufbereitung, Hauptuntersuchung. Keine Handgriff-Zaehlung: kein Waschen, kein Tanken, kein Polieren. |
| **Betrieb und Ausbau** | 8 | 35 % | 7–66 % | Stellplaetze, Hebebuehnen, Personal, Rang, Zertifikate, Kredit. Viele kleine Stufen, die erste in der ersten Spielstunde. |
| **Sammlung** | 10 | 20 % | 10–59 % | Album, Nachschlagewerk, Fundliste, Schauraum. Alle Felder sind von Anfang an sichtbar und benannt. |
| **Meisterschaft** | 9 | 11 % | 4–24 % | Koennen statt Zeit. Jeder Erfolg hier misst ein Ergebnis, das der Spieler selbst verbessert hat. |
| **Privatleben** | 8 | 28 % | 10–57 % | Abend, Wohnung, drei Figuren. Kein Privatleben-Erfolg gibt je einen Geschaeftsvorteil. |
| **Geschichte** | 7 | 30 % | 14–56 % | Die sechs Kapitel, die Altlasten, die Rivalin, die Wegwahl, der Epilog. Verborgen nur dort, wo die Beschreibung spoilern wuerde. |
| **Kuriositaeten** | 7 | 26 % | 4–41 % | Scherz, Entdeckung, Lehrmoment und die drei Grauzonen-Erfolge. Die einzige Gruppe, die der Abschluss-Erfolg nicht verlangt. |
| **Spaetspiel** | 6 | 8 % | 3–12 % | Was nach dreissig Stunden noch zu erreichen ist, ohne von vorn anzufangen. |
| **Summe** | **96** | **26 %** | **3–89 %** | |

**Sieben Zeitpunkte statt Stundenangaben.** Ein Erfolg sagt nicht „nach 12 Stunden“, sondern in welchem Abschnitt des Spiels er liegt. Das ist ehrlicher, weil die Spielgeschwindigkeit einstellbar ist (Spieltag 3 bis 30 Minuten, Standard 10).

| Zeitpunkt | Erfolge | Was dort passiert |
|---|---|---|
| Erste drei Minuten | 1 | Innerhalb des gefuehrten Einstiegs. Genau ein Erfolg liegt hier. |
| Minute 3 bis 25 | 11 | Die erste Sitzung. Hier muessen der fuenfte bis zehnte Erfolg fallen. |
| Stunde 1 bis 3 | 19 | Der erste Spielmonat: erster Ausbau, erster Mitarbeiter, erstes Kapitel. |
| Stunde 3 bis 10 | 24 | Das erste Quartal. Hier arbeiten die mittleren Stufen der Leitern. |
| Stunde 10 bis 30 | 29 | Das erste Spieljahr. Hier liegen die Meisterschaftsnachweise. |
| Stunde 30 bis 60 | 9 | Nach der Kampagne: Zweigbetrieb, Wochenlagen, eigene Ziele. |
| Ab Stunde 60 | 3 | Die Spitze. Drei Erfolge liegen hier, keiner davon eine Wiederholung. |

**Zwölf Leiterstufen in vier Leitern.** Mehr Zählleitern gibt es nicht. Jede Leiter liegt auf einer Kerntätigkeit, hat drei Stufen, hält die Schwelle bei höchstens 25 und wechselt mit jeder Stufe die Qualitätsbedingung – es ist also nie „mehr vom Gleichen“.

| Leiter | Stufe 1 | Stufe 2 | Stufe 3 | Schwellen | Quoten | Abfall je Stufe |
|---|---|---|---|---|---|---|
| **einkauf** | Acht unter Marktwert | Sechzehn ohne blinden Fleck | Fuenfundzwanzig mit Augenmass | 8 → 16 → 25 | 48 % → 31 % → 19 % | 1.55× / 1.63× |
| **verkauf** | Acht ohne Rueckfrage | Sechzehn, keiner kam zurueck | Fuenfundzwanzig, Papier passt | 8 → 16 → 25 | 52 % → 34 % → 22 % | 1.53× / 1.55× |
| **verhandlung** | Acht Gespraeche, wach | Sechzehn und zwei von drei | Fuenfundzwanzig, Preis gehalten | 8 → 16 → 25 | 55 % → 37 % → 24 % | 1.49× / 1.54× |
| **pruefung** | Acht Mal unters Blech | Sechzehn Mal richtig geraten | Fuenfundzwanzig, vier von fuenf | 8 → 16 → 25 | 44 % → 28 % → 17 % | 1.57× / 1.65× |

*(Die Spalte „Stufe 1 bis 3“ nennt die Namen der drei Erfolge; die Zahlen daneben gehören paarweise dazu. Zum Vergleich: im Hauptvorbild fällt die Waschleiter um Faktor 3,8, dann 7,3, dann 2,0 – insgesamt 56×. Hier ist der steilste Einzelschritt 1.65×.)*

**Drei Grauzonen-Erfolge und ein Lehrmoment – mit ihrem ehrlichen Gegenpart.** Das ist die Tabelle, auf die es ankommt. Betrug ist als Spielstil erlaubt (Leitplanke), aber er ist nie der frühere und nie der leichtere Weg.

| Grauzone / Lehrmoment | Quote | Zeitpunkt | ehrlicher Gegenpart | Quote | Zeitpunkt | Abstand |
|---|---|---|---|---|---|---|
| `kleiner_rost` (Der kleine Rost) | 41 % | Stunde 1 bis 3 | `erste_offenlegung` (Nichts verschwiegen) | 64 % | Minute 3 bis 25 | 23 Punkte leichter, 1 Zeitstufen früher |
| `haelt_schon` (Haelt schon) | 10 % | Stunde 10 bis 30 | `notloesung_offengelegt` (Die Notloesung im Vertrag) | 20 % | Stunde 3 bis 10 | 10 Punkte leichter, 1 Zeitstufen früher |
| `nie_erwischt` (Nie erwischt) | 4 % | Ab Stunde 60 | `fuenfzig_mal_nichts_verschwiegen` (Fuenfzig Mal nichts verschwiegen) | 6 % | Stunde 30 bis 60 | 2 Punkte leichter, 1 Zeitstufen früher |
| `einmal_reingefallen` (Einmal reingefallen) | 29 % | Stunde 1 bis 3 | `gibt_es_nicht` (Das gibt es nicht) | 35 % | Stunde 1 bis 3 | 6 Punkte leichter, 0 Zeitstufen früher |

Im Hauptvorbild sieht dieselbe Tabelle so aus: Betrugserfolg 88,4 % **vor** dem ersten Verkauf (82,4 %) – also 6 Punkte leichter und mindestens eine Zeitstufe früher. Genau das dreht dieses Kapitel um.

---

## 4. (b) Der vollständige Erfolgskatalog

Die Spalte **Bedingung** zeigt den Trigger in Kurzschrift: `ereignis_id` für ein Ereignis, `statistik_id ab n` für eine Statistik, `UND` / `ODER` / `DANN` (Reihenfolge) / `NIE` für die Verknüpfungen, „in n Spieltagen“ für ein Zeitfenster. Die vollständigen Bedingungen stehen als Daten in `daten/erfolge.json`; jede ist mit `kanon_lib.pruefe_trigger` geprüft. Die Spalte **Bindet, weil …** ist der Kern der Begründung; die ganze Begründung steht im Feld `begruendung` der Datendatei, und das Prüfskript verlangt dort mindestens 80 Zeichen.

#### Einstieg (First steps) – 8 Erfolge, Median 74 %, Spanne 64 bis 89 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `hof_angetreten` | **Das Erbe** / The Inheritance | Den Hof Dornegg uebernehmen und die vier geerbten Fahrzeuge ansehen. / *Take over the Dornegg yard and look at the four inherited cars.* | `hof_uebernommen` | 89 % | Erste drei Minuten | nein | er den Spieler in der Sekunde ankommen laesst, in der er den Hof zum ersten Mal sieht - und weil er nichts verlangt als hinzusehen |
| `erste_schaetzung` | **Bauchgefuehl** / Gut Feeling | Zum ersten Mal den Wert eines Fahrzeugs selbst schaetzen, bevor das Spiel ihn nennt. / *Estimate a car's value yourself, before the game tells you.* | `wertschaetzung_abgegeben` | 82 % | Minute 3 bis 25 | nein | der naechste Erfolg sofort zeigt, wie weit man daneben lag |
| `erstes_fahrzeug_gekauft` | **Erster Einkauf** / First Purchase | Das erste Fahrzeug in den eigenen Bestand holen. / *Bring your first car into your own stock.* | `fahrzeug_gekauft` | 78 % | Minute 3 bis 25 | nein | mit dem Kauf die Standzeituhr anfaengt zu laufen - der Spieler hat ab jetzt etwas zu verlieren |
| `erstes_inserat` | **Preisschild dran** / Price Tag On | Ein Fahrzeug mit Preis und Kanal inserieren. / *List a car with a price and a sales channel.* | `fahrzeug_inseriert` | 76 % | Minute 3 bis 25 | nein | die Entscheidung sofort sichtbar wird: Preislabel und Standzeitprognose stehen daneben |
| `erste_rechnung` | **Von oben nach unten** / Top Down | Die Einkaufsgrenze einmal selbst ausrechnen: vom Marktwert abwaerts ueber Reparatur, Aufbereitung und Standkosten. / *Work out a purchase ceiling yourself: from market value down through repairs, reconditioning and holding costs.* | `einkaufsgrenze_berechnet` | 73 % | Minute 3 bis 25 | nein | der Spieler nach dieser Rechnung zum ersten Mal weiss, warum ein Angebot zu teuer ist - und das ist ein Argument, das er in der naechsten Verhandlung benutzen kann |
| `erster_verkauf` | **Erster Verkauf** / First Sale | Das erste Fahrzeug verkaufen und den Rohertrag sehen. / *Sell your first car and see the gross margin.* | `fahrzeug_verkauft` | 71 % | Minute 3 bis 25 | nein | hier erstmals beide Zahlen nebeneinander stehen: der Rohertrag, der Freude macht, und die Standkosten, die ihn kleiner machen |
| `erster_tagesabschluss` | **Die ehrliche Zahl** / The Honest Number | Einen Spieltag abrechnen und den Unterschied zwischen Rohertrag und Betriebsergebnis lesen. / *Close a day's books and read the difference between gross margin and operating result.* | `tag_abgeschlossen` | 69 % | Minute 3 bis 25 | nein | hier die eine Vorschau auf morgen steht - der Grund, noch einen Tag zu spielen |
| `erste_offenlegung` | **Nichts verschwiegen** / Nothing Held Back | Ein Fahrzeug mit allen bekannten Maengeln und Historienluecken im Vertrag verkaufen. / *Sell a car with every known defect and history gap written into the contract.* | `offenlegung_vollstaendig` | 64 % | Minute 3 bis 25 | nein | Offenlegung hier kein Verzicht ist, sondern ein Argument, das im Preis zurueckkommt |

#### Handel (Trading) – 9 Erfolge, Median 31 %, Spanne 19 bis 52 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `handel_acht_sauber` | **Acht ohne Rueckfrage** / Eight Without a Call Back | Acht Fahrzeuge verkaufen, ohne eine einzige Reklamation. / *Sell eight cars without a single complaint.* | `fahrzeuge_verkauft` ab 8 UND `reklamationen` hoechstens 0 | 52 % | Stunde 1 bis 3 | nein | der Spieler ab dem fuenften Verkauf auf eine Zahl achtet, die er sonst nicht beachten wuerde |
| `handel_sechzehn_ohne_ruecktritt` | **Sechzehn, keiner kam zurueck** / Sixteen, None Came Back | Sechzehn Fahrzeuge verkaufen, ohne einen einzigen Ruecktritt. / *Sell sixteen cars without a single reversal.* | `fahrzeuge_verkauft` ab 16 UND `ruecktritte` hoechstens 0 | 34 % | Stunde 3 bis 10 | nein | Ruecktritte teuer sind und der Spieler hier lernt, wen er besser nicht beliefert |
| `handel_fuenfundzwanzig_ehrlich` | **Fuenfundzwanzig, Papier passt** / Twenty-Five, Paperwork Clean | Fuenfundzwanzig Fahrzeuge verkaufen, davon mindestens neun von zehn mit vollstaendiger Offenlegung, bei einer Reklamationsquote unter zehn Prozent. / *Sell twenty-five cars, at least nine in ten with full disclosure, at a complaint rate below ten percent.* | `fahrzeuge_verkauft` ab 25 UND `ehrlichkeitsquote` ab 90 UND `reklamationsquote` hoechstens 10 | 22 % | Stunde 10 bis 30 | nein | er nicht durch Fleiss zu holen ist, sondern nur durch eine Spielweise |
| `einkauf_acht_unter_markt` | **Acht unter Marktwert** / Eight Below Market | Acht Fahrzeuge kaufen und im Mittel mindestens fuenf Prozent unter dem Marktwert bleiben. / *Buy eight cars and stay at least five percent below market value on average.* | `fahrzeuge_gekauft` ab 8 UND `mittlerer_einkaufsabschlag` ab 5 | 48 % | Stunde 1 bis 3 | nein | der Spieler zum ersten Mal einen Mittelwert ueber mehrere Geschaefte verfolgt und nicht nur das einzelne |
| `einkauf_sechzehn_wachsam` | **Sechzehn ohne blinden Fleck** / Sixteen With No Blind Spot | Sechzehn Fahrzeuge kaufen und dabei zehn Mal in Folge keinen Betrug uebersehen. / *Buy sixteen cars and go ten purchases in a row without missing a fraud.* | `fahrzeuge_gekauft` ab 16 UND `serie_betrug_vor_kauf_erkannt` ab 10 | 31 % | Stunde 3 bis 10 | nein | die Serie laufend sichtbar ist und ein uebersehener Hinweis sie bricht, ohne die Bestlaenge zu loeschen |
| `einkauf_fuenfundzwanzig_treffsicher` | **Fuenfundzwanzig mit Augenmass** / Twenty-Five With a Good Eye | Fuenfundzwanzig Fahrzeuge kaufen und die mittlere Schaetzabweichung unter acht Prozent halten. / *Buy twenty-five cars and keep your average appraisal error below eight percent.* | `fahrzeuge_gekauft` ab 25 UND `mittlere_schaetzabweichung` hoechstens 8 | 19 % | Stunde 10 bis 30 | nein | die Kurve nach oben zeigt, wenn man aufmerksam spielt - und das ist belegt die wirksamste Form von Rueckmeldung |
| `standzeit_schlaegt_aufschlag` | **Schneller statt teurer** / Faster Beats Dearer | Fuenfzehn Fahrzeuge verkaufen und die mittlere Standzeit unter vierzig Markttagen halten. / *Sell fifteen cars and keep average time on the lot below forty market days.* | `fahrzeuge_verkauft` ab 15 UND `mittlere_standtage` hoechstens 40 | 21 % | Stunde 10 bis 30 | nein | er die Spielweise umdreht: nicht auf den besten Preis warten, sondern den Platz freimachen |
| `langsteher_gerettet` | **Der Ladenhueter** / The Shelf-Warmer | Ein Fahrzeug verkaufen, das vorher die 90-Markttage-Schwelle erreicht hatte. / *Sell a car that had already passed the ninety-market-day mark.* | `standtage_schwelle_erreicht` (schwelle=90) DANN `fahrzeug_verkauft` | 43 % | Stunde 3 bis 10 | nein | er aus der aergerlichsten Zeile der Bestandsliste eine Aufgabe macht |
| `kein_grosshandel` | **Keine Abgabe** / No Dumping | Fuenfundzwanzig Fahrzeuge verkaufen, ohne ein einziges an den Grosshandel abzugeben. / *Sell twenty-five cars without dumping a single one to the wholesale trade.* | `fahrzeuge_verkauft` ab 25 UND `verkaeufe_grosshandel` hoechstens 0 | 26 % | Stunde 10 bis 30 | nein | er eine Entscheidung belohnt, die man schon beim Kauf trifft und nicht beim Verkauf |

#### Verhandlung (Negotiation) – 8 Erfolge, Median 35 %, Spanne 12 bis 55 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `verhandlung_acht_bei_kraeften` | **Acht Gespraeche, wach** / Eight Talks, Wide Awake | Acht Verhandlungen abschliessen, ohne eine einzige im Zustand erschoepft zu fuehren. / *Close eight negotiations without conducting a single one while exhausted.* | `verhandlungen_geschlossen` ab 8 UND `verhandlungen_erschoepft` hoechstens 0 | 55 % | Stunde 1 bis 3 | nein | er zwei Systeme in einer Bedingung verknuepft, die sonst nebeneinander laufen wuerden |
| `verhandlung_sechzehn_erfolgreich` | **Sechzehn und zwei von drei** / Sixteen, Two in Three | Sechzehn Verhandlungen abschliessen und dabei mindestens sechs von zehn Gespraechen zum Abschluss bringen. / *Close sixteen negotiations while finishing at least six in ten talks with a deal.* | `verhandlungen_geschlossen` ab 16 UND `verhandlungserfolgsquote` ab 60 | 37 % | Stunde 3 bis 10 | nein | die Quote sofort nach jedem Gespraech neu dasteht |
| `verhandlung_fuenfundzwanzig_ohne_nachlass` | **Fuenfundzwanzig, Preis gehalten** / Twenty-Five, Price Held | Fuenfundzwanzig Verhandlungen abschliessen und dabei fuenf Abschluesse in Folge ohne Preisnachlass schaffen. / *Close twenty-five negotiations and land five deals in a row with no price cut.* | `verhandlungen_geschlossen` ab 25 UND `serie_verhandlungen_ohne_nachlass` ab 5 | 24 % | Stunde 10 bis 30 | nein | die Serie laufend sichtbar ist und der sechste Nachlass sie bricht |
| `zum_schild_verkauft` | **Zum Schild verkauft** / Sold at the Sticker | Eine Verhandlung ohne einen Euro Nachlass abschliessen. / *Close a negotiation without a single euro off.* | `verhandlung_ohne_nachlass_gewonnen` | 50 % | Stunde 1 bis 3 | nein | er eine Alternative zeigt, auf die ein Spieler von allein selten kommt: nicht billiger werden, sondern mehr mitgeben |
| `winterreifen_statt_nachlass` | **Winterreifen statt Nachlass** / Winter Tyres, Not a Discount | Erst ein Zugestaendnis machen, dann die Verhandlung ohne Preisnachlass gewinnen. / *Make a concession first, then win the negotiation without cutting the price.* | `zugestaendnis_gemacht` DANN `verhandlung_ohne_nachlass_gewonnen` | 40 % | Stunde 1 bis 3 | nein | die Folge-Bedingung das Koennen prueft und nicht das Glueck |
| `papier_schlaegt_bauchgefuehl` | **Papier schlaegt Bauchgefuehl** / Paper Beats Hunch | Fuenf Mal mit einem Gutachten argumentieren. / *Argue from a written appraisal five times.* | `argument_vorgebracht` (belegt_durch=gutachten) x5 | 29 % | Stunde 3 bis 10 | nein | der Spieler lernt, das Gutachten vor der Verhandlung zu bestellen statt danach |
| `gespraech_gedreht` | **Das Gespraech gedreht** / Turned the Room | Die Stimmung eines Gegenueber kippen lassen und danach abschliessen. / *Turn the other side's mood around and then close.* | `stimmung_gewechselt` DANN `verhandlung_geschlossen` | 33 % | Stunde 1 bis 3 | nein | er ein Gespraech aus einer Zahlenschlacht in eine Beobachtungsaufgabe verwandelt - genau der Unterschied, den Vorgabe V9 verlangt |
| `grenze_gelesen` | **Die Grenze gelesen** / Reading the Limit | Die Schmerzgrenze des Gegenueber erkennen und das Gespraech danach trotzdem ohne Preisnachlass gewinnen. / *Spot the other side's limit and still win the talk without cutting the price.* | `schmerzgrenze_erreicht` DANN `verhandlung_ohne_nachlass_gewonnen` | 12 % | Stunde 10 bis 30 | nein | er eine Lage belohnt, die sonst als Scheitern gilt |

#### Diagnose und Inspektion (Diagnosis and inspection) – 9 Erfolge, Median 28 %, Spanne 9 bis 47 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `diagnose_acht_pruefungen` | **Acht Mal unters Blech** / Eight Times Under the Skin | Acht Technikpruefungen durchfuehren und mindestens die Haelfte der eigenen Diagnosen bestaetigt bekommen. / *Run eight technical inspections and have at least half your own diagnoses confirmed.* | `pruefungen_technik` ab 8 UND `diagnosetreffer_quote` ab 50 | 44 % | Stunde 1 bis 3 | nein | die Trefferquote eine Zahl ueber den Spieler ist und nicht ueber sein Fahrzeug |
| `diagnose_sechzehn_pruefungen` | **Sechzehn Mal richtig geraten** / Sixteen Good Calls | Sechzehn Technikpruefungen durchfuehren und zwei von drei Diagnosen bestaetigt bekommen. / *Run sixteen technical inspections and have two in three diagnoses confirmed.* | `pruefungen_technik` ab 16 UND `diagnosetreffer_quote` ab 65 | 28 % | Stunde 3 bis 10 | nein | der Spieler die Quote selbst in der Hand hat: weniger raten, mehr pruefen |
| `diagnose_fuenfundzwanzig_pruefungen` | **Fuenfundzwanzig, vier von fuenf** / Twenty-Five, Four in Five | Fuenfundzwanzig Technikpruefungen durchfuehren und vier von fuenf Diagnosen bestaetigt bekommen. / *Run twenty-five technical inspections and have four in five diagnoses confirmed.* | `pruefungen_technik` ab 25 UND `diagnosetreffer_quote` ab 80 | 17 % | Stunde 10 bis 30 | nein | er die einzige Faehigkeit messbar macht, die der Spieler wirklich erwirbt - und zwar er selbst, nicht seine Figur |
| `vor_dem_handschlag` | **Vor dem Handschlag** / Before the Handshake | Einen Mangel entdecken und das Angebot daraufhin liegen lassen. / *Find a defect and then walk away from the deal.* | `mangel_entdeckt` DANN `kauf_abgelehnt` | 47 % | Stunde 1 bis 3 | nein | er die Angst nimmt, ein Angebot zu verpassen - und damit die Grundlage fuer jede ruhige Einkaufsentscheidung legt |
| `die_luecke` | **Die Luecke** / The Gap | Eine Luecke in der Fahrzeughistorie finden. / *Find a gap in a car's documented history.* | `historienluecke_gefunden` | 42 % | Stunde 1 bis 3 | nein | er aus dem Papierkram des Fahrzeugs ein Raetsel macht, das man ohne Wuerfel loesen kann |
| `zurueckgedreht` | **Zurueckgedreht** / Wound Back | Erst eine Historienluecke finden, dann daraus eine Tachomanipulation nachweisen - vor dem Kauf. / *Find a history gap first, then prove odometer tampering from it, before you buy.* | `historienluecke_gefunden` DANN `tachomanipulation_nachgewiesen` (vor_kauf=True) | 15 % | Stunde 3 bis 10 | nein | der Spieler beim naechsten Scheckheft von allein genauer hinsieht |
| `ohne_gutachter` | **Ohne Gutachter** / Without the Expert | Drei verschwiegene Unfallschaeden erkennen, ohne ein einziges Gutachten beauftragt zu haben. / *Spot three concealed accident repairs without ever commissioning an appraisal.* | `unfallschaeden_erkannt` ab 3 UND `gutachten_beauftragt` hoechstens 0 | 9 % | Stunde 10 bis 30 | nein | er Geld spart, das man sonst jedem Verdacht nachwerfen muesste - der Lohn ist spuerbar und nicht nur ein Symbol |
| `salz_und_schlamm` | **Salz und Schlamm** / Salt and Silt | Ein Hochwasserfahrzeug an seinen Spuren erkennen. / *Identify a flood-damaged car from its traces.* | `wasserschaden_entdeckt` | 11 % | Stunde 3 bis 10 | nein | er eine Sorte Fahrzeug fuer immer anders aussehen laesst |
| `gibt_es_nicht` | **Das gibt es nicht** / No Such Car | Ein Scheinangebot an seinen Indizien erkennen, ohne je Vorkasse verloren zu haben. / *Spot a fake listing from its tell-tale signs, without ever having lost money to an advance payment.* | `fake_inserat_erkannt` UND NIE `vorkasse_verloren` | 35 % | Stunde 1 bis 3 | nein | er Aufmerksamkeit belohnt, bevor sie etwas kostet - und weil die Bedingung ausdruecklich verlangt, dass es noch nie passiert ist |

#### Werkstatt (Workshop) – 7 Erfolge, Median 25 %, Spanne 8 bis 61 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `haken_dran` | **Haken dran** / Signed Off | Einen Werkstattauftrag abschliessen, der keine Nacharbeit braucht. / *Complete a workshop job that needs no rework.* | `werkstattauftrag_abgeschlossen` (nacharbeit_noetig=False) | 61 % | Minute 3 bis 25 | nein | der Spieler in der ersten halben Stunde einmal erlebt, wie es sich anfuehlt, wenn ein Auftrag durchlaeuft, ohne zurueckzukommen |
| `plakette` | **Plakette** / The Sticker | Ein Fahrzeug durch die Hauptuntersuchung bringen. / *Get a car through its roadworthiness test.* | `hu_ergebnis` (bestanden=True) | 51 % | Stunde 1 bis 3 | nein | er zwei Systeme verbindet - Werkstatt und Fahrzeughistorie - und weil der Spieler ab jetzt weiss, dass die Prueffrist ein Verkaufsargument ist |
| `drei_tage_fertig` | **Drei Tage, fertig** / Three Days, Done | Fuenf Aufbereitungen in Folge in hoechstens drei Tagen abschliessen. / *Finish five reconditioning jobs in a row in three days or less.* | `serie_aufbereitung_schnell` ab 5 | 25 % | Stunde 3 bis 10 | nein | er eine Zahl belohnt, die sonst niemand beachtet, und weil der Abbruch nichts loescht |
| `zwanzig_ohne_notloesung` | **Zwanzig ohne Notloesung** / Twenty Without a Stopgap | Zwanzig Werkstattauftraege abschliessen, ohne eine einzige Notloesung einzubauen. / *Complete twenty workshop jobs without fitting a single stopgap.* | `werkstattauftraege` ab 20 UND `notloesungen` hoechstens 0 | 18 % | Stunde 10 bis 30 | nein | er eine Haltung belohnt, die sich erst nach Wochen auszahlt |
| `notloesung_offengelegt` | **Die Notloesung im Vertrag** / The Stopgap on Paper | Eine Notloesung einbauen und sie dem Kunden vor dem Verkauf nennen. / *Fit a stopgap and tell the customer about it before the sale.* | `notloesung_eingebaut` DANN `mangel_offengelegt` | 20 % | Stunde 3 bis 10 | nein | er zeigt, dass die Grauzone eine Preisfrage ist und keine Charakterfrage: offengelegt kostet sie Geld, verschwiegen kostet sie den Ruf |
| `trotzdem_fertig` | **Trotzdem fertig** / Finished Anyway | Einen Auftrag abschliessen, fuer den ein Teil nicht lieferbar war. / *Complete a job for which a part was unavailable.* | `teil_nicht_lieferbar` DANN `werkstattauftrag_abgeschlossen` | 30 % | Stunde 3 bis 10 | nein | er aus einer Sperre eine Entscheidung macht |
| `buehne_steht_nie_still` | **Die Buehne steht nie still** / The Lift Never Idles | Dreissig Werkstattauftraege abschliessen und die mittlere Durchlaufzeit unter drei Spieltagen halten. / *Complete thirty workshop jobs and keep average turnaround under three in-game days.* | `werkstattauftraege` ab 30 UND `mittlere_durchlaufzeit` hoechstens 3 | 8 % | Stunde 10 bis 30 | nein | er die Kapazitaetsfrage stellt, die den Ausbau der zweiten Buehne rechtfertigt |

#### Betrieb und Ausbau (Business and expansion) – 8 Erfolge, Median 35 %, Spanne 7 bis 66 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `platz_acht` | **Platz Nummer acht** / Space Number Eight | Den ersten neuen Stellplatz bauen. / *Build your first new parking space.* | `stellplatz_gebaut` | 66 % | Minute 3 bis 25 | nein | man ihn vom Hof aus sieht |
| `zweite_buehne` | **Zweite Buehne** / Second Lift | Eine zweite Hebebuehne bauen. / *Build a second vehicle lift.* | `hebebuehne_gebaut` | 45 % | Stunde 1 bis 3 | nein | er die Werkstattkapazitaet verdoppelt und damit sofort in der Standzeit sichtbar wird |
| `nicht_mehr_allein` | **Nicht mehr allein** / Not Alone Anymore | Den ersten Mitarbeiter einstellen. / *Hire your first member of staff.* | `mitarbeiter_eingestellt` | 54 % | Stunde 1 bis 3 | nein | Jonas Wiegand eine Figur ist und keine Zeile in einer Tabelle |
| `rang_fachhaendler` | **Fachhaendler** / Specialist Dealer | Die Rangstufe Fachhaendler erreichen. / *Reach the rank of specialist dealer.* | `haendlerrang_erreicht` (rang=fachhaendler) | 32 % | Stunde 3 bis 10 | nein | der Rang dem Fortschritt einen Namen gibt, den man im Ort hoert |
| `rang_haus_mit_namen` | **Haus mit Namen** / House With a Name | Die Rangstufe Haus mit Namen erreichen. / *Reach the rank of a house with a name.* | `haendlerrang_erreicht` (rang=haus_mit_namen) | 7 % | Stunde 30 bis 60 | nein | der Grossvater-Satz im Buero haengt und dieser Rang ihn einloest: ein Auto verkauft man zweimal, einmal an den Kunden und einmal an seinen Nachbarn |
| `erstes_zertifikat` | **Schwarz auf Papier** / Certified | Ein Zertifikat erwerben. / *Earn a certification.* | `zertifikat_erworben` | 38 % | Stunde 3 bis 10 | nein | die Pruefung wiederholbar ist und nichts kostet ausser Zeit |
| `schuldenfrei` | **Schuldenfrei** / Debt Free | Einen Kredit vollstaendig zurueckzahlen. / *Pay off a loan in full.* | `kredit_abgeloest` | 23 % | Stunde 10 bis 30 | nein | er eine Zahl belohnt, die der Spieler ueber Monate selbst gesteuert hat |
| `nie_knapp_geworden` | **Nie knapp geworden** / Never Ran Dry | Ein ganzes Quartal ohne eine einzige Liquiditaetswarnung fuehren. / *Run a full quarter without a single liquidity warning.* | `serie_tage_ohne_liquiditaetswarnung` ab 84 | 13 % | Stunde 10 bis 30 | nein | die Serie jeden Abend eine Zahl laenger wird und der Spieler sie schuetzen will - ohne dass ein Abbruch etwas loescht |

#### Sammlung (Collection) – 10 Erfolge, Median 20 %, Spanne 10 bis 59 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `erste_seite` | **Erste Seite** / First Page | Das erste Feld im Album belegen. / *Fill the first field in your album.* | `albumfeld_gefuellt` | 59 % | Minute 3 bis 25 | nein | das erste belegte Feld die neunundsechzig leeren erst sichtbar macht |
| `ein_set_voll` | **Ein Set voll** / One Set Complete | Eine Sammelachse vollstaendig belegen. / *Complete one collection axis in full.* | `albumset_abgeschlossen` | 36 % | Stunde 3 bis 10 | nein | der Abschluss eine Dekoration gibt, die auf dem Hof steht |
| `acht_jahrzehnte` | **Acht Jahrzehnte** / Eight Decades | Die Sammelachse Baujahrzehnte vollstaendig belegen. / *Complete the decades axis in full.* | `albumset_abgeschlossen` (achse=baujahrzehnte) | 10 % | Stunde 10 bis 30 | nein | er den Spieler in Marktsegmente treibt, die er sonst nie anfassen wuerde |
| `alle_acht_marken` | **Alle acht Marken** / All Eight Brands | Von jeder der acht Marken mindestens ein Fahrzeug gehandelt haben. / *Trade at least one car from each of the eight brands.* | `albumset_abgeschlossen` (achse=markensammlung) | 20 % | Stunde 3 bis 10 | nein | der Spieler dabei lernt, welche Marke welches Geschaeft ist - das ist Wissen, nicht Fleiss |
| `von_klein_bis_oberklasse` | **Von Kleinstwagen bis Oberklasse** / From City Car to Luxury | Von jedem der zehn Segmente mindestens ein Fahrzeug gehandelt haben. / *Trade at least one car from each of the ten segments.* | `albumset_abgeschlossen` (achse=segmentsammlung) | 14 % | Stunde 10 bis 30 | nein | das letzte Feld eine echte unternehmerische Entscheidung verlangt und nicht einen weiteren Durchgang |
| `nicht_zu_verkaufen` | **Nicht zu verkaufen** / Not For Sale | Ein Fahrzeug in den Schauraum stellen statt in den Verkauf. / *Put a car in the showroom instead of up for sale.* | `museumsstueck_aufgenommen` | 28 % | Stunde 3 bis 10 | nein | der Spieler zum ersten Mal etwas behaelt, das er verkaufen koennte |
| `dem_hinweis_gefolgt` | **Dem Hinweis gefolgt** / Followed the Lead | Einen Hinweis auf ein gesuchtes Fahrzeug erhalten und das Fahrzeug finden. / *Get a lead on a wanted car and then find it.* | `fundliste_hinweis_erhalten` DANN `fundstueck_gefunden` | 22 % | Stunde 3 bis 10 | nein | Norbert Sahm vom Klassikerkreis Hinweise gegen Zuverlaessigkeit gibt und nicht gegen Geld |
| `halbes_nachschlagewerk` | **Halbes Nachschlagewerk** / Half the Handbook | Zweiunddreissig Eintraege im Nachschlagewerk durch eigene Arbeit freischalten. / *Unlock thirty-two handbook entries through your own work.* | `enzyklopaedieeintraege` ab 32 | 16 % | Stunde 10 bis 30 | nein | jeder Eintrag die naechste Einkaufsentscheidung messbar besser macht |
| `kapital_schlaegt_sammlung` | **Kapital schlaegt Sammlung** / Capital Beats Collection | Ein ausgestelltes Sammlerfahrzeug wieder in den Verkauf geben. / *Put a displayed collector's car back up for sale.* | `sammlerfahrzeuge_freigegeben` ab 1 | 12 % | Stunde 10 bis 30 | nein | er den Spieler ernst nimmt, der die Sammlung dem Betrieb unterordnet - und weil das Albumfeld seine Stufe behaelt, also nichts geloescht wird |
| `album_tadellos` | **Tadellos** / Spotless | Zwoelf Albumfelder in die hoechste Zustandsstufe bringen. / *Raise twelve album fields to the highest condition grade.* | `albumfelder_in_bestzustand` ab 12 | 19 % | Stunde 10 bis 30 | nein | er aus einem Haken eine Skala macht - und Skalen mit kleinen Schritten halten belegt besser als Alles-oder-nichts |

#### Meisterschaft (Mastery) – 9 Erfolge, Median 11 %, Spanne 4 bis 24 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `fuenf_prozent` | **Fuenf Prozent** / Within Five | Zehn Wertschaetzungen in Folge mit weniger als fuenf Prozent Abweichung abgeben. / *Deliver ten appraisals in a row with less than five percent error.* | `serie_schaetzungen_unter_fuenf_prozent` ab 10 | 15 % | Stunde 10 bis 30 | nein | der Spieler selbst besser wird und nicht seine Figur |
| `besser_als_letzte_woche` | **Besser als letzte Woche** / Better Than Last Week | Vierzig Wertschaetzungen abgeben und die mittlere Abweichung unter sechs Prozent druecken. / *Deliver forty appraisals and push your average error below six percent.* | `wertschaetzungen` ab 40 UND `mittlere_schaetzabweichung` hoechstens 6 | 24 % | Stunde 3 bis 10 | nein | er die eine Behauptung pruefbar macht, mit der dieses Spiel steht und faellt: dass man nach zwanzig Stunden besser schaetzt als nach zwei |
| `der_blick` | **Der Blick** / The Eye | Vierzig Diagnosen bestaetigt bekommen und eine Trefferquote ueber 85 Prozent halten. / *Have forty diagnoses confirmed while keeping a hit rate above eighty-five percent.* | `diagnosen_bestaetigt` ab 40 UND `diagnosetreffer_quote` ab 85 | 9 % | Stunde 10 bis 30 | nein | die Quote nach jeder Pruefung neu dasteht - belegt die wirksamste Form von Rueckmeldung fuer bewusstes Ueben |
| `aktenleser` | **Aktenleser** / Paper Trail | Fuenf Historienfaelle loesen und zehn Historienluecken mit Belegen schliessen. / *Solve five history cases and close ten history gaps with documents.* | `historienfaelle_geloest` ab 5 UND `historien_geschlossen` ab 10 | 11 % | Stunde 10 bis 30 | nein | jeder geloeste Fall eine Geschichte ist, die in der Chronik stehen bleibt |
| `fuenfzig_mal_nichts_verschwiegen` | **Fuenfzig Mal nichts verschwiegen** / Fifty Times Nothing Hidden | Fuenfzig Fahrzeuge verkaufen, jedes mit vollstaendiger Offenlegung, und nie selbst getaeuscht haben. / *Sell fifty cars, every one with full disclosure, having never deceived anyone yourself.* | `fahrzeuge_verkauft` ab 50 UND `ehrlichkeitsquote` ab 100 UND NIE `eigene_taeuschung_begangen` | 6 % | Stunde 30 bis 60 | nein | Ehrlichkeit hier eine nachweisbare Leistung ist und keine Selbstbestrafung |
| `ein_prozent` | **Ein Prozent** / One Percent | Vierzig Fahrzeuge verkaufen und dabei eine Umsatzrendite von mindestens einem Prozent erreichen. / *Sell forty cars and reach an operating margin of at least one percent.* | `fahrzeuge_verkauft` ab 40 UND `umsatzrendite` ab 1 | 19 % | Stunde 10 bis 30 | nein | er die Zahl belohnt, die die Vorbilder nicht einmal anzeigen |
| `fuenfundzwanzig_ohne_rueckfrage` | **Fuenfundzwanzig ohne Rueckfrage** / Twenty-Five Without a Complaint | Fuenfundzwanzig Verkaeufe in Folge ohne eine einzige Reklamation. / *Twenty-five sales in a row without a single complaint.* | `serie_verkaeufe_ohne_reklamation` ab 25 | 13 % | Stunde 10 bis 30 | nein | er drei Systeme in einer Zahl zusammenfasst |
| `sieben_hebel` | **Sieben Hebel** / Seven Levers | In allen sieben Meisterschaftsbereichen mindestens die dritte Stufe erreichen. / *Reach at least the third grade in all seven mastery areas.* | `fertigkeitsstufen_spieler` ab 21 | 5 % | Stunde 30 bis 60 | nein | er den Spieler zwingt, auch den Bereich anzufassen, den er bisher gemieden hat |
| `nichts_uebersehen` | **Nichts uebersehen** / Nothing Missed | Fuenfundzwanzig Einkaeufe in Folge, ohne einen Betrug zu uebersehen. / *Twenty-five purchases in a row without missing a single fraud.* | `serie_betrug_vor_kauf_erkannt` ab 25 | 4 % | Stunde 30 bis 60 | nein | die Serie bei jedem Einkauf auf dem Spiel steht, ohne dass ein Abbruch mehr kostet als die Serie selbst |

#### Privatleben (Private life) – 8 Erfolge, Median 28 %, Spanne 10 bis 57 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `erster_feierabend` | **Erster Feierabend** / First Evening Off | Einen Abend mit Ausruhen beenden statt mit Arbeit. / *End an evening by resting instead of working.* | `abend_entschieden` (wahl=ausruhen) | 57 % | Minute 3 bis 25 | nein | der Erholungszustand auf den Verhandlungsspielraum wirkt: Ausruhen ist keine Belohnung, sondern eine Entscheidung mit Folgen |
| `am_kuechentisch` | **Am Kuechentisch** / At the Kitchen Table | Einen Abend mit einem Menschen verbringen. / *Spend an evening with somebody.* | `person_getroffen` | 49 % | Stunde 1 bis 3 | nein | die drei Figuren des Privatlebens je drei geschriebene Szenen haben statt eines Zaehlers |
| `werkstatt_bleibt_zu` | **Werkstatt bleibt zu** / Workshop Stays Shut | Ein ganzes Wochenende ohne eine einzige Arbeitshandlung. / *A whole weekend without a single piece of work.* | `wochenende_freigenommen` | 27 % | Stunde 3 bis 10 | nein | er dem Spieler erlaubt, aufzuhoeren - die wichtigste Einzelmassnahme gegen Kontrollverlust |
| `alte_freunde` | **Alte Freunde** / Old Friends | Mit einer Figur die dritte Beziehungsstufe erreichen. / *Reach the third relationship stage with somebody.* | `beziehungsstufe_erreicht` (stufe=3) | 17 % | Stunde 10 bis 30 | nein | er Zeit kostet, die im Geschaeft fehlt - und das ist die einzige Waehrung, die das Privatleben hier benutzt |
| `der_bleibt` | **Der bleibt** / This One Stays | Ein Fahrzeug dauerhaft als Privatwagen behalten. / *Keep one car for yourself, for good.* | `privatwagen_behalten` | 33 % | Stunde 3 bis 10 | nein | der eigene Wagen in der Hofansicht steht und jeden Morgen daran erinnert, dass nicht alles Ware ist |
| `quartal_bei_kraeften` | **Ein Quartal bei Kraeften** / A Quarter in Good Shape | Ein ganzes Quartal, ohne eine einzige Verhandlung im Zustand erschoepft zu fuehren. / *A whole quarter without conducting a single negotiation while exhausted.* | in 84 Spieltage: `verhandlungen_erschoepft` hoechstens 0 | 10 % | Stunde 10 bis 30 | nein | er die eine Stelle nutzt, an der das Privatleben wirklich ins Geschaeft greift, und sie zur Aufgabe macht |
| `zuhause` | **Zuhause** / Home | Von der Wohnung ueber dem Hof in ein eigenes Zuhause ziehen. / *Move out of the flat above the yard into a place of your own.* | `wohnung_gewechselt` | 21 % | Stunde 10 bis 30 | nein | er das Erbe endgueltig von der eigenen Person trennt: der Hof ist ab jetzt Arbeitsplatz und nicht Zuhause |
| `menschen_vor_geschaeft` | **Menschen vor Geschaeft** / People Before Business | Einen Geschaeftstermin absagen, um bei einem Menschen zu sein. / *Cancel a business appointment to be there for somebody.* | `termin_abgesagt` | 30 % | Stunde 3 bis 10 | nein | er eine Abwaegung belohnt, die sonst nur im Kopf des Spielers stattfindet, und weil kein Privatleben-Erfolg je einen Geschaeftsvorteil gibt |

#### Geschichte (Story) – 7 Erfolge, Median 30 %, Spanne 14 bis 56 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `kapitel_eins` | **Der Stapel auf dem Schreibtisch** / The Pile on the Desk | Kapitel 1 abschliessen: den Bestand aufnehmen, die Buecher oeffnen, den ersten Monat ueberstehen. / *Finish chapter 1: take stock, open the books, survive the first month.* | `kapitel_abgeschlossen` (kapitel=1) | 56 % | Stunde 1 bis 3 | nein | er den ersten Abschnitt abschliesst statt ihn auslaufen zu lassen |
| `erste_akte` | **Die erste Akte** / The First File | Eine Altlast des Grossvaters bereinigen. / *Settle one of your grandfather's old debts.* | `altlast_bereinigt` | 44 % | Stunde 1 bis 3 | nein | die Bereinigung auf drei Wegen moeglich ist - bezahlen, aufklaeren oder aussitzen - und jeder Weg eine andere Folge hat |
| `kapitel_drei` | **Die Kette zieht an** / The Chain Tightens | Kapitel 3 abschliessen. / *Finish chapter 3.* | `kapitel_abgeschlossen` (kapitel=3) | 30 % | Stunde 3 bis 10 | ja | hier die Rivalin vom Nebengeraeusch zum Gegenspieler wird |
| `vera_halm` | **Dreihundert Meter weiter** / Three Hundred Metres Away | Vera Halm zum ersten Mal begegnen. / *Meet Vera Halm for the first time.* | `rivale_aufgetreten` | 52 % | Stunde 1 bis 3 | nein | er eine Person vorstellt und nicht ein Hindernis |
| `nein_gesagt` | **Nein gesagt** / Said No | Ein Angebot der Kette erhalten und sich danach fuer die Unabhaengigkeit entscheiden. / *Receive an offer from the chain and then choose independence.* | `rivalenangebot_erhalten` DANN `wegwahl_getroffen` (weg=unabhaengig) | 14 % | Stunde 10 bis 30 | ja | er eine Entscheidung festhaelt, die der Spieler nicht zurueckdrehen kann - und das Gegenstueck dazu ist genauso viel wert |
| `weggabelung` | **Die Weggabelung** / The Fork in the Road | Die grosse Wegwahl treffen. / *Make the big choice.* | `wegwahl_getroffen` | 22 % | Stunde 10 bis 30 | ja | er die Entscheidung als solche ehrt und nicht ihr Ergebnis |
| `epilog` | **Was daraus geworden ist** / What Became of It | Den Epilog erreichen. / *Reach the epilogue.* | `epilog_erreicht` | 16 % | Stunde 30 bis 60 | ja | danach nicht Schluss ist: der Betrieb laeuft weiter, nur die Kapitel sind zu Ende |

#### Kuriositaeten (Curiosities) – 7 Erfolge, Median 26 %, Spanne 4 bis 41 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `kleiner_rost` | **Der kleine Rost** / A Little Rust | Einen bekannten Mangel einmal nicht nennen. / *Leave one known defect unmentioned.* | `mangel_verschwiegen` | 41 % | Stunde 1 bis 3 | ja | er die Grauzone als Spielstil sichtbar macht, ohne sie zum guenstigsten Weg zu machen |
| `haelt_schon` | **Haelt schon** / That'll Hold | Eine Notloesung einbauen und sie beim Verkauf nicht nennen. / *Fit a stopgap and then not mention it at the sale.* | `notloesung_eingebaut` DANN `mangel_verschwiegen` | 10 % | Stunde 10 bis 30 | ja | er eine Entscheidung mit verzoegerter Folge festhaelt - und weil das Spiel beide Wege zaehlt |
| `nie_erwischt` | **Nie erwischt** / Never Caught | Zehn eigene Taeuschungen begehen, ohne dass eine einzige aufgedeckt wird. / *Commit ten deceptions of your own without a single one coming to light.* | `eigene_taeuschungen` ab 10 UND `taeuschungen_aufgedeckt` hoechstens 0 | 4 % | Ab Stunde 60 | ja | er die Grauzone als anspruchsvollen Spielstil behandelt und nicht als Abkuerzung |
| `zwei_zucker` | **Zwei Zucker** / Two Sugars | Bruno Kessel fuenf Mal im Cafe treffen. / *Meet Bruno Kessel five times at the cafe.* | `person_getroffen` (person=bruno_kessel) x5 | 26 % | Stunde 3 bis 10 | ja | der Spieler nach dem fuenften Kaffee tatsaechlich besser diagnostiziert - und das steht in der Trefferquote |
| `einmal_an_den_nachbarn` | **Einmal an den Nachbarn** / Once to the Neighbour | Ein Fahrzeug verkaufen, eine Empfehlung bekommen und an den Empfohlenen ebenfalls verkaufen. / *Sell a car, get a referral, and sell to the person referred as well.* | `fahrzeug_verkauft` DANN `kunde_empfohlen` DANN `fahrzeug_verkauft` | 34 % | Stunde 3 bis 10 | ja | er die Personenkette sichtbar macht, die sonst nur in der Statistik steht |
| `einmal_reingefallen` | **Einmal reingefallen** / Taken In Once | Geld fuer ein Fahrzeug verlieren, das es nicht gibt. / *Lose money on a car that does not exist.* | `vorkasse_verloren` | 29 % | Stunde 1 bis 3 | ja | er aus einem Verlust eine Lektion macht, die beim naechsten Inserat anwendbar ist |
| `wiedersehen` | **Wiedersehen** / Seeing It Again | Ein Fahrzeug zurueckkaufen, das man selbst schon einmal verkauft hat. / *Buy back a car you sold yourself once before.* | `fahrzeug_verkauft` DANN `inserat_gesichtet` DANN `fahrzeug_gekauft` | 19 % | Stunde 10 bis 30 | ja | der Spieler sein eigenes Werk nach Monaten wiedersieht und daran sofort erkennt, ob die Notloesung von damals gehalten hat |

#### Spaetspiel (Late game) – 6 Erfolge, Median 8 %, Spanne 3 bis 12 %

| ID | Name de / en | Beschreibung de / en | Bedingung | Quote | Zeitpunkt | verb. | Bindet, weil … |
|---|---|---|---|---|---|---|---|
| `zweiter_hof` | **Zweiter Hof** / Second Yard | Einen Zweigbetrieb eroeffnen. / *Open a branch.* | `zweigbetrieb_eroeffnet` | 9 % | Stunde 30 bis 60 | nein | Album, Rang und Chronik fuer beide Hoefe gelten: nichts wird zurueckgesetzt |
| `eigene_regel` | **Eigene Regel** / My Own Rule | Sich ein eigenes Ziel setzen und zwoelf Wochenziele erfuellen. / *Set yourself a rule of your own and complete twelve weekly goals.* | `eigene_ziele_gesetzt` ab 1 UND `wochenziele_erreicht` ab 12 | 8 % | Stunde 30 bis 60 | nein | der Spieler sich sein eigenes Spiel baut und das Spiel ihm dabei die Buchhaltung macht |
| `obere_haelfte` | **Obere Haelfte** / Upper Half | In einer Wochenlage mit festem Startwert zur besseren Haelfte gehoeren. / *Finish in the better half in a fixed-seed weekly scenario.* | `bestes_wochenlage_perzentil` ab 50 | 11 % | Stunde 30 bis 60 | nein | er Koennen vergleichbar macht, ohne jemanden in eine Rangordnung zu zwingen |
| `zweites_geschaeftsjahr` | **Zweites Geschaeftsjahr** / Second Fiscal Year | Zwei Spieljahre abschliessen. / *Complete two in-game years.* | `spieljahr_abgeschlossen` x2 | 12 % | Stunde 30 bis 60 | nein | der zweite Durchgang durch dieselbe Saison beweist, dass der Spieler gelernt hat: im Oktober kauft man billig, im Fruehjahr verkauft man teuer |
| `alles_abgehakt` | **Alles abgehakt** / Everything Ticked Off | Elf der zwoelf Erfolgsgruppen vollstaendig abschliessen. / *Complete eleven of the twelve achievement groups in full.* | `erfolgsgruppen_abgeschlossen` ab 11 | 3 % | Ab Stunde 60 | nein | er das Ende der Liste markiert, ohne Vollstaendigkeit zur Pflicht zu machen |
| `institution` | **Institution** / Institution | Die hoechste Rangstufe erreichen. / *Reach the highest rank.* | `haendlerrang_erreicht` (rang=institution) | 3 % | Ab Stunde 60 | nein | der Weg dorthin sieben Rangstufen mit je drei verschiedenen Nachweisen ist |

---

## 5. (c) Sammlungen: das Album

### 5.1 Warum ein Album und keine Glückskiste

Der belegte Mechanismus ist Kontrollbedürfnis, nicht Spannung: Sammeln zieht, weil es **Ordnung** schafft, und der Effekt verstärkt sich, wenn die Struktur **sichtbar** ist und die Sammlung der Vollständigkeit **nahe** ist (sechs Studien, darunter Videospiele; R8 §E.3). Daraus folgt direkt das Gegenteil einer Zufallsziehung: **alle 76 Einlagestellen sind von der ersten Minute an sichtbar und benannt.** Der Spieler sieht die Lücke und schließt sie gezielt.

Die Warnung dazu kommt aus denselben Daten: Sammlungserfolge haben im Genre die **niedrigste** mittlere Quote von allen Typen (9,9 %; R7 §6), und eine Sammelleiter kann genauso steil abbrechen wie eine Zählleiter – gemessen 83,9 % → 43,1 % → 14,4 % → 7,0 % → 1,7 % in einem Kartenladen-Spiel (R9 §1.2). Deshalb: **neun kleine Sets statt einer großen Leiter**, und jedes Feld hat vier Zustandsstufen statt eines Hakens.

### 5.2 Die neun Sammelachsen

Sechs Achsen kommen aus dem Kanon, drei aus dem Fahrzeugkatalog (`markensammlung`, `segmentsammlung`, `kultmodelle`). Zusammen 76 Einlagestellen.

| Achse | Felder | Einlagestellen | Vollständigkeitsbelohnung | Was sie an Kapital bindet |
|---|---|---|---|---|
| **Karosserieformen** (`karosserieformen`) | 10 | Schraegheck, Limousine, Kombi, SUV, Gelaendewagen, Kastenwagen, Pritschenwagen, Hochdachkombi, Cabrio, Coupe | Zehn Schattenrisse als Fries ueber dem Schauraumtor. (dekoration) | Zehn Formen, alle ohne Umweg erreichbar: der Pritschenwagen kommt vom Handwerksbetrieb, der Hochdachkombi vom Lieferdienst. Die Achse kostet nichts ausser Aufmerksamkeit beim Einkauf und ist deshalb die Einsteigerachse. |
| **Baujahrzehnte** (`baujahrzehnte`) | 8 | Sechziger, Siebziger, Achtziger, Neunziger, Zweitausender, Zehnerjahre, Zwanzigerjahre, Dreissigerjahre | Acht Scheinwerfer in einer Reihe an der Buerowand, von Rundscheinwerfer bis Leuchtband. (dekoration) | Die teuerste Achse. Die Sechziger verlangen einen Oldtimer (Berghauer Trutz oder Torrek Falkar), die Dreissigerjahre ein fast neues Elektrofahrzeug - zwei Enden des Katalogs, beide mit langer Standzeit. Wer sie schliesst, hat zweimal bewusst Kapital gebunden. |
| **Antriebsarten** (`antriebsarten`) | 7 | Benzin, Diesel, Mild-Hybrid, Vollhybrid, Plug-in-Hybrid, Elektro, Autogas (LPG) | Eintrag in der Chronik: 'Sieben Antriebe unter einem Dach.' (chronikeintrag) | Die kleinste und freundlichste Achse: sieben Felder, die beim normalen Handeln fast von allein entstehen. Nur Autogas verlangt eine bewusste Suche. Diese Achse ist die, die der Erfolg ein_set_voll am haeufigsten ausloest. |
| **Besonderheiten** (`besonderheiten`) | 9 | Erstbesitz, Lueckenlose Historie, Seltene Werksfarbe, Scheckheft vollstaendig, Originalkilometer belegt, Standfahrzeug wiederbelebt, Aus Behoerdenbestand, Import mit vollstaendigen Papier… | Ein zusaetzlicher Sockel im Schauraum, der keinen Verkaufsstellplatz kostet. (schauraumplatz) | Neun Felder, die alle aus den Fahrzeugpapieren kommen und nicht aus dem Fahrzeug: Erstbesitz, lueckenlose Historie, belegte Originalkilometer. Das ist die Achse, die das Alleinstellungsmerkmal sammelt - sie belohnt Aktenlesen und nicht Geld. |
| **Berufsfahrzeuge** (`berufsfahrzeuge`) | 8 | Handwerkerpritsche, Pflegedienstwagen, Fahrschulwagen, Ausgemustertes Taxi, Kastenwagen mit Kuehlaufbau, Hochdachkombi im Lieferdienst, Flottenlimousine, Abschleppfahrzeug | Acht Firmenschilder als Blechsammlung in der Werkstatt. (dekoration) | Acht Felder aus den Kundentypen: Handwerksbetrieb, Pflegedienst, Fahrschule, Firmenflotte. Die Achse entsteht aus Kundenbeziehungen und oeffnet nebenbei die Flottengeschaefte - Paula Renk zahlt ordentlich, aber spaet. |
| **Fundliste** (`fundliste`) | 12 | Der Wagen des verstorbenen Vaters, Der Hochwasser-Posten, Die Scheune aus dem Nachlass, Werkswagen mit Lackfehler, Der Rallyeumbau von 1987, Erstserie Nuvolt, Das Bergwachtfahrzeug, Der Z… | Je Fundstueck ein Chronikeintrag mit dem Hinweis, der dorthin gefuehrt hat. (chronikeintrag) | Zwoelf benannte Fahrzeuge, jedes ueber Hinweise auffindbar und keines ueber einen Wuerfel. Der Zufall steckt nur darin, wann ein Hinweis fallen kann, nie darin, ob das Fahrzeug existiert. Das ist der Ersatz fuer die Scheunenfund-Lotterie der Vorbilder. |
| **Ein Fahrzeug je Marke** (`markensammlung`) | 8 | Vorlander, Mirell, Berghauer, Kaldra, Nirako, Valtor, Torrek, Nuvolt | Acht Markenembleme auf einem Brett in der Werkstatt. (dekoration) | Acht Felder, und zwei sind unangenehm: Kaldra kauft man nicht freiwillig (duenner Lack, Restwert im Keller), Torrek kann man sich lange nicht leisten. Die Achse lehrt das Markenwissen, das jeder Einkauf braucht. |
| **Ein Fahrzeug je Segment** (`segmentsammlung`) | 10 | Kleinstwagen, Kleinwagen, Kompaktklasse, Mittelklasse, Obere Mittelklasse, Oberklasse, SUV und Gelaendewagen, Transporter und Nutzfahrzeug, Cabrio und Roadster, Sportwagen und Coupe | Ein zweiter zusaetzlicher Sockel im Schauraum. (schauraumplatz) | Zehn Felder, und die Oberklasse ist das Nadeloehr: hoher Einkauf, sehr schneller Wertverlust, Nachfrage minus 11,9 Prozent. Wer diese Achse schliesst, hat einmal die unbequemste Rechnung des Spiels gemacht und ueberlebt. |
| **Kultmodelle** (`kultmodelle`) | 4 | Berghauer Trutz, Nirako Shirano, Valtor Orventa, Torrek Falkar | Vier gerahmte Werbeanzeigen aus den Erscheinungsjahren. (dekoration) | Bewusst nur vier Felder. Erweiterungen bekommen eigene Sets statt mehr Felder in diesem - sonst entwertet jedes Fahrzeugpaket den fertigen Stand. Das ist die Achse mit dem hoechsten Kapitalbedarf je Feld. |

Die Bedingung jeder Einlagestelle ist immer dieselbe Form: `albumfeld_gefuellt (achse=…, feld=…)`. Der Set-Abschluss ist `albumset_abgeschlossen (achse=…)`. Beides sind Kanon-Ereignisse; es war nichts Neues nötig.

### 5.3 Vier Zustandsstufen je Einlagestelle

Ein Feld ist nicht belegt oder leer, sondern hat eine von vier Stufen. Das ist der Ersatz für die große Leiter: 76 Felder mal vier kleine Schritte statt 76 Alles-oder-nichts-Haken. Herabstufen gibt es nicht – die beste je erreichte Stufe bleibt stehen (Kanon-Leitplanke: Rückschläge verlangsamen, sie löschen nicht).

| Stufe | Name | Was dafür nötig ist | Kostet |
|---|---|---|---|
| 1 | **Notiert** / Noted | Das Modell ist im Markt gesehen und im Nachschlagewerk vermerkt. Kostet nichts. | nichts |
| 2 | **Gehandelt** / Traded | Gekauft und wieder verkauft. Der Normalfall; das Feld ist belegt. | nichts zusätzlich – das ist der Normalfall |
| 3 | **Tadellos** / Spotless | In Zustandsstufe neuwertig oder gut verkauft, ohne Reklamation. Verlangt Werkstattarbeit statt Glueck. | Werkstattarbeit und saubere Übergabe |
| 4 | **Ausgestellt** / Displayed | Als Schaustueck im Schauraum, aus dem Verkauf heraus. Bindet Kapital, bringt kein Geld. | einen Schauraumsockel und laufende Standplatzkosten |

Das Ereignis dafür ist `albumfeld_aufgewertet` – eine der sechs Kanon-Ergänzungen dieses Kapitels (Abschnitt 14). Gezählt wird die höchste Stufe in `albumfelder_in_bestzustand`; darauf sitzt der Erfolg `album_tadellos` (zwölf Felder in der höchsten Stufe, 19 %).

### 5.4 Was ist ein Sammlerfahrzeug im Spiel wert? Die Rechnung

Das ist die Frage, die über die ganze Sammlung entscheidet, und sie muss mit Zahlen beantwortet werden, nicht mit Stimmung. Rechengrundlage sind die Werte des Grafik-Grundgerüsts (`godot/skripte/kalkulation.gd`) und des Kanons – **alles Platzhalter, Herkunft in Klammern**:

| Größe | Wert | Herkunft |
|---|---|---|
| Fixkosten des Betriebs | 12.600 € je Spielmonat | Grundgerüst |
| Deckungsbeitrag je verkauftem Fahrzeug | 671 € | Grundgerüst |
| nötige Verkäufe, nur für die Fixkosten | 18,8 je Spielmonat | Grundgerüst |
| Standkosten eines Verkaufsfahrzeugs | 25 € je Markttag | R1 §3.3 |
| Marktzeit-Faktor | 7 (ein Spieltag = 7 Markttage) | Kanon |
| Spielmonat | 28 Spieltage = 196 Markttage | Kanon |
| mittlere Standzeit bis zum Verkauf | 56 Markttage | R1 §3.2 |

**Fall A – naiv gebaut: das Schaustück steht auf einem Verkaufsstellplatz.**

- Standkosten: 196 Markttage × 25 € = **4.900 €** je Spielmonat
- entgangener Deckungsbeitrag: 196 / 56 = 3,5 Umschläge × 671 € = **2.349 €** je Spielmonat
- **Summe rund 7.250 € je Spielmonat** – also 58 % der gesamten Fixkosten für eine Dekoration.

Das ist **zu teuer**. Bei sieben Stellplätzen zu Beginn wäre jedes Schaustück ein Siebtel des Betriebs, und die Sammlung würde zur Falle. Genau diesen Fehler beschreibt R9 M13 als Risiko („gebundenes Kapital kann Einsteiger ruinieren“).

**Fall B – so wird es gebaut: eigene Schauraumsockel, eigener Kostensatz.**

1. Der Schauraum hat **eigene Sockel**, die keine Verkaufsstellplätze sind. Platzhalter: drei Sockel, je 3.500 € Bau, einmalig (Kostenhoheit liegt bei K10 `daten/betrieb.json`).
2. Ein ausgestelltes Fahrzeug zahlt einen **reduzierten Satz**: Platzhalter **9 € je Markttag** statt 25 €. Begründung: die 25 € bestehen aus Wertverlust, Zinsen, Fläche und Standschäden (R1 §3.3); bei einem Klassiker fällt der Wertverlust weg – Zinsen, Fläche und Pflege bleiben.
3. Damit kostet ein Schaustück **196 × 9 € = 1.764 €** je Spielmonat, also rund 14 % der Fixkosten oder zweieinhalb verkaufte Fahrzeuge.

**Das ist die Entscheidung, die das Spiel stellen will:** Zweieinhalb Verkäufe im Monat gegen ein Albumfeld in der höchsten Stufe, eine Dekoration und einen Chronikeintrag. Spürbar, aber nicht ruinös – und umkehrbar: das Ereignis `sammlerfahrzeug_freigegeben` (Kanon-Ergänzung) bringt das Stück zurück in den Verkauf, das Albumfeld behält seine erreichte Stufe. Der Erfolg `kapital_schlaegt_sammlung` (12 %) belohnt ausdrücklich diese Umkehr, weil sie kaufmännisch richtig sein kann.

**Drei Zahlen, die zusammen gelesen werden müssen** (alle schon im Kanon): `museumsstuecke` (wie viele stehen), `museum_verzicht` (auf welchen Erlös verzichtet wurde) und `sammlerfahrzeuge_freigegeben` (wie viele wieder verkauft wurden). Erst zusammen zeigen sie, ob die Sammlung eine Abwägung oder eine Falle ist. Das ist eine Messgröße für den Spieltest, keine Behauptung.

### 5.5 Die Fundliste: Hinweise statt Würfel

Die Achse `fundliste` ist die einzige, deren Felder nicht aus Kategorien bestehen, sondern aus zwölf benannten Einzelfahrzeugen – vom Wagen des verstorbenen Vaters bis zu Walter Dorneggs eigenem Wagen. **Der Zufall steckt nur darin, wann ein Hinweis fallen kann, nie darin, ob das Fahrzeug existiert.** Die Reihenfolge ist in der Bedingung festgeschrieben: `fundliste_hinweis_erhalten` DANN `fundstueck_gefunden`. Ohne diese Folge-Bedingung wäre es doch eine Lotterie.

Hinweisgeber sind Figuren, nicht Tabellen: Norbert Sahm (Klassikerkreis Oberdorne) gibt Hinweise gegen Zuverlässigkeit, nicht gegen Geld; Matthias Küll gibt sie gegen Honorar und arbeitet auch für Nordkranz; Greta Dornegg kennt die Altkunden. Das ist der Ersatz für die Scheunenfund-Lotterie der Vorbilder (R9 M16, Rang 17 der Top 25).

---

## 6. (d) Meisterschaft ohne Erfahrungspunkte

### 6.1 Der Grundsatz

Es gibt **keine Erfahrungspunkte, keine freien Punkte und keine Fertigkeitsbäume.** Können wächst aus der Arbeitshistorie: aus Ereignissen, die ohnehin anfallen. Das ist die Antwort auf den stärksten Befund der Psychologie-Recherche – Kompetenzerleben braucht **echtes** Besserwerden mit unmittelbarer, detaillierter Rückmeldung (R8 §C, §E.1), und eine Zahl, die nur steigt, ist kein Besserwerden.

**Die Lücke, die das füllt, ist belegt:** Keines der 53 gemessenen Spiele bewirbt eine Meisterschaftsleiste für Preiseinschätzung (R9 §3.2). Im Hauptvorbild deutet genau **ein** Erfolg von 57 auf eine Fertigkeit (`expertise`, 47,7 %); es gibt keinen Erfolg für Bewertungsgenauigkeit, Verhandlungsqualität oder Fehlervermeidung – das System misst Menge, nicht Können (R8 §J.4 Punkt 6).

### 6.2 Was eine Stufe bewirken darf – und was nicht

Dies ist die Stelle, an der ein Fortschrittssystem zum Pay-to-win kippt. Deshalb gibt es genau vier erlaubte Wirkungsarten, und das Prüfskript kennt sie als feste Liste:

| Wirkungsart | Bedeutung | Beispiel |
|---|---|---|
| **anzeige** | Das Spiel schreibt auf, was der Spieler schon sehen oder hören konnte. | „Die Sichtprüfung notiert den Verdacht im Klartext statt nur ‚Auffälligkeit‘.“ |
| **zugang** | Eine Figur oder ein Ort arbeitet mit – gegen Honorar, nie geschenkt. | „Ilka Marosch: Gutachten mit Vorbefund, Termin innerhalb eines Spieltags.“ |
| **abkuerzung** | Weniger Klicks für dasselbe Ergebnis. | „Wiederkehrende Arbeiten als Vorlage anlegen.“ |
| **wortwahl** | Eine Figur sagt deutlicher, was sie ohnehin denkt. Die Zahlen darunter ändern sich nicht. | „Gegenüber nennen ihren Einwand von sich aus statt ihn anzudeuten.“ |

**Verboten ist alles, was Geld, Preise, Marktwerte, Kundenverhalten oder Fertigkeiten anderer verändert.** Das Prüfskript sucht in jedem Wirkungstext nach Wendungen wie „mehr Geld“, „höhere Preise“, „günstiger“ oder „Rabatt“ und meldet sie als Fehler. Ein Text darf den Marktwert **anzeigen** – er darf ihn nicht **verändern**; dafür gibt es einen eigenen Test.

### 6.3 Die sieben Bereiche mit je vier Stufen

Jede Stufe hängt an **einer** Kanon-Statistik mit **einer** Schwelle. „Wächst aus“ ist die Herkunftsangabe des Kanons; sie sagt, aus welchen Ereignissen der Bereich entsteht.

| Bereich | St. | Name | Statistik | Schwelle | Wirkung im Spiel | Art | ablesbar | Spürbarer Unterschied |
|---|---|---|---|---|---|---|---|---|
| **Einkauf** | 1 | Zettelwirtschaft / Pencil and paper | `wertschaetzungen` | ab 10 | Die eigene Schaetzung wird in der Fahrzeugkarte neben dem Marktwert mitgefuehrt, statt nur im Kopf zu stehen. | anzeige | stufenname | Der Spieler sieht erstmals seinen eigenen Fehler schwarz auf weiss. |
|  | 2 | Augenmass / A fair eye | `mittlere_schaetzabweichung` | höchstens 12 | Die Fahrzeugkarte zeigt die letzten zwanzig Schaetzungen als Kurve, nicht als Zahl. | anzeige | kurve | Aus Einzelfehlern wird ein Verlauf; der Spieler erkennt, ob er sich verbessert. |
|  | 3 | Rechner / Calculator | `mittlere_schaetzabweichung` | höchstens 8 | Matthias Kuell nimmt Auftraege an: Vorbesichtigung von Auktionslosen in Lindhafen, gegen Honorar. | zugang | stufenname | Die Auktion wird planbar, weil jemand vorher hinsieht - bezahlt, nicht geschenkt. |
|  | 4 | Taxator / Appraiser | `mittlere_schaetzabweichung` | höchstens 5 | Der Marktbericht nennt je Segment den eigenen Trefferwert der letzten zwanzig Schaetzungen in diesem Segment. | anzeige | kurve | Der Spieler weiss, in welchem Segment er gut ist - und spezialisiert sich aus eigener Einsicht. |
| **Diagnose** | 1 | Sichtpruefer / Walk-around | `maengel_entdeckt` | ab 10 | Entdeckte Maengel stehen in der Fahrzeugkarte nach Baugruppe geordnet statt als fortlaufende Liste. | anzeige | stufenname | Neun Baugruppen werden als Struktur sichtbar statt als Textwand. |
|  | 2 | Zuhoerer / Good ear | `diagnosetreffer_quote` | ab 55 | Die Sichtpruefung notiert den Verdacht im Klartext ('Getriebe klingt rau') statt nur 'Auffaelligkeit'. | anzeige | kurve | Was der Spieler gehoert hat, steht hinterher auch da - er muss nicht mitschreiben. |
|  | 3 | Pruefer / Inspector | `diagnosetreffer_quote` | ab 70 | Ilka Marosch arbeitet zusammen: Gutachten mit Vorbefund, Termin innerhalb eines Spieltags. | zugang | stufenname | Das Gutachten wird zum Werkzeug statt zum Notnagel. |
|  | 4 | Der Blick / The eye | `diagnosetreffer_quote` | ab 85 | Die Pruefstufenauswahl zeigt vorab, welche Baugruppe diese Stufe abdeckt und welche nicht. | anzeige | kurve | Pruefen wird zur Kostenentscheidung statt zur Gewohnheit. |
| **Verhandlung** | 1 | Gespraechsanfaenger / First talks | `verhandlungen` | ab 10 | Die Stimmung des Gegenueber steht als Wort in der Gespraechsleiste, nicht nur im Gesicht. | anzeige | stufenname | Stimmung wird lesbar und damit steuerbar. |
|  | 2 | Argumentierer / Arguer | `argumente_wirksam` | ab 15 | Nach dem Gespraech steht, welches Argument gewirkt hat und welches nicht. | anzeige | kurve | Der Spieler baut sich eine eigene Reihenfolge der Argumente. |
|  | 3 | Zugestaendnismeister / Concession man | `verhandlungen_ohne_nachlass` | ab 10 | Zugestaendnisse lassen sich als Paket speichern und mit einem Griff anbieten. | abkuerzung | stufenname | Das zehnte Gespraech dauert halb so lang wie das erste, bei gleichem Ergebnis. |
|  | 4 | Abschliesser / Closer | `serie_verhandlungen_ohne_nachlass` | ab 8 | Gegenueber nennen ihren Einwand von sich aus, statt ihn nur anzudeuten. Die Zahlen darunter aendern sich nicht. | wortwahl | stufenname | Der Spieler wird jemand, mit dem man Klartext redet - das ist Ruf, nicht Rabatt. |
| **Verkauf** | 1 | Hofverkaeufer / Forecourt | `besucher` | ab 20 | Kundentyp und Budgetrahmen stehen in der Kundenkarte, sobald der Kunde gesprochen hat. | anzeige | stufenname | Aus Laufkundschaft werden sechzehn unterscheidbare Kundentypen. |
|  | 2 | Berater / Adviser | `abschlussquote` | ab 25 | Die Bestandsliste zeigt je Fahrzeug, welche Kundentypen bisher danach gefragt haben. | anzeige | kurve | Der Spieler erkennt, fuer welchen Hof er eingekauft hat. |
|  | 3 | Stammkundenpfleger / Regulars | `mittlere_bewertung` | ab 4 | Hanne Pries empfiehlt weiter: Pflegedienste und Vereine fragen direkt an, ohne Inserat. | zugang | stufenname | Ein Teil der Nachfrage kommt von allein - verdient, nicht geschenkt. |
|  | 4 | Haendler mit Kartei / Dealer with a file | `stammkunden` | ab 10 | Die Kundenkartei merkt Vorlieben und Jahrestage und erinnert daran. | anzeige | stufenname | Der Spieler fuehrt Beziehungen statt Verkaufsvorgaenge. |
| **Werkstatt** | 1 | Schrauber / Spanner | `werkstattauftraege` | ab 10 | Der Auftragszettel schaetzt Dauer und Kosten vorab, statt sie erst am Ende zu nennen. | anzeige | stufenname | Die Werkstatt wird planbar. |
|  | 2 | Routinier / Routine | `maengel_behoben` | ab 25 | Wiederkehrende Arbeiten lassen sich als Vorlage anlegen (Bremsen hinten, Zahnriemen, Lackausbesserung). | abkuerzung | stufenname | Der fuenfundzwanzigste Bremsensatz kostet drei Klicks statt zwoelf. |
|  | 3 | Planer / Planner | `mittlere_durchlaufzeit` | höchstens 4 | Die Werkstattplanung zeigt die Belegung der Hebebuehnen fuer die naechsten drei Spieltage. | anzeige | kurve | Der Engpass wird sichtbar, bevor er eintritt. |
|  | 4 | Meister / Master | `serie_aufbereitung_schnell` | ab 8 | Bruno Kessel nimmt Fremdauftraege an: zusaetzliche Kapazitaet zum normalen Stundensatz. | zugang | stufenname | Die Kapazitaetsgrenze wird verhandelbar - gegen Geld, nicht gegen nichts. |
| **Finanzen** | 1 | Kassenbuch / Cash book | `monate_mit_gewinn` | ab 1 | Der Tagesabschluss vergleicht jede Zahl mit Vortag und Wochenmittel. | anzeige | stufenname | Eine Zahl ohne Vergleich ist keine Rueckmeldung; ab hier gibt es den Vergleich. |
|  | 2 | Vorausschauend / Looking ahead | `serie_monate_mit_gewinn` | ab 3 | Die Liquiditaetsvorschau reicht vierzehn Spieltage statt sieben. | anzeige | kurve | Die Warnung kommt frueher, die Entscheidung bleibt beim Spieler. |
|  | 3 | Kaufmann / Trader | `umsatzrendite` | ab 1 | Sibel Arlan bietet einen Rahmenkredit an: Zusage ohne Einzelantrag, zum selben Zinssatz. | zugang | stufenname | Kapital wird schneller verfuegbar, aber nicht billiger. |
|  | 4 | Bilanzleser / Balance reader | `bester_quartalsgewinn` | ab 2 | Der Monatsabschluss weist Standkosten je Fahrzeug und je Stellplatz getrennt aus. | anzeige | kurve | Der groesste Kostenblock des Betriebs wird zuordenbar. |
| **Historienlesen** | 1 | Blaetterer / Page turner | `historienluecken_gefunden` | ab 3 | Die Fahrzeughistorie markiert Luecken farbig, sobald zwei Belege nicht zusammenpassen. | anzeige | stufenname | Aus Papierkram wird ein Suchbild. |
|  | 2 | Sammler von Belegen / Document hunter | `historien_geschlossen` | ab 5 | Belege lassen sich aus Teilelager und Werkstattakte direkt an die Historie anhaengen. | abkuerzung | stufenname | Eine Luecke zu schliessen dauert eine Minute statt fuenf. |
|  | 3 | Spurenleser / Tracker | `tachomanipulationen_erkannt` | ab 5 | Die Pruefstelle Grauthal gibt alte HU-Kilometerstaende heraus. | zugang | stufenname | Der harte Nachweis wird moeglich, ohne Gutachten zu bestellen. |
|  | 4 | Aktenleser / Paper trail | `historienfaelle_geloest` | ab 8 | Das Zertifikat Historienpruefer wird anerkannt: Sachverstaendige und Kunden fragen den Spieler um Rat. | zugang | stufenname | Aus dem Haendler wird eine Adresse - neue Auftragsarten entstehen. |

Woraus die sieben Bereiche wachsen (Herkunft aus dem Kanon): **Einkauf** – bewertete und gekaufte fahrzeuge, schaetzabweichung, erzielter einkaufsabschlag · **Diagnose** – erkannte maengel, spaeter bestaetigte vorhersagen, pruefstufenwahl · **Verhandlung** – gefuehrte gespraeche, abschluesse ohne preisnachlass, wirksame argumente · **Verkauf** – abschlussquote, standzeiten, kundenzufriedenheit, stammkunden · **Werkstatt** – abgeschlossene auftraege, durchlaufzeit, nacharbeitsquote · **Finanzen** – liquiditaetsfuehrung, kapitalbindung, monatsabschluesse ohne fehler · **Historienlesen** – gefundene luecken, nachgewiesene manipulationen, geloeste historienfaelle.

### 6.4 Ablesen oder nur fühlen? Die Antwort ist: beides, getrennt

Der Kanon sagt dazu einen Satz, der ernst gemeint ist: *„Meisterschaft: Können, das aus der eigenen Arbeitshistorie wächst, nicht aus Stufenpunkten. Angezeigt wird die Kurve, nicht die Zahl.“* Dieses Kapitel löst das so auf:

| Was | Sichtbar? | Begründung |
|---|---|---|
| Die **Stufe** (1 bis 4) als **Name** | ja, als Wort: „Rechner“, „Der Blick“ | Ein Name ist eine Rückmeldung über Kompetenz; eine Zahl ist eine Währung. Belohnungen, die Kompetenz zurückmelden, sind unbedenklich – kontrollierende sind es nicht (R8 §F.1). |
| Die **Kurve** der zugrunde liegenden Kennzahl | ja, über die letzten 20 Vorgänge | Bewusstes Üben braucht unmittelbare und detaillierte Rückmeldung (R8 §E.1). 13 von 28 Stufen sind ausdrücklich als `ablesbar: kurve` gekennzeichnet. |
| Die **Schwelle zur nächsten Stufe** | ja, aber erst, wenn die vorige Stufe erreicht ist | Zielnähe beschleunigt messbar (≈ 20 %, R8 §D.3); eine Schwelle, die noch zwei Stufen entfernt ist, ist kein Ziel, sondern eine Wand. |
| Ein **Gesamtwert über alle Bereiche** | **nein** | Das wäre ein Stufenpunktestand mit anderem Namen. Die einzige Zahl, die über alle Bereiche zählt, ist `fertigkeitsstufen_spieler`, und sie trägt genau einen Erfolg (`sieben_hebel`, 5 %). |
| Ein **Vergleich mit anderen Spielern** | **nein**, außer in der freiwilligen Wochenlage | Sozialvergleich wirkt auch dann demotivierend, wenn das eigene Ziel erreichbar bleibt (R8 §I). |

**Und was man nur fühlt:** den Unterschied in der Arbeit. Wer die dritte Diagnosestufe hat, liest die Sichtprüfung anders, weil sie ihm den Verdacht im Klartext hinschreibt. Wer die vierte Verhandlungsstufe hat, hört Einwände statt Andeutungen. Niemand muss dafür eine Zahl ansehen – aber wer will, findet die Kurve in der Statistikseite (Abschnitt 11).

### 6.5 Die Deckelung gegen Nutzungs-Grind

„Fertigkeit wächst durch Nutzung“ hat ein bekanntes Risiko: absichtliches Wiederholen ohne Sinn (R9 M06). Gegenmittel, als Platzhalter aus R9 §6.3 übernommen: **höchstens fünf Vorgänge je Spieltag zählen in eine Fertigkeit**, und **es gibt keinen Verfall**. Wer an einem Tag zwanzig Fahrzeuge schätzt, bekommt fünf gezählt; wer zwei Wochen nicht schätzt, verliert nichts. Die Deckelung gehört in den Regelkern und ist dort mit einem Replay-Test prüfbar – sie steht **nicht** in `daten/erfolge.json`, weil sie eine Balancezahl ist.

---

## 7. (e) Persönliche Bestleistungen und Serien

### 7.1 Selbstvergleich statt Sozialvergleich

Standard ist der Vergleich mit sich selbst: „bester Monatsgewinn 18.400 €“, „längste Kette ohne Reklamation: 14 Verkäufe“. **Alte Rekorde werden nie überschrieben, sondern als Verlauf geführt** – sie sind der Beweis, dass man besser geworden ist. Die Beleglage dazu ist ehrlich gemischt: es gibt **keine** Studie, die persönliche Bestleistungen direkt gegen Ranglisten testet (R8 §I, ausdrücklich als offen benannt). Belegt sind nur die Schattenseiten des Sozialvergleichs. Wir folgen der vorsichtigen Lesart.

### 7.2 Die 14 Bestleistungen des Kanons – und die eine, die keine ist

| Statistik | Name | Was zählt | Rekordtafel | Anmerkung |
|---|---|---|---|---|
| `bester_einkaufsabschlag` | Bester Einkaufsabschlag / Best purchase discount | Groesster Abschlag unter dem Marktwert bei einem einzelnen Einkauf, in Prozent. | ja | Zaehlt nur, wenn der Marktwert zum Kauftag feststeht - also nach wertschaetzung_aufgeloest. Ein Schnaeppchen durch Betrug des Verkaeufers zaehlt genauso wie eines durch gute Rechnung; das Spiel wertet nicht. |
| `beste_treffergenauigkeit` | Beste Treffergenauigkeit / Best appraisal accuracy | Hoechste Treffergenauigkeit (100 minus Abweichung) einer einzelnen Schaetzung. | ja | Der Kanon fuehrt bewusst keine Statistikart 'minimum': kleine Abweichung wird als grosse Genauigkeit gezaehlt, damit jede Bestleistung ein Maximum ist und die Anzeige ueberall gleich gelesen wird. |
| `hoechster_einzelrohertrag` | Hoechster Einzelrohertrag / Highest single gross margin | Bester Rohertrag aus einem einzelnen Verkauf, in Euro. | ja | Der Rohertrag ist die Zahl, die bei jedem Verkauf Freude macht. Daneben steht in der Rekordtafel immer der Deckungsbeitrag desselben Geschaefts - sonst lernt der Spieler die falsche Kennzahl. |
| `hoechster_verkaufspreis` | Teuerstes verkauftes Fahrzeug / Most expensive car sold | Hoechster je erzielter Verkaufspreis, in Euro. | ja | Eine Angeberzahl, und das ist in Ordnung: sie kostet nichts und erzaehlt eine Geschichte. Sie steht in der Rekordtafel ausdruecklich neben dem Rohertrag desselben Geschaefts, weil teuer und ertragreich nicht dasselbe ist. |
| `beste_standzeitersparnis` | Beste Standzeitersparnis / Best time-on-lot saving | Groesste Ersparnis gegenueber der prognostizierten Standzeit bei einem Verkauf, in Markttagen. | ja | Die wichtigste Bestleistung des Spiels, weil sie den Hebel misst, den die Vorbilder verschweigen: jeder gesparte Markttag sind rund 25 Euro. |
| `hoechster_tagesumsatz` | Bester Tagesumsatz / Best day's takings | Hoechster Umsatz eines einzelnen Spieltags, in Euro. | ja | Umsatz ist keine Leistung, deshalb steht in der Rekordtafel der Tagesdeckungsbeitrag daneben. Ohne diese zweite Zahl wuerde die Bestmarke zum Anreiz, Fahrzeuge unter Wert abzugeben. |
| `bester_verhandlungsgewinn` | Bester Verhandlungsgewinn / Best negotiation gain | Groesster Vorteil gegenueber dem Marktwert in einer einzelnen Verhandlung, in Euro. | ja | Zaehlt in beide Richtungen: beim Einkauf unter Marktwert, beim Verkauf darueber. Die Zahl entsteht aus abweichung_marktwert_prozent und ist damit nachrechenbar. |
| `hoechste_restschuld` | Hoechste Restschuld / Highest outstanding debt | Hoechste je erreichte Restschuld aus Krediten, in Euro. | **nein** | KEINE Bestleistung und ausdruecklich nicht auf der Rekordtafel. Der Kanon fuehrt die Zahl als Art 'maximum', weil es keine Art 'minimum' gibt - inhaltlich ist sie eine Warnmarke und gehoert in die Finanzhistorie, nicht in die Rekorde. Ein Erfolg oder eine Bestmarke dafuer waere ein negativer Erfolg, und die sind im ganzen Katalog verboten. |
| `bester_monatsgewinn` | Bester Monatsgewinn / Best monthly profit | Bestes Monatsergebnis nach allen Kosten, in Euro. | ja | Das ehrliche Gegenstueck zum Rohertrag: hier sind Standkosten, Loehne, Miete, Steuer und Gewaehrleistung schon abgezogen. Vorgabe V8 in einer Bestmarke. |
| `bester_quartalsgewinn` | Beste Quartalsrendite / Best quarterly margin | Beste Umsatzrendite in einem Quartal, in Prozent. | ja | Die Branchenzahl: 1,0 bis 1,4 Prozent sind der belegte Normalfall. Wer 2 Prozent haelt, ist gut gefuehrt - deshalb ist das die Schwelle der vierten Finanzstufe. |
| `hoechster_haendlerrang` | Hoechste Rangstufe / Highest rank reached | Hoechste erreichte der sieben Rangstufen. | ja | Der Rang faellt nie zurueck, auch nicht nach einem schlechten Quartal: Rueckschlaege duerfen Fortschritt verlangsamen, nie loeschen. |
| `hoechster_ruf_kaeufer` | Hoechster Ruf bei Kaeufern / Highest buyer reputation | Hoechststand des Rufs bei Kaeufern, in Prozent. | ja | Der Hoechststand bleibt als Verlauf stehen, auch wenn der Ruf wieder faellt. Das ist Absicht: die Rekordtafel ist eine Geschichte und kein Zustandsanzeiger. |
| `hoechste_beziehungsstufe` | Hoechste Beziehungsstufe / Closest relationship | Hoechste mit einer Figur erreichte Beziehungsstufe. | ja | Steht in der Lebenshistorie, nicht in der Geschaeftsrekordtafel - Privatleben und Betrieb werden getrennt angezeigt. Eine abgekuehlte Beziehung senkt die Bestmarke nicht. |
| `bestes_wochenlage_perzentil` | Bestes Wochenlage-Ergebnis / Best weekly scenario result | Bestes Ergebnis in einer Wochenlage mit festem Startwert, als Perzentil. | ja | Die einzige Bestmarke mit Bezug auf andere Spieler, und sie ist freiwillig, ausserhalb der Kampagne und als Perzentil statt als Platz angezeigt. |

**Der Fund, der beim Durchzählen aufgefallen ist:** Der Kanon führt 14 Statistiken der Art `maximum`, aber eine davon ist inhaltlich **keine** Bestleistung. `hoechste_restschuld` ist die höchste je erreichte Kreditschuld. Sie steht als `maximum` in den Daten, weil der Kanon ausdrücklich keine Art `minimum` kennt (dort steht: „Wo klein besser ist, zählt das Spiel den positiv gerichteten Wert“). Für die Restschuld ist das nicht gemacht worden – es gibt keine Statistik „niedrigste je gehaltene Verschuldung“. **Deshalb:** Die Zahl bleibt in der Finanzhistorie und kommt **nicht** auf die Rekordtafel; ein Erfolg oder eine Bestmarke dafür wäre ein negativer Erfolg, und die sind nach L9 verboten. Das Prüfskript verlangt genau eine solche Ausnahme und verlangt, dass sie in der Begründung ausdrücklich steht.

**Zwei Bestmarken stehen nie allein.** `hoechster_tagesumsatz` wird immer neben dem Tagesdeckungsbeitrag angezeigt und `hoechster_verkaufspreis` immer neben dem Rohertrag desselben Geschäfts. Ohne die zweite Zahl wäre die erste ein Anreiz, Fahrzeuge unter Wert abzugeben – genau der Fall, den Vorgabe V8 auseinanderhalten will.

### 7.3 Die 13 Serien: was zählt, was bricht, und warum das fair bleibt

Zwölf Serien kommen aus dem Kanon, eine aus diesem Kapitel (`serie_wochenziele`).

| Serie | Zählt | Bricht bei | Abbruchereignisse |
|---|---|---|---|
| `serie_schaetzungen_unter_fuenf_prozent` | Jede aufgeloeste Wertschaetzung mit weniger als fuenf Prozent Abweichung verlaengert die Kette. | Eine Schaetzung mit fuenf Prozent Abweichung oder mehr. | `wertschaetzung_aufgeloest` |
| `serie_verkaeufe_ohne_reklamation` | Jeder Verkauf ohne spaetere Reklamation verlaengert die Kette. | Eine eingegangene Reklamation zu einem Fahrzeug der Kette. | `reklamation_eingegangen` |
| `serie_tage_ohne_beschwerde` | Jeder abgeschlossene Spieltag ohne oeffentliche Beschwerde verlaengert die Kette. | Eine oeffentliche Beschwerde, egal auf welchem Kanal. | `beschwerde_oeffentlich` |
| `serie_verhandlungen_ohne_nachlass` | Jeder Abschluss zum Inseratspreis verlaengert die Kette, Zugestaendnisse sind erlaubt. | Ein Abschluss mit nachlass_eur groesser als null. | `verhandlung_geschlossen` |
| `serie_aufbereitung_schnell` | Jede Aufbereitung, die in hoechstens drei Spieltagen fertig ist, verlaengert die Kette. | Eine Aufbereitung mit mehr als drei Tagen Dauer. | `aufbereitung_abgeschlossen` |
| `serie_tage_ohne_liquiditaetswarnung` | Jeder Spieltag, an dem die Fruehwarnung nicht ausloest, verlaengert die Kette. | Eine ausgeloeste Liquiditaetswarnung. | `liquiditaetswarnung` |
| `serie_monate_mit_gewinn` | Jeder Monatsabschluss mit positivem Ergebnis verlaengert die Kette. | Ein Monatsabschluss mit Ergebnis null oder darunter. | `monat_abgeschlossen` |
| `serie_betrug_vor_kauf_erkannt` | Jeder Einkauf, bei dem kein Betrug uebersehen wurde, verlaengert die Kette. | Ein Betrug, der erst nach dem Kauf auffaellt (vor_kauf falsch beziehungsweise Entdeckung nach Kauf). | `tachomanipulation_nachgewiesen`, `unfallschaden_verschwiegen_entdeckt`, `wasserschaden_entdeckt`, `papiere_gefaelscht_entdeckt` |
| `serie_tagesziele` | Jeder Spieltag mit erreichtem Tagesziel verlaengert die Kette. | Ein abgeschlossener Spieltag ohne tagesziel_erreicht. Ein abgewaehltes Tagesziel bricht die Kette NICHT. | `tag_abgeschlossen` |
| `serie_abende_ohne_arbeit` | Jeder Abend mit der Wahl ausruhen oder treffen verlaengert die Kette. | Ein Abend mit der Wahl arbeiten. | `abend_entschieden` |
| `serie_tage_ausgeruht` | Jeder Spieltag, der im Zustand ausgeruht beginnt, verlaengert die Kette. | Ein Wechsel in einen Zustand unter ausgeruht. | `erholung_veraendert` |
| `serie_tage_im_plus` | Jeder Spieltag mit positivem Tagesergebnis verlaengert die Kette. | Ein Tagesergebnis unter null. | `tag_abgeschlossen` |
| `serie_wochenziele` | Jede Spielwoche mit erreichtem Wochenziel verlaengert die Kette. | Eine abgeschlossene Woche ohne wochenziel_erreicht. Abwahl bricht die Kette NICHT. | `woche_abgeschlossen` |

**Die Fairness-Regel gilt für alle 13 gleich und steht in jeder Zeile der Datendatei:** Ein Abbruch löscht nur die laufende Länge, **nie** die Bestlänge, **nie** einen Erfolg und **nie** einen Albumstand. Die Kette beginnt sofort neu; es gibt keine Wartezeit und keine Strafe. Begründung ist die unangenehmste Zahl der ganzen Recherche: Rückschläge wirken 2- bis 3-mal stärker negativ als Fortschritt positiv (R8 §D.2). Eine Serie, deren Abbruch etwas wegnimmt, ist deshalb kein Anreiz, sondern eine Drohung – und Drohungen gehören zu den Mustern, die wir ausdrücklich nicht bauen (Abschnitt 13).

**Zwei Serien tragen Erfolge, die man sich merken soll:** `serie_verkaeufe_ohne_reklamation` ab 25 (Erfolg `fuenfundzwanzig_ohne_rueckfrage`, 13 %) und `serie_betrug_vor_kauf_erkannt` ab 25 (Erfolg `nichts_uebersehen`, 4 % – der seltenste ehrliche Erfolg des Katalogs). Beide verlangen keine Mehrarbeit, sondern 25 Mal dieselbe Sorgfalt.

**Zwei Serien sind ausdrücklich Selbstbegrenzung:** `serie_abende_ohne_arbeit` und `serie_tage_ausgeruht`. Sie zählen, dass der Spieler **nicht** gearbeitet hat. Das ist kein Scherz: Der Erholungszustand wirkt auf genau zwei Stellen – Verhandlungsspielraum und Fehlerrisiko – und ist damit die einzige Brücke, auf der das Privatleben ins Geschäft greift.

---

## 8. (f) Tages- und Wochenziele ohne Pflichtgefühl

### 8.1 Die zehn Regeln

Abgestimmt mit R10 §I.3 („eine offene Schleife zieht, eine offene **Pflicht** drückt“) und §Q Regel 28 („keine ablaufenden Tagesaufgaben, keine Anmeldereihen, kein Offline-Fortschritt“).

1. Spieltage und Spielwochen, niemals Echtzeit. Es gibt im ganzen Kapitel keine Bedingung auf Echtzeit, Anmeldetage oder Sitzungslaenge.
2. Kein Verfall mit Strafe. Ein nicht erreichtes Ziel wird nicht gezaehlt - es passiert sonst nichts.
3. Jedes Ziel ist abwaehlbar (Ereignis ziel_abgewaehlt). Abwahl ist folgenlos und bricht keine Serie.
4. Hoechstens ein Tagesziel und ein Wochenziel gleichzeitig; dazu die drei Ziele des Zielstapels. Nie vier, nie null.
5. Ziele kommen aus diesem endlichen, handgeschriebenen Katalog. Die Auswahl darf auswaehlen, nie erzeugen - sonst entsteht ein sich selbst nachfuellendes Hamsterrad.
6. Das Tagesziel wird aus dem laufenden Bestand abgeleitet. Steht kein Langsteher auf dem Hof, kommt das Langsteher-Ziel nicht.
7. Keine Belohnung in Geld. Ein erreichtes Ziel verlaengert eine Serie, schreibt einen Chronikeintrag und sonst nichts.
8. Nach einem Rueckschlag wird bevorzugt ein nahes Ziel eingeblendet, weil Rueckschlaege belegt zwei- bis dreimal so stark wirken wie Fortschritt.
9. Beschriftung nach der Flaechenregel: unter 50 Prozent Fortschritt 'drei von acht geschafft', ab 50 Prozent 'noch zwei bis ...'.
10. Der erste Fortschrittsbalken des Spiels startet nicht bei null: die Handlungen des gefuehrten Einstiegs sind schon eingetragen. Kein geschenkter Vorsprung, nur ein nicht verschwiegener.

**Lesart des Zeitfensters, festgeschrieben:** Eine Bedingung innerhalb eines Zeitfensters liest nur, was im Fenster passiert ist. Eine Statistik-Bedingung im Fenster liest den Zuwachs im Fenster, nicht den Gesamtstand. Das Fenster zaehlt Spieltage (tage) oder Markttage (markttage), nie Echtzeit.

### 8.2 Die zwölf Tagesziele

| ID | Ziel | Bedingung | aus dem Bestand abgeleitet |
|---|---|---|---|
| `tz_ein_verkauf` | Heute ein Fahrzeug verkaufen / *Sell one car today* | in 1 Spieltage: `fahrzeug_verkauft` | ja |
| `tz_zwei_verkaeufe` | Heute zwei Fahrzeuge verkaufen / *Sell two cars today* | in 1 Spieltage: `fahrzeug_verkauft` x2 | ja |
| `tz_drei_schaetzungen` | Heute drei Fahrzeuge selbst schaetzen / *Appraise three cars yourself today* | in 1 Spieltage: `wertschaetzung_abgegeben` x3 | nein |
| `tz_eine_rechnung` | Heute eine Einkaufsgrenze ausrechnen / *Work out one purchase ceiling today* | in 1 Spieltage: `einkaufsgrenze_berechnet` | nein |
| `tz_langsteher_auszeichnen` | Heute einen Langsteher neu auszeichnen / *Re-price one long-standing car today* | in 1 Spieltage: `inseratspreis_geaendert` | ja |
| `tz_auftrag_ohne_nacharbeit` | Heute einen Auftrag ohne Nacharbeit abschliessen / *Finish one job today with no rework* | in 1 Spieltage: `werkstattauftrag_abgeschlossen` (nacharbeit_noetig=False) | ja |
| `tz_offenlegung` | Heute ein Fahrzeug mit vollstaendiger Offenlegung verkaufen / *Sell one car today with full disclosure* | in 1 Spieltage: `offenlegung_vollstaendig` | ja |
| `tz_ohne_nachlass` | Heute ohne Preisnachlass abschliessen / *Close today with no price cut* | in 1 Spieltage: `verhandlung_ohne_nachlass_gewonnen` | ja |
| `tz_pruefung_vor_kauf` | Heute vor einem Kauf die Technik pruefen / *Inspect the mechanicals before a purchase today* | in 1 Spieltage: `technikpruefung_durchgefuehrt` DANN `fahrzeug_gekauft` | nein |
| `tz_angebot_liegen_lassen` | Heute ein Angebot bewusst liegen lassen / *Deliberately walk away from one offer today* | in 1 Spieltage: `kauf_abgelehnt` | nein |
| `tz_albumfeld` | Heute ein Albumfeld belegen / *Fill one album field today* | in 1 Spieltage: `albumfeld_gefuellt` | ja |
| `tz_abend_fuer_menschen` | Heute den Abend mit einem Menschen verbringen / *Spend this evening with somebody* | in 1 Spieltage: `person_getroffen` | nein |

### 8.3 Die acht Wochenziele

| ID | Ziel | Bedingung | aus dem Bestand abgeleitet |
|---|---|---|---|
| `wz_fuenf_verkaeufe` | Diese Woche fuenf Fahrzeuge verkaufen / *Sell five cars this week* | in 7 Spieltage: `fahrzeug_verkauft` x5 | ja |
| `wz_kein_neuer_langsteher` | Diese Woche kein Fahrzeug ueber neunzig Markttage / *No car past ninety market days this week* | in 7 Spieltage: NIE `standtage_schwelle_erreicht` (schwelle=90) | ja |
| `wz_drei_rechnungen` | Diese Woche drei Einkaufsgrenzen ausrechnen / *Work out three purchase ceilings this week* | in 7 Spieltage: `einkaufsgrenze_berechnet` x3 | nein |
| `wz_ohne_reklamation` | Diese Woche ohne Reklamation / *A week with no complaint* | in 7 Spieltage: NIE `reklamation_eingegangen` | ja |
| `wz_historienfall` | Diese Woche einen Historienfall loesen / *Solve one history case this week* | in 7 Spieltage: `historienfall_geloest` | ja |
| `wz_drei_offenlegungen` | Diese Woche drei Mal vollstaendig offenlegen / *Disclose in full three times this week* | in 7 Spieltage: `offenlegung_vollstaendig` x3 | ja |
| `wz_zwei_abende_frei` | Diese Woche zwei Abende ausruhen / *Rest on two evenings this week* | in 7 Spieltage: `abend_entschieden` (wahl=ausruhen) x2 | nein |
| `wz_hu_bestanden` | Diese Woche ein Fahrzeug durch die HU bringen / *Get one car through its test this week* | in 7 Spieltage: `hu_ergebnis` (bestanden=True) | ja |

### 8.4 Wie das Pflichtgefühl vermieden wird – und wie man es messen kann

Die gemessene Beteiligung an freiwilligen Tages- und Wochenaufgaben ist **überdurchschnittlich**: 47,6 % und 39,1 % in einem Vergleichsspiel mit Median 8,2 % (R9 §1.4, R10 §A). Die Einschränkung muss man mitlesen: der gemessene Erfolg heißt „submitscore“ und belegt **einmalige** Teilnahme, **nicht** Wiederkehr (R9 §4.1 W5). Deshalb ist der Zielwert hier bewusst niedriger:

| Messgröße | Zielwert | Woher der Zielwert kommt |
|---|---|---|
| Anteil der Spieler, die mindestens einmal ein Tages- oder Wochenziel annehmen | ≥ 35 % | gemessen 39,1 bis 47,6 %, nach unten korrigiert, weil der Messwert keine Wiederkehr belegt |
| Abwahlquote einer Zielart (`ziele_abgewaehlt` / gestellte Ziele) | ≤ 20 % | eigene Setzung: steigt sie darüber, ist die Zielart falsch gebaut und nicht der Spieler faul |
| Anteil Spielzeit, in der das nächstfertige Ziel über 60 % Fortschritt hat | > 70 % | R8 §L |

**Das Gegenstück zur Pflicht ist die Abwahl.** Jedes Ziel kann dauerhaft ausgeblendet werden (Ereignis `ziel_abgewaehlt`, Statistik `ziele_abgewaehlt`). Abwahl hat **keine** Folge im Spiel und bricht **keine** Serie – auch nicht `serie_tagesziele`. Das ist derselbe Gedanke wie „Ausblenden statt aufgeben“ beim Erfolgsbuch (R3 §8.5): Wer ein Ziel nicht will, soll es wegklicken können, ohne dafür bezahlt zu haben.

**Was ein erreichtes Ziel gibt:** einen Chronikeintrag und eine Serie, die eine Zahl länger wird. Kein Geld, keine Preisvorteile, keine Kundenzahl. Das Prüfskript lässt als Belohnung nur `chronikeintrag` oder `keine` zu.

---

## 9. (g) Ränge und Zertifikate als Fortschrittsgerüst

### 9.1 Sieben Händlerränge

Die Rangstufen stehen im Kanon; dieses Kapitel legt fest, **wie** man sie erreicht und **was** sie öffnen. Zwei Regeln gelten für alle sieben: Aufstieg verlangt **drei verschiedene Nachweise gleichzeitig** (nie nur eine Zahl), und eine Stufe öffnet **Zugang** – niemals höhere Gewinne oder Preise.

| Stufe | Rang | Nachweise (Platzhalter, drei gleichzeitig) | Öffnet | Erfolg |
|---|---|---|---|---|
| 1 | **Hinterhof** / Backyard | 25 Verkäufe · Reklamationsquote unter 20 % · ein Albumset abgeschlossen | Anzeigenblatt als zweiter Verkaufskanal | – |
| 2 | **Kleinhaendler** / Small dealer | 50 Verkäufe · mittlere Schätzabweichung unter 12 % · Zertifikat „Geprüftes Haus“ | Händlerauktion Lindhafen, Leasingrückgaben | – |
| 3 | **Fachhaendler** / Specialist dealer | 25 Verkäufe mit Reklamationsquote unter 10 % · Trefferquote im Mittel unter 10 % Abweichung über 20 Bewertungen · ein Zertifikat | Flottenkunden, Finanzierungsvermittlung | `rang_fachhaendler` (32 %) |
| 4 | **Vertragspartner** / Contract partner | drei Quartale mit positiver Umsatzrendite · Ruf bei Käufern über 60 · zwei Zertifikate | Vertragswerkstatt-Status, Garantieprodukte | – |
| 5 | **Spezialist** / Specialist house | eine Spezialisierung mit Zertifikat · 100 Verkäufe · Ehrlichkeitsquote über 80 % | Import, Oldtimerkreis, Gutachtenaufträge | – |
| 6 | **Haus mit Namen** / House with a name | Pressebericht · 20 Stammkunden · vier Albumsets | Zweigbetrieb, Presse arbeitet zu, Nachlassaufträge | `rang_haus_mit_namen` (7 %) |
| 7 | **Institution** / Institution | zwei Spieljahre · fünf Zertifikate · Ruf auf allen vier Achsen über 70 | Alles; der Rang ist das Ende der Leiter | `institution` (3 %) |

**Warum nur drei der sieben Ränge einen Erfolg haben:** Ein Erfolg je Rangstufe wären sieben weitere Erfolge, die alle dasselbe messen – und damit genau die Zählleiter, die wir vermeiden. Die drei gewählten Stufen markieren die drei Abschnitte, die sich wirklich unterschiedlich anfühlen: der erste eigene Zugang (3), der Name im Ort (6), das Ende (7). Die Rangleiter selbst bleibt als **eine lange Dachleiter** sichtbar – das Muster, das in einem Vergleichsspiel über zehn Stufen die höchsten Haltequoten des ganzen Feldes erreicht (99 / 95 / 95 / 90 % auf den ersten vier Stufen; R10 §J.2 Punkt 5).

### 9.2 Sechs Zertifikate: Prüfung statt Zähler

| Zertifikat | Öffnet (Kanon) | Prüfung (Platzhalter) |
|---|---|---|
| **Geprueftes Haus** / Certified house (`geprueftes_haus`) | Vertrauenskunden, Pressebericht, Franchise-Alternative | 20 Verkäufe mit vollständiger Offenlegung und keiner Reklamation daraus |
| **Historienpruefer** / History auditor (`historienpruefer`) | Historienfaelle, Zusammenarbeit mit der Sachverstaendigen | fünf Historienlücken gefunden und drei davon mit Belegen geschlossen |
| **Hochvolt-Berechtigung** / High-voltage certification (`hochvolt_schein`) | Arbeiten an Elektrofahrzeugen, Batteriepruefung | eine Fortbildung abgeschlossen und drei Batterieprüfungen bestätigt |
| **Nutzfahrzeugbetrieb** / Commercial vehicle shop (`nutzfahrzeugbetrieb`) | Flottenvertraege, Sonderaufbauten | zehn Transporter oder Pritschen verkauft, davon drei an Gewerbekunden |
| **Klassikerbetrieb** / Classic specialist (`klassikerbetrieb`) | Oldtimerkreis, Gutachten fuer historische Fahrzeuge, Museum | ein Oldtimer mit lückenloser Historie verkauft und das Albumset Baujahrzehnte zur Hälfte gefüllt |
| **Importhandel** / Import trade (`importhandel`) | Auslandseinkauf, COC-Abwicklung | zwei Importe mit vollständigen Papieren abgewickelt, keine Beanstandung |

**Der Unterschied zum Zähler ist der Kern:** Eine Prüfung kann man **wiederholen, ohne dass es etwas kostet außer Zeit**, und sie verlangt ein Ergebnis, nicht eine Menge. Das ist die direkte Antwort auf 89 % Zählserien im Vorbild (R9 M02, Rang 14 der Top 25). Im Katalog hängt genau ein Erfolg daran (`erstes_zertifikat`, 38 %) – die übrigen fünf Zertifikate sind Zugang, nicht Erfolg, weil sonst fünf weitere Erfolge dasselbe messen würden.

### 9.3 Vier Rufachsen, die der Rang nicht ersetzt

Ruf und Rang sind getrennt (R9 M05): Der Rang sagt, was man darf; der Ruf sagt, wie man behandelt wird. Die vier Achsen des Kanons – Käufer, Verkäufer, Branche, Behörde – wirken unabhängig voneinander, und keine davon trägt einen Erfolg mit einer Schwelle. Der Grund steht in R8 §H: Rufverlust ist ein Rückschlag und wirkt damit 2- bis 3-mal so stark wie der Gewinn. Ein Erfolg „Ruf über 80“ würde den Spieler dazu bringen, eine Zahl zu pflegen statt Kunden. Die Bestmarke `hoechster_ruf_kaeufer` wird geführt, aber nie zur Bedingung gemacht.

---

## 10. (h) Statistikseite und Tagebuch: welche Zahlen der Spieler über sich sieht

Hier überholen wir die Vorbilder am billigsten, weil sie dort praktisch nichts anbieten. Gemessen: *Car For Sale Simulator* hat das Steam-Statistik- **und** das Ranglisten-Merkmal aktiv – und nutzt beides im Spiel kaum (R9 §1.1, §4.1 W7). Die Technik vorhanden zu haben sagt nichts; sichtbar muss sie sein.

### 10.1 Eine Seite „Werdegang“, vier Spalten

Über eine Taste erreichbar, nicht über fünf Menüs – weil Wiederaufnahme billig sein muss. Der Zeigarnik-Effekt trägt das **nicht**: eine Metaanalyse über 59 Arbeiten findet keinen Erinnerungsvorteil für Unfertiges, wohl aber eine Tendenz zur **Wiederaufnahme** (R8 §D.5). Das Spiel muss das Unfertige also sichtbar halten und den Rückweg kurz machen.

| Spalte | Inhalt | Woher die Zahlen kommen |
|---|---|---|
| **Können** | Trefferquote der letzten 20 Bewertungen als Kurve · Diagnosetrefferquote · Abschlussquote · Verhandlungsergebnis gegen Marktwert · die sieben Meisterschaftsstufen als Namen | `mittlere_schaetzabweichung`, `diagnosetreffer_quote`, `abschlussquote`, `mittlere_abweichung_marktwert`, `fertigkeitsstufen_spieler` |
| **Ziele** | drei Ziele: das nächstfertige, ein mittleres, ein langfristiges · dazu Tagesziel und Wochenziel | `zielstapel_aktualisiert`, `tagesziele_erreicht`, `wochenziele_erreicht` |
| **Sammlung** | neun Achsen mit „x von y“ je Achse · Nachschlagewerk · Fundliste · Schauraum | `albumfelder_gefuellt`, `albumsets_abgeschlossen`, `enzyklopaedieeintraege`, `fundstuecke`, `museumsstuecke` |
| **Geschichte** | Bestmarken mit Verlauf · Hall of Fame · Chronik · Rang und Zertifikate | die 13 Bestleistungen der Rekordtafel, `hall_of_fame_eintraege`, `chronikeintraege`, `hoechster_haendlerrang`, `zertifikate` |

### 10.2 Das Erfolgsbuch

| Element | Festlegung | Begründung |
|---|---|---|
| Gliederung | nach den zwölf Gruppen, mit Fortschrittsleiste je Gruppe | Die Gruppen sind gleichzeitig die Steam-Sets; eine Leiste je Set statt einer Gesamtzahl (R3 §7 Gegenmittel 10) |
| Fortschritt je Erfolg | „7 von 20“ direkt am Erfolg, im Spiel **und** im Steam-Überblick | Ein unsichtbarer Zähler ist eine versteckte Aufgabe (R7 §8.3 Punkt 4) |
| Beschriftung | unter 50 % „3 von 8 geschafft“, ab 50 % „noch 2 bis …“ | Die kleinere Fläche motiviert mehr; „20 % übrig“ wirkt stärker als „80 % geschafft“ (R8 §D.4) |
| Erster Balken | startet **nicht** bei null: die Handlungen des geführten Einstiegs sind eingetragen | Ein geschenkter Vorsprung verdoppelt fast die Abschlussquote – 34 % gegen 19 % bei gleicher Anforderung (R8 §D.3). Wir nutzen davon nur den **verdienten** Teil: eingetragen wird, was der Spieler wirklich getan hat. Keine erfundenen Gratisstempel |
| Ausblenden | jeder Erfolg dauerhaft ausblendbar, ausgeblendete zählen in der spieleigenen Anzeige nicht mit | Gegenmittel zum Vollständigkeitszwang (R3 §8.5); Ereignis `erfolg_ausgeblendet` steht im Kanon |
| Weltweite Quote | bei jedem erreichten Erfolg die Steam-Quote anzeigen („du gehörst zu den 8 %“) | Kostet fast nichts und ist Kompetenzrückmeldung, nicht Bezahlung (R3 §8.5) |
| Meldungen | Freischaltung: kurze Einblendung ohne Spielunterbrechung. Stufenfortschritt: **nur** bei Stufenwechsel. Einstellung „alle / nur Freischaltungen / keine“ | `IndicateAchievementProgress` ist clientseitig nicht einzeln abschaltbar, nur mit dem ganzen Overlay – genau die Pop-up-Störung, die der Inhaber an den Vorbildern markiert hat (R3 §1.4) |
| Startbildschirm | **keine** Prozentzahl, kein „37 % perfekt“ | Die Perfektions-Anzeige verändert das Spiel ins Gegenteil des Entspannten (R3 §4.5) |

### 10.3 Das Tagebuch: zwei getrennte Bücher

Übernommen ist die Trennung, die *Die Sims 4* richtig macht – gewählte Ziele und erzählte Erinnerungen sind zwei Systeme (R3 §5.1):

| Buch | Inhalt | Steam-Erfolg? |
|---|---|---|
| **Chronik des Hofs** | Geschäftliches: Quartalsabschlüsse, Rangaufstiege, Albumsets, die zehn besten Geschäfte mit Geschichte (welches Auto, welcher Kunde, welches Argument), Jahresrückblick | nur, wo eine Leistung dahintersteht |
| **Lebenshistorie der Spielfigur** | Erzähltes, auch Negatives: der erste Kredit, die erste Reklamation, die erste Kündigung, die Beinahe-Insolvenz, der Umzug, ein abgekühltes Verhältnis | **nein**, nie. Kein Steam-Erfolg für etwas, das die Figur erleidet (L9) |

**Warum genau diese Trennung bindet:** Ein Steam-Erfolg ist öffentlich und dauerhaft. Ihn für „erste Beinahe-Insolvenz“ zu vergeben macht aus einem erzählten Moment eine Aufgabenliste. Umgekehrt braucht die Lebenshistorie keine Erfolge, um zu wirken: sie wirkt, weil sie **vollständig** ist, einschließlich der Fehler. Die Kanon-Ereignisse dafür stehen schon bereit (`chronikeintrag_privat`, `chronikeintrag_geschaeft`, `hall_of_fame_eintrag`, `jahresrueckblick_erstellt`).

### 10.4 Die fünf Zahlen des Abends

Der Abendbericht ist der Ort, an dem aus Geschehen Fortschritt wird, und er hat ein hartes Budget: **höchstens fünf Zahlen** auf der ersten Ebene, jede mit Vergleich zu Vortag und Wochenmittel und **einem Satz Ursache** (R10 §I.1). Vorschlag für die fünf:

(1) **Rohertrag des Tages** – die Zahl, die Freude macht (Vorgabe V8, Ebene 1). (2) **Deckungsbeitrag nach Standkosten** – die ehrliche Wahrheit (Vorgabe V8, Ebene 2). (3) **Liquidität und Vorschau** – die Verlustbedingung echter Händler ist Liquidität, nicht Umsatz (R2 §19). (4) **Markttage im Bestand** und die Zahl der Langsteher – der wichtigste Hebel. (5) **Eine Zahl über den Spieler selbst**: die Trefferquote der letzten Bewertung mit Abweichung – die einzige der fünf, die nicht den Betrieb, sondern das Können beschreibt, und die einzige, die kein Vorbild zeigt.

Dazu **genau eine** Vorschau auf morgen und, nach einem roten Tag, **immer** ein nahes Teilziel – wegen des Faktors 2 bis 3 (R8 §D.2). Lesedauer unter 15 Sekunden, überspringbar, nachlesbar.

---

## 11. (i) Endgame: was nach 30, 60 und 100 Stunden noch zu erreichen ist

Die Frage ist belegt die wichtigste des ganzen Genres. Der Inhaber hat **62,8 Stunden** im Hauptvorbild und 41 von 57 Erfolgen (72 %). Von den 16 fehlenden Erfolgen sind **13 Grind-Serienstufen** (R7 §7.5). Ihm ist nicht der Inhalt ausgegangen, sondern **die Art von Inhalt**: Er hat alles erledigt, was eine Entscheidung war, und übrig blieb nur Wiederholung.

Deshalb ist die Antwort hier nicht „mehr vom Gleichen mit größeren Zahlen“, sondern vier andere Arten von Inhalt – und **nichts** davon verlangt einen Neustart.

### 11.1 Nach 30 Stunden: der Betrieb läuft, die Kampagne ist durch

| Was | Erfolge | Warum das trägt |
|---|---|---|
| **Quartalsziele mit wechselndem Schwerpunkt**, ohne Neuanfang von null | – (Zielsystem, kein Erfolg) | Die Kampagne hat sechs Kapitel; danach darf das Spiel nicht rahmenlos weiterlaufen (R4 §6.2). Der Betrieb bleibt stehen, nur der Schwerpunkt wechselt |
| **Zweigbetrieb** in einer zweiten Region mit eigenen Regeln | `zweiter_hof` (9 %) | Ersatz für Prestige und Generationswechsel, die beide gemessen schlecht abschneiden. Album, Rang, Nachschlagewerk und Chronik gelten für beide Höfe – **nichts wird zurückgesetzt**. Der erste Hof läuft unter Hofleitung weiter, ausdrücklich nur **kostendeckend** (Leitplanke: keine unendliche passive Geldquelle; der Kanon schreibt das in die Daten, ein Test bewacht es) |
| **Die restlichen Albumachsen** | `acht_jahrzehnte` (10 %), `von_klein_bis_oberklasse` (14 %), `album_tadellos` (19 %) | Die teuren Achsen sind absichtlich die letzten: sie binden Kapital, das man erst nach 30 Stunden übrig hat |
| **Meisterschaftsstufen 3 und 4** in den Bereichen, die man gemieden hat | `sieben_hebel` (5 %) | Zwingt dazu, den unangenehmen Bereich anzufassen – bei den meisten Spielern ist das Finanzen oder Historie |

### 11.2 Nach 60 Stunden: Szenarien, Wochenlagen, eigene Regeln

| Was | Erfolge | Warum das trägt |
|---|---|---|
| **Wochenlage mit festem Startwert** – gleicher Hof, gleiche Angebote, gleiche Kunden für alle; Bewertung über drei Kennzahlen (Gewinn, Kundenzufriedenheit, Ehrlichkeit), Anzeige als Perzentil | `obere_haelfte` (11 %) | Der **einzige** Ort für Vergleich mit anderen, freiwillig und außerhalb der Kampagne. Der deterministische Regelkern macht das Ergebnis aus dem Replay nachrechenbar – Bestenlisten werden sonst manipuliert |
| **Szenarien mit festem Startwert**, jedes mit **einer neuen Regel** (nur Barzahlung, keine Gewährleistungsrückstellung, kein Gutachter) | – (kein Erfolg; Härtegrade sind Einstellungen, keine Leistung) | Wiederspielbarkeit ohne neue Inhalte. Szenarien tragen nur, wenn jedes eine neue Regel mitbringt – sonst ist es dasselbe Spiel mit anderem Startgeld (R4, R9 M43) |
| **Selbstgesetzte Ziele**, die das Spiel mitzählt: „nur ehrlich“, „nur Transporter“, „nie über 5.000 € einkaufen“ | `eigene_regel` (8 %) | Ohne Mitzählen bleibt es Fantasie; mit Mitzählen baut sich der Spieler sein eigenes Spiel und das Spiel macht ihm die Buchhaltung (R9 M58). Kanon-Ereignis `eigenes_ziel_gesetzt` ist dafür schon da |
| **Zweites Geschäftsjahr** mit vollem Saisonzyklus | `zweites_geschaeftsjahr` (12 %) | Der zweite Durchgang durch dieselbe Saison beweist, dass der Spieler gelernt hat: im Oktober billig kaufen, im Frühjahr teuer verkaufen. Das Spiel beginnt deshalb am 1. Oktober |

### 11.3 Nach 100 Stunden: die Spitze

Drei Erfolge liegen jenseits von Stunde 60, und keiner davon ist eine Wiederholung: `alles_abgehakt` (3 %, elf von zwölf Gruppen), `institution` (3 %, höchster Rang), `nie_erwischt` (4 %, der schwerste Grauzonen-Erfolg). Dazu der **Sandkasten**: nach der Kampagne ist alles freigeschaltet und der Geldzwang abschaltbar – zum Bauen und Ausprobieren, ohne dass es die Freischaltungen des Hauptspiels entwertet, weil er erst danach aufgeht (R9 M57).

**Erwartungsmanagement, klar gesagt:** Die 100-Prozent-Quote ist immer kleiner oder gleich der Quote des seltensten Erfolgs. Bei 3 % heißt das: **höchstens 3 von 100 Besitzern** werden alles haben, realistisch 1 bis 2. Im Median der 39 gemessenen Spiele liegt diese Obergrenze bei 1,0 %, in der Hälfte der Spiele unter 1 % (R7 §3.5). **Die Liste ist deshalb nicht auf 100 Prozent hin entworfen, sondern so, dass sie bei 60 bis 75 Prozent befriedigend ist** – das ist der Bereich, in dem engagierte Spieler wie der Inhaber landen.

**Was nicht als Endgame zählt:** eine Rolle als Gutachter, Auktionator oder Ausbilder wäre fast ein zweites Spiel (R9 M59, Aufwand L). Reizvoll, aber erst nach Release prüfen – und ohne Erfolg, solange es nicht gebaut ist.

---

## 12. (j) Was wir ausdrücklich NICHT bauen

| Nicht gebaut | Begründung, je mit Zahl oder Quelle |
|---|---|
| **Zählserien auf Nebentätigkeiten** – kein Waschen, Tanken, Polieren, Dekorieren, Verschrotten | Die vier steilsten Serien des Vorbilds sind genau diese: `washcar` fällt um Faktor 56, `auction_#PutCar` behält 8,2 %, `gascar` 10,5 %. Haltequote von Stufe 1 auf 2: Waschen 26 %, Tanken 21 %, Verhandeln 94 % |
| **Stufen über 25 Wiederholungen** | Die 50er- und 100er-Stufen des Vorbilds liegen fast alle unter 10 %: `washcar_50` 2,0 %, `washcar_100` 1,0 %, `gascar_100` 4,3 %, `sellmetal_100` 4,3 % |
| **Vierstufige Leitern** | Von sieben vierstufigen Serien halten fünf unter 35 %; die zweistufige hält 79,4 %, die einzige Serie in *Supermarket Simulator* 96,1 % |
| **Globale Vollständigkeitsprozentzahl** | Die Perfektions-Anzeige verändert das Spiel „ins Gegenteil des Entspannten“; das Ende kann sich „hohl“ anfühlen (R3 §4.5) |
| **Prestige mit Übertrag** | Entwertet den ersten Durchgang; beim direkten Genre-Nachbarn liegt die Prestige-Kette bei 0,9 / 0,3 / 0,1 % (R9 §1.5) |
| **Dynastie und Generationswechsel** | 3,2 % Beteiligung bei dem Spiel, das die Dynastie als Hauptversprechen bewirbt; Aufwand L, Risiko hoch (R9 §1.3, M40) |
| **Zufällige Scheunenfunde** | Glücksspielmechanik im Gewand des Sammelns. Ersatz: die Fundliste mit Hinweisen (Abschnitt 5.5) |
| **Globale Rangliste im Spielfluss** | Sozialvergleich wirkt auch dann demotivierend, wenn das eigene Ziel erreichbar bleibt (R8 §I). Nur die freiwillige Wochenlage, und dort als Perzentil |
| **Saison mit Echtzeitfenster, Kampfpass, Anmeldereihe** | FOMO-Mechanik. Ein Vergleichsspiel bewirbt ausdrücklich das Gegenteil: „No time-limited battlepasses, no FOMO shop rotations, no gated content“ (R9 M63) |
| **Verwalter, der ohne Aufsicht Gewinn macht** | Leitplanke „keine unendliche passive Geldquelle“. Der Zweigbetrieb läuft kostendeckend; der Kanon schreibt das in die Daten |
| **Erfolge für Spielzeit, Anmeldetage, Sitzungslänge** | Dunkle Muster (R8 §G.4); das Triggerschema verbietet solche Bedingungen |
| **Negative Erfolge** („du bist pleite gegangen“) | Führen dazu, dass Spieler das Spiel beschuldigen statt sich selbst (R8 §K.3). Die Beinahe-Insolvenz steht in der Lebenshistorie, nicht in der Erfolgsliste |
| **Ein Meta-Erfolg je Set** (zwölf statt einem) | Zwölf Meta-Erfolge wären 12,5 % der Liste für etwas, das die Gruppenleiste schon zeigt. Es gibt genau einen (`alles_abgehakt`) – und der verlangt 11 von 12 Gruppen |
| **Erfolge für die vier Rufachsen** | Rufverlust ist ein Rückschlag und wirkt 2- bis 3-mal so stark; ein Erfolg „Ruf über 80“ würde den Spieler dazu bringen, eine Zahl zu pflegen statt Kunden |
| **Komfortfunktionen als Erfolgsbelohnung** | Grenzfall zur Spielstärke. Standardvorschlag aus R3 §8.4 übernommen: Komfort ist **von Anfang an für alle** verfügbar. Damit bleiben als Erfolgsbelohnung nur Titel und Dekoration – die für die Leitplanken sicherste Lösung |
| **Mehr als ein Titel gleichzeitig am Hofeingang** | Die Beschränkung auf einen Titel macht aus der Wahl selbst eine kleine Entscheidung (R3 §8.4) |

---

## 13. (k) Erwartete Erfolgsverteilung und der Vergleich zum Vorbild

### 13.1 Die Verteilung über die Quotenbänder

| Quotenband | alle 39 Spiele (gemessen) | Gruppe Handel/Laden | die 8 gut getakteten Spiele | Ziel aus R7 §8.1 | **Autohaus (dieses Kapitel)** |
|---|---|---|---|---|---|
| ab 50 % | 13,6 % | 14,4 % | 27,0 % | 25 % | **19.8 %** (19 Erfolge) |
| 20 bis 50 % | 23,4 % | 23,2 % | 42,3 % | 30 % | **42.7 %** (41 Erfolge) |
| 5 bis 20 % | 24,5 % | 30,1 % | 26,5 % | 30 % | **33.3 %** (32 Erfolge) |
| unter 5 % | 38,5 % | 32,3 % | 4,2 % | 15 % | **4.2 %** (4 Erfolge) |

**Zwei Abweichungen vom Zielwert, offen benannt:**

1. **Das Band 20 bis 50 % ist mit 42.7 % deutlich stärker besetzt als die 30 % des Zielwerts.** Das ist Absicht: es ist das Band, in dem Entscheidungen belohnt werden, und in der Bestgruppe liegt es bei 42,3 % – also genau hier. Der Zielwert aus R7 war für 50 Erfolge gerechnet; bei 96 wandert die Masse zwangsläufig in die Mitte.
2. **Das Band unter 5 % ist mit 4.2 % viel schwächer besetzt als die 15 % des Zielwerts.** Auch das ist Absicht. 15 % von 96 wären 14 Erfolge, die praktisch niemand sieht – also 14 Erfolge Entwicklungsarbeit für den Papierkorb. Der Wert liegt genau auf dem der acht gut getakteten Spiele (4,2 %), und R9 §6.9 setzt als Zielwert ausdrücklich „kein Erfolg unter 2 %“. Der seltenste Erfolg liegt bei 3 % – das ist der Zielwert aus R7 §8.4, exakt getroffen.

### 13.2 Der direkte Vergleich mit dem Hauptvorbild

Linke Spalte: eigene Steam-Primärdaten, Abruf 2026-11-27, gegengeprüft mit der Eigenmessung des Inhabers (57 Erfolge, 38,46 % gegen seine 38,5 %). Rechte Spalte: Zielvorgabe dieses Kapitels, **Platzhalter**.

| Maß | Hauptvorbild (gemessen) | Car Dealer Simulator, 2025 (gemessen) | **Autohaus (Ziel)** |
|---|---|---|---|
| Erfolge | 57 | 212 | **96** |
| Medianquote | 41,1 % | **1,7 %** | **26.0 %** |
| höchste Quote | **88,4 % (Betrugserfolg)** | 95,6 % | **89 % (Einstiegserfolg)** |
| niedrigste Quote | 0,9 % („zehn Autos stehlen“) | 0,0 % | **3 %** |
| Erfolge unter 5 % | 7 (12,3 %) | ca. 150 | **4 (4.2 %)** |
| Erfolge unter 2 % | 3 (5,3 %) | viele | **0** |
| Erfolge ab 50 % | 18 (31,6 %) | – | **19 (19.8 %)** |
| Anteil Zählleiterstufen | **84,2 %** (48 von 57) | – | **12.5 %** (12 von 96) |
| steilster Serienabfall | **56×** (`washcar`) | 9× | **1,65× je Stufe** |
| Story-Erfolge | **0** | – | **7** |
| Sammlungs-Erfolge | **0** | – | **10** |
| Herausforderungs-/Meisterschaftserfolge | **0** | – | **9** |
| Privatleben-Erfolge | **1** (`buyahouse`, 46,1 %) | – | **8** |
| Erfolge für Verhandlungsqualität | **0** (nur Zahl der Gespräche) | – | **8** |
| Fortschrittsanzeige im Spiel | nein | nein | **ja** (Erfolgsbuch, Leiste je Gruppe) |
| DLC-Erfolge im Hauptset | ja (5 DLC) | – | **nein** (eigene Sets) |

**Wie diese Tabelle gelesen werden muss:** Die linke Spalte ist gemessen, die rechte ist eine Zielvorgabe. „Besser“ darf erst behauptet werden, wenn die rechte Spalte auch gemessen ist – also nach Release, mit genau derselben Methode (`benchmark/auswertung.py`, dasselbe Skript, dieselben Steam-Endpunkte). Bis dahin ist die rechte Spalte eine Absicht und keine Leistung.

### 13.3 Die Verteilung nach Zeitpunkt

Medianquote je Abschnitt: **Erste drei Minuten** 1 Erfolge, Median 89 % · **Minute 3 bis 25** 11 Erfolge, Median 69 % · **Stunde 1 bis 3** 19 Erfolge, Median 47 % · **Stunde 3 bis 10** 24 Erfolge, Median 30 % · **Stunde 10 bis 30** 29 Erfolge, Median 16 % · **Stunde 30 bis 60** 9 Erfolge, Median 8 % · **Ab Stunde 60** 3 Erfolge, Median 3 %.

Die Kurve fällt gleichmäßig von 74,5 % im Einstieg auf 8,5 % im Spätspiel. Das ist gewollt – aber eine **glatte** Quotenkurve ist für sich genommen ein Warnzeichen: sie bedeutet gleichmäßiges Wegsickern statt erreichbarer Ziele (R7 §7.4). Die Stufen entstehen hier nicht in der Quotenkurve, sondern in den **Gruppen**: sechs Kapitelenden, neun Albumsets, drei Rangstufen und vier Leiterspitzen sind die Punkte, an denen sich jemand festhalten kann. Ob das reicht, zeigt erst der Spieltest.

---

## 14. Die Kanon-Ergänzungen dieses Kapitels

`daten/kanon_vorschlaege/k3_erfolge.json`, sechs Ereignisse und sechs Statistiken. Der Kanon selbst ist **nicht** verändert. Das Prüfskript meldet jede Ergänzung, die in `daten/erfolge.json` nicht wirklich benutzt wird – der Kanon wächst nicht auf Vorrat.

| Ereignis | Bereich | Parameter | Warum es nötig ist |
|---|---|---|---|
| `wochenziel_gestellt` | quests | ziel, aus_bestand, woche, beschreibung | Der Kanon kennt tagesziel_gestellt und quartalsziel_gesetzt, aber keine Wochenebene. R10 Abschnitt 1.4 hat Tages- und Wochenziele getrennt gemessen (47,6 Prozent gegen 39,1 Prozent Beteiligung); ohne eigenes Ereignis kann die Wochenebene nicht gezaehlt und nicht geprueft werden. Die Woche ist ausserdem die Ebene, auf der die Standzeit sichtbar wird (7 Spieltage = 49 Markttage). |
| `wochenziel_erreicht` | quests | ziel, woche, tag | Gegenstueck zu tagesziel_erreicht. Traegt die Statistiken wochenziele_erreicht und serie_wochenziele und damit den Spaetspiel-Erfolg eigene_regel in daten/erfolge.json. |
| `albumfeld_aufgewertet` | meisterschaft_sammlung | achse, feld, fahrzeug, stufe_alt, stufe_neu | Der Kanon hat albumfeld_gefuellt, und das ist eine Ja-Nein-Angabe. Die Aufgabe verlangt Zustandsstufen je Einlagestelle, und R9 W2/W3 verlangt kleine Schritte statt grosser Spruenge: vier Stufen je Feld geben 76 Felder mal vier kleine Schritte statt 76 Alles-oder-nichts-Haken. Ohne dieses Ereignis waere die Zustandsstufe eine Anzeige ohne Historie und damit nicht nachtragbar. |
| `erfolgsgruppe_abgeschlossen` | meisterschaft_sammlung | gruppe, erfolge, tag | R3 Abschnitt 7 Gegenmittel 10 verlangt einen Meta-Erfolg je Set und ausdruecklich keinen globalen Perfektionszwang. Ein Meta-Erfolg braucht einen Anlass; erfolg_freigeschaltet allein kann ihn nicht liefern, weil es nichts ueber die Gruppe weiss. Mit diesem Ereignis kann der Abschluss-Erfolg 11 von 12 Gruppen verlangen - und damit ohne eine einzige Taeuschung erreichbar bleiben. |
| `sammlerfahrzeug_freigegeben` | meisterschaft_sammlung | fahrzeug, achse, gebundenes_kapital_eur, markttage_ausgestellt, grund | Die Aufgabe fragt, was ein Sammlerfahrzeug im Spiel wert ist, weil es Kapital blockiert. Das ist nur dann eine echte Entscheidung, wenn sie umkehrbar ist und wenn das Umkehren gezaehlt wird. Der Kanon kennt nur den Weg hinein (museumsstueck_aufgenommen mit entgangener_erloes_eur). Grund ist eine Aufzaehlung: liquiditaet, kundenwunsch, platzbedarf, besseres_stueck. |
| `ziel_abgewaehlt` | quests | ziel, art, grund | Der Kanon hat erfolg_ausgeblendet, aber nichts fuer Tages-, Wochen- und Quartalsziele. 'Ohne Pflichtgefuehl' ist nur dann pruefbar, wenn Abwahl eine erfasste, folgenlose Handlung ist (R3 Abschnitt 8.5 'Ausblenden statt aufgeben'; R10 Abschnitt I.3). Art ist eine Aufzaehlung: tagesziel, wochenziel, quartalsziel, erfolgsgruppe. |

| Statistik | Art | Aus Ereignissen | Warum sie nötig ist |
|---|---|---|---|
| `wochenziele_erreicht` | zaehler | `wochenziel_erreicht` | Zaehlgrundlage der Wochenebene; benutzt vom Spaetspiel-Erfolg eigene_regel. |
| `serie_wochenziele` | serie | `wochenziel_erreicht` | Die dreizehnte Serie neben den zwoelf des Kanons. Sie misst Selbstvergleich auf der Wochenebene, weil die Standzeit erst dort sichtbar wird; die Regeln fuer Abbruch stehen in daten/erfolge.json unter serien. |
| `albumfelder_in_bestzustand` | zaehler | `albumfeld_aufgewertet` | Macht die Zustandsstufen der Einlagestellen zaehlbar; benutzt vom Sammlungserfolg album_tadellos. Ohne diese Statistik waere die Stufe eine Anzeige ohne Bedingungssprache. |
| `erfolgsgruppen_abgeschlossen` | zaehler | `erfolgsgruppe_abgeschlossen` | Traegt den einzigen Meta-Erfolg des Katalogs (alles_abgehakt, 11 von 12 Gruppen). Bewusst keine Prozentzahl: R3 Abschnitt 7 Gegenmittel 10 verbietet die globale Vollstaendigkeitsanzeige. |
| `sammlerfahrzeuge_freigegeben` | zaehler | `sammlerfahrzeug_freigegeben` | Gegenzahl zu museumsstuecke und museum_verzicht: erst zusammen zeigen die drei Zahlen, ob die Sammlung eine Abwaegung oder eine Falle ist. Benutzt vom Sammlungserfolg kapital_schlaegt_sammlung. |
| `ziele_abgewaehlt` | zaehler | `ziel_abgewaehlt` | Messgroesse fuer das Qualitaetsziel 'Ziele ohne Pflichtgefuehl'. Steigt die Abwahlquote einer Zielart ueber den Zielwert in daten/erfolge.json, ist die Zielart falsch gebaut und nicht der Spieler faul. |

**Was ausdrücklich NICHT ergänzt wurde, obwohl es naheliegend wäre:**

- **Kein Ereignis für „Erfolgsserie fortgeschritten“.** Das Beispiel in `00-Kanon.md` §14 nennt so etwas, aber der Kanon hat `erfolg_fortschritt` mit Stand, Ziel und Stufe schon – das genügt.
- **Keine Statistik für eine globale Vollständigkeitsquote.** Sie wäre die eine Zahl, die L13 verbietet.
- **Keine Person und kein Ort.** Dieses Kapitel benutzt die 16 Figuren und 19 Orte des Kanons (Bruno Kessel, Greta Dornegg, Norbert Sahm, Ilka Marosch, Hanne Pries, Sibel Arlan, Matthias Küll, Vera Halm, Café Dorneblick, Klassikerhalle Oberdorne) und erfindet keine neuen.
- **Keine neue Albumachse.** Die neun Achsen kommen aus dem Kanon und dem Fahrzeugkatalog.

---

## 15. Prüfung: was wirklich gelaufen ist

**Nicht behauptet, sondern ausgeführt am 2026-11-27.**

```
cd /home/user/MMO/Autohaus
python3 tools/validate_erfolge.py          # Exit 0
python3 -m unittest tools.test_validate_erfolge   # Ran 156 tests - OK
```

### 15.1 Was `validate_erfolge.py` prüft

| Prüfung | Umfang |
|---|---|
| Datei lesbar, echtes UTF-8, gültiges JSON, Zeilenenden LF | 1 Datei |
| Kopf: Kapitel, Version, Regelversion, Statushinweis mit „Platzhalter“, Leitplanken, Steam-Block | 8 Einzelprüfungen |
| Deutsch und Englisch vollständig: zu jedem Feld auf `_de` ein gefülltes auf `_en` | rekursiv über die ganze Datei |
| Jede Bedingung syntaktisch gültig, jedes Ereignis und jede Statistik im Kanon vorhanden | **265 Bedingungen** (96 Erfolge, 76 Einlagestellen, 36 Zustandsstufen, 9 Set-Abschlüsse, 28 Meisterschaftsstufen, 20 Ziele), geprüft mit `kanon_lib.pruefe_trigger` |
| Filterwerte gegen Kanon-Listen und bekannte Aufzählungen | Albumachsen, Händlerränge, Zertifikate, Personen, Einkaufsquellen, Verkaufskanäle sowie 7 Aufzählungen |
| Keine doppelten IDs, IDs nach der Konvention; Quotenverteilung (mindestens einer über 80 %, Median zwischen 20 und 45 %, kein Erfolg unter 1 % außer als Kuriosität) | 96 Erfolge, 76 Einlagestellen, 20 Ziele |
| **Kein Grauzonen-Erfolg leichter oder früher als sein ehrlicher Gegenpart** | 3 Grauzonen- und 1 Lehrmoment-Erfolg, je gegen den benannten Gegenpart |
| Jede Zählleiter auf einer Kerntätigkeit, höchstens 3 Stufen, Schwelle höchstens 25, Schwellensprung höchstens 2×, Quotenabfall höchstens 2,5×, Leiteranteil höchstens 25 % | 4 Leitern, 12 Stufen |
| Gruppen vollständig, nicht leer, Anzahl stimmt | 12 Gruppen |
| Sammlungen: 9 Achsen, Feldzahl stimmt, 4 Zustandsstufen, Belohnung ohne Spielstärke, Kapitalfrage beantwortet | 9 Achsen, 76 Felder |
| Meisterschaft: alle 7 Kanon-Bereiche, je 4 Stufen, Statistik vorhanden, Schwelle strenger je Stufe, Wirkungsart erlaubt, kein Wirkungstext verspricht Geld oder Preise | 28 Stufen |
| Bestleistungen und Serien deckungsgleich mit den 14 `maximum`- und 12 `serie`-Statistiken des Kanons (plus der eigenen); genau eine begründete Ausnahme ohne Rekordtafel; Abbruchereignisse im Kanon vorhanden; Bestlänge bleibt | 14 und 13 Einträge |
| Ziele: Zeitfenster in Spieltagen, abwählbar, ohne Strafe, Belohnung nur Chronikeintrag | 12 Tages- und 8 Wochenziele |
| Jede Kanon-Ergänzung wird benutzt und hat eine Begründung von mindestens 60 Zeichen | 6 Ereignisse, 6 Statistiken |

### 15.2 Die Kennzahlen, die das Skript ausgibt

```
Erfolge: 96 · Gruppen: 12 · Kernauswahl: 54
Median der erwarteten Quoten: 26.0 Prozent · hoechste / niedrigste Quote: 89 / 3 Prozent
Erfolge ab 50 Prozent: 19 · Erfolge unter 5 Prozent: 4
Leiterstufen: 12 (12.5 Prozent) · Grauzonen-Erfolge: 3 · verborgene Erfolge: 11
Sammelachsen: 9 · Einlagestellen: 76 · Meisterschaftsbereiche: 7 · Meisterschaftsstufen: 28
Bestleistungen: 14 · Serien: 13 · Tagesziele: 12 · Wochenziele: 8
IN ORDNUNG: 0 Fehler, 1 Warnungen, 2 Hinweise.
```

### 15.3 Die Warnung und die zwei Hinweise – ehrlich benannt

**Eine Warnung, und sie gehört nicht diesem Kapitel.** `kanon_lib.lade_kanon` bricht derzeit ab, weil eine Vorschlagsdatei eines parallel entstehenden Kapitels gegen die Ladeeregeln verstößt (zum Zeitpunkt der Prüfung: `k10_werkstatt_betrieb.json` mit einem Eintrag in `schnittstellen` ohne Feld `id`; vorher `K1.json` mit der doppelten Ereignis-ID `hu_ergebnis` und `u1_bedienkonzept.json` mit dem nicht erlaubten Schlüssel `kennung`). **Folge: `python3 tools/kanon_check.py` läuft momentan nicht durch, und zwar aus Gründen, die außerhalb dieses Kapitels liegen.** Darum zwei Dinge:

1. `validate_erfolge.py` führt den Kanon **nachsichtig** zusammen, wenn `lade_kanon` abbricht, und meldet den Grund als Warnung. Eine fremde, fehlerhafte Datei darf die Prüfung der Erfolge nicht verhindern – dasselbe Verfahren benutzt `validate_welt.py` schon.
2. Gegenprobe mit **nur** `kanon.json`, `k3_erfolge.json` und `w2_fahrzeugkatalog.json` (die drei Dateien, von denen dieses Kapitel abhängt):

```
python3 tools/kanon_check.py --basis <nur diese drei Dateien> --trigger daten/erfolge.json
IN ORDNUNG: keine Fehler gefunden.   # Exit 0
```

Damit ist belegt: **alle 265 Bedingungen dieses Kapitels sind mit dem Prüfer des Kanons selbst geprüft**, nicht nur mit dem eigenen Skript.

**Zwei Hinweise** melden, dass andere Kapitel inzwischen eigene `maximum`- und `serie`-Statistiken ergänzt haben (fünf und fünf). Die sind hier absichtlich nicht geführt: K3 deckt die Bestleistungen und Serien **des Kanons** ab, und jede spätere Ergänzung gehört in das Kapitel, das sie eingebracht hat. Wenn der Inhaber will, dass die Rekordtafel sie mitführt, ist das eine Zeile Arbeit je Eintrag – aber es ist eine Entscheidung und kein Versehen.

### 15.4 Was die Tests prüfen

156 Tests, zwei Arten. **Abnahmetests** gegen die echten Dateien: kein Fehler, Mengen stimmen, Median im Zielband, höchste Quote über 80 % und im Einstieg, kein Erfolg unter 2 %, seltenster Erfolg mindestens 3 %, alle Bedingungen gültig, keine Echtzeitbedingung, jede Ergänzung benutzt. **Fehlertests**: jeder einzelne baut absichtlich einen Fehler ein und prüft, dass genau er gemeldet wird. Neun davon sitzen auf der wichtigsten Prüfung – höhere Quote als der ehrliche Gegenpart, gleiche Quote (Warnung), früherer Zeitpunkt, fehlender Gegenpart, Gegenpart existiert nicht, Gegenpart ist selbst Grauzone, Grauzone in der Kernauswahl, Lehrmoment ohne Gegenpart, Lehrmoment unter den zehn häufigsten.

Ein Test prüft außerdem ausdrücklich das **Gegenteil** eines Fehlers: ein Wirkungstext, der den Marktwert nur **anzeigt**, muss durchlaufen – sonst wäre die Prüfung auf Spielstärke nur eine Wortsuche und würde harmlose Texte blockieren.

---

## 16. Offene Punkte, Widersprüche und was der Inhaber entscheiden kann

Alles hier ist Vorschlag; ohne Antwort gilt der Vorschlag weiter.

| Nr | Punkt | Vorschlag / Stand |
|---|---|---|
| 1 | **96 Erfolge oder 54?** R3 empfiehlt höchstens 80 im Hauptset, R7 empfiehlt 45 bis 55, die Aufgabe verlangt 80 bis 120. | Gebaut sind 96, davon 54 mit `kernauswahl: true`. Umschalten ist ein Filter, keine Umarbeitung. **Standardvorschlag: 96**, weil die Zahl belegt nicht auf die Quoten wirkt (Korrelation −0,06) und weil wir unter der Steam-Grenze von 100 bleiben. |
| 2 | **Die drei Grauzonen-Erfolge und der Steam-Hundert-Prozent-Stand.** Wer nie täuscht, kann die Gruppe Kuriositäten nicht abschließen und erreicht bei Steam keine 100 %. | Im Spiel ist das gelöst: der Meta-Erfolg verlangt **11 von 12** Gruppen, und das Erfolgsbuch zeigt den Fortschritt je Gruppe. Bei Steam bleibt es bestehen. Drei Möglichkeiten: (a) so lassen und offen sagen, dass 100 % einmal beide Seiten verlangt; (b) die drei Erfolge streichen – `grauzone: true` ist genau dafür ein eigenes Feld; (c) sie in ein eigenes Steam-Set legen. **Standardvorschlag: (a)**, weil die Grauzone laut Leitplanke ein erlaubter Spielstil ist und die drei Erfolge mild sind. **Entscheidung des Inhabers.** |
| 3 | **Replay-Tests je Erfolg fehlen noch.** L5 verlangt für jeden Erfolg einen Testlauf, der ihn aus einem Spielstand erreicht, in dem er „verpasst“ wäre. | **Nicht gebaut.** Dafür braucht es den Regelkern (Meilenstein M1), nicht nur die Daten. Bis dahin ist „keine verpassbaren Erfolge“ eine Prüfung am Text und nicht am Lauf. Ehrlich benannt. |
| 4 | **Alle Quoten sind Schätzungen.** | Sie sind aus 2.563 gemessenen Erfolgen in 39 Spielen begründet, aber keine einzige ist für dieses Spiel gemessen. Nach der Demo (M5) mit derselben Methode nachrechnen und dieses Kapitel korrigieren. |
| 5 | **Widerspruch Lehrmoment.** R3 §4.3 zeigt, dass der häufigste Erfolg des Vorbilds ein Lehrmoment ist („einmal betrogen werden“, 88,4 %) und dass Spieler so etwas bereitwillig annehmen (R7 §7.6 Punkt 8). R8 §K.3 verbietet negative Erfolge. | Auflösung hier: **ein** Lehrmoment (`einmal_reingefallen`, 29 %, verborgen), mit ehrlichem Gegenpart (`gibt_es_nicht`, 35 %, früher) und der harten Regel, dass kein Lehrmoment unter den zehn häufigsten stehen darf. Wer den Erfolg trotzdem nicht will, streicht eine Zeile – das Feld `lehrmoment` ist dafür da. |
| 6 | **Schreibweise der Spielertexte.** `daten/erfolge.json` ist durchgehend ASCII (Umlaute als ae/oe/ue/ss), wie `kanon.json`, `welt.json` und `preismodell.json`. | Die Spielertexte bekommen echte Umlaute, wenn sie in die Sprachdatei wandern – `daten/ui_texte_beispiel.json` macht das schon so. Dieses Kapitel (Markdown) benutzt echte Umlaute, die Tabellen zitieren aber die ASCII-Fassung aus den Daten, damit Kapitel und Datei nicht auseinanderlaufen. |
| 7 | **Steam Achievement Sets sind laut Mehrheit der Quellen noch in Beta** (Stand 12.11.2026); eine Quelle sagt veröffentlicht. | Vor Release erneut prüfen. Fällt die Funktion weg, bleiben die zwölf Gruppen trotzdem die Gliederung des Erfolgsbuchs im Spiel – nur die Steam-Seite zeigt dann eine flache Liste. |
| 8 | **Symbolmaße der Erfolgssymbole unsicher.** Zwei unabhängige Drittquellen nennen 64 × 64 Pixel; die amtliche Steamworks-Seite war in der Recherche nicht abrufbar. | Vor der Umsetzung im Steamworks-Backend prüfen. Die 96 Motive stehen als `steam_icon_hinweis` in den Daten und sind unabhängig vom Maß. |
| 9 | **Die Schwellen der Meisterschaftsstufen sind reine Setzungen.** 55, 70, 85 % Diagnosetrefferquote; 12, 8, 5 % Schätzabweichung. | Sie hängen daran, wie gut die Hinweise lesbar sind – das entscheidet K9 (`daten/inspektion.json`). Nach K9 gegenrechnen. |
| 10 | **Die Sockel-Rechnung in Abschnitt 5.4** benutzt 9 € je Markttag für ein Schaustück und 3.500 € je Sockel. | Beides Platzhalter. Kostenhoheit liegt bei K10 (`daten/betrieb.json`) und K1 (`daten/preismodell.json`). Wenn die dort anders rechnen, gilt deren Zahl und dieser Abschnitt wird korrigiert. |
| 11 | **Die sechs Kapitel der Hauptquest sind noch nicht geschrieben** (K4, offene Frage F11). | Die sieben Geschichtserfolge hängen an `kapitel_abgeschlossen` mit Kapitelnummer 1 und 3, an `wegwahl_getroffen` und an `epilog_erreicht`. Werden es acht Kapitel, verschiebt sich nur die Nummer im Filter. Wird die Wegwahl gestrichen, fallen drei Erfolge weg. |
| 12 | **Privatleben-Umfang** (offene Frage F-Privatleben): Minimalmodell mit drei Personen, drei Stufen, keine Romantik im MVP. | Die acht Privatleben-Erfolge halten sich daran: keiner verlangt Romantik, Familie oder Pflege. `alte_freunde` verlangt Stufe 3 – genau die höchste Stufe des Minimalmodells. |
| 13 | **Zwölf Meta-Erfolge statt einem?** R3 §7 empfiehlt einen je Set. | Gebaut ist genau einer. Begründung in Abschnitt 12. Wer die zwölf will, bekommt 108 Erfolge – immer noch unter 120, aber über der Steam-Grenze von 100. |

---

## 17. Bezüge

**Recherchen** (in `docs/recherche/`, alle gelesen, nicht verändert):

| Datei | Was von dort kommt |
|---|---|
| **R3 Erfolge** | Steamworks-Technik (§1), was Spieler schätzen und hassen (§2), Taxonomie und Soll-Verteilung (§3), die Messung von 33 Spielen und der Grind-Beweis (§4), Privatleben-Erfolge (§5), Gefahren und Gegenmittel (§7), Anzeige im Spiel (§8.5) |
| **R7 Erfolgsquoten** | Verteilungsform über 39 Spiele und 2.563 Erfolge (§3), Vergleichsgruppen (§4), Serien-Verbleib über 131 Serien (§5), das Vorbild im Detail (§7), Kalibrierungsempfehlung (§8) |
| **R8 Psychologie** | Selbstbestimmungstheorie (§C), Ziele und Zielgradient (§D), Sammeltrieb (§E.3), Überrechtfertigung und was Erfolge bewirken (§F), gesunder gegen schädlichen Sog (§G), Rückschläge (§H), Selbstvergleich (§I), Primärdaten zum Vorbild (§J), Zielarchitektur (§K) |
| **R9 Mechanikenkatalog** | 68 Mechaniken; hier benutzt: M01 Rang, M02 Zertifikate, M05 Ruf-Matrix, M06–M11 Meisterschaft, M12–M19 Sammlung, M20–M23 Rekorde, M24–M27 Statistik und Chronik, M28–M31 Zielstapel, M32–M34 Tages- und Wochenziele, M35–M38 Meilensteine, M41 Zweigbetrieb, M43–M46 Szenarien, M47–M49 Ranglisten, M56–M59 Endgame, M63–M65 Saisons, M66–M68 Erfolge mit Fortschrittsanzeige. Nicht benutzt: M39 Prestige, M40 Dynastie |
| **R10 Tagesstruktur** | Haltequoten je Tätigkeit (§D), Ausbauschritte (§E), 75-bis-85-Prozent-Regel je Kapitel (§F), der Befund, dass Erfolge nicht den Sog messen (§G), Tagesbericht und Zielsichtbarkeit (§I), ehrliche Zahlen (§J), Gestaltungsregeln (§Q) |
| **R1, R2** | Standkosten 25 € je Markttag, Standzeit 56 Markttage, Rohertrag 10–18 %, Umsatzrendite 1,0–1,4 %, Liquidität als Verlustbedingung |
| **R4, R5, R6, R11, R12** | Questformen und Szenarienkritik (R4), Sitzungsdesign und Ethik (R5), Schwächen der Wettbewerber (R6); R11 und R12 betreffen das Verkaufsgespräch und gehören zu K2, nicht hierher |

**Projektunterlagen** (gelesen, nicht verändert): `docs/INHABER-VORGABEN.md` (V1–V9), `docs/KONZEPT.md`, `docs/RECHERCHE-SYNTHESE.md`, `docs/ENTSCHEIDUNGEN-OFFEN.md`, `docs/kapitel/00-Kanon.md`, `01-Weltbibel.md`, `02-Fahrzeugkatalog.md`, `K9-Einkauf-und-Inspektion.md`, `daten/kanon.json`, `daten/welt.json`, `daten/fahrzeuge.json`, `daten/preismodell.json`, `godot/README.md`.

**Dateien dieses Kapitels:**

| Datei | Inhalt |
|---|---|
| `docs/kapitel/K3-Erfolge-und-Sammlungen.md` | dieses Dokument |
| `daten/erfolge.json` | 96 Erfolge, 9 Sammelachsen mit 76 Einlagestellen, 28 Meisterschaftsstufen, 14 Bestleistungen, 13 Serien, 12 Tages- und 8 Wochenziele |
| `daten/kanon_vorschlaege/k3_erfolge.json` | 6 Ereignisse, 6 Statistiken, je mit Begründung |
| `tools/validate_erfolge.py` | Prüfer, Exit 0 oder 1, nur Standardbibliothek |
| `tools/test_validate_erfolge.py` | 156 Tests |

**Nicht verändert:** `daten/kanon.json`, `daten/preismodell.json`, `daten/fahrzeuge.json`, `daten/welt.json`, `tools/kanon_lib.py`, `tools/preissim.py`, alles unter `godot/` und alle Dateien anderer Kapitel.
