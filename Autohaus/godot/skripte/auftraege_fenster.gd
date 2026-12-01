class_name AuftraegeFenster
extends FensterBasis
## Auftragsbuch (AP41, K4 Nebenquests): Angebote annehmen oder ablehnen, laufende Auftraege mit ihren Schritten
## und Entscheidungen, erledigte mit Ausgang. Texte aus quests.json, Zustand aus spiel.nebenquests_ansicht().


func _init() -> void:
	breite = 860.0
	hoehe = 620.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


func _quest(id: String) -> Dictionary:
	for q in spiel.quests.get("nebenquests", []):
		if q["id"] == id:
			return q
	return {}


static func status_schluessel(status: String) -> String:
	return "auftraege.status_%s.zeile" % status  # alle Stati: test_texte.gd


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.nebenquests_ansicht()
	inhalt.add_child(label(T.t("auftraege.buch.titel"), 20, AKZENT))
	if a["angeboten"].is_empty() and a["laufend"].is_empty() and a["erledigt"].is_empty():
		inhalt.add_child(label(T.t("auftraege.leer.zeile"), 15, TEXT_LEISE))
	for e in a["angeboten"]:
		var q := _quest(e["id"])
		inhalt.add_child(label(str(q.get("titel_" + T.sprache, e["id"])), 16, WARNUNG))
		inhalt.add_child(label(str(q.get("anlass_" + T.sprache, "")), 13))
		inhalt.add_child(label(T.t("auftraege.frist.zeile", {"tage": int(e["frist"])}), 12, TEXT_LEISE))
		var z := zeile()
		befehl_knopf(z, T.t("auftraege.annehmen.knopf"), {"art": "nebenquest", "auftrag": e["id"], "annehmen": true})
		befehl_knopf(z, T.t("auftraege.ablehnen.knopf"), {"art": "nebenquest", "auftrag": e["id"], "annehmen": false})
	for e in a["laufend"]:
		var q := _quest(e["id"])
		inhalt.add_child(label(str(q.get("titel_" + T.sprache, e["id"])), 16, AKZENT))
		inhalt.add_child(label(T.t("auftraege.laufend.zeile", {"tage": int(e["frist"]) - (spiel.spieltag() - int(e["seit"]))}),
			12, TEXT_LEISE))
		for i in (q.get("schritte", []) as Array).size():
			var st: Dictionary = q["schritte"][i]
			var fertig: bool = e["schritte"][i]["erfuellt"]
			inhalt.add_child(label(("✓  " if fertig else "○  ") + str(st.get("text_" + T.sprache, st["id"])), 13,
				GUT if fertig else TEXT))
		for ent in q.get("entscheidungen", []):
			if spiel.entscheidungen.has(e["id"] + "." + ent["id"]):
				continue
			inhalt.add_child(label(str(ent.get("frage_" + T.sprache, ent["id"])), 13, WARNUNG))
			var z := zeile()
			for o in ent["optionen"]:
				befehl_knopf(z, str(o.get("text_" + T.sprache, o["id"])),
					{"art": "entscheiden", "auftrag": e["id"], "entscheidung": ent["id"], "wahl": o["id"]})
	if not a["erledigt"].is_empty():
		inhalt.add_child(label(T.t("auftraege.erledigt.titel").to_upper(), 12, TEXT_LEISE))
		for e in a["erledigt"]:
			var q := _quest(e["id"])
			inhalt.add_child(label(T.t(status_schluessel(e["status"]), {"auftrag": str(q.get("titel_" + T.sprache, e["id"]))}),
				13, GUT if e["status"] == "erfuellt" else TEXT_LEISE))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
