class_name UI
extends RefCounted
## Bausteine fuer Fahrzeugakte und Gespraech (Vorschlag Claude 2026-12-01, Inhaberwunsch: "nicht einfach in Fenster
## reingeklatscht"). Nur Darstellung, keine Rechnung: Werte und Texte kommen fertig aus Kern und T.
## Gestaltung: Karten auf Asphaltgrund, ein farbiger Randstreifen traegt den Zustand, Zahlen gross, Beschriftung klein.


## Ueberschrift eines Abschnitts in normaler Schreibweise (keine Grossbuchstaben-Etiketten).
static func abschnitt(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Farben.TEXT_LEISE)
	return l


## Karte mit optionalem Randstreifen links (Zustand: GUT, SCHLECHT, WARNUNG, AKZENT); gibt den Inhaltskasten zurueck.
static func karte(eltern: Control, streifen: Color = Color(0, 0, 0, 0), hg: Color = Farben.GRUND_HELL,
		abstand: int = 6) -> VBoxContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = hg
	s.set_corner_radius_all(6)
	s.content_margin_left = 14
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	if streifen.a > 0.0:
		s.border_color = streifen
		s.border_width_left = 4
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eltern.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", abstand)
	p.add_child(v)
	return v


## Kennzahl: grosser Wert, darunter die Beschriftung. Farbe des Werts traegt die Bewertung, die Beschriftung bleibt.
static func kachel(eltern: Control, wert: String, beschriftung: String, farbe: Color = Farben.TEXT,
		breite: float = 150.0) -> VBoxContainer:
	var v := karte(eltern, Color(0, 0, 0, 0), Farben.GRUND_TIEF, 2)
	(v.get_parent() as Control).custom_minimum_size.x = breite
	v.add_child(_text(wert, 22, farbe))
	var b := _text(beschriftung, 12, Farben.TEXT_LEISE)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(b)
	return v


## Kopf einer Akte: Name gross, eine leise Unterzeile.
static func kopf(eltern: Control, titel: String, unterzeile: String) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	eltern.add_child(v)
	v.add_child(_text(titel, 24, Farben.TEXT))
	if unterzeile != "":
		v.add_child(_text(unterzeile, 14, Farben.TEXT_LEISE))


## Sprechblase: Kunde links auf hellem Grund, du rechts mit gelbem Rand. Name klein darueber.
static func sprechblase(eltern: Control, name: String, text: String, rechts: bool, farbe: Color = Farben.TEXT) -> void:
	var z := HBoxContainer.new()
	eltern.add_child(z)
	if rechts:
		var luecke := Control.new()
		luecke.custom_minimum_size.x = 48
		z.add_child(luecke)
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Farben.KNOPF if rechts else Farben.GRUND_HELL
	s.set_corner_radius_all(10)
	if rechts:
		s.corner_radius_top_right = 2
		s.border_color = Farben.AKZENT
		s.border_width_right = 3
	else:
		s.corner_radius_top_left = 2
	s.set_content_margin_all(9)
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	z.add_child(p)
	if not rechts:
		var luecke := Control.new()
		luecke.custom_minimum_size.x = 48
		z.add_child(luecke)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	if name != "":
		v.add_child(_text(name, 12, Farben.AKZENT if rechts else Farben.TEXT_LEISE))
	var t := _text(text, 14, farbe)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(t)


## Kleines Kennzeichen (Stimmung, Quelle, Beleg): Text in einer flachen Kapsel.
static func marke(eltern: Control, text: String, farbe: Color = Farben.TEXT) -> void:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Farben.GRUND_TIEF
	s.set_corner_radius_all(10)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	s.border_color = farbe.darkened(0.35)
	s.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", s)
	eltern.add_child(p)
	p.add_child(_text(text, 13, farbe))


## Geduld als Balken aus Segmenten (Zahl steht daneben im Text, nicht nur in der Grafik).
static func segmente(eltern: Control, voll: int, gesamt: int) -> void:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 3)
	eltern.add_child(z)
	for i in gesamt:
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(14, 8)
		r.color = Farben.AKZENT if i < voll else Farben.KNOPF
		z.add_child(r)


static func _text(text: String, groesse: int, farbe: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l
