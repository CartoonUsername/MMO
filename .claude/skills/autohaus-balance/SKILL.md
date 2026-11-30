---
name: autohaus-balance
description: Wirtschaft und Schwierigkeit des Autohaus-Spiels messen und einstellen - Preise, Handelsspanne, Rendite, Standkosten, Betrug, Tempo. Benutzen bei "zu leicht", "zu schwer", "man verdient zu viel", nach jeder neuen Einnahme oder Ausgabe und vor Spieltests.
---

# Balance

Messlatte V8: Handelsspanne rund 10 % je Auto, Rohertrag 10–18 %, Umsatzrendite 1,0–1,4 % nach allen Kosten. Standzeit ist der wichtigste Hebel. Ehrlich schlägt Betrug um mindestens 5 %. Wer nichts tut, verliert Geld.

## Messen
```bash
cd ~/Autohaus-MMO/Autohaus && python3 tools/bot_haendler.py --seeds 20
```
- 3 Seeds (5 Sekunden) nur zum Ausprobieren, 20 zum Abnehmen, **60 zum Kalibrieren**: der Median über 20 Seeds schwankt um rund 0,6 Punkte.
- Stand 2026-11-30: 60 Seeds 1,3 % Rendite im Median (laut Commit 70ec828).
- Bot spielt 100 Spieltage = 700 Markttage. Weitere Bots (Schnellverkäufer, Lagerhalter, untätig) sind in 06 §5.2 geplant; vor Aussagen prüfen, ob es sie gibt.
- Einzelwirkung: gleicher Seed mit und ohne Änderung, Differenz je Seed, dann Median. Nie zwei Änderungen zugleich messen.

## Einstellen
1. Vorher messen, Zahl aufschreiben. 2. Ursache in der Kostenkette suchen (Einkauf, Reparatur, Steuer, Standkosten, Fixkosten, Verkäufe je Woche), nicht am Endpreis drehen. 3. **Eine** Zahl in `daten/` ändern, mit `_quelle`. 4. Nachher messen. 5. Verändert es bestehende Läufe, gelten die Schalter- und Replay-Regeln aus `autohaus-regelkern`.

## Auf Ausnutzung prüfen
Für jede neue Geldquelle: Kann man sie wiederholen, ohne zu entscheiden? Verkauf und Rückkauf mit Gewinn? Schrott-, Export- oder Kreditschleife? Neuladen für bessere Würfe? Je Frage ein Test in Python.

## Grenzen
Bots finden Rechenfehler, nicht Spaß. Tempo und Gefühl entscheidet `autohaus-spieltest`. Geändertes Ergebnis immer mit Seeds, Tagen und Vorher/Nachher berichten.
