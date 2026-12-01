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


func baue() -> void:
	var hof: Dictionary = Daten.hof
	if hof.is_empty():
		push_error("HofBauer: keine Hofdaten")
		return

	var g: Dictionary = hof["grundstueck"]
	var breite := float(g["breite"])
	var tiefe := float(g["tiefe"])

	_grundflaeche(breite, tiefe)
	if _zustand_stufe("nachbargrundstueck_gekauft")[0] != "":
		_nachbarflaeche(breite, tiefe, _zustand_stufe("nachbargrundstueck_gekauft"))
	_reihen(hof)
	_gebaeude(hof)
	_werkstattplaetze(hof)
	_einrichtung(hof, breite, tiefe)
	if ausbau != null:
		_zusatz()
		_baustellen_beschriften()
	if mit_fahrzeugen:
		_fahrzeuge()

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

	var asphalt := _flaeche(Vector2(breite, tiefe), Color(0.235, 0.243, 0.255), 0.92)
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
			# Bodenplatte des Stellplatzes, leicht heller als der Asphalt
			var platte := _flaeche(Vector2(pb - 0.08, pl - 0.08), Color(0.27, 0.28, 0.29), 0.95)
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
		var koerper := _box(Vector3(b, h, t), farbe, 0.85)
		koerper.position = p + Vector3(b * 0.5, h * 0.5, t * 0.5)
		koerper.name = String(geb["id"])
		add_child(koerper)

		# Flachdach mit Attika, damit die Graubox nicht wie ein nackter Quader wirkt
		var dach := _box(Vector3(b + 0.3, 0.25, t + 0.3), Color(0.33, 0.34, 0.36), 0.9)
		dach.position = p + Vector3(b * 0.5, h + 0.12, t * 0.5)
		add_child(dach)

		if geb.has("glasfront") and _zustand("glasfront:" + str(geb["id"]))[0] == "fertig":
			var gf: Dictionary = geb["glasfront"]
			var gh := float(gf["hoehe"])
			var glas := _box(Vector3(b - 1.0, gh, 0.12), Color.from_string(String(gf["farbe"]), Color(0.35, 0.6, 0.8)), 0.1, 0.0, true)
			glas.position = p + Vector3(b * 0.5, gh * 0.5 + 0.25, -0.05)
			add_child(glas)

		for tor in geb.get("tore", []):
			var tb := float(tor["breite"])
			var th := float(tor["hoehe"])
			var t_mesh := _box(Vector3(tb, th, 0.14), Color(0.20, 0.22, 0.25), 0.7)
			t_mesh.position = p + Vector3(float(tor["position_x"]) + tb * 0.5, th * 0.5, -0.06)
			add_child(t_mesh)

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
		var knoten := FahrzeugBauer.baue(
			typ,
			Daten.farbe(String(f.get("farbe", "grau"))),
			Daten.zustand_optik(int(f.get("zustand", 3))),
			""
		)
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
				var platte := _flaeche(Vector2(2.52, 5.42), Color(0.27, 0.28, 0.29), 0.95)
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


func _vec(a: Variant) -> Vector3:
	var arr: Array = a
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
