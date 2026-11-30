class_name RivalenFenster
extends FensterBasis
## Rivalen (AP38): die zwei Konkurrenten mit Segmenten, laufender Preisaktion und weggekauften Angeboten, dazu ihre
## Ankaufangebote fuer deine Langsteher. Gerechnet wird im Kern (rivalenangebot).


func _init() -> void:
	breite = 900.0
	hoehe = 560.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


func _segmentname(seg: String) -> String:
	var d: Dictionary = kanon["segmente"].get(seg, {})
	return str(d.get("name_" + T.sprache, d.get("name_de", seg)))


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.rivalen_ansicht()
	inhalt.add_child(label(T.t("rivalen.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("rivalen.hinweis.zeile"), 12, TEXT_LEISE))
	for r in a["rivalen"]:
		var segmente: Array = (r["segmente"] as Array).map(func(s): return _segmentname(s))
		inhalt.add_child(label(str(r["name"]), 16, TEXT))
		inhalt.add_child(label(T.t("rivalen.schwerpunkt.zeile", {"segmente": ", ".join(segmente), "anzahl": int(r["weggekauft"])}), 13, TEXT_LEISE))
		if int(r["aktion_bis_tag"]) > 0:
			inhalt.add_child(label(T.t("rivalen.preisaktion.zeile", {"tag": int(r["aktion_bis_tag"])}), 13, SCHLECHT))
	inhalt.add_child(label(T.t("rivalen.angebote.titel"), 16, AKZENT))
	if (a["angebote"] as Array).is_empty():
		inhalt.add_child(label(T.t("rivalen.keine_angebote.zeile"), 13, TEXT_LEISE))
	for x in a["angebote"]:
		var p: Variant = KernSpiel._suche(spiel.bestand, x["fahrzeug"])
		if p == null:
			continue
		var name := str(KernSpiel._rivale(x["rivale"])["name"])
		var z := zeile()
		z.add_child(label(T.t("rivalen.angebot.zeile", {"rivale": name, "fahrzeug": fahrzeug_text(p["fahrzeug"]),
			"preis": T.eur(int(x["preis_cent"])), "tag": int(x["bis_markttag"]) / spiel.faktor + 1}), 13, TEXT, false))
		befehl_knopf(z, T.t("rivalen.annehmen.knopf"), {"art": "rivalenangebot", "angebot": x["id"], "annehmen": true})
		befehl_knopf(z, T.t("rivalen.ablehnen.knopf"), {"art": "rivalenangebot", "angebot": x["id"], "annehmen": false})
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
