#!/usr/bin/env bash
# AP124 (Vorschlag Claude): holt die CC0-Assets der Grafik-Referenz. Grosse Dateien liegen nicht im Repo.
# Quellen und Lizenzen: LIZENZEN.md. Aufruf aus beliebigem Ordner: bash hole_assets.sh
set -euo pipefail
HIER="$(cd "$(dirname "$0")" && pwd)"
A="$HIER/godot/assets"
mkdir -p "$A/hdri" "$A/modelle" "$A/texturen"
api() { curl -fsSL "https://api.polyhaven.com/files/$1"; }
for h in kloofendal_48d_partly_cloudy_puresky industrial_sunset_02_puresky; do
  [ -s "$A/hdri/$h.hdr" ] && continue
  url=$(api "$h" | python3 -c "import json,sys;print(json.load(sys.stdin)['hdri']['2k']['hdr']['url'])")
  curl -fsSL -o "$A/hdri/$h.hdr" "$url"
done
for m in jacaranda_tree shrub_02 shrub_04 potted_plant_02; do
  [ -s "$A/modelle/$m/$m.gltf" ] && continue
  mkdir -p "$A/modelle/$m"
  api "$m" | python3 -c "
import json,sys
g=json.load(sys.stdin)['gltf']['1k']['gltf']
print(g['url'],'$m.gltf')
for k,v in g['include'].items(): print(v['url'],k)" | while read -r u k; do
    mkdir -p "$A/modelle/$m/$(dirname "$k")"; curl -fsSL -o "$A/modelle/$m/$k" "$u"; done
done
# ambientCG-Texturen (CC0) aus dem Spiel kopieren, damit beide Engines dieselben Karten nutzen
for t in asphalt pflaster putz blech tor; do
  mkdir -p "$A/texturen/$t"; cp "$HIER/../../godot/texturen/$t/"*.jpg "$A/texturen/$t/"
done
echo "Assets vollstaendig in $A"
