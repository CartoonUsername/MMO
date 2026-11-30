class_name VerkaufFenster
extends FensterBasis
## Verkauf & Bank (AP31): Bankpartner fuer Finanzierung und Leasing, Zusatzprodukte im Verkaufsgespraech ein- und
## ausschalten, was das bisher gebracht hat. Gerechnet wird im Kern (bankpartner, zusatzprodukt).


func _init() -> void:
	breite = 900.0
	hoehe = 560.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func produkt_titel(produkt: String) -> String:
	var s := "verkauf.produkt_%s.titel" % produkt  # alle Produkte: test_texte.gd
	return T.t(s)


static func produkt_text(produkt: String) -> String:
	var s := "verkauf.produkt_%s.zeile" % produkt
	return T.t(s)


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.verkaufsplus_ansicht()
	inhalt.add_child(label(T.t("verkauf.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("verkauf.bilanz.zeile", {"betrag": T.eur(int(a["erloes_cent"])), "vermittelt": int(a["vermittelt"]),
		"zusatz": int(a["zusatz"])}), 15))
	inhalt.add_child(label(T.t("verkauf.bank.titel"), 16, AKZENT))
	if a["bank"]:
		inhalt.add_child(label(T.t("verkauf.bank_aktiv.zeile"), 14, GUT))
	else:
		inhalt.add_child(label(T.t("verkauf.bank_hinweis.zeile", {"anzahl": int(a["mindest_verkaeufe"]),
			"bisher": int(a["verkaeufe"])}), 13, TEXT_LEISE))
		befehl_knopf(zeile(), T.t("verkauf.bank.knopf"), {"art": "bankpartner"},
			int(a["verkaeufe"]) >= int(a["mindest_verkaeufe"]))
	inhalt.add_child(label(T.t("verkauf.zusatz.titel"), 16, AKZENT))
	for produkt in KernSpiel.PRODUKTE:
		var d: Dictionary = a["produkte"][produkt]
		var kasten := VBoxContainer.new()
		inhalt.add_child(kasten)
		var z := zeile(kasten)
		z.add_child(label(produkt_titel(produkt), 15, GUT if d["an"] else TEXT, false))
		befehl_knopf(z, T.t("verkauf.aus.knopf" if d["an"] else "verkauf.an.knopf"),
			{"art": "zusatzprodukt", "produkt": produkt, "an": not d["an"]})
		kasten.add_child(label(T.t("verkauf.produkt_daten.zeile", {"von": T.eur(int(d["erloes_eur"][0]) * 100),
			"bis": T.eur(int(d["erloes_eur"][1]) * 100), "aufwand": int(d["aufwand_promille"]) / 10,
			"quote": int(d["quote_promille"]) / 10}), 13, TEXT_LEISE))
		kasten.add_child(label(produkt_text(produkt), 12, TEXT_LEISE))
	if spiel.konfig.get("inserate", false):
		inhalt.add_child(label(T.t("verkauf.werbung.titel"), 16, AKZENT))
		var w := spiel.inserate_ansicht()
		inhalt.add_child(label(T.t("verkauf.werbung_bisher.zeile", {"betrag": T.eur(int(w["werbung_kosten_cent"]))}), 13, TEXT_LEISE))
		var reihe := HFlowContainer.new()
		inhalt.add_child(reihe)
		for i in KernSpiel.WERBUNG.size():
			var d: Dictionary = KernSpiel.WERBUNG[i]
			var stufe_schluessel := "verkauf.werbung_%d.knopf" % i  # alle Stufen: test_texte.gd
			var k := befehl_knopf(reihe, T.t(stufe_schluessel, {"kosten": T.eur(int(d["kosten_eur"]) * 100),
				"wert": int(d["promille"]) / 10}), {"art": "werbung", "stufe": i}, i != int(w["werbung"]))
			k.toggle_mode = true
			k.button_pressed = i == int(w["werbung"])
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
