class_name ErfolgeFenster
extends FensterBasis
## Erfolgsbuch (AP40, K3): Erfolge je Gruppe aus erfolge.json, ausgewertet aus dem Protokoll (spiel.erfolge_ansicht).
## Nur lesen; Erfolge aendern nichts am Spiel. Verborgene Erfolge zeigen erst nach dem Erreichen ihren Namen.


func _init() -> void:
	breite = 860.0
	hoehe = 620.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


func zeichne() -> void:
	leeren(inhalt)
	var daten: Dictionary = Daten.k("erfolge")
	var a := spiel.erfolge_ansicht(daten)
	var erreicht: Array = a["erreicht"]
	inhalt.add_child(label(T.t("erfolge.buch.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("erfolge.stand.zeile", {"erreicht": erreicht.size(), "gesamt": int(a["gesamt"])}), 15))
	var namen := {}
	for g in daten["gruppen"]:
		namen[g["id"]] = str(g.get("name_" + T.sprache, g["id"]))
	for g in a["gruppen"]:
		if int(g["gesamt"]) == 0:
			continue
		inhalt.add_child(label(T.t("erfolge.gruppe.zeile", {"gruppe": namen.get(g["id"], g["id"]),
			"erreicht": int(g["erreicht"]), "gesamt": int(g["gesamt"])}).to_upper(), 12, TEXT_LEISE))
		for e in daten["erfolge"]:
			if e["gruppe"] != g["id"]:
				continue
			var hat: bool = e["id"] in erreicht
			if e.get("verborgen", false) and not hat:
				continue  # verborgen bis erreicht (K3)
			var name := str(e.get("name_" + T.sprache, e["id"]))
			var text := str(e.get("beschreibung_" + T.sprache, ""))
			inhalt.add_child(label(("✓  " if hat else "○  ") + name, 14, GUT if hat else TEXT))
			inhalt.add_child(label("     " + text, 12, TEXT_LEISE))
	if int(a["verborgen_offen"]) > 0:
		inhalt.add_child(label(T.t("erfolge.verborgen.zeile", {"anzahl": int(a["verborgen_offen"])}), 13, TEXT_LEISE))
	inhalt.add_child(label(T.t("erfolge.hinweis.zeile"), 12, TEXT_LEISE))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
