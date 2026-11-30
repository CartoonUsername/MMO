#!/bin/bash
# Gemeinsamer Teil von start.command und bearbeiten.command.
#
# Diese Datei wird nicht angeklickt, sondern von den beiden Startdateien geladen.
# Sie holt den neuesten Stand und richtet Godot ein. Bewusst getrennt, damit der
# Download und die Quarantaene-Behandlung nur an einer Stelle gepflegt werden.

set -uo pipefail

BRANCH="claude/awesome-dirac-9k6p3n"
REPO="https://github.com/CartoonUsername/MMO.git"
GODOT_VERSION="4.7.2-stable"   # unter dieser Version getestet (2026-11-28)
GODOT_ZIP="Godot_v${GODOT_VERSION}_macos.universal.zip"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${GODOT_ZIP}"

WERKZEUGE_HEIM="$HOME/Library/Application Support/Autohaus"
GODOT_APP="$WERKZEUGE_HEIM/Godot.app"
GODOT="$GODOT_APP/Contents/MacOS/Godot"

sage()    { printf '\n\033[1m%s\033[0m\n' "$*"; }
hinweis() { printf '   %s\n' "$*"; }
fehler()  { printf '\n\033[1;31mDas hat nicht geklappt:\033[0m %s\n' "$*"; }

ende() {
  local code="${1:-0}"
  printf '\n'
  if [ "$code" -eq 0 ]; then
    printf 'Fertig. Du kannst dieses Fenster schliessen.\n'
  else
    printf 'Abgebrochen. Du kannst dieses Fenster schliessen.\n'
    printf 'Wenn du nicht weiterkommst, schick mir den Text aus diesem Fenster.\n'
  fi
  printf '\nZum Schliessen die Eingabetaste druecken. '
  read -r _ || true
  exit "$code"
}

kopf() {
  printf '\033[1m===========================================\033[0m\n'
  printf '\033[1m  Autohaus - %s\033[0m\n' "$1"
  printf '\033[1m===========================================\033[0m\n'
}

# Neuesten Stand holen. Eigene Aenderungen werden nie stillschweigend verworfen.
stand_holen() {
  local ordner="$1"
  sage "Neuesten Stand holen"

  if ! git -C "$ordner" rev-parse --git-dir >/dev/null 2>&1; then
    hinweis "Dieser Ordner ist keine Git-Arbeitskopie - es wird nicht aktualisiert."
    hinweis "Fuer automatische Updates einmal im Terminal:"
    hinweis "  git clone -b $BRANCH $REPO ~/Autohaus-MMO"
    return 0
  fi
  if ! command -v git >/dev/null 2>&1; then
    hinweis "Git ist nicht installiert - es wird der Stand auf der Platte gespielt."
    return 0
  fi
  # Absichtlich nur der Autohaus-Ordner und nicht das ganze Repository: ein Problem in
  # einem anderen Projektteil (etwa eine Datei, die Git wegen LFS dauerhaft als geaendert
  # fuehrt) wuerde sonst jedes Update blockieren. Genau das trat am 2026-11-28 auf.
  if ! git -C "$ordner" diff --quiet -- . || ! git -C "$ordner" diff --cached --quiet -- .; then
    hinweis "Es gibt eigene Aenderungen im Autohaus-Ordner. Ich lasse sie unberuehrt und"
    hinweis "aktualisiere nicht, damit nichts von deiner Arbeit verloren geht."
    hinweis "Welche Dateien das sind:"
    git -C "$ordner" diff --name-only -- . | sed 's/^/     /' | head -10
    return 0
  fi

  hinweis "Hole Branch $BRANCH ..."
  if ! git -C "$ordner" fetch --quiet origin "$BRANCH" 2>/dev/null; then
    hinweis "GitHub ist nicht erreichbar (kein Netz?) - es wird der Stand auf der"
    hinweis "Platte verwendet. Das ist kein Fehler, nur eben nicht der neueste Stand."
    return 0
  fi
  if ! git -C "$ordner" checkout --quiet -B "$BRANCH" FETCH_HEAD 2>&1; then
    hinweis "Der neue Stand liess sich nicht einspielen - es wird der Stand auf der"
    hinweis "Platte verwendet. Schick mir den Text aus diesem Fenster, dann sehe ich nach."
    return 0
  fi
  hinweis "Aktualisiert auf $(git -C "$ordner" log -1 \
           --format='%h vom %ad' --date=format:'%d.%m.%Y %H:%M' 2>/dev/null)"
}

# Godot bereitstellen. Setzt bei Erfolg $GODOT auf ein ausfuehrbares Programm.
godot_bereitstellen() {
  sage "Godot pruefen"

  # Schon selbst installiert? Dann das nehmen und nichts laden. Gesucht wird dort, wo
  # man Godot nach dem Herunterladen typischerweise liegen laesst; nur Version 4 zaehlt.
  local kandidat
  for kandidat in "$GODOT_APP" "/Applications/Godot.app" "$HOME/Applications/Godot.app" \
                  "$HOME/Downloads/Godot.app" "$HOME/Desktop/Godot.app"; do
    local bin="$kandidat/Contents/MacOS/Godot"
    if [ -x "$bin" ] && "$bin" --version 2>/dev/null | grep -q '^4\.'; then
      GODOT="$bin"
      hinweis "Godot gefunden: $kandidat ($("$bin" --version 2>/dev/null | cut -c1-12))"
      return 0
    fi
  done

  hinweis "Godot fehlt noch und wird jetzt geladen (rund 120 MB, nur dieses eine Mal)."
  mkdir -p "$WERKZEUGE_HEIM" || { fehler "Kann $WERKZEUGE_HEIM nicht anlegen."; return 1; }
  if ! curl -fL --progress-bar -o "$WERKZEUGE_HEIM/$GODOT_ZIP" "$GODOT_URL"; then
    fehler "Download fehlgeschlagen."
    hinweis "Pruefe die Internetverbindung und klicke die Datei noch einmal an."
    hinweis "Oder lade Godot $GODOT_VERSION selbst von godotengine.org/download/macos"
    hinweis "und ziehe Godot.app in den Programme-Ordner."
    return 1
  fi

  hinweis "Entpacke ..."
  rm -rf "$GODOT_APP"
  if ! unzip -q -o "$WERKZEUGE_HEIM/$GODOT_ZIP" -d "$WERKZEUGE_HEIM"; then
    fehler "Das Entpacken ist fehlgeschlagen."
    return 1
  fi
  if [ ! -d "$GODOT_APP" ]; then
    local gefunden
    gefunden="$(find "$WERKZEUGE_HEIM" -maxdepth 1 -name '*.app' -type d | head -1)"
    [ -n "$gefunden" ] && mv "$gefunden" "$GODOT_APP"
  fi
  rm -f "$WERKZEUGE_HEIM/$GODOT_ZIP"

  # Ohne das Entfernen der Quarantaene meldet macOS die App als beschaedigt.
  xattr -dr com.apple.quarantine "$GODOT_APP" 2>/dev/null || true
  [ -f "$GODOT" ] && chmod +x "$GODOT" 2>/dev/null || true

  if [ ! -x "$GODOT" ]; then
    fehler "Godot wurde geladen, laesst sich aber nicht starten."
    hinweis "Erwartet wurde: $GODOT"
    return 1
  fi
  hinweis "Godot ist eingerichtet."
}

# Pruefen, dass das Spielprojekt da ist, und beim ersten Mal einlesen.
projekt_vorbereiten() {
  local projekt="$1"
  sage "Projekt vorbereiten"

  if [ ! -f "$projekt/project.godot" ]; then
    fehler "Das Spielprojekt fehlt."
    hinweis "Erwartet wurde: $projekt/project.godot"
    hinweis "Liegt die angeklickte Datei im Ordner 'Autohaus' des Repositorys?"
    return 1
  fi
  # Die Skriptklassen (T, Spielstand, KernSpiel ...) stehen in einer Liste, die Godot
  # nur beim Einlesen schreibt. Fehlt sie oder ist ein Skript neuer als sie (neuer Stand
  # geholt), wird neu eingelesen - sonst meldet Godot "Identifier not declared".
  local liste="$projekt/.godot/global_script_class_cache.cfg"
  if [ ! -f "$liste" ] || [ -n "$(find "$projekt" -path "$projekt/.godot" -prune -o \( -name '*.gd' -o -name 'project.godot' \) -newer "$liste" -print -quit)" ]; then
    hinweis "Neuer Stand: lese das Projekt ein (dauert etwa eine halbe Minute) ..."
    "$GODOT" --headless --path "$projekt" --import >/dev/null 2>&1 || true
    touch "$liste" 2>/dev/null || true
  fi
  hinweis "Bereit."
}
