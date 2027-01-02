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

const HG := Farben.GRUND
const HG_HELL := Farben.GRUND_HELL
const TEXT := Farben.TEXT
const TEXT_LEISE := Farben.TEXT_LEISE
const AKZENT := Farben.AKZENT
const GUT := Farben.GUT
const SCHLECHT := Farben.SCHLECHT

var spiel: KernSpiel
var quests: Dictionary
var drehbuch: Dictionary
var kanon_roh: Dictionary
var kanon: Dictionary
var fenster: DrehbuchFenster
var gespraech_fenster: GespraechFenster
var auktion_fenster: AuktionFenster
var auktion_knopf: Button
var boerse_fenster: BoerseFenster
var abend_fenster: AbendFenster
var pause_fenster: PauseFenster
var figur_fenster: FigurFenster
var einstellungen_fenster: EinstellungenFenster
var einstieg_leiste: PanelContainer   ## gefuehrter Einstieg (ap_onboarding)
var einstieg_text: Label
var einstieg_war_aktiv := false
var werkstatt_fenster: WerkstattFenster
var ausbau_fenster: AusbauFenster       ## AP27: Hof ausbauen
var immobilien_fenster: ImmobilienFenster  ## AP28: Grundstuecke
var zweig_fenster: ZweigFenster        ## AP29: Zweigbetriebe
var personal_fenster: PersonalFenster  ## AP30: Mitarbeiter
var verkauf_fenster: VerkaufFenster    ## AP31: Bank und Zusatzprodukte
var betrieb_fenster: BetriebFenster    ## AP31: ein Knopf fuer alle Betriebsbereiche
var einkauf_fenster: EinkaufFenster    ## AP33: Einkaeufer und Pakete
var kundenwerkstatt_fenster: KundenwerkstattFenster  ## AP34: Kundenauftraege
var rang_fenster: RangFenster          ## AP35: Haendlerrang
var erfolge_fenster: ErfolgeFenster    ## AP40: Erfolgsbuch
var auftraege_fenster: AuftraegeFenster  ## AP41: Nebenquests
var bau_fenster: BauFenster            ## AP48: Bauen auf eigenem Grund
var marke_fenster: MarkeFenster        ## AP36: Markenvertrag
var kalender_fenster: MarktkalenderFenster  ## AP37: Saison, Marktwellen, Winterlager
var rivalen_fenster: RivalenFenster    ## AP38: Rivalen-Autohaeuser
var auszeichnen_fenster: AuszeichnenFenster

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
	Einstellungen.anwenden()
	quests = Daten.k("quests")
	drehbuch = Daten.k("drehbuch")
	kanon_roh = Daten.k("kanon")
	kanon = KernBewertung.kanon_tabellen(kanon_roh)
	var hinweis := _lade_oder_neu()
	if spiel != null:
		kanon = spiel.kanon  # AP115: Segmente und Marken so, wie dieser Spielstand sie sieht (Schalter fahrzeugvielfalt)
	_baue_oberflaeche()
	fenster = DrehbuchFenster.new()
	fenster.spielmodus = true
	fenster.kurz = str(Einstellungen.lade()["dialoge"]) != "ausfuehrlich"
	add_child(fenster)
	fenster.entschieden.connect(_auf_entscheidung)
	fenster.szene_beendet.connect(_auf_szene_beendet)
	fenster.geschlossen.connect(_aktualisiere)
	gespraech_fenster = GespraechFenster.new()
	add_child(gespraech_fenster)
	gespraech_fenster.befehl.connect(_auf_gespraechszug)
	gespraech_fenster.geschlossen.connect(_nach_fenster)
	auktion_fenster = AuktionFenster.new()
	add_child(auktion_fenster)
	auktion_fenster.befehl.connect(_auf_gebot)
	auktion_fenster.geschlossen.connect(_nach_fenster)
	# Handelsbildschirme (ap_bildschirme_handel, 03 Abschnitte 4.1, 4.2, 4.5, 12)
	boerse_fenster = BoerseFenster.new()
	werkstatt_fenster = WerkstattFenster.new()
	auszeichnen_fenster = AuszeichnenFenster.new()
	ausbau_fenster = AusbauFenster.new()
	immobilien_fenster = ImmobilienFenster.new()
	zweig_fenster = ZweigFenster.new()
	personal_fenster = PersonalFenster.new()
	verkauf_fenster = VerkaufFenster.new()
	betrieb_fenster = BetriebFenster.new()
	einkauf_fenster = EinkaufFenster.new()
	kundenwerkstatt_fenster = KundenwerkstattFenster.new()
	rang_fenster = RangFenster.new()
	marke_fenster = MarkeFenster.new()
	kalender_fenster = MarktkalenderFenster.new()
	rivalen_fenster = RivalenFenster.new()
	erfolge_fenster = ErfolgeFenster.new()
	auftraege_fenster = AuftraegeFenster.new()
	bau_fenster = BauFenster.new()
	for f in [boerse_fenster, werkstatt_fenster, auszeichnen_fenster, ausbau_fenster, immobilien_fenster, zweig_fenster, personal_fenster,
			verkauf_fenster, betrieb_fenster, einkauf_fenster, kundenwerkstatt_fenster, rang_fenster,
			marke_fenster, kalender_fenster, rivalen_fenster, erfolge_fenster, auftraege_fenster, bau_fenster]:
		add_child(f)
		f.befehl.connect(_auf_fenster_befehl.bind(f))
		f.geschlossen.connect(_nach_fenster)
	pause_fenster = PauseFenster.new()
	add_child(pause_fenster)
	figur_fenster = FigurFenster.new()
	add_child(figur_fenster)
	figur_fenster.befehl.connect(_auf_fenster_befehl.bind(figur_fenster))
	figur_fenster.geschlossen.connect(_nach_fenster)
	pause_fenster.figur.connect(func(): pause_fenster.schliesse(); figur_fenster.zeige(spiel, kanon))
	einstellungen_fenster = EinstellungenFenster.new()
	add_child(einstellungen_fenster)
	einstellungen_fenster.geaendert.connect(_aktualisiere)
	pause_fenster.einstellungen.connect(func(): pause_fenster.schliesse(); einstellungen_fenster.oeffne())
	pause_fenster.hauptmenue.connect(func(): _speichern(); get_tree().change_scene_to_file("res://szenen/hauptmenue.tscn"))
	pause_fenster.beenden.connect(func(): _speichern(); get_tree().quit())
	abend_fenster = AbendFenster.new()
	add_child(abend_fenster)
	abend_fenster.geschlossen.connect(_nach_fenster)
	abend_fenster.beenden.connect(func(): _speichern(); get_tree().quit())
	_aktualisiere()
	if hinweis != "":
		meldung.text = hinweis
	if ProbefahrtAuftrag.wartet_auf_kern():
		_probefahrt_zurueck()
	if Ortsbesuch.auktion:
		Ortsbesuch.leeren()
		_auktion_selbst_angereist()
	if Ortsbesuch.zurueck_boerse != "":  # AP22: angekommen beim Verkaeufer, gleich ansehen
		var aid := Ortsbesuch.zurueck_boerse
		Ortsbesuch.leeren()
		if KernSpiel._suche(spiel.angebote, aid) != null:
			boerse_fenster.oeffne(spiel, kanon, aid)
			boerse_fenster.ansicht = "besichtigung"
			boerse_fenster.zeichne()
			meldung.text = T.t("besichtigung.angekommen.meldung")
	_zeige_faellige()
	var bilder := _argument("--spiel-bilder")
	if bilder != "":
		_mache_bilder.call_deferred(bilder)
	if _argument("--klicklauf") != "":
		_klicklauf.call_deferred(int(_argument("--klicklauf")))


## Automatischer Bedientest (skripte/klicklauf.gd): speichert nie, wechselt keine Szene.
func _klicklauf(tage: int) -> void:
	await Klicklauf.new(self).laufen(tage)
	get_tree().quit()


func _testlauf() -> bool:
	return _argument("--spiel-bilder") != "" or _argument("--klicklauf") != ""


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
	var wahl := Startwahl.art
	var generation := Startwahl.generation
	var figur := Startwahl.charakter.duplicate(true)
	Startwahl.leeren()
	if wahl == "neu":
		_neues_spiel("spiel-%d" % int(Time.get_unix_time_from_system()))
		if not figur.is_empty():
			var b := figur.duplicate(true)
			b["art"] = "spielfigur"
			spiel.befehl(b)
		return T.t("hauptmenue.neues_spiel.meldung")
	if wahl == "generation":
		var g := Spielstand.laden(PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"),
			Spielstand.WURZEL, generation)
		if g["ok"]:
			spiel = g["spiel"]
			spiel.inspektion = Daten.k("inspektion")
			_auf_spielmodus_heben()
			return T.t("wiedereinstieg.weiter_an_tag.meldung", {"tag": spiel.spieltag()})
	if _argument("--seed") == "" and not args.has("--neu") and Spielstand.aktuell(PLATZ) != "":
		var r := Spielstand.laden(PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"))
		if not r["ok"] and r.get("ersatz", "") != "":
			var e := Spielstand.laden(PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"),
				Spielstand.WURZEL, r["ersatz"])
			if e["ok"]:
				spiel = e["spiel"]
				spiel.inspektion = Daten.k("inspektion")
				_auf_spielmodus_heben()
				return T.t("wiedereinstieg.stand_beschaedigt.meldung", {"tag": int(e["kopf"]["spieltag"])})
		if r["ok"]:
			spiel = r["spiel"]
			spiel.inspektion = Daten.k("inspektion")
			_auf_spielmodus_heben()
			return T.t("wiedereinstieg.weiter_an_tag.meldung", {"tag": spiel.spieltag()})
	_neues_spiel(_seed_aus_argumenten())
	return ""


## Ein Stand von vor der Probefahrt-Pruefstufe spielt ab jetzt mit getrennten Pruefstufen weiter; was damals schon
## sichtgeprueft war, gilt als vollstaendig geprueft (so stand es damals auf dem Bildschirm).
## Ein Stand von vor der Tagesuhr bekommt sie ebenfalls (die Uhr beginnt dann um 7 Uhr).
func _auf_spielmodus_heben() -> void:
	if not spiel.konfig.get("pruefstufen_getrennt", false):
		for a in spiel.angebote:
			if a.get("geprueft", false):
				a["geprueft_bauteile"] = KernBewertung.STANDARDZUSTAND.keys()
				a["probefahrt"] = true
	spiel.konfig.merge(KernSpiel.SPIELMODUS, true)


func _neues_spiel(seed: String) -> void:
	spiel = KernSpiel.new(seed, Daten.k("preismodell"), kanon_roh, KernSpiel.SPIELMODUS, quests, Daten.k("verhandlung"))
	spiel.inspektion = Daten.k("inspektion")


func _fenster_offen() -> bool:
	for f in [fenster, gespraech_fenster, auktion_fenster, boerse_fenster, werkstatt_fenster, auszeichnen_fenster, abend_fenster, ausbau_fenster, immobilien_fenster, zweig_fenster, personal_fenster, verkauf_fenster, betrieb_fenster, einkauf_fenster,
			kundenwerkstatt_fenster, rang_fenster, marke_fenster, kalender_fenster, rivalen_fenster, erfolge_fenster, auftraege_fenster, bau_fenster, figur_fenster]:
		if f != null and f.visible:
			return true
	return false


## Befehl aus einem Handelsbildschirm: im Kern ausfuehren, melden, Bildschirm neu zeichnen.
func _auf_fenster_befehl(b: Dictionary, f: FensterBasis) -> void:
	if b["art"] in ["probefahrt_selbst", "hinfahren"] and _argument("--klicklauf") != "":
		return  # Szenenwechsel in die Welt prueft der Klicklauf nicht
	if b["art"] == "probefahrt_selbst":
		_probefahrt_selbst(b["angebot"])
		return
	if b["art"] == "hinfahren":  # AP22: in die Welt, mit dem eigenen Auto zum Verkaeufer
		_speichern()
		Ortsbesuch.leeren()
		Ortsbesuch.verkaeufer = str(b["angebot"])
		get_tree().change_scene_to_file("res://szenen/welt.tscn")
		return
	var r := spiel.befehl(b)
	if b["art"] == "aussehen":  # AP175: sofort speichern, damit die Welt die neue Figur zeigt
		_melde(r, T.t("charakter.geaendert.meldung"))
		if r.get("ok", false):
			_speichern()
			f.schliesse()
		return
	if b["art"] == "pruefauftrag":
		_melde(r, T.t("besichtigung.auftrag_erteilt.meldung", {"pruefschritt": FensterBasis.stufe_name(str(b["stufe"])),
			"kosten": _eur(int(r.get("kosten_cent", 0)))}))
		_aktualisiere()
		f.zeichne()
		return
	if b["art"] in ["pruefschritt", "pruefroutine"]:
		_melde(r, T.t("besichtigung.geprueft.meldung"))
		_aktualisiere()
		f.zeichne()
		return
	if b["art"] == "probefahrt":
		_melde(r, _probefahrt_text(r))
		_aktualisiere()
		f.zeichne()
		return
	var texte := {"kaufen": T.t("boerse.gekauft.meldung"), "ablehnen": T.t("boerse.abgelehnt.meldung"),
		"pruefen": T.t("besichtigung.geprueft.meldung"),
		"schaetzen": T.t("besichtigung.schaetzung_gemerkt.meldung", {"betrag": _eur(int(b.get("wert_cent", 0)))}),
		"reparieren": T.t("werkstatt.auftrag_erstellt.meldung"),
		"ausbauen": T.t("ausbau.gebaut.meldung"),
		"grundstueck": T.t("immobilien.gemacht.meldung"),
		"inserieren": T.t("fahrzeug.ausgezeichnet.meldung", {"betrag": _eur(int(b.get("preis_cent", 0)))})}
	_melde(r, texte.get(b["art"], ""))
	if r.get("grund", "") == "schon_verkauft":
		meldung.text = T.t("boerse.schon_weg.meldung")
		meldung.add_theme_color_override("font_color", SCHLECHT)
	_aktualisiere()
	if b["art"] == "inserieren" and r.get("ok", false):
		f.schliesse()
	else:
		f.zeichne()


func _speichern() -> void:
	if _testlauf():
		return  # Bild- und Klicklauf ueberschreiben keinen echten Spielstand
	var r := Spielstand.speichern(spiel, PLATZ, Daten.k("preismodell"), kanon_roh, quests, Daten.k("verhandlung"),
		Spielstand.WURZEL, FileAccess.get_sha256("res://daten/kern/manifest.json"))
	if not r["ok"]:
		meldung.text = T.t("allgemein.speichern_fehler.meldung", {"grund": str(r["grund"]).replace("_", " ")})
		meldung.add_theme_color_override("font_color", SCHLECHT)
	# Lokale Messdatei (F17), nur mit Erlaubnis: ein Eintrag je gespeichertem Abend, nur Spielgroessen
	Messung.notiere("abend_gespeichert", {"spieltag": spiel.spieltag(), "kasse_cent": spiel.kasse_cent,
		"kapitel": _laufendes_kapitel(), "bestand": spiel.bestand.size(), "verkauft": spiel.verkauft.size()})


## Probefahrt selbst fahren (Inhaberwunsch 2026-11-30): speichern, Auftrag ablegen, in die Welt. Zurueck kommt
## die Spielszene ueber _ready und _probefahrt_zurueck.
func _probefahrt_selbst(aid: String) -> void:
	var a: Variant = KernSpiel._suche(spiel.angebote, aid)
	if a == null:
		return
	_speichern()
	ProbefahrtAuftrag.starte(aid, a["fahrzeug"], boerse_fenster.fahrzeug_text(a["fahrzeug"]))
	get_tree().change_scene_to_file("res://szenen/welt.tscn")


func _probefahrt_zurueck() -> void:
	var aid := ProbefahrtAuftrag.angebot
	var getestet: Variant = ProbefahrtAuftrag.ergebnis
	var strecke := int(ProbefahrtAuftrag.strecke_m)
	ProbefahrtAuftrag.leeren()
	if KernSpiel._suche(spiel.angebote, aid) == null:
		return
	if getestet == null:
		meldung.text = T.t("besichtigung.probefahrt_abgebrochen.meldung", {"meter": strecke,
			"mindest": int(ProbefahrtListe.MINDEST_STRECKE_M)})
		meldung.add_theme_color_override("font_color", SCHLECHT)
	else:
		var r := spiel.befehl({"art": "probefahrt", "angebot": aid, "selbst": getestet})
		_melde(r, _probefahrt_text(r))
		_aktualisiere()
	boerse_fenster.oeffne(spiel, kanon, aid)
	boerse_fenster.ansicht = "besichtigung"
	boerse_fenster.zeichne()


static func uhrzeit(minuten: int) -> String:
	return "%d:%02d" % [minuten / 60, minuten % 60]  # text-ok: Uhrzeitformat


func _probefahrt_text(r: Dictionary) -> String:
	if not r.get("ok", false):
		return ""
	var geprueft: Array = r["geprueft"].map(func(bt): return FensterBasis.bauteil_name(bt))
	var befunde: Array = r["befunde"].map(func(bt): return FensterBasis.bauteil_name(bt))
	return T.t("besichtigung.probefahrt_ergebnis.meldung", {"geprueft": ", ".join(geprueft),
		"befunde": ", ".join(befunde) if not befunde.is_empty() else T.t("besichtigung.keine_befunde.zeile")})


## Region Grauthal (F2/F3): vorher speichern, damit der Stand beim Zurueckkommen derselbe ist.
func _welt_oeffnen() -> void:
	_speichern()
	get_tree().change_scene_to_file("res://szenen/welt.tscn")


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
## Namen der Spielfigur fuer das Drehbuch (AP23): Vorname fuer die, die duzen, Anrede mit Nachname fuer die,
## die siezen, Briefanrede. Ohne Spielfigur nur die alte Briefanrede; die anderen fallen im Leser weg.
func _namen() -> Dictionary:
	if spiel.charakter == null:
		return {"anrede_brief": T.t("quest.anrede_brief_ohne.zeile")}
	var c: Dictionary = spiel.charakter
	var n := {"vorname": c["vorname"], "nachname": c["nachname"]}
	var anrede := str(c["anrede"])
	var name_sie := "%s %s" % [c["vorname"], c["nachname"]]  # text-ok: Eigenname ohne Anrede
	var brief := ""
	match anrede:
		"frau":
			name_sie = T.t("quest.name_sie_frau.zeile", n)
			brief = T.t("quest.anrede_brief_frau.zeile", n)
		"herr":
			name_sie = T.t("quest.name_sie_herr.zeile", n)
			brief = T.t("quest.anrede_brief_herr.zeile", n)
		_:
			brief = T.t("quest.anrede_brief_keine.zeile", n)
	return {"vorname": c["vorname"], "name_sie": name_sie, "anrede_brief": brief}


func _platzhalter() -> Dictionary:
	var w := {"kasse": _tausender(KernRechnen.teile_gerundet(spiel.kasse_cent, 100)), "ziel_standtage": 56}
	w.merge(_namen())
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


## Aus der Welt selbst nach Lindhafen gefahren (2026-11-30): Kennzeichen statt Transporter. War der Spieler diese
## Woche schon in der Halle, oeffnet sich nur das Fenster.
func _auktion_selbst_angereist() -> void:
	if int(spiel.auktion["woche"]) != (spiel.spieltag() - 1) / 7:
		_melde(spiel.befehl({"art": "auktion_betreten", "selbst_angereist": true}), T.t("auktion.betreten.meldung"))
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
	if [gespraech_fenster, auktion_fenster, boerse_fenster, werkstatt_fenster, auszeichnen_fenster].any(func(f): return f.visible):
		return
	if _demo_vorbei():
		return
	var ziel := (spiel.markttag / spiel.faktor + 1) * spiel.faktor
	var zu_ende := spiel.spieltag()
	while spiel.markttag < ziel:
		spiel.schritt()
	_speichern()
	meldung.text = T.t("abschluss.neuer_tag.meldung")
	meldung.add_theme_color_override("font_color", GUT)
	_aktualisiere()
	if _argument("--spiel-bilder") == "":
		abend_fenster.oeffne(spiel, kanon, spiel.abendbericht(zu_ende))
	else:
		_zeige_faellige()


## Demo-Build (Feature-Tag "demo", 06 Abschnitt 3.6): nach den Spieltagen aus pacing.json endet die Demo; der Stand
## bleibt gespeichert und kann im Vollspiel weitergespielt werden. Im Vollspiel ohne Wirkung.
func _demo_vorbei() -> bool:
	if not OS.has_feature("demo"):
		return false
	if spiel.spieltag() <= int(Daten.k("pacing")["demo"]["spieltage"]):
		return false
	meldung.text = T.t("abschluss.demo_ende.meldung")
	meldung.add_theme_color_override("font_color", AKZENT)
	return true


func _melde(r: Dictionary, gut_text: String) -> void:
	if r.get("ok", false):
		meldung.text = gut_text
		meldung.add_theme_color_override("font_color", GUT)
	elif r.get("grund", "") == "ruhetag":
		meldung.text = T.t("allgemein.ruhetag.meldung")
		meldung.add_theme_color_override("font_color", SCHLECHT)
	elif r.get("grund", "") == "feierabend":
		meldung.text = T.t("allgemein.feierabend.meldung")
		meldung.add_theme_color_override("font_color", SCHLECHT)
	else:
		meldung.text = T.grund(str(r.get("grund", "?")))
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
	hg.color = Farben.GRUND_TIEF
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
	einstieg_leiste = PanelContainer.new()
	var est := _stil(Farben.GRUND_HELL)
	est.border_color = Farben.HINWEIS
	est.set_border_width_all(1)
	einstieg_leiste.add_theme_stylebox_override("panel", est)
	var ez := HBoxContainer.new()
	ez.add_theme_constant_override("separation", 12)
	einstieg_leiste.add_child(ez)
	einstieg_text = _label("", 15, Farben.HINWEIS)
	einstieg_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ez.add_child(einstieg_text)
	var uebersprung := Button.new()
	uebersprung.text = "  " + T.t("einstieg.ueberspringen.knopf") + "  "
	uebersprung.pressed.connect(_einstieg_ueberspringen)
	ez.add_child(uebersprung)
	einstieg_leiste.visible = false
	spalte.add_child(einstieg_leiste)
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
	var welt := Button.new()
	welt.text = _knopftext("welt.oeffnen.knopf")
	welt.pressed.connect(_welt_oeffnen)
	fuss.add_child(welt)
	var neu := Button.new()
	neu.text = _knopftext("hauptmenue.neues_spiel.knopf")
	neu.pressed.connect(_neu_beginnen)
	fuss.add_child(neu)
	# Betriebsbereiche (AP26 bis AP31) hinter einem Knopf, damit die Fussleiste nicht ueberlaeuft
	if ["ausbau", "immobilien", "zweigbetriebe", "mitarbeiter", "verkaufsprodukte", "einkauf", "kundenwerkstatt", "rangaufstieg", "markenvertrag", "saisonplanung", "rivalen"].any(func(x): return spiel.konfig.get(x, false)):
		var betrieb := Button.new()
		betrieb.text = _knopftext("hof.betrieb.knopf")
		betrieb.pressed.connect(_betrieb_oeffnen)
		fuss.add_child(betrieb)
	var hof := Button.new()
	hof.text = _knopftext("hof.graubox.knopf")
	hof.pressed.connect(func(): get_tree().change_scene_to_file("res://szenen/hof.tscn"))
	fuss.add_child(hof)
	meldung = _label("", 13, GUT)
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
	var kurz_vorher := fenster.kurz
	fenster.kurz = false  # Nachlesen zeigt die Langfassung mit Regie und Ort
	fenster.oeffne(drehbuch, gesehen, fenster.sprache_wunsch, spiel.entscheidungen, _platzhalter())
	fenster.geschlossen.connect(func(): fenster.spielmodus = true; fenster.kurz = kurz_vorher, CONNECT_ONE_SHOT)


func _unhandled_input(ereignis: InputEvent) -> void:
	if ereignis is InputEventKey and ereignis.pressed and not ereignis.echo and not fenster.visible \
			and not _fenster_offen():
		if ereignis.keycode == KEY_ESCAPE:
			pause_fenster.zeige(spiel, kanon)
		elif ereignis.keycode == KEY_G:
			_nachlesen()
		elif ereignis.keycode == KEY_ENTER:
			_tag_beenden()


# ---------------------------------------------------------------- Anzeige ----
## Gefuehrter Einstieg: der naechste Schritt aus dem Ereignisprotokoll (Einstieg.stand); verschwindet, wenn alle
## acht Schritte erledigt sind oder der Spieler ihn uebersprungen hat.
func _einstieg_zeigen() -> void:
	if einstieg_leiste == null:
		return
	if Einstellungen.lade()["einstieg_uebersprungen"]:
		einstieg_leiste.visible = false
		return
	var st := Einstieg.stand(spiel.protokoll.ereignisse)
	if st["schritt"].is_empty():
		einstieg_leiste.visible = false
		if einstieg_war_aktiv:
			meldung.text = T.t("einstieg.fertig.meldung")
			meldung.add_theme_color_override("font_color", GUT)
			einstieg_war_aktiv = false
		return
	einstieg_war_aktiv = true
	var text := T.t(str(st["schritt"]["text"]))
	if Einstieg.inzahlung_hinweis(spiel):
		text = T.t("einstieg.inzahlungnahme_neu.hinweis")
	einstieg_text.text = "%s   ·   %s" % [T.t("einstieg.fortschritt.zeile", {"erledigt": int(st["erledigt"]) + 1,
		"gesamt": int(st["gesamt"])}), text]
	einstieg_leiste.visible = true


func _einstieg_ueberspringen() -> void:
	var frage := ConfirmationDialog.new()
	frage.dialog_text = T.t("einstieg.ueberspringen.frage")
	add_child(frage)
	frage.confirmed.connect(func():
		Einstellungen.setze("einstieg_uebersprungen", true)
		einstieg_war_aktiv = false
		_einstieg_zeigen())
	frage.popup_centered()


func _aktualisiere() -> void:
	if spiel == null:
		return
	_einstieg_zeigen()
	var d := KernKalender.datum(spiel.spieltag(), kanon_roh)
	var nr := _laufendes_kapitel()
	var akt: Dictionary = quests["hauptquest"]["akte"][nr - 1] if nr > 0 else {}
	var wtag := "zeit.wochentag_%s.beschriftung" % d["wochentag"]  # alle Tage und Monate: test_texte.gd
	var mon := "zeit.monat_%s.beschriftung" % d["monatsname"]
	var datum := T.t("zeit.datum.zeile", {"wochentag": T.t(wtag), "tag": int(d["tag_im_monat"]), "monat": T.t(mon),
		"jahr": int(d["jahr"])})
	kopf.text = T.t("kopf.spielkopf.zeile", {"datum": datum, "kasse": _eur(spiel.kasse_cent), "kapitel": nr,
		"titel": akt.get("titel_" + T.sprache, akt.get("titel_de", ""))})
	if spiel.charakter != null:  # Name der Spielfigur vorn (AP20)
		kopf.text = "%s %s   ·   %s" % [spiel.charakter["vorname"], spiel.charakter["nachname"], kopf.text]  # text-ok: Eigenname
	if spiel.kreditschuld_cent() > 0:
		kopf.text += "   ·   " + T.t("hof.kreditschuld.zeile", {"betrag": _eur(spiel.kreditschuld_cent())})
	if spiel.ruf_kaeufer != 0:
		kopf.text += "   ·   " + T.t("hof.ruf.zeile", {"punkte": "%+d" % spiel.ruf_kaeufer})  # text-ok: Vorzeichenformat
	if spiel.ist_ruhetag():
		kopf.text += "   ·   " + T.t("kopf.ruhetag.zeile")
	elif spiel.konfig.get("tagesuhr", false):
		kopf.text += "   ·   " + (T.t("kopf.feierabend.zeile") if spiel.feierabend() else T.t("kopf.uhr.zeile", {"uhr": uhrzeit(spiel.uhr_minuten)}))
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
	var oeffnen := Button.new()
	oeffnen.text = T.t("boerse.oeffnen.knopf")
	oeffnen.pressed.connect(func(): boerse_fenster.oeffne(spiel, kanon))
	angebote_box.add_child(oeffnen)
	for a in spiel.angebote:
		var f: Dictionary = a["fahrzeug"]
		var k := Button.new()
		k.flat = true
		k.alignment = HORIZONTAL_ALIGNMENT_LEFT
		k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		k.text = _fahrzeug_text(f) + "\n" + T.t("boerse.forderung.zeile", {"betrag": _eur(int(a["forderung_cent"]))})
		var aid: String = a["id"]
		k.pressed.connect(func(): boerse_fenster.oeffne(spiel, kanon, aid))
		angebote_box.add_child(k)


func _befunde(f: Dictionary) -> String:
	var b: Array = []
	for bt in KernBewertung.STANDARDZUSTAND:
		if int(f["zustand"].get(bt, 2)) >= 3:
			b.append(FensterBasis.bauteil_name(bt))
	return T.t("fahrzeug.keine_befunde.zeile") if b.is_empty() else ", ".join(b)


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
		if p.has("aufbereitung_auftrag"):
			status.append(T.t("fahrzeug.in_aufbereitung.zeile"))
		if spiel.hu_faellig(f):
			status.append(T.t("fahrzeug.hu_faellig.zeile"))
		if p.has("gespraech"):
			status.append(T.t("fahrzeug.kunde_wartet.zeile"))
		if p["inserat_cent"] != null:
			status.append(T.t("fahrzeug.inseriert.zeile", {"betrag": _eur(int(p["inserat_cent"]))}))
		if p.has("schaetzung_cent"):
			var mw := 0
			for e in spiel.protokoll.ereignisse:
				if e["id"] == "wertschaetzung_aufgeloest" and e["parameter"]["fahrzeug"] == p["id"]:
					mw = int(e["parameter"]["marktwert_eur"]) * 100
			status.append(T.t("fahrzeug.abweichung.zeile", {"schaetzung": _eur(int(p["schaetzung_cent"])), "marktwert": _eur(mw)}))
		bestand_box.add_child(_label("  ·  ".join(status), 12, TEXT_LEISE))
		var zeile := HBoxContainer.new()
		bestand_box.add_child(zeile)
		if not p.get("geprueft", false):
			_knopf(zeile, T.t("besichtigung.sichtpruefung.knopf"), {"art": "pruefen", "fahrzeug": p["id"]}, T.t("besichtigung.geprueft.meldung"))
		if not p.get("papiere_geprueft", false):
			_knopf(zeile, T.t("fahrzeug.papiere.knopf"), {"art": "papiere_pruefen", "fahrzeug": p["id"]}, T.t("fahrzeug.papiere_gelesen.meldung"))
		if not p.get("gutachten", false) and not gutachten_laeuft.has(p["id"]):
			_knopf(zeile, T.t("fahrzeug.gutachten.knopf"), {"art": "gutachten", "fahrzeug": p["id"]}, T.t("fahrzeug.gutachten_beauftragt.meldung"))
		var fid: String = p["id"]
		if f["zustand"].values().any(func(s): return int(s) >= 3) or in_werkstatt.has(fid):
			var w := Button.new()
			w.text = T.t("werkstatt.oeffnen.knopf")
			w.pressed.connect(func(): werkstatt_fenster.oeffne(spiel, kanon, fid))
			zeile.add_child(w)
		if not in_werkstatt.has(fid) and not p.has("gespraech"):
			var a := Button.new()
			a.text = T.t("fahrzeug.auszeichnen_kurz.knopf")
			a.pressed.connect(func(): auszeichnen_fenster.oeffne(spiel, kanon, fid))
			zeile.add_child(a)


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
	"technikpruefung_durchgefuehrt": "tagebuch.technikpruefung.zeile",
	"vollcheck_durchgefuehrt": "tagebuch.vollcheck.zeile",
	"altlast_entdeckt": "tagebuch.altlast.zeile",
	"altlast_bereinigt": "tagebuch.altlast_bereinigt.zeile",
	"quest_entscheidung_getroffen": "tagebuch.entscheidung.zeile",
	"woche_abgeschlossen": "tagebuch.woche.zeile",
	"werkstattauftrag_abgeschlossen": "tagebuch.werkstatt_fertig.zeile",
	"fahrzeug_inseriert": "tagebuch.inseriert.zeile",
	"reklamation_eingegangen": "tagebuch.reklamation.zeile",
	"reklamation_bearbeitet": "tagebuch.reklamation_erledigt.zeile",
	"rivale_aufgetreten": "tagebuch.rivale.zeile",
	"wasserschaden_entdeckt": "tagebuch.wasserschaden.zeile",
	"papiere_gefaelscht_entdeckt": "tagebuch.papiere_gefaelscht.zeile",
	"fake_inserat_erkannt": "tagebuch.fake_inserat.zeile",
	"vorkasse_verloren": "tagebuch.vorkasse_verloren.zeile",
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


static func _rivale_name(person: String) -> String:
	for r in KernAusbauDaten.RIVALEN["rivalen"]:
		if r["person"] == person or r["id"] == person:
			return str(r["name"])
	return str(KernAusbauDaten.RIVALEN["rivalen"][0]["name"])


static func _rivale_schluessel(anlass: String) -> String:
	return {"weggekauft": "tagebuch.rivale_weggekauft.zeile", "preisaktion": "tagebuch.rivale_preisaktion.zeile",
		"preiskampf": "tagebuch.rivale_preiskampf.zeile"}.get(anlass, "tagebuch.rivale.zeile")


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
		var schluessel: String = EREIGNIS_TEXT[e["id"]]
		if e["id"] == "rivale_aufgetreten":  # der Name des Rivalen und was er tut (vorher stand immer Nordkranz)
			wert = _rivale_name(str(p.get("person", "")))
			schluessel = _rivale_schluessel(str(p.get("anlass", "")))
		zeilen.append("[color=#%s]%s[/color]  %s" % [TEXT_LEISE.to_html(false), T.t("tagebuch.tag.beschriftung", {"tag": int(e["tag"])}),
			T.t(schluessel, {"wert": wert})])
		if zeilen.size() >= 16:
			break
	protokoll_text.text = "\n".join(zeilen)


static func _eur(cent: int) -> String:
	return T.eur(cent)


func _betrieb_oeffnen() -> void:
	betrieb_fenster.bereiche.clear()
	for b in [["rangaufstieg", "hof.rang.knopf", rang_fenster], ["ausbau", "hof.ausbau.knopf", ausbau_fenster], ["immobilien", "hof.immobilien.knopf", immobilien_fenster],
			["standortbau", "hof.bauen.knopf", bau_fenster],
			["zweigbetriebe", "hof.zweig.knopf", zweig_fenster], ["mitarbeiter", "hof.personal.knopf", personal_fenster],
			["verkaufsprodukte", "hof.verkauf.knopf", verkauf_fenster], ["einkauf", "hof.einkauf.knopf", einkauf_fenster],
			["kundenwerkstatt", "hof.kundenwerkstatt.knopf", kundenwerkstatt_fenster],
			["markenvertrag", "hof.marke.knopf", marke_fenster], ["saisonplanung", "hof.kalender.knopf", kalender_fenster],
			["rivalen", "hof.rivalen.knopf", rivalen_fenster], ["nebenquests", "hof.auftraege.knopf", auftraege_fenster]]:
		if spiel.konfig.get(b[0], false):
			var f: FensterBasis = b[2]
			betrieb_fenster.bereiche.append([b[1], func(): f.call("oeffne", spiel, kanon)])
	betrieb_fenster.bereiche.append(["hof.erfolge.knopf", func(): erfolge_fenster.oeffne(spiel, kanon)])  # AP40
	betrieb_fenster.oeffne(spiel, kanon)


static func _knopftext(schluessel: String) -> String:
	return "  " + T.t(schluessel) + "  "


static func _tausender(zahl: int) -> String:
	return SpielAnzeige.tausender(zahl)


# ---------------------------------------------------------------- Bildmodus ----
## Spielt die ersten Schritte selbst und speichert Bilder: --spiel-bilder <ordner> (zur Pruefung).
func _mache_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	if fenster.visible:
		for i in 3:  # ein paar Zeilen weiter, die letzte ganz eingelaufen (AP19)
			fenster._weiter_oder_ganz()
		fenster._weiter_oder_ganz()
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
	# Handelsbildschirme (ap_bildschirme_handel)
	_lies_alles()
	while spiel.angebote.is_empty() and spiel.markttag < 400:  # Sonntag: keine Angebote, weiter bis Montag
		spiel.schritt()
	_aktualisiere()
	var zeigen: Dictionary = spiel.angebote[0] if not spiel.angebote.is_empty() else {}
	for x in spiel.angebote:
		if not KernSpiel.betrug_offen(x["fahrzeug"]).is_empty():
			zeigen = x  # ein Angebot mit Betrug zeigt die Hinweise (AP17)
			break
	boerse_fenster.oeffne(spiel, kanon, zeigen.get("id", ""))
	await _bild(ordner, "spiel-7-boerse")
	if not spiel.angebote.is_empty():
		_auf_fenster_befehl({"art": "pruefen", "angebot": boerse_fenster.gewaehlt}, boerse_fenster)
		for schritt in ["papierpruefung", "lackschichtmessung"]:
			_auf_fenster_befehl({"art": "pruefschritt", "angebot": boerse_fenster.gewaehlt, "schritt": schritt}, boerse_fenster)
		boerse_fenster.ansicht = "besichtigung"
		boerse_fenster.zeichne()
		await _bild(ordner, "spiel-8-besichtigung")
		# Pruefauftraege (2026-11-30): Runde des Verkaeufers und Gutachten, drei Markttage spaeter das Ergebnis
		var aid := boerse_fenster.gewaehlt
		_auf_fenster_befehl({"art": "probefahrt", "angebot": aid}, boerse_fenster)
		_auf_fenster_befehl({"art": "pruefauftrag", "angebot": aid, "stufe": "gutachten"}, boerse_fenster)
		for i in 3:
			spiel.schritt()
		_aktualisiere()
		boerse_fenster.gewaehlt = aid
		boerse_fenster.ansicht = "besichtigung"
		boerse_fenster.zeichne()
		await _bild(ordner, "spiel-8b-gutachten")
	boerse_fenster.schliesse()
	for p in spiel.bestand:
		if p["fahrzeug"]["zustand"].values().any(func(s): return int(s) >= 3):
			werkstatt_fenster.oeffne(spiel, kanon, p["id"])
			werkstatt_fenster.qualitaet = "notloesung"
			werkstatt_fenster.zeichne()
			await _bild(ordner, "spiel-9-werkstatt")
			werkstatt_fenster.schliesse()
			break
	auszeichnen_fenster.oeffne(spiel, kanon, spiel.bestand[0]["id"])
	await _bild(ordner, "spiel-10-auszeichnen")
	auszeichnen_fenster.schliesse()
	# Abendabschluss (ap_abendabschluss): der Bericht des letzten vollen Tages
	abend_fenster.oeffne(spiel, kanon, spiel.abendbericht(spiel.spieltag() - 1))
	await _bild(ordner, "spiel-11-abend")
	abend_fenster.schliesse()
	# Ausbau (AP27): zwei Auftraege vergeben, Fenster mit Grundriss
	spiel.kasse_cent = maxi(spiel.kasse_cent, 5000000)
	ausbau_fenster.oeffne(spiel, kanon)
	for st in ["achter_ausstellungsplatz", "hofschild_strasse"]:
		_auf_fenster_befehl({"art": "ausbauen", "stufe": st}, ausbau_fenster)
	await _bild(ordner, "spiel-12-ausbau")
	ausbau_fenster.schliesse()
	immobilien_fenster.oeffne(spiel, kanon)
	_auf_fenster_befehl({"art": "grundstueck", "grundstueck": "halle_lindhafen", "aktion": "pachten"}, immobilien_fenster)
	_auf_fenster_befehl({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "kaufen"}, immobilien_fenster)
	await _bild(ordner, "spiel-13-immobilien")
	immobilien_fenster.schliesse()
	# Zweigbetriebe (AP29): Grauthal als eroeffnet setzen (die Bauzeit ist ein halbes Spieljahr), ein Auto hinstellen
	spiel.zweig["offen"].append("zweigbetrieb_grauthal")
	zweig_fenster.oeffne(spiel, kanon)
	if not spiel.bestand.is_empty():
		_auf_fenster_befehl({"art": "ueberstellen", "fahrzeug": spiel.bestand[0]["id"], "standort": "zweigbetrieb_grauthal"}, zweig_fenster)
	await _bild(ordner, "spiel-14-zweig")
	zweig_fenster.schliesse()
	# Mitarbeiter (AP30): Waschplatz als gebaut setzen, Verkaeufer und Aufbereiter suchen, einen einstellen
	spiel.ausbau["fertig"].append("waschplatz_befestigt")
	personal_fenster.oeffne(spiel, kanon)
	_auf_fenster_befehl({"art": "ausschreiben", "rolle": "aufbereiter"}, personal_fenster)
	if not spiel.personal["bewerber"].is_empty():
		_auf_fenster_befehl({"art": "einstellen", "bewerber": spiel.personal["bewerber"][0]["id"]}, personal_fenster)
	_auf_fenster_befehl({"art": "ausschreiben", "rolle": "verkaeufer"}, personal_fenster)
	await _bild(ordner, "spiel-15-personal")
	personal_fenster.schliesse()
	# Verkauf und Bank (AP31): Garantie und Winterraeder anbieten; der Betriebsknopf zeigt alle Bereiche
	verkauf_fenster.oeffne(spiel, kanon)
	_auf_fenster_befehl({"art": "zusatzprodukt", "produkt": "garantie", "an": true}, verkauf_fenster)
	_auf_fenster_befehl({"art": "zusatzprodukt", "produkt": "winterraeder", "an": true}, verkauf_fenster)
	await _bild(ordner, "spiel-16-verkauf")
	verkauf_fenster.schliesse()
	_betrieb_oeffnen()
	await _bild(ordner, "spiel-17-betrieb")
	betrieb_fenster.schliesse()
	# Einkauf (AP33): ein Paket der Leasinggesellschaft anbieten lassen, Auftrag fuer Kleinwagen
	if spiel.einkauf["pakete"].is_empty():
		spiel._pakete_tag.call()
	einkauf_fenster.oeffne(spiel, kanon)
	einkauf_fenster.segmente = ["kleinwagen", "kompaktklasse"]
	_auf_fenster_befehl({"art": "einkaufsauftrag", "segmente": ["kleinwagen", "kompaktklasse"], "max_preis_eur": 9000,
		"max_km": 160000}, einkauf_fenster)
	await _bild(ordner, "spiel-18-einkauf")
	einkauf_fenster.schliesse()
	# Kundenwerkstatt (AP34): Anfragen erzeugen, die erste annehmen
	spiel._kundenanfragen_tag.call()
	kundenwerkstatt_fenster.oeffne(spiel, kanon)
	if not spiel.kundenwerkstatt["anfragen"].is_empty():
		_auf_fenster_befehl({"art": "kundenauftrag", "auftrag": spiel.kundenwerkstatt["anfragen"][0]["id"], "annehmen": true},
			kundenwerkstatt_fenster)
	await _bild(ordner, "spiel-19-kundenwerkstatt")
	kundenwerkstatt_fenster.schliesse()
	rang_fenster.oeffne(spiel, kanon)
	await _bild(ordner, "spiel-20-rang")
	rang_fenster.schliesse()
	# Markenvertrag (AP36): Bildlauf ohne Rangsperre, zehn Verkaeufe der Marke Kaldra gesetzt
	spiel.konfig["rangaufstieg"] = false
	spiel.marke["verkauft_je_marke"]["kaldra"] = 10
	marke_fenster.oeffne(spiel, kanon)
	_auf_fenster_befehl({"art": "markenvertrag", "marke": "kaldra"}, marke_fenster)
	await _bild(ordner, "spiel-21-marke")
	marke_fenster.schliesse()
	kalender_fenster.oeffne(spiel, kanon)
	await _bild(ordner, "spiel-22-kalender")
	kalender_fenster.schliesse()
	rivalen_fenster.oeffne(spiel, kanon)
	await _bild(ordner, "spiel-23-rivalen")
	rivalen_fenster.schliesse()
	_betrieb_oeffnen()
	await _bild(ordner, "spiel-24-betrieb-voll")
	betrieb_fenster.schliesse()
	erfolge_fenster.oeffne(spiel, kanon)
	await _bild(ordner, "spiel-25-erfolge")
	erfolge_fenster.schliesse()
	auftraege_fenster.oeffne(spiel, kanon)
	await _bild(ordner, "spiel-26-auftraege")
	auftraege_fenster.schliesse()
	# Bauen auf eigenem Grund (AP48): Baulücke gekauft, Autohaus begonnen
	spiel.kasse_cent += 50000000
	bau_fenster.oeffne(spiel, kanon)
	_auf_fenster_befehl({"art": "grundstueck", "grundstueck": "bauluecke_grauthal", "aktion": "kaufen"}, bau_fenster)
	await _bild(ordner, "spiel-27-bauen")
	_auf_fenster_befehl({"art": "standort_bauen", "grundstueck": "bauluecke_grauthal", "typ": "autohaus"}, bau_fenster)
	await _bild(ordner, "spiel-28-bauen-laeuft")
	bau_fenster.schliesse()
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
