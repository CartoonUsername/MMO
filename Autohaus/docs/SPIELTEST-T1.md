# Spieltest T1 – Protokollbogen

**Zweck:** Abnahmekriterium `ak_m1_t1` (daten/meilensteine.json, M1): Mindestens 4 von 5 Testern erklären nach 20 Minuten Textmodus die zwei Ebenen **Rohertrag** und **„Bleibt übrig“** richtig (06 Abschnitt Spieltests: T1, Ende M1, 4–5 Genre-Kenner, Laut-Denken).

**Status:** offen. Der Test braucht fünf Menschen; Claude kann ihn nicht selbst durchführen. Alles andere für M1 ist gemessen (siehe `daten/meilensteine.json`, Feld `ergebnis` je Kriterium).

## Vorbereitung (5 Minuten)

```bash
cd Autohaus
python3 tools/spiele_text.py --aufzeichnung t1-tester-1.jsonl
```

- Jede Person spielt ihren eigenen Stand (`--seed t1-1` bis `--seed t1-5`, damit die Läufe vergleichbar bleiben).
- Die Aufzeichnung (`--aufzeichnung`) sichert die Eingaben; ein Test kann sie später nachspielen.
- Keine Erklärung vorab außer: „Du übernimmst einen Gebrauchtwagenhof. Sag laut, was du denkst. `hilfe` zeigt die Befehle.“

## Während des Spiels (20 Minuten)

Die Testleitung schreibt mit, ohne zu helfen:

| Minute | Was tut die Person? | Was sagt sie (wörtlich)? | Stockt sie? Woran? |
|---|---|---|---|
| 0–5 | | | |
| 5–10 | | | |
| 10–15 | | | |
| 15–20 | | | |

## Danach: drei Fragen (5 Minuten)

1. „Du hast ein Auto verkauft. Was ist der **Rohertrag**?“ – richtig, wenn sinngemäß: Verkaufspreis minus Einkauf minus Reparatur (minus Steuer auf die Marge und Rücklage).
2. „Und was **bleibt übrig**?“ – richtig, wenn sinngemäß: Rohertrag minus Standkosten (und dem, was laufend anfällt) – also das, was der Hof wirklich verdient.
3. „Warum ist das zweite kleiner als das erste?“ – richtig, wenn Standzeit/Standkosten oder laufende Kosten genannt werden.

| Tester | Frage 1 | Frage 2 | Frage 3 | beide Ebenen richtig? | Bemerkung |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |

**Bestanden**, wenn in der Spalte „beide Ebenen richtig“ mindestens vier Mal „ja“ steht. Das Ergebnis trägt man in `daten/meilensteine.json` bei `ak_m1_t1` (`status_messung`, `ergebnis`) ein; dann kann M1 auf `erledigt`.
