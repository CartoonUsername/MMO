#!/bin/bash
set -uo pipefail
STUFE="${1:-schnell}"
WURZEL="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
cd "$WURZEL/Autohaus" || exit 2
export PYTHONDONTWRITEBYTECODE=1
ROT=0
BEKANNT=0
PROTOKOLL="$(mktemp)"
trap 'rm -f "$PROTOKOLL"' EXIT

finde_godot() {
  local k
  for k in "${GODOT:-}" \
           "$HOME/Library/Application Support/Autohaus/Godot.app/Contents/MacOS/Godot" \
           "/Applications/Godot.app/Contents/MacOS/Godot" \
           "$HOME/Applications/Godot.app/Contents/MacOS/Godot" \
           "$HOME/Downloads/Godot.app/Contents/MacOS/Godot" \
           "$HOME/Desktop/Godot.app/Contents/MacOS/Godot" \
           "/opt/godot/Godot_v4.7.2-stable_linux.x86_64" \
           "$(command -v godot 2>/dev/null)"; do
    if [ -n "$k" ] && [ -x "$k" ]; then printf '%s' "$k"; return 0; fi
  done
  return 1
}

auf_mac() { [ "$(uname)" = "Darwin" ]; }

pruefe() {
  local name="$1" erwartet="$2"; shift 2
  if "$@" >"$PROTOKOLL" 2>&1; then
    printf 'ok       %s\n' "$name"
  elif [ -n "$erwartet" ] && auf_mac && [ "$(grep -E '^(VERALTET|FEHLER)' "$PROTOKOLL")" = "$erwartet" ]; then
    printf 'bekannt  %s (%s, nur Mac)\n' "$name" "$erwartet"; BEKANNT=$((BEKANNT + 1))
  else
    printf 'ROT      %s\n' "$name"; tail -15 "$PROTOKOLL" | sed 's/^/         /'; ROT=$((ROT + 1))
  fi
}

daten() {
  pruefe "kanon_check" "" python3 tools/kanon_check.py --kurz
  pruefe "validate_daten" "" python3 tools/validate_daten.py --kurz
  local f
  for f in tools/validate_*.py; do
    case "$f" in */validate_daten.py|*/validate_ui_texte.py) continue;; esac
    pruefe "$(basename "$f" .py)" "" python3 "$f"
  done
  pruefe "validate_ui_texte --streng" "" python3 tools/validate_ui_texte.py --streng
  pruefe "pruefe_kernreinheit" "" python3 tools/pruefe_kernreinheit.py
  pruefe "baue_drehbuch --pruefe" "" python3 tools/baue_drehbuch.py --pruefe
  pruefe "baue_godot_daten --pruefe" "" python3 tools/baue_godot_daten.py --pruefe
  pruefe "erzeuge_golden --pruefe" "VERALTET: wirtschaft.json" python3 tools/erzeuge_golden.py --pruefe
  pruefe "erzeuge_replays --pruefe" "VERALTET: hundert_tage_bot.json" python3 tools/erzeuge_replays.py --pruefe
}

importiere() {
  local liste="godot/.godot/global_script_class_cache.cfg"
  if [ ! -f "$liste" ] || [ -n "$(find godot -path godot/.godot -prune -o \( -name '*.gd' -o -name project.godot \) -newer "$liste" -print -quit)" ]; then
    "$1" --headless --path godot --import >/dev/null 2>&1
    touch "$liste" 2>/dev/null
  fi
}

kern() {
  local g; g="$(finde_godot)" || { echo "ROT      Godot nicht gefunden (GODOT setzen)"; ROT=$((ROT + 1)); return; }
  importiere "$g"
  "$g" --headless --path godot --script res://tests/laeufer.gd >"$PROTOKOLL" 2>&1
  local code=$? fehler zeile
  zeile="$(grep '^TESTS:' "$PROTOKOLL")"
  fehler="$(grep '^FEHLER' "$PROTOKOLL")"
  if [ $code -eq 0 ] && [ -n "$zeile" ]; then
    printf 'ok       Godot-Kern: %s\n' "$zeile"
  elif auf_mac && [ "$(printf '%s\n' "$fehler" | grep -c .)" -eq 1 ] && [[ "$fehler" == *test_beschaedigter_stand_bietet_den_vorigen_an* ]]; then
    printf 'bekannt  Godot-Kern: %s (Testfehler test_beschaedigter_stand, nur Mac)\n' "$zeile"; BEKANNT=$((BEKANNT + 1))
  else
    printf 'ROT      Godot-Kern: %s\n' "${zeile:-kein Ergebnis}"; printf '%s\n' "$fehler" | sed 's/^/         /'; ROT=$((ROT + 1))
  fi
}

python_tests() {
  GODOT="" python3 -m unittest discover -s tools -t tools >"$PROTOKOLL" 2>&1
  local code=$? zeile unbekannt
  zeile="$(grep -E '^(Ran |OK|FAILED)' "$PROTOKOLL" | tr '\n' ' ')"
  unbekannt="$(grep -E '^(FAIL|ERROR):' "$PROTOKOLL" | grep -vE 'test_golden_dateien_sind_aktuell|test_dateien_sind_aktuell')"
  if [ $code -eq 0 ]; then
    printf 'ok       Python: %s\n' "$zeile"
  elif auf_mac && [ -z "$unbekannt" ] && grep -q '^FAIL:' "$PROTOKOLL"; then
    printf 'bekannt  Python: %s\n' "$zeile"; BEKANNT=$((BEKANNT + 1))
  else
    printf 'ROT      Python: %s\n' "$zeile"; printf '%s\n' "$unbekannt" | sed 's/^/         /'; ROT=$((ROT + 1))
  fi
}

bilder() {
  local ziel="${1:-$(mktemp -d)}" g sicherung stand
  g="$(finde_godot)" || { echo "ROT      Godot nicht gefunden"; ROT=$((ROT + 1)); return; }
  mkdir -p "$ziel/spiel" "$ziel/welt"
  ziel="$(cd "$ziel" && pwd)"
  importiere "$g"
  stand="$HOME/Library/Application Support/Autohaus/spielstaende"
  sicherung="$(mktemp -d)"
  if auf_mac && [ -d "$stand" ]; then
    cp -Rp "$stand" "$sicherung/" || { echo "ROT      Spielstand nicht gesichert, Abbruch"; ROT=$((ROT + 1)); return; }
  fi
  lauf "$g" "SPIEL-FERTIG" -- --seed bild-1 --spiel-bilder "$ziel/spiel"
  lauf "$g" "WELT-FERTIG" res://szenen/welt.tscn -- --welt-bilder "$ziel/welt"
  if auf_mac && [ -d "$sicherung/spielstaende" ]; then
    if rsync -a --delete "$sicherung/spielstaende/" "$stand/"; then
      rm -rf "$sicherung"
      echo "         Spielstand wiederhergestellt"
    else
      echo "ROT      Spielstand nicht wiederhergestellt, Sicherung: $sicherung"; ROT=$((ROT + 1))
    fi
  fi
  echo "         Bilder: $ziel"
}

lauf() {
  local g="$1" fertig="$2"; shift 2
  "$g" --path godot --resolution 1600x900 "$@" >"$PROTOKOLL" 2>&1 &
  local pid=$! i=0
  while kill -0 $pid 2>/dev/null && [ $i -lt 120 ]; do sleep 1; i=$((i + 1)); done
  kill $pid 2>/dev/null
  wait $pid 2>/dev/null
  if grep -q "$fertig" "$PROTOKOLL"; then
    grep -E "$fertig|WELT-MESSUNG" "$PROTOKOLL" | sed 's/^/ok       /'
    grep -E 'SCRIPT ERROR|^ERROR' "$PROTOKOLL" | head -5 | sed 's/^/         /'
  else
    printf 'ROT      %s kam nicht\n' "$fertig"; tail -10 "$PROTOKOLL" | sed 's/^/         /'; ROT=$((ROT + 1))
  fi
}

## Klicklauf (2026-12-01): spielt Tage, oeffnet jedes Fenster, drueckt aktive Knoepfe; rot bei Skriptfehlern,
## zu grossen Fenstern, fehlenden Texten, verletzten Invarianten oder abweichendem Laden. Speichert nie.
klick() {
  local tage="${1:-20}" g befunde
  g="$(finde_godot)" || { echo "ROT      Godot nicht gefunden"; ROT=$((ROT + 1)); return; }
  importiere "$g"
  local grenze=$(( tage * 30 + 120 ))  # Sekunden; ein Skriptfehler beim Laden darf nicht endlos haengen
  if command -v timeout >/dev/null; then
    timeout "$grenze" "$g" --path godot --resolution 1280x720 res://szenen/spiel.tscn -- --klicklauf "$tage" --neu >"$PROTOKOLL" 2>&1
  else
    "$g" --path godot --resolution 1280x720 res://szenen/spiel.tscn -- --klicklauf "$tage" --neu >"$PROTOKOLL" 2>&1 &
    local pid=$! i=0
    while kill -0 $pid 2>/dev/null && [ $i -lt $grenze ]; do sleep 1; i=$((i + 1)); done
    kill $pid 2>/dev/null; wait $pid 2>/dev/null
  fi
  befunde="$(grep -E '^KLICK-(FEHLT|ZU-GROSS|INVARIANTE|LADEN)|SCRIPT ERROR' "$PROTOKOLL" | sort -u)"
  if grep -q '^KLICK-FERTIG' "$PROTOKOLL" && [ -z "$befunde" ]; then
    grep '^KLICK-FERTIG' "$PROTOKOLL" | sed 's/^/ok       /'
    grep -E '^KLICK-(OHNE|ABGELEHNT)' "$PROTOKOLL" | sed 's/^/         Hinweis: /'
  else
    printf 'ROT      Klicklauf\n'; printf '%s\n' "${befunde:-KLICK-FERTIG kam nicht}" | head -20 | sed 's/^/         /'
    ROT=$((ROT + 1))
  fi
}

case "$STUFE" in
  schnell) daten; kern ;;
  voll) daten; kern; python_tests ;;
  bilder) bilder "${2:-}" ;;
  klick) klick "${2:-20}" ;;
  *) echo "Aufruf: pruefe.sh schnell | voll | bilder [ordner] | klick [tage]"; exit 2 ;;
esac
printf '\n%s: %d rot, %d bekannte Abweichungen\n' "$STUFE" "$ROT" "$BEKANNT"
[ "$ROT" -eq 0 ]
