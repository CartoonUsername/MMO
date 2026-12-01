class_name MarkeFenster
extends FensterBasis
## Markenvertrag (AP36): Marken mit Verkaeufen und Status, Vertrag schliessen oder kuendigen, Quartalsziel, Bonus,
## Neuwagen-Kontingent des Marktmonats. Gerechnet wird im Kern (markenvertrag, neuwagen_kaufen).


func _init() -> void:
	breite = 960.0
	hoehe = 620.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func status_schluessel(status: String) -> String:
	return "marke.status_%s.zeile" % status  # alle Stati: test_texte.gd


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.marke_ansicht()
	var mv: Dictionary = KernSpiel.MARKENVERTRAG
	inhalt.add_child(label(T.t("marke.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("marke.hinweis.zeile", {"anzahl": int(mv["markenverkaeufe_min"]),
		"kosten": T.eur(int(mv["einstieg_eur"]) * 100), "gebuehr": T.eur(int(mv["ci_gebuehr_eur_monat"]) * 100),
		"ziel": int(mv["quartalsziel"])}), 12, TEXT_LEISE))
	if str(a["vertrag"]) != "":
		var name: String = kanon["marken"][a["vertrag"]].get("name", a["vertrag"])
		inhalt.add_child(label(T.t("marke.vertrag.zeile", {"marke": name, "verkauft": int(a["quartal_verkauft"]),
			"ziel": int(a["quartalsziel"]), "abmahnungen": int(a["abmahnungen"]), "bonus": T.eur(int(a["bonus_cent"]))}), 15, GUT))
		inhalt.add_child(label(T.t("marke.kontingent.titel"), 16, AKZENT))
		for x in a["kontingent"]:
			var z := zeile()
			z.add_child(label(T.t("marke.neuwagen.zeile", {"fahrzeug": fahrzeug_text(x), "preis": T.eur(int(x["preis_cent"])),
				"wert": T.eur(int(x["marktwert_cent"]))}), 13, TEXT, false))
			befehl_knopf(z, T.t("marke.neuwagen_kaufen.knopf"), {"art": "neuwagen_kaufen", "auto": x["id"]},
				int(x["preis_cent"]) <= spiel.kasse_cent)
		befehl_knopf(zeile(), T.t("marke.kuendigen.knopf"), {"art": "markenvertrag", "marke": a["vertrag"], "kuendigen": true})
	inhalt.add_child(label(T.t("marke.marken.titel"), 16, AKZENT))
	for m in a["marken"]:
		var d: Dictionary = a["marken"][m]
		var z := zeile()
		z.add_child(label(T.t("marke.marke.zeile", {"marke": kanon["marken"][m].get("name", m), "verkauft": int(d["verkauft"])}),
			14, TEXT, false))
		if d["status"] == "moeglich":
			befehl_knopf(z, T.t("marke.schliessen.knopf"), {"art": "markenvertrag", "marke": m})
		else:
			z.add_child(label(T.t(status_schluessel(d["status"])), 13, TEXT_LEISE, false))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
