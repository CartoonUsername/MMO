# Spielanalyse – Spiele auswerten, während du spielst

Läuft nur auf **deinem PC**, speichert nur dort und lädt nichts hoch. Es macht alle 10 Sekunden ein verkleinertes Bildschirmfoto (fast gleiche Bilder werden übersprungen) und merkt sich Momente, die du mit einer Taste markierst. Danach baut es aus allem wenige Übersichtsbilder, die du in den Chat hochlädst.

## Einmal einrichten (Windows)
1. Python 3.11+ installieren (python.org, „Add to PATH“ anhaken), falls noch nicht da.
2. Ordner `Tools/spielanalyse` aus dem Repo auf den PC holen (`git pull`).
3. Doppelklick auf `start.bat` (installiert beim ersten Mal die drei kleinen Pakete und startet die Aufnahme).

## Beim Spielen
- Beim Start fragt `start.bat` nach einem Teil des **Fenstertitels** vom Spiel (die Liste der offenen Fenster steht darüber, z. B. „Car For Sale Simulator“ → `Car For Sale`). Dann wird **nur dieses Fenster und nur solange es im Vordergrund ist** aufgenommen; Desktop, Chat und andere Programme bleiben ungesehen. Leer lassen = ganzer Bildschirm.
- Fenster-/Vollbild-Spiel starten (am besten im **Fenster ohne Rand** oder Vollbild auf dem Hauptmonitor).
- **F8** = „das nervt“, **F9** = „das ist gut“, **F10** = „Idee“ (jeweils ein Piepton und ein Bild in voller Qualität). **F7** = Pause/weiter. **F6** = Aufnahme beenden.
- Optional: Schreibe in die Datei `notizen.txt` im Sitzungsordner Zeilen wie `12:30 Verkaufen dauert zu lange` (Zeit seit Aufnahmebeginn, steht im Dateinamen der Bilder).

## Danach
```bash
python spielanalyse.py report sessions\2026-11-27_20-15-03
```
Im Ordner `zum_hochladen` liegen `bericht.md`, Übersichtsbilder (je 9 Bilder mit Zeit) und alle markierten Momente. **Lade diese Dateien in den Chat hoch** und schreibe das Spiel dazu. Zum Löschen: `python spielanalyse.py clean sessions\<Sitzung>`.

## Stattdessen aus einem fertigen Video (z. B. Xbox Game Bar, Windows-Taste + G, oder OBS)
```bash
python -m pip install opencv-python-headless
python spielanalyse.py video "C:\Users\<Name>\Videos\Captures\<Datei>.mp4" --interval 10
```
Das zieht alle 10 Sekunden ein Bild (Standbilder und Menüs werden übersprungen) und baut gleich den Ordner `zum_hochladen` (die Zeiten im Bericht sind Zeiten im Video). Marker gibt es hier nicht, schreib stattdessen Zeitpunkte und Eindrücke in den Chat.

## Systemauslastung (gegen Ruckeln)
Während der Aufnahme misst das Werkzeug alle 2 Sekunden Prozessor- und Arbeitsspeicher-Auslastung, bei NVIDIA-Grafikkarten auch GPU und Grafikspeicher (über `nvidia-smi`). Im Bericht stehen Mittel- und Höchstwerte, Zeitspannen mit Dauerlast (CPU/RAM ab 90 %, GPU ab 95 %), die Werte zum Zeitpunkt jedes Markers und das Bild `auslastung.png` mit Verlauf und Marker-Strichen. Das ersetzt keine FPS-Anzeige, zeigt aber, ob dein PC an der Grenze ist. Es werden nur Zahlen gespeichert, keine Prozessnamen.

## Datenschutz
Ohne Fenstertitel wird der ganze Hauptmonitor fotografiert: schließe dann vorher Chat-, Mail- und Passwort-Fenster oder spiele im Vollbild. Tastendrücke werden nur für F6–F10 ausgewertet und nie gespeichert. Prüfe die Bilder vor dem Hochladen, wenn dort Privates zu sehen sein könnte.

## Grenzen
Das ist keine Live-Übertragung: ich sehe die Bilder erst, wenn du sie hochlädst. Das Aufnahmeteil (Bildschirm, Tasten) konnte ich auf dem Linux-Server nicht testen; Bildaufnahme-Logik, Bericht und Übersichtsbilder sind mit Fake-Bildern getestet (`python -m unittest test_spielanalyse`). Wenn etwas auf deinem PC nicht startet, schick mir die Fehlermeldung.
