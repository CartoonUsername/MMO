class_name PersonalFenster
extends FensterBasis
## Personal (AP30, K10 mitarbeiter): wer angestellt ist (Rolle, Stufe aus der eigenen Arbeit, Stimmung, Gehalt im
## Marktband), Stellen ausschreiben, Bewerbungen mit Lebenslauf, Aufbereitung im Haus. Gerechnet wird im Kern
## (ausschreiben, einstellen, gehalt_aendern, kuendigen, aufbereiten mit im_haus); die Spielszene speichert danach.

const SCHRITT_EUR := 100


func _init() -> void:
	breite = 1100.0
	hoehe = 660.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func rolle_name(rolle: String) -> String:
	var s := "mitarbeiter.rolle_%s.option" % rolle  # alle Rollen: test_texte.gd
	return T.t(s)


static func stimmung_name(st: String) -> String:
	var s := "mitarbeiter.stimmung_%s.option" % st  # alle Stimmungen: test_texte.gd
	return T.t(s)


static func umfang_name(umfang: String) -> String:
	var s := "welt.umfang_%s.option" % umfang
	return T.t(s)


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.personal_ansicht()
	inhalt.add_child(label(T.t("mitarbeiter.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("mitarbeiter.lage.zeile", {"betrag": T.eur(int(a["lohn_monat_cent"])),
		"wert": int(a["verkaeufer_promille"]) / 10}), 15))
	inhalt.add_child(label(T.t("mitarbeiter.hinweis.zeile"), 12, TEXT_LEISE))
	if (a["mitarbeiter"] as Array).is_empty():
		inhalt.add_child(label(T.t("mitarbeiter.keine.zeile"), 14, TEXT_LEISE))
	for m in a["mitarbeiter"]:
		var kasten := VBoxContainer.new()
		inhalt.add_child(kasten)
		var stimmung: String = m["stimmung"]
		kasten.add_child(label(T.t("mitarbeiter.person.zeile", {"name": m["name"], "rolle": rolle_name(m["rolle"]),
			"stufe": int(m["stufe"]), "stimmung": stimmung_name(stimmung)}), 15,
			SCHLECHT if stimmung in ["kuendigungsbereit", "unzufrieden"] else (GUT if stimmung in ["zufrieden", "begeistert"] else TEXT)))
		kasten.add_child(label(T.t("mitarbeiter.historie.zeile", {"vorgaenge": int(m["vorgaenge"]), "nacharbeit": int(m["nacharbeit"]),
			"gehalt": T.eur(int(m["gehalt_eur"]) * 100), "von": T.eur(int(m["spanne_eur"][0]) * 100),
			"bis": T.eur(int(m["spanne_eur"][1]) * 100)}), 13, TEXT_LEISE))
		if m["einarbeitung"]:
			kasten.add_child(label(T.t("mitarbeiter.in_einarbeitung.zeile"), 12, WARNUNG))
		if m["letzter_markttag"] != null:
			kasten.add_child(label(T.t("mitarbeiter.geht.zeile", {"tag": int(m["letzter_markttag"]) / spiel.faktor + 1}), 12, WARNUNG))
		if str(m["standort"]) != "":
			kasten.add_child(label(T.t("mitarbeiter.standort.zeile", {"ort": T.t(ZweigFenster.titel_schluessel(m["standort"]))}), 12, TEXT_LEISE))
		var k := zeile(kasten)
		var gehalt := int(m["gehalt_eur"])
		befehl_knopf(k, T.t("mitarbeiter.mehr_gehalt.knopf", {"betrag": T.eur(SCHRITT_EUR * 100)}),
			{"art": "gehalt_aendern", "mitarbeiter": m["id"], "gehalt_eur": gehalt + SCHRITT_EUR})
		befehl_knopf(k, T.t("mitarbeiter.weniger_gehalt.knopf", {"betrag": T.eur(SCHRITT_EUR * 100)}),
			{"art": "gehalt_aendern", "mitarbeiter": m["id"], "gehalt_eur": gehalt - SCHRITT_EUR}, gehalt > SCHRITT_EUR)
		if m["rolle"] != "hofleitung" and m["letzter_markttag"] == null:
			befehl_knopf(k, T.t("mitarbeiter.kuendigen.knopf"), {"art": "kuendigen", "mitarbeiter": m["id"]})
	inhalt.add_child(label(T.t("mitarbeiter.ausschreiben.titel"), 16, AKZENT))
	var frei := spiel.rang_frei("festanstellung")  # gesperrt mit Grund statt Ablehnung nach dem Klick
	if not frei:
		inhalt.add_child(label(T.grund("rang_zu_niedrig"), 13, WARNUNG))
	var reihe := HFlowContainer.new()
	inhalt.add_child(reihe)
	for rolle in KernSpiel.EINSTELLBAR:
		befehl_knopf(reihe, T.t("mitarbeiter.ausschreiben.knopf", {"rolle": rolle_name(rolle),
			"kosten": T.eur(int(KernSpiel.PERSONAL["anzeige_eur"]) * 100)}), {"art": "ausschreiben", "rolle": rolle},
			frei and not (a["bewerber"] as Array).any(func(x): return x["rolle"] == rolle))
	if not (a["bewerber"] as Array).is_empty():
		inhalt.add_child(label(T.t("mitarbeiter.bewerber.titel"), 16, AKZENT))
	for x in a["bewerber"]:
		var kasten := VBoxContainer.new()
		inhalt.add_child(kasten)
		kasten.add_child(label(T.t("mitarbeiter.bewerber.zeile", {"name": x["name"], "rolle": rolle_name(x["rolle"]),
			"jahre": int(x["erfahrung_jahre"]), "stufe": int(x["stufe"])}), 15))
		var k := zeile(kasten)
		k.add_child(label(T.t("mitarbeiter.bewerber_historie.zeile", {"vorgaenge": int(x["vorgaenge"]), "nacharbeit": int(x["nacharbeit"]),
			"wunsch": T.eur(int(x["wunsch_eur"]) * 100)}), 13, TEXT_LEISE, false))
		befehl_knopf(k, T.t("mitarbeiter.einstellen_fuer.knopf", {"gehalt": T.eur(int(x["wunsch_eur"]) * 100)}),
			{"art": "einstellen", "bewerber": x["id"], "gehalt_eur": int(x["wunsch_eur"])}, frei)
	if not spiel.stellen("aufbereiter").is_empty():
		inhalt.add_child(label(T.t("mitarbeiter.aufbereitung.titel"), 16, AKZENT))
		for p in spiel.bestand:
			if p.has("standort") or spiel._blockiert(p) != "" or str(p["fahrzeug"].get("aufbereitung", "keine")) != "keine":
				continue
			inhalt.add_child(label(fahrzeug_text(p["fahrzeug"]), 13, TEXT))
			var z := HFlowContainer.new()
			inhalt.add_child(z)
			for umfang in ["basis", "standard", "premium"]:
				befehl_knopf(z, T.t("mitarbeiter.aufbereiten.knopf", {"umfang": umfang_name(umfang)}),
					{"art": "aufbereiten", "fahrzeug": p["id"], "umfang": umfang, "im_haus": true})
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
