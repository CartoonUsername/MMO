class_name RangFenster
extends FensterBasis
## Haendlerrang (AP35): jetziger Rang, naechster Rang und jeder Nachweis mit Ist und Soll als Balken, dazu was der
## naechste Rang freischaltet. Nur lesen; aufgestiegen wird im Kern beim Tageswechsel.


func _init() -> void:
	breite = 760.0
	hoehe = 560.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


func _rangname(id: String) -> String:
	for r in Daten.k("kanon").get("haendlerraenge", []):
		if r["id"] == id:
			return str(r.get("name_" + T.sprache, r.get("name_de", id)))
	return id


static func nachweis_schluessel(id: String) -> String:
	return "rang.nachweis_%s.zeile" % id  # alle Nachweise: test_texte.gd


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.rang_ansicht()
	inhalt.add_child(label(T.t("rang.uebersicht.titel", {"rang": _rangname(a["rang"])}), 20, AKZENT))
	if a["naechster"] == "":
		inhalt.add_child(label(T.t("rang.ganz_oben.zeile"), 15, GUT))
	else:
		inhalt.add_child(label(T.t("rang.naechster.zeile", {"rang": _rangname(a["naechster"])}), 15))
		for n in a["nachweise"]:
			var ist := int(n["ist"])
			var soll := int(n["soll"])
			var werte := {"ist": T.eur(ist) if n["id"] == "eigenkapital_cent" else str(ist),
				"soll": T.eur(soll) if n["id"] == "eigenkapital_cent" else str(soll)}
			var z := zeile()
			z.add_child(label(T.t(nachweis_schluessel(n["id"]), werte), 14, GUT if n["erfuellt"] else TEXT, false))
			var balken := ProgressBar.new()
			balken.custom_minimum_size = Vector2(200, 16)
			balken.show_percentage = false
			balken.max_value = maxi(1, soll)
			balken.value = clampi(ist, 0, maxi(1, soll))
			balken.modulate = GUT if n["erfuellt"] else AKZENT
			z.add_child(balken)
	inhalt.add_child(label(T.t("rang.hinweis.zeile"), 12, TEXT_LEISE))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
