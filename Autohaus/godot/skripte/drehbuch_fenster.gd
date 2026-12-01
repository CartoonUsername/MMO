class_name DrehbuchFenster
extends CanvasLayer
## Zeigt Szenen aus dem Drehbuch (K4a/K4b) als Textfenster ueber dem Hof.
## Die Logik steckt in DrehbuchLeser; hier nur Darstellung und Tasten:
##   Leertaste/Enter/Klick: weiter · 1-4: Antwort waehlen · N: naechste Szene
##   S: vorspulen bis zur naechsten Antwort · L: Sprache wechseln · Esc: schliessen
## Im Spiel (AP19, Vorschlag Claude nach Recherche): Kurzfassung des Lesers, immer nur eine Zeile im Kasten
## (hoechstens rund zwei Zeilen Text), die Zeile laeuft schnell ein (Klick zeigt sie sofort ganz), der Hof
## bleibt sichtbar. "Geschichte nachlesen" zeigt die Langfassung mit Verlauf wie bisher.

signal geschlossen
signal entschieden(auftrag: String, entscheidung: String, wahl: String)
signal szene_beendet(szene_id: String)

const HG := Color(0.055, 0.075, 0.105, 1.0)
const TEXT := Color(0.90, 0.93, 0.97)
const TEXT_LEISE := Color(0.62, 0.68, 0.75)
const AKZENT := Color(0.29, 0.64, 1.0)
const SCHRIFT := Color(0.95, 0.82, 0.45)

var leser: DrehbuchLeser
var folge: Array = []         ## Szenen-IDs, die nacheinander gelesen werden
var folge_index := 0
var verlauf: Array = []       ## bisher gezeigte Zeilen der aktuellen Szene (BBCode)
var wahl_offen := false
## Im Spielmodus gilt eine Szene erst als gesehen, wenn sie zu Ende gelesen ist; N (ueberspringen)
## ist dann aus, und Esc schliesst nur - die Szene kommt nach der naechsten Handlung wieder.
var spielmodus := false
var sprache_wunsch := "de"
var kurz := true               ## Kurzfassung (Einstellung "dialoge"); aus beim Nachlesen
const ZEICHEN_JE_SEKUNDE := 90.0
var _einlauf := 1.0            ## Anteil der aktuellen Zeile, der schon zu sehen ist

var rahmen: PanelContainer
var titel: Label
var text: RichTextLabel
var antworten: VBoxContainer
var fuss: Label


func _ready() -> void:
	layer = 20
	visible = false
	var abdunkeln := ColorRect.new()  # der Hof bleibt sichtbar, tritt aber zurueck
	abdunkeln.color = Color(0, 0, 0, 0.45)
	abdunkeln.set_anchors_preset(Control.PRESET_FULL_RECT)
	abdunkeln.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(abdunkeln)
	rahmen = PanelContainer.new()
	rahmen.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	rahmen.custom_minimum_size = Vector2(980, 380)
	rahmen.position = Vector2(-490, -450)
	rahmen.anchor_left = 0.5
	rahmen.anchor_right = 0.5
	rahmen.anchor_top = 1.0
	rahmen.anchor_bottom = 1.0
	var stil := StyleBoxFlat.new()
	stil.bg_color = HG
	stil.set_corner_radius_all(10)
	stil.set_content_margin_all(18)
	stil.border_color = AKZENT
	stil.set_border_width_all(2)
	rahmen.add_theme_stylebox_override("panel", stil)
	add_child(rahmen)
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 8)
	rahmen.add_child(spalte)
	titel = Label.new()
	titel.add_theme_font_size_override("font_size", 14)
	titel.add_theme_color_override("font_color", AKZENT)
	spalte.add_child(titel)
	text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.scroll_following = true
	text.custom_minimum_size = Vector2(940, 250)
	text.add_theme_font_size_override("normal_font_size", 17)
	text.add_theme_font_size_override("bold_font_size", 17)
	text.add_theme_font_size_override("italics_font_size", 17)
	text.add_theme_color_override("default_color", TEXT)
	spalte.add_child(text)
	antworten = VBoxContainer.new()
	spalte.add_child(antworten)
	fuss = Label.new()
	fuss.add_theme_font_size_override("font_size", 12)
	fuss.add_theme_color_override("font_color", TEXT_LEISE)
	spalte.add_child(fuss)


## Oeffnet das Fenster mit einer Folge von Szenen (z. B. dem Prolog).
func oeffne(drehbuch: Dictionary, szenen_ids: Array, sprache: String = "de", entscheidungen: Dictionary = {},
		werte: Dictionary = {}) -> void:
	leser = DrehbuchLeser.new(drehbuch, sprache, entscheidungen)
	leser.werte = werte
	leser.kurz = kurz
	_layout()
	folge = szenen_ids
	folge_index = 0
	visible = true
	_starte_szene()


func schliesse() -> void:
	visible = false
	geschlossen.emit()


func _starte_szene() -> void:
	if folge_index >= folge.size():
		schliesse()
		return
	leser.starte(folge[folge_index])
	verlauf = []
	_kopf()
	weiter()


func _kopf(ort: String = "") -> void:
	titel.text = "%s   (%d/%d)" % [leser.titel(), folge_index + 1, folge.size()]
	if ort != "":
		titel.text += "   ·   " + ort


## Kurzfassung: kleiner Kasten unten, eine Zeile; Langfassung: grosser Kasten mit Verlauf.
func _layout() -> void:
	var hoehe := 190.0 if kurz else 380.0
	rahmen.custom_minimum_size = Vector2(980, hoehe)
	rahmen.offset_left = -490
	rahmen.offset_right = 490
	rahmen.offset_top = -hoehe - (40.0 if kurz else 70.0)
	rahmen.offset_bottom = -(40.0 if kurz else 70.0)
	rahmen.grow_vertical = Control.GROW_DIRECTION_BEGIN  # mit Antworten waechst der Kasten nach oben
	if kurz:
		text.custom_minimum_size = Vector2(940, 84)
		text.add_theme_font_size_override("normal_font_size", 19)
		text.add_theme_font_size_override("bold_font_size", 19)
		text.add_theme_font_size_override("italics_font_size", 19)
	else:
		text.custom_minimum_size = Vector2(940, 250)
		text.add_theme_font_size_override("normal_font_size", 17)
		text.add_theme_font_size_override("bold_font_size", 17)
		text.add_theme_font_size_override("italics_font_size", 17)


func _process(dt: float) -> void:
	if not visible or _einlauf >= 1.0 or text.get_total_character_count() == 0:
		return
	_einlauf = minf(1.0, _einlauf + dt * ZEICHEN_JE_SEKUNDE / float(text.get_total_character_count()))
	text.visible_ratio = _einlauf


## Spult bis zur naechsten Antwort oder zum Ende der Szene vor (der Text bleibt im Verlauf nachlesbar).
func vorspulen() -> void:
	var szene := folge_index
	var sicherung := 0
	while visible and not wahl_offen and folge_index == szene and sicherung < 500:
		weiter()
		sicherung += 1


## Ein Schritt vorwaerts. Am Szenenende geht es zur naechsten Szene der Folge.
func weiter() -> void:
	if wahl_offen:
		return
	var s := leser.naechstes()
	if s.is_empty():
		szene_beendet.emit(folge[folge_index])
		folge_index += 1
		_starte_szene()
		return
	if s["art"] == "wahl":
		_zeige_wahl(s["optionen"])
		return
	if kurz and s["art"] == "ort":
		_kopf(str(s["ort"]))  # der Ort steht in der Kopfzeile, nicht als eigener Schritt
		weiter()
		return
	verlauf.append(_zeile(s))
	_einlauf = 0.0 if kurz else 1.0
	_zeichne()


func waehle(index: int) -> void:
	if not wahl_offen:
		return
	var option: Button = antworten.get_child(index) if index < antworten.get_child_count() else null
	if option == null:
		return
	verlauf.append("[color=#%s]▸ %s[/color]" % [AKZENT.to_html(false), option.get_meta("text")])
	wahl_offen = false
	for k in antworten.get_children():
		k.queue_free()
	var e := leser.waehle(index)
	if not e.is_empty():
		entschieden.emit(e["auftrag"], e["entscheidung"], e["wahl"])
	weiter()


func _zeige_wahl(optionen: Array) -> void:
	wahl_offen = true
	for i in optionen.size():
		var b := Button.new()
		b.text = "%d   %s" % [i + 1, DrehbuchLeser.als_bbcode(str(optionen[i])).replace("[b]", "").replace("[/b]", "").replace("[i]", "").replace("[/i]", "")]
		b.set_meta("text", DrehbuchLeser.als_bbcode(str(optionen[i])))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(waehle.bind(i))
		antworten.add_child(b)
	_zeichne()


func _zeile(s: Dictionary) -> String:
	match s["art"]:
		"ort":
			return "[color=#%s][b]%s[/b][/color]  [i]%s[/i]" % [TEXT_LEISE.to_html(false), s["ort"], DrehbuchLeser.als_bbcode(s["text"])]
		"rede":
			var regie := " [color=#%s][i](%s)[/i][/color]" % [TEXT_LEISE.to_html(false), s["regie"]] if s.has("regie") else ""
			return "[color=#%s][b]%s[/b][/color]%s  %s" % [AKZENT.to_html(false), s["sprecher"], regie, DrehbuchLeser.als_bbcode(s["text"])]
		"schrift":
			return "[color=#%s][i]%s[/i][/color]" % [SCHRIFT.to_html(false), str(s["text"]).replace("\n", "\n")]
		"regie":
			return "[color=#%s][i]%s[/i][/color]" % [TEXT_LEISE.to_html(false), DrehbuchLeser.als_bbcode(s["text"])]
		"hinweis":
			return "[color=#%s]⟶ %s[/color]" % [TEXT_LEISE.to_html(false), DrehbuchLeser.als_bbcode(s["text"])]
		"tabelle":
			var zeilen: Array = []
			for z in s["zeilen"]:
				zeilen.append(" · ".join(z.map(func(c): return DrehbuchLeser.als_bbcode(str(c)))))
			return "\n".join(zeilen)
		"liste":
			return "\n".join(s["punkte"].map(func(p): return "– " + DrehbuchLeser.als_bbcode(str(p))))
	return DrehbuchLeser.als_bbcode(str(s.get("text", "")))


func _zeichne() -> void:
	text.text = "\n".join(verlauf.slice(maxi(0, verlauf.size() - (1 if kurz else 6))))
	text.visible_ratio = _einlauf if kurz else 1.0
	var andere := T.t("einstellung.andere_sprache.option")
	if wahl_offen:
		fuss.text = T.t("steuerung.dialog_wahl.zeile", {"anzahl": antworten.get_child_count(), "andere": andere})
	else:
		fuss.text = T.t("steuerung.dialog_weiter.zeile" if spielmodus else "steuerung.dialog_weiter_szene.zeile",
			{"andere": andere})


func _input(ereignis: InputEvent) -> void:
	if not visible:
		return
	if ereignis is InputEventKey and ereignis.pressed and not ereignis.echo:
		match ereignis.keycode:
			KEY_ESCAPE:
				schliesse()
			KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
				_weiter_oder_ganz()
			KEY_S:
				vorspulen()
			KEY_N:
				if spielmodus:
					return
				wahl_offen = false
				for k in antworten.get_children():
					k.queue_free()
				folge_index += 1
				_starte_szene()
			KEY_L:
				leser.sprache = "en" if leser.sprache == "de" else "de"
				sprache_wunsch = leser.sprache
				T.setze_sprache(leser.sprache)  # L schaltet die ganze Oberflaeche um
				titel.text = "%s   (%d/%d)" % [leser.titel(), folge_index + 1, folge.size()]
				_zeichne()
			KEY_1, KEY_2, KEY_3, KEY_4:
				waehle(ereignis.keycode - KEY_1)
		get_viewport().set_input_as_handled()
	elif ereignis is InputEventMouseButton and ereignis.pressed and ereignis.button_index == MOUSE_BUTTON_LEFT and not wahl_offen:
		_weiter_oder_ganz()
		get_viewport().set_input_as_handled()


## Erster Druck zeigt eine einlaufende Zeile sofort ganz, der zweite geht weiter.
func _weiter_oder_ganz() -> void:
	if kurz and _einlauf < 1.0:
		_einlauf = 1.0
		text.visible_ratio = 1.0
		return
	weiter()
