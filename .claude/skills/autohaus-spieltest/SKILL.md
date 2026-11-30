---
name: autohaus-spieltest
description: Spieltests mit Menschen für das Autohaus-Spiel vorbereiten und auswerten (T1 bis T5, Demo). Benutzen bei "Tester", "Spieltest", "Feedback", Auswertung von Aufzeichnungen oder Rückmeldungen, und wenn ein Meilenstein nur noch am Spieltest hängt.
---

# Spieltest

Plan in `docs/kapitel/06-…md` §5.3–5.4. Vorlage eines Bogens: `docs/SPIELTEST-T1.md`.

| Runde | Wer | Dauer | Kriterium |
|---|---|---|---|
| T1 | 4–5 Genre-Kenner, Textmodus | 20 min | 4 von 5 erklären Rohertrag und „Bleibt übrig“ |
| T2/T3 | 5, davon 2 genrefremd | 30 min | erste Handlung ≤ 30 s, ≤ 2 „nervt“, 4 von 5 schaffen Tag 1 allein |
| T4 | 8–10 | 2 h | 7 von 10 erreichen die vier Zwei-Stunden-Punkte |
| T5 | 10+ | mehrere Tage | 6 von 10 spielen freiwillig an Tag 2 weiter |

## Vorbereiten
1. Fester Commit, fester Seed je Person, frischer Spielstand. `autohaus-pruefen` vorher.
2. Bogen nach dem Muster T1 anlegen: Zweck mit Kriterium-ID aus `meilensteine.json`, Startbefehl, Minutentabelle, drei offene Fragen, Ergebnistabelle.
3. Ein Satz Einführung, keine Hilfe, laut denken lassen. Aufnahme nur mit Einverständnis; Tester als Nummer, keine Namen im Repository.

## Auswerten
- Beobachtung von Deutung trennen: Minute, was getan, was wörtlich gesagt, dann Vermutung.
- Nach Schwere ordnen: Abbruch, hängt fest, missversteht, nervt, wünscht sich. Häufigkeit dazu (3 von 5).
- RITE: Was zwei Personen gleich trifft, vor der nächsten Person beheben, dann nachmessen. Einzelwünsche sammeln, nicht sofort bauen.
- Ergebnis in den Bogen und bei dem Kriterium in `meilensteine.json` (`status_messung`, `ergebnis`).

Claude ersetzt keine Tester: Bot- oder eigene Durchläufe nie als Spieltest eintragen. Fehlen Menschen, dem Nutzer genau sagen, wie viele, wie lange und was er ihnen schickt.
