# Dialogregeln im Spiel (AP19, Inhaberwunsch V19)

**Status:** Vorschlag (Claude), umgesetzt am 2026-11-30. Anlass: „Die Dialoge sind außerdem zu lange.“

## Was die Recherche sagt

| Regel | Beleg |
|---|---|
| Nie mehr als zwei Zeilen auf einmal zeigen; längere Texte nacheinander. Textwände werden übersprungen. | [Game Developer: 10 tips for writing better mobile game dialogue](https://www.gamedeveloper.com/game-platforms/10-tips-for-writing-better-mobile-game-dialogue) |
| Text schnell einlaufen lassen (Wort für Wort, aber zügig) erhöht die Lesebereitschaft. | ebenda |
| Kurz, wo der Spieler beschäftigt ist; lange Rede nur, wo er sowieso wartet. | [Kotaku: The Soul of Wit – Brevity in Game Dialogue](https://kotaku.com/the-soul-of-wit-brevity-in-game-dialogue-5065481) |
| Kein Lore-Dump vor dem ersten Spielen; die Welt erzählt mit (Hof, Schild, Tor). | [Tribality: Player Onboarding Starts Long Before Character Creation](https://www.tribality.com/?p=37854), [Game Maker's Toolkit / USC: Environmental Storytelling](https://scalar.usc.edu/works/interactive-storytelling-narrative-techniques-and-methods-in-video-games/environmental-storytelling) |
| Schnell zum Spaß; zu lange Einführungen verlieren genauso Spieler wie fehlende. | [Roblox Creator Docs: Onboarding](https://create.roblox.com/docs/production/game-design/onboarding) |
| Kurze, situationsbezogene Sätze („Barks“) statt langer Gespräche, wo es geht. | [Game Developer: Adding life to worlds with dialogue barks](https://gamedeveloper.com/design/adding-life-to-worlds-with-dialogue-barks) |
| Charaktererstellung mit Spielwirkung, nicht nur Optik. | [PSU: Why character creation still matters](https://www.psu.com/news/why-character-creation-still-matters-more-than-graphics-in-modern-rpgs/) |

## Wie das Spiel es umsetzt

1. **Kurzfassung ist Standard** (`DrehbuchLeser.kurz`, Godot und Python gleich): Regieanweisungen fallen weg, der Ort steht nur als Name in der Kopfzeile, Reden über 130 Zeichen werden an Satzenden in Häppchen geteilt. Ergebnis über das ganze Drehbuch: rund ein Drittel weniger Text (47.152 → 30.932 Zeichen), keine Rede länger als rund zwei Zeilen; Briefe bleiben ganz, die liest man am Stück.
2. **Eine Zeile zur Zeit** im Kasten unten, der Hof bleibt sichtbar; die Zeile läuft mit 90 Zeichen je Sekunde ein, der erste Klick zeigt sie ganz, der zweite geht weiter. **S** spult bis zur nächsten Antwort vor.
3. **Nichts geht verloren:** „Geschichte nachlesen“ zeigt die Langfassung mit Regie und Verlauf; in den Einstellungen lässt sich „Szenen im Spiel: ausführlich“ wählen; im Textmodus `--ausfuehrlich`.
4. **Das Drehbuch selbst bleibt unverändert** (K4a/K4b, keine Inhalte gelöscht). Wo die Umgebung eine Regiezeile zeigen kann (Tor, Schild, Regen), übernimmt das die 3D-Welt.
