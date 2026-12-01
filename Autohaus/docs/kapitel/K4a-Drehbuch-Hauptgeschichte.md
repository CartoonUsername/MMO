# Kapitel K4a – Drehbuch der Hauptgeschichte „Das Erbe an der Walbeker Straße"

**Stand:** 2026-11-28 · **Gehört zu:** K4 (`daten/quests.json → hauptquest`) · **Status:** *Vorschlag (Claude), autorisiert nach `CLAUDE.md`.* Bestätigt sind nur V1 bis V9.

**Was hier steht:**
- der vollständige Text der Hauptgeschichte vom ersten Morgen bis zum Epilog;
- alle Szenen aus `quests.json` mit derselben ID, ausgeschrieben als Dialog;
- Antwortmöglichkeiten des Spielers und Varianten je nach früheren Entscheidungen;
- Walters zwei Briefe, beide Enden und alle Epilogbausteine im Wortlaut.

**Was hier nicht steht:** Preise, Kurven und Regeln. Jede Zahl, die eine Figur nennt, ist Erzählung oder kommt aus K1 und wird im Spiel aus dem Spielstand eingesetzt (Schreibweise `{…}`). Nebenquests und private Szenen bleiben in K4 und K5.

**Schreibregeln (Weltbibel §1.4):**
- Jeder Satz muss von jemandem stammen können, der morgen um sechs arbeitet.
- Gezeigt werden Sachen, keine Gefühle.
- Am Ende eines Abschnitts steht eine Zahl, eine Entscheidung oder ein Name.

**Wie der Spieler angesprochen wird:** Der Spieler hat keinen festen Vornamen und kein festgelegtes Geschlecht. Figuren sagen „du" oder „Dornegg", Vera Halm und Sibel Arlan sagen „Sie". Antworten des Spielers stehen als `▸`; eine Antwort ohne Folge ist Ton, eine mit Folge nennt sie in Klammern.

**Lesehilfe:**

| Zeichen | Bedeutung |
|---|---|
| **Ort · Zeit** | erste Zeile beim Betreten (Weltbibel §7) |
| *Kursiv* | Regie: was man sieht und hört |
| `[wenn …]` | Variante nach Spielstand; die Bedingung ist ein Trigger nach `kanon.trigger_schema` |
| ⟶ | Was der Spieler danach tun kann (Händlerarbeit, K4 Leitregel 1) |

---

## Prolog – Montag, 1. Oktober, Jahr 1 (`prolog`)

*Der Prolog ist die Einleitung vor Akt 1. Er dauert unter drei Minuten und ist überspringbar; alles, was er sagt, steht danach auch im Hof.*

### P1 · Das Tor (`p_tor`)

**Hof Dornegg · 6:40 Uhr.** *Vier Autos, sieben Plätze – und drei Lücken, die jeder Vorbeifahrende sieht.*

*Nieselregen auf geflicktem Asphalt. Das Hoftor klemmt unten links, man muss es anheben. Über dem Büro das alte Schild: AUTOHAUS DORNEGG · SEIT 1974. Das zweite O ist nur noch eine Schraube.*

*Gegenüber geht in der Bäckerei das Licht an. Ein Fenster wird aufgeschoben.*

**Elfi:** Na endlich, {vorname}. Das Tor quietscht seit April, ich hab's jeden Morgen gehört. Seit April quietscht es für niemanden.
**Elfi:** Zwei Brötchen gehen aufs Haus. Das dritte nicht, sonst gewöhnst du dich dran.

▸ „Danke, Elfi."
▸ „Ich zahl die drei."

**Elfi** *(nach jeder Antwort):* Und streich das Tor. Das sagen hier alle, nur nicht laut.

### P2 · Die Übergabe (`s1_uebergabe`, erster Teil)

**Wohnung über dem Hof · 7:05 Uhr.** *Der Weg zur Arbeit ist vierzehn Stufen lang. Genau das ist das Problem.*

*Küche mit Wachstuch. Ein Teller mit zwei Scheiben Brot, schon geschmiert. Greta steht am Fenster und schaut auf den Hof, nicht zur Tür.*

**Greta:** Setz dich hin und iss, {vorname}. Der Hof läuft dir nicht weg, der steht da seit zweiundfünfzig Jahren.
*Sie legt einen Schlüsselbund auf den Tisch, groß wie eine Faust.*
**Greta:** Tor, Büro, Werkstatt, Lager, Schauraum. Die Hebebühne hat keinen Schlüssel, die hat einen Trick. Bruno zeigt dir den.
**Greta:** Vier Autos stehen unten. Dein Großvater hat zu jedem eine Mappe angelegt. Zu dreien hat er was reingeschrieben.

▸ „Und der vierte?"
**Greta:** Wagen 4. Da steht vorne drauf „später klären". Er hat viel später geklärt.

▸ „Was soll ich als Erstes tun?"
**Greta:** Anschauen. Nicht verkaufen, anschauen. Wer zuerst verkauft, weiß hinterher nicht, was er verkauft hat.

*Sie zählt die Schlüssel mit dem Daumen ab, einmal, und hört bei einer leeren Öse auf.*

**Greta:** Einer fehlt. Der zum dritten Aktenschrank.
▸ „Weißt du, wo er ist?"
**Greta** *(sieht wieder aus dem Fenster):* Iss dein Brot.

*Sie sagt nicht, dass sie es weiß. Das Spiel sagt es auch nicht.*

### P3 · Der Auszubildende (`p_jonas`)

**Eigene Werkstatt · 7:30 Uhr.** *Eine Hebebühne für sieben Autos: das ist die Rechnung, die der erste Monat lehrt.*

*Laute Musik aus einem Handy auf der Werkbank. Ein junger Mann in zu großer Arbeitshose poliert einen Kotflügel, der schon glänzt.*

**Jonas:** Oh. Morgen, {name_sie}. Ich bin Jonas, zweites Lehrjahr. Ich hab den Blauen schon durchgewaschen, der sieht jetzt richtig fett aus.
**Jonas:** Öl hab ich noch nicht. Mach ich gleich.
▸ „Erst Öl, dann waschen."
**Jonas:** Ja. Ja, logisch. Hat Ihr Großvater auch immer gesagt. Also: gesagt.
▸ „Sieht gut aus."
**Jonas:** Sag ich ja.

*Hinweis ohne Wort: Auf der Werkbank liegt das Ölmessgerät, unbenutzt.*

### P4 · Das Büro (`p_buero`)

**Büro · 7:50 Uhr.** *Der verschlossene Schrank ist der Anfang der Hauptquest.*

*Drei graue Aktenschränke. Zwei gehen auf. Auf dem Schreibtisch liegt ein Stapel: Post, Kontoauszüge, ein Brief der Regionalbank, vier Fahrzeugmappen. An der Wand, gerahmt, in Walters Großbuchstaben:*

> EIN AUTO VERKAUFT MAN ZWEIMAL:
> EINMAL AN DEN KUNDEN UND EINMAL AN SEINEN NACHBARN.

*Der Brief der Bank, oberste Zeile:* Restschuld 38.000 €. Rate monatlich, Zinsen laufend. *Der Kontoauszug darunter:* {kasse} €.

*Das Telefon klingelt einmal und hört auf. Auf dem Display: Lindhafen. Lena.*

⟶ Die Arbeit beginnt hier: die vier Mappen nehmen, auf den Hof gehen, prüfen.

---

## Akt 1 – Der Stapel auf dem Schreibtisch (`akt_1`)

**Neue Regel:** kaufen, prüfen, verkaufen, abrechnen – und die zwei Zahlen.

### 1.1 Die vier Mappen (`s1_mappen`, Fortsetzung von `s1_uebergabe`)

*Wird beim Öffnen der ersten Fahrzeugmappe gezeigt, einmal je Wagen. Es ist Walters Handschrift, immer in Großbuchstaben.*

| Wagen | Mappe, erste Seite |
|---|---|
| Wagen 1 · Nirako Yurano, 2011 | „MEINER. NICHT VERKAUFEN, BEVOR GRETA JA SAGT." |
| Wagen 2 · Vorlander Kurant, 1999 | „ERSTE SERIE. KEIN HOHLRAUMSCHUTZ. KÄUFER SAGEN, DANN GEHT ER AUCH." |
| Wagen 3 · Valtor Orventa, 1991 | *Leer bis auf ein Datum:* „1. JUNI 2006." *Kein Wort dazu.* |
| Wagen 4 · Vorlander Veldo, 2010 | „PAPIERE NICHT VOLLSTÄNDIG. SPÄTER KLÄREN. 11. MÄRZ." |

**Bruno** *(steht plötzlich im Tor, Lesebrille auf der Stirn):* Die Mappen. Hat er die immer noch geführt.
**Bruno:** Den Kurant musst du vorne rechts unter dem Schweller anschauen. Nicht von oben. Von oben lügt jedes Auto.
▸ „Und Wagen 4?"
**Bruno** *(hustet, länger als nötig):* Den hat er von einem Händler aus dem Becken. Frag Greta.

⟶ Vier Sichtprüfungen (`sichtpruefung_durchgefuehrt` ×4).

### 1.2 Die Hebebühne (`s1_hebebuehne`, Zusatzszene)

*Bei der ersten Sichtprüfung, die die Hebebühne braucht.*

**Bruno:** Der Trick. Hebel ziehen, bis es klackt, dann zurück, dann wieder. Zweimal klack. Einmal klack heißt: geht hoch und kommt allein runter.
**Bruno:** Hör mal. *(Er klopft an den Kurant, unten rechts.)* Hohl. Das ist kein Blech mehr, das ist Erinnerung an Blech.
**Bruno:** Kannst du offen verkaufen. Kostet dich ein paar hundert. Kannst du auch zuspachteln. Kostet dich später alles.

### 1.3 Der Mann mit der Klarsichthülle (`s1_teichmann`)

*Am zweiten Spieltag, Vormittag, unabhängig davon, was der Spieler tut.*

**Hof Dornegg · Dienstag.** *Ein Mann in Arbeitsjacke steht neben Wagen 2. Er schaut kein Auto an. In der Hand eine Klarsichthülle, Thermoskanne unter dem Arm.*

▸ „Kann ich helfen?"
▸ „Suchen Sie ein bestimmtes Fahrzeug?"

**Teichmann** *(nach jeder Antwort, leise):* Teichmann. Rolf. Dachdeckerei Teichmann, Kranweg.
*Er hält die Hülle fest, öffnet sie nicht.*
**Teichmann:** Ihr Großvater hat mir die Hand gegeben. Ich hab ihm geglaubt. Das ist alles, was ich sagen wollte.

*Er geht. Er dreht sich am Tor nicht um.*

**Elfi** *(aus dem Fenster, später am Tag):* Der Teichmann war bei dir. Der kommt seit Jahren nicht mehr die Straße lang. Ich sag ja nichts.

*Danach liegt im Büro eine Karteikarte, von Greta in alter Schrift ergänzt: „Teichmann, Rolf. Kombi, Mai 2008. Akte ⟶ ?"*

### 1.4 Der Brief mit der Zahl (`s1_visitenkarte`)

*Am dritten Spieltag in der Post.*

*Ein Umschlag in Nordkranz-Blau, Papier mit Wasserzeichen. Kein Werbeprospekt, ein Brief.*

> {anrede_brief},
>
> zunächst mein Beileid zum Tod von Herrn Walter Dornegg. Ich habe ihn bei zwei Händlerstammtischen erlebt. Er hat beide Male das letzte Wort gehabt.
>
> Nordkranz Automobile ist an einer Übernahme des Standorts Walbeker Straße 12 interessiert. Unser Angebot: **240.000 €** für Grundstück, Gebäude und Bestand, Übernahme des Kredits bei der Regionalbank eingeschlossen.
>
> Ich weiß, dass Sie gerade erst angefangen haben. Das Angebot gilt nicht ewig, aber eine Weile. Eine Ablehnung hat keine Folgen. Wir sind Nachbarn und bleiben es.
>
> Mit freundlichen Grüßen
> Vera Halm, Regionalleitung Nord

**Entscheidung `nordkranz_brief`** (aus `quests.json`):

▸ `nordkranz_brief=hoeflich_ablehnen` **Höflich ablehnen.** *Der Spieler schreibt zwei Sätze. Das Spiel zeigt sie, bevor sie abgehen:* „Danke für das Angebot und das Beileid. Der Hof bleibt vorerst, wie er ist." *(Vera Halm merkt sich den Ton.)*
▸ `nordkranz_brief=nicht_antworten` **Nicht antworten.** *Der Brief wandert in die Schreibtischschublade, zu den Kontoauszügen. Er bleibt dort sichtbar liegen.*

### 1.5 Die zwei Zahlen (`s1_kassenpruefung`)

*Ausgelöst durch `woche_abgeschlossen` nach dem ersten Verkauf. Freitagabend.*

**Büro · 19:20 Uhr.** *Lena kommt mit einer zu schweren Laptoptasche herein und hängt den Mantel nicht auf.*

**Lena:** Ich hab den Zug um halb neun. Zeig mir die Belege von dieser Woche.
*Sie tippt. Lange. Dann dreht sie den Laptop um.*
**Lena:** Du hast {rohertrag_woche} Rohertrag. *(Im Musterfall 2.700.)* Klingt gut, oder?
**Lena:** Jetzt Differenzbesteuerung, neunzehn von hundertneunzehn auf die Marge. Dann die Standtage, jeder Tag kostet. Aufbereitung. Gewährleistungsrücklage. Die Rate.
*Zweite Zahl daneben.*
**Lena:** {betriebsergebnis_woche}. *(Im Musterfall 320.)* Das ist kein Gewinn, das ist ein Trinkgeld.

▸ „Und was mach ich falsch?"
**Lena:** Nichts. Das ist ja das Schlimme. Die Zahl ist normal. Händler leben von einem Prozent vom Umsatz. Wer dir was anderes erzählt, verkauft Seminare.

▸ „Dann muss ich mehr verkaufen."
**Lena:** Mehr verkaufen heißt mehr einkaufen heißt mehr Standtage. Du musst schneller verkaufen, nicht mehr. Lern die zweite Zahl, {vorname}.

**Lena:** Ich mach dir die Bücher. Gratis. Was ich nicht mache, ist sie schönrechnen.
*Sie steht auf, nimmt den Mantel, bleibt in der Tür.*
**Lena:** Hat Oma dir den Schrank gezeigt?
▸ „Der Schlüssel fehlt."
**Lena:** Natürlich fehlt er.

*Ab jetzt zeigt die Abendansicht beide Zahlen (Belohnung `akt_1`). Über dem Hoftor hängt ein Pappschild: UNTER NEUER LEITUNG.*

**Elfi** *(am nächsten Morgen):* „Unter neuer Leitung." Hast du das selbst geschrieben? Das N ist verkehrt rum.

⟶ Ab hier gilt der Abschluss von Akt 1: vier Prüfungen, zwei Verkäufe, ein Einkauf, eine Woche.

---
## Akt 2 – Die Lücke in den Papieren (`akt_2`)

**Neue Regel:** Historie lesen, Widersprüche finden, ein Gutachten beauftragen.

### 2.1 Die Notiz (`s2_notiz`)

*Ausgelöst durch die erste Papierprüfung an Wagen 4 (`papiere_geprueft`).*

**Büro.** *Die Mappe von Wagen 4 ist dicker als die anderen. Darin:*
- *ein Kaufvertrag von 2019, Verkäufer ein Händler aus dem Becken, Name nur als Stempel, ohne Unfallangabe;*
- *zwei Serviceeinträge, dann sechs Jahre nichts;*
- *eine HU von 2023 ohne Mängel.*

*Und lose dazwischen ein Durchschlag, der nicht hierhergehört, gelb und weich vom Alter:*

> WERKSTATT KESSEL · RECHNUNG 0418 · 14.05.2008
> Kombi, Heck rechts, Richtbank, Lack. Bar.
> Kunde: W. D. für T.

*Auf dem Durchschlag hat jemand mit Kugelschreiber an den Rand geschrieben, in Walters Großbuchstaben:* „T. 2008 – NICHT IN DIE MAPPE."

*Er liegt trotzdem in einer Mappe. In der falschen.*

▸ „W. D. für T. – Walter Dornegg für Teichmann."
*Das Spiel legt eine neue Akte im Büro an:* **T. 2008.** *Sie verschwindet ab jetzt nicht mehr (Weltveränderung `akt_2`).*

⟶ Die Lücke im Serviceheft von Wagen 4 finden (`historienluecke_gefunden`).

### 2.2 Der Küchentisch (`s2_kuechentisch`)

*Wird angeboten, wenn der Spieler abends zu Greta hinaufgeht (Ruheabend, K5). Erste Stufe Greta.*

**Wohnung über dem Hof · Abend.** *Kartoffelsuppe. Das Radio läuft leise, Verkehrsfunk aus dem Becken.*

**Greta:** Der Hof war 1981 ein Acker mit Zaun. Dein Großvater hat die ersten zwei Autos auf Ziegelsteinen verkauft, weil er keine Räder hatte.
**Greta:** Frag die Pries vom Pflegedienst, wenn du einen Kunden brauchst, der wiederkommt. Und den Lenkeit, wenn du einen brauchst, der dir die Wahrheit über Preise sagt. Der lügt nur über sich.

▸ „Wer ist Teichmann?"
**Greta:** Ein Dachdecker. Ein guter. *(Sie steht auf und holt Brot, das schon auf dem Tisch liegt.)*

▸ „Erzähl mir von Wagen 4."
**Greta:** Den hat er gekauft, als er schon nicht mehr richtig gucken konnte. Willst du noch Suppe?

▸ „Wie war Opa als Händler?"
**Greta:** Großartig. Er konnte einem Mann einen Kombi verkaufen, der ein Cabrio wollte, und der Mann hat sich bedankt.
**Greta:** Papiere hat er gehasst. Papiere waren meine Sache. Bis 2019.

*Bei Wagen 4 und bei Teichmann wechselt sie das Thema. Das ist die Szene.*

⟶ Gretas Kundenkartei liegt danach im Büro (Hinweise auf zwei Altkunden).

### 2.3 Das erste Gutachten (`s2_erstes_gutachten`)

*Ausgelöst durch `gutachten_beauftragt` für Wagen 4.*

**Prüfstelle Grauthal · Vormittag.** *Vier Fahrzeuge vor dir. Zeit, die Papiere noch einmal durchzusehen.*

*Ilka Marosch, Warnweste über dem Pullover, Kappe. Sie sagt Guten Tag und dann zwanzig Minuten nichts. Sie misst, fotografiert, schreibt. Das Messgerät piept leise an jedem Blech.*

**Ilka:** Hinten rechts.
*Sie dreht das Display zum Spieler.*
**Ilka:** Lackdicke hinten rechts 310 Mikrometer. Werk sind 120. Spaltmaß Heckklappe zwei Millimeter mehr als links. Schweißpunkte am Radlauf nicht original.
**Ilka:** Da war was. Ordentlich gemacht, aber da war was.

▸ „Steht davon was in den Papieren?"
**Ilka:** In Ihren nicht. Ob es im Kaufvertrag steht, wenn Sie ihn verkaufen, ist Ihre Sache. Ich schreibe, was ich messe.

▸ „Wie teuer war der Schaden?"
**Ilka:** Damals oder für Ihren Kunden? Damals vielleicht zweitausend. Für Ihren Kunden ist es eine Frage, ob er Ihnen danach noch glaubt.

▸ „Kann man das weglassen?"
**Ilka** *(packt das Gerät ein):* Man kann alles weglassen. Dann nehmen Sie beim nächsten Mal jemand anderen. Und beim übernächsten auch.

*Sie gibt das Gutachten, sechs Seiten, vierzehn Fotos. Unten, Feld „Bemerkungen", ein Satz:* Instandsetzung fachgerecht, nicht dokumentiert. Werkstatt vermutlich regional (Richtbankspuren Typ älterer Bauart).

### 2.4 Der Donnerstag um sieben (`s2_schalter`)

*Bei der ersten Zulassung oder Ummeldung im Akt.*

**Zulassungsstelle · 10:38 Uhr.** *Termin 10:40. Schalter 3 ist noch bei 10:20.*

**Mila Brehm** *(sieht das Formular an, dann über die Brille):* Das Formular ist richtig ausgefüllt. Nur unterschrieben hat es jemand, der nicht eingetragen ist. Also noch einmal.
▸ „Das hat mein Großvater unterschrieben."
**Mila:** Eben. Der ist nicht mehr eingetragen. Mein Beileid, {name_sie}. Haben Sie einen Hund?
*Der Spieler schüttelt den Kopf.*
**Mila:** Schade. Hunde machen Wartezeiten kürzer, für die Leute hinter Ihnen.
**Mila:** Ich kann Ihnen keinen Termin zaubern. Aber donnerstags um sieben ist hier noch niemand.

*Ab jetzt steht im Kalender jeden Donnerstag: 7:00 Zulassungsstelle, kein Wartebereich (Belohnung `akt_2`).*

### 2.5 Was mit Wagen 4 geschieht (`s2_wagen_vier`, Entscheidung `wagen_vier`)

*Ausgelöst, wenn Gutachten und Historienlücke vorliegen und der Spieler Wagen 4 zum Verkauf auswählt oder die Mappe schließt.*

**Büro · Abend.** *Gutachten links, Kaufvertragsvorlage rechts. Feld 7 im Vertrag: „Unfallschäden lt. Verkäufer: ☐ keine ☐ folgende:".*

*Das Spiel zeigt vor der Wahl die Rechnung, keine Moral (Leitregel 5):*

| Weg | Was es kostet | Wer es erfährt |
|---|---|---|
| offenlegen | rund 600 € weniger Erlös (K1, Unfallabschlag) | der Käufer und Ilka |
| Großhandel | Verlust nach K1-Großhandelsabschlag | niemand |
| verschweigen | nichts heute | vielleicht später alle |

▸ `wagen_vier=offenlegen` **Offenlegen.** *Der Spieler kreuzt das zweite Feld an und schreibt:* „Heckschaden rechts, fachgerecht instandgesetzt, Gutachten Marosch liegt bei."
**Ilka** *(Anruf, zwei Tage später):* Ich hab gehört, Sie haben mein Gutachten in den Vertrag gelegt. Das machen nicht viele. Nächsten Termin kriegen Sie in zwei Tagen statt in zwei Wochen. *(Legt auf.)*

▸ `wagen_vier=grosshandel` **An den Großhandel.** *Ein Abholwagen kommt am Morgen. Der Fahrer unterschreibt, ohne hinzusehen.*
**Elfi:** Da ist der Graue weg. Hast du gut verkauft? *(Sie wartet nicht auf die Antwort.)*

▸ `wagen_vier=verschweigen` **Verschweigen.** *Der Spieler kreuzt „keine" an. Das Gutachten wandert in die Schublade, zu Vera Halms Brief.*
*Kein Kommentar des Spiels. Am nächsten Morgen steht Greta im Büro, sieht die Schublade an, sagt nichts und geht wieder hinauf.*
*[Folge laut `quests.json`: eigene Täuschung im Spielstand; fällt sie auf, ist Ilka dauerhaft weg. Gretas dritte Stufe wartet auf eine spätere Offenlegung.]*

### 2.6 Die Altlast (`s2_altlast`, Ereignis `altlast_entdeckt`)

*Ausgelöst, wenn die Akte „T. 2008" geöffnet und Ilkas Bemerkung „Werkstatt vermutlich regional" gelesen wurde.*

*Der Spieler legt den Durchschlag neben das Gutachten. Richtbank, Heck rechts, 2008. Bei Wagen 4: Heck rechts, Richtbank älterer Bauart, nicht dokumentiert.*

*Das Spiel schreibt in die Hofchronik, ohne Urteil:*

> Zwei Autos, zwölf Jahre auseinander, derselbe Schaden, dieselbe Werkstatt, kein Papier. Einmal ist ein Fehler. Zweimal ist eine Gewohnheit.

*Über die Straße sieht man durch das Werkstatttor von Bruno Kessel die alte Richtbank, mit einer Plane abgedeckt.*

⟶ Akt 2 ist abgeschlossen, wenn Lücke, Gutachten, Entscheidung und Altlast vorliegen.

---

## Akt 3 – Der Kunde, der wiederkommt (`akt_3`)

**Neue Regel:** Nachverkauf – Reklamation, Gewährleistung, Ruf im Viertel. Die Kette unterbietet gezielt.

### 3.1 Die erste Reklamation (`s3_reklamation`)

*Ausgelöst durch die erste `reklamation_eingegangen`. Steht der Fall bei einem Kunden aus Gretas Kartei an, spricht Hanne Pries; sonst der Kunde selbst mit denselben Sätzen.*

**Hof Dornegg · Morgen.** *Ein Kleinwagen mit Pflegedienst-Aufkleber steht schräg im Tor. Warnblinker an.*

**Hanne Pries:** Guten Morgen. Ich brauche keinen schönen Wagen. Ich brauche einen, der im Januar um sechs anspringt. Der hier springt im Oktober um halb sieben nicht an.
**Hanne:** Bei Ihrem Großvater hab ich seit 1996 gekauft. Ich hab jedes Mal zu viel verhandelt und jedes Mal wieder gekauft. Ich würde gern wieder kaufen.

▸ „Wir schauen sofort drauf. Sie bekommen solange einen Ersatzwagen."
*(Gewährleistung nach K10; Hanne bleibt Stammkundin, Personenkette `nq_pries_*` wird angeboten.)*
**Hanne:** Danke. Das erzähl ich im Stadtteil weiter. Das ist kein Angebot, das ist eine Drohung.

▸ „Die Batterie ist ein Verschleißteil."
*(Rechtlich vertretbar, K10 entscheidet den Fall nach der Beweislastfrist.)*
**Hanne** *(nach einer Pause):* Das hat Ihr Großvater auch manchmal gesagt. Bei anderen Leuten.

*Danach steht in der Nachverkaufskartei (Funktion `akt_3`) der erste Eintrag, mit Datum.*

### 3.2 Der Preiskampf (`s3_preiskampf`)

*Ausgelöst durch `rivale_aufgetreten(anlass=preiskampf)`, frühestens drei Spieltage nach Beginn von Akt 3.*

**Nordkranz-Filiale Walbek.** *300 Meter weiter stehen vierzig Autos. Deine vier siehst du von dort aus nicht.*

*Glas, blaue Fahnen, ein Kaffeeautomat, der Cappuccino sagt. An der Wand die Standzeit der Woche als große Zahl: 31.*

`[wenn akt_1.nordkranz_brief = hoeflich_ablehnen]`

**Vera Halm** *(kommt aus dem Glasbüro, legt das Telefon weg, bevor sie die Hand gibt):* Sie haben höflich abgelehnt, {name_sie}. Das merke ich mir.

`[sonst]`

**Vera Halm** *(kommt aus dem Glasbüro, legt das Telefon weg, bevor sie die Hand gibt):* Sie haben nicht geantwortet. Das ist auch eine Antwort.

`[ende]`

**Vera:** Ich sage Ihnen, was ab Montag passiert, damit Sie es nicht von Ihrer Bäckerin hören. Kleinwagen und Kompakte, minus sechs Prozent. Bei uns, nicht bei Ihnen.
▸ „Warum erzählen Sie mir das?"
**Vera:** Weil es ohnehin im Portal steht. Und weil ich nicht lüge, wenn es nichts bringt.
▸ „Das ist unter Ihrer Marge."
**Vera:** Ja. Vier Monate halte ich das aus. Sie?

*Sie bringt den Spieler zur Tür. Draußen, leiser:*
**Vera:** Ihr Vorteil ist, dass Sie die Leute kennen. Mein Vorteil ist, dass ich das nicht brauche.

*Ab jetzt steht Nordkranz im Inserateportal dauerhaft eine Zeile über dem Hof.*

⟶ Zwei Fahrzeuge in Segmenten kaufen, die Nordkranz nicht unterbietet (`fahrzeug_gekauft` ×2): Transporter, Klassiker, unter 3.000 €.

### 3.3 Die richtige Frage (`s3_schluessel`)

*Wird angeboten, wenn der Spieler mit der Akte „T. 2008" zu Greta geht. Dritte Stufe Greta.*

`[wenn akt_2.wagen_vier = verschweigen und noch keine spätere Offenlegung]`
**Wohnung über dem Hof.** *Greta öffnet die Tür, aber nicht weit.*
**Greta:** Ich hab Kopfschmerzen. Komm ein andermal.
*Die Szene endet. Sie wird wieder angeboten, sobald der Spieler einen bekannten Mangel offen in einen Kaufvertrag schreibt (`fahrzeug_verkauft` mit offengelegtem Mangel). Dann beginnt sie mit:* „Ich hab gehört, du hast beim {modell} den Rost hineingeschrieben. Komm rein."

`[sonst]`
**Wohnung über dem Hof · Abend.** *Greta hat das Fotoalbum auf dem Tisch, zugeklappt. Sie hat den Spieler erwartet.*

*Drei Fragen stehen zur Wahl. Jede kann gestellt werden; nur eine öffnet die Szene. Die anderen bekommen eine ehrliche Antwort, die nichts verrät.*

▸ „Gib mir den Schlüssel."
**Greta:** Ich bin vierundsiebzig. Mir gibt keiner mehr Befehle, auch du nicht.

▸ „Was ist in dem Schrank?"
**Greta:** Papier. Was soll in einem Aktenschrank sonst sein.

▸ „Hast du es gewusst?"
*Lange Pause. Das Radio wird ausgeschaltet.*
**Greta:** Ja.
**Greta:** Im Mai 2008 hat er den Kombi vom Teichmann bei Bruno richten lassen, bar, ohne Rechnung auf den Hof. Und dann hat er ihn dem Teichmann verkauft, als wäre nichts. Uns ging's schlecht in dem Jahr. Die Bank hatte angerufen.
**Greta:** Ich hab's gesehen, weil ich die Bücher gemacht hab. Bar ist bei mir nicht unsichtbar.
**Greta:** Er hat gesagt: Greta, lass es. Ich kläre das. Und ich hab's gelassen. Achtzehn Jahre lang.
*Sie zieht eine Schnur aus der Strickjacke. Daran ein kleiner Schlüssel.*
**Greta:** Der Teichmann hat achtzehn Jahre nichts gesagt. Das heißt nicht, dass es weg ist.
**Greta:** Mach du's besser, {vorname}. Aber mach's nicht für mich. Mach's für den Hof.

*Der dritte Aktenschrank steht ab jetzt offen (Weltveränderung `akt_3`).*

### 3.4 Der erste Brief (`s3_erster_brief`)

*Ausgelöst durch das Öffnen des dritten Schranks.*

**Büro · Nacht.** *Hängeregister, nach Jahren sortiert, bis 2019. Ganz vorne ein brauner Umschlag ohne Adresse. Darin kein Brief, eine Karteikarte, Walters Großbuchstaben:*

> TEICHMANN. KOMBI. 14. MAI 2008.
> SCHADEN HECK RECHTS. NICHT GESAGT.
> 2.900 ZURÜCK, WENN DIE KASSE ES HERGIBT.

*Im Umschlag liegt sonst nichts. Kein Geld, kein Beleg. Darunter, in einer anderen Mine, später dazugeschrieben:*

> KASSE GIBT ES NIE HER.

*Ganz hinten im Schrank ein zweiter Umschlag, zugeklebt, beschriftet:* „FÜR DEN, DER DEN HOF NIMMT. NICHT VOR DEM ANGEBOT ÖFFNEN." *Er lässt sich nicht öffnen, bis Akt 5 beginnt. Das Spiel sagt das nicht; der Umschlag ist einfach zugeklebt.*

### 3.5 Das Geständnis (`s3_gestaendnis`)

*Ausgelöst, wenn der Spieler mit der Karteikarte in die Werkstatt Kessel geht.*

**Werkstatt Kessel · Abend.** *Bruno hört das Geräusch, bevor du es beschrieben hast.*

*Bruno liegt unter einem Transporter. Er sieht die Karteikarte von unten, liest sie, kommt nicht hervor.*

**Bruno:** Gib mir mal den Dreizehner.
*Er arbeitet weiter. Dann hustet er, lange, und rollt sich heraus.*
**Bruno:** Ich hab den Kombi gerichtet. Ich hab gesehen, wohin der geht. Ich hab nichts gesagt.
**Bruno:** Walter war mein Trauzeuge. Man sagt nichts gegen seinen Trauzeugen. Hab ich gedacht. Ist ein dummer Satz, wenn man ihn laut sagt.

▸ „Und Wagen 4?"
**Bruno:** Den Veldo hab ich auch gemacht. 2019. Da hab ich gedacht, diesmal schreibt er's auf. Hat er nicht. Ich hab nicht nachgefragt. Das ist dasselbe wie nichts sagen, nur mit mehr Ausrede.

▸ „Warum erzählst du es jetzt?"
**Bruno:** Weil du die Karte in der Hand hast. Und weil ich nicht will, dass der Junge da drüben das für normal hält. *(Er nickt zum Hof, wo Jonas das Tor abschließt.)*

**Bruno:** Ich kann dir sagen, was ich gesehen hab. Was du draus machst, ist dein Hof, {vorname}.

### 3.6 Die Lösung mit Teichmann (`s3_teichmann_loesung`, Entscheidung `teichmann`)

*Ausgelöst, wenn Brief und Geständnis vorliegen und der Spieler die Dachdeckerei im Kranweg besucht (oder Teichmann auf den Hof bittet).*

**Dachdeckerei Teichmann · Mittag.** *Ein Hof mit Ziegelstapeln, ein Transporter mit Leiter. Teichmann trinkt aus der Thermoskanne. Die Klarsichthülle liegt auf dem Armaturenbrett.*

**Teichmann:** Sie haben die Karte gefunden. *(Er schaut sie nicht an.)* Ich weiß, was draufsteht. Er hat's mir 2010 einmal gesagt, im Imbiss. Zwei Bier. Dann nie wieder.
**Teichmann:** Ich will kein Geld. Ich will, dass einer von Ihnen einmal sagt, dass es so war.

*Er öffnet die Klarsichthülle zum ersten Mal. Darin der Kaufvertrag von 2008 und ein zweiter Vertrag, 2009, Teichmann an einen Kollegen, Feld „Unfallschäden": keine.*

**Teichmann:** Ich hab ihn auch weiterverkauft. Ohne was zu sagen. An einen Kollegen aus dem Kranweg. Der fährt den Wagen nicht mehr, aber er wohnt noch da.
**Teichmann:** Darum komm ich nicht los davon. Nicht wegen Ihrem Großvater. Wegen mir.

*Die Wahl (aus `quests.json`), mit der Rechnung vorher:*

▸ `teichmann=bezahlen` **Bezahlen.** *(Kosten 2.500 €.)* „Hier ist das Geld. Mehr als auf der Karte steht."
**Teichmann** *(nimmt den Umschlag nach langem Zögern):* Danke. *(Er steckt ihn in die Jacke, nicht in die Hülle.)* Dann ist es ja erledigt.
*Er sagt das wie eine Frage. Die Folgequest „Die Kette der Vorbesitzer" wird nie angeboten.*

▸ `teichmann=anerkennen` **Anerkennen.** *(Kosten 299 €: eine Inspektion für Teichmanns Transporter, auf dem Hof, mit Rechnung.)* „Es war so. Mein Großvater hat Ihnen einen Schaden verschwiegen, und Bruno und Greta haben davon gewusst. Ich schreib's Ihnen auf, mit Datum, und unterschreib's."
*Der Spieler schreibt drei Zeilen auf Hofpapier. Teichmann liest sie zweimal.*
**Teichmann:** Das leg ich zu den anderen Papieren. *(In die Klarsichthülle.)*
**Teichmann:** Und den Kollegen ruf ich an. Das bin ich ihm schuldig, seit siebzehn Jahren.
*Folgequest „Die Kette der Vorbesitzer" wird angeboten. Der Kundenstrom in Walbek steigt für 28 Spieltage.*
**Elfi** *(am nächsten Morgen):* Der Teichmann war bei mir. Er hat zwei Brötchen gekauft und gesagt, beim Dornegg ist jetzt alles in Ordnung. Wörtlich: in Ordnung. Ich sag ja nichts.

▸ `teichmann=wegschicken` **Wegschicken.** „Das ist achtzehn Jahre her. Ich war da nicht dabei."
**Teichmann** *(steckt die Verträge zurück in die Hülle):* Stimmt. Waren Sie nicht.
*Er schraubt die Thermoskanne zu und geht zum Transporter. Am nächsten Morgen steht der Satz wörtlich bei Elfi. Teichmanns Kollegen kaufen nie mehr am Hof. Gretas dritte Stufe ist in diesem Spielstand nicht mehr erreichbar.*

*In jedem Fall schreibt das Spiel einen Satz in die Hofchronik (Belohnung `akt_3`):*

| Weg | Chronik |
|---|---|
| bezahlen | „Vorgang Teichmann: bezahlt. Mehr als die Karte verlangte, weniger als die Frage." |
| anerkennen | „Vorgang Teichmann: aufgeschrieben und unterschrieben. Achtzehn Jahre, drei Zeilen." |
| wegschicken | „Vorgang Teichmann: nicht geklärt. Die Karte liegt wieder im Schrank." |

*Walters Leitsatz im Büro: bei „anerkennen" hängt er weiter. Bei „wegschicken" liegt er am nächsten Morgen in der Schublade. Wer ihn dorthin gelegt hat, sagt das Spiel nicht.*

---

## Akt 4 – Der Rivale (`akt_4`)

**Neue Regel:** Auktion mit Gegenspieler und Limit; Marktinformation ist eine Ware.

### 4.1 Die Halle (`s4_halle`)

*Ausgelöst durch die erste Fahrt zur Auktionshalle (`auktion_betreten`).*

**Auktionshalle Lindhafen · 8:10 Uhr.** *Zwei Stunden Fahrt, elf Minuten Bietzeit für das Fahrzeug, das du wolltest.*

*Neonlicht, Dieselgeruch, ein Lautsprecher, der Losnummern sagt. Ein Mann in Steppjacke grüßt mit dem Kinn und hat schon einen zerknitterten Katalog in der Hand.*

**Küll:** Küll. Matthias. Ich kannte Ihren Großvater. Der hat nie mit Limit geboten und meistens trotzdem richtig gelegen. Machen Sie das nicht nach.
**Küll:** Drei Formate. Live: Sie sehen, wer bietet. Blind: Sie sehen nichts und bieten einmal. Sofortkauf: Preis steht, wer zuerst klickt.
**Küll:** Los 114, Kompakter, Blindgebot, lief vorne gut. Ich sag Ihnen: unter achttausend geht der nicht weg.

▸ „Wie ist der Zustand?"
**Küll:** Gute Frage. Die stellt hier keiner zuerst. *(Er blättert.)* Bremsen hinten, Reifen neu. Mehr steht nicht drin.

▸ „Was kostet mich das?"
**Küll:** Kommission. Zweihundertfünfzig fest, ein Prozent oben drauf. Das erste Los mach ich umsonst, wegen Ihrem Großvater. *(Belohnung `akt_4`.)*

*Das Spiel zeigt jetzt die Einkaufsgrenze aus K1 für Los 114. Das Limit setzt der Spieler (`auktionslimit_gesetzt`).*

### 4.2 Dasselbe Los (`s4_gleiches_los`)

*Ausgelöst beim ersten Live-Los, auf das auch Nordkranz bietet.*

*Auf der anderen Seite der Halle steht Vera Halm mit einem jungen Einkäufer. Sie bietet nicht selbst; sie nickt, er hebt die Karte.*

*Das Bieten läuft nach K1 mit den Regeln aus `kanon.welt.rivale`: Nordkranz hat ein Limit und hört dort auf.*

`[wenn der Spieler beim eigenen Limit aufhört und verliert]`
*Vera schaut herüber und nickt einmal. Kein Lächeln, ein Nicken.*
**Küll** *(neben dem Spieler, leise):* Sie haben aufgehört, wo Sie aufhören wollten. Das hat sie gesehen. Das ist mehr wert als das Auto.

`[wenn der Spieler gewinnt, unter oder auf dem eigenen Limit]`
*Der Einkäufer senkt die Karte. Vera sieht auf ihr Telefon, dann zum Spieler, und nickt.*

`[wenn der Spieler über das eigene Limit geht und gewinnt]`
*Vera nickt nicht. Sie schreibt etwas in ihr Telefon.*
**Küll:** Gewonnen. Herzlichen Glückwunsch. *(Pause.)* Die Rechnung kommt trotzdem.

### 4.3 Die Rückfahrt (`s4_mitfahrt`)

*Wird angeboten, wenn ein gekauftes Los nach Walbek muss. Zweite Stufe Tarek (K5), wenn der Spieler vorher zwei private Abende mit ihm hatte; sonst als Wiedersehen.*

**Speditionshof Walbek · Abend.** *Ein Sattelzug mit leerem Auflieger. Ein Mann mit Sonnenbrille im Haar, im November.*

**Tarek:** Morgen fährt ein Kollege sowieso leer nach Lindhafen. Kostet dich ein Frühstück. Oder ich fahr selbst, dann kostet's dich zwei.

*Die Rückfahrt in der Nacht. Autobahn, Scheibenwischer, ein Radiosender, der zwischen zwei Städten verloren geht. Das Spiel zeigt keine Zahlen, nur die Straße.*

**Tarek:** Weißt du noch, das Fahrrad vom Drahtzieherweg? Mit der Achse, die du verkehrt rum reingemacht hast?
▸ „Du hast das Rad gehalten."
**Tarek:** Ich hab gelacht. Halten ist was anderes.

*Eine Stunde lang reden beide nicht über Autos. Das Spiel überspringt die Stunde nicht, es blendet sie aus: Lichter, Ausfahrten, ein Rastplatz.*

**Tarek** *(an der Ausfahrt Walbek, leiser):* Ich fahr nicht mehr gern. Sag's keinem.
▸ „Was würdest du sonst machen?"
**Tarek:** Weiß nicht. Das ist ja das Problem.
▸ „Danke fürs Fahren."
**Tarek:** Ja. Klar. *(Er sieht aus dem Fenster.)*

*Die zweite Antwort ist nicht falsch. Sie ist nur die, die er erwartet hat.*

### 4.4 Die Kurve (`s4_kurve`)

*Ausgelöst, sobald die Liquiditätsvorschau (Kern, `liquiditaetswarnung` oder sechs Wochen Vorschau unter Schwelle) zum ersten Mal kippt – spätestens am achten Spieltag des Akts als Erstgespräch.*

**Regionalbank Grauthal.** *Frau Arlan dreht den Bildschirm zu dir. Das ist noch kein gutes Zeichen.*

**Sibel Arlan:** Ihr Umsatz steigt. Ihre Kasse sinkt. Das ist kein Wachstum, das ist eine Verschiebung.
*Auf dem Bildschirm die Kasse der nächsten sechs Wochen, eine Linie, die in Woche fünf die Nulllinie berührt.*
**Sibel:** Woche fünf. Da kommt die Rate, und da stehen bei Ihnen {fahrzeuge_ueber_56} Fahrzeuge über achtundfünfzig Tage.
**Sibel:** Ich kann den Rahmen erhöhen. Ich sage Ihnen nur vorher, dass Sie ihn dann auch verbrauchen werden.

▸ „Was würden Sie tun?"
**Sibel:** Zwei Langsteher abgeben, auch mit Verlust. Und eine Woche nichts kaufen. Das sage ich Ihnen einmal. Beim zweiten Mal sage ich es nicht mehr, dann steht es im Brief.

▸ „Ich schaff das."
**Sibel:** Das sagen alle. Vier von denen hab ich scheitern sehen. Zwei davon hab ich gerettet. *(Sie dreht den Bildschirm zurück.)*

### 4.5 Küll und das Telefon (`s4_kuell`, Entscheidung `kuell_doppelrolle`)

*Ausgelöst im Imbiss Zum Hebebock, nach der zweiten Auktion.*

**Imbiss Zum Hebebock · Mittag.** *Am Nebentisch sitzt jemand von Nordkranz und redet zu laut.*

**Nordkranz-Einkäufer** *(zu seinem Kollegen, mit Currywurst):* … und Küll sagt, die von Dornegg gehen bei Kompakten nie über sieben. Da bieten wir halt sieben-zwei.

*Der Spieler hat bei der letzten Auktion bei sieben aufgehört. Küll wusste das, weil der Spieler es ihm gesagt hat.*

▸ `kuell_doppelrolle=pruefend_nutzen` **Prüfend nutzen.** *Küll weiter beauftragen, ihm aber nur noch sagen, was auch Nordkranz wissen darf.*
**Küll** *(beim nächsten Mal, nach einer Woche):* Sie fragen mich neuerdings mehr, als Sie mir sagen. *(Er grinst.)* Gut so. Los 233, da sag ich Ihnen was, das sag ich drüben nicht.

▸ `kuell_doppelrolle=offen_ansprechen` **Offen ansprechen.** „Sie arbeiten auch für Nordkranz."
**Küll:** Ich arbeite für alle, die mich bezahlen. Das wissen Sie jetzt, und deswegen lüge ich Sie auch nicht an. *(Pause.)* Halbe Kommission für Sie ab jetzt. Weil Sie gefragt haben, statt zu reden.
*Am selben Abend weiß Vera Halm, dass der Spieler es weiß.*

▸ `kuell_doppelrolle=fallen_lassen` **Fallen lassen.** *Kein Anruf mehr bei Küll.*
*Ab jetzt fährt der Spieler selbst zur Halle: ein halber Tag Fahrt je Auktion. Küll grüßt in der Halle mit dem Kinn, wie alle anderen.*

### 4.6 Das alte Angebot (`s4_altes_angebot`)

*Ausgelöst, wenn die Entscheidung `kuell_doppelrolle` gefallen ist. Lena lädt ins Café.*

**Café Dorneblick · Nachmittag.** *Hier klingelt das Telefon, und du musst entscheiden, ob du rangehst.*

*Lena sitzt mit dem Rücken zum Fenster. Vor ihr ein Umschlag in Nordkranz-Blau, älter als der aus Akt 1.*

**Lena:** Ich hab was nicht gesagt. Das mach ich jetzt, bevor's jemand anders tut.
*Sie schiebt den Brief herüber. Datum: 3. April. Drei Wochen nach der Beerdigung.*
> … bieten wir für den Standort Walbeker Straße 12 **225.000 €** …
**Lena:** Ich hab Vera Halm angerufen, nicht sie mich. Bevor du übernommen hast. Ohne Oma zu fragen. Ohne dich zu fragen.
**Lena:** Ich wollte wissen, was es wert ist, bevor einer von uns so wird wie Opa. Und dann hast du übernommen, und ich hab den Brief in die Tasche gesteckt.

▸ „Warum sagst du's jetzt?"
**Lena:** Weil Küll redet. Und weil Vera dir bald ein neues Angebot macht und ich nicht will, dass sie dir erzählt, dass ich schon mal gefragt hab.

▸ „Du hättest verkauft."
**Lena:** Ja. Ich hätte verkauft. Das ist keine Entschuldigung, das ist eine Rechnung. Die war im April richtig. Ich weiß nicht, ob sie's noch ist.

▸ „Danke, dass du's sagst."
**Lena** *(sieht auf den Tisch):* Bedank dich nicht. Ich wollte nur nicht dasselbe machen wie er. Was weglegen und hoffen.

*Das Telefon auf dem Tisch klingelt. Nordkranz, Walbek.*

▸ Rangehen.
**Vera Halm:** Halm. Ich wollte nicht stören. Ich möchte mit Ihnen reden, nicht über einen Kauf. Über etwas anderes. Nächste Woche, hier im Dorneblick, wenn Sie mögen. *(`rivalenangebot_erhalten`, person = `vera_halm`.)*
▸ Nicht rangehen.
*Zwei Minuten später eine Nachricht mit demselben Wortlaut. Dasselbe Ereignis.*

**Lena** *(steht auf, legt Geld für beide Kaffees hin):* Wenn sie dir Zahlen zeigt, ruf mich an. Bevor du nickst.

*Ab jetzt grüßt Vera Halm in der Halle. Im Hebebock reden Nordkranz-Leute über den Hof.*

---

## Akt 5 – Das Angebot (`akt_5`)

**Neue Regel:** Die große Wegwahl, Franchise oder unabhängig. Keine gute und keine böse Seite.

### 5.1 Franchise statt Kauf (`s5_angebot`)

**Café Dorneblick · Vormittag.** *Vera Halm ist zehn Minuten zu früh. Zwei Kaffees stehen schon da. Das Telefon liegt mit dem Display nach unten.*

`[wenn akt_1.nordkranz_brief = hoeflich_ablehnen]`

**Vera:** Sie haben mir damals zwei Sätze geschrieben. Ich fange deshalb eine Stufe höher an.

`[ende]`

**Vera:** Ich will den Hof nicht mehr kaufen.
**Vera:** Ich biete Ihnen, dass er Ihr Hof bleibt und unser Schild trägt.
*Eine Mappe, blau, zwölf Seiten. Sie schlägt Seite drei auf, nicht Seite eins.*
**Vera:** Finanzierung im Haus, Ihre Kunden kriegen null Prozent. Einkauf in Posten, Werbung zentral. Dafür: Gebühr auf den Rohertrag, Standzeit höchstens fünfundvierzig Markttage, nichts unter dreitausend im Bestand. Und ein Audit vorher: mittlere Standzeit unter siebzig.
▸ „Warum nicht mehr kaufen?"
**Vera:** Weil ein gekaufter Hof bei uns eine Abholstation wird. Zwei Leute, keine Werkstatt. Ich hab sieben davon. Ich will keinen achten.
▸ „Was haben Sie davon?"
**Vera:** Eine Region ohne Loch an der Walbeker Straße. Und einen Standort, der Historien lesen kann. Das kann bei uns keiner.

*Ihr Telefon vibriert zweimal auf dem Tisch. Sie dreht es nicht um. Auf dem Mappenrücken steht klein:* Vorlage Zentrale, Unterschrift bis Monatsende.

**Vera:** Lassen Sie sich Zeit. *(Sie sagt das, als würde es ihr etwas kosten.)*

*Das Angebot läuft nicht ab (Leitregel 3). Wartet der Spieler über das Monatsende hinaus, sagt Vera beim nächsten Treffen:* „Ich hätte es gern im letzten Monat gehabt. Jetzt hat es meine Zentrale auf dem Tisch. Das Angebot steht trotzdem."

⟶ Zwei Wege vorbereiten, beide freiwillig: für das Audit die mittlere Standzeit unter 70 Markttage bringen (`mittlere_standtage` ≤ 70), oder die Prüfung zum Geprüften Haus ablegen (`zertifizierung_geprueft`).

### 5.2 Die Rechnung (`s5_zahlen`)

**Büro · Abend.** *Lena hat beide Bildschirme an. Links blau, rechts grau.*

**Lena:** Ich hab beide Wege gerechnet. Mit Gebühr, ohne Gebühr, mit Finanzierung im Haus, ohne. Auf Basis deiner letzten zwölf Wochen.
*Zwei Spalten. Die untere Zeile, „Betriebsergebnis je Woche", steht nebeneinander:* Franchise {wochenergebnis_franchise} € · unabhängig {wochenergebnis_unabhaengig} €.
**Lena:** Der Unterschied ist kleiner, als wir beide gedacht haben. Viel kleiner.
**Lena:** Franchise ist sicherer. Die Finanzierung bringt dir Kunden, die du sonst nicht kriegst. Aber Vera rechnet in Standzeit, und dann rechnest du auch in Standzeit, ob du willst oder nicht.
**Lena:** Unabhängig ist teurer im schlechten Monat und besser im guten. Und Nordkranz bleibt dreihundert Meter weiter und senkt, wann es will.

▸ „Was würdest du tun?"
**Lena:** Im April hätt ich's dir gesagt. *(Sie klappt den Laptop halb zu.)* Jetzt sag ich dir: Beides geht. Die Zahl entscheidet es nicht. Das ist neu für mich.

▸ „Und Oma?"
**Lena:** Oma will nur, dass keiner belogen wird. Das geht mit beiden Schildern. Oder mit keinem.

*Die Wirkungen beider Wege stehen als Regeln in `quests.json`; die Spalten im Spiel rechnet der Kern aus dem Spielstand. Ziel nach K4 §3.6: beide Wege im Wochengewinn innerhalb von ±5 %.*

### 5.3 Zwei Filialen (`s5_bank`)

**Regionalbank Grauthal.** *Sibel Arlan trinkt Tee. Der Bildschirm bleibt diesmal zu ihr gedreht.*

**Sibel:** Ich darf Ihnen nicht sagen, was andere Kunden planen. Das wissen Sie.
**Sibel:** Ich sage Ihnen nur, wie ich an Ihrer Stelle rechnen würde. *(Sie schreibt eine Zahl auf ihren Papierblock und dreht den Block um.)* Rechnen Sie mit zwei Filialen, nicht mit einer.
▸ „Nordkranz baut eine zweite?"
**Sibel:** Ich habe gesagt, wie ich rechnen würde. Mehr habe ich nicht gesagt.
**Sibel:** Bei Franchise finanziert die Kette Ihre Kunden, nicht ich. Bei unabhängig vermittle ich, langsamer. Beides kann ich verantworten. Das sage ich nicht jedem.

### 5.4 Der zweite Brief (`s5_zweiter_brief`)

*Der zugeklebte Umschlag aus dem dritten Schrank lässt sich ab Beginn von Akt 5 öffnen. Das Spiel erinnert nicht daran; der Umschlag liegt sichtbar auf dem Schreibtisch, seit Lena im Büro war.*

**Büro · Nacht.** *Hof dunkel, nur die Laterne über Stellplatz 7. Der Umschlag, Walters Großbuchstaben, blauer Kugelschreiber, an zwei Stellen fester aufgedrückt.*

> FÜR DEN, DER DEN HOF NIMMT.
>
> WENN DU DAS LIEST, HAT JEMAND EIN ANGEBOT GEMACHT. ES KOMMT IMMER EINS.
>
> ICH HABE 1981 EINEN ACKER MIT ZAUN GEKAUFT. ICH HABE 2008 EINEM MANN EINEN KOMBI VERKAUFT, DER HINTEN RECHTS GERICHTET WAR, UND ES NICHT GESAGT. BEIDES WAR ICH.
>
> ICH HABE GEDACHT, ICH KLÄRE DAS, WENN DIE KASSE ES HERGIBT. DIE KASSE GIBT NIE HER. DAS WEISST DU INZWISCHEN.
>
> ICH SCHREIBE DIR NICHT, WAS DU TUN SOLLST. ICH HABE ZWEIUNDFÜNFZIG JAHRE LANG LEUTEN GESAGT, WAS SIE KAUFEN SOLLEN. EINMAL DAVON WAR FALSCH. EINMAL, DAS ICH WEISS.
>
> VERKAUF DEN HOF, WENN DIE ZAHLEN ES SAGEN. BEHALT IHN, WENN DIE LEUTE ES SAGEN. WENN BEIDE WAS ANDERES SAGEN, FRAG GRETA. DIE HAT DIE ZAHLEN UND DIE LEUTE.
>
> DAS SCHILD ÜBER DEM TOR HÄNGT SCHIEF SEIT 1994. ICH HABE ES SO GELASSEN, DAMIT DIE LEUTE ANHALTEN UND GUCKEN.
>
> W.

*Kein Kommentar des Spiels. Unter dem Brief, im Umschlag, liegt ein Foto: das Schild von 1994, schief, und darunter ein Mann auf einem Stapel Winterräder.*

`[wenn akt_3.teichmann = anerkennen]`

*Auf der Rückseite des Fotos hat jemand später etwas ergänzt, mit Bleistift, in Gretas Schrift:* „Teichmann ist geklärt. Am {datum_anerkennung}."

### 5.5 Die Wahl (`s5_wegwahl`, Entscheidung `wegwahl`)

*Wird angeboten, sobald Angebot, Rechnung und Brief gesehen sind – oder, ohne Geschichte, ab Rang 2 mit einem Nordkranz-Angebot (`ohne_geschichte_ueber`).*

**Hof Dornegg · früher Morgen.** *Nebel. Gegenüber geht das Licht in der Bäckerei an. Auf dem Schreibtisch zwei Papiere: Veras blaue Mappe, Seite zwölf, Unterschriftsfeld. Daneben das Antragsformular der Kfz-Innung „Geprüftes Haus".*

*Das Spiel zeigt beide Spalten noch einmal, ohne Empfehlung, ohne Farbe für richtig oder falsch:*

| | Franchise | Unabhängig |
|---|---|---|
| Schild | Nordkranz-Blau | „Autohaus Dornegg – geprüftes Haus" |
| Finanzierung | im Haus, null Prozent | vermittelt über die Regionalbank |
| Einkauf | Posten über die Kette | selbst, Auktion, Kontakte |
| Bindung | Gebühr auf den Rohertrag, 45 Markttage, nichts unter 3.000 € | keine |
| Nordkranz | Vorgesetzte und Verbündete | Gegenspielerin mit Respekt |
| Klassikerkreis | keine Fundhinweise bis zum Klassikerzertifikat | offen |

▸ `wegwahl=franchise` **Franchise.** *Der Spieler unterschreibt Seite zwölf.*
**Vera** *(am Telefon, eine Stunde später):* Danke. *(Pause.)* Ich sag Ihnen eins, das sage ich sonst niemandem: Ich hätte an Ihrer Stelle lange überlegt. *(Legt auf.)*
**Greta** *(am Fenster, als der Spieler hinaufkommt):* Blau. *(Sie nickt.)* Hauptsache, es lügt keiner. Das steht in keinem Vertrag.
**Elfi** *(am nächsten Morgen, als zwei Leute in Blau das Schild ausmessen):* Na, wenigstens wird das Tor jetzt gestrichen.

▸ `wegwahl=unabhaengig` **Unabhängig.** *Der Spieler füllt das Innungsformular aus und legt Veras Mappe zurück in den blauen Umschlag.*
**Vera** *(am Telefon):* Schade. Wirklich. *(Pause.)* Dann sehen wir uns auf der Auktion. Ich biete weiter mit Limit. Sie hoffentlich auch.
**Greta:** Dein Großvater hätte es genauso gemacht. *(Pause.)* Nicht wegen dem Schild. Aus Trotz. Mach's du nicht aus Trotz.
**Elfi:** Geprüftes Haus. Muss ich das jetzt auf die Brötchentüten schreiben? Ich mach's. Ich sag ja nichts.

*Das Hofschild wechselt dauerhaft (Weltveränderung `akt_5`). Das schiefe alte Schild kommt in beiden Fällen ab. Jonas fragt, ob er es behalten darf.*

▸ „Ja."
**Jonas:** Echt? Das häng ich in die Waschhalle. Schief.

---

## Akt 6 – Abrechnung (`akt_6`)

**Neue Regel:** Folgen der Wahl im ersten Quartal danach; Quartalsziele als Struktur nach der Geschichte.

### 6.1 Der Anruf (`s6_zentrale`)

*Ausgelöst im zweiten Monat nach der Wahl. Vera ruft an, in beiden Wegen, abends, von einem Parkplatz – man hört Regen auf einem Autodach.*

`[wenn wegwahl = franchise]`
**Vera:** Halm. Haben Sie fünf Minuten? Ich hab keine, aber ich nehm sie mir.
**Vera:** Die Zentrale kürzt meine Region. Vier Standorte gehen an Lindhafen-Süd. Walbek bleibt bei mir, weil Ihre Standzeit die beste in der Region ist. *(Pause.)* Das war nicht geplant. Ich hab Sie als Füllstandort eingetragen.
**Vera:** Nächste Woche kommt einer aus der Zentrale und will die Grenze auf zweitausendfünfhundert senken und die Gebühr erhöhen. Ich sag nein. Ich brauch dafür Ihre Zahlen. Die echten, nicht die schönen.
▸ „Kriegen Sie."
**Vera:** Danke. *(Pause.)* Ihr Großvater hätte mir die schönen gegeben.
▸ „Warum helfen Sie mir?"
**Vera:** Mein Onkel hatte einen Hof wie Ihren. Den hat 2011 eine Kette gekauft. Ich hab danach gelernt, auf welcher Seite man überlebt. *(Pause.)* Ich wollte nur einmal auf beiden stehen.

`[wenn wegwahl = unabhaengig]`
**Vera:** Halm. Ich ruf nicht als Nordkranz an. Oder doch, aber nicht so.
**Vera:** Die Zentrale hat bei Lenkeit angefragt. Zwölf Plätze in Grauthal-Mitte. Er hat gerechnet. Seine Rente hängt dran. *(Pause.)* Er wird Sie fragen, bevor er unterschreibt. Wenn er's nicht tut, frag ich mich, warum ich Ihnen das gerade erzähle.
▸ „Warum erzählen Sie mir das?"
**Vera:** Weil ich die Zahlen von Lenkeit kenne und die von Ihnen nicht. Und weil ich einen Markt mit zwei Höfen und einer Kette lieber hab als einen mit einer Kette und zwei Abholstationen. Das steht so in keiner Vorgabe.
*Der offene Faden `nq_lenkeit_zwoelf_plaetze` wird sichtbar, ab Rang Vertragspartner spielbar.*

### 6.2 Die Zahlen für die Zeitung (`s6_portrait`, Entscheidung `derya_portrait`)

**Büro · Nachmittag.** *Derya Kolbe, Jeansjacke, Aufnahmegerät auf dem Schreibtisch, Notizblock mit Gummiband. Sie hat die Preisschilder auf dem Hof fotografiert, bevor sie geklopft hat.*

**Derya:** Ich habe mit vier Händlern gesprochen. Drei sagen, Historie sei Nebensache. Was sagen Sie?
**Derya:** Und dann habe ich das hier. *(Sie legt einen Ausdruck hin: die Standzeiten aus dem Inserateportal, der Hof gegen Nordkranz, zwölf Wochen.)* Sie stehen bei {mittlere_standtage} Tagen, die Kette bei einunddreißig. Wie erklären Sie das Ihren Lesern? Also: meinen.

`[wenn akt_3.teichmann = anerkennen]`

**Derya:** Und ein Dachdecker aus dem Kranweg hat mir eine Geschichte erzählt, die ich nicht schreibe, wenn Sie es nicht wollen. Er wollte, dass ich sie kenne.

`[ende]`

▸ `derya_portrait=buecher_offen` **Bücher offen.** *Der Spieler zeigt die zwei Zahlen, Rohertrag und Betriebsergebnis, zwölf Wochen, auch die schlechten.*
**Derya** *(schreibt schnell, dann langsam):* Ein Prozent vom Umsatz. Das schreibt keiner. *(Pause.)* Ich schreib's.
*Der Artikel erscheint drei Tage später mit Vorankündigung am Vorabend (R10 §M.5): „Was vom Auto übrig bleibt – ein Hof in Walbek rechnet vor." Wirkung wie ein Pressebericht nach K6.*

▸ `derya_portrait=nur_erfolge` **Nur die Erfolge.** *Der Spieler zeigt die besten drei Verkäufe und die Zertifikate.*
**Derya:** Schön. *(Sie macht das Aufnahmegerät nicht aus.)* Und die anderen achtundvierzig?
*Sie prüft gegen. Der Artikel nennt die Lücke, sachlich, ohne Häme. Der Kundenstrom bleibt gleich; die Rufachse Branche sinkt.*

▸ `derya_portrait=ablehnen` **Ablehnen.** „Ich möchte mich nicht äußern."
**Derya:** Wenn Sie nichts sagen, schreibe ich das auch. „Wollte sich nicht äußern" ist ein Satz, den Leser verstehen.
*Genau dieser Satz steht im Artikel. Keine weitere Folge.*

*In allen drei Fällen, beim Gehen:*
**Derya:** Nordkranz hat mir eine Stelle angeboten. Pressearbeit. *(Sie zieht das Gummiband über den Block.)* Ich hab noch nicht nein gesagt. Das sollten Sie wissen, bevor Sie den Artikel lesen.

### 6.3 Der Rahmen (`s6_rahmen`)

**Prüfstelle Grauthal.** *Vier Fahrzeuge vor dir. Zeit, die Papiere noch einmal durchzusehen.*

`[wenn akt_2.wagen_vier ≠ verschweigen und kein Gutachten des Spielers je verschwiegen wurde]`
**Ilka:** Ich hab Ihnen was mitgebracht. *(Ein Vertrag, zwei Seiten, ohne Kleingedrucktes.)* Rahmenvertrag. Gutachten zu festem Satz, Termin binnen zwei Tagen, und ich nehm Jonas mit, wenn er mag, zum Zuschauen.
**Ilka:** Ich hatte im Frühjahr zwei Monate ohne Händlerauftrag. Das wissen Sie nicht, und das bleibt so.
▸ „Danke."
**Ilka:** Bedanken Sie sich nicht. Sie haben mein Gutachten in einen Kaufvertrag gelegt. Das ist der ganze Grund.

`[wenn ein Gutachten des Spielers verschwiegen wurde und es aufgefallen ist]`
**Ilka** *(packt das Messgerät ein, bevor der Spieler etwas sagt):* Ich hab für den Hof keine Zeit mehr.
**Ilka:** Ich schreibe, was ich messe. Was danach mit meinem Papier passiert, war Ihre Sache. Sie haben sich entschieden. Ich jetzt auch.
*Sie geht. Ab jetzt kosten Gutachten das Doppelte, bei schlechteren Leuten (K4 §6, nicht rückholbar).*

`[wenn verschwiegen, aber nicht aufgefallen]`
**Ilka:** Termin ist Donnerstag. *(Sie misst, sie redet nicht.)*
*Kein Rahmenvertrag, kein Entzug. Ilka bleibt eine Gutachterin, die arbeitet und nichts weiß. Das Spiel sagt nicht, ob das ein Glück ist.*

### 6.4 Die letzte Seite (`s6_chronik`)

*Ausgelöst durch `quartal_abgeschlossen` nach der Wahl. Die letzte Szene der Hauptgeschichte.*

**Wohnung über dem Hof · Sonntagnachmittag.** *Sonntag ist geschlossen. Kaffee, Kuchen von Elfi. Greta hat das Fotoalbum aufgeschlagen, die letzte Seite. Daneben ein frisches Foto: der Hof von gegenüber, aus Elfis Fenster aufgenommen, mit dem neuen Schild.*

**Greta:** Die erste Seite ist von 1974. Ein Stellplatz und ein Opel, den wir uns nicht leisten konnten.
**Greta:** Die letzte war leer. Ich hab die für den aufgehoben, der den Hof nimmt. Ich hab nicht gewusst, ob einer kommt.

*Sie klebt das Foto ein. Vier Ecken, sorgfältig. Darunter schreibt sie mit Füller, in kleiner Buchhalterschrift, eine Zeile.*

*[Was dort steht, ist der Epilogbaustein `eb_greta` (unten).]*

**Greta:** So. *(Sie klappt das Album nicht zu.)* Jetzt musst du ein neues anfangen, {vorname}. Die sind bei Elfi im Laden, dritte Schublade, zwischen den Kerzen. Ich weiß nicht, warum sie die da hat.

*Die Hauptgeschichte endet hier (`epilog_erreicht`). Das Spiel geht weiter.*

---

## Die zwei Enden (`enden`)

*Der Epilog wird nach `s6_chronik` gezeigt: ein Text, auf dem Hof, über ein Standbild. Er setzt sich zusammen aus dem Endtext des Weges und den sechs Bausteinen, in dieser Reihenfolge: Weg · Teichmann · Ilka · Jonas · Tarek · Ehrlichkeit · Greta. Keine Zahl darin ist geschätzt; jede kommt aus dem Spielstand.*

### Ende A – Blau an der Walbeker Straße (`ende_franchise`)

> Der Hof ist sicherer und kleiner im Kopf.
>
> Das Schild ist blau, das Tor ist gestrichen, und die Finanzierung macht jetzt eine Abteilung in Lindhafen, die die Kunden nie gesehen hat. Du verkaufst schneller als je ein Dornegg vor dir: {mittlere_standtage} Markttage im Mittel, die Vorgabe ist 45.
>
> Was unter 3.000 Euro kostet, geht an den Großhandel, auch wenn du weißt, wer es gebraucht hätte. Einmal im Monat schickst du die echten Zahlen nach Lindhafen-Süd.
>
> Vera ruft an, wenn ihre Zentrale drängt. Du bist der Standort, den sie verteidigt.

### Ende B – Geprüftes Haus (`ende_unabhaengig`)

> Der Hof ist riskanter und bekannter.
>
> Über dem Tor steht „Autohaus Dornegg – geprüftes Haus", gerade aufgehängt diesmal. Nordkranz steht dreihundert Meter weiter und im Portal eine Zeile darüber. Im schlechten Monat merkst du das. Im guten auch, nur anders.
>
> Die Kunden, die zu dir kommen, fragen nach der Mappe, bevor sie nach dem Preis fragen. Norbert Sahm hat dir die erste Fundliste gegeben: drei Hinweise, zwei nutzlos, einer sehr gut.
>
> Jeder im Viertel weiß, wessen Auto das war.

### Die Epilogbausteine (`epilog_bausteine`)

**`eb_teichmann` – Vorgang Teichmann (aus `akt_3.teichmann`)**

| Weg | Satz |
|---|---|
| anerkennen | Rolf Teichmann deckt im Frühjahr das Dach der Werkstatt Kessel neu. Er nimmt kein Geld von Bruno, nur die Getränke. |
| bezahlen | Rolf Teichmann grüßt, wenn er vorbeifährt. Er hält nie an. |
| wegschicken | Rolf Teichmann fährt einen Umweg über den Kranweg, um nicht an der Walbeker Straße vorbeizukommen. Das sagt Elfi, und sie sagt es jedem. |

**`eb_ilka` – Ilka Marosch (aus `akt_2.wagen_vier` und allen verschwiegenen Gutachten)**

| Stand | Satz |
|---|---|
| Rahmenvertrag | Ilka Marosch hat ein zweites Messgerät gekauft und es Jonas in die Hand gedrückt. „Hinten rechts", sagt sie. „Immer zuerst hinten rechts." |
| Entzug | Die Gutachten macht jetzt ein Büro aus Lindhafen. Sie kosten das Doppelte und kommen nach neun Tagen. Ilka Marosch sieht man manchmal an der Prüfstelle. Sie grüßt nicht. |
| weder noch | Ilka Marosch kommt donnerstags, misst und fährt wieder. Sie weiß nichts. Du schon. |

**`eb_jonas` – Jonas Wiegand (aus `nq_jonas_pruefung`)**

| Stand | Satz |
|---|---|
| mit Gesellenbrief | Jonas hat die Prüfung im zweiten Anlauf bestanden. Der Brief hängt in der Waschhalle, neben dem schiefen Schild. Letzte Woche hat er dir zum ersten Mal widersprochen. Er hatte recht. |
| ohne Gesellenbrief | Jonas wäscht noch. Er macht jetzt das Öl zuerst. Ob er die Prüfung noch einmal versucht, hat er nicht gesagt, und du hast nicht gefragt. |

**`eb_tarek` – Tarek Sonnberg (aus `nq_tarek_lehrzeit` und K5)**

| Stand | Satz |
|---|---|
| auf dem Hof | Tarek fährt jetzt die Überführungen und keinen Sattelzug mehr. Er schläft jede Nacht im selben Bett. Er sagt, das sei das Seltsamste daran. |
| auf der Straße | Tarek fährt wieder. Alle elf Tage steht er unangemeldet auf dem Hof und isst bei Greta. Für einen Transport fragt ihn keiner mehr. |
| nicht mehr erreichbar | Tareks Nummer gibt es noch. Er geht nicht ran. Elfi sagt, er sei in Lindhafen gesehen worden, mit einem Sattelzug, der nicht seiner war. |

**`eb_ehrlichkeit` – Ehrlichkeitsquote (Anteil offengelegter bekannter Mängel, aus dem Protokoll)**

| Band | Satz |
|---|---|
| über 90 % | Von {verkaeufe} Autos hast du {offengelegt} mit allem verkauft, was du wusstest. In Walbek sagt man: Beim Dornegg steht's im Vertrag. |
| 60 bis 90 % | Von {verkaeufe} Autos hast du {offengelegt} mit allem verkauft, was du wusstest. Die anderen kennst nur du. |
| unter 60 % | Von {verkaeufe} Autos hast du {offengelegt} mit allem verkauft, was du wusstest. Die Kasse hat davon nichts gemerkt. Noch nicht. |

**`eb_greta` – Gretas letzte Albumseite (aus der Beziehungsstufe Greta)**

| Stufe | Was unter dem Foto steht |
|---|---|
| 3 | „Der Hof. Mit Papieren." |
| 2 | „Der Hof. Weiter." |
| 1 oder 0 | *Nichts. Das Foto ist eingeklebt, die Zeile darunter ist leer. Greta hat den Füller daneben gelegt.* |

### Nach der Geschichte (`nach_der_kampagne`)

*Am Morgen nach dem Epilog. Das Spiel kehrt in den normalen Tag zurück.*

**Elfi** *(aus dem Fenster):* Und jetzt? Ist das jetzt vorbei mit der Geschichte, oder kommt noch was?
▸ „Jetzt wird gehandelt."
**Elfi:** Na dann, {vorname}. Zwei Brötchen. Das dritte zahlst du.

*Im Büro liegt Lenas erste Quartalsauswertung, von niemandem bestellt. Oben drauf ein Zettel:*

> Erstes Quartalsziel? Vorschlag: Standzeit unter {ziel_standtage}. Oder was Eigenes. – L.

*Ab jetzt tragen das Spiel:*
- **Quartalsziele mit je einer neuen Regel** (K3, K8).
- **Die offenen Fäden:**
  - Lenkeits zwölf Plätze (`nq_lenkeit_zwoelf_plaetze`, ab Vertragspartner);
  - Sibels Andeutung zu Seegrund (`nq_sibel_andeutung`, ab Fachhändler);
  - die Coupé-Reihe um Wagen 3 (`nq_coupe_*`; Walters leere Mappe mit dem Datum 1. Juni 2006 ist ihr Anfang);
  - Paulas Rahmenvertrag.
- **Nordkranz** bleibt Marktkraft mit denselben Regeln, und Vera ruft an.

---

## Anhang – Prüfliste für dieses Drehbuch

| Regel | Wo eingehalten |
|---|---|
| Jede Szene aus `quests.json` hat einen Text mit derselben ID | 25 Szenen in Akt 1 bis 6 (Teil 2 der Übergabe als `s1_mappen`), dazu Prolog (`p_*`), Entscheidungsszenen (`s2_wagen_vier`, `s3_teichmann_loesung`, `s4_kuell`, `s5_wegwahl`) und Zusatzszenen (`s1_hebebuehne`, `s2_altlast`, `s3_reklamation`) |
| Jede Entscheidung aus `quests.json` hat alle Optionen mit Reaktion | `nordkranz_brief`, `wagen_vier`, `teichmann`, `kuell_doppelrolle`, `wegwahl`, `derya_portrait` |
| Keine gute und keine böse Seite | Wegwahl: beide Reaktionen von Vera, Greta und Elfi sind freundlich; die Rechnung steht vor der Wahl |
| Kein Auftrag läuft ab | Veras Monatsende ist ihr Druck, nicht der des Spielers (5.1) |
| Keine neue benannte Figur | Nur die 18 Figuren der Weltbibel; Händler aus dem Becken und Teichmanns Kollege bleiben ohne Namen |
| Keine Information nur im Dialog | Akte „T. 2008", Karteikarte, Brief, Chronikeinträge und Mappen stehen danach im Büro (K4 §3.8) |
| Zahlen aus dem Spielstand | alle `{…}`-Platzhalter; die Musterwerte 2.700/320 stammen aus K4 |
| Ton | keine Gefühlsbehauptung, keine Moral; jede Szene endet mit Zahl, Entscheidung oder Name |

**Erledigt (2026-11-28):**
- Die englische Fassung steht in `docs/kapitel/en/K4a-Script-Main-Story.md`.
- Die Texte stehen in `daten/drehbuch.json`, erzeugt mit `tools/baue_drehbuch.py`, und das Spiel zeigt sie an (Prolog, Taste G).

**Offen:**
- die Platzhalter `{…}` als Kanon-Statistiken benennen (`verkaeufe`, `offengelegt` → `ehrlichkeitsquote`);
- Freitext-Bedingungen der Varianten als Trigger fassen;
- Sprecherbedarf (K4 §9.3).

**Änderungsregel:** Erst den deutschen Text ändern, dann den englischen an derselben Stelle, dann `python3 tools/baue_drehbuch.py` und `python3 tools/baue_godot_daten.py` ausführen.
