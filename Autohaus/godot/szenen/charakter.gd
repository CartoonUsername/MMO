extends Control
## Charakter-Editor (AP20, Inhaberwunsch V20): Name, Anrede, Aussehen, Herkunft und das eigene Startauto,
## bevor das Spiel beginnt. Links die Auswahl, rechts die Figur mit dem Auto in 3D. "Losfahren" gibt die
## Auswahl ueber Startwahl an das Spiel weiter; der Kern legt sie mit dem Befehl "spielfigur" fest.
## Bildlauf: --charakter-bilder <ordner>.

const SPIEL := "res://szenen/spiel.tscn"
const MENUE := "res://szenen/hauptmenue.tscn"
const AKZENT := Color(0.29, 0.64, 1.0)
const TEXT := Color(0.90, 0.93, 0.97)
const LEISE := Color(0.62, 0.68, 0.75)
const LACKE := ["silber", "dunkelblau", "rot", "dunkelgruen", "schwarz", "beige"]
const VORNAMEN := ["Ada", "Jule", "Mira", "Tom", "Ben", "Kai", "Lena", "Sami", "Noah", "Eda"]  # text-ok: Eigennamen

var wahl := {"vorname": "", "nachname": "Dornegg", "anrede": "keine",  # text-ok: Familienname (der Hof ist ein Erbe)
	"aussehen": {"haut": 1, "haar": 1, "kleidung": 0}, "herkunft": "werkstatt", "startauto": "kleinwagen",
	"lack": "silber"}
var links: VBoxContainer
var vorschau_wurzel: Node3D
var meldung: Label
var vorname_feld: LineEdit
var nachname_feld: LineEdit
var _drehung := 0.0


func _ready() -> void:
	Einstellungen.anwenden()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	wahl["vorname"] = VORNAMEN[rng.randi() % VORNAMEN.size()]
	_baue()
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
	links.add_child(_label(titel.to_upper(), 12, LEISE))
	var z := HBoxContainer.new()
	z.add_theme_constant_override("separation", 6)
	links.add_child(z)
	return z


func _farbfeld(eltern: Control, farbe: Color, gewaehlt: bool, wenn: Callable) -> void:
	var k := Button.new()
	k.custom_minimum_size = Vector2(34, 34)
	var stil := StyleBoxFlat.new()
	stil.bg_color = farbe
	stil.set_corner_radius_all(17)
	stil.border_color = AKZENT if gewaehlt else Color(0.3, 0.3, 0.35)
	stil.set_border_width_all(3 if gewaehlt else 1)
	for zustand in ["normal", "hover", "pressed", "focus"]:
		k.add_theme_stylebox_override(zustand, stil)
	k.pressed.connect(wenn)
	eltern.add_child(k)


func _baue() -> void:
	for k in get_children():
		k.queue_free()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var hg := ColorRect.new()
	hg.color = Color(0.10, 0.12, 0.16)
	hg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(hg)
	var spalten := HBoxContainer.new()
	spalten.set_anchors_preset(Control.PRESET_FULL_RECT)
	spalten.add_theme_constant_override("separation", 24)
	spalten.offset_left = 32
	spalten.offset_top = 24
	spalten.offset_right = -32
	spalten.offset_bottom = -24
	add_child(spalten)
	var links_rahmen := VBoxContainer.new()
	links_rahmen.custom_minimum_size.x = 600
	links_rahmen.add_theme_constant_override("separation", 8)
	spalten.add_child(links_rahmen)
	var rollen := ScrollContainer.new()
	rollen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	links_rahmen.add_child(rollen)
	links = VBoxContainer.new()
	links.add_theme_constant_override("separation", 8)
	links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rollen.add_child(links)
	links.add_child(_label(T.t("charakter.uebersicht.titel"), 28, AKZENT))
	# Name
	var namen := HBoxContainer.new()
	namen.add_theme_constant_override("separation", 12)
	links.add_child(namen)
	vorname_feld = _feld(namen, T.t("charakter.vorname.beschriftung"), wahl["vorname"], "vorname")
	nachname_feld = _feld(namen, T.t("charakter.nachname.beschriftung"), wahl["nachname"], "nachname")
	var anrede := _reihe(T.t("charakter.anrede.beschriftung"))
	for a in KernSpiel.ANREDEN:
		_knopf(anrede, T.t(_schluessel("anrede_%s", a, "option")), func(): _setze("anrede", a), wahl["anrede"] == a)
	# Aussehen
	for teil in [["haut", Spielfigur.HAUT], ["haar", Spielfigur.HAAR], ["kleidung", Spielfigur.KLEIDUNG]]:
		var z := _reihe(T.t(_schluessel("%s", teil[0], "beschriftung")))
		for i in (teil[1] as Array).size():
			_farbfeld(z, teil[1][i], int(wahl["aussehen"][teil[0]]) == i, _setze_aussehen.bind(teil[0], i))
	# Herkunft
	links.add_child(_label(T.t("charakter.herkunft.beschriftung").to_upper(), 12, LEISE))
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
	# Startauto
	var auto := _reihe(T.t("charakter.startauto.beschriftung"))
	for a in KernSpiel.STARTAUTOS:
		_knopf(auto, T.t(_schluessel("startauto_%s", a, "option")), func(): _setze("startauto", a), wahl["startauto"] == a)
	links.add_child(_label(T.t("charakter.startauto.erklaerung"), 13, LEISE))
	var lack := _reihe(T.t("charakter.lack.beschriftung"))
	for l in LACKE:
		_farbfeld(lack, Daten.farbe(l), wahl["lack"] == l, func(): _setze("lack", l))
	# Knoepfe
	var unten := HBoxContainer.new()
	unten.add_theme_constant_override("separation", 10)
	links_rahmen.add_child(unten)  # fest unten, ausserhalb der Rollleiste
	for k in [[T.t("charakter.zurueck.knopf"), func(): get_tree().change_scene_to_file(MENUE)],
			[T.t("charakter.zufall.knopf"), _zufall], [T.t("charakter.los.knopf"), _los]]:
		var b := Button.new()
		b.text = k[0]
		b.custom_minimum_size = Vector2(150, 44)
		b.add_theme_font_size_override("font_size", 17)
		b.pressed.connect(k[1])
		unten.add_child(b)
	meldung = _label("", 14, Color(0.95, 0.40, 0.38))
	links_rahmen.add_child(meldung)
	_vorschau(spalten)


func _feld(eltern: Control, titel: String, wert: String, schluessel: String) -> LineEdit:
	var box := VBoxContainer.new()
	box.add_child(_label(titel.to_upper(), 12, LEISE))
	var f := LineEdit.new()
	f.text = wert
	f.max_length = 30
	f.custom_minimum_size = Vector2(260, 38)
	f.add_theme_font_size_override("font_size", 17)
	f.text_changed.connect(func(t): wahl[schluessel] = t.strip_edges())
	box.add_child(f)
	eltern.add_child(box)
	return f


## Rechts: die Figur neben dem gewaehlten Auto, langsam drehend.
func _vorschau(spalten: HBoxContainer) -> void:
	var rahmen := SubViewportContainer.new()
	rahmen.stretch = true
	rahmen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rahmen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spalten.add_child(rahmen)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	rahmen.add_child(vp)
	var umgebung := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.19, 0.24)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.58, 0.65)
	umgebung.environment = env
	vp.add_child(umgebung)
	var sonne := DirectionalLight3D.new()
	sonne.rotation_degrees = Vector3(-45, 35, 0)
	sonne.shadow_enabled = true
	vp.add_child(sonne)
	var boden := MeshInstance3D.new()
	var platte := PlaneMesh.new()
	platte.size = Vector2(14, 14)
	boden.mesh = platte
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.24, 0.25, 0.27)
	boden.material_override = bm
	vp.add_child(boden)
	var kamera := Camera3D.new()
	kamera.position = Vector3(0, 1.7, 6.2)
	kamera.rotation_degrees = Vector3(-8, 0, 0)
	kamera.fov = 50
	vp.add_child(kamera)
	vorschau_wurzel = Node3D.new()
	vp.add_child(vorschau_wurzel)
	_vorschau_fuellen()


func _vorschau_fuellen() -> void:
	if vorschau_wurzel == null:
		return
	for k in vorschau_wurzel.get_children():
		k.queue_free()
	var figur := Spielfigur.baue(wahl["aussehen"])
	figur.position = Vector3(-1.6, 0, 0.6)
	figur.rotation_degrees.y = 15
	vorschau_wurzel.add_child(figur)
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	if typen.has(wahl["startauto"]):
		var auto := FahrzeugModell.baue(typen[wahl["startauto"]], Daten.farbe(wahl["lack"]), {"lack": 2, "karosserie": 2})
		auto.position = Vector3(1.1, 0, -0.4)
		auto.rotation_degrees.y = 145  # Modellfront -Z: schraeg zur Kamera
		vorschau_wurzel.add_child(auto)


func _process(dt: float) -> void:
	if vorschau_wurzel != null:
		_drehung += dt * 0.25
		vorschau_wurzel.rotation.y = sin(_drehung) * 0.35


func _setze(schluessel: String, wert: Variant) -> void:
	wahl[schluessel] = wert
	_baue()


func _setze_aussehen(teil: String, index: int) -> void:
	wahl["aussehen"][teil] = index
	_baue()


func _zufall() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	wahl["vorname"] = VORNAMEN[rng.randi() % VORNAMEN.size()]
	wahl["anrede"] = KernSpiel.ANREDEN[rng.randi() % KernSpiel.ANREDEN.size()]
	wahl["aussehen"] = {"haut": rng.randi() % Spielfigur.HAUT.size(), "haar": rng.randi() % Spielfigur.HAAR.size(),
		"kleidung": rng.randi() % Spielfigur.KLEIDUNG.size()}
	wahl["herkunft"] = KernSpiel.HERKUENFTE.keys()[rng.randi() % KernSpiel.HERKUENFTE.size()]
	wahl["startauto"] = KernSpiel.STARTAUTOS[rng.randi() % KernSpiel.STARTAUTOS.size()]
	wahl["lack"] = LACKE[rng.randi() % LACKE.size()]
	_baue()


func _los() -> void:
	if str(wahl["vorname"]).strip_edges() == "" or str(wahl["nachname"]).strip_edges() == "":
		meldung.text = T.t("charakter.name_fehlt.meldung")
		return
	Startwahl.setze("neu")
	Startwahl.charakter = wahl.duplicate(true)
	get_tree().change_scene_to_file(Startwahl.ziel_nach_editor())


func _mache_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	for i in 4:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ordner.path_join("charakter-1.png"))
	_setze("herkunft", "kaufmann")
	_setze("startauto", "transporter")
	_setze_aussehen("haar", 4)
	for i in 4:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ordner.path_join("charakter-2.png"))
	print("CHARAKTER-FERTIG")
	get_tree().quit()
