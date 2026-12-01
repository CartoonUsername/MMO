---
name: autohaus-steam
description: Autohaus auf Steam bringen - Name, Steamworks, Store-Seite, Kapselbilder, Trailer, Wunschlisten, GodotSteam-Erfolge, Windows-/Linux-Export, Demo, Next Fest, Altersfreigabe, KI-Angabe, Preis, Release. Benutzen bei allem rund um Veröffentlichung, Vermarktung oder Builds für Spieler.
---

# Steam

Grundlage: `docs/kapitel/06-…md` §6–11, `04-Architektur.md` §15–16, `05-…md` §14–15, Termine in `daten/meilensteine.json` → `steam`.
Die Steam-Angaben dort sind vom 2026-11-28 und teils aus zweiter Hand. **Vor jedem Schritt mit Frist, Geld oder Pflicht auf partner.steamgames.com neu prüfen** und das Datum eintragen.

## Nur der Inhaber
Steamworks-Konto, Identität, Steuer- und Bankdaten, Gebühr (100 USD), Verträge, Name (F14), Preis (F15), Early Access (F16), Telemetrie (F17), jeder Klick auf „Veröffentlichen“. Claude bereitet Texte, Dateien und Checklisten vor.

## Reihenfolge
1. **Name** (F14) vor der Seite: Steam-Suche, DPMA, EUIPO, Domain; „Autohaus“ ist Arbeitstitel.
2. **Zieloptik**: keine Seite mit Platzhalter-Grafik. Nötig: Kapselbilder, fünf echte Screenshots, Trailer 30–60 s.
3. Konto, Gebühr (≥ 30 Tage vor Release), Inhaltsfragebogen.
4. Seite „Coming soon“ (Pflicht ≥ 2 Wochen, Ziel ≥ 26 Wochen vor Release). Tor: 1.500 Wunschlisten in 6 Wochen.
5. Demo, dann Next Fest (Februar 2027: Anmeldeschluss war mit 10.01.2027 notiert). Nur anmelden, wenn die Demo steht.
6. Release erst ab 10.000 Wunschlisten.

## Store-Seite
- Erster Satz trägt das Besondere: jedes Auto hat eine nachprüfbare Geschichte, am Abend zählt, was wirklich übrig bleibt.
- Nur zeigen und versprechen, was im Build ist. Deutsch und Englisch. Keine echten Automarken, keine fremden Spielnamen als Werbung oder Tag.
- Screenshots aus dem Spiel; KI-Bilder gehören nicht in Screenshots.
- **KI-Angabe** ehrlich: Texte und ausgelieferte Inhalte mit KI-Hilfe angeben, Code-Hilfe nicht nötig, nichts wird zur Laufzeit erzeugt. `assets.json` ist die Quelle.
- Altersfragebogen: Betrug als Handlung und Auktionen ehrlich beantworten.

## Technik
- GodotSteam als GDExtension; aktuelle Version prüfen, MIT-Hinweis ins Spiel. Autoload `SteamSpiegel` lauscht nur: fehlt Steam, läuft das Spiel vollständig. Der Kern liest nie von Steam.
- Steam-Namen der Erfolge in `erfolge.json` (`steam`), beim Laden nachtragen, ein `storeStats`.
- Export: `export_presets.cfg` hat heute **nur Web**. Windows x86_64 und Linux fehlen; Export-Vorlagen 4.7.2 nötig (Download vorher ansprechen). macOS offen (Signierung).
- Auf einem echten Windows-Rechner und Steam Deck starten, bevor „läuft“ gesagt wird. Keine Zugangsdaten, keine Partner-Schlüssel ins Repository.
- Steam Cloud nur für `user://spielstaende`.

## Release-Tor
Alle Prüfer mit `--streng`, `pruefe.sh voll` unter Linux ohne Abweichung, alte Spielstände laden, Erfolge mit Testkonto, sauberer Start auf frischem Rechner, Deinstallation lässt Spielstände stehen, Lizenz- und Impressumsseite, 0 offene Abstürze und Spielstandverluste.

## Bericht an den Inhaber
Immer drei Listen: fertig, wartet auf dich (mit Kosten und Frist), nicht geprüft.
