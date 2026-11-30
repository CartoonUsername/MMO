# Autohaus auf dem MacBook spielen und bearbeiten

Stand: 2026-11-29 · Zwei Dateien zum Anklicken, danach nie wieder Terminal.

---

## Einmal einrichten

Terminal öffnen (Cmd+Leertaste, „Terminal“ eingeben, Eingabetaste) und **diese eine
Zeile** einfügen und mit Eingabetaste bestätigen:

```bash
cd ~ && git clone -b claude/awesome-dirac-9k6p3n https://github.com/CartoonUsername/MMO.git Autohaus-MMO && chmod +x Autohaus-MMO/Autohaus/*.command && open Autohaus-MMO/Autohaus
```

Das macht vier Dinge: holt das Projekt in den Ordner `Autohaus-MMO` in deinem
Benutzerordner, macht die Startdateien anklickbar, und öffnet den Ordner im Finder.

Wenn macOS beim ersten Mal fragt, ob die **Befehlszeilentools** installiert werden
sollen: ja, bestätigen und warten. Das ist Apples eigenes Git und einmalig nötig.

---

## Danach: nur noch doppelklicken

Im geöffneten Ordner liegen zwei Dateien:

| Datei | Was sie tut |
|---|---|
| **`start.command`** | Spielen. Holt den neuesten Stand und startet das Spiel. |
| **`bearbeiten.command`** | Bauen und testen. Öffnet den Godot-Editor mit dem Projekt. |

Beim ersten Doppelklick lädt sich Godot selbst herunter (rund 120 MB, nur dieses eine
Mal). Jeder weitere Start geht sofort los und holt vorher automatisch meinen neuesten
Stand — du musst nichts aktualisieren.

**Beim allerersten Doppelklick** sagt macOS vermutlich, die Datei stamme von einem
nicht verifizierten Entwickler. Dann: Rechtsklick auf die Datei → **Öffnen** →
im Dialog noch einmal **Öffnen**. Das ist nur beim ersten Mal nötig.

Tipp: Zieh die beiden Dateien ins Dock oder in die Finder-Seitenleiste, dann sind sie
immer einen Klick entfernt.

---

## Im Spiel (`start.command`)

Stand 2026-11-29: Das Spiel startet mit dem **Hof Dornegg** und den vier geerbten Wagen; der Prolog
erscheint sofort. Gespielt wird mit Knöpfen:

| Bereich | Was geht |
|---|---|
| Angebote heute | Sichtprüfung, Kaufen (manchmal war ein anderer Händler schneller) |
| Bestand | Sichtprüfung, Papiere, Gutachten, Reparieren, Inserieren; oben: belegte Stellplätze (7) und Betriebskosten je Tag |
| Links | Aufgaben des Kapitels, wartende Kunden („Gespräch führen“), Reklamationen, ab Kapitel 5 die Innungsprüfung |
| Gespräch | Bedarf, Fahrzeug zeigen, Antworten auf Einwände, Zugabe, Kundenangebot annehmen oder Preis halten, Abschluss, Altwagen in Zahlung nehmen |
| Unten | Tag beenden (Enter), Geschichte nachlesen (G), Auktion Lindhafen (ab Kapitel 4), Hof in 3D (der alte Entwurf mit echten Maßen) |

**Grauthal erkunden** (Knopf unten): die ganze Region mit deinen Autos befahren – W/S Gas und Bremse, A/D lenken, Tab anderes Auto, M Karte, Esc zurück zum Hof. Mängel spürst du beim Fahren. Auf den Straßen ist Verkehr unterwegs – er bremst vor dir, weicht aber nicht aus.

**Probefahrt** (in der Besichtigung eines Angebots): Die Sichtprüfung zeigt nur Karosserie, Lack, Reifen, Bremsen und Innenraum. Motor, Getriebe, Fahrwerk und Elektrik erfährst du erst bei der Probefahrt. „Probefahrt“ setzt dich in das Auto des Verkäufers; oben rechts steht, was du testen sollst (z. B. Vollbremsung aus über 50 km/h). Nach mindestens 300 m beendest du mit Esc; geprüft ist genau, was du getestet hast. „Befund ohne Fahren übernehmen“ lässt den Verkäufer fahren – dann kommt nicht jede Baugruppe dran.

**Technikprüfung, Vollcheck, Gutachten** (ebenfalls in der Besichtigung): kosten 49, 89 und 299 €, das Ergebnis kommt mit dem nächsten Tag. Bis dahin hält der Verkäufer das Auto für dich zurück. Das Gutachten zeigt auch verschwiegene Unfälle und einen manipulierten Tacho.

**Hauptmenü:** Das Spiel startet jetzt im Hauptmenü (Weiterspielen, Neues Spiel, Spielstand laden, Einstellungen). Im Spiel öffnet Esc die Pause. Nach „Tag beenden“ kommt der Abendabschluss mit fünf Zahlen; sonntags ist Ruhetag. Am Anfang führt eine gelbe Leiste durch die ersten Schritte (überspringbar).

**Tagesuhr:** Dein Arbeitstag geht von 7 bis 19 Uhr (oben im Spielkopf). Hinfahren zu einem Angebot kostet beim ersten Mal 1 bis 2,5 Stunden, jede Prüfung und jeder Ortsbesuch kostet ihre Minuten, und Fahren in der Welt lässt die Uhr laufen. Nach Feierabend geht draußen nichts mehr; „Tag beenden“ startet den nächsten Morgen. Inserieren, Werkstatt und Kundengespräche auf dem Hof gehen immer.

**Orte mit Wirkung** (in „Grauthal erkunden“): Vier Orte haben einen gelben Leuchtkreis auf der Straße, auf der Karte (M) als gelbe Scheibe. Fahr mit dem passenden Auto hinein, halte an und wähle mit E oder der Maus:
- **Prüfstelle Grauthal** (Ratsbogen): HU für das Auto, mit dem du kommst (163 €). Steht in der Bestandsliste „HU fällig“, lohnt sich das: Mit frischer HU ist das Auto mehr wert.
- **Aufbereitung Walbek** (Hafenbeckenweg): Lack und Innenraum aufhübschen lassen; das Auto bleibt dort, bis es fertig ist.
- **Auktionshalle Lindhafen** (ab Kapitel 4): selbst hingefahren sparst du den Transporter.
- **Kfz-Innung** (ab Kapitel 5): Antrag auf „Geprüftes Haus“.
- **Werkstatt Kessel** (Walbeker Straße): Technik schneller als in deiner Werkstatt, aber teurer.
- **Reifenhaus Jandt** (Drahtzieherweg): Reifen sofort.
- **Lackiererei Brauch** (Rangiergasse): bester Lack, aber drei Wochen Wartezeit.
- **Teilehof Grasnick** (Bockwiesen, Oberdorne): Gebrauchtteil für ein Zehntel des Teilepreises; ob es hält, zeigt sich erst beim Einbau.
- **Speditionshof am Hafenbecken**: ein Auto sofort an den Export abgeben (82 % des Marktwerts minus 150 €) – der sichere Ausgang für Ladenhüter.
- **Nordkranz-Filiale Walbek** und **Autohaus Lenkeit** (Mühlentor): Preise der Konkurrenz und Marktindex je Segment, mit Grund, warum der Markt gerade steigt oder fällt; deine eigenen Inserate stehen zum Vergleich darunter.
- **Regionalbank Grauthal** (Ratsbogen): Kredit bis 60 % deines Bestandswerts, 8,9 % Zinsen im Jahr, monatlich abgebucht; zurückzahlen jederzeit.

Die Geschichte läuft bis zum Epilog; Szenen erscheinen, wenn ihr Auslöser im Spiel eintritt.

### Ohne Grafik: Textmodus

Im Terminal, im Ordner `Autohaus-MMO/Autohaus`:

```bash
python3 tools/spiele_text.py --seed probe-1
```

Dieselben Regeln wie im Spiel, nur als Text; `hilfe` zeigt die Befehle (`angebote`, `kaufen a3`,
`inserieren f2`, `kunde v1`, `szene`, `tag` …). Mit `--aufzeichnung lauf.jsonl` werden alle Befehle
mitgeschrieben, damit ein Lauf genau nachgespielt werden kann.

---

## Im Editor (`bearbeiten.command`)

Godot ist die Software, in der gebaut **und** sofort getestet wird — beides im selben
Fenster:

| Taste | Wirkung |
|---|---|
| `F5` | Spiel starten |
| `F6` | nur die gerade offene Szene starten |
| `F8` | laufendes Spiel beenden |

Unten im Fenster: Reiter **Ausgabe** zeigt Meldungen, während es läuft, Reiter
**Debugger** hält bei einem Fehler an und zeigt die Zeile.

Wo was liegt:

| Pfad | Inhalt |
|---|---|
| `godot/szenen/hof.tscn` | die Szene, die beim Start läuft |
| `godot/skripte/` | der Code: Hofbau, Fahrzeugbau, Karosserie, Kalkulation, Oberfläche |
| `godot/daten/hof.json` | alle Maße des Grundstücks, Stellplätze, Gebäude |
| `godot/daten/fahrzeuge_graubox.json` | Fahrzeugtypen, Lackfarben, Bestand, Rechenwerte |

Am schnellsten siehst du etwas, wenn du in den beiden JSON-Dateien eine Zahl änderst
und `F5` drückst — die Szene wird vollständig daraus gebaut.

**Wichtig:** Änderungen, die du hier machst, liegen erst nur auf deinem Mac. Der
Starter überschreibt sie nicht, aktualisiert dann aber auch nicht mehr, sondern nennt
dir die betroffenen Dateien. Sag mir, was du geändert hast, dann übernehme ich es ins
Repository.

---

## Wenn etwas nicht geht

Jede Fehlermeldung im schwarzen Fenster sagt, was zu tun ist. Das Fenster bleibt offen,
bis du die Eingabetaste drückst — schick mir den Text daraus, dann sehe ich nach.

| Meldung | Bedeutung |
|---|---|
| „GitHub ist nicht erreichbar“ | Kein Netz. Das Spiel startet trotzdem, mit dem Stand auf der Platte. |
| „Es gibt eigene Änderungen“ | Du hast selbst etwas geändert. Es wird nichts überschrieben und nicht aktualisiert. |
| „Godot fehlt noch“ | Normal beim ersten Start, der Download läuft gerade. |
| „Das Spielprojekt fehlt“ | Die angeklickte Datei liegt nicht im Ordner `Autohaus`. |

Godot landet unter `~/Library/Application Support/Autohaus/Godot.app`. Hast du Godot
4.5 schon selbst im Programme-Ordner, wird das genommen und nichts geladen.

---

## Was geprüft ist und was nicht

Ehrlich gesagt: Die Skripte sind auf Linux geschrieben und dort geprüft — Syntax,
Shellcheck ohne Warnungen, und die Logik (Stand holen, eigene Änderungen erkennen,
fehlendes Projekt melden, Projekt einlesen) ist in einem frischen Klon durchgespielt.
**Auf einem Mac konnte ich sie nicht ausführen**, weil ich keinen habe. Nicht erprobt
sind damit der Godot-Download für macOS, das Entfernen der Gatekeeper-Quarantäne und
das Verhalten beim Doppelklick im Finder. Wenn einer dieser Schritte klemmt, schick mir
die Meldung — das ist dann in Minuten behoben.
