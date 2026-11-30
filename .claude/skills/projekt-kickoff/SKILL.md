---
name: projekt-kickoff
description: Einstieg in jede Arbeit am Steam-Spiel Autohaus (Godot 4.7, Ordner Autohaus/). Benutzen bei "Kickoff", "wie ist der Stand", "was ist als Nächstes dran", "mach weiter mit Autohaus" oder vor jedem neuen Arbeitspaket. Liest den echten Stand, schlägt genau ein Arbeitspaket vor und führt es bis zum fertigen Stand.
---

# Projekt Kickoff – Autohaus für Steam

Einzelspieler-Autohändler-Simulation, Godot 4.7.2, GDScript, Deutsch und Englisch. Alles liegt in `Autohaus/`.
Der Rest des Repositorys (MMO, `reference/`, `client/`, `Game/`) ist ein anderes Projekt: nicht anfassen.

## 1. Stand holen
```bash
git -C ~/Autohaus-MMO fetch origin && git -C ~/Autohaus-MMO status -sb && git -C ~/Autohaus-MMO log -8 --format='%h %ad %s' --date=short
```
- Auf dem Branch arbeiten auch Cloud-Sitzungen. Liegt der Server vorn und ist lokal nichts geändert: `git pull --ff-only`. Sonst erst den Nutzer fragen.
- **Vorsicht:** `start.command` macht `git checkout -B <Branch> FETCH_HEAD`. Lokale Commits, die nicht gepusht sind, verschwinden dabei vom Branch. Nicht committete Änderungen in `Autohaus/` halten dagegen nur die Updates an. Nach einem Commit deshalb das Pushen ansprechen; gepusht wird nur auf Wunsch des Nutzers.

## 2. Lesen, in dieser Reihenfolge
1. `Autohaus/docs/INHABER-VORGABEN.md` – verbindlich, schlägt alles andere.
2. `Autohaus/daten/meilensteine.json` – Pakete mit `status`, `stand`, `abhaengigkeiten`.
3. `Autohaus/docs/ENTSCHEIDUNGEN-OFFEN.md` – F1 bis F17. F2 und F3 sind durch V10 entschieden.
4. Nur das Kapitel zum Paket: `Autohaus/docs/kapitel/` (Landkarte der Daten: `04a`).

Meilensteindaten können dem Code hinterherhinken (M2 stand am 2026-11-30 auf `offen`, obwohl die meisten Pakete gebaut waren). Immer gegen `git log` und den Code prüfen und den Unterschied nennen.

## 3. Ein Paket vorschlagen
Höchstens drei Kandidaten, eine Empfehlung. Je Kandidat: was der Spieler danach merkt, Abhängigkeiten, welche Vorgabe V oder Frage F betroffen ist, wie es abgenommen wird.
Reihenfolge der Prüffragen: Blockiert ein kaputter Test? Fehlt ein Abnahmekriterium des laufenden Meilensteins? Sonst nächstes Paket ohne offene Abhängigkeit. Pakete, die Menschen brauchen (Spieltests, Steam-Konto, Zahlungen), klar als „nur du“ kennzeichnen.

## 4. Umsetzen – passende Skill laden
| Aufgabe | Skill |
|---|---|
| Regel, Rechnung, Befehl, Spielstand | `autohaus-regelkern` |
| Fenster, Menü, Text, Bedienung | `autohaus-oberflaeche` |
| Ereignis, Ort, Auto, Quest, Dialog, Erfolg | `autohaus-inhalte` |
| Region, Fahren, Verkehr, Modelle, Licht, Ton | `autohaus-welt-optik` |
| Preise, Rendite, Schwierigkeit | `autohaus-balance` |
| Test mit Menschen | `autohaus-spieltest` |
| Store-Seite, Demo, Export, Release | `autohaus-steam` |
| Vor jedem „fertig“ | `autohaus-pruefen` |

## 5. Abschließen
- Tests zusammen mit der Umsetzung, wirklich ausgeführt, Ergebnis mit Zahlen berichten.
- `daten/meilensteine.json` (`status`, `stand`, `ergebnis`) und den Absatz in `docs/kapitel/06-Produktion-und-Veroeffentlichung.md` ergänzen; bei neuer Bedienung auch `SPIELEN-AUF-DEM-MAC.md` und `godot/README.md`.
- Neuer ausdrücklicher Wunsch des Inhabers: neue Zeile V‑n in `INHABER-VORGABEN.md`, sein Wortlaut in Anführungszeichen, die Umsetzung als „Vorschlag (Claude)“. Bestehende Zeilen nie ändern.
- Commit nur auf Wunsch. Muster: `Autohaus: <was der Spieler merkt> (APn)`.
- Der Nutzer bekommt am Ende: was neu ist, wo er es im Spiel findet, was nicht geprüft wurde.

## Leitplanken
- Steam, PC, Einzelspieler (V1); erfundene Marken (V4); kein Glücksspiel (V6), keine Mikrotransaktionen; zwei Geldebenen getrennt sichtbar (V8); echtes Verkaufsgespräch (V9); befahrbare Region (V10); kurze Dialoge (V19); Autohaus-Simulator, kein Lebenssimulator (V26). Die vollständige Liste steht in `INHABER-VORGABEN.md`.
- Spielmechaniken anderer Spiele dürfen Vorbild sein, deren Namen, Figuren, Modelle, Texte und Musik nicht.
- Geld ausgeben, Konten anlegen, veröffentlichen: nur nach Freigabe durch den Inhaber.
- Bestätigt, Vorschlag und offen immer unterscheiden. Zahlen brauchen Herkunft.
