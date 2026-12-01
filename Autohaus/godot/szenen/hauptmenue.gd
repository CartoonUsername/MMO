extends Control
## Hauptmenue (ap_hauptmenue, 03 Abschnitt 5.4): Weiterspielen mit Wiedereinstiegskarte, Neues Spiel (mit
## Rueckfrage, wenn ein Stand existiert), Spielstand laden (die letzten Generationen), Einstellungen, Beenden.
## Ein beschaedigter Stand wird nie still ersetzt: das Menue fragt, ob der vorige geladen werden soll.
## Kommandozeilen-Starts (--seed, --neu, --spiel-bilder, --screenshots) gehen direkt in die Spielszene.

const PLATZ := "platz_1"
const SPIEL := "res://szenen/spiel.tscn"
const EDITOR := "res://szenen/charakter.tscn"

var spalte: VBoxContainer
var einstellungen_fenster: EinstellungenFenster
var meldung: Label


func _ready() -> void:
	Einstellungen.anwenden()
	var args := OS.get_cmdline_user_args()
	for a in ["--seed", "--neu", "--spiel-bilder", "--screenshots"]:
		if args.has(a):
			get_tree().change_scene_to_file.call_deferred(SPIEL)
			return
	_baue()
	var bilder := _argument("--menue-bilder")
	if bilder != "":
		_mache_bilder.call_deferred(bilder)


func _argument(name: String) -> String:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i] == name and i + 1 < a.size():
			return a[i + 1]
	return ""


func _label(text: String, groesse: int, farbe: Color = Color(0.90, 0.93, 0.97)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _knopf(text: String, wenn: Callable, aktiv: bool = true) -> Button:
	var k := Button.new()
	k.text = text
	k.disabled = not aktiv
	k.custom_minimum_size = Vector2(380, 48)
	k.add_theme_font_size_override("font_size", 18)
	k.pressed.connect(wenn)
	spalte.add_child(k)
	return k


func _baue() -> void:
	for k in get_children():
		k.queue_free()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var hg := ColorRect.new()
	hg.color = Color(0.10, 0.12, 0.16)
	hg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(hg)
	var mitte := CenterContainer.new()
	mitte.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mitte)
	spalte = VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 12)
	spalte.custom_minimum_size.x = 420
	mitte.add_child(spalte)
	spalte.add_child(_label(T.t("hauptmenue.titel.zeile"), 40, Color(0.29, 0.64, 1.0)))
	spalte.add_child(_label(T.t("hauptmenue.untertitel.zeile"), 15, Color(0.62, 0.68, 0.75)))
	if Messung.absturz_erkannt():  # ap_telemetrie_absturz: das Spiel wurde letztes Mal nicht normal beendet
		spalte.add_child(_label(T.t("hauptmenue.absturz.hinweis"), 14, Color(0.98, 0.84, 0.48)))
		_knopf(T.t("hauptmenue.protokolle.knopf"), func(): OS.shell_open(Messung.protokollordner()))
		Messung.absturz_gesehen()
	var gen := Spielstand.aktuell(PLATZ)
	if gen != "":
		var e: Dictionary = Spielstand.manifest(PLATZ)["generationen"].get(gen, {})
		spalte.add_child(_label("%s: %s" % [T.t("wiedereinstieg.karte.titel"), T.t("hauptmenue.stand_tag.zeile",
			{"tag": int(e.get("tag", 0))})], 15, Color(0.98, 0.84, 0.48)))
		_knopf(T.t("hauptmenue.fortsetzen.knopf", {"tag": int(e.get("tag", 0))}), _weiter)
	_knopf(T.t("hauptmenue.neues_spiel.knopf"), _neu_fragen)
	_knopf(T.t("hauptmenue.spielstand_laden.knopf"), _laden_liste, gen != "")
	_knopf(T.t("einstellung.uebersicht.titel"), func(): einstellungen_fenster.oeffne())
	_knopf(T.t("hauptmenue.beenden.knopf"), func(): get_tree().quit())
	meldung = _label("", 14, Color(0.95, 0.40, 0.38))
	spalte.add_child(meldung)
	einstellungen_fenster = EinstellungenFenster.new()
	add_child(einstellungen_fenster)
	einstellungen_fenster.geaendert.connect(func(): _baue.call_deferred())


func _starte(art: String, generation: String = "") -> void:
	Startwahl.setze(art, generation)
	get_tree().change_scene_to_file(SPIEL)


func _weiter() -> void:
	var r := Spielstand.laden(PLATZ, Daten.k("preismodell"), Daten.k("kanon"), Daten.k("quests"), Daten.k("verhandlung"))
	if r["ok"]:
		_starte("weiter")
		return
	var ersatz := str(r.get("ersatz", ""))
	if ersatz == "":
		meldung.text = T.t("hauptmenue.kein_stand.meldung")
		return
	var e: Dictionary = Spielstand.manifest(PLATZ)["generationen"].get(ersatz, {})
	_frage(T.t("hauptmenue.beschaedigt.frage", {"tag": int(e.get("tag", 0))}), func(): _starte("generation", ersatz))


func _neu_fragen() -> void:
	# Neues Spiel beginnt im Charakter-Editor (AP20)
	if Spielstand.aktuell(PLATZ) == "":
		get_tree().change_scene_to_file(EDITOR)
	else:
		_frage(T.t("hauptmenue.neu_sicher.frage"), func(): get_tree().change_scene_to_file(EDITOR))


func _frage(text: String, ja: Callable) -> void:
	var d := ConfirmationDialog.new()
	d.dialog_text = text
	add_child(d)
	d.confirmed.connect(ja)
	d.popup_centered()


func _laden_liste() -> void:
	for k in spalte.get_children():
		k.queue_free()
	spalte.add_child(_label(T.t("hauptmenue.spielstand_laden.knopf"), 24, Color(0.29, 0.64, 1.0)))
	var gens: Dictionary = Spielstand.manifest(PLATZ)["generationen"]
	var namen: Array = gens.keys()
	namen.sort()
	namen.reverse()
	for n in namen.slice(0, 8):
		var name := str(n)
		_knopf(T.t("hauptmenue.generation.knopf", {"tag": int(gens[name].get("tag", 0)), "generation": name.trim_suffix(".json.zst")}),
			func(): _starte("generation", name))
	_knopf(T.t("allgemein.schliessen.knopf"), _baue)


func _mache_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ordner.path_join("menue-1.png"))
	einstellungen_fenster.oeffne()
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ordner.path_join("menue-2-einstellungen.png"))
	print("MENUE-FERTIG Spielstand=%s" % (Spielstand.aktuell(PLATZ) != ""))
	get_tree().quit()
