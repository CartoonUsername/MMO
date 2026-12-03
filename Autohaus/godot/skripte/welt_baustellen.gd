class_name WeltBaustellen
extends RefCounted
## Runde 14 (AP112; Vorschlag Claude 2026-12-03, Inhaber: „mach weiter mit der nächsten Runde“): Baustellen, damit die
## Region waechst und nicht fertig wirkt. Rohbauten von Einfamilienhaeusern hinter dem Wendehammer einiger Wohnwege
## (Bauzaun mit Tor, Geruest, Kran mit drehendem Ausleger, Bauwagen, Toilette, Baustoffe) und Leitungsbau am Rand
## von Landstrassen (Graben, Aushub, Leitbaken, Minibagger, Schilder „Arbeitsstelle“ davor und dahinter). Bauarbeiter in
## Warnkleidung (figur.gdshader: Instanzdaten g >= 1) arbeiten Montag bis Freitag zur Arbeitszeit; sie kommen ueber
## w.platz_menschen in das MultiMesh der Menschen. Zahlen in weltkarte.baustellen, Auswahl aus Hashes der Lage.
## Nur Darstellung, keine Spielregel.
##
## Lage einer Baustelle: -Z zeigt zurueck zum Wendehammer (wie der Spielplatz), Bauzaun 17,5 x 17 m.

const ZAUN_X := 8.75
const ZAUN_Z := 8.5
const ROHBAU := Vector3(1.0, 0, -1.5)
const KRAN := Vector3(-6.5, 0, 5.5)
const BAUWAGEN := Vector3(3.0, 0, 6.6)
const DIXI := Vector3(7.4, 0, 6.6)
const BAUSTOFFE := Vector3(-6.5, 0, 1.5)
const BAUWAGEN_FARBEN := [Color(0.95, 0.95, 0.93), Color(0.20, 0.42, 0.70), Color(0.90, 0.55, 0.12), Color(0.35, 0.55, 0.30)]
## Plaetze der Arbeiter (lokal, Haltung, Blick): auf dem vorderen Geruest, an den Baustoffen, auf der Decke, am Bauwagen
const ARBEITER := [
	[Vector3(0.0, 2.03, -6.65), 0, PI],
	[Vector3(-5.0, 0.0, -0.8), 3, -PI * 0.5],
	[Vector3(3.0, 3.30, -0.5), 0, 0.0],
	[Vector3(3.6, 0.0, 4.6), 3, 0.0],
]
const GRABEN_ARBEITER := [[Vector3(-1.5, 0.0, 0.9), 0, PI], [Vector3(4.0, 0.0, 0.5), 3, PI * 0.5]]

var w: WeltBauer
var cfg: Dictionary
var statistik := {}
var _g: WeltGaerten  ## Platzpruefung im Raster (gleiche Regel wie Spielplaetze)
var _leben: Ortsleben


func _init(p_w: WeltBauer) -> void:
	w = p_w
	cfg = w.karte.get("baustellen", {})


func baue(p_leben: Ortsleben) -> void:
	_leben = p_leben
	if cfg.is_empty():
		return
	_leben.bau_cfg = cfg
	_g = WeltGaerten.new(w)
	for g in w.gebaeude_boxen:
		_g._ins_raster(g)
	_rohbauten()
	_leitungsbau()
	w.statistik["baustellen"] = statistik


## Arbeitszeit der Bauarbeiter (Menschen: zeit, tage, rufe, warn)
func _arbeit() -> Dictionary:
	return {"zeit": cfg["zeit"], "tage": Menschen.tage_maske(cfg["arbeitstage"]), "streuung": 15, "rufe": "bau", "warn": true}


func _arbeiter(lage: Transform3D, plaetze: Array, zahl: int) -> int:
	for k in mini(zahl, plaetze.size()):
		var pl: Array = plaetze[k]
		var l := lage * Transform3D(Basis(Vector3.UP, float(pl[2])), pl[0])
		w.platz_menschen.append([l, int(pl[1]), 0.0, _arbeit()])
	return mini(zahl, plaetze.size())


## Wie viele Arbeiter auf einer Baustelle (arbeiter_je_baustelle [min, max]), fest je Lage.
func _wie_viele(o: Vector2) -> int:
	var a: Array = cfg["arbeiter_je_baustelle"]
	return int(a[0]) + int(WeltBauer._hash(o, 201.0) * (int(a[1]) - int(a[0]) + 0.999))


# ------------------------------------------------------------------ Rohbauten
## Kandidaten: Wohnwege ohne Spielplatz, Bauplatz 16 m hinter dem Wegende. Erst je Region einer, dann auffuellen.
func _rohbauten() -> void:
	var mit_spielplatz := {}
	for sp in w.spielplaetze:
		mit_spielplatz[sp[1]] = true
	var kandidaten: Array = []
	for ww in w.wohnwege:
		var anfang: Vector2 = ww[0]
		if mit_spielplatz.has(anfang):
			continue
		kandidaten.append([WeltBauer._hash(anfang, 200.0), ww])
	kandidaten.sort_custom(func(a, b): return a[0] < b[0])
	var gewaehlt: Array = []
	var regionen := {}
	var ziel := int(cfg["rohbauten"])
	for durchgang in 2:
		for k in kandidaten:
			if gewaehlt.size() >= ziel:
				break
			var ww: Array = k[1]
			if (durchgang == 0 and regionen.has(ww[3])) or gewaehlt.has(ww):
				continue
			var n: Vector2 = ww[1]
			var ende: Vector2 = (ww[0] as Vector2) + n * float(ww[2])
			var p := ende + n * 16.0
			if w._im_wasser(p, 12.0) or w._neben_strasse(p, 12.0) or not _g._frei_ohne(p, 9.5, ende):
				continue
			gewaehlt.append(ww)
			regionen[ww[3]] = true
			var winkel := atan2(n.x, n.y)
			_g._box_dazu([Vector3(p.x, 0, p.y), Vector2(ZAUN_X * 2.0, ZAUN_Z * 2.0), winkel])
	var rohbauten: Array = []
	var zaeune: Array = []
	var waegen: Array = []
	var waegen_farben: Array = []
	var dixis: Array = []
	var stoffe: Array = []
	var tuerme: Array = []
	var arbeiter := 0
	for ww in gewaehlt:
		var n: Vector2 = ww[1]
		var p: Vector2 = (ww[0] as Vector2) + n * (float(ww[2]) + 16.0)
		var lage := Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(p.x, 0, p.y))
		rohbauten.append(lage * Transform3D(Basis(), ROHBAU))
		for i in 5:
			var x := -7.0 + i * 3.5
			if i != 2:  # Tor vorn in der Mitte
				zaeune.append(lage * Transform3D(Basis(), Vector3(x, 0, -ZAUN_Z)))
			zaeune.append(lage * Transform3D(Basis(), Vector3(x, 0, ZAUN_Z)))
			for sx in [-ZAUN_X, ZAUN_X]:
				zaeune.append(lage * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(sx, 0, -6.8 + i * 3.4)))
		waegen.append(lage * Transform3D(Basis(), BAUWAGEN))
		waegen_farben.append(BAUWAGEN_FARBEN[int(WeltBauer._hash(p, 202.0) * BAUWAGEN_FARBEN.size()) % BAUWAGEN_FARBEN.size()])
		dixis.append(lage * Transform3D(Basis(), DIXI))
		stoffe.append(lage * Transform3D(Basis(Vector3.UP, PI * 0.5), BAUSTOFFE))
		var turm := lage * Transform3D(Basis(), KRAN)
		tuerme.append(turm)
		var ausleger := MeshInstance3D.new()
		ausleger.name = "Kranausleger_%d" % tuerme.size()  # text-ok: Knotenname
		ausleger.mesh = _ausleger_mesh()
		ausleger.material_override = WeltRequisiten.material(0.7)
		ausleger.transform = turm * Transform3D(Basis(Vector3.UP, WeltBauer._hash(p, 203.0) * TAU), Vector3.ZERO)
		ausleger.visibility_range_end = 900.0
		ausleger.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # dreht sich: kein Schatten (sonst flackert die Schattenkarte)
		w.add_child(ausleger)
		_leben.kraene.append(ausleger)
		arbeiter += _arbeiter(lage, ARBEITER, _wie_viele(p))
		if not w.gaerten_beispiele.has("baustelle"):
			w.gaerten_beispiele["baustelle"] = lage
	var mat := WeltRequisiten.material(0.85)
	w._kacheln("Rohbau", WeltRequisiten.rohbau(), rohbauten, [], mat, 520.0)  # text-ok: Knotenname
	w._kacheln("Bauzaun", WeltRequisiten.bauzaun(), zaeune, [], mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Bauwagen", WeltRequisiten.bauwagen(), waegen, waegen_farben, mat, 300.0)  # text-ok: Knotenname
	w._kacheln("Baustellentoilette", WeltRequisiten.dixi(), dixis, [], mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Baustoffe", WeltRequisiten.baustoffe(), stoffe, [], mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Kranturm", WeltRequisiten.kran_turm(), tuerme, [], mat, 900.0)  # text-ok: Knotenname
	statistik["rohbauten"] = gewaehlt.size()
	statistik["regionen"] = regionen.keys()
	statistik["bauzaunfelder"] = zaeune.size()
	statistik["rohbau_arbeiter"] = arbeiter


var _ausleger_form: ArrayMesh


func _ausleger_mesh() -> ArrayMesh:
	if _ausleger_form == null:
		_ausleger_form = WeltRequisiten.kran_ausleger()
	return _ausleger_form


# ------------------------------------------------------------------ Leitungsbau
## Je Landstrasse hoechstens eine Stelle, Strassen in Hash-Reihenfolge; auf der Strasse ab einem Hash-Startpunkt die
## erste Lage (alle 40 m), an der Graben und Schilder Platz haben und keine andere Strasse kreuzt.
func _leitungsbau() -> void:
	var strassen: Array = karte_strassen()
	var reihe: Array = []
	for s in strassen:
		if s.get("belag", "") == "landstrasse" and not s.get("platz", false):
			reihe.append([WeltBauer._hash(Vector2(s["linie"][0][0], s["linie"][0][1]), 204.0), s])
	reihe.sort_custom(func(a, b): return a[0] < b[0])
	var gruben: Array = []
	var schilder: Array = []
	var arbeiter := 0
	var ziel := int(cfg["leitungsbau"])
	for e in reihe:
		if gruben.size() >= ziel:
			break
		var s: Dictionary = e[1]
		var schritte: Array = w._schritte(s["linie"], 40.0)
		if schritte.size() < 4:
			continue
		var start := int(float(e[0]) * 997.0) % schritte.size()
		var halb := float(s["breite"]) * 0.5
		for k in schritte.size():
			var sch: Array = schritte[(start + k) % schritte.size()]
			var p: Vector2 = sch[0]
			var r: Vector2 = (sch[1] as Vector2).normalized()
			var seite := 1.0 if WeltBauer._hash(p, 205.0) < 0.5 else -1.0
			var sn := Vector2(r.y, -r.x) * seite
			var q := p + sn * (halb + 2.2)
			var frei := true
			for t in [-25.0, -6.0, 0.0, 6.0, 25.0]:
				var u: Vector2 = q + r * t
				if w._im_wasser(u, 3.0) or w._quert_strasse(u, s, strassen) or not _g._frei_ohne(u, 3.5, Vector2(INF, INF)):
					frei = false
					break
			if not frei:
				continue
			var a := atan2(sn.x, sn.y)  # -Z zur Fahrbahn, X entlang der Strasse
			var lage := Transform3D(Basis(Vector3.UP, a), Vector3(q.x, 0, q.y))
			gruben.append(lage)
			var schild_basis := Basis(Vector3.UP, atan2(r.x, r.y))
			for t in [-25.0, 25.0]:
				var u: Vector2 = p + sn * (halb + 1.0) + r * t
				schilder.append(Transform3D(schild_basis, Vector3(u.x, 0, u.y)))
			_g._box_dazu([Vector3(q.x, 0, q.y), Vector2(14.0, 5.0), a])
			arbeiter += _arbeiter(lage, GRABEN_ARBEITER, 2)
			if not w.gaerten_beispiele.has("leitungsbau"):
				w.gaerten_beispiele["leitungsbau"] = lage
			break
	var mat := WeltRequisiten.material(0.85)
	w._kacheln("Leitungsbau", WeltRequisiten.leitungsbau(), gruben, [], mat, 300.0)  # text-ok: Knotenname
	w._kacheln("Baustellenschild", WeltRequisiten.baustellenschild(), schilder, [], mat, 260.0)  # text-ok: Knotenname
	statistik["leitungsbau"] = gruben.size()
	statistik["leitungsbau_arbeiter"] = arbeiter


func karte_strassen() -> Array:
	return w.karte["strassen"]
