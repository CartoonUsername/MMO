extends Node3D
## Region Grauthal als befahrbare Welt (Inhaberentscheidung F2/F3 vom 2026-11-29).
## Die Autos kommen aus dem Spielstand (platz_1) mit ihrem Zustand; ohne Spielstand die vier geerbten Wagen.
## Fahren aendert keinen Spielstand. Esc fuehrt zurueck zur Spielszene.
## Bildmodus: --welt-bilder <ordner> spielt eine kurze Fahrt und speichert Bilder (Pruefung ohne Mensch).

var bauer: WeltBauer
var standorte: StandortBauer  ## Zweigbetriebe und eigene Standorte in der Welt (AP49)
var autos: Array = []
var aktiv: FahrbaresAuto
var kamera: Camera3D
var kamera_art := 0            ## 0 hinten, 1 nah, 2 hoch
var karte_an := false
var markierung: MeshInstance3D
var hud: FahrHud               ## AP172: Anzeige beim Fahren und Gehen
var spuerbar: Array = []
const SPUERBAR_KURZ := {"welt.spuerbar_bremsen.hinweis": "welt.spuerbar_bremsen_kurz.zeile",
	"welt.spuerbar_fahrwerk.hinweis": "welt.spuerbar_fahrwerk_kurz.zeile",
	"welt.spuerbar_getriebe.hinweis": "welt.spuerbar_getriebe_kurz.zeile",
	"welt.spuerbar_motor.hinweis": "welt.spuerbar_motor_kurz.zeile",
	"welt.spuerbar_reifen.hinweis": "welt.spuerbar_reifen_kurz.zeile"}
const MELDUNG_S := 7.0     ## so lange steht eine Meldung unter der Leiste
const ZIEL_NAH_M := 60     ## ab hier sagt die Leiste, dass man im Lichtkegel halten soll
var _meldung_text := ""
var _meldung_s := 0.0
var _feierabend_gemeldet := false
var _hud_takt := 0.0
var umwelt: Environment
var verkehr: Verkehr
var _hund_saetze := 0              ## AP109: abwechselnd die beiden Saetze der Hundehalter
const HUND_NAH_M := 2.2
var probe_liste: ProbefahrtListe      ## nur waehrend einer Probefahrt (ProbefahrtAuftrag)
var spiel: KernSpiel                 ## Stand aus platz_1 (oder Vorschau); Ortsaktionen wirken darauf und speichern
var spiel_aus_stand := false
var ortsaktionen: Array = []         ## je Ort: {ort, aktion, einfahrt: Vector3}
var ort_panel: PanelContainer
var ort_inhalt: VBoxContainer
var ort_aktuell := ""                ## Ort, an dem das Feld gerade offen ist
var ort_meldung := ""
var ort_bericht: Array = []          ## zuletzt gelesener Marktbericht am aktuellen Ort
var _ort_takt := 0.0
var _fahrsekunden := 0.0              ## gefahrene Zeit seit dem letzten Abgleich mit der Tagesuhr (1 s = 1 Spielminute)
var _requisit_ort := Vector3.INF  ## AP129: Lage des ersten Reifenstapels (fuer die Nahkamera der Bildlaeufe)
var _baum_ort := Vector3.INF  ## AP129c: Lage des ersten Probebaums (Nahkamera der Bildlaeufe)
var _uhr_fest := -1.0  ## AP125: bei --uhr zeigt das HUD dieselbe Zeit wie das Licht
var _rempler_s := 0.0          ## so lange steht die Meldung "angefahren" im Bild
var kamera_fest := false        ## Bildmodus: Kamera steht still, folgt nicht dem Auto
## Spielfigur und Ziel (AP21/AP22): das eigene Auto aus dem Charakter-Editor, ein Fahrziel mit Lichtsaeule.
var anreise := false            ## erste Fahrt zum Hof Dornegg; Ankunft startet das Spiel
var privat: FahrbaresAuto       ## das eigene Auto der Spielfigur (gehoert nicht zum Hof)
var ziel_pos := Vector3.INF
var ziel_name := ""
var ziel_art := ""              ## "hof" (Anreise) oder "verkaeufer" (AP22)
var _ziel_saeule: Node3D
var _start_hinweis_s := 0.0
var _bild_angebot := ""
var _fahrt_gesamt_s := 0.0
var figur: ZuFuss              ## AP25: die Spielfigur zu Fuss (null = sitzt im Auto aktiv)
const EINSTEIG_ABSTAND_M := 3.5      ## gefahrene Sekunden seit Betreten der Welt (1 s = 1 Spielminute)
const ANREISE_ABSTAND_M := 600.0
const ZIEL_RADIUS_M := 12.0


func _ready() -> void:
	_umgebung()
	klang = Klangwelt.new()  # Ton der Welt (AP81)
	add_child(klang)
	bauer = WeltBauer.new()
	bauer.name = "Welt"
	add_child(bauer)
	bauer.baue(Daten.k("weltkarte"), Daten.k("welt"), T.sprache)
	var glocken_orte: Array = []  # AP102: Glocken an Kirche und Rathaus, Moewen am Hafenbecken
	for art in ["kirche", "rathaus"]:
		if bauer.wahrzeichen_lagen.has(art):
			var wm: Vector2 = bauer.wahrzeichen_lagen[art][0]
			glocken_orte.append(Vector3(wm.x, 0, wm.y))
	var hafen_mitte: Variant = null
	for wa in bauer.karte["wasser"]:
		if wa["id"] == "hafenbecken" and wa.has("polygon"):
			var summe := Vector2.ZERO
			for q in wa["polygon"]:
				summe += Vector2(q[0], q[1])
			summe /= float((wa["polygon"] as Array).size())
			hafen_mitte = Vector3(summe.x, 0, summe.y)
	klang.orte_setzen(bauer, glocken_orte, hafen_mitte)
	if _argument("--anreise-bilder") != "":
		Startwahl.setze("neu")
		Startwahl.charakter = {"vorname": "Ada", "nachname": "Dornegg", "anrede": "keine",  # text-ok: Testname
			"aussehen": {"haut": 1, "haar": 2, "kleidung": 0}, "herkunft": "werkstatt", "startauto": "mittelklasse",
			"lack": "dunkelblau"}
		Startwahl.anreise = true
	anreise = Startwahl.anreise
	if _argument("--probefahrt-bilder") != "":
		_probefahrt_vorbereiten_fuer_bilder()
	_autos()
	if ProbefahrtAuftrag.laeuft():
		_probefahrt_auto()
	_verkehr()
	_ortsaktionen_bauen()
	kamera = Camera3D.new()
	kamera.far = 12000.0  # AP163: von einer Kartenecke bis zur hinteren Bergkette sind es knapp 12 km
	add_child(kamera)
	kamera.make_current()
	markierung = MeshInstance3D.new()
	var kegel := CylinderMesh.new()
	kegel.top_radius = 30.0
	kegel.bottom_radius = 0.0
	kegel.height = 60.0
	markierung.mesh = kegel
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.25, 0.2)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	markierung.material_override = mat
	markierung.visible = false
	add_child(markierung)
	_hud()
	_kamera_setzen(true)
	_wetter_setzen(_argument("--wetter"))
	var uhr := _argument("--uhr")  # Bildlauf zu einer Tageszeit, z. B. --uhr 1110 fuer 18:30 (AP71)
	if uhr != "":
		Licht.tageszeit(float(uhr))
		_uhr_fest = float(uhr)
		_licht_minute = INF  # feste Tageszeit: die Spieluhr ueberschreibt das Licht nicht
	var bilder := _argument("--welt-bilder")
	if bilder != "":
		_mache_bilder.call_deferred(bilder)
	var orte_bilder := _argument("--orte-bilder")
	if orte_bilder != "":
		_mache_orte_bilder.call_deferred(orte_bilder)
	var standort_bilder := _argument("--standort-bilder")
	if standort_bilder != "":
		_mache_standort_bilder.call_deferred(standort_bilder)
	var probe_bilder := _argument("--probefahrt-bilder")
	if probe_bilder != "":
		_mache_probefahrt_bilder.call_deferred(probe_bilder)
	if _argument("--verkaeufer-bilder") != "":
		# Vorschau-Spiel mit Spielfigur; Ziel ist das erste Angebot ausser Onlineauktion und Inzahlungnahme
		spiel.befehl({"art": "spielfigur", "vorname": "Ada", "nachname": "Dornegg", "anrede": "keine",  # text-ok: Testname
			"aussehen": {"haut": 1, "haar": 2, "kleidung": 0}, "herkunft": "werkstatt", "startauto": "kleinwagen"})
		for a in spiel.angebote:
			if not BoerseFenster.vor_ort(a):
				_bild_angebot = a["id"]
				break
		Ortsbesuch.verkaeufer = _bild_angebot
		_mache_verkaeufer_bilder.call_deferred(_argument("--verkaeufer-bilder"))
	if _argument("--lauf-bilder") != "":
		_mache_lauf_bilder.call_deferred(_argument("--lauf-bilder"))
	if Ortsbesuch.verkaeufer != "" and not anreise:
		_verkaeufer_ziel()
	if anreise:
		_ziel_setzen(_hof_einfahrt(), _name_aus("orte", "hof_dornegg"), "hof")
		_start_hinweis_s = 14.0
		var anreise_bilder := _argument("--anreise-bilder")
		if anreise_bilder != "":
			_mache_anreise_bilder.call_deferred(anreise_bilder)


func _argument(name: String) -> String:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i] == name and i + 1 < a.size():
			return a[i + 1]
	return ""


## Wetter und Jahreszeit (AP79, Kap. 05 §4.3; Vorschlag Claude 2026-12-02): aus Monat und Spieltag, fest je Tag, nur
## Optik. Herbst Sept. bis Nov., Schnee Dez. bis Feb., Regen mit einer Wahrscheinlichkeit je Jahreszeit. Bildlauf:
## --wetter regen|schnee|herbst|klar.
const HERBST_JE_MONAT := {9: 0.3, 10: 0.8, 11: 0.6}
const SCHNEE_JE_MONAT := {12: 0.55, 1: 0.9, 2: 0.6}
const REGEN_WAHRSCHEINLICHKEIT := {"herbst": 35, "winter": 20, "sonst": 18}
var regen_partikel: CPUParticles3D
var schnee_partikel: CPUParticles3D


func _wetter_setzen(erzwungen: String = "") -> void:
	var monat := 6
	var tag_nr := 1
	if spiel != null:
		monat = int(KernBewertung.tag_aus_markttag(spiel.markttag, spiel.modell)["monat"])
		tag_nr = spiel.spieltag()
	Licht.monat = monat  # Runde 14: Hafenfest im Juni, Innungsstand im Januar (Ortsleben, Menschen)
	Licht.wochentag = posmod(tag_nr - 1, 7)  # Spieltag 1 = Montag (Vorschlag Claude): Markttage, Arbeitstage
	var herbst: float = HERBST_JE_MONAT.get(monat, 0.0)
	var schnee: float = SCHNEE_JE_MONAT.get(monat, 0.0)
	var art := "herbst" if herbst > 0.0 else ("winter" if schnee > 0.0 else "sonst")
	var regen := 1.0 if absi(hash("wetter-%d" % tag_nr)) % 100 < int(REGEN_WAHRSCHEINLICHKEIT[art]) and schnee < 0.5 else 0.0  # text-ok: Hash-Schluessel
	match erzwungen:
		"regen":
			regen = 1.0
			schnee = 0.0
		"schnee":
			regen = 0.0
			schnee = 0.9
			herbst = 0.0
		"herbst":
			herbst = 0.8
			schnee = 0.0
		"klar":
			regen = 0.0
			schnee = 0.0
			herbst = 0.0
	Licht.wetter(regen, schnee, herbst)
	for r in get_tree().get_nodes_in_group("rauch"):  # Schornsteine rauchen bei Kaelte (AP80)
		(r as CPUParticles3D).emitting = schnee > 0.3 or herbst > 0.7
	for b in get_tree().get_nodes_in_group("brunnen"):  # Brunnen im Winter abgestellt (AP86)
		(b as CPUParticles3D).emitting = schnee < 0.3
	for k in bauer.saison_knoten:  # Blumenkaesten sind im Winter abgeraeumt (AP108)
		(k as Node3D).visible = schnee <= 0.0
	_standzeit_spuren(herbst, schnee)
	if regen > 0.5 and kamera != null and regen_partikel == null:
		regen_partikel = _regen_partikel()
		kamera.add_child(regen_partikel)
	if schnee > 0.5 and kamera != null and schnee_partikel == null:  # Schneefall (AP97)
		schnee_partikel = _schnee_partikel()
		kamera.add_child(schnee_partikel)
	for n in get_tree().get_nodes_in_group("winter"):  # Schneehaufen am Bordstein (AP97)
		(n as Node3D).visible = schnee > 0.4
	for n in get_tree().get_nodes_in_group("sommer"):  # Boote und Strandschirme nicht im Winter
		(n as Node3D).visible = schnee < 0.4


## Standzeit sichtbar (Kap. 05 §4.3 "der beste Gag ist kostenlos"; AP82): Hofautos, die lange stehen, tragen im Herbst
## Laub und im Winter Schnee auf Dach und Haube. Ab 20 Markttagen, mehr Standzeit = dichter. Nur Optik.
const STANDZEIT_SPUR_AB := 20


func _standzeit_spuren(herbst: float, schnee: float) -> void:
	if spiel == null or (herbst < 0.3 and schnee < 0.3):
		return
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	for a in autos:
		var auto := a as FahrbaresAuto
		if auto == null or auto == aktiv or auto.fid == "" or auto.has_node("Standzeit"):
			continue
		var posten: Dictionary = {}
		for p in spiel.bestand:
			if p["id"] == auto.fid:
				posten = p
		if posten.is_empty() or not posten.has("eingang_markttag"):
			continue
		var tage := spiel.markttag - int(posten["eingang_markttag"])
		if tage < STANDZEIT_SPUR_AB:
			continue
		var typ: Dictionary = typen.get(posten["fahrzeug"]["segment"], {})
		if typ.is_empty():
			continue
		var dichte := clampf(float(tage - STANDZEIT_SPUR_AB) / 60.0 + 0.3, 0.3, 1.0)
		var auf := Callable()
		if auto.netz != null:  # AP147: Laub und Schnee liegen auf dem Meshy-Netz
			auf = func(x: float, z: float) -> float: return MeshyAuto.oberkante(auto.netz, x, z)
		var spur := FahrzeugModell.standzeit_spur(typ, schnee >= 0.3, dichte, hash(auto.fid), auf)
		spur.name = "Standzeit"  # text-ok: Knotenname
		spur.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * spur.transform  # Modell im Auto um 180 Grad
		auto.add_child(spur)


## Regen als Partikel an der Kamera: duenne Striche in einem Kasten vor und um die Kamera.
func _regen_partikel() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 1800
	p.lifetime = 0.9
	p.preprocess = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(22, 3, 22)
	p.position = Vector3(0, 9, -8)
	p.direction = Vector3(0.08, -1, 0)
	p.spread = 3.0
	p.initial_velocity_min = 18.0
	p.initial_velocity_max = 22.0
	p.gravity = Vector3(0, -9.8, 0)
	p.local_coords = false
	var strich := BoxMesh.new()
	strich.size = Vector3(0.012, 0.55, 0.012)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.80, 0.88, 0.45)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	strich.material = m
	p.mesh = strich
	return p


## Schneefall (AP97): langsame, leicht taumelnde Flocken in einem Kasten um die Kamera.
func _schnee_partikel() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 2200
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(24, 4, 24)
	p.position = Vector3(0, 9, -6)
	p.direction = Vector3(0.15, -1, 0.05)
	p.spread = 18.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 1.8
	p.gravity = Vector3(0.1, -0.5, 0)
	p.local_coords = false
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	var flocke := SphereMesh.new()
	flocke.radius = 0.025
	flocke.height = 0.05
	flocke.radial_segments = 4
	flocke.rings = 2
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.96, 0.97, 1.0, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flocke.material = m
	p.mesh = flocke
	return p


func _umgebung() -> void:
	umwelt = Licht.baue(self)


# ------------------------------------------------------------------ Autos
func _autos() -> void:
	var quests := Daten.k("quests")
	var modell := Daten.k("preismodell")
	spiel = null
	if not anreise and Spielstand.aktuell("platz_1") != "":
		var r := Spielstand.laden("platz_1", modell, Daten.k("kanon"), quests, Daten.k("verhandlung"))
		if r["ok"]:
			spiel = r["spiel"]
			spiel_aus_stand = true
			spiel.konfig.merge(KernSpiel.SPIELMODUS, true)  # aeltere Staende wie in der Spielszene auf den Spielmodus heben
	if spiel == null:
		spiel = KernSpiel.new("anreise" if anreise else "welt-vorschau", modell, Daten.k("kanon"), KernSpiel.SPIELMODUS, quests, Daten.k("verhandlung"))
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	var farben: Array = Daten.fahrzeuge.get("lackfarben", {}).keys()
	var hof: HofBauer = bauer.get_node("HofDornegg")
	# Der Hof zeigt den Ausbaustand des Spiels (AP27): nur Gebautes, Baustellen mit Bauzaun und Kran
	if spiel.konfig.get("ausbau", false):
		hof.neu_bauen(spiel.ausbau.duplicate(true))
	_grundstueck_schilder()
	standorte = StandortBauer.new()  # Zweigbetriebe und eigene Standorte in der Welt (AP49)
	standorte.bauer = bauer
	add_child(standorte)
	standorte.zeige(spiel)
	var plaetze: Array = hof.platz_positionen.keys()
	plaetze.sort()
	var i := 0
	var im_zweig := {}  # je Zweigbetrieb, wie viele Autos dort schon stehen (AP29)
	# erst die Autos vom Hof, dann die aus den Zweigbetrieben: das erste Auto ist das fahrbereite vor dem Hof
	var reihe: Array = spiel.bestand.filter(func(x): return not x.has("standort")) \
		+ spiel.bestand.filter(func(x): return x.has("standort"))
	for p in reihe:
		var f: Dictionary = p["fahrzeug"]
		# AP113/AP114: Markengesicht nach Baujahr und Zustand aus dem Regelkern (Lack, Karosserie, Reifen, Alter, Standzeit)
		var bild := FahrzeugZustand.bild(f, str(p["id"]), spiel.markttag - int(p.get("eingang_markttag", spiel.markttag)))
		var typ: Dictionary = bild[0]
		if typ.is_empty():
			continue
		var farbe: Color = Daten.farbe(str(farben[hash(p["id"]) % farben.size()])) if not farben.is_empty() else Color(0.6, 0.6, 0.62)
		var name := _fahrzeugname(p, spiel)
		var auto := FahrbaresAuto.erzeuge(typ, farbe, f["zustand"], name, p["id"], bild[1])
		add_child(auto)
		if p.has("standort"):
			var j: int = im_zweig.get(p["standort"], 0)
			im_zweig[p["standort"]] = j + 1
			auto.setze(_zweig_stellplatz(p["standort"], j))
			auto.handbremse = true
			auto.hinweis.connect(_auf_hinweis)
			autos.append(auto)
			continue
		if i < plaetze.size():
			var info: Dictionary = hof.platz_positionen[plaetze[i]]
			var lokal: Vector3 = info["pos"]
			var drehung := deg_to_rad(float(info["drehung"]) + 180.0)
			auto.setze(Transform3D(hof.global_transform.basis * Basis(Vector3.UP, drehung),
				hof.global_transform * lokal + Vector3(0, 0.3, 0)))
			# Preisschild hinter der Scheibe (AP68); das Modell im FahrbarenAuto ist um 180 Grad gedreht
			var schild := FahrzeugModell.preisschild(typ)
			if auto.netz != null:
				schild.transform = auto.schild_lage
			schild.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * schild.transform
			auto.add_child(schild)
		auto.handbremse = true
		auto.hinweis.connect(_auf_hinweis)
		autos.append(auto)
		i += 1
	_hof_statisten(hof, autos)
	_hof_requisiten(autos)
	if _privatauto():
		return
	if autos.is_empty():
		return
	aktiv = autos[0]
	# Das erste Auto steht fahrbereit auf der Walbeker Strasse vor dem Hof, Blick nach Osten zur Stadt
	var start: Vector3 = bauer.ort_positionen["hof_dornegg"]
	aktiv.setze(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(start.x, 0.6, 3.5)))
	aktiv.handbremse = false


## Stellplatz Nummer j vor einem Zweigbetrieb (AP29): eine Reihe quer zur Strasse zwischen Fahrbahn und Haus.
func _zweig_stellplatz(sid: String, j: int) -> Transform3D:
	if sid.begins_with("eigen_") and bauer.grundstueck_lagen.has(sid.substr(6)):
		# Eigener Standort (AP49): Reihen auf dem Grundstueck vor dem Gebaeude, Front zur Strasse
		var lage: Dictionary = bauer.grundstueck_lagen[sid.substr(6)]
		var basis := Basis(Vector3.UP, float(lage["winkel"]))
		var g: Vector2 = lage["groesse"]
		var spalten := maxi(1, int(g.x / 3.0) - 1)
		var q := Vector3(-g.x * 0.5 + 2.5 + (j % spalten) * 3.0, 0.6, -g.y * 0.5 + 4.0 + (j / spalten) * 6.0)
		return Transform3D(basis * Basis(Vector3.UP, PI), lage["mitte"] + basis * q)
	var o: Dictionary = {}
	for x in bauer.karte["orte"]:
		if x["id"] == sid:
			o = x
	var s: Dictionary = {}
	for x in bauer.karte["strassen"]:
		if x["id"] == o.get("strasse", ""):
			s = x
	if s.is_empty() or not bauer.ort_positionen.has(sid):
		return Transform3D(Basis(), Vector3(0, 0.6, 0))
	var lage := WeltBauer.punkt_auf_linie(s["linie"], float(o["t"]))
	var p: Vector2 = lage[0]
	var r: Vector2 = lage[1]
	var mitte: Vector3 = bauer.ort_positionen[sid]
	var zum_haus := (Vector2(mitte.x, mitte.z) - p).normalized()
	var spalte := (j % 6) - 2.5
	var zeile := j / 6
	var q := p + zum_haus * (float(s["breite"]) * 0.5 + 4.5 + zeile * 6.0) + r * spalte * 3.0
	return Transform3D(Basis(Vector3.UP, atan2(zum_haus.x, zum_haus.y)), Vector3(q.x, 0.6, q.y))


## Das eigene Auto der Spielfigur (AP21): bei der Anreise rund 600 m vor dem Hof, sonst vor dem Hoftor. Die Autos
## des Hofs bleiben auf ihren Plaetzen (Tab wechselt zu ihnen). Ohne Spielfigur (alter Stand): false.
func _privatauto() -> bool:
	var figur: Dictionary = Startwahl.charakter if anreise else (spiel.charakter if spiel.charakter != null else {})
	var typ: Dictionary = Daten.fahrzeuge.get("typen", {}).get(str(figur.get("startauto", "")), {})
	if figur.is_empty() or typ.is_empty():
		return false
	privat = FahrbaresAuto.erzeuge(typ, Daten.farbe(str(figur.get("lack", "silber"))), {}, T.t("welt.eigenes_auto.zeile"), "")
	add_child(privat)
	privat.hinweis.connect(_auf_hinweis)
	autos.push_front(privat)
	aktiv = privat
	if anreise:
		privat.setze(_anreise_start())
	else:
		var start: Vector3 = bauer.ort_positionen["hof_dornegg"]
		privat.setze(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(start.x, 0.6, 3.5)))
	privat.handbremse = false
	return true


## Ein Punkt auf einer Strasse, moeglichst ANREISE_ABSTAND_M vom Hof, Blick Richtung Hof.
func _anreise_start() -> Transform3D:
	var hof := _hof_einfahrt()
	var bester: Array = []
	var fehler_best := INF
	for s in bauer.handstrassen():
		if s.get("platz", false):
			continue
		for i in 21:
			var lage := WeltBauer.punkt_auf_linie(s["linie"], i / 20.0)
			var p: Vector2 = lage[0]
			var fehler := absf(p.distance_to(Vector2(hof.x, hof.z)) - ANREISE_ABSTAND_M)
			if fehler < fehler_best:
				fehler_best = fehler
				bester = [p, lage[1], float(s["breite"])]
	var p: Vector2 = bester[0]
	var r: Vector2 = bester[1]
	if r.dot(Vector2(hof.x, hof.z) - p) < 0.0:
		r = -r
	var rechts := Vector2(-r.y, r.x) * clampf(float(bester[2]) * 0.25, 1.5, 3.2)
	return Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), Vector3(p.x + rechts.x, 0.6, p.y + rechts.y))


func _hof_einfahrt() -> Vector3:
	var hof: Vector3 = bauer.ort_positionen["hof_dornegg"]
	return Vector3(hof.x, 0.0, 3.5)


## AP128: Kunden und Mechaniker am Hof, geriggte Figuren (Statist). Je Auto am Hof hoechstens eine Figur neben der
## Fahrerseite; Art und Pose folgen aus der Auto-ID, damit der Hof bei jedem Besuch gleich aussieht.
func _hof_statisten(hof: Node3D, hofautos: Array) -> void:
	var n := 0
	for a in hofautos:
		var auto := a as FahrbaresAuto
		if auto == null or auto.get_parent() == null or n >= 5 or (auto.global_position - hof.global_position).length() > 60.0:
			continue
		var h := hash(auto.fid + "statist") >> 4  # Bits verschieben: die Hashes aufeinanderfolgender IDs unterscheiden sich um Vielfache von 3
		if h % 3 == 0 and n > 0:
			continue
		var art := 1 + h % (Statist.ARTEN.size() - 1)
		var person := Statist.baue(art, Statist.KLIPP_STEHEN, float(h % 100) / 10.0)  # AP148: niemand geht auf der Stelle
		var lage := auto.global_transform
		var boden := Vector3(lage.origin.x, hof.global_position.y, lage.origin.z)
		person.position = boden + lage.basis.x.normalized() * (float(auto.typ.get("breite", 1.8)) * 0.5 + 0.9) \
			+ lage.basis.z.normalized() * (float(h % 5) * 0.5 - 1.0)
		person.rotation.y = atan2(-lage.basis.x.x, -lage.basis.x.z) + (float(h % 9) - 4.0) * 0.12
		add_child(person)
		n += 1


## AP129: Reifenstapel (Meshy, Asset requisit_reifenstapel_meshy) am Ende der Autoreihe; Probeteil, drei Stapel in leichter Streuung.
func _hof_requisiten(hofautos: Array) -> void:
	var hofreihe: Array = hofautos.filter(func(x): return x is FahrbaresAuto and x.get_parent() != null)
	if hofreihe.is_empty():
		return
	var ende: Vector3 = (hofreihe[hofreihe.size() - 1] as Node3D).global_position
	for i in 3:
		var stapel := Requisit3D.baue("res://assets/meshy/reifenstapel.glb", 0.8)
		stapel.position = Vector3(ende.x - 3.6 - float(i) * 0.15, ende.y - 0.3, ende.z + float(i) * 0.75)
		stapel.rotation.y = float(i) * 1.9
		stapel.name = "Reifenstapel_%d" % i  # text-ok: Knotenname
		add_child(stapel)
		_requisit_ort = Vector3(ende.x - 5.0, ende.y - 0.3, ende.z + 1.0)
	# AP129: Werkstattecke neben den Reifenstapeln (Meshy: werkzeugwagen, oelfass, muelltonne, kuebelpflanze)
	for t in [["werkzeugwagen", 1.0, Vector3(-6.2, 0, 0.2), 0.0], ["oelfass", 0.9, Vector3(-7.0, 0, 1.4), 0.0],
			["oelfass", 0.9, Vector3(-7.5, 0, 0.9), 1.0], ["muelltonne", 1.1, Vector3(-6.0, 0, 3.0), 3.0],
			["kuebelpflanze", 1.3, Vector3(-1.6, 0, 3.2), 0.0]]:
		if not ResourceLoader.exists("res://assets/meshy/%s.glb" % t[0]):
			continue
		var teil := Requisit3D.baue("res://assets/meshy/%s.glb" % t[0], float(t[1]))
		teil.position = Vector3(ende.x, ende.y - 0.3, ende.z) + (t[2] as Vector3)
		teil.rotation.y = float(t[3])
		teil.name = "Hof_%s" % t[0]  # text-ok: Knotenname
		add_child(teil)
	for i in 2:  # zwei Baeume hinter der Reihe (AP129c, seit AP149 aus Blattwerk), Hoehe 7 m
		var baum := MeshInstance3D.new()
		baum.mesh = Laubwerk.baue("rund", 0, 7.0, 3.0, 40 + i)
		baum.position = Vector3(ende.x - 9.0 + float(i) * 6.5, ende.y - 0.3, ende.z + 4.0 + float(i) * 1.5)
		baum.rotation.y = float(i) * 2.3
		baum.name = "Probebaum_%d" % i  # text-ok: Knotenname
		add_child(baum)
		_baum_ort = baum.position if i == 0 else _baum_ort


## Fahrziel mit Lichtsaeule (weit sichtbar) und Ring am Boden; das HUD zeigt die Entfernung.
func _ziel_setzen(pos: Vector3, name: String, art: String) -> void:
	ziel_pos = pos
	ziel_name = name
	ziel_art = art
	if _ziel_saeule != null:
		_ziel_saeule.queue_free()
	_ziel_saeule = Node3D.new()
	_ziel_saeule.position = pos
	var saeule := MeshInstance3D.new()
	var zyl := CylinderMesh.new()
	zyl.top_radius = 1.2
	zyl.bottom_radius = 1.2
	zyl.height = 80.0
	saeule.mesh = zyl
	saeule.position.y = 40.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.82, 0.25, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	saeule.material_override = mat
	saeule.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ziel_saeule.add_child(saeule)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = ZIEL_RADIUS_M - 1.2
	torus.outer_radius = ZIEL_RADIUS_M
	torus.rings = 40  # AP134: Standard 64 x 32 = 4.096 Dreiecke je Ring
	torus.ring_segments = 4
	ring.mesh = torus
	ring.position.y = 0.05
	ring.scale = Vector3(1, 0.05, 1)
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(1.0, 0.82, 0.25)
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = rm
	_ziel_saeule.add_child(ring)
	add_child(_ziel_saeule)


## Wer gerade gesteuert wird: die Figur zu Fuss oder das aktive Auto (AP25).
func spieler() -> Node3D:
	return figur if figur != null else aktiv


func spieler_tempo() -> float:
	if figur != null:
		return figur.tempo_kmh()
	return aktiv.tempo_kmh() if aktiv != null else 0.0


func ziel_entfernung() -> float:
	if ziel_pos == Vector3.INF or spieler() == null:
		return INF
	return Vector2(spieler().global_position.x, spieler().global_position.z).distance_to(Vector2(ziel_pos.x, ziel_pos.z))


func _ziel_pruefen() -> void:
	if ziel_pos == Vector3.INF or aktiv == null:
		return
	if ziel_entfernung() < ZIEL_RADIUS_M and spieler_tempo() < 8.0:
		_ziel_erreicht()


## AP22: Das Auto des Verkaeufers steht an seiner Strasse (wie bei der Probefahrt), daneben der Verkaeufer.
func _verkaeufer_ziel() -> void:
	var a: Variant = KernSpiel._suche(spiel.angebote, Ortsbesuch.verkaeufer)
	if a == null:
		Ortsbesuch.leeren()
		return
	var f: Dictionary = a["fahrzeug"]
	var lage := _verkaeufer_lage(a["id"], str(f.get("einkaufsquelle", "")))
	var bild := FahrzeugZustand.bild(f, str(a["id"]))  # AP114: der Zustand ist schon beim Verkaeufer zu sehen
	var typ: Dictionary = bild[0]
	if not typ.is_empty():
		var farben: Array = Daten.fahrzeuge.get("lackfarben", {}).keys()
		var farbe: Color = Daten.farbe(str(farben[hash(a["id"]) % farben.size()])) if not farben.is_empty() else Color(0.6, 0.6, 0.62)
		var wagen := FahrbaresAuto.erzeuge(typ, farbe, f["zustand"], "", a["id"], bild[1])
		add_child(wagen)
		wagen.setze(lage)
		wagen.handbremse = true
	var person := Statist.baue(Statist.ANZUG)  # AP128: geriggte Figur im Anzug statt Boxfigur
	person.position = lage * Vector3(2.4, -0.6, 0)
	person.rotation.y = lage.basis.get_euler().y + PI * 0.5
	add_child(person)
	_ziel_setzen(lage.origin * Vector3(1, 0, 1), T.t("welt.verkaeufer.zeile"), "verkaeufer")


func _ziel_erreicht() -> void:
	var art := ziel_art
	ziel_pos = Vector3.INF
	if art == "verkaeufer":
		_fahrzeit_buchen()
		var aid := Ortsbesuch.verkaeufer
		var r := spiel.befehl({"art": "angebot_besuchen", "angebot": aid, "wegzeit_minuten": int(_fahrt_gesamt_s)})
		if spiel_aus_stand:
			Spielstand.speichern(spiel, "platz_1", Daten.k("preismodell"), Daten.k("kanon"), Daten.k("quests"),
				Daten.k("verhandlung"), Spielstand.WURZEL, FileAccess.get_sha256("res://daten/kern/manifest.json"))
		Ortsbesuch.leeren()
		Ortsbesuch.zurueck_boerse = aid if r.get("ok", false) else ""
		if _argument("--verkaeufer-bilder") != "":
			print("VERKAEUFER-ANGEKOMMEN ok=%s" % str(r.get("ok", false)))
			return
		get_tree().change_scene_to_file("res://szenen/spiel.tscn")
		return
	if art == "hof":
		# Ankunft: das Spiel beginnt (Startwahl traegt "neu" und die Spielfigur weiter)
		Startwahl.anreise = false
		if _argument("--anreise-bilder") != "":
			print("ANREISE-ANGEKOMMEN")
			return
		get_tree().change_scene_to_file("res://szenen/spiel.tscn")


## Probefahrt (Inhaberwunsch 2026-11-30): das Auto des Verkaeufers steht an einer Strasse der Region (fest je
## Angebot), die eigenen Autos bleiben auf dem Hof. Gefahren wird nur dieses Auto; Esc beendet die Fahrt.
func _probefahrt_auto() -> void:
	var f: Dictionary = ProbefahrtAuftrag.fahrzeug
	var bild := FahrzeugZustand.bild(f, ProbefahrtAuftrag.angebot)  # AP114
	var typ: Dictionary = bild[0]
	if typ.is_empty():
		ProbefahrtAuftrag.leeren()
		return
	var farben: Array = Daten.fahrzeuge.get("lackfarben", {}).keys()
	var farbe: Color = Daten.farbe(str(farben[hash(ProbefahrtAuftrag.angebot) % farben.size()])) if not farben.is_empty() else Color(0.6, 0.6, 0.62)
	var auto := FahrbaresAuto.erzeuge(typ, farbe, f["zustand"], ProbefahrtAuftrag.titel, ProbefahrtAuftrag.angebot, bild[1])
	add_child(auto)
	auto.hinweis.connect(_auf_hinweis)
	for a in autos:
		a.handbremse = true
	autos.append(auto)
	aktiv = auto
	aktiv.setze(_verkaeufer_lage(ProbefahrtAuftrag.angebot, str(f.get("einkaufsquelle", ""))))
	probe_liste = ProbefahrtListe.new()


func _verkaeufer_lage(aid: String, quelle: String) -> Transform3D:
	if quelle == "inzahlungnahme":
		var hof: Vector3 = bauer.ort_positionen["hof_dornegg"]
		return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(hof.x, 0.6, 3.5))
	var strassen: Array = []
	for s in bauer.karte["strassen"]:
		if float(s["breite"]) >= 8.0 and not s.get("platz", false) and not str(s["id"]).begins_with("verbindung_"):
			strassen.append(s)
	var s: Dictionary = strassen[hash(aid) % strassen.size()]
	var lage := WeltBauer.punkt_auf_linie(s["linie"], 0.35)
	var p: Vector2 = lage[0]
	var r: Vector2 = lage[1]
	var rechts := Vector2(-r.y, r.x) * clampf(float(s["breite"]) * 0.25, 1.5, 3.2)
	return Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), Vector3(p.x + rechts.x, 0.6, p.y + rechts.y))


# ------------------------------------------------------------------ Orte mit Spielwirkung (2026-11-30)
## Markierung an der Einfahrt jedes Ortes aus weltkarte.json -> ortsaktionen: ein leuchtender Ring auf der Strasse,
## darueber der Name der Handlung; in der Kartenansicht eine grosse Scheibe. Wer im Ring anhaelt, bekommt das Feld.
func _ortsaktionen_bauen() -> void:
	var cfg: Dictionary = bauer.karte.get("ortsaktionen", {})
	for e in cfg.get("orte", []):
		var o: Dictionary = {}
		for x in bauer.karte["orte"]:
			if x["id"] == e["ort"]:
				o = x
		if o.is_empty() or not o.has("strasse") or not bauer.ort_positionen.has(e["ort"]):
			continue
		var s: Dictionary = {}
		for x in bauer.karte["strassen"]:
			if x["id"] == o["strasse"]:
				s = x
		var lage := WeltBauer.punkt_auf_linie(s["linie"], float(o["t"]))
		var p: Vector2 = lage[0]
		var richtung: Vector2 = lage[1]
		var mitte: Vector3 = bauer.ort_positionen[e["ort"]]
		var zum_haus := (Vector2(mitte.x, mitte.z) - p).normalized()
		var ein := p + zum_haus * maxf(0.0, float(s["breite"]) * 0.5 - 2.0)
		var einfahrt := Vector3(ein.x, 0.08, ein.y)
		ortsaktionen.append({"ort": e["ort"], "aktion": e["aktion"], "einfahrt": einfahrt, "richtung": richtung})
		_ortsring(einfahrt, e["aktion"])
	# Grundstuecke der Immobilien-Engine (AP28): Ring an der Einfahrt jedes Grundstuecks
	for gid in bauer.grundstueck_lagen:
		var einfahrt: Vector3 = bauer.grundstueck_lagen[gid]["einfahrt"]
		ortsaktionen.append({"ort": gid, "aktion": "grundstueck", "einfahrt": einfahrt, "richtung": Vector2.ZERO})
		_ortsring(einfahrt, "grundstueck")
	_ortsringe_bauen()


var _ring_lagen: Array = []


## AP161: alle Ringe an den Einfahrten in einem MultiMesh, ein Zeichenaufruf statt einer je Ring.
func _ortsringe_bauen() -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 3.6
	torus.outer_radius = 4.2
	torus.rings = 32  # AP134
	torus.ring_segments = 4
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.78, 0.25)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.7, 0.2)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = torus
	mm.instance_count = _ring_lagen.size()
	for i in _ring_lagen.size():
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(1, 0.05, 1)), _ring_lagen[i]))
	var ringe := MultiMeshInstance3D.new()
	ringe.name = "Ortsringe"
	ringe.multimesh = mm
	ringe.material_override = mat
	ringe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # flach am Boden
	add_child(ringe)
	_ring_lagen.clear()


func _ortsring(einfahrt: Vector3, aktion: String) -> void:
	if true:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.78, 0.25)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.7, 0.2)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ring_lagen.append(einfahrt)
		var schild := Label3D.new()
		var aktion_name := "welt.aktion_%s.beschriftung" % aktion  # alle Handlungen: test_texte.gd
		schild.text = T.t("welt.ortsaktion_hinweis.zeile", {"aktion": T.t(aktion_name)})
		schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		schild.font_size = 48
		schild.outline_size = 10
		schild.modulate = Color(1.0, 0.85, 0.4)
		schild.position = einfahrt + Vector3(0, 3.2, 0)
		schild.visibility_range_end = 250.0
		add_child(schild)
		var scheibe := MeshInstance3D.new()
		var zyl := CylinderMesh.new()
		zyl.top_radius = 28.0 * bauer.kartenfaktor()
		zyl.bottom_radius = 28.0 * bauer.kartenfaktor()
		zyl.height = 2.0
		scheibe.mesh = zyl
		scheibe.material_override = mat
		scheibe.position = einfahrt + Vector3(0, 30, 0)
		scheibe.set_meta("nur_karte", true)
		scheibe.visible = false
		add_child(scheibe)
	_ort_feld_bauen()
	_autos_an_ihren_ort()


## Autos, die gerade in der Aufbereitung oder einer Fremdwerkstatt sind, stehen dort statt auf dem Hof.
func _autos_an_ihren_ort() -> void:
	if spiel == null:
		return
	var orte := {}
	for e in ortsaktionen:
		orte[e["ort"]] = e
	for auto in autos:
		var p: Variant = KernSpiel._suche(spiel.bestand, auto.fid)
		if p == null:
			continue
		var ort := ""
		if p.has("aufbereitung_auftrag"):
			ort = KernSpiel.AUFBEREITUNG_ORT
		for w in spiel.werkstatt:
			if w["fahrzeug"] == p["id"] and w.has("werkstatt"):
				ort = str(w["werkstatt"])
		if ort == "" or not orte.has(ort):
			continue
		var e: Dictionary = orte[ort]
		var r: Vector2 = e["richtung"]
		var stelle: Vector3 = e["einfahrt"] + Vector3(r.x, 0, r.y) * 9.0 + Vector3(0, 0.5, 0)
		auto.setze(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), stelle))
		auto.handbremse = true
		if auto == aktiv:
			for anderes in autos:
				var q: Variant = KernSpiel._suche(spiel.bestand, anderes.fid)
				if anderes != auto and q != null and spiel._blockiert(q) != "in_arbeit":
					aktiv = anderes
					aktiv.handbremse = false
					break


## Ein abgegebenes Auto verschwindet aus der Welt; gefahren wird das naechste.
func _auto_weg(auto: FahrbaresAuto) -> void:
	var i := autos.find(auto)
	autos.erase(auto)
	if autos.is_empty():
		aktiv = null
	else:
		aktiv = autos[i % autos.size()]
		aktiv.handbremse = false
	auto.queue_free()
	_kamera_setzen(true)


func _ort_feld_bauen() -> void:
	var ebene := CanvasLayer.new()
	ebene.layer = 5
	add_child(ebene)
	ort_panel = PanelContainer.new()
	ort_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	ort_panel.position = Vector2(-640, 110)
	ort_panel.custom_minimum_size = Vector2(600, 0)
	var stil := StyleBoxFlat.new()
	stil.bg_color = Color(0.07, 0.08, 0.1, 0.92)
	stil.border_color = Color(1.0, 0.78, 0.25)
	stil.set_border_width_all(2)
	stil.set_corner_radius_all(8)
	stil.set_content_margin_all(14)
	ort_panel.add_theme_stylebox_override("panel", stil)
	ort_inhalt = VBoxContainer.new()
	ort_inhalt.add_theme_constant_override("separation", 6)
	ort_panel.add_child(ort_inhalt)
	ort_panel.visible = false
	ebene.add_child(ort_panel)


## Welcher Ort ist gerade erreicht? Nur im Stand (unter 4 km/h), nicht auf der Probefahrt.
func _ort_hier() -> Dictionary:
	if aktiv == null or probe_liste != null or spieler_tempo() > 4.0 and figur == null:
		return {}
	var kreis := float(bauer.karte.get("ortsaktionen", {}).get("haltekreis_m", 22))
	for e in ortsaktionen:
		var d: Vector3 = spieler().global_position - e["einfahrt"]
		d.y = 0.0
		if d.length() <= kreis:
			return e
	return {}


func _ort_pruefen(delta: float) -> void:
	_ort_takt -= delta
	if _ort_takt > 0.0:
		return
	_ort_takt = 0.25
	var e := _ort_hier()
	var ort: String = e.get("ort", "")
	if ort != ort_aktuell:
		ort_aktuell = ort
		ort_meldung = ""
		ort_bericht = []
		_ort_feld_zeichnen()


func _ort_feld_zeichnen() -> void:
	for k in ort_inhalt.get_children():
		k.queue_free()
	ort_panel.visible = ort_aktuell != ""
	if ort_aktuell == "":
		return
	var e: Dictionary = {}
	for x in ortsaktionen:
		if x["ort"] == ort_aktuell:
			e = x
	var aktion_name := "welt.aktion_%s.beschriftung" % e["aktion"]
	var kopf := _label(18, Color(1.0, 0.85, 0.4))
	var ort_name := T.t(ImmobilienFenster.titel_schluessel(ort_aktuell)) if KernSpiel.GRUNDSTUECKE.has(ort_aktuell) \
		or KernSpiel.GRUNDSTUECKE_MARKT.has(ort_aktuell) \
		else (T.t(ZweigFenster.titel_schluessel(ort_aktuell)) if KernAusbauDaten.STANDORTE.has(ort_aktuell) else _name_aus("orte", ort_aktuell))
	kopf.text = T.t("welt.ortsaktion.titel", {"ort": ort_name, "aktion": T.t(aktion_name)})
	ort_inhalt.add_child(kopf)
	if not spiel_aus_stand:
		ort_inhalt.add_child(_zeile(T.t("welt.nur_vorschau.zeile")))
	# zu Fuss gibt es kein Auto, an dem eine Werkstatt etwas tun koennte (AP25)
	var p: Variant = KernSpiel._suche(spiel.bestand, aktiv.fid) if spiel != null and aktiv != null and figur == null else null
	if p != null and e["aktion"] in ["hu", "aufbereitung", "fremdwerkstatt", "gebrauchtteil", "export", "schrott"] \
			and spiel._blockiert(p) == "in_arbeit":
		ort_inhalt.add_child(_zeile(T.t("welt.auto_in_arbeit.zeile")))
		p = null
		e = {"aktion": ""}
	match e["aktion"]:
		"hu":
			if p == null:
				ort_inhalt.add_child(_zeile(T.t("welt.nicht_dein_auto.zeile")))
			elif not spiel.hu_faellig(p["fahrzeug"]):
				ort_inhalt.add_child(_zeile(T.t("welt.hu_nicht_faellig.zeile")))
			else:
				var nach := int(p.get("hu_nachpruefung_bis", -1)) >= spiel.markttag
				var cfg: Dictionary = spiel.modell["hu"]
				var kosten := T.eur(KernKalkulation.cent(float(cfg["nachpruefung_eur"] if nach else cfg["kosten_eur"])))
				_ort_knopf(T.t("welt.hu_nachpruefung.knopf" if nach else "welt.hu_vorfuehren.knopf", {"kosten": kosten}),
					{"art": "hu_vorfuehren", "fahrzeug": p["id"]})
		"aufbereitung":
			if p == null:
				ort_inhalt.add_child(_zeile(T.t("welt.nicht_dein_auto.zeile")))
			else:
				var cfg: Dictionary = spiel.modell["aufbereitung"]
				for umfang in ["basis", "standard", "premium"]:
					var kosten := KernKalkulation.cent(float(cfg["umfang"][umfang]["kosten_eur"]) * float(cfg["segment_kostenfaktor"][p["fahrzeug"]["segment"]]))
					var tage := maxi(1, (int(cfg["umfang"][umfang]["dauer_markttage"]) + spiel.faktor - 1) / spiel.faktor)
					var name := "welt.umfang_%s.option" % umfang  # alle Umfaenge: test_texte.gd
					_ort_knopf(T.t("welt.aufbereitung.knopf", {"umfang": T.t(name), "kosten": T.eur(kosten),
						"dauer": T.tn("welt.aufbereitung_dauer.zeile", tage)}), {"art": "aufbereiten", "fahrzeug": p["id"], "umfang": umfang})
		"auktion":
			if spiel == null or not spiel.kapitel.has(4):
				ort_inhalt.add_child(_zeile(T.t("welt.auktion_spaeter.zeile")))
			else:
				var kz := T.eur(KernKalkulation.cent(float(spiel.modell["nebenkosten"]["kurzzeitkennzeichen_eur"])))
				_ort_knopf(T.t("welt.auktion.knopf", {"kosten": kz}), {"art": "zur_auktion"})
				ort_inhalt.add_child(_zeile(T.t("welt.auktion_ersparnis.zeile",
					{"transport": T.eur(int(spiel.konfig["auktion_transport_cent"]))})))
		"fremdwerkstatt":
			if p == null:
				ort_inhalt.add_child(_zeile(T.t("welt.nicht_dein_auto.zeile")))
			else:
				var cfg: Dictionary = KernSpiel.FREMDWERKSTAETTEN[ort_aktuell]
				var etwas := false
				for bt in cfg["bauteile"]:
					if int(p["fahrzeug"]["zustand"].get(bt, 2)) <= int(cfg["ziel"]):
						continue
					etwas = true
					var a := spiel.fremdreparatur_angebot(p["id"], ort_aktuell, bt)
					var tage := (int(a["markttage"]) + spiel.faktor - 1) / spiel.faktor
					var dauer := T.t("welt.sofort.zeile") if int(a["markttage"]) == 0 else T.tn("welt.aufbereitung_dauer.zeile", tage)
					_ort_knopf(T.t("welt.fremdreparatur.knopf", {"bauteil": FensterBasis.bauteil_name(bt), "ziel": int(a["ziel"]),
						"kosten": T.eur(int(a["kosten_cent"])), "dauer": dauer}),
						{"art": "fremdreparatur", "fahrzeug": p["id"], "werkstatt": ort_aktuell, "bauteil": bt})
				if not etwas:
					ort_inhalt.add_child(_zeile(T.t("welt.nichts_zu_tun.zeile")))
		"gebrauchtteil":
			if p == null:
				ort_inhalt.add_child(_zeile(T.t("welt.nicht_dein_auto.zeile")))
			else:
				ort_inhalt.add_child(_zeile(T.t("welt.gebrauchtteil.hinweis")))
				var etwas := false
				for bt in KernSpiel.GEBRAUCHTTEIL["bauteile"]:
					if int(p["fahrzeug"]["zustand"].get(bt, 2)) <= 2:
						continue
					etwas = true
					var a := spiel.gebrauchtteil_angebot(p["id"], bt)
					var tage := (int(a["markttage"]) + spiel.faktor - 1) / spiel.faktor
					_ort_knopf(T.t("welt.gebrauchtteil.knopf", {"bauteil": FensterBasis.bauteil_name(bt), "kosten": T.eur(int(a["kosten_cent"])),
						"dauer": T.tn("welt.aufbereitung_dauer.zeile", tage)}), {"art": "gebrauchtteil", "fahrzeug": p["id"], "bauteil": bt})
				if not etwas:
					ort_inhalt.add_child(_zeile(T.t("welt.nichts_zu_tun.zeile")))
		"export":
			if p == null:
				ort_inhalt.add_child(_zeile(T.t("welt.nicht_dein_auto.zeile")))
			else:
				var gh: Dictionary = spiel.modell["grosshandel"]
				ort_inhalt.add_child(_zeile(T.t("welt.export.hinweis", {"anteil": T.prozent(int(round(float(gh["gebot_anteil_am_marktwert"]) * 100))),
					"abzug": T.eur(KernKalkulation.cent(float(gh["abzug_fix_eur"])))})))
				_ort_knopf(T.t("welt.export.knopf", {"betrag": T.eur(spiel.grosshandel_gebot_cent(p["id"]))}),
					{"art": "an_grosshandel", "fahrzeug": p["id"]})
		"zulassung":
			if spiel != null:
				ort_inhalt.add_child(_zeile(T.t("welt.zulassung.hinweis")))
				if spiel.haendlerkennzeichen_gilt():
					ort_inhalt.add_child(_zeile(T.t("welt.zulassung_gilt.zeile", {"tag": int(spiel.haendlerkennzeichen_bis) / spiel.faktor + 1})))
				else:
					var hk: Dictionary = KernSpiel.HAENDLERKENNZEICHEN
					_ort_knopf(T.t("welt.zulassung.knopf", {"kosten": T.eur(KernKalkulation.cent(float(hk["gebuehr_eur"] + hk["versicherung_eur"])))}),
						{"art": "haendlerkennzeichen"})
		"schrott":
			if p == null:
				ort_inhalt.add_child(_zeile(T.t("welt.nicht_dein_auto.zeile")))
			else:
				ort_inhalt.add_child(_zeile(T.t("welt.schrott.hinweis")))
				_ort_knopf(T.t("welt.schrott.knopf", {"betrag": T.eur(spiel.schrott_gebot_cent(p["id"])),
					"export": T.eur(spiel.grosshandel_gebot_cent(p["id"]))}), {"art": "verschrotten", "fahrzeug": p["id"]})
		"zweigbetrieb":
			if spiel != null and spiel.konfig.get("zweigbetriebe", false):
				var z: Dictionary = spiel.zweig_ansicht()["standorte"][ort_aktuell]
				if z["status"] != "offen":
					ort_inhalt.add_child(_zeile(T.t("welt.zweig_nicht_offen.zeile")))
				else:
					ort_inhalt.add_child(_zeile(T.t("welt.zweig_bestand.zeile", {"belegt": int(z["belegt"]), "plaetze": int(z["stellplaetze"])})))
					if p != null and p.get("standort", "hof") != ort_aktuell:
						_ort_knopf(T.t("welt.zweig_abstellen.knopf"), {"art": "ueberstellen", "fahrzeug": p["id"],
							"standort": ort_aktuell, "selbst": true})
		"grundstueck":
			if spiel != null and spiel.konfig.get("immobilien", false) \
					and not spiel.immobilien_ansicht()["grundstuecke"].has(ort_aktuell):
				ort_inhalt.add_child(_zeile(T.t("welt.grundstueck_noch_nicht.zeile")))  # Immobilienmarkt (AP50)
			elif spiel != null and spiel.konfig.get("immobilien", false):
				var g: Dictionary = spiel.immobilien_ansicht()["grundstuecke"][ort_aktuell]
				var status_schluessel := "immobilien.status_%s.zeile" % g["status"]
				var nutzung_schluessel := "immobilien.nutzung_%s.zeile" % g["nutzung"]
				ort_inhalt.add_child(_zeile("%s  ·  %s" % [T.t(status_schluessel), T.t(nutzung_schluessel, {"plaetze": int(g["plaetze"])})]))
				ort_inhalt.add_child(_zeile(T.t("immobilien.flaeche.zeile", {"qm": int(g["qm"]), "wert": T.eur(int(g["wert_cent"]))})))
				var gb := {"art": "grundstueck", "grundstueck": ort_aktuell}
				match str(g["status"]):
					"frei":
						_ort_knopf(T.t("immobilien.kaufen.knopf", {"betrag": T.eur(int(g["kaufpreis_cent"]))}), gb.merged({"aktion": "kaufen"}))
						_ort_knopf(T.t("immobilien.pachten.knopf", {"betrag": T.eur(int(g["pacht_cent"]))}), gb.merged({"aktion": "pachten"}))
					"eigen":
						_ort_knopf(T.t("immobilien.verpachten.knopf", {"betrag": T.eur(int(g["verpachtung_cent"]))}), gb.merged({"aktion": "verpachten"}))
						_ort_knopf(T.t("immobilien.verkaufen.knopf", {"betrag": T.eur(ImmobilienFenster._erloes(int(g["wert_cent"])))}), gb.merged({"aktion": "verkaufen"}))
					"verpachtet":
						_ort_knopf(T.t("immobilien.verpachtung_beenden.knopf"), gb.merged({"aktion": "verpachtung_beenden"}))
						_ort_knopf(T.t("immobilien.verkaufen.knopf", {"betrag": T.eur(ImmobilienFenster._erloes(int(g["wert_cent"])))}), gb.merged({"aktion": "verkaufen"}))
					"gepachtet":
						_ort_knopf(T.t("immobilien.pacht_beenden.knopf"), gb.merged({"aktion": "pacht_beenden"}))
		"markt":
			if spiel != null:
				if ort_bericht.is_empty():
					_ort_knopf(T.t("welt.markt_ansehen.knopf"), {"art": "markt_beobachten", "ort": ort_aktuell})
				else:
					_marktbericht_zeigen()
		"bank":
			if spiel != null:
				var schuld := spiel.kreditschuld_cent()
				var linie := spiel.kreditlinie_cent()
				ort_inhalt.add_child(_zeile(T.t("welt.bank_stand.zeile", {"linie": T.eur(linie), "schuld": T.eur(schuld),
					"zins": T.prozent(T.dezimal(float(spiel.modell["finanzierung"]["betriebsmittelkredit_zins_jahr"]) * 100.0))})))
				for betrag in [500000, 1000000]:
					if schuld + betrag <= linie:
						_ort_knopf(T.t("welt.kredit_aufnehmen.knopf", {"betrag": T.eur(betrag)}), {"art": "kredit_aufnehmen", "betrag_cent": betrag})
				if schuld > 500000:
					_ort_knopf(T.t("welt.kredit_tilgen.knopf", {"betrag": T.eur(500000)}), {"art": "kredit_tilgen", "betrag_cent": 500000})
				if schuld > 0:
					_ort_knopf(T.t("welt.kredit_ganz_tilgen.knopf", {"betrag": T.eur(schuld)}), {"art": "kredit_tilgen", "betrag_cent": schuld})
				if spiel.konfig.get("verkaufsprodukte", false) and not spiel.verkaufsplus["bank"] \
						and spiel.verkauft.size() >= int(KernSpiel.BANK["mindest_verkaeufe"]):
					_ort_knopf(T.t("welt.bankpartner.knopf"), {"art": "bankpartner"})
		"zertifizierung":
			if spiel == null or not spiel.kapitel.has(5):
				ort_inhalt.add_child(_zeile(T.t("welt.innung_spaeter.zeile")))
			else:
				_ort_knopf(T.t("welt.innung.knopf", {"kosten": T.eur(int(spiel.konfig["zertifizierung_kosten_cent"]))}),
					{"art": "zertifizierung", "zertifikat": "geprueftes_haus"})
	if ort_meldung != "":
		var m := _zeile(ort_meldung)
		m.add_theme_color_override("font_color", Color(0.98, 0.84, 0.48))
		ort_inhalt.add_child(m)
	if ort_inhalt.get_children().any(func(k): return k is Button):
		ort_inhalt.add_child(_zeile(T.t("welt.ortsaktion_taste.zeile")))


func _marktbericht_zeigen() -> void:
	ort_inhalt.add_child(_zeile(T.t("welt.markt_referenz.zeile")))
	for x in ort_bericht:
		var seg: Dictionary = spiel.kanon["segmente"].get(x["segment"], {})
		var name := str(seg.get("name_" + T.sprache, seg.get("name_de", x["segment"])))
		ort_inhalt.add_child(_zeile(T.t("welt.markt_zeile.zeile", {"segment": name, "preis": T.eur(int(x["preis_cent"])),
			"index": T.prozent(int(x["index_hundertstel"]))})))
		if not (x["ursachen"] as Array).is_empty():
			var gruende: Array = []
			for u in x["ursachen"]:
				var schluessel := "welt.ursache_%s.beschriftung" % u  # alle Ursachen: test_texte.gd
				gruende.append(T.t(schluessel))
			var z := _zeile("    " + T.t("welt.markt_ursachen.zeile", {"ursachen": ", ".join(gruende)}))
			z.add_theme_color_override("font_color", Color(0.75, 0.8, 0.86))
			ort_inhalt.add_child(z)
		for p in spiel.bestand:
			if p["fahrzeug"]["segment"] == x["segment"] and p["inserat_cent"] != null:
				var eigen := _zeile("    " + T.t("welt.markt_eigenes.zeile", {"fahrzeug": p["id"], "preis": T.eur(int(p["inserat_cent"]))}))
				eigen.add_theme_color_override("font_color", Color(0.98, 0.84, 0.48))
				ort_inhalt.add_child(eigen)


func _zeile(text: String) -> Label:
	var l := _label(14)
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 570
	return l


func _ort_knopf(text: String, b: Dictionary) -> void:
	var k := Button.new()
	k.text = text
	k.focus_mode = Control.FOCUS_NONE
	k.add_theme_font_size_override("font_size", 15)
	k.pressed.connect(_ort_handeln.bind(b))
	k.set_meta("befehl", b)
	ort_inhalt.add_child(k)


## Die erste Moeglichkeit des Feldes (Taste E).
func _ort_erste() -> void:
	for k in ort_inhalt.get_children():
		if k is Button and not k.disabled:
			_ort_handeln(k.get_meta("befehl"))
			return


## Die Fahrtzeit auf die Tagesuhr buchen (Wegzeit als Kostenfaktor): 1 Sekunde Fahrt = 1 Spielminute.
func _fahrzeit_buchen() -> void:
	var minuten := int(_fahrsekunden)
	if spiel == null or not spiel.konfig.get("tagesuhr", false) or minuten <= 0:
		return
	_fahrsekunden -= minuten
	spiel.befehl({"art": "zeit_vergeht", "minuten": minuten})


func _ort_handeln(b: Dictionary) -> void:
	_fahrzeit_buchen()
	if b["art"] == "zur_auktion":
		Ortsbesuch.auktion = true
		get_tree().change_scene_to_file("res://szenen/spiel.tscn")
		return
	var r := spiel.befehl(b)
	if not r.get("ok", false):
		ort_meldung = T.grund(str(r.get("grund", "?")))
	elif b["art"] == "hu_vorfuehren":
		if r["bestanden"]:
			ort_meldung = T.t("welt.hu_bestanden.meldung")
		else:
			var maengel: Array = r["maengel"].map(func(bt): return FensterBasis.bauteil_name(bt))
			ort_meldung = T.t("welt.hu_durchgefallen.meldung", {"maengel": ", ".join(maengel),
				"kosten": T.eur(KernKalkulation.cent(float(spiel.modell["hu"]["nachpruefung_eur"])))})
	elif b["art"] == "aufbereiten":
		ort_meldung = T.t("welt.aufbereitung_erteilt.meldung")
		aktiv.handbremse = true
	elif b["art"] == "zertifizierung":
		ort_meldung = T.t("welt.innung_erteilt.meldung")
	elif b["art"] == "fremdreparatur":
		if int(r["markttage"]) == 0:
			ort_meldung = T.t("welt.fremdreparatur_sofort.meldung")
		else:
			ort_meldung = T.t("welt.fremdreparatur_bleibt.meldung")
			aktiv.handbremse = true
	elif b["art"] == "gebrauchtteil":
		ort_meldung = T.t("welt.gebrauchtteil_bestellt.meldung")
		aktiv.handbremse = true
	elif b["art"] == "an_grosshandel":
		ort_meldung = T.t("welt.export_abgegeben.meldung")
		_auto_weg(aktiv)
	elif b["art"] == "markt_beobachten":
		ort_bericht = r["bericht"]
	elif b["art"] == "grundstueck":
		ort_meldung = T.t("immobilien.gemacht.meldung")
		_grundstueck_schilder()
		standorte.zeige(spiel)
	elif b["art"] == "haendlerkennzeichen":
		ort_meldung = T.t("welt.zulassung_erteilt.meldung")
	elif b["art"] == "ueberstellen":
		ort_meldung = T.t("welt.zweig_abgestellt.meldung")
		aktiv.handbremse = true
	elif b["art"] == "verschrotten":
		ort_meldung = T.t("welt.schrott_erledigt.meldung")
		_auto_weg(aktiv)
	elif b["art"] == "kredit_aufnehmen":
		ort_meldung = T.t("welt.kredit_gewaehrt.meldung") if r["gewaehrt"] else T.t("welt.kredit_abgelehnt.meldung")
	elif b["art"] == "bankpartner":
		ort_meldung = T.t("welt.bankpartner_ok.meldung")
	elif b["art"] == "kredit_tilgen":
		ort_meldung = T.t("welt.kredit_getilgt.meldung", {"schuld": T.eur(int(r["schuld_cent"]))})
	if r.get("ok", false) and spiel_aus_stand and _argument("--orte-bilder") == "":
		var s := Spielstand.speichern(spiel, "platz_1", Daten.k("preismodell"), Daten.k("kanon"), Daten.k("quests"),
			Daten.k("verhandlung"), Spielstand.WURZEL, FileAccess.get_sha256("res://daten/kern/manifest.json"))
		if not s["ok"]:
			ort_meldung = T.t("allgemein.speichern_fehler.meldung", {"grund": str(s["grund"]).replace("_", " ")})
	_ort_feld_zeichnen()


func _probefahrt_beenden() -> void:
	ProbefahrtAuftrag.beende(probe_liste)
	get_tree().change_scene_to_file("res://szenen/spiel.tscn")


## Schilder an den Grundstuecken (AP28): "Zu verkaufen oder zu verpachten" oder das eigene Schild.
func _grundstueck_schilder() -> void:
	for gid in bauer.grundstueck_lagen:
		var status := spiel.grundstueck_status(gid) if spiel != null and spiel.konfig.get("immobilien", false) else "frei"
		var oben := T.t("welt.grundstueck_zu_haben.zeile") if status == "frei" else T.t("welt.grundstueck_dornegg.zeile")
		if spiel != null and not spiel.immobilien_ansicht()["grundstuecke"].has(gid):
			oben = T.t("welt.grundstueck_noch_nicht.zeile")
		(bauer.grundstueck_lagen[gid]["schild"] as Label3D).text = oben + "\n" + T.t(ImmobilienFenster.titel_schluessel(gid))


func _verkehr() -> void:
	var frei := Vector2(aktiv.global_position.x, aktiv.global_position.z) if aktiv else Vector2(INF, INF)
	verkehr = Verkehr.erzeuge(bauer.karte, Daten.fahrzeuge.get("typen", {}), Daten.fahrzeuge.get("lackfarben", {}).keys(), frei)
	if float(Einstellungen.grafik()["sicht"]) >= 1.0:  # AP160: gehende Figuren in der Naehe ab Grafikstufe Hoch
		var figuren: Dictionary = bauer.karte.get("tagesablauf", {}).get("nah_figuren", {})
		verkehr.nah.zahl = int(figuren.get("gehende", 0))
		verkehr.nah.radius = float(figuren.get("radius_m", 0.0))
	add_child(verkehr)
	verkehr.angefahren.connect(func() -> void: _rempler_s = 6.0)


func _fahrzeugname(p: Dictionary, spiel: KernSpiel) -> String:
	var f: Dictionary = p["fahrzeug"]
	var kanon: Dictionary = spiel.kanon
	var marke: String = kanon["marken"].get(f["marke"], {}).get("name", f["marke"])
	var segment: String = kanon["segmente"].get(f["segment"], {}).get("name_" + T.sprache, f["segment"])
	return "%s %s" % [marke, segment]


func _wechsle_auto() -> void:
	if autos.size() < 2 or probe_liste != null:
		return
	aktiv.gas = 0.0
	aktiv.bremse = 0.0
	aktiv.lenkung = 0.0
	aktiv.handbremse = true
	aktiv = autos[(autos.find(aktiv) + 1) % autos.size()]
	aktiv.handbremse = false
	spuerbar.clear()
	_meldung_s = 0.0  # AP173: die Meldung galt dem vorigen Auto
	_kamera_setzen(true)


func _auf_hinweis(schluessel: String) -> void:
	if not schluessel in spuerbar:
		spuerbar.append(schluessel)
		_melde(T.t(schluessel))  # AP173: der ganze Satz einmal, in der Leiste bleibt die Kurzform


# ------------------------------------------------------------------ Steuerung und Kamera
func _physics_process(delta: float) -> void:
	if verkehr:
		# zu Fuss haelt der Verkehr auch vor der Figur (sie ist ein Hindernis wie die Autos)
		verkehr.schritt(delta, autos + ([figur] if figur != null else []), spieler())
	if aktiv == null:
		return
	var steuern := _argument("--welt-bilder") == "" and _argument("--probefahrt-bilder") == "" \
		and _argument("--orte-bilder") == "" and _argument("--lauf-bilder") == ""
	if figur != null:
		if steuern:
			var e := Vector2.ZERO
			if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
				e.y += 1.0
			if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
				e.y -= 1.0
			if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
				e.x -= 1.0
			if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
				e.x += 1.0
			figur.eingabe = e
			figur.rennen = Input.is_key_pressed(KEY_SHIFT)
			figur.blick_yaw = atan2(-kamera.global_transform.basis.z.x, -kamera.global_transform.basis.z.z)
		_ort_pruefen(delta)
		_ziel_pruefen()
		if figur.tempo_kmh() > 1.0:
			_fahrsekunden += delta
			_fahrt_gesamt_s += delta
		_kamera_setzen(false, delta)
		return
	if steuern:
		aktiv.gas = Input.get_action_strength("kamera_vor") if InputMap.has_action("kamera_vor") else 0.0
		aktiv.gas = maxf(aktiv.gas, 1.0 if Input.is_key_pressed(KEY_UP) else 0.0)
		aktiv.bremse = 1.0 if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) else 0.0
		var l := 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			l += 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			l -= 1.0
		aktiv.lenkung = l
		aktiv.handbremse = Input.is_key_pressed(KEY_SPACE)
	if probe_liste != null:
		probe_liste.schritt(delta, aktiv.tempo_kmh(), aktiv.gas, aktiv.bremse, aktiv.lenkung)
	_ort_pruefen(delta)
	_ziel_pruefen()
	_strasse_spueren(delta)
	_scheinwerfer()
	if probe_liste == null and aktiv.tempo_kmh() > 3.0:
		_fahrsekunden += delta
		_fahrt_gesamt_s += delta
	_kamera_setzen(false, delta)


## Fahrbahn spueren (AP95, AP96; Vorschlag Claude 2026-12-02): ueber ein Schlagloch bekommt das Rad einen kurzen Stoss
## von unten (nur Fahrgefuehl: kein Schaden, keine Spielregel); bei Regen spritzt hinter dem Auto Gischt auf, staerker
## mit dem Tempo.
const LOCH_STOSS := 0.35  ## Geschwindigkeitsaenderung in m/s am Rad bei 50 km/h und voller Tiefe
var _gischt: CPUParticles3D
var _loch_ruhe := {}


func _strasse_spueren(delta: float) -> void:
	var v := aktiv.tempo_kmh()
	if _gischt == null:
		_gischt = _gischt_bauen()
		add_child(_gischt)
	var laenge := float(aktiv.typ.get("laenge", 4.2))
	_gischt.global_transform = aktiv.global_transform * Transform3D(Basis(), Vector3(0, 0.2, -laenge * 0.5))
	_gischt.emission_box_extents = Vector3(float(aktiv.typ.get("breite", 1.7)) * 0.42, 0.05, 0.1)
	_gischt.emitting = Licht._regen > 0.5 and v > 25.0
	_gischt.initial_velocity_min = 1.0 + v * 0.03
	_gischt.initial_velocity_max = 2.0 + v * 0.05
	for i in _loch_ruhe.keys():
		_loch_ruhe[i] = float(_loch_ruhe[i]) - delta
		if float(_loch_ruhe[i]) <= 0.0:
			_loch_ruhe.erase(i)
	if v < 8.0 or bauer == null:
		return
	for rad in aktiv._raeder:
		var p := (rad as Node3D).global_position
		for i in bauer.schlagloecher_bei(Vector2(p.x, p.z)):
			if _loch_ruhe.has(i):
				continue
			_loch_ruhe[i] = 0.5
			var staerke := clampf(v / 50.0, 0.3, 1.2) * float(bauer.schlagloecher[i][2])
			aktiv.apply_impulse(Vector3(0, aktiv.mass * LOCH_STOSS * staerke, 0), p - aktiv.global_position)


## Scheinwerfer des gefahrenen Autos (AP101): ein echtes Spotlicht vorn, ab der Daemmerung an (ohne Schatten).
var _spot: SpotLight3D


func _scheinwerfer() -> void:
	if _spot == null:
		_spot = SpotLight3D.new()
		_spot.name = "Scheinwerfer"  # text-ok: Knotenname
		_spot.spot_range = 48.0
		_spot.spot_angle = 30.0
		_spot.spot_attenuation = 0.8
		_spot.light_color = Color(1.0, 0.94, 0.82)
		_spot.shadow_enabled = false
		add_child(_spot)
	var an := Licht.abend_wert > 0.3
	_spot.visible = an
	if not an:
		return
	var laenge := float(aktiv.typ.get("laenge", 4.2))
	# Fahrtrichtung des Autos ist +Z, das Licht strahlt entlang seiner -Z: um 180 Grad drehen und leicht nach unten
	_spot.global_transform = aktiv.global_transform * Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.75, laenge * 0.5 + 0.1))
	_spot.light_energy = lerpf(0.0, 5.0, clampf((Licht.abend_wert - 0.3) / 0.4, 0.0, 1.0))


func _gischt_bauen() -> CPUParticles3D:
	var g := CPUParticles3D.new()
	g.name = "Gischt"  # text-ok: Knotenname
	g.emitting = false
	g.amount = 90
	g.lifetime = 0.55
	g.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	g.direction = Vector3(0, 0.55, -1)
	g.spread = 22.0
	g.gravity = Vector3(0, -9.8, 0)
	g.scale_amount_min = 0.6
	g.scale_amount_max = 1.6
	var verlauf := Gradient.new()
	verlauf.set_color(0, Color(0.82, 0.85, 0.88, 0.5))
	verlauf.set_color(1, Color(0.82, 0.85, 0.88, 0.0))
	g.color_ramp = verlauf
	var tropfen := SphereMesh.new()
	tropfen.radius = 0.05
	tropfen.height = 0.1
	tropfen.radial_segments = 4
	tropfen.rings = 2
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tropfen.material = m
	g.mesh = tropfen
	return g


func _kamera_setzen(sofort: bool, delta: float = 0.016) -> void:
	if aktiv == null or kamera_fest:
		return
	markierung.visible = karte_an  # auch zu Fuss, sonst bleiben die Kartenmarken nach dem Schliessen stehen
	for n in get_children():
		if n.has_meta("nur_karte"):
			n.visible = karte_an
	if figur != null and not karte_an:
		_kamera_zu_fuss(sofort, delta)
		return
	umwelt.fog_enabled = not karte_an  # von 1.500 Metern Hoehe wuerde der Nebel alles bleichen
	# Kulisse (Huegel jenseits der Weltgrenze, Ebene 10) gehoert nicht auf die Karte (AP77)
	kamera.cull_mask = 0xFFFFF & ~(1 << 9) if karte_an else 0xFFFFF
	if karte_an:
		var mn: Array = bauer.karte["massstab"]["welt_min"]
		var mx: Array = bauer.karte["massstab"]["welt_max"]
		kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
		kamera.size = maxf(float(mx[0] - mn[0]) * 0.62, float(mx[1] - mn[1]))  # AP154: groessere Welt ganz im Bild
		kamera.global_transform = Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)),
			Vector3((mn[0] + mx[0]) * 0.5, 1500.0, (mn[1] + mx[1]) * 0.5))
		markierung.global_position = spieler().global_position + Vector3(0, 120, 0)
		markierung.rotation_degrees = Vector3(180, 0, 0)
		markierung.scale = Vector3.ONE * bauer.kartenfaktor() * 0.7
		return
	kamera.projection = Camera3D.PROJECTION_PERSPECTIVE
	kamera.fov = 70.0
	var abstaende := [Vector3(0, 3.0, -8.5), Vector3(0, 1.9, -5.2), Vector3(0, 22.0, -26.0)]
	var t := aktiv.global_transform
	var flach := t.basis.z
	flach.y = 0.0
	flach = flach.normalized() if flach.length() > 0.1 else Vector3(0, 0, 1)
	var b := Basis.looking_at(-flach, Vector3.UP)
	# b schaut mit -Z nach hinten (+Z ist die Fahrtrichtung); ein negatives z liegt also hinter dem Auto
	var ziel_pos: Vector3 = aktiv.global_position + b * Vector3(abstaende[kamera_art].x, abstaende[kamera_art].y, abstaende[kamera_art].z)
	kamera.global_position = ziel_pos if sofort else kamera.global_position.lerp(ziel_pos, clampf(delta * 5.0, 0.0, 1.0))
	kamera.look_at(aktiv.global_position + flach * 4.0 + Vector3(0, 1.0, 0), Vector3.UP)


func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.keycode:
		KEY_F:
			_aus_oder_einsteigen()
		KEY_TAB:
			if figur == null:
				_wechsle_auto()
		KEY_E:
			if ort_aktuell != "":
				_ort_erste()
		KEY_R:
			if aktiv:
				aktiv.aufrichten()
		KEY_C:
			kamera_art = (kamera_art + 1) % 3
		KEY_H:
			hud.hilfe_umschalten()
		KEY_M:
			karte_an = not karte_an
			_kamera_setzen(true)
			_hilfe_text()
		KEY_ESCAPE:
			if anreise and ziel_art == "hof" and ziel_pos != Vector3.INF:
				_ziel_erreicht()  # Anreise ueberspringen: direkt auf den Hof
			elif probe_liste != null:
				_probefahrt_beenden()
			elif ziel_art == "verkaeufer" and ziel_pos != Vector3.INF:
				Ortsbesuch.leeren()  # Fahrt zum Verkaeufer abgebrochen: zurueck, nichts besucht
				_fahrzeit_buchen()
				if spiel_aus_stand:
					Spielstand.speichern(spiel, "platz_1", Daten.k("preismodell"), Daten.k("kanon"), Daten.k("quests"),
						Daten.k("verhandlung"), Spielstand.WURZEL, FileAccess.get_sha256("res://daten/kern/manifest.json"))
				get_tree().change_scene_to_file("res://szenen/spiel.tscn")
			else:
				_fahrzeit_buchen()
				if spiel_aus_stand:
					Spielstand.speichern(spiel, "platz_1", Daten.k("preismodell"), Daten.k("kanon"), Daten.k("quests"),
						Daten.k("verhandlung"), Spielstand.WURZEL, FileAccess.get_sha256("res://daten/kern/manifest.json"))
				get_tree().change_scene_to_file("res://szenen/spiel.tscn")


# ------------------------------------------------------------------ Anzeige
func _label(groesse: int, farbe: Color = Color(0.92, 0.94, 0.97)) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	return l


func _hud() -> void:
	hud = FahrHud.new()
	add_child(hud)
	var orte := PackedVector2Array()
	for e in ortsaktionen:
		orte.append(Vector2(e["einfahrt"].x, e["einfahrt"].z))
	hud.karte.lade(bauer.karte, orte)
	hud.karte.norden_wort = T.t("welt.hud_norden.zeile")
	hud.tacho.einheit = T.t("welt.hud_einheit.zeile")
	hud.hilfe_hinweis.text = T.t("welt.hud_hilfe.hinweis")
	_hilfe_text()


## Kamera hinter der Figur; sie dreht sich langsam in die Laufrichtung, Q und E drehen sie selbst (AP25).
var _kamera_yaw := 0.0


func _kamera_zu_fuss(sofort: bool, delta: float) -> void:
	kamera.projection = Camera3D.PROJECTION_PERSPECTIVE
	kamera.fov = 65.0
	var drehen := 0.0
	if Input.is_key_pressed(KEY_Q):
		drehen += 1.0
	if Input.is_key_pressed(KEY_E) and ort_aktuell == "":
		drehen -= 1.0
	_kamera_yaw += drehen * delta * 2.0
	if figur.tempo_kmh() > 2.0 and drehen == 0.0 and figur.eingabe.y > 0.0:
		var lauf := atan2(figur.velocity.x, figur.velocity.z)
		_kamera_yaw = lerp_angle(_kamera_yaw, lauf, clampf(delta * 1.5, 0.0, 1.0))
	var hinten := Vector3(sin(_kamera_yaw), 0, cos(_kamera_yaw)) * -4.2
	var ziel_pos := figur.global_position + hinten + Vector3(0, 2.1, 0)
	kamera.global_position = ziel_pos if sofort else kamera.global_position.lerp(ziel_pos, clampf(delta * 6.0, 0.0, 1.0))
	kamera.look_at(figur.global_position + Vector3(0, 1.4, 0), Vector3.UP)


func _hilfe_text() -> void:
	var text := T.t("welt.probefahrt_steuerung.zeile") if probe_liste != null else (
		T.t("welt.steuerung_zu_fuss.zeile") if figur != null else T.t("welt.steuerung.zeile"))
	if karte_an:  # AP154: Quellenangabe der Kartendaten (ODbL), bleibt stehen
		text += "\n" + T.t("welt.kartenquelle.zeile")
	hud.hilfe_setzen(text, karte_an)


## F: aus dem stehenden Auto aussteigen (links neben der Fahrertuer) oder in das naechste Auto einsteigen.
func _aus_oder_einsteigen() -> void:
	if probe_liste != null:
		return
	if figur == null:
		if aktiv == null or aktiv.tempo_kmh() > 5.0:
			return
		var figur_daten: Dictionary = spiel.charakter if spiel != null and spiel.charakter != null else Startwahl.charakter
		figur = ZuFuss.erzeuge(figur_daten.get("aussehen", {}), str(figur_daten.get("anrede", "keine")))
		add_child(figur)
		var seite := aktiv.global_transform.basis.x.normalized()  # +X ist links, Blick nach +Z
		var breite := float(aktiv.typ.get("breite", 1.8))
		figur.global_position = aktiv.global_position + seite * (breite * 0.5 + 0.7) + Vector3(0, 0.2, 0)
		figur.modell.rotation.y = atan2(seite.x, seite.z)
		_kamera_yaw = atan2(aktiv.global_transform.basis.z.x, aktiv.global_transform.basis.z.z)
		aktiv.gas = 0.0
		aktiv.bremse = 0.0
		aktiv.lenkung = 0.0
		aktiv.handbremse = true
		_hilfe_text()
		_kamera_setzen(true)
		return
	var bestes: FahrbaresAuto = null
	var abstand := EINSTEIG_ABSTAND_M + 1.5
	for a in autos:
		var auto := a as FahrbaresAuto
		var d := auto.global_position.distance_to(figur.global_position) - float(auto.typ.get("breite", 1.8)) * 0.5
		if d < abstand:
			abstand = d
			bestes = auto
	if bestes == null or abstand > EINSTEIG_ABSTAND_M:
		return
	aktiv = bestes
	aktiv.handbremse = false
	figur.queue_free()
	figur = null
	spuerbar.clear()
	_hilfe_text()
	_kamera_setzen(true)


var _licht_minute := -100.0
var klang: Klangwelt
var _letzte_stunde := -1
var _land := false


func _process(delta: float) -> void:
	Licht.wolken_ziehen(delta)  # AP151: ziehende Wolken
	Licht.karte_setzen(karte_an)  # keine Wolkenschatten auf der Karte (je Bild, auch im Bildlauf mit fester Kamera)
	if bauer != null:
		for schild in bauer.regionsschilder:
			schild.visible = karte_an
	if aktiv == null:
		return
	if bauer.menschen != null:  # AP106: Leute drehen sich um und gruessen
		bauer.menschen.aktualisieren(delta, spieler().global_position, figur != null)
		if figur != null and verkehr != null:  # AP109: der Halter beruhigt, wenn man zu Fuss nah an den Hund kommt
			var hund := verkehr.hund_nah(spieler().global_position, HUND_NAH_M)
			if hund.x != INF and bauer.menschen.sagen(hund + Vector3(0, 2.2, 0),
					T.t("welt.hund_tut_nichts.zeile" if _hund_saetze % 2 == 0 else "welt.hund_schnuppern.zeile")):
				_hund_saetze += 1
	_hud_fahrt(delta)
	if klang != null:
		var dz: float = aktiv.antrieb.drehzahl if aktiv.antrieb != null else 800.0
		klang.aktualisiere(delta, dz, figur == null, Licht._regen, Licht.abend_wert, _land)
		klang.atmosphaere(delta, _land, Licht.abend_wert, Licht._regen)
	if spiel != null and spiel.konfig.get("tagesuhr", false) and probe_liste == null:
		var jetzt := spiel.uhr_minuten + int(_fahrsekunden)
		if klang != null and jetzt / 60 != _letzte_stunde:  # AP102: Glocken zur vollen Stunde (nicht beim Start)
			if _letzte_stunde >= 0:
				klang.stunde_schlagen(jetzt / 60)
			_letzte_stunde = jetzt / 60
		if _licht_minute != INF and absf(jetzt - _licht_minute) >= 2.0:
			_licht_minute = jetzt
			Licht.tageszeit(float(jetzt))
		var zu := jetzt >= int(KernSpiel.TAGESUHR["feierabend"])
		if zu and not _feierabend_gemeldet:  # AP173: der ganze Satz einmal als Meldung, in der Leiste nur das Wort
			_feierabend_gemeldet = true
			_melde(T.t("welt.feierabend.zeile"))
		hud.zeige(hud.uhr, T.t("welt.hud_feierabend.zeile") if zu
			else T.t("welt.uhr.zeile", {"uhr": "%d:%02d" % [jetzt / 60, jetzt % 60]}))  # text-ok: Uhrzeitformat
	if _uhr_fest >= 0.0:
		hud.zeige(hud.uhr, T.t("welt.uhr.zeile", {"uhr": "%d:%02d" % [int(_uhr_fest) / 60, int(_uhr_fest) % 60]}))  # text-ok: Uhrzeitformat
	_hud_takt -= delta
	if _hud_takt > 0.0:
		return
	_hud_takt = 0.3
	var p := Vector2(spieler().global_position.x, spieler().global_position.z)
	var region_id := bauer.region_bei(p)
	_land = region_id == "" or region_id == "oberdorne"
	var region := _name_aus("regionen", region_id)
	if region == "":
		region = _name_aus("gebiete", region_id)
	var strasse_id := bauer.strasse_bei(p)
	var strasse := _name_aus("strassen", strasse_id) if strasse_id != "" and not strasse_id.begins_with("verbindung_") else ""
	if strasse == "" and strasse_id == "":
		strasse = T.t("welt.abseits.zeile")
	hud.zeige(hud.ort, region if region != "" else "Grauthal")  # text-ok: Eigenname
	hud.zeige(hud.strasse, strasse)
	var ort := bauer.ort_bei(p)
	hud.zeige(hud.naehe, T.t("welt.in_der_naehe.zeile", {"ort": _name_aus("orte", ort)}) if ort != "" else "")
	var meter := int(ziel_entfernung()) if ziel_pos != Vector3.INF else 0
	hud.zeige(hud.ziel, ziel_name if ziel_pos != Vector3.INF else "")
	hud.ziel_rest.text = T.t("welt.hud_ziel_halten.zeile") if meter < ZIEL_NAH_M \
		else T.t("welt.hud_ziel_rest.zeile", {"meter": meter})
	_rempler_s -= 0.3
	_start_hinweis_s -= 0.3
	_meldung_s -= 0.3
	var meldung := ""
	if _rempler_s > 0.0:
		meldung = T.t("welt.angefahren.zeile")
	elif _meldung_s > 0.0:
		meldung = _meldung_text
	elif _start_hinweis_s > 0.0 and anreise:
		meldung = T.t("welt.anreise_start.zeile", {"vorname": str(Startwahl.charakter.get("vorname", ""))})
	hud.zeige(hud.meldung, meldung)
	_hud_betrieb()
	_hud_fahrzeug()


## Bestand, Datum und Kasse aus dem Kern; ohne Spielstand (Vorschau) bleiben die Felder weg.
func _hud_betrieb() -> void:
	if hud.uhr.text == "":  # Probefahrt: die Uhr steht still, sie bleibt trotzdem sichtbar
		var t := spiel.uhr_minuten if spiel != null and spiel.konfig.get("tagesuhr", false) else -1
		hud.zeige(hud.uhr, T.t("welt.uhr.zeile", {"uhr": "%d:%02d" % [t / 60, t % 60]}) if t >= 0 else "")  # text-ok: Uhrzeitformat
	if spiel == null or not spiel_aus_stand:
		hud.zeige(hud.bestand, "")
		hud.zeige(hud.kasse, "")
		hud.datum.text = ""
		return
	var plaetze: Variant = spiel.konfig["stellplaetze"]
	hud.zeige(hud.bestand, T.t("welt.hud_bestand.zeile", {"anzahl": spiel.bestand.size(),
		"plaetze": str(int(plaetze)) if plaetze != null else "–"}))
	hud.bestand_wort.text = T.t("welt.hud_bestand.titel") if spiel.ruf_kaeufer == 0 \
		else T.t("welt.hud_ruf.zeile", {"punkte": "%+d" % spiel.ruf_kaeufer})  # text-ok: Vorzeichenformat
	var d := KernKalender.datum(spiel.spieltag(), Daten.k("kanon"))
	var wtag := "zeit.wochentag_%s.beschriftung" % d["wochentag"]  # alle Tage und Monate: test_texte.gd
	var mon := "zeit.monat_%s.beschriftung" % d["monatsname"]
	hud.datum.text = T.t("zeit.datum.zeile", {"wochentag": T.t(wtag), "tag": int(d["tag_im_monat"]), "monat": T.t(mon),
		"jahr": int(d["jahr"])})
	hud.zeige(hud.kasse, T.eur(spiel.kasse_cent))
	var schuld := spiel.kreditschuld_cent()
	hud.kasse_wort.text = T.t("welt.hud_kasse.titel") if schuld <= 0 \
		else T.t("welt.hud_kredit.zeile", {"betrag": T.eur(schuld)})


## Fahrzeug, was man daran spuert, und bei der Probefahrt die offenen Pruefpunkte.
func _hud_fahrzeug() -> void:
	if figur != null:
		hud.fahrzeug.text = T.t("welt.hud_zu_fuss.titel")
		hud.befund_setzen("", false)
	else:
		hud.fahrzeug.text = aktiv.titel
		var kurz: Array = []
		for s in spuerbar:
			kurz.append(T.t(str(SPUERBAR_KURZ.get(s, s))))
		hud.befund_setzen(", ".join(kurz) if not kurz.is_empty() else T.t("welt.hud_ohne_befund.zeile"),
			not kurz.is_empty())
	var p_zeilen: Array = []
	if probe_liste != null:
		var offen := 0
		for bt in ProbefahrtListe.TESTS:
			if probe_liste.erledigt.has(bt):
				continue
			offen += 1
			var test := "welt.probefahrt_test_%s.zeile" % bt  # alle Tests: test_texte.gd
			p_zeilen.append("○  " + T.t(test))
		p_zeilen.push_front(T.t("welt.hud_probe.titel", {"fertig": ProbefahrtListe.TESTS.size() - offen,
			"gesamt": ProbefahrtListe.TESTS.size()}))
		p_zeilen.append(T.t("welt.probefahrt_strecke.zeile", {"meter": int(probe_liste.strecke_m),
			"mindest": int(ProbefahrtListe.MINDEST_STRECKE_M)}))
	hud.zeige(hud.probe, "\n".join(p_zeilen))


## Kurze Meldung unter der Leiste.
func _melde(text: String) -> void:
	_meldung_text = text
	_meldung_s = MELDUNG_S


## Jedes Bild: Tacho und Minikarte folgen dem Auto oder der Figur.
func _hud_fahrt(delta: float) -> void:
	var zu_fuss := figur != null
	hud.modus(karte_an, zu_fuss)
	if karte_an:
		return
	var tempo := spieler_tempo()
	if not zu_fuss and aktiv.antrieb != null:
		hud.tacho.setze(int(round(tempo)), aktiv.antrieb.drehzahl, aktiv.antrieb.u_max, aktiv.gang_text())
	var blick := -kamera.global_transform.basis.z
	var wo := spieler().global_position
	var ziel := Vector2(ziel_pos.x, ziel_pos.z) if ziel_pos != Vector3.INF else Vector2.INF
	hud.karte.stand(Vector2(wo.x, wo.z), Vector2(blick.x, blick.z), ziel, tempo, delta)


func _name_aus(liste: String, id: String) -> String:
	for e in Daten.k("welt").get(liste, []):
		if e["id"] == id:
			return str(e.get("name_" + T.sprache, e.get("name_de", id)))
	return ""


# ------------------------------------------------------------------ Bildmodus
func _mache_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	for i in 20:
		await get_tree().physics_frame
	var nur := _argument("--bilder-nur")  # Runde 14: nur die Aufnahmen einer Runde (13 oder 14), ohne den langen Bildlauf
	if nur != "":
		aktiv.handbremse = true
		kamera_fest = true
		kamera.projection = Camera3D.PROJECTION_PERSPECTIVE
		if nur == "13":
			await _bilder_runde13(ordner)
		elif nur == "14":
			await _bilder_runde14(ordner)
		elif nur == "scheibe":
			await _bilder_scheibe(ordner)
		print("WELT-NUR %s fertig" % nur)
		get_tree().quit()
		return
	await _bild(ordner, "welt-1-hof")
	karte_an = true
	_kamera_setzen(true)
	await _bild(ordner, "welt-2-karte")
	karte_an = false
	# Probefahrt: zehn Sekunden Gas Richtung Stadt, dann bremsen
	var start := aktiv.global_position
	aktiv.gas = 1.0
	for i in 600:
		await get_tree().physics_frame
	var tempo := aktiv.tempo_kmh()
	aktiv.gas = 0.0
	aktiv.bremse = 1.0
	for i in 240:
		await get_tree().physics_frame
	aktiv.bremse = 0.0
	var strecke := start.distance_to(aktiv.global_position)
	var aufrecht := aktiv.global_transform.basis.y.dot(Vector3.UP) > 0.8
	await _bild(ordner, "welt-3-fahrt")
	for ziel in [["ratsbogen", "welt-4-mitte"], ["hallenstrasse_lindhafen", "welt-5-lindhafen"], ["dorfstrasse_oberdorne", "welt-6-oberdorne"], ["uferschleife", "welt-7-seegrund"]]:
		var s: Dictionary = bauer.karte["strassen"].filter(func(x): return x["id"] == ziel[0])[0]
		var lage := WeltBauer.punkt_auf_linie(s["linie"], 0.3)
		var p: Vector2 = lage[0]
		var r: Vector2 = lage[1]
		aktiv.setze(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), Vector3(p.x, 0.8, p.y)))
		for i in 30:
			await get_tree().physics_frame
		kamera_art = 2
		_kamera_setzen(true)
		await _bild(ordner, ziel[1])
	# Verkehr an der Kreuzung Dornebruecke/Muehlentor, von schraeg oben; das eigene Auto parkt am Strassenrand
	aktiv.setze(Transform3D(Basis(Vector3.UP, PI), Vector3(7.0, 0.8, 40.0)))
	aktiv.handbremse = true
	for i in 30 * 20:
		await get_tree().physics_frame
	kamera_fest = true
	kamera.projection = Camera3D.PROJECTION_PERSPECTIVE
	kamera.global_position = Vector3(-70.0, 38.0, 60.0)
	kamera.look_at(Vector3(-10.0, 0.0, 0.0), Vector3.UP)
	await _bild(ordner, "welt-8-verkehr")
	# Messmodus (ap_fahrzeug_backen): Draw-Calls und Bildzeit an der Kreuzung ueber 120 Bilder
	var start_us := Time.get_ticks_usec()
	for i in 120:
		await get_tree().process_frame
	var bildzeit_ms := float(Time.get_ticks_usec() - start_us) / 120.0 / 1000.0
	var draw_calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var flaechen_je_auto := FahrzeugModell.flaechen(verkehr.koerper[0]) if not verkehr.koerper.is_empty() else 0
	if OS.has_environment("MESS_AUFSCHLUESSELN"):
		var gruppen := {}
		for k in bauer.get_children() + [verkehr] + autos:
			var name_: String = str(k.name)
			var schluessel: String = name_.rstrip("0123456789_-").split("_")[0] if not name_.begins_with("@") else k.get_class()
			if not gruppen.has(schluessel):
				gruppen[schluessel] = []
			gruppen[schluessel].append(k)
		var basis_dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		for g in gruppen:
			for k in gruppen[g]:
				if k is Node3D:
					k.visible = false
			for f in 4:
				await get_tree().process_frame
			var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			print("ANTEIL %s n=%d minus=%d" % [g, (gruppen[g] as Array).size(), basis_dc - dc])
			for k in gruppen[g]:
				if k is Node3D:
					k.visible = true
			for f in 2:
				await get_tree().process_frame
	kamera.global_position = Vector3(-14.0, 2.2, 24.0)
	kamera.look_at(Vector3(4.0, 1.0, -10.0), Vector3.UP)
	await _bild(ordner, "welt-9-verkehr-nah")
	# Tankstelle gegenueber dem Hof und ein Hofauto mit Preisschild (AP68)
	var tanke := bauer.get_node_or_null("Tankstelle")
	if tanke != null:
		var tb: Basis = (tanke as Node3D).global_transform.basis
		var to: Vector3 = (tanke as Node3D).global_position
		kamera.global_position = to + tb * Vector3(-16.0, 5.5, -24.0)
		kamera.look_at(to + Vector3(0, 2.0, 0), Vector3.UP)
		await _bild(ordner, "welt-10-tankstelle")
	if autos.size() > 1:
		var hofauto: Node3D = autos[1]
		kamera.global_position = hofauto.global_transform * Vector3(0.9, 1.6, 4.2)
		kamera.look_at(hofauto.global_transform * Vector3(0, 1.0, 0.6), Vector3.UP)
		await _bild(ordner, "welt-11-preisschild")
	kamera.global_position = Vector3(-1580.0, 26.0, -190.0)  # Hafen (AP74)
	kamera.look_at(Vector3(-1700.0, 4.0, -300.0), Vector3.UP)
	await _bild(ordner, "welt-13-hafen")
	kamera.global_position = Vector3(-244.0, 4.0, -470.0)  # Dornepromenade mit Radfahrern (AP80), ueber der Fahrbahn
	kamera.look_at(Vector3(-241.0, 1.2, -400.0), Vector3.UP)
	await _bild(ordner, "welt-15-promenade")
	kamera.global_position = Vector3(250.0, 14.0, 1430.0)  # Seeufer mit Stegen und Booten, Windraeder dahinter? (AP85)
	kamera.look_at(Vector3(420.0, 0.0, 1580.0), Vector3.UP)
	await _bild(ordner, "welt-17-see")
	for sid in ["nordkranz_filiale_walbek", "auktionshalle_lindhafen", "schrottplatz_immen"]:  # AP83, AP85
		var sch := bauer.get_node_or_null("Schmuck_" + sid)
		if sch != null:
			var sb: Basis = (sch as Node3D).global_transform.basis
			kamera.global_position = (sch as Node3D).global_position + sb * Vector3(-30.0, 12.0, -55.0)
			kamera.look_at((sch as Node3D).global_position + Vector3(0, 4.0, 0), Vector3.UP)
			await _bild(ordner, "welt-16-" + sid)
	var wm: Vector2 = bauer.wald_mitte  # Waldstueck mit Wiese davor (AP75)
	kamera.global_position = Vector3(wm.x + 90.0, 22.0, wm.y + 90.0)
	kamera.look_at(Vector3(wm.x, 4.0, wm.y), Vector3.UP)
	await _bild(ordner, "welt-14-land")
	await _ortsbild_bilder(ordner)
	for art in ["rathaus", "kirche", "schornstein", "feuerwehr", "gasthaus", "bauernhof_1", "blitzer", "krankenhaus", "nordkranz_zentrale", "zollhof"]:  # Wahrzeichen (AP72, AP83, AP86, AP89)
		var w := bauer.get_node_or_null("Wahrzeichen_" + art)
		if w == null:
			continue
		var wb: Basis = (w as Node3D).global_transform.basis
		var wo: Vector3 = (w as Node3D).global_position
		var weite := 60.0 if art == "schornstein" else (9.0 if art == "blitzer" else 42.0)
		kamera.global_position = wo + wb * Vector3(-weite * 0.45, 9.0, -weite)
		kamera.look_at(wo + Vector3(0, 12.0 if art == "schornstein" else (2.5 if art == "blitzer" else 9.0), 0), Vector3.UP)
		await _bild(ordner, "welt-12-" + art)
	kamera_fest = false
	var naehe := verkehr.in_der_naehe(Vector3(0, 0, 0), 200.0)
	var fliesst := 0
	for a in verkehr.sim.autos:
		if float(a["v"]) > 0.3:
			fliesst += 1
	kamera_art = 0
	print("WELT-FERTIG Gebaeude=%d Baeume=%d Strassen=%d Orte=%d Autos=%d Strecke=%dm Tempo=%dkmh Aufrecht=%s Verkehr=%d faehrt=%d nahe_Kreuzung=%d" % [
		bauer.statistik["gebaeude"], bauer.statistik["baeume"], bauer.statistik["strassen"], bauer.statistik["orte"],
		autos.size(), int(strecke), int(tempo), aufrecht, verkehr.sim.autos.size(), fliesst, naehe])
	print("WELT-REQUISITEN Laternen=%d %s" % [int(bauer.statistik.get("laternen", 0)), str(bauer.statistik.get("requisiten", {})) + " parkend=%d %s" % [int(bauer.statistik.get("parkend", 0)), str(bauer.statistik.get("hausdetails", {})) + " hafen=" + str(bauer.statistik.get("hafen", {})) + " natur=" + str(bauer.statistik.get("natur", {})) + " felder=" + str(bauer.statistik.get("felder", {})) + " huegel=" + str(bauer.statistik.get("huegel", 0)) + " gewerbe=" + str(bauer.statistik.get("gewerbe", {})) + " strasse=" + str(bauer.statistik.get("strassendetails", {})) + " leben=" + str(bauer.statistik.get("leben", {})) + " see_rand=" + str(bauer.statistik.get("see_rand", {}))]])
	print("WELT-MESSUNG DrawCalls=%d Bildzeit=%.1fms Flaechen_je_Verkehrsauto=%d" % [draw_calls, bildzeit_ms, flaechen_je_auto])
	get_tree().quit()


## Bilder der Runde 5 (AP86-AP89): je Objekt eine feste Kamera; fehlt ein Knoten, wird das Bild ausgelassen.
func _ortsbild_bilder(ordner: String) -> void:
	var aufnahmen := [
		["Brunnen", Vector3(7.0, 5.0, -17.0), Vector3(0, 2.0, 6.0), "welt-18-rathausplatz"],  # text-ok: Knotenname
		["Minikreisel_0", Vector3(-26.0, 9.0, -16.0), Vector3(0, 0.5, 0), "welt-18-minikreisel"],  # text-ok: Knotenname
		["Front_cafe_dorneblick", Vector3(-9.0, 3.5, -17.0), Vector3(4.0, 1.5, -6.0), "welt-18-cafe"],  # text-ok: Knotenname
		["Front_redaktion_anzeiger", Vector3(2.5, 1.7, -12.0), Vector3(-1.5, 2.2, -6.0), "welt-21-schaufenster"],  # text-ok: Knotenname (AP99)
		["Front_werkstatt_kessel", Vector3(-14.0, 4.5, -24.0), Vector3(2.0, 3.0, -9.0), "welt-18-kessel"],  # text-ok: Knotenname
		["Front_klassikerhalle_oberdorne", Vector3(-24.0, 8.0, -52.0), Vector3(0, 6.0, -20.0), "welt-18-klassikerhalle"],  # text-ok: Knotenname
		["Gleisstumpf", Vector3(9.0, 5.0, -20.0), Vector3(0, 1.5, 0), "welt-18-gleisstumpf"],  # text-ok: Knotenname
		["Autobahn_Auffahrt", Vector3(30.0, 7.0, 190.0), Vector3(-10.0, 6.0, 40.0), "welt-18-autobahn"],  # text-ok: Knotenname
	]
	for a in aufnahmen:
		var k := bauer.get_node_or_null(str(a[0]))
		if k == null:
			print("WELT-BILD fehlt: %s" % a[0])
			continue
		var t: Transform3D = (k as Node3D).global_transform
		kamera.global_position = t * (a[1] as Vector3)
		kamera.look_at(t * (a[2] as Vector3), Vector3.UP)
		await _bild(ordner, str(a[3]))
	var frei := [[Vector3(-1092.0, 5.0, -45.0), Vector3(-1097.0, 0.0, 12.0), "welt-18-gleisreste"],
		[Vector3(14.0, 4.5, -158.0), Vector3(0.0, 2.5, -186.0), "welt-18-ampel"],
		[Vector3(190.0, 3.0, -1266.0), Vector3(330.0, 0.5, -1322.0), "welt-18-hohlweg"],
		[Vector3(-3480.0, 35.0, 160.0), Vector3(-4300.0, 45.0, -120.0), "welt-18-lindhafen"],
		[Vector3(-820.0, 2.6, 5.0), Vector3(-770.0, 0.0, -1.0), "welt-18-walbek-strasse"]]
	var promenade := bauer.get_node_or_null("Uferpromenade")
	if promenade != null:
		var pp: Vector3 = (promenade as Node3D).global_position
		frei.append([pp + Vector3(-60.0, 4.0, -6.0), pp + Vector3(0.0, 1.0, 3.0), "welt-18-promenade"])
	for gr in bauer.get_children():
		if str(gr.name).begins_with("Einfahrt_Garage") and gr is MultiMeshInstance3D and (gr as MultiMeshInstance3D).multimesh.instance_count > 0:  # text-ok: Knotenname
			var g: Transform3D = (gr as MultiMeshInstance3D).global_transform * (gr as MultiMeshInstance3D).multimesh.get_instance_transform(0)
			frei.append([g * Vector3(6.0, 4.0, -16.0), g * Vector3(-3.0, 1.0, 0.0), "welt-18-seegrund-einfahrt"])
			break
	if not bauer.haltestellen.is_empty():  # AP90: Wartende, Fussgaenger; AP91: Nahgras
		var h: Transform3D = bauer.haltestellen[0]
		frei.append([h * Vector3(3.5, 1.9, -6.5), h * Vector3(0, 1.0, 0), "welt-19-haltestelle"])
	frei.append([Vector3(300.0, 1.3, 1478.0), Vector3(345.0, 0.2, 1488.0), "welt-19-gras"])
	for art in 3:  # AP94: je Laubbaumart eine Nahaufnahme
		for gr in bauer.get_children():
			if str(gr.name).begins_with("Baum_%d_" % art) and (gr as MultiMeshInstance3D).multimesh.instance_count > 0:  # AP127: Kacheln  # text-ok: Knotenname
				var bt: Transform3D = (gr as MultiMeshInstance3D).global_transform * (gr as MultiMeshInstance3D).multimesh.get_instance_transform(0)
				var hoehe: float = bt.basis.get_scale().y
				frei.append([bt.origin + Vector3(hoehe * 1.3, hoehe * 0.35, hoehe * 1.1), bt.origin + Vector3(0, hoehe * 0.55, 0), "welt-20-baum-%d" % art])
				break
	# Runde 12 (AP103-AP106): Daecher je Region von schraeg oben, ein Wohnweg in Augenhoehe, Cafegaeste, Bank, Begegnung
	var regionen_gesehen := {}
	for ww in bauer.wohnwege:
		var region: String = ww[3]
		if regionen_gesehen.has(region):
			continue
		regionen_gesehen[region] = true
		var a: Vector2 = ww[0]
		var n: Vector2 = ww[1]
		var mitte: Vector2 = a + n * float(ww[2]) * 0.5
		var quer := Vector2(-n.y, n.x)
		var oben: Vector2 = a + n * float(ww[2]) * 0.15 + quer * 34.0
		frei.append([Vector3(oben.x, 24.0, oben.y), Vector3(mitte.x, 4.0, mitte.y), "welt-22-daecher-" + region])
		if region == "seegrund":
			var auge: Vector2 = a + n * 6.0 + quer * 1.2
			frei.append([Vector3(auge.x, 1.75, auge.y), Vector3(mitte.x + n.x * 20.0, 1.2, mitte.y + n.y * 20.0), "welt-22-siedlung"])
	var cafe := bauer.get_node_or_null("Front_cafe_dorneblick")
	if cafe != null:
		var ct: Transform3D = (cafe as Node3D).global_transform
		frei.append([ct * Vector3(17.0, 2.2, -9.0), ct * Vector3(10.0, 0.7, -3.0), "welt-22-cafegaeste"])
	for bl in bauer.baenke_lagen:  # erste Bank mit zwei Leuten (Hash wie welt_ortsbild._sitzende)
		var bt: Transform3D = bl
		if WeltBauer._hash(Vector2(bt.origin.x, bt.origin.z), 101.0) < 0.19:
			frei.append([bt * Vector3(0.6, 1.6, -4.2), bt * Vector3(0, 0.8, 0), "welt-22-bank"])
			break
	for f in frei:
		kamera.global_position = f[0]
		kamera.look_at(f[1], Vector3.UP)
		await _bild(ordner, str(f[2]))
	if bauer.menschen != null and bauer.menschen.stehender() >= 0:
		# Begegnung: der Spieler steht 2,4 m seitlich neben einem Redenden, der dreht sich um und gruesst
		var i := bauer.menschen.stehender()
		var o := bauer.menschen.lage(i)
		var seitlich := Vector3(cos(bauer.menschen.blick(i)), 0, -sin(bauer.menschen.blick(i)))
		var sp := o + seitlich * 2.4
		bauer.menschen.bildlauf_spieler = sp
		for k in 16:
			bauer.menschen.aktualisieren(0.11, sp, true)
		kamera.global_position = o + seitlich * 5.2 + Vector3(0, 1.9, 0)
		kamera.look_at(o + Vector3(0, 1.45, 0), Vector3.UP)
		await _bild(ordner, "welt-22-begegnung")
		bauer.menschen.bildlauf_spieler = Vector3(INF, 0, 0)
		print("WELT-MENSCHEN %s gedreht=%d gruesse=%d" % [str(bauer.statistik.get("ortsbild", {}).get("menschen", {})),
			bauer.menschen.gedreht_zahl(), bauer.menschen.gruesse])
	await _bilder_runde13(ordner)
	await _bilder_runde14(ordner)
	print("WELT-HAEUSER siedlungen=%s" % str(bauer.statistik.get("siedlungen", {})))
	print("WELT-ORTSBILD %s" % str(bauer.statistik.get("ortsbild", {})))


## Runde 13 (AP107-AP109): Vorgarten mit Tor, Garten hinter dem Haus, Spielplatz mit Kindern, Balkone, Blumenkaesten
## und ein Hund an der Leine mit dem Satz des Halters. Die Leute stehen dafuer auf 12 Uhr (Tagesablauf).
func _bilder_runde13(ordner: String) -> void:
	print("WELT-UHR vorher %.0f" % Licht.uhr_minuten)
	var minute_vorher := _licht_minute
	_licht_minute = INF  # die Spieluhr stellt sonst im naechsten Bild die alte Zeit wieder her
	Licht.tageszeit(720.0)
	if bauer.menschen != null:
		bauer.menschen.uhr_setzen(720.0)
	var b: Dictionary = bauer.gaerten_beispiele
	var frei: Array = []
	if b.has("vorgarten"):
		var t: Transform3D = b["vorgarten"]
		frei.append([t * Vector3(3.5, 1.8, -9.5), t * Vector3(0, 1.0, -1.0), "welt-23-vorgarten"])
	if b.has("garten"):
		var t: Transform3D = b["garten"]
		frei.append([t * Vector3(-4.0, 3.2, 9.0), t * Vector3(0, 0.6, -3.0), "welt-23-garten"])
	if not bauer.spielplaetze.is_empty():
		var t: Transform3D = bauer.spielplaetze[0][0]
		frei.append([t * Vector3(-9.0, 3.0, -9.0), t * Vector3(-1.5, 0.6, 0.5), "welt-23-spielplatz"])
	if b.has("balkon"):
		var t: Transform3D = b["balkon"]
		var aussen := -t.basis.z
		var boden := Vector3(t.origin.x, 0, t.origin.z)
		frei.append([boden + aussen * 13.0 + t.basis.x * 6.0 + Vector3(0, 2.0, 0), boden + Vector3(0, t.origin.y + 1.0, 0), "welt-23-balkone"])
	if b.has("blumenkasten"):
		var t: Transform3D = b["blumenkasten"]
		frei.append([t * Vector3(2.5, -2.2, -7.5), t * Vector3(-1.0, 0.2, 0), "welt-23-blumenkaesten"])
	for f in frei:
		kamera.global_position = f[0]
		kamera.look_at(f[1], Vector3.UP)
		await _bild(ordner, str(f[2]))
	if verkehr != null and bauer.menschen != null:
		verkehr.fuss_angehalten = true
		for f in verkehr.fussgaenger:
			if int(f["hund"]) < 0 or not verkehr.fussgaenger_unterwegs(int(f["index"])) or not f.has("hund_lage"):
				continue
			var ort: Vector3 = f["lage"]
			if bauer._im_wasser(Vector2(ort.x, ort.z), 12.0):  # nicht auf einer Bruecke (Gehweg liegt dort hinter der Bruestung)
				continue
			var halter: Vector3 = f["lage"]
			var hund: Vector3 = f["hund_lage"]
			var quer := (hund - halter).normalized()
			# die Blase bleibt fuer das Bild stehen (der Software-Renderer braucht bis zu 2 s je Bild, sonst ist sie weg)
			bauer.menschen.sagen(halter + Vector3(0, 1.75 * float(f["groesse"]) + 0.45, 0), T.t("welt.hund_tut_nichts.zeile"), true, 60.0)
			var hm: MultiMesh = verkehr._hund_mm.multimesh
			print("WELT-HUND halter=%d hund=%d lage=%s hund_lage=%s sichtbar=%d/%d fuss=%d/%d spieler=%.0fm" % [int(f["index"]), int(f["hund"]),
				str(halter), str(hund), hm.visible_instance_count, hm.instance_count, verkehr._fuss_mm.multimesh.visible_instance_count,
				verkehr.aktive_fussgaenger, Vector2(halter.x, halter.z).distance_to(Vector2(spieler().global_position.x, spieler().global_position.z))])
			kamera.global_position = halter + quer * 3.6 + (hund - halter).cross(Vector3.UP).normalized() * 2.0 + Vector3(0, 1.6, 0)
			kamera.look_at((halter + hund) * 0.5 + Vector3(0, 0.7, 0), Vector3.UP)
			await _bild(ordner, "welt-23-hund")
			break
		verkehr.fuss_angehalten = false
	print("WELT-GAERTEN %s beispiele=%s" % [str(bauer.statistik.get("gaerten", {})), str(b.keys())])
	if verkehr != null and bauer.menschen != null:
		print("WELT-TAGESABLAUF fussgaenger=%d/%d hunde=%d menschen_da=%d/%d" % [verkehr.aktive_fussgaenger, verkehr.fussgaenger.size(),
			verkehr._hunde_bis[-1], bauer.menschen.anwesend(), bauer.menschen.anzahl()])
	_licht_minute = minute_vorher


## Runde 14 (AP110-AP112): Wochenmarkt (Mittwoch im Mai, 10 Uhr), Hafenfest (Samstag im Juni, 20:30 Uhr),
## Innungsstand (Donnerstag im Januar, 11 Uhr), Rohbau mit Kran und Leitungsbau (Dienstag, 10 Uhr). Uhr, Wochentag
## und Monat stehen fuer jede Aufnahme fest und werden danach zurueckgesetzt.
func _bilder_runde14(ordner: String) -> void:
	var tag_vorher := Licht.wochentag
	var monat_vorher := Licht.monat
	var minute_vorher := _licht_minute
	_licht_minute = INF
	var aufnahmen: Array = []  # [Wochentag, Monat, Minuten, Kamera, Ziel, Name]
	var platz := bauer.get_node_or_null("Kippenfeld_Pflaster")
	if platz != null:
		var c: Vector3 = (platz as Node3D).position
		aufnahmen.append([2, 5, 600.0, c + Vector3(-19.0, 3.6, -2.0), c + Vector3(0, 1.0, 0.5), "welt-24-markt"])
		aufnahmen.append([5, 6, 1230.0, c + Vector3(-30.0, 9.0, -34.0), c + Vector3(0, 2.0, 4.0), "welt-24-hafenfest"])
		aufnahmen.append([3, 1, 660.0, c + Vector3(-6.0, 3.2, -33.0), c + Vector3(2.5, 1.2, -22.5), "welt-24-innung"])
	var b: Dictionary = bauer.gaerten_beispiele
	if b.has("baustelle"):
		var t: Transform3D = b["baustelle"]
		aufnahmen.append([1, 4, 600.0, t * Vector3(10.0, 6.0, -22.0), t * Vector3(0, 2.5, 0), "welt-24-baustelle"])
		aufnahmen.append([1, 4, 600.0, t * Vector3(26.0, 4.0, -30.0), t * Vector3(-6.5, 13.0, 5.5), "welt-24-kran"])
	if b.has("leitungsbau"):
		var t: Transform3D = b["leitungsbau"]
		aufnahmen.append([1, 4, 600.0, t * Vector3(-8.0, 3.2, -9.0), t * Vector3(1.0, 0.5, 0.5), "welt-24-leitungsbau"])
	for a in aufnahmen:
		Licht.wochentag = int(a[0])
		Licht.monat = int(a[1])
		Licht.tageszeit(float(a[2]))
		var zustand := bauer.ortsleben.aktualisieren()
		if bauer.menschen != null:
			bauer.menschen.uhr_setzen(float(a[2]))
		kamera.global_position = a[3]
		kamera.look_at(a[4], Vector3.UP)
		await _bild(ordner, str(a[5]))
		print("WELT-ORTSLEBEN %s zustand=%s menschen_da=%d" % [str(a[5]), str(zustand), bauer.menschen.anwesend() if bauer.menschen != null else -1])
	print("WELT-PLATZ %s" % str(bauer.statistik.get("platzleben", {})))
	print("WELT-BAU %s" % str(bauer.statistik.get("baustellen", {})))
	Licht.wochentag = tag_vorher
	Licht.monat = monat_vorher
	_licht_minute = minute_vorher
	bauer.ortsleben.aktualisieren()


## Dreiecke eines Knotens samt Kindern; MultiMesh zaehlt Mesh x Instanzen (nur Diagnose, AP127).
static func _dreiecke_baum(n: Node) -> int:
	var s := 0
	var mesh: Mesh = null
	var mal := 1
	if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
		mesh = (n as MultiMeshInstance3D).multimesh.mesh
		mal = (n as MultiMeshInstance3D).multimesh.instance_count
	elif n is MeshInstance3D:
		mesh = (n as MeshInstance3D).mesh
	if mesh != null:
		for f in mesh.get_surface_count():
			var a := mesh.surface_get_arrays(f)
			var idx = a[Mesh.ARRAY_INDEX]
			s += mal * ((idx.size() if idx != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3)
	for k in n.get_children():
		s += _dreiecke_baum(k)
	return s


## Vertikalscheibe (V31, Kap. 05c; Vorschlag Claude 2026-12-03): feste Kameras fuer Vorher/Nachher in beiden Renderern.
## Hof bei Tag (12 Uhr) und am Abend (19:00 und 19:35) aus derselben Kamera, ein Hofauto aus 3 m, die Spielfigur aus 3 m,
## dazu Zeichenaufrufe, Dreiecke und Bildzeit am Hof. Aufruf: welt.tscn -- --welt-bilder <ordner> --bilder-nur scheibe
func _bilder_scheibe(ordner: String) -> void:
	var minute_vorher := _licht_minute
	_licht_minute = INF
	var hof := bauer.get_node_or_null("HofDornegg") as Node3D
	if hof == null:
		print("SCHEIBE fehlt: HofDornegg")
		return
	if _argument("--scheibe-liste") != "":  # AP127: Dreiecke je Knoten der Welt (Mesh x Instanzen), die groessten zuerst
		var tabelle: Array = []
		for k in bauer.get_children():
			var d := _dreiecke_baum(k)
			if d > 0:
				var zusatz := ""
				if str(k.name).begins_with("@") and k is MeshInstance3D:  # namenlose Netze: Art und Lage zeigen
					var mk := k as MeshInstance3D
					zusatz = " [%s Lage=%s Groesse=%s]" % [mk.mesh.get_class() if mk.mesh else "-", str(mk.global_position), str(mk.get_aabb().size)]  # text-ok: Debug
				tabelle.append([d, str(k.name) + zusatz])
		for k in get_children():  # AP134: auch alles ausser der Weltgeometrie (Hof, Autos, Figuren): Grundstock der Hofkamera
			if k != bauer:
				var dh := _dreiecke_baum(k)
				if dh > 0:
					var lage_k := str((k as Node3D).global_position) if k is Node3D else "-"
					var mesh_k := str((k as MeshInstance3D).mesh) if k is MeshInstance3D else ""
					tabelle.append([dh, "SZENE " + str(k.name) + " " + k.get_class() + " " + lage_k + " " + mesh_k.left(60)])  # text-ok: Debug
		for k in hof.get_children():
			var dh2 := _dreiecke_baum(k)
			if dh2 > 0:
				tabelle.append([dh2, "HOF " + str(k.name)])
		tabelle.sort()
		tabelle.reverse()
		for z in mini(tabelle.size(), int(_argument("--scheibe-liste")) if int(_argument("--scheibe-liste")) > 1 else 25):
			print("SCHEIBE-LISTE %9d %s" % [tabelle[z][0], tabelle[z][1]])
	if _argument("--scheibe-ablation") != "":  # AP130: Dreiecke je Gruppe am Hof, indem Knoten nach Namensanfang nacheinander ausgeblendet werden
		Licht.tageszeit(720.0)
		var htt := hof.global_transform
		kamera.global_position = htt * Vector3(-17.0, 6.0, -1.0)
		kamera.look_at(htt * Vector3(23.0, 1.0, 16.0), Vector3.UP)
		for i in 90:  # AP142: lange Wartezeit, sonst steigen die Zaehler noch (Shader und Meshes laden nach)
			await get_tree().process_frame
		var vorher := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		var vorher_dc := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		print("ABLATION start Dreiecke=%d" % vorher)
		var wkl: Array = []
		for wk in bauer.get_children():  # AP142: Oberknoten der Welt mit Zahl der Geometrie-Knoten darunter
			var anz := 0
			var stapel_k: Array = [wk]
			while not stapel_k.is_empty():
				var nk: Node = stapel_k.pop_back()
				stapel_k.append_array(nk.get_children())
				if nk is GeometryInstance3D:
					anz += 1
			wkl.append([anz, str(wk.name)])
		wkl.sort()
		wkl.reverse()
		for e in wkl.slice(0, 50):
			print("WELTKIND %5d  %s" % [e[0], e[1]])
		var praefixe: Array = _argument("--scheibe-ablation").split(",")
		if praefixe == ["auto"] or praefixe == ["autodc"]:  # Gruppen nach Namen ohne Zahlenanhang, die mit den meisten Dreiecken (autodc: Knoten) zuerst
			var summe := {}
			var rx := RegEx.create_from_string("(_-?\\d+)+$")
			for k in bauer.get_children():
				var gn := rx.sub(str(k.name), "")
				summe[gn] = int(summe.get(gn, 0)) + (_dreiecke_baum(k) if praefixe == ["auto"] else 1)
			var rang: Array = []
			for gn in summe:
				rang.append([summe[gn], gn])
			rang.sort()
			rang.reverse()
			if _argument("--scheibe-ablation") == "autodc":  # nur die Rangliste der Knotenzahlen je Gruppe, dann Ende
				for r in mini(rang.size(), 60):
					print("KNOTEN %5d  %s" % [rang[r][0], rang[r][1]])
				return
			praefixe = []
			for r in mini(rang.size(), 60):
				praefixe.append(rang[r][1])
		for praefix in praefixe:
			for k in bauer.get_children() + get_children():
				if str(k.name).begins_with(praefix) and k is Node3D:
					(k as Node3D).visible = false
			for i in 10:
				await get_tree().process_frame
			var jetzt := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			var jetzt_dc := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			print("ABLATION ohne %-24s Dreiecke=%d (minus %d) DrawCalls=%d (minus %d)" % [praefix, jetzt, vorher - jetzt, jetzt_dc, vorher_dc - jetzt_dc])
			vorher = jetzt
			vorher_dc = jetzt_dc
		return
	if _argument("--scheibe-dc") != "":  # AP142: geschaetzte Zeichenaufrufe je Gruppe: Knoten in Sichtweite und vor der Kamera (Hofkamera)
		Licht.tageszeit(720.0)
		var htd := hof.global_transform
		kamera.global_position = htd * Vector3(-17.0, 6.0, -1.0)
		kamera.look_at(htd * Vector3(23.0, 1.0, 16.0), Vector3.UP)
		for i in 10:
			await get_tree().process_frame
		var vor := -kamera.global_transform.basis.z
		var zaehl := {}
		var rxd := RegEx.create_from_string("(_-?\\d+)+$")
		var pend: Array = get_children()  # ganze Welt (auch Hof, Verkehr, Figuren)
		while not pend.is_empty():
			var kn: Node = pend.pop_back()
			pend.append_array(kn.get_children())
			if not (kn is GeometryInstance3D) or not (kn as Node3D).is_visible_in_tree():
				continue
			var gi := kn as GeometryInstance3D
			var mitte := gi.global_transform * gi.get_aabb().get_center()
			var dd := mitte.distance_to(kamera.global_position)
			var vor_ok := (mitte - kamera.global_position).normalized().dot(vor) > 0.2 or dd < 60.0
			var ende := gi.visibility_range_end
			var beg := gi.visibility_range_begin
			var sichtbar := (ende <= 0.0 or dd <= ende) and dd >= beg
			var nur_s := gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			var name_g := rxd.sub(str(kn.name), "")
			if str(kn.name) == "Gebacken":  # text-ok: Knotenname
				name_g = "Gebacken in " + rxd.sub(str(kn.get_parent().get_parent().name), "") + "/" + rxd.sub(str(kn.get_parent().name), "")  # text-ok: Knotenname
			if not zaehl.has(name_g):
				zaehl[name_g] = [0, 0, 0]
			var flaechen := 1
			if gi is MeshInstance3D and (gi as MeshInstance3D).mesh != null:
				flaechen = maxi(1, (gi as MeshInstance3D).mesh.get_surface_count())
			elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null and (gi as MultiMeshInstance3D).multimesh.mesh != null:
				flaechen = maxi(1, (gi as MultiMeshInstance3D).multimesh.mesh.get_surface_count())
			if sichtbar and (vor_ok or gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF):
				zaehl[name_g][0] += flaechen
				if nur_s:
					zaehl[name_g][2] += 1
			elif sichtbar:
				zaehl[name_g][1] += 1
		var rang_d: Array = []
		for gn in zaehl:
			rang_d.append([zaehl[gn][0], gn, zaehl[gn][2]])
		rang_d.sort()
		rang_d.reverse()
		for r in mini(rang_d.size(), 45):
			print("DCSCHAETZ %4d (davon nur Schatten %3d)  %s" % [rang_d[r][0], rang_d[r][2], rang_d[r][1]])
		return
	if _argument("--scheibe-nur") != "":  # AP134: alle Weltknoten aus, dann jede grosse Gruppe allein einblenden (sichtbare Dreiecke je Gruppe)
		Licht.tageszeit(720.0)
		get_window().size = Vector2i(320, 180)  # Dreiecke haengen nicht von der Aufloesung ab, kleine Bilder sind schneller
		var htn := hof.global_transform
		kamera.global_position = htn * Vector3(-17.0, 6.0, -1.0)
		kamera.look_at(htn * Vector3(23.0, 1.0, 16.0), Vector3.UP)
		var gruppen_n := {}
		var statisch := {}
		var rxn := RegEx.create_from_string("(_-?\\d+)+$")
		for k in bauer.get_children():
			if k is Node3D:
				var gn := rxn.sub(str(k.name), "")
				if not gruppen_n.has(gn):
					gruppen_n[gn] = []
					statisch[gn] = 0
				gruppen_n[gn].append(k)
				statisch[gn] += _dreiecke_baum(k)
				(k as Node3D).visible = false
		var basis_n := await _stabile_dreiecke()
		print("NUR basis (ohne Weltknoten) Dreiecke=%d" % basis_n)
		var ergebnis: Array = []
		for gn in gruppen_n:
			if int(statisch[gn]) < 3000:
				continue
			for k in gruppen_n[gn]:
				(k as Node3D).visible = true
			var n := await _stabile_dreiecke()
			ergebnis.append([n - basis_n, int(statisch[gn]), gn, gruppen_n[gn].size()])
			for k in gruppen_n[gn]:
				(k as Node3D).visible = false
		ergebnis.sort()
		ergebnis.reverse()
		for e in ergebnis:
			print("NUR sichtbar %8d  gesamt %9d  Knoten %4d  %s" % [e[0], e[1], e[3], e[2]])
		return
	var ht := hof.global_transform  # Hof lokal: x 0..46, z 0..34 (hof_bauer.gd)
	var hof_kamera := [ht * Vector3(-17.0, 6.0, -1.0), ht * Vector3(23.0, 1.0, 16.0)]  # von der Walbeker Strasse, ohne Strassenbaum im Bild
	if _argument("--scheibe-suche") != "":  # einmalig: vier Ecken, um die Kamera mit Blick von der Strasse zu waehlen
		var ecken := [Vector3(-9.0, 7.5, -11.0), Vector3(55.0, 7.5, -11.0), Vector3(-9.0, 7.5, 45.0), Vector3(55.0, 7.5, 45.0)]
		Licht.tageszeit(720.0)
		for i in ecken.size():
			kamera.global_position = ht * ecken[i]
			kamera.look_at(ht * Vector3(23.0, 1.5, 15.0), Vector3.UP)
			await _bild(ordner, "scheibe-suche-%d" % i)
	for zeit in [[720.0, "scheibe-1-hof-tag"], [1140.0, "scheibe-2-hof-abend"], [1175.0, "scheibe-2b-hof-1935"]]:
		Licht.tageszeit(float(zeit[0]))
		_uhr_fest = float(zeit[0])  # AP127: HUD-Uhr zeigt die Zeit des Lichts
		if bauer.menschen != null:
			bauer.menschen.uhr_setzen(float(zeit[0]))
		kamera.global_position = hof_kamera[0]
		kamera.look_at(hof_kamera[1], Vector3.UP)
		await _bild(ordner, str(zeit[1]))
		if zeit[0] == 720.0:  # Messung am Hof: 60 Bilder, Software-Renderer, also nur Zeichenaufrufe und Dreiecke vergleichen
			var start_us := Time.get_ticks_usec()
			for i in 60:
				await get_tree().process_frame
			print("SCHEIBE-MESSUNG DrawCalls=%d Dreiecke=%d Bildzeit=%.1fms" % [
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
				float(Time.get_ticks_usec() - start_us) / 60.0 / 1000.0])
	Licht.tageszeit(720.0)
	if autos.size() > 1:
		var hofauto: Node3D = autos[1]
		kamera.global_position = hofauto.global_transform * Vector3(1.5, 1.25, 2.7)
		kamera.look_at(hofauto.global_transform * Vector3(0, 0.75, 0.2), Vector3.UP)
		await _bild(ordner, "scheibe-3-auto-nah")
	if _requisit_ort != Vector3.INF:
		kamera.global_position = _requisit_ort + Vector3(1.5, 1.7, 5.5)
		kamera.look_at(_requisit_ort + Vector3(-0.3, 0.5, 0), Vector3.UP)
		await _bild(ordner, "scheibe-5-requisit-nah")
	if _baum_ort != Vector3.INF:
		kamera.global_position = _baum_ort + Vector3(3.0, 2.0, 12.0)
		kamera.look_at(_baum_ort + Vector3(3.2, 3.2, 0), Vector3.UP)
		await _bild(ordner, "scheibe-6-baum-nah")
	if _argument("--scheibe-autos") != "":  # AP129e: Meshy-Autos aus der Naehe (parkend und im Verkehr)
		for aid in _argument("--scheibe-autos").split(","):
			var an := find_child(aid, true, false) as Node3D
			if an == null:
				print("SCHEIBE-AUTO fehlt: ", aid)
				continue
			var vorn := 6.0 if aid.begins_with("Verkehr") else -6.0  # Front: Verkehrsauto +Z, parkend lokal -Z  # text-ok: Knotenname
			kamera.global_position = an.global_transform * Vector3(2.0, 1.6, vorn)
			kamera.look_at(an.global_position + Vector3(0, 0.7, 0), Vector3.UP)
			await _bild(ordner, "scheibe-8-" + aid)
	if _argument("--scheibe-kamera") != "":  # AP132: freie Kameras "x,y,z,zx,zy,zz;..." (Strassenbilder der Hausreihen)
		var kn := 0
		for ka in _argument("--scheibe-kamera").split(";"):
			var w: PackedStringArray = ka.split(",")
			if w.size() < 6:
				continue
			kamera.global_position = Vector3(float(w[0]), float(w[1]), float(w[2]))
			kamera.look_at(Vector3(float(w[3]), float(w[4]), float(w[5])), Vector3.UP)
			kn += 1
			await _bild(ordner, "scheibe-8-kamera-" + str(kn))
			for i in 10:  # AP138: Messung auch an der freien Kamera (Hof sieht keine Linden in der Naehe)
				await get_tree().process_frame
			print("SCHEIBE-KAMERA %d DrawCalls=%d Dreiecke=%d" % [kn,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	if _argument("--scheibe-orte") != "":  # AP129e: Ortsgebaeude einzeln von der Strassenseite (Meshy-Haeuser pruefen)
		for oid in _argument("--scheibe-orte").split(","):
			if not bauer.ort_positionen.has(oid):
				continue
			var op: Vector3 = bauer.ort_positionen[oid]
			var ob := Basis(Vector3.UP, float(bauer.ort_drehung.get(oid, 0.0)))
			var oh := 10.0
			var od := 34.0
			for oo in bauer.karte["orte"]:
				if oo["id"] == oid and bauer.karte["gebaeudearten"].has(oo.get("gebaeude", "")):
					var oa: Dictionary = bauer.karte["gebaeudearten"][oo["gebaeude"]]
					oh = float(oa["hoehe"])
					od = maxf(float(oa["breite"]), float(oa["tiefe"])) * 0.5 + float(oa["tiefe"]) * 0.5 + 16.0
			kamera.global_position = op + ob * Vector3(od * 0.3, oh * 0.8 + 2.0, -od)
			kamera.look_at(op + Vector3(0, oh * 0.35, 0), Vector3.UP)
			await _bild(ordner, "scheibe-7-ort-" + oid)
			kamera.global_position = op + Vector3(0, 90.0, 0.1)  # AP140: Luftbild des Ortes (Gebaeude und Hausreihen ueberlappen?)
			kamera.look_at(op, Vector3.FORWARD)
			await _bild(ordner, "scheibe-7b-luft-" + oid)
	if figur == null:
		_aus_oder_einsteigen()
	if figur != null:
		for i in 20:
			await get_tree().physics_frame
		var vorn := Vector3(sin(figur.modell.rotation.y), 0, cos(figur.modell.rotation.y))
		var mitte := figur.global_position + Vector3(0, 1.1, 0)
		kamera.global_position = mitte + vorn * 3.0 + vorn.cross(Vector3.UP) * 0.8 + Vector3(0, 0.35, 0)
		kamera.look_at(mitte, Vector3.UP)
		await _bild(ordner, "scheibe-4-figur-nah")
	_licht_minute = minute_vorher


## Bildmodus der Probefahrt: ein Angebot aus einem neuen Spiel wird probegefahren - anfahren bis ueber 60, geradeaus
## halten, Vollgas, Vollbremsung - und die Pruefliste wird ausgegeben (Pruefung mit echter Fahrphysik).
func _probefahrt_vorbereiten_fuer_bilder() -> void:
	var spiel := KernSpiel.new("probefahrt-bilder", Daten.k("preismodell"), Daten.k("kanon"), KernSpiel.SPIELMODUS,
		Daten.k("quests"), Daten.k("verhandlung"))
	var a: Dictionary = spiel.angebote[0]
	a["fahrzeug"]["zustand"].merge({"motor": 2, "fahrwerk": 2, "reifen": 2, "getriebe": 3, "bremsen": 4}, true)
	ProbefahrtAuftrag.starte(a["id"], a["fahrzeug"], a["id"])


func _mache_probefahrt_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	# auf die lange Landstrasse nach Lindhafen setzen
	var s: Dictionary = bauer.karte["strassen"].filter(func(x): return x["id"] == "verbindung_landstrasse_lindhafen")[0]
	var p: Vector2 = WeltBauer.punkt_auf_linie(s["linie"], 0.1)[0]
	var r: Vector2 = (WeltBauer.punkt_auf_linie(s["linie"], 0.2)[0] - p).normalized()
	aktiv.setze(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), Vector3(p.x, 0.6, p.y)))
	aktiv.handbremse = false
	for i in 30:
		await get_tree().physics_frame
	aktiv.gas = 1.0
	for i in 60 * 22:
		await get_tree().physics_frame
	aktiv.gas = 0.0
	aktiv.bremse = 1.0
	for i in 60 * 6:
		await get_tree().physics_frame
	aktiv.bremse = 0.0
	_hud_takt = 0.0
	await _bild(ordner, "probefahrt-1-liste")
	print("PROBEFAHRT-FERTIG erledigt=%s strecke=%dm zaehlt=%s spuerbar=%s" % [probe_liste.erledigt_fuer_kern(),
		int(probe_liste.strecke_m), probe_liste.zaehlt(), spuerbar])
	ProbefahrtAuftrag.leeren()
	get_tree().quit()


## Bildmodus der Orte: an jeden Ort fahren (versetzen), anhalten, das Feld zeigen; an Pruefstelle und Aufbereitung
## die Handlung ausloesen. Gespeichert wird nichts.
func _mache_orte_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	var p: Dictionary = KernSpiel._suche(spiel.bestand, aktiv.fid)
	p["fahrzeug"]["hu_gueltig"] = false
	p["fahrzeug"]["zustand"].merge({"motor": 4, "reifen": 4, "lack": 4}, true)
	if spiel.konfig.get("zweigbetriebe", false):
		spiel.zweig["offen"].append("zweigbetrieb_grauthal")  # Bauzeit ueberspringen: das Feld soll den offenen Zweig zeigen
	var ergebnisse: Array = []
	for i in ortsaktionen.size():
		var e: Dictionary = ortsaktionen[i]
		var ein: Vector3 = e["einfahrt"]
		var r: Vector2 = e["richtung"]
		aktiv.setze(Transform3D(Basis(Vector3.UP, atan2(r.x, r.y)), ein + Vector3(0, 0.6, 0)))
		aktiv.handbremse = true
		for k in 90:
			await get_tree().physics_frame
		kamera_art = 0
		_kamera_setzen(true)
		_ort_takt = 0.0
		await get_tree().physics_frame
		await get_tree().physics_frame
		await _bild(ordner, "orte-%d-%s" % [i + 1, e["ort"]])
		if e["aktion"] in ["hu", "bank", "markt"] or e["ort"] in ["reifenhaus_jandt", "zweigbetrieb_grauthal"]:
			_ort_erste()
			ergebnisse.append("%s:%s" % [e["aktion"], ort_meldung.left(40)])
			await _bild(ordner, "orte-%d-%s-danach" % [i + 1, e["ort"]])
		else:
			ergebnisse.append("%s:%s" % [e["aktion"], "feld" if ort_panel.visible else "kein_feld"])
	print("ORTE-FERTIG orte=%d %s" % [ortsaktionen.size(), ergebnisse])
	get_tree().quit()


## Bildmodus Standorte (AP49): Zweigbetrieb Grauthal offen mit Pylon, Oberdorne im Bau, eigenes Autohaus auf der
## Baulücke, Verkaufsplatz auf dem Lagerplatz, Baustelle auf der Freifläche Bockwiesen; je ein Bild von schräg oben.
func _mache_standort_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	spiel.kasse_cent = 2000000000
	spiel.konfig["rangaufstieg"] = false
	spiel.zweig["offen"].append("zweigbetrieb_grauthal")
	spiel.zweig["im_bau"].append({"standort": "zweigbetrieb_oberdorne", "rest_tage": 37, "kosten_cent": 0})
	for gid in ["bauluecke_grauthal", "lagerplatz_walbek", "freiflaeche_bockwiesen"]:
		spiel.befehl({"art": "grundstueck", "grundstueck": gid, "aktion": "kaufen"})
	spiel.befehl({"art": "standort_bauen", "grundstueck": "bauluecke_grauthal", "typ": "autohaus"})
	spiel.befehl({"art": "standort_bauen", "grundstueck": "lagerplatz_walbek", "typ": "verkaufsplatz"})
	for b in spiel.standortbau["im_bau"]:
		b["rest_tage"] = 1
	spiel._standortbau_tag()
	spiel.befehl({"art": "standort_bauen", "grundstueck": "freiflaeche_bockwiesen", "typ": "autohaus"})
	spiel.standortbau["stufen"]["eigen_bauluecke_grauthal"] = ["werbepylon", "schauraum"]
	spiel.standortbau["stufen"]["zweigbetrieb_grauthal"] = ["werbepylon"]
	standorte.zeige(spiel)
	aktiv.handbremse = true
	for i in 20:
		await get_tree().physics_frame
	kamera_fest = true
	kamera.projection = Camera3D.PROJECTION_PERSPECTIVE
	var ziele := [["zweigbetrieb_grauthal", bauer.ort_positionen.get("zweigbetrieb_grauthal", Vector3.ZERO)],
		["zweigbetrieb_oberdorne", bauer.ort_positionen.get("zweigbetrieb_oberdorne", Vector3.ZERO)]]
	for gid in ["bauluecke_grauthal", "lagerplatz_walbek", "freiflaeche_bockwiesen"]:
		ziele.append([gid, bauer.grundstueck_lagen[gid]["mitte"]])
	for z in ziele:
		var m: Vector3 = z[1]
		kamera.global_position = m + Vector3(34.0, 26.0, 34.0)
		kamera.look_at(m + Vector3(0, 2.0, 0), Vector3.UP)
		await _bild(ordner, "standort-" + str(z[0]))
	get_tree().quit()


func _bild(ordner: String, name: String) -> void:
	for f in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ordner.path_join(name + ".png"))
	print("Bild: " + name)


## Bildmodus Anreise (AP21): Start, dann direkt vor den Hof gesetzt, anhalten, Ankunft.
func _mache_anreise_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	for i in 20:
		await get_tree().physics_frame
	print("ANREISE-START Entfernung=%d" % int(ziel_entfernung()))
	await _bild(ordner, "anreise-1-start")
	aktiv.setze(Transform3D(Basis(Vector3.UP, PI * 0.5), ziel_pos + Vector3(-30, 0.6, 0)))
	_kamera_setzen(true)
	await _bild(ordner, "anreise-2-vor-dem-hof")
	aktiv.setze(Transform3D(Basis(Vector3.UP, PI * 0.5), ziel_pos + Vector3(0, 0.6, 0)))
	for i in 60:
		await get_tree().physics_frame
	print("ANREISE-FERTIG angekommen=%s" % str(ziel_pos == Vector3.INF))
	get_tree().quit()


## Bildmodus Fahrt zum Verkaeufer (AP22): ein neues Spiel mit Spielfigur, Ziel beim ersten Angebot, Ankunft.
func _mache_verkaeufer_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	for i in 20:
		await get_tree().physics_frame
	print("VERKAEUFER-START Entfernung=%d" % int(ziel_entfernung()))
	await _bild(ordner, "verkaeufer-1-start")
	var vor := ziel_pos + Vector3(0, 0.6, 0) - aktiv.global_transform.basis.z * 20.0
	aktiv.setze(Transform3D(aktiv.global_transform.basis, vor))
	_kamera_setzen(true)
	await _bild(ordner, "verkaeufer-2-ankunft")
	aktiv.setze(Transform3D(aktiv.global_transform.basis, ziel_pos + Vector3(4, 0.6, 4)))
	for i in 60:
		await get_tree().physics_frame
	print("VERKAEUFER-FERTIG besucht=%s" % str(KernSpiel._suche(spiel.angebote, _bild_angebot).get("besucht", false)))
	get_tree().quit()


## Bildmodus Laufen (AP25): aussteigen, gehen, rennen, zurueck zum Auto, einsteigen.
func _mache_lauf_bilder(ordner: String) -> void:
	DirAccess.make_dir_recursive_absolute(ordner)
	aktiv.handbremse = true
	for i in 90:
		await get_tree().physics_frame
	var auto := aktiv
	print("LAUF auto steht: %.1f km/h" % aktiv.tempo_kmh())
	_aus_oder_einsteigen()
	print("LAUF aussteigen figur=%s" % str(figur != null))
	await _bild(ordner, "lauf-1-ausgestiegen")
	figur.blick_yaw = _kamera_yaw
	figur.eingabe = Vector2(0, 1)
	var start := figur.global_position
	for i in 180:
		await get_tree().physics_frame
	print("LAUF gehen %.1f m in 3 s, %.1f km/h" % [figur.global_position.distance_to(start), figur.tempo_kmh()])
	await _bild(ordner, "lauf-2-gehen")
	figur.rennen = true
	start = figur.global_position
	for i in 120:
		await get_tree().physics_frame
	print("LAUF rennen %.1f m in 2 s, %.1f km/h" % [figur.global_position.distance_to(start), figur.tempo_kmh()])
	await _bild(ordner, "lauf-3-rennen")
	figur.eingabe = Vector2.ZERO
	figur.rennen = false
	for i in 30:
		await get_tree().physics_frame
	_aus_oder_einsteigen()
	print("LAUF weit weg einsteigen=%s" % str(figur == null))
	figur.global_position = auto.global_position + auto.global_transform.basis.x * 2.0 + Vector3(0, 0.3, 0)
	for i in 10:
		await get_tree().physics_frame
	_aus_oder_einsteigen()
	print("LAUF-FERTIG eingestiegen=%s aktiv_ist_auto=%s" % [str(figur == null), str(aktiv == auto)])
	get_tree().quit()


## Dreiecke des letzten Bildes, gewartet bis zwei Bilder hintereinander denselben Wert liefern (Schattenstufen und Sichtweiten setzen sich erst nach einigen Bildern).
func _stabile_dreiecke() -> int:
	var letzte := -1
	for i in 40:
		await get_tree().process_frame
		var jetzt := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if jetzt == letzte and i >= 3:
			return jetzt
		letzte = jetzt
	return letzte
