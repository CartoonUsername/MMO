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
	_rekorde(daten)
	_sammlungen(daten)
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


## Bestleistungen und laengste Serien (AUT-7, K3), aus spiel.rekorde_ansicht. Nur lesen.
func _rekorde(daten: Dictionary) -> void:
	var r := spiel.rekorde_ansicht(daten)
	var namen := {}
	for b in daten["bestleistungen"]:
		namen[b["statistik"]] = str(b.get("name_" + T.sprache, b["statistik"]))
	for s in daten["serien"]:
		namen[s["id"]] = str(s.get("name_" + T.sprache, s["id"]))
	inhalt.add_child(label(T.t("erfolge.bestleistungen.titel").to_upper(), 12, TEXT_LEISE))
	for b in r["bestleistungen"]:
		var name: String = namen.get(b["statistik"], b["statistik"])
		if b["wert"] == null or int(b["wert"]) == 0:  # 0 ist kein Rekord
			inhalt.add_child(label("○  " + T.t("erfolge.rekord_offen.zeile", {"name": name}), 13, TEXT_LEISE))
			continue
		inhalt.add_child(label("★  " + T.t("erfolge.rekord.zeile", {"name": name,
			"wert": _wert(int(b["wert"]), str(b["einheit"]))}), 14, TEXT))
	inhalt.add_child(label(T.t("erfolge.serien.titel").to_upper(), 12, TEXT_LEISE))
	for s in r["serien"]:
		var n := int(s["beste"])
		inhalt.add_child(label(("★  " if n > 0 else "○  ") + T.t("erfolge.serie.zeile",
			{"name": namen.get(s["id"], s["id"]), "anzahl": n}), 13, TEXT if n > 0 else TEXT_LEISE))


static func _wert(w: int, einheit: String) -> String:
	match einheit:
		"eur":
			return T.eur(w * 100)
		"prozent":
			return T.prozent(w)
		"tage":
			return T.t("erfolge.einheit_tage.zeile", {"anzahl": w})
		"stufen":
			return T.t("erfolge.einheit_stufe.zeile", {"wert": w})
	return T.zahl(w)


## Sammlungen (AP55, K3): je spielbarem Album die gefuellten Felder, aus spiel.sammlungen_ansicht. Nur lesen.
func _sammlungen(daten: Dictionary) -> void:
	var alben := {}
	for s in daten["sammlungen"]:
		alben[s["id"]] = s
	inhalt.add_child(label(T.t("erfolge.sammlungen.titel").to_upper(), 12, TEXT_LEISE))
	for a in spiel.sammlungen_ansicht():
		var k3: Dictionary = alben.get(a["id"], {})
		var gefuellt: Array = a["gefuellt"]
		var voll := gefuellt.size() == (a["felder"] as Array).size()
		inhalt.add_child(label(("★  " if voll else "○  ") + T.t("erfolge.album.zeile", {"album": str(k3.get("name_" + T.sprache, a["id"])),
			"gefuellt": gefuellt.size(), "gesamt": (a["felder"] as Array).size()}), 14, GUT if voll else TEXT))
		var teile: Array = []
		for e in k3.get("einlagestellen", []):
			teile.append(("✓ " if e["id"] in gefuellt else "· ") + str(e.get("name_" + T.sprache, e["id"])))
		inhalt.add_child(label("     " + "   ".join(teile), 12, TEXT_LEISE))
