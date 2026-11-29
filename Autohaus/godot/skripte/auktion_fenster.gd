class_name AuktionFenster
extends CanvasLayer
## Haendlerauktion Lindhafen (K9, ab Kapitel 4): einmal je Woche, Lose mit verdecktem Feld.
## Der Spieler setzt je Los ein Limit; vorgeschlagen ist die K1-Einkaufsgrenze minus Kommission
## und Transport. Nur Darstellung: Bieten sendet {"art": "auktion_bieten"} ueber das Signal "befehl".

signal befehl(b: Dictionary)
signal geschlossen

const HG := Color(0.055, 0.075, 0.105, 0.98)
const TEXT := Color(0.90, 0.93, 0.97)
const TEXT_LEISE := Color(0.62, 0.68, 0.75)
const AKZENT := Color(0.29, 0.64, 1.0)
const GUT := Color(0.42, 0.82, 0.52)
const SCHLECHT := Color(0.95, 0.40, 0.38)

var spiel: KernSpiel
var kanon: Dictionary
var inhalt: VBoxContainer
var limits := {}   ## los -> SpinBox


func _ready() -> void:
	layer = 15
	visible = false
	var abdunkeln := ColorRect.new()
	abdunkeln.color = Color(0, 0, 0, 0.5)
	abdunkeln.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(abdunkeln)
	var rahmen := PanelContainer.new()
	rahmen.set_anchors_preset(Control.PRESET_CENTER)
	rahmen.custom_minimum_size = Vector2(900, 520)
	rahmen.position = Vector2(-450, -260)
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


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	spiel = p_spiel
	kanon = p_kanon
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


## Vorschlag fuer das Limit: K1-Einkaufsgrenze minus Kommission (geschaetzt) und Transport.
func vorschlag_cent(los: Dictionary) -> int:
	var tag := KernBewertung.tag_aus_markttag(spiel.markttag, spiel.modell)
	var grenze: float = KernKalkulation.max_einkaufspreis(los["fahrzeug"], tag, spiel.markt, spiel.standardmarkt,
		spiel.modell, kanon)["max_einkaufspreis_eur"]
	var nk: Dictionary = spiel.modell["nebenkosten"]
	var kommission := KernKalkulation.cent(float(nk["auktion_kommission_fix_eur"]) + float(nk["auktion_kommission_anteil"]) * grenze)
	return maxi(0, KernKalkulation.cent(grenze) - kommission - int(spiel.konfig["auktion_transport_cent"]))


func zeichne() -> void:
	for k in inhalt.get_children():
		k.queue_free()
	limits.clear()
	inhalt.add_child(_label(T.t("auktion.kopf.titel", {"woche": int(spiel.auktion["woche"]) + 1}).to_upper(), 14, AKZENT))
	inhalt.add_child(_label(T.t("auktion.regeln.hinweis", {"transport": T.eur(int(spiel.konfig["auktion_transport_cent"])),
		"kasse": T.eur(spiel.kasse_cent)}), 13, TEXT_LEISE))
	for los in spiel.auktion["lose"]:
		var f: Dictionary = los["fahrzeug"]
		var marke: String = kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
		var segment: String = kanon["segmente"].get(f["segment"], {}).get("name_de", f["segment"])
		inhalt.add_child(_label(T.t("auktion.los.zeile", {"nummer": str(los["id"]).trim_prefix("l"), "fahrzeug":
			T.t("fahrzeug.kurzzeile.zeile", {"marke": marke, "segment": segment, "alter": int(f["alter_jahre"]),
			"km": T.km(int(f["km"]))})}), 16))
		var zeile := HBoxContainer.new()
		zeile.add_theme_constant_override("separation", 8)
		inhalt.add_child(zeile)
		match str(los["status"]):
			"gewonnen":
				zeile.add_child(_label(T.t("auktion.im_bestand.zeile"), 14, GUT))
			"verloren":
				zeile.add_child(_label(T.t("auktion.ueberboten_nordkranz.zeile" if los["bieter"] == "nordkranz"
					else "auktion.ueberboten.zeile", {"betrag": T.eur(int(los["konkurrenz_cent"]))}), 14, SCHLECHT))
			_:
				zeile.add_child(_label_kurz(T.t("auktion.limit.feld") + ":"))
				var feld := SpinBox.new()
				feld.min_value = 0
				feld.max_value = 200000
				feld.step = 50
				feld.value = vorschlag_cent(los) / 100
				feld.custom_minimum_size.x = 140
				zeile.add_child(feld)
				limits[los["id"]] = feld
				var k := Button.new()
				k.text = "  " + T.t("auktion.bieten.knopf") + "  "
				var id: String = los["id"]
				k.pressed.connect(func(): befehl.emit({"art": "auktion_bieten", "los": id, "limit_cent": int(limits[id].value) * 100}))
				zeile.add_child(k)
				if feld.value <= 0:
					zeile.add_child(_label_kurz(T.t("auktion.nichts_uebrig.hinweis")))
	var z := HBoxContainer.new()
	inhalt.add_child(z)
	var weg := Button.new()
	weg.text = "  " + T.t("auktion.verlassen.knopf") + "  "
	weg.pressed.connect(schliesse)
	z.add_child(weg)


func _label_kurz(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", TEXT_LEISE)
	return l
