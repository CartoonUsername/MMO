class_name EinstellungenFenster
extends FensterBasis
## Einstellungen (ap_hauptmenue): Sprache, Lautstaerke, Vollbild, Einstieg erneut zeigen. Speichert sofort.

signal geaendert


func _init() -> void:
	breite = 660.0
	hoehe = 560.0


func oeffne() -> void:
	zeige(null, {})


func zeichne() -> void:
	leeren(inhalt)
	var w := Einstellungen.lade()
	inhalt.add_child(label(T.t("einstellung.uebersicht.titel"), 18, AKZENT))
	var z1 := zeile()
	z1.add_child(label(T.t("einstellung.sprache.beschriftung"), 15, TEXT, false))
	var anders := "en" if w["sprache"] == "de" else "de"
	knopf(z1, T.t("einstellung.andere_sprache.option"), func(): _setze("sprache", anders))
	var z2 := zeile()
	z2.add_child(label(T.t("einstellung.lautstaerke.beschriftung"), 15, TEXT, false))
	var regler := HSlider.new()
	regler.min_value = 0.0
	regler.max_value = 1.0
	regler.step = 0.05
	regler.value = float(w["lautstaerke"])
	regler.custom_minimum_size.x = 240
	regler.value_changed.connect(func(v): _setze("lautstaerke", v, false))
	z2.add_child(regler)
	var z3 := zeile()
	z3.add_child(label(T.t("einstellung.vollbild.beschriftung"), 15, TEXT, false))
	knopf(z3, T.t("einstellung.an.option") if not w["vollbild"] else T.t("einstellung.aus.option"),
		func(): _setze("vollbild", not w["vollbild"]))
	var z4 := zeile()
	z4.add_child(label(T.t("einstellung.einstieg.beschriftung"), 15, TEXT, false))
	knopf(z4, T.t("einstellung.einstieg_zeigen.knopf"), func(): _setze("einstieg_uebersprungen", false),
		w["einstieg_uebersprungen"])
	var z5 := zeile()
	z5.add_child(label(T.t("einstellung.dialoge.beschriftung"), 15, TEXT, false))
	var kurz := str(w["dialoge"]) != "ausfuehrlich"
	knopf(z5, T.t("einstellung.dialoge_ausfuehrlich.option") if kurz else T.t("einstellung.dialoge_kurz.option"),
		func(): _setze("dialoge", "ausfuehrlich" if kurz else "kurz"))
	# Grafikstufe (AP66): vier Knoepfe, die aktuelle Stufe ist ausgegraut
	var zg := zeile()
	zg.add_child(label(T.t("einstellung.grafik.beschriftung"), 15, TEXT, false))
	var namen := {"niedrig": T.t("einstellung.grafik_niedrig.option"), "mittel": T.t("einstellung.grafik_mittel.option"),
		"hoch": T.t("einstellung.grafik_hoch.option"), "ultra": T.t("einstellung.grafik_ultra.option")}
	for stufe in Einstellungen.GRAFIKSTUFEN:
		var s: String = stufe
		knopf(zg, namen[s], func(): _setze("grafik", s), str(w["grafik"]) != s)
	inhalt.add_child(label(T.t("einstellung.grafik.hinweis"), 12, TEXT_LEISE))
	# F17: getrennte, ausdrueckliche Erlaubnis fuer die lokale Messdatei (Vorgabe aus, nichts wird gesendet)
	inhalt.add_child(label(T.t("einstellung.messung.hinweis"), 12, TEXT_LEISE))
	var z6 := zeile()
	z6.add_child(label(T.t("einstellung.messung.beschriftung"), 15, TEXT, false))
	knopf(z6, T.t("einstellung.an.option") if not w["messung_lokal"] else T.t("einstellung.aus.option"),
		func(): _setze("messung_lokal", not w["messung_lokal"]))
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)


func _setze(schluessel: String, wert: Variant, neu_zeichnen: bool = true) -> void:
	Einstellungen.setze(schluessel, wert)
	Einstellungen.anwenden()
	geaendert.emit()
	if neu_zeichnen:
		zeichne()
