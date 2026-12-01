# CLAUDE.md – Autohaus (Vorgabe des Inhabers, 2026-12-01)

Bei jeder Aufgabe am Autohaus-Spiel: vor jedem Schritt prüfen, welche Skills und Konnektoren helfen, und sie aktiv nutzen statt aus dem Gedächtnis zu arbeiten. Die Regeln der übergeordneten `CLAUDE.md` und der Skills gehen vor.

## 1. Projekt-Skills (`.claude/skills/`), immer zuerst
- `projekt-kickoff`: echten Stand lesen, genau ein Arbeitspaket vorschlagen und fertig bauen
- `autohaus-regelkern`: jede Regeländerung (Python-Referenz, Godot-Spiegel, Replays, SPIELMODUS-Schalter)
- `autohaus-pruefen`: vor jedem „fertig“ und jedem Commit (pruefe.sh schnell, Python-Suite, Godot-Tests, Replays)
- `autohaus-balance`: eine Zahl pro Schritt, vorher und nachher messen
- `autohaus-inhalte`: Kanon, Fahrzeuge, Quests, Dialoge, Erfolge
- `autohaus-oberflaeche`: Fenster, Texte, Übersetzung, Steuerung, Barrierefreiheit
- `autohaus-welt-optik`: 3D-Welt, Modelle, Fahrgefühl, Licht, Leistung
- `autohaus-spieltest`: T1 bis T5 vorbereiten und auswerten
- `autohaus-steam`: Store-Seite, Builds, Erfolge, Demo, Release

## 2. Plugin-Skills
- `frontend-design`: Gestaltung jedes neuen oder überarbeiteten Fensters
- `code-review`: Review jeder größeren Änderung vor dem Commit
- `simplify`: Code nach dem Bauen aufräumen
- `security-review`: vor Steam-Builds und bei allem mit Netzwerk oder Dateien
- `skill-creator`: wiederkehrende Abläufe als neuen Projekt-Skill anlegen
- `meshy-3d-generation`, `mojulo`, `spritecook-*`: 3D-Modelle, Prototyp-Welten, UI-Kits und Texturen (Kosten vorher zeigen)

## 3. Konnektoren
- Context7: aktuelle Godot-4.7-Dokumentation vor jedem Godot-Code, der APIs nutzt
- Figma / Wonder: Fenster-Entwürfe vor dem Bau in Godot; Entwürfe aus Figma lesen und umsetzen
- Adobe: Logos, Store-Bilder, Schriften
- Higgsfield: Konzeptbilder, 3D-Modelle, Trailer; KI-Inhalte für Steam kennzeichnen
- Spatial Compiler: engine-fertige 3D-Objekte; Preis vorher zeigen, Zustimmung einholen
- Glitchless: Telemetrie, Abstürze, Ruckler, vor allem für T1
- Sentry: Absturzberichte der Steam-Builds
- Theysaid: Bedienbarkeitstests an Prototypen, Start nur nach Freigabe
- Flockbay: Steam-Marktanalyse (vergleichbare Spiele, Preis, Tags)
- General Translation: weitere Sprachen für `daten/ui_texte.json`
- Linear: Arbeitspakete und Fehler als Issues
- Notion / Google Drive: Kanon-Wiki, Pläne, Tester-Rückmeldungen

## 4. Feste Regeln
- Zahlen in `daten/*.json` mit `_quelle`, nie im Code
- alte Replays und Golden-Dateien bleiben byte-gleich; neues Verhalten hinter einem SPIELMODUS-Schalter, der Stand davor wird als `SPIELMODUS_Vn` in Python und Godot eingefroren
- Godot-Kern bleibt rein; JSON-Zahlen in Godot nach `int` wandeln
- Tests wirklich ausführen und echte Ergebnisse melden
- Vorschläge als „Vorschlag (Claude)“ kennzeichnen
- kein Pay-to-win, keine endlosen passiven Geldquellen, keine Geheimnisse im Repo
- Kosten bezahlter Konnektoren immer vorher zeigen und Zustimmung einholen

Am Ende jedes Arbeitspakets in einer Zeile melden, welche Skills und Konnektoren benutzt wurden und warum.
