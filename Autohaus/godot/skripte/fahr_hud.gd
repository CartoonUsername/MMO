class_name FahrHud
extends CanvasLayer
## AP173 (V91, Vorschlag Claude): schmale Leiste oben mit allem, was man beim Fahren und Gehen wissen will (Ort, Ziel,
## Fahrzeug und Befund, Bestand, Uhr und Datum, Kasse als Preisschild), darunter nur kurz Meldungen und bei der
## Probefahrt die offenen Pruefpunkte. Unten klein die Minikarte und der Tacho; die Steuerung blendet sich nach einigen
## Sekunden aus (H holt sie zurueck). Die Texte setzt die Welt; ein leeres Feld verschwindet samt Zelle.

const HILFE_S := 12.0
const RAND := 14.0
const LEISTE_H := 52.0
const GRUND := Color(0.06, 0.08, 0.10, 0.90)
const DUNKEL := Color(0.118, 0.133, 0.145)   ## Schrift auf dem gelben Preisschild

var ort: Label          ## Region
var strasse: Label
var naehe: Label
var ziel: Label
var ziel_rest: Label
var fahrzeug: Label
var befund: Label
var bestand: Label
var bestand_wort: Label
var uhr: Label
var datum: Label
var kasse: Label
var kasse_wort: Label
var probe: Label
var meldung: Label
var hilfe: Label
var hilfe_hinweis: Label
var tacho: HudTacho
var karte: HudKarte
var leiste: PanelContainer

var _huellen: Dictionary = {}   ## Label -> Zelle oder Tafel, die mit ihm verschwindet
var _warnzeichen: Control
var _fett: FontVariation
var _hilfe_rest := HILFE_S


func _init() -> void:
	_fett = FontVariation.new()
	_fett.base_font = ThemeDB.fallback_font
	_fett.variation_embolden = 0.6
	_leiste_bauen()

	var mitte := _spalte(Control.PRESET_CENTER_TOP, Vector2(0, LEISTE_H + 10.0))
	mitte.grow_horizontal = Control.GROW_DIRECTION_BOTH
	meldung = _tafel_label(mitte, 15, Farben.HINWEIS, Farben.AKZENT)
	meldung.custom_minimum_size.x = 460
	meldung.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var rechts := _spalte(Control.PRESET_TOP_RIGHT, Vector2(-RAND, LEISTE_H + 10.0))
	rechts.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	probe = _tafel_label(rechts, 13, Farben.TEXT, Farben.AKZENT)

	karte = HudKarte.new()
	add_child(karte)
	_anheften(karte, 0.0, 1.0, Vector2(RAND, -HudKarte.MASS - RAND))
	tacho = HudTacho.new()
	add_child(tacho)
	_anheften(tacho, 1.0, 1.0, Vector2(-HudTacho.MASS - RAND, -HudTacho.MASS - RAND))

	var unten := _spalte(Control.PRESET_CENTER_BOTTOM, Vector2(0, -8))
	unten.grow_horizontal = Control.GROW_DIRECTION_BOTH
	unten.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hilfe = _tafel_label(unten, 12, Farben.TEXT, Color.TRANSPARENT)
	hilfe.custom_minimum_size.x = 880
	hilfe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hilfe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hilfe_hinweis = _label(unten, 12, Farben.TEXT)
	hilfe_hinweis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sichtbarkeit(hilfe_hinweis, false)


func _leiste_bauen() -> void:
	leiste = PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = GRUND
	s.border_color = Farben.AKZENT
	s.border_width_bottom = 2
	s.content_margin_left = 4.0
	s.content_margin_right = 6.0
	s.content_margin_top = 4.0
	s.content_margin_bottom = 6.0
	leiste.add_theme_stylebox_override("panel", s)
	add_child(leiste)
	leiste.set_anchors_preset(Control.PRESET_TOP_WIDE)
	leiste.custom_minimum_size.y = LEISTE_H
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 0)
	leiste.add_child(reihe)

	# Ort: Region und Strasse in der ersten Zeile, darunter was in der Naehe ist
	var o := _zelle(reihe, 0.0, false)
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 8)
	o.add_child(zeile)
	ort = _label(zeile, 16, Color.WHITE)
	ort.add_theme_font_override("font", _fett)
	strasse = _gekuerzt(_label(zeile, 14, Farben.TEXT))
	strasse.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strasse.size_flags_vertical = Control.SIZE_SHRINK_END
	naehe = _gekuerzt(_label(o, 12, Farben.TEXT_LEISE))
	_huellen[ort] = o.get_parent()

	var z := _zelle(reihe, 220.0, true)
	var zz := _mit_zeichen(z, _raute_zeichen())
	ziel = _gekuerzt(_label(zz, 16, Farben.AKZENT))
	ziel.add_theme_font_override("font", _fett)
	ziel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ziel_rest = _gekuerzt(_label(z, 12, Farben.TEXT))
	_huellen[ziel] = z.get_parent()

	var f := _zelle(reihe, 0.0, true)
	fahrzeug = _gekuerzt(_label(f, 16, Color.WHITE))
	fahrzeug.add_theme_font_override("font", _fett)
	var fz := _mit_zeichen(f, _warn_zeichen())
	befund = _gekuerzt(_label(fz, 12, Farben.TEXT_LEISE))
	befund.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var b := _zelle(reihe, -1.0, true)
	bestand = _label(b, 16, Color.WHITE)
	bestand.add_theme_font_override("font", _fett)
	bestand_wort = _label(b, 12, Farben.TEXT_LEISE)
	_huellen[bestand] = b.get_parent()

	var u := _zelle(reihe, -1.0, true)
	uhr = _label(u, 16, Color.WHITE)
	uhr.add_theme_font_override("font", _fett)
	datum = _label(u, 12, Farben.TEXT_LEISE)
	_huellen[uhr] = u.get_parent()

	# Kasse als Preisschild: das Gelb hinter der Windschutzscheibe
	var schild := PanelContainer.new()
	var p := StyleBoxFlat.new()
	p.bg_color = Farben.AKZENT
	p.set_corner_radius_all(3)
	p.content_margin_left = 12.0
	p.content_margin_right = 12.0
	schild.add_theme_stylebox_override("panel", p)
	reihe.add_child(schild)
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", -3)
	k.alignment = BoxContainer.ALIGNMENT_CENTER
	schild.add_child(k)
	kasse = _schild_label(k, 18)
	kasse.add_theme_font_override("font", _fett)
	kasse_wort = _schild_label(k, 11)
	_huellen[kasse] = schild
	_ohne_umriss(reihe)


## Auf der deckenden Leiste braucht keine Schrift einen Umriss; das spart Zeichenaufrufe.
func _ohne_umriss(k: Node) -> void:
	if k is Label:
		(k as Label).add_theme_constant_override("outline_size", 0)
	for kind in k.get_children():
		_ohne_umriss(kind)


func _schild_label(eltern: Control, groesse: int) -> Label:
	var l := _label(eltern, groesse, DUNKEL)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


## Eine Zelle der Leiste. breite 0: teilt sich den freien Platz, -1: so breit wie ihr Inhalt, sonst feste Breite.
func _zelle(reihe: HBoxContainer, breite: float, strich: bool) -> VBoxContainer:
	var huelle := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = Color(1, 1, 1, 0.16)
	s.border_width_left = 1 if strich else 0
	s.content_margin_left = 12.0
	s.content_margin_right = 12.0
	huelle.add_theme_stylebox_override("panel", s)
	if breite == 0.0:
		huelle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elif breite > 0.0:
		huelle.custom_minimum_size.x = breite
	reihe.add_child(huelle)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	huelle.add_child(v)
	return v


func _mit_zeichen(eltern: Control, zeichen: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	eltern.add_child(h)
	zeichen.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	zeichen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(zeichen)
	return h


## Die gelbe Raute wie auf der Minikarte.
func _raute_zeichen() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(11, 11)
	c.draw.connect(func() -> void:
		c.draw_colored_polygon(PackedVector2Array([Vector2(5.5, 0), Vector2(11, 5.5), Vector2(5.5, 11), Vector2(0, 5.5)]),
			Farben.AKZENT))
	return c


## Warndreieck vor einem Befund: die Meldung haengt nicht nur an der Farbe.
func _warn_zeichen() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(12, 11)
	c.draw.connect(func() -> void:
		c.draw_colored_polygon(PackedVector2Array([Vector2(6, 0), Vector2(12, 11), Vector2(0, 11)]), Farben.HINWEIS)
		c.draw_rect(Rect2(5, 4, 2, 3.5), DUNKEL)
		c.draw_rect(Rect2(5, 8.5, 2, 1.5), DUNKEL))
	c.visible = false
	_warnzeichen = c
	return c


## Befundzeile unter dem Fahrzeug; warnt sie, steht das Dreieck davor und die Schrift wird gelb.
func befund_setzen(text: String, warnung: bool) -> void:
	befund.text = text
	befund.add_theme_color_override("font_color", Farben.HINWEIS if warnung else Farben.TEXT_LEISE)
	_warnzeichen.visible = warnung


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
	l.add_theme_constant_override("outline_size", 4)
	eltern.add_child(l)
	return l


## Zu lange Namen enden mit Auslassungspunkten, statt die Leiste zu sprengen.
func _gekuerzt(l: Label) -> Label:
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l


## Label auf einer dunklen Tafel mit farbigem Balken links.
func _tafel_label(eltern: Control, groesse: int, farbe: Color, balken: Color) -> Label:
	var tafel := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = GRUND
	s.border_color = balken
	s.border_width_left = 3 if balken.a > 0.0 else 0
	s.set_corner_radius_all(3)
	s.content_margin_left = 10.0
	s.content_margin_right = 10.0
	s.content_margin_top = 4.0
	s.content_margin_bottom = 4.0
	tafel.add_theme_stylebox_override("panel", s)
	tafel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	eltern.add_child(tafel)
	var l := _label(tafel, groesse, farbe)
	l.add_theme_constant_override("outline_size", 0)
	_huellen[l] = tafel
	tafel.visible = false
	return l


func _sichtbarkeit(l: Label, an: bool) -> void:
	var c: Control = _huellen.get(l, l)
	c.visible = an


## Text setzen; leer blendet das Feld aus (samt Zelle oder Tafel, wenn es deren Hauptzeile ist).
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


## Auf der grossen Karte weg mit Minikarte und Tacho; zu Fuss kein Tacho. Die Leiste bleibt.
func modus(karte_offen: bool, laeuft_zu_fuss: bool) -> void:
	karte.visible = not karte_offen
	tacho.visible = not karte_offen and not laeuft_zu_fuss


func _process(delta: float) -> void:
	if _hilfe_rest > 0.0 and _hilfe_rest != INF:
		_hilfe_rest -= delta
		if _hilfe_rest <= 0.0:
			_sichtbarkeit(hilfe, false)
			_sichtbarkeit(hilfe_hinweis, true)
