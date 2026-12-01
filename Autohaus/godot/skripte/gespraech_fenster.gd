class_name GespraechFenster
extends FensterBasis
## Verhandlungsbildschirm (M2, ap_bildschirm_verhandlung; 03 Abschnitt 4.4, K2):
##   A Kopf: wer, Stimmung als Wort, Geduld als Punkte und Zahl
##   B Gegenueber: was er sucht, Budget als Spanne (schaerft sich mit der Bedarfsfrage), offener Einwand mit Antworten
##   C Verlauf: was gesagt wurde und ob es gewirkt hat (aus dem Protokoll)
##   D Fahrzeugordner: vorhandene Belege und Luecken
##   E Zuege: Bedarf, Zeigen, Zugabe mit ihren Kosten, Preis anhoeren, annehmen, halten, Inzahlungnahme
##   F Rechnung: beide Ebenen beim aktuellen Preis und die eigene Untergrenze
##   G Handschlag, immer erreichbar
## Kein Preisregler, keine verborgene Wuerfelprobe. Alle Zahlen aus KernSpiel.gespraech_ansicht; jeder Knopf ist
## ein Befehl {"art": "gespraech", ...} an den Kern.

var gid := ""
var fahrzeug_name := ""


func _init() -> void:
	breite = 1200.0
	hoehe = 680.0


func oeffne(p_spiel: KernSpiel, p_gid: String, p_name: String) -> void:
	gid = p_gid
	fahrzeug_name = p_name
	zeige(p_spiel, kanon if not kanon.is_empty() else p_spiel.kanon)


static func typ_name(typ: String) -> String:
	var schluessel := "verhandlung.typ_%s.beschriftung" % typ  # alle Typen: test_texte.gd
	return T.t(schluessel)


func _zug(z: String, extra: Dictionary = {}) -> Dictionary:
	var b := {"art": "gespraech", "verhandlung": gid, "zug": z}
	b.merge(extra)
	return b


func zeichne() -> void:
	leeren(inhalt)
	inhalt.add_theme_constant_override("separation", 12)
	var g: Variant = spiel.gespraech(gid)
	if g == null:
		schliesse()
		return
	var s: KernGespraech = g["spiel"]
	inhalt.add_child(label(T.t("verhandlung.gespraech_kopf.titel", {"fahrzeug": fahrzeug_name}), 14, AKZENT))
	if g["status"] != "offen":
		var ende := {"abgeschlossen": T.t("verhandlung.verkauft_fuer.meldung", {"betrag": T.eur(KernKalkulation.cent(s.preis))}),
			"kunde_abgesprungen": T.t("verhandlung.kunde_gegangen.meldung"), "gehen_gelassen": T.t("verhandlung.gehen_gelassen.meldung")}
		UI.karte(inhalt, GUT if g["status"] == "abgeschlossen" else SCHLECHT).add_child(
			label(ende.get(g["status"], str(g["status"])), 20, TEXT))
		_verlauf(inhalt)
		knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
		return
	var a := spiel.gespraech_ansicht(gid)
	_kopf(a, s)
	# Mitte: links das Gespraech als Unterhaltung, rechts was der Kunde sucht und der Fahrzeugordner
	var spalten := HBoxContainer.new()
	spalten.add_theme_constant_override("separation", 16)
	inhalt.add_child(spalten)
	var links := VBoxContainer.new()
	links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	links.add_theme_constant_override("separation", 8)
	spalten.add_child(links)
	_verlauf(links)
	_einwand(links, a, s)
	var rechts := VBoxContainer.new()
	rechts.custom_minimum_size.x = 360
	rechts.add_theme_constant_override("separation", 10)
	spalten.add_child(rechts)
	var wunsch := UI.karte(rechts, AKZENT)
	wunsch.add_child(UI.abschnitt(T.t("verhandlung.kundenwunsch.beschriftung")))
	var leitfeld := ("verhandlung.leitfeld_%s.zeile" % a["leitfeld"]) if a["bedarf_ermittelt"] else "verhandlung.leitfeld_offen.zeile"
	wunsch.add_child(label(T.t(leitfeld), 15))
	var ordner := UI.karte(rechts)
	ordner.add_child(UI.abschnitt(T.t("verhandlung.belege.titel")))
	var belege := GridContainer.new()  # zwei Spalten, damit der Handschlag ohne Scrollen sichtbar bleibt
	belege.columns = 2
	belege.add_theme_constant_override("h_separation", 12)
	ordner.add_child(belege)
	for beleg in a["belege"]:
		var name_schluessel := "verhandlung.beleg_%s.beschriftung" % beleg["id"]  # alle Belege: test_texte.gd
		belege.add_child(label(T.t("verhandlung.beleg_vorhanden.zeile" if beleg["vorhanden"] else "verhandlung.beleg_fehlt.zeile",
			{"beleg": T.t(name_schluessel)}), 12, TEXT if beleg["vorhanden"] else TEXT_LEISE, false))
	# Zuege
	var zuege := UI.karte(inhalt)
	zuege.add_child(UI.abschnitt(T.t("verhandlung.zuege.titel")))
	var e1 := HFlowContainer.new()
	e1.add_theme_constant_override("h_separation", 8)
	e1.add_theme_constant_override("v_separation", 8)
	zuege.add_child(e1)
	befehl_knopf(e1, T.t("verhandlung.bedarf.knopf"), _zug("bedarf"), not s.bedarf_ermittelt)
	befehl_knopf(e1, T.t("verhandlung.zeigen.knopf"), _zug("praesentation"), not g.get("praesentiert", false))
	var zg: Variant = a["naechste_zugabe"]
	if zg != null:
		befehl_knopf(e1, T.t("verhandlung.zugabe_mit_kosten.knopf", {"betrag": T.eur(int(zg["aufwand_cent"]))}), _zug("zugabe"))
	else:
		knopf(e1, T.t("verhandlung.keine_zugabe.knopf"), func(): pass, false)
	befehl_knopf(e1, T.t("verhandlung.forderung.knopf"), _zug("forderung"), a["angebot_cent"] == null)
	befehl_knopf(e1, T.t("verhandlung.annehmen.knopf"), _zug("annehmen"), a["angebot_cent"] != null)
	befehl_knopf(e1, T.t("verhandlung.preis_halten.knopf"), _zug("halten"), a["angebot_cent"] != null)
	var fin := knopf(e1, T.t("verhandlung.finanzierung.knopf"), func(): pass, false)
	fin.tooltip_text = T.t("verhandlung.finanzierung_folgt.hinweis")
	if g["lage"]["kunde"]["hat_altfahrzeug"] and s.bedarf_ermittelt:
		_altwagen(g)
	# Rechnung (V8: Handelsspanne und Bleibt uebrig nebeneinander) und Handschlag
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 10)
	inhalt.add_child(f)
	var bleibt := int(a["bleibt_cent"])
	UI.kachel(f, T.eur(int(a["spanne_cent"])), T.t("akte.handelsspanne.beschriftung"), TEXT, 140)
	UI.kachel(f, T.eur(bleibt), T.t("akte.bleibt_uebrig.beschriftung"), GUT if bleibt >= 0 else SCHLECHT, 140)
	UI.kachel(f, T.eur(int(a["untergrenze_cent"])), T.t("akte.untergrenze.beschriftung"),
		SCHLECHT if int(a["preis_cent"]) < int(a["untergrenze_cent"]) else TEXT_LEISE, 140)
	var luecke := Control.new()
	luecke.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(luecke)
	var knoepfe := VBoxContainer.new()
	knoepfe.alignment = BoxContainer.ALIGNMENT_CENTER
	f.add_child(knoepfe)
	var handschlag := befehl_knopf(knoepfe, T.t("verhandlung.abschliessen.knopf"), _zug("abschliessen"))
	handschlag.add_theme_font_size_override("font_size", 22)
	handschlag.custom_minimum_size = Vector2(240, 52)
	var offen: Array = a["einwaende_offen"]
	if not offen.is_empty() and s.katalog[offen[0]]["hart"]:  # Handschlag bleibt erreichbar, der Grund steht vorher da
		var hinweis := label(T.grund("harter_einwand_offen"), 12, WARNUNG)
		hinweis.custom_minimum_size.x = 240
		knoepfe.add_child(hinweis)
	var neben := zeile(knoepfe)
	befehl_knopf(neben, T.t("verhandlung.gehen_lassen.knopf"), _zug("aufgeben"))
	knopf(neben, T.t("verhandlung.spaeter.knopf"), schliesse)


## Kopf: wer gegenuebersteht (Typ erst nach der Bedarfsfrage), Stimmung als Wort, Geduld als Balken und Zahl,
## rechts Preis, Gebot und Budget als Kennzahlen.
func _kopf(a: Dictionary, s: KernGespraech) -> void:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 12)
	inhalt.add_child(z)
	var wer := VBoxContainer.new()
	wer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wer.add_theme_constant_override("separation", 6)
	z.add_child(wer)
	var stufe := {}
	for st in s.vd["stimmungsstufen"]:
		if st["id"] == a["stimmung"]:
			stufe = st
	var kunde := typ_name(a["typ"]) if a["bedarf_ermittelt"] else T.t("verhandlung.kunde_unbekannt.beschriftung")
	wer.add_child(label(kunde, 24, TEXT, false))
	var marken := HBoxContainer.new()
	marken.add_theme_constant_override("separation", 10)
	wer.add_child(marken)
	UI.marke(marken, str(stufe.get("name_" + T.sprache, stufe.get("name_de", "?"))), AKZENT)
	UI.segmente(marken, maxi(0, int(a["geduld"])), int(a["geduld_start"]))
	marken.add_child(label(T.t("verhandlung.geduld.zeile", {"anzahl": int(a["geduld"])}), 13, TEXT_LEISE, false))
	var preis := T.eur(int(a["preis_cent"]))
	if s.nachlass > 0.0:
		preis += "  (" + T.t("verhandlung.nachlass.zeile", {"betrag": T.eur(KernKalkulation.cent(s.nachlass))}) + ")"
	UI.kachel(z, preis, T.t("akte.preis.beschriftung"), TEXT, 150)
	if a["angebot_cent"] != null:
		UI.kachel(z, T.eur(int(a["angebot_cent"])), T.t("akte.kunde_bietet.beschriftung"), AKZENT, 150)
	UI.kachel(z, T.eur(int(a["budget_von_cent"])) + " – " + T.eur(int(a["budget_bis_cent"])),
		T.t("akte.budget.beschriftung"), TEXT_LEISE, 220)


## Offener Einwand als Sprechblase des Kunden, darunter die Antworten als waehlbare Karten.
func _einwand(box: VBoxContainer, a: Dictionary, s: KernGespraech) -> void:
	var offen: Array = a["einwaende_offen"]
	if offen.is_empty():
		box.add_child(label(T.t("verhandlung.keine_einwaende.zeile"), 14, GUT))
		return
	var eid: String = offen[0]
	var e: Dictionary = s.katalog[eid]
	UI.sprechblase(box, T.t("akte.kunde.beschriftung"), T.t("verhandlung.einwand_hart.zeile" if e["hart"]
		else "verhandlung.einwand.zeile", {"text": e.get("text_" + T.sprache, e["text_de"])}), false, AKZENT)
	box.add_child(label(T.t("akte.antworten.titel") + "  ·  " + T.tn("verhandlung.einwaende_offen.zeile", offen.size()),
		13, TEXT_LEISE))
	var nr := 1
	for o in e["antwortoptionen"]:
		var k := befehl_knopf(box, "%d   %s" % [nr, str(o.get("text_" + T.sprache, o["text_de"]))],
			_zug("antwort", {"option": o["id"]}), s.option_waehlbar(o, eid))
		k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		k.alignment = HORIZONTAL_ALIGNMENT_LEFT
		k.add_theme_font_size_override("font_size", 14)
		nr += 1
	if not e["hart"]:
		var ueber := befehl_knopf(box, T.t("verhandlung.uebergehen.knopf"), _zug("uebergehen"))
		ueber.alignment = HORIZONTAL_ALIGNMENT_LEFT
		ueber.add_theme_font_size_override("font_size", 14)


## Verlauf aus dem Protokoll als Unterhaltung: Kunde links, du rechts, Wirkung und Gebote als leise Zwischenzeilen.
func _verlauf(box: VBoxContainer) -> void:
	var g: Dictionary = spiel.gespraech(gid)
	var katalog: Dictionary = g["spiel"].katalog
	var zeilen: Array = []
	for e in spiel.protokoll.ereignisse:
		var p: Dictionary = e["parameter"]
		if p.get("verhandlung", p.get("kunde", "")) != gid:
			continue
		match e["id"]:
			"einwand_vorweggenommen":
				zeilen.append(["info", T.t("verhandlung.verlauf_vorweg.zeile", {"text": _einwand_text(katalog, p["einwand"])}), GUT])
			"einwand_behandelt":
				zeilen.append(["kunde", "„%s“" % _einwand_text(katalog, p["einwand"]), TEXT])
				zeilen.append(["du", "„%s“" % _antwort_text(katalog, p["einwand"], p["antwort"]), TEXT])
				zeilen.append(["info", T.t("verhandlung.verlauf_gewirkt.zeile" if p["erledigt"] else "verhandlung.verlauf_offen.zeile"),
					GUT if p["erledigt"] else WARNUNG])
			"zugestaendnis_gemacht":
				zeilen.append(["info", T.t("verhandlung.verlauf_zugabe.zeile", {"betrag": T.eur(int(p["eigener_aufwand_eur"]) * 100)}), TEXT_LEISE])
			"gegenangebot_erhalten":
				zeilen.append(["info", T.t("verhandlung.verlauf_gebot.zeile", {"betrag": T.eur(int(p["preis_eur"]) * 100)}), AKZENT])
			"inzahlungnahme_angeboten":
				zeilen.append(["info", T.t("verhandlung.verlauf_altwagen.zeile", {"betrag": T.eur(int(p["angebot_eur"]) * 100)}), TEXT_LEISE])
	if zeilen.is_empty():
		box.add_child(label(T.t("verhandlung.verlauf_leer.zeile"), 13, TEXT_LEISE))
	for z in zeilen.slice(maxi(0, zeilen.size() - 9)):
		match z[0]:
			"kunde":
				UI.sprechblase(box, T.t("akte.kunde.beschriftung"), z[1], false, z[2])
			"du":
				UI.sprechblase(box, T.t("akte.du.beschriftung"), z[1], true, z[2])
			_:
				var l := label(z[1], 12, z[2])
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				box.add_child(l)


func _einwand_text(katalog: Dictionary, eid: String) -> String:
	var e: Dictionary = katalog.get(eid, {})
	return str(e.get("text_" + T.sprache, e.get("text_de", eid)))


func _antwort_text(katalog: Dictionary, eid: String, aid: String) -> String:
	for o in katalog.get(eid, {}).get("antwortoptionen", []):
		if o["id"] == aid:
			return str(o.get("text_" + T.sprache, o["text_de"]))
	return aid


## Inzahlungnahme: erst bewerten (Haendlerrechnung sichtbar), dann einen Betrag anbieten.
func _altwagen(g: Dictionary) -> void:
	if not g.has("altwagen"):
		var z := zeile()
		z.add_child(label(T.t("verhandlung.altwagen_vorhanden.zeile"), 14, TEXT_LEISE, false))
		befehl_knopf(z, T.t("verhandlung.altwagen_bewerten.knopf"), _zug("inzahlung_bewerten"))
		return
	var a: Dictionary = g["altwagen"]
	inhalt.add_child(label(T.t("verhandlung.altwagen.zeile", {"fahrzeug": fahrzeug_text(a["fahrzeug"]),
		"marktwert": T.eur(int(a["marktwert_cent"])), "grenze": T.eur(int(a["vorschlag_cent"]))}), 14))
	if a["status"] == "vereinbart":
		inhalt.add_child(label(T.t("verhandlung.altwagen_vereinbart.zeile", {"betrag": T.eur(int(a["anrechnung_cent"]))}), 14, GUT))
		return
	if int(a["angebote"]) > 0:
		inhalt.add_child(label(T.t("verhandlung.altwagen_mehr.zeile"), 14, SCHLECHT))
	var z2 := zeile()
	z2.add_child(label(T.t("verhandlung.anrechnung.feld") + ":", 14, TEXT_LEISE, false))
	var feld := SpinBox.new()
	feld.min_value = 0
	feld.max_value = 100000
	feld.step = 1
	feld.value = maxi(int(a["vorschlag_cent"]), 0) / 100
	feld.custom_minimum_size.x = 130
	z2.add_child(feld)
	knopf(z2, T.t("verhandlung.anbieten.knopf"),
		func(): befehl.emit(_zug("inzahlung_anbieten", {"betrag_cent": int(feld.value) * 100})))
