extends Control
## Charakter-Editor (AP20, Inhaberwunsch V20): Name, Anrede, Aussehen, Herkunft und das eigene Startauto,
## bevor das Spiel beginnt. Links zwei Reiter (Figur; Name und Start), rechts die Figur in 3D (AP175). "Losfahren" gibt die
## Auswahl ueber Startwahl an das Spiel weiter; der Kern legt sie mit dem Befehl "spielfigur" fest.
## Bildlauf: --charakter-bilder <ordner>.

const SPIEL := "res://szenen/spiel.tscn"
const MENUE := "res://szenen/hauptmenue.tscn"
const AKZENT := Farben.AKZENT
const TEXT := Farben.TEXT
const LEISE := Farben.TEXT_LEISE
const LACKE := ["silber", "dunkelblau", "rot", "dunkelgruen", "schwarz", "beige"]
const VORNAMEN := ["Ada", "Jule", "Mira", "Tom", "Ben", "Kai", "Lena", "Sami", "Noah", "Eda"]  # text-ok: Eigennamen

var wahl := {"vorname": "", "nachname": "Dornegg", "anrede": "keine",  # text-ok: Familienname (der Hof ist ein Erbe)
	"aussehen": {}, "herkunft": "werkstatt", "startauto": "kleinwagen", "lack": "silber"}
var reiter := "figur"
var reiter_knoepfe := {}
var links: VBoxContainer
var figur_wahl: FigurWahl
var vorschau: FigurVorschau
var meldung: Label


func _ready() -> void:
	Einstellungen.anwenden()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	wahl["vorname"] = VORNAMEN[rng.randi() % VORNAMEN.size()]
	_baue()
	figur_wahl.fokus.call_deferred()
	var bilder := _argument("--charakter-bilder")
	if bilder != "":
		_mache_bilder.call_deferred(bilder)


func _argument(name: String) -> String:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i] == name and i + 1 < a.size():
			return a[i + 1]
	return ""


## Zusammengesetzte Schluessel; alle Varianten stehen in ui_texte.json (charakter.anrede_frau.option usw.).
static func _schluessel(muster: String, wert: String, feld: String) -> String:
	var mitte := muster % wert
	return "charakter.%s.%s" % [mitte, feld]


func _label(text: String, groesse: int, farbe: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _knopf(eltern: Control, text: String, wenn: Callable, gewaehlt: bool = false) -> Button:
	var k := Button.new()
	k.text = text
	k.toggle_mode = true
	k.button_pressed = gewaehlt
	k.add_theme_font_size_override("font_size", 15)
	k.pressed.connect(wenn)
	eltern.add_child(k)
	return k


func _reihe(titel: String) -> HBoxContainer:
	links.add_child(_label(titel, 14, LEISE))
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 6)
	links.add_child(z)
	return z


## Einmal aufgebaut: Titel, Reiter, Inhalt des Reiters, feste Knoepfe unten und rechts die Vorschau.
func _baue() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var hg := ColorRect.new()
	hg.color = Farben.GRUND_TIEF
	hg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(hg)
	var spalten := HBoxContainer.new()
	spalten.set_anchors_preset(Control.PRESET_FULL_RECT)
	spalten.add_theme_constant_override("separation", 24)
	spalten.offset_left = 32
	spalten.offset_top = 16
	spalten.offset_right = -32
	spalten.offset_bottom = -16
	add_child(spalten)
	var links_rahmen := VBoxContainer.new()
	links_rahmen.custom_minimum_size.x = 600
	links_rahmen.add_theme_constant_override("separation", 8)
	spalten.add_child(links_rahmen)
	links_rahmen.add_child(_label(T.t("charakter.uebersicht.titel"), 28, AKZENT))
	var reiter_zeile := HBoxContainer.new()
	reiter_zeile.add_theme_constant_override("separation", 4)
	links_rahmen.add_child(reiter_zeile)
	var gruppe := ButtonGroup.new()
	for r in ["figur", "start"]:
		var k := _knopf(reiter_zeile, T.t(_schluessel("reiter_%s", r, "knopf")), _setze_reiter.bind(r), reiter == r)
		k.button_group = gruppe
		k.custom_minimum_size = Vector2(190, 36)
		reiter_knoepfe[r] = k
	var rollen := ScrollContainer.new()
	rollen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rollen.follow_focus = true
	links_rahmen.add_child(rollen)
	var inhalt := VBoxContainer.new()
	inhalt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rollen.add_child(inhalt)
	figur_wahl = FigurWahl.new()
	inhalt.add_child(figur_wahl)
	links = VBoxContainer.new()
	links.add_theme_constant_override("separation", 8)
	inhalt.add_child(links)
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	links_rahmen.add_child(unten)  # fest unten, ausserhalb der Rollleiste
	for k in [[T.t("charakter.zurueck.knopf"), func(): get_tree().change_scene_to_file(MENUE)],
			[T.t("charakter.zufall.knopf"), _zufall], [T.t("charakter.los.knopf"), _los]]:
		var b := Button.new()
		b.text = k[0]
		b.custom_minimum_size = Vector2(150, 42)
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(k[1])
		unten.add_child(b)
	meldung = _label("", 14, Farben.SCHLECHT)
	unten.add_child(meldung)
	meldung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rechts := VBoxContainer.new()
	rechts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rechts.add_theme_constant_override("separation", 8)
	spalten.add_child(rechts)
	vorschau = FigurVorschau.new()
	vorschau.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rechts.add_child(vorschau)
	rechts.add_child(FigurFenster.ansicht_knoepfe(vorschau))
	rechts.add_child(_label(T.t("charakter.figur.hinweis"), 13, LEISE))
	figur_wahl.setze(wahl["aussehen"], wahl["anrede"])
	figur_wahl.geaendert.connect(_figur_geaendert)
	_fuelle_start()
	_zeige_figur()


## Reiter "Name und Start"; wird bei jeder Wahl neu gefuellt.
func _fuelle_start() -> void:
	figur_wahl.visible = reiter == "figur"
	links.visible = reiter == "start"
	for k in links.get_children():
		links.remove_child(k)
		k.queue_free()
	var namen := HBoxContainer.new()
	namen.add_theme_constant_override("separation", 12)
	links.add_child(namen)
	_feld(namen, T.t("charakter.vorname.beschriftung"), wahl["vorname"], "vorname")
	_feld(namen, T.t("charakter.nachname.beschriftung"), wahl["nachname"], "nachname")
	var anrede := _reihe(T.t("charakter.anrede.beschriftung"))
	for a in KernSpiel.ANREDEN:
		_knopf(anrede, T.t(_schluessel("anrede_%s", a, "option")), func(): _setze("anrede", a), wahl["anrede"] == a)
	links.add_child(_label(T.t("charakter.herkunft.beschriftung"), 14, LEISE))
	for h in KernSpiel.HERKUENFTE:
		var z := HBoxContainer.new()
		z.add_theme_constant_override("separation", 10)
		links.add_child(z)
		var k := _knopf(z, T.t(_schluessel("herkunft_%s", h, "option")), func(): _setze("herkunft", h), wahl["herkunft"] == h)
		k.custom_minimum_size.x = 190
		var erkl := _label(T.t(_schluessel("herkunft_%s", h, "erklaerung"), {"betrag": T.eur(int(KernSpiel.HERKUENFTE["kaufmann"]["erspartes_cent"]))}),
			13, TEXT if wahl["herkunft"] == h else LEISE)
		erkl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		z.add_child(erkl)
	var auto := _reihe(T.t("charakter.startauto.beschriftung"))
	for a in KernSpiel.STARTAUTOS:
		_knopf(auto, T.t(_schluessel("startauto_%s", a, "option")), func(): _setze("startauto", a), wahl["startauto"] == a)
	links.add_child(_label(T.t("charakter.startauto.erklaerung"), 13, LEISE))
	var lack := _reihe(T.t("charakter.lack.beschriftung"))
	for l in LACKE:
		var feld := FigurWahl.Farbfeld.new()
		feld.flat = true
		feld.farbe = Daten.farbe(l)
		feld.gewaehlt = wahl["lack"] == l
		feld.custom_minimum_size = Vector2(36, 36)
		feld.pressed.connect(_setze.bind("lack", l))
		lack.add_child(feld)


func _feld(eltern: Control, titel: String, wert: String, schluessel: String) -> void:
	var box := VBoxContainer.new()
	box.add_child(_label(titel, 14, LEISE))
	var f := LineEdit.new()
	f.text = wert
	f.max_length = 30
	f.custom_minimum_size = Vector2(260, 38)
	f.add_theme_font_size_override("font_size", 17)
	f.text_changed.connect(func(t): wahl[schluessel] = t.strip_edges())
	box.add_child(f)
	eltern.add_child(box)


## Die Figur allein; im Reiter "Start" steht das gewaehlte Auto daneben.
func _zeige_figur() -> void:
	vorschau.zeige(wahl["aussehen"], wahl["anrede"], wahl["startauto"] if reiter == "start" else "", wahl["lack"])


func _figur_geaendert() -> void:
	wahl["aussehen"] = figur_wahl.aussehen()
	_zeige_figur()


func _setze_reiter(r: String) -> void:
	reiter = r
	(reiter_knoepfe[r] as Button).button_pressed = true  # die Gruppe loest den anderen Reiter
	vorschau.gesicht(false)
	_fuelle_start()
	_zeige_figur()


func _setze(schluessel: String, wert: Variant) -> void:
	wahl[schluessel] = wert
	if schluessel == "anrede":
		figur_wahl.setze_anrede(wert)
		if not wahl["aussehen"].is_empty():
			wahl["aussehen"] = figur_wahl.aussehen()
	_fuelle_start()
	_zeige_figur()


func _zufall() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	wahl["vorname"] = VORNAMEN[rng.randi() % VORNAMEN.size()]
	wahl["anrede"] = KernSpiel.ANREDEN[rng.randi() % KernSpiel.ANREDEN.size()]
	var person := rng.randi() % Spielfigur.figuren().size()
	var a := {"figur": person, "statur": rng.randi() % Spielfigur.STATUR.size()}
	for feld: String in Spielfigur.PALETTEN:  # jede zweite Farbe bleibt wie in der Vorlage
		a[feld] = rng.randi() % (Spielfigur.PALETTEN[feld] as Array).size() if rng.randf() < 0.5 else Spielfigur.ORIGINAL
	figur_wahl.setze(a, wahl["anrede"])
	wahl["aussehen"] = figur_wahl.aussehen()
	wahl["herkunft"] = KernSpiel.HERKUENFTE.keys()[rng.randi() % KernSpiel.HERKUENFTE.size()]
	wahl["startauto"] = KernSpiel.STARTAUTOS[rng.randi() % KernSpiel.STARTAUTOS.size()]
	wahl["lack"] = LACKE[rng.randi() % LACKE.size()]
	_fuelle_start()
	_zeige_figur()


func _los() -> void:
	if str(wahl["vorname"]).strip_edges() == "" or str(wahl["nachname"]).strip_edges() == "":
		meldung.text = T.t("charakter.name_fehlt.meldung")
		return
	wahl["aussehen"] = figur_wahl.aussehen()
	Startwahl.setze("neu")
	Startwahl.charakter = wahl.duplicate(true)
	get_tree().change_scene_to_file(Startwahl.ziel_nach_editor())


func _mache_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	await _bild(ordner, "charakter-1.png")
	figur_wahl.setze({"figur": 10, "haar": 3, "kleidung": 7, "hose": 3, "statur": 1, "groesse": 184}, "herr")
	_figur_geaendert()
	vorschau.gesicht(true)
	await _bild(ordner, "charakter-2.png")
	_setze("herkunft", "kaufmann")
	_setze("startauto", "transporter")
	_setze_reiter("start")
	await _bild(ordner, "charakter-3.png")
	print("CHARAKTER-FERTIG")
	get_tree().quit()


func _bild(ordner: String, datei: String) -> void:
	for i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ordner.path_join(datei))
