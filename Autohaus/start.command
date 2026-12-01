#!/bin/bash
# Autohaus - Entwurf SPIELEN (macOS)
#
# Doppelklick: holt den neuesten Stand und startet das Spiel.
# Beim ersten Mal wird Godot geladen (rund 120 MB), danach geht es sofort los.
#
# Willst du am Spiel selbst etwas aendern und es dabei testen, nimm
# bearbeiten.command - das oeffnet den Godot-Editor, in dem F5 das Spiel startet.

set -uo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=werkzeuge/mac_gemeinsam.sh
source "$HIER/werkzeuge/mac_gemeinsam.sh" || {
  printf 'Die Datei werkzeuge/mac_gemeinsam.sh fehlt - ist der Ordner vollstaendig?\n'
  printf '\nZum Schliessen die Eingabetaste druecken. '; read -r _ || true; exit 1
}

PROJEKT="$HIER/godot"

kopf "Entwurf spielen"
stand_holen "$HIER"
godot_bereitstellen || ende 1
projekt_vorbereiten "$PROJEKT" || ende 1

sage "Spiel starten"
hinweis "Tasten: 1-5 Blickwinkel, T Tagesabschluss, F1-F3 Sortierung der Liste,"
hinweis "B Bestandsliste, M Messleiste, R Raster, Z Zustandsfarben,"
hinweis "Leertaste Markierung, Esc beendet."
printf '\n'

"$GODOT" --path "$PROJEKT"
CODE=$?

if [ "$CODE" -ne 0 ]; then
  fehler "Das Spiel wurde mit Code $CODE beendet."
  hinweis "Wenn es gar nicht aufging, schick mir den Text aus diesem Fenster."
  ende "$CODE"
fi
ende 0
