class_name HofBauer
extends Node3D
## Baut den Hof aus daten/hof.json: Grundstueck, Stellplatzreihen mit Markierungen, Gebaeude,
## Werkstattplaetze und Einrichtung. Danach setzt er die Fahrzeuge aus fahrzeuge_graubox.json
## auf ihre Plaetze. Alles in Metern; nichts ist im Code festverdrahtet.

var platz_positionen: Dictionary = {}
var mit_fahrzeugen := true     ## false in der Weltansicht: dort stehen die Autos aus dem Spielstand
var ohne_umland := false       ## true in der Weltansicht: das Gelaende baut der WeltBauer   ## "reihe:nr" -> {pos: Vector3, drehung: float}
var statistik: Dictionary = {}
## Bau-Engine (AP27): Ausbaustand aus dem Kern ({fertig, baustellen, grundstueck_qm10}). null = Endzustand aus
## hof.json wie bisher (Graubox). Mit Ausbaustand steht nur, was fertig ist; Baustellen zeigen Bauzaun, Gerueste,
## Rohbau nach Fortschritt und bei Hallen einen Kran.
var ausbau: Variant = null
var mit_kollision := false     ## StaticBody fuer stehende Gebaeude (Weltansicht)
## Welche Ausbaustufe (K10) welches Bauteil aus hof.json oder ein Zusatzbauteil errichtet. Reihen: [Stufe, von, bis].
const REIHEN_STUFEN := {
	"ausstellung_vorn": [["start_geerbter_hof", 0, 7], ["achter_ausstellungsplatz", 7, 8]],
	"bestand_mitte": [["reihe_bestand_mitte_west", 0, 6], ["reihe_bestand_mitte_ost", 6, 10]],
	"bestand_hinten": [["reihe_bestand_hinten_west", 0, 6], ["reihe_bestand_hinten_ost", 6, 10]],
	"transporter": [["transporterreihe", 0, 3]],
	"kundenparkplatz": [["kundenparkplatz", 0, 4]],
}
const TEIL_STUFE := {
	"gebaeude:showroom": "schauraum_rohbau", "glasfront:showroom": "schauraum_glasfront",
	"gebaeude:werkstatt": "werkstatt_halle", "gebaeude:buero": "buero_anbau",
	"werkstatt:hebebuehne_1": "start_geerbter_hof", "werkstatt:hebebuehne_2": "hebebuehne_zwei",
	"einrichtung:einfahrt": "start_geerbter_hof", "einrichtung:preisschild_wand": "hofschild_strasse",
	"einrichtung:waschplatz": "waschplatz_befestigt", "einrichtung:mast_licht_1": "lichtmast_hofmitte",
	"einrichtung:mast_licht_2": "lichtmast_zweiter", "einrichtung:fahnenmast_1": "fahnenmasten",
	"einrichtung:fahnenmast_2": "fahnenmasten",
}
## Zusatzbauteile, die hof.json (Endzustand ohne Nachbarflaeche) nicht kennt; Lage Vorschlag (Claude).
## Hof lokal: x 0..46, z 0..34; das Nachbargrundstueck schliesst hinten an (z 34..47,5; 620 qm).
const NACHBAR_TIEFE := 13.5
const ZUSATZ := {
	"altgarage": {"stufe": "start_geerbter_hof", "art": "gebaeude", "pos": [19.0, 26.5], "groesse": [6.0, 9.0, 3.4],
		"farbe": "#8a8478", "bis": "werkstatt_halle"},
	"werkstatt_anbau": {"stufe": "werkstatt_anbau", "art": "gebaeude", "pos": [19.0, 36.0], "groesse": [12.0, 9.0, 4.6],
		"farbe": "#9aa0a8"},
	"nebengebaeude": {"stufe": "nebengebaeude", "art": "gebaeude", "pos": [3.0, 37.5], "groesse": [10.0, 7.0, 3.2],
		"farbe": "#b0a48c"},
	"reihe_nachbar_sued": {"stufe": "reihe_nachbar_sued", "art": "reihe", "pos": [33.0, 35.0], "anzahl": 5, "richtung": [0, 1]},
	"reihe_nachbar_nord": {"stufe": "reihe_nachbar_nord", "art": "reihe", "pos": [33.0, 41.5], "anzahl": 4, "richtung": [1, 0]},
	"reihe_nachbar_ost": {"stufe": "reihe_nachbar_ost", "art": "reihe", "pos": [14.0, 41.5], "anzahl": 4, "richtung": [1, 0]},
}
var _baustellen_schilder: Array = []
## Hofgestaltung (AP62, Vorschlag Claude 2026-12-01, Inhaber: "mach mit dem Hof weiter"): Pflaster auf den
## Stellflaechen, Gruenstreifen mit Hecke zur Strasse, Stabmattenzaun an Seiten und Rueckseite, Wimpelketten ueber der
## Ausstellungsreihe, Schaufenster mit Sprossen und Schriftzug. Nur Optik, keine Regelwirkung.
const BELAG := preload("res://shader/hof_belag.gdshader")
const GITTER := preload("res://shader/gitter.gdshader")
const BODEN_SHADER := preload("res://shader/boden.gdshader")
const PFLASTER_FARBE := Color(0.40, 0.40, 0.39)
const ASPHALT_FARBE := Color(0.235, 0.243, 0.255)
## Wimpelketten: Masten an der Strassenseite (x, z, Hoehe); die Kette haengt zwischen je zwei Nachbarn durch.
const WIMPEL_MASTEN := [[2.2, 1.6, 4.2], [13.8, 1.6, 4.2], [25.8, 1.6, 4.2], [36.5, 1.6, 4.2]]
const WIMPEL_FARBEN := [Color(0.86, 0.18, 0.15), Color(0.98, 0.80, 0.20), Color(0.16, 0.42, 0.82), Color(0.94, 0.94, 0.92),
	Color(0.20, 0.62, 0.32)]
const HECKE_TIEFE := 0.8
const ZAUN_HOEHE := 1.6


func baue() -> void:
	var hof: Dictionary = Daten.hof
	if hof.is_empty():
		push_error("HofBauer: keine Hofdaten")
		return

	var g: Dictionary = hof["grundstueck"]
	var breite := float(g["breite"])
	var tiefe := float(g["tiefe"])

	_grundflaeche(breite, tiefe)
	var nachbar := _zustand_stufe("nachbargrundstueck_gekauft")
	if nachbar[0] != "":
		_nachbarflaeche(breite, tiefe, nachbar)
	_gruenstreifen(hof, breite)
	_spiegelung(breite, tiefe)
	_zaun(breite, tiefe + (NACHBAR_TIEFE if nachbar[0] == "fertig" else 0.0))
	_wimpelketten()
	_reihen(hof)
	_gebaeude(hof)
	_werkstattplaetze(hof)
	_einrichtung(hof, breite, tiefe)
	if ausbau != null:
		_zusatz()
		_baustellen_beschriften()
	if mit_fahrzeugen:
		_fahrzeuge()
	if mit_kollision:  # AP161: in der Weltansicht bewegt sich am Hof nichts mehr
		Statisch.backe(self)

	statistik = {
		"grundstueck_qm": breite * tiefe,
		"stellplaetze": platz_positionen.size(),
		"fahrzeuge": _gezaehlt,
	}


var _gezaehlt := 0


func _grundflaeche(breite: float, tiefe: float) -> void:
	# Umland: grosse graugruene Flaeche, damit der Hof nicht im Nichts steht
	if not ohne_umland:
		var umland := _flaeche(Vector2(breite + 120.0, tiefe + 120.0), Color(0.30, 0.35, 0.28), 0.95)
		umland.position = Vector3(breite * 0.5, -0.04, tiefe * 0.5)
		add_child(umland)

	var asphalt := _flaeche(Vector2(breite, tiefe), ASPHALT_FARBE, 0.92)
	asphalt.material_override = _belag(ASPHALT_FARBE, false)
	asphalt.position = Vector3(breite * 0.5, 0.0, tiefe * 0.5)
	asphalt.name = "Asphalt"
	add_child(asphalt)

	# Randstein als schmaler heller Rahmen
	for seite in [Vector3(breite * 0.5, 0.02, 0.1), Vector3(breite * 0.5, 0.02, tiefe - 0.1)]:
		var kante := _box(Vector3(breite, 0.12, 0.2), Color(0.55, 0.55, 0.52), 0.9)
		kante.position = seite
		add_child(kante)
	for seite in [Vector3(0.1, 0.02, tiefe * 0.5), Vector3(breite - 0.1, 0.02, tiefe * 0.5)]:
		var kante2 := _box(Vector3(0.2, 0.12, tiefe), Color(0.55, 0.55, 0.52), 0.9)
		kante2.position = seite
		add_child(kante2)


## Neu bauen nach einer Aenderung des Ausbaustands (Weltansicht, Hof-Szene).
func neu_bauen(p_ausbau: Variant) -> void:
	ausbau = p_ausbau
	for k in get_children():
		remove_child(k)
		k.queue_free()
	platz_positionen.clear()
	_gezaehlt = 0
	baue()


## [art, fortschritt]: art "fertig", "bau" oder "" (nicht gebaut); fortschritt 0..1 auf der Baustelle.
func _zustand_stufe(stufe: String) -> Array:
	if ausbau == null or stufe == "":
		return ["fertig", 1.0]
	if stufe in ausbau["fertig"]:
		return ["fertig", 1.0]
	for b in ausbau["baustellen"]:
		if b["stufe"] == stufe:
			var dauer := maxf(1.0, float(KernAusbauDaten.STUFEN[stufe]["dauer_tage"]))
			return ["bau", clampf(1.0 - float(b["rest_tage"]) / dauer, 0.05, 0.95)]
	return ["", 0.0]


func _zustand(teil: String) -> Array:
	return _zustand_stufe(str(TEIL_STUFE.get(teil, "")))


func _reihen_stufe(reihe: String, i: int) -> String:
	for bereich in REIHEN_STUFEN.get(reihe, []):
		if i >= int(bereich[1]) and i < int(bereich[2]):
			return str(bereich[0])
	return ""


func _reihen(hof: Dictionary) -> void:
	var typen: Dictionary = hof["stellplatz_typen"]
	for r in hof["reihen"]:
		var typ: Dictionary = typen[r["typ"]]
		var pb := float(typ["breite"])
		var pl := float(typ["laenge"])
		var markierung := Color.from_string(String(typ["farbe_markierung"]), Color.WHITE)
		var ursprung := _vec(r["ursprung"])
		var richtung := _vec(r["richtung"]).normalized()
		var drehung := float(r["ausrichtung_grad"])
		var quer := Vector3(richtung.z, 0, -richtung.x)   # senkrecht zur Reihenrichtung

		for i in int(r["anzahl"]):
			var mitte: Vector3 = ursprung + richtung * (pb * (i + 0.5)) + quer * (-pl * 0.5)
			mitte.y = 0.0
			var z := _zustand_stufe(_reihen_stufe(r["id"], i))
			if z[0] == "":
				continue
			if z[0] == "bau":
				_platz_baustelle(mitte, pb, pl, drehung)
				continue
			# Bodenplatte des Stellplatzes: Betonsteinpflaster (hof.json belag.stellflaeche), Ausstellung etwas waermer
			var platte := _flaeche(Vector2(pb - 0.08, pl - 0.08), PFLASTER_FARBE, 0.95)
			platte.material_override = _belag(PFLASTER_FARBE * (Color(1.04, 1.0, 0.94) if r["typ"] == "ausstellung" else Color.WHITE), true)
			platte.position = mitte + Vector3(0, 0.012, 0)
			platte.rotation_degrees = Vector3(0, drehung, 0)
			add_child(platte)
			# Markierungslinien links und rechts (10 cm breit, wie auf echten Hoefen)
			for s in [-1, 1]:
				var linie := _box(Vector3(0.10, 0.02, pl), markierung, 0.85)
				linie.position = mitte + quer * 0.0 + richtung * (s * pb * 0.5) + Vector3(0, 0.016, 0)
				linie.rotation_degrees = Vector3(0, drehung, 0)
				add_child(linie)
			# Abschlusslinie am Kopfende
			var kopf := _box(Vector3(pb, 0.02, 0.10), markierung, 0.85)
			kopf.position = mitte + quer * (pl * 0.5) + Vector3(0, 0.016, 0)
			kopf.rotation_degrees = Vector3(0, drehung, 0)
			add_child(kopf)

			platz_positionen["%s:%d" % [r["id"], i]] = {"pos": mitte, "drehung": drehung}


func _gebaeude(hof: Dictionary) -> void:
	for geb in hof["gebaeude"]:
		var p := _vec(geb["position"])
		var b := float(geb["breite"])
		var t := float(geb["tiefe"])
		var h := float(geb["hoehe"])
		var z := _zustand("gebaeude:" + str(geb["id"]))
		if z[0] == "":
			continue
		if z[0] == "bau":
			_rohbau(p, Vector3(b, h, t), float(z[1]))
			continue
		_kollision(p + Vector3(b * 0.5, h * 0.5, t * 0.5), Vector3(b, h, t))
		var farbe := Color.from_string(String(geb["farbe"]), Color(0.6, 0.6, 0.6))
		var mit_glas: bool = geb.has("glasfront") and _zustand("glasfront:" + str(geb["id"]))[0] == "fertig"
		if mit_glas:
			_verkaufsraum(p, b, h, t, farbe, String(geb["id"]))  # hohl mit Innenleben (AP78)
		else:
			var koerper := _box(Vector3(b, h, t), farbe, 0.85)
			_wand(koerper, "blech" if not geb.get("tore", []).is_empty() else "putz", farbe)  # AP120: Halle Trapezblech, sonst Putz
			koerper.position = p + Vector3(b * 0.5, h * 0.5, t * 0.5)
			koerper.name = String(geb["id"])
			add_child(koerper)

		# Flachdach mit Attika, damit die Graubox nicht wie ein nackter Quader wirkt
		var dach := _box(Vector3(b + 0.3, 0.25, t + 0.3), Color(0.33, 0.34, 0.36), 0.9)
		dach.position = p + Vector3(b * 0.5, h + 0.12, t * 0.5)
		add_child(dach)

		# Sockel: dunkles Band unten, damit das Haus auf dem Boden steht
		var sockel := _box(Vector3(b + 0.06, 0.45, t + 0.06), Color(0.24, 0.25, 0.27), 0.9)
		_wand(sockel, "putz", Color(0.30, 0.31, 0.32))  # AP120: Sichtbeton-Sockel
		sockel.position = p + Vector3(b * 0.5, 0.22, t * 0.5)
		add_child(sockel)

		var glasfront: bool = geb.has("glasfront") and _zustand("glasfront:" + str(geb["id"]))[0] == "fertig"
		if glasfront:
			_schaufenster(p, b, h, float(geb["glasfront"]["hoehe"]))

		for tor in geb.get("tore", []):
			var tb := float(tor["breite"])
			var th := float(tor["hoehe"])
			var t_mesh := _box(Vector3(tb, th, 0.14), Color(0.62, 0.64, 0.66), 0.5, 0.4)
			_wand(t_mesh, "tor", Color(0.66, 0.68, 0.70))  # AP120: Sektionaltor mit Blechprofil
			t_mesh.position = p + Vector3(float(tor["position_x"]) + tb * 0.5, th * 0.5, -0.06)
			add_child(t_mesh)
			# Sektionaltor: waagrechte Fugen alle 0,5 m und ein dunkler Rahmen
			var fugen := int(th / 0.5)
			for i in range(1, fugen):
				var fuge := _box(Vector3(tb, 0.04, 0.02), Color(0.30, 0.31, 0.33), 0.7)
				fuge.position = p + Vector3(float(tor["position_x"]) + tb * 0.5, i * 0.5, -0.14)
				add_child(fuge)
			var rahmen := _box(Vector3(tb + 0.3, 0.15, 0.2), Color(0.18, 0.19, 0.21), 0.7)
			rahmen.position = p + Vector3(float(tor["position_x"]) + tb * 0.5, th + 0.07, -0.08)
			add_child(rahmen)
		if not glasfront and geb.get("tore", []).is_empty():
			# Fensterband vorn (Buero)
			var band := _box(Vector3(b * 0.7, 1.2, 0.1), Color(0.16, 0.20, 0.26), 0.08, 0.3)
			band.position = p + Vector3(b * 0.5, 1.7, -0.03)
			add_child(band)

		var schild := Label3D.new()
		schild.text = String(geb["name_de"])
		schild.font_size = 64
		schild.pixel_size = 0.004
		schild.position = p + Vector3(b * 0.5, h + 0.75, t * 0.5)
		schild.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		schild.modulate = Color(0.92, 0.94, 0.97)
		schild.outline_size = 18
		schild.outline_modulate = Color(0.05, 0.06, 0.08, 0.9)
		add_child(schild)


## Verkaufsraum mit Innenleben (Kap. 05b Nr. 35, AP78; Vorschlag Claude 2026-12-02): Rueck- und Seitenwaende, Decke,
## heller Fliesenboden, zwei Ausstellungswagen auf Podesten, Tresen, Pflanzen, Leuchtstreifen und ein Raumlicht. Die
## Front ist offen; davor liegt das Schaufenster. Kollision bleibt der ganze Quader (man faehrt nicht hinein).
func _verkaufsraum(p: Vector3, b: float, h: float, t: float, farbe: Color, id: String) -> void:
	var wand := 0.3
	var teile := [
		[Vector3(b, h, wand), Vector3(b * 0.5, h * 0.5, t - wand * 0.5)],
		[Vector3(wand, h, t), Vector3(wand * 0.5, h * 0.5, t * 0.5)],
		[Vector3(wand, h, t), Vector3(b - wand * 0.5, h * 0.5, t * 0.5)],
		[Vector3(b, 0.35, t), Vector3(b * 0.5, h - 0.175, t * 0.5)],
		[Vector3(b, 0.45, wand), Vector3(b * 0.5, 0.225, wand * 0.5)],
	]
	for tl in teile:
		var k := _box(tl[0], farbe, 0.85)
		_wand(k, "putz", farbe)  # AP120
		k.position = p + (tl[1] as Vector3)
		add_child(k)
	var innen := _box(Vector3(b - 2 * wand, 0.05, t - 2 * wand), Color(0.86, 0.85, 0.82), 0.25)
	innen.position = p + Vector3(b * 0.5, 0.03, t * 0.5)
	add_child(innen)
	var rueckwand := _box(Vector3(b - 2 * wand, h - 0.4, 0.02), Color(0.92, 0.92, 0.90), 0.7)
	rueckwand.position = p + Vector3(b * 0.5, (h - 0.4) * 0.5, t - wand - 0.02)
	add_child(rueckwand)
	var akzent := _box(Vector3(b * 0.5, 0.8, 0.03), Color(0.78, 0.26, 0.18), 0.6)  # Hausfarbe (05 §4.1 akzent_hof)
	akzent.position = p + Vector3(b * 0.5, h * 0.62, t - wand - 0.04)
	add_child(akzent)
	for i in 3:  # Leuchtstreifen an der Decke, laengs zum Raum
		var licht := _box(Vector3(b - 2.0, 0.05, 0.25), Color(0.95, 0.95, 0.92), 0.4, 0.0, false, Color(0.9, 0.9, 0.85))
		licht.position = p + Vector3(b * 0.5, h - 0.38, 1.6 + i * (t - 3.2) / 2.0)
		add_child(licht)
	var lampe := OmniLight3D.new()
	lampe.position = p + Vector3(b * 0.5, h - 1.0, t * 0.5)
	lampe.omni_range = maxf(b, t) * 0.8
	lampe.light_energy = 1.6
	lampe.light_color = Color(1.0, 0.97, 0.92)
	add_child(lampe)
	# Tresen hinten rechts, Pflanzen in den Ecken
	var tresen := _box(Vector3(2.6, 1.05, 0.9), Color(0.25, 0.25, 0.27), 0.5)
	tresen.position = p + Vector3(b - 2.4, 0.55, t - 1.8)
	add_child(tresen)
	var platte := _box(Vector3(2.7, 0.06, 1.0), Color(0.90, 0.90, 0.88), 0.3)
	platte.position = tresen.position + Vector3(0, 0.55, 0)
	add_child(platte)
	for ecke in [Vector3(0.9, 0, 0.9), Vector3(b - 0.9, 0, 0.9), Vector3(0.9, 0, t - 1.0)]:
		var topf := _zylinder(0.28, 0.5, Color(0.80, 0.78, 0.74), 0.6)
		topf.position = p + ecke + Vector3(0, 0.25, 0)
		add_child(topf)
		var blatt := MeshInstance3D.new()
		var kugel := SphereMesh.new()
		kugel.radius = 0.5
		kugel.height = 1.2
		kugel.radial_segments = 12  # AP131
		kugel.rings = 6
		blatt.mesh = kugel
		blatt.material_override = _mat(Color(0.22, 0.42, 0.22), 0.8, 0.0)
		blatt.position = p + ecke + Vector3(0, 1.05, 0)
		add_child(blatt)
	# Zwei Ausstellungswagen auf runden Podesten (aus dem Fahrzeugkatalog, frisch aufbereitet)
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	var wagen := [["mittelklasse", "silber", Vector3(b * 0.3, 0, t * 0.5), -25.0], ["kompaktklasse", "rot", Vector3(b * 0.68, 0, t * 0.45), 30.0]]
	for w in wagen:
		if not typen.has(w[0]):
			continue
		var podest := _zylinder(2.9, 0.12, Color(0.70, 0.70, 0.72), 0.3, 0.3)
		podest.position = p + (w[2] as Vector3) + Vector3(0, 0.06, 0)
		add_child(podest)
		var neuwertig := {"schmutz": 0.0, "glanz": 0.95}
		var modell := MeshyAuto.hof_knoten(MeshyAuto.id_fuer(str(w[0]), 0.0), typen[w[0]], Daten.farbe(str(w[1])), neuwertig)
		if modell == null:
			modell = FahrzeugModell.baue(typen[w[0]], Daten.farbe(str(w[1])), neuwertig)
			FahrzeugModell.backe(modell)
		modell.position = p + (w[2] as Vector3) + Vector3(0, 0.12, 0)
		modell.rotation_degrees = Vector3(0, float(w[3]), 0)
		modell.name = "Ausstellung_" + str(w[0])  # text-ok: Knotenname
		add_child(modell)


## Schaufenster des Verkaufsraums: getoentes Glas mit Sprossen alle 2,5 m und Blende mit Schriftzug darueber.
func _schaufenster(p: Vector3, b: float, h: float, gh: float) -> void:
	var glas := _box(Vector3(b - 1.0, gh, 0.08), Color(0.10, 0.16, 0.22), 0.04, 0.3, true)
	(glas.material_override as StandardMaterial3D).albedo_color.a = 0.35  # durchsichtig: drinnen stehen Autos (AP78)
	glas.position = p + Vector3(b * 0.5, gh * 0.5 + 0.45, -0.05)
	add_child(glas)
	var rahmen_farbe := Color(0.16, 0.17, 0.19)
	var felder := maxi(1, int(round((b - 1.0) / 2.5)))
	for i in felder + 1:
		var sprosse := _box(Vector3(0.1, gh, 0.14), rahmen_farbe, 0.5, 0.5)
		sprosse.position = p + Vector3(0.5 + (b - 1.0) * float(i) / felder, gh * 0.5 + 0.45, -0.08)
		add_child(sprosse)
	for y in [0.45, gh + 0.45]:
		var riegel := _box(Vector3(b - 0.9, 0.1, 0.14), rahmen_farbe, 0.5, 0.5)
		riegel.position = p + Vector3(b * 0.5, y, -0.08)
		add_child(riegel)
	var blende := _box(Vector3(b + 0.3, h - gh - 0.55, 0.2), Color(0.13, 0.14, 0.16), 0.6)
	blende.position = p + Vector3(b * 0.5, (gh + 0.55 + h) * 0.5, -0.12)
	add_child(blende)
	var schrift := Label3D.new()
	schrift.text = "AUTOHAUS DORNEGG"  # text-ok: Eigenname am Haus, keine Uebersetzung
	schrift.font_size = 96
	schrift.pixel_size = 0.0055
	schrift.modulate = Color(1.0, 0.84, 0.37)
	schrift.outline_size = 0
	schrift.rotation_degrees = Vector3(0, 180, 0)  # Label3D zeigt nach +z, die Front nach -z (Strasse)
	schrift.position = p + Vector3(b * 0.5, (gh + 0.55 + h) * 0.5, -0.23)
	add_child(schrift)


## Gruenstreifen mit Hecke an der Strassenseite (hof.json belag.gruenstreifen_tiefe), offen an der Einfahrt.
func _gruenstreifen(hof: Dictionary, breite: float) -> void:
	var tief := float(hof.get("belag", {}).get("gruenstreifen_tiefe", 1.5))
	var luecken: Array = []
	for e in hof.get("einrichtung", []):
		if e["typ"] == "einfahrt":
			var x := float(e["position"][0])
			luecken.append([x - float(e["breite"]) * 0.5, x + float(e["breite"]) * 0.5])
	var stuecke: Array = []
	var start := 0.3
	luecken.sort_custom(func(a, b): return a[0] < b[0])
	for l in luecken:
		stuecke.append([start, float(l[0])])
		start = float(l[1])
	stuecke.append([start, breite - 0.3])
	var gras := _shader_mat(BODEN_SHADER, Color(0.30, 0.38, 0.22))
	var hecke := _shader_mat(BODEN_SHADER, Color(0.22, 0.32, 0.16))
	hecke.set_shader_parameter("trocken", 0.0)
	for s in stuecke:
		var laenge: float = s[1] - s[0]
		if laenge < 0.5:
			continue
		var g := _flaeche(Vector2(laenge, tief), Color.WHITE, 1.0)
		g.material_override = gras
		g.position = Vector3((s[0] + s[1]) * 0.5, 0.025, tief * 0.5 + 0.2)
		add_child(g)
		var hk := _box(Vector3(laenge - 0.6, 0.75, HECKE_TIEFE), Color.WHITE, 1.0)
		hk.material_override = hecke
		hk.position = Vector3((s[0] + s[1]) * 0.5, 0.375, 0.2 + HECKE_TIEFE * 0.5)
		add_child(hk)


## Spiegelungen fuer die Autos auf dem Hof (AP69, R13): eine ReflectionProbe ueber dem ganzen Hof, einmal erneuert.
## Lack und Glas spiegeln dann Gebaeude, Zaun und Wimpel statt nur den Himmel.
func _spiegelung(breite: float, tiefe: float) -> void:
	var probe := ReflectionProbe.new()
	probe.name = "Spiegelung"  # text-ok: Knotenname
	probe.size = Vector3(breite + 20.0, 16.0, tiefe + 26.0)
	probe.position = Vector3(breite * 0.5, 2.5, tiefe * 0.5)
	probe.origin_offset = Vector3(0, -1.2, 0)  # Aufnahme in Autohoehe
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.max_distance = 220.0
	probe.enable_shadows = true
	add_child(probe)


## Stabmattenzaun an beiden Seiten und hinten; vorn steht die Hecke. Eine Box je Seite, Staebe aus dem Shader.
func _zaun(breite: float, tiefe: float) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = GITTER
	var seiten := [[Vector3(0.05, 0, 1.2), Vector3(0.05, 0, tiefe)], [Vector3(breite - 0.05, 0, 1.2), Vector3(breite - 0.05, 0, tiefe)],
		[Vector3(0, 0, tiefe - 0.05), Vector3(breite, 0, tiefe - 0.05)]]
	for s in seiten:
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var feld := MeshInstance3D.new()
		var m := BoxMesh.new()
		m.size = Vector3(a.distance_to(b), ZAUN_HOEHE, 0.03)
		feld.mesh = m
		feld.material_override = mat
		feld.position = (a + b) * 0.5 + Vector3(0, ZAUN_HOEHE * 0.5 + 0.05, 0)
		feld.rotation.y = _gier(a, b)
		add_child(feld)


## Wimpelketten zwischen den Masten: ein MultiMesh fuer alle Wimpel (Instanzfarbe), die Schnur als Linienzug.
func _wimpelketten() -> void:
	var punkte: Array = []
	var schnur := SurfaceTool.new()
	schnur.begin(Mesh.PRIMITIVE_LINES)
	for i in WIMPEL_MASTEN.size():
		var m: Array = WIMPEL_MASTEN[i]
		var mast := _zylinder(0.05, float(m[2]), Color(0.70, 0.71, 0.73), 0.4, 0.6)
		mast.position = Vector3(float(m[0]), float(m[2]) * 0.5, float(m[1]))
		add_child(mast)
		if i == 0:
			continue
		var v: Array = WIMPEL_MASTEN[i - 1]
		var a := Vector3(float(v[0]), float(v[2]) - 0.1, float(v[1]))
		var b := Vector3(float(m[0]), float(m[2]) - 0.1, float(m[1]))
		var n := int(a.distance_to(b) / 0.45)
		var vorher := a
		for k in range(1, n + 1):
			var u := float(k) / n
			var q := a.lerp(b, u) + Vector3(0, -0.7 * 4.0 * u * (1.0 - u), 0)  # Durchhang 0,7 m in der Mitte
			schnur.add_vertex(vorher)
			schnur.add_vertex(q)
			vorher = q
			if k < n:
				punkte.append([q, _gier(a, b)])
	var linie := MeshInstance3D.new()
	linie.mesh = schnur.commit()
	linie.material_override = _mat(Color(0.2, 0.2, 0.2), 0.9, 0.0)
	add_child(linie)

	var dreieck := SurfaceTool.new()
	dreieck.begin(Mesh.PRIMITIVE_TRIANGLES)
	dreieck.set_normal(Vector3(0, 0, 1))
	for v in [Vector3(-0.2, 0, 0), Vector3(0.2, 0, 0), Vector3(0, -0.4, 0)]:
		dreieck.add_vertex(v)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = dreieck.commit()
	mm.instance_count = punkte.size()
	for i in punkte.size():
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(punkte[i][1])), punkte[i][0]))
		mm.set_instance_color(i, WIMPEL_FARBEN[i % WIMPEL_FARBEN.size()])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var stoff := _mat(Color.WHITE, 0.8, 0.0)
	stoff.vertex_color_use_as_albedo = true
	stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = stoff
	add_child(mi)


func _werkstattplaetze(hof: Dictionary) -> void:
	for w in hof.get("werkstattplaetze", []):
		if _zustand("werkstatt:" + str(w["id"]))[0] != "fertig":
			continue
		var p := _vec(w["position"])
		var b := float(w["breite"])
		var l := float(w["laenge"])
		var flaeche := _flaeche(Vector2(b, l), Color(0.34, 0.35, 0.37), 0.9)
		flaeche.position = p + Vector3(0, 0.02, 0)
		add_child(flaeche)
		# Zwei-Saeulen-Hebebuehne als zwei Pfosten mit Armen
		for s in [-1, 1]:
			var saeule := _box(Vector3(0.28, 3.0, 0.28), Color(0.78, 0.55, 0.12), 0.6, 0.3)
			saeule.position = p + Vector3(s * (b * 0.5 - 0.5), 1.5, 0)
			add_child(saeule)
		platz_positionen["werkstatt:%s" % w["id"]] = {"pos": p, "drehung": 0.0}


func _einrichtung(hof: Dictionary, breite: float, tiefe: float) -> void:
	for e in hof.get("einrichtung", []):
		var p := _vec(e["position"])
		var ze := _zustand("einrichtung:" + str(e["id"]))
		if ze[0] == "":
			continue
		if ze[0] == "bau":
			_kegel_ring(p, 1.6)
			continue
		match String(e["typ"]):
			"mast":
				var mast := _zylinder(0.07, float(e["hoehe"]), Color(0.75, 0.76, 0.78), 0.4, 0.6)
				mast.position = p + Vector3(0, float(e["hoehe"]) * 0.5, 0)
				add_child(mast)
				var fahne := _box(Vector3(0.05, 1.4, 0.9), Color(0.29, 0.64, 1.0), 0.8)
				fahne.position = p + Vector3(0.45, float(e["hoehe"]) - 0.9, 0)
				add_child(fahne)
			"lichtmast":
				var lm := _zylinder(0.09, float(e["hoehe"]), Color(0.45, 0.46, 0.48), 0.7)
				lm.position = p + Vector3(0, float(e["hoehe"]) * 0.5, 0)
				add_child(lm)
				var kopf := _box(Vector3(0.7, 0.14, 0.35), Color(0.85, 0.85, 0.8), 0.4, 0.0, false, Color(0.4, 0.4, 0.35))
				kopf.position = p + Vector3(0, float(e["hoehe"]), 0)
				add_child(kopf)
			"schild":
				var pfosten := _zylinder(0.06, 2.2, Color(0.5, 0.5, 0.52), 0.7)
				pfosten.position = p + Vector3(0, 1.1, 0)
				add_child(pfosten)
				var tafel := _box(Vector3(float(e["breite"]), float(e["hoehe"]), 0.08), Color(0.16, 0.18, 0.22), 0.6)
				tafel.position = p + Vector3(0, 2.2, 0)
				add_child(tafel)
				var txt := Label3D.new()
				txt.text = "AUTOHAUS\nDORNEGG"
				txt.font_size = 40
				txt.pixel_size = 0.0035
				txt.position = p + Vector3(0, 2.2, -0.06)
				txt.modulate = Color(1, 0.84, 0.37)
				add_child(txt)
			"waschplatz":
				var wp := _flaeche(Vector2(float(e["breite"]), float(e["tiefe"])), Color(0.30, 0.33, 0.36), 0.75)
				wp.position = p + Vector3(0, 0.015, 0)
				add_child(wp)
			"einfahrt":
				var ein := _flaeche(Vector2(float(e["breite"]), 3.0), Color(0.20, 0.21, 0.22), 0.9)
				ein.position = p + Vector3(0, 0.02, -1.0)
				add_child(ein)


func _fahrzeuge() -> void:
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	for f in Daten.fahrzeuge.get("bestand", []):
		var platz: String = f.get("platz", "")
		if not platz_positionen.has(platz):
			continue
		var typ: Dictionary = typen.get(f.get("typ", ""), {})
		if typ.is_empty():
			continue
		var info: Dictionary = platz_positionen[platz]
		# AP113: Gesicht nach Marke und Baujahr (Bauplan ohne Katalogmodell; der Beispielbestand nennt nur Marke und Typ)
		var formen: Dictionary = Daten.k("fahrzeug_formen")
		if not formen.is_empty():
			var marke := str(f.get("modell", "")).get_slice(" ", 0).to_lower()
			typ = FahrzeugFormen.bauplan_aus(formen, typen, marke, str(f.get("typ", "")), int(f.get("baujahr", 2015)))
		# AP114: Gesamtstufe des Beispielbestands auf Lack, Karosserie und Reifen; Alter aus dem Baujahr
		var stufe := int(f.get("zustand", 3))
		var zustand := Daten.zustand_optik(stufe)
		var zd := FahrzeugZustand.daten()
		var optik := {}
		if not zd.is_empty():
			optik = FahrzeugZustand.aus_stufe(zd, stufe, float(int(zd["bezugsjahr"]) - int(f.get("baujahr", 2015))), hash(str(f.get("id", ""))))
			zustand = FahrzeugZustand.baudaten(optik)
		var lack := Daten.farbe(String(f.get("farbe", "grau")))
		# AP146: Meshy-Modell; ein platter Reifen ist daran nicht darstellbar, dann bleibt das gebaute Modell
		var knoten: Node3D = null
		if not bool(zustand.get("platt", false)):
			knoten = MeshyAuto.hof_knoten(MeshyAuto.id_fuer(str(f.get("typ", "")), MeshyAuto.wahl(str(f.get("id", ""))), str(typ.get("marke", ""))), typ, lack, zustand)
		if knoten == null:
			knoten = FahrzeugBauer.baue(typ, lack, zustand, "")
		else:
			knoten.add_child(FahrzeugBauer.klickkoerper(typ))
		if not optik.is_empty():
			FahrzeugZustand.anwenden(knoten, optik)
		knoten.position = info["pos"] + Vector3(0, float(f.get("angehoben", 0.0)), 0)
		knoten.rotation_degrees = Vector3(0, float(info["drehung"]), 0)
		knoten.name = "Fahrzeug_" + String(f.get("id", "?"))
		knoten.set_meta("fahrzeug", f)
		knoten.set_meta("typ", typ)
		add_child(knoten)
		_gezaehlt += 1


# ---------------------------------------------------------------- Bau-Engine (AP27) ----
func _nachbarflaeche(breite: float, tiefe: float, z: Array) -> void:
	var neu := _flaeche(Vector2(breite, NACHBAR_TIEFE), Color(0.235, 0.243, 0.255) if z[0] == "fertig" else Color(0.36, 0.33, 0.27), 0.92)
	neu.position = Vector3(breite * 0.5, 0.0, tiefe + NACHBAR_TIEFE * 0.5)
	add_child(neu)
	if z[0] == "bau":  # der alte Zaun steht noch, dahinter wird planiert
		_bauzaun(Vector3(breite * 0.5, 0, tiefe + NACHBAR_TIEFE * 0.5), Vector2(breite, NACHBAR_TIEFE))


func _zusatz() -> void:
	for id in ZUSATZ:
		var d: Dictionary = ZUSATZ[id]
		var z := _zustand_stufe(d["stufe"])
		if z[0] == "" or (d.has("bis") and _zustand_stufe(d["bis"])[0] == "fertig"):
			continue
		var p := Vector3(float(d["pos"][0]), 0, float(d["pos"][1]))
		if d["art"] == "gebaeude":
			var g := Vector3(float(d["groesse"][0]), float(d["groesse"][2]), float(d["groesse"][1]))
			if z[0] == "bau":
				_rohbau(p, g, float(z[1]))
				continue
			var koerper := _box(g, Color.from_string(str(d["farbe"]), Color(0.6, 0.6, 0.6)), 0.85)
			koerper.position = p + g * 0.5
			add_child(koerper)
			var dach := _box(Vector3(g.x + 0.3, 0.22, g.z + 0.3), Color(0.33, 0.34, 0.36), 0.9)
			dach.position = p + Vector3(g.x * 0.5, g.y + 0.1, g.z * 0.5)
			add_child(dach)
			var tor := _box(Vector3(3.2, 3.0, 0.14), Color(0.20, 0.22, 0.25), 0.7)
			tor.position = p + Vector3(g.x * 0.5, 1.5, -0.06)
			add_child(tor)
			_kollision(p + g * 0.5, g)
		else:
			var r := Vector3(float(d["richtung"][0]), 0, float(d["richtung"][1]))
			for i in int(d["anzahl"]):
				var mitte := p + r * (2.6 * (i + 0.5)) + Vector3(-r.z, 0, r.x) * 2.75
				var drehung := rad_to_deg(atan2(r.x, r.z)) + 90.0
				if z[0] == "bau":
					_platz_baustelle(mitte, 2.6, 5.5, drehung)
					continue
				var platte := _flaeche(Vector2(2.52, 5.42), PFLASTER_FARBE, 0.95)
				platte.material_override = _belag(PFLASTER_FARBE, true)
				platte.position = mitte + Vector3(0, 0.012, 0)
				platte.rotation_degrees = Vector3(0, drehung, 0)
				add_child(platte)
				platz_positionen["%s:%d" % [id, i]] = {"pos": mitte, "drehung": drehung}


## Rohbau nach Fortschritt: Bodenplatte, Waende wachsen in die Hoehe, Gerueste rundum, Bauzaun, ab 100 qm ein Kran.
func _rohbau(p: Vector3, g: Vector3, fortschritt: float) -> void:
	var platte := _box(Vector3(g.x, 0.25, g.z), Color(0.62, 0.62, 0.60), 0.95)
	platte.position = p + Vector3(g.x * 0.5, 0.12, g.z * 0.5)
	add_child(platte)
	var h := maxf(0.4, g.y * fortschritt)
	for wand in [[Vector3(g.x, h, 0.3), Vector3(g.x * 0.5, h * 0.5, 0.15)], [Vector3(g.x, h, 0.3), Vector3(g.x * 0.5, h * 0.5, g.z - 0.15)],
			[Vector3(0.3, h, g.z), Vector3(0.15, h * 0.5, g.z * 0.5)], [Vector3(0.3, h, g.z), Vector3(g.x - 0.15, h * 0.5, g.z * 0.5)]]:
		var w := _box(wand[0], Color(0.70, 0.66, 0.60), 0.95)
		w.position = p + wand[1]
		add_child(w)
	# Geruest: Staender alle 2,5 m vor jeder Wand, Riegel alle 2 m Hoehe
	var gh := h + 1.0
	var staender := 0
	for kante in [[Vector3(0, 0, -0.9), Vector3(g.x, 0, -0.9)], [Vector3(0, 0, g.z + 0.9), Vector3(g.x, 0, g.z + 0.9)],
			[Vector3(-0.9, 0, 0), Vector3(-0.9, 0, g.z)], [Vector3(g.x + 0.9, 0, 0), Vector3(g.x + 0.9, 0, g.z)]]:
		var a: Vector3 = p + kante[0]
		var b: Vector3 = p + kante[1]
		var n := maxi(1, int(a.distance_to(b) / 2.5))
		for i in n + 1:
			var s := _zylinder(0.04, gh, Color(0.75, 0.75, 0.72), 0.6, 0.5)
			s.position = a.lerp(b, float(i) / n) + Vector3(0, gh * 0.5, 0)
			add_child(s)
			staender += 1
		var stufe := 2.0
		while stufe < gh:
			var riegel := _box(Vector3(a.distance_to(b), 0.05, 0.05), Color(0.75, 0.75, 0.72), 0.6, 0.5)
			riegel.position = (a + b) * 0.5 + Vector3(0, stufe, 0)
			riegel.rotation.y = _gier(a, b)
			add_child(riegel)
			var bohle := _box(Vector3(a.distance_to(b), 0.05, 0.6), Color(0.55, 0.42, 0.25), 0.9)
			bohle.position = riegel.position
			bohle.rotation = riegel.rotation
			add_child(bohle)
			stufe += 2.0
	_bauzaun(p + Vector3(g.x * 0.5, 0, g.z * 0.5), Vector2(g.x + 4.0, g.z + 4.0))
	if g.x * g.z >= 100.0:
		_kran(p + Vector3(-3.0, 0, g.z * 0.5), g.y + 10.0)
	_baustellen_schilder.append(p + Vector3(g.x * 0.5, 0, -2.6))
	_kollision(p + Vector3(g.x * 0.5, maxf(h, 1.0) * 0.5, g.z * 0.5), Vector3(g.x, maxf(h, 1.0), g.z))


func _bauzaun(mitte: Vector3, groesse: Vector2) -> void:
	var halb := groesse * 0.5
	for seite in [[Vector3(-halb.x, 0, -halb.y), Vector3(halb.x, 0, -halb.y)], [Vector3(-halb.x, 0, halb.y), Vector3(halb.x, 0, halb.y)],
			[Vector3(-halb.x, 0, -halb.y), Vector3(-halb.x, 0, halb.y)], [Vector3(halb.x, 0, -halb.y), Vector3(halb.x, 0, halb.y)]]:
		var a: Vector3 = mitte + seite[0]
		var b: Vector3 = mitte + seite[1]
		var n := maxi(1, int(a.distance_to(b) / 3.5))
		for i in n:
			var s := a.lerp(b, (i + 0.5) / n)
			var feld := _box(Vector3(a.distance_to(b) / n - 0.1, 1.9, 0.04), Color(0.85, 0.86, 0.84, 0.55), 0.6, 0.4, true)
			feld.position = s + Vector3(0, 1.05, 0)
			feld.rotation.y = _gier(a, b)
			add_child(feld)
			var fuss := _box(Vector3(0.6, 0.15, 0.3), Color(0.82, 0.2, 0.15), 0.8)
			fuss.position = s + Vector3(0, 0.08, 0)
			add_child(fuss)


## Drehung um die Hochachse, die die lokale X-Achse von a nach b legt.
static func _gier(a: Vector3, b: Vector3) -> float:
	var d := b - a
	return atan2(-d.z, d.x)


func _kran(p: Vector3, hoehe: float) -> void:
	var gelb := Color(0.95, 0.72, 0.12)
	var turm := _box(Vector3(1.2, hoehe, 1.2), gelb, 0.6, 0.3)
	turm.position = p + Vector3(0, hoehe * 0.5, 0)
	add_child(turm)
	var ausleger := _box(Vector3(22.0, 0.8, 0.8), gelb, 0.6, 0.3)
	ausleger.position = p + Vector3(7.0, hoehe, 0)
	add_child(ausleger)
	var gegen := _box(Vector3(2.5, 1.5, 1.5), Color(0.45, 0.45, 0.45), 0.8)
	gegen.position = p + Vector3(-4.0, hoehe - 0.4, 0)
	add_child(gegen)
	var seil := _zylinder(0.03, hoehe * 0.6, Color(0.15, 0.15, 0.15), 0.6)
	seil.position = p + Vector3(12.0, hoehe * 0.7, 0)
	add_child(seil)


## Stellplatz im Bau: frisch geschotterter Platz ohne Markierung, Leitkegel an den Ecken.
func _platz_baustelle(mitte: Vector3, pb: float, pl: float, drehung: float) -> void:
	var platte := _flaeche(Vector2(pb - 0.08, pl - 0.08), Color(0.42, 0.39, 0.33), 0.98)
	platte.position = mitte + Vector3(0, 0.012, 0)
	platte.rotation_degrees = Vector3(0, drehung, 0)
	add_child(platte)
	_kegel_ring(mitte, minf(pb, pl) * 0.45)
	_baustellen_schilder.append(mitte)


func _kegel_ring(p: Vector3, r: float) -> void:
	for i in 4:
		var w := TAU * (i + 0.5) / 4.0
		var kegel := MeshInstance3D.new()
		var k := CylinderMesh.new()
		k.top_radius = 0.03
		k.bottom_radius = 0.17
		k.height = 0.6
		kegel.mesh = k
		kegel.material_override = _mat(Color(0.98, 0.42, 0.08), 0.6, 0.0)
		kegel.position = p + Vector3(cos(w) * r, 0.3, sin(w) * r)
		add_child(kegel)


## Je Baustelle ein Schild "Baustelle: Name, noch N Tage" ueber der ersten Stelle, an der gebaut wird.
func _baustellen_beschriften() -> void:
	var namen := {}
	for s in Daten.k("betrieb").get("ausbaustufen", []):
		namen[s["id"]] = str(s.get("name_" + T.sprache, s["id"]))
	var i := 0
	for b in ausbau["baustellen"]:
		var label := Label3D.new()
		label.text = T.tn("hof.baustelle.zeile", int(b["rest_tage"]), {"stufe": namen.get(b["stufe"], b["stufe"])})
		label.font_size = 56
		label.pixel_size = 0.005
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(1.0, 0.82, 0.25)
		label.outline_size = 16
		label.outline_modulate = Color(0.05, 0.05, 0.05, 0.9)
		var ort: Vector3 = _baustellen_schilder[i] if i < _baustellen_schilder.size() else Vector3(23, 0, 10)
		label.position = ort + Vector3(0, 4.0 + i * 0.8, 0)
		add_child(label)
		i += 1


func _kollision(mitte: Vector3, groesse: Vector3) -> void:
	if not mit_kollision:
		return
	var k := StaticBody3D.new()
	var f := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = groesse
	f.shape = b
	k.add_child(f)
	k.position = mitte
	add_child(k)


# ---------------------------------------------------------------- Hilfsformen ----
func _flaeche(groesse: Vector2, farbe: Color, rauheit: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = groesse
	mi.mesh = p
	mi.material_override = _mat(farbe, rauheit, 0.0)
	return mi


func _box(groesse: Vector3, farbe: Color, rauheit: float, metall: float = 0.0, durchsichtig: bool = false, leuchten: Color = Color.BLACK) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = groesse
	mi.mesh = b
	var m := _mat(farbe, rauheit, metall, leuchten)
	if durchsichtig:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = 0.45
	mi.material_override = m
	return mi


func _zylinder(radius: float, hoehe: float, farbe: Color, rauheit: float, metall: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = hoehe
	c.radial_segments = 12
	mi.mesh = c
	mi.material_override = _mat(farbe, rauheit, metall)
	return mi


func _mat(farbe: Color, rauheit: float, metall: float, leuchten: Color = Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = farbe
	m.roughness = clampf(rauheit, 0.02, 1.0)
	m.metallic = clampf(metall, 0.0, 1.0)
	if leuchten != Color.BLACK:
		m.emission_enabled = true
		m.emission = leuchten
	return m


func _belag(farbe: Color, pflaster: bool) -> ShaderMaterial:
	var schluessel := ("p" if pflaster else "a") + farbe.to_html()
	if _belag_cache.has(schluessel):
		return _belag_cache[schluessel]  # geteilt: gleiche Flaeche, gleiches Material (AP120)
	var m := _shader_mat(BELAG, farbe)
	m.set_shader_parameter("pflaster", 1.0 if pflaster else 0.0)
	# AP120: Fototextur (CC0) mit Normal- und Rauheitskarte; die Zielfarbe kommt aus materialien.json, die Toenung
	# der Ausstellungsflaeche bleibt als Verhaeltnis zur Grundfarbe erhalten
	var s := Texturen.satz("pflaster" if pflaster else "asphalt")
	if not s.is_empty():
		var basis := PFLASTER_FARBE if pflaster else ASPHALT_FARBE
		var zf: Array = s["ziel_farbe"]
		var ziel := Color(float(zf[0]) * farbe.r / basis.r, float(zf[1]) * farbe.g / basis.g, float(zf[2]) * farbe.b / basis.b)
		m.set_shader_parameter("toenung", Texturen.toenung(ziel, float(s["helligkeit"])))
		m.set_shader_parameter("mit_textur", 1.0)
		m.set_shader_parameter("tex_farbe", s["farbe"])
		m.set_shader_parameter("tex_normal", s["normal"])
		m.set_shader_parameter("tex_rau", s["rau"])
		m.set_shader_parameter("textur_mass", float(s["mass_m"]))
		var rb: Array = s["rau_bereich"]
		m.set_shader_parameter("rau_bereich", Vector2(float(rb[0]), float(rb[1])))
		m.set_shader_parameter("normal_staerke", float(s.get("normal_staerke", 1.0)))
	_belag_cache[schluessel] = m
	return m


var _belag_cache := {}


## AP120: ersetzt das Einfarbmaterial eines Bauteils durch das geteilte PBR-Wandmaterial; ohne Texturen bleibt es, wie es war
func _wand(mi: MeshInstance3D, art: String, farbe: Color) -> void:
	var m := Texturen.wand(art, farbe)
	if m != null:
		mi.material_override = m


func _shader_mat(shader: Shader, farbe: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("farbe", farbe)
	return m


func _vec(a: Variant) -> Vector3:
	var arr: Array = a
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
