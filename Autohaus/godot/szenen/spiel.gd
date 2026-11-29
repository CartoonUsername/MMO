extends Control
## Spielbarer Kern mit Geschichte (M1/M2-Bruecke): Handel aus KernSpiel, Szenen aus dem Drehbuch.
## Die Geschichte ist mit dem Spiel verbunden:
##   - der Kern meldet faellige Szenen (Ausloeser in quests.json), dieses Fenster zeigt sie;
##   - eine Antwort mit Entscheidung geht als Befehl "entscheiden" in den Kern (Kosten, Folgen);
##   - erst wenn eine Szene zu Ende gelesen ist, gilt sie als gesehen ("szene_gesehen");
##   - Kapitel beginnen und enden im Kern nach den Triggern aus quests.json.
##   - Kunden warten auf ein Verkaufsgespraech (K2), das der Spieler Zug fuer Zug fuehrt;
##   - ab Kapitel 4 oeffnet die Haendlerauktion Lindhafen einmal je Woche (K9).
## Darstellung nur lesend (Kapitel 04, 3.2): alle Aenderungen laufen ueber spiel.befehl().

const HG := Color(0.055, 0.075, 0.105, 0.97)
const HG_HELL := Color(0.10, 0.13, 0.17, 1.0)
const TEXT := Color(0.90, 0.93, 0.97)
const TEXT_LEISE := Color(0.62, 0.68, 0.75)
const AKZENT := Color(0.29, 0.64, 1.0)
const GUT := Color(0.42, 0.82, 0.52)
const SCHLECHT := Color(0.95, 0.40, 0.38)

var spiel: KernSpiel
var quests: Dictionary
var drehbuch: Dictionary
var kanon_roh: Dictionary
var kanon: Dictionary
var fenster: DrehbuchFenster
var gespraech_fenster: GespraechFenster
var auktion_fenster: AuktionFenster
var auktion_knopf: Button

var kopf: Label
var regel: Label
var aufgaben: VBoxContainer
var angebote_box: VBoxContainer
var bestand_box: VBoxContainer
var protokoll_text: RichTextLabel
var meldung: Label
var bestand_titel: Label


func _ready() -> void:
	if OS.get_cmdline_user_args().has("--screenshots"):
		# Der Bildmodus der Graubox (FERTIG-Zeile) lebt im Hof; dorthin weiterreichen.
		get_tree().change_scene_to_file.call_deferred("res://szenen/hof.tscn")
		return
	quests = Daten.k("quests")
	drehbuch = Daten.k("drehbuch")
	kanon_roh = Daten.k("kanon")
	kanon = KernBewertung.kanon_tabellen(kanon_roh)
	var hinweis := _lade_oder_neu()
	_baue_oberflaeche()
	fenster = DrehbuchFenster.new()
	fenster.spielmodus = true
	add_child(fenster)
	fenster.entschieden.connect(_auf_entscheidung)
	fenster.szene_beendet.connect(_auf_szene_beendet)
	fenster.geschlossen.connect(_aktualisiere)
	gespraech_fenster = GespraechFenster.new()
	add_child(gespraech_fenster)
	gespraech_fenster.zug.connect(_auf_gespraechszug)
	gespraech_fenster.geschlossen.connect(_nach_fenster)
	auktion_fenster = AuktionFenster.new()
	add_child(auktion_fenster)
	auktion_fenster.befehl.connect(_auf_gebot)
	auktion_fenster.geschlossen.connect(_nach_fenster)
	_aktualisiere()
	if hinweis != "":
		meldung.text = hinweis
	_zeige_faellige()
	var bilder := _argument("--spiel-bilder")
	if bilder != "":
		_mache_bilder.call_deferred(bilder)


func _argument(name: String) -> String:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i] == name and i + 1 < a.size():
			return a[i + 1]
	return ""


## Spielstand (ap_spielstand): ohne --seed und --neu geht es mit dem letzten Stand in "platz_1" weiter.
## Ist er beschaedigt, wird der vorige geladen und das gesagt - nie still (04 Abschnitt 9.4; die Rueckfrage
## im Hauptmenue folgt mit ap_hauptmenue).
const PLATZ := "platz_1"


func _lade_oder_neu() -> String:
	var args := OS.get_cmdline_user_args()
	if _argument("--seed") == "" and not args.has("--neu") and Spielstand.aktuell(PLATZ) != "":
		var r := Spielstand.laden(PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"))
		if not r["ok"] and r.get("ersatz", "") != "":
			var e := Spielstand.laden(PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"),
				Spielstand.WURZEL, r["ersatz"])
			if e["ok"]:
				spiel = e["spiel"]
				return T.t("wiedereinstieg.stand_beschaedigt.meldung", {"tag": int(e["kopf"]["spieltag"])})
		if r["ok"]:
			spiel = r["spiel"]
			return T.t("wiedereinstieg.weiter_an_tag.meldung", {"tag": spiel.spieltag()})
	_neues_spiel(_seed_aus_argumenten())
	return ""


func _neues_spiel(seed: String) -> void:
	spiel = KernSpiel.new(seed, Daten.k("preismodell"), kanon_roh, KernSpiel.SPIELMODUS, quests, Daten.k("verhandlung"))


func _speichern() -> void:
	if _argument("--spiel-bilder") != "":
		return  # der Bildmodus ueberschreibt keinen echten Spielstand
	var r := Spielstand.speichern(spiel, PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"),
		Spielstand.WURZEL, FileAccess.get_sha256("res://daten/kern/manifest.json"))
	if not r["ok"]:
		meldung.text = T.t("allgemein.speichern_fehler.meldung", {"grund": str(r["grund"]).replace("_", " ")})
		meldung.add_theme_color_override("font_color", SCHLECHT)


func _neu_beginnen() -> void:
	# Der alte Stand bleibt als Generation erhalten; gespeichert wird erst am naechsten Abend.
	_neues_spiel("spiel-%d" % int(Time.get_unix_time_from_system()))
	meldung.text = T.t("hauptmenue.neues_spiel.meldung")
	_aktualisiere()
	_zeige_faellige()


func _seed_aus_argumenten() -> String:
	var s := _argument("--seed")
	return s if s != "" else "spiel-%d" % int(Time.get_unix_time_from_system())


# ---------------------------------------------------------------- Geschichte ----
func _zeige_faellige() -> void:
	if fenster.visible:
		return
	var faellig := spiel.faellige_szenen()
	if faellig.is_empty():
		return
	fenster.oeffne(drehbuch, faellig, fenster.sprache_wunsch, spiel.entscheidungen, _platzhalter())


## Zahlen fuer die Platzhalter im Drehbuch, aus dem Spielstand (nie geschaetzt).
func _platzhalter() -> Dictionary:
	var w := {"kasse": _tausender(KernRechnen.teile_gerundet(spiel.kasse_cent, 100)), "ziel_standtage": 56}
	var rohertrag := 0
	for e in spiel.protokoll.ereignisse:
		if e["id"] == "fahrzeug_verkauft" and int(e["tag"]) > spiel.spieltag() - 7:
			rohertrag += int(e["parameter"]["rohertrag_eur"])
		if e["id"] == "woche_abgeschlossen":
			w["betriebsergebnis_woche"] = _tausender(int(e["parameter"]["ergebnis_eur"])) + " €"
		if e["id"] == "quest_entscheidung_getroffen" and e["parameter"]["entscheidung"] == "teichmann":
			w["datum_anerkennung"] = T.t("quest.datum_tag.zeile", {"tag": int(e["tag"])})
	w["rohertrag_woche"] = _tausender(rohertrag) + " €"
	var verk: Array = spiel.verkauft
	w["verkaeufe"] = verk.size()
	w["offengelegt"] = maxi(0, verk.size() - spiel.taeuschungen)
	var summe := 0
	for v in verk:
		summe += int(v["markttage"])
	w["mittlere_standtage"] = summe / verk.size() if verk.size() > 0 else 0
	var lang := 0
	for p in spiel.bestand:
		if spiel.markttag - int(p["eingang_markttag"]) > 56:
			lang += 1
	w["fahrzeuge_ueber_56"] = lang
	return w


func _auf_entscheidung(auftrag: String, entscheidung: String, wahl: String) -> void:
	var r := spiel.befehl({"art": "entscheiden", "auftrag": auftrag, "entscheidung": entscheidung, "wahl": wahl})
	_melde(r, T.t("quest.entschieden.meldung", {"wahl": wahl.replace("_", " ")}))


func _auf_szene_beendet(szene_id: String) -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	var s := leser.finde(szene_id)
	var person := ""
	for e in s.get("eintraege", []):
		if e["art"] == "rede":
			person = e.get("figur", "")
			break
	spiel.befehl({"art": "szene_gesehen", "szene": szene_id, "person": person})
	_aktualisiere()


# ---------------------------------------------------------------- Befehle ----
func _tu(b: Dictionary, gut_text: String) -> void:
	var r := spiel.befehl(b)
	_melde(r, gut_text)
	if r.get("grund", "") == "schon_verkauft":
		meldung.text = T.t("boerse.schon_weg.meldung")
		meldung.add_theme_color_override("font_color", SCHLECHT)
	_aktualisiere()
	_zeige_faellige()


func _nach_fenster() -> void:
	_aktualisiere()
	_zeige_faellige()


func _gespraech_oeffnen(gid: String) -> void:
	var g: Variant = spiel.gespraech(gid)
	if g == null:
		return
	gespraech_fenster.kanon = kanon
	gespraech_fenster.oeffne(spiel, gid, _name_von(g["fahrzeug"]))


func _auf_gespraechszug(b: Dictionary) -> void:
	var r := spiel.befehl(b)
	var schluessel := "verhandlung.zug_%s.meldung" % b["zug"]  # alle Zuege: test_texte.gd
	_melde(r, T.t(schluessel))
	gespraech_fenster.zeichne()
	_aktualisiere()


func _auktion_oeffnen() -> void:
	if int(spiel.auktion["woche"]) != (spiel.spieltag() - 1) / 7:
		_melde(spiel.befehl({"art": "auktion_betreten"}), T.t("auktion.betreten.meldung"))
	auktion_fenster.oeffne(spiel, kanon)


func _auf_gebot(b: Dictionary) -> void:
	var r := spiel.befehl(b)
	_melde(r, T.t("auktion.gewonnen.meldung"))
	if r.get("ok", false) and not r.get("gewonnen", false):
		meldung.text = T.t("auktion.ueberboten.meldung")
		meldung.add_theme_color_override("font_color", SCHLECHT)
	auktion_fenster.zeichne()
	_aktualisiere()


func _offene_gespraeche() -> Array:
	return spiel.gespraeche.filter(func(g): return g["status"] == "offen")


func _tag_beenden() -> void:
	if gespraech_fenster.visible or auktion_fenster.visible:
		return
	var ziel := (spiel.markttag / spiel.faktor + 1) * spiel.faktor
	while spiel.markttag < ziel:
		spiel.schritt()
	_speichern()
	meldung.text = T.t("abschluss.neuer_tag.meldung")
	meldung.add_theme_color_override("font_color", GUT)
	_aktualisiere()
	_zeige_faellige()


func _melde(r: Dictionary, gut_text: String) -> void:
	if r.get("ok", false):
		meldung.text = gut_text
		meldung.add_theme_color_override("font_color", GUT)
	else:
		meldung.text = T.t("allgemein.geht_nicht.meldung", {"grund": str(r.get("grund", "?")).replace("_", " ")})
		meldung.add_theme_color_override("font_color", SCHLECHT)


# ---------------------------------------------------------------- Aufbau ----
func _stil(farbe: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = farbe
	s.set_corner_radius_all(10)
	s.set_content_margin_all(12)
	return s


func _label(text: String, groesse: int = 14, farbe: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _rahmen(titel: String, eltern: Control, anteil: float) -> VBoxContainer:
	var r := PanelContainer.new()
	r.add_theme_stylebox_override("panel", _stil(HG))
	r.custom_minimum_size.x = 160
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.size_flags_stretch_ratio = anteil
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	eltern.add_child(r)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	scroll.add_child(v)
	v.add_child(_label(titel, 13, AKZENT))
	var inhalt := VBoxContainer.new()
	inhalt.add_theme_constant_override("separation", 6)
	v.add_child(inhalt)
	return inhalt


func _baue_oberflaeche() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var hg := ColorRect.new()
	hg.color = Color(0.13, 0.16, 0.20)
	hg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(hg)
	var spalte := VBoxContainer.new()
	spalte.set_anchors_preset(Control.PRESET_FULL_RECT)
	spalte.offset_left = 12
	spalte.offset_top = 10
	spalte.offset_right = -12
	spalte.offset_bottom = -10
	spalte.add_theme_constant_override("separation", 8)
	add_child(spalte)
	var kopf_rahmen := PanelContainer.new()
	kopf_rahmen.add_theme_stylebox_override("panel", _stil(HG))
	spalte.add_child(kopf_rahmen)
	var kv := VBoxContainer.new()
	kopf_rahmen.add_child(kv)
	kopf = _label("", 20)
	kv.add_child(kopf)
	regel = _label("", 13, TEXT_LEISE)
	kv.add_child(regel)
	var reihe := HBoxContainer.new()
	reihe.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reihe.add_theme_constant_override("separation", 8)
	spalte.add_child(reihe)
	aufgaben = _rahmen(T.t("quest.aufgaben.titel").to_upper(), reihe, 2.0)
	angebote_box = _rahmen(T.t("boerse.angebote_heute.titel").to_upper(), reihe, 2.6)
	bestand_box = _rahmen(T.t("hof.bestand.titel").to_upper(), reihe, 3.8)
	bestand_titel = bestand_box.get_parent().get_child(0)
	var log_inhalt := _rahmen(T.t("tagebuch.protokoll.titel").to_upper(), reihe, 2.2)
	protokoll_text = RichTextLabel.new()
	protokoll_text.bbcode_enabled = true
	protokoll_text.fit_content = true
	protokoll_text.custom_minimum_size = Vector2(150, 400)
	protokoll_text.add_theme_font_size_override("normal_font_size", 13)
	protokoll_text.add_theme_color_override("default_color", TEXT)
	log_inhalt.add_child(protokoll_text)
	var fuss := HBoxContainer.new()
	fuss.add_theme_constant_override("separation", 10)
	spalte.add_child(fuss)
	var tag := Button.new()
	tag.text = _knopftext("zeit.tag_beenden.knopf")
	tag.pressed.connect(_tag_beenden)
	fuss.add_child(tag)
	var lesen := Button.new()
	lesen.text = _knopftext("quest.nachlesen.knopf") + "(G)  "
	lesen.pressed.connect(_nachlesen)
	fuss.add_child(lesen)
	auktion_knopf = Button.new()
	auktion_knopf.text = _knopftext("auktion.lindhafen.knopf")
	auktion_knopf.pressed.connect(_auktion_oeffnen)
	fuss.add_child(auktion_knopf)
	var neu := Button.new()
	neu.text = _knopftext("hauptmenue.neues_spiel.knopf")
	neu.pressed.connect(_neu_beginnen)
	fuss.add_child(neu)
	var hof := Button.new()
	hof.text = _knopftext("hof.graubox.knopf")
	hof.pressed.connect(func(): get_tree().change_scene_to_file("res://szenen/hof.tscn"))
	fuss.add_child(hof)
	meldung = _label("", 14, GUT)
	meldung.autowrap_mode = TextServer.AUTOWRAP_OFF
	meldung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meldung.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fuss.add_child(meldung)


func _nachlesen() -> void:
	var leser := DrehbuchLeser.new(drehbuch)
	var gesehen: Array = spiel.gesehen.duplicate()
	if gesehen.is_empty():
		gesehen = leser.szenen("hauptgeschichte", "prolog")
	fenster.spielmodus = false
	fenster.oeffne(drehbuch, gesehen, fenster.sprache_wunsch, spiel.entscheidungen, _platzhalter())
	fenster.geschlossen.connect(func(): fenster.spielmodus = true, CONNECT_ONE_SHOT)


func _unhandled_input(ereignis: InputEvent) -> void:
	if ereignis is InputEventKey and ereignis.pressed and not ereignis.echo and not fenster.visible \
			and not gespraech_fenster.visible and not auktion_fenster.visible:
		if ereignis.keycode == KEY_G:
			_nachlesen()
		elif ereignis.keycode == KEY_ENTER:
			_tag_beenden()


# ---------------------------------------------------------------- Anzeige ----
func _aktualisiere() -> void:
	if spiel == null:
		return
	var d := KernKalender.datum(spiel.spieltag(), kanon_roh)
	var nr := _laufendes_kapitel()
	var akt: Dictionary = quests["hauptquest"]["akte"][nr - 1] if nr > 0 else {}
	var wtag := "zeit.wochentag_%s.beschriftung" % d["wochentag"]  # alle Tage und Monate: test_texte.gd
	var mon := "zeit.monat_%s.beschriftung" % d["monatsname"]
	var datum := T.t("zeit.datum.zeile", {"wochentag": T.t(wtag), "tag": int(d["tag_im_monat"]), "monat": T.t(mon),
		"jahr": int(d["jahr"])})
	kopf.text = T.t("kopf.spielkopf.zeile", {"datum": datum, "kasse": _eur(spiel.kasse_cent), "kapitel": nr,
		"titel": akt.get("titel_" + T.sprache, akt.get("titel_de", ""))})
	regel.text = T.t("quest.neue_regel.zeile", {"regel": str(akt.get("neue_regel_" + T.sprache, akt.get("neue_regel_de", "")))}) if not akt.is_empty() else ""
	auktion_knopf.visible = nr >= 4
	_zeige_aufgaben(akt, nr)
	_zeige_angebote()
	_zeige_bestand()
	_zeige_protokoll()


func _laufendes_kapitel() -> int:
	var nr := 0
	for k in spiel.kapitel:
		nr = maxi(nr, int(k))
	return nr


func _leeren(box: Control) -> void:
	for k in box.get_children():
		k.queue_free()


func _zeige_aufgaben(akt: Dictionary, nr: int) -> void:
	_leeren(aufgaben)
	if akt.is_empty():
		return
	for a in akt.get("aufgaben", []):
		var fertig := KernTrigger.erfuellt(KernRechnen.ganzzahlig(a["trigger"]), spiel.protokoll.ereignisse,
			spiel.statistiken, spiel.spieltag())
		aufgaben.add_child(_label(("✓  " if fertig else "·  ") + str(a["text_de"]), 14, GUT if fertig else TEXT))
	if spiel.kapitel.has(5) and not "geprueftes_haus" in spiel.zertifikate \
			and spiel.entscheidungen.get("akt_5.wegwahl", "") != "franchise":
		_zeige_zertifizierung()
	for g in _offene_gespraeche():
		var tage := maxi(0, (int(g["ablauf_markttag"]) - spiel.markttag) / spiel.faktor)
		aufgaben.add_child(_label(T.t("verhandlung.kunde_wartet.zeile", {"fahrzeug": _name_von(g["fahrzeug"]), "tage": tage}), 14, AKZENT))
		var k := Button.new()
		k.text = T.t("verhandlung.gespraech_fuehren.knopf")
		k.pressed.connect(_gespraech_oeffnen.bind(g["id"]))
		aufgaben.add_child(k)
	var offen := spiel.faellige_szenen()
	if not offen.is_empty():
		var b := Button.new()
		b.text = T.t("quest.szene_wartet.knopf")
		b.pressed.connect(_zeige_faellige)
		aufgaben.add_child(b)
	for r in spiel.reklamationen:
		if r["status"] == "offen":
			aufgaben.add_child(_label(T.t("werkstatt.reklamation.zeile", {"fahrzeug": _name_von(r["fahrzeug"]), "betrag": _eur(int(r["forderung_cent"]))}), 14, SCHLECHT))
			var zeile := HBoxContainer.new()
			aufgaben.add_child(zeile)
			_knopf(zeile, T.t("werkstatt.nachbessern.knopf"), {"art": "reklamation_bearbeiten", "reklamation": r["id"], "loesung": "nacherfuellung"}, T.t("werkstatt.nachgebessert.meldung"))
			_knopf(zeile, T.t("werkstatt.ablehnen.knopf"), {"art": "reklamation_bearbeiten", "reklamation": r["id"], "loesung": "ablehnen"}, T.t("werkstatt.abgelehnt.meldung"))


const MAENGEL_TEXT := {"taeuschung_im_verkauf": "quest.mangel_taeuschung.zeile",
	"reklamation_offen": "quest.mangel_reklamation.zeile", "papiere_ungeprueft": "quest.mangel_papiere.zeile",
	"keine_verkaeufe": "quest.mangel_verkaeufe.zeile", "standzeit_zu_lang": "quest.mangel_standzeit.zeile"}


func _zeige_zertifizierung() -> void:
	aufgaben.add_child(_label(T.t("quest.innung.titel"), 13, AKZENT))
	if spiel.pruefung != null:
		aufgaben.add_child(_label(T.t("quest.pruefer_im_haus.zeile", {"tage": ceili(float(spiel.pruefung["rest"]) / spiel.faktor)}), 13, TEXT_LEISE))
		return
	var maengel := spiel.pruefungsmaengel()
	var texte: Array = maengel.map(func(m): return T.t(MAENGEL_TEXT.get(m, m), {"tage": int(spiel.konfig["zertifizierung_max_standtage"])}))
	aufgaben.add_child(_label(T.t("quest.bemaengelt.zeile", {"liste": ", ".join(texte) if not texte.is_empty() else T.t("quest.nichts.zeile")}), 13,
		TEXT_LEISE if texte.is_empty() else SCHLECHT))
	var zeile := HBoxContainer.new()
	aufgaben.add_child(zeile)
	_knopf(zeile, T.t("quest.pruefung_beantragen.knopf", {"betrag": _eur(int(spiel.konfig["zertifizierung_kosten_cent"]))}),
		{"art": "zertifizierung", "zertifikat": "geprueftes_haus"}, T.t("quest.antrag_gestellt.meldung"))


func _knopf(eltern: Control, text: String, b: Dictionary, gut_text: String) -> void:
	var k := Button.new()
	k.text = text
	k.pressed.connect(_tu.bind(b, gut_text))
	eltern.add_child(k)


func _fahrzeug_text(f: Dictionary) -> String:
	var marke: String = kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
	var segment: String = kanon["segmente"].get(f["segment"], {}).get("name_de", f["segment"])
	return T.t("fahrzeug.kurzzeile.zeile", {"marke": marke, "segment": segment, "alter": int(f["alter_jahre"]), "km": T.km(int(f["km"]))})


func _name_von(fid: String) -> String:
	for p in spiel.bestand:
		if p["id"] == fid:
			return _anzeigename(p)
	return fid


func _anzeigename(p: Dictionary) -> String:
	if p.has("geerbt"):
		for g in quests["geerbte_fahrzeuge"]:
			if g["id"] == p["geerbt"]:
				return "%s (geerbt)" % g["name_de"]
	return p["id"]


func _zeige_angebote() -> void:
	_leeren(angebote_box)
	for a in spiel.angebote:
		var f: Dictionary = a["fahrzeug"]
		angebote_box.add_child(_label(_fahrzeug_text(f), 14))
		var info := T.t("boerse.forderung.zeile", {"betrag": _eur(int(a["forderung_cent"]))})
		if a["geprueft"]:
			info += "  ·  " + T.t("fahrzeug.befunde.zeile", {"liste": _befunde(f)})
		angebote_box.add_child(_label(info, 12, TEXT_LEISE))
		var zeile := HBoxContainer.new()
		angebote_box.add_child(zeile)
		if not a["geprueft"]:
			_knopf(zeile, T.t("besichtigung.sichtpruefung.knopf"), {"art": "pruefen", "angebot": a["id"]}, T.t("besichtigung.geprueft.meldung"))
		_knopf(zeile, T.t("boerse.kaufen.knopf"), {"art": "kaufen", "angebot": a["id"], "preis_cent": int(a["forderung_cent"])}, T.t("boerse.gekauft.meldung"))


func _befunde(f: Dictionary) -> String:
	var b: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if int(f["zustand"].get(bt, 2)) >= 3:
			b.append(bt)
	return "keine" if b.is_empty() else ", ".join(b)


func _zeige_bestand() -> void:
	_leeren(bestand_box)
	var plaetze: Variant = spiel.konfig["stellplaetze"]
	bestand_titel.text = T.t("hof.bestand_kopf.titel", {"anzahl": spiel.bestand.size(),
		"plaetze": str(int(plaetze)) if plaetze != null else "–", "betrag": _eur(spiel.fixkosten_je_markttag_cent() * spiel.faktor)}).to_upper()
	var in_werkstatt := {}
	for w in spiel.werkstatt:
		in_werkstatt[w["fahrzeug"]] = true
	var gutachten_laeuft := {}
	for g in spiel.gutachten:
		gutachten_laeuft[g["fahrzeug"]] = true
	for p in spiel.bestand:
		var f: Dictionary = p["fahrzeug"]
		bestand_box.add_child(_label("%s  ·  %s" % [_anzeigename(p), _fahrzeug_text(f)], 14))
		var status: Array = []
		status.append(T.t("fahrzeug.befunde.zeile", {"liste": _befunde(f)}) if p.get("geprueft", false) else T.t("fahrzeug.ungeprueft.zeile"))
		if p.get("papiere_geprueft", false):
			status.append(T.t("fahrzeug.papiere_luecke.zeile" if int(f.get("historienluecken", 0)) > 0 else "fahrzeug.papiere_ok.zeile"))
		if p.get("gutachten", false):
			status.append(T.t("fahrzeug.gutachten_unfall.zeile" if f.get("unfall", "keine") != "keine" else "fahrzeug.gutachten_vorhanden.zeile"))
		if gutachten_laeuft.has(p["id"]):
			status.append(T.t("fahrzeug.gutachten_laeuft.zeile"))
		if in_werkstatt.has(p["id"]):
			status.append(T.t("fahrzeug.in_werkstatt.zeile"))
		if p.has("gespraech"):
			status.append(T.t("fahrzeug.kunde_wartet.zeile"))
		if p["inserat_cent"] != null:
			status.append(T.t("fahrzeug.inseriert.zeile", {"betrag": _eur(int(p["inserat_cent"]))}))
		bestand_box.add_child(_label("  ·  ".join(status), 12, TEXT_LEISE))
		var zeile := HBoxContainer.new()
		bestand_box.add_child(zeile)
		if not p.get("geprueft", false):
			_knopf(zeile, T.t("besichtigung.sichtpruefung.knopf"), {"art": "pruefen", "fahrzeug": p["id"]}, T.t("besichtigung.geprueft.meldung"))
		if not p.get("papiere_geprueft", false):
			_knopf(zeile, T.t("fahrzeug.papiere.knopf"), {"art": "papiere_pruefen", "fahrzeug": p["id"]}, T.t("fahrzeug.papiere_gelesen.meldung"))
		if not p.get("gutachten", false) and not gutachten_laeuft.has(p["id"]):
			_knopf(zeile, T.t("fahrzeug.gutachten.knopf"), {"art": "gutachten", "fahrzeug": p["id"]}, T.t("fahrzeug.gutachten_beauftragt.meldung"))
		if not in_werkstatt.has(p["id"]):
			for bt in Daten.k("preismodell")["zustand"]["technikbauteile"]:
				if int(f["zustand"].get(bt, 2)) >= 3:
					_knopf(zeile, T.t("werkstatt.reparieren.knopf", {"bauteil": str(bt)}), {"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt}, T.t("werkstatt.auftrag_erstellt.meldung"))
					break
			if p["inserat_cent"] == null:
				var niveau: float = KernBewertung.marktwert(f, KernBewertung.tag_aus_markttag(spiel.markttag, spiel.modell),
					spiel.markt, spiel.modell, kanon)["inseratsniveau_eur"]
				var preis := KernKalkulation.cent(niveau)
				_knopf(zeile, T.t("fahrzeug.inserieren.knopf", {"betrag": _eur(preis)}), {"art": "inserieren", "fahrzeug": p["id"], "preis_cent": preis}, T.t("fahrzeug.inseriert.meldung"))


const EREIGNIS_TEXT := {
	"hof_uebernommen": "tagebuch.hof_uebernommen.zeile",
	"kapitel_begonnen": "tagebuch.kapitel_beginnt.zeile",
	"kapitel_abgeschlossen": "tagebuch.kapitel_fertig.zeile",
	"fahrzeug_gekauft": "tagebuch.gekauft.zeile",
	"fahrzeug_verkauft": "tagebuch.verkauft.zeile",
	"sichtpruefung_durchgefuehrt": "tagebuch.sichtpruefung.zeile",
	"papiere_geprueft": "tagebuch.papiere.zeile",
	"historienluecke_gefunden": "tagebuch.historienluecke.zeile",
	"gutachten_beauftragt": "tagebuch.gutachten_beauftragt.zeile",
	"gutachten_erhalten": "tagebuch.gutachten_erhalten.zeile",
	"altlast_entdeckt": "tagebuch.altlast.zeile",
	"altlast_bereinigt": "tagebuch.altlast_bereinigt.zeile",
	"quest_entscheidung_getroffen": "tagebuch.entscheidung.zeile",
	"woche_abgeschlossen": "tagebuch.woche.zeile",
	"werkstattauftrag_abgeschlossen": "tagebuch.werkstatt_fertig.zeile",
	"fahrzeug_inseriert": "tagebuch.inseriert.zeile",
	"reklamation_eingegangen": "tagebuch.reklamation.zeile",
	"reklamation_bearbeitet": "tagebuch.reklamation_erledigt.zeile",
	"rivale_aufgetreten": "tagebuch.rivale.zeile",
	"kunde_erschienen": "tagebuch.kunde.zeile",
	"verhandlung_geschlossen": "tagebuch.handschlag.zeile",
	"kunde_abgesprungen": "tagebuch.kunde_weg.zeile",
	"kunde_gehen_gelassen": "tagebuch.kunde_verabschiedet.zeile",
	"auktion_gewonnen": "tagebuch.auktion_gewonnen.zeile",
	"auktion_verloren": "tagebuch.auktion_verloren.zeile",
	"kauf_abgelehnt": "tagebuch.schon_verkauft.zeile",
	"zertifikat_erworben": "tagebuch.zertifikat.zeile",
	"zertifizierung_geprueft": "tagebuch.innung.zeile",
	"liquiditaetswarnung": "tagebuch.liquiditaet.zeile",
	"fahrzeug_an_grosshandel_abgegeben": "tagebuch.grosshandel.zeile",
	"tag_abgeschlossen": "tagebuch.tag_vorbei.zeile",
	"inzahlungnahme_abgeschlossen": "tagebuch.inzahlung.zeile",
	"zahlungsunfaehigkeit_eingetreten": "tagebuch.pleite.zeile",
}


func _zeige_protokoll() -> void:
	var zeilen: Array = []
	var ereignisse: Array = spiel.protokoll.ereignisse
	for i in range(ereignisse.size() - 1, -1, -1):
		var e: Dictionary = ereignisse[i]
		if not EREIGNIS_TEXT.has(e["id"]):
			continue
		var p: Dictionary = e["parameter"]
		var wert: String = str(p.get("kapitel", p.get("wahl", p.get("tag", ""))))
		if e["id"] == "kunde_erschienen":
			wert = _name_von(str(p["interesse_fahrzeug"]))
		if p.has("fahrzeug") and not p.has("wahl"):
			wert = _name_von(str(p["fahrzeug"]))
		zeilen.append("[color=#%s]%s[/color]  %s" % [TEXT_LEISE.to_html(false), T.t("tagebuch.tag.beschriftung", {"tag": int(e["tag"])}),
			T.t(EREIGNIS_TEXT[e["id"]], {"wert": wert})])
		if zeilen.size() >= 16:
			break
	protokoll_text.text = "\n".join(zeilen)


static func _eur(cent: int) -> String:
	return T.eur(cent)


static func _knopftext(schluessel: String) -> String:
	return "  " + T.t(schluessel) + "  "


static func _tausender(zahl: int) -> String:
	return SpielAnzeige.tausender(zahl)


# ---------------------------------------------------------------- Bildmodus ----
## Spielt die ersten Schritte selbst und speichert Bilder: --spiel-bilder <ordner> (zur Pruefung).
func _mache_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	await _bild(ordner, "spiel-1-prolog")
	_lies_alles()
	await _bild(ordner, "spiel-2-hof")
	for p in spiel.bestand.duplicate():
		if p.has("geerbt"):
			spiel.befehl({"art": "pruefen", "fahrzeug": p["id"]})
	_aktualisiere()
	_zeige_faellige()
	for i in 3:
		fenster.weiter()
	await _bild(ordner, "spiel-3-mappen")
	_lies_alles()
	for t in 8:
		_tag_beenden()
		_lies_alles()
	_aktualisiere()
	await _bild(ordner, "spiel-4-woche")
	for t in 30:
		if not _offene_gespraeche().is_empty():
			break
		_inseriere_alles()
		_tag_beenden()
		_lies_alles()
	var offen := _offene_gespraeche()
	if not offen.is_empty():
		var gid: String = offen[0]["id"]
		_gespraech_oeffnen(gid)
		_auf_gespraechszug({"art": "gespraech", "verhandlung": gid, "zug": "bedarf"})
		_auf_gespraechszug({"art": "gespraech", "verhandlung": gid, "zug": "praesentation"})
		if offen[0]["lage"]["kunde"]["hat_altfahrzeug"]:
			_auf_gespraechszug({"art": "gespraech", "verhandlung": gid, "zug": "inzahlung_bewerten"})
		await _bild(ordner, "spiel-5-gespraech")
		gespraech_fenster.schliesse()
	_lies_alles()
	auktion_knopf.visible = true
	_auktion_oeffnen()
	if not spiel.auktion["lose"].is_empty():
		var los: Dictionary = spiel.auktion["lose"][0]
		_auf_gebot({"art": "auktion_bieten", "los": los["id"], "limit_cent": auktion_fenster.vorschlag_cent(los)})
	await _bild(ordner, "spiel-6-auktion")
	auktion_fenster.schliesse()
	print("SPIEL-FERTIG Tag=%d Kasse=%d Kapitel=%d Gesehen=%d Ereignisse=%d" % [spiel.spieltag(), spiel.kasse_cent,
		_laufendes_kapitel(), spiel.gesehen.size(), spiel.protokoll.ereignisse.size()])
	get_tree().quit()


func _inseriere_alles() -> void:
	for p in spiel.bestand:
		if p["inserat_cent"] == null:
			var niveau: float = KernBewertung.marktwert(p["fahrzeug"], KernBewertung.tag_aus_markttag(spiel.markttag,
				spiel.modell), spiel.markt, spiel.modell, kanon)["inseratsniveau_eur"]
			spiel.befehl({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": KernKalkulation.cent(niveau)})


func _lies_alles() -> void:
	for i in 400:
		if not fenster.visible:
			_zeige_faellige()
			if not fenster.visible:
				return
		if fenster.wahl_offen:
			fenster.waehle(0)
		else:
			fenster.weiter()


func _bild(ordner: String, name: String) -> void:
	for f in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ordner.path_join(name + ".png"))
	print("Bild: " + name)
