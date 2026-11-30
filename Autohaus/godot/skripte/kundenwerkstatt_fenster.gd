class_name KundenwerkstattFenster
extends FensterBasis
## Kundenwerkstatt (AP34): heutige Anfragen annehmen oder ablehnen, laufende Kundenauftraege mit Abholtermin und wer
## daran arbeitet, Bilanz. Gerechnet wird im Kern (kundenauftrag); die Spielszene speichert danach.


func _init() -> void:
	breite = 900.0
	hoehe = 600.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func arbeit_name(arbeit: String) -> String:
	var s := "kundenwerkstatt.arbeit_%s.option" % arbeit  # alle Arbeiten: test_texte.gd
	return T.t(s)


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.kundenwerkstatt_ansicht()
	inhalt.add_child(label(T.t("kundenwerkstatt.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("kundenwerkstatt.bilanz.zeile", {"betrag": T.eur(int(a["erloes_cent"])), "erledigt": int(a["erledigt"]),
		"spaet": int(a["verspaetet"])}), 15))
	inhalt.add_child(label(T.t("kundenwerkstatt.hinweis.zeile"), 12, TEXT_LEISE))
	inhalt.add_child(label(T.t("kundenwerkstatt.anfragen.titel"), 16, AKZENT))
	if (a["anfragen"] as Array).is_empty():
		inhalt.add_child(label(T.t("kundenwerkstatt.keine_anfragen.zeile"), 13, TEXT_LEISE))
	for x in a["anfragen"]:
		var z := zeile()
		z.add_child(label(T.tn("kundenwerkstatt.anfrage.zeile", int(x["markttage"]), {"arbeit": arbeit_name(x["arbeit"]),
			"erloes": T.eur(int(x["erloes_cent"]))}), 14, TEXT, false))
		befehl_knopf(z, T.t("kundenwerkstatt.annehmen.knopf"), {"art": "kundenauftrag", "auftrag": x["id"], "annehmen": true})
		befehl_knopf(z, T.t("kundenwerkstatt.ablehnen.knopf"), {"art": "kundenauftrag", "auftrag": x["id"], "annehmen": false})
	inhalt.add_child(label(T.t("kundenwerkstatt.laufend.titel"), 16, AKZENT))
	for w in a["laufend"]:
		var wer: String = w["mitarbeiter"]
		var name := T.t("kundenwerkstatt.inhaber.zeile") if wer == "inhaber" else str(KernSpiel._suche(spiel.personal["stellen"], wer)["name"])
		var spaet := spiel.markttag > int(w["frist_markttag"])
		inhalt.add_child(label(T.tn("kundenwerkstatt.laeuft.zeile", int(w["rest_markttage"]), {"arbeit": arbeit_name(w["arbeit"]),
			"tag": int(w["frist_markttag"]) / spiel.faktor + 1, "wer": name}), 13, SCHLECHT if spaet else TEXT))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
