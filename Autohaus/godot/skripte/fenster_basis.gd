class_name FensterBasis
extends CanvasLayer
## Gemeinsamer Rahmen der Bildschirme ueber der Spielszene (03 Abschnitt 3.1, mittlere Schicht).
## Nur Darstellung: Knoepfe senden Befehle ueber das Signal "befehl"; die Szene fuehrt sie im Kern aus und
## ruft danach zeichne() auf. Texte kommen ausschliesslich ueber T (ui_texte.json).

signal befehl(b: Dictionary)
signal geschlossen

const HG := Farben.GRUND
const TEXT := Farben.TEXT
const TEXT_LEISE := Farben.TEXT_LEISE
const AKZENT := Farben.AKZENT
const GUT := Farben.GUT
const SCHLECHT := Farben.SCHLECHT
const WARNUNG := Farben.WARNUNG

var spiel: KernSpiel
var kanon: Dictionary
var inhalt: VBoxContainer
var breite := 1100.0
var hoehe := 640.0


func _ready() -> void:
	layer = 15
	visible = false
	var abdunkeln := ColorRect.new()
	abdunkeln.color = Color(0, 0, 0, 0.5)
	abdunkeln.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(abdunkeln)
	var rahmen := PanelContainer.new()
	rahmen.set_anchors_preset(Control.PRESET_CENTER)
	rahmen.custom_minimum_size = Vector2(breite, hoehe)
	rahmen.position = Vector2(-breite / 2.0, -hoehe / 2.0)
	var stil := StyleBoxFlat.new()
	stil.bg_color = HG
	stil.set_corner_radius_all(4)
	stil.set_content_margin_all(18)
	stil.border_color = AKZENT
	stil.set_border_width_all(2)
	rahmen.add_theme_stylebox_override("panel", stil)
	add_child(rahmen)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(breite - 36, hoehe - 36)
	rahmen.add_child(scroll)
	inhalt = VBoxContainer.new()
	inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inhalt.add_theme_constant_override("separation", 7)
	scroll.add_child(inhalt)


func zeige(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	spiel = p_spiel
	kanon = p_kanon
	visible = true
	zeichne()


func schliesse() -> void:
	visible = false
	geschlossen.emit()


## Wird von der Szene nach jedem Befehl aufgerufen; Unterklassen bauen hier ihren Inhalt.
func zeichne() -> void:
	pass


func leeren(box: Node) -> void:
	for k in box.get_children():
		box.remove_child(k)
		k.queue_free()


func label(text: String, groesse: int = 15, farbe: Color = TEXT, umbruch: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	if umbruch:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func knopf(eltern: Control, text: String, wenn_gedrueckt: Callable, aktiv: bool = true) -> Button:
	var k := Button.new()
	k.text = "  " + text + "  "
	k.disabled = not aktiv
	k.pressed.connect(wenn_gedrueckt)
	eltern.add_child(k)
	return k


func befehl_knopf(eltern: Control, text: String, b: Dictionary, aktiv: bool = true) -> Button:
	return knopf(eltern, text, func(): befehl.emit(b), aktiv)


func zeile(eltern: Control = null) -> HBoxContainer:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 8)
	(eltern if eltern != null else inhalt).add_child(z)
	return z


func fahrzeug_text(f: Dictionary) -> String:
	var marke: String = kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
	var segment: String = kanon["segmente"].get(f["segment"], {}).get("name_" + T.sprache,
		kanon["segmente"].get(f["segment"], {}).get("name_de", f["segment"]))
	return T.t("fahrzeug.kurzzeile.zeile", {"marke": marke, "segment": segment, "alter": int(f["alter_jahre"]),
		"km": T.km(int(f["km"]))})


## Name eines Fahrzeugs fuer den Kopf der Akte: erfundene Marke und Segment (Datennamen, kein UI-Text).
func fahrzeug_titel(f: Dictionary) -> String:
	var marke: String = kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
	var seg: Dictionary = kanon["segmente"].get(f["segment"], {})
	return marke + " " + str(seg.get("name_" + T.sprache, seg.get("name_de", f["segment"])))


func fahrzeug_herkunft(f: Dictionary, quelle: String) -> String:
	return T.t("akte.herkunft.zeile", {"quelle": quelle, "alter": int(f["alter_jahre"]), "km": T.km(int(f["km"]))})


static func bauteil_name(bt: String) -> String:
	var s := "fahrzeug.bauteil_%s.beschriftung" % bt  # alle Bauteile: test_texte.gd
	return T.t(s)


static func quelle_name(q: String) -> String:
	var s := "boerse.quelle_%s.option" % q  # alle Quellen: test_texte.gd
	return T.t(s)


static func stufe_name(st: String) -> String:
	var s := "besichtigung.stufe_%s.option" % st
	return T.t(s)


static func label_name(lb: String) -> String:
	var s := "fahrzeug.label_%s.option" % lb
	return T.t(s)
