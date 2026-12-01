extends Testfall
## Oberflaechentexte (ap_texte_tr): Uebersetzung ueber den TranslationServer, Platzhalter, Mehrzahl, Zahlenformate,
## und jeder dynamisch gebaute Schluessel existiert (die Python-Pruefung P12 sieht nur feste Schluessel).

var ui: Dictionary


func _init() -> void:
	ui = lade_json("res://daten/kern/ui_texte.json")
	T.lade(ui)


func _hat(schluessel: String) -> bool:
	return ui["schluessel"].has(schluessel)


func test_uebersetzen_und_umschalten() -> void:
	T.setze_sprache("de")
	pruefe_gleich(T.t("hof.bestand.zeile", {"anzahl": 3}), "3 Fahrzeuge im Bestand")
	pruefe_gleich(T.tn("abschluss.fahrzeuge.zeile", 1), "1 Fahrzeug")
	pruefe_gleich(T.tn("abschluss.fahrzeuge.zeile", 4), "4 Fahrzeuge")
	pruefe_gleich(T.eur(123456789), "1.234.568 €")
	pruefe_gleich(T.eur(-50000), "-500 €")
	pruefe_gleich(T.dezimal(4.44), "4,4")
	pruefe_gleich(T.prozent(T.dezimal(12.25)), "12,3 %")
	T.setze_sprache("en")
	pruefe_gleich(T.t("hof.bestand.zeile", {"anzahl": 3}), "3 vehicles in stock")
	pruefe_gleich(T.tn("abschluss.fahrzeuge.zeile", 1), "1 car")
	pruefe_gleich(T.eur(123456789), "€1,234,568")
	pruefe_gleich(T.dezimal(4.44), "4.4")
	pruefe_gleich(T.km(12345), "12,345 km")
	T.setze_sprache("de")
	pruefe_gleich(T.t("gibt.es.nicht"), "[gibt.es.nicht]", "fehlender Schluessel ist sichtbar")


func test_dynamische_schluessel_existieren() -> void:
	var vd: Dictionary = lade_json("res://daten/kern/verhandlung.json")
	var kanon: Dictionary = lade_json("res://daten/kern/kanon.json")
	for zug in ["bedarf", "praesentation", "antwort", "uebergehen", "zugabe", "forderung", "annehmen", "halten",
			"abschliessen", "aufgeben", "inzahlung_bewerten", "inzahlung_anbieten"]:
		pruefe_wahr(_hat("verhandlung.zug_%s.meldung" % zug), "Zug " + zug)
	for t in vd["kundentypen"]:
		pruefe_wahr(_hat("verhandlung.typ_%s.beschriftung" % t["id"]), "Kundentyp " + t["id"])
	for m in kanon["welt"]["kalender"]["monate"]:
		pruefe_wahr(_hat("zeit.monat_%s.beschriftung" % m), "Monat " + m)
	for w in kanon["welt"]["kalender"]["wochentage"]:
		pruefe_wahr(_hat("zeit.wochentag_%s.beschriftung" % w), "Wochentag " + w)
	var spiel_skript: GDScript = load("res://szenen/spiel.gd")
	var konstanten := spiel_skript.get_script_constant_map()
	for eid in konstanten["EREIGNIS_TEXT"]:
		pruefe_wahr(_hat(konstanten["EREIGNIS_TEXT"][eid]), "Tagebuch " + eid)
		pruefe_wahr(kanon["ereignisse"].any(func(e): return e["id"] == eid), "Kanon-Ereignis " + eid)
	for m in konstanten["MAENGEL_TEXT"]:
		pruefe_wahr(_hat(konstanten["MAENGEL_TEXT"][m]), "Mangel " + m)
	var hof_skript: GDScript = load("res://szenen/hof.gd")
	for taste in hof_skript.get_script_constant_map()["BLICKE"]:
		pruefe_wahr(_hat(hof_skript.get_script_constant_map()["BLICKE"][taste]["name"]), "Blick")


func test_schluessel_der_handelsbildschirme() -> void:
	var modell: Dictionary = lade_json("res://daten/kern/preismodell.json")
	var insp: Dictionary = lade_json("res://daten/kern/inspektion.json")
	for bt in KernBewertung.STANDARDZUSTAND:
		pruefe_wahr(_hat("fahrzeug.bauteil_%s.beschriftung" % bt), "Bauteil " + bt)
	for q in insp["einkaufsquellen"]:
		pruefe_wahr(_hat("boerse.quelle_%s.option" % q["id"]), "Quelle " + q["id"])
	for st in modell["einkauf"]["pruefstufen"]:
		if not str(st).begins_with("_"):
			pruefe_wahr(_hat("besichtigung.stufe_%s.option" % st), "Pruefstufe " + st)
	for s in modell["preislabel"]["schwellen"]:
		pruefe_wahr(_hat("fahrzeug.label_%s.option" % s["id"]), "Preislabel " + s["id"])
	for q in modell["reparatur"]["qualitaetsfaktor"]:
		pruefe_wahr(_hat("werkstatt.qualitaet_%s.option" % q), "Qualitaet " + q)
	for art in ["hu", "preis", "fern"]:
		pruefe_wahr(_hat("boerse.risiko_%s.zeile" % art), "Risiko " + art)
	for art in ["bagatelle", "leicht", "mittel", "schwer"]:
		pruefe_wahr(_hat("besichtigung.unfall_%s.option" % art), "Unfallart " + art)
	for v in ["ruhetag", "pruefergebnis", "auktion", "angebote"]:
		pruefe_wahr(_hat("abschluss.vorschau_%s.zeile" % v), "Vorschau " + v)
	pruefe_wahr(_hat("abschluss.vorschau_werkstatt.zeile"), "Vorschau werkstatt")
	for aktion in ["hu", "aufbereitung", "auktion", "zertifizierung"]:
		pruefe_wahr(_hat("welt.aktion_%s.beschriftung" % aktion), "Ortsaktion " + aktion)
	for u in lade_json("res://daten/kern/preismodell.json")["marktindex"]["ursachen"]:
		pruefe_wahr(_hat("welt.ursache_%s.beschriftung" % u["id"]), "Marktursache " + u["id"])
	pruefe_wahr(_hat("welt.aktion_markt.beschriftung"), "Ortsaktion markt")
	for umfang in ["basis", "standard", "premium"]:
		pruefe_wahr(_hat("welt.umfang_%s.option" % umfang), "Aufbereitungsumfang " + umfang)
	for rolle in KernSpiel.EINSTELLBAR + ["hofleitung"]:  # mit Einkaeufer (AP33)
		pruefe_wahr(_hat("mitarbeiter.rolle_%s.option" % rolle), "Rolle " + rolle)
	for k in KernSpiel.INSERAT_KANAELE:
		pruefe_wahr(k == "hof" or _hat("fahrzeug.kanal_%s.option" % k), "Kanal " + k)
	for f in KernSpiel.FOTOS:
		pruefe_wahr(_hat("fahrzeug.fotos_%s.option" % f), "Fotos " + f)
	for i in KernSpiel.WERBUNG.size():
		pruefe_wahr(_hat("verkauf.werbung_%d.knopf" % i), "Werbung %d" % i)
	for arbeit in KernSpiel.KUNDENARBEITEN:
		pruefe_wahr(_hat("kundenwerkstatt.arbeit_%s.option" % arbeit), "Kundenarbeit " + arbeit)
	for n in ["eigenkapital_cent", "verkaeufe", "ruf", "stellplaetze", "hebebuehnen", "personal", "standorte", "markenvertrag"]:
		pruefe_wahr(_hat("rang.nachweis_%s.zeile" % n), "Rangnachweis " + n)
	for typ in BauFenster.BAUTYPEN:  # AP48
		pruefe_wahr(_hat(BauFenster.typ_schluessel(typ)), "Bautyp " + typ)
	for st in BauFenster.STUFEN:
		pruefe_wahr(_hat(BauFenster.stufe_schluessel(st)), "Standortstufe " + st)
	for st in ["voraussetzung", "baustelle_laeuft", "liquiditaet", "moeglich", "fertig"]:
		pruefe_wahr(_hat(BauFenster.status_schluessel(st)), "Baustatus " + st)
	for st in ["erfuellt", "abgelehnt", "verfallen", "gescheitert"]:  # AP41 Auftragsbuch
		pruefe_wahr(_hat(AuftraegeFenster.status_schluessel(st)), "Auftragsstatus " + st)
	for anlass in ["weggekauft", "preisaktion", "preiskampf", ""]:  # Tagebuch Rivalen (AP39-Fix)
		var szene: GDScript = load("res://szenen/spiel.gd")
		pruefe_wahr(_hat(szene._rivale_schluessel(anlass)), "Rivalenzeile " + anlass)
	for st in ["vertrag", "schon_vertrag", "rang_zu_niedrig", "zu_wenig_markenverkaeufe", "liquiditaet"]:
		pruefe_wahr(_hat("marke.status_%s.zeile" % st), "Markenstatus " + st)
	for produkt in KernSpiel.PRODUKTE:
		pruefe_wahr(_hat("verkauf.produkt_%s.titel" % produkt) and _hat("verkauf.produkt_%s.zeile" % produkt), "Produkt " + produkt)
	for st in KernSpiel.STIMMUNGEN:
		pruefe_wahr(_hat("mitarbeiter.stimmung_%s.option" % st), "Stimmung " + st)
	for bt in ProbefahrtListe.TESTS:
		pruefe_wahr(_hat("welt.probefahrt_test_%s.zeile" % bt), "Probefahrt-Test " + bt)


func test_schluessel_des_verhandlungsbildschirms() -> void:
	var vd: Dictionary = lade_json("res://daten/kern/verhandlung.json")
	for b in KernSpiel.ALLE_BELEGE:
		pruefe_wahr(_hat("verhandlung.beleg_%s.beschriftung" % b), "Beleg " + b)
	var felder := {}
	for t in vd["kundentypen"]:
		felder[t["leitfeld"]] = true
	for l in felder:
		pruefe_wahr(_hat("verhandlung.leitfeld_%s.zeile" % l), "Leitfeld " + l)
