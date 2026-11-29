class_name GespraechFenster
extends CanvasLayer
## Verkaufsgespraech im Spiel (K2): zeigt den wartenden Kunden und bietet die Zuege an.
## Nur Darstellung: jeder Knopf sendet einen Befehl {"art": "gespraech", ...} ueber das Signal "zug";
## der Kern (KernSpiel._gespraech_zug) prueft und rechnet. Die Zahlungsbereitschaft des Kunden bleibt
## verborgen - der Spieler sieht Stimmung, Geduld, Einwand und das letzte Angebot.

signal zug(befehl: Dictionary)
signal geschlossen

const HG := Color(0.055, 0.075, 0.105, 0.98)
const TEXT := Color(0.90, 0.93, 0.97)
const TEXT_LEISE := Color(0.62, 0.68, 0.75)
const AKZENT := Color(0.29, 0.64, 1.0)
const GUT := Color(0.42, 0.82, 0.52)
const SCHLECHT := Color(0.95, 0.40, 0.38)

var spiel: KernSpiel
var gid := ""
var fahrzeug_name := ""
var inhalt: VBoxContainer
var kanon: Dictionary = {}


func _ready() -> void:
	layer = 15
	visible = false
	var abdunkeln := ColorRect.new()
	abdunkeln.color = Color(0, 0, 0, 0.5)
	abdunkeln.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(abdunkeln)
	var rahmen := PanelContainer.new()
	rahmen.set_anchors_preset(Control.PRESET_CENTER)
	rahmen.custom_minimum_size = Vector2(900, 560)
	rahmen.position = Vector2(-450, -280)
	var stil := StyleBoxFlat.new()
	stil.bg_color = HG
	stil.set_corner_radius_all(10)
	stil.set_content_margin_all(18)
	stil.border_color = AKZENT
	stil.set_border_width_all(2)
	rahmen.add_theme_stylebox_override("panel", stil)
	add_child(rahmen)
	inhalt = VBoxContainer.new()
	inhalt.add_theme_constant_override("separation", 8)
	rahmen.add_child(inhalt)


func oeffne(p_spiel: KernSpiel, p_gid: String, p_name: String) -> void:
	spiel = p_spiel
	gid = p_gid
	fahrzeug_name = p_name
	visible = true
	zeichne()


func schliesse() -> void:
	visible = false
	geschlossen.emit()


func _label(text: String, groesse: int = 15, farbe: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 860
	return l


func _knopf(eltern: Control, text: String, b: Dictionary, aktiv: bool = true) -> void:
	var k := Button.new()
	k.text = "  " + text + "  "
	k.disabled = not aktiv
	k.pressed.connect(func(): zug.emit(b))
	eltern.add_child(k)


static func typ_name(typ: String) -> String:
	var schluessel := "verhandlung.typ_%s.beschriftung" % typ  # alle Typen: test_texte.gd
	return T.t(schluessel)


func _stimmung(s: KernGespraech) -> Dictionary:
	for stufe in s.vd["stimmungsstufen"]:
		if int(stufe["vertrauen_bereich"][0]) <= s.vertrauen and s.vertrauen <= int(stufe["vertrauen_bereich"][1]):
			return stufe
	return {}


func zeichne() -> void:
	for k in inhalt.get_children():
		k.queue_free()
	var g: Variant = spiel.gespraech(gid)
	if g == null:
		schliesse()
		return
	var s: KernGespraech = g["spiel"]
	var lage: Dictionary = g["lage"]
	var kunde: Dictionary = lage["kunde"]
	inhalt.add_child(_label(T.t("verhandlung.gespraech_kopf.titel", {"fahrzeug": fahrzeug_name}).to_upper(), 14, AKZENT))
	if g["status"] != "offen":
		var ende := {"abgeschlossen": T.t("verhandlung.verkauft_fuer.meldung", {"betrag": T.eur(KernKalkulation.cent(s.preis))}),
			"kunde_abgesprungen": T.t("verhandlung.kunde_gegangen.meldung"), "gehen_gelassen": T.t("verhandlung.gehen_gelassen.meldung")}
		inhalt.add_child(_label(ende.get(g["status"], str(g["status"])), 20, GUT if g["status"] == "abgeschlossen" else SCHLECHT))
		var z := HBoxContainer.new()
		inhalt.add_child(z)
		var k := Button.new()
		k.text = "  " + T.t("allgemein.schliessen.knopf") + "  "
		k.pressed.connect(schliesse)
		z.add_child(k)
		return
	var typ_info: Dictionary = {}
	for t in s.vd["kundentypen"]:
		if t["id"] == kunde["typ"]:
			typ_info = t
	if s.bedarf_ermittelt:
		inhalt.add_child(_label(T.t("verhandlung.kunde.zeile", {"typ": typ_name(kunde["typ"])}), 18))
	else:
		inhalt.add_child(_label(T.t("verhandlung.kunde_unbekannt.zeile", {"merkmale": str(typ_info.get("erkennungsmerkmale", ""))}), 15))
	var st := _stimmung(s)
	inhalt.add_child(_label(T.t("verhandlung.lage.zeile", {"stimmung": st.get("name_" + T.sprache, st.get("name_de", "?")),
		"anzeige": st.get("anzeige", ""), "geduld": "●".repeat(maxi(0, s.geduld)),
		"tage": maxi(0, (int(g["ablauf_markttag"]) - spiel.markttag) / spiel.faktor)}), 14, TEXT_LEISE))
	var preis_text := T.t("verhandlung.preis.zeile", {"betrag": T.eur(KernKalkulation.cent(s.preis))})
	if s.nachlass > 0.0:
		preis_text += "  (" + T.t("verhandlung.nachlass.zeile", {"betrag": T.eur(KernKalkulation.cent(s.nachlass))}) + ")"
	if g["angebot"] != null:
		preis_text += "   ·   " + T.t("verhandlung.kunde_bietet.zeile", {"betrag": T.eur(KernKalkulation.cent(float(g["angebot"])))})
	inhalt.add_child(_label(preis_text, 17))
	# Offener Einwand mit Antworten
	if not s.offen.is_empty():
		var eid: String = s.offen[0]
		var e: Dictionary = s.katalog[eid]
		inhalt.add_child(_label(T.t("verhandlung.einwand_hart.zeile" if e["hart"] else "verhandlung.einwand.zeile", {"text": e.get("text_" + T.sprache, e["text_de"])}), 18, AKZENT))
		for o in e["antwortoptionen"]:
			var w: bool = s.option_waehlbar(o, eid)
			_knopf(inhalt, str(o.get("text_" + T.sprache, o["text_de"])), {"art": "gespraech", "verhandlung": gid, "zug": "antwort", "option": o["id"]}, w)
		if not e["hart"]:
			_knopf(inhalt, T.t("verhandlung.uebergehen.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "uebergehen"})
	else:
		inhalt.add_child(_label(T.t("verhandlung.keine_einwaende.zeile"), 15, GUT))
	if kunde["hat_altfahrzeug"] and s.bedarf_ermittelt:
		_zeige_altwagen(g)
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 6)
	inhalt.add_child(zeile)
	_knopf(zeile, T.t("verhandlung.bedarf.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "bedarf"}, not s.bedarf_ermittelt)
	_knopf(zeile, T.t("verhandlung.zeigen.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "praesentation"}, not g.get("praesentiert", false))
	_knopf(zeile, T.t("verhandlung.zugabe.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "zugabe"})
	_knopf(zeile, T.t("verhandlung.forderung.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "forderung"}, g["angebot"] == null)
	var zeile2 := HBoxContainer.new()
	zeile2.add_theme_constant_override("separation", 6)
	inhalt.add_child(zeile2)
	_knopf(zeile2, T.t("verhandlung.annehmen.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "annehmen"}, g["angebot"] != null)
	_knopf(zeile2, T.t("verhandlung.preis_halten.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "halten"}, g["angebot"] != null)
	_knopf(zeile2, T.t("verhandlung.abschluss_anbieten.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "abschliessen"})
	_knopf(zeile2, T.t("verhandlung.gehen_lassen.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "aufgeben"})
	var spaeter := Button.new()
	spaeter.text = "  " + T.t("verhandlung.spaeter.knopf") + "  "
	spaeter.pressed.connect(schliesse)
	zeile2.add_child(spaeter)


## Inzahlungnahme: erst bewerten (Haendlerrechnung sichtbar), dann einen Betrag anbieten.
func _zeige_altwagen(g: Dictionary) -> void:
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 6)
	if not g.has("altwagen"):
		inhalt.add_child(_label(T.t("verhandlung.altwagen_vorhanden.zeile"), 14, TEXT_LEISE))
		inhalt.add_child(zeile)
		_knopf(zeile, T.t("verhandlung.altwagen_bewerten.knopf"), {"art": "gespraech", "verhandlung": gid, "zug": "inzahlung_bewerten"})
		return
	var a: Dictionary = g["altwagen"]
	var f: Dictionary = a["fahrzeug"]
	var name: String = str(f["segment"]).capitalize()
	if not kanon.is_empty():
		name = "%s %s" % [kanon["marken"].get(f["marke"], {}).get("name", f["marke"]),
			kanon["segmente"].get(f["segment"], {}).get("name_de", f["segment"])]
	var kurz := T.t("fahrzeug.kurzzeile.zeile", {"marke": name, "segment": "", "alter": int(f["alter_jahre"]),
		"km": T.km(int(f["km"]))}).replace("  ", " ")
	inhalt.add_child(_label(T.t("verhandlung.altwagen.zeile", {"fahrzeug": kurz, "marktwert": T.eur(int(a["marktwert_cent"])),
		"grenze": T.eur(int(a["vorschlag_cent"]))}), 14))
	if a["status"] == "vereinbart":
		inhalt.add_child(_label(T.t("verhandlung.altwagen_vereinbart.zeile", {"betrag": T.eur(int(a["anrechnung_cent"]))}), 14, GUT))
		return
	if int(a["angebote"]) > 0:
		inhalt.add_child(_label(T.t("verhandlung.altwagen_mehr.zeile"), 14, SCHLECHT))
	inhalt.add_child(zeile)
	zeile.add_child(_label_kurz(T.t("verhandlung.anrechnung.feld") + ":"))
	var feld := SpinBox.new()
	feld.min_value = 0
	feld.max_value = 100000
	feld.step = 1
	feld.value = maxi(int(a["vorschlag_cent"]), 0) / 100
	feld.custom_minimum_size.x = 130
	zeile.add_child(feld)
	var k := Button.new()
	k.text = "  " + T.t("verhandlung.anbieten.knopf") + "  "
	k.pressed.connect(func(): zug.emit({"art": "gespraech", "verhandlung": gid, "zug": "inzahlung_anbieten",
		"betrag_cent": int(feld.value) * 100}))
	zeile.add_child(k)


func _label_kurz(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", TEXT_LEISE)
	return l
