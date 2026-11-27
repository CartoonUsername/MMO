# R5 – Sog („Suchtfaktor“) ehrlich und verantwortungsvoll gestalten

**Erstellt:** 2026-11-27. **Bearbeiter:** Claude (Recherche-Auftrag R5). **Projekt:** „Autohaus“ (Arbeitstitel), Gebrauchtwagenhändler-Simulation, Steam/PC, Godot 4, Einzelspieler zuerst.
**Bezug:** `../KONZEPT.md` (v0.1), Parallelrecherchen R1–R10 im selben Ordner. Überschneidungen mit **R8** (Psychologie der Achiever-Motivation) und **R3** (Erfolge) sind bewusst vermieden: R8 behandelt *warum* Erfolge und Fortschritt motivieren, R5 behandelt **Schleifen, Sitzungen, Kennzahlen, Ethik und Recht**.

## 0. Lesehinweise, Methode und Grenzen

**Statuskennzeichnung:** **[belegt]** = durch eine benannte Quelle gestützt (Nummer verweist auf §10). **[Primärdaten]** = von mir am 2026-11-27 selbst abgerufen und berechnet (Skript im Scratchpad). **[Vorschlag]** = Gestaltungsvorschlag von mir, nicht belegt, jederzeit änderbar. **[Schätzung]** = Zahl mit Spannweite und Begründung, nicht gemessen. **[offen]** = braucht eine Entscheidung oder eine Messung.

**Quellenstufen:** **A** = amtlich, Hersteller, Studie, Primärdaten. **B** = Fachpresse, Branchenreport, Kanzlei-/Verbandsanalyse, Lehrbuch. **C** = Blog, Forum, Wiki, Affiliate, unklare Herkunft.

**Methode.** 17 WebSearch-Anfragen auf Deutsch und Englisch (gefordert waren mindestens 12), davon 3 im Modus `extended`. Zusätzlich eigene Abrufe über die beiden erreichbaren Hosts `api.steampowered.com` und `store.steampowered.com` mit einem Python-Skript (nur Standardbibliothek).

**Was in dieser Recherche nicht gelungen ist – ausdrücklich genannt, nicht beschönigt:**

1. **Das Suchbudget der Sitzung war nach 17 Anfragen erschöpft** (gemeinsames Budget aller parallel laufenden Recherchen R1–R10). Vier geplante Anfragen konnten nicht mehr ausgeführt werden: Stardew Valley Tagesschleife, Supermarket-Simulator-Kritik, Tutorial-Informationsflut in Management-Spielen, Two Point Hospital Pacing. **Alles, was unten zu diesen vier Titeln steht, stammt entweder aus eigenen Primärdaten oder ist als [Vorschlag] gekennzeichnet.**
2. **Die Steam-Rezensions-Schnittstelle ist aus dieser Umgebung nicht nutzbar.** `store.steampowered.com/appreviews/<appid>?json=1` antwortet mit HTTP 302 auf die Shop-Startseite, mit und ohne Browser-Kennung. Die geplante Auswertung „Spielzeit zum Zeitpunkt der Rezension, negativ gegen positiv“ und die Stichwortzählung in Rezensionstexten **fallen damit komplett weg**. Das wäre der direkteste Beleg für den Stimmungsabfall gewesen (§7).
3. **Für den Kernbefund des Inhabers – Stimmungsabfall nach Minute 12 – habe ich keine Studie gefunden**, die so etwas für Simulationsspiele messen würde. §7 arbeitet deshalb mit Indizien und benennt das offen.

## 1. Kurzfassung – die wichtigsten Befunde

1. **Die beiden stärksten Motivationstheorien verlangen beide dasselbe: echte Entscheidungen, sichtbares Können, verständliche Rückmeldung.** Flow braucht Passung von Anforderung und Fähigkeit plus klare Ziele und unmittelbare Rückmeldung [Q1–Q3]; die Selbstbestimmungstheorie braucht Autonomie, Kompetenz und Verbundenheit [Q6–Q8]. Beides erreicht man mit Spielinhalt, nicht mit Belohnungstechnik.
2. **„Core Loop“ und „Compulsion Loop“ sind nicht klar getrennt – die Literatur widerspricht sich.** Es gibt keine allgemein anerkannte Definition [Q10–Q14]. Die einzige für uns brauchbare Unterscheidung ist nicht die Form der Schleife, sondern **woran der Spieler hängt**: am Inhalt oder an der Erwartung der Ausschüttung (§2.6).
3. **Der „Endowed Progress“-Effekt ist belegt und stark: 34 % gegen 19 % Einlösequote** bei einer Treuekarte mit zwei geschenkten Stempeln [Q15, A]. Er wirkt aber nur mit Begründung oder in einer anderen Währung – geschenkter Fortschritt ohne Begründung wirkte nicht.
4. **Der Zeigarnik-Effekt, auf den sich viele Design-Ratgeber berufen, hält einer Metaanalyse von 2025 über 59 Veröffentlichungen nicht stand** (kein Erinnerungsvorteil für Unterbrochenes). Robust ist dagegen der **Ovsiankina-Effekt**: Menschen nehmen unterbrochene Aufgaben wieder auf [Q17, A]. Für uns heißt das: **Wiederaufnahme unterstützen, nicht künstlich offene Schleifen erzeugen.**
5. **Bei variablen Belohnungen widersprechen sich die Quellen.** Branchenlehre und Lehrbuchpsychologie sagen „variabel wirkt stärker“ [Q20, Q22]; ein Princeton-Bericht sagt, im Spielkontext werde variabel **nicht** bevorzugt; eine MIT-Studie sagt das Gegenteil [Q21, Q23]. Die Wirkung ist also **nicht** so eindeutig, wie die Ratgeber behaupten – ein Grund weniger, das Glücksspielmuster zu kopieren.
6. **Eigene Primärdaten über zehn Vergleichsspiele zeigen zwei klar verschiedene Trichterformen** (§4.3): eine sanfte Treppe (Gas Station Simulator, Car For Sale Simulator, TCG Card Shop Simulator, PowerWash Simulator) und eine **Klippe** mit 36 bis 59 Prozentpunkten Absturz direkt nach dem ersten Erfolg (House Flipper, Two Point Hospital, Supermarket Simulator). **[Primärdaten]**
7. **Steam setzt eine harte Designgrenze: 14 Tage und 2 Stunden Spielzeit für Rückerstattungen** [Q50, A, eigener Abruf]. Die ersten zwei Stunden entscheiden über Geld und Bewertung, nicht die ersten zwanzig.
8. **Tagesbasierte Bindungskennzahlen (D1/D7/D30) taugen für ein Einzelspieler-Premium-Spiel kaum.** PC-Mittelwerte liegen bei etwa 6,5–7 % (D1), 1,1–1,8 % (D7) und 0,19–0,3 % (D30) [Q25–Q29]; die Quellen widersprechen sich bei D7. Brauchbarer sind Sitzungslänge und Spielzeit je Tag: Median rund **18 Minuten je Sitzung, 32–33 Minuten je Tag, 1,65–1,70 Sitzungen je Tag** über alle PC-Spiele [Q27].
9. **Die Taxonomie dunkler Muster (zeitlich, monetär, sozial) nach Zagal, Björk und Lewis 2013 ist der Standard** [Q31–Q33]; neuere Arbeiten ergänzen eine psychologische Kategorie. Für ein Einzelspieler-Spiel ohne Mikrotransaktionen bleiben vor allem die **zeitlichen** Muster gefährlich – und die sind genau die, die Simulationsspiele gern einbauen (§5.2).
10. **Rechtlich zieht sich die Schlinge gerade zu.** Die CPC-Leitprinzipien zu virtuellen Spielwährungen vom 21.03.2025 [Q38, A], die gemeinsame Erklärung des CPC-Netzes [Q39] und der **am 11.11.2026 vorgelegte Vorschlag für einen Digital Fairness Act** [Q42–Q44] greifen Lootboxen, Pay-to-win und „suchterzeugendes Design“ an. Unser Konzept ist davon fast nicht betroffen – weil es diese Mechaniken ohnehin nicht hat.
11. **Die USK hebt die Altersfreigabe wegen Lootboxen nicht an, weist sie aber über Deskriptoren aus** („In-Game-Käufe + zufällige Objekte“, „Erhöhte Kaufanreize“, „Glücksspielthematik“) [Q34–Q37, A]. Ein Spiel ohne diese Mechaniken bekommt diese Hinweise nicht – ein echter, nachprüfbarer Vorteil in der Kennzeichnung.
12. **Gaming Disorder ist als Kontext wichtig, aber kein Hebel für Panik:** Prävalenzschätzungen reichen von 1,96 % über 3,05 % und 6,7 % bis 12 % (Ostasien), und die Autoren selbst führen die Streuung auf Mess- und Stichprobenfehler zurück [Q45–Q48]. Verantwortungsvolles Design heißt bei uns: **keine Bestrafung für Pausen, kein Offline-Verfall, keine Termin-Mechanik** – nicht: Angst vor Spielspaß.

## 2. Grundlagen: was Menschen an einem Aufbauspiel hält

### 2.1 Flow

Flow entsteht, wenn Anforderung und Fähigkeit zusammenpassen: zu schwer macht Angst, zu leicht macht Langeweile [Q1–Q3, B]. Zum Modell gehören außerdem **klare Ziele, überschaubare Regeln und unmittelbare Rückmeldung** [Q3]. Verlässt der Spieler den Flow-Kanal, hängt die Richtung davon ab, welche Größe sich bewegt hat: steigt die Anforderung schneller als das Können, geht es zu Anspannung und Sorge; steigt das Können schneller, geht es zu Kontrolle, Entspannung und Langeweile [Q4, C].

**Einwände, die man kennen muss.** Die Passung ist in einem Spiel für ein großes Publikum kaum zu treffen, weil jeder mit anderem Vorwissen kommt [Q2]; und eine Forschungskritik (Salisbury und Tomlinson, ToDiGRA) hält Flow für kulturell gefärbt und als Erklärung für Spielbindung unvollständig [Q5, C – nur über Suchergebnis vermittelt, Volltext nicht geprüft].

**Folgerung für uns [Vorschlag].** Nicht eine Schwierigkeit bauen, sondern **skalierbare Anforderungen**: dasselbe Fahrzeug kann oberflächlich (Sichtprüfung, Bauchgefühl) oder tief (Historienvergleich, Gutachten, Preisrechnung) behandelt werden. Der Anfänger kommt durch, der Kenner findet mehr – mehrere Fähigkeitsstufen mit **einem** Inhalt, wichtig für ein Ein-Personen-Projekt.

### 2.2 Selbstbestimmungstheorie (Autonomie, Kompetenz, Verbundenheit)

Ryan, Rigby und Przybylski (2006, vier Studien) fanden, dass **erlebte Autonomie und Kompetenz** mit Spielfreude, Vorliebe und Veränderungen des Wohlbefindens zusammenhängen; alle drei Grundbedürfnisse sagten Freude und künftiges Spielen unabhängig voneinander vorher [Q6, A]. Der Überblick von 2010 verallgemeinert: Reiz **und** Wohlbefindenswirkung von Spielen beruhen auf der Befriedigung dieser Bedürfnisse [Q7, A]. **Verbundenheit** zeigte sich vor allem in Mehrspielerspielen [Q7].

Wichtig für die Ethikfrage: Spätere Arbeiten trennen **Bedürfnisbefriedigung** von **Bedürfnisfrustration**. Eine Studie fand, dass Bedürfnisbefriedigung problematisches Spielen *nicht* sinnvoll erklärt – Frustration ist ein eigenes Konstrukt [Q8, A]. **Das ist der zentrale Satz dieser Recherche:** Ein Spiel, das Bedürfnisse *erfüllt*, macht nicht automatisch abhängig. Problematisch wird es, wenn ein Spiel Bedürfnisse *erzeugt und dann vorenthält*.

**Folgerung [Vorschlag].** Autonomie: keine erzwungene Reihenfolge, Tutorial überspringbar, mehrere gültige Spielstile (ehrlich, hart, Spezialist). Kompetenz: der Spieler muss **sehen, dass er besser wird** – Schätzgenauigkeit, Verhandlungsergebnis, Reklamationsquote als sichtbare Zahlen (verbindet mit R8 §15 und R3). Verbundenheit: im Einzelspieler über wiederkehrende Kunden, Mitarbeiter mit eigener Arbeitshistorie und Stammkunden, die sich an einen erinnern.

### 2.3 Zielgradient und geschenkter Fortschritt

- **Zielgradient:** Wer sich dem Ziel näher glaubt, strengt sich mehr an [Q15, A]. In einem Café-Treueprogramm kauften Teilnehmer häufiger, je näher das Freigetränk war (Kivetz, Urminsky, Zheng 2006) [Q16, B – **nur Sekundärzusammenfassung, Originalarbeit nicht geprüft**].
- **Endowed Progress (Nunes und Drèze 2006, Feldversuch Autowäsche):** Karte mit 10 Feldern, 2 vorgestempelt, gegen Karte mit 8 Feldern, leer – beide verlangen 8 Käufe. Einlösequote über neun Monate: **34 % gegen 19 %** [Q15, A]. Der Effekt hing an der Rahmung: ohne genannten Grund trat er nur auf, wenn die Gutschrift in einer anderen Währung erfolgte.

**Folgerung [Vorschlag].** Beides ist legitim, **solange der Fortschritt echt ist**. Konkret: Der Spieler startet nicht bei null, sondern mit einem geerbten Hof, einer Lizenzstufe und einem Fahrzeug im Bestand – **mit Begründung in der Geschichte** (Erbschaft, Übernahme), nicht als Trick. Fortschrittsbalken nur für Ziele, die er auch erreichen *kann* und *will*. **Verboten [Vorschlag]:** künstlich lange Leitern (0 von 100 gewaschene Autos), bei denen der Gradient nur Zeit abschöpft – genau der Fehler des Vorbilds (R8 §11.4).

### 2.4 Offene Schleifen: Zeigarnik ist schwächer als behauptet

Die Metaanalyse von Ghibellini und Meier (2025, 59 Veröffentlichungen) fand **keinen Erinnerungsvorteil für unerledigte Aufgaben**, wohl aber eine allgemeine Tendenz, unterbrochene Aufgaben **wieder aufzunehmen** (Ovsiankina-Effekt). Der Zeigarnik-Effekt habe keine allgemeine Gültigkeit; er hänge an Umständen wie Autorität des Versuchsleiters, situativem Druck und Aufgabenbindung, die früher häufiger gegeben waren [Q17, A]. Frühere Replikationsversuche in anderen Ländern scheiterten (van Bergen 1968) [Q18, C].

**Folgerung [Vorschlag].** Keine Gestaltung auf „offene Schleifen nagen im Kopf“ bauen, sondern **Wiederaufnahme billig machen**: Der Knopf „Fortsetzen“ zeigt genau die drei offenen Dinge (Fahrzeug X wartet auf Entscheidung, Kunde Y kommt morgen, Werkstattauftrag Z fertig), damit der Wiedereinstieg nach einer Woche Pause 10 Sekunden dauert und nicht 10 Minuten. **Das ist Komfort, kein Haken.**

### 2.5 Belohnungsrhythmen: fest, variabel, und was die Daten wirklich sagen

Variable Verhältnis-Verstärkung (Belohnung nach wechselnd vielen Handlungen) gilt in der Lehrbuchpsychologie als wirksamster Teilverstärkungsplan und als besonders löschungsresistent [Q22, B]. John Hopson (Bungie) übertrug das 2001 auf Spiele; daraus stammt die Designregel „Belohnungen sollen unvorhersehbar sein“ [Q11, Q20, B].

**Die Belege sind aber uneinheitlich** [belegt, Widerspruch]:

| Quelle | Befund |
|---|---|
| Lehrbuch/Branche [Q20, Q22] | variabel wirkt stärker, Grundlage der Lootbox-Praxis |
| Princeton-Bericht 2012 [Q21, B] | variable Verhältnispläne werden **im Spielkontext möglicherweise nicht bevorzugt** |
| MIT-Studie (Kao) [Q23, B] | variable Pläne **wurden** in einem eigens gebauten Spiel bevorzugt |
| Game Developer [Q24, B] | derselbe Plan steuert Spielautomaten, Roulette, Pferderennen |

**Folgerung [Vorschlag] – unsere Regel, kurz und prüfbar:**

> **Zufall darf bestimmen, *was* kommt, nie *wie viel* eine gleiche Handlung einbringt.**

Welches Fahrzeug morgen im Inserat steht, darf zufällig sein (Seed, nachvollziehbar, siehe KONZEPT §11) – das ist Inhaltsvielfalt und erzeugt Neugier. Wie viel ein Verkauf einbringt, muss sich aus Zustand, Markt, Verhandlung und Können ergeben, **nicht aus einer Ausschüttungslotterie**. Damit fällt die ganze Glücksspielmechanik weg, ohne dass das Spiel vorhersehbar wird.

### 2.6 Core Loop und Compulsion Loop – die einzige Unterscheidung, die trägt

Die Begriffe sind in der Literatur **nicht** saubergetrennt: Wikipedia beschreibt den Compulsion Loop als eine Schleife, die gezielt auf die Erwartung einer Belohnung hin gebaut ist [Q12, C]; ein Designer schreibt, in der Branche herrsche Verwirrung über den Unterschied [Q14, C]; ein anderer sagt, ein Core Loop, der über Belohnungserwartung motiviert, **sei** ein Compulsion Loop [Q13, C]. Verteidiger halten Schleifen für einen normalen, notwendigen Bestandteil von Lernen und Wachstum [Q11, B].

**Arbeitsdefinition für dieses Projekt [Vorschlag]:**

| | Kernschleife (wollen wir) | Zwangsschleife (wollen wir nicht) |
|---|---|---|
| Worauf freut sich der Spieler? | auf die **Entscheidung** und ihr Ergebnis | auf die **Ausschüttung** |
| Was passiert bei Wiederholung? | neue Lage, neue Abwägung | gleiche Handlung, anderer Betrag |
| Was passiert beim Aufhören? | nichts geht verloren | Verfall, Strafe, verpasste Gelegenheit |
| Wie fühlt es sich hinterher an? | „Ich habe etwas gelernt/geschafft“ | „Wo ist meine Zeit hin?“ |
| Prüffrage im Playtest | „Was war deine beste Entscheidung?“ | „Weißt du noch, warum du weitergespielt hast?“ |

Die vierte Zeile ist die ehrlichste Prüfung – und sie ist messbar (§4.4).

### 2.7 Rückmeldung und „Juice“

„Game Feel“ nach Swink: Echtzeitkontrolle über virtuelle Objekte, deren Wirkung durch Politur betont wird [Q19, B]. „Juice“ ist bewusst übertriebene Rückmeldung auf Eingaben; Ziel ist, Handlungen bedeutsam wirken zu lassen [Q30, B]. Swink betont, dass **negative** Rückmeldung genauso gestaltet werden muss wie positive [Q30].

**Die Warnung ist für uns wichtiger als das Lob:** Überladene Rückmeldung macht es schwer zu erkennen, **was mechanisch wichtig ist** – manche Spiele bestehen fast nur aus Juice [Q30, B].

**Folgerung [Vorschlag].** Rückmeldungsbudget nach Bedeutung staffeln, nicht nach Gelegenheit:

| Ereignis | Rückmeldung | ausdrücklich **nicht** |
|---|---|---|
| Mangel entdeckt | Ton, Markierung am Bauteil, Eintrag im Prüfprotokoll | Konfetti |
| Kunde kippt in der Verhandlung | Körpersprache, Tonfall, Hinweistext | Zahlenschaden-Popup |
| Verkauf abgeschlossen | kurze Abrechnung, Ruf-Änderung sichtbar | Jackpot-Animation, Münzregen, Walzen |
| Tag abgeschlossen | ruhige Tagesbilanz, ein Satz Bewertung | Fanfare bei jedem Tag |
| Erfolg freigeschaltet | eine Zeile, nicht blockierend | Vollbild-Unterbrechung |

**Regel [Vorschlag]:** Keine Animation, die ein Glücksspielgerät nachahmt (Walzen, Räder, Kartenaufdeckung mit Spannungspause, „Fast gewonnen“-Darstellung). Begründung: Das ist genau die Formsprache, die Aufsichtsbehörden und die USK als Glücksspielthematik einordnen (§5.3) – und wir brauchen sie nicht.

## 3. Sitzungsdesign: anfangen, dranbleiben, aufhören dürfen

### 3.1 Natürliche Pausepunkte und „noch ein Tag“

Die Analysen zu „noch eine Runde“ bei Civilization nennen durchweg dieselben Bestandteile [Q9, Q10, C]: **jede Runde ist eine kleine abgeschlossene Schleife** mit greifbaren Zielen und neuem Inhalt; große Ziele sind in viele kleine zerlegt; und – ausdrücklich betont – **das Spiel hat ein Ende**, was ein Blogger als wesentlichen Unterschied zu endlosen Bindungsdesigns hervorhebt [Q9, C].

Gegenstimme, die wir mitnehmen: Ein Podcast nennt „one more turn“ einen psychologischen Trick und fragt, ob der Spieler dabei überhaupt Freude hat [Q10, C]. **Das ist genau unsere Prüffrage aus §2.6.**

**Die Gestaltungsaufgabe ist nicht, das Aufhören zu verhindern, sondern es an die richtige Stelle zu legen [Vorschlag]:**

| Pausepunkt | Was der Spieler mitnimmt | Umsetzung |
|---|---|---|
| nach einem Kundengespräch | Ergebnis, Ruf-Änderung | Autospeichern, Rückkehr in die Hofansicht |
| nach der Tagesabrechnung | Bilanz, Marktbericht für morgen | **ausdrückliches Angebot: „Speichern und beenden“** neben „Nächster Tag“ |
| nach einem Werkstattauftrag | fertiges Fahrzeug | Benachrichtigung, kein Zwang zum Weitermachen |
| nach einem Quest-Kapitel | Abschluss, neue Möglichkeit | Kapitelbildschirm mit klarem „bis hierher“ |

**Kernsatz [Vorschlag]:** Die Tagesabrechnung ist unser stärkster Pausepunkt – und sie muss **beide** Knöpfe gleich groß anbieten. Ein Spiel, das „Beenden“ versteckt, ist ein Spiel, das seinen Spielern misstraut.

### 3.2 Die harte Zahl: Steams Rückerstattungsfenster

Eigener Abruf der Steam-Rückerstattungsrichtlinie (deutsch, 2026-11-27) [Q50, A]:

> „Steams Rückerstattungsrichtlinien gelten für alle Spiele und Softwareanwendungen im Steam-Shop bei Käufen innerhalb von zwei Wochen nach dem Kaufdatum und bei einer Spielzeit von weniger als zwei Stunden.“

Weiter belegt: Valve erstattet grundsätzlich jeden Titel innerhalb der Frist mit weniger als zwei Stunden Spielzeit, **aus jedem Grund**; bei Early Access zählt jede Spielzeit vor Veröffentlichung auf dieses Zwei-Stunden-Limit an, die 14-Tage-Frist beginnt erst mit der Vollveröffentlichung [Q50, A].

**Folgerungen [Vorschlag], unmittelbar bauwirksam:**

1. Das Spiel muss **innerhalb von zwei Stunden** seinen eigentlichen Reiz gezeigt haben – nicht angedeutet, gezeigt. Alles, was „nach ein paar Stunden richtig gut wird“, ist für die Rückerstattungsquote wertlos.
2. Der Early-Access-Hinweis ist eine Falle für M5 (KONZEPT §15): In Early Access verbrauchen Tester das Zwei-Stunden-Fenster, bevor die 14 Tage überhaupt laufen. **Eine Demo ist deshalb der sicherere Weg zum Wunschlisten-Test als ein früher Verkauf** [Vorschlag].
3. Die Zeitgrenze liefert uns ein hartes, prüfbares Qualitätsziel für KONZEPT §10: **„Nach 90 Minuten hat der Spieler mindestens einen vollen Spieltag abgeschlossen, einen versteckten Mangel selbst gefunden, eine Verhandlung gewonnen und eine Spezialisierungsentscheidung gesehen.“**

### 3.3 Sitzungslänge als Zielgröße

KONZEPT §3 nennt Sitzungen von 30–90 Minuten. Die einzigen Vergleichswerte, die ich fand, sind branchenweite PC-Mittelwerte: **Median etwa 18 Minuten je Sitzung, 32–33 Minuten Spielzeit je Tag, 1,65–1,70 Sitzungen je Tag** [Q27, C – Zusammenfassung eines Branchenreports]. Die Berichtsautoren selbst weisen darauf hin, dass PC-Spiele in **längeren Sitzungen über weniger Tage** gespielt werden als Mobilspiele [Q25, Q27].

**Ehrliche Einordnung [Schätzung]:** Diese Zahlen mischen Free-to-Play, Mehrspieler und Premium. Für ein Einzelspieler-Aufbauspiel sind sie **kein** Ziel, sondern höchstens eine Untergrenze der Aufmerksamkeit. Mein Vorschlag: Wir planen **Mesoschleifen von 8–15 Minuten** (ein Spieltag), damit eine 18-Minuten-Sitzung einen Abschluss hat und eine 90-Minuten-Sitzung fünf bis sechs. Spannweite begründet: ein Spieltag mit drei Phasen (KONZEPT §5) und drei bis fünf Entscheidungen je Phase bei 20–60 Sekunden je Entscheidung ergibt 8–15 Minuten; kürzer wirkt die Abrechnung bedeutungslos, länger verliert die Sitzung ihren Pausepunkt.

## 4. Kennzahlen, Vergleichswerte, Messung

### 4.1 Welche Kennzahlen bei einem Einzelspieler-Premium-Spiel überhaupt taugen

| Kennzahl | Für uns brauchbar? | Begründung |
|---|---|---|
| D1/D7/D30-Bindung | **kaum** | branchenweite PC-Medianwerte 6,5–7 % / 1,1–1,8 % / 0,19–0,3 % [Q25–Q29]; tagesbasiert, für einmalig gekaufte Einzelspieler-Spiele strukturell niedrig [Q25] |
| Rückerstattungsquote | **ja, hart** | Steam-Regel 14 Tage / 2 h [Q50]; direkt geldwirksam |
| Anteil, der Tag 1 abschließt / Stunde 2 erreicht | **ja** | eigene Messung, Trichterstufen 1 und 2 |
| Median-Spielzeit bei Rezension | ja, aber **nicht abrufbar** | siehe §0 Punkt 2 |
| Erfolgs-Trichter | **ja** | öffentlich, vergleichbar, siehe §4.3 |
| Sitzungslänge, Sitzungen je Spieler | **ja** | lokal messbar, datensparsam |
| Abbruchbildschirm („wo war der letzte Blick?“) | **ja, wichtigste Diagnose** | zeigt Abbruchstellen statt nur Abbruchzeiten |

### 4.2 Vergleichswerte, mit ihren Widersprüchen

| Größe | Werte | Quellen | Bewertung |
|---|---|---|---|
| D1 PC, Median | 6,5–7 % | [Q25, Q27, Q28] | konsistent |
| D7 PC, Median | 1,1–1,3 % / 1,44 % / 1,7–1,8 % | [Q27] / [Q25] / [Q26] | **Widerspruch**, Spannweite nehmen |
| D30 PC, Median | 0,19–0,3 % | [Q25–Q27] | konsistent, sehr niedrig |
| Oberes Viertel / oberste 10 % PC D1 | 12–13 % / 21–23 % | [Q27] | Sekundärzusammenfassung |

Stichprobe: 3.582 PC-Titel (2025), **F2P und Premium gemischt** [Q25]. **Empfehlung [Vorschlag]:** Diese Werte **nicht** als Ziel in KONZEPT §10 übernehmen, sondern eigene Trichterziele setzen (§9.5) – die Branchenwerte beschreiben eine andere Spielsorte.

### 4.3 Eigene Primärdatenanalyse: Abbruchstellen im Vergleich **[Primärdaten]**

**Abruf:** 2026-11-27, `api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2`, öffentlich, ohne Schlüssel. Skript: `funnel.py` im Scratchpad. Stufe **A** (Primärdaten), Auswertung von mir.

| Spiel | appid | Erfolge | höchste Quote | Mittel | Median | ≥50 % | <10 % | größter Absturz in den Top 8 | nach Rang |
|---|---|---|---|---|---|---|---|---|---|
| Gas Station Simulator | 1149620 | 101 | 93,9 % | 48,8 | **54,6** | 52,5 % | 17,8 % | 2,7 Pkt. | 2 |
| Car For Sale Simulator | 2248760 | 57 | 88,4 % | 38,5 | **41,1** | 31,6 % | 19,3 % | 5,5 Pkt. | 2 |
| Internet Cafe Simulator 2 | 1563180 | 23 | 85,1 % | 34,6 | 34,9 | 21,7 % | 21,7 % | 16,9 Pkt. | 2 |
| PowerWash Simulator | 1290000 | 100 | 82,3 % | 33,5 | 31,8 | 30,0 % | 20,0 % | 19,6 Pkt. | 1 |
| TCG Card Shop Simulator | 3070070 | 50 | 92,7 % | 34,3 | 23,7 | 30,0 % | 24,0 % | 5,5 Pkt. | 5 |
| Car Mechanic Simulator 2021 | 1190000 | 46 | 74,3 % | 23,1 | 20,9 | 10,9 % | 32,6 % | 10,9 Pkt. | 2 |
| Stardew Valley | 413150 | 49 | 62,6 % | 21,2 | 16,4 | 6,1 % | 38,8 % | 5,9 Pkt. | 3 |
| Supermarket Simulator | 2670630 | 15 | 91,5 % | 23,9 | 14,0 | 13,3 % | 33,3 % | **57,9 Pkt.** | 2 |
| Two Point Hospital | 535930 | 61 | 94,2 % | 8,1 | 2,0 | 3,3 % | 80,3 % | **35,7 Pkt.** | 1 |
| House Flipper | 613100 | 96 | 90,0 % | 5,4 | 2,0 | 1,0 % | 86,5 % | **58,6 Pkt.** | 1 |

**Die drei lehrreichsten Einzelfälle:**

1. **Supermarket Simulator** – nur 15 Erfolge, und die Form ist brutal: `50_CHECKOUTS` 91,5 %, `100_CHECKOUTS` 87,9 %, dann `4_LICENCES` **30,0 %**, `DOOR_NAME` 26,4 %, `TAKE_LOAN` 25,7 %, bis `PURCHASED_ALL_SECTIONS` 4,7 %. Also: **Fast neun von zehn Käufern kassieren hundert Kunden ab, aber nur drei von zehn erweitern den Laden auf vier Lizenzen.** Die Wiederholungshandlung wird massenhaft gemacht, die Breite des Spiels sehen die meisten nie.
2. **Two Point Hospital** – `CURE_PATIENT` 94,2 %, dann `HOSPITAL_LEVEL_1` 58,5 %, `CURE_PATIENTS_LARGE` 35,0 %. **Mehr als ein Drittel der Käufer kommt nicht einmal durch das erste Krankenhaus.** 80,3 % aller Erfolge liegen unter 10 %.
3. **Gas Station Simulator** – der Gegenentwurf: zwölf Erfolge über 83 %, Median 54,6 %, nur 17,8 % der Erfolge unter 10 %. Die ersten Stunden sind mit vielen, dicht liegenden, erreichbaren Zielen bestückt.

**Was diese Daten belegen und was nicht – ausdrücklich:**

- **Sie belegen eine Form, keinen Zeitpunkt.** Die Schnittstelle liefert keine Zeitangabe; wann der Absturz passiert, steht hier nicht.
- **Der Nenner ist nicht dokumentiert.** Valve beschreibt nicht öffentlich, über welche Spielerschaft gerechnet wird; Besitzer, die nie gestartet haben, drücken alle Werte. **Absolutwerte sind Untergrenzen, keine Abbruchquoten.**
- **Erfolgsplatzierung verzerrt den Vergleich stark.** Stardew Valleys höchste Quote von 62,6 % heißt sehr wahrscheinlich **nicht**, dass 37 % sofort aufhören, sondern dass der erste Erfolg erst nach erheblichem Fortschritt (Geldschwelle) kommt; umgekehrt ist Gas Station Simulators schöne Treppe teilweise Erfolgsdesign, nicht Spielqualität.
- **Ein Befund bleibt trotzdem robust:** In **allen zehn** Titeln liegt der Median unter 55 %, in sechs von zehn unter 25 %. **Die Mehrheit der Käufer sieht in diesem Genre nur den Anfang** – das stärkste Argument dafür, Tiefe **nach vorn** zu ziehen statt sie für Stunde 20 aufzusparen.

### 4.4 Playtest-Methoden

- **RITE (Rapid Iterative Testing and Evaluation)**, von Medlock und Kollegen bei Microsoft Game Studios am Tutorial von *Age of Empires II* entwickelt: Änderungen werden **sofort** gemacht, sobald ein Problem erkannt und die Lösung klar ist; die Teilnehmerzahl richtet sich danach, wie viele man braucht, um die Wirkung der Behebung zu sehen [Q51, A]. Praxiswert: **4–5 Personen je Runde**, dann ändern und erneut testen [Q53, C].
- **Kleine Stichproben** sind vertretbar, weil sie schneller und billiger sind und einen Großteil der Probleme finden – aber nur einen Teil, weshalb die **Iteration** der eigentliche Wirkstoff ist [Q54, B].
- **Laut-Denken** ist etabliert, **zieht den Spieler aber aus dem Spiel** und senkt das Präsenzerleben; Alternative ist die zeitaufwendigere retrospektive Befragung. Playtests eignen sich besonders für **Erstspielererlebnis, Einstieg und Bedienbarkeit** [Q52, B].

**Testplan für unseren Fall [Vorschlag]:**

| Runde | Wer | Was gemessen wird | Methode |
|---|---|---|---|
| T1 (ab M1) | 4–5 Personen, Genre-erfahren | Verständlichkeit der Regeln ohne Grafik | Laut-Denken am Regelkern-Prototyp |
| T2 (ab M2) | 5 Personen, davon 2 genre-fremd | **Minute-für-Minute-Stimmung erste 30 min** | stilles Beobachten + Marker wie beim Inhaber, danach Interview |
| T3 (ab M2) | dieselben 5 nach Änderung | hat die Behebung gewirkt? | RITE-Wiederholung |
| T4 (ab M3) | 8–10 Personen, 2-Stunden-Sitzung | Erreicht man in 2 h die vier Meilensteine aus §3.2? | Protokoll + Fragebogen |
| T5 (ab M4) | 10+ Personen, Mehrtagestest | Wiederaufnahme nach Pause, Abbruchstellen | Tagebuch + lokale Telemetrie |

**Der Markermechanismus des Inhabers (gut / Idee / nervt mit Zeitstempel) ist methodisch brauchbar und sollte zum Standardwerkzeug werden** [Vorschlag] – er liefert genau das, was die Erfolgsdaten nicht liefern: den **Zeitpunkt**.

### 4.5 Datensparsame Telemetrie – und was das rechtlich bedeutet

**Rechtslage, soweit belegt:**

- Für das Speichern oder Auslesen von Informationen auf dem Endgerät ist nach § 25 TTDSG (inzwischen **TDDDG**) grundsätzlich eine Einwilligung nötig, Ausnahme nur bei unbedingter Erforderlichkeit; die nachgelagerte Verarbeitung richtet sich nach der DSGVO, und für die Einwilligung gelten dieselben Anforderungen wie dort [Q40, A; Q41, A].
- Analyse- und Tracking-Zwecke brauchen eine Einwilligung nach Art. 6 Abs. 1 lit. a DSGVO; **Opt-out genügt nicht** [Q40, Q41]. Datenminimierung heißt: Beschränkung auf das absolut notwendige Maß [Q49, A]. Für Minderjährige gelten besondere Regeln [Q39b, B].
- Praxisempfehlung aus der Branche: eindeutige Opt-in-Kästchen, **getrennt von den Nutzungsbedingungen** [Q41b, C – Anbieterblog, nur bedingt belastbar].

**Lücke:** Eine behördliche Orientierungshilfe speziell zu **Spiel-Telemetrie** habe ich nicht gefunden; die Orientierungshilfen der Datenschutzkonferenz (Telemedien 2021, Digitale Dienste) wurden gefunden, aber nicht im Volltext ausgewertet [Q40, Q41]. **Vor einer Veröffentlichung ist das durch eine Fachperson zu prüfen – dieses Dokument ist kein Rechtsrat.**

**Entwurf eines datensparsamen Messkonzepts [Vorschlag]:**

1. **Standard: alles lokal.** Das Spiel schreibt eine lokale Protokolldatei (`telemetry_local.jsonl`) im Spielstandordner. Kein Netzverkehr, keine Einwilligung nötig, weil keine Übermittlung stattfindet.
2. **Übermittlung nur auf ausdrückliches Opt-in**, eigener Bildschirm, getrennt von EULA/AGB, Standard **aus**, jederzeit widerrufbar, mit Vorschauknopf „Diese Datei würde gesendet“ – vollständige Transparenz statt Vertrauensanspruch.
3. **Keine Kennungen, die eine Person identifizieren.** Eine je Spielstand erzeugte Zufallsnummer, kein Steam-Konto, keine Hardware-Kennung, keine IP-Speicherung über die Übertragung hinaus, **kein Fremd-SDK**.
4. **Ereignisliste, bewusst knapp:**

| Ereignis | Felder | Warum |
|---|---|---|
| `session_begin` / `session_end` | Dauer in 5-Minuten-Klassen, Regelversion | Sitzungslänge |
| `day_closed` | Tagesnummer, Spielzeit-Klasse | Mesoschleifen-Durchsatz |
| `last_screen_before_quit` | Bildschirmname | **Abbruchstelle**, wichtigste Diagnose |
| `onboarding_step` | Schrittnummer, abgeschlossen/übersprungen | Einstiegstrichter |
| `first_defect_found` | Spielzeit-Klasse, selbst gefunden ja/nein | Kernversprechen erreicht? |
| `negotiation_result` | gewonnen/verloren/abgebrochen, Tagesnummer | Können statt Glück? |
| `hint_dismissed` | Hinweis-Kennung | holprige Pop-ups (Befund des Inhabers) |
| `settings_changed` | Schlüssel, nicht Wert | Zugänglichkeitsbedarf |

5. **Was niemals erfasst wird [Vorschlag]:** Freitexte, Spielernamen, Uhrzeiten mit Tagesbezug (nur Dauer), Standort, Geräteliste, Kaufverhalten, alles aus dem Privatleben-Strang.

## 5. Dunkle Muster, Regulierung, Plattformregeln

### 5.1 Taxonomie

Zagal, Björk und Lewis prägten 2013 den Begriff „dark game design patterns“ und sortierten sie in **zeitlich, monetär, sozial** [Q31–Q33, B]:

| Kategorie | Typische Muster | Für ein Einzelspieler-Premium-Spiel relevant? |
|---|---|---|
| **zeitlich** | Grinding, „Spielen per Termin“ (play by appointment), künstliche Wartezeiten, Streaks | **Ja – das ist unsere eigentliche Gefahr** |
| **monetär** | Pay-to-skip, Lootboxen, verschleierte Preise, Währungsmix | Nein, wenn Einmalkauf ohne Mikrotransaktionen (KONZEPT §12) |
| **sozial** | soziale Pyramide (Fortschritt durch Anwerben), Zwangs-Einladungen | Nein im Einzelspieler; **bei Mehrspieler später neu prüfen** |
| **psychologisch** (Ergänzung neuerer Arbeiten) | FOMO, erzeugte Dringlichkeit, Verlustangst | **Ja, teilweise** |

Die Kategorien überschneiden sich; alle beruhen auf psychologischer Beeinflussung [Q32]. Eine Untersuchung von neun umsatzstarken Free-to-Play-Titeln wendet dieselbe Einteilung an [Q33, B].

### 5.2 Was uns das konkret verbietet – auch ohne Mikrotransaktionen

**Das ist der wichtigste Abschnitt für unser Projekt.** Weil wir keine Mikrotransaktionen haben, fällt die ganze monetäre Spalte weg – und genau deshalb wird oft übersehen, dass die **zeitlichen** Muster in Simulationsspielen trotzdem munter verwendet werden:

| Muster | In Simulationsspielen übliche Form | Unsere Entscheidung [Vorschlag] |
|---|---|---|
| Grinding | 100 Autos waschen, 100× tanken (im Vorbild belegt: `washcar_100` 1,0 %, `gascar_100` 4,3 %, R8 §11) | **ausgeschlossen**; Mengenerfolge nur bis zu einer Stufe, die beim normalen Spielen fällt |
| Spielen per Termin | „Komm in 4 Stunden wieder, dann ist die Reparatur fertig“ in Echtzeit | **ausgeschlossen**; Werkstattzeiten laufen in **Spielzeit**, nie in Echtzeit |
| Offline-Verfall | Kunden gehen verloren, Ruf sinkt, während man nicht spielt | **ausgeschlossen** (deckt sich mit KONZEPT §6.7: kein Idle-Verdienen) |
| Streak-Bestrafung | Tagesserie reißt, Bonus verfällt | **ausgeschlossen** |
| Täglicher Anmeldebonus | „Logge dich ein für ein Gratisfahrzeug“ | **ausgeschlossen** |
| Künstliche Dringlichkeit | „Nur heute“, Countdown auf Sonderangebote in Echtzeit | **ausgeschlossen**; Fristen nur in Spielzeit und im Voraus sichtbar |
| Energie/Ausdauer-Riegel | Nur X Besichtigungen je Tag, dann warten | **nur in Spielzeit** als Ressourcenentscheidung, nie als Wartepflicht |
| Verschleierte Kosten | Mehrere Spielwährungen, Umrechnung unklar | **ausgeschlossen**; eine Währung (Euro im Spiel), Preise immer brutto sichtbar |

### 5.3 Deutschland: Jugendschutz und USK

- Die USK stuft **nicht-inhaltsbezogene Elemente wie In-Game-Käufe mit zufälligen Spielvorteilen aus rechtlichen Gründen nicht in die Altersfreigabe ein**, berücksichtigt sie aber über **Zusatzinformationen und Deskriptoren** [Q34, B; Q36, B].
- Seit 2023 führt die USK neue Logos und Hinweise auf Verpackungen, unter anderem zu Zusatzfunktionen wie Chats oder In-Game-Käufen [Q35, B].
- In der USK-Datenbank sichtbare Praxis [Q37, A]: „Enthält: In-Game-Käufe + zufällige Objekte“ (Battlemons, USK 12), „Glücksspielthematik, Erhöhte Kaufanreize“ (Heroes of History, USK 16). **„Erhöhte Kaufanreize“ und „Glücksspielthematik“ sind eigene Deskriptoren.**
- Die USK bezeichnet Deskriptoren als geeignetes Mittel, neben Inhaltsrisiken auch **Interaktionsrisiken** auszuweisen [Q34a, A].
- Eine Stellungnahme im Lobbyregister des Bundestags verweist darauf, dass für Lootboxen in Games klare jugendschutzrechtliche Vorgaben existieren [Q34b, B].

**Widerspruch, den ich nicht auflösen konnte:** Eine Meldung berichtet, die USK habe ihre Leitkriterien um „Glücksspiel“ **erweitert**, während eine andere berichtet, Glücksspiel beeinflusse die Einstufung, **Beuteboxen aber nicht** [Q34 gegen Q36]. Beide können gleichzeitig stimmen (Glücksspielthematik als *Inhalt* wirkt, Kaufmechanik als *Funktion* nicht), belegt ist diese Auflösung aber nicht. **[offen]**

**Lücke:** Den Wortlaut der JuSchG-Novelle (§§ 10b, 14 JuSchG) habe ich **nicht** geprüft. Alle Aussagen oben stammen aus USK-Seiten und Fachpresse. **[offen]**

**Folgerung [Vorschlag]:** Unser Spiel bekommt bei dieser Praxis **keinen** der problematischen Deskriptoren, weil es keine Zufallskäufe, keine erhöhten Kaufanreize und keine Glücksspieldarstellung enthält. Das ist ein konkreter, nachprüfbarer Marketingvorteil und gehört in die Steam-Seite – als Tatsache, nicht als Werbespruch. **Eine Ausnahme ist zu beachten:** Wenn wir im Spiel Auktionen mit Spannungsdarstellung bauen (Hammer, Countdown, Überbieten), ist zu prüfen, ob daraus eine „Glücksspielthematik“ im Sinne der Deskriptoren wird. Auktionen mit *Spielgeld* und *ohne Echtgeldbezug* sind nach meinem Verständnis unkritisch – **geprüft ist das nicht [offen]**.

### 5.4 EU: Verbraucherrecht, virtuelle Währungen, Digital Fairness Act

**CPC-Leitprinzipien zu virtuellen Spielwährungen, 21.03.2025** [Q38, A] – angenommen vom Netzwerk für die Zusammenarbeit im Verbraucherschutz, koordiniert von der Kommission, federführend die niederländische ACM und die norwegische Verbraucherbehörde; sie konkretisieren die UGP-Richtlinie 2005/29/EG und die Verbraucherrechte-Richtlinie 2011/83/EU. Kerninhalte: klare, transparente Preisangabe besonders beim Mischen mehrerer Währungen; **keine Paketzwänge** (selbstgewählte Beträge müssen kaufbar sein); Widerrufsrecht respektieren; verständliche Vertragsbedingungen; besondere Rücksicht auf verwundbare Gruppen, insbesondere Kinder.

**Durchsetzung:** Stakeholder-Workshop der Kommission am 03.06.2025 [Q39a, A]; koordinierte Maßnahmen gegen mehrere Unternehmen, darunter Activision Blizzard, Riot Games, Supercell und Ubisoft, und die Feststellung, dass **viele Spielefirmen trotz der Leitlinien nichts Wesentliches geändert haben** [Q39, A]. Die Prinzipien sind **nicht rechtsverbindlich** [Q38b, B].

**Digital Fairness Act (DFA).** Die Kommission hat am **11.11.2026** einen Vorschlag vorgelegt; es ist **noch kein Gesetz**, aber als Verordnung geplant und damit unmittelbar geltend [Q42, Q43, B]. Berichtete Inhalte: Verbot täuschender oder manipulativer Oberflächengestaltung mit **zehn in jedem Fall unlauteren dunklen Mustern** (z. B. Abbruch als falsche Wahl darstellen, wiederholtes Nachfragen); für **bezahlte Zufallsbelohnungen** Offenlegung der Gewinne und Wahrscheinlichkeiten plus Abschaltmöglichkeit, **Verbot für Minderjährige, ebenso Pay-to-win und Pay-to-progress**; Pflicht zur Angabe des realen Geldwerts virtueller Gegenstände [Q44, C]; Regeln gegen „suchterzeugendes Design“ mit besonderem Schutz für Minderjährige, Durchsetzung über DSA-Behörden [Q42, Q43].

**Widerspruch/Unsicherheit:** Eine Quelle nennt Bußgelder bis **6 % des Umsatzes**, beruft sich aber auf einen Leak; die Kanzleianalysen bestätigen diese Zahl nicht [Q44, C gegen Q42/Q43, B]. **Als unbestätigt behandeln.** Kanzleien erwarten harte Debatten über den Umfang der Vorschriften zu Personalisierung und suchterzeugendem Design [Q42].

**Folgerung [Vorschlag]:** Ein Einmalkauf ohne Mikrotransaktionen, ohne Zufallskäufe, ohne Spielwährung mit Echtgeldbezug ist von diesem Regelwerk praktisch nicht betroffen. **Das ist ein strategisches Argument, nicht nur ein ethisches:** Der Regulierungsaufwand, der auf Free-to-Play-Konkurrenten zukommt, trifft uns nicht. Die zehn verbotenen Oberflächenmuster sollten wir dennoch als **Checkliste für unsere eigene Menüführung** verwenden (kein versteckter Abbruch, kein mehrfaches Nachfragen, keine vorausgewählten Kästchen) – geprüft werden kann das erst, wenn die Liste im endgültigen Text steht. **[offen]**

### 5.5 Plattform: Steam und die Offenlegung von Wahrscheinlichkeiten

- **Für Steam selbst habe ich keine Dokumentation zur Offenlegungspflicht gefunden.** Die Steamworks-Dokumentation liegt auf `partner.steamgames.com` und ist aus dieser Umgebung nicht erreichbar. **[offen]**
- Andere Plattformen haben solche Regeln: Microsoft (Xbox und Windows-PC, ab 01.01.2020) [Q55, A], Apple, Google Play, Nintendo (ab 13.05.2020), Sony (ab 01.10.2020 veröffentlichte Titel) [Q56, B]. Videogames Europe hat eine Selbstverpflichtung zur Transparenz [Q57, B] – eine Untersuchung fand jedoch **schlechte Einhaltung** der britischen Selbstregulierung [Q58, B; Q59, B].

**Folgerung [Vorschlag]:** Da wir keine bezahlten Zufallsgegenstände haben, betrifft uns das nicht. **Dennoch übernehmen wir das Prinzip freiwillig für Spielinhalte:** Wo das Spiel Wahrscheinlichkeiten verwendet (Mangelhäufigkeit je Baujahr, Kundenandrang, Marktschwankung), wird sie **im Spiel nachlesbar** gemacht – im Marktbericht und im Datenblatt. Begründung: Das stärkt genau die Kompetenzerfahrung, die nach §2.2 trägt, und nimmt dem Spiel den Verdacht, zu würfeln.

### 5.6 Steam-Rückerstattung als Verbraucherrecht

Siehe §3.2 und [Q50, A]. Zusätzlich belegt: In einigen Ländern haben Verbraucher ein **zusätzliches** Recht auf Rückerstattung, falls das Spiel fehlerhaft ist [Q50]. Für uns heißt das: Die Qualitätsziele aus KONZEPT §10 (Stabilität, keine Spielstandverluste, vollständige Lokalisierung) sind nicht nur Anspruch, sondern **Gewährleistungsrisiko**.

## 6. Die Grenze: starker gesunder Sog gegen schädliche Bindung

### 6.1 Gaming Disorder als Kontext

Die ICD-11 führt „gaming disorder“ unter den Verhaltenssüchten; zur Abgrenzung gehört ausdrücklich eine **Funktionsbeeinträchtigung** durch das Spielen [Q47, A]. Eine Delphi-Expertenstudie kam zu dem Ergebnis, die Leitlinien erlaubten eine klinisch gültige Diagnose, **ohne gesundes Spielen zu pathologisieren** [Q47].

**Prävalenz – die Zahlen widersprechen sich erheblich** [belegt, Widerspruch]:

| Quelle | Schätzung | Anmerkung |
|---|---|---|
| Metaanalyse 2021 [Q45, A] | **3,05 %**, bereinigt **1,96 %** | Autoren: Werte durch Mess- und Stichprobenmethoden **aufgebläht** |
| Metaanalyse 2024, 17 Studien [Q46, A] | **6,7 %** (95 % KI 5,7–7,7) | wenige Studien auf ICD-11-Basis; Erhebungsinstrument beeinflusst die Quote stärker als das Kriterium [Q46b, B] |
| Metaanalyse Ostasien [Q48, B] | **12 %** | Regionalunterschied |

**Ehrliche Einordnung [Schätzung]:** Die wahrscheinlichste Spannweite für eine europäische Allgemeinbevölkerung liegt bei **1–4 %**, mit großer Unsicherheit; Begründung: die methodisch strengste Bereinigung ergibt 1,96 %, die höheren Werte stammen aus Erhebungen mit laxerer Stichprobenziehung oder anderer Region. **Ich habe die stärkste kritische Literatur (etwa Przybylski, Ferguson) nicht erreicht – dieser Punkt ist unvollständig. [offen]**

### 6.2 Unterscheidungsmerkmale

Aus §2.2 (Befriedigung gegen Frustration [Q8]), §2.6 und der Dark-Pattern-Literatur [Q31–Q33] abgeleitet **[Vorschlag, auf belegter Grundlage]**:

| Merkmal | Gesunder Sog | Schädliche Bindung |
|---|---|---|
| Woher kommt der Antrieb? | Neugier, Meisterschaft, Geschichte | Angst etwas zu verlieren oder zu verpassen |
| Was passiert beim Aufhören? | Nichts; man nimmt etwas mit | Verfall, Strafe, Reue |
| Was erzeugt der Fortschritt? | Können und neue Möglichkeiten | neue Pflichten |
| Wie fühlt sich eine Stunde an? | kurz, weil dicht | lang, weil leer |
| Verhältnis Entscheidung zu Handgriff | viele Entscheidungen, wenige Handgriffe | wenige Entscheidungen, viele Handgriffe |
| Was sagt der Spieler danach? | „Ich habe X geschafft“ | „Ich habe X Stunden gespielt“ |
| Wer bestimmt das Tempo? | der Spieler | die Uhr des Spiels |
| Bedürfnislage | Bedürfnisse werden erfüllt [Q6, Q7] | Bedürfnisse werden erzeugt und vorenthalten [Q8] |

**Die letzte Zeile ist die Prüfnorm.** Alles, was ein Bedürfnis weckt, um es dann gegen Zeit oder Geld herauszugeben, ist für dieses Projekt ausgeschlossen.

### 6.3 Maßnahmen für verantwortungsvolles Design [Vorschlag]

| Maßnahme | Umsetzung | Standard |
|---|---|---|
| Pausehinweis | dezente Zeile nach 90 Minuten Spielzeit, nicht blockierend, kein Belohnungsbezug, abschaltbar | **an** |
| Keine Bestrafung für Pausen | kein Verfall, keine Serien, keine verpassten Ereignisse in Echtzeit | fest |
| Kein Offline-Fortschritt | Spielzeit läuft nur, wenn gespielt wird | fest (deckt KONZEPT §6.7) |
| Jederzeit speichern und beenden | Autospeichern an jedem Pausepunkt, „Speichern und beenden“ gleichwertig neben „Weiter“ | fest |
| Sitzungsübersicht | auf Wunsch: „Du hast heute 2 h 10 min gespielt, 3 Tage abgeschlossen“ – rein informativ, keine Wertung | **aus**, einschaltbar |
| Elterneinstellungen | Zeitfenster und Hinweise lokal einstellbar, ohne Konto | später [offen] |
| Keine Echtgeld-Kopplung | Einmalkauf, keine Mikrotransaktionen (KONZEPT §12) | fest |
| Zeitanzeige im Spiel | Spielzeit und Uhrzeit optional einblendbar | **aus**, einschaltbar |

**Ehrliche Grenze:** Ich habe **keine** Rechtspflicht zu Pausehinweisen für ein Offline-Einzelspieler-Spiel in Deutschland gefunden. Die Maßnahme ist ein freiwilliger Vorschlag, nicht eine Vorgabe. **[offen]**

## 7. Der Stimmungsabfall nach 10 bis 15 Minuten

### 7.1 Was vorliegt

Aus den Aufnahmen des Inhabers zu *Car For Sale Simulator* (bestätigte Primärbeobachtung, 28 Marker in 17:46 min): **3× gut, 15× Idee, 10× nervt; die Stimmung kippt nach Minute 12, 7 von 10 „nervt“-Markern liegen danach.** Ursachen sind **nicht** erklärt. Begleitbefunde: Ruckeln, gemischtsprachige Menüs, starke Bewegungsunschärfe, holprige Hinweis-Pop-ups.

### 7.2 Was die Literatur dazu hergibt – und was nicht

**Ich habe keine Studie gefunden, die einen Stimmungsabfall nach 10 bis 15 Minuten in Simulationsspielen messen würde.** Die dafür geplanten Suchanfragen konnten wegen des erschöpften Budgets nicht ausgeführt werden (§0). **Das ist eine echte Lücke dieses Dokuments und darf nicht durch Plausibilität ersetzt werden.**

Was ich stattdessen anbieten kann, sind **vier indirekte Belege**:

1. **Steams Zwei-Stunden-Grenze** [Q50, A] zeigt, wo die Branche selbst die Entscheidungszone sieht: in den ersten zwei Stunden, nicht in den ersten zwanzig Minuten.
2. **Der Trichterbefund** aus §4.3 **[Primärdaten]**: In allen zehn Vergleichstiteln liegt der Median der Erfolgsquoten unter 55 %; in drei Titeln bricht die Quote direkt nach dem ersten Erfolg um 36 bis 59 Punkte ein. Käufer verlassen dieses Genre **früh und in Massen** – den Zeitpunkt belegt das nicht.
3. **Flow-Theorie** [Q1–Q3]: Nach Minute 10 ist die Bedienung gelernt, die Tiefe aber noch nicht sichtbar – genau die Stelle, an der entweder das Können die Anforderung überholt (Langeweile) oder Informationsflut das Können überholt (Überforderung). **Theoretisch passend, empirisch hier nicht belegt.** Dazu passt die Juice-Kritik: Zuviel Rückmeldung verdeckt, was mechanisch wichtig ist [Q30, B] – bei holprigen Pop-ups und starker Bewegungsunschärfe ein naheliegender Mechanismus.

### 7.3 Fünf Hypothesen, jeweils mit Prüfung und Gegenmittel

Alle fünf sind **[Vorschlag]**, nicht belegt. Die Prüfspalte ist der eigentliche Wert dieser Tabelle: Jede Hypothese ist mit den Markern des Inhabers oder einem T2-Playtest (§4.4) entscheidbar.

| Nr | Hypothese zur Ursache des Kippens | So prüft man sie | Gegenmittel im eigenen Spiel |
|---|---|---|---|
| H1 | **Wiederholung ohne neue Entscheidung:** Nach dem zweiten, dritten Fahrzeug wiederholt sich der Ablauf ohne neue Abwägung | Marker des Inhabers den Spielhandlungen zuordnen; zählen, wie viele *verschiedene* Entscheidungsarten in Minute 0–15 vorkamen | In Minute 10–15 **eine neue Entscheidungsart** einführen (erster lügender Kunde, erste Historienlücke), nicht ein neues Fahrzeug |
| H2 | **Informationsflut:** Zu viele Werte, Hinweise, Pop-ups gleichzeitig | T2-Playtest: Teilnehmer nach Minute 12 fragen, welche drei Zahlen sie nennen können | Werte gestaffelt freischalten; jedes Pop-up muss eine Entscheidung auslösen, sonst entfällt es |
| H3 | **Verzögerungen:** Fahren, Laden, Warten, Menüwechsel zwischen den interessanten Momenten | Leerlaufzeit messen: Anteil der Sekunden ohne Entscheidung in Minute 0–15 | Verwaltungsansicht (KONZEPT §4 Variante A); Ziel **[Vorschlag]: höchstens 25 % Leerlauf** in den ersten 15 Minuten |
| H4 | **Technik:** Ruckeln, Unschärfe, Sprachmischung ermüden, unabhängig vom Spielinhalt | Marker mit Bildrate-Protokoll überlagern | Qualitätsziele KONZEPT §10; Bewegungsunschärfe standardmäßig aus; Lokalisierungstest in der Testpipeline |
| H5 | **Fehlendes Ziel:** Nach dem Einstieg ist unklar, worauf man hinarbeitet | T2: nach Minute 12 fragen „Was ist dein nächstes Ziel?“ – wer nicht antworten kann, hat keines | Nach dem ersten abgeschlossenen Tag ein **sichtbares Mittelfristziel** setzen (erste Spezialisierung, erstes Quest-Kapitel) |

**Mein Verdacht in Rangfolge [Schätzung, unbelegt]:** H1 und H3 zusammen erklären das meiste, weil beide direkt aus der Bauweise der Vorbilder folgen (offene Welt mit Fahrzeit, gleichförmige Fahrzeugabfolge); H4 verstärkt es. **Entschieden wird das durch die Erklärung der Marker durch den Inhaber – diese Information fehlt und kann nicht erraten werden.**

### 7.4 Was dafür gemessen werden muss

| Messung | Wann | Wer |
|---|---|---|
| Marker des Inhabers mit Zeitstempel erklären (10 „nervt“ einzeln) | sofort möglich, **blockiert H1–H5** | Inhaber |
| Leerlaufanteil der ersten 15 Minuten im Vorbild | aus vorhandener Aufnahme auszählbar | Analyse |
| Anzahl verschiedener Entscheidungsarten in Minute 0–15 im Vorbild | aus vorhandener Aufnahme | Analyse |
| Gleiche zwei Messungen am eigenen Prototyp | ab M2 | T2-Playtest |

## 8. Widersprüche zwischen den Quellen – ausdrücklich benannt

| Nr | Widerspruch | Quellen | Umgang |
|---|---|---|---|
| W1 | Flow erklärt Spielbindung / Flow ist kulturell gefärbt und unvollständig | [Q1–Q3] gegen [Q5] | Flow als Werkzeug nutzen, nicht als Beweis |
| W2 | Core Loop und Compulsion Loop sind verschieden / sind dasselbe, wenn belohnungsgetrieben | [Q12] gegen [Q13], [Q14] | eigene Arbeitsdefinition §2.6 |
| W3 | Variable Belohnung wirkt stärker / wird im Spiel nicht bevorzugt / wird bevorzugt | [Q20], [Q22] gegen [Q21] gegen [Q23] | Regel „Zufall nur beim Inhalt“ §2.5 |
| W4 | Zeigarnik-Effekt als Designgrundlage / kein Erinnerungsvorteil in 59 Veröffentlichungen | Ratgeberliteratur gegen [Q17] | nur Ovsiankina (Wiederaufnahme) nutzen |
| W5 | D7-Bindung PC: 1,1–1,3 % / 1,44 % / 1,7–1,8 % | [Q27] gegen [Q25] gegen [Q26] | als Spannweite führen, nicht als Ziel |
| W6 | Gaming-Disorder-Prävalenz 1,96 % / 3,05 % / 6,7 % / 12 % | [Q45] gegen [Q46] gegen [Q48] | Spannweite 1–4 % für Europa [Schätzung] |
| W7 | USK: Glücksspiel in den Leitkriterien / Beuteboxen beeinflussen die Einstufung nicht | [Q34] gegen [Q36] | Auflösung vermutet, **nicht belegt** [offen] |
| W8 | DFA-Bußgelder bis 6 % des Umsatzes | [Q44, C] gegen [Q42], [Q43] (keine Bestätigung) | als unbestätigt behandeln |
| W9 | Erfolgsquoten als Abbruchmaß / Erfolgsplatzierung verzerrt sie | eigene Analyse §4.3 | nur Formvergleich, keine Absolutaussage |

## 9. Folgerungen für das Spiel

### 9.1 Schleifen auf drei Ebenen [Vorschlag]

| Ebene | Dauer | Inhalt | Abschluss/Pausepunkt | Was sie erfüllen soll |
|---|---|---|---|---|
| **Mikro** | 10–90 s | Bauteil prüfen; ein Verhandlungszug; ein Preisschild setzen; ein Werkstattauftrag erteilen | Ergebnis sofort sichtbar | Kompetenz, Rückmeldung (§2.2, §2.7) |
| **Meso** | 8–15 min | **ein Spieltag**: Markt → Hof/Werkstatt → Abrechnung (KONZEPT §5) | Tagesabrechnung mit „Speichern und beenden“ | Flow-Kanal, Sitzungsstruktur (§3.1, §3.3) |
| **Makro** | 1–5 h | Woche/Monat: Spezialisierung, Lizenz, Mitarbeiter, Standort, Quest-Kapitel | Kapitelbildschirm | Autonomie, Zielgradient (§2.3) |
| **Meta** | 10–40 h+ | Meisterschaft: Schätzgenauigkeit, Ruf, Sammlung, Szenarien, Wochenherausforderung mit festem Startwert | eigene Ziele | Meisterschaft ohne Grind (§6.2) |

**Entscheidend ist die Verzahnung [Vorschlag]:** Jede Mikroentscheidung muss in der Mesoschleife sichtbar werden (Tagesbilanz), jede Mesoschleife in der Makroschleife (Ruf, Kapital, Ruf-Stufen), jede Makroschleife in der Metaschleife (neue Möglichkeiten, nicht neue Zahlen). Wo eine Ebene nicht in die nächste einzahlt, entsteht die Leerlauf-Wiederholung aus H1.

### 9.2 Pacing-Plan nach Spielzeit [Vorschlag]

| Zeitfenster | Was spätestens passiert ist | Welches Bedürfnis bedient wird | Prüfbares Kriterium |
|---|---|---|---|
| 0:00–0:02 | Erste echte Entscheidung getroffen, kein Logo-Wall, kein Textblock | Autonomie | Zeit bis zur ersten Spielereingabe < 60 s |
| 0:02–0:12 | Erstes Fahrzeug gekauft; **ein sichtbarer Mangel selbst entdeckt** | Kompetenz | ≥ 80 % der Tester finden ihn ohne Hilfe |
| **0:12–0:15** | **Eine neue Entscheidungsart**, nicht eine Wiederholung: erster Kunde, der etwas verschweigt, oder erste Historienlücke | Neugier, gegen H1 | Tester kann in Min. 15 ein Ziel nennen |
| 0:15–0:45 | Erster Spieltag abgeschlossen, erste Abrechnung, erster bedeutungsvoller Erfolg, erstes Pausepunkt-Angebot | Abschluss | Anteil, der Tag 1 abschließt, ≥ 70 % |
| 0:45–2:00 | Werkstatttiefe, erste Nebenquest, erste Ruf-Folge, Spezialisierung sichtbar; **Kernversprechen vollständig gezeigt** | Flow, Rückerstattungsfenster (§3.2) | alle vier Meilensteine aus §3.2 erreicht |
| 2–10 h | Spezialisierung gewählt, erster Mitarbeiter, Hauptquest Kapitel 1–2, erster Marktzyklus erlebt | Autonomie, Makroschleife | Spieler kann seine Strategie in einem Satz sagen |
| 10–40 h | Standortwechsel, Zertifikate, Betrugsfälle als Gegner, Privatleben-Strang (R4) | Meisterschaft | Schätzgenauigkeit messbar gestiegen |
| 40 h+ | Szenarien, Wochenherausforderung mit festem Startwert, eigene Ziele; **kein Zwang zum Weiterspielen** | Selbstgesetzte Ziele | kein Inhalt, der nur Zeit kostet |

**Die kritische Zeile ist 0:12–0:15.** Sie ist direkt aus dem Befund des Inhabers abgeleitet und der einzige Ort, an dem dieses Dokument seine Beobachtung in eine Bauvorschrift übersetzt.

### 9.3 Zugelassene Techniken [Vorschlag]

| Technik | Wie wir sie verwenden | Grenze |
|---|---|---|
| Zielgradient, Fortschrittsbalken | nur für erreichbare, selbst gewählte Ziele | keine Leitern über 25 Wiederholungen |
| Endowed Progress | **einmal** beim Start, mit Begründung in der Geschichte (geerbter Hof) | nie später, nie ohne Begründung |
| Ovsiankina/Wiederaufnahme | „Fortsetzen“ zeigt die drei offenen Dinge | kein Druck, keine Frist |
| Offene Spannung | Marktbericht für morgen am Abend | **immer mit gleichwertigem „Beenden“** |
| Feste Belohnungen | Können und Entscheidung bestimmen den Ertrag | immer vorhersagbar erklärbar |
| Zufall | **nur beim Inhalt** (welches Fahrzeug, welcher Kunde), über Seed nachvollziehbar | nie bei der Ertragshöhe gleicher Handlung |
| Juice | gestaffelt nach Bedeutung (§2.7) | keine Glücksspiel-Formsprache |
| Erfolge | siehe R3; Können statt Menge | keine 100er-Leitern |
| Wochenherausforderung | fester Startwert für alle, Rangliste ohne Bezahlvorteil (KONZEPT §6.8) | keine Echtzeit-Frist mit Verlust |
| Schwierigkeitsskalierung | derselbe Inhalt, mehrere Tiefen (§2.1) | keine Zahlenaufblähung |

### 9.4 Ausdrücklich ausgeschlossene Techniken [Vorschlag, bindend bis der Inhaber widerspricht]

1. Lootboxen, Zufallskisten, bezahlte Zufallsgegenstände jeder Art; Echtgeld-Mikrotransaktionen, Pay-to-skip, Pay-to-win, Pay-to-progress.
2. Mehrere Spielwährungen oder Währungspakete mit verschleiertem Wert.
3. Täglicher Anmeldebonus, Tagesserien, Streak-Verlust, **Bestrafung für Pausen in jeder Form**.
4. Echtzeit-Wartezeiten, Energie-Riegel, „Komm später wieder“, Termin-Mechanik.
5. Offline-Fortschritt **und** Offline-Verfall (beides).
6. Zeitlich begrenzte Angebote mit Echtzeituhr, FOMO-Ereignisse.
7. Mengen-Erfolge über 25 Wiederholungen; Zählleitern als Hauptinhalt des Erfolgssystems.
8. Glücksspiel-Formsprache in der Darstellung (Walzen, Räder, Fast-Gewonnen-Effekte, Spannungspausen beim Aufdecken).
9. Dunkle Oberflächenmuster: vorausgewählte Kästchen, versteckter Abbruch, mehrfaches Nachfragen, „Beenden“ kleiner als „Weiter“.
10. Telemetrie ohne ausdrückliches, getrenntes Opt-in; Fremd-SDK; personenbezogene Kennungen.
11. Soziale Zwangsmuster (Fortschritt durch Anwerben) – auch später im Mehrspieler nicht.

### 9.5 Prüfbare Ziele für KONZEPT §10 [Vorschlag]

| Ziel | Messung | Zielwert [Platzhalter] |
|---|---|---|
| Schneller Einstieg | Zeit bis erste Spielereingabe | < 60 s |
| Kernversprechen früh | Anteil Tester, der in 15 min selbst einen Mangel findet | ≥ 80 % |
| Mesoschleife passt | Dauer eines Spieltags | 8–15 min |
| Wenig Leerlauf | Anteil Sekunden ohne Entscheidung, erste 15 min | ≤ 25 % |
| Rückerstattungsfenster bedient | vier Meilensteine in 2 h erreicht (§3.2) | 100 % der Tester |
| Aufhören erlaubt | Pausepunkte mit gleichwertigem „Beenden“ | jeder Tagesabschluss |
| Wiedereinstieg leicht | Zeit bis zur ersten Entscheidung nach Pause | < 30 s |
| Keine Zeitabschöpfung | Erfolge, die reine Mengenschwellen > 25 sind | 0 |
| Datensparsamkeit | Felder in der Telemetrie, Standard ohne Übermittlung | wie §4.5, Opt-in aus |

### 9.6 Nächste Schritte, die aus R5 folgen

1. **Blockierend:** Der Inhaber erklärt seine 10 „nervt“-Marker. Ohne diese Zuordnung bleibt §7 Hypothese. **[offen]**
2. Entscheidung über den Pausehinweis (Standard an/aus) und die Sitzungsübersicht. **[offen]**
3. Leerlaufanteil und Entscheidungsvielfalt der ersten 15 Minuten aus der vorhandenen Aufnahme des Vorbilds auszählen – das geht ohne neue Recherche.
4. Die Ausschlussliste §9.4 als Abschnitt in `KONZEPT.md` aufnehmen, damit sie bei späteren Erweiterungen (Mehrspieler, DLC) gilt.
5. Vor Veröffentlichung: Datenschutz und USK-Einstufung durch eine Fachperson prüfen lassen (dieses Dokument ist kein Rechtsrat).
6. Wenn Suchbudget wieder verfügbar: die vier fehlenden Anfragen aus §0 nachholen, besonders zum Stimmungsabfall und zu Supermarket Simulator.

## 10. Quellentabelle

| Nr | Titel / URL | Datum | Stufe | Was sie belegt |
|---|---|---|---|---|
| Q1 | Chen, *Flow in Games*, CACM – https://khoury.northeastern.edu/~lieber/courses/csu670/f08/materials/p31-chen-flow-in-games.pdf | 2007 | B | Flow-Modell für Spiele, Passung Anforderung/Fähigkeit |
| Q2 | *Flow in games and everything else*, CACM – https://cacmb4.acm.org/magazines/2007/4/5692-flow-in-games-and-everything-else/fulltext | 2007 | B | Passung wird mit wachsendem Publikum schwerer |
| Q3 | *The Psychological State of "Flow" and Game Design*, Game Developer – https://www.gamedeveloper.com/design/the-psychological-state-of-quot-flow-quot-and-game-design | o. D. | B | Flow-Komponenten: klare Ziele, unmittelbare Rückmeldung |
| Q4 | *On Flow and Flow Control*, Mediadesign – https://www.mediadesign.de/de/news/2017/flow-and-flow-control-how-design-games-player-growth-replay-value-and-great-gaming | 2017 | C | Austrittsrichtungen aus dem Flow-Kanal; Hinweis auf empirische Schwächen |
| Q5 | Salisbury & Tomlinson (ToDiGRA), vermittelt über https://www.tuni.fi/playlab/?p=4441 | o. D. | C | Kritik: Flow setzt kulturelle Wertvorstellungen voraus. **Volltext nicht geprüft** |
| Q6 | Ryan, Rigby, Przybylski, *The Motivational Pull of Video Games*, Motivation and Emotion – https://link.springer.com/content/pdf/10.1007%2Fs11031-006-9051-8.pdf | 2006 | A | Autonomie und Kompetenz hängen mit Freude und Wohlbefinden zusammen |
| Q7 | Przybylski, Rigby, Ryan, Review of General Psychology – https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf | 2010 | A | Motivationsmodell; Verbundenheit vor allem im Mehrspieler |
| Q8 | Mills, Mettler, Heath, *Exploring the Pull and Push Underlying Problem Video Game Use* – https://carleton.ca/goallab/wp-content/uploads/Exploring-the-Pull-and-Push-Underlying-Problem-Video-Game-Use_-A-Self-Determination-Theory-Approach.pdf | 2017 | A | Bedürfnisbefriedigung erklärt problematisches Spielen nicht; Frustration ist eigenes Konstrukt |
| Q9 | *One More Turn*, mssv.net – https://mssv.net/2010/08/16/one-more-turn | 2010-08-16 | C | Jede Runde als kleine abgeschlossene Schleife; Spiel hat ein Ende |
| Q10 | *Aftermath Hours: Civilization VII, One More Turn* – https://aftermath.site/aftermath-hours-podcast-civilization-vii-one-more-turn | o. D. | C | Gegenstimme: „one more turn“ als psychologischer Trick |
| Q11 | *The compulsion loop explained*, GameAnalytics – https://www.gameanalytics.com/blog/the-compulsion-loop-explained | o. D. | B | Hopson 2001 als Ursprung; Schleifen als normaler Bestandteil |
| Q12 | *Compulsion loop*, Wikipedia – https://en.wikipedia.org/wiki/Compulsion_loop | o. D. | C | Compulsion Loop als auf Belohnungserwartung gebaute Schleife |
| Q13 | *Core game loop*, Skeleton Code Machine – https://www.skeletoncodemachine.com/p/core-game-loop | o. D. | C | Core Loop = Compulsion Loop, wenn belohnungsgetrieben |
| Q14 | *Core loops in gameplay*, gamedesignskills – https://gamedesignskills.com/game-design/core-loops-in-gameplay/ | o. D. | C | Begriffsverwirrung in der Branche |
| Q15 | Nunes & Drèze, *The Endowed Progress Effect* – https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf | 2006 | A | 34 % gegen 19 % Einlösequote; Wirkung nur mit Begründung/anderer Währung |
| Q16 | Knowledge at Wharton zu Treueprogrammen – https://knowledge.wharton.upenn.edu/podcast/knowledge-at-wharton-podcast/the-lowdown-on-customer-loyalty-programs-which-are-the-most-effective-and-why/ | o. D. | B | Zielgradient im Café-Programm (Kivetz u. a.). **Original nicht geprüft** |
| Q17 | Ghibellini & Meier, Metaanalyse Zeigarnik/Ovsiankina, Humanit Soc Sci Commun – https://ideas.repec.org/a/pal/palcom/v12y2025i1d10.1057_s41599-025-05000-w.html | 2025 | A | Kein Erinnerungsvorteil für Unerledigtes; Wiederaufnahme robust; 59 Veröffentlichungen |
| Q18 | *Zeigarnik effect*, Wikiwand – https://www.wikiwand.com/en/articles/Zeigarnik_effect | o. D. | C | Gescheiterte Replikationen (van Bergen 1968) |
| Q19 | Swink, *Game Feel: The Secret Ingredient* – https://GamaSutra.com/design/game-feel-the-secret-ingredient | o. D. | B | Definition Game Feel. **URL evtl. nicht mehr erreichbar** |
| Q20 | *The Psychology of Choice*, Game Developer – https://gamedeveloper.com/design/the-psychology-of-choice | o. D. | B | Hopsons Übertragung der Verstärkungspläne auf Spiele |
| Q21 | Princeton Tech Report 931 – https://www.cs.princeton.edu/techreports/2012/931.pdf | 2012 | B | Variable Verhältnispläne im Spiel **nicht** zwingend bevorzugt |
| Q22 | *Reinforcement schedules*, UCF Pressbooks – https://pressbooks.online.ucf.edu/lumenpsychology/chapter/reading-reinforcement-schedules/ | o. D. | B | Variabel = wirksamster, löschungsresistenter Plan |
| Q23 | Kao, *Reward preference* (MIT) – https://people.csail.mit.edu/dkao/pdf/kao2012rewardpreference.pdf | 2012 | B | Variable Pläne **wurden** bevorzugt – Widerspruch zu Q21 |
| Q24 | *Compulsion*, Game Developer – https://gamedeveloper.com/design/compulsion | o. D. | B | Gleicher Verstärkungsplan bei Spielautomaten und Roulette |
| Q25 | GameAnalytics, *2026 Mobile & PC Gaming Benchmarks* – https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks | 2026-01 | B | PC-Bindungswerte; 3.582 PC-Titel; PC wird in längeren Sitzungen gespielt |
| Q26 | InvestGame-Kopie desselben Reports – https://investgame.net/wp-content/uploads/2026/01/2026-01-27-2026-mobile-pc-benchmarks_compressed.pdf | 2026-01-27 | B | D7 ca. 1,7–1,8 %, D30 ca. 0,3 % (abweichend) |
| Q27 | *How to measure game retention*, gamestats.ai – https://gamestats.ai/blog/how-to-measure-game-retention | o. D. | C | 18 min je Sitzung, 32–33 min je Tag, 1,65–1,70 Sitzungen; Perzentile |
| Q28 | GameAnalytics Benchmarks Hub – https://www.gameanalytics.com/benchmarks-hub | o. D. | B | PC D1 ca. 6,5 % als normal |
| Q29 | Playio, *D1/D7/D30 Retention Benchmarks 2026* – https://blog.playio.co/d1-d7-d30-retention-benchmarks-2026 | 2026 | C | Sekundärzusammenfassung der Perzentile |
| Q30 | Pichlmair & Johansen, *Designing Game Feel: A Survey* – https://arxiv.org/pdf/2011.09201 | 2020 | B | Juice-Definition; Warnung: Juice verdeckt mechanische Bedeutung |
| Q31 | *Level Up or Game Over: Dark Patterns in Mobile Games* – https://arxiv.org/pdf/2412.05039 | 2024-12 | B | Zagal-Taxonomie; vierte, psychologische Kategorie |
| Q32 | DiGRA 2020 Paper 189 – https://eprints.whiterose.ac.uk/156460/1/DiGRA_2020_paper_189.pdf | 2020 | B | Überschneidung der Kategorien; psychologische Beeinflussung als Kern |
| Q33 | *Designing for Monetization: A Taxonomy of Dark Patterns in Top-Grossing GaaS Games*, deceptive.design – https://deceptive.design/articles/designing-for-monetization-a-taxonomy-of-dark-patterns-in-top-grossing-gaas-video-games | o. D. | B | Anwendung der Einteilung auf neun Titel |
| Q34 | *USK erweitert Leitkriterien um „Glücksspiel“*, TechRadar – https://global.techradar.com/de-de/news/usk-erweitert-leitkriterien-um-glucksspiel | o. D. | B | Nicht-inhaltsbezogene Elemente nicht in der Einstufung, aber als Zusatzinfo/Deskriptor |
| Q34a | *The USK Age Ratings* – https://usk.de/en/the-usk-age-ratings/ | o. D. | A | Deskriptoren für Inhalts- **und** Interaktionsrisiken |
| Q34b | Stellungnahme im Lobbyregister des Bundestags – https://www.lobbyregister.bundestag.de/media/81/28/352306/Stellungnahme-Gutachten-SG2409110005.pdf | 2024 | B | Es existieren jugendschutzrechtliche Vorgaben für Lootboxen |
| Q35 | *USK: ab 2023 neue Logos und Hinweise*, PCWelt – https://www.pcwelt.de/article/1435318/usk-ab-2023-neue-logos-und-hinweise-auf-spiele-verpackungen.html | 2023 | B | Hinweise zu Chats und In-Game-Käufen ohne Einfluss auf die Freigabe |
| Q36 | *USK: Glücksspiel beeinflusst Einstufung, Beuteboxen nicht*, ComputerBase – https://www.computerbase.de/2020-08/usk-gluecksspiel-bewertung/ | 2020-08 | B | Widerspruch zu Q34 (W7) |
| Q37 | USK-Datenbank, Battlemons und Heroes of History – https://usk.de/en/usktitle/58723/ , https://usk.de/en/usktitle/58038/ | o. D. | A | Reale Deskriptoren: „In-Game-Käufe + zufällige Objekte“, „Erhöhte Kaufanreize“, „Glücksspielthematik“ |
| Q38 | CPC-Netz, *Key Principles on In-game Virtual Currencies* (Kommission) – https://commission.europa.eu/document/download/8af13e88-6540-436c-b137-9853e7fe866a_en?filename=Key+principles+on+in-game+virtual+currencies.pdf | 2025-03-21 | A | Preistransparenz, kein Paketzwang, Widerrufsrecht, Schutz von Kindern |
| Q38b | Gleiss Lutz, *New Guidelines for In-Game Currencies* – https://www.gleisslutz.com/en/know-how/new-guidelines-game-currencies-digital-consumer-protection-and-expanding-taboo-dark-patterns | 2025 | B | Prinzipien sind nicht rechtsverbindlich; Bezug zu UGP- und VRRL-Richtlinie |
| Q39 | CPC-Netz, Gemeinsame Erklärung zu Online-Spielen – https://commission.europa.eu/document/download/75ff33d4-77a6-4f14-916a-766a8c6c281c_en?filename=CPC+Network+Joint+Statement+of+the+Consumer+Protection+Cooperation+Network+on+online+games.pdf | 2025/2026 | A | Viele Firmen haben nichts Wesentliches geändert; weitere Durchsetzung angekündigt |
| Q39a | Kommission, Stakeholder-Gespräche zu den CPC-Prinzipien – https://commission.europa.eu/news-and-media/news/european-commission-hosts-stakeholders-talks-application-cpc-networks-key-principles-games-virtual-2025-06-03_en | 2025-06-03 | A | Anwendungsdialog mit der Branche |
| Q39b | EVZ, *In-App- und In-Game-Käufe* – https://www.evz.de/themen/einkaufen-digitales/gaming/in-app-kaeufe/ | o. D. | B | Verbraucherrechte bei In-Game-Käufen; Minderjährige |
| Q40 | DSK, *Orientierungshilfe Telemedien 2021*, Version 1.1 – https://datenschutzkonferenz-online.de/media/oh/20221130_OH_Telemedien_2021_Version_1_1.pdf | 2022-11-30 | A | § 25 TTDSG, Einwilligungsanforderungen, Opt-in |
| Q41 | DSK, *Orientierungshilfe Digitale Dienste* – https://datenschutzkonferenz-online.de/media/oh/OH_Digitale_Dienste.pdf | o. D. | A | Nachfolgefassung; Rechtsgrundlagen für Analyse-Zwecke. **Nur Inhaltsverzeichnis geprüft** |
| Q41b | *DSGVO-Konformität für Spieleentwickler*, PayPro Global – https://payproglobal.com/de/antworten/was-ist-dsgvo-konformitat-fur-spieleentwickler/ | o. D. | C | Getrennte Opt-in-Kästchen bei Kontoeinrichtung. **Anbieterblog** |
| Q42 | Osborne Clarke, *Proposed EU Digital Fairness Act* – https://www.osborneclarke.com/insights/proposed-eu-digital-fairness-act-targets-addictive-design-dark-patterns-and-unfair | 2026-11 | B | DFA-Vorschlag: suchterzeugendes Design, dunkle Muster, zehn verbotene Muster |
| Q43 | Paul Weiss, *European Commission Proposes the Digital Fairness Act* – https://www.paulweiss.com/insights/client-memos/european-commission-proposes-the-digital-fairness-act | 2026-11 | B | Annahme am 11.11.2026; Verordnung; Lootbox-Offenlegung, Verbot für Minderjährige, Pay-to-win |
| Q44 | *Digital Fairness Act Draft: Loot Box Curbs, 6 % Fines* – https://shattered.io/digital-fairness-act-leak-loot-boxes-minors-6-percent-fines-2026/ | 2026 | C | 6 %-Bußgeld und Geldwertausweisung – **auf Leak gestützt, unbestätigt (W8)** |
| Q44b | game-Verband, Stellungnahme zum DFA – https://www.game.de/wp-content/uploads/2025/10/game-Stellungnahme-DFA.pdf | 2025-10 | B | Branchenposition; Abschaltbarkeit von In-Game-Käufen |
| Q45 | Stevens u. a., *Global prevalence of gaming disorder*, PubMed 33028074 – https://pubmed.ncbi.nlm.nih.gov/33028074/ | 2021 | A | 3,05 %, bereinigt 1,96 %; Werte durch Methodik aufgebläht |
| Q46 | *Meta-Analysis of Internet Gaming Disorder Prevalence* – https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11203952/ | 2024 | A | IGD 6,7 % (KI 5,7–7,7); wenige ICD-11-Studien |
| Q46b | MDPI IJERPH 21(6):700 – https://mdpi.com/1660-4601/21/6/700 | 2024 | B | Erhebungsinstrument beeinflusst die Quote, nicht das Kriterium |
| Q47 | *Gaming disorder in the ICD-11: the state of the game* – https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12640003/ | 2025 | A | Funktionsbeeinträchtigung als Abgrenzung; Delphi-Konsens gegen Pathologisierung |
| Q48 | Griffiths, NTU-Repositorium – https://irep.ntu.ac.uk/id/eprint/52740/1/2328571_Griffiths.pdf | o. D. | B | Ostasien gepoolt 12 % |
| Q49 | BfDI, Stellungnahme an den Bundestag – https://www.bundestag.de/resource/blob/940296/d102345b04e97a3fac2663bbc29285c1/230329-BfDI.pdf | 2023-03-29 | A | Datenminimierung: absolut notwendiges Maß |
| Q50 | **Steam-Rückerstattungen (eigener Abruf)** – https://store.steampowered.com/steam_refunds/?l=german | abgerufen 2026-11-27 | A | 14 Tage / 2 Stunden; Early Access zählt auf das Zwei-Stunden-Limit; zusätzliche nationale Rechte bei Mängeln |
| Q51 | Medlock u. a., *The RITE Method* – https://jpattonassociates.com/wp-content/uploads/2015/04/rite_method.pdf | 2002 | A | Sofortänderung, Teilnehmerzahl nach Nachweis der Behebung; Age of Empires II |
| Q52 | UCSC Games User Research, *Testing Methods* – https://gur.ucsc.edu/testing-methods | o. D. | B | Laut-Denken senkt Präsenz; retrospektiv als Alternative; Eignung für Erstspielererlebnis |
| Q53 | *Doing RITE wrong*, uxdesign.cc – https://uxdesign.cc/doing-rite-wrong-4e6d05002a61 | o. D. | C | 4–5 Personen je Runde als Praxiswert |
| Q54 | Fox, FCSM-Papier zu Stichprobengrößen – https://www.fcsm.gov/assets/files/docs/C2_Fox_2015FCSM.pdf | 2015 | B | Herkunft kleiner Usability-Stichproben; Grenzen |
| Q55 | Xbox Game Studios, *Loot Box Policies* – https://www.xbox.com/en-US/community/for-everyone/responsible-gaming/loot-boxes | ab 2020-01-01 | A | Pflicht zur Wahrscheinlichkeitsangabe auf Xbox und Windows-PC |
| Q56 | PCGamesInsider zu Plattformpflichten – https://www.pcgamesinsider.biz/news/66503/app-store-developers-now-required-to-disclose-loot-box-probability-how-long-before-steam-gets-the-same/ | o. D. | B | Apple, Google, Nintendo (13.05.2020), Sony (01.10.2020); Steam damals ohne Pflicht |
| Q57 | Videogames Europe, Transparenz über Wahrscheinlichkeiten – https://www.videogameseurope.eu/responsible-gameplay/transparent-information-about-the-probability-of-receiving-a-virtual-random-item/ | o. D. | B | Selbstverpflichtung der Branche |
| Q58 | TechXplore zur PLOS-ONE-Untersuchung – https://techxplore.com/news/2023-06-reveals-loot-probability-disclosure-transparency.pdf | 2023-06 | B | Schlechte Einhaltung der britischen Selbstregulierung |
| Q59 | Xiao, Stanford TTLF Working Paper 110 – https://law.stanford.edu/wp-content/uploads/2023/12/TTLF-WP-110-Xiao.pdf | 2023-12 | B | Rechtsvergleich zur Lootbox-Regulierung |
| Q60 | **Eigene Primärdaten**: `api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2` für 10 appids | abgerufen 2026-11-27 | A | Trichtertabelle §4.3; Nenner von Valve nicht dokumentiert |

**Nicht erreichbare Quellen (ausdrücklich):** Steamworks-Dokumentation (`partner.steamgames.com`, gesperrt); Steam-Rezensions-Schnittstelle (HTTP 302); Zagal/Björk/Lewis 2013 im Original (nur über Sekundärliteratur); Kivetz u. a. 2006 im Original; JuSchG-Volltext; DSK-Orientierungshilfen im Volltext.

## 11. Was fehlt, ungeprüft ist oder nicht belegt werden konnte

**Harte Lücken – diese Aussagen sind in diesem Dokument *nicht* belegt:**

1. **Der Stimmungsabfall nach 10–15 Minuten in Simulationsspielen ist nicht durch Literatur belegt.** Keine Studie gefunden; vier geplante Suchanfragen fielen dem erschöpften Suchbudget zum Opfer. §7 ist Hypothesenarbeit mit Prüfplan, nicht Befund.
2. **Keine Rezensionsdaten.** Die Steam-Schnittstelle antwortet mit HTTP 302. Damit fehlen: Median-Spielzeit bei negativer gegen positive Rezension, Anteil negativer Rezensionen unter 2 Stunden Spielzeit, Stichwortzählung („repetitive“, „grind“, „langweilig“, „Übersetzung“). **Das war der beste geplante Beleg und er fehlt.**
3. **Keine Steam-eigene Regel zu Zufallsgegenständen geprüft.** Was Valve Entwicklern vorschreibt, ist offen.
4. **JuSchG- und USK-Rechtslage nur über Sekundärquellen.** Der Gesetzestext ist ungeprüft; der Widerspruch W7 bleibt ungelöst.
5. **Auktionsdarstellung und „Glücksspielthematik“:** Ob eine Spielgeld-Auktion mit Spannungsdarstellung einen USK-Deskriptor auslöst, ist **nicht** geklärt und sollte vor dem Bau von KONZEPT §6.2 geklärt werden.
6. **Keine Bindungskennzahlen für Einzelspieler-Premium-PC-Spiele.** Alle Vergleichswerte mischen Free-to-Play und Mehrspieler.
7. **Erfolgsquoten-Nenner unbekannt** (§4.3). Absolutwerte sind Untergrenzen, Vergleich nur über die Form zulässig.
8. **Kritische Literatur zur Gaming-Disorder-Diagnose nicht erreicht** (Przybylski, Ferguson). §6.1 ist einseitig in Richtung der Befürworter belegt.
9. **Keine Design-Analysen zu Stardew Valley, Supermarket Simulator, Two Point Hospital.** Zu diesen Titeln liegen nur meine Erfolgsdaten vor, keine Aussagen über ihre Gestaltungsabsichten.
10. **Kein Rechtsrat.** Alles in §5 ist Recherche durch einen Nicht-Juristen. Vor Veröffentlichung ist fachliche Prüfung nötig (Datenschutz, USK, Verbraucherrecht).

**Entscheidungen, die der Inhaber treffen sollte:**

| Nr | Frage | Standardvorschlag, wenn keine Antwort kommt |
|---|---|---|
| E1 | Marker aus der Aufnahme erklären (10× „nervt“) | **blockiert §7**, kein Standard möglich |
| E2 | Pausehinweis nach 90 min: Standard an oder aus? | an, abschaltbar |
| E3 | Sitzungsübersicht („heute 2 h 10 min“) anbieten? | ja, Standard aus |
| E4 | Mesoschleife 8–15 min je Spieltag akzeptiert? | ja |
| E5 | Ausschlussliste §9.4 in `KONZEPT.md` übernehmen? | ja |
| E6 | Spielzeit-Fristen statt Echtzeit-Fristen überall? | ja, ausnahmslos |
| E7 | Telemetrie: lokal mit Opt-in-Übermittlung? | ja, Standard ohne Übermittlung |
