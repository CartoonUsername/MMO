class_name EinkaufFenster
extends FensterBasis
## Einkauf (AP33): Auftrag fuer den Einkaeufer (Segmente, Hoechstpreis, Hoechst-km) und die Pakete der
## Leasinggesellschaft. Gerechnet wird im Kern (einkaufsauftrag, paket_kaufen); die Spielszene speichert danach.

var segmente: Array = []
var max_preis := 9000
var max_km := 150000


func _init() -> void:
	breite = 980.0
	hoehe = 620.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	var a: Variant = p_spiel.einkauf["auftrag"]
	if a != null:
		segmente = (a["segmente"] as Array).duplicate()
		max_preis = int(a["max_preis_eur"])
		max_km = int(a["max_km"])
	zeige(p_spiel, p_kanon)


func _segmentname(seg: String) -> String:
	var d: Dictionary = kanon["segmente"].get(seg, {})
	return str(d.get("name_" + T.sprache, d.get("name_de", seg)))


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.einkauf_ansicht()
	inhalt.add_child(label(T.t("einkauf.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("einkauf.auftrag.titel"), 16, AKZENT))
	if int(a["einkaeufer"]) == 0:
		inhalt.add_child(label(T.t("einkauf.kein_einkaeufer.zeile"), 13, WARNUNG))
	if a["auftrag"] != null:
		inhalt.add_child(label(T.t("einkauf.auftrag_aktiv.zeile", {"preis": T.eur(int(a["auftrag"]["max_preis_eur"]) * 100),
			"km": T.km(int(a["auftrag"]["max_km"]))}), 13, GUT))
	var seg := HFlowContainer.new()
	inhalt.add_child(seg)
	for s in kanon["segmente"]:
		var k := knopf(seg, _segmentname(s), func(): _segment_umschalten(s))
		k.toggle_mode = true
		k.button_pressed = s in segmente
	var z := zeile()
	knopf(z, "-", func(): max_preis = maxi(1000, max_preis - 1000); zeichne())  # text-ok
	z.add_child(label(T.t("einkauf.preis.zeile", {"preis": T.eur(max_preis * 100)}), 14, TEXT, false))
	knopf(z, "+", func(): max_preis += 1000; zeichne())  # text-ok
	knopf(z, "-", func(): max_km = maxi(20000, max_km - 20000); zeichne())  # text-ok
	z.add_child(label(T.t("einkauf.km.zeile", {"km": T.km(max_km)}), 14, TEXT, false))
	knopf(z, "+", func(): max_km += 20000; zeichne())  # text-ok
	var k2 := zeile()
	befehl_knopf(k2, T.t("einkauf.erteilen.knopf"), {"art": "einkaufsauftrag", "segmente": segmente.duplicate(),
		"max_preis_eur": max_preis, "max_km": max_km})
	if a["auftrag"] != null:
		befehl_knopf(k2, T.t("einkauf.aufheben.knopf"), {"art": "einkaufsauftrag", "aus": true})
	inhalt.add_child(label(T.t("einkauf.pakete.titel"), 16, AKZENT))
	if (a["pakete"] as Array).is_empty():
		inhalt.add_child(label(T.t("einkauf.keine_pakete.zeile"), 13, TEXT_LEISE))
	var paket_frei := spiel.rang_frei("leasingpakete")
	if not paket_frei and not (a["pakete"] as Array).is_empty():
		inhalt.add_child(label(T.grund("rang_zu_niedrig"), 13, WARNUNG))
	for p in a["pakete"]:
		var kasten := VBoxContainer.new()
		inhalt.add_child(kasten)
		var kopf := zeile(kasten)
		kopf.add_child(label(T.tn("einkauf.paket.zeile", (p["autos"] as Array).size(), {"preis": T.eur(int(p["preis_cent"])),
			"summe": T.eur(int(p["summe_cent"])), "wert": T.eur(int(p["marktwert_cent"]))}), 15, TEXT, false))
		befehl_knopf(kopf, T.t("einkauf.paket_kaufen.knopf"), {"art": "paket_kaufen", "paket": p["id"]},
			paket_frei and int(p["preis_cent"]) <= spiel.kasse_cent)
		for auto in p["autos"]:
			kasten.add_child(label(T.t("einkauf.paket_auto.zeile", {"fahrzeug": fahrzeug_text(auto), "forderung": T.eur(int(auto["forderung_cent"]))}),
				12, TEXT_LEISE))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)


func _segment_umschalten(s: String) -> void:
	if s in segmente:
		segmente.erase(s)
	else:
		segmente.append(s)
	zeichne()
