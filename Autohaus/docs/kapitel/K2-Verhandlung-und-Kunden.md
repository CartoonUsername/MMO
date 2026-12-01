# K2 – Verkauf, Verhandlung und Kunden

**Status:** Vorschlag (Claude). Nichts in diesem Kapitel ist vom Projektinhaber bestätigt außer den Vorgaben V1 bis V9, auf denen es steht. Alle Zahlen sind **Platzhalter**; jede trägt in `daten/verhandlung.json` ein Feld `herkunft`, `begruendung` oder `_quelle`, das sagt, ob sie belegt (mit Quelle und Belegstufe aus R11/R12) oder Schätzung ist.
**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` (K2 war bisher kein freigegebener Stand und hat keine Golden Vectors; die Korrekturen dieses Laufs stehen in Abschnitt 14).
**Dateien:** `daten/verhandlung.json` (Regeln und Kataloge) · `tools/verhandlungssim.py` (1.000 Gespräche mit festem Seed) · `tools/test_verhandlungssim.py` (39 Tests) · `daten/kanon_vorschlaege/k2_verhandlung_kunden.json` (26 Ereignisse, 36 Statistiken).
**Bezüge:** Preise, Untergrenze und Grundwert der Zahlungsbereitschaft kommen aus K1 (`daten/preismodell.json`, `tools/preissim.py`) und werden hier **nicht** neu erfunden. Belege und Prüfstufen kommen aus K9, Reparatur, Notlösung und Werkstattkapazität aus K10, Nachweise und Sammlungen aus K3. Die Kapitel 03 (Bedienkonzept) und 04 (Architektur) lagen bei Abschluss dieses Kapitels noch nicht vor; die Oberfläche ist darum nur so weit beschrieben, wie die Regeln sie verlangen.

> **Vorgabe V9 in einem Satz:** Verkaufen und Verhandeln müssen deutlich realistischer sein als in den Vorbildern – kein Schieberegler, kein Ja/Nein-Rätsel, sondern ein nachvollziehbares Gespräch mit echten Einwänden, Belegen, Zugeständnissen, Inzahlungnahme, Finanzierung, Abschluss und Nachbetreuung.

---

## 1. Worum es geht – und die fünf Befunde, die alles festlegen

Das Verkaufsgespräch ist die Tätigkeit, die der Spieler am häufigsten wiederholt. Sie muss nach 20 Stunden noch tragen. Fünf Befunde aus R12 (eigene Steam-Primärdaten, Belegstufe A, wo nicht anders vermerkt) legen fest, wie:

| Nr | Befund | Zahl | Folgerung für K2 |
|---|---|---|---|
| B1 | Verhandeln ist die haltbarste Tätigkeit des Genres | *Car For Sale Simulator*: `bargain` 65,8 % Verbleib bis zur letzten Stufe, `sellcar` nur 34,7 % (R12 1.8) | Das Gespräch ist der Kern, nicht ein Hindernis vor dem Verkauf |
| B2 | Ein Spiel, dessen Kern **ausschließlich** Feilschen ist, bringt mehr Spieler zum ersten Verkauf | *Pawnbroker Simulator* 93,3 % gegen 82,4 % beim Vorbild (R12 1.6; Höhe wegen kleiner Käuferschaft unsicher, Richtung belastbar) | Zielwert P1: mindestens 92 % schließen das erste geführte Gespräch ab |
| B3 | Der Schieberegler ist der falsche Weg | *Winkeltje*: Spieler „konnten nicht herausfinden, wie die Mechanik funktioniert“, höchster Erfolg nur 53,4 % (R12 1.4) | **Kein freier Regler.** Jede Preisbewegung braucht einen benannten Grund |
| B4 | Formal richtig, am Ende gewürfelt, gilt als zufällig | *Bannerlord*: „komplett ZUFÄLLIG“ (R12 1.10, Spielerstimmen Stufe C) | **Deterministische Schwelle statt Würfel.** Dann bringt auch Speicherstand-Laden nichts |
| B5 | Die wichtigste Einzelübernahme ist eine Liste von Gründen | *Disco Elysium* listet jeden Modifikator mit Herkunft (R12 1.11) | Jeder Euro Zahlungsbereitschaft hat eine benannte Herkunft: Serviceheft +600, frische HU +250, Unfall im Gutachten −900 |

Daraus folgen die Leitsätze dieses Kapitels:

1. **Die Zahlungsbereitschaft ist eine offene Rechnung**, keine verborgene Zufallszahl. Nach dem Abschluss sieht der Spieler jeden Posten, vorher kann er die meisten erraten (Abschnitt 2).
2. **Der Kunde unterschreibt genau dann, wenn drei Bedingungen gleichzeitig erfüllt sind:** Preis höchstens Zahlungsbereitschaft, kein harter Einwand offen, Vertrauen mindestens auf seiner Schwelle. Fehlt eine, nennt er genau diese (Abschnitt 3.2).
3. **Jeder Einwand hat mindestens drei Antworten**, darunter mindestens zwei gute und eine schlechte – meist aus verschiedenen Wegen: Beleg, Zugeständnis, Bedingung, Frage oder Preis (Abschnitt 3.4).
4. **Ein Euro Nachlass ist ein Euro weg, ein Euro Zugabe ist 1,4 bis 1,8 Euro wert.** Darum steht der Nachlass am Rand, nicht in der Mitte (Abschnitt 6.3).
5. **Nicht-Verkaufen ist ein Zug**, kein Scheitern – unter der Untergrenze ist ein Verkauf eine Spende (Abschnitt 6.4).
6. **Kein Betrugsweg ist früher oder leichter als sein ehrlicher Gegenpart** (R3 Abschnitt 7 Nr. 11), und die Grauzone kostet im Mittel mehr, als sie bringt (Abschnitt 7).
7. **Der Seed bestimmt, wer kommt und was er mitbringt – nie, wie ein Argument ausgeht** (Abschnitt 11).

Die Simulation zeigt, dass das trägt: Auf denselben 1.000 Gesprächslagen erzielt das Lehrbuchvorgehen **1.482 €** Deckungsbeitrag je Gespräch, blindes Zustimmen **492 €**, der Schnellverkauf **70 €** (Abschnitt 13). Gutes Spiel ist rund dreimal so viel wert wie gedankenloses – und das ohne einen einzigen Würfel.

---

## 2. (a) Die Zahlungsbereitschaft als offene Rechnung

### 2.1 Die Formel

```
zb_aktuell = zb_grund                                   (K1: preismodell.zahlungsbereitschaft)
           + Σ Zuschläge und Abzüge des Fahrzeugs        (benannte Posten, Abschnitt 2.3)
           − Σ offene Einwandabzüge × Restanteil          (bis der Einwand behandelt ist)
           − Σ Restabzüge geschlossener Einwände          (was eine ehrliche Antwort nicht wegnimmt)
           + Zugabenwirkung über den zurückgewonnenen Abzug hinaus
           + Finanzierungsluft                            (nur wenn das Budget bindet)
           + Stimmungsaufschlag                           (0, 2 oder 4 Prozent von zb_grund)
```

**`zb_grund` kommt aus K1**, Funktion `preissim.zahlungsbereitschaft(kundentyp, fahrzeug, tag, budget, passung)`: Marktwert × (1 + Kundentypaufschlag + Passungsbonus bis 10 % + Vertrauensbonus bis 6 %), gedeckelt durch das Budget. K2 legt darauf die benannten Posten. Der Kundentyp-Aufschlag des Preismodells (zum Beispiel Schnäppchenjäger −8 %, Oldtimersammler +9 %, Exporthändler −22 %) und der Faktorbereich in `verhandlung.json kundentypen.zahlungsbereitschaft_faktor_bereich` beschreiben dieselbe Sache aus zwei Richtungen: der Bereich ist die Spanne, in der die fertige Rechnung für diesen Typ landen soll, der Aufschlag ist der Teil, den K1 schon setzt. Die Abbildung der Kanon-IDs auf die Schlüssel von K1 steht in `preismodell_kundentyp_schluessel` (zwei weichen ab: `pflegedienst` → `pflege_lieferdienst`, `haendler_konkurrent` → `haendlerkollege`).

### 2.2 Die Untergrenze und die Spanne

```
untergrenze = einkaufspreis + 1,19 × (reparatur + aufbereitung + gewährleistungsrücklage + 30 % des Zielrohertrags)
spanne      = zb_grund + Σ Posten − untergrenze
```

Der Faktor 1,19 ist der Steuerhebel der Differenzbesteuerung (19/119 der Marge, K1 `steuern.faktor_in_der_marge`). **Die bisher angefallenen Standkosten stehen bewusst nicht darin.** Sie sind versunken und kommen zu keinem Preis zurück; wer sie einrechnet, hält einen Preis, den der Markt nicht mehr zahlt, und zahlt dafür jeden weiteren Tag. Die Standzeit frisst den Deckungsbeitrag, nicht die Untergrenze – und genau das ist die Lehre aus V8. Im Spiel stehen beide Zahlen nebeneinander auf der Fahrzeugkarte.

Für Händlerkunden (`haendler_konkurrent`, `exporthaendler`) gilt eine eigene Untergrenze, weil das Geschäft unter Unternehmern ohne Gewährleistungsrücklage und ohne Mindestrohertrag läuft: die bessere von zwei Alternativen, nämlich das jederzeit verfügbare Großhandelsgebot (Marktwert × 0,82 − 150 €, K1 `grosshandel`) und – solange das Fahrzeug unter 60 Markttagen im Bestand ist – die Kostendeckung. Ab Markttag 60 zählt nur noch das Großhandelsgebot (Vorschlag Claude).

### 2.3 Die benannten Posten

29 Posten, jeder mit Sichtbarkeit vor dem Abschluss. **sichtbar** heißt: steht auf der Fahrzeugkarte und im Inserat (der Spieler kann ihn sicher einrechnen). **erkennbar** heißt: der Spieler kann ihn erschließen, wenn er die richtige Frage stellt oder die richtige Prüfstufe gemacht hat (Halteranzahl gegen Erwartung, Nachlackierung nach Lackmessung, Passung nach Bedarfsermittlung). **verborgen** heißt: erst nach dem Abschluss sichtbar – davon gibt es genau einen, und er betrifft nur den, der täuscht.

| Posten (`id`) | Betrag | Vor dem Abschluss | Herkunft (gekürzt) |
|---|---|---|---|
| Serviceheft lueckenlos (`serviceheft_lueckenlos`) | +600 € | sichtbar | Platzhalter (Schaetzung Claude) nach dem Beispiel in R12 Abschnitt 1.11; belegt ist nur, dass das FEHLEN hinweispflichtig ist (R11 Quelle 30) |
| Frische HU (`hu_frisch`) | +250 € | sichtbar | Platzhalter nach R12 Abschnitt 1.11; HU-Kosten 163 Euro belegt (R2 Abschnitt 6), der Kundenwert ist Schaetzung |
| Ein Halter weniger als erwartet (`ein_halter_weniger_als_erwartet`) | +150 € | erkennbar | Platzhalter nach R12 Abschnitt 1.11. |
| Gutachten liegt vor (`gutachten_liegt_vor`) | +2,0 % der ZB | sichtbar | belegt als Richtung (Gutachten als Verkaufsargument, R2 Abschnitt 8 und 14); Hoehe aus preismodell.zahlungsbereitschaft.vertrauensbonus.gutachten_vorhanden |
| Alle Maengel offengelegt (`volle_offenlegung`) | +2,0 % der ZB | sichtbar | preismodell.zahlungsbereitschaft.vertrauensbonus.vollstaendige_offenlegung (Schaetzung); Richtung belegt ueber R2 Abschnitt 14 |
| Garantie enthalten (`garantie_enthalten`) | +2,0 % der ZB | sichtbar | preismodell.zahlungsbereitschaft.vertrauensbonus.garantie_enthalten; Garantieprodukt 150 bis 600 Euro Erloes (R1 Q28, R2 Abschnitt 3) |
| Winterradsatz dabei (`winterradsatz_dabei`) | +520 € | sichtbar | belegter Kundenwert 500 bis 1.000 Euro (R11 Quelle 37, Stufe C); wir nehmen den unteren Rand |
| Zweiter Schluessel vorhanden (`zweiter_schluessel`) | +80 € | erkennbar | Schaetzung (Claude): keine Quelle. |
| Passt genau zum Wunsch (`passung_wunschliste`) | +10,0 % der ZB | erkennbar | preismodell.zahlungsbereitschaft.passungsbonus_deckel = 0,10. |
| Ruf des Hauses (`ruf_des_hauses`) | +3,0 % der ZB | sichtbar | preismodell.verkaufswahrscheinlichkeit.reputationsfaktor_grenzen (0,85 bis 1,15) als Anker; hier auf die Zahlungsbereitschaft uebertragen, gedeckelt bei 3 Prozent (Schaetzung), damit Reputation den Markt nicht ersetzt |
| Stammkunde (`stammkundenbindung`) | +2,5 % der ZB | sichtbar | Schaetzung (Claude): belegt ist nur, dass Empfehlung und Wiederkauf eigene Kanaele sind (Kanon verkaufskanaele) |
| Zugewandte Stimmung (`zugewandte_stimmung`) | +2,0 % der ZB | sichtbar | eigene Gestaltung (Abschnitt stimmungsstufen); belegt ist nur, dass Lesbarkeit der Gegenseite der Kern ist (R12 Abschnitt 2.1) |
| Unfall im Gutachten (`unfall_im_gutachten`) | −900 € | erkennbar | Platzhalter nach R12 Abschnitt 1.11; belegt: Schaden ueber Bagatellniveau macht das Fahrzeug zum Unfallwagen und ist ein nicht behebbarer Sachmangel (R2 Abschnitt 2, Stufe A) |
| Verschwiegener Unfall aufgedeckt (`unfall_verschwiegen_aufgedeckt`) | −15,0 % der ZB | verborgen | preismodell.zahlungsbereitschaft.vertrauensbonus.verschweigen_aufgedeckt = -0,15 |
| Winterreifen fehlen (`winterreifen_fehlen`) | −200 € | sichtbar | Gegenstueck zum belegten Zugabewert (R11 Quelle 37); Hoehe Schaetzung |
| Luecke in der Historie (`historienluecke`) | −350 € | erkennbar | KONZEPT Abschnitt 6.1; Hoehe Schaetzung (Claude), keine Quelle beziffert Historienluecken |
| Mehr Vorbesitzer als erwartet (`vorbesitzer_ueber_erwartung`) | −150 € | sichtbar | R11 Einwand E12 (Nachfragepunkt belegt, Stufe B); Hoehe Schaetzung und absichtlich klein, weil R1 Abschnitt 5.7 keinen Wertbeleg findet |
| HU laeuft in unter sechs Monaten ab (`hu_laeuft_bald_ab`) | −180 € | sichtbar | R2 Abschnitt 20.1 (Preisabschlag ohne frische HU); Hoehe Schaetzung, aber kleiner als die HU-Kosten von 163 Euro plus erwartete Nachbesserung 280 Euro |
| Reifen unter drei Millimeter (`reifen_unter_drei_mm`) | −280 € | sichtbar | Schaetzung (Claude): keine Quelle. |
| Nachlackierung messbar (`nachlackierung_gemessen`) | −420 € | erkennbar | R11 Einwand E9 und Typ K6 (Enthusiast erkennt Nachlackierung); Hoehe Schaetzung |
| Scheckheft fehlt (`scheckheft_fehlt_abzug`) | −480 € | sichtbar | R11 Einwand E10: Fehlen ist beim Haendler hinweispflichtig, sonst Mangel (Quelle 30, Stufe C); Hoehe Schaetzung, kleiner als der Zuschlag fuer das lueckenlose Heft |
| Gewaehrleistung auf ein Jahr verkuerzt (`gewaehrleistung_verkuerzt`) | −1,0 % der ZB | sichtbar | preismodell.zahlungsbereitschaft.vertrauensbonus.gewaehrleistung_verkuerzt = -0,01; Verkuerzung nur mit Hinweis und gesonderter Vereinbarung (R2 Abschnitt 2, Widerspruch W1) |
| Notloesung erkennbar (`notloesung_sichtbar`) | −300 € | erkennbar | Kanon-Ereignis notloesung_eingebaut (offenlegungspflichtig); Hoehe Schaetzung. |
| Zweiter Besuch ohne Abschluss (`zweiter_besuch_ohne_abschluss`) | −1,0 % der ZB | sichtbar | R12 Abschnitt 2.3: ein geplatztes Gespraech ist ein Eintrag in der Kundenhistorie, der Kunde kommt mit Erinnerung wieder |
| Unbeliebte Farbe (`farbe_unbeliebt`) | −150 € | sichtbar | Schaetzung (Claude). |
| Raucherfahrzeug (`raucherfahrzeug`) | −250 € | erkennbar | Schaetzung (Claude): keine Quelle. |
| Import ohne COC-Papier (`import_ohne_coc`) | −400 € | sichtbar | R2 Abschnitt 12: Pruefkosten ohne COC 200 bis 500 Euro gegen 100 bis 200 Euro mit COC; preismodell nebenkosten.import_pruefkosten_ohne_coc_eur = 350 |
| Lange Standzeit als Hebel des Kunden (`standzeit_als_hebel`) | +0,0 % der ZB | sichtbar | belegt: steht ein Fahrzeug laenger, ist mehr drin (R11 Quelle 18, Stufe C); Staffelung aus preismodell nachlass.zuschlag_standtage (1,5 / 3,0 / 5,0 Prozent bei 30 / 60 / 90 Tagen) |
| Frisch eingestellt (`frisch_eingestellt`) | −2,0 % der ZB | sichtbar | belegt: bei frisch eingestellten Fahrzeugen ist der Listenpreis relativ wenig verhandelbar (R11 Quelle 25, Forum, Stufe C) |

**Skalierung mit dem Fahrzeugwert (Vorschlag Claude, ergänzt in diesem Lauf):** Die festen Euro-Beträge gelten für ein Fahrzeug mit 12.000 € Zahlungsbereitschaft und werden sonst mit `zb_grund / 12.000` skaliert, begrenzt auf 0,25 bis 1,6. Ohne diese Regel fiel die Zahlungsbereitschaft eines 1.700-€-Kleinwagens mit fehlendem Scheckheft, Unfall und Nachlackierung rechnerisch auf 233 € – ein fehlendes Scheckheft kostet beim Kleinwagen eben nicht 480 €. Der **eigene Aufwand** für Zugaben wird nicht skaliert: eine HU kostet bei jedem Auto 163 €. Der Referenzwert liegt nahe am Median der simulierten Verkaufspreise (12.700 €).

### 2.4 Was der Spieler vorher sieht, was er errät, was er nachher erfährt

| Zeitpunkt | Was sichtbar ist | Wie der Spieler es nutzt |
|---|---|---|
| Vor dem Gespräch | Fahrzeugkarte mit allen **sichtbaren** Posten, Preislabel, Standtage, Untergrenze | Er rechnet die Hälfte der Liste schon im Kopf |
| Nach dem Blick auf den Kunden | Kanal (Abschnitt 5), zwei Erkennungsmerkmale, Stimmung als Körpersprache (`stimmungsstufen`: verschränkte Arme bis „fragt nach dem Übergabetermin“) | Typ vermuten, Leitfeld vermuten (Preis, Rate oder Zeitpunkt) |
| Nach der Bedarfsermittlung | Typ, Leitfeld und bis zu zwei **erkennbare** Posten (zum Beispiel Passung zum Wunsch) | Er schätzt die Zahlungsbereitschaft – diese Schätzung ist die Meisterschaftsmessung (Abschnitt 10) |
| Im Gespräch | Jede Antwort zeigt ihre Wirkung als Satz („Der Abzug für den Unfall ist zur Hälfte weg“), nie als Balken | Er sieht, welcher Zug welche Zeile der Rechnung bewegt |
| Nach dem Abschluss | **Die vollständige Begründungsliste** mit jedem Posten, jedem Einwand, jeder Zugabe, der Schätzabweichung und dem liegengelassenen Betrag | Er lernt für den nächsten Einkauf und das nächste Gespräch |

So sieht die Liste nach dem Abschluss aus (Werte aus der Beispielverhandlung in Abschnitt 12, gerundet):

```
Familie Brandt zahlte 7.627 €. Ihre Zahlungsbereitschaft lag bei 7.963 €.
  Grundwert (Marktwert 8.107 € · Familie +1 % · passt zum Wunsch +8,9 % · Historie offen +2 %)   9.075 €
  Scheckheft fehlt                                                    −363 €
  HU läuft in unter sechs Monaten ab                                  −136 €
  Ein Halter weniger als erwartet                                     +113 €
  Winterreifen fehlen                                                 −151 €
  Unfall im Gutachten                                                 −681 €
  Nachlackierung messbar                                              −318 €
  Zweiter Besuch ohne Abschluss                                        −91 €
  Stammkunde                                                          +227 €
  Garantiefrage: Gewährleistung erklärt, Rest des Abzugs               −76 €
  Stimmung „entschlossen“                                             +363 €
  ──────────────────────────────────────────────────────────────────────────
  Zahlungsbereitschaft                                               7.963 €
  Deine Schätzung 7.734 € (2,9 % daneben) · liegengelassen 337 € – du hast das erste Angebot angenommen.
```

Kein Wort „gut gemacht“, keine Sterne. Die Liste **ist** die Rückmeldung.

---

## 3. (b) Das Verkaufsgespräch als Kern

### 3.1 Der Ablauf in neun Schritten – und was der Spieler in jedem wirklich entscheidet

Der echte Ablauf im Autohaus dauert 2,5 bis 4,5 Stunden, oft über zwei Besuche verteilt (R11 1.1, Summe der Einzelschritte, Schätzung). Im Spiel wird er auf 45 Sekunden (Routinegespräch, Zielwert P4) bis 120 Sekunden (schweres Gespräch) verdichtet – nicht durch Weglassen von Schritten, sondern weil jeder Schritt genau **eine** Entscheidung ist.

| Nr | Schritt | Die Entscheidung des Spielers | Eingaben | Kann entfallen | Wirkung |
|---|---|---|---|---|---|
| 1 | Begrüßung | Ansprechen oder in Ruhe lassen; mit oder ohne Fahrzeugbezug | 1 | ja | Startvertrauen +0 bis +1; beim Unentschlossenen kostet die falsche Wahl 1 Geduld |
| 2 | Bedarf erkennen | Welche drei von sieben Fragen (Nutzung, Zeitpunkt, Budget, Altwagen, Finanzierung, Familie, Erfahrung)? Jede deckt genau eine Sache auf | 3 | ja | Typ, Leitfeld und bis zu zwei Posten werden sichtbar; ohne Bedarf bleibt die Schätzung grob (Abweichung im Mittel 6 % statt 1,6 %) |
| 3 | Fahrzeug vorstellen | Welche Belege lege ich unaufgefordert vor? | 0 bis 3 | ja | Ein vorweggenommener Einwand erscheint gar nicht erst; Vertrauen +1 je Beleg |
| 4 | Probefahrt | Anbieten, auf Vereinbarung bestehen oder ablehnen | 1 | ja | Vertrauen +2, Geduld +1 – aber Mängel der Stufen 3 und 4 an Motor, Getriebe, Fahrwerk und Bremsen werden hörbar (Kanon `pruefstufen.probefahrt`) |
| 5 | Einwände | Je Einwand: Beleg, Zugeständnis oder Preis | 1 bis 4 | nein | Der Kern. Ein offener harter Einwand verhindert den Abschluss, egal wie niedrig der Preis ist |
| 6 | Preis | Halten mit Begründung, Zugabe statt Rabatt, oder Nachlass | 1 bis 3 | nein | Nachlass senkt den Preis Euro für Euro; eine Zugabe hebt die Zahlungsbereitschaft um 1,4 bis 1,8 € je Euro Aufwand |
| 7 | Abschluss | Offene Abschlussfrage, Alternativfrage, Bedenkzeit mit Termin, oder bewusst gehen lassen | 1 | nein | Prüft die drei Bedingungen. Druck kostet 2 Vertrauen (Reaktanz, R11 2.6) |
| 8 | Zusatzgeschäfte | Welches biete ich an, und vor oder nach der Unterschrift? | 0 bis 2 | ja | Vor der Unterschrift höhere Quote, aber Risiko für den Hauptabschluss; danach umgekehrt |
| 9 | Nachbetreuung | Keine im Gespräch – die Schleife läuft danach weiter (Abschnitt 9) | 0 | nein | Haftungsuhr 24 Monate, Beweislastuhr 12 Monate, Bewertung, Empfehlung, Wiederkauf |

Inzahlungnahme und Finanzierung sind keine eigenen Schritte, sondern **Einwände und Züge**, die in Schritt 5 und 6 auftauchen (`inzahlungnahme_frage`, `altwagen_mehr_wert`, `rate_zu_hoch`; Züge `inzahlungnahme_bewerten`, `finanzierung_anbieten`). So bleibt der Ablauf derselbe, und jede neue Abschlussart bringt eine neue Zahl ins vertraute Gespräch (R12 2.4: Barkauf → Inzahlungnahme → Finanzierung → Flotte).

### 3.2 Die Abschlussbedingung – drei Zahlen, keine Wahrscheinlichkeit

Der Kunde unterschreibt **genau dann**, wenn gleichzeitig gilt:

1. `preis ≤ zb_aktuell`,
2. kein **harter** Einwand ist offen (11 der 35 Einwände sind hart, zum Beispiel „Gab es einen Unfall?“, „Warum fehlt das Scheckheft?“, „Was ist mit Garantie?“),
3. `vertrauen ≥ vertrauen_schwelle_abschluss` seines Typs (3 beim Händler, 7 beim Rentnerpaar).

Fehlt eine Bedingung, sagt der Kunde, welche: „Das ist mir zu viel“ (1), „Und was ist nun mit dem Scheckheft?“ (2), „Ich weiß nicht recht“ (3). Das ist die Rückmeldung, aus der der Spieler lernt, und sie ist nie gewürfelt.

### 3.3 Geduld, Vertrauen und die Treppe der Kundenforderung

* **Geduld** (4 bis 12 je Typ, mal Kanalfaktor 0,6 bis 1,5) ist das Zeitbudget des Kunden. Jede Antwort kostet in der Regel 1, eine Absage 2, ein Rundenwechsel steigend 1, 2, 3 (Potionomics' eigene gute Idee, R12 1.1 – das Gegenmittel gegen Spam-Klicken). Bei 0 geht er.
* **Vertrauen** (0 bis 10) entscheidet über Bedingung 3 und über die Stimmung: ab 7 „zugewandt“ (+2 % Zahlungsbereitschaft, +10 Punkte Zusatzquote), ab 9 „entschlossen“ (+4 %, +25 Punkte). Belege bringen +2 bis +4, Lügen kosten −2 bis −5, wenn sie bemerkt werden.
* **Die Kundenforderung** folgt der ADAC-Treppe mit vertauschten Rollen (R11 2.4, Stufen A/B; Einschränkung: Neuwagentest): In Runde 1 verlangt er den vollen Abstand zwischen Schild und Wunschpreis (Wunsch = Zahlungsbereitschaft × (1 − Verhandlungsmarge des Typs)), in Runde 2 gibt er 65 % dieses Abstands auf, in Runde 3 88 %, danach bewegt er sich nicht mehr. Sein Angebot ist nach oben durch seine Zahlungsbereitschaft begrenzt. Eine gute Gegenfrage verkleinert die Forderung („Zu teuer im Vergleich zu was?“ −45 %), ein sofortiger Nachlass vergrößert sie (+60 %), weil der Kunde den ersten Preis dann nicht mehr ernst nimmt (R11 E1).

Damit entsteht die eigentliche Preisentscheidung: **das Angebot der ersten Runde annehmen, oder eine Runde Geduld und einen Punkt Vertrauen bezahlen, um ein besseres zu bekommen.** Wer hält, verdient im Mittel mehr – aber nicht jeder Kunde bleibt so lange (Abschnitt 12.3).

### 3.4 Einwandbehandlung: 35 echte Kundeneinwände

Der Katalog ist **endlich und handgeschrieben** (R12 3: keine zwei Einwände mit derselben Antwort; R4 2.2: kein Generator). Belegt ist je Einwand, dass der Typ existiert und wie er behandelt wird (R11 Abschnitt 3, E1 bis E28); der deutsche Wortlaut ist überwiegend Formulierung (Claude) nach belegtem Muster. Jeder Einwand hat mindestens zwei gute und eine schlechte Antwort. Die Wirkung steht in Kurzform; die vollständige Begründung jeder Antwort steht in `verhandlung.json einwaende[].antwortoptionen[].begruendung`.

**Lesehilfe Wirkung:** *erledigt* = Einwand vom Tisch · *Abzug entfällt zu x %* = so viel des Einwandabzugs kommt zurück, der Rest bleibt dauerhaft · *Wert* = Gesamtwert der Antwort für den Kunden · *Aufwand* = was es den Spieler kostet · *Forderung ±x %* = wie stark sich der Kunde in der nächsten Runde bewegt · *braucht* = nur wählbar, wenn dieser Beleg im Fahrzeugordner liegt · **Täuschung** = die Antwort verschweigt oder verfälscht etwas (Abschnitt 7).

| Nr | Einwand | Gute Antwort 1 → Wirkung | Gute Antwort 2 (und 3) → Wirkung | Schlechte Antwort → Wirkung | Warum die schlechte schlecht ist |
|---|---|---|---|---|---|
| | **Preis und Geld** | | | | |
| E01 | `zu_teuer` „Dafuer ist der mir zu teuer.“ · weich · Abzug 0 € | *frage:* „Zu teuer im Vergleich zu was?“ → Forderung −45 %, Vertrauen +1, Geduld −1 | *beleg:* „Ich zeige Ihnen, was in dem Preis steckt: Aufbereitung, frische Bremsen, zwei Jahre Haftung.“ → Forderung −35 %, Vertrauen +2, Geduld −1, braucht kalkulationsblatt | *preis:* „Gut, dann machen wir 400 Euro runter.“ → Preis −400 €, Forderung +60 %, Vertrauen +1, Geduld −1 | Der Kunde wertet den ersten Preis dann als nicht ernst gemeint und fordert weiter. |
| E02 | `geht_da_noch_was` „Und, geht da nicht noch was?“ · weich · Abzug 0 € | *zugestaendnis:* „Beim Preis nicht. Aber ich lege Ihnen den Winterradsatz dazu.“ → erledigt, Wert 520 €, Aufwand 320 €, Vertrauen +3, Geduld −1 | *beleg:* „Nein. Der Preis ist gerechnet, nicht gewuerfelt - hier ist die Rechnung.“ → erledigt, Vertrauen +2, Geduld −2, braucht kalkulationsblatt | *preis:* „Na gut, 150 Euro. Aber nur, weil Sie es sind.“ → Preis −150 €, Forderung +75 %, Vertrauen +0, Geduld −1 | Stueckweise nachgeben erzeugt die naechste Forderung; auf eine Konzession soll eine Gegenkonzession folgen (R11 Typ K3 und Quelle 55). |
| E03 | `letzter_preis` „Was ist Ihr letzter Preis?“ · weich · Abzug 0 € | *beleg:* „Der steht am Schild. Darunter verdiene ich an dem Wagen nichts mehr - sehen Sie selbst.“ → erledigt, Vertrauen +3, Geduld −1, braucht kalkulationsblatt | *bedingung:* „Wenn Sie heute unterschreiben und auf die Zugaben verzichten: 300 Euro.“ → erledigt, Preis −300 €, Vertrauen +2, Geduld −1 | *preis:* „Sagen wir 16.800. Oder 16.500, wenn es sein muss.“ → Preis −900 €, Forderung +90 %, Vertrauen −2, Geduld −1 | Zwei Zahlen in einem Satz beweisen, dass keine der beiden gerechnet ist. |
| E04 | `barzahlung_rabatt` „Ich zahle bar. Da gibt es doch einen Rabatt?“ · weich · Abzug 0 € | *beleg:* „Bar ist fuer mich kein Vorteil, sondern Papierkram: ab 10.000 Euro muss ich Sie ausweisen.“ → erledigt, Vertrauen +2, Geduld −1 | *preis (mit Kosten):* „Zwei Prozent, weil ich mir das Finanzierungsrisiko spare. Mehr ist nicht drin.“ → erledigt, Preis −2 %, Vertrauen +1, Geduld −1 | *preis:* „Bei Bargeld machen wir zehn Prozent, ohne Rechnung sogar mehr.“ → erledigt, Preis −10 %, Vertrauen +1, Reklamationsrisiko ×1,30, **Täuschung**, Ruf −2 | Zehn Prozent sind mit der belegten Branchenrendite unvereinbar (R11 Abschnitt 2.2), und 'ohne Rechnung' ist der Grauzonenweg: er erhoeht das Risiko und senkt den Ruf. |
| E05 | `konkurrent_billiger` „Beim Haendler in Walbek kostet der gleiche 800 Euro weniger.“ · weich · Abzug 400 € | *beleg:* „Zeigen Sie mir das Inserat. Welche Ausstattung, welche Historie, welche Garantie?“ → erledigt, Abzug entfällt zu 100 %, Wert 400 €, Vertrauen +2, Geduld −1, braucht ausstattungsvergleich | *zugestaendnis:* „800 Euro Unterschied - und bei mir sind Zulassung und frische HU dabei. Das sind 273 Euro davon.“ → erledigt, Abzug entfällt zu 70 %, Wert 250 €, Aufwand 180 €, Vertrauen +2, Geduld −1 | *ablehnung:* „Das kann nicht sein.“ → Forderung +30 %, Vertrauen −2, Geduld −2 | Als blosses Bestreiten wirkt es nicht (R11 Quelle 43). |
| E06 | `rate_zu_hoch` „Die Rate waere mir zu hoch.“ · weich · Abzug 0 € | *zugestaendnis:* „48 statt 36 Monate: 268 statt 341 Euro. Die Gesamtkosten steigen dadurch um 310 Euro - beide Zahlen stehen hier.“ → erledigt, Budgetgrenze ×1,15, Vertrauen +3, Geduld −1 | *zugestaendnis:* „Wir senken die Anzahlung auf 1.000 und nehmen Ihren Alten mit 2.100 hinein.“ → erledigt, Vertrauen +2, Geduld −1 | *preis:* „Schauen Sie nur auf die Rate: 199 Euro. Alles andere regelt die Bank.“ → erledigt, Vertrauen +1, Reklamationsrisiko ×1,25, Ruf −2, Zusatzquote +10 Pkt. | Das ist das 'gefaltete Blatt' aus Entwurf C (R12 Abschnitt 7.3): heute mehr Geld, dauerhaft weniger Ruf und mehr Rueckgaben. |
| E07 | `warum_so_guenstig` „Warum ist der guenstiger als vergleichbare Fahrzeuge? Da ist doch was.“ · **hart** · Abzug 350 € | *beleg:* „Weil er seit 71 Tagen steht und mich jeden Tag 25 Euro kostet. Das ist der ganze Grund.“ → erledigt, Abzug entfällt zu 100 %, Wert 350 €, Vertrauen +3, Geduld −1, braucht standzeitnachweis | *beleg:* „Weil der Lack an der Heckklappe nachgearbeitet ist. Steht im Vertrag, hier die Messung.“ → erledigt, Abzug entfällt zu 100 %, Vertrauen +3, Geduld −1, Reklamationsrisiko ×0,75, braucht lackmessung | *ablehnung:* „Reiner Zufall, Glueck fuer Sie.“ → Vertrauen −3, Geduld −2 | Beim misstrauischen Pruefer und beim Enthusiasten ist das Gespraech damit praktisch beendet: er sucht den Grund jetzt selbst, und er findet ihn (Kanon-Leitplanke: jede Betrugsart hat zwei vorab erkennbare Hinweise). |
| E08 | `netto_preis` „Was macht der netto?“ · weich · Abzug 0 € | *beleg:* „Der Wagen ist differenzbesteuert - es gibt keine ausweisbare Umsatzsteuer. Mein Preis ist mein Preis.“ → erledigt, Vertrauen +2, Geduld −1 | *bedingung:* „Netto rede ich nur ueber Posten. Nehmen Sie drei Standfahrzeuge, dann rechne ich anders.“ → erledigt, Vertrauen +1, Geduld −1 | *ablehnung:* „Netto, brutto - fuer Sie gilt der Schildpreis.“ → Forderung +20 %, Vertrauen −2, Geduld −2 | Ihn wie einen Endkunden zu behandeln ist der in R11 benannte typische Fehler (Typ K11). |
| E09 | `mengenrabatt` „Wir brauchen drei gleiche. Was geht beim Preis?“ · weich · Abzug 0 € | *zugestaendnis:* „Drei Stueck: je 350 Euro weniger, dafuer alle drei am selben Tag und Rechnung auf die Firma.“ → erledigt, Preis −350 €, Vertrauen +2, Geduld −1 | *bedingung:* „Beim Preis nichts. Aber ich halte Ihnen die naechsten zwei gleichen zurueck, bevor sie ins Inserat gehen.“ → erledigt, Vertrauen +3, Geduld −1 | *preis:* „Bei drei Stueck machen wir zehn Prozent.“ → erledigt, Preis −10 %, Vertrauen +1 | Zehn Prozent sind mehr als der gesamte Zielrohertrag (preismodell einkauf.zielrohertrag_grenzen_prozent, Obergrenze 13 Prozent). |
| | **Zustand, Technik, Historie** | | | | |
| E10 | `unfall_nachlackierung` „Gab es einen Unfall oder eine Nachlackierung?“ · **hart** · Abzug 900 € | *beleg:* „Ja: Heckschaden 2023, 4.600 Euro Reparatur, Gutachten liegt bei. Steht so im Vertrag.“ → erledigt, Abzug entfällt zu 55 %, Vertrauen +4, Geduld −1, Reklamationsrisiko ×0,75, braucht gutachten, nur wenn unfall_oder_nachlackierung | *beleg:* „Ja: hinten links nachlackiert, hier die Messwerte. Kein Gutachten, aber es steht so im Vertrag.“ → erledigt, Abzug entfällt zu 35 %, Vertrauen +3, Geduld −1, Reklamationsrisiko ×0,85, braucht lackmessung, nur wenn unfall_oder_nachlackierung <br>*beleg:* „Unfallfrei. Hier die Lackmessung, ueberall Werkslack - und das schreibe ich Ihnen in den Vertrag.“ → erledigt, Abzug entfällt zu 100 %, Vertrauen +3, Geduld −1, braucht lackmessung, nur wenn unfallfrei <br>*zugestaendnis:* „Ja, und darum gebe ich zwoelf Monate Garantie dazu - auf meine Kosten.“ → erledigt, Abzug entfällt zu 30 %, Wert 400 €, Aufwand 220 €, Vertrauen +3, Geduld −1 | *ablehnung:* „Nein, unfallfrei.“ → erledigt, Abzug entfällt zu 100 %, Wert 900 €, Reklamationsrisiko ×2,40, **Täuschung**, Ruf −6, nur wenn unfall_oder_nachlackierung | Heute 900 Euro mehr, spaeter die Rueckabwicklung. |
| E11 | `scheckheft_fehlt` „Warum fehlt das Scheckheft?“ · **hart** · Abzug 480 € | *beleg:* „Es fehlt, das sage ich Ihnen offen. Hier sind vier Werkstattrechnungen, die die Intervalle belegen.“ → erledigt, Abzug entfällt zu 65 %, Wert 310 €, Vertrauen +3, Geduld −1, braucht werkstattrechnungen | *zugestaendnis:* „Es fehlt. Darum mache ich den Service vor der Uebergabe neu, mit Rechnung auf Ihren Namen.“ → erledigt, Abzug entfällt zu 50 %, Wert 420 €, Aufwand 280 €, Vertrauen +3, Geduld −1 | *ablehnung:* „Ach, das hat der Vorbesitzer verlegt, ist aber alles gemacht worden.“ → Vertrauen −3, Geduld −2 | Vage Reparaturauskuenfte ohne Rechnung sind in Kaeuferratgebern ausdruecklich als Fehler benannt, den man nicht akzeptieren soll (R11 Quelle 28a). |
| E12 | `km_stand_hoch` „Der Kilometerstand kommt mir hoch vor.“ · weich · Abzug 420 € | *beleg:* „182.000 bei acht Jahren, davon fast alles Autobahn - und das Scheckheft ist lueckenlos.“ → erledigt, Abzug entfällt zu 80 %, Wert 340 €, Vertrauen +2, Geduld −1, braucht scheckheft | *zugestaendnis:* „Richtig hoch. Darum Zahnriemen neu und zwoelf Monate Garantie - dann ist der Stand nur eine Zahl.“ → erledigt, Abzug entfällt zu 70 %, Wert 400 €, Aufwand 500 €, Vertrauen +3, Geduld −1 | *ablehnung:* „Ach, 180.000 sind heute nichts.“ → Forderung +25 %, Vertrauen −2, Geduld −1 | Den Kilometerstand kleinreden statt einzurechnen ist der in R11 benannte typische Fehler beim Berufspendler (Typ K2 und K1). |
| E13 | `km_stand_zweifel` „Ist der Kilometerstand echt? Das Lenkrad sieht abgegriffener aus als 78.000.“ · **hart** · Abzug 1.200 € | *beleg:* „Pruefen wir es: HU 2022 bei 51.000, HU 2024 bei 64.900, heute 78.400. Die Reihe passt.“ → erledigt, Abzug entfällt zu 100 %, Wert 1.200 €, Vertrauen +4, Geduld −1, braucht hu_berichte | *beleg:* „Bringen Sie Ihren Gutachter mit. Wenn er etwas findet, zahle ich die Rechnung.“ → erledigt, Abzug entfällt zu 90 %, Aufwand 140 €, Vertrauen +4, Geduld −1 | *ablehnung:* „Wollen Sie mir unterstellen, dass ich betruege?“ → Vertrauen −4, Geduld −3 | Beim misstrauischen Pruefer ist das Gespraech damit beendet - und er erzaehlt es weiter. |
| E14 | `vorbesitzer` „Drei Vorbesitzer in fuenf Jahren - warum wollte den keiner behalten?“ · weich · Abzug 150 € | *beleg:* „Erster Halter Leasing drei Jahre, zweiter 14 Monate - Umzug ins Ausland -, dritter ich. Keine Luecke.“ → erledigt, Abzug entfällt zu 100 %, Wert 150 €, Vertrauen +3, Geduld −1, braucht historie | *beleg:* „Ich habe ihn vor dem Ankauf begutachten lassen, weil mir die Kette auch auffiel. Hier der Bericht.“ → erledigt, Abzug entfällt zu 100 %, ZB +2 %, Vertrauen +3, Geduld −1, braucht gutachten | *ablehnung:* „Steht so im Brief, mehr weiss ich nicht.“ → Vertrauen −2, Geduld −1 | Beim Rentnerpaar und beim Sammler ist die Vorbesitzerkette die Hauptfrage. |
| E15 | `historienluecke_frage` „Zwischen 2021 und 2023 fehlt in der Historie alles. Was war da?“ · **hart** · Abzug 350 € | *beleg:* „Die Luecke ist da, ich habe sie im Vertrag vermerkt. Was ich habe, ist die HU von 2022 mit Stand.“ → erledigt, Abzug entfällt zu 70 %, Vertrauen +4, Geduld −1, Reklamationsrisiko ×0,75, braucht hu_berichte | *zugestaendnis:* „Ich lasse ihn auf meine Kosten begutachten, bevor Sie unterschreiben.“ → erledigt, Abzug entfällt zu 85 %, ZB +2 %, Aufwand 240 €, Vertrauen +4, Geduld +1 | *ablehnung:* „Das sind alte Autos, da fehlt immer was.“ → Vertrauen −3, Geduld −2 | Die Luecke ist der Grund, warum er gekommen ist. |
| E16 | `reparaturbeleg_fehlt` „Sie sagen, die Kupplung ist neu. Wo ist die Rechnung?“ · weich · Abzug 300 € | *beleg:* „Hier: Kessel gegenueber, 14. Maerz, 980 Euro, Teilenummer steht drauf.“ → erledigt, Abzug entfällt zu 100 %, Wert 300 €, Vertrauen +3, Geduld −1, braucht werkstattrechnungen | *zugestaendnis:* „Die Rechnung habe ich nicht, aber ich gebe Ihnen schriftlich zwoelf Monate auf die Kupplung.“ → erledigt, Abzug entfällt zu 80 %, Aufwand 180 €, Vertrauen +2, Geduld −1 | *ablehnung:* „Das hat die Werkstatt gemacht, da koennen Sie sich drauf verlassen.“ → Vertrauen −2, Geduld −1 | Genau diese Formulierung nennen Kaeuferratgeber als das, was man nicht akzeptieren soll (R11 Quelle 28a). |
| E17 | `standzeit` „Wie lange steht der schon bei Ihnen?“ · weich · Abzug 0 € | *beleg:* „71 Tage. Darum steht er auch 600 Euro unter dem Marktniveau - Sie sehen den Vorteil schon im Preis.“ → erledigt, Forderung −50 %, Vertrauen +3, Geduld −1, braucht standzeitnachweis | *bedingung:* „71 Tage - und am Montag geht er in den Grosshandel. Danach habe ich den Preis nicht mehr.“ → erledigt, Forderung −30 %, Vertrauen +1, Geduld −1 | *ablehnung:* „Der ist erst seit letzter Woche da.“ → erledigt, Vertrauen −4, Geduld −1, Ruf −2 | Das Inseratsdatum steht in der Onlineboerse. |
| E18 | `hu_laeuft_ab` „Die HU laeuft im Februar ab.“ · weich · Abzug 180 € | *zugestaendnis:* „Dann mache ich sie vorher neu. Sie fahren mit zwei Jahren Plakette vom Hof.“ → erledigt, Abzug entfällt zu 100 %, Wert 260 €, Aufwand 163 €, Vertrauen +2, Geduld −1 | *beleg:* „Hier ist der letzte Bericht - ohne Maengel. Die naechste ist eine Formalie.“ → erledigt, Abzug entfällt zu 60 %, Vertrauen +2, Geduld −1, braucht hu_berichte | *ablehnung:* „Das ist dann Ihre Sache.“ → Forderung −300 €, Vertrauen −1, Geduld −1 | Formal richtig, wirtschaftlich falsch: der Kunde zieht 300 Euro ab, weil er das Risiko nicht kennt. |
| E19 | `reifen_runter` „Die Reifen sind doch runter.“ · weich · Abzug 280 € | *beleg:* „Messen wir: 4,2 Millimeter vorn, 4,8 hinten. Das ist eine Saison, nicht null.“ → erledigt, Abzug entfällt zu 60 %, Wert 170 €, Vertrauen +2, Geduld −1, braucht profilmessung | *zugestaendnis:* „Dann kommt der Winterradsatz dazu - kompletter Satz auf Felgen.“ → erledigt, Abzug entfällt zu 100 %, Wert 520 €, Aufwand 320 €, Vertrauen +3, Geduld −1 | *preis:* „Dann ziehe ich 300 Euro ab, kaufen Sie sich Reifen.“ → erledigt, Preis −300 €, Vertrauen +1, Geduld −1 | 300 Euro Nachlass kosten 300 Euro und bringen einen Punkt Vertrauen. |
| E20 | `stossstange_lackieren` „Lackieren Sie mir die Stossstange noch?“ · weich · Abzug 220 € | *zugestaendnis:* „Smart Repair, ja. Vor der Uebergabe, inklusive.“ → erledigt, Abzug entfällt zu 100 %, Wert 300 €, Aufwand 190 €, Vertrauen +2, Geduld −1 | *bedingung:* „Wenn wir heute unterschreiben: ja. Sonst steht er am Montag wieder mit Kratzer im Inserat.“ → erledigt, Abzug entfällt zu 100 %, Wert 300 €, Aufwand 190 €, Vertrauen +1, Geduld −1 | *zugestaendnis:* „Ich lasse das ganze Teil neu lackieren, Markenwerkstatt.“ → erledigt, Abzug entfällt zu 100 %, Wert 300 €, Aufwand 640 €, Vertrauen +2, Geduld −1 | 640 Euro Aufwand fuer 300 Euro Wirkung - Wirkungsgrad 0,47. |
| E21 | `garantie_frage` „Und wenn in drei Monaten der Motor kaputtgeht - was ist dann mit Garantie?“ · **hart** · Abzug 400 € | *beleg:* „Zwei Jahre Haftung von mir, im ersten Jahr muss ich beweisen, dass der Mangel nicht da war - nicht Sie.“ → erledigt, Abzug entfällt zu 75 %, Wert 300 €, Vertrauen +3, Geduld −1 | *zugestaendnis:* „Dazu eine Garantie fuer zwoelf Monate auf Motor, Getriebe und Elektrik - 300 Euro, von mir uebernommen.“ → erledigt, Abzug entfällt zu 100 %, Wert 400 €, Aufwand 220 €, Vertrauen +3, Geduld −1, Reklamationsrisiko ×0,85 | *ablehnung:* „Da geht nichts kaputt, der Motor haelt noch 100.000.“ → erledigt, Abzug entfällt zu 30 %, Vertrauen −2, Reklamationsrisiko ×1,40 | Verharmlosen wirkt nicht (R11 Einwand E17) und ist gefaehrlich: technische Maengel sind mit Abstand der haeufigste Reklamationsgrund, und eine muendliche Zusage kann als Beschaffenheitsvereinbarung gelesen werden (R2 Abschnitt 2). |
| | **Zeit, Entscheidung, Vorwände** | | | | |
| E22 | `nur_umschauen` „Ich schau mich nur um.“ · weich · Abzug 0 € | *frage:* „Gern, schauen Sie. Eher Kombi oder eher kompakt?“ → erledigt, Vertrauen +1, Geduld +2 | *ablehnung:* „Dann lasse ich Sie. Ich bin im Buero, wenn Sie etwas wissen wollen.“ → erledigt, Vertrauen +2, Geduld +3 | *preis:* „Der da draussen ist heute im Angebot, nur bis 18 Uhr!“ → Vertrauen −3, Geduld −4 | Reaktanz: wer sich gedraengt fuehlt, verteidigt seine Entscheidungsfreiheit (R11 Quelle 45, Stufe C). |
| E23 | `nochmal_drueber_schlafen` „Ich muss nochmal drueber schlafen.“ · weich · Abzug 0 € | *frage:* „Natuerlich. Woran denken Sie dabei - am Auto, an den Zahlen oder am Zeitpunkt?“ → erledigt, Vertrauen +1, Geduld −1 | *zugestaendnis:* „Dann halte ich ihn Ihnen 48 Stunden zurueck, kostenlos. Donnerstag 17 Uhr, hier?“ → erledigt, Vertrauen +3, Geduld −1, Folgetermin 2 Tage | *preis:* „Dann ist er morgen weg. Heute oder nie.“ → Vertrauen −3, Geduld −3 | Kuenstlicher Druck ist die benannte Grenze zum Aufdringlichen (R11 Abschnitt 2.6). |
| E24 | `partner_fragen` „Ich muss das erst mit meiner Frau besprechen.“ · **hart** · Abzug 0 € | *zugestaendnis:* „Klar. Was muesste sie sehen, damit es passt? Samstag zehn Uhr fahren Sie beide?“ → erledigt, Vertrauen +3, Geduld −1, Folgetermin 3 Tage | *beleg:* „Nehmen Sie die Mappe mit: Historie, HU, Kalkulation. Damit kann sie mitreden.“ → erledigt, Vertrauen +2, Geduld −1, braucht historie, Folgetermin 2 Tage | *preis:* „Sie entscheiden doch, oder? Unterschreiben Sie, das klaeren Sie dann zu Hause.“ → Vertrauen −4, Geduld −2, Reklamationsrisiko ×1,50 | Abschlussdruck auf jemanden, der nicht entscheiden kann, ist der in R11 benannte typische Fehler (Typ K7). |
| E25 | `heute_nicht_kaufen` „Ich kaufe heute auf keinen Fall.“ · weich · Abzug 0 € | *zugestaendnis:* „Dann heute nicht. Montag 18 Uhr halte ich Ihnen eine halbe Stunde frei.“ → erledigt, Vertrauen +3, Folgetermin 4 Tage | *frage:* „Gut. Dann nehme ich auf, was Sie suchen - und rufe an, wenn es hereinkommt.“ → erledigt, Vertrauen +2 | *preis:* „Schauen Sie sich den trotzdem noch von innen an, der ist wie fuer Sie gemacht.“ → Vertrauen −2, Geduld −3 | Einwaende zu ueberhoeren ist ein haeufiger Fehler (R11 Quelle 45). |
| E26 | `nur_fahren_nicht_kaufen` „Ich will nur mal fahren, kaufen will ich heute nicht.“ · weich · Abzug 0 € | *bedingung:* „Gern, 30 Minuten mit Vereinbarung. Fuehrerschein bitte, Selbstbeteiligung steht drin.“ → erledigt, Vertrauen +2, Geduld +1 | *bedingung:* „Ich fahre mit. Dann kann ich Ihnen unterwegs zeigen, was ich am Fahrwerk gemacht habe.“ → erledigt, Vertrauen +3, Geduld +1 | *zugestaendnis:* „Nehmen Sie ihn mit, bringen Sie ihn irgendwann zurueck.“ → erledigt, Vertrauen +1, Geduld +1, Reklamationsrisiko ×1,20 | Unbegrenzte Probefahrten ohne Vereinbarung sind der in R11 benannte typische Fehler beim Dauerprobefahrer (Typ K6). |
| E27 | `wochenende_mitnehmen` „Kann ich ihn uebers Wochenende mitnehmen?“ · weich · Abzug 0 € | *bedingung:* „Mit Vereinbarung, 500 Euro Kaution und 1.000 Euro Selbstbeteiligung - dann ja.“ → erledigt, Vertrauen +2, Geduld −1 | *zugestaendnis:* „Uebers Wochenende nicht. Aber nehmen Sie ihn Samstag fuer zwei Stunden, mit der Familie.“ → erledigt, Vertrauen +2, Geduld −1, Folgetermin 2 Tage | *zugestaendnis:* „Klar, nehmen Sie ihn mit. Wir machen das unter uns.“ → erledigt, Vertrauen +1, Geduld −1, Reklamationsrisiko ×1,60 | Ohne schriftliche Regelung traegt der Haendler das volle Risiko (R11 Abschnitt 1.2). |
| E28 | `rueckgabe_moeglich` „Nehmen Sie ihn zurueck, wenn er mir nicht gefaellt?“ · **hart** · Abzug 0 € | *beleg:* „Nein. Ein gesetzliches Rueckgaberecht gibt es beim Autokauf nicht - darum fahren Sie vorher so lange, wie Sie wollen.“ → erledigt, Vertrauen +3, Geduld −1 | *zugestaendnis (mit Kosten):* „Vierzehn Tage Umtauschrecht, schriftlich, bei unveraendertem Zustand und unter 500 Kilometern.“ → erledigt, Aufwand 120 €, Vertrauen +4, Geduld −1, Reklamationsrisiko ×1,15, Zusatzquote +5 Pkt. | *ablehnung:* „Da finden wir schon eine Loesung, wenn es soweit kommt.“ → erledigt, Vertrauen +2, Reklamationsrisiko ×1,80 | Vage Zusagen erzeugen spaeter Reklamation (R11 Einwand E25), und Kulanz kann zwar zurueckgezogen werden (R11 Quelle 62) - der Streit kostet dann trotzdem. |
| E29 | `zusage_schriftlich` „Schreiben Sie mir das rein, dass der unfallfrei ist?“ · weich · Abzug 0 € | *beleg:* „Ich schreibe hinein, was ich weiss: Heckschaden 2023, fachgerecht instandgesetzt, Gutachten als Anlage.“ → erledigt, Vertrauen +4, Geduld −1, Reklamationsrisiko ×0,70 | *bedingung:* „Ich schreibe 'kein mir bekannter Unfallschaden' und lege die Lackmessung dazu. Mehr kann ich nicht beweisen.“ → erledigt, Vertrauen +3, Geduld −1, braucht lackmessung | *ablehnung:* „Schreib ich rein, kein Problem: unfallfrei.“ → erledigt, Vertrauen +2, Reklamationsrisiko ×2,80, Ruf −4 | Eine schriftliche Zusage, die nicht stimmt, ist die teuerste Zeile im Spiel: sie macht aus einem Streit eine sichere Rueckabwicklung, und bei Arglist hilft kein Haftungsausschluss (R11 Quelle 29). |
| E30 | `eigener_gutachter` „Kann ich einen eigenen Gutachter mitbringen?“ · weich · Abzug 0 € | *beleg:* „Jederzeit. Ilka Marosch macht das hier im Ort, ich rufe sie an.“ → erledigt, Vertrauen +4, Geduld +1 | *zugestaendnis:* „Ja - und wenn er nichts findet, zahle ich die Rechnung.“ → erledigt, ZB +2 %, Aufwand 140 €, Vertrauen +5, Geduld +1 | *ablehnung:* „Das ist hier nicht ueblich.“ → Vertrauen −5, Geduld −3 | Ablehnung gilt als Indiz fuer verschwiegene Schaeden (R11 Quelle 29, Stufe C). |
| | **Inzahlungnahme und Abwicklung** | | | | |
| E31 | `inzahlungnahme_frage` „Nehmen Sie meinen alten in Zahlung?“ · weich · Abzug 0 € | *beleg:* „Ja. 2.100 Euro: 11 Jahre, HU in zwei Monaten, 70 Tage Standzeiterwartung - hier Posten fuer Posten.“ → erledigt, Vertrauen +3, Geduld −1 | *bedingung:* „Ja, aber wir verhandeln beide Preise getrennt. Erst Ihr Alter, dann mein Neuer.“ → erledigt, Vertrauen +4, Geduld −1 | *preis:* „Ich gebe Ihnen 3.000 fuer den Alten - dann ist beim Neuen aber kein Nachlass drin.“ → erledigt, Vertrauen +1, Geduld −1, Reklamationsrisiko ×1,10 | Das ist der belegte Trick: hoher Altwagenpreis, dafuer keine Rabatte (R11 Quelle 66). |
| E32 | `altwagen_mehr_wert` „Mein Auto ist mehr wert als das, was Sie bieten. Im Internet steht 3.400.“ · **hart** · Abzug 0 € | *beleg:* „3.400 ist der Preis, den ein Privatkaeufer zahlt. Bei mir gehen Aufbereitung 450, Standkosten 1.750 und Haftung 300 davon ab.“ → erledigt, Forderung −70 %, Vertrauen +3, Geduld −1, braucht bewertungsblatt | *zugestaendnis:* „Bei 2.100 bleibe ich. Aber ich mache die HU an Ihrem Alten noch, auf meine Kosten.“ → erledigt, Aufwand 163 €, Forderung −55 %, Vertrauen +3, Geduld −1 | *ablehnung:* „Den kriegen Sie nirgends los, der ist praktisch Schrott.“ → Forderung +20 %, Vertrauen −4, Geduld −2 | Den Altwagen klein reden ist der in R11 benannte typische Fehler (Typ K9). |
| E33 | `zahlungsziel` „Und Zahlung in 30 Tagen, wie bei unseren anderen Lieferanten.“ · **hart** · Abzug 0 € | *bedingung:* „Die Haelfte bei Uebergabe, der Rest in 30 Tagen. So kann ich es tragen.“ → erledigt, Vertrauen +2, Geduld −1 | *bedingung:* „Dreissig Tage nur mit Bankbuergschaft - oder wir machen es ueber die Haendlerbank, dann haben Sie Ihr Ziel und ich mein Geld.“ → erledigt, Vertrauen +2, Geduld −1 | *zugestaendnis:* „Kein Problem, 30 Tage.“ → erledigt, Vertrauen +2, Geduld −1 | Drei Fahrzeuge mal 17.400 Euro sind 52.200 Euro, die 30 Tage fehlen - und fehlende Liquiditaet ist der belegte Insolvenzgrund (R2 Abschnitt 19). |
| E34 | `termin_zusage` „Kann ich den heute mitnehmen? Montag brauche ich ihn auf der Baustelle.“ · **hart** · Abzug 0 € | *zugestaendnis:* „Heute die Zulassung, morgen zehn Uhr die Schluessel. Ich mache die Anmeldung fuer Sie.“ → erledigt, Wert 250 €, Aufwand 110 €, Vertrauen +3, Geduld −1 | *zugestaendnis:* „Heute nicht - die Bremsen sind noch dran. Aber Sie nehmen bis Mittwoch meinen Vorfuehrer mit.“ → erledigt, Wert 180 €, Aufwand 90 €, Vertrauen +4, Geduld −1 | *ablehnung:* „Montag kriegen wir das hin, wird schon.“ → erledigt, Vertrauen +1, Reklamationsrisiko ×1,40, Ruf −3 | Unklare Termine sind der benannte typische Fehler bei Flotte und Handwerk. |
| E35 | `folgegeschaeft` „Wenn das gut laeuft, brauche ich naechstes Jahr zwei weitere. Was heisst das fuer heute?“ · weich · Abzug 0 € | *bedingung:* „Fuer heute nichts. Fuer naechstes Jahr: erste Wahl bei allen passenden Fahrzeugen, bevor sie ins Inserat gehen.“ → erledigt, Forderung −80 %, Vertrauen +3, Geduld −1 | *zugestaendnis:* „Heute der Schildpreis, dafuer die erste Inspektion an allen drei bei mir zum Selbstkostenpreis.“ → erledigt, Aufwand 140 €, Forderung −60 %, Vertrauen +3, Geduld −1, Zusatzquote +15 Pkt. | *preis:* „Dann gebe ich Ihnen heute schon den Mengenpreis.“ → erledigt, Preis −350 €, Vertrauen +1, Geduld −1 | Ein Rabatt fuer Fahrzeuge, die noch nicht verkauft sind. |

Drei Regeln, die der Katalog einhält und die Tests prüfen:

* **Die Preisfrage stellt fast jeder Endkunde.** In fast 90 % der Gespräche ging es um einen Nachlass (R11 2.4). Darum bringt jeder Endkunde zusätzlich zu seinen bis zu vier Einwänden die Frage „Geht da nicht noch was?“ mit; Händler fragen stattdessen nach Netto und letztem Preis (`gespraechskern.preisfrage_immer`, ergänzt in diesem Lauf).
* **Ehrlichkeit hängt an der Lage, nicht am Wortlaut.** „Nein, unfallfrei“ ist beim unfallfreien Wagen die Wahrheit und beim Unfallwagen die Lüge. Darum tragen die Antworten auf `unfall_nachlackierung` eine Bedingung `nur_wenn` (`unfallfrei` oder `unfall_oder_nachlackierung`), und es gibt für beide Fälle eine ehrliche Antwort, die ohne Gutachten auskommt: die Lackmessung (Sichtprüfung, K9 Abschnitt 5).
* **Wer einen Beleg nicht hat, kann ihn im Gespräch nicht erfinden.** Belege sind die „Hand“ des Spielers – sein Fahrzeugordner: Historie, Kalkulationsblatt, Ausstattungsvergleich, Standzeitnachweis, Profil- und Lackmessung und Bewertungsblatt liegen immer vor; Scheckheft, HU-Berichte, Gutachten und Werkstattrechnungen nur, wenn das Fahrzeug sie hat oder der Spieler sie beim Einkauf (K9 Abschnitt 8, `historie_geschlossen`) beschafft hat. Ein guter Einkauf ist darum die halbe Verhandlung.

### 3.5 Vier Gesprächsstufen – Tempo ohne Entwertung

| Stufe | Eingaben (Sim) | Was passiert | Ergebnis in der Simulation (DB je Gespräch) |
|---|---|---|---|
| Schnellverkauf | 1 | Ergebnis = Untergrenze + 25 % der Spanne; zeigt vorher an, was es kostet | 70 € – nie besser als das Gespräch, aber immer ehrlich (R12 4) |
| Kurzgespräch | 3,3 | Nur die Hauptsorge wird verhandelt, höchstens drei Runden | 1.366 € |
| Vollgespräch (Lehrbuch) | 7,5 | Alle Einwände, Inzahlungnahme, Finanzierung, Zusatzgeschäfte | 1.482 € |
| Delegiert | 0 für den Spieler | Ein angestellter Verkäufer nach denselben Regeln, ohne Bedarf und Vorwegnahme, mit einem Punkt weniger Vertrauen (keine Sonderrechte für die KI) | 1.399 € |

Das Routinegespräch erfüllt P3 (höchstens 4 Eingaben, gemessen 3,3), das schwere Gespräch den Deckel von 9 (gemessen 7,5). Die Werte `ergebnis_anteil_der_spanne` 0,55 und 0,45 für Kurz- und Delegiertgespräch in `gespraechsstufen` sind die festen Vorschlagswerte aus R12 Abschnitt 4; die Simulation spielt diese Stufen aber nach den Regeln aus und kommt auf 83,6 % und 105,8 % Ausschöpfung (Abschnitt 14, offener Punkt).

---

## 4. (c) Die 16 Kundentypen

Die IDs sind genau die 16 aus `kanon.json kundentypen`, keine eigenen. Eine belastbare deutsche Verkäufer-Typologie gibt es nicht (R11 4, Lücke L5); die Typen verdichten die 15 Verkäufertypen K1 bis K15 aus R11 und die Merkmale aus dem Kanon. Anteile am Kundenstrom, Geduld und Schwellen sind Schätzung (Claude).

### 4.1 Werte

| Typ | Anteil | ZB-Faktor | Geduld | Preissens. | Vertrauen Start → Schwelle | Wissen | Leitfeld | Bevorzugt |
|---|---|---|---|---|---|---|---|---|
| `schnaeppchenjaeger` | 15 % | 0,86–0,99 | 9 | 1,00 | 4 → 5 | 1 | preis | kleinwagen, kompaktklasse, kleinstwagen |
| `familie` | 12 % | 0,95–1,12 | 7 | 0,55 | 5 → 6 | 1 | zeitpunkt | kompaktklasse, mittelklasse, suv_gelaendewagen, transporter |
| `berufspendler` | 11 % | 0,93–1,06 | 6 | 0,75 | 5 → 5 | 2 | rate | kompaktklasse, mittelklasse, kleinwagen |
| `erstkaeufer` | 7 % | 0,90–1,05 | 8 | 0,85 | 5 → 5 | 0 | preis | kleinstwagen, kleinwagen |
| `rentnerpaar` | 8 % | 1,00–1,14 | 8 | 0,40 | 6 → 7 | 1 | zeitpunkt | kleinwagen, kompaktklasse, mittelklasse |
| `enthusiast` | 6 % | 1,01–1,17 | 6 | 0,45 | 4 → 6 | 3 | preis | sportwagen_coupe, cabrio_roadster, obere_mittelklasse |
| `firmenflotte` | 5 % | 0,92–1,04 | 10 | 0,70 | 5 → 5 | 2 | zeitpunkt | kompaktklasse, mittelklasse, transporter |
| `handwerksbetrieb` | 6 % | 0,96–1,08 | 5 | 0,60 | 4 → 4 | 2 | zeitpunkt | transporter, suv_gelaendewagen |
| `fahrschule` | 4 % | 0,94–1,03 | 9 | 0,80 | 5 → 5 | 2 | preis | kompaktklasse, kleinwagen |
| `pflegedienst` | 4 % | 0,94–1,05 | 7 | 0,85 | 5 → 5 | 1 | rate | kleinwagen, kleinstwagen, kompaktklasse |
| `haendler_konkurrent` | 4 % | 0,78–0,88 | 6 | 0,95 | 3 → 3 | 3 | preis | kompaktklasse, mittelklasse, transporter |
| `exporthaendler` | 3 % | 0,72–0,84 | 6 | 1,00 | 3 → 3 | 3 | preis | mittelklasse, transporter, obere_mittelklasse |
| `unentschlossener` | 7 % | 0,93–1,06 | 12 | 0,65 | 4 → 5 | 1 | zeitpunkt | kompaktklasse, kleinwagen, mittelklasse |
| `misstrauischer_pruefer` | 5 % | 0,90–1,04 | 10 | 0,70 | 3 → 6 | 3 | preis | kompaktklasse, mittelklasse, suv_gelaendewagen |
| `rueckgabe_trickser` | 2 % | 0,98–1,12 | 7 | 0,50 | 4 → 4 | 2 | preis | mittelklasse, obere_mittelklasse, suv_gelaendewagen |
| `oldtimer_sammler` | 1 % | 1,03–1,19 | 9 | 0,35 | 4 → 6 | 3 | preis | sportwagen_coupe, cabrio_roadster, oberklasse |

*Preissens.* = Preissensibilität 0 bis 1; *Wissen* 0 bis 3 entscheidet, ob er eine Täuschung bemerkt (Abschnitt 7.2); *Leitfeld* ist das, wonach er zuerst fragt – und damit der wichtigste Tell: Wer zuerst nach der Rate fragt, hat ein Budgetproblem, kein Preisproblem; ihm hilft Laufzeit, nicht Nachlass (R12 2.1).

### 4.2 Erkennen, überzeugen, vertreiben

| Typ | Erkennungsmerkmale | Typische Einwände | Überzeugt durch | Vertrieben durch | So lernt der Spieler ihn |
|---|---|---|---|---|---|
| `schnaeppchenjaeger` | Vergleicht laut Inserate auf dem Telefon, nennt Preise anderer Haendler zuerst, fragt nach der Standzeit | `zu_teuer`, `konkurrent_billiger`, `standzeit`, `geht_da_noch_was`, `letzter_preis`, `reifen_runter` | Nachpruefbarer Vergleich Ausstattung gegen Ausstattung; Zugabe mit sichtbarem Einzelhandelspreis; ehrlich genannte Standzeit als Begruendung | Sofortiger Nachlass auf die erste Frage - dann wertet er den Schildpreis als nicht ernst gemeint und fordert weiter (R11 Einwand E1, Stufe C) | Er fragt beim ersten Satz nach dem Preis, nicht nach dem Auto. Nach drei Gespraechen steht das in der Kundenkartei. |
| `familie` | Kommt zu zweit oder mit Kind, oeffnet zuerst die hinteren Tueren und den Kofferraum, fragt nach Isofix | `garantie_frage`, `unfall_nachlackierung`, `scheckheft_fehlt`, `nochmal_drueber_schlafen`, `partner_fragen` | Historie lueckenlos, Garantie als Produkt, frische HU, Probefahrt mit der ganzen Familie | Technikdaten statt Sicherheit; Abschlussdruck, solange nicht beide Entscheider ueberzeugt sind | Sie fragt nach Sicherheit und Historie, bevor sie nach dem Preis fragt. Der Tell ist die Reihenfolge, nicht der Inhalt. |
| `berufspendler` | Rechnet laut in Euro je 100 Kilometer, fragt nach Verbrauch und Wartungsintervall, nicht nach Leistung | `rate_zu_hoch`, `km_stand_hoch`, `garantie_frage`, `hu_laeuft_ab` | Kostenrechnung je Kilometer schwarz auf weiss; Service neu; Diesel oder Hybrid mit Beleg zum Verbrauch | Hoher Kilometerstand kleingeredet statt eingerechnet; Rate gedrueckt, ohne die Gesamtkosten zu zeigen | Er fragt zuerst nach der Rate oder nach dem Verbrauch. Wer zuerst nach der Rate fragt, hat ein Budgetproblem, kein Preisproblem (R12 Abschnitt 2.1). |
| `erstkaeufer` | Jung, kommt allein oder mit einem Elternteil, fragt was Gewaehrleistung bedeutet | `zu_teuer`, `garantie_frage`, `rueckgabe_moeglich`, `nochmal_drueber_schlafen`, `nur_umschauen` | Erklaeren statt verkaufen; kleine Zugabe mit hohem wahrgenommenem Wert; schriftliche Zusagen | Fachsprache ohne Erklaerung; vage Zusagen, die spaeter zur Reklamation werden | Er stellt Fragen, die ein Kenner nicht stellt. Wer ihn fair behandelt, bekommt einen Stammkunden (Kanon kundentypen.merkmale). |
| `rentnerpaar` | Zwei Personen, viel Zeit, fragt nach Vorbesitzern und nach dem Haus, nicht nach dem Preis | `vorbesitzer`, `scheckheft_fehlt`, `unfall_nachlackierung`, `eigener_gutachter`, `partner_fragen` | Zeit, Ruhe, Papiere in Mappe, Zulassung uebernehmen, ein Ansprechpartner statt drei | Hektik, Fachjargon, Druck. Sie zahlen fuer Vertrauen, nicht fuer Preis (Kanon kundentypen.merkmale) | Sie reden zuerst ueber Menschen und Jahre, nicht ueber Zahlen. Das ist der zuverlaessigste Tell im Spiel. |
| `enthusiast` | Kennt die Modellbezeichnung besser als der Haendler, legt die Hand auf die Tuerkante und sucht Lackstufen | `unfall_nachlackierung`, `reparaturbeleg_fehlt`, `scheckheft_fehlt`, `km_stand_zweifel`, `warum_so_guenstig` | Lackschichtmessung, Gutachten, Originalteile, Werksfarbe, vollstaendige Rechnungen | Behauptung ohne Beleg. Er misst nach, und wenn die Zahl nicht passt, ist das Gespraech vorbei | Er erkennt Nachlackierung ohne Werkzeug. Wer ihm ein nachlackiertes Auto als unfallfrei anbietet, verliert ihn dauerhaft. |
| `firmenflotte` | Fragt nach drei gleichen Fahrzeugen, nach Rechnung mit Umsatzsteuer und nach Zahlungsziel | `zahlungsziel`, `netto_preis`, `mengenrabatt`, `termin_zusage` | Termin schriftlich, Rechnung auf Firma, Ersatzfahrzeug bei Ausfall, Mengenpreis statt Einzelnachlass | Unklare Termine. Rechnung und Termin sind ihm wichtiger als der Preis (Kanon kundentypen.merkmale) | Er fragt nach Stueckzahl und Termin im ersten Satz. Das Zahlungsziel kommt immer zuletzt - und ist der eigentliche Haken. |
| `handwerksbetrieb` | Kommt in Arbeitskleidung in der Mittagspause, fragt nach Zuladung und 'kann ich den heute mitnehmen' | `termin_zusage`, `garantie_frage`, `hu_laeuft_ab`, `letzter_preis` | Sofort verfuegbar, Zuladung belegt, Ersatzfahrzeug im Garantiefall, Anhaengerkupplung | Warten. Ein Tag Ausfall kostet ihn mehr als der Aufpreis (Kanon kundentypen.merkmale) | Er nennt einen Termin, keinen Preis. Beim zweiten Besuch weiss der Spieler: hier gilt Verfuegbarkeit vor Rabatt. |
| `fahrschule` | Fragt nach Doppelpedalen, Wartungsfreundlichkeit und ob es den gleich noch zweimal gibt | `mengenrabatt`, `folgegeschaeft`, `garantie_frage`, `hu_laeuft_ab` | Folgegeschaeft schriftlich, Wartung im Haus, gleiche Fahrzeuge nachliefern | Einzelgeschaeft statt Rahmen. Sie verhandelt ueber das naechste Auto, nicht ueber dieses | Sie verhandelt ueber das Folgegeschaeft, nicht ueber den Preis. Wer das begreift, gewinnt vier Verkaeufe statt einem. |
| `pflegedienst` | Enges Budget, fragt nach Betriebskosten und Zuverlaessigkeit, nennt die Zahl der taeglichen Fahrten | `zu_teuer`, `rate_zu_hoch`, `garantie_frage`, `folgegeschaeft` | Rechnung ueber drei Jahre, Garantie, Service im Haus, Finanzierung mit kleiner Rate | Teures Zusatzgeschaeft aufdraengen. Das Budget ist wirklich eng, nicht verhandlungstaktisch eng | Sie nennt Zahlen aus ihrem Betrieb, nicht aus dem Inserat. Dankbarer Stammkunde (Kanon kundentypen.merkmale). |
| `haendler_konkurrent` | Nennt den Einkaufspreis, fragt nach dem Netto und nach Standfahrzeugen, zahlt sofort | `netto_preis`, `standzeit`, `letzter_preis`, `warum_so_guenstig` | Sofortige Zahlung gegen Standfahrzeug; Posten statt Einzelstueck; offene Zahlen | Ihn wie einen Endkunden behandeln. Er kennt die Kalkulation besser als der Spieler (R11 Typ K11) | Er fragt nach dem Netto. Keine Privatperson tut das. Er rettet Liquiditaet und frisst Marge - beides zugleich. |
| `exporthaendler` | Interessiert sich fuer Motor und Getriebe, nicht fuer Lack und Innenraum; fragt nach ganzen Posten | `netto_preis`, `mengenrabatt`, `letzter_preis` | Technik belegt, Posten mit mehreren Fahrzeugen, Papiere vollstaendig, Abholung selbst | Aufbereitung in Rechnung stellen. Optik ist ihm gleichgueltig (Kanon kundentypen.merkmale) | Er laeuft am Lack vorbei und oeffnet die Motorhaube. Fuer Standfahrzeuge mit guter Technik der beste Ausweg. |
| `unentschlossener` | Dritter Besuch, kennt den Hof, fragt dieselbe Frage anders, geht ohne Termin | `nur_umschauen`, `nochmal_drueber_schlafen`, `heute_nicht_kaufen`, `zu_teuer`, `rueckgabe_moeglich` | Eine eingrenzende Frage statt Verkaufsdruck; Reservierung 48 Stunden; konkreter Nachfasstermin | Druck. Reaktanz ist der belegte Mechanismus (R11 Abschnitt 2.6, Stufe C). Ohne Termin gehen lassen heisst verlieren | Er kommt wieder, aber nur mit Termin. Der Spieler lernt: der Abschluss ist nicht heute, der Termin ist heute. |
| `misstrauischer_pruefer` | Bringt eigene Pruefliste und einen Zettel mit Historienabfrage, fragt nach der Fahrzeugnummer | `km_stand_zweifel`, `eigener_gutachter`, `unfall_nachlackierung`, `reparaturbeleg_fehlt`, `historienluecke_frage` | Alles offenlegen, eigenen Gutachter zulassen, Historie am Tisch durchgehen, Luecken selbst benennen | Ausweichen. Wer den eigenen Gutachter ablehnt, bestaetigt seinen Verdacht (R11 Einwand E15, Stufe C) | Er bringt Papier mit. Er belohnt Offenlegung und bestraft Luecken - der einzige Typ, bei dem Ehrlichkeit direkt Geld bringt. |
| `rueckgabe_trickser` | Fragt vor dem Kauf nach Rueckgabe und Kulanz, nicht nach Technik; in der Kundenkartei stehen zwei frueher Faelle | `rueckgabe_moeglich`, `garantie_frage`, `zusage_schriftlich`, `nochmal_drueber_schlafen` | Nichts. Er kauft ohnehin - der Gewinn entsteht danach oder nicht | Klare Schriftform. Jede vage Zusage wird in sechs Wochen zur Forderung (R11 Abschnitt 9) | Er fragt nach Rueckgabe, bevor er nach dem Motor fragt. Wer die Kundenkartei liest, sieht die Vorgeschichte (Kanon kundentypen.merkmale). |
| `oldtimer_sammler` | Fragt nach Zustandsnote, Papieren und Vorbesitzerkette; faehrt mit der Hand ueber den Schweller | `historienluecke_frage`, `reparaturbeleg_fehlt`, `unfall_nachlackierung`, `warum_so_guenstig` | Zustandsnote mit Gutachten, Originalpapiere, Vorbesitzerkette, Werksfarbe - nicht Politur | Politur statt Papiere. Er zahlt fuer Zustandsnote und Papiere (Kanon kundentypen.merkmale) | Er fragt nach der Zustandsnote, nicht nach dem Preis. Er oeffnet den Zugang zum Klassikerkreis Oberdorne (Kanon orte). |

### 4.3 Wie der Spieler lernt, sie zu erkennen

Ein Tell darf nie ein Zufallshinweis sein, er muss aus der Person **folgen** (R12 2.1). Der Spieler lernt in vier Stufen, alle ohne Zahlenbalken:

1. **Der Kanal verrät den halben Typ.** Ein Händlerkollege läuft nicht als Laufkunde auf den Hof, eine Flotte fragt nicht im Anzeigenblatt, ein Exporteur schreibt E-Mails (Abschnitt 5). Wer die Anfrage liest, hat schon eine Vermutung.
2. **Die erste Frage verrät das Leitfeld.** Rate, Preis oder Zeitpunkt – das ist der stärkste Tell, und er ist in jedem Gespräch da.
3. **Die Kundenkartei merkt sich alles.** Nach dem ersten Gespräch steht der Typ mit seinen Einwänden in der Kartei; beim Wiederkauf (`wiederkauf`) weiß der Spieler alles, bei der Empfehlung, wer empfohlen hat.
4. **Die Begründungsliste bestätigt oder widerlegt die Vermutung.** Nach jedem Abschluss sieht der Spieler, welcher Typ es war. Wer den Typ vor der ersten Preisnennung richtig erkannt hat, bekommt das Ereignis `kundentyp_erkannt` mit `richtig: true`; alle 16 einmal richtig erkannt ist der Nachweis `alle_sechzehn_kundentypen_erkannt` – eine Sammelachse ohne Glück, die allein am Lesen hängt.

Die Simulation zeigt, warum sich das lohnt: Dasselbe Vorgehen trifft die Typen sehr verschieden (Tabelle 13.2). Der Händlerkollege schließt beim Lehrbuchvorgehen in 48 % der Gespräche ab, bei der Meisterschaft nur in 8 % – weil das einmalige Halten des Preises, das im Mittel 69 € je Gespräch mehr bringt, den Händler vertreibt: Er hat 4 Punkte Geduld und kein Interesse an einer zweiten Runde. **Wer Typen nicht unterscheidet, spielt bei jedem Typ dasselbe Gespräch – und verliert genau dort, wo es anders laufen müsste.**

---

## 5. (d) Wie der Kunde überhaupt kommt – und was die Anzeige bewirkt

### 5.1 Neun Anfragequellen

| Quelle | Anteil | Geduld × | Abschluss × | Was der Spieler vorher weiß | Reaktionsfenster | Wer kommt (Sim) |
|---|---|---|---|---|---|---|
| Laufkunde auf dem Hof (`laufkunde`) | 24 % | 1,0 | 1,00 | keines - Typ, Budget und Wunsch muessen im Gespraech erfragt werden | sofort | alle Privattypen + handwerksbetrieb |
| Anfrage aus der Onlineboerse (`onlineboerse_anfrage`) | 38 % | 0,9 | 0,85 | Fahrzeug, eine Frage im Text, manchmal der Wohnort; Typ erst beim Termin | Zielwert unter 60 Minuten; ab 8 Stunden sinkt die Abschlussquote um 15 Prozentpunkte, ab 24 Stunden um 30 | alle Privattypen + handwerksbetrieb, pflegedienst, firmenflotte, fahrschule |
| Telefonanfrage (`telefonanfrage`) | 12 % | 0,7 | 1,15 | Stimme, Eile, erste Frage - der Tell kommt frueher als bei jedem anderen Kanal | sofort, sonst verloren | alle Privattypen + handwerksbetrieb |
| Anzeigenblatt (`anzeigenblatt`) | 4 % | 1,3 | 0,95 | nur das Fahrzeug; die Anrufer sind aelter und geduldiger | ein Tag | rentnerpaar, oldtimer_sammler, erstkaeufer, unentschlossener, schnaeppchenjaeger |
| Empfehlung (`empfehlung`) | 9 % | 1,4 | 1,30 | wer empfohlen hat, und damit Typ und Erwartung | zwei Tage | alle Privattypen |
| Wiederkauf eines Stammkunden (`wiederkauf`) | 6 % | 1,5 | 1,45 | alles: Kundenkartei mit Typ, Budget, Einwaenden des letzten Male | offen | alle Privattypen + pflegedienst, fahrschule, handwerksbetrieb |
| Flottenanfrage (`flottenanfrage`) | 3 % | 1,4 | 0,80 | Stueckzahl, Termin, Firma - aber nie das Zahlungsziel | drei Tage | firmenflotte, fahrschule, pflegedienst, handwerksbetrieb |
| Anfrage eines Haendlerkollegen (`haendleranfrage`) | 3 % | 0,6 | 1,20 | er nennt das Fahrzeug und die Standzeit, die er in der Boerse gesehen hat | ein Tag | haendler_konkurrent |
| Exportanfrage (`exportanfrage`) | 1 % | 0,6 | 1,10 | Segment und Preisvorstellung, sonst nichts; oft nur per E-Mail | zwei Tage | exporthaendler |

Die Anteile sind Schätzung; belegt ist nur, dass die Portalanfrage der Massenkanal ist (R11 1.2) und dass deutsche Händler im Schnitt 9 bis 12,5 Arbeitsstunden für eine Antwort brauchen, gegen einen Zielwert von 60 Minuten (R11 1.1, Stufe C; Quelle der Studie nicht auffindbar). Darum hat jede schriftliche Anfrage ein **Reaktionsfenster** in Spielstunden: Wer eine Börsenanfrage über acht Stunden liegen lässt, verliert 15 Punkte Abschlussquote, über 24 Stunden 30 Punkte (Ereignis `anfrage_verfallen`). Das ist kein Echtzeitdruck – das Fenster läuft in Spielzeit und hält an, wenn der Spieler pausiert.

**Mehrfachinteresse statt Auktion** (R12 Abschnitt 5): Bekommt ein Fahrzeug an einem Tag mehr als eine Anfrage, wählt der Spieler, mit wem er spricht – zwei Gespräche je Tagesphase. Die Knappheit ist Zeit, nicht Geld. Wer alle auf morgen schiebt, zahlt einen Tag Standkosten und riskiert, dass einer deterministisch wegbleibt (die Pendlerin braucht den Wagen bis Freitag). Zielwert P13: mindestens 40 % der Spieler entscheiden das zehnmal (Vorbild: 1,6 %).

### 5.2 Die Anzeige: Preisschild, Preislabel, Fotos, Beschreibung

Die Anzeige wirkt über zwei Wege, und beide sind in K1 festgelegt und hier nur verknüpft:

| Element | Wirkung auf die Zahl der Anfragen (K1) | Wirkung im Gespräch (K2) |
|---|---|---|
| **Preisschild** | Anfragewahrscheinlichkeit je Markttag p = p0 × exp(−10 × Preisabweichung vom Inseratsniveau), p0 = 1/56 (K1 `verkaufswahrscheinlichkeit`) | Das Schild ist der Anker – der Händler nennt beim Gebrauchtwagen faktisch zuerst die Zahl (R11 2.1). Ein Kunde kann nie mehr zahlen als das Schild |
| **Preislabel** | Schwellen offen dokumentiert: Toppreis bis −10 %, guter Preis bis −4 %, fairer Preis bis +4 %, erhöht bis +12 %, darüber hoch (K1 `preislabel`) – für Spieler und Kunden-KI identisch | „erhöht“ und „hoch“ lösen `zu_teuer` und `konkurrent_billiger` aus; „Toppreis“ und „guter Preis“ lösen den **harten** Einwand `warum_so_guenstig` aus – ein zu billiges Auto ohne Grund ist ein Warnzeichen (R11 E8) |
| **Fotos** | mindestens 10 Fotos = Faktor 1,0; wenige 0,88; keine 0,70 | Ohne Fotos kommt der Kunde mit weniger Vertrauen (Vorschlag: Startvertrauen −1) |
| **Beschreibung** | unvollständig 0,93 | Was in der Beschreibung steht, gilt als Zusage; eine schöne, falsche Beschreibung ist eine Reklamation mit Ansage (`zusage_nicht_eingehalten`) |
| **Historie offengelegt** | nicht offengelegt 0,95 | Offengelegt +2 % Zahlungsbereitschaft (K1 `vertrauensbonus.vollstaendige_offenlegung`) und der Einwand `historienluecke_frage` wird vorweggenommen |

Daraus entsteht der Zielkonflikt, der das Inserat zu einer Entscheidung macht: **Ein niedriges Schild bringt mehr Anfragen und kürzere Standzeit, aber es deckelt jedes Gespräch.** In der Simulation lassen alle Vorgehen im Mittel 1.000 bis 1.300 € je Abschluss liegen, die der Kunde gezahlt hätte – Lehrbuch 1.186 €, Meisterschaft 1.048 €. Ein Teil davon ist nicht im Gespräch verloren, sondern **am Schild**: dort, wo die Zahlungsbereitschaft über dem Inseratspreis liegt. Genau das zeigt die Begründungsliste nach dem Abschluss („Er hätte 600 € mehr gezahlt – dein Schild lag darunter“), und genau das lernt der Spieler für das nächste Inserat.

Der Text der Anzeige wird nicht frei geschrieben, sondern aus Bausteinen zusammengestellt (Ereignis `inseratstext_verfasst`): Ausstattung, Historie, Zustand, Zugaben. Floskeln wie „läuft einwandfrei“ ohne Beleg sind ein Bauteil mit Folgen – K9 Abschnitt 3 beschreibt sie von der Käuferseite.

---

## 6. (e) Verhandlungszüge

### 6.1 Die Züge des Spielers

| Zug (`id`) | Voraussetzung | Wirkung | Risiko / Preis |
|---|---|---|---|
| Beleg vorlegen (`beleg_vorlegen`) | Der passende Beleg liegt am Fahrzeug (Historie, Serviceheft, HU-Bericht, Gutachten, Werkstattrechnung, Lackmessung, Profilmessung, Vergleichspreise, Kalkulationsblatt) | Der Einwandabzug entfaellt ganz oder teilweise; Vertrauen plus 2 bis 4; kostet 1 Geduld | Kein Risiko, aber endlich: wer einen Beleg nicht hat, kann ihn im Gespraech nicht erfinden. |
| Preis halten mit Begruendung (`preis_halten_mit_begruendung`) | Kalkulationsblatt vorhanden (Untergrenze bekannt) und mindestens ein Beleg schon vorgelegt | Die Kundenforderung sinkt auf die naechste Stufe der ADAC-Treppe (Runde 1 volle Forderung, Runde 2 rund 35 Prozent, Runde 3 rund 12 Prozent); Vertrauen plus 2 | Kostet 2 Geduld statt 1, weil der Kunde eine Absage hoert. |
| Zugabe statt Rabatt (`zugabe_statt_rabatt`) | Die Zugabe ist lieferbar (Werkstattkapazitaet, Teil am Lager) und das Zugestaendnisbudget reicht (rund 25 Prozent des Rohertrags) | Zahlungsbereitschaft steigt um 1,4 bis 1,8 Euro je Euro Aufwand; Vertrauen plus 1 bis 3; der Preis bleibt stehen | Zu viele Zugaben fressen den Rohertrag genauso wie Nachlass, nur langsamer. |
| Frische HU dazu (`frische_hu_dazu`) | HU laeuft in unter sechs Monaten ab oder ist abgelaufen; Pruefstelle hat einen Termin | Kosten 163 Euro, Wirkung 260 Euro, Wirkungsgrad 1,6; der Einwand hu_laeuft_ab verschwindet vollstaendig | Rund 20 Prozent der Fahrzeuge fallen durch; bei Zustandsstufe 4 sind es 55 Prozent. |
| Garantie zwoelf Monate (`garantie_anbieten`) | Fahrzeugalter unter 12 Jahren und kein Bauteil auf Zustandsstufe 4 (sonst versichert der Anbieter nicht) | Kosten 220 Euro, Wirkung 400 Euro, Wirkungsgrad 1,8 - die beste Zugabe; senkt das eigene Reklamationsrisiko um 15 Prozent | Die Garantie ersetzt die Gewaehrleistung nicht (R2 Abschnitt 3). |
| Winterradsatz dazu (`winterradsatz_dazu`) | Passender Satz im Teilelager (Kanon orte.teilelager_dornegg) | Kosten 320 Euro, Wirkung 520 Euro, Wirkungsgrad 1,6 | Lagerbestand ist endlich. |
| Service neu (`service_neu`) | Werkstattkapazitaet frei (Hebebuehne) oder Auftrag an Kessel gegenueber | Kosten 280 Euro, Wirkung 420 Euro, Wirkungsgrad 1,5; beginnt eine neue Historie und entkraeftet scheckheft_fehlt teilweise | Bindet eine Hebebuehne, die 250 Euro Deckungsbeitrag je Markttag bringen koennte (preismodell servicegeschaeft) - die wahren Kosten sind hoeher als die 280 Euro |
| Ueberfuehrung und Zulassung (`ueberfuehrung_und_zulassung`) | Zulassungsstelle hat einen Termin (Kanon orte.zulassungsstelle, Figur mila_brehm) | Kosten 110 bis 180 Euro, Wirkung 250 Euro, Wirkungsgrad 1,4 bis 2,3; beim Handwerksbetrieb und bei der Flotte der Terminloeser | Kostet Zeit im Tagesbudget, nicht nur Geld. |
| Tankfuellung (`tankfuellung`) | Immer | Kosten 90 Euro, Wirkung 90 Euro, Wirkungsgrad 1,0, aber Vertrauen plus 2 - eine reine Geste | Wirkungsgrad 1,0 heisst: wirtschaftlich gleichwertig zum Nachlass. |
| Finanzierung vermitteln (`finanzierung_anbieten`) | Kunde hat kein Barbudget in Hoehe des Preises; Bank liefert eine Zusage (Figur sibel_arlan) | Budgetdeckel steigt um 15 Prozent (preismodell zahlungsbereitschaft.budget_deckel_mit_finanzierung); Provision 200 bis 600 Euro einmalig; Vermittlungsquote rund 25 Prozent | Haendlerfinanzierung erzeugt verbundene Vertraege und damit ein 14-taegiges Widerrufsrecht, das den Kaufvertrag mit erfasst (R11 Abschnitt 7) - ein finanzierter Verkauf ist zwei Wochen nicht sicher |
| Laufzeit verlaengern (`laufzeit_verlaengern`) | Finanzierung laeuft; Laufzeit unter 60 Monaten | Die Rate sinkt, der Preis bleibt; der Einwand rate_zu_hoch verschwindet | Nur ehrlich, wenn die Gesamtkosten mitgezeigt werden. |
| Anzahlung senken (`anzahlung_senken`) | Finanzierung laeuft oder Inzahlungnahme deckt die Anzahlung | Die Einstiegshuerde sinkt; beim Ratenkaeufer oft der Abschlussgrund | Hoehere Restschuld, hoeheres Ausfallrisiko der Bank - bei Ablehnung ist der Verkauf weg, nicht nur die Finanzierung |
| Inzahlungnahme offen bewerten (`inzahlungnahme_bewerten`) | Kunde hat ein Altfahrzeug und es ist besichtigt (stiller Rundgang) | Angebot = Marktwert minus Aufbereitung minus erwartete Standkosten minus Gewaehrleistungsruecklage minus Zielrohertrag; Vertrauen plus 3, wenn die Posten gezeigt werden | Der Altwagen geht in den eigenen Bestand und kostet ab morgen Standkosten. |
| Zugabe auf den Altwagen (`inzahlungnahme_zugabe`) | Inzahlungnahme angeboten und Kunde hat widersprochen | HU oder kleine Reparatur am Altwagen uebernehmen: 163 bis 300 Euro statt 500 bis 900 Euro Preisluecke | Arbeit an einem Fahrzeug, das man noch nicht besitzt. |
| Preisnachlass (`preisnachlass`) | Preis bleibt ueber der Untergrenze | Ein Euro Nachlass ist ein Euro weniger Rohertrag. | Der erste Nachlass erhoeht die Forderung in der naechsten Runde (R11 Einwand E1). |
| Sachlicher Termin (`zeitdruck_sachlich`) | Ein echter Termin existiert: Grosshandelstermin, Auktionstag, auslaufende HU, Monatsende | Die Kundenforderung sinkt um rund 30 Prozent; keine Vertrauenskosten, weil der Grund nachpruefbar ist | Der Termin muss echt sein. |
| Kuenstliche Dringlichkeit (`zeitdruck_fiktiv`) | Immer moeglich - und immer falsch | Kurzfristig Druck, danach Vertrauen minus 3 und Geduld minus 3 | Reaktanz: wer sich gedraengt fuehlt, verteidigt seine Entscheidungsfreiheit (R11 Quelle 45). |
| Offene Abschlussfrage (`abschlussfrage_offen`) | Alle harten Einwaende erledigt | Prueft die Abschlussbedingung. | Wenn die Bedingung nicht erfuellt ist, nennt der Kunde den fehlenden Punkt - das ist Information, kein Verlust. |
| Alternativfrage (`abschlussfrage_alternativ`) | Mindestens zwei echte Alternativen vorhanden (Farbe, Servicepaket, Termin, Finanzierung) | Wie die offene Frage, zusaetzlich plus 1 Vertrauen, weil sie Entscheidungsfreiheit laesst | Als Scheinalternative erkennbar, wenn eine der beiden Optionen nicht existiert - dann wirkt sie wie Druck |
| Abschlussdruck (`abschluss_druck`) | Immer moeglich | Erzwingt die Pruefung sofort; bei erfuellter Bedingung schneller Abschluss | Vertrauen minus 2 und Geduld minus 2. |
| Bedenkzeit mit Termin (`bedenkzeit_mit_termin`) | Kunde hat nochmal_drueber_schlafen, partner_fragen oder heute_nicht_kaufen vorgebracht | Vertrauen plus 3, Folgetermin in 2 bis 4 Tagen, Kunde kommt mit Erinnerung und einem Punkt mehr Vertrauen zurueck | Kostet 2 bis 4 Tage Standkosten (50 bis 100 Euro) und das Fahrzeug bleibt im Bestand. |
| Reservierung 48 Stunden (`reservierung_48h`) | Kein zweiter Interessent mit Frist im Mehrfachinteresse | Vertrauen plus 3; das Fahrzeug wird aus dem Inserat genommen | Zwei Tage ohne Anfragen plus Standkosten. |
| Probefahrt anbieten (`probefahrt_anbieten`) | Fahrzeug fahrbereit, Probefahrtvereinbarung vorhanden, Versicherung geklaert | Vertrauen plus 2, Geduld plus 1; der einzige Schritt, der Begeisterung erzeugt (R11 Abschnitt 1.3) | Macht Maengel der Stufen 3 und 4 in Motor, Getriebe, Fahrwerk und Bremsen hoerbar (Kanon pruefstufen.probefahrt). |
| Eigenen Gutachter zulassen (`eigenen_gutachter_zulassen`) | Immer - und immer richtig | Vertrauen plus 4; beim misstrauischen Pruefer die Abschlussbedingung | Deckt alles auf, was man selbst uebersehen hat. |
| Abschlussblatt falten (`blatt_falten`) | Finanzierung laeuft und der Kunde hat das Leitfeld Rate | Nur Anzahlung und Rate sichtbar; der Preis bleibt hoch; Zusatzgeschaeftsquote plus 10 Punkte | Ruf bei Kaeufern minus 3, Rueckgaberisiko plus 8 Prozentpunkte. |
| Mangel verschweigen (`mangel_verschweigen`) | Ein bekannter Mangel ist nicht offenlegungspflichtig markiert oder wird trotzdem verschwiegen | Sofortiger Vorteil in Hoehe des Einwandabzugs | Reklamationsrisiko mal 2,4; Ruf minus 6; Entdeckung nicht per Wuerfel, sondern deterministisch: Kundenwissen ab Stufe 2 erkennt Maengel, ab Stufe 3 Historienluecken; die Beweislastumkehr laeuft 12 Monate (R2 Abschnitt 2). |
| Bewusst gehen lassen (`gehen_lassen`) | Der naechste moegliche Abschluss liegt unter der Untergrenze, oder der Kunde ist ein Warnzeichenfall | Keine Kosten ausser einem Tag Standzeit; Eintrag in der Kundenkartei; der Kunde kommt in 2 bis 5 Tagen wieder, wenn er das Fahrzeug wirklich braucht | Ein Verkauf unter der Untergrenze ist kein Verkauf, sondern eine Spende. |
| Bedingung stellen (`bedingung_stellen`) | Warnzeichen vorhanden: Barzahlung ab 10.000 Euro, Kontakt nur per E-Mail, Datenabschoepfung, kostenpflichtiger Fahrzeugbericht | Das Geschaeft laeuft weiter, aber nur per Ueberweisung, nur mit Vereinbarung oder nur mit Identitaetsnachweis | Kostet 1 Vertrauen bei seriosen Kunden. |
| Sachlich absagen (`absage_sachlich`) | Warnzeichen bestaetigt (zwei Indizien) oder Geldwaescherisiko | Kein Geschaeft, kein Schaden; Eintrag in der Kundenkartei | Ruf bei Kaeufern minus 1. |
| Hausverbot (`hausverbot`) | Dritter bestaetigter Warnzeichenfall mit derselben Person | Die Person erscheint nicht mehr | Ruf bei Kaeufern minus 4 und ein moeglicher Pressebericht (Figur derya_kolbe). |
| Schnellverkauf (`schnellverkauf`) | Kundenangebot liegt ueber der Untergrenze | Eine Eingabe. | Nie besser als das geführte Gespraech, aber immer ehrlich (R12 Abschnitt 4, Regel a). |
| An Verkaeufer delegieren (`delegieren`) | Angestellter Verkaeufer vorhanden (ab Haendlerrang 3) | Das Gespraech laeuft nach denselben Regeln mit dessen Werten - sichtbar schlechter als beim geuebten Spieler | Keine Sonderrechte fuer die KI (Kanon-Leitplanke). |

### 6.2 Die Züge des Kunden

| Zug (`id`) | Voraussetzung | Wirkung | Risiko / Preis |
|---|---|---|---|
| Forderung stellen (`kunde_forderung_stellen`) | Preis liegt ueber der Zahlungsbereitschaft des Kunden | Nennt einen Preis nach der ADAC-Treppe: Runde 1 die volle Forderung, Runde 2 rund 35 Prozent davon, Runde 3 rund 12 Prozent | Jede Runde kostet IHN Geduld, steigend: 1, 2, 3 (Potionomics-Vorbild, R12 Abschnitt 1.1). |
| Einwand vorbringen (`kunde_einwand_vorbringen`) | Ein Ausloeser aus dem Einwandkatalog ist erfuellt | Senkt die eigene Zahlungsbereitschaft um den Abzug, bis der Einwand behandelt ist; harte Einwaende verhindern den Abschluss ganz | Einwaende sind Kaufsignale (R2 Abschnitt 14): wer gar keinen Einwand hat, kauft meistens auch nicht |
| Vergleichsangebot zeigen (`kunde_vergleich_zeigen`) | Kundenwissen ab Stufe 2 und Preislabel erhoeht oder hoch | Senkt die Zahlungsbereitschaft um 400 Euro, bis der Vergleich geoeffnet ist | Kunden nennen haeufig einen niedrigeren Preis, als sie tatsaechlich zu zahlen bereit waeren (R11 Quelle 44) - der Vergleich ist oft schwaecher, als er klingt |
| Gutachter holen (`kunde_gutachter_holen`) | Kundentyp misstrauischer_pruefer, enthusiast, oldtimer_sammler oder rentnerpaar | Deckt alle Maengel der Pruefstufe Gutachten auf, auch verschwiegene; kostet den Kunden 100 bis 150 Euro | Fuer den Spieler ist das der Moment der Wahrheit - und bei ehrlicher Arbeit ein Vertrauensgewinn von 4 Punkten |
| Gehen (`kunde_gehen`) | Geduld auf null, oder Vertrauen unter 3, oder dreimal Druck erlebt | Kein Abschluss; Eintrag in der Kundenhistorie; Wiederkommen in 2 bis 5 Tagen mit einem Punkt weniger Vertrauen | Fuer den Spieler ein Tag mehr Standzeit, keine verlorene Partie (R12 Abschnitt 2.3). |
| Zusatzgeschaeft von selbst erfragen (`kunde_zusatzgeschaeft_erfragen`) | Stimmungsstufe entschlossen (Vertrauen 9 oder 10) | Der Kunde nennt selbst ein Zusatzgeschaeft; Abschlussquote plus 25 Punkte | Nur erreichbar ueber Belege und Zugestaendnisse. |

### 6.3 Warum Zugaben besser sind als Nachlass – und wo das aufhört

| Zugabe | Aufwand | Wirkung beim Kunden | Wirkungsgrad | Herkunft |
|---|---|---|---|---|
| Preisnachlass | 1 € | 1 € | **1,00** | Bezugswert |
| Garantie zwölf Monate | 220 € | 400 € | 1,82 | Garantieprodukt 150 bis 400 € je Jahr (R1 Q28, R2 3); Händlereinkauf nicht belegt |
| Winterradsatz | 320 € | 520 € | 1,63 | Kundenwert 500 bis 1.000 € (R11 2.5, Quelle 37, Stufe C) |
| Frische HU | 163 € | 260 € | 1,60 | HU-Kosten 163 € (R2 6) |
| Smart Repair | 190 € | 300 € | 1,58 | Schätzung |
| Service neu | 280 € | 420 € | 1,50 | Schätzung; bindet eine Hebebühne (K10) |
| Überführung und Zulassung | 180 € | 250 € | 1,39 | Schätzung |
| Tankfüllung | 90 € | 90 € | 1,00 | eine reine Geste: wirtschaftlich gleich Nachlass, aber Vertrauen +2 |
| Volle Lackierung statt Smart Repair | 640 € | 300 € | 0,47 | die schlechte Antwort auf `stossstange_lackieren` |

Der Lehrsatz – *ein Euro Nachlass ist ein Euro weg, ein Euro Zugabe ist 1,4 bis 1,8 Euro wert* – ist in der Richtung belegt (Zugaben kosten den Händler oft weniger, als sie dem Käufer bringen, R11 2.5), in der Höhe Schätzung. Zwei Grenzen verhindern, dass er zur dominanten Strategie wird:

1. **Das Zugeständnisbudget:** höchstens 25 % des Rohertrags, den das Fahrzeug zum Schildpreis trägt (`zugestaendnisbudget_anteil_vom_rohertrag`). Danach sind Zugaben gesperrt.
2. **Zugaben fressen den Rohertrag auch, nur langsamer.** Die Simulation belegt das: Wer *nur* mit Zugaben antwortet, schließt am häufigsten ohne Nachlass ab (70 % der Abschlüsse), verdient aber mit 1.276 € je Gespräch **weniger** als das Lehrbuch (1.482 €) und sogar weniger als wer nur Belege vorlegt (1.307 €) – und doppelt so viel wie wer nur Nachlass gibt (620 €). Genau diese Reihenfolge verlangt die Kalibrierungsregel in `offene_kalibrierung`: Zugabe über Nachlass, aber unter dem Lehrbuch.

### 6.4 Wann Nicht-Verkaufen die richtige Entscheidung ist

**Ein Verkauf unter der Untergrenze ist kein Verkauf, sondern eine Spende.** Der Zug `gehen_lassen` kostet nichts außer einem Tag Standzeit und einem Eintrag in der Kundenkartei; der Kunde kommt in zwei bis fünf Tagen wieder, wenn er das Fahrzeug wirklich will – mit einem Punkt weniger Vertrauen. Der Spieler soll Nein sagen, wenn:

1. **Das beste Angebot des Kunden unter der Untergrenze liegt und das Zugeständnisbudget aufgebraucht ist.** Vorher versucht der gute Spieler, die Lücke mit einer Zugabe zu überbrücken, die die Zahlungsbereitschaft hebt statt den Preis zu senken. Erst wenn das nicht reicht, ist Gehenlassen richtig. In der Simulation lässt das Lehrbuch 40 von 1.000 Kunden bewusst gehen; blindes Zustimmen verkauft dagegen 82-mal unter der Untergrenze.
2. **Ein Händler weniger bietet als der Großhandel.** Dann ist der Großhandel der bessere Ausgang.
3. **Ein Kunde Bedingungen stellt, die das Risiko verschieben**: unbegrenzte Wochenendprobefahrt ohne Papier (Reklamationsrisiko ×1,6), Rückgabezusage ohne Rechtsgrundlage (×1,8), Zahlungsziel ohne Sicherheit. Hier ist nicht „Nein“ die richtige Antwort, sondern eine **Bedingung** (nur mit Vereinbarung, nur gegen Überweisung) – die erste von drei Stufen Bedingung, Absage, Hausverbot (R11 5, Vorschlag Claude; wie deutsche Händler ablehnen, ist nirgends dokumentiert, Lücke L6).
4. **Der Rest der Verhandlung den Ruf kostet.** Wer das dritte Mal hart gefragt wird und keinen Beleg hat, gewinnt durch ein viertes „vertrauen Sie mir“ nichts.

Wann es **falsch** ist: wenn die Untergrenze nur deshalb hoch erscheint, weil der Spieler die schon bezahlten Standkosten einrechnet. Das ist der Sunk-Cost-Fehler, und die Fahrzeugkarte zeigt ihn: Untergrenze und bisherige Standkosten stehen getrennt.

---

## 7. (f) Ehrlichkeit und Grauzone

### 7.1 Drei Stufen

| Stufe | Beispiel im Katalog | Sofortiger Vorteil | Folge |
|---|---|---|---|
| **Beschönigen** – nichts Falsches, aber das Unbequeme klein | `garantie_verharmlosen` „Da geht nichts kaputt“, `km_kleinreden`, `rate_nur_rate_zeigen` (das gefaltete Blatt) | der Einwand ist schneller vom Tisch | Reklamationsrisiko ×1,25 bis ×1,4, Vertrauen −2, Ruf bei Käufern −2 bis −3 |
| **Verschweigen** – eine Frage nicht oder ausweichend beantworten | `scheckheft_ausweichen`, `luecke_wegwischen`, `guenstig_ausweichen` | keiner – der Abzug bleibt, und harte Einwände bleiben offen | Vertrauen −3, Geduld −2; beim misstrauischen Prüfer ist das Gespräch praktisch vorbei |
| **Lügen** – Falsches behaupten | `unfall_verschweigen` „Nein, unfallfrei“ beim Unfallwagen, `zusage_blind_unterschreiben`, `bar_grosser_rabatt` „ohne Rechnung“ | der volle Einwandabzug (beim Unfall bis 900 €, skaliert) | **Täuschung**: Reklamationsrisiko ×2,4 bis ×2,8, Ruf −4 bis −6; wird sie entdeckt, Rückabwicklung |

### 7.2 Die Entdeckung ist eine Rechnung, kein Würfel

Ob eine Täuschung auffliegt, folgt aus der Lage (`_taeuschung_entdeckt` in der Simulation, Vorschlag Claude):

* Der Kunde weiß genug (Wissen ≥ 2) → entdeckt.
* Der Kunde ist ein Typ, der prüft: misstrauischer Prüfer, Enthusiast, Oldtimersammler, Rentnerpaar (bringt den eigenen Gutachter) → entdeckt.
* Ein Technikbauteil steht auf Stufe 3 oder schlechter → es geht innerhalb der Beweislastzeit kaputt → entdeckt.

Entdeckt heißt: Rückabwicklung. Der Kaufpreis geht zurück, das Fahrzeug kommt zurück, am Händler bleiben Wertverlust, Transport, Zulassung, Anwalt und Ausfallzeit hängen – geschätzt 18 % des Preises (`rueckabwicklung_kostenanteil_vom_preis`; keine Quelle beziffert das). Arglistiges Verschweigen hebt jeden Gewährleistungsausschluss auf (R2 2, R11 Quelle 29). Dazu kommen Ruf und – bei Kilometerstand oder Unfall in großem Stil – Anzeige (Ruf bei Behörden −4, möglicher Pressebericht durch die Figur Derya Kolbe).

### 7.3 Das Ergebnis: die Grauzone lohnt sich nicht

| Kennzahl (1.000 Gespräche) | Graubereich | Lehrbuch |
|---|---|---|
| Täuschungen | 75 | 0 |
| davon entdeckt | 56 (74,7 %, Verhältnis 2,9 zu 1) | – |
| Vorteil der Täuschungen am Tag des Verkaufs | 74.192 € | – |
| Kosten der aufgedeckten Täuschungen | 136.399 € | – |
| Deckungsbeitrag je Gespräch nach Reklamation | **838 €** | **1.482 €** |

Der Graubereich verliert gegen das Lehrbuch 644 € je Gespräch – nicht weil Lügen verboten ist, sondern weil es teurer ist, als es bringt. Das Zielverhältnis von 3 zu 1 aus P12 wird mit 2,9 zu 1 knapp verfehlt (Abschnitt 14). Die ehrlichen Vorgehen der Simulation (Lehrbuch, Meisterschaft, Festpreis, Kurzgespräch, Delegiert, nur Belege, nur Zugaben) täuschen in keinem einzigen der 1.000 Gespräche – das prüft der Test `test_ehrliche_vorgehen_taeuschen_nie`.

### 7.4 Die Regel aus R3: kein Betrugsweg früher oder leichter als sein ehrlicher Gegenpart

Das Vorbild belohnt den Betrug: `fraud` 88,4 % bei 10,5 % Entdeckung (R6 Befund 7), *Car Dealer Simulator* `SleazySalesman` 77,3 % (Deutung unsicher). K2 dreht das um, auf drei Ebenen:

1. **Im Gespräch:** Jede schlechte Antwort hat eine gute Antwort daneben, die mindestens genauso schnell ist (eine Eingabe). Für den Unfallwagen ohne Gutachten gibt es die ehrliche Lackmessung, für das fehlende Scheckheft die Ersatzbelege oder den neuen Service.
2. **In den Nachweisen:** K2 führt keinen einzigen Nachweis für Täuschung. Der ehrliche Weg hat einen eigenen (`ehrlicher_weg_nachgewiesen` „Nichts verschwiegen“), ohne Mengenschwelle. Was K3 an Grauzonen-Erfolgen führt, muss später und schwerer sein als dieser (R3 7 Nr. 11).
3. **In der Rechnung:** siehe 7.3.

---

## 8. (g) Zusatzgeschäfte

| Zusatzgeschäft (`id`) | Quote | Erlös | Aufwand | Deckungsbeitrag | Voraussetzung | Nebenwirkung |
|---|---|---|---|---|---|---|
| Garantie zwoelf Monate (`garantieverlaengerung_12m`) | 35 % | 375 € | 225 € | **150 €** | Fahrzeugalter unter 12 Jahren, kein Bauteil auf Zustandsstufe 4 | Senkt das eigene Reklamationsrisiko um 15 Prozent |
| Garantie vierundzwanzig Monate (`garantieverlaengerung_24m`) | 14 % | 640 € | 400 € | **240 €** | Fahrzeugalter unter 9 Jahren, Zustandsstufe 1 oder 2, lueckenlose Historie | Senkt das eigene Reklamationsrisiko um 25 Prozent |
| Finanzierung vermitteln (`finanzierung`) | 25 % | 380 € | 0 € | **380 €** | Kunde ohne vollstaendiges Barbudget; Bankzusage | 14-taegiges Widerrufsrecht auf den gesamten Kaufvertrag (R11 Abschnitt 7) - der Verkauf ist zwei Wochen nicht sicher |
| Leasing fuer Gewerbekunden (`leasing_gewerblich`) | 15 % | 420 € | 0 € | **420 €** | Kundentyp firmenflotte, handwerksbetrieb, fahrschule oder pflegedienst | Kein Widerrufsrecht bei gewerblichen Kunden |
| Winterradsatz verkaufen (`winterradsatz_verkauf`) | 18 % | 560 € | 320 € | **240 €** | Satz im Teilelager, Monat September bis Maerz | Als Zugabe verschenkt bringt derselbe Satz 520 Euro Zahlungsbereitschaft - verkauft bringt er 240 Euro Deckungsbeitrag. |
| Pflegepaket (`pflegepaket`) | 12 % | 140 € | 80 € | **60 €** | keine | keine |
| Erste Inspektion im Haus (`erste_inspektion`) | 22 % | 310 € | 215 € | **95 €** | Eigene Werkstatt mit freier Hebebuehne | Bindet den Kunden an die Werkstatt - und das Servicegeschaeft traegt ueber 60 Prozent des Deckungsbeitrags eines Autohauses (R1 Q42, ZDK). |
| Zulassung uebernehmen (`zulassung_uebernehmen`) | 40 % | 150 € | 110 € | **40 €** | Termin bei der Zulassungsstelle | Kostet Zeit im Tagesbudget; als Zugabe ist derselbe Vorgang 250 Euro Zahlungsbereitschaft wert |
| Anhaengerkupplung nachruesten (`anhaengerkupplung`) | 8 % | 690 € | 510 € | **180 €** | Kundentyp handwerksbetrieb, familie oder oldtimer_sammler; Werkstattkapazitaet | Zwei Markttage Werkstatt, also auch zwei Tage Standkosten |
| Altwagen in Zahlung nehmen (`altwagen_inzahlungnahme`) | 30 % | 0 € | 0 € | **480 €** | Kunde hat ein Altfahrzeug; Stellplatz frei; Liquiditaet fuer die Anrechnung | Der Deckungsbeitrag entsteht erst beim Wiederverkauf, also in 40 bis 90 Markttagen - und bis dahin kostet der Wagen Standkosten. |

Belegt sind nur zwei Quoten: Garantieprodukt 35 % und Finanzierungsvermittlung 25 % (K1 `gewaehrleistung.garantieprodukt`, `finanzierung.vermittlungsquote`, Schätzung aus R2). Die Provision der Finanzierung ist nicht beziffert; R2 schätzt 200 bis 600 € einmalig. **Die US-Zahlen aus R11 Abschnitt 7 (F&I-Rohertrag 2.515 $ je Fahrzeug) werden ausdrücklich nicht übernommen** – sie liegen über dem deutschen Fahrzeug-Rohertrag, und mit ihnen kippte die Wirtschaft Richtung „nur noch Finanzierung verkaufen“.

Drei Regeln:

1. **Leitplanke:** Der Deckungsbeitrag der Zusatzgeschäfte eines Verkaufs ist auf 55 % des Fahrzeugrohertrags gedeckelt. In der Simulation bringt das Lehrbuch 165 € je Abschluss, die Meisterschaft 261 € – gegen 2.306 und 2.581 € Rohertrag. Das Fahrzeug bleibt das Geschäft.
2. **Die Quote hängt an der Stimmung, nicht am Glück.** Jeder Kunde bringt seine Annahmeschwellen beim Betreten des Hofs mit (Teil der Zusammensetzung, nicht des Ausgangs). Ein zugewandter Kunde nimmt mit +10 Punkten an, ein entschlossener mit +25 Punkten. Wer das Vertrauen durch Belege aufgebaut hat, verkauft auch die Garantie.
3. **Finanzierung nur, wo sie gebraucht wird.** Sie hebt nicht den Wert, den der Kunde dem Auto beimisst, sondern seine Budgetgrenze (`budget_deckel_mit_finanzierung` 1,15). Einem Barzahler, der nicht nach der Rate fragt, wird keine Finanzierung aufgeschwatzt. Und: Händlerfinanzierung erzeugt verbundene Verträge mit 14-tägigem Widerrufsrecht (R11 1.2) – ein finanzierter Verkauf ist zwei Wochen lang nicht sicher.

**Vor oder nach der Unterschrift?** Vor der Unterschrift ist die Quote höher, weil das Paket noch offen ist, aber ein abgelehntes Zusatzangebot kann den Hauptabschluss kippen (Vertrauen −1). Nach der Unterschrift ist der Hauptabschluss sicher, die Quote aber um 10 Punkte niedriger (Vorschlag Claude; in der Simulation noch nicht als eigene Wahl abgebildet, Abschnitt 14).

---

## 9. (h) Reklamation und Gewährleistung – die Schleife nach dem Verkauf

Der Fehler passiert im Gespräch, die Rechnung kommt Wochen später (R11 9). Genau diese Verzögerung fehlt den Vorbildern und ist nach R6 deren größte Lücke. Darum ist die Nachbetreuung eine eigene Schleife mit zwei sichtbaren Uhren auf jedem verkauften Fahrzeug:

* **Haftungsuhr:** 24 Monate Sachmängelhaftung, auf 12 Monate verkürzbar nur mit gesonderter Vereinbarung (R2 2; Posten `gewaehrleistung_verkuerzt` −1 %).
* **Beweislastuhr:** 12 Monate, in denen der Händler beweisen muss, dass der Mangel bei Übergabe nicht da war. Eine Notlösung aus K10 (hält 60 bis 180 Markttage) fällt sicher in diese Zeit.

### 9.1 Reklamationsgründe

Die Gewichtung folgt der Streitstatistik, nicht der Schlagzeile: technische Mängel 1.382 von 1.666 Fällen, Unfallschaden an zweiter Stelle, falscher Kilometerstand 26 von 1.980 (R2 18).

| Grund (`id`) | Anteil | Frist (Tage) | Forderung | Entsteht aus | Vermeidbar durch |
|---|---|---|---|---|---|
| Motorschaden (`technik_motor`) | 24 % | 20–180 | 800–4.200 € | Zustandsstufe 3 oder schlechter bei motor, oder Notloesung im Motor | Reparatur vor dem Verkauf, Offenlegung, Garantieprodukt |
| Getriebeschaden (`technik_getriebe`) | 15 % | 30–240 | 900–3.600 € | Zustandsstufe 3 oder schlechter bei getriebe | Probefahrt durch den Kunden (deckt Getriebe auf), Offenlegung |
| Elektrikfehler (`technik_elektrik`) | 13 % | 7–120 | 250–1.400 € | Zustandsstufe 3 oder schlechter bei elektrik, oder Wasserschaden | Vollcheck vor dem Verkauf; Wasserschaden ist immer offenlegungspflichtig |
| Bremsen und Fahrwerk (`technik_bremsen_fahrwerk`) | 18 % | 5–90 | 180–1.100 € | Zustandsstufe 3 oder schlechter bei bremsen oder fahrwerk | Sichtpruefung und Probefahrt decken beides auf - der vermeidbarste Fall |
| Verschwiegener Unfallschaden (`unfall_verschwiegen`) | 18 % | 14–400 | 1.500–9.000 € | fahrzeug.unfall ueber Bagatellniveau und nicht offengelegt; Entdeckung deterministisch durch Kundengutachten, Werkstattbesuch oder Weiterverkauf | Konkrete, gesondert vereinbarte Offenlegung - ein Pauschalhinweis genuegt nicht (LG Koeln 18 O 329/25) |
| Falscher Kilometerstand (`km_stand_falsch`) | 2 % | 30–600 | 2.000–12.000 € | fahrzeug.tacho_manipuliert und weiterverkauft ohne Nachweis | HU-Standabgleich vor dem Ankauf (Kanon-Ereignis tachomanipulation_nachgewiesen) |
| Zusage nicht eingehalten (`zusage_nicht_eingehalten`) | 5 % | 3–45 | 120–900 € | Zugesagte Nacharbeit oder Zugabe ohne Termin im Vertrag | Zugesagte Nacharbeiten mit Termin schriftlich in die Unterlagen (R11 Abschnitt 1.2 Schritt 10) |
| Papiere oder Schluessel unvollstaendig (`papiere_unvollstaendig`) | 3 % | 1–21 | 80–600 € | Uebergabe ohne ZB I, ZB II, HU-Bericht, Serviceheft oder alle Schluessel | Uebergabeprotokoll mit Schluesselzahl und bekannten Maengeln (R11 Quelle 32) |
| Zugesagtes Zubehoer fehlt (`zubehoer_fehlt`) | 2 % | 1–30 | 150–900 € | Winterradsatz, zweiter Schluessel oder Pflegepaket zugesagt, aber nicht uebergeben | Zugesagte Zugaben schriftlich in den Kaufvertrag (R11 Abschnitt 2.5, alle Quellen betonen das) |

### 9.2 Lösungen

| Lösung (`id`) | Kosten (Anteil der Forderung) | Kunde zufrieden | Ruf bei Käufern |
|---|---|---|---|
| Nacherfuellung (`nacherfuellung`) | 75 % | ja | +0 |
| Minderung (`minderung`) | 55 % | ja | -1 |
| Kulanz (`kulanz`) | 45 % | ja | +1 |
| Ruecktritt und Rueckabwicklung (`ruecktritt`) | 100 % | nein | -3 |
| Schiedsstelle (`schiedsstelle`) | 80 % | nein | -2 |
| Anzeige und Behoerde (`anzeige`) | 160 % | nein | -6 |

### 9.3 Ablauf und Entscheidungen

```
fahrzeug_verkauft ─▶ (Tage bis Monate) ─▶ reklamation_eingegangen
   ─▶ gewaehrleistungsfall_geprueft (innerhalb_beweislast ja/nein)
   ─▶ Entscheidung des Spielers: Nacherfüllung · Minderung · Kulanz · Rücktritt verweigern
   ─▶ reklamation_bearbeitet ─▶ Bewertung, Ruf, Empfehlung oder Schiedsstelle
```

Die Entscheidungen haben echte Zielkonflikte: **Kulanz** ist am billigsten (45 % der Forderung) und bringt Ruf, ist aber freiwillig und ohne Rechtsanspruch (R11 Quelle 62). **Nacherfüllung** kostet 75 % und bindet die Werkstatt (K10). **Rücktritt verweigern**, wo der Kunde im Recht ist, endet bei der Schiedsstelle (rund 90 % im Vorverfahren erledigt, 42 % Einigung, R2 18) mit 80 % Kosten und Ruf −2. Wer innerhalb der Beweislast einen Mangel abstreitet, verliert fast immer.

Was der Spieler im Gespräch dafür tun kann, steht in der Spalte „vermeidbar durch“: offenlegen, Garantie dazu (Reklamationsrisiko ×0,85), Zusagen schriftlich mit Termin (`zusage_schriftlich_gegeben`), alle Papiere und Schlüssel übergeben. Der Nachweis `reklamation_sauber_geloest` (fünf Reklamationen, jede mit zufriedenem Kunden) macht die Schleife zu einer eigenen Könnensebene; `mengen_nur_mit_qualitaet` (fünfzig Verkäufe ohne Reklamation) sorgt dafür, dass Menge nur mit Qualität zählt.

---

## 10. (i) Meisterschaft: woran der Spieler nach 20 Stunden merkt, dass er besser verhandelt

In keinem der 19 erfolgsgemessenen Spiele gibt es einen Erfolg für Verhandlungsqualität oder Schätzgenauigkeit (R12 2.6, 919 Erfolge geprüft). Die Fertigkeitsforschung sagt, was hilft: Übung mit sofortiger, genauer Rückmeldung auf **Teilfertigkeiten** (R12 2.6, Quellen 85 bis 87; alles hier ist Übertragung, nicht Befund). Darum misst K2 vier Teilfertigkeiten – und zeigt keine davon als Balken.

| Teilfertigkeit | Woran der Spieler es merkt | Simulation: Lehrbuch → Meisterschaft |
|---|---|---|
| **Lesen** – die Zahlungsbereitschaft vorher schätzen | Die Zeile „Deine Schätzung … % daneben“ in der Begründungsliste wird kleiner; der Verlauf der letzten 20 Schätzungen steht im Tagebuch, nie überschrieben | Abweichung 1,57 % → 0,73 % (Ziel P7: mindestens 30 % besser, erreicht 54 %) |
| **Vorwegnehmen** – Einwände entstehen gar nicht erst | Der Kunde fragt seltener; Gespräche werden kürzer, ohne dass etwas fehlt | Lehrbuch und Meisterschaft legen in 100 % der Abschlüsse mindestens einen Beleg vor |
| **Halten** – den Preis halten, wo es trägt, und loslassen, wo nicht | Weniger Nachlass, gleicher oder besserer Deckungsbeitrag | Nachlass 4,82 % → 2,88 % vom Schild; DB je Verkauf 1.630 € → 2.082 € |
| **Wählen** – wer, wann, welches Fahrzeug | Weniger Gespräche, die ins Leere laufen; mehr Wiederkäufer | DB je Gespräch 1.482 € → 1.551 € **trotz** Abschlussquote 90,9 % → 74,5 % |

Die letzte Zeile ist die wichtigste: **Der Meister schließt seltener ab und verdient trotzdem mehr.** Er lässt Kunden gehen, die unter der Untergrenze bieten, und er nimmt das Risiko, beim Halten des Preises einen Kunden zu verlieren (140 von 1.000 springen ab). Das ist kein Fehler, sondern der Preis des Könnens – und genau der Zielkonflikt, der verhindert, dass „immer einmal halten“ eine Strategie ohne Kosten ist (P10: das beste Vorgehen liegt nur 4,7 % vor dem zweitbesten; Deckel 15 %).

**Wie das Spiel es zeigt, ohne Zahlenbalken:**

1. **Die Kunden reden anders.** Ab einer Belegquote von 70 % über die letzten 20 Gespräche (Vorschlag Claude) sagt der Stammkunde „Bei Ihnen weiß man, woran man ist“; der misstrauische Prüfer bringt den eigenen Gutachter seltener mit. Das ist eine Folge des Rufs, nicht eine Belohnungsanimation.
2. **Die Begründungsliste wird kürzer an Überraschungen.** Am Anfang stehen dort Posten, die der Spieler nicht kannte; nach 20 Stunden kennt er sie vorher.
3. **Die Kundenkartei wird voller.** Typen, Einwände, Wiederkäufer – sichtbar als Karteikasten, nicht als Prozentzahl.
4. **Die Nachweise messen Können, keine Mengen:** „Mit Beleg statt mit Geld“, „Fünf ohne Nachlass“, „Du liest sie“ (zehn Schätzungen in Folge unter 5 % Abweichung), „Vorweggenommen“, „Nein gesagt“ (dreimal bewusst unter der Untergrenze abgelehnt), „Statt Rabatt“ (zwanzig Zusatzgeschäfte ohne steigende Nachlassquote). Höchstens Verdopplung je Stufe, höchstens drei Stufen (R7 8.3). Zielwert P14: 0 % reine Mengenschwellen unter den Verhandlungsnachweisen (Vorbild 82 bis 89 %).
5. **Übungsmodus:** Alte Gespräche sind mit festem Seed wiederholbar – „schlage dein eigenes Ergebnis“, ohne Geld, ohne Erfolge (offene Entscheidung K2-2, Standardvorschlag: nur Bestleistungen).

**Warum nach 20 Stunden noch Neues kommt:** Der Katalog öffnet sich in Stufen (offene Entscheidung K2-3, Standardvorschlag): Kapitel 1 drei Einwände, Kapitel 3 acht, Kapitel 5 zwölf, danach der Rest. Und jede neue Abschlussart – Inzahlungnahme, Finanzierung, Flotte, Händlerposten – bringt eine neue Zahl in das vertraute Gespräch. Die Spielaufnahme des Inhabers zeigt den Kipppunkt nach Minute 12 (7 von 10 „nervt“-Markern danach, KONZEPT 2); Zielwert P15 ist, dass das Gespräch dort eine neue Entscheidungsart liefert statt der dritten Wiederholung.

---

## 11. (j) Warum dieses System ohne Würfel auskommt – und was an die Stelle des Zufalls tritt

**Was der Seed festlegt:** wer kommt (Kanal, Typ, Budget, Geduld, Startvertrauen, Altwagen, Besuch Nummer eins oder zwei), was er mitbringt (seine Einwände in ihrer Reihenfolge, seine Annahmeschwellen für Zusatzgeschäfte) und welches Fahrzeug er vor sich hat. Das alles steht fest, **bevor der Kunde den Hof betritt.**

**Was der Seed nicht festlegt:** wie ein Argument ausgeht. Ein vorgelegter Beleg nimmt immer denselben Anteil des Abzugs weg, eine Zugabe hebt die Zahlungsbereitschaft immer um denselben Betrag, eine Runde Halten bringt immer dieselbe Stufe der Treppe. Der Ausgang ist eine Rechnung aus fünf Zahlen: Preis, Zahlungsbereitschaft, offene Einwände, Vertrauen, Geduld.

**Darum bringt Neuladen nichts** (Prüfkriterium P9): Wer lädt und dasselbe tut, bekommt dasselbe Ergebnis. Wer lädt und etwas anderes tut, hat etwas gelernt – das ist erlaubt und erwünscht, es heißt Übung. Der Test `test_neuladen_bringt_nichts` spielt 40 Lagen je viermal und verlangt bitgleiche Ergebnisse; `test_kein_zufallsmodul` stellt sicher, dass das Werkzeug kein Zufallsmodul importiert. Alle „Zufallszahlen“ sind Hashwerte aus Seed und Gesprächsnummer (`_gleichverteilt`).

**Was an die Stelle des Zufalls tritt:**

1. **Verborgene, aber erschließbare Information.** Die Zahlungsbereitschaft ist nicht zufällig, sondern unbekannt. Blick, Frage, Probefahrt und Gutachten verengen die Spanne, keine Stufe liefert die Zahl (R12 2.1). Die Spannung kommt aus dem Nichtwissen, nicht aus dem Würfel.
2. **Vielfalt der Zusammensetzung.** 16 Typen × 9 Kanäle × 35 Einwände × 64 Modelle in jedem Zustand ergeben genug verschiedene Gespräche, dass keines dem anderen gleicht – und jedes ist für sich lösbar.
3. **Zielkonflikte statt Glück.** Halten oder annehmen, Zugabe oder Nachlass, offenlegen oder den Abzug sparen, heute verkaufen oder morgen besser. Jeder Konflikt kommt aus der Wirtschaft des Spiels (V8), keiner ist erfunden.
4. **Verzögerte Folgen.** Was im Gespräch beschönigt wurde, kommt Wochen später als Reklamation zurück. Das fühlt sich für den Spieler manchmal wie Pech an – aber die Begründungsliste der Reklamation nennt den Satz, mit dem es angefangen hat.

**Der Beweis, dass es ein Können ist:** Auf denselben 1.000 Lagen verdient das Lehrbuch 1.482 € je Gespräch, blindes Zustimmen 492 € – der Abstand ist dreimal so groß wie der Abstand zwischen den drei besten Vorgehen untereinander. Mit zwei anderen Seeds bleibt das Bild gleich (`grauthal`: 510 / 1.550 / 1.636 €; `dornegg`: 479 / 1.483 / 1.517 € für blind / Lehrbuch / Meisterschaft). Gäbe es einen Würfel, müssten schlechte Vorgehen gelegentlich gewinnen; sie tun es in der Summe nie.

---

## 12. (k) Eine durchgerechnete Beispielverhandlung

Lage 4 der Simulation (Seed `autohaus`), Werte auf ganze Euro gerundet; jede Zahl ist mit `python3 tools/verhandlungssim.py --beispiel 4 --vorgehen lehrbuch` nachprüfbar. Die Namen sind Beispiel.

### 12.1 Ausgangslage

**Fahrzeug:** Nuvolt Mittelklasse, Elektro, 8,9 Jahre, 83.161 km, ein Vorbesitzer, schwerer Unfall laut Gutachten (das Gutachten selbst liegt nicht im Ordner), kein Scheckheft, HU abgelaufen, keine Winterreifen; alle Bauteile Zustandsstufe 2. Seit 6 Markttagen im Bestand.

| Posten | Betrag | Herkunft |
|---|---|---|
| Marktwert | 8.107 € | K1 `marktwert` |
| Inseratsniveau | 8.512 € | K1 |
| Schildpreis | 8.675 € (Preislabel „fairer Preis“, +1,9 % zum Niveau) | K1 `inseratspreis_vorschlag` |
| Einkaufspreis | 4.395 € | 93 bis 100 % des Top-down-Grenzpreises (K1 `max_einkaufspreis`) |
| Aufbereitung | 495 € | K1 `aufbereitung` Standard |
| Nebenkosten (Transport, Prüfung, Inserat) | 578 € | K1, versunken |
| Gewährleistungsrücklage | 184 € | K1 `gewaehrleistungsrisiko` |
| Zielrohertrag | 746 €, davon 30 % Mindestrohertrag = 224 € | K1 `zielrohertrag` |
| Standkosten bisher | 82 € (6 Markttage) | K1; stehen nicht in der Untergrenze |
| **Untergrenze** | 4.395 + 1,19 × (0 + 495 + 184 + 224) = **5.469 €** | Abschnitt 2.2 |

**Kunde:** Familie, kommt als Wiederkäufer zum zweiten Mal (`wiederkauf`, Besuch 2). Geduld 7 × 1,5 = **10**, Vertrauen 5 + 2 (Wiederkauf) − 1 (zweiter Besuch) = **6**, Schwelle 6, Wissen 1, Leitfeld Zeitpunkt, Budget 10.540 € (bindet nicht), Verhandlungsmarge 4,23 %.

**Zahlungsbereitschaft:**

| Zeile | Rechnung | Betrag |
|---|---|---|
| Grundwert (K1) | 8.107 × (1 + 0,01 Familie + 0,0894 Passung + 0,02 Historie offen) | 9.075 € |
| Skalierungsfaktor | 9.075 / 12.000 = 0,756 | – |
| Scheckheft fehlt | −480 × 0,756 | −363 € |
| HU läuft in unter 6 Monaten ab | −180 × 0,756 | −136 € |
| Ein Halter weniger als erwartet | +150 × 0,756 | +113 € |
| Winterreifen fehlen (Monat September bis März) | −200 × 0,756 | −151 € |
| Unfall im Gutachten | −900 × 0,756 | −681 € |
| Nachlackierung messbar | −420 × 0,756 | −318 € |
| Zweiter Besuch ohne Abschluss | −1 % von 9.075 | −91 € |
| Stammkunde | +2,5 % von 9.075 | +227 € |
| **Zahlungsbereitschaft vor den Einwänden** | | **7.676 €** |
| **Spanne** | 7.676 − 5.469 | **2.207 €** |

**Einwände dieses Kunden:** `garantie_frage` „Und wenn in drei Monaten der Motor kaputtgeht – was ist dann mit Garantie?“ (**hart**, Abzug 400 × 0,756 = 303 €) und die Preisfrage `geht_da_noch_was`. Solange die Garantiefrage offen ist, liegt die Zahlungsbereitschaft bei 7.676 − 303 = 7.373 €, und ein Abschluss ist unmöglich.

### 12.2 Das Gespräch, Schritt für Schritt (Lehrbuch)

| Schritt | Zug | Geduld | Vertrauen | Zahlungsbereitschaft | Preis |
|---|---|---|---|---|---|
| Start | – | 10 | 6 | 7.373 € (Garantiefrage offen) | 8.675 € |
| 1 Begrüßung | Ansprechen mit Fahrzeugbezug („Sie hatten nach dem Nuvolt gefragt“) | 10 | 6 | 7.373 € | 8.675 € |
| 2 Bedarf | Drei Fragen: Nutzung, Zeitpunkt, Budget. Ergebnis: Familie, Leitfeld Zeitpunkt, Budget reicht | 9 | 7 | 7.373 € | 8.675 € |
| 3 Vorstellen | Kalkulationsblatt unaufgefordert vorgelegt: „Der Preis ist gerechnet, nicht gewürfelt.“ Die Preisfrage entsteht nicht | 9 | 8 | 7.373 € | 8.675 € |
| 5 Einwand | Garantiefrage: *Beleg* „Zwei Jahre Haftung von mir, im ersten Jahr muss ich beweisen, dass der Mangel nicht da war – nicht Sie.“ Abzug entfällt zu 75 % (227 €), Rest 76 € bleibt; Vertrauen +3 → 10 (Deckel); Stimmung „entschlossen“ +4 % von 9.075 = +363 € | 8 | 10 | 7.676 − 76 + 363 = **7.963 €** | 8.675 € |
| 6 Preis, Runde 1 | Prüfung: Preis 8.675 > 7.963 – kein Abschluss. Kunde bietet 7.963 × (1 − 0,0423) = **7.627 €**, Rundenkosten 1 Geduld. Das Angebot liegt über der Untergrenze. Lehrbuch: **annehmen** | 7 | 10 | 7.963 € | **7.627 €** |
| 7 Abschluss | Offene Abschlussfrage: Bedingungen erfüllt (7.627 ≤ 7.963, kein harter Einwand offen, Vertrauen 10 ≥ 6). Schätzung des Spielers vorher: 7.734 € (2,9 % daneben) | 7 | 10 | 7.963 € | 7.627 € |
| 8 Zusatz | Garantie zwölf Monate angeboten: Quote 35 + 25 (entschlossen) = 60 %, Annahmeschwelle des Kunden 18,1 % → angenommen, **+150 €**. Garantie 24 Monate: Quote 14 + 25 = 39 %, Schwelle 42,8 % → abgelehnt | 7 | 10 | – | – |

**Abrechnung:**

| Posten | Betrag |
|---|---|
| Verkaufspreis | 7.627 € |
| − Einkaufspreis | −4.395 € |
| = Handelsspanne | 3.232 € |
| − Umsatzsteuer aus der Differenzbesteuerung (19/119 × 3.232) | −516 € |
| − Aufbereitung | −495 € |
| − Nebenkosten | −578 € |
| − Gewährleistungsrücklage (Risiko × 1,0) | −184 € |
| **= Rohertrag** (19,1 % vom Preis) | **1.459 €** |
| − Standkosten bisher | −82 € |
| + Zusatzgeschäft Garantie | +150 € |
| **= Deckungsbeitrag** | **1.527 €** |
| Nachlass | 1.048 € = 12,1 % vom Schild |
| Liegengelassen | 7.963 − 7.627 = 337 € |
| Eingaben | 7 (3 Bedarfsfragen, 1 Beleg vorgelegt, 1 Einwandantwort, 1 Annahme, 1 Abschlussfrage) |

Der Nachlass von 12,1 % ist hoch – nicht weil das Gespräch schlecht war, sondern weil das Schild für einen Unfallwagen ohne Scheckheft zu hoch stand: die benannten Abzüge summieren sich auf 1.400 €. Genau das zeigt die Begründungsliste, und genau das lernt der Spieler für das nächste Inserat.

### 12.3 Dieselbe Lage, anders gespielt

| Vorgehen | Was anders ist | Preis | Rohertrag | DB |
|---|---|---|---|---|
| **Meisterschaft** | Hält in Runde 1 das Schild (Vertrauen 10 → 9, Geduld 7 → 6). Runde 2: Rundenkosten 2 (Geduld 4); Angebot nach Treppe 7.627 + 0,65 × (8.675 − 7.627) = 8.308 €, gedeckelt auf die Zahlungsbereitschaft **7.963 €** → angenommen. Garantie wie oben | 7.963 € | 1.742 € | **1.810 €** |
| **Lehrbuch** | wie in 12.2 | 7.627 € | 1.459 € | **1.527 €** |
| **Blind zustimmen** | Garantiefrage *verharmlost* („Da geht nichts kaputt“, Vertrauen −2, Reklamationsrisiko ×1,4, Abzug entfällt nur zu 30 %); Preisfrage mit „Na gut, 150 Euro“ beantwortet (Forderung +75 %), dann den Winterradsatz dazugegeben (Aufwand 320 €, Wert 520 €); nimmt die erste Forderung 7.820 € an | 7.820 € | 1.549 € | **1.146 €** |
| **Schnellverkauf** | 5.469 + 25 % × 2.207 | 6.021 € | 110 € | **28 €** |
| **Festpreis** | hält das Schild zweimal; der Kunde geht (`kunde_abgesprungen`) | – | – | **0 €** |

Der blinde Zustimmer bekommt sogar einen höheren Preis als das Lehrbuch – weil der geschenkte Winterradsatz die Zahlungsbereitschaft auf 8.166 € hebt. Er verdient trotzdem 381 € weniger: 320 € Aufwand für die Zugabe, 73 € höhere Gewährleistungsrücklage wegen des Verharmlosens, keine Garantie verkauft. **Der Preis allein sagt nicht, wer gut verhandelt hat – die Begründungsliste sagt es.**

### 12.4 Das Gegenbeispiel: wenn Halten falsch ist

Lage 20, wieder eine Familie, aber über die Börse (Geduld 7 × 0,9 = 6), Fahrzeug für 20.873 € am Schild, Untergrenze 16.376 €, Zahlungsbereitschaft nach Belegen und Stimmung 19.066 €. Das Lehrbuch nimmt das erste Angebot von **18.259 €** an (DB 2.074 €). Die Meisterschaft hält – und verliert den Kunden: nach Bedarf, Garantiefrage und erster Runde hat er noch 3 Punkte Geduld, die Absage kostet einen weiteren, und unter 3 geht er (**DB 0 €**). Blind zustimmen verkauft für 17.654 € (DB 911 €). Wer die Geduld des Kunden nicht mitliest, verliert mit derselben Taktik, die eine Lage vorher 283 € mehr gebracht hat. Das ist der Grund, warum es keine dominante Strategie gibt.

---

## 13. Simulation: 1.000 Verkaufsgespräche gegen das Preismodell

**Aufbau:** `tools/verhandlungssim.py` erzeugt mit Seed `autohaus` 1.000 Gesprächslagen aus K1 (`preissim.erzeuge_angebot`, Einkauf knapp unter dem Top-down-Grenzpreis, Inseratspreis nach K1-Vorschlag, Standtage 0 bis 95) und spielt **dieselben** Lagen mit elf Bot-Vorgehen. Nur so ist der Vergleich ein Vergleich und kein Zufallsunterschied. Laufzeit rund 6 Sekunden. Aufruf: `python3 tools/verhandlungssim.py` (alles), `--beweis`, `--kundentypen`, `--beispiel N`, `--pruefe` (Exit-Code 0 oder 1).

### 13.1 Alle Vorgehen

| Vorgehen | Abschluss | Preis / ZB | Ausschöpfung (Streuung) | Nachlass | mit Zugabe | Rohertrag je Verkauf | DB je Verkauf | **DB je Gespräch** | Eingaben |
|---|---|---|---|---|---|---|---|---|---|
| `blind_zustimmen` | 80,3 % | 96,1 % | 81,6 % (33,0) | 7,60 % | 84 % | 1.678 € | 716 € | **492 €** | 5,7 |
| `schnellverkauf` | 91,1 % | 83,9 % | 25,0 % (0,0) | 18,81 % | 0 % | 793 € | 77 € | **70 €** | 1,0 |
| `nur_nachlass` | 56,1 % | 95,9 % | 78,0 % (32,2) | 7,33 % | 16 % | 1.821 € | 1.106 € | **620 €** | 5,2 |
| `nur_belege` | 75,0 % | 97,4 % | 89,6 % (28,4) | 5,34 % | 1 % | 2.299 € | 1.742 € | **1.307 €** | 4,1 |
| `nur_zugestaendnisse` | 86,2 % | 100,1 % | 107,1 % (41,4) | 2,81 % | 97 % | 2.540 € | 1.480 € | **1.276 €** | 4,5 |
| `festpreis` | 44,0 % | 96,3 % | 86,4 % (19,0) | 0,00 % | 22 % | 2.965 € | 2.355 € | **1.036 €** | 3,8 |
| `kurzgespraech` | 88,6 % | 96,7 % | 83,6 % (28,7) | 5,88 % | 47 % | 2.215 € | 1.542 € | **1.366 €** | 3,3 |
| `delegiert` | 86,3 % | 100,0 % | 105,8 % (40,4) | 2,97 % | 96 % | 2.512 € | 1.621 € | **1.399 €** | 4,5 |
| `lehrbuch` | 90,9 % | 97,9 % | 91,9 % (29,2) | 4,82 % | 62 % | 2.306 € | 1.630 € | **1.482 €** | 7,5 |
| `meisterschaft` | 74,5 % | 98,4 % | 98,0 % (30,4) | 2,88 % | 23 % | 2.581 € | 2.082 € | **1.551 €** | 7,2 |
| `graubereich` | 78,2 % | 96,1 % | 80,2 % (35,5) | 7,08 % | 20 % | 1.838 € | 1.245 € | **838 €** | 4,6 |

*Preis / ZB* = erzielter Preis als Anteil der Zahlungsbereitschaft vor den Einwänden; *Ausschöpfung* = Anteil der Spanne zwischen Untergrenze und Zahlungsbereitschaft (über 100 % heißt: Belege, Zugaben und Stimmung haben die Zahlungsbereitschaft über den Ausgangswert gehoben; gemessen nur, wo die Spanne mindestens 300 € beträgt); Streuung = Standardabweichung in Prozentpunkten; *DB je Gespräch* = Deckungsbeitrag nach Kosten aufgedeckter Täuschungen, geteilt auf **alle** Gespräche, auch die gescheiterten – die Zahl, die zählt.

> **Stand nach V8-Kalibrierung und Stufen-Neuauslegung von K1 (2026-11-28), echter Lauf mit Seed `autohaus`:** K1 rechnet jetzt mit dünnen Margen nach Inhaber-Vorgabe V8 und einem Zielrohertrag von 150 € + 1 Prozent. Deckungsbeitrag je Gespräch: blind zustimmen −90 €, Lehrbuch 804 €, Meisterschaft 958 €. Der Abstand Meisterschaft zu Lehrbuch ist von 4,7 auf 19,1 Prozent gewachsen, weil das bewusste Gehenlassen schlechter Geschäfte bei dünnen Margen mehr wert ist; die P10-Grenze steht deshalb bei 20 statt 15 Prozent (Vorschlag Claude). **Achtung:** 19,1 Prozent liegt knapp unter dieser Grenze; im Spieltest prüfen, ob sich Meisterschaft wie Können anfühlt oder wie ein Pflichttrick. Neue Lehre aus der Kalibrierung: Wer jedem Kunden einfach zustimmt, macht Verlust. Die Zahlen in den Stichpunkten unten sind der Stand davor.
>
> **Stand 2026-11-28 nach der Zufallsumstellung auf SHA-256 (M1, `ap_verhandlung_kern`), echter Lauf `--beweis`, Seed `autohaus`:**
> - Deckungsbeitrag je Gespräch: blind zustimmen −47 €, Schnellverkauf −221 €, Lehrbuch 855 €, Meisterschaft 995 €.
> - Abstand Meisterschaft zu Lehrbuch: 16,3 % (P10-Grenze 20 %).
> - Mittlere Spanne: 2.409 €.
> - Alle Prüfungen sind grün. Der Godot-Kern rechnet dieselben Gespräche gleich.

**Was die Tabelle zeigt:**

* **Gutes Spiel schlägt blindes Zustimmen deutlich:** Lehrbuch +989 € je Gespräch, Meisterschaft +1.059 € (+215 %). Das ist der Beweis, dass es ein Können ist.
* **Keine dominante Strategie:** Meisterschaft 1.551 €, Lehrbuch 1.482 €, Abstand 4,7 % (Deckel 15 %, P10). Dahinter Kurzgespräch 1.366 €, nur Belege 1.307 €, nur Zugaben 1.276 €, Festpreis 1.036 €.
* **Der Schnellverkauf ist ehrlich, aber nie besser:** 25 % der Spanne gegen 98 % bei der Meisterschaft, Abstand 73 Prozentpunkte (Ziel mindestens 10, P11).
* **Scheiterquote im Zielband:** Lehrbuch 9,1 % (Ziel 8 bis 15 %, P6) – 45 Kunden verlieren die Geduld, 40 werden bewusst gehen gelassen, 6 scheitern an einem harten Einwand ohne ehrliche Antwort.
* **Nachlass im belegten Rahmen:** Lehrbuch 4,82 % vom Schild (634 €), belegt sind 2 bis 6 % als Normalfall (R1 3.6); 57,9 % der Abschlüsse kommen ganz ohne Nachlass aus, 62 % enthalten eine Zugabe (Ziel P5: 50 %).
* **Festpreis ist ein wählbarer Betriebsstil** (R11 2.3): höchster Deckungsbeitrag je Verkauf (2.355 €), aber nur 44 % Abschlüsse.
* **Die Preisebene passt zu K1:** Rohertrag Lehrbuch 2.306 € bei 15.012 € mittlerem Preis (15,4 %); die Saisonsimulation von K1 kommt im Lehrbuchvorgehen auf 2.312 € je Fahrzeug (14,1 %; `preissim.py --strategien --jahre 1`, in diesem Lauf ausgeführt).

### 13.2 Je Kundentyp

| Kundentyp | n | Abschluss Lehrbuch | Preis / ZB | Ausschöpfung (Streuung) | Nachlass | DB je Verkauf | Hauptgrund des Scheiterns | Abschluss blind | DB blind | Abschluss Meisterschaft | DB Meisterschaft |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `schnaeppchenjaeger` | 184 | 92,9 % | 100,7 % | 105,5 % (44,5) | 7,8 % | 1.088 € | bewusst_gehen_gelassen | 90,2 % | 291 € | 78,3 % | 1.566 € |
| `familie` | 113 | 95,6 % | 97,3 % | 88,9 % (20,4) | 3,7 % | 1.750 € | bewusst_gehen_gelassen | 57,5 % | 975 € | 70,8 % | 2.285 € |
| `berufspendler` | 131 | 84,0 % | 97,3 % | 88,7 % (18,3) | 3,2 % | 1.975 € | geduld_erschoepft | 89,3 % | 792 € | 65,6 % | 2.364 € |
| `erstkaeufer` | 76 | 86,8 % | 98,3 % | 88,1 % (14,8) | 6,9 % | 1.686 € | bewusst_gehen_gelassen | 86,8 % | 128 € | 73,7 % | 2.157 € |
| `rentnerpaar` | 86 | 100,0 % | 94,8 % | 81,8 % (19,5) | 1,8 % | 1.881 € | - | 75,6 % | 1.580 € | 89,5 % | 2.351 € |
| `enthusiast` | 60 | 90,0 % | 95,7 % | 85,0 % (20,2) | 1,9 % | 1.642 € | geduld_erschoepft | 46,7 % | 1.460 € | 58,3 % | 2.107 € |
| `firmenflotte` | 18 | 94,4 % | 100,0 % | 101,3 % (14,6) | 2,3 % | 2.024 € | harter_einwand_unbeantwortbar | 100,0 % | 973 € | 94,4 % | 2.390 € |
| `handwerksbetrieb` | 55 | 90,9 % | 98,6 % | 93,7 % (23,5) | 2,8 % | 1.807 € | geduld_erschoepft | 89,1 % | 654 € | 67,3 % | 2.314 € |
| `fahrschule` | 33 | 97,0 % | 99,0 % | 105,9 % (51,9) | 5,3 % | 1.096 € | bewusst_gehen_gelassen | 100,0 % | -83 € | 90,9 % | 1.478 € |
| `pflegedienst` | 27 | 92,6 % | 97,5 % | 96,1 % (27,0) | 3,4 % | 1.698 € | bewusst_gehen_gelassen | 100,0 % | 587 € | 66,7 % | 2.169 € |
| `haendler_konkurrent` | 25 | 48,0 % | 97,5 % | 81,0 % (35,3) | 11,7 % | 1.289 € | geduld_erschoepft | 20,0 % | -1.006 € | 8,0 % | 3.060 € |
| `exporthaendler` | 14 | 21,4 % | 93,9 % | 42,7 % (12,6) | 21,4 % | -288 € | geduld_erschoepft | 85,7 % | -615 € | 0,0 % | 0 € |
| `unentschlossener` | 90 | 98,9 % | 98,2 % | 91,3 % (14,6) | 4,5 % | 2.019 € | bewusst_gehen_gelassen | 88,9 % | 1.198 € | 98,9 % | 2.312 € |
| `misstrauischer_pruefer` | 57 | 96,5 % | 98,2 % | 85,1 % (30,3) | 8,9 % | 1.414 € | bewusst_gehen_gelassen | 78,9 % | 1.183 € | 84,2 % | 1.921 € |
| `rueckgabe_trickser` | 19 | 100,0 % | 95,3 % | 85,4 % (17,1) | 2,4 % | 1.929 € | - | 89,5 % | 678 € | 78,9 % | 2.246 € |
| `oldtimer_sammler` | 12 | 100,0 % | 95,1 % | 81,7 % (12,2) | 1,6 % | 1.373 € | - | 83,3 % | 788 € | 91,7 % | 1.501 € |

**Plausibilitätsprüfung:** Kein Endkundentyp liegt beim Lehrbuch unter 84 % Abschluss, keiner bei 0 %. Die Händlertypen schließen seltener ab (48 % und 21 %), weil ihr Gebot nah an der Untergrenze liegt – realistisch, denn sie kaufen zum Weiterverkauf. Der Exporthändler bringt im Mittel −288 € Deckungsbeitrag, weil er vor allem Standfahrzeuge über 60 Markttage nimmt, deren Untergrenze auf das Großhandelsgebot gefallen ist: Verlust begrenzen ist dort das Geschäft. Das Rentnerpaar schließt beim Lehrbuch immer ab (100 %), weil es geduldig ist und Belege schätzt; beim blinden Zustimmen nur in 75,6 % – das Verharmlosen kostet genau bei ihm Vertrauen.

---

## 14. Was in diesem Lauf korrigiert wurde, und was offen ist

### 14.1 Korrekturen an Daten und Werkzeug (2026-11-28)

Der erste Stand von `verhandlung.json` und `verhandlungssim.py` lag vor dem Neustart vor; das Kapiteldokument und die Tests fehlten. Beim Prüfen fielen neun Fehler auf, die alle behoben sind:

| Nr | Fehler | Wirkung vorher | Korrektur |
|---|---|---|---|
| K1 | Händlerkunden schlossen nie ab (25 und 14 Gespräche, 0 %) | Prüfung ABDECKUNG schlug fehl | Eigene Untergrenze für Geschäfte unter Unternehmern (Abschnitt 2.2), Geduld 6 statt 4, keine Bedarfsfragen beim Händler |
| K2 | Der entfallene Anteil eines Einwandabzugs wurde **zusätzlich** gutgeschrieben | Ein ehrlich offengelegter Unfall hob die Zahlungsbereitschaft über den Ausgangswert; Ausschöpfung beim misstrauischen Prüfer 147 % | Restabzug bleibt dauerhaft (`gespraechskern.abzug_semantik`) |
| K3 | Gewährleistungsrücklage doppelt abgezogen (im Deckungsbeitrag und noch einmal als „Reklamationskosten“) | DB je Gespräch zu niedrig, Schnellverkauf negativ | Reklamationskosten sind nur noch die Rückabwicklung aufgedeckter Täuschung |
| K4 | Rohertrag anders definiert als in K1 (ohne Steuer, Nebenkosten und Rücklage) | Zahlen beider Kapitel nicht vergleichbar | Rohertrag und Deckungsbeitrag genau wie K1 `_buche_verkauf` |
| K5 | Finanzierung hob die Zahlungsbereitschaft pauschal um 15 % | auch bei Barzahlern; Ausschöpfung über 110 % | Finanzierung hebt nur die Budgetgrenze (`budget_deckel_faktor` 1,15) |
| K6 | „Nein, unfallfrei“ galt auch beim unfallfreien Wagen als Lüge, und ehrliche Bots griffen mangels Gutachten zur Lüge | 12 Täuschungen im Lehrbuchvorgehen | zwei ehrliche Antworten mit Lackmessung, Bedingung `nur_wenn`, ehrliche Vorgehen nehmen nie eine schlechte Antwort |
| K7 | Feste Euro-Posten auf Kleinwagen | Zahlungsbereitschaft eines 1.700-€-Autos 233 € | Betragsskalierung (Abschnitt 2.3) |
| K8 | Preisfrage nur beim Schnäppchenjäger | Anteil Abschlüsse mit Zugabe 45 % (Ziel 50) | Preisfrage für jeden Endkunden (R11 2.4); Lehrbuch beantwortet Preisdruck mit Zugabe, Zweifel am Fahrzeug mit Beleg (R11 2.5) |
| K9 | Die Untergrenze wurde nur bei Antworten der Art „Preis“ geprüft | Der Mengenpreis (als Zugeständnis geführt) senkte in einem Gespräch unter die Untergrenze | Prüfung gilt für jede Antwort, die den Preis senkt |

Dazu: Finanzierung als Zusatzgeschäft nur, wenn das Budget bindet oder der Kunde nach der Rate fragt (Voraussetzung aus den Daten war vorher nicht geprüft); die Formel der Untergrenze im JSON nannte noch die versunkenen Standkosten, die das Werkzeug richtig wegließ.

### 14.2 Offene Punkte und Widersprüche

1. **Deckungsbeitrag je Fahrzeug gegen V8.** Die Simulation liefert im Lehrbuch 1.630 € Deckungsbeitrag je Verkauf (10,9 % vom Preis). Die Musterrechnung zu V8 kommt auf rund 320 € (1,8 %), das Godot-Grundgerüst rechnet mit 671 €. Die Ursache liegt nicht in K2: der Einkaufspreis kommt aus K1 (`max_einkaufspreis`, Top-down mit Zielrohertrag 5,5 % + 300 € und erwarteten künftigen Standkosten), und die K1-Saison selbst zeigt 14,1 % Rohertrag und 29,6 % Handelsspanne – V8 nennt 10 bis 18 % Rohertrag als Handelsspanne. Der K2-Rohertrag (15,4 %) liegt innerhalb der V8-Spanne, wenn man ihn als Rohertrag liest; die Handelsspanne vor Steuer und Kosten liegt darüber. **Abgleich zwischen K1 und dem Inhaber nötig**; K2 übernimmt K1 unverändert und ändert `preismodell.json` nicht.
2. **Entdeckungsverhältnis 2,9 zu 1 statt 3 zu 1 (P12).** Ein Hebel wäre, die Entdeckung mit der Häufigkeit der Täuschungen steigen zu lassen (R12 3) – das braucht eine Saisonsimulation über viele Gespräche, die K2 nicht hat. Die Prüfung im Werkzeug verlangt mindestens 50 % Entdeckung und dass der Graubereich schlechter abschneidet als das Lehrbuch; beides ist erfüllt.
3. **Kurz- und Delegiertgespräch** erreichen in der Simulation 83,6 % und 105,8 % Ausschöpfung statt der festen Vorschlagswerte 55 % und 45 % aus R12 Abschnitt 4. Entweder bleiben die Stufen echte Gespräche nach Regeln (dann gelten die gemessenen Werte), oder sie werden als feste Formel gebaut wie der Schnellverkauf. Vorschlag: echte Gespräche, die Werte in `gespraechsstufen` als Obergrenze lesen – das bleibt zu entscheiden.
4. **Die Treppe 1,0 / 0,35 / 0,12** ist in der Logik belegt (ADAC, Neuwagen), in den Zahlen Schätzung. In der Simulation schließt das Lehrbuch 536 Gespräche ohne Gegenangebot ab (zum Schild, nach Belegen und Zugaben), 364 nach dem ersten Angebot des Kunden und 9 nach dem zweiten – die Richtung stimmt (fast nichts nach der zweiten Nachfrage), aber nur 42 % der Abschlüsse enthalten überhaupt einen Preisnachlass, gegen fast 90 % im ADAC-Test. Das ist gewollt (Zugabe statt Rabatt, V9), muss aber am spielbaren Kern gegen das Gefühl der Spieler geprüft werden.
5. **In 67 von 1.000 Lagen liegt das Schild schon unter der Untergrenze** (Fehlkauf oder zu niedriger K1-Vorschlag). Ehrliche Vorgehen verkaufen dort höchstens zum Schild (25 Verkäufe im Lehrbuch), gehen aber nie selbst unter die Untergrenze; der Test `test_ehrliche_vorgehen_nicht_unter_untergrenze_verhandelt` prüft genau diese Grenze.
6. **Nicht simuliert:** die Probefahrt als eigener Schritt (ihre Wirkung steckt in den Antworten auf `nur_fahren_nicht_kaufen` und `wochenende_mitnehmen`), Inzahlungnahme als zweite Verhandlung, die Wahl „Zusatzgeschäft vor oder nach der Unterschrift“, Mehrfachinteresse, die Reklamationsschleife über die Zeit und der Wiederbesuch nach `gehen_lassen`. Sie sind beschrieben, aber nicht gerechnet.
7. **Schätzgenauigkeit ist im Bot nur nachgebildet** (3 % Fehler mit Bedarf, 12 % ohne, halbiert bei Meisterschaft). Ob echte Spieler so lernen, misst erst das Markerverfahren am spielbaren Kern.
8. Aus der Recherche übernommen und weiter offen: Die Verhandlungsmechanik des Hauptvorbilds ist unbeschrieben (R12 Grenze 0.3 Nr. 6); kein Steam-Rezensionstext wurde ausgewertet; der durchschnittliche Nachlass im deutschen Gebrauchtwagenhandel ist nicht belegt; die Einwandwortlaute sind Formulierung nach belegtem Muster; wie deutsche Händler ablehnen, ist nicht dokumentiert (`_offen_und_fehlend`).
9. **Kanon-Tests außerhalb von K2:** `test_kanon.py` meldet zwei Fehler, die aus anderen Vorschlagsdateien stammen (Statistik `belegung_mittel` aus `k1_preismodell.json` mit falschem Bereich, Zahlen in Schnittstellenbeschreibungen). K2 hat sie nicht verursacht und nicht angefasst.

### 14.3 Offene Entscheidungen für den Projektinhaber

Unverändert aus `offene_entscheidungen_inhaber` – K2 entscheidet nichts um:

| Nr | Frage | Standardvorschlag |
|---|---|---|
| K2-1 | Soll der Zug „Abschlussblatt falten“ (nur die Rate zeigen) gebaut werden? | Ja, mit Ruf −3 und Rückgaberisiko +8 Prozentpunkten |
| K2-2 | Soll der Übungsmodus Erfolge geben? | Nein, nur Bestleistungen |
| K2-3 | Wie viele Einwände sind im Prototyp offen? | Drei; der Katalog öffnet sich in Stufen |

Zusätzlich gelten die Standardvorschläge aus `docs/ENTSCHEIDUNGEN-OFFEN.md`, insbesondere F12 (Erholung wirkt auf Verhandlungsspielraum und Fehlerrisiko, nie als Verbot: `gespraechskern.erholungswirkung`).

---

## 15. Kanon-Ergänzungen

In `daten/kanon_vorschlaege/k2_verhandlung_kunden.json` (nur die Schlüssel `ereignisse` und `statistiken`; `kanon.json` bleibt unberührt):

* **26 Ereignisse:** `anfrage_eingegangen`, `anfrage_beantwortet`, `anfrage_verfallen`, `inseratstext_verfasst`, `bedarf_ermittelt`, `kundentyp_erkannt`, `einwand_vorgebracht`, `einwand_behandelt`, `einwand_vorweggenommen`, `zahlungsbereitschaft_geschaetzt`, `zahlungsbereitschaft_aufgeloest`, `abschlussfrage_gestellt`, `kunde_gehen_gelassen`, `bedingung_gestellt`, `kunde_wiedergekommen`, `mehrfachinteresse_entschieden`, `angebot_ohne_verhandlung_angenommen`, `gespraech_delegiert`, `uebungsgespraech_gefuehrt`, `abschlussblatt_gefaltet`, `zusatzgeschaeft_angeboten`, `gewaehrleistung_verkuerzt_vereinbart`, `zusage_schriftlich_gegeben`, `zusage_nicht_eingehalten`, `reklamation_zufrieden_geloest`, `begruendungsliste_angezeigt`.
* **36 Statistiken**, darunter `mittlere_zb_schaetzabweichung`, `serie_zb_schaetzungen_unter_fuenf_prozent`, `belegquote_einwaende`, `serie_einwaende_ohne_nachlass`, `liegengelassener_erloes`, `kunden_gehen_gelassen`, `zusatzgeschaeft_deckungsbeitrag`, `zusagen_gebrochen`.
* **15 Nachweise** in `verhandlung.json nachweise`, jeder mit einer Bedingung nach `trigger_schema`; alle 15 plus die Trigger der Vorschlagsdatei sind mit `kanon_lib.pruefe_trigger` geprüft. Die Erfolge selbst gehören zu K3, die Nachweise hier sind die Verhandlungsseite davon.

---

## 16. Schnittstellen

| Richtung | Was | Wo |
|---|---|---|
| K1 → K2 | Grundwert der Zahlungsbereitschaft, Marktwert, Inseratsniveau, Preislabel, Untergrenzenbausteine, Steuerhebel, Großhandelsgebot, Garantie- und Finanzierungswerte | `preissim.zahlungsbereitschaft`, `marktwert`, `max_einkaufspreis`, `gewaehrleistungsrisiko`, `zielrohertrag`, `preismodell.grosshandel` |
| K9 → K2 | Belege im Fahrzeugordner, was eine Prüfstufe sicher zeigt, geschlossene Historienlücken | `inspektion.json`, Schnittstelle `aufdeckbarkeit`, `hinweisliste`; Ereignis `historie_geschlossen` |
| K10 → K2 | Notlösung (Reklamationsrisiko), Reparatur als Argument, Hebebühne für Service und Nacherfüllung, angestellter Verkäufer | `betrieb.json`; Ereignis `pfusch_aufgefallen` |
| K2 → K3 | Ereignisse und Statistiken für Erfolge, Serien und die Sammelachse der Kundentypen | Abschnitt 15 |
| K2 → 03 | Was die Oberfläche zeigen muss: Begründungsliste, Stimmung als Körpersprache, Uhren der Nachbetreuung, Fahrzeugordner als Hand, Kundenkartei | Abschnitte 2.4, 3, 9, 10 (03 lag noch nicht vor) |
| K2 → 04 | Determinismus: alle Werte aus Hash von Seed und Gesprächsnummer, kein Zufallsgenerator im Ausgang | Abschnitt 11, `_gleichverteilt` |

---

## 17. Was wirklich geprüft wurde

Alle Befehle wurden in diesem Lauf ausgeführt (Python 3.13, nur Standardbibliothek):

| Prüfung | Befehl | Ergebnis |
|---|---|---|
| Simulation mit allen Prüfungen | `python3 tools/verhandlungssim.py` | 1.000 Gespräche, 11 Vorgehen, **„IN ORDNUNG: keine Fehler gefunden“** |
| Tests K2 | `cd tools && python3 -m unittest test_verhandlungssim` | **39 Tests, OK** (rund 8 Sekunden) |
| Kanon samt Vorschlägen und Triggern aus `verhandlung.json` | `python3 tools/kanon_check.py --trigger daten/verhandlung.json` | **IN ORDNUNG** |
| Kanon-Tests | `python3 -m unittest test_kanon` | 2 Fehler aus `k1_preismodell.json` bzw. Schnittstellenbeschreibungen anderer Kapitel (Abschnitt 14.2 Nr. 9), keiner aus K2 |
| Vergleich mit K1 | `python3 tools/preissim.py --strategien --jahre 1 --geschaefte 2000` | Lehrbuch-Rohertrag 2.312 € je Fahrzeug (14,1 %) |
| Robustheit | `beweis_koennen` mit Seeds `grauthal` und `dornegg` | gleiches Bild, Abstand bestes zu zweitbestem 5,5 % und 2,3 % |

Die Tests prüfen unter anderem: genau die 16 Kanon-Kundentypen; mindestens 20 Einwände mit je zwei guten und einer schlechten Antwort, Wortlaut deutsch und englisch, Begründung je Antwort; die fünf Pflichteinwände der Aufgabe; jeder Zuschlag mit Betrag, Sichtbarkeit und Herkunft; Anfragequellen summieren sich auf 100 %; Zusatzgeschäfte rechnen sich nach (Erlös − Aufwand = Deckungsbeitrag); Reklamationsgründe folgen der Streitstatistik; alle Trigger nach Schema; Neuladen bringt nichts; kein Zufallsmodul; die Abschlussbedingung blockiert bei offenem hartem Einwand und bei fehlendem Vertrauen; Restabzug bleibt; ehrliche Vorgehen täuschen nie; der Schnellverkauf liefert genau ein Viertel der Spanne; gutes Spiel schlägt blindes Zustimmen um mindestens das Doppelte; keine dominante Strategie; Grauzone schlechter als ehrlich; Zugabe besser als Nachlass; jeder Kundentyp schließt ab.

## Nachtrag 1 (2026-11-29) – Gespräch und Inzahlungnahme im Spiel (Vorschlag Claude)

- **Im Spiel:** Kunden warten bis zu 14 Markttage auf das Gespräch; der Spieler führt es Zug für Zug (`KernSpiel.befehl` mit `art = "gespraech"`). Die Gesprächslage entsteht aus dem echten Fahrzeug: Einkauf, Reparatur, Standzeit und Schildpreis.
- **Inzahlungnahme:** Der Altwagen des Kunden entsteht aus dem Seed (zwei bis fünf Jahre älter als ein normales Angebot, 15.000 km je Jahr mehr). `inzahlung_bewerten` zeigt Marktwert und die K1-Einkaufsgrenze ohne Aufbereitung; `inzahlung_anbieten` nennt einen Betrag (höchstens den aktuellen Preis).
- **Kunde:** Er nimmt an, wenn der Betrag seine verdeckte Erwartung von 55 bis 80 Prozent des Marktwerts erreicht (Schätzung; belegt ist nur, dass Kunden überschätzen, R11 E28). Angenommen: Vertrauen +1. Abgelehnt: das erste Angebot kostet nichts, jedes weitere eine Geduld.
- **Abschluss:** Verkauf zum Gesprächspreis, danach wird die Anrechnung gebucht und der Altwagen mit diesem Einkaufspreis in den Bestand genommen (Einkaufsquelle `inzahlungnahme`).
- **Prüfung:** Python-Referenz und Godot rechnen gleich (Golden-Replay über 100 Spieltage mit 31 Angeboten). Bot-Vergleich 8 Seeds × 60 Spieltage: ohne Inzahlungnahme 49,3 Abschlüsse, mit 51,9; Betriebswert 115.048 € gegen 116.472 €. Eine erste Fassung (Erwartung 70–84 Prozent, jede Ablehnung kostet Vertrauen und Geduld) machte die Inzahlungnahme zum Verlustgeschäft und wurde verworfen.
