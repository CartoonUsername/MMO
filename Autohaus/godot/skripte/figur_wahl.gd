class_name FigurWahl
extends VBoxContainer
## AP175 (V93, Vorschlag Claude): die Figur einstellen - Person, Farben fuer Haut, Haar, Oberteil, Hose und Schuhe,
## Groesse und Statur. Genutzt vom Charakter-Editor und vom Fenster "Figur aendern". Nur Auswahl; die Vorschau haengt
## am Signal, gespeichert wird im Kern.

signal geaendert

const FARBFELDER := [["haut", "haut", "haut"], ["haar", "haar", "haar"], ["kleidung", "kleidung", "kleid"],
	["hose", "hose", "kleid"], ["schuhe", "schuhe", "kleid"]]  ## [Feld, Beschriftung, Schluessel der Farbnamen]
const STATUR_NAMEN := ["schmal", "normal", "kraeftig"]

var anrede := "keine"
var _wahl := {}          ## nur was gewaehlt ist; der Rest kommt von der Vorlage (Spielfigur.vollstaendig)
var _personen: Array[Button] = []
var _felder := {}        ## Feld -> [Farbfeld je Index, zuletzt der Vorlage-Knopf]
var _namen := {}         ## Feld -> Label mit dem Namen der gewaehlten Farbe
var _regler: HSlider
var _zentimeter: Label
var _staturen: Array[Button] = []


## Runder Farbknopf; die Wahl zeigt sich an Ring und Haken, nicht nur an der Farbe.
class Farbfeld extends Button:
	var farbe := Color.WHITE
	var gewaehlt := false

	func _draw() -> void:
		var m := size / 2.0
		var r := minf(size.x, size.y) / 2.0 - 3.0
		draw_circle(m, r, farbe)
		draw_arc(m, r, 0.0, TAU, 40, Color(0.55, 0.57, 0.6), 1.0, true)
		if gewaehlt:
			draw_arc(m, r + 2.0, 0.0, TAU, 40, Farben.AKZENT, 2.5, true)
			var haken := PackedVector2Array([m + Vector2(-6, 0), m + Vector2(-2, 5), m + Vector2(7, -5)])
			draw_polyline(haken, Color.BLACK, 4.5, true)
			draw_polyline(haken, Color.WHITE, 2.0, true)


func _init() -> void:
	add_theme_constant_override("separation", 6)


## Zusammengesetzte Schluessel; alle Varianten stehen in ui_texte.json (charakter.haar_3.option usw.).
static func _text(mitte: String, feld: String) -> String:
	var schluessel := "charakter.%s.%s" % [mitte, feld]
	return T.t(schluessel)


static func _farbname(art: String, index: int) -> String:
	return _text("%s_%d" % [art, index], "option")


## Vorhandenes Aussehen uebernehmen (auch alte Spielstaende mit nur drei Farben).
func setze(aussehen: Dictionary, p_anrede: String = "keine") -> void:
	anrede = p_anrede
	_wahl = {}
	for k: String in aussehen:
		_wahl[k] = int(aussehen[k])
	if get_child_count() == 0:
		_baue()
	_aktualisiere()


## Startpunkt fuer Tastatur und Gamepad: die gewaehlte Person.
func fokus() -> void:
	_personen[aussehen()["figur"]].grab_focus()


## Vollstaendiges Aussehen in ganzen Zahlen, so wie es der Kern speichert.
func aussehen() -> Dictionary:
	return Spielfigur.vollstaendig(_wahl, anrede)


## Neue Anrede: wer noch keine Person gewaehlt hat, bekommt die passende Vorlage.
func setze_anrede(p_anrede: String) -> void:
	anrede = p_anrede
	_aktualisiere()


func _zeile(titel: String) -> HBoxContainer:
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 3)
	var l := Label.new()
	l.text = titel
	l.custom_minimum_size.x = 112
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Farben.TEXT_LEISE)
	z.add_child(l)
	add_child(z)
	return z


func _knopf(eltern: Control, text: String, wenn: Callable) -> Button:
	var k := Button.new()
	k.text = text
	k.add_theme_font_size_override("font_size", 14)
	k.pressed.connect(wenn)
	eltern.add_child(k)
	return k


func _baue() -> void:
	var raster := GridContainer.new()
	raster.columns = 8
	raster.add_theme_constant_override("h_separation", 5)
	raster.add_theme_constant_override("v_separation", 5)
	add_child(raster)
	for i in Spielfigur.figuren().size():
		var k := Button.new()
		k.custom_minimum_size = Vector2(68, 112)
		k.icon = load(Spielfigur.ORDNER + str(Spielfigur.figuren()[i]["datei"]) + ".png")
		k.expand_icon = true
		k.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		k.tooltip_text = T.t("charakter.figur_nummer.hinweis", {"nummer": i + 1})
		k.pressed.connect(_waehle.bind("figur", i))
		raster.add_child(k)
		_personen.append(k)
	for f in FARBFELDER:
		var feld: String = f[0]
		var z := _zeile(_text(f[1], "beschriftung"))
		var vorlage := _knopf(z, T.t("charakter.farbe_original.knopf"), _waehle.bind(feld, Spielfigur.ORIGINAL))
		vorlage.custom_minimum_size = Vector2(96, 34)
		var liste: Array = []
		var palette: Array = Spielfigur.PALETTEN[feld]
		for i in palette.size():
			var k := Farbfeld.new()
			k.flat = true
			k.farbe = palette[i]
			k.custom_minimum_size = Vector2(34, 34)
			k.tooltip_text = _farbname(f[2], i)
			k.pressed.connect(_waehle.bind(feld, i))
			z.add_child(k)
			liste.append(k)
		liste.append(vorlage)
		_felder[feld] = liste
		var name := Label.new()
		name.add_theme_font_size_override("font_size", 13)
		name.clip_text = true
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		z.add_child(name)
		_namen[feld] = [name, f[2]]
	var gz := _zeile(T.t("charakter.groesse.beschriftung"))
	_regler = HSlider.new()
	_regler.min_value = Spielfigur.GROESSE_MIN
	_regler.max_value = Spielfigur.GROESSE_MAX
	_regler.custom_minimum_size = Vector2(300, 28)
	_regler.focus_mode = Control.FOCUS_ALL
	_regler.value_changed.connect(func(w: float): _waehle("groesse", int(w)))
	gz.add_child(_regler)
	_zentimeter = Label.new()
	_zentimeter.custom_minimum_size.x = 70
	_zentimeter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gz.add_child(_zentimeter)
	var sz := _zeile(T.t("charakter.statur.beschriftung"))
	for i in STATUR_NAMEN.size():
		var k := _knopf(sz, _text("statur_" + STATUR_NAMEN[i], "option"), _waehle.bind("statur", i))
		k.custom_minimum_size = Vector2(110, 34)
		k.toggle_mode = true
		_staturen.append(k)


func _waehle(feld: String, wert: int) -> void:
	_wahl[feld] = wert
	_aktualisiere()
	geaendert.emit()


## Auswahlzeichen setzen, ohne die Knoepfe neu zu bauen (der Tastaturfokus bleibt stehen).
func _aktualisiere() -> void:
	var a := aussehen()
	for i in _personen.size():
		var stil := StyleBoxFlat.new()
		stil.bg_color = Farben.KNOPF if i == a["figur"] else Farben.GRUND_HELL
		stil.border_color = Farben.AKZENT
		stil.set_border_width_all(3 if i == a["figur"] else 0)
		stil.set_corner_radius_all(3)
		stil.set_content_margin_all(3)
		for zustand in ["normal", "hover", "pressed"]:
			_personen[i].add_theme_stylebox_override(zustand, stil)
	for feld: String in _felder:
		var liste: Array = _felder[feld]
		var n: int = liste.size() - 1
		for i in n:
			var k := liste[i] as Farbfeld
			k.gewaehlt = a[feld] == i
			k.queue_redraw()
		var vorlage := liste[n] as Button
		vorlage.toggle_mode = true
		vorlage.set_pressed_no_signal(a[feld] >= n)
		var name: Label = _namen[feld][0]
		name.text = "" if a[feld] >= n else _farbname(_namen[feld][1], a[feld])
		# graues Haar, Muetze, Glatze: diese Person behaelt ihre Haare
		if feld == "haar":
			var fest := not bool(Spielfigur.figuren()[a["figur"]]["haar_faerbbar"])
			for k: Button in liste:
				k.disabled = fest
				k.modulate.a = 0.35 if fest else 1.0
			if fest:
				name.text = T.t("charakter.haar_fest.hinweis")
	_regler.set_value_no_signal(a["groesse"])
	_zentimeter.text = T.t("charakter.groesse.zeile", {"zentimeter": a["groesse"]})
	for i in _staturen.size():
		_staturen[i].set_pressed_no_signal(a["statur"] == i)
