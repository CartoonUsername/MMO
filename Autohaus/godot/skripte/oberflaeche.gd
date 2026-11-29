class_name Oberflaeche
extends CanvasLayer
## Bedienoberflaeche des Grundgeruests. Leitgedanke aus dem Konzept: jede Zahl steht dort, wo die
## Entscheidung faellt, und die Oberflaeche zeigt beide Ebenen getrennt (Vorgabe V8) -
## je Fahrzeug den Rohertrag, am Tagesende die Bilanz nach allen Kosten.
##
## Aufbau: Kopfleiste oben, Bestandsliste links (einklappbar), Fahrzeugkarte rechts,
## Tagesabschluss als Fenster in der Mitte, Hinweiszeile unten.

signal fahrzeug_gewaehlt(id: String)

const HG := Color(0.055, 0.075, 0.105, 0.93)
const HG_HELL := Color(0.10, 0.13, 0.17, 0.95)
const TEXT := Color(0.90, 0.93, 0.97)
const TEXT_LEISE := Color(0.62, 0.68, 0.75)
const AKZENT := Color(0.29, 0.64, 1.0)
const GUT := Color(0.42, 0.82, 0.52)
const SCHLECHT := Color(0.95, 0.40, 0.38)

var kopf_links: Label
var kopf_rechts: Label
var liste: VBoxContainer
var liste_rahmen: PanelContainer
var karte_rahmen: PanelContainer
var karte: VBoxContainer
var bilanz_rahmen: PanelContainer
var bilanz: VBoxContainer
var hinweis: Label
var meldung: Label
var meldung_zeit := 0.0

var gewaehlt := ""
var sortierung := "standtage"
var liste_sichtbar := true
var zeilen: Dictionary = {}


func _ready() -> void:
	layer = 10
	_kopfleiste()
	_bestandsliste()
	_fahrzeugkarte()
	_bilanzfenster()
	_fusszeile()
	fuelle_liste()


# ---------------------------------------------------------------- Aufbau ----
func _stil(farbe: Color, rand: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.corner_radius_top_left = 10
	s.corner_radius_top_right = 10
	s.corner_radius_bottom_left = 10
	s.corner_radius_bottom_right = 10
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 11
	s.content_margin_bottom = 11
	if rand != Color.TRANSPARENT:
		s.border_width_left = 2
		s.border_width_top = 2
		s.border_width_right = 2
		s.border_width_bottom = 2
		s.border_color = rand
	return s


func _label(text: String, groesse: int, farbe: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l


func _kopfleiste() -> void:
	var rahmen := PanelContainer.new()
	rahmen.set_anchors_preset(Control.PRESET_TOP_WIDE)
	rahmen.offset_left = 12
	rahmen.offset_right = -12
	rahmen.offset_top = 10
	rahmen.add_theme_stylebox_override("panel", _stil(HG))
	add_child(rahmen)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 28)
	rahmen.add_child(reihe)
	kopf_links = _label("", 17)
	reihe.add_child(kopf_links)
	var dehnen := Control.new()
	dehnen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reihe.add_child(dehnen)
	kopf_rechts = _label("", 17)
	kopf_rechts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	reihe.add_child(kopf_rechts)


func _bestandsliste() -> void:
	liste_rahmen = PanelContainer.new()
	liste_rahmen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	liste_rahmen.position = Vector2(12, 72)
	liste_rahmen.custom_minimum_size = Vector2(430, 0)
	liste_rahmen.add_theme_stylebox_override("panel", _stil(HG))
	add_child(liste_rahmen)

	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 6)
	liste_rahmen.add_child(spalte)

	var kopf := HBoxContainer.new()
	spalte.add_child(kopf)
	kopf.add_child(_label(T.t("hof.bestand.titel").to_upper(), 15, AKZENT))
	var fuell := Control.new()
	fuell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(fuell)
	kopf.add_child(_label(T.t("hof.sortieren.hinweis"), 11, TEXT_LEISE))

	var trenner := HSeparator.new()
	spalte.add_child(trenner)

	var rollbereich := ScrollContainer.new()
	rollbereich.custom_minimum_size = Vector2(400, 470)
	rollbereich.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	spalte.add_child(rollbereich)
	liste = VBoxContainer.new()
	liste.add_theme_constant_override("separation", 3)
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rollbereich.add_child(liste)


func _fahrzeugkarte() -> void:
	karte_rahmen = PanelContainer.new()
	karte_rahmen.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	karte_rahmen.position = Vector2(-472, 72)
	karte_rahmen.custom_minimum_size = Vector2(460, 0)
	karte_rahmen.add_theme_stylebox_override("panel", _stil(HG, AKZENT))
	karte_rahmen.visible = false
	add_child(karte_rahmen)
	karte = VBoxContainer.new()
	karte.add_theme_constant_override("separation", 4)
	karte_rahmen.add_child(karte)


func _bilanzfenster() -> void:
	bilanz_rahmen = PanelContainer.new()
	bilanz_rahmen.custom_minimum_size = Vector2(620, 0)
	bilanz_rahmen.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bilanz_rahmen.grow_vertical = Control.GROW_DIRECTION_BOTH
	bilanz_rahmen.add_theme_stylebox_override("panel", _stil(HG_HELL, Color(0.30, 0.38, 0.48)))
	bilanz_rahmen.visible = false
	add_child(bilanz_rahmen)
	bilanz = VBoxContainer.new()
	bilanz.add_theme_constant_override("separation", 4)
	bilanz_rahmen.add_child(bilanz)


func _fusszeile() -> void:
	var rahmen := PanelContainer.new()
	rahmen.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	rahmen.offset_left = 12
	rahmen.offset_right = -12
	rahmen.offset_bottom = -10
	rahmen.offset_top = -46
	rahmen.add_theme_stylebox_override("panel", _stil(HG))
	add_child(rahmen)
	var reihe := HBoxContainer.new()
	rahmen.add_child(reihe)
	hinweis = _label(T.t("steuerung.graubox.zeile") + "     ", 13, TEXT_LEISE)
	reihe.add_child(hinweis)
	meldung = _label("", 13, GUT)
	reihe.add_child(meldung)


# ---------------------------------------------------------------- Inhalte ----
func aktualisiere_kopf(blick: String, abstand: float) -> void:
	var b: Dictionary = Daten.fahrzeuge.get("betrieb", {})
	var w: Dictionary = Kalkulation.betrieb()
	var k: Dictionary = Daten.fahrzeuge.get("kaufmaennisch", {})
	kopf_links.text = T.t("kopf.graubox_links.zeile", {"datum": b.get("datum", "?"), "phase": b.get("phase", "?"),
		"kasse": Kalkulation.euro(w["kontostand"]), "anzahl": int(w["bestand"]),
		"wert": Kalkulation.euro(w["bestandswert"]), "gebunden": Kalkulation.euro(w["gebundenes_kapital"])})
	kopf_rechts.text = T.t("kopf.graubox_rechts.zeile", {"kosten": Kalkulation.euro(w["kosten_tag"]),
		"warnung": int(w["ueber_warnung"]), "tag_warnung": (int(k.get("standzeit_warnung_tage", 56)) + 6) / 7,
		"risiko": int(w["ueber_risiko"]), "tag_risiko": (int(k.get("standzeit_risiko_tage", 90)) + 6) / 7,
		"blick": blick, "abstand": int(round(abstand))})


func fuelle_liste() -> void:
	for kind in liste.get_children():
		kind.queue_free()
	zeilen.clear()

	var eintraege: Array = []
	for f in Daten.fahrzeuge.get("bestand", []):
		if float(f.get("preis_eur", 0)) <= 0:
			continue
		eintraege.append({"f": f, "r": Kalkulation.fuer_fahrzeug(f)})
	match sortierung:
		"preis":
			eintraege.sort_custom(func(a, b): return a["r"]["verkaufspreis"] > b["r"]["verkaufspreis"])
		"ertrag":
			eintraege.sort_custom(func(a, b): return a["r"]["deckungsbeitrag"] > b["r"]["deckungsbeitrag"])
		_:
			eintraege.sort_custom(func(a, b): return a["r"]["standzeit_markttage"] > b["r"]["standzeit_markttage"])

	for e in eintraege:
		var f: Dictionary = e["f"]
		var r: Dictionary = e["r"]
		var id: String = String(f.get("id", ""))
		var knopf := Button.new()
		knopf.custom_minimum_size = Vector2(0, 44)
		knopf.flat = true
		knopf.focus_mode = Control.FOCUS_NONE
		knopf.pressed.connect(func(): waehle(id))
		liste.add_child(knopf)

		var inhalt := HBoxContainer.new()
		inhalt.set_anchors_preset(Control.PRESET_FULL_RECT)
		inhalt.add_theme_constant_override("separation", 10)
		inhalt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		knopf.add_child(inhalt)

		var balken := ColorRect.new()
		balken.custom_minimum_size = Vector2(5, 0)
		balken.color = Kalkulation.standzeit_farbe(r["standzeit_markttage"])
		inhalt.add_child(balken)

		var links := VBoxContainer.new()
		links.add_theme_constant_override("separation", 0)
		links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inhalt.add_child(links)
		links.add_child(_label(String(f.get("modell", "?")), 14))
		links.add_child(_label(T.t("hof.listenzeile.zeile", {"baujahr": int(f.get("baujahr", 0)), "km": T.km(int(f.get("km", 0))), "zustand": String(Daten.zustand_optik(int(f.get("zustand", 3))).get("name", "?"))}), 11, TEXT_LEISE))

		var rechts := VBoxContainer.new()
		rechts.add_theme_constant_override("separation", 0)
		rechts.alignment = BoxContainer.ALIGNMENT_CENTER
		inhalt.add_child(rechts)
		var preis := _label(Kalkulation.euro(r["verkaufspreis"]), 14)
		preis.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rechts.add_child(preis)
		var tage := _label(Kalkulation.standzeit_text(r["standzeit_markttage"]), 11, Kalkulation.standzeit_farbe(r["standzeit_markttage"]))
		tage.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rechts.add_child(tage)

		zeilen[id] = knopf


func waehle(id: String) -> void:
	gewaehlt = id
	for z_id in zeilen:
		var k: Button = zeilen[z_id]
		k.add_theme_stylebox_override("normal", _stil(Color(0.16, 0.26, 0.40, 0.9)) if z_id == id else StyleBoxEmpty.new())
	_zeichne_karte(id)
	fahrzeug_gewaehlt.emit(id)


func _zeichne_karte(id: String) -> void:
	for kind in karte.get_children():
		kind.queue_free()
	var f: Dictionary = _finde(id)
	if f.is_empty():
		karte_rahmen.visible = false
		return
	karte_rahmen.visible = true
	var r: Dictionary = Kalkulation.fuer_fahrzeug(f)
	var alle_typen: Dictionary = Daten.fahrzeuge["typen"]
	var typ: Dictionary = alle_typen[String(f["typ"])]

	karte.add_child(_label(String(f.get("modell", "?")), 20, AKZENT))
	karte.add_child(_label(T.t("fahrzeug.kartenkopf.zeile", {"typ": String(typ.get("name_" + T.sprache, typ.get("name_de", ""))),
		"baujahr": int(f.get("baujahr", 0)), "km": T.km(int(f.get("km", 0))), "herkunft": String(f.get("eingekauft_bei", "?"))}),
		12, TEXT_LEISE))
	karte.add_child(HSeparator.new())

	karte.add_child(_label(T.t("fahrzeug.masse.titel").to_upper(), 12, TEXT_LEISE))
	karte.add_child(_label(T.t("fahrzeug.masse.zeile", {"laenge": T.dezimal(float(typ["laenge"]), 2),
		"breite": T.dezimal(float(typ["breite"]), 2), "hoehe": T.dezimal(float(typ["hoehe"]), 2),
		"radstand": T.dezimal(float(typ["radstand"]), 2), "gewicht": T.zahl(int(typ.get("leergewicht_kg", 0)))}), 13))
	karte.add_child(HSeparator.new())

	karte.add_child(_label(T.t("fahrzeug.kalkulation.titel").to_upper(), 12, TEXT_LEISE))
	_zeile(T.t("fahrzeug.einkauf.beschriftung"), -r["einkauf"])
	if r["reparatur"] > 0:
		_zeile(T.t("fahrzeug.reparatur.beschriftung"), -r["reparatur"])
	_zeile(T.t("fahrzeug.aufbereitung.beschriftung"), -r["aufbereitung"])
	_zeile(T.t("fahrzeug.verkaufspreis.beschriftung"), r["verkaufspreis"], true)
	_zeile(T.t("fahrzeug.rohertrag_anteil.zeile", {"anteil": T.prozent(T.dezimal(r["rohertrag_prozent"]))}), r["rohertrag"], true, GUT if r["rohertrag"] > 0 else SCHLECHT)
	karte.add_child(HSeparator.new())
	_zeile(T.t("fahrzeug.differenzbesteuerung_marge.zeile"), -r["steuer"])
	_zeile(T.t("fahrzeug.standkosten_kurz.zeile", {"markttage": int(r["standzeit_markttage"]), "satz": Kalkulation.euro(r["standkosten_tag"])}), -r["standkosten"])
	_zeile(T.t("fahrzeug.gewaehrleistung.beschriftung"), -r["gewaehrleistung"])
	var db_farbe := GUT if r["deckungsbeitrag"] > 0 else SCHLECHT
	_zeile(T.t("fahrzeug.bleibt_uebrig_anteil.zeile", {"anteil": T.prozent(T.dezimal(r["deckungsbeitrag_prozent"]))}), r["deckungsbeitrag"], true, db_farbe)

	var hinweis_text := ""
	if r["deckungsbeitrag"] < 0:
		hinweis_text = T.t("fahrzeug.zu_lange.hinweis")
	elif r["standzeit_markttage"] >= _warnung_markttage():
		hinweis_text = T.t("fahrzeug.ueber_mittel.hinweis", {"markttage": _warnung_markttage(),
			"tag": (_warnung_markttage() + 6) / 7, "satz": Kalkulation.euro(r["standkosten_tag"])})
	elif r["rohertrag_prozent"] > 14:
		hinweis_text = T.t("fahrzeug.gute_spanne.hinweis")
	if hinweis_text != "":
		karte.add_child(HSeparator.new())
		var h := _label(hinweis_text, 12, Color(0.95, 0.82, 0.45))
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.custom_minimum_size = Vector2(420, 0)
		karte.add_child(h)


func _zeile(bezeichnung: String, betrag: float, fett: bool = false, farbe: Color = TEXT) -> void:
	var reihe := HBoxContainer.new()
	karte.add_child(reihe)
	var l := _label(bezeichnung, 13 if not fett else 14, TEXT_LEISE if not fett else farbe)
	reihe.add_child(l)
	var fuell := Control.new()
	fuell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reihe.add_child(fuell)
	var w := _label(Kalkulation.euro(betrag), 13 if not fett else 15, farbe if fett else (SCHLECHT if betrag < 0 else TEXT))
	reihe.add_child(w)


func zeige_bilanz(an: bool) -> void:
	bilanz_rahmen.visible = an
	# Beim Tagesabschluss treten Liste und Fahrzeugkarte zurueck: ein Fenster, eine Aussage.
	liste_rahmen.visible = liste_sichtbar and not an
	karte_rahmen.visible = gewaehlt != "" and not an
	if not an:
		return
	for kind in bilanz.get_children():
		kind.queue_free()
	var w: Dictionary = Kalkulation.betrieb()
	bilanz.add_child(_label(T.t("abschluss.bilanz.titel").to_upper(), 19, AKZENT))
	bilanz.add_child(_label(T.t("abschluss.einleitung.hinweis"), 12, TEXT_LEISE))
	bilanz.add_child(HSeparator.new())
	_bilanzzeile(T.t("abschluss.bestand_anzahl.zeile"), T.zahl(int(w["bestand"])))
	_bilanzzeile(T.t("abschluss.bestandswert.zeile"), Kalkulation.euro(w["bestandswert"]))
	_bilanzzeile(T.t("abschluss.gebunden.zeile"), Kalkulation.euro(w["gebundenes_kapital"]))
	_bilanzzeile(T.t("abschluss.ueber_warnung.zeile", {"markttage": _warnung_markttage(), "tag": (_warnung_markttage() + 6) / 7}), T.tn("abschluss.fahrzeuge.zeile", int(w["ueber_warnung"])), Color(0.98, 0.70, 0.28))
	_bilanzzeile(T.t("abschluss.ueber_risiko.zeile", {"markttage": _risiko_markttage(), "tag": (_risiko_markttage() + 6) / 7}), T.tn("abschluss.fahrzeuge.zeile", int(w["ueber_risiko"])), SCHLECHT)
	bilanz.add_child(HSeparator.new())

	bilanz.add_child(_label(T.t("abschluss.tageskosten.titel").to_upper(), 12, TEXT_LEISE))
	_bilanzzeile(T.t("abschluss.standkosten_alle.zeile"), Kalkulation.euro(-w["standkosten_tag"]), SCHLECHT)
	_bilanzzeile(T.t("abschluss.fixkosten_anteilig.zeile", {"betrag": Kalkulation.euro(w["fixkosten_monat"])}), Kalkulation.euro(-w["fixkosten_tag"]), SCHLECHT)
	_bilanzzeile(T.t("abschluss.kosten_gesamt.zeile"), Kalkulation.euro(-w["kosten_tag"]), SCHLECHT)
	bilanz.add_child(HSeparator.new())

	bilanz.add_child(_label(T.t("abschluss.wenn_alles_weggeht.titel").to_upper(), 12, TEXT_LEISE))
	_bilanzzeile(T.t("abschluss.rohertrag_alle.zeile"), Kalkulation.euro(w["erwarteter_rohertrag"]), GUT)
	_bilanzzeile(T.t("abschluss.nach_kosten.zeile"), Kalkulation.euro(w["erwarteter_deckungsbeitrag"]),
		GUT if w["erwarteter_deckungsbeitrag"] > 0 else SCHLECHT)
	_bilanzzeile(T.t("abschluss.schnitt.zeile"), Kalkulation.euro(w["db_schnitt"]))
	_bilanzzeile(T.t("abschluss.noetige_verkaeufe.zeile"), T.t("abschluss.fahrzeuge_dezimal.zeile", {"wert": T.dezimal(w["noetige_verkaeufe_monat"])}), Color(0.95, 0.82, 0.45))
	bilanz.add_child(HSeparator.new())
	# Beispiel aus V8 (INHABER-VORGABEN): 18.000-Euro-Fahrzeug, Standkosten nach K1 fuer die Warnschwelle.
	var beispiel := Kalkulation.fuer_fahrzeug({"typ": "kompaktklasse", "baujahr": 2020, "km": 60000, "preis_eur": 18000,
		"einkauf_eur": 15300, "standzeit_markttage": _warnung_markttage()})
	var schluss := _label(T.t("abschluss.standzeit_lehre.hinweis", {"wert": T.eur(1800000), "markttage": _warnung_markttage(),
		"tag": (_warnung_markttage() + 6) / 7, "kosten": Kalkulation.euro(beispiel["standkosten"])}) + " "
		+ T.t("abschluss.spanne_lehre.hinweis"), 13, Color(0.95, 0.82, 0.45))
	schluss.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	schluss.custom_minimum_size = Vector2(580, 0)
	bilanz.add_child(schluss)
	bilanz.add_child(_label(T.t("abschluss.schliessen.hinweis"), 11, TEXT_LEISE))
	# Erst nach dem Fuellen steht die Groesse fest, dann mittig setzen
	await get_tree().process_frame
	var sicht := get_viewport().get_visible_rect().size
	bilanz_rahmen.position = ((sicht - bilanz_rahmen.size) * 0.5).floor()


func _bilanzzeile(bezeichnung: String, wert: String, farbe: Color = TEXT) -> void:
	var reihe := HBoxContainer.new()
	bilanz.add_child(reihe)
	reihe.add_child(_label(bezeichnung, 13, TEXT_LEISE))
	var fuell := Control.new()
	fuell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reihe.add_child(fuell)
	reihe.add_child(_label(wert, 14, farbe))


func _warnung_markttage() -> int:
	return int(Daten.fahrzeuge.get("kaufmaennisch", {}).get("standzeit_warnung_tage", 56))


func _risiko_markttage() -> int:
	return int(Daten.fahrzeuge.get("kaufmaennisch", {}).get("standzeit_risiko_tage", 90))


func setze_sortierung(art: String) -> void:
	sortierung = art
	fuelle_liste()
	if gewaehlt != "":
		waehle(gewaehlt)
	var namen := {"standtage": "hof.sort_standzeit.option", "preis": "hof.sort_preis.option", "ertrag": "hof.sort_ertrag.option"}
	zeige_meldung(T.t("hof.sortiert.meldung", {"art": T.t(namen.get(art, "hof.sort_standzeit.option"))}))


func schalte_liste() -> void:
	liste_sichtbar = not liste_sichtbar
	liste_rahmen.visible = liste_sichtbar


func zeige_meldung(text: String) -> void:
	meldung.text = text
	meldung_zeit = 2.5


func _process(delta: float) -> void:
	if meldung_zeit > 0.0:
		meldung_zeit -= delta
		if meldung_zeit <= 0.0:
			meldung.text = ""


func _finde(id: String) -> Dictionary:
	for f in Daten.fahrzeuge.get("bestand", []):
		if String(f.get("id", "")) == id:
			return f
	return {}


func _tausender(zahl: int) -> String:
	var text := str(zahl)
	var aus := ""
	var n := 0
	for i in range(text.length() - 1, -1, -1):
		aus = text[i] + aus
		n += 1
		if n % 3 == 0 and i > 0:
			aus = "." + aus
	return aus
