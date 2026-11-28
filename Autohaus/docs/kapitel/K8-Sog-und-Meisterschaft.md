# Kapitel K8 – Sog, Meisterschaft und Langzeitmotivation

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Dateien:** `daten/sog.json`, `daten/kanon_vorschlaege/k8_sog.json`, `tools/validate_sog.py`, `tools/test_validate_sog.py`

**Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`).* Bestätigt vom Projektinhaber sind nur V1 bis V9 in `docs/INHABER-VORGABEN.md`. Leitvorgabe dieses Kapitels ist **V6**: ein starker Sog über Erfolge, Fortschritt und Meisterschaft – ausdrücklich **nicht** über Glücksspiel. Wo Geld vorkommt, gilt **V8**: Handelsspanne rund 10 Prozent je Fahrzeug, Gewinn rund 1 Prozent vom Umsatz, Steuern im Modell. **Die Margen aus der bisherigen K1/K2-Simulation (29,5 Prozent Spanne, 3,32 Prozent Rendite) sind keine Zielwerte**; dieses Kapitel rechnet mit V8. Alle Zahlen sind **PLATZHALTER** mit Herkunft oder als SCHÄTZUNG gekennzeichnet.

**Was dieses Kapitel ausdrücklich nicht wiederholt:** den Erfolgskatalog, das Album mit seinen 76 Einlagestellen, die sieben Meisterschaftsbereiche mit 28 Stufen, die 14 Bestleistungen, die 13 Serien, die Tages- und Wochenziele, die Ränge und Zertifikate und die Endgame-Tabellen – das alles steht in **K3** und `daten/erfolge.json`. K8 legt fest, **warum** das zieht, **wie** man es fühlt, **was** daneben noch trägt und **wo** es in Zwang kippt.

---

## 1. Der Auftrag – und die Antwort auf die Frage des Inhabers

Der Inhaber hat das Godot-Grundgerüst als „sehr raw, keine genaue Einleitung“ beschrieben und gefragt, ob das Spiel ein **Charakterspiel** oder ein **Aufbauspiel wie Clash of Clans** wird. Die Antwort, auf die dieses Kapitel baut:

| Frage | Antwort (Vorschlag Claude) | Wo es im Spiel steckt |
|---|---|---|
| Charakter oder Aufbau? | **Beides, aber anders als in beiden Vorbildern.** Der Charakter wächst aus **Taten**, nicht aus Punkten; der Hof wird **ausgebaut**, aber ohne Wartezeit und ohne Angriff. | Abschnitt 4 (Meisterschaft fühlen), K10 §7 (Ausbau), K5 (Spielfigur) |
| Was ist von Clash of Clans übernommen? | Nur das **sichtbare Wachsen** des eigenen Orts. | `mech_hof_sichtbar` |
| Was ist ausdrücklich nicht übernommen? | Bauzeiten in Echtzeit, Beschleunigen gegen Geld, Energie, Truhen, Angriffe, Tagesbelohnungen. | Abschnitt 13 |
| Was zieht dann? | Besser werden (Kompetenz), selbst entscheiden (Autonomie), Menschen und Autos wiedersehen (Verbundenheit und Erinnerung) – und **ein** Haken für morgen. | Abschnitte 2 bis 5 |

**Der Befund, der alles bestimmt**, kommt aus R10 und ist unbequem: *Erfolgsdaten messen den Sog nicht.* Civilization VI, der Urtyp des „nur noch eine Runde“, hat den schlechtesten Erfolgsmedian des ganzen Messfelds (1,6 Prozent); der Sog kommt aus der **Tagesstruktur**, nicht aus der Erfolgsliste (R10 §A Nr. 6, §G). K3 hat deshalb die Anzeige gebaut, und K8 baut die Teile, die zwischen den Erfolgen ziehen.

**Der zweite Befund:** Spieler wiederholen **Entscheidungen** bereitwillig und **Pflichtarbeit** nicht – Verhandeln hält von Stufe 1 auf 10 **94 Prozent**, Autowaschen **26 Prozent**, Tanken **21 Prozent** (R10 §A Nr. 1). Jeder Mechanismus in diesem Kapitel muss deshalb auf eine Entscheidung zeigen, nie auf einen Handgriff.

**Der dritte Befund:** Der Verzicht auf Glücksspiel **kostet nach Datenlage wenig**. Zufallsbelohnungen sind in Spielstudien kaum besser als feste; die Überlegenheit variabler Pläne stammt aus Tierversuchen und Glücksspielkontexten (R8 §A Nr. 12, Q48). Und Sammeln braucht keinen Zufall – es wird vom Kontrollbedürfnis getrieben (R8 Q16).

### 1.1 Was K8 ergänzt und was es nur verlinkt

| Thema | Steht in | K8 ergänzt |
|---|---|---|
| 96 Erfolge, Steam-Sets, Quoten | K3 §4, `erfolge.json` | nichts; K8 prüft nur, dass keine Herausforderung einen Erfolg doppelt |
| Album, Fundliste, Zustandsstufen | K3 §5 | die **Kapitalentscheidung** mit V8-Zahlen (Abschnitt 6) |
| Meisterschaftsstufen, Wirkungsarten | K3 §6 | **wie man sie fühlt**: Damals-und-heute, Fallkarte, Lebenslauf (Abschnitt 4) |
| Bestleistungen und Serien | K3 §7 | Rekordmoment, Vorjahresvergleich (Abschnitt 5.1) |
| Chronik und Lebenshistorie | K3 §10.3 | **30 Eintragstypen** mit Vorlage, Hall of Fame mit Regeln (Abschnitt 5) |
| Tagesziele, Zielstapel | K3 §8, K6 `pacing.json` | den **Abendhaken** als eigenen Katalog (Abschnitt 3) |
| Endgame 30/60/100 h | K3 §11, K10 §13 | die neuen Inhalte je Stufe, als Daten (Abschnitt 9) |
| „Was wir nicht bauen“ | K3 §12, K10 §13, R9 §5.1 | die fünf vom Inhaber genannten Verbote als **Pflicht** mit Prüffrage (Abschnitt 13) |

---

## 2. Die psychologischen Antriebe – je mit unserem Mechanismus und Beleg

Grundlage ist R8. Zwei Vorbemerkungen, damit die Tabelle nicht falsch gelesen wird: **„Achiever“ ist kein Spielertyp**, sondern eine Dimension, die jeder Spieler in anderer Stärke hat – Bartles Typologie ist empirisch nie geprüft worden (R8 §B, Q24, Q25). Und **Bedürfnisbefriedigung erklärt, warum Spiele reizen, aber nicht problematisches Spielen**; dafür braucht es die Unterscheidung harmonische gegen obsessive Leidenschaft (R8 §G.1). Daraus folgt der Grundsatz dieses Kapitels:

> **Starker Sog ist nicht das Problem – harmonische Leidenschaft *ist* starker Sog. Das Problem ist Druck: Verfallsfristen, Strähnen, Verpassensangst, Gängelung. Nicht Tiefe.** (R8 §G.1)

Die vierzehn Motive in `daten/sog.json` (`motive`) mit dem Mechanismus, der sie bedient. Die Spalte „Unser Mechanismus“ wird aus den Daten erzeugt – jedes Motiv muss mindestens einen Mechanismus haben, sonst ist es Theorie. *Hinweis zur Schreibweise:* Die großen Tabellen dieses Kapitels (Motive, Haken, Chronik, Herausforderungen, Szenarien, Ethik, Verbote) sind wörtlich aus `daten/sog.json` erzeugt; Entwurfstexte dort sind wie in `erfolge.json` ohne Umlaute geschrieben, spielersichtbare Texte (`*_de`) mit.

| Motiv | Befund | Beleg (Stufe) | Unser Mechanismus | Grenze |
|---|---|---|---|---|
| **Kompetenz** (`motiv_kompetenz`) | Kompetenz, Autonomie und Verbundenheit sagen Spielfreude und Weiterspielen unabhaengig voneinander vorher. | R8 §C, Q1 (Ryan, Rigby, Przybylski 2006) (A) | Sofortige Abweichung, Damals und heute, Der Fall, an dem du es merkst, Lebenslauf statt Punktestand, Die Kunden reden anders, Optionale Herausforderungen, Szenarien mit festem Startwert, Wochenlage, Härtegrade als Regeln, Der Hof zeigt es | Erklaert, warum Spiele reizen, aber nicht problematisches Spielen (R8 §C). |
| **Autonomie** (`motiv_autonomie`) | Beduerfnisfrustration - das Gefuehl, kontrolliert oder gezwungen zu werden - sagt negative Folgen staerker vorher als Befriedigung die positiven. | R8 §C, Q3 (Ballou und Deterding) (A) | Guter Moment zum Aufhören, Hall of Fame, Optionale Herausforderungen, Härtegrade als Regeln, Zweigbetrieb statt Neustart, Sandkasten nach der Kampagne | Frustration ist ein eigenes Konstrukt; mehr Befriedigung gleicht sie nicht aus. |
| **Verbundenheit** (`motiv_verbundenheit`) | Beziehungen, die etwas bedeuten, tragen auch im Einzelspieler: Stammkunden, Mitarbeiter, Figuren. | R8 §C, Q1 (A) | Lebenslauf statt Punktestand, Die Kunden reden anders, Lage weitergeben, Laufbahn einer Figur | Soziale Zwangsmuster (Fortschritt durch Anwerben) sind ausgeschlossen (R5 §9.4 Nr. 11). |
| **Zielnähe** (`motiv_zielgradient`) | Je naeher das Ziel, desto staerker der Antrieb: Kaufabstaende beschleunigen um etwa 20 Prozent vom ersten zum letzten Stempel. | R8 §D, Q7 (Kaffeekarten-Feldversuch) (A) |  | Wirkt nur fuer Ziele, die der Spieler fuer sich angenommen hat. |
| **Die kleinere Fläche** (`motiv_kleine_flaeche`) | Anfangs 'geschafft', am Ende 'noch uebrig' anzeigen - jeweils die kleinere Flaeche motiviert mehr. | R8 §D.4, Q9 (A) |  | Reine Darstellungsregel, kein eigener Antrieb. |
| **Verdienter Vorsprung** (`motiv_verdienter_vorsprung`) | Ein geschenkter Vorsprung fast verdoppelt die Abschlussquote: 34 gegen 19 Prozent bei gleicher Anforderung. | R8 §D.3, Q8 (A) |  | Wir nutzen nur den verdienten Teil: eingetragen wird, was der Spieler wirklich getan hat (K3 §10.2). |
| **Wiederaufnahme** (`motiv_wiederaufnahme`) | Metaanalyse ueber 59 Arbeiten: kein Erinnerungsvorteil fuer Unfertiges, wohl aber eine Tendenz zur Wiederaufnahme. | R8 §D.5, Q10 (A) | Ein Haken für morgen, Wiedereinstiegskarte | Offene Schleifen muessen beim Zurueckkommen sichtbar sein, nicht beim Aufhoeren draengen. |
| **Ordnung beim Sammeln** (`motiv_kontrolle_sammeln`) | Sammeln wird vom Kontrollbeduerfnis getrieben, verstaerkt durch sichtbare Struktur und Naehe zur Vollstaendigkeit - ohne Zufall. | R8 §E.3, Q16 (Cao et al. 2025, sechs Studien) (A) | Ausstellen oder verkaufen, Fundliste mit Hinweisen | Sammelleitern brechen steil ab (83,9 auf 1,7 Prozent, R9 §1.2); nur kleine Sets. |
| **Vergleich mit sich selbst** (`motiv_selbstvergleich`) | Sozialvergleich wirkt demotivierend, sogar wenn das eigene Ziel erreichbar bleibt; mastery-orientierte Personen reagieren auf die eigene Entwicklung. | R8 §I, Q47, Q12 (Chan und Briers 2019) (B) | Damals und heute, Alter Rekord, neuer Rekord, Vorjahresvergleich, Wochenlage, Lage weitergeben | Keine Studie testet persoenliche Bestleistungen direkt gegen Ranglisten (R8 §I, offen). |
| **Scheitern mit Sinn** (`motiv_sinnvolles_scheitern`) | Rueckschlaege wirken 2- bis 3-mal staerker negativ als Fortschritt positiv; Beharrlichkeit entsteht, wenn Scheitern fair und zweckhaft wirkt. | R8 §D.2 und §H, Q6, Q36 (B) | Lebenshistorie | Faktor 2 bis 3 stammt aus Sekundaerquellen; Volltext Amabile und Kramer pruefen (R8 §N.4). |
| **Vorfreude auf Planbares** (`motiv_vorfreude`) | Ein Tag ist eine abgeschlossene Einheit mit Haltepunkt; die Vorschau auf morgen zieht, ohne dass etwas verloren geht. | R10 §H.1, §I.3 (B) | Ein Haken für morgen, Fundliste mit Hinweisen, Wiedersehen, Kleine Überraschungen | Teilweise ungepruefte Sachkenntnis ueber Vorbilder (R10 §H.3). |
| **Lust am System** (`motiv_mechanik`) | Die Unterkomponente 'Mechanics' (Zahlen optimieren, Systeme analysieren) ist in Haendlersimulationen die Kerngruppe und braucht keine Zufallsmechanik. | R8 §B, Q23 (Yee) (A) | Sofortige Abweichung, Vorjahresvergleich, Ausstellen oder verkaufen, Szenarien mit festem Startwert, Zweigbetrieb statt Neustart, Kleine Überraschungen | Die Faktorzuordnung schwankt je Fassung (R8 Widerspruch W2). |
| **Ausdruck und Identität** (`motiv_ausdruck`) | Harmonische Leidenschaft entsteht aus autonomer Verinnerlichung in die Identitaet - der Hof als eigenes Werk. | R8 §G.1, Q26 (Vallerand et al. 2003) (A) | Chronik des Hofs, Hall of Fame, Der Hof zeigt es, Sandkasten nach der Kampagne | Quellen ueberwiegend aus der Vallerand-Gruppe, nicht voll unabhaengig. |
| **Erinnerung** (`motiv_erinnerung`) | Erinnerung an eigene Geschaefte bindet staerker als Zahlen; Hall of Fame ist auf Basis der Arbeitshistorie sehr billig. | R9 M25 (Rang 18 der Top 25), R10 §M Punkt 4 (C) | Der Fall, an dem du es merkst, Alter Rekord, neuer Rekord, Chronik des Hofs, Lebenshistorie, Hall of Fame, Laufbahn einer Figur, Wiedersehen | Vorschlag ohne Primaerbeleg; im Spieltest pruefen. |

**Drei Zahlen, die man sich merken soll** (aus R8 §N.3, hier angewandt):

1. **Faktor 2 bis 3:** Rückschläge wiegen zwei- bis dreimal so schwer wie Fortschritt. Folge in K8: Nach einem roten Tag ist der Abendhaken bevorzugt ein **nahes Ziel** (Regel `regel_nach_rotem_tag_nahes_ziel`), jeder negative Eintrag der Lebenshistorie bekommt später einen **Gegeneintrag**, und keine Herausforderung bestraft ihren Abbruch.
2. **d = −0,28 bis −0,40:** aufgabenbezogene Belohnungen untergraben innere Motivation (128 Experimente, R8 §F.1). Folge: Alles in K8 ist **Rückmeldung**, nie Bezahlung. Belohnungen sind Titel, Dekoration oder Chronikeintrag – das Prüfskript kennt keine vierte Art.
3. **34 gegen 19 Prozent:** ein geschenkter Vorsprung fast verdoppelt die Abschlussquote (R8 Q8). Wir nutzen nur den **verdienten** Teil: eingetragen wird, was der Spieler wirklich getan hat (K3 §10.2).

---

## 3. „Noch ein Tag“: was am Abend in den nächsten Tag zieht – ohne Zwang

### 3.1 Der Mechanismus in einem Satz

Ein Spieltag ist eine abgeschlossene Einheit mit Anfang und Ende. Wer einen Tag beendet, hat einen Abschluss – und bekommt **eine** Vorschau auf morgen. Der Spieler hört nicht auf, weil er fertig ist, sondern weil er einen guten Moment hätte; genau dort steht die Vorschau (R10 §H.1).

Der wichtigste Befund dazu ist eine Korrektur eines beliebten Mythos: Der **Zeigarnik-Effekt trägt nicht.** Eine Metaanalyse über 59 Arbeiten findet keinen Erinnerungsvorteil für Unfertiges, wohl aber eine Tendenz zur **Wiederaufnahme** (R8 §D.5, Q10). Daraus folgt eine Bauvorschrift, die den Unterschied zwischen Sog und Zwang ausmacht:

> **Die offene Schleife muss beim Zurückkommen sichtbar sein, nicht beim Aufhören drängen.** Der Abend nennt einen Haken und lässt einen gehen; die Wiedereinstiegskarte (03 §5.4) zeigt ihn wieder.

### 3.2 Die sieben Regeln der Abendvorschau

Die Regeln stehen als `abendvorschau.regeln` in `daten/sog.json`, damit Oberfläche (03) und Tagesablauf (K6, `pacing.json`) sie lesen können statt sie abzuschreiben.

| Regel | Inhalt | Quelle |
|---|---|---|
| `regel_genau_ein_haken` | genau ein Haken, nie null, nie zwei | R10 Regel 3 |
| `regel_nur_was_ohnehin_geschieht` | nur, was morgen ohnehin eintritt oder entschieden werden kann | R10 §I.3 |
| `regel_kein_verlust_bei_pause` | wer eine Woche nicht spielt, findet denselben Haken am selben Spieltag wieder | R5 §5.2, R8 §G.6 |
| `regel_aufhoeren_gleichwertig` | „Guter Moment zum Aufhören“ steht gleichwertig daneben; Beenden-Knopf so groß wie Weiter | R10 Regel 27, R5 §9.4 Nr. 9 |
| `regel_nach_rotem_tag_nahes_ziel` | nach einem negativen Tag bevorzugt ein nahes Teilziel | R8 §D.2, §H |
| `regel_erste_stunde_neu` | in der ersten Stunde immer etwas Neues | R10 Regel 4, 03 §5.4 |
| `regel_keine_drohung` | kein „sonst“, „nur noch“, „verfällt“, keine Frist außerhalb der Spielzeit | R10 §I.3 |

**Vorrang**, wenn mehrere Haken möglich sind: Neues in der ersten Stunde → nahes Ziel nach rotem Tag → Person oder Kunde → geplante Fertigstellung → Markt. Begründung: Verbundenheit zieht im Einzelspieler stärker als eine Zahl (R8 §C), und eine Fertigstellung ist sicher, also kein Grund zur Eile.

### 3.3 Der Katalog: elf Haken

Jeder Haken hängt an einem Kanon-Ereignis, das ihn erzeugt. Das Prüfskript verlangt für jeden `verfaellt_bei_pause = false` und `droht = false` und sucht im deutschen Beispiel nach Drohwörtern.

| Haken | Quelle (Ereignis) | Art | Beispiel | Warum er zieht |
|---|---|---|---|---|
| Fertig aus der Werkstatt (`haken_werkstatt_fertig`) | `werkstattauftrag_begonnen` | geplante_fertigstellung | „Der Kombi kommt morgen Mittag von der Hebebühne – dann kann er inseriert werden.“ | Eigene Arbeit wird sichtbar fertig; die Entscheidung danach (Preis, Kanal) liegt beim Spieler. |
| Das Gutachten kommt (`haken_gutachten_kommt`) | `gutachten_beauftragt` | geplante_fertigstellung | „Ilka Maroschs Gutachten zum Coupé liegt morgen früh vor – war die eigene Diagnose richtig?“ | Verbindet Neugier mit der eigenen Diagnosequote (K9): morgen erfaehrt man, ob man richtig lag. |
| Probefahrt verabredet (`haken_probefahrt`) | `anfrage_eingegangen` | person_oder_kunde | „Die Interessentin vom Vormittag kommt morgen um zehn zur Probefahrt mit dem Kleinwagen.“ | Ein Gespraech, auf das man sich vorbereiten kann: Einwaende vorwegnehmen, Belege bereitlegen (K2). |
| Gesucht wird (`haken_suchauftrag`) | `kundenwunsch_aufgenommen` | person_oder_kunde | „Gesucht: Hochdachkombi bis 9.000 € für den Pflegedienst – morgen ist Händlerauktion in Lindhafen.“ | Ein Ziel mit Gesicht und ein Ort, an dem man es erreichen kann. |
| Fast geschafft (`haken_ziel_nah`) | `zielstapel_aktualisiert` | nahes_ziel_nach_rotem_tag | „Noch ein Verkauf ohne Reklamation bis zur Stufe Fachhändler.“ | Zielgradient: das letzte Stueck zieht am staerksten (R8 Q7); nach einem roten Tag das noetige Gegengewicht. |
| Morgen im Markt (`haken_marktnachricht`) | `marktursache_begonnen` | markt | „Ab morgen gilt in Grauthal-Mitte die Umweltzone: alte Diesel werden dort schwerer verkäuflich.“ | Vorbereitung statt Pech: wer es heute liest, kann morgen umplanen (R10 §M Punkt 5). |
| Ein Hinweis (`haken_fundhinweis`) | `fundliste_hinweis_erhalten` | person_oder_kunde | „Norbert Sahm: In Oberdorne steht ein Wagen, der zu Ihrer Liste passen könnte. Er erzählt morgen mehr.“ | Sammeln mit sichtbarer Luecke (R8 Q16) und eine Figur, die sich meldet. |
| Ein alter Bekannter (`haken_wiedersehen`) | `inzahlungnahme_angeboten` | person_oder_kunde | „Der blaue Kombi, den du an Tag 12 verkauft hast, soll morgen in Zahlung gegeben werden.“ | Die eigene Geschichte kommt zurueck - der staerkste unausgenutzte Hebel nach R10 §M. |
| Er kann es jetzt (`haken_mitarbeiter`) | `fertigkeit_gewachsen` | geplante_fertigstellung | „Jonas hat den fünften Bremsensatz ohne Nacharbeit gemacht – morgen könnte er die Bremsen allein übernehmen.“ | Delegation als verdienter Moment (K10 §6 Stufe 4). |
| Jemand hat angerufen (`haken_anruf`) | `person_hat_angerufen` | person_oder_kunde | „Lena fragt, ob du am Samstag Zeit für das Stadtfest hast.“ | Verbundenheit; die Antwort ist eine Abendentscheidung (K5), keine Pflicht. |
| Post für morgen (`haken_post`) | `brief_gelesen` | neu_in_erster_stunde | „Im Briefkasten liegt ein Umschlag aus Walter Dorneggs alten Akten.“ | Die Hauptgeschichte meldet sich morgens in der Post, nicht im Questlog (R10 §N.2). |

**Was ausdrücklich kein Haken ist** (`abendvorschau.kein_haken`): „Dein Auto steht seit 90 Tagen“ ist eine Kosteninformation des Abendberichts (V8, die wichtigste Zahl des Betriebs), aber als Vorschau formuliert wird sie eine Drohung. Die Liquiditätswarnung gehört in die fünf Zahlen des Abends (K3 §10.4), nicht in die Vorfreude-Zeile. Und „der Kunde ist morgen weg“ gibt es nicht: Kunden gehen aus Gründen im Gespräch (K2), nie wegen einer Spielpause.

### 3.4 Woran man merkt, ob es Sog oder Zwang ist

Das lässt sich nicht behaupten, nur messen. Drei Messgrößen für den Spieltest (lokal, Übermittlung nur mit Opt-in nach F17):

| Messgröße | gesund | kippt |
|---|---|---|
| Anteil Sitzungen, die direkt nach der Abendbilanz enden | hoch – der gute Ausstiegspunkt wird genutzt | niedrig, und die Sitzungen enden mitten im Tag (Spieler kommen nicht vom Spiel los, finden aber keinen Abschluss) |
| Zeit zwischen „Guter Moment“ und Beenden | kurz | lange Unentschlossenheit, viele Abbrüche des Beenden-Dialogs |
| Anteil abgeschalteter Haken | unter 10 Prozent (SCHÄTZUNG) | hoch – der Haken nervt statt zu ziehen |

Dazu kommt aus R5 §6.3 der dezente Pausehinweis nach 90 Minuten (nicht blockierend, abschaltbar, ohne Belohnungsbezug) und die rein informative Sitzungsübersicht (Standard aus). Beides gehört in die Einstellungen (03), nicht in diese Datei.

---

## 4. Meisterschaft sichtbar machen – ohne Erfahrungspunkte

### 4.1 Der Grundsatz und die Lücke

Es gibt **keine Erfahrungspunkte, keine freien Punkte und keine Fertigkeitsbäume** (K3 §6.1, K10 §5.3). Können wächst aus Ereignissen, die ohnehin anfallen. Die Lücke ist belegt: Keines der 53 gemessenen Spiele bewirbt eine Meisterschaftsleiste für Preiseinschätzung (R9 §3.2); in keinem der 19 erfolgsgemessenen Spiele gibt es einen Erfolg für Verhandlungsqualität (R12 §2.6, zitiert in K2 §10).

K3 hat festgelegt, **was** eine Stufe bewirken darf (Anzeige, Zugang, Abkürzung, Wortwahl). Offen war, **wie der Spieler den Fortschritt fühlt**, ohne auf eine Zahl zu starren. Die Antwort sind sechs Anzeigeformen, alle in `fortschritt_fuehlbar`:

| Form | Was sie tut | Warum sie wirkt |
|---|---|---|
| **Kurve** | die letzten 20 Vorgänge als Linie, die ersten 20 blass dahinter | bewusstes Üben braucht detaillierte Rückmeldung (R8 §E.1); die Kurve darf fallen, ohne Strafe |
| **Fallkarte** | der konkrete Fall, der eine Stufe ausgelöst hat | Kompetenz an einer eigenen Tat festmachen statt an einer Zahl |
| **Vergleich** | damals gegen heute, Vorjahr gegen jetzt | Selbstvergleich statt Sozialvergleich (R8 §I) |
| **Lebenslauf** | Mitarbeiter zeigen Fälle, nicht Punkte | Verbundenheit und Nachvollziehbarkeit (R9 M08) |
| **Wortwahl** | Kunden reden anders, Zahlen bleiben gleich | Ruf, nicht Rabatt (K3 §6.2) |
| **Sichtbar am Hof** | Karteikasten wird dicker, Hof wächst | Wachstum, das man sieht (R10 §J.2) |

| Anzeige | Form | Mechanismus | Baut auf | Zeigt | Ausgelöst durch |
|---|---|---|---|---|---|
| Schätzkurve | kurve | `mech_damals_heute` | K3 §6.4, K9 §11 | Die letzten zwanzig Schaetzungen als Linie, daneben die ersten zwanzig als blasse Linie. | `wertschaetzung_aufgeloest` ×20 |
| Gesagt – bestätigt | fallkarte | `mech_fallkarte` | K9 §5.2 und §11 | Werkstattbefund neben der eigenen Vorhersage: 'Du: Getriebe. Bruno: Getriebe.' Eine Zeile, im Abendbericht. | `diagnose_bestaetigt` |
| Weniger Überraschungen | vergleich | `mech_damals_heute` | K2 §10 Punkt 2 | Die Begruendungsliste nach dem Gespraech: Anzahl Posten, die der Spieler vorher nicht kannte - damals sieben, heute einer. | `begruendungsliste_angezeigt` ×20 |
| Was er schon gemacht hat | lebenslauf | `mech_mitarbeiter_lebenslauf` | K10 §5.3 | Personalkarte als Lebenslauf: Faelle, Fehler, Baugruppen; die Stufe klein daneben. | `fertigkeit_gewachsen` |
| Dreimal vorgemacht | fallkarte | `mech_mitarbeiter_lebenslauf` | K10 §6 Stufe 4 | Beim dauerhaften Abgeben einer Aufgabe die drei eigenen Vorgaenge, von denen der Mitarbeiter gelernt hat. | `aufgabe_delegiert` (dauerhaft=True) |
| Wie letztes Jahr – nur besser | vergleich | `mech_vorjahr` | K3 §11.2 | Monatsabschluss mit Spalte 'Vorjahresmonat'. | `monat_abgeschlossen` ×13 |
| Vorher – nachher | sichtbar_am_hof | `mech_hof_sichtbar` | K10 §7.2, R10 Regel 17 | Zwei Sekunden alte Ansicht, dann die neue; abschaltbar. | `ausbau_abgeschlossen` |
| Der Karteikasten wird voller | sichtbar_am_hof | `mech_kundenwortwahl` | K2 §10 Punkt 3 | Der Karteikasten im Buero wird sichtbar dicker; keine Prozentzahl. | `kundenkartei_ergaenzt` ×10 |

### 4.2 Die eigene Diagnosequote (K9)

K9 §11 legt fünf Stufen vom „Anfänger“ zum „Einkäufer“ fest, jede an einer Quote oder Serie, nie an einer Menge. K8 ergänzt **den Moment**, in dem der Spieler es merkt:

1. **Gesagt – bestätigt** (`fb_diagnose_bestaetigt`): Wenn die Werkstatt eine Vorhersage bestätigt, steht im Abendbericht eine einzige Zeile: „Du: Getriebe. Bruno: Getriebe.“ Das ist die kleinste mögliche Kompetenzrückmeldung, und sie kostet nichts, weil `diagnose_bestaetigt` ohnehin fällt.
2. **Der Fall, an dem du es merkst** (`mech_fallkarte`): Beim Stufenwechsel nennt das Spiel nicht „Diagnose Stufe 3“, sondern den Kombi von Tag 41 mit dem Riss am Längsträger, den der Spieler vor dem Kauf benannt hat.
3. **Gutachten als Probe** (`haken_gutachten_kommt`): Das Gutachten, das morgen kommt, ist zugleich der Test der eigenen Diagnose – Neugier und Kompetenz in einem Haken.

**Kippgrenze:** Höchstens eine Fallkarte je Spieltag, immer im Abendbericht statt im Gespräch, abschaltbar wie die Erfolgsmeldungen (K3 §10.2). Sonst entsteht die Pop-up-Flut, die der Inhaber an den Vorbildern markiert hat.

### 4.3 Die Verhandlungsgüte (K2)

K2 §10 misst vier Teilfertigkeiten – Lesen, Vorwegnehmen, Halten, Wählen – und zeigt keine davon als Balken. Die Simulation dort hat einen wichtigen und kontraintuitiven Befund: **Der Meister schließt seltener ab und verdient trotzdem mehr** (Abschlussquote 90,9 → 74,5 Prozent bei steigendem Deckungsbeitrag je Gespräch). Genau das darf die Anzeige **nicht** verdecken. Deshalb:

- Die Vergleichskarte `fb_verhandlungsliste` zeigt nicht die Abschlussquote, sondern **die Zahl der Posten in der Begründungsliste, die der Spieler vorher nicht kannte** – damals sieben, heute einer. Das ist der Fortschritt, den man fühlt: weniger Überraschungen.
- Die **Wortwahl** der Kunden (`mech_kundenwortwahl`) ist der Ruf: „Bei Ihnen weiß man, woran man ist.“ Ein Replay-Test mit und ohne Wortwahlstufe muss **dieselben Preise** liefern – sonst wäre es Spielstärke durch die Hintertür.
- Die **Zahlen aus K1/K2 sind dabei kein Maßstab**: Die bisherige Simulation ergibt 29,5 Prozent Handelsspanne gegen V8s 10 bis 18 Prozent. Die Anzeigen in K8 zeigen **Abweichungen und Verläufe**, keine absoluten Spannen, und bleiben deshalb richtig, wenn K1 neu kalibriert wird.

### 4.4 Mitarbeiterfertigkeiten aus der Arbeitshistorie (K10)

K10 §5.3 legt fünf Stufen bei 0 / 25 / 80 / 200 / 450 anrechenbaren Vorgängen fest, mit Gütetor (Nacharbeitsquote, verschiedene Baugruppen), Tagesdeckel (sechs Vorgänge je Mitarbeiter und Markttag) und dem Deckel **90 Prozent des Spielerbestwerts**. K8 legt fest, wie das aussieht:

- **Lebenslauf statt Punktestand** (`fb_lebenslauf`): „142 Transporter bewertet, davon 11 Fehlkäufe.“ Die Stufe steht klein daneben.
- **Dreimal vorgemacht** (`fb_vorgemacht`): Wenn eine Aufgabe dauerhaft übergeht (K10 §6 Stufe 4), zeigt das Spiel die drei eigenen Vorgänge, von denen der Mitarbeiter gelernt hat. Das macht Delegation zu einem verdienten Moment und ist der Grund, warum der Abendhaken `haken_mitarbeiter` existiert.
- **Die Laufbahn einer Figur** (`mech_mitarbeiterbogen`): Jonas Wiegand vom Auszubildenden zum Werkstattmeister, jede Stufe eine kurze Szene (K10 §13 Nr. 3).

**Kippgrenze:** Ein Mitarbeiter, der besser arbeitet als der Spieler, nimmt das Spiel weg (R9 M42). Ein Mitarbeiter, der durch Laufenlassen besser wird, ist Nutzungs-Grind. Beides verhindert K10; K8 misst zusätzlich die **Zahl zurückgenommener Delegationen** – ist sie hoch, fühlt sich Delegation falsch an.

### 4.5 Damals und heute – der eine neue Mechanismus, der alle drei verbindet

`mech_damals_heute` stellt beim Stufenwechsel und im Jahresrückblick die ersten zwanzig Vorgänge eines Bereichs neben die letzten zwanzig: „Tag 3: 22 Prozent daneben. Heute: 4 Prozent.“ Dafür ergänzt K8 das Ereignis `damals_heute_gezeigt` im Kanon. Er erscheint **nur an diesen zwei Stellen** und sonst auf Abruf im Werdegang (K3 §10.1) – eine Vergleichskarte, die jeden Abend kommt, wäre eine Pflichtanzeige. Ein schlechterer Zeitraum steht als Verlauf, nie als „Du bist schlechter geworden“.

---

## 5. Persönliche Rekorde, Chronik und Hall of Fame

### 5.1 Rekordmoment und Vorjahresvergleich

K3 §7 führt die Bestleistungen und verlangt, dass alte Rekorde als Verlauf stehen bleiben. K8 ergänzt zwei Momente:

- **Alter Rekord, neuer Rekord** (`mech_rekordmoment`): Fällt eine Bestmarke, zeigt die Rekordtafel den alten Eintrag mit Datum und Fahrzeug neben dem neuen. Bei Umsatz- und Preisrekorden steht immer der **Deckungsbeitrag** desselben Geschäfts daneben – V8 verlangt, dass beide Ebenen getrennt sichtbar sind, und ohne die zweite Zahl wäre ein Umsatzrekord ein Anreiz, unter Wert zu verkaufen. Messgröße: Anteil Rekordverkäufe mit negativem Deckungsbeitrag, Ziel unter 5 Prozent.
- **Vorjahresvergleich** (`mech_vorjahr`): Ab dem zweiten Geschäftsjahr vergleicht der Monatsabschluss jede Zahl mit demselben Monat des Vorjahres. Das ist der Beweis, dass man die Saison gelernt hat (im Oktober billig kaufen, im Frühjahr verkaufen, K3 §11.2) – und er macht aus dem zweiten Jahr keine Wiederholung, sondern eine Prüfung. **Abhängigkeit:** Der Winterlager-Konflikt in K1 (Saison im Kalender, Standkosten in Marktzeit) ist offen. Der Vergleich läuft über **Spielmonate**; wird die Saison in K1 auf Marktzeit umgestellt, muss die Vergleichsbasis mitgehen.

### 5.2 Die Chronik: dreißig Eintragstypen

K3 §10.3 trennt zwei Bücher: die **Chronik des Hofs** (Geschäftliches) und die **Lebenshistorie** (Erzähltes, auch Negatives). K8 legt fest, **welche** Ereignisse zu einem Satz werden und wie dieser Satz lautet. Jede Vorlage nutzt nur Parameter des auslösenden Ereignisses – das prüft das Skript, damit kein Platzhalter ins Leere zeigt.

| Typ | Buch | Ausgelöst durch | Vorlage (de) | HoF | negativ |
|---|---|---|---|---|---|
| `chr_erster_kauf` | Hof | `fahrzeug_gekauft` ×1 | Tag {tag}: das erste eigene Fahrzeug gekauft, {abschlag_prozent} Prozent unter Marktwert. | – | – |
| `chr_erster_verkauf` | Hof | `fahrzeug_verkauft` ×1 | Tag {tag}: der erste Verkauf – nach {markttage} Markttagen, {rohertrag_eur} € Rohertrag. | ja | – |
| `chr_bestleistung` | Hof | `bestleistung_aufgestellt` | Tag {tag}: neue Bestmarke {kennzahl}: {wert} (vorher {vorheriger_wert}). | – | – |
| `chr_rang` | Hof | `haendlerrang_erreicht` | Tag {tag}: Aufstieg zum Rang {rang}. Neu offen: {oeffnet}. | – | – |
| `chr_zertifikat` | Hof | `zertifikat_erworben` | Zertifikat {zertifikat} erworben, nachgewiesen durch {nachweise}. | – | – |
| `chr_albumset` | Hof | `albumset_abgeschlossen` | Albumachse {achse} vollständig: {felder} Felder. | – | – |
| `chr_fundstueck` | Hof | `fundstueck_gefunden` | Gefunden: {eintrag} in {ort}, nach {hinweise_genutzt} Hinweisen. | ja | – |
| `chr_meisterschaft` | Hof | `fertigkeit_spieler_gewachsen` | Im Bereich {bereich} von Stufe {stufe_alt} auf {stufe_neu} – sichtbar an: {grundlage}. | – | – |
| `chr_mitarbeiter` | Hof | `fertigkeit_gewachsen` | {mitarbeiter} ist im Bereich {bereich} gewachsen: {grundlage}. | – | – |
| `chr_delegation` | Hof | `aufgabe_delegiert` (dauerhaft=True) | {aufgabe} macht jetzt {mitarbeiter} – {vorgemacht_mal} Mal vorgemacht. | – | – |
| `chr_betrug_vorher` | Hof | `tachomanipulation_nachgewiesen` (vor_kauf=True) | Vor dem Kauf entdeckt: {abweichung_km} km zurückgedreht, belegt durch {beweis}. | ja | – |
| `chr_historienfall` | Hof | `historienfall_geloest` | Akte geschlossen: {aufklaerung}. | ja | – |
| `chr_gerettet` | Hof | `fahrzeug_vor_verwertung_bewahrt` | Vor der Verwertung bewahrt, in {ort}. | ja | – |
| `chr_stammkunde` | Hof | `stammkunde_gewonnen` | Neuer Stammkunde nach {verkaeufe} Käufen. | – | – |
| `chr_wiedersehen` | Hof | `kunde_wiedergekommen` | {kunde} ist wiedergekommen, nach {tage_seit_letztem} Tagen. | ja | – |
| `chr_ausbau` | Hof | `ausbau_abgeschlossen` | Ausbaustufe {stufe} fertig: {sichtbare_veraenderung}. | – | – |
| `chr_quartal` | Hof | `quartal_abgeschlossen` | Quartal {quartal}/{jahr} abgeschlossen: {umsatzrendite_prozent} Prozent Umsatzrendite. | – | – |
| `chr_kapitel` | Hof | `kapitel_abgeschlossen` | Kapitel {kapitel} abgeschlossen, nach {dauer_tage} Tagen. | – | – |
| `chr_szenario` | Hof | `szenario_beendet` | Szenario {szenario} beendet: {bewertung}. | – | – |
| `chr_herausforderung` | Hof | `herausforderung_bestanden` | Probe bestanden: {herausforderung}, in {dauer_tage} Spieltagen. | – | – |
| `chr_jahresrueckblick` | Hof | `jahresrueckblick_erstellt` | Rückblick auf das Jahr {jahr}: {bestleistungen} Bestmarken, {chronikeintraege} Einträge. | – | – |
| `chr_erster_kredit` | Leben | `kredit_gewaehrt` ×1 | Der erste Kredit: {betrag_eur} € zu {zinssatz_prozent} Prozent. | – | – |
| `chr_erste_reklamation` | Leben | `reklamation_eingegangen` ×1 | Die erste Reklamation, {tage_nach_verkauf} Tage nach dem Verkauf. Grund: {grund}. | – | ja → chr_reklamation_geloest |
| `chr_reklamation_geloest` | Leben | `reklamation_zufrieden_geloest` | Reklamation gelöst: {loesung}. | – | – |
| `chr_beinahe_insolvenz` | Leben | `liquiditaetswarnung` ×1 | Zum ersten Mal knapp: noch {tage_bis_zahlungsunfaehigkeit} Tage Geld. | – | ja → chr_krise_ueberwunden |
| `chr_krise_ueberwunden` | Leben | `liquiditaetskrise_ueberwunden` | Die Krise überstanden, nach {dauer_tage} Tagen. Geholfen hat: {massnahmen}. | – | – |
| `chr_kuendigung` | Leben | `mitarbeiter_gekuendigt` ×1 | {mitarbeiter} geht. Grund: {grund}. | – | ja →  |
| `chr_beziehung` | Leben | `beziehungsstufe_erreicht` | Mit {person} näher gekommen: {nachweis}. | – | – |
| `chr_umzug` | Leben | `wohnung_gewechselt` | Umgezogen nach {nach_ort}. | – | – |
| `chr_projektwagen` | Leben | `projektwagen_fertiggestellt` | Der Projektwagen läuft – nach {abende} Abenden. | – | – |

**Drei Regeln, die das Prüfskript durchsetzt:**

1. **Kein Chronikeintrag ist ein Steam-Erfolg.** Erfolge gibt es nur, wo eine Leistung dahintersteht, und die stehen in K3.
2. **Negative Einträge stehen nur in der Lebenshistorie** und sind nie Hall-of-Fame-Kandidaten. Negative Erfolge führen dazu, dass Spieler das Spiel beschuldigen statt sich selbst (R8 §K.3).
3. **Jeder harte negative Eintrag hat einen Gegeneintrag**: Auf die erste Reklamation folgt „Reklamation gelöst“, auf die erste Liquiditätswarnung „Krise überstanden“. Das ist die Datenform der R8-Regel „Rückschläge dürfen Fortschritt verlangsamen, nie löschen“ – und sie macht aus dem Fehler eine Geschichte mit Ausgang. Die Kündigung hat bewusst keinen Gegeneintrag: Nicht jeder Verlust lässt sich wiedergutmachen, und das Spiel tut nicht so.

### 5.3 Die Hall of Fame der verkauften Fahrzeuge

Erinnerung bindet stärker als Zahlen, und auf Basis der Arbeitshistorie ist sie sehr billig (R9 M25, Rang 18 der Top 25). Die Gestaltung in `hall_of_fame`:

| Regel | Festlegung | Begründung |
|---|---|---|
| Aufnahme | **vorgeschlagen, nie automatisch** | Autonomie: der Spieler kuratiert sein eigenes Werk (R8 §C) |
| Vorschläge | höchstens **einer je Spieltag** | sonst Unterbrechungsflut |
| Ablehnen | folgenlos | ein Vorschlag ist keine Pflicht |
| Plätze | **30** (SCHÄTZUNG) | genug für eine Wand im Büro (R9 M51), wenig genug, dass Auswahl nötig ist; ein voller Saal heißt ersetzen, und Ersetzen ist eine kleine Entscheidung |
| Verfall | nie | ein Eintrag bleibt, bis der Spieler ihn selbst ersetzt |
| Eintrag zeigt | Fahrzeug, Kunde, Tag, warum, **Rohertrag und Deckungsbeitrag**, Foto | V8: beide Ebenen getrennt |

Wann das Spiel vorschlägt (Kriterien, jedes ein Kanon-Ereignis):

| Kriterium | Bedingung |
|---|---|
| Ein Fundstück (`hof_kriterium_fundstueck`) | `fundstueck_gefunden` |
| Er kam zurück (`hof_kriterium_wiedersehen`) | `kunde_wiedergekommen` (mit_termin=True) |
| Vor dem Kauf durchschaut (`hof_kriterium_betrug_vorher`) | `tachomanipulation_nachgewiesen` (vor_kauf=True) |
| Vor der Presse bewahrt (`hof_kriterium_gerettet`) | `fahrzeug_vor_verwertung_bewahrt` |
| Die Akte geschlossen (`hof_kriterium_historienfall`) | `historienfall_geloest` |
| Ein Rekordgeschäft (`hof_kriterium_rekord`) | `bestleistung_aufgestellt` (kennzahl=hoechster_einzelrohertrag) |
| Mit offenen Karten (`hof_kriterium_offen`) | `offenlegung_vollstaendig` UND `kunde_empfohlen` |

**Was bewusst fehlt:** ein Kriterium „höchster Verkaufspreis“. Teuer ist keine Geschichte; der Rekordverkauf ist über den **Rohertrag** aufgenommen und steht mit dem Deckungsbeitrag daneben.

---

## 6. Sammlung als Kapitalentscheidung

### 6.1 Die Rechnung mit V8-Zahlen

K3 §5.4 hat die Rechnung aufgemacht: Ein Schaustück auf einem eigenen Sockel kostet einen reduzierten Satz von 9 Euro je Markttag statt 25 Euro (der Wertverlust fällt weg, Zinsen, Fläche und Pflege bleiben). Das Prüfskript rechnet nach (`sammlung_kapital.rechnung`):

| Größe | Wert | Herkunft |
|---|---|---|
| Schaustück je Spielmonat | 9 € × 196 Markttage = **1.764 €** | K3 §5.4, Kanon (28 Spieltage × Faktor 7) |
| zum Vergleich: auf einem Verkaufsstellplatz | 25 € × 196 = **4.900 €** | V8, R1 §3.3 |
| in Verkäufen Deckungsbeitrag **nach V8** (320 € je Fahrzeug) | **5,5 Verkäufe** je Spielmonat | V8-Musterrechnung |
| in Verkäufen Deckungsbeitrag nach Grundgerüst (671 €) | 2,6 Verkäufe | K3 §5.4, `kalkulation.gd` |
| in Verkäufen **Gewinn nach V8** (180 € je Fahrzeug) | **9,8 Verkäufe** | V8 (1,0 Prozent vom Umsatz) |

**Der Befund, ehrlich benannt:** K3 hat mit dem Deckungsbeitrag des Grundgerüsts gerechnet (671 Euro) und kam auf „zweieinhalb Verkäufe“. Mit den verbindlichen V8-Zahlen sind es **fünfeinhalb Verkäufe Deckungsbeitrag** oder fast **zehn Verkäufe Gewinn** je Spielmonat. Ein Schaustück ist damit spürbar teurer, als K3 angenommen hat – für einen Hof mit 20 Verkäufen im Monat ein Viertel des Deckungsbeitrags. Das ist **kein Fehler von K3**, sondern die Folge der Entscheidung V8, und es ist genau die Art Rechnung, die das Spiel lehren will. **Offen** (Abschnitt 17): ob der Sockelsatz von 9 Euro bleibt oder K10 ihn senkt, damit Sammeln ab Rang 4 tragbar ist. K8 entscheidet das nicht.

### 6.2 Die Regeln, die daraus eine Entscheidung machen statt einer Falle

1. **Vor dem Ausstellen zeigt das Spiel die Kosten** in Euro je Spielmonat **und** in Verkäufen Deckungsbeitrag. Die Entscheidung ist erst dann eine, wenn ihr Preis sichtbar ist (R8 §G.6 Nr. 8: Erwartungen ehrlich setzen).
2. **Ausstellen bringt keinen Ertrag** – keine Eintrittsgelder, keine Zinsen, keine Miete. Das Prüfskript verlangt `ertrag_eur_markttag = 0`; alles andere wäre eine passive Geldquelle.
3. **Kein Fahrzeug gewinnt garantiert an Wert.** Klassiker und Youngtimer können fallen: ein Suzuki Vitara in Zustand 2 von 7.500 auf 5.900 Euro in einem Jahr (−21,3 Prozent), einzelne Youngtimer bis −52 Prozent in fünf Jahren (R1 §1.4, F9). Sonst würde Sammeln zur Geldanlage, und die Kippgrenze läge auf der anderen Seite.
4. **Freigeben ist jederzeit möglich**, das Albumfeld behält seine Stufe (K3 §5.3, Ereignis `sammlerfahrzeug_freigegeben`). Der K3-Erfolg `kapital_schlaegt_sammlung` belohnt diese Umkehr ausdrücklich.
5. **Das Album zählt Handeln, nicht Besitzen.** Stufe 2 „gehandelt“ ist der Normalfall; nur Stufe 4 „ausgestellt“ bindet Kapital. Wer nie ausstellt, kann das Album trotzdem bis Stufe 3 füllen.
6. **Die Zahl der Sockel ist die harte Grenze**; mehr Sockel kosten Ausbau (K10).

**Messgröße für den Spieltest:** `museumsstuecke`, `museum_verzicht` und `sammlerfahrzeuge_freigegeben` zusammen gelesen (K3 §5.4). Viele Stücke ohne Freigaben bei sinkender Liquidität heißt: Falle. Keine Stücke heißt: zu teuer oder zu unsichtbar.

---

## 7. Optionale Herausforderungen

Herausforderungen sind die kuratierte Form der „eigenen Regeln“ aus R9 M58 und K3 (`eigene_regel`): ein **endlicher, handgeschriebener Katalog** von Proben mit einer Regel und einem Ziel. Konkrete, herausfordernde Ziele mit Rückmeldung schlagen vage Ziele deutlich (Effektstärken 0,42 bis 0,80, R8 Q5). Sie sind:

- **freiwillig** – angenommen wird über das Ereignis `herausforderung_angenommen` (neu im Kanon);
- **folgenlos abbrechbar** – ein Regelbruch beendet nur den Versuch (`herausforderung_zurueckgelegt`), die Probe ist sofort wieder annehmbar;
- **ohne Echtzeit** – Zeitfenster nur in Spieltagen;
- **ohne Spielstärke** – Belohnung Titel, Dekoration oder Chronikeintrag;
- **nicht doppelt** – keine Bedingung ist wortgleich mit einem K3-Erfolg (das Skript prüft es).

| Herausforderung | Art | Ziel | Regel (Bruch beendet nur den Versuch) | Belohnung | Erreichbar, weil |
|---|---|---|---|---|---|
| **Ein Quartal mit offenen Karten** (`hf_offene_karten`) | eigene_regel | (`fahrzeug_verkauft` ×12 in 84 Spieltagen) | `mangel_verschwiegen` ODER `eigene_taeuschung_begangen` | titel „Händler mit offenen Karten“ | Normaler Handel mit Offenlegung; 12 Verkaeufe in 84 Tagen sind 0,14 je Tag, typisch ist 1. |
| **Ohne Spickzettel** (`hf_ohne_spickzettel`) | meisterpruefung | `wertschaetzung_aufgeloest` ×10 UND `mittlere_schaetzabweichung` ≤ 8 | Hilfen aus: marktwertanzeige, preisvorschlag | chronikeintrag | Entspricht Meisterschaftsstufe 3 im Einkauf (K3 §6.3), aber ohne Hilfen. |
| **Ein Jahr aus eigener Kraft** (`hf_eigene_kraft`) | eigene_regel | (`monat_abgeschlossen` ×12 in 336 Spieltagen) UND `serie_monate_mit_gewinn` ≥ 6 | `kredit_gewaehrt` ODER `kreditlinie_bewegt` | titel „Schuldenfrei“ | Ab Rang kleinhaendler mit kleinem Bestand moeglich; V8-Rendite von rund 1 Prozent reicht fuer Gewinn. |
| **Kein Auto wird alt** (`hf_kein_auto_wird_alt`) | eigene_regel | (`fahrzeug_verkauft` ×8 in 56 Spieltagen) UND `mittlere_standtage` ≤ 35 | `grosshandel_abgegeben` | chronikeintrag | V8 Regel 1: Standzeit ist der wichtigste Hebel. Ehrlich auszeichnen, schnell aufbereiten. |
| **Fünfzehn ohne Nacharbeit** (`hf_fuenfzehn_sauber`) | eigene_regel | `serie_auftraege_ohne_nacharbeit` ≥ 15 | `notloesung_eingebaut` | chronikeintrag | Neuteil oder Nachbauteil statt Notloesung (K10 §3.3). |
| **Drei Akten in vier Monaten** (`hf_spurenleser`) | meisterpruefung | (`historienfall_geloest` ×3 in 112 Spieltagen) | – | chronikeintrag | Historienfaelle kommen aus Auftraegen (K4) und Einkaeufen mit Luecken (K9 §8). |
| **Die kommen wieder** (`hf_die_kommen_wieder`) | eigene_regel | (`kunde_wiedergekommen` ×6 in 84 Spieltagen) | `zusage_nicht_eingehalten` | chronikeintrag | Kundenkartei pflegen, Zusagen nur geben, wenn sie haltbar sind (K2 §9). |
| **Gedanken lesen** (`hf_gedanken_lesen`) | meisterpruefung | `serie_zb_schaetzungen_unter_fuenf_prozent` ≥ 6 | – | chronikeintrag | Bedarf vor dem Preis ermitteln (K2 §3.1). |
| **Limit ist Limit** (`hf_limit_ist_limit`) | eigene_regel | `serie_auktionen_im_limit` ≥ 8 | – | chronikeintrag | Limit aus der Einkaufsgrenze ableiten (K9 §10.3). |
| **Mit Belegen statt mit Geld** (`hf_mit_belegen`) | meisterpruefung | (`einwand_behandelt` ×10 (beleg_vorhanden=True) in 28 Spieltagen) | – | chronikeintrag | Gutachten, Historie und Vergleichspreise bereitlegen (V9, K2 §3.4). |
| **Gesagt – bestätigt** (`hf_gesagt_bestaetigt`) | meisterpruefung | (`diagnose_bestaetigt` ×8 in 56 Spieltagen) | – | chronikeintrag | Sichtpruefung genau lesen, Vorhersage vor dem Werkstattauftrag abgeben (K9 §5). |
| **Erst zeigen, dann abgeben** (`hf_zeigen_dann_abgeben`) | eigene_regel | `aufgabe_delegiert` ×3 (dauerhaft=True) UND `fertigkeit_gewachsen` ×2 | – | dekoration (Dienstplan mit drei Namen an der Werkstattwand) | K10 §6: jede Aufgabe dreimal selbst vormachen. |

**Wie „erreichbar“ geprüft wird** (`validate_sog.py`, Abschnitt 5 des Skripts): (1) Kein Ziel verlangt ein Ereignis, das die Regel verbietet oder das Szenario sperrt. (2) Jede Mengenforderung liegt unter **Obergrenze je Spieltag × verfügbare Spieltage**; die Obergrenzen stehen als PLATZHALTER in `erreichbarkeit.raten_je_spieltag` (SCHÄTZUNG aus K10-Kapazität, K2-Gesprächsdauer und K9-Besichtigungsdauer). Serien und Zähler werden über die Ereignisse berechnet, aus denen der Kanon sie bildet. (3) Kein Anteil über 100 Prozent, kein Zähler unter null. (4) Jedes Ziel braucht ein positives Blatt, das eine **Leistung** ist: ein Ziel, das nur aus Zeitvergehen (`monat_abgeschlossen`) oder Unterlassen (`nicht …`) besteht, ist kein Ziel. Liegt eine Forderung über dem **typischen** Tempo, meldet das Skript einen Hinweis – „anspruchsvoll“ ist erlaubt, „unmöglich“ nicht.

**Statistiken ab Annahme:** Wo ein Ziel eine Statistik nennt (`hf_ohne_spickzettel`: mittlere Schätzabweichung höchstens 8 Prozent), zählt sie ab der Annahme (`statistik_ab_annahme`). Sonst wäre eine Herausforderung mit altem Können schon erfüllt, bevor sie begonnen hat.

**Hilfen aus:** `hf_ohne_spickzettel` schaltet Marktwertanzeige und Preisvorschlag ab – die einzige Probe, die eine Hilfe nimmt, und sie tut es nur während des Versuchs. Das ist die Antwort auf F10 („ein Inhalt, mehrere Tiefen“) als Probe statt als Schwierigkeitsgrad.

---

## 8. Szenarien mit festem Startwert

### 8.1 Die Regel, ohne die Szenarien nicht tragen

R4 und R9 M43 sagen dasselbe: Szenarien tragen nur, wenn **jedes eine neue Regel** mitbringt – sonst ist es dasselbe Spiel mit anderem Startgeld. Das Prüfskript verlangt `neue_regel_de` und `neue_regel_en` und warnt, wenn ein Text nach mehr als einer Regel aussieht.

Weitere Festlegungen für alle Szenarien: **sofort spielbar**, ohne Freischaltung (die Spalte „empfohlen“ ist ein Rat, keine Sperre); **eigener Spielstand**, nichts geht in den Hauptspielstand über; **Replay-prüfbar** dank deterministischem Regelkern (04); Bewertung über drei Kennzahlen wie bei der Wochenlage (Gewinn als `umsatzrendite`, Kundenzufriedenheit als `mittlere_bewertung`, Ehrlichkeit als `ehrlichkeitsquote`); Belohnung nur ein Chronikeintrag und eine Bestmarke je Szenario. Startlagen sind PLATZHALTER und an K10-Ausbaustufen und K1-Startkapital zu kalibrieren.

| Szenario | Seed | Härtegrad | Ort | Start (Kasse / Schulden / Autos / Plätze / Bühnen) | Die eine neue Regel | Ziel | Dauer | gesperrt | empfohlen |
|---|---|---|---|---|---|---|---|---|---|
| **Neun Sorgenkinder** (`sz_neun_sorgenkinder`) | 4711 | `jahr_eins` | `hof_dornegg` | 6.000 € / 4.000 € / 9 / 10 / 2 | Kein Kredit, kein Personal: was nicht du selbst reparierst, geht an die Werkstatt gegenüber. | `fahrzeug_verkauft` ×9 UND `reklamationen` ≤ 1 | 84 | – | nach Kapitel 2 der Kampagne (Werkstatt und Diagnose bekannt) |
| **Bargeld lacht** (`sz_bargeld`) | 30117 | `standard` | `hof_dornegg` | 18.000 € / 0 € / 5 / 10 / 1 | Finanzierung, Leasing und Kreditlinie sind gesperrt. | `fahrzeug_verkauft` ×10 UND `serie_tage_ohne_liquiditaetswarnung` ≥ 28 | 56 | `finanzierung_vermittelt`, `leasing_vermittelt`, `kredit_gewaehrt`, `kreditlinie_bewegt` | nach dem ersten Monatsabschluss |
| **Eigene Augen** (`sz_eigene_augen`) | 52203 | `standard` | `hof_dornegg` | 22.000 € / 0 € / 2 / 10 / 1 | Kein Gutachten: jede Prüfung machst du selbst. | `fahrzeug_gekauft` ×12 UND `serie_betrug_vor_kauf_erkannt` ≥ 12 | 56 | `gutachten_beauftragt`, `gutachten_erhalten` | ab Diagnosestufe 'Zuhoerer' (K3) |
| **Salzluft** (`sz_salzluft`) | 60415 | `standard` | `zweigbetrieb_seegrund` | 15.000 € / 0 € / 4 / 8 / 1 | Jedes Fahrzeug hat einen verdeckten Korrosionszustand, der nur von unten sichtbar ist. | `fahrzeug_verkauft` ×10 UND `reklamationen_technik` ≤ 1 | 84 | – | nach dem ersten Werkstattmonat |
| **Der Nachlass** (`sz_kommission`) | 77031 | `standard` | `hof_dornegg` | 8.000 € / 0 € / 12 / 14 / 1 | Kommission statt Einkauf: dein Ertrag ist eine feste Provision, und die Erben lesen jede Offenlegung. | `fahrzeug_verkauft` ×12 UND `offenlegung_vollstaendig` ×12 | 56 | `fahrzeug_gekauft`, `eigene_taeuschung_begangen` | jederzeit; gut als Lehrszenario fuer Offenlegung |
| **Zehn Transporter** (`sz_flotte`) | 81960 | `haendler` | `hof_dornegg` | 30.000 € / 10.000 € / 3 / 14 / 2 | Ein einziger Großkunde: der Vertrag zählt, nicht der Einzelpreis. | `flottenvertrag_geschlossen` UND `hu_ergebnis` ×10 (bestanden=True) UND `fahrzeug_verkauft` ×10 | 28 | – | ab Rang fachhaendler (Flottenkunden, K3 §9.1) |
| **Die Halle in Oberdorne** (`sz_klassikerhalle`) | 90873 | `standard` | `zweigbetrieb_oberdorne` | 40.000 € / 0 € / 3 / 6 / 1 | Kein Fahrzeug jünger als Baujahr 2000; Marktwerte schwanken mit der Historie, nicht mit dem Alter. | `historie_geschlossen` ×6 UND `fahrzeug_verkauft` ×6 | 84 | – | ab Historienstufe 'Sammler von Belegen' (K3) |
| **Die Filiale gegenüber** (`sz_gegenueber`) | 13579 | `haendler` | `hof_dornegg` | 20.000 € / 5.000 € / 6 / 12 / 1 | Jedes Inserat hat einen Mitbewerber mit eigenem Preis. | `fahrzeug_verkauft` ×12 UND `wettbewerber_schneller_anzahl` ≤ 4 | 56 | – | nach Akt 4 der Kampagne (Nordkranz bekannt) |
| **Erst schrauben, dann handeln** (`sz_erst_schrauben`) | 24680 | `standard` | `zweigbetrieb_grauthal` | 12.000 € / 0 € / 1 / 3 / 4 | Verkaufsfläche ist knapp; die Werkstatt muss den Betrieb tragen. | `kundenauftrag_werkstatt_angenommen` ×15 UND `werkstatterloes_fremde_fahrzeuge` ≥ 20000 | 56 | – | nach dem ersten Mechaniker (K10 §6 Stufe 3) |

**Bewusst kein Saisonszenario.** Ein „Winterlager“- oder „Cabrio-Sommer“-Szenario liegt nahe, hängt aber am offenen Winterlager-Konflikt in K1. Es kommt, sobald K1 entschieden hat, ob Saison im Kalender oder in Marktzeit läuft.

**Der einzige Hinweis des Prüfskripts** betrifft `sz_flotte`: Ein Flottenvertrag in 28 Spieltagen liegt über dem typischen Tempo eines normalen Spiels (0,02 je Tag). Im Szenario ist der Vertrag die Ausgangslage; der Hinweis ist richtig und bleibt stehen.

### 8.2 Verhältnis zur Wochenlage und zum Startwert-Code

Die **Wochenlage** (K3 §11.2) ist ein Sonderfall: dieselbe Lage für alle, Anzeige als Perzentil, der **einzige** Ort für Vergleich mit anderen. K8 bewertet sie als **Grenzfall** (Abschnitt 12), weil ihre Hervorhebung an der Kalenderwoche hängt. Die Auflage lautet: **Alle Lagen sind von Anfang an wählbar**; die Lage zur Kalenderwoche ist nur ein Vorschlag; nichts verfällt; jede Lage behält ihre Rangliste dauerhaft. Die Perzentile brauchen die Ranglisten-Schnittstelle von Steamworks – **kein zusätzlicher kostenpflichtiger Dienst**; ohne Verbindung bleibt die Lage voll spielbar, nur ohne Perzentil.

Der **Startwert-Code** (`mech_seed_teilen`) macht jede Lage teilbar: „Lage 4711“ als Text, ohne Konto und ohne Server. Ein Freund spielt genau denselben Hof. Teilen wird **nicht** belohnt – Fortschritt durch Anwerben ist ausgeschlossen (R5 §9.4 Nr. 11).

---

## 9. Spätspiel nach 30, 60 und 100 Stunden

K3 §11 und K10 §13 haben die Grundfrage beantwortet: Nach 30 Stunden darf die Antwort nicht „mehr vom Gleichen mit größeren Zahlen“ sein. Dem Inhaber ist im Hauptvorbild nach 62,8 Stunden nicht der Inhalt ausgegangen, sondern **die Art von Inhalt** – von 16 fehlenden Erfolgen waren 13 Grind-Stufen (R7 §7.5). Und K10 §13 zeigt mit der eigenen Simulation: Ab Rang 6 trägt Vergrößerung nichts mehr; der 60. Stellplatz bringt weniger, als das Personal kostet. **Das Spätspiel fragt nicht „wie groß“, sondern „wie gut“.** K6 (`pacing.json`, parallel entstanden) setzt das Spätspiel ab etwa 45 Stunden an; die Stufen hier sind Spielstunden-Richtwerte, keine Sperren.

| Ab | Lage | Die Frage | Neu aus K8 (Daten: `spaetspiel`) | Schon in K3/K10 |
|---|---|---|---|---|
| **30 h** | Kampagne meist durch, Rang 4 bis 5 | Was ist noch eine Entscheidung? | Vorjahresvergleich; die ersten Herausforderungen (ohne Spickzettel, kein Auto wird alt); Sammlung als Kapitalentscheidung mit V8-Preis; Laufbahn einer Figur | Quartalsziele, Zweigbetrieb, teure Albumachsen, Meisterschaft 3 und 4 |
| **60 h** | zweites Geschäftsjahr, Rang 5 bis 6 | Wie gut, nicht wie groß? | neun Szenarien mit je einer neuen Regel; Herausforderungen „Ein Jahr aus eigener Kraft“ und „Offene Karten“; Hall of Fame wird voll und muss kuratiert werden | Wochenlage, eigene Regeln, zweites Geschäftsjahr |
| **100 h** | Rang 7 möglich, Album weitgehend voll | Was bleibt, wenn alles erreicht ist? | Sandkasten; die schweren Szenarien (Klassikerhalle, Erst schrauben, Salzluft); Startwert teilen; anderer Härtegrad; die Chronik als Werk | `alles_abgehakt`, `institution`, `nie_erwischt` |

**Erwartungsmanagement:** Die Liste ist nicht so entworfen, dass jeder 100 Stunden spielt. Sie ist so entworfen, dass, **wer** 100 Stunden spielt, nie das Gefühl hat, nur noch Zahlen zu schieben. Wer nach 30 Stunden zufrieden aufhört, hat das Spiel nicht verloren – das ist harmonische Leidenschaft (R8 §G.1).

---

## 10. Wiederspielwert: anderer Start, andere Region, anderer Härtegrad

| Stellrad | Optionen | Was es verändert | Was es nicht verändert |
|---|---|---|---|
| **Herkunft der Spielfigur** | `aus_der_werkstatt`, `aus_dem_verkauf`, `von_woanders` (K5) | Worte, Einführung, wer wie mit einem redet | Zahlen, Fertigkeiten (Leitplanke 6 in K5) |
| **Startregion** | Walbek (Kampagne, Hof Dornegg), Seegrund, Grauthal-Mitte, Oberdorne (freies Spiel, auf den Zweigbetriebsorten) | Kundschaft, Fahrzeugmischung, Marktursachen, Wege | den Kanon der Kampagne: sie spielt immer in Walbek |
| **Härtegrad** | `ruhig`, `standard`, `haendler`, `jahr_eins` (Kanon, Regeln in K6/K10) | Fristen, Warnvorlauf, Kredit, Personal | Erreichbarkeit der Erfolge (K6: `erfolge_moeglich`); Bestmarken werden **je Härtegrad getrennt** geführt, ohne Wertung |
| **Startwert** | frei wählbar, als Code teilbar | Angebote, Kunden, Fundzeitpunkte | Regeln |
| **Privatleben** | voll, leicht, aus (K5, F12) | Abendentscheidungen, Szenen | Geschäftsrechnung |

Steam-Erfolge gelten spielstandübergreifend; Album, Nachschlagewerk und Chronik gehören zum Spielstand. Das heißt: Ein zweiter Durchgang entwertet nichts und erzwingt nichts. **Kein Prestige, kein Neustartzwang** (K3 L6).

---

## 11. Mod- und Editorideen – nur Ausblick

Diese Liste ist **kein Plan**. Sie zeigt, dass die Datenformate dafür offen sind, damit später nichts umgebaut werden muss. Das Prüfskript verlangt `status = "ausblick"` und für jeden Dienst entweder „keiner“, „Steamworks ohne Zusatzkosten“ oder die ausdrückliche Kennzeichnung als kostenpflichtig.

| Idee | R9 | Dienst | Voraussetzung | Risiko |
|---|---|---|---|---|
| Daten als offene Dateien | M60 | keiner | Formate aus 04a stabil; die Prüfskripte werden als Mod-Prüfer mitgeliefert | Mod-Fahrzeuge brechen die V8-Spanne → Mods markiert, von Ranglisten ausgeschlossen |
| Szenario-Editor | M62 | keiner | die neun Szenarien laufen stabil; der Editor schreibt dasselbe Format und ruft `validate_sog.py` | teuer (Aufwand L) |
| Workshop-Anbindung | M61 | Steamworks, ohne Zusatzkosten | offene Daten und Editor zuerst | Rechtsfragen bei nachgebauten echten Marken (V4) |
| Eigene Herausforderungen teilen | M58 | keiner | Herausforderungen sind schon Daten mit `trigger_schema`; ein Text-Code genügt | unerreichbare Proben → dieselbe Erreichbarkeitsprüfung |

---

## 12. Die Ethikprüfung je Mechanismus (nach R5)

R5 §6.2 nennt die Prüfnorm: *Alles, was ein Bedürfnis weckt, um es dann gegen Zeit oder Geld herauszugeben, ist ausgeschlossen.* Die Tabelle beantwortet je Mechanismus zwei Fragen – **Darf das so?** und **Wo kippt es in Zwang?** – und nennt das Gegenmittel und die Messgröße, an der man das Kippen im Spieltest sieht. Bewertungsstufen: **unbedenklich** (Rückmeldung oder Ausdruck ohne Druck), **mit_auflagen** (trägt nur mit dem genannten Gegenmittel), **grenzfall** (nah an einem verbotenen Muster; Gegenmittel und Messgröße Pflicht).

| Nr | Mechanismus | Antrieb | Bewertung | Darf das so? | Wo es in Zwang kippt | Gegenmittel | Messgröße |
|---|---|---|---|---|---|---|---|
| E1 | **Sofortige Abweichung** (`mech_sofortrueckmeldung`) | Kompetenz, Lust am System | **unbedenklich** | Ja: positive Rueckmeldung staerkt innere Motivation (R8 §F.1). Es ist Information, keine Bezahlung. | Kippt, sobald die Abweichung bewertet statt erklaert wird ('schlecht!', rote Blitze) oder ein Fehler etwas kostet, das nicht ohnehin im Geschaeft steckt. | Sachlicher Ton ('9 Prozent zu niedrig'), keine Wertungswoerter, keine Strafanimation. | Anteil Spieler, die die Abweichungsanzeige abschalten; Ziel unter 10 Prozent. |
| E2 | **Damals und heute** (`mech_damals_heute`) – neu in K8 | Kompetenz, Vergleich mit sich selbst | **unbedenklich** | Ja: macht echtes Besserwerden sichtbar, ohne Punktestand. Der Vergleich ist mit sich selbst, nie mit anderen. | Kippt, wenn der Vergleich zur Pflichtanzeige wird oder ein schlechter Zeitraum als Ruecksetzer dargestellt wird ('Du bist schlechter geworden!'). | Nur an zwei Stellen (Stufenwechsel, Jahresrueckblick), sonst nur auf Abruf im Werdegang; ein schlechterer Zeitraum steht als Verlauf ohne Wertung. | Aufruf des Werdegangs nach einer Vergleichskarte; Lesedauer unter 10 Sekunden. |
| E3 | **Der Fall, an dem du es merkst** (`mech_fallkarte`) – neu in K8 | Kompetenz, Erinnerung | **unbedenklich** | Ja: Kompetenz wird an einer eigenen Tat festgemacht; das ist Rueckmeldung, keine Belohnung. | Kippt, wenn die Karte das Spiel unterbricht oder bei jedem kleinen Treffer kommt und so zur Pop-up-Flut wird, die der Inhaber an den Vorbildern markiert hat. | Hoechstens eine Fallkarte je Spieltag, immer im Abendbericht statt mitten im Gespraech; Einstellung 'alle / nur Stufen / keine' wie K3 §10.2. | Anteil abgeschalteter Fallkarten; Zahl der Karten je Spielstunde (Ziel unter 1). |
| E4 | **Lebenslauf statt Punktestand** (`mech_mitarbeiter_lebenslauf`) – neu in K8 | Verbundenheit, Kompetenz | **mit_auflagen** | Ja, mit dem Deckel aus K10: kein Mitarbeiter wird besser als 90 Prozent des Bestwerts des Spielers, sonst nimmt er das Spiel weg (R9 M42). | Kippt, wenn Mitarbeiter durch blosses Laufenlassen besser werden (Nutzungs-Grind) oder besser als der Spieler arbeiten und so die eigene Entscheidung ueberfluessig machen. | Guetetor und Tagesdeckel aus K10 §5.3 (hoechstens 6 Vorgaenge je Mitarbeiter und Markttag, Nacharbeitsquote je Stufe); Deckel 90 Prozent des Spielerbestwerts; jede Delegation ruecknehmbar. | Delegationsanteil gegen Spielerbestwert; Anzahl zurueckgenommener Delegationen (hoch = Delegation fuehlt sich falsch an). |
| E5 | **Die Kunden reden anders** (`mech_kundenwortwahl`) | Kompetenz, Verbundenheit | **unbedenklich** | Ja: Ruf als Wortwahl, nicht als Rabatt; die Rechnung des Gespraechs bleibt gleich. | Kippt, sobald die Wortwahl eine verdeckte Preiswirkung bekommt - dann waere es Spielstaerke durch die Hintertuer. | Pruefregel aus K3: Wirkungstexte duerfen Werte anzeigen, nie veraendern; Replay-Test mit und ohne Wortwahlstufe muss dieselben Preise liefern. | Replay-Gleichheit der Preise mit und ohne Wortwahlstufe (muss 100 Prozent sein). |
| E6 | **Ein Haken für morgen** (`mech_abendhaken`) – neu in K8 | Vorfreude auf Planbares, Wiederaufnahme | **mit_auflagen** | Ja, solange der Haken Vorfreude erzeugt und nichts verloren geht, wenn man aufhoert (R10 §I.3: 'eine offene Schleife zieht, eine offene Pflicht drueckt'). | Kippt, wenn der Haken droht ('der Kunde ist morgen weg'), eine Frist in Echtzeit nennt, mehr als eine Sache aufzaehlt oder die Sitzung kuenstlich verlaengert. | Genau ein Haken; nur Ereignisse, die ohnehin eintreten; daneben gleichwertig 'Guter Moment zum Aufhoeren'; Pruefskript verlangt verfaellt_bei_pause=false und droht=false. | Anteil Sitzungen, die direkt nach der Abendbilanz enden (gesund: hoch); Anteil Spieler, die den Haken abschalten. |
| E7 | **Guter Moment zum Aufhören** (`mech_guter_ausstieg`) | Autonomie | **unbedenklich** | Ja: ein Spiel, das einen gehen laesst, erzeugt keine Frustration (R8 §C, Q3); die Vorschau bleibt trotzdem stehen. | Kippt, wenn 'Beenden' kleiner, versteckt oder mit Nachfrage versehen wird (dunkles Oberflaechenmuster, R5 §9.4 Nr. 9). | Gleich grosse Knoepfe, keine Rueckfrage beim Beenden nach dem Autospeichern. | Zeit von Abendbilanz bis Beenden; Zahl der Rueckfragen beim Beenden (muss 0 sein). |
| E8 | **Wiedereinstiegskarte** (`mech_wiedereinstieg`) | Wiederaufnahme | **unbedenklich** | Ja: die offene Schleife zeigt sich beim Zurueckkommen, nicht beim Aufhoeren. | Kippt, wenn die Karte nach einer Pause Verluste meldet ('waehrend du weg warst ...') - das waere Offline-Verfall in Worten. | Es gibt keinen Offline-Verlauf; die Karte zeigt nur Spielstand-Zustaende. | Lesedauer unter 10 Sekunden (03 §7). |
| E9 | **Alter Rekord, neuer Rekord** (`mech_rekordmoment`) – neu in K8 | Vergleich mit sich selbst, Erinnerung | **unbedenklich** | Ja: Selbstvergleich, alte Rekorde bleiben Beweis des Fortschritts. | Kippt, wenn ein Rekord zum Anreiz wird, gegen die eigene Rechnung zu handeln (Umsatzrekord durch Verkauf unter Wert) - deshalb nie eine Bestmarke ohne zweite Zahl. | Begleitzahl Deckungsbeitrag Pflicht bei Umsatz und Preis (K3 §7.2); keine Bestmarke fuer Restschuld. | Anteil Rekordverkaeufe mit negativem Deckungsbeitrag (Ziel unter 5 Prozent). |
| E10 | **Vorjahresvergleich** (`mech_vorjahr`) – neu in K8 | Vergleich mit sich selbst, Lust am System | **unbedenklich** | Ja: ein ehrlicher Selbstvergleich ueber die Saison, ohne neue Pflicht. | Kippt, wenn der Vorjahreswert zur Sollvorgabe mit Strafe wird ('Ziel verfehlt'). | Vergleich ohne Zielvorgabe; ein schlechterer Monat bekommt immer einen Satz Ursache und ein nahes Teilziel (R8 §H Regel 3). | Haltequote vom ersten ins zweite Geschaeftsjahr (Erfolg zweites_geschaeftsjahr, Zielwert 12 Prozent aus K3). |
| E11 | **Chronik des Hofs** (`mech_chronik`) – neu in K8 | Erinnerung, Ausdruck und Identität | **unbedenklich** | Ja: Erzaehlung statt Zaehler. | Kippt, wenn jeder Eintrag zum Sammelziel wird ('noch 3 Chronikeintraege bis ...'). | Kein Erfolg, kein Ziel und keine Zahl haengt an der Zahl der Chronikeintraege; Erfolge nur, wo eine Leistung dahintersteht (K3 §10.3). | Aufrufe der Chronik je zehn Spielstunden (Spieltest). |
| E12 | **Lebenshistorie** (`mech_lebenshistorie`) – neu in K8 | Erinnerung, Scheitern mit Sinn | **mit_auflagen** | Ja, wenn Fehler erzaehlt und nicht ausgestellt werden: vollstaendig, ohne Spott, ohne Steam-Erfolg. | Kippt, wenn negative Eintraege oeffentlich, als Erfolg oder mit Spott erscheinen - dann beschuldigen Spieler das Spiel statt sich (R8 §K.3). | Nie ein Steam-Erfolg fuer Lebenshistorie-Eintraege; jeder negative Eintrag wird spaeter mit dem Gegeneintrag verknuepft ('... und drei Monate spaeter: Krise ueberwunden'). | Anteil negativer Eintraege mit spaeterem Gegeneintrag. |
| E13 | **Hall of Fame** (`mech_hall_of_fame`) – neu in K8 | Erinnerung, Ausdruck und Identität, Autonomie | **unbedenklich** | Ja: Erinnerung, Ausdruck, kein Spielvorteil. | Kippt, wenn die Hall of Fame Plaetze verkauft, Eintraege verfallen oder Vorschlaege das Spiel taeglich unterbrechen. | Hoechstens ein Vorschlag je Spieltag, Ablehnen folgenlos, Eintraege bleiben, bis der Spieler sie selbst ersetzt. | Annahmequote der Vorschlaege (zu niedrig = schlechte Auswahl). |
| E14 | **Ausstellen oder verkaufen** (`mech_album_kapital`) – neu in K8 | Ordnung beim Sammeln, Lust am System | **mit_auflagen** | Ja, als echte Abwaegung Geld gegen Sammlung - nicht als Falle und nicht als Geldanlage. | Kippt in zwei Richtungen: als Falle, wenn Ausstellen den Betrieb ruiniert (R9 M13), und als passive Geldquelle, wenn Ausstellen Ertrag oder garantierte Wertsteigerung bringt. | Kostenanzeige vor der Entscheidung; eigener Sockelsatz (K3); kein Ertrag, keine Zinsen, keine garantierte Wertsteigerung; Freigabe folgenlos. | museumsstuecke, museum_verzicht und sammlerfahrzeuge_freigegeben gemeinsam gelesen (K3 §5.4). |
| E15 | **Fundliste mit Hinweisen** (`mech_fundliste`) | Ordnung beim Sammeln, Vorfreude auf Planbares | **grenzfall** | Ja, aber es ist der Mechanismus, der einer Lotterie am naechsten liegt; deshalb die Folge-Bedingung aus K3. | Kippt, sobald ein Fundstueck ohne Hinweis auftauchen kann oder die Hinweishaeufigkeit sich durch Geld oder Wiederholung erzwingen laesst. | Bedingung 'fundliste_hinweis_erhalten DANN fundstueck_gefunden'; Hinweise gegen Zuverlaessigkeit oder Honorar, nie gegen Wiederholen; Zeitpunkt aus dem Seed, also nachvollziehbar. | Spannweite der Spieltage bis zum ersten Hinweis je Eintrag ueber 100 Seeds (Ziel: kein Eintrag erst nach Stunde 60). |
| E16 | **Optionale Herausforderungen** (`mech_herausforderungen`) – neu in K8 | Autonomie, Kompetenz | **unbedenklich** | Ja: konkrete, schwere, selbst gewaehlte Ziele - der staerkste Zielbefund der Psychologie. | Kippt, wenn Herausforderungen ablaufen, sich selbst nachfuellen oder Geld und Spielstaerke geben. | Katalog endlich; keine Echtzeitfrist; Belohnung nur Titel, Dekoration oder Chronikeintrag; Regelbruch beendet nur den Versuch. | Annahmequote je Herausforderung und Anteil zurueckgelegter Versuche. |
| E17 | **Szenarien mit festem Startwert** (`mech_szenarien`) – neu in K8 | Kompetenz, Lust am System | **unbedenklich** | Ja: Wiederspielwert ohne neue Inhalte, nachrechenbar aus dem Replay. | Kippt, wenn Szenarien den Hauptspielstand speisen (Geld oder Fahrzeuge hinueber) oder hinter Kampagnenfortschritt versteckt werden. | Szenarien sind getrennte Spielstaende; Ergebnis nur Chronikeintrag und Bestmarke je Szenario. | Zahl gestarteter gegen beendeter Szenarien; Abbruchtag. |
| E18 | **Wochenlage** (`mech_wochenlage`) | Vergleich mit sich selbst, Kompetenz | **grenzfall** | Ja, mit Auflagen: Vergleich ist freiwillig und ausserhalb der Kampagne; nichts verfaellt. | Kippt, sobald nur die Lage 'dieser Woche' zaehlt, eine Rangliste im Hauptmenue erscheint oder eine Belohnung an die laufende Woche gebunden ist (FOMO). | Alle Lagen sind von Anfang an waehlbar; die Hervorhebung der Lage zur Kalenderwoche ist nur ein Vorschlag; Perzentil statt Platz; Ranglisten aus dem Replay nachgerechnet; Mods ausgeschlossen. | Anteil gespielter alter Lagen (gesund: deutlich ueber null). |
| E19 | **Lage weitergeben** (`mech_seed_teilen`) – neu in K8 | Verbundenheit, Vergleich mit sich selbst | **unbedenklich** | Ja: Verbundenheit ohne Zwang, keine Einladung noetig, kein Vorteil fuer den Werber. | Kippt, wenn das Teilen belohnt wird (Fortschritt durch Anwerben, R5 §9.4 Nr. 11). | Keine Belohnung fuers Teilen; der Code ist nur Text. | Zahl eingegebener fremder Codes (nur lokal, nur mit Opt-in, F17). |
| E20 | **Härtegrade als Regeln** (`mech_haertegrade`) – neu in K8 | Autonomie, Kompetenz | **unbedenklich** | Ja: jeder findet seine Hoehe, ohne dass Zahlen aufgeblaeht werden. | Kippt, wenn ein Haertegrad Erfolge sperrt oder der leichte Grad als 'unecht' markiert wird. | Erfolge sind unabhaengig vom Haertegrad erreichbar; Bestmarken je Haertegrad getrennt, ohne Wertung. | Verteilung der gewaehlten Haertegrade; Wechsel waehrend des Spiels. |
| E21 | **Zweigbetrieb statt Neustart** (`mech_zweigbetrieb`) | Autonomie, Lust am System | **mit_auflagen** | Ja, solange der erste Hof unter Hofleitung nur kostendeckend laeuft. | Kippt, sobald der Hof ohne Aufsicht Gewinn macht - dann ist er eine unendliche passive Geldquelle. | Hofleitung kostendeckend (Kanon, K10); ein Test bewacht das in validate_betrieb.py. | Ergebnis des ersten Hofs unter Hofleitung je Marktmonat (muss um null liegen). |
| E22 | **Laufbahn einer Figur** (`mech_mitarbeiterbogen`) – neu in K8 | Verbundenheit, Erinnerung | **unbedenklich** | Ja: Verbundenheit mit einer Figur, die man selbst angelernt hat. | Kippt, wenn die Laufbahn nur durch Wiederholen weitergeht oder die Figur geht, weil man nicht oft genug gespielt hat. | Fortschritt nur aus Arbeitshistorie und Entscheidungen; keine Abwanderung wegen Spielpausen. | Anteil Spieler mit mindestens einer Laufbahnszene nach 20 Stunden. |
| E23 | **Der Hof zeigt es** (`mech_hof_sichtbar`) | Ausdruck und Identität, Kompetenz | **unbedenklich** | Ja: Wachstum, das man sieht, ohne Wartezeit und ohne Angriff (die Antwort auf die Frage des Inhabers nach Clash of Clans: Aufbau ja, Warten nein). | Kippt, wenn Ausbau in Echtzeit dauert, beschleunigt werden kann oder Dekoration Kunden direkt beeinflusst. | Bauzeit nur in Spieltagen und parallel zum Handel; Dekoration ohne Geschaeftswirkung (Parameter wirkt_auf_geschaeft im Kanon). | Haltequote je Ausbaustufe ueber 75 Prozent (R10 Regel 15). |
| E24 | **Wiedersehen** (`mech_wiedersehen`) – neu in K8 | Erinnerung, Vorfreude auf Planbares | **unbedenklich** | Ja: Ueberraschung ohne Gluecksspiel, weil die Historie ohnehin existiert und die Rueckkehr aus dem Seed folgt. | Kippt, wenn das Wiedersehen eine Pflicht erzeugt (Rueckkaufzwang) oder nur dann kommt, wenn man taeglich spielt. | Ablehnen folgenlos; Zeitpunkt in Markttagen aus dem Seed. | Anteil angenommener Wiedersehen; Chronikeintraege vom Typ chr_wiedersehen. |
| E25 | **Kleine Überraschungen** (`mech_marktfunde`) | Vorfreude auf Planbares, Lust am System | **grenzfall** | Ja, weil der Zufall im Angebot liegt und nicht in der Belohnung fuer eine Leistung. | Kippt, wenn ein Fund ohne Vorbereitung nur durch haeufiges Nachsehen erreichbar ist oder wenn das Angebot in Echtzeit verschwindet. | Ankuendigung am Vorabend (Kanon: jahresereignis_begonnen.vorangekuendigt); Angebote bleiben mindestens einen ganzen Spieltag; alles aus dem Seed nachvollziehbar. | Anteil Marktnachrichten mit Vorankuendigung (muss 100 Prozent sein). |
| E26 | **Sandkasten nach der Kampagne** (`mech_sandkasten`) | Autonomie, Ausdruck und Identität | **unbedenklich** | Ja: Ausdruck und Ausprobieren, ohne die Freischaltungen des Hauptspiels zu entwerten, weil er erst danach aufgeht. | Kippt, wenn der Sandkasten Erfolge oder Wochenlagen speist - dann entwertet er sie. | Sandkasten-Spielstaende zaehlen fuer keine Erfolge, Ranglisten oder Bestmarken. | Anteil Spieler, die nach der Kampagne weiterspielen (Endlos) gegen Sandkasten. |

**Ergebnis in Zahlen** (aus dem Prüflauf): 26 Mechanismen, davon 16 neu in K8 und 10 aus anderen Kapiteln, die hier nur die Ethikprüfung bekommen; 18 unbedenklich, 5 mit Auflagen, 3 Grenzfälle. Die drei Grenzfälle sind **Fundliste** (am nächsten an einer Lotterie), **Wochenlage** (Kalenderwoche als Vorschlag) und **Kleine Überraschungen** (Zufall im Angebot). Bei allen dreien liegt der Zufall oder die Uhr im **Angebot**, nie in der **Belohnung** für eine Leistung – das ist die Linie aus R10 Regel 24.

### 12.1 Die Prüfliste: neun Fragen, die jeder Mechanismus beantwortet

Jeder Mechanismus in `daten/sog.json` beantwortet jede Frage mit ja oder nein. Eine Antwort, die der Spalte „verboten, wenn“ entspricht, ist für das Prüfskript ein **Fehler** – damit ist „keine verbotene Mechanik“ keine Absichtserklärung, sondern ein Test. Jeder Eintrag in „Was wir nicht bauen“ nennt die Fragen, die ihn erkennen würden.

| Frage | Wortlaut | verboten, wenn | Quelle |
|---|---|---|---|
| `pr_verlust_beim_aufhoeren` | Verliert der Spieler etwas, wenn er aufhoert oder eine Woche nicht spielt? | ja | R5 §6.2, R8 §G.5 |
| `pr_echtzeit` | Haengt eine Wirkung an der echten Uhr, am Kalender oder an Anmeldetagen? | ja | R5 §5.2, R8 §G.6 Nr. 1 |
| `pr_zufall_in_belohnung` | Ist die Belohnung fuer eine erbrachte Leistung zufaellig? | ja | R5 §9.3, R10 Regel 24 |
| `pr_echtgeld` | Laesst sich der Mechanismus mit Echtgeld beschleunigen, freischalten oder beeinflussen? | ja | R5 §9.4 Nr. 1, Leitplanke |
| `pr_warten_ohne_entscheidung` | Muss der Spieler warten, ohne etwas zu entscheiden? | ja | R5 §5.2, R10 Regel 20 |
| `pr_spielstaerke` | Gibt der Mechanismus Geld, bessere Preise, Marktvorteile oder Fertigkeiten? | ja | K3 L7, R8 §F.1 |
| `pr_sozialdruck` | Erzwingt er den Vergleich mit anderen Spielern im Spielfluss? | ja | R8 §I, R9 M47 |
| `pr_menge_statt_koennen` | Waechst er durch blosse Wiederholung ohne Entscheidung? | ja | R10 §D, R8 §J.4 |
| `pr_abschaltbar` | Laesst er sich ausblenden oder ignorieren, ohne dass das Kernspiel schlechter wird? | nein | R3 §8.5, R5 §6.3 |

**Was die Prüfliste nicht kann:** Sie prüft, was in den Daten **behauptet** wird. Ob die Oberfläche später einen Beenden-Knopf kleiner macht, sieht sie nicht. Dafür gibt es die Messgrößen der Tabelle oben und den Spieltest. Das ist eine ehrliche Grenze, keine Lücke im Skript.

---

## 13. Was wir NICHT bauen – mit Begründung

Die fünf vom Inhaber ausdrücklich genannten Muster sind **fett** und im Prüfskript **Pflicht**: Fehlt einer in `nicht_gebaut`, ist das ein Fehler. Die übrigen sind aus R5, R8, R9 und K3 übernommen, damit die Liste an einer Stelle vollständig ist.

| Nicht gebaut | Erkannt durch Prüffrage | Begründung | Quelle |
|---|---|---|---|
| **Tageslogin-Belohnung mit Verfall** (`nie_tageslogin_verfall`) | `pr_echtzeit`, `pr_verlust_beim_aufhoeren` | Belohnt Anwesenheit statt Entscheidung und bestraft den einen verpassten Tag; 'Playing by appointment' ist ein belegtes dunkles Muster. Skeptische Spieler sehen es als Muster, das ihnen nicht nuetzt. | R8 §G.4 (Q32, Q34, Q35), R5 §5.2, §9.4 Nr. 3 |
| **Serien mit Strafe** (`nie_streak_strafe`) | `pr_verlust_beim_aufhoeren`, `pr_echtzeit` | Rueckschlaege wirken 2- bis 3-mal staerker als Fortschritt; eine Serie, deren Abbruch etwas wegnimmt, ist eine Drohung. Unsere Serien (K3 §7.3) zaehlen Spielvorgaenge, nie Kalendertage, und ein Abbruch loescht nie die Bestlaenge. | R8 §D.2, §G.4 (Path of Exile, Q35); K3 §7.3 |
| **Zeitlich begrenzte Ereignisse (FOMO)** (`nie_fomo_ereignis`) | `pr_echtzeit`, `pr_verlust_beim_aufhoeren` | Verpassensangst erzeugt Dringlichkeit, staerker bei sozial aengstlichen Menschen, und wirkt auch, wenn man den Trick kennt. Jahreszeiten gibt es nur im Spielkalender, wiederkehrend und nie verpassbar. | R8 §G.4 (Q35), R9 M63/M64 (Deep Rock Galactic gegen Forza Horizon 5), R5 §9.4 Nr. 6 |
| **Zufallsbelohnungen mit Glücksspielcharakter** (`nie_zufallsbelohnung`) | `pr_zufall_in_belohnung`, `pr_echtgeld` | Zufallsbelohnungen sind in Spielstudien kaum besser als feste; der Verzicht kostet nach Datenlage wenig. Zufall nur in Angebot und Lage, nie in der Belohnung fuer eine Leistung. Auch keine Gluecksspiel-Formsprache (Walzen, Raeder, Spannungspause beim Aufdecken). | R8 §A Nr. 12 (Q48), R10 Regel 24, R5 §9.4 Nr. 1 und 8 |
| **Energie- und Wartesysteme** (`nie_energie_warten`) | `pr_warten_ohne_entscheidung`, `pr_echtzeit`, `pr_echtgeld` | Echtzeit-Warten und Energie-Riegel sind 'Komm spaeter wieder'-Mechanik und die Vorstufe von Pay-to-skip. Werkstattzeiten und Bauzeiten laufen in Spielzeit und sind parallel zum Handel. | R5 §5.2, §9.4 Nr. 4; R10 Regel 20 |
| Offline-Fortschritt und Offline-Verfall (`nie_offline`) | `pr_verlust_beim_aufhoeren`, `pr_echtzeit` | Beides bindet an die echte Uhr: das eine lockt zurueck, das andere bestraft die Pause. | R5 §9.4 Nr. 5, KONZEPT §6.7 |
| Echtgeld im Spiel (`nie_echtgeld`) | `pr_echtgeld` | Einmalkauf, keine Mikrotransaktionen, kein Pay-to-win, kein Pay-to-skip, keine Waehrungspakete (F15). | R5 §9.4 Nr. 1 und 2, Leitplanke |
| Rückkehrbonus nach Pause (`nie_rueckkehrbonus`) | `pr_echtzeit` | Ein Geschenk fuer die Rueckkehr nach Echtzeitpause ist dieselbe Mechanik wie der Tageslogin mit umgekehrtem Vorzeichen. | R8 §G.6 Nr. 1, R10 §I.3 |
| Benachrichtigungen außerhalb des Spiels (`nie_benachrichtigung`) | `pr_echtzeit` | Keine Steam-Mitteilungen, E-Mails oder Desktop-Hinweise, die zum Spielen auffordern ('Dein Kunde wartet!'). | R5 §5.2 (kuenstliche Dringlichkeit) |
| Erfolge für Spielzeit oder Anmeldetage (`nie_spielzeit_erfolg`) | `pr_menge_statt_koennen`, `pr_echtzeit` | Dunkles Muster; das Triggerschema und die Liste 'verbotene_bedingungen' dieser Datei verhindern es technisch. | R8 §G.6 Nr. 6, K3 L3 |
| Rangliste im Spielfluss (`nie_globale_rangliste`) | `pr_sozialdruck` | Sozialvergleich demotiviert auch bei erreichbarem Ziel; nur die freiwillige Wochenlage, als Perzentil. | R8 §I, R9 §5.1 |
| Globale Vollständigkeitsprozentzahl (`nie_vollstaendigkeitsprozent`) | `pr_menge_statt_koennen` | Kippt das Spielgefuehl ins Pflichtgefuehl. | R3 §4.5, K3 L13 |
| Prestige mit Übertrag und Neustartzwang (`nie_prestige`) | `pr_verlust_beim_aufhoeren`, `pr_menge_statt_koennen` | Entwertet den ersten Durchgang; Prestige-Kette beim Genre-Nachbarn 0,9 / 0,3 / 0,1 Prozent. | R9 §1.5, §5.1; K3 L6 |
| Sich selbst nachfüllendes Zielrad (`nie_zielgenerator`) | `pr_menge_statt_koennen` | Ein Generator erzeugt das Hamsterrad; Kataloge sind endlich und handgeschrieben. | R8 §N.2 V8, R9 M31 |
| Ertrag ohne Aufsicht (`nie_passive_geldquelle`) | `pr_spielstaerke` | Leitplanke 'keine unendliche passive Geldquelle': Hofleitung kostendeckend, Sammlung ohne Ertrag. | Leitplanke, K10, diese Datei sammlung_kapital |
| Fortschritt durch Anwerben (`nie_anwerben`) | `pr_sozialdruck` | Soziales Zwangsmuster; auch im spaeteren Mehrspieler ausgeschlossen (F8). | R5 §9.4 Nr. 11 |

**Zusätzlich technisch verhindert** (`verbotene_bedingungen`): Kein Ziel, keine Herausforderung, kein Szenario und kein Chronikeintrag darf an `spiel_geladen`, `spielstand_gespeichert`, `wiedereinstiegskarte_gezeigt`, `tagesabschluss_gelesen`, `bildschirm_gewechselt`, `tag_begonnen` und ähnlichen Bedienereignissen hängen, und keines an den Statistiken `spieltage`, `markttage`, `wiedereinstiege`. Das ist die Datenform von „keine Tageslogin-Belohnung“ und „kein Erfolg für Spielzeit“. Ein Test baut genau diesen Fall ein (`test_tageslogin_als_bedingung_verboten`).

**Und sprachlich** (`verbotene_woerter`): Keine spielersichtbare Zeile dieser Datei enthält „Lootbox“, „Truhe“, „Jackpot“, „Glücksrad“, „Anmeldebonus“, „Tagesbonus“, „Energie“, „Countdown“, „nur heute“, „letzte Chance“, „gratis“, „Premium“, „Streak“ oder „Echtgeld“. Das ist grob, aber es fängt die Formsprache ab, die R5 §9.4 Nr. 8 ausschließt.

---

## 14. Abgleich mit den Nachbarkapiteln

| Kapitel | Berührung | Stand |
|---|---|---|
| **K3** | Erfolge, Album, Meisterschaft, Bestleistungen, Serien | K8 wiederholt nichts; prüft Doppelung der Bedingungen und der IDs gegen `erfolge.json` |
| **K6** (`pacing.json`, parallel) | Tagesablauf, Zielstapel, Spielabschnitte, Härtegradregeln | Abendhaken sind als eigener Katalog gebaut, den K6 lesen kann; die Spätspielstufen hier sind Richtwerte; nicht im Einzelnen abgeglichen (offen) |
| **K1** | Saison, Standkosten, Marktwerte | Rechnet mit V8, nicht mit der zu hohen Simulation; Vorjahresvergleich und Saisonszenarien hängen am Winterlager-Konflikt |
| **K2** | Verhandlungsgüte, Wortwahl, Begründungsliste | Anzeigen nutzen Abweichungen und Verläufe, keine absoluten Spannen |
| **K9** | Diagnosequote, Gutachten, Auktionslimit | Fallkarte, Gutachten-Haken, Herausforderungen „Gesagt – bestätigt“, „Limit ist Limit“ |
| **K10** | Mitarbeiter aus Arbeitshistorie, Delegation, Ausbau, Zweigbetrieb | Lebenslauf, „Dreimal vorgemacht“, Deckel 90 Prozent übernommen; Sockelsatz der Sammlung liegt dort |
| **K4/K5** | Post als Haken, Laufbahn einer Figur, Lebenshistorie | Hauptquest meldet sich in der Post; Figurenbogen als Szenen |
| **03** | Abendbericht, Wiedereinstiegskarte, Einstellungen | K8 liefert Regeln und Katalog, 03 die Darstellung |

---

## 15. Kanon-Ergänzungen dieses Kapitels

In `daten/kanon_vorschlaege/k8_sog.json`; der Kanon selbst wird nicht geändert. Vor dem Anlegen wurde jede ID gegen `kanon.json`, alle Vorschlagsdateien und alle Datendateien geprüft.

| Art | ID | Wozu |
|---|---|---|
| Ereignis | `herausforderung_angenommen` | Beginn eines freiwilligen Versuchs; ab hier zählen Statistiken „ab Annahme“ |
| Ereignis | `herausforderung_bestanden` | Ziel erfüllt ohne Regelbruch; löst `chr_herausforderung` aus |
| Ereignis | `herausforderung_zurueckgelegt` | folgenloses Ende, vom Spieler oder durch Regelbruch |
| Ereignis | `hall_of_fame_vorgeschlagen` | Vorschlag mit Kriterium, angenommen oder nicht, ggf. ersetzter Eintrag |
| Ereignis | `damals_heute_gezeigt` | die Vergleichskarte aus Abschnitt 4.5 |
| Statistik | `herausforderungen_angenommen`, `herausforderungen_bestanden` | Messgrößen; tragen **keinen** Erfolg (sonst würde die Probe zur Zählleiter) |
| Statistik | `hall_of_fame_vorschlaege` | Annahmequote der Vorschläge im Spieltest |

---

## 16. Prüfung: was wirklich gelaufen ist

Ausgeführt am 2026-11-28 mit Python 3.13, nur Standardbibliothek. Die Ergebnisse sind kopiert, nicht nacherzählt.

| Befehl | Ergebnis |
|---|---|
| `python3 tools/validate_sog.py` | `Ergebnis: 0 Fehler, 0 Warnungen, 1 Hinweise.` (Exit 0) – Hinweis: `sz_flotte` anspruchsvoll, siehe 8.1 |
| `python3 -m unittest discover -s tools -t tools -p "test_validate_sog.py"` | `Ran 66 tests … OK` |
| `python3 tools/kanon_check.py` | `IN ORDNUNG: keine Fehler gefunden.` – Kanon mit allen Vorschlagsdateien: 360 Ereignisse, 333 Statistiken |
| `python3 tools/validate_daten.py` | `IN ORDNUNG: 0 Fehler, 52 Warnungen, 3 Hinweise (27 Dateien geprueft, 2 geplante Dateien fehlen noch).` – keiner der Befunde betrifft `sog.json` oder `k8_sog.json`; die 52 Warnungen stammen aus `betrieb.json` und dem Godot-Grundgerüst und bestanden schon vorher |
| `python3 -m unittest discover -s tools -t tools` (alle Prüfer) | `Ran 1170 tests … FAILED (failures=1)` – der eine Fehlschlag ist `test_jede_landkartendatei_steht_in_04a`, siehe Abschnitt 17 Punkt 1 |

Übersicht aus dem Prüflauf: 14 Motive, 26 Mechanismen (16 neu), 11 Abendhaken, 30 Chronik-Eintragstypen, 12 Herausforderungen, 9 Szenarien, 16 Einträge „nicht gebaut“; Schaustück je Spielmonat 1.764 € = 5,5 Verkäufe Deckungsbeitrag nach V8.

### 16.1 Was `validate_sog.py` prüft

1. **Datei:** UTF-8, LF, JSON-Objekt, Kopffelder, Pflichtlisten.
2. **IDs:** Kanon-Konvention, eindeutig über die ganze Datei, keine Doppelung mit `erfolge.json` und mit dem Kanon samt allen Vorschlagsdateien.
3. **Verweise:** Motive, Mechanismen, Prüffragen, Spätspielinhalte untereinander; Ereignisse, Statistiken, Orte, Härtegrade gegen den Kanon; Startregionen gegen `welt.json`; Herkünfte gegen `privatleben.json`.
4. **Bedingungen:** `kanon_lib.pruefe_trigger` für jede Bedingung; Liste `verbotene_bedingungen`; Leistungsanteil.
5. **Erreichbarkeit:** gesperrte und verbotene Ereignisse, Obergrenze × Spieltage, Anteile, Zähler.
6. **Ethik:** Motiv, Quelle, Bewertung, `darf_das_so`, Kippgrenze (mindestens 40 Zeichen), Gegenmittel und Messgröße ab „mit Auflagen“, alle neun Prüffragen beantwortet, keine verbotene Antwort.
7. **Verbote:** fünf Pflichteinträge, Prüffrage je Eintrag, verbotene Wörter, Belohnungsarten, Abendhaken ohne Verfall und Drohung, Sammlung ohne Ertrag und ohne Wertgarantie, Szenarien sofort frei und im eigenen Spielstand, Mods nur Ausblick ohne ungekennzeichneten Bezahldienst, Hall of Fame nur mit Vorschlag.
8. **Doppelung** der Bedingungen mit K3-Erfolgen.
9. **Rechnung** der Sammlung aus ihren Größen.
10. **Chronik:** Bücher, kein Steam-Erfolg, negativ nur in der Lebenshistorie, Platzhalter gegen Ereignisparameter, gleiche Platzhalter in Deutsch und Englisch.

Die 66 Tests bauen jeden dieser Fehler einmal absichtlich ein (zum Beispiel eine Tageslogin-Bedingung, eine Beutekiste als Belohnung, einen Abendhaken mit „sonst ist er weg“, eine Sammlung mit Ertrag, einen doppelten Seed, eine Herausforderung mit derselben Bedingung wie ein K3-Erfolg) und prüfen, dass das Skript ihn findet; dazu ein Ende-zu-Ende-Test auf einer Kopie des Datenordners.

---

## 17. Offene Punkte, Widersprüche und was der Inhaber entscheiden kann

1. **Landkarte und 04a (Widerspruch in den Arbeitsregeln).** `sog.json` steht jetzt in der `LANDKARTE` von `validate_daten.py`. Der bestehende Test `test_jede_landkartendatei_steht_in_04a` verlangt, dass jede Landkartendatei auch in `docs/kapitel/04a-Datenformate.md` steht – das darf dieser Auftrag nicht ändern. **Folge: dieser eine Test schlägt fehl**, bis 04a eine Zeile für `daten/sog.json` bekommt (Vorschlag: Abschnitt 2 und ein Abschnitt 3.x „`daten/sog.json` – Sog und Meisterschaft (K8)“).
2. **Sammlung mit V8 teurer als in K3** (Abschnitt 6.1): 5,5 statt 2,6 Verkäufe Deckungsbeitrag je Schaustück und Spielmonat. Ob der Sockelsatz bleibt, entscheidet K10/K1 bei der Kalibrierung. *Standardvorschlag: Satz bleibt, die Anzeige zeigt den echten Preis; Sammeln ist ein Spätspielthema.*
3. **Winterlager-Konflikt in K1** blockiert Saisonszenarien und bestimmt die Vergleichsbasis des Vorjahresvergleichs.
4. **K6 parallel:** `pacing.json` und `k6_spielschleifen.json` sind während dieser Arbeit entstanden. Die Abendhaken sind mit K6 nicht im Einzelnen abgeglichen; K6 sollte `abendvorschau` lesen statt eine eigene Vorschauliste zu führen.
5. **Obergrenzen je Spieltag** in `erreichbarkeit` sind SCHÄTZUNG. Sie gehören nach M1 aus dem Regelkern gemessen (höchste in einem Replay erreichte Rate je Ereignis).
6. **Wochenlage als Grenzfall:** Wenn der Inhaber auch die Hervorhebung nach Kalenderwoche nicht will, fällt sie weg; die Lagen bleiben als nummerierte Liste.
7. **Messgrößen brauchen Telemetrie-Entscheidung F17.** Ohne Opt-in bleiben sie lokal und werden nur im eigenen Spieltest gelesen.
8. **Belege mit Lücken:** Der Faktor 2 bis 3 stammt aus Sekundärquellen (R8 §D.2); für persönliche Bestleistungen gegen Ranglisten gibt es keine direkte Studie (R8 §I); „Erinnerung bindet“ (Hall of Fame) ist Vorschlag ohne Primärbeleg (Belegstufe C).
9. **Nicht entschieden, nur vorbereitet:** Szenario-Editor, Workshop und offene Daten sind Ausblick. Der Wunsch nach Mehrspieler (F8) ist hier nicht berührt; soziale Zwangsmuster bleiben auch dort ausgeschlossen.

---

## 18. Bezüge

`docs/INHABER-VORGABEN.md` (V6, V8, V9) · `docs/ENTSCHEIDUNGEN-OFFEN.md` (F2, F8, F9, F10, F12, F15, F17) · R5 §5, §6, §9 · R8 §A bis §I, §N · R9 Gruppen I bis P, §5, §6 · R10 §A, §H, §I, §M, §N, §O, §Q · K2 §10 · K3 §5, §6, §7, §10, §11, §12 · K9 §11 · K10 §5.3, §6, §13 · 03 §5.4 · 04a · `daten/sog.json` · `daten/kanon_vorschlaege/k8_sog.json` · `tools/validate_sog.py` · `tools/test_validate_sog.py`
