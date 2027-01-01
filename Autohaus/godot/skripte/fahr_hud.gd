class_name FahrHud
extends CanvasLayer
## AP172 (V90, Vorschlag Claude): Anzeige beim Fahren und Gehen in der Art heutiger Fahrspiele mit offener Welt,
## eigener Entwurf in den Farben des Hofs. Oben links Ort und Ziel, oben rechts Uhr und Kasse, unten links die
## Minikarte, unten rechts der Tacho; die Steuerung blendet sich nach einigen Sekunden aus (H holt sie zurueck).
## Die Texte setzt die Welt; ein leeres Feld verschwindet samt Tafel.

const HILFE_S := 12.0
const RAND := 18.0

var ort: Label
var strasse: Label
var naehe: Label
var ziel: Label
var meldung: Label
var uhr: Label
var kasse: Label
var probe: Label
var zu_fuss: Label
var fahrzeug: Label
var spuerbar: Label
var hilfe: Label
var hilfe_hinweis: Label
var tacho: HudTacho
var karte: HudKarte

var _tafeln: Dictionary = {}   ## Label -> Tafel, die mit ihm verschwindet
var _hilfe_rest := HILFE_S
var _karte_offen := false


func _init() -> void:
	var schraeg := HudTacho.schraege_schrift()
	var links := _spalte(Control.PRESET_TOP_LEFT, Vector2(RAND, RAND - 4.0))
	ort = _label(links, 28, Color.WHITE)
	ort.add_theme_font_override("font", schraeg)
	strasse = _label(links, 17, Farben.TEXT)
	naehe = _label(links, 14, Farben.TEXT_LEISE.lightened(0.25))
	ziel = _tafel_label(links, 15, Farben.TEXT, Farben.AKZENT)
	ziel.custom_minimum_size.x = 380
	ziel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var rechts := _spalte(Control.PRESET_TOP_RIGHT, Vector2(-RAND, RAND - 4.0))
	rechts.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	uhr = _label(rechts, 26, Color.WHITE)
	uhr.add_theme_font_override("font", schraeg)
	uhr.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	kasse = _label(rechts, 18, Farben.GUT)
	kasse.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	probe = _tafel_label(rechts, 15, Farben.TEXT, Farben.AKZENT)
	(probe.get_parent() as Control).size_flags_horizontal = Control.SIZE_SHRINK_END

	var mitte_oben := _spalte(Control.PRESET_CENTER_TOP, Vector2(0, 96))
	mitte_oben.grow_horizontal = Control.GROW_DIRECTION_BOTH
	meldung = _tafel_label(mitte_oben, 18, Farben.HINWEIS, Farben.AKZENT)

	karte = HudKarte.new()
	add_child(karte)
	_anheften(karte, 0.0, 1.0, Vector2(RAND, -HudKarte.MASS - RAND))
	var ueber_karte := _spalte(Control.PRESET_BOTTOM_LEFT, Vector2(RAND, -HudKarte.MASS - RAND - 8.0))
	ueber_karte.grow_vertical = Control.GROW_DIRECTION_BEGIN
	zu_fuss = _tafel_label(ueber_karte, 14, Farben.TEXT, Farben.TEXT_LEISE)

	tacho = HudTacho.new()
	add_child(tacho)
	_anheften(tacho, 1.0, 1.0, Vector2(-HudTacho.MASS - RAND, -HudTacho.MASS - RAND + 6.0))
	var ueber_tacho := _spalte(Control.PRESET_BOTTOM_RIGHT, Vector2(-RAND, -HudTacho.MASS - RAND))
	ueber_tacho.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	ueber_tacho.grow_vertical = Control.GROW_DIRECTION_BEGIN
	spuerbar = _tafel_label(ueber_tacho, 14, Farben.HINWEIS, Farben.HINWEIS)
	spuerbar.custom_minimum_size.x = 330
	(spuerbar.get_parent() as Control).size_flags_horizontal = Control.SIZE_SHRINK_END
	spuerbar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fahrzeug = _label(ueber_tacho, 18, Color.WHITE)
	fahrzeug.add_theme_font_override("font", schraeg)
	fahrzeug.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var unten := _spalte(Control.PRESET_CENTER_BOTTOM, Vector2(0, -10))
	unten.grow_horizontal = Control.GROW_DIRECTION_BOTH
	unten.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hilfe = _tafel_label(unten, 13, Farben.TEXT, Color.TRANSPARENT)
	hilfe.custom_minimum_size.x = 730
	hilfe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hilfe_hinweis = _label(unten, 12, Farben.TEXT)
	hilfe_hinweis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sichtbarkeit(hilfe_hinweis, false)


func _anheften(c: Control, ax: float, ay: float, versatz: Vector2) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = versatz.x
	c.offset_top = versatz.y
	c.offset_right = versatz.x + c.custom_minimum_size.x
	c.offset_bottom = versatz.y + c.custom_minimum_size.y


func _spalte(ecke: int, versatz: Vector2) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	v.set_anchors_preset(ecke)
	v.offset_left = versatz.x
	v.offset_right = versatz.x
	v.offset_top = versatz.y
	v.offset_bottom = versatz.y
	return v


func _label(eltern: Control, groesse: int, farbe: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	eltern.add_child(l)
	return l


## Label auf einer dunklen Tafel mit farbigem Balken links.
func _tafel_label(eltern: Control, groesse: int, farbe: Color, balken: Color) -> Label:
	var tafel := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.06, 0.08, 0.10, 0.74)
	s.border_color = balken
	s.border_width_left = 4 if balken.a > 0.0 else 0
	s.set_corner_radius_all(3)
	s.content_margin_left = 12.0
	s.content_margin_right = 12.0
	s.content_margin_top = 6.0
	s.content_margin_bottom = 6.0
	tafel.add_theme_stylebox_override("panel", s)
	tafel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if balken.a == 0.0 else Control.SIZE_SHRINK_BEGIN
	eltern.add_child(tafel)
	var l := _label(tafel, groesse, farbe)
	l.add_theme_constant_override("outline_size", 0)
	_tafeln[l] = tafel
	tafel.visible = false
	return l


func _sichtbarkeit(l: Label, an: bool) -> void:
	var c: Control = _tafeln.get(l, l)
	c.visible = an


## Text setzen; leer blendet Feld und Tafel aus.
func zeige(l: Label, text: String) -> void:
	l.text = text
	_sichtbarkeit(l, text != "")


## Steuerungszeile neu setzen und wieder einblenden; dauerhaft z. B. auf der Karte (Quellenangabe).
func hilfe_setzen(text: String, dauerhaft: bool = false) -> void:
	zeige(hilfe, text.replace(": ", ":\u00a0"))  # Taste und Wirkung bleiben in einer Zeile
	_hilfe_rest = INF if dauerhaft else HILFE_S
	_sichtbarkeit(hilfe_hinweis, false)


## H: Steuerung ein- oder ausblenden.
func hilfe_umschalten() -> void:
	if _hilfe_rest == INF:
		return
	_hilfe_rest = 0.0 if _hilfe_rest > 0.0 else HILFE_S
	_sichtbarkeit(hilfe, _hilfe_rest > 0.0)
	_sichtbarkeit(hilfe_hinweis, _hilfe_rest <= 0.0)


## Auf der grossen Karte weg mit Minikarte, Tacho und Fahrzeugfeldern; zu Fuss kein Tacho.
func modus(karte_offen: bool, laeuft_zu_fuss: bool) -> void:
	_karte_offen = karte_offen
	karte.visible = not karte_offen
	tacho.visible = not karte_offen and not laeuft_zu_fuss
	(fahrzeug.get_parent() as Control).visible = not karte_offen
	(zu_fuss.get_parent().get_parent() as Control).visible = not karte_offen


func _process(delta: float) -> void:
	if _hilfe_rest > 0.0 and _hilfe_rest != INF:
		_hilfe_rest -= delta
		if _hilfe_rest <= 0.0:
			_sichtbarkeit(hilfe, false)
			_sichtbarkeit(hilfe_hinweis, true)
