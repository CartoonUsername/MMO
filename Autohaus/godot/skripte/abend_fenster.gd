class_name AbendFenster
extends FensterBasis
## Abendabschluss (03 Abschnitt 5.3, K3 10.4, ap_abendabschluss): fuenf Zahlen mit Vergleich, hoechstens eine
## Ursache, eine Vorschau, ein nahes Ziel; "Naechster Tag" und "Speichern und beenden" gleich gross. Alle Zahlen
## kommen aus KernSpiel.abendbericht; hier wird nichts gerechnet.

signal beenden

var bericht: Dictionary = {}


func _init() -> void:
	breite = 780.0
	hoehe = 560.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary, p_bericht: Dictionary) -> void:
	bericht = p_bericht
	zeige(p_spiel, p_kanon)


func _differenz(betrag: int) -> String:
	return ("+" if betrag > 0 else "") + T.eur(betrag)  # text-ok: Vorzeichen


func _zeile(name: String, wert: String, vergleich: String, farbe: Color = TEXT) -> void:
	var z := zeile()
	var n := label(name, 15, TEXT_LEISE, false)
	n.custom_minimum_size.x = 280
	z.add_child(n)
	var w := label(wert, 17, farbe, false)
	w.custom_minimum_size.x = 150
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	z.add_child(w)
	z.add_child(label(vergleich, 13, TEXT_LEISE))


func zeichne() -> void:
	leeren(inhalt)
	var b := bericht
	inhalt.add_child(label("%s  ·  %s" % [T.t("abschluss.bilanz.titel"), T.t("abschluss.tag.beschriftung", {"tag": int(b["tag"])})],
		18, AKZENT))
	var roh := int(b["rohertrag_cent"])
	var bleibt := int(b["bleibt_cent"])
	var roh_vortag := int(b["rohertrag_vortag_cent"])
	_zeile(T.t("abschluss.handelsspanne.beschriftung"), T.eur(roh) if roh != 0 else "–",
		T.t("abschluss.vergleich_vortag.zeile", {"differenz": _differenz(roh - roh_vortag)}) if roh != 0 or roh_vortag != 0 else "",
		GUT if roh > 0 else TEXT)
	var u: Dictionary = b["ursache"]
	if u.get("art", "") == "zugaben":
		inhalt.add_child(label("    " + T.t("abschluss.ursache_zugaben.zeile", {"betrag": T.eur(int(u["betrag_cent"]))}), 13, TEXT_LEISE))
	_zeile(T.t("abschluss.deckungsbeitrag.beschriftung"), T.eur(bleibt) if roh != 0 else "–",
		T.t("abschluss.vergleich_woche.zeile", {"differenz": _differenz(bleibt - int(b["bleibt_woche_cent"]))})
		if bleibt != 0 or int(b["bleibt_woche_cent"]) != 0 else "",
		SCHLECHT if bleibt < 0 else (GUT if bleibt > 0 else TEXT))
	_zeile(T.t("abschluss.liquiditaet.beschriftung"), T.eur(int(b["kasse_in_sieben_cent"])),
		T.t("abschluss.ohne_verkauf.zeile"), SCHLECHT if int(b["kasse_in_sieben_cent"]) < 0 else TEXT)
	_zeile(T.t("abschluss.standzeit.beschriftung"), str(int(b["standzeit_mittel"])),
		T.tn("abschluss.langsteher.zeile", int(b["langsteher"])), WARNUNG if int(b["langsteher"]) > 0 else TEXT)
	if u.get("art", "") == "langsteher":
		inhalt.add_child(label("    " + T.tn("abschluss.ursache_langsteher.zeile", int(u["anzahl"]),
			{"betrag": T.eur(int(u["betrag_cent"]))}), 13, TEXT_LEISE))
	var sch: Variant = b["schaetzung_prozent"]
	var vorher: Variant = b["schaetzung_vorher_prozent"]
	var vergleich := ""
	if sch != null and vorher != null:
		vergleich = T.t("abschluss.schaetzung_besser.zeile") if absi(int(sch)) <= absi(int(vorher)) else T.t("abschluss.schaetzung_schlechter.zeile")
	_zeile(T.t("abschluss.schaetzung.beschriftung"), T.t("abschluss.schaetzung_wert.zeile", {"prozent": T.prozent(absi(int(sch)))})
		if sch != null else T.t("abschluss.keine_schaetzung.zeile"), vergleich)
	inhalt.add_child(HSeparator.new())
	var v: Dictionary = b["vorschau"]
	var vtext: String
	if v["art"] == "werkstatt":
		vtext = T.tn("abschluss.vorschau_werkstatt.zeile", int(v["anzahl"]))
	else:
		var schluessel := "abschluss.vorschau_%s.zeile" % v["art"]  # alle Vorschauen: test_texte.gd
		vtext = T.t(schluessel)
	inhalt.add_child(label("%s: %s" % [T.t("abschluss.vorschau.titel"), vtext], 15, TEXT))
	var z: Dictionary = b["ziel"]
	if not z.is_empty():
		var rang := str(z["rang"])
		for r in Daten.k("kanon").get("haendlerraenge", []):
			if r["id"] == z["rang"]:
				rang = str(r.get("name_" + T.sprache, r.get("name_de", rang)))
		var ztext := T.t("abschluss.ziel_erreicht.zeile", {"rang": rang}) if int(z["fehlt_cent"]) == 0 \
			else T.t("abschluss.ziel_rang.zeile", {"betrag": T.eur(int(z["fehlt_cent"])), "rang": rang})
		if b["rueckschlag"]:
			ztext = T.t("abschluss.rueckschlag.hinweis", {"ziel": ztext})
		inhalt.add_child(label(ztext, 14, AKZENT))
	inhalt.add_child(label(T.t("abschluss.guter_ausstieg.hinweis"), 13, TEXT_LEISE))
	var k := zeile()
	var weiter := knopf(k, T.t("abschluss.naechster_tag.knopf"), schliesse)
	var ende := knopf(k, T.t("allgemein.speichern_beenden.knopf"), func(): beenden.emit())
	var groesse := Vector2(maxf(weiter.get_combined_minimum_size().x, ende.get_combined_minimum_size().x), 0)
	weiter.custom_minimum_size = groesse
	ende.custom_minimum_size = groesse
