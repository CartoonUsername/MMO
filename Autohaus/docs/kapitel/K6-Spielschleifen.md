# K6 – Spielschleifen, Tagesablauf und Tempo

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Daten:** `daten/pacing.json` · **Prüfer:** `tools/validate_pacing.py`, `tools/test_validate_pacing.py` · **Kanon-Ergänzung:** `daten/kanon_vorschlaege/k6_spielschleifen.json`

**Status aller Aussagen: Vorschlag (Claude, autorisiert nach CLAUDE.md).** Bestätigt hat der Projektinhaber nur V1 bis V9 in `docs/INHABER-VORGABEN.md`. Alles hier ist als Parameter gebaut und änderbar. **Alle Zahlen sind Platzhalter** und nennen ihre Herkunft: **BELEGT** (Quelle in `docs/recherche/`), **ABGELEITET** (aus belegten oder festgelegten Werten gerechnet), **SCHÄTZUNG** (begründet, ohne Quelle) oder **FESTLEGUNG** (freie Spielregel). Die Minutenangaben sind **Planwerte beim Standardtempo** – sie sind nie Bedingung im Spiel (Kanon `trigger_schema`: keine Echtzeitfenster).

**Vorrang.** V8 vor allem anderen: Handelsspanne rund 10 bis 18 Prozent je Fahrzeug, Umsatzrendite rund 1 Prozent nach allen Kosten, Steuern im Modell. Die Simulationswerte aus K1 17.1 (29,5 Prozent Handelsspanne, 3,32 Prozent Umsatzrendite) sind als zu hoch gemeldet und werden separat kalibriert; **dieses Kapitel rechnet mit V8, nicht mit ihnen.** Bei Bedienung und den ersten 15 Minuten gilt Kapitel 03; dieses Kapitel setzt dort fort, statt es zu wiederholen. Offene Fragen F1 bis F17 werden nicht umentschieden; wo sie berührt sind, gilt der Standard aus `ENTSCHEIDUNGEN-OFFEN.md` (F2: Verwaltungsansicht A mit Kamera, die B „Hof zu Fuß" später erlaubt).

**Benutzte Kanon-Teile:** `ereignisse` und `statistiken` (alle Bereiche), `haendlerraenge` (7), `reputationsachsen` (4), `haertegrade` (4), `schnittstellen` (`liquiditaetsvorschau`, `kundenstrom`, `reputation`, `reputationswirkung`, `zielstapel`), `welt.kalender`, `welt.marktzeit`, `personen`, `trigger_schema`.

**Ergänzt werden** 5 Ereignisse und 4 Statistiken (Abschnitt 17). Keine neue Person, kein neuer Ort.

---

## 0. Kurzfassung

1. **Drei Zeitskalen, eine Regel.** Minute: jede Handlung endet mit einer sichtbaren Folge, keine 30 Sekunden ohne Entscheidung. Tag: morgens entscheiden, tagsüber umsetzen, abends verstehen. Woche bis Jahr: Abschluss, Ziel, Ausbau. Auf jeder Skala gilt: **nie Warten ohne Entscheidung.**
2. **Die Uhr.** 10 Minuten je Spieltag, 15 am ersten Tag, **4 Minuten am Sonntag** (Ruhetag laut Kanon, neu: kurzer Tag mit Wochenabschluss). Daraus folgt: **eine Spielwoche dauert 64 Minuten** – genau eine typische Sitzung. Ein Monat 4,3 Stunden, ein Quartal 12,8, ein Spieljahr 51 Stunden.
3. **Zahltag alle vier Spieltage.** Löhne, Miete und Raten laufen je Marktmonat (28 Markttage = 4 Spieltage). Das ist der natürliche Puls der Liquidität: rund alle 40 Minuten ein Zahltag, mit Vorschau.
4. **Erste zwei Stunden:** 46 Freischaltungen, davon 40 neue Entscheidungsarten; **jeder 15-Minuten-Abschnitt bringt mindestens drei neue Entscheidungen** im Standard und mindestens zwei in jedem Härtegrad (in „Jahr eins" fällt die Kreditlinie weg). Der Prüfer verlangt mindestens eine je Abschnitt und Härtegrad maschinell.
5. **Kipppunkt Minute 12 bis 18 (F1):** Dort liegen vier neue Entscheidungen – Abend, Ausstiegspunkt, Bestandsaufnahme des Erbes, Historienlücke des eingetauschten Wagens. Tag 2 beginnt mit einer **anderen** Lage als Tag 1.
6. **Zielstapel:** immer genau drei Ziele (kurz 1–3 Spieltage, mittel 4–21, lang ab 22), eines über 50 Prozent, alle aus endlichen Katalogen, alle abwählbar.
7. **Haltekurven:** zwölf Stellen, an denen Genre-Spiele Spieler verlieren, je mit Beleg, Gegenmaßnahme und Zielwert, der an einem Erfolg aus K3 gemessen wird.
8. **Leerlauf:** neun Lagen ohne Entscheidung sind benannt; jede bietet mindestens eine echte Entscheidung an, keine wird durch Warten gelöst.
9. **Früh-, Mittel-, Spätspiel:** Hinterhof bis etwa Stunde 5 (4–8 Wagen), Kleinhändler bis Vertragspartner bis etwa Stunde 45 (8–36 Wagen), danach Spezialist bis Institution mit Zweigbetrieben.
10. **Charakter- oder Aufbauspiel?** Ein Handels- und Könnensspiel, in dem **der Charakter aus Taten wächst** und **der Hof sichtbar ausgebaut wird** – ohne Angreifen, ohne Bauzeit gegen Geld, ohne Wartezeiten (Abschnitt 2).

---

## 1. Worum es in diesem Kapitel geht – und was nicht

Die Kapitel K1, K2, K9 und K10 beschreiben, **was** man tun kann: kaufen, prüfen, verhandeln, reparieren, aufbereiten, auszeichnen, verkaufen. Kapitel 03 beschreibt, **wie** es aussieht. Dieses Kapitel beschreibt, **wann** und **in welcher Reihenfolge** es passiert und **warum der Spieler danach weitermachen will**.

Nicht hier, sondern anderswo:

| Thema | Steht in |
|---|---|
| Die ersten 15 Minuten, Minute für Minute | 03 Abschnitt 12 (hier nur als Anker in `pacing.json`) |
| Morgenbrief, Abendabschluss, Wiedereinstiegskarte als Bildschirm | 03 Abschnitt 5 |
| Preis, Standkosten, Steuer als Formel | K1 |
| Gesprächsschritte, Einwände, Zugeständnisse | K2 |
| Erfolge, Tages- und Wochenziele als Katalog | K3 (`erfolge.json`) |
| Akte, Nebenquests, Freischaltbedingungen | K4 (`quests.json`) |
| Abendentscheidungen und Erholung | K5 |
| Prüfstufen, Betrugsmuster, Prüfroutinen | K9 |
| Werkstatt, Delegation, Ausbaustufen | K10 |
| Meisterschaftsleitern mit Stufenwerten, Sog-Kurven | K8 |

---

## 2. Charakter- oder Aufbauspiel? Die Antwort an den Inhaber

Die Frage war, ob das Spiel ein Charakterspiel wird oder ein Aufbauspiel wie *Clash of Clans*. Die Antwort ist **eine Mischung mit klarer Rangfolge**:

> **Im Kern ist „Autohaus" ein Handels- und Könnensspiel.** Der Spieler kauft, prüft, verhandelt und verkauft Autos und wird dabei besser. **Der Charakter wächst aus seinen Taten**, nicht aus verteilten Punkten. **Der Hof wird sichtbar ausgebaut**, aber ohne Angreifen und ohne Wartezeiten.

| Ebene | Was wächst | Woraus | Wo man es sieht |
|---|---|---|---|
| **1 Können des Spielers** (Kern) | Schätzen, Prüfen, Verhandeln, Rechnen | aus Übung; das Spiel misst es (Schätzabweichung, Hinweisquote, Abschlüsse ohne Nachlass) | Meisterschaftsstufen mit spürbarer Anzeige (K3), Werdegang |
| **2 Charakter der Figur** | Ruf auf vier Achsen, Ehrlichkeitsquote, Beziehungen, Lebensweg, Erholung | **aus Taten**: wer offenlegt, wird anders behandelt als wer verschweigt; wer abends Greta trifft, hat andere Szenen | Rufwerte, Figurenbeziehungen, Epilog-Bausteine (K4), Abendszenen (K5) |
| **3 Der Hof** (Aufbau) | Stellplätze, Hebebühnen, Halle, Schauraum, Personal, Zweigbetriebe | aus Geld **und** Rang; 40 Ausbaustufen (K10) | Vorher/Nachher am echten Hof, Hofschild mit Namen |

**Was wir vom Aufbauspiel übernehmen:** sichtbares Wachstum in vielen kleinen Stufen (R10 Regel 15), eine lange Dachleiter (sieben Händlerränge), den Stolz, über den eigenen Hof zu blicken.

**Was wir ausdrücklich nicht übernehmen** – das sind die Mechaniken, die *Clash of Clans* und seine Nachfolger zu Bezahlspielen machen:

| Nicht im Spiel | Warum nicht | Was stattdessen |
|---|---|---|
| Angreifen anderer Spieler | Einzelspieler (V1); kein Gegner, der einem etwas wegnimmt | Rivale Nordkranz in der Geschichte, Wochenlage als freiwilliger Vergleich |
| Bauzeit in Echtzeit, Beschleunigen gegen Geld | Leitplanke: keine Wartezeit-gegen-Geld, kein Pay-to-win | Ausbau dauert Spieltage in Marktzeit und läuft parallel weiter, während man handelt |
| Ressourcen-Timer, Einsammeln | keine unendliche passive Geldquelle | Bestand kostet jeden Markttag Geld; Geld entsteht nur aus Verkäufen |
| Offline-Fortschritt, Tagesbelohnung fürs Einloggen | Leitplanke: keine Anmeldebelohnung, kein FOMO | Wiedereinstiegskarte zeigt, was offen ist (R10 Regel 26) |
| Zufallskisten, Glücksrad | Leitplanke | Zufall nur in Angebot und Lage, nie in der Belohnung (R10 Regel 24) |
| Skillbaum mit Punkten | Fertigkeit soll sich anfühlen wie gelernt, nicht wie gekauft | Meisterschaft aus der Arbeitshistorie; Rang verlangt drei verschiedene Nachweise (K3 9.1) |

**Ein Satz für die Steam-Seite (Vorschlag):** *„Übernimm den Hof deines Großvaters, lerne, was ein Gebrauchtwagen wirklich wert ist, und mach aus sieben Stellplätzen ein Haus mit Namen – ehrlich oder nicht."*

**Folge für das Godot-Grundgerüst.** Das Grundgerüst in `godot/` ist ein Hof-Modell ohne Kaufen, Verkaufen, Verhandeln und Einleitung (Inhaber: „sehr raw, keine genaue Einleitung"). Es zeigt also nur Ebene 3, und davon nur das Bild. Aus diesem Kapitel folgt die Bau-Reihenfolge für M1: **erst der Kreislauf von Tag 1** (Abschnitt 7.1, `pacing.json` Minute 0 bis 15), dann die Tagesphasen mit Abendabschluss, dann Tag 2 mit anderer Lage. Ebene 3 (Ausbau) kommt erst mit dem ersten Ausbauschritt in Minute 24 ins Spiel – nicht vorher.

---

## 3. Die drei Zeitskalen im Überblick

```
MINUTE   Handlung ─► Rückmeldung ─► nächste Entscheidung          (alle 10–30 s eine Entscheidung,
         z. B. Sichtprüfung ─► Befund am Reifen ─► weiter prüfen?   alle 2–3 min eine Fertigstellung)

TAG      MORGEN entscheiden ─► TAG umsetzen ─► ABEND verstehen      (10 min, Sonntag 4 min;
         Börse, Werkstattbrett   Kunden, Prüfen    5 Zahlen, 1 Vorschau,   Wechsel nur auf Bestätigung)
                                                   1 Privatentscheidung

WOCHE    So: Wochenabschluss · Wochenziel                           (64 min ≈ eine Sitzung)
MONAT    Monatsabschluss · Steuer · Entnahme · Ausbauplanung         (4,3 h)
QUARTAL  Umsatzrendite (Ziel ≈ 1 %, V8) · Quartalsziel mit neuer Regel (12,8 h)
JAHR     Jahresrückblick · Chronik · Spezialisierung                (51 h)

QUER     Zahltag alle 4 Spieltage (Marktmonat) · Kundenstrom je Spieltag · Hauptquest in 6 Akten
```

**Zeitmodell (`pacing.json` → `zeitmodell`).** Spieltag 10 Minuten (Bereich 3 bis 30, 03 Abschnitt 13), erster Tag 15 Minuten (03 O4), **Sonntag 4 Minuten** (FESTLEGUNG K6). Marktzeit Faktor 7 (Kanon). Die abgeleiteten Längen rechnet der Prüfer nach:

| Einheit | Spieltage | Minuten | Stunden | Herkunft |
|---|---|---|---|---|
| Spielwoche | 7 | 6 × 10 + 4 = **64** | 1,1 | ABGELEITET |
| Spielmonat | 28 | 256 | 4,3 | ABGELEITET |
| Quartal | 84 | 768 | 12,8 | ABGELEITET |
| Spieljahr | 336 | 3.072 | 51,2 | ABGELEITET |
| Marktmonat (Zahltag) | 4 | ≈ 40 | 0,7 | ABGELEITET aus 28 Markttagen / Faktor 7 |

**Warum der kurze Sonntag.** Der Kanon setzt den Sonntag als Ruhetag. Ein Ruhetag mit voller Länge wäre zehn Minuten ohne Kunden – genau der Leerlauf, den wir vermeiden. Als Vier-Minuten-Tag trägt er, was ohnehin zum Wochenende gehört: Wochenabschluss, Wochenziel, eine Privatentscheidung. Wer will, öffnet samstags nicht (Kanon `samstag_optional`) oder überspringt den Sonntag ganz.

---

## 4. Minute: die einzelne Handlung mit Rückmeldung

### 4.1 Die Kernkette

Die Grundschleife ist eine Kette aus benannten Handlungen. Jede Handlung endet mit einer **sichtbaren Folge** und öffnet die nächste Entscheidung. Reihenfolge und Kapitel:

| # | Handlung | Kapitel | Entscheidung darin | Kanon-Ereignis | Rückmeldung (03 §6) |
|---|---|---|---|---|---|
| 1 | Anzeige lesen | K9 | ansehen oder weiter? Warnzeichen erkennen? | `inserat_gesichtet`, `warnzeichen_im_inserat_erkannt` | Preislabel, Grenzpreis |
| 2 | Besichtigung, Sichtprüfung | K9 | weiter prüfen oder aufhören? | `sichtpruefung_durchgefuehrt`, `hinweis_erkannt` | Befund wird in die Baugruppe „geschrieben" |
| 3 | Eigene Schätzung, Einkaufsgrenze | K1 | Wert schätzen, bevor das Spiel ihn nennt | `wertschaetzung_abgegeben`, `einkaufsgrenze_berechnet` | Schätzung neben Marktwert |
| 4 | Einkaufsgespräch | K2 | Mangel ansprechen oder Preis drücken? | `argument_vorgebracht`, `stimmung_gewechselt` | Stimmungswort mit Pfeil |
| 5 | Kauf | K9 | zuschlagen oder ablehnen? | `fahrzeug_gekauft`, `kauf_abgelehnt` | Kasse zählt herunter, „gebunden" leuchtet |
| 6 | Werkstattauftrag | K10 | Notlösung, Standard, Neuteil? Fremdauftrag? | `teilequalitaet_gewaehlt`, `fremdwerkstatt_beauftragt` | Kosten und Dauer **vorher** |
| 7 | Aufbereitung | K10 | Paket keine, Basis, Standard, Premium | `aufbereitung_abgeschlossen` | Preiswirkung vorher |
| 8 | Auszeichnen | K1 | Preis gegen Marktspanne und Standzeit | `preisschild_gesetzt` | zwei Ebenen: Handelsspanne und „Bleibt übrig" |
| 9 | Kundengespräch | K2 | Fragen, Beleg, Zugabe statt Rabatt | `bedarf_ermittelt`, `einwand_behandelt` | Kunde nickt / verschränkt die Arme |
| 10 | Offenlegung | K2 | nennen und belegen oder schweigen | `mangel_offengelegt`, `mangel_verschwiegen` | – (bewusst ohne Effekt) |
| 11 | Inzahlungnahme | K2 | annehmen, zu welchem Wert, ablehnen | `inzahlungnahme_angeboten` | neuer Wagen in der Akte |
| 12 | Abschluss, Übergabe | K2 | Zusatzgeschäft anbieten oder nicht | `fahrzeug_verkauft`, `zusatzgeschaeft_angeboten` | Handschlag, Handelsspanne fliegt zur Kasse |
| 13 | Nachbetreuung | K2 | Reklamation: Kulanz, Reparatur, Ablehnung | `reklamation_bearbeitet` | ruhige Zeile mit Ursache |

Die Kette ist kein Pflichtweg. Man darf Schritte überspringen (ohne Prüfung kaufen, ohne Aufbereitung verkaufen) – und die Folge sehen. Das ist der Lernkern: **jede Abkürzung hat einen Preis, den das Spiel ausweist.**

### 4.2 Takt der Minute

| Regel | Wert | Herkunft |
|---|---|---|
| Höchstens Sekunden ohne Entscheidung | 30 | BELEGT als Gestaltungsregel R10 Regel 19 |
| Mikroentscheidung | alle 10 bis 20 s | K10 `tagesablauf_betrieb` |
| Kleine Fertigstellung | alle 2 bis 3 min | R10 Regel 19 |
| Besichtigung | 3 bis 6 min mit 4 bis 8 Entscheidungen | K9 `tempo` |
| Juice-Rangfolge | Verhandlung > Verkauf > Kauf > Reparatur > Erfolg > Pflicht | 03 Abschnitt 6, R10 Regel 21 |

**Was Rückmeldung nicht sein darf:** eine Spielwährung, die aufsteigt; eine Walze; ein „fast gewonnen". Die Zahl, die hochzählt, ist immer die echte Handelsspanne – und darunter, ruhig, steht, was nach Standkosten und Steuer bleibt (V8, 03 Abschnitt 6).

### 4.3 Abkürzung ab dem dritten Mal

Jede Handlung, die sich wiederholt, bekommt eine Abkürzung (R10 Regel 12): „Letzten Vorgang wiederholen" ab dem dritten gleichen Vorgang (Freischaltung `wiederholen`, Minute 21), Prüfroutine „Kurzrunde" ab zehn Besichtigungen (`pruefroutine_kurz`, Minute 87), Aufbereitungspakete statt Einzelschritte, Delegation ab dreimal Vormachen (K10 Stufe 4). **Abkürzungen ersetzen Klicks, nie Entscheidungen** (03 Abschnitt 8).

---

## 5. Tag: Morgen, Tag, Abend

Die drei Phasen stammen aus Kanon und R10 §H.2 und sind in 03 Abschnitt 5 als Oberfläche beschrieben. Dieses Kapitel legt fest, **welche Entscheidungen in welcher Phase liegen** und **wie viel Zeit jede bekommt**.

| Phase | Anteil | Auftrag | Entscheidungen (Auswahl, `pacing.json` → `tagesphasen`) | Ende |
|---|---|---|---|---|
| **Morgen** | 20 % (2 min) | entscheiden, womit der Tag verbracht wird | Angebot wählen (K9) · Bestand ordnen (K4) · Werkstattbrett (K10) · Auftrag annehmen (K4) · Tagesziel (K3) · Zahltag planen (K6) | auf Bestätigung |
| **Tag** | 65 % (6,5 min) | umsetzen, Kunden lesen | prüfen · verhandeln · Teilequalität · Preis · Kundengespräch · Inzahlungnahme · raffen oder parallel · Langsteher · Reklamation | auf Bestätigung, offene Punkte als Liste, nie als Sperre |
| **Abend** | 15 % (1,5 min) | verstehen, sich auf morgen freuen | Abend verbringen (K5) · weiter oder aufhören · Ausbau bestellen · Wochenziel (sonntags) · behalten oder verkaufen | auf Bestätigung, Autospeicherung |

**Prüfregel „keine Phase ohne Entscheidung".** Jede Phase hat schon am ersten Tag mindestens eine freigeschaltete Entscheidung: Morgen ab Minute 0:30 (Angebot wählen), Tag ab 1:30 (weiter prüfen), Abend ab 13:00 (Abend verbringen). Jede Phasen-Entscheidung meldet ein Kanon-Ereignis, das ihre Freischaltung auch liefert. `validate_pacing.py` prüft beides.

### 5.1 Ein Normaltag ab Woche 2 (Beispiel, Standardtempo)

| Uhr | Phase | Was passiert | Entscheidung |
|---|---|---|---|
| 0:00 | Morgen | Morgenbrief: Post, Marktbericht, heute fertig, wer etwas will, Tagesziel | Tagesziel annehmen oder abwählen |
| 0:30 | Morgen | Börse mit 5 bis 8 Angeboten, Werkstattbrett eine Taste entfernt | zwei Angebote zur Besichtigung, Buhnenreihenfolge |
| 2:00 | Tag | Besichtigung 1 (Kurzrunde in einem Klick, Funde einzeln) | kaufen, nachverhandeln, ablehnen |
| 4:00 | Tag | Kunde am Hof, Bedarf, Probefahrt, Einwand | Beleg, Zugabe, Abschlussfrage |
| 6:00 | Tag | Werkstatt meldet: Teil nicht lieferbar | Notlösung offenlegen, warten, Fremdauftrag |
| 7:00 | Tag | Zeitraffer bis Anfrage aus der Börse | antworten, Termin, liegen lassen |
| 8:30 | Abend | Fünf Zahlen, eine Vorschau, ein Ziel | Abend: arbeiten, ausruhen, jemanden treffen |
| 9:30 | Abend | Guter Ausstiegspunkt | weiter oder aufhören |

### 5.2 Was jeden Tag anders macht

Ein Tag darf sich nie wie der vorige anfühlen (R10 Regel 4 für die erste Stunde, danach als Ziel). Quellen der Abwechslung, alle ohne Glücksspiel:

1. **Angebote** aus dem Seed: andere Wagen, andere Verkäufertypen, andere Warnzeichen (K9).
2. **Kunden** nach Kundenstrom: Zahl und Mischung hängen an Ruf, Bestand, Lage, Saison und Presse (Abschnitt 11).
3. **Marktbewegung** mit benannter Ursache, am Vorabend angekündigt (K1 `marktursache_begonnen`).
4. **Fälligkeiten:** Werkstatt fertig, Gutachten zurück, Zahltag (alle vier Spieltage).
5. **Geschichte:** ein Brief, ein Anruf, eine Szene – höchstens eine je Tag im Morgenbrief.

---

## 6. Woche, Monat, Quartal, Jahr

Die längeren Rhythmen sind Abschlüsse mit **einer** Entscheidung, nicht Berichte (`pacing.json` → `rhythmen`). Jeder Rhythmus hat eine erste Freischaltung zum richtigen Kalendertag; der Prüfer verlangt, dass sie den Auslöser liefert und nicht vor dem Ende des ersten Rhythmus liegt.

| Rhythmus | Dauer | Auslöser | Inhalt | Entscheidung | Ausbau |
|---|---|---|---|---|---|
| **Woche** | 7 Spieltage, 64 min | `woche_abgeschlossen` (Sonntag) | Betriebsbilanz: Rohertrag gegen Ergebnis nach allen Kosten | Wochenziel (aus 8 im Katalog) oder keins | Ausbauschritte bis 1.000 € |
| **Monat** | 28 Spieltage, 4,3 h | `monat_abgeschlossen` | Monatsabschluss, Differenzbesteuerung je Verkauf (19/119 der Marge), Gewerbesteuer-Vorauszahlung | Inhaberentnahme knapp, üblich, großzügig; Rücklage | Reihen, Hebebühnen, Lager |
| **Quartal** | 84 Spieltage, 12,8 h | `quartal_abgeschlossen` | Umsatzrendite (Ziel rund 1 %, V8), Ertragsteuer | Quartalsziel mit einer **neuen Regel** (R9 M29) | Halle, Schauraum |
| **Jahr** | 336 Spieltage, 51 h | `spieljahr_abgeschlossen` | Jahresrückblick, Chronik, Bestleistungen | Spezialisierung, Entnahme | Zweigbetrieb |

**Warum die Woche die Hauptsitzung ist.** 64 Minuten sind eine Sitzung, wie sie Spieler nach Feierabend spielen. Die Woche endet mit einem Abschluss (Sonntag), einer Zahl, die man versteht (Betriebsbilanz), und einem Ziel für die nächste. Das ist der beste natürliche Ausstiegspunkt des Spiels – und zugleich der stärkste Grund, „noch den Montag" zu spielen, weil der Morgenbrief am Montag die erste Folge der neuen Wochenentscheidung zeigt.

**Die zwei Zahlen (V8) im Rhythmus.** Jeder Verkauf zeigt die Handelsspanne (10 bis 18 Prozent, das Erfolgserlebnis). Jeder Abend zeigt, was nach Standkosten und Steuer bleibt. Jede Woche zeigt die Betriebsbilanz nach Löhnen, Miete, Versicherung, Werbung. Das Quartal zeigt die Umsatzrendite – und sie soll **rund 1 Prozent** sein. Ein Quartal mit 1,2 Prozent ist ein gutes Quartal; das muss das Spiel so sagen. Beispiel nach V8 (Platzhalter):

| Ebene | Zahl je Fahrzeug (18.000 €) | Wo sichtbar |
|---|---|---|
| Handelsspanne | 2.700 € (15 %) | beim Verkauf, mit Juice |
| nach Differenzsteuer, Standkosten, Aufbereitung, Rücklage | ≈ 320 € | Abendabschluss |
| nach Anteil an Löhnen, Miete, Werbung, Versicherung | ≈ 180 € (1,0 %) | Woche, Monat, Quartal |

---

## 7. Die ersten zwei Stunden in 15-Minuten-Schritten

### 7.1 Anschluss an Kapitel 03

Minute 0 bis 15 ist in 03 Abschnitt 12 festgelegt (Tag 1, ein Kreislauf vom Angebot bis zum Abend). `pacing.json` führt diese Stufen als Anker mit Bedingung und gelieferten Ereignissen, damit die Prüfung der Reihenfolge lückenlos ist; inhaltlich gilt 03. Zwei Stellen macht K6 ausdrücklicher als 03, ohne sie zu ändern: die **eigene Schätzung** bei Minute 2:30 (K3 `erste_schaetzung` verlangt „Minute vier") und die **Offenlegung** als eigene Entscheidung bei 9:30 (in 03 Teil von „Beleg vorlegen").

### 7.2 Der Ablauf

Spieltage beim Standardtempo: Tag 1 0–15, Tag 2 15–25, Tag 3 25–35, Tag 4 35–45, Tag 5 45–55, Tag 6 (Samstag) 55–65, **Tag 7 (Sonntag) 65–69**, Tag 8 69–79, Tag 9 79–89, Tag 10 89–99, Tag 11 99–109, Tag 12 109–119.

| Abschnitt | Tage | Neue Elemente (Minute) | Neue Entscheidungen | Warum hier |
|---|---|---|---|---|
| **0–15** | 1 | nach 03: Börse, Sichtprüfung, Schätzung, Gespräch, Kauf, Teilequalität, Auszeichnen, Zeitraffer, Kunde, Offenlegung, **Inzahlungnahme (11:00)**, Verkauf, erstes Ziel (12:30), Abend (13:00), Ausstieg (14:30) | 13 | Ein vollständiger Kreislauf; jede Stufe genau ein neues Element (03) |
| **15–30** | 2–3 | Morgenbrief (15), **Bestandsaufnahme der vier geerbten Wagen** (16), **Historienlücke des eingetauschten Wagens** (18), Werkstattbrett mit Fremdauftrag bei Kessel (19:30), „Wiederholen" (21), **Behördenversteigerung mit Limit** (22), **erster Ausbau** (24) | 5 | Tag 2 beginnt mit einer anderen Lage; die Vorschau von Tag 1 wird eingelöst; erste Vergrößerung vor Minute 30 (R10 Regel 14) |
| **30–45** | 3–4 | **Fake-Inserat** (31), **Aufbereitungspaket** (33), **erster Nebenauftrag** aus der Post (36), **Marktbewegung** mit Ursache (41), **ehrlich oder still** – ein Mangel, den der Kunde nicht findet (43) | 5 | Betrugsfall und moralische Entscheidung (R10 Prüfliste 30–38); Nebenquest aus der Tagesstruktur, nicht aus einem Menü |
| **45–60** | 5–6 | **Aushilfe Jonas** halbtags (46), **Onlineanfrage** mit Reaktionszeit (51), **erster Zahltag** in der Liquiditätsvorschau (56), **Technikprüfung** als zweite Prüfstufe (59) | 4 | Pflichtarbeit wird delegierbar (R10 Regel 11), Aushilfe vor Minute 50 (K10); Geld bekommt einen Takt |
| **60–75** | 6–8 | **Zusatzgeschäft** im Abschluss (62), **Wochenabschluss** mit Betriebsbilanz am Sonntag (68:30), **Akt 2** mit der Entscheidung „Wagen vier" (70), **Tagesziel** aus dem Bestand (70:30) | 4 | Erste Woche schließt Kapitel 1; ab Woche 2 tragen Tages- und Wochenziele |
| **75–90** | 8–9 | **Langsteher** über 30 Markttage (76), **Walters Privatwagen** (80), **Gutachten** beauftragen (83), Prüfroutine „Kurzrunde" (87) | 3 | Standzeit wird zur Uhr (V8 Regel 1); erste Abkürzung im Einkauf nach zehn Besichtigungen |
| **90–105** | 10–11 | **Nachlass über Greta** (90), **HU-Vorbereitung** (95), **Kreditlinie** (100; nicht im Härtegrad „Jahr eins") | 3 | Privatleben öffnet eine Einkaufsquelle; Geld wird Hebel und Risiko |
| **105–120** | 11–12 | **Reklamation** (106), **zwei Interessenten** für einen Wagen (111), **behalten oder verkaufen** – das erste Albumfeld mit Gewicht (118) | 3 | Nachverkauf kommt ohne Akt 3 (K4 `ohne_geschichte_ueber`); Sammlung als Gegenkraft zum Kapital |

Vollständige Liste mit Bedingungen: `python3 tools/validate_pacing.py --plan`.

### 7.3 Warum spätestens bei Minute 12 bis 18 etwas Neues passiert

Der Inhaber hat in einer 17:46-Minuten-Aufnahme des Vorbilds zehn „nervt"-Marker gesetzt; **sieben liegen nach Minute 12** (R10 O.2). Die Ursache ist nicht bewiesen (**F1 offen**). Die Hypothese aus R10: Minute 0 bis 5 ist alles neu, Minute 5 bis 12 kommt die zweite Runde derselben Handlungen, und ab Minute 12 erkennt der Spieler, dass das Nächste dasselbe ist, nur größer, während der erste Ausbau noch weit ist.

Unsere Antwort setzt an drei gemessenen Schwächen an und gilt unabhängig von der Ursache:

| Schwäche (Beleg) | Was in Minute 11 bis 18 passiert |
|---|---|
| Ende der Neuheit (R10 O.2, Gegenmittel 1) | **Vier neue Entscheidungsarten im Fenster 12–18**: Abend verbringen (13:00), weiter oder aufhören (14:30), Bestandsaufnahme des Erbes (16:00), Historienlücke (18:00) – davor die Inzahlungnahme (11:00) |
| Ziel unerreichbar (R8, R10 Regel 9) | Erstes Ziel bei 12:30 mit Restweg „noch 1 Verkauf", Balken nicht bei null |
| Wiederholung ohne Wendung (R10 Regel 4) | Tag 2 beginnt **nicht** mit derselben Börse, sondern mit dem Erbe und dem eingetauschten Wagen von Tag 1 – die offene Schleife wird eingelöst |

Der Prüfer verlangt im Kipppunkt-Fenster mindestens **zwei** neue Entscheidungen in jedem Härtegrad (`abschnitte_erste_zwei_stunden.kipppunkt`). Gemessen wird im Prototyp mit `neue_entscheidungsart_eingefuehrt` (03): **Besteht, wenn der Median der Testspieler im Fenster 12 bis 18 mindestens zwei neue Entscheidungsarten sieht.**

### 7.4 Drei Abweichungen gegenüber der R10-Prüfliste

| R10 Prüfliste (späteste Zeit) | K6-Plan | Begründung |
|---|---|---|
| Erster Verkauf bis 18:00 | 12:00 | 03 hat ihn vorgezogen; K6 übernimmt |
| Erste Auktion – | 22:00, als **Behördenversteigerung** | 03 nennt „erste Auktion an Tag 2", K9 öffnet die Händlerauktion erst ab Kleinhändler; der Behördenverkauf ist laut K9 von Anfang an offen (feste Termine, schriftliches Gebot). Die Live-Auktion mit Rivale bleibt die neue Regel von Akt 4 |
| Erster Helfer bis 50:00 | 46:00 | K10 Delegationsstufe 2 |

---

## 8. Der Zielstapel

**Regel (R9 M28 und 6.5, `erfolge.json` → `ziele_tag_woche.regeln`).** Immer genau drei Ziele sichtbar – ein kurzes, ein mittleres, ein langes. Nie vier, nie null. Mindestens eines über 50 Prozent. Alle aus endlichen, handgeschriebenen Katalogen; die Auswahl wählt aus, sie erzeugt nie. Nach einem Rückschlag rückt bevorzugt ein kurzes Ziel nach. Jedes Ziel ist abwählbar und kommt dann frühestens nach sieben Spieltagen wieder (FESTLEGUNG K6). Keine Geldbelohnung.

| Platz | Horizont | Quellen (Pfad in den Daten) | Beispiel |
|---|---|---|---|
| **Kurz** | 1–3 Spieltage | `erfolge.ziele_tag_woche.tagesziele`, `quests.hauptquest.akte.aufgaben`, `quests.nebenquests` | „Noch 1 Verkauf bis ‚Zwei der geerbten Fahrzeuge verkaufen'" |
| **Mittel** | 4–21 Spieltage | Akte, Nebenquests, Wochenziele, Meisterschaftsstufen | „Akt 2: 2 von 4 Aufgaben geschafft" |
| **Lang** | ab 22 Spieltage | Händlerränge (Nachweise nach K3 9.1), Akte, Meisterschaftsstufen | „Kleinhändler: 2 von 3 Nachweisen" |

**Der Stapel in den ersten zwei Stunden** (`zielstapel.beispiele`, vom Prüfer gegen die Freischaltungen geprüft – kein Ziel steht im Stapel, bevor es freigeschaltet ist):

| Minute | Kurz | Mittel | Lang |
|---|---|---|---|
| 12:30 | `a1_zwei_verkaeufe` (1 von 2) | Akt 1 | Rang Kleinhändler |
| 30 | `a1_bestand` (3 von 4 geerbten Wagen geprüft) | Akt 1 | Rang Kleinhändler |
| 60 | `a1_erste_woche` | `nq_fake_inserate` | Rang Kleinhändler |
| 90 | `tz_ein_verkauf` | Akt 2 | Rang Kleinhändler |
| 120 | `tz_offenlegung` | `nq_nachlass_nachbarin` | Rang Kleinhändler |
| 600 | `wz_fuenf_verkaeufe` | Akt 5 (Wegwahl) | Rang Vertragspartner |

**Warum Tagesziele erst ab Tag 8.** In der ersten Woche sind die Aufgaben von Akt 1 die kurzen Ziele; ein zusätzliches Tagesziel wäre das vierte Ziel und verstieße gegen die Dreierregel. Ab Woche 2 sind die Aufgaben von Akt 2 länger, und das Tagesziel füllt den kurzen Platz.

**Was der Stapel nie tut:** ablaufen, bestrafen, sich selbst nachfüllen. Ein verfehltes Tagesziel ist einfach weg; das nächste kommt aus dem Bestand („steht kein Langsteher auf dem Hof, kommt das Langsteher-Ziel nicht", K3).

---

## 9. Haltekurven: wo Genre-Spiele ihre Spieler verlieren

Steam-Erfolgsquoten messen, wie viele Besitzer eine Stelle erreichen, nicht den Sog (R10 §G, Widerspruch W2). Sie sind trotzdem die beste verfügbare Landkarte der Verluststellen. Jede Stelle hat in `pacing.json` → `haltekurven` einen Befund mit Beleg, eine Gegenmaßnahme und einen Zielwert, der an einem Erfolg aus K3 gemessen wird. Der Prüfer verlangt, dass die Zielwerte nie steigen und höchstens 5 Punkte von der erwarteten Quote des Messerfolgs abweichen.

| Stelle | Minute | Genre-Befund (Beleg) | Unsere Gegenmaßnahme | Ziel | Messerfolg |
|---|---|---|---|---|---|
| Nie angefangen | 0–3 | häufigster Erfolg im Median 76,3 %, ein Viertel fängt nie an (R7 3.4) | Hof in < 30 s, erster Erfolg verlangt nur Hinsehen | 89 % | `hof_angetreten` |
| Zweite Runde | 5–12 | Waschen −74 % bis zur 10. Wiederholung; Halt 73–75 % (R10 O.2, R6) | keine Wiederholung ohne Wendung; Waschen ist Teil des Pakets | 71 % | `erster_verkauf` |
| **Kipppunkt** | 12–18 | 7 von 10 „nervt"-Markern nach Minute 12 (R10 O.2, F1) | Inzahlungnahme 11, Ziel 12:30, vier neue Entscheidungen bis 18 | 69 % | `erster_tagesabschluss` |
| Erste Vergrößerung | 18–30 | erste Vergrößerung zu spät: 3,1 / 18,6 % (R10 Regel 14) | achter Stellplatz für 180 € an Tag 2 | 66 % | `platz_acht` |
| Erste Stunde | 30–70 | Pflichtarbeit kostet am meisten (R10 Regel 11) | jede Viertelstunde neue Entscheidung, Aushilfe ab 46 | 56 % | `kapitel_eins` |
| Delegationswand | 70–300 | erster Mitarbeiter 3,1 % (K10 Befund 2) | fünf Delegationsstufen ab Tag 2 | 54 % | `nicht_mehr_allein` |
| Ende der Erstmal-Phase | 2–10 h | 17 Erstmal-Aktionen nach wenigen Stunden erledigt, danach glattes Wegsickern (R7 7.4, 7.6) | Akte 2–5 mit je neuer Regel, Ketten, Meisterschaft, Rang um Stunde 5 | 52 % | `vera_halm` |
| Zählleitern | 3–30 h | letzte Stufe: Median 23,9 % der ersten (R7 1.3) | höchstens 3 Stufen, ≤ 25 Wiederholungen, drei Nachweise je Rang | 32 % | `rang_fachhaendler` |
| Kampagnenende | 7–17 h | 4–30 % sehen ein Kampagnenende (R9 1.3) | sechs Akte, Wegwahl im fünften, jede Funktion auch ohne Geschichte | 22 % | `weggabelung` |
| Resteliste | 13–50 h | ab Erfolg 38/57 nur noch Nebensysteme (R7 7.4) | Quartalsziele mit neuer Regel, Wochenlage, eigene Ziele | 16 % | `epilog` |
| Endgame-Grind | 45–60 h | Inhaber: 72 % bei 62,8 h, 13 von 16 fehlenden sind Grind (R7 7.5) | kein reiner Wiederholungserfolg, Zweigbetrieb statt Zähler | 9 % | `zweiter_hof` |
| Spitze | ab 60 h | seltenster Erfolg guter Vorbilder im Median 4,4 % (R7 1.6) | Können und Ausdauer: zwei Jahre, fünf Zertifikate, Ruf > 70 | 3 % | `institution` |

**Lesart.** Die Kurve soll **Stufen** haben, nicht glatt fallen (R7 7.4: eine glatte Kurve ist der Fingerabdruck eines Spiels ohne Struktur). Stufen entstehen an Akt-Grenzen, Rangaufstiegen und Wochenabschlüssen – dort sollen Spieler kurz verweilen und weitermachen, statt gleichmäßig wegzusickern.

---

## 10. Leerlauf-Prüfung

**Frage:** In welcher Lage hat der Spieler nichts zu entscheiden? **Regel:** Jede solche Lage wird erkannt (neues Kanon-Ereignis `leerlauf_erkannt`) und bekommt nach höchstens 20 Sekunden (am Abend 15, beim Delegieren 30) ein Angebot, das eine **echte Entscheidung** ist. Warten allein ist nie die Lösung (`pacing.json` → `leerlaufregeln`; der Prüfer verlangt je Regel mindestens eine angebotene Freischaltung der Art „entscheidung").

| Lage | Phase | Was wir tun | Angebotene Entscheidungen |
|---|---|---|---|
| Alles ausgezeichnet, kein Kunde | Tag | Zeitraffer bis zum nächsten Ereignis, daneben ein neues Angebot | Börse, Zeitraffer, Onlineanfrage |
| Kasse leer, Bühne belegt | Tag | Liquiditätsvorschau mit drei Wegen | Zahltag planen, Werkstattbrett, Langsteher |
| Warten auf Gutachten, Teil, Fremdauftrag | Tag | Rückkehrzeit in Marktzeit, parallel einkaufen | Zeitraffer, Börse |
| Hof voll, Einkauf gesperrt | Morgen | kein Sperrfenster, sondern drei Wege | Langsteher, Ausbau |
| Sonntag, Hof zu | Abend | Vier-Minuten-Tag: Wochenabschluss, Privatleben | Wochenziel, Abend |
| Ruhiger Abend | Abend | Abschluss in einer Zeile | Abend, Ausstieg |
| Saisonflaute im Segment | Tag | Marktbericht nennt Ursache und Einkaufsfenster | Marktbewegung, Börse, HU-Vorbereitung |
| Alles delegiert | Tag | Chef-Entscheidungen bleiben beim Spieler; Delegation zurücknehmbar | Festanstellung, Zweigbetrieb, Wochenlage |
| Kein Ziel nach der Kampagne | Abend | Quartalsziel, Wochenlage, eigenes Ziel | Quartalsabschluss, Wochenlage, eigenes Ziel |

**Was nie delegierbar ist (gegen „alles delegiert"):** Offenlegung, Kredit, Einkäufe über dem Delegationsrahmen, Einstellungen und Kündigungen, Quest-Entscheidungen. Das sind die Entscheidungen, die den Charakter formen (Abschnitt 2); sie bleiben beim Spieler, auch im Spätspiel.

**Zielwert:** höchstens eine erkannte Leerlaufphase je Spieltag in den ersten zwei Stunden (Statistik `leerlaufphasen`, SCHÄTZUNG), Leerlaufanteil in den ersten 15 Minuten ≤ 25 % (R5 H3, 03 Abschnitt 13).

---

## 11. Liquidität und Kundenstrom als Taktgeber

Zwei Größen geben dem Tag seinen Rhythmus, ohne dass eine Uhr drängt: **Wann muss ich zahlen?** und **Wer kommt heute?** Beide sind Kanon-Schnittstellen, die diesem Kapitel gehören.

### 11.1 Liquidität (`liquiditaetsvorschau`)

| Regel | Wert | Herkunft |
|---|---|---|
| Zahltag | alle 4 Spieltage (1 Marktmonat) | ABGELEITET: K10/K1 rechnen Löhne, Miete, Raten je Marktmonat = 28 Markttage |
| Vorschau | 7 Spieltage, in der Kopfleiste „Kasse in sieben Tagen" | 03 Abschnitt 5.3 (Abendzahl 3) |
| Warnschwelle | Fixkosten eines Marktmonats | K1 `finanzierung.liquiditaetswarnschwelle_marktmonate` = 1,0 |
| Vorwarnung | Ruhig 8, Standard 5, Händler 3, Jahr eins 3 Spieltage | FESTLEGUNG K6 nach Kanon `haertegrade` |
| Verlustbedingung | Zahlungsunfähigkeit, nie fehlender Umsatz | Kanon, R2 §19 |

**Warum Liquidität taktet.** Jeder Wagen kostet jeden Markttag rund 18 bis 25 € (R1, K1 `standkosten`), also **125 bis 175 € je Spieltag**. Ein Hof mit sieben Wagen verbrennt so jeden Spieltag einen dreistelligen Betrag, auch wenn nichts passiert – und alle vier Spieltage kommt der Zahltag. Daraus entstehen die Entscheidungen des Morgens: kaufen oder Puffer halten, schneller drehen oder Preis halten, Kreditlinie ziehen oder nicht. **Standzeit ist der wichtigste Hebel, nicht der Aufschlag** (V8 Regel 1) – und die Liquiditätsvorschau ist der Ort, an dem der Spieler das täglich sieht.

**Fair, nie hinterhältig.** Jede Zahlung steht vorher in der Vorschau; eine Warnung kommt mindestens so viele Spieltage vorher, wie der Härtegrad sagt; die Warnung nennt immer Wege (`liquiditaetswarnung.vorschlaege`). Der Startkredit (38.000 €, `welt.json` / K4) wirkt im Standard als Zinsdruck ohne Frist (F11-Standard).

### 11.2 Kundenstrom (`kundenstrom`)

| Rang | Besucher je Spieltag | Herkunft |
|---|---|---|
| Hinterhof | 2–6 (Tag 1: genau einer) | Obergrenze K1 `exploitschutz.kundenstrom_deckel_je_spieltag`, Untergrenze SCHÄTZUNG |
| Kleinhändler | 4–10 | dito |
| Fachhändler | 7–16 | dito |
| Vertragspartner | 10–24 | dito |
| Spezialist | 14–32 | dito |
| Haus mit Namen | 18–42 | dito |
| Institution | 24–55 | dito |

**Treiber** (Kanon-Hinweis „nicht am Zufall allein"): Ruf bei Käufern, Zahl und Mischung des Bestands, Region, Saisonfaktor, Presseberichte, genutzte Verkaufskanäle. Zufall nur über den Seed und immer mit benannter Ursache.

**Kundenstrom und Hof passen zusammen.** Bei einer Zielstandzeit von 56 Markttagen (8 Spieltage, K1 `verkaufswahrscheinlichkeit`) verkauft ein Hof mit sieben Wagen rechnerisch knapp einen Wagen je Spieltag. Zwei bis sechs Besucher je Spieltag ergeben damit eine Abschlussquote von 15 bis 45 Prozent – genug, dass ein verlorener Kunde wehtut, und genug, dass jeder Tag eine Verkaufschance hat (ABGELEITET, zu kalibrieren mit K2).

---

## 12. Reputation auf den Kanon-Achsen

Ruf wirkt **nie auf Preise oder Marktwerte** (Leitplanke: gleiche Funktionen für alle), sondern auf **Zugang, Menge und Art der Begegnungen** (`pacing.json` → `reputation`, Schnittstelle `reputationswirkung`).

| Achse | Speist sich aus (Kanon) | Wirkung im Tageslauf | Sichtbar als |
|---|---|---|---|
| **Käufer** | Bewertungen, Offenlegung, Reklamationsverlauf, Empfehlungen | mehr und besser vorbereitete Besucher, mehr Wiederkäufe, weniger harte Einwände | Sterne, ein Satz im Abendabschluss |
| **Verkäufer** | faire Ankaufspreise, Zuverlässigkeit | Private rufen zuerst dich an: mehr Angebote, ehrlichere Antworten | „ruft zuerst dich an" in der Börse |
| **Branche** | Auktionsverhalten, Zahlungsmoral | Händlerkollegen, Insolvenzposten, Tipps zu Marktbewegungen | neue Kontakte im Telefonbuch |
| **Behörde** | Papiere, Bußgelder, Auflagen | schnellere Zulassung; bei schlechtem Ruf Betriebsprüfung (`nq_betriebspruefung`) | Zulassungsdauer im Auftragszettel |

**Rückschläge.** Rufverlust wirkt zwei- bis dreimal so stark wie Gewinn (R8, R10 Regel 6). Darum steht ein Rufverlust nie allein: Der Abendabschluss nennt die Ursache und einen erreichbaren Weg zurück. Kein Erfolg hängt an einer Rufschwelle (K3 9.3) – sonst pflegt der Spieler eine Zahl statt Kunden.

---

## 13. Zeitraffer und Pause

**Grundsatz: nie Warten ohne Entscheidung.** Was dauert (Werkstatt, Gutachten, Transport, Teilelieferung), läuft in Marktzeit parallel. Der Zeitraffer überbrückt nur Zeit, in der keine Entscheidung offen ist.

| Regel | Wert / Inhalt | Herkunft |
|---|---|---|
| Stufen | 2×, 4×, 8× | SCHÄTZUNG |
| Hält bei | Kunde erschienen, Anfrage, Werkstatt fertig, Teil nicht lieferbar, Gutachten zurück, Reklamation, Liquiditätswarnung, Anruf, Standtagsschwelle, Mitarbeiterfehler, Krankmeldung, Auftrag angeboten | `pacing.json` → `zeitraffer.haelt_bei_ereignissen` |
| Pause | in jeder Ansicht, friert Markt-, Werkstatt- und Privatzeit ein; alle Ansichten bleiben bedienbar | 03 Abschnitt 7 |
| Echtzeit-Warten | keines | R10 Regel 20 |
| Messung | `zeitraffer_gestartet`, `zeitraffer_angehalten` (neu), Statistik `zeitraffer_halte` | Abschnitt 17 |

**Warum das zählt.** Im Vorbild läuft etwa eine Spielminute je Echtsekunde, und Wartezeiten ohne Handlung gehören zu den zehn Sog-Zerstörern (R10 O.1). Hält der Zeitraffer an, steht die Entscheidung im Bild; hält er nicht an, weil nichts geschieht, greift eine Leerlaufregel (Abschnitt 10).

---

## 14. Frühspiel, Mittelspiel, Spätspiel

| | **Frühspiel** | **Mittelspiel** | **Spätspiel** |
|---|---|---|---|
| Ränge | Hinterhof | Kleinhändler, Fachhändler, Vertragspartner | Spezialist, Haus mit Namen, Institution |
| Stunden (Plan) | 0–5 | 5–45 | ab 45 |
| Spieltage | 1–30 | 30–300 | 300–800 |
| Bestand | 4–8 Wagen (7 Plätze + achter für 180 €) | 8–36 | 36 je Standort, bis drei Standorte |
| Hebebühnen | 1 | 1–3 | 3 je Standort |
| Personal | keins (Aushilfe, Fremdauftrag) | 1–4 | 4–15 |
| Akte | 1–3 | 4–6 | – (Quartalsziele, offene Fäden) |
| Kern | lernen, was ein Auto wirklich kostet | den Betrieb führen | ein Haus mit Namen |
| Typische neue Entscheidung | Teilequalität, Offenlegung, Inzahlungnahme | Auktionslimit, Einstellung, Wegwahl, Finanzierung | Spezialisierung, Hofleitung, eigene Regel |
| Taktgeber | Zahltag und Standzeit | Monatsabschluss, Personal, Quartal | Quartal, Jahr, Zweigbetriebe (nur kostendeckend) |

Herkunft: Ränge Kanon; Stellplätze und Hebebühnen K1 `fortschritt_referenz` und `betrieb.json` (strukturelle Werte, nicht die Gewinnzahlen, die V8 widersprechen); Stunden und Spieltage aus der Freischaltreihenfolge (Vorschlag K6).

### 14.1 Freischaltungen nach den ersten zwei Stunden

| Spieltag | Stunde (Plan) | Freischaltung | Rang danach |
|---|---|---|---|
| 18 | 2,7 | Akt 3: Vorgang Teichmann, Rivale | Hinterhof |
| 20 | 3,1 | Preiskampf mit Nordkranz | Hinterhof |
| 28 | 4,3 | erster Monatsabschluss | Hinterhof |
| 30 | 4,7 | **Rang Kleinhändler** (25 Verkäufe, Reklamationsquote < 20 %, ein Albumset) – **Mittelspiel** | Kleinhändler |
| 31 | 4,7 | Festanstellung (nicht in „Jahr eins") | Kleinhändler |
| 33 | 5,0 | Akt 4: Händlerauktion Lindhafen | Kleinhändler |
| 45 | 6,8 | Akt 5: Wegwahl | Kleinhändler |
| 55 | 8,5 | Zertifikat „Geprüftes Haus" | Kleinhändler |
| 62 | 9,6 | **Rang Fachhändler** | Fachhändler |
| 84–85 | 12,9 | erstes Quartal, Akt 6 | Fachhändler |
| 96–97 | 14,7 | Epilog: Wochenlage, eigenes Ziel | Fachhändler |
| 253 | 38,6 | **Rang Vertragspartner** (drei Quartale, frühestens nach Quartal 3) | Vertragspartner |
| 300 | 45,9 | **Rang Spezialist** – **Spätspiel**; Zweigbetrieb an Tag 302 | Spezialist |
| 336 | 51,3 | erster Jahresabschluss | Spezialist |
| 380 | 58,0 | **Rang Haus mit Namen** | Haus mit Namen |
| 673 | 102,6 | **Rang Institution** (zwei Spieljahre) | Institution |

**Tempo des ersten Aufstiegs.** K1 17.1 rechnet 174 Spieltage bis Kleinhändler, weil der Aufstieg dort an einem Eigenkapitalziel hängt und die Simulation zu hohe Margen zeigt. K3 9.1 verlangt drei Nachweise (25 Verkäufe, Reklamationsquote, ein Albumset); bei knapp einem Verkauf je Spieltag sind das rund 30 Spieltage. **K6 plant mit 30 Spieltagen** (Stunde 4,7) – die erste Haltekurven-Stufe „Ende der Erstmal-Phase" liegt genau dort. Das ist ein Vorschlag zur Abstimmung mit K1 und K8, keine Umentscheidung.

---

## 15. Schwierigkeitsgrade als Regelsätze

Die vier Härtegrade des Kanons werden zu Regelsätzen mit festen Feldern (`pacing.json` → `schwierigkeitsgrade`). Ein Härtegrad ändert **Fristen, Vorwarnung, Folgen und Gewichte** – nie die Preisformel, die Marktwerte oder die Rechnung der Kunden-KI.

| Regel | Ruhig | **Standard** | Händler | Jahr eins |
|---|---|---|---|---|
| Liquiditätswarnung vorher | 8 Spieltage | 5 | 3 | 3 |
| Zahlungsunfähigkeit | Sanierung, weiterspielen | Sanierung einmal je Spieljahr | Spielende mit Rückblick | Spielende mit Rückblick |
| Kredit | ja | ja | ja | **nein** |
| Kreditfrist mit Scheitern | nein | nein (Zinsdruck, F11) | ja | – |
| Festanstellung | ja | ja | ja | **nein** (Aushilfe erlaubt) |
| Reklamationsgewicht | 0,5 | 1,0 | 1,0 | 1,0 |
| Kundengeduld | 1,25 | 1,0 | 0,85 | 1,0 |
| Feste Startlage mit Seed | nein | nein | nein | **ja** |
| Erfolge möglich | ja | ja | ja | ja |

Alle Werte FESTLEGUNG K6 nach den Kurztexten im Kanon. Regeln:

1. **Kein Härtegrad sperrt Erfolge.** Ein Erfolg, der eine im Härtegrad gesperrte Funktion verlangt, ist dort eben nicht erreichbar – er wird aber nicht künstlich gesperrt.
2. **Wechsel jederzeit nach unten,** nach oben nur beim Spielbeginn (`haertegrad_gesetzt` mit `abweichungen`).
3. **Auch im härtesten Grad bleibt jede Viertelstunde der ersten zwei Stunden neu.** Der Prüfer rechnet die 15-Minuten-Abschnitte für jeden Härtegrad getrennt: Fällt in „Jahr eins" die Kreditlinie (Minute 100) weg, tragen Nachlass (90) und HU-Vorbereitung (95) den Abschnitt.
4. **Härte heißt nicht Hektik.** Kein Härtegrad verkürzt den Spieltag oder schaltet die Pause ab.

---

## 16. Widersprüche und offene Punkte

Alles hier ist gemeldet, nicht entschieden. Wo K6 einen Weg wählt, ist er umkehrbar.

| Nr | Widerspruch | Fundstellen | K6 baut | Wer entscheidet |
|---|---|---|---|---|
| W1 | **Margen über V8.** Simulation: 29,5 % Handelsspanne, 14,1 % Rohertrag, 3,32 % Umsatzrendite | K1 17.1, `preismodell.json` `fortschritt_referenz` | rechnet mit V8; übernimmt aus `fortschritt_referenz` nur Stellplätze, Hebebühnen, Personal | Kalibrierung K1 |
| W2 | **Erster Aufstieg** 174 Spieltage (K1) gegen 30 Spieltage (K3-Nachweise) | K1 17.1, K3 9.1 | 30 Spieltage | K1/K8, Playtest |
| W3 | **Zeitpunktklassen der Erfolge.** „Stunde 1–3 = erster Spielmonat", „Stunde 10–30 = erstes Spieljahr" | `erfolge.json` `zeitpunkte` | Monat endet bei 4,3 h, Jahr bei 51 h (Standardtempo) | K3 |
| W4 | **`nicht_mehr_allein`** (Stunde 1–3) gegen Festanstellung ab Kleinhändler | K3, K10 6 | Stunde 4,7; Prüfer meldet WARNUNG | K3 oder K10 |
| W5 | **`zweites_geschaeftsjahr`** (Stunde 30–60) ist frühestens bei Stunde 102 erreichbar | K3 | unverändert; Prüfer meldet WARNUNG | K3 |
| W6 | **Zweigbetrieb** ab Spezialist (K10/K1) gegen ab Haus mit Namen (K3 9.1) | K10 6, K1, K3 | ab Spezialist | K3/K10 |
| W7 | **Erste Auktion** an Tag 2 (03) gegen Händlerauktion ab Kleinhändler (K9) | 03 12, `inspektion.json` | Behördenversteigerung an Tag 2 | 03/K9 |
| W8 | **Akt 4** hat `rang_min hinterhof`, braucht aber die Händlerauktion (K9: Kleinhändler) | `quests.json`, `inspektion.json` | im Plan kommt der Rang vor Akt 4; fehlt er, braucht Akt 4 eine Gastkarte | K4/K9 |
| W9 | **Winterlager** in Spielzeit, Standkosten in Marktzeit | K1 12.4 | K6 berührt es nur über die Saisonflaute (Abschnitt 10); keine eigene Regel | K1 |
| W10 | **Tageslänge** Regler 5–20 (F4) gegen 3–30 (Kanon/03) | `ENTSCHEIDUNGEN-OFFEN.md` F4, 03 13 | 3–30 wie 03 | Inhaber (F4) |
| W11 | **Sonntag** als Vier-Minuten-Tag ist neu | Kanon `ruhetag` | FESTLEGUNG K6, abschaltbar | Inhaber |

**Offen für den Inhaber** (keine neue F-Frage, nur Hinweis): F1 bleibt der wichtigste Prüfpunkt für Abschnitt 7.3. Erklärt der Inhaber seine Marker anders als R10, ändert sich die Begründung, nicht der Plan – die vier neuen Entscheidungen im Fenster 12–18 schaden in keinem Fall.

---

## 17. Kanon-Ergänzungen

`daten/kanon_vorschlaege/k6_spielschleifen.json` – vor dem Anlegen gegen `kanon.json` und alle zwölf Vorschlagsdateien geprüft (auch die während der Arbeit neu erschienene `k8_sog.json`); `tools/kanon_check.py` läuft fehlerfrei.

| Ereignis | Bereich | Misst | Abschnitt |
|---|---|---|---|
| `zeitraffer_gestartet` | zeit | Nutzung des Zeitraffers je Phase | 13 |
| `zeitraffer_angehalten` | zeit | Halt wegen offener Entscheidung, mit auslösendem Ereignis | 13 |
| `leerlauf_erkannt` | meta | Lage ohne Entscheidung, Regel, angenommene Maßnahme | 10 |
| `spielabschnitt_erreicht` | zeit | Wechsel Früh-/Mittel-/Spätspiel, ausgelöst vom Rang | 14 |
| `liquiditaetsvorschau_geoeffnet` | finanzen | Vorschau geöffnet oder wegen Zahltag gezeigt | 11 |

| Statistik | Art | Aus |
|---|---|---|
| `zeitraffer_halte` | Zähler | `zeitraffer_angehalten` |
| `leerlaufphasen` | Zähler | `leerlauf_erkannt` |
| `liquiditaetsvorschauen_geoeffnet` | Zähler | `liquiditaetsvorschau_geoeffnet` |
| `hoechster_spielabschnitt` | Maximum (Bezug `stufe`) | `spielabschnitt_erreicht` |

Keine dieser IDs ist Bedingung eines Erfolgs; sie sind Messinstrumente für den Prototyp (M1), lokal gespeichert, Übermittlung nur nach Opt-in (F17-Standard).

---

## 18. Daten und Prüfung: was wirklich gelaufen ist

### 18.1 `daten/pacing.json`

| Teil | Inhalt |
|---|---|
| `zeitmodell` | Tageslängen, Phasenanteile, abgeleitete Minuten |
| `basis_ereignisse` | 21 Ereignisse, die ohne Freischaltung eintreten (Kalender, Spielstart, Messung) |
| `tagesphasen` | Morgen, Tag, Abend mit Tag-1-Fenstern und 21 Entscheidungen |
| `rhythmen` | Woche, Monat, Quartal, Jahr mit Auslöser, erster Freischaltung, Entscheidung |
| `freischaltungen` | 66 Einträge (54 Entscheidungen): Minute, Spieltag, Phase, Art, Bedingung nach `trigger_schema`, gelieferte Ereignisse, Voraussetzungen, Verweise auf Quests, Erfolge, Inspektion, Betrieb, Rang |
| `abschnitte_erste_zwei_stunden` | acht 15-Minuten-Abschnitte, Kipppunkt 12–18 |
| `zielstapel` | Regeln, drei Plätze mit Quellpfaden, sechs Beispiele |
| `haltekurven` | zwölf Stellen mit Beleg, Gegenmaßnahme, Zielwert, Messerfolg |
| `taktgeber` | Liquidität und Kundenstrom |
| `reputation` | vier Achsen |
| `zeitraffer`, `leerlaufregeln` | Halteereignisse, neun Lagen |
| `spielabschnitte`, `schwierigkeitsgrade` | drei Abschnitte, vier Regelsätze |
| `offene_punkte` | die Widersprüche aus Abschnitt 16 in Kurzform |

### 18.2 Was `tools/validate_pacing.py` prüft

1. UTF-8 mit LF, gültiges JSON, Kopf, Regelversion wie im Kanon.
2. Zeitmodell: Woche, Monat, Quartal, Jahr nachgerechnet; jeder Spieltag und jede Phase folgen aus der Minute.
3. Alle Verweise gegen Kanon (Ereignisse, Statistiken, Ränge, Härtegrade, Achsen, Schnittstellen), gegen `quests.json`, `erfolge.json`, `inspektion.json`, `betrieb.json`, `preismodell.json`.
4. Jede Bedingung mit `kanon_lib.pruefe_trigger`; auch die Freischaltbedingungen der verwiesenen Quests.
5. **Keine Freischaltung vor ihrer Voraussetzung:** genannte Voraussetzungen liegen davor; jedes Ereignis einer Bedingung (auch über die Quellereignisse einer Statistik) ist Basisereignis oder wird von einer **anderen, früheren** Freischaltung geliefert; Quest-Freischaltungen und Erfolgsbedingungen sind zum geplanten Zeitpunkt erfüllbar; kein Quest vor seinem `rang_min`; Ränge steigen nur um eine Stufe; die sechs Akte kommen genau einmal und in Reihenfolge; jeder Weg „ohne Geschichte" (K4) wird irgendwann geliefert.
6. **Jeder 15-Minuten-Abschnitt** der ersten zwei Stunden hat mindestens eine neue Entscheidung – **je Härtegrad**; der Kipppunkt mindestens zwei.
7. **Keine Phase ohne Entscheidung:** jede Tagesphase am ersten Tag, jeder Rhythmus, jede Leerlaufregel.
8. Zielstapel, Haltekurven, Taktgeber (K1-Deckel, Zahltag), Reputation, Zeitraffer (≤ 30 s), Spielabschnitte (alle Ränge und Akte in Reihenfolge), Schwierigkeitsgrade (Kredit und Festanstellung nicht in „Jahr eins").

Erfolge, die im K6-Plan später liegen als ihre Zeitpunktklasse in K3, meldet der Prüfer als **WARNUNG** (W4, W5) – das ist Absicht: der Widerspruch gehört K3/K10, nicht diesem Prüfer.

### 18.3 Ergebnisse (2026-11-28, wirklich ausgeführt)

```
$ python3 tools/validate_pacing.py
WARNUNG (2):
  WARNUNG  freischaltungen.festanstellung     Erfolg 'nicht_mehr_allein' liegt in K3 bei 'stunde_1_3'
                                              (bis Minute 180), im K6-Plan erst bei Minute 282.
  WARNUNG  freischaltungen.rang_institution   Erfolg 'zweites_geschaeftsjahr' liegt in K3 bei 'stunde_30_60'
                                              (bis Minute 3600), im K6-Plan erst bei Minute 6158.
HINWEIS (2):
  HINWEIS  freischaltungen   66 Freischaltungen, davon 54 Entscheidungen; 216 Ereignisse geliefert, 21 Basisereignisse.
  HINWEIS  kipppunkt         neu im Kipppunkt: abendentscheidung, guter_ausstieg, bestandsaufnahme, historienluecke
IN ORDNUNG: 0 Fehler, 2 Warnungen, 2 Hinweise (daten/pacing.json).

$ python3 tools/test_validate_pacing.py
Ran 60 tests ... OK
```

Die 60 Tests prüfen die echten Daten (keine Fehler, jeder Abschnitt neu, Kipppunkt, Inzahlungnahme vor Minute 12, Ausbau vor Minute 30, Aushilfe vor Minute 50) und lassen jede Prüfung an einem absichtlich kaputten Datensatz anschlagen (Voraussetzung zu spät, Ereignis noch nicht geliefert, eigene Lieferung als eigene Bedingung, Echtzeitfenster, Quest vor Rang, Rangsprung, Akte vertauscht, Abschnitt ohne Entscheidung je Härtegrad, Phase ohne Entscheidung, Leerlauf ohne Angebot, Kundenstrom über dem K1-Deckel, Kredit in „Jahr eins" und weitere). `tools/kanon_check.py` meldet `IN ORDNUNG: keine Fehler gefunden.`, `tools/validate_daten.py` meldet `IN ORDNUNG: 0 Fehler, 52 Warnungen, 3 Hinweise (27 Dateien geprueft, 2 geplante Dateien fehlen noch)`; keine Warnung betrifft `pacing.json` oder `k6_spielschleifen.json`. Die Gesamtsuite `python3 -m unittest discover -s . -t .` in `tools/` lief mit 1.170 Tests und **einem** Fehlschlag, der nicht aus K6 stammt: `test_jede_landkartendatei_steht_in_04a` findet die während dieser Arbeit von K8 angelegte `sog.json` nicht in `04a-Datenformate.md` (K6 ändert 04a nicht).

---

## 19. Quellen

| Kürzel | Datei | Benutzt für |
|---|---|---|
| R5 | `docs/recherche/R5-Engagement-und-Ethik.md` | Leerlaufziel ≤ 25 % (H3), Informationsflut (H2) |
| R6 | `docs/recherche/R6-Wettbewerber-und-Schwaechen.md` | Haltequote 73–75 % vom ersten zum zehnten Durchlauf |
| R7 | `docs/recherche/R7-Erfolgsquoten-Benchmark.md` | Haltekurven: 3.4, 7.4 bis 7.6, Abschnitt 1 |
| R8 | `docs/recherche/R8-Psychologie-Erfolgssog.md` | Rückschläge 2–3× stärker, Restweg-Beschriftung, Wiederaufnahme statt Zeigarnik |
| R9 | `docs/recherche/R9-Mechanikenkatalog-Fortschritt-Meisterschaft.md` | Zielstapel M28, M29, M31, 6.5; Kampagnenende 1.3 |
| R10 | `docs/recherche/R10-Noch-ein-Tag-Muster-und-Feedback.md` | Tagesphasen H.2, Kipppunkt O.2, Regeln Q, Prüfliste R |
| 03 | `docs/kapitel/03-Bedienkonzept.md` | Minute 0–15, Tagesablauf in der Oberfläche, Tempo |
| K1–K10 | `docs/kapitel/` und `daten/` | Handlungen, Zahlen, Quests, Erfolge, Ausbau |
| V8 | `docs/INHABER-VORGABEN.md` | zwei Zahlen, Handelsspanne, Umsatzrendite |
