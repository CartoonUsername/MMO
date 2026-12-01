#!/bin/bash
# Autohaus - Entwurf BEARBEITEN und dabei testen (macOS)
#
# Doppelklick: holt den neuesten Stand und oeffnet den Godot-Editor mit dem Projekt.
# Das ist die Software, in der gebaut und sofort getestet wird - beides im selben
# Fenster. Die wichtigsten Tasten im Editor:
#
#   F5        Spiel starten (die Hauptszene, also der Hof)
#   F6        nur die gerade geoeffnete Szene starten
#   F8        laufendes Spiel beenden
#   unten     Reiter "Ausgabe": Meldungen und Fehler, waehrend es laeuft
#             Reiter "Debugger": haelt bei Fehlern an und zeigt die Zeile
#
# Zum blossen Spielen ohne Editor: start.command

set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=werkzeuge/mac_gemeinsam.sh
source "$HIER/werkzeuge/mac_gemeinsam.sh" || {
  printf 'Die Datei werkzeuge/mac_gemeinsam.sh fehlt - ist der Ordner vollstaendig?\n'
  printf '\nZum Schliessen die Eingabetaste druecken. '; read -r _ || true; exit 1
}

PROJEKT="$HIER/godot"

kopf "Bearbeiten und testen"
stand_holen "$HIER"
godot_bereitstellen || ende 1
projekt_vorbereiten "$PROJEKT" || ende 1

sage "Editor oeffnen"
hinweis "F5 startet das Spiel, F8 beendet es wieder."
hinweis "Die Szene liegt unter szenen/hof.tscn, die Skripte unter skripte/."
hinweis "Masse und Fahrzeuge stehen in daten/hof.json und daten/fahrzeuge_graubox.json -"
hinweis "wer dort eine Zahl aendert, sieht die Wirkung beim naechsten F5."
printf '\n'
hinweis "Achtung: Aenderungen hier sind erstmal nur auf deinem Mac."
hinweis "Sag mir, was du geaendert hast, dann uebernehme ich es ins Repository -"
hinweis "sonst wird es beim naechsten Aktualisieren uebersprungen."
printf '\n'

# -e oeffnet den Editor statt das Spiel direkt zu starten.
"$GODOT" -e --path "$PROJEKT"
CODE=$?

if [ "$CODE" -ne 0 ]; then
  fehler "Der Editor wurde mit Code $CODE beendet."
  hinweis "Wenn er gar nicht aufging, schick mir den Text aus diesem Fenster."
  ende "$CODE"
fi
ende 0
