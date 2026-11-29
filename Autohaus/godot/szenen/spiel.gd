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
				return "Der letzte Stand war beschädigt – Stand von Tag %d geladen." % int(e["kopf"]["spieltag"])
		if r["ok"]:
			spiel = r["spiel"]
			return "Weiter an Tag %d." % spiel.spieltag()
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
		meldung.text = "Speichern fehlgeschlagen: " + str(r["grund"]).replace("_", " ")
		meldung.add_theme_color_override("font_color", SCHLECHT)


func _neu_beginnen() -> void:
	# Der alte Stand bleibt als Generation erhalten; gespeichert wird erst am naechsten Abend.
	_neues_spiel("spiel-%d" % int(Time.get_unix_time_from_system()))
	meldung.text = "Neues Spiel."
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
			w["datum_anerkennung"] = "Tag %d" % int(e["tag"])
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
	_melde(r, "Entschieden: " + wahl.replace("_", " "))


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
		meldung.text = "Schon weg – ein anderer Händler war schneller."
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
	var texte := {"bedarf": "Bedarf erfragt.", "praesentation": "Fahrzeug gezeigt.", "antwort": "Geantwortet.",
		"uebergehen": "Weiter im Gespräch.", "zugabe": "Zugabe angeboten.", "forderung": "Der Kunde nennt seinen Preis.",
		"annehmen": "Angebot angenommen.", "halten": "Preis gehalten.", "abschliessen": "Handschlag!",
		"aufgeben": "Kunde verabschiedet.", "inzahlung_bewerten": "Altwagen bewertet.",
		"inzahlung_anbieten": "Angebot für den Altwagen gemacht."}
	_melde(r, texte.get(b["zug"], "OK"))
	gespraech_fenster.zeichne()
	_aktualisiere()


func _auktion_oeffnen() -> void:
	if int(spiel.auktion["woche"]) != (spiel.spieltag() - 1) / 7:
		_melde(spiel.befehl({"art": "auktion_betreten"}), "In der Auktionshalle.")
	auktion_fenster.oeffne(spiel, kanon)


func _auf_gebot(b: Dictionary) -> void:
	var r := spiel.befehl(b)
	_melde(r, "Zuschlag!")
	if r.get("ok", false) and not r.get("gewonnen", false):
		meldung.text = "Überboten."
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
	meldung.text = "Neuer Tag. Gespeichert."
	meldung.add_theme_color_override("font_color", GUT)
	_aktualisiere()
	_zeige_faellige()


func _melde(r: Dictionary, gut_text: String) -> void:
	if r.get("ok", false):
		meldung.text = gut_text
		meldung.add_theme_color_override("font_color", GUT)
	else:
		meldung.text = "Geht nicht: " + str(r.get("grund", "?")).replace("_", " ")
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
	aufgaben = _rahmen("KAPITEL – AUFGABEN", reihe, 2.0)
	angebote_box = _rahmen("ANGEBOTE HEUTE", reihe, 2.6)
	bestand_box = _rahmen("BESTAND", reihe, 3.8)
	bestand_titel = bestand_box.get_parent().get_child(0)
	var log_inhalt := _rahmen("WAS PASSIERT IST", reihe, 2.2)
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
	tag.text = "  Tag beenden  "
	tag.pressed.connect(_tag_beenden)
	fuss.add_child(tag)
	var lesen := Button.new()
	lesen.text = "  Geschichte nachlesen (G)  "
	lesen.pressed.connect(_nachlesen)
	fuss.add_child(lesen)
	auktion_knopf = Button.new()
	auktion_knopf.text = "  Auktion Lindhafen  "
	auktion_knopf.pressed.connect(_auktion_oeffnen)
	fuss.add_child(auktion_knopf)
	var neu := Button.new()
	neu.text = "  Neues Spiel  "
	neu.pressed.connect(_neu_beginnen)
	fuss.add_child(neu)
	var hof := Button.new()
	hof.text = "  Hof in 3D (Graubox)  "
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
	kopf.text = "%s, %d. %s, Jahr %d   ·   Kasse %s   ·   Kapitel %d: %s" % [
		str(d["wochentag"]).capitalize(), int(d["tag_im_monat"]), str(d["monatsname"]).capitalize(), int(d["jahr"]),
		_eur(spiel.kasse_cent), nr, akt.get("titel_de", "")]
	regel.text = "Neue Regel: " + str(akt.get("neue_regel_de", "")) if not akt.is_empty() else ""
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
		aufgaben.add_child(_label("Kunde wartet bei %s (noch %d Tage)" % [_name_von(g["fahrzeug"]), tage], 14, AKZENT))
		var k := Button.new()
		k.text = "Gespräch führen"
		k.pressed.connect(_gespraech_oeffnen.bind(g["id"]))
		aufgaben.add_child(k)
	var offen := spiel.faellige_szenen()
	if not offen.is_empty():
		var b := Button.new()
		b.text = "Szene wartet – lesen"
		b.pressed.connect(_zeige_faellige)
		aufgaben.add_child(b)
	for r in spiel.reklamationen:
		if r["status"] == "offen":
			aufgaben.add_child(_label("Reklamation zu %s: Forderung %s" % [_name_von(r["fahrzeug"]), _eur(int(r["forderung_cent"]))], 14, SCHLECHT))
			var zeile := HBoxContainer.new()
			aufgaben.add_child(zeile)
			_knopf(zeile, "Nachbessern", {"art": "reklamation_bearbeiten", "reklamation": r["id"], "loesung": "nacherfuellung"}, "Nachgebessert.")
			_knopf(zeile, "Ablehnen", {"art": "reklamation_bearbeiten", "reklamation": r["id"], "loesung": "ablehnen"}, "Abgelehnt.")


const MAENGEL_TEXT := {"taeuschung_im_verkauf": "im Verkauf wurde getäuscht",
	"reklamation_offen": "eine Reklamation ist offen", "papiere_ungeprueft": "nicht alle Papiere geprüft",
	"keine_verkaeufe": "noch kein Verkauf", "standzeit_zu_lang": "Standzeit im Schnitt über 84 Markttage"}


func _zeige_zertifizierung() -> void:
	aufgaben.add_child(_label("Innung: Prüfung „Geprüftes Haus“", 13, AKZENT))
	if spiel.pruefung != null:
		aufgaben.add_child(_label("Die Prüfer sind im Haus (noch %d Tage)." % ceili(float(spiel.pruefung["rest"]) / spiel.faktor), 13, TEXT_LEISE))
		return
	var maengel := spiel.pruefungsmaengel()
	var texte: Array = maengel.map(func(m): return MAENGEL_TEXT.get(m, m))
	aufgaben.add_child(_label("Heute würde bemängelt: " + (", ".join(texte) if not texte.is_empty() else "nichts"), 13,
		TEXT_LEISE if texte.is_empty() else SCHLECHT))
	var zeile := HBoxContainer.new()
	aufgaben.add_child(zeile)
	_knopf(zeile, "Prüfung beantragen (%s)" % _eur(int(spiel.konfig["zertifizierung_kosten_cent"])),
		{"art": "zertifizierung", "zertifikat": "geprueftes_haus"}, "Antrag gestellt, die Prüfer kommen.")


func _knopf(eltern: Control, text: String, b: Dictionary, gut_text: String) -> void:
	var k := Button.new()
	k.text = text
	k.pressed.connect(_tu.bind(b, gut_text))
	eltern.add_child(k)


func _fahrzeug_text(f: Dictionary) -> String:
	var marke: String = kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
	var segment: String = kanon["segmente"].get(f["segment"], {}).get("name_de", f["segment"])
	return "%s %s · %d J · %s km" % [marke, segment, int(f["alter_jahre"]), _tausender(int(f["km"]))]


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
		var info := "Forderung %s" % _eur(int(a["forderung_cent"]))
		if a["geprueft"]:
			info += "  ·  Befunde: " + _befunde(f)
		angebote_box.add_child(_label(info, 12, TEXT_LEISE))
		var zeile := HBoxContainer.new()
		angebote_box.add_child(zeile)
		if not a["geprueft"]:
			_knopf(zeile, "Sichtprüfung", {"art": "pruefen", "angebot": a["id"]}, "Geprüft.")
		_knopf(zeile, "Kaufen", {"art": "kaufen", "angebot": a["id"], "preis_cent": int(a["forderung_cent"])}, "Gekauft.")


func _befunde(f: Dictionary) -> String:
	var b: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if int(f["zustand"].get(bt, 2)) >= 3:
			b.append(bt)
	return "keine" if b.is_empty() else ", ".join(b)


func _zeige_bestand() -> void:
	_leeren(bestand_box)
	var plaetze: Variant = spiel.konfig["stellplaetze"]
	bestand_titel.text = "BESTAND  ·  %d von %s Stellplätzen  ·  Betrieb %s je Tag" % [spiel.bestand.size(),
		str(int(plaetze)) if plaetze != null else "–", _eur(spiel.fixkosten_je_markttag_cent() * spiel.faktor)]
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
		status.append("Befunde: " + _befunde(f) if p.get("geprueft", false) else "noch nicht geprüft")
		if p.get("papiere_geprueft", false):
			status.append("Papiere: %s" % ("Lücke!" if int(f.get("historienluecken", 0)) > 0 else "in Ordnung"))
		if p.get("gutachten", false):
			status.append("Gutachten liegt vor" + (" – Unfallschaden" if f.get("unfall", "keine") != "keine" else ""))
		if gutachten_laeuft.has(p["id"]):
			status.append("Gutachten läuft")
		if in_werkstatt.has(p["id"]):
			status.append("in der Werkstatt")
		if p.has("gespraech"):
			status.append("Kunde wartet")
		if p["inserat_cent"] != null:
			status.append("inseriert für %s" % _eur(int(p["inserat_cent"])))
		bestand_box.add_child(_label("  ·  ".join(status), 12, TEXT_LEISE))
		var zeile := HBoxContainer.new()
		bestand_box.add_child(zeile)
		if not p.get("geprueft", false):
			_knopf(zeile, "Sichtprüfung", {"art": "pruefen", "fahrzeug": p["id"]}, "Geprüft.")
		if not p.get("papiere_geprueft", false):
			_knopf(zeile, "Papiere", {"art": "papiere_pruefen", "fahrzeug": p["id"]}, "Papiere gelesen.")
		if not p.get("gutachten", false) and not gutachten_laeuft.has(p["id"]):
			_knopf(zeile, "Gutachten", {"art": "gutachten", "fahrzeug": p["id"]}, "Gutachten beauftragt.")
		if not in_werkstatt.has(p["id"]):
			for bt in Daten.k("preismodell")["zustand"]["technikbauteile"]:
				if int(f["zustand"].get(bt, 2)) >= 3:
					_knopf(zeile, "Reparieren: " + str(bt), {"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt}, "Werkstattauftrag erstellt.")
					break
			if p["inserat_cent"] == null:
				var niveau: float = KernBewertung.marktwert(f, KernBewertung.tag_aus_markttag(spiel.markttag, spiel.modell),
					spiel.markt, spiel.modell, kanon)["inseratsniveau_eur"]
				var preis := KernKalkulation.cent(niveau)
				_knopf(zeile, "Inserieren (%s)" % _eur(preis), {"art": "inserieren", "fahrzeug": p["id"], "preis_cent": preis}, "Inseriert.")


const EREIGNIS_TEXT := {
	"hof_uebernommen": "Hof übernommen.", "kapitel_begonnen": "Kapitel %s beginnt.",
	"kapitel_abgeschlossen": "Kapitel %s abgeschlossen.", "fahrzeug_gekauft": "Gekauft: %s.",
	"fahrzeug_verkauft": "Verkauft: %s.", "sichtpruefung_durchgefuehrt": "Sichtprüfung: %s.",
	"papiere_geprueft": "Papiere gelesen: %s.", "historienluecke_gefunden": "Lücke in der Historie: %s.",
	"gutachten_beauftragt": "Gutachten beauftragt: %s.", "gutachten_erhalten": "Gutachten erhalten: %s.",
	"altlast_entdeckt": "Akte „T. 2008“ angelegt.", "altlast_bereinigt": "Vorgang Teichmann erledigt.",
	"quest_entscheidung_getroffen": "Entscheidung: %s.", "woche_abgeschlossen": "Woche abgeschlossen.",
	"werkstattauftrag_abgeschlossen": "Werkstatt fertig: %s.", "fahrzeug_inseriert": "Inseriert: %s.",
	"reklamation_eingegangen": "Reklamation: %s.", "reklamation_bearbeitet": "Reklamation erledigt.",
	"rivale_aufgetreten": "Nordkranz tritt auf.", "kunde_erschienen": "Ein Kunde interessiert sich für %s.",
	"verhandlung_geschlossen": "Handschlag.", "kunde_abgesprungen": "Ein Kunde ist gegangen.",
	"kunde_gehen_gelassen": "Kunde verabschiedet.", "auktion_gewonnen": "Auktion: Zuschlag für %s.",
	"auktion_verloren": "Auktion: überboten.", "kauf_abgelehnt": "Schon verkauft, bevor Sie anriefen.", "zertifikat_erworben": "Geprüftes Haus – bestanden!",
	"zertifizierung_geprueft": "Innungsprüfung abgeschlossen.", "liquiditaetswarnung": "Liquiditätswarnung!",
	"fahrzeug_an_grosshandel_abgegeben": "An den Großhandel: %s.", "tag_abgeschlossen": "Tag %s vorbei.",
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
		var text: String = EREIGNIS_TEXT[e["id"]]
		zeilen.append("[color=#%s]Tag %d[/color]  %s" % [TEXT_LEISE.to_html(false), int(e["tag"]),
			text % wert if text.contains("%s") else text])
		if zeilen.size() >= 16:
			break
	protokoll_text.text = "\n".join(zeilen)


static func _eur(cent: int) -> String:
	return SpielAnzeige.eur(cent)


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
