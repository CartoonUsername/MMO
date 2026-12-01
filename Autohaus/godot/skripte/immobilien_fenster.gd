class_name ImmobilienFenster
extends FensterBasis
## Grundstuecke und Immobilien (AP28): Grundbesitz, Beleihung und Abstellplaetze oben, darunter jedes
## Grundstueck der Region mit Lage, Nutzung, Wert und den Handlungen, die sein Stand erlaubt (kaufen, pachten,
## verpachten, verkaufen). Gerechnet wird im Kern (Befehl "grundstueck"); die Spielszene speichert danach.


func _init() -> void:
	breite = 1060.0
	hoehe = 620.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func titel_schluessel(gid: String) -> String:
	return "immobilien.%s.titel" % gid


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.immobilien_ansicht()
	inhalt.add_child(label(T.t("immobilien.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("immobilien.lage.zeile", {"wert": T.eur(int(a["grundbesitz_cent"])),
		"hof": T.eur(int(a["hof_wert_cent"])), "beleihung": T.eur(int(a["beleihung_cent"])),
		"plaetze": int(a["abstellplaetze"])}), 15))
	inhalt.add_child(label(T.t("immobilien.nebenkosten.hinweis"), 12, TEXT_LEISE))
	for gid in a["grundstuecke"]:  # mit Immobilienmarkt (AP50) auch die neuen, sobald sie zu haben sind
		var g: Dictionary = a["grundstuecke"][gid]
		var kasten := VBoxContainer.new()
		inhalt.add_child(kasten)
		var kopf := zeile(kasten)
		var status: String = g["status"]
		kopf.add_child(label(T.t(titel_schluessel(gid)), 16, TEXT, false))
		var status_schluessel := "immobilien.status_%s.zeile" % status
		kopf.add_child(label(T.t(status_schluessel), 14, GUT if status in ["eigen", "gepachtet", "verpachtet"] else TEXT_LEISE, false))
		var nutzung_schluessel := "immobilien.nutzung_%s.zeile" % g["nutzung"]
		kasten.add_child(label("%s  ·  %s" % [T.t("immobilien.flaeche.zeile", {"qm": int(g["qm"]), "wert": T.eur(int(g["wert_cent"]))}),
			T.t(nutzung_schluessel, {"plaetze": int(g["plaetze"])})], 13, TEXT_LEISE))
		var k := zeile(kasten)
		match status:
			"frei":
				befehl_knopf(k, T.t("immobilien.kaufen.knopf", {"betrag": T.eur(int(g["kaufpreis_cent"]))}),
					{"art": "grundstueck", "grundstueck": gid, "aktion": "kaufen"}, int(g["kaufpreis_cent"]) <= spiel.kasse_cent)
				befehl_knopf(k, T.t("immobilien.pachten.knopf", {"betrag": T.eur(int(g["pacht_cent"]))}),
					{"art": "grundstueck", "grundstueck": gid, "aktion": "pachten"})
			"eigen":
				var leer := not spiel.grundstueck_bebaut(gid)  # bebaut: weder verpachten noch verkaufen
				befehl_knopf(k, T.t("immobilien.verpachten.knopf", {"betrag": T.eur(int(g["verpachtung_cent"]))}),
					{"art": "grundstueck", "grundstueck": gid, "aktion": "verpachten"}, leer)
				befehl_knopf(k, T.t("immobilien.verkaufen.knopf", {"betrag": T.eur(_erloes(int(g["wert_cent"])))}),
					{"art": "grundstueck", "grundstueck": gid, "aktion": "verkaufen"}, leer)
				if not leer:
					kasten.add_child(label(T.grund("bebaut"), 12, TEXT_LEISE))
			"verpachtet":
				befehl_knopf(k, T.t("immobilien.verpachtung_beenden.knopf"), {"art": "grundstueck", "grundstueck": gid,
					"aktion": "verpachtung_beenden"})
				befehl_knopf(k, T.t("immobilien.verkaufen.knopf", {"betrag": T.eur(_erloes(int(g["wert_cent"])))}),
					{"art": "grundstueck", "grundstueck": gid, "aktion": "verkaufen"})
			"gepachtet":
				befehl_knopf(k, T.t("immobilien.pacht_beenden.knopf"), {"art": "grundstueck", "grundstueck": gid,
					"aktion": "pacht_beenden"})
	inhalt.add_child(label(T.t("immobilien.nachbar.zeile"), 12, TEXT_LEISE))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)


static func _erloes(wert: int) -> int:
	return wert - KernRechnen.teile_gerundet(wert * int(KernSpiel.IMMO["verkauf_promille"]), 1000)
