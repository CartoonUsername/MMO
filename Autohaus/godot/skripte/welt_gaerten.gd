class_name WeltGaerten
extends RefCounted
## Runde 13 (AP107, AP108; Vorschlag Claude 2026-12-03, Inhaber: „mach weiter mit der nächsten Runde“ nach Runde 12
## mit Siedlungen und mehr Menschen): Leben an und um die Haeuser.
## AP107 Vorgaerten in den Siedlungen: Plattenweg von der Haustuer zum Wohnweg, Hecke, Latten- oder Stabzaun mit Tor an
## der Grundstuecksgrenze, Muelltonnen und Briefkasten am Tor; hinter dem Haus Waeschespinne, Trampolin oder
## Geraetehaus; Spielplaetze hinter einem Teil der Wendehammer.
## AP108 Fassaden: Balkone an Mehrfamilienhaeusern mit Flachdach, Blumenkaesten unter den Fenstern der Steildachhaeuser.
## Alles sitzt im Fensterraster des Fassaden-Shaders (fassade.gdshader: Raster um floor(Hausmitte), Achse 3,4 m,
## Geschoss 3,1 m), damit Tuer, Fenster und Balkon zusammenpassen. Anteile in weltkarte.gaerten, Abwechslung aus Hashes
## der Lage (der Weltzufall bleibt unberuehrt). Nur Darstellung, keine Spielregel.
##
## Achsen der Haeuser (_haus_eintragen): br liegt quer zur Strasse (lokale X-Achse), tf entlang der Strasse; die Front
## zur Strasse steht br/2 vor der Hausmitte und ist tf breit.

const ACHSE := 3.4      ## fassade.gdshader `achse` (Vorgabe, an Wohnhaeusern nicht ueberschrieben)
const GESCHOSS := 3.1   ## fassade.gdshader `geschoss`
const FENSTER_UNTEN := 0.30  ## y0 im Shader fuer Obergeschosse (Anteil des Geschosses)
const FENSTER_OBEN := 0.80   ## y1
const FENSTER_BREITE := 1.56 ## (1 - 2 * 0,27) * ACHSE
const BALKON_FARBEN := [Color(0.94, 0.93, 0.90), Color(0.40, 0.42, 0.45), Color(0.72, 0.62, 0.48), Color(0.55, 0.66, 0.74),
	Color(0.62, 0.30, 0.24)]  # AP178: Weiss, Anthrazit, Holz, Taubenblau, Rostrot
const ZAUN_FARBEN := {"holzzaun": [Color(0.95, 0.95, 0.93), Color(0.62, 0.48, 0.34), Color(0.40, 0.48, 0.38)],
	"metallzaun": [Color(0.22, 0.23, 0.25), Color(0.30, 0.32, 0.34)]}
const HAUS_FARBEN := [Color(0.62, 0.48, 0.34), Color(0.45, 0.52, 0.42), Color(0.60, 0.30, 0.24), Color(0.70, 0.70, 0.66)]
const TRAMPOLIN_FARBEN := [Color(0.20, 0.45, 0.75), Color(0.25, 0.60, 0.30), Color(0.85, 0.30, 0.25)]

var w: WeltBauer
var cfg: Dictionary
var statistik := {}
var _raster := {}  ## Vector2i -> Eintraege aus gebaeude_boxen (Zelle RASTER m), fuer schnelle Platzpruefungen
const RASTER := 32.0
const GROESSTE := 40.0  ## groesster halber Durchmesser eines Gebaeudes (Hallen), so weit wird gesucht


func _init(p_w: WeltBauer) -> void:
	w = p_w
	cfg = w.karte.get("gaerten", {})


func baue(details: Array) -> void:
	if cfg.is_empty():
		return
	for g in w.gebaeude_boxen:
		_ins_raster(g)
	_vorgaerten(details)
	_spielplaetze()
	_fassaden(details)
	_grundstuecke(details)
	w.statistik["gaerten"] = statistik


# ------------------------------------------------------------------ Hilfen (statisch, getestet)
## Fassade eines Hauses zur Strasse (seite 1) oder nach hinten (seite -1): Mitte der Fassade, Richtung nach aussen,
## Tangente wie im Shader (cross(UP, Normale)), Lage u0 der mittleren Fensterachse (Tuer) auf der Tangente, Breite,
## Drehung fuer Teile mit -Z nach aussen.
static func fassade(d: Dictionary, seite: float = 1.0) -> Dictionary:
	var m: Vector2 = d["m"]
	var aussen: Vector2 = (d["zur_strasse"] as Vector2) * seite
	var t := Vector2(aussen.y, -aussen.x)
	return {"mitte": m + aussen * float(d["br"]) * 0.5, "aussen": aussen, "t": t,
		"u0": -(m - m.floor()).dot(t), "breite": float(d["tf"]), "dreh": atan2(-aussen.x, -aussen.y)}


## Lagen u der Fensterachsen auf der Fassade, bei denen ein Teil der halben Breite `halb` ganz auf die Wand passt.
static func achsen(breite: float, u0: float, halb: float) -> Array:
	var aus: Array = []
	var n := -int(ceil(breite / ACHSE)) - 1
	while n <= int(ceil(breite / ACHSE)) + 1:
		var u := u0 + n * ACHSE
		if absf(u) + halb <= breite * 0.5:
			aus.append(u)
		n += 1
	return aus


## Obergeschosse, deren Fenster ganz unter der Traufe liegen (k = 1, 2, ...).
static func geschosse(h: float) -> Array:
	var aus: Array = []
	var k := 1
	while k * GESCHOSS + FENSTER_OBEN * GESCHOSS <= h:
		aus.append(k)
		k += 1
	return aus


## Plan des Vorgartens: Lage des Eingangs (Tuerachse, -Z zum Weg), Art der Einfriedung und ihre Stuecke links und
## rechts vom Tor [Mitte (Vector2), Laenge].
static func vorgarten_plan(d: Dictionary, zaun: float, anteile: Dictionary) -> Dictionary:
	var f := fassade(d)
	var mitte: Vector2 = f["mitte"]
	var t: Vector2 = f["t"]
	var aussen: Vector2 = f["aussen"]
	var u0: float = f["u0"]
	var halb: float = float(f["breite"]) * 0.5
	var tuer := mitte + t * u0
	var z := WeltBauer._hash(d["m"], 130.0)
	var art := "metallzaun"
	if z < float(anteile["hecke"]):
		art = "hecke"
	elif z < float(anteile["hecke"]) + float(anteile["holzzaun"]):
		art = "holzzaun"
	var stuecke: Array = []
	for von_bis in [[-halb, u0 - 0.85], [u0 + 0.85, halb]]:
		var l: float = von_bis[1] - von_bis[0]
		if l > 0.6:
			stuecke.append([mitte + aussen * zaun + t * (von_bis[0] + l * 0.5), l])
	return {"eingang": Transform3D(Basis(Vector3.UP, f["dreh"]), Vector3(tuer.x, 0, tuer.y)), "art": art, "stuecke": stuecke,
		"dreh": f["dreh"], "t": t}


## Balkone eines Hauses: je Fassade (vorn und hinten) jede zweite Fensterachse, in jedem Obergeschoss bis unter die
## Traufe; Lage an der Wand auf Hoehe des Geschossbodens, -Z nach aussen.
static func balkon_lagen(d: Dictionary) -> Array:
	var aus: Array = []
	var h: float = d["h"]
	for seite in [1.0, -1.0]:
		var f := fassade(d, seite)
		var versatz := int(WeltBauer._hash(d["m"], 153.0 + seite) * 2.0)
		var mitte: Vector2 = f["mitte"]
		var t: Vector2 = f["t"]
		var i := 0
		for u in achsen(float(f["breite"]), float(f["u0"]), 1.45):
			i += 1
			if (i + versatz) % 2 == 1:
				continue
			for k in geschosse(h):
				var p: Vector2 = mitte + t * float(u)
				aus.append(Transform3D(Basis(Vector3.UP, f["dreh"]), Vector3(p.x, k * GESCHOSS, p.y)))
	return aus


## Blumenkaesten: unter jedem ganzen Fenster der Obergeschosse an der Front, Unterkante auf der Fensterbank.
static func blumenkasten_lagen(d: Dictionary) -> Array:
	var aus: Array = []
	var f := fassade(d)
	var mitte: Vector2 = f["mitte"]
	var t: Vector2 = f["t"]
	for u in achsen(float(f["breite"]), float(f["u0"]), FENSTER_BREITE * 0.5):
		for k in geschosse(float(d["h"])):
			var p: Vector2 = mitte + t * float(u)
			aus.append(Transform3D(Basis(Vector3.UP, f["dreh"]), Vector3(p.x, k * GESCHOSS + FENSTER_UNTEN * GESCHOSS, p.y)))
	return aus


# ------------------------------------------------------------------ AP107
func _vorgaerten(details: Array) -> void:
	var vorgarten := float(w.karte["siedlungen"]["vorgarten"])
	var zaun := vorgarten - float(cfg["zaun_abstand_weg"])
	var anteile: Dictionary = cfg["einfriedung"]
	var hinten: Dictionary = cfg["hinten"]
	var eingang: Array = []
	var eingang_ohne: Array = []
	var hecke: Array = []
	var hecke_farben: Array = []
	var zaeune := {"holzzaun": [], "metallzaun": []}
	var zaun_farben := {"holzzaun": [], "metallzaun": []}
	var garten := {"waeschespinne": [], "trampolin": [], "geraetehaus": []}
	var garten_farben := {"waeschespinne": [], "trampolin": [], "geraetehaus": []}
	for d in details:
		if not d.get("siedlung", false):
			continue
		var m: Vector2 = d["m"]
		var plan := vorgarten_plan(d, zaun, anteile)
		# Seegrund hat schon Briefkasten und Gartenlaterne an der Einfahrt (AP88)
		(eingang_ohne if d["region"] == "seegrund" else eingang).append(plan["eingang"])
		var basis := Basis(Vector3.UP, plan["dreh"])
		var art: String = plan["art"]
		if art == "holzzaun" and d["region"] != "seegrund" and not w.gaerten_beispiele.has("vorgarten"):
			w.gaerten_beispiele["vorgarten"] = plan["eingang"]
		for s in plan["stuecke"]:
			var p: Vector2 = s[0]
			var l: float = s[1]
			if art == "hecke":
				hecke.append(Transform3D(basis.scaled_local(Vector3(l, 1.1, 0.7)), Vector3(p.x, 0.55, p.y)))
				hecke_farben.append(Color.from_hsv(0.27 + WeltBauer._hash(m, 5.0) * 0.05, 0.45, 0.30 + WeltBauer._hash(m, 6.0) * 0.08))
				continue
			var felder := maxi(1, roundi(l / 2.0))
			var feld := l / felder
			var farben: Array = ZAUN_FARBEN[art]
			var farbe: Color = farben[int(WeltBauer._hash(m, 132.0) * farben.size()) % farben.size()]
			for k in felder:
				var q: Vector2 = p + (plan["t"] as Vector2) * (-l * 0.5 + feld * (k + 0.5))
				zaeune[art].append(Transform3D(basis.scaled_local(Vector3(feld / 2.0, 1, 1)), Vector3(q.x, 0, q.y)))
				zaun_farben[art].append(farbe)
		# hinter dem Haus: Waeschespinne links, Trampolin rechts, Geraetehaus in der hinteren Ecke
		var f := fassade(d, -1.0)
		var hm: Vector2 = f["mitte"]
		var ha: Vector2 = f["aussen"]
		var ht: Vector2 = f["t"]
		var breite: float = f["breite"]
		var plaetze := {"waeschespinne": [3.5, -0.25 * breite, 1.6], "trampolin": [5.0, 0.25 * breite, 1.8],
			"geraetehaus": [7.5, (0.5 * breite - 1.3) * (1.0 if WeltBauer._hash(m, 139.0) < 0.5 else -1.0), 1.5]}
		var k := 0
		for art_h in plaetze:
			k += 1
			if WeltBauer._hash(m, 133.0 + k) >= float(hinten[art_h]):
				continue
			var pl: Array = plaetze[art_h]
			var p: Vector2 = hm + ha * float(pl[0]) + ht * float(pl[1])
			var r: float = pl[2]
			if w._im_wasser(p, r) or w._neben_strasse(p, r + 1.0) or not _frei_ohne(p, r, m):
				continue
			garten[art_h].append(Transform3D(Basis(Vector3.UP, float(f["dreh"]) + PI), Vector3(p.x, 0, p.y)))
			if art_h == "trampolin" and not w.gaerten_beispiele.has("garten"):
				w.gaerten_beispiele["garten"] = garten[art_h][-1]
			var farbe := Color.WHITE
			if art_h == "trampolin":
				farbe = TRAMPOLIN_FARBEN[k % TRAMPOLIN_FARBEN.size()]
			elif art_h == "geraetehaus":
				farbe = HAUS_FARBEN[int(WeltBauer._hash(m, 138.0) * HAUS_FARBEN.size()) % HAUS_FARBEN.size()]
			garten_farben[art_h].append(farbe)
			_box_dazu([Vector3(p.x, 0, p.y), Vector2(r * 2.0, r * 2.0), float(f["dreh"])])
	var mat := WeltRequisiten.material(0.85)
	var lang := vorgarten + 0.2  # Weg reicht bis an den Wohnwegrand
	w._kacheln("Vorgarten_Eingang", WeltRequisiten.vorgarten_eingang(lang, zaun, true), eingang, _weiss(eingang.size()), mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Vorgarten_Eingang_Seegrund", WeltRequisiten.vorgarten_eingang(lang, zaun, false), eingang_ohne, _weiss(eingang_ohne.size()), mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Vorgarten_Hecke", WeltRequisiten.einheitswuerfel(), hecke, hecke_farben, mat, 400.0)  # text-ok: Knotenname
	for i in hecke.size():
		w.nahlaub.hecke(hecke[i], hecke_farben[i])  # AP157: Blaetter in der Naehe
	w._kacheln("Vorgarten_Holzzaun", WeltRequisiten.zaun_holz(), zaeune["holzzaun"], zaun_farben["holzzaun"], mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Vorgarten_Metallzaun", WeltRequisiten.zaun_metall(), zaeune["metallzaun"], zaun_farben["metallzaun"], mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Garten_Waeschespinne", WeltRequisiten.waeschespinne(), garten["waeschespinne"], garten_farben["waeschespinne"], mat, 260.0)  # text-ok: Knotenname
	w._kacheln("Garten_Trampolin", WeltRequisiten.trampolin(), garten["trampolin"], garten_farben["trampolin"], mat, 300.0)  # text-ok: Knotenname
	w._kacheln("Garten_Geraetehaus", WeltRequisiten.geraetehaus(), garten["geraetehaus"], garten_farben["geraetehaus"], mat, 350.0)  # text-ok: Knotenname
	statistik["eingaenge"] = eingang.size() + eingang_ohne.size()
	statistik["hecken"] = hecke.size()
	statistik["zaunfelder"] = zaeune["holzzaun"].size() + zaeune["metallzaun"].size()
	statistik["waeschespinnen"] = garten["waeschespinne"].size()
	statistik["trampoline"] = garten["trampolin"].size()
	statistik["geraetehaeuser"] = garten["geraetehaus"].size()


## Spielplatz 13 m hinter dem Ende eines Teils der Wohnwege (hinter dem Wendehammer), wenn dort Platz ist; die Bank
## kommt zu den Baenken (Eltern sitzen darauf), die Kinder stellt welt_ortsbild._gruppen auf Schaukel und Sandkasten.
func _spielplaetze() -> void:
	var lagen: Array = []
	for ww in w.wohnwege:
		var anfang: Vector2 = ww[0]
		var n: Vector2 = ww[1]
		if WeltBauer._hash(anfang, 140.0) >= float(cfg["spielplatz_anteil"]):
			continue
		var ende: Vector2 = anfang + n * float(ww[2])
		var p: Vector2 = ende + n * 13.0
		# der eigene Wendehammer (Freihaltung 14 x 14 m um das Wegende) zaehlt nicht
		if w._im_wasser(p, 8.0) or w._neben_strasse(p, 9.0) or not _frei_ohne(p, 6.5, ende):
			continue
		var winkel := atan2(n.x, n.y)  # -Z zeigt zurueck zum Wendehammer
		var lage := Transform3D(Basis(Vector3.UP, winkel), Vector3(p.x, 0, p.y))
		lagen.append(lage)
		w.spielplaetze.append([lage, anfang])
		w.baenke_lagen.append(lage * Transform3D(Basis(), WeltRequisiten.SPIELPLATZ_BANK))
		_box_dazu([Vector3(p.x, 0, p.y), Vector2(12.0, 10.0), winkel])
	w._kacheln("Spielplatz", WeltRequisiten.spielplatz(), lagen, _weiss(lagen.size()), WeltRequisiten.material(0.85), 450.0)  # text-ok: Knotenname
	statistik["spielplaetze"] = lagen.size()


# ------------------------------------------------------------------ AP108
## AP137: Balkone und Blumenkaesten nur nah (vorher 420 und 240 m ab 400-m-Kacheln, also bis ~700 m): 100-m-Kacheln, Rand 0,4
const BALKON_SICHT := 150.0
const KASTEN_SICHT := 90.0


func _fassaden(details: Array) -> void:
	var bcfg: Dictionary = cfg["balkone"]
	var kcfg: Dictionary = cfg["blumenkaesten"]
	var balkone := [[], [], []]
	var balkon_farben := [[], [], []]
	var kaesten: Array = []
	for d in details:
		if d.get("meshy", false):
			continue  # AP152: Meshy-Haeuser haben ihre Fenster woanders, die Kaesten und Balkone schwebten davor
		var m: Vector2 = d["m"]
		var h: float = d["h"]
		var region: String = d["region"]
		var siedlung: bool = d.get("siedlung", false)
		var form := w._dachform(m, h, region, siedlung)
		if form == "":
			if not (region in bcfg["regionen"]) or h < float(bcfg["ab_hoehe"]) or WeltBauer._hash(m, 150.0) >= float(bcfg["anteil_haeuser"]):
				continue
			if region == "walbek" and WeltBauer._hash(m, 14.0) < 0.55:
				continue  # Sheddach-Hallen der Drahtzieherei (welt_bauer._hausdetails)
			var farbe: Color = BALKON_FARBEN[int(WeltBauer._hash(m, 151.0) * BALKON_FARBEN.size()) % BALKON_FARBEN.size()]
			for l in balkon_lagen(d):
				var o: Vector3 = (l as Transform3D).origin
				var vorn: Vector3 = (l as Transform3D) * Vector3(0, 0, -1.3)
				if _in_anderem_gebaeude(Vector2(vorn.x, vorn.z), m):
					continue
				var z := WeltBauer._hash(Vector2(o.x, o.z) + Vector2(o.y, 0), 152.0)
				var v := 1 if z < float(bcfg["pflanzen"]) else (2 if z < float(bcfg["pflanzen"]) + float(bcfg["schuessel"]) else 0)
				balkone[v].append(l)
				balkon_farben[v].append(farbe)
				if region == "lindhafen" and o.y > 4.0 and not w.gaerten_beispiele.has("balkon"):
					w.gaerten_beispiele["balkon"] = l
		elif (region in kcfg["regionen"] or siedlung) and WeltBauer._hash(m, 154.0) < float(kcfg["anteil_haeuser"]):
			var neu := blumenkasten_lagen(d)
			if region == "oberdorne" and neu.size() >= 2 and not w.gaerten_beispiele.has("blumenkasten"):
				w.gaerten_beispiele["blumenkasten"] = neu[0]
			kaesten.append_array(neu)
	var mat := WeltRequisiten.material(0.8)
	for v in 3:
		w._kacheln("Balkon_%d" % v, WeltRequisiten.balkon(v), balkone[v], balkon_farben[v], mat, BALKON_SICHT, WeltBauer.NAH_KACHEL, 0.0, false, WeltBauer.NAH_RAND)  # text-ok: Knotenname
	w._kacheln("Blumenkasten", WeltRequisiten.blumenkasten(), kaesten, _weiss(kaesten.size()), mat, KASTEN_SICHT, WeltBauer.NAH_KACHEL, 0.0, false, WeltBauer.NAH_RAND)  # text-ok: Knotenname
	for k in w.get_children():
		if str(k.name).begins_with("Blumenkasten_"):  # text-ok: Knotenname
			w.saison_knoten.append(k)
	statistik["balkone"] = balkone[0].size() + balkone[1].size() + balkone[2].size()
	statistik["blumenkaesten"] = kaesten.size()


# ------------------------------------------------------------------ AP155
## Gaerten an den Haeusern nach Grundriss (V74): vorn Hecke oder Zaun mit Oeffnung und Plattenweg, seitlich und hinten
## Hecken, Baeume und Buesche, ab und zu Geraetehaus oder Trampolin. Was auf Strasse, Gehweg, Wasser, an einem Ort des
## Spiels oder in einem Haus laege, faellt weg. Alles aus Hashes der Lage, der Weltzufall bleibt unberuehrt.
const FEIN := 16.0       ## Zellgroesse der Haussuche
const ORT_FREI := 22.0   ## so weit bleiben Gaerten von den Orten des Spiels weg
var _fein := {}          ## Vector2i -> Eintraege aus gebaeude_boxen, die die Zelle beruehren koennen
var _belegt := {}        ## [Art, Zelle] -> true, damit Nachbarn keine doppelten Hecken und Baeume setzen


func _fein_dazu(g: Array) -> void:
	var c := Vector2(g[0].x, g[0].z)
	var r: float = (g[1] as Vector2).length() * 0.5 + 3.0  # 3 m: groesster Abstand, den _am_haus prueft
	var von := Vector2i(((c - Vector2(r, r)) / FEIN).floor())
	var bis := Vector2i(((c + Vector2(r, r)) / FEIN).floor())
	for x in range(von.x, bis.x + 1):
		for y in range(von.y, bis.y + 1):
			var k := Vector2i(x, y)
			if not _fein.has(k):
				_fein[k] = []
			_fein[k].append(g)


## Liegt p naeher als rand (hoechstens 3 m) an einem Haus (gedrehte Boxen)?
func _am_haus(p: Vector2, rand: float) -> bool:
	for g in _fein.get(Vector2i((p / FEIN).floor()), []):
		var d := p - Vector2(g[0].x, g[0].z)
		var a: float = g[2]
		if absf(d.dot(Vector2(cos(a), -sin(a)))) < g[1].x * 0.5 + rand and absf(d.dot(Vector2(sin(a), cos(a)))) < g[1].y * 0.5 + rand:
			return true
	return false


## Frei: nicht am Haus, mindestens `weg` neben Fahrbahn und Gehweg (strassen: [a, b, Rand]), nicht im Wasser, kein Ort.
func _platz(p: Vector2, haus: float, weg: float, strassen: Array) -> bool:
	if _am_haus(p, haus):
		return false
	for e in strassen:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, e[0], e[1])) < float(e[2]) + weg:
			return false
	for q: Vector3 in w.ort_positionen.values():
		if Vector2(q.x, q.z).distance_squared_to(p) < ORT_FREI * ORT_FREI:
			return false
	return not w._im_wasser(p, 1.0)


## Merkt sich die Zelle (Kantenlaenge zelle) je Art; false, wenn dort schon etwas steht.
func _neu_dort(art: String, p: Vector2, zelle: float) -> bool:
	var k := [art, Vector2i((p / zelle).floor())]
	if _belegt.has(k):
		return false
	_belegt[k] = true
	return true


## Stuecke (hoechstens 2,5 m) einer Grundstuecksgrenze von a nach b, soweit dort Platz ist: [Mitte, Laenge, Richtung].
func _grenze(a: Vector2, b: Vector2, strassen: Array) -> Array:
	var aus: Array = []
	var l := a.distance_to(b)
	if l < 0.8:
		return aus
	var r := (b - a) / l
	var n := int(ceil(l / 2.5))
	for i in n:
		var p := a + r * (l / n) * (i + 0.5)
		if _platz(p, 0.3, 0.15, strassen) and _neu_dort("grenze", p, 1.8):
			aus.append([p, l / n, r])
	return aus


## Der Garten eines Hauses (Eintrag aus _haus_details) als Lagen in der Ebene. Braucht _fein (alle Haeuser).
func grundstueck_plan(d: Dictionary) -> Dictionary:
	var g: Dictionary = cfg["grundriss"]
	var m: Vector2 = d["m"]
	var zur: Vector2 = d["zur_strasse"]
	var quer := Vector2(-zur.y, zur.x)
	var tiefe := float(d["br"])
	var front := float(d["tf"])
	var vorn := m + zur * tiefe * 0.5
	var plan := {"art": "", "vorn": [], "grenzen": [], "weg": [], "baeume": [], "buesche": [], "geraetehaus": [], "trampolin": []}
	var ortschaft := w.region_bei(m) in WeltBauer.ORTSREGIONEN
	var strassen: Array = []
	var luecke := INF  # Abstand Hauswand bis Gehweg oder Fahrbahn vor der Front
	for e in w._abschnitte(m, tiefe + front * 0.5 + 25.0):  # so weit reicht der Garten
		var s: Dictionary = e[3]
		var gehweg: bool = ortschaft and not (s.get("belag", "") in ["feldweg", "landstrasse"] or s.get("platz", false) or s.get("bruecke", false) or s.get("land", false))
		var rand := float(e[2]) + (WeltBauer.GEHWEG_BREITE if gehweg else 0.0)
		strassen.append([e[0], e[1], rand])
		var q := Geometry2D.get_closest_point_to_segment(vorn, e[0], e[1])
		if (q - vorn).normalized().dot(zur) > 0.7:
			luecke = minf(luecke, vorn.distance_to(q) - rand)
	var vorgarten := luecke >= 1.4 and luecke <= float(g["vorgarten_max_m"])
	var tief := luecke - 0.4 if vorgarten else 2.5  # wo die vordere Grenze liegt, von der Front aus
	var halb := front * 0.5 + 1.2
	var hinten := 7.0 + WeltBauer._hash(m, 204.0) * 6.0
	var bauernhof: bool = d["region"] == "hof"
	var z := WeltBauer._hash(m, 201.0)
	var anteile: Dictionary = g["einfriedung"]
	if vorgarten:
		if not bauernhof and z < float(anteile["hecke"]):
			plan["art"] = "hecke"
		elif not bauernhof and z < float(anteile["hecke"]) + float(anteile["holzzaun"]):
			plan["art"] = "holzzaun"
		if plan["art"] != "":
			var c := vorn + zur * tief
			plan["vorn"] = _grenze(c - quer * halb, c - quer * 0.9, strassen) + _grenze(c + quer * 0.9, c + quer * halb, strassen)
		var mitte_weg := vorn + zur * tief * 0.5
		if _platz(mitte_weg, 0.0, 0.0, strassen):
			plan["weg"] = [mitte_weg, tief]
	var seite := 1.0 if WeltBauer._hash(m, 202.0) < 0.5 else -1.0
	var ende := m - zur * (tiefe * 0.5 + hinten)
	if not bauernhof and WeltBauer._hash(m, 203.0) < float(g["seitenhecke"]):
		plan["grenzen"] = _grenze(vorn + zur * tief + quer * halb * seite, ende + quer * halb * seite, strassen)
	if not bauernhof and WeltBauer._hash(m, 206.0) < float(g["rueckhecke"]):
		plan["grenzen"] += _grenze(ende - quer * halb, ende + quer * halb, strassen)
	# Geraete zuerst, damit kein Baum hindurchwaechst
	var rueck := m - zur * tiefe * 0.5
	for art in [["geraetehaus", 207.0, rueck - zur * (hinten - 2.0) - quer * seite * (halb - 1.8), 1.6],
			["trampolin", 208.0, rueck - zur * 4.5 + quer * seite * front * 0.2, 2.0]]:
		if not bauernhof and WeltBauer._hash(m, art[1]) < float(g[art[0]]) and _platz(art[2], art[3], 1.0, strassen) and _neu_dort("baum", art[2], 3.5):
			plan[art[0]] = [art[2]]
	var b: Dictionary = g["baeume"]
	var wunsch: Array = []  # [Anteil, Lage, Hoehe]
	for i in 2:
		wunsch.append([float(b["hinten"] if i == 0 else b["zweiter"]),
			rueck - zur * (3.0 + WeltBauer._hash(m, 210.0 + i) * (hinten - 3.0)) + quer * (WeltBauer._hash(m, 212.0 + i) - 0.5) * front,
			4.5 + WeltBauer._hash(m, 214.0 + i) * 3.0])
	if vorgarten and tief > 3.5:
		wunsch.append([float(b["vorn"]), vorn + zur * tief * 0.55 - quer * seite * (halb - 2.0), 3.0 + WeltBauer._hash(m, 216.0) * 1.4])
	wunsch.append([float(b["seite"]), vorn - zur * 1.5 - quer * seite * (halb + 1.0), 4.5 + WeltBauer._hash(m, 225.0) * 2.0])  # zwischen den Haeusern, von der Strasse zu sehen
	if d["region"] in ["dorf", "hof"]:
		for i in 2:
			wunsch.append([float(b["dorf"]), m + quer * seite * (halb + 2.0 + i * 3.5) - zur * (WeltBauer._hash(m, 217.0 + i) * 8.0 - 2.0),
				6.0 + WeltBauer._hash(m, 219.0 + i) * 3.0])
	for i in wunsch.size():
		var p: Vector2 = wunsch[i][1]
		var h: float = wunsch[i][2]
		if WeltBauer._hash(m, 221.0 + i) < float(wunsch[i][0]) and _platz(p, minf(h * 0.3, 3.0), 1.0, strassen) and _neu_dort("baum", p, 3.5):
			plan["baeume"].append([p, h])
	var ecken := [vorn + zur * 0.8 - quer * (front * 0.5 - 0.7), vorn + zur * 0.8 + quer * (front * 0.5 - 0.7),
		rueck - zur * 1.2 + quer * front * 0.3]
	for i in ecken.size():
		if WeltBauer._hash(m, 227.0 + i) < float(g["busch"]) and (i == 2 or vorgarten) and _platz(ecken[i], 0.2, 0.4, strassen):
			plan["buesche"].append(ecken[i])
	return plan


func _grundstuecke(details: Array) -> void:
	if not cfg.has("grundriss"):
		return
	for g in w.gebaeude_boxen:
		_fein_dazu(g)
	var hecke: Array = []
	var hecke_f: Array = []
	var zaun: Array = []
	var zaun_f: Array = []
	var weg: Array = []
	var weg_f: Array = []
	var busch: Array = []
	var geraete: Array = []
	var geraete_f: Array = []
	var trampolin: Array = []
	var trampolin_f: Array = []
	var baeume := [[], []]
	var baum_f := [[], []]
	var gaerten := 0
	for d in details:
		if not d.get("echt", false) or d["region"] == "halle":
			continue
		var plan := grundstueck_plan(d)
		var m: Vector2 = d["m"]
		var zur: Vector2 = d["zur_strasse"]
		var gruen := Color.from_hsv(0.26 + WeltBauer._hash(m, 230.0) * 0.06, 0.48, 0.28 + WeltBauer._hash(m, 231.0) * 0.12)
		var stuecke: Array = plan["grenzen"].duplicate()
		if plan["art"] == "hecke":
			stuecke += plan["vorn"]
		for s in stuecke:
			var r: Vector2 = s[2]
			var hoch := 0.9 + WeltBauer._hash(m, 232.0) * 0.5
			var p: Vector2 = s[0]
			hecke.append(Transform3D(Basis(Vector3.UP, atan2(-r.y, r.x)).scaled_local(Vector3(s[1], hoch, 0.55)), Vector3(p.x, hoch * 0.5, p.y)))
			hecke_f.append(gruen)
		if plan["art"] == "holzzaun":
			var farben: Array = ZAUN_FARBEN["holzzaun"]
			var farbe: Color = farben[int(WeltBauer._hash(m, 233.0) * farben.size()) % farben.size()]
			for s in plan["vorn"]:
				var r: Vector2 = s[2]
				var p: Vector2 = s[0]
				zaun.append(Transform3D(Basis(Vector3.UP, atan2(-r.y, r.x)).scaled_local(Vector3(float(s[1]) / 2.0, 1, 1)), Vector3(p.x, 0, p.y)))
				zaun_f.append(farbe)
		if not plan["weg"].is_empty():
			var p: Vector2 = plan["weg"][0]
			weg.append(Transform3D(Basis(Vector3.UP, atan2(zur.x, zur.y)).scaled_local(Vector3(1.1, 0.04, plan["weg"][1])), Vector3(p.x, 0.05, p.y)))
			var v := 0.58 + WeltBauer._hash(m, 234.0) * 0.14
			weg_f.append(Color(v, v * 0.97, v * 0.92))
		for p: Vector2 in plan["buesche"]:
			var g := 0.7 + WeltBauer._hash(p, 235.0) * 0.6
			busch.append(Transform3D(Basis(Vector3.UP, WeltBauer._hash(p, 236.0) * TAU).scaled(Vector3.ONE * g), Vector3(p.x, 0, p.y)))
		var dreh := Basis(Vector3.UP, atan2(zur.x, zur.y))
		for p: Vector2 in plan["geraetehaus"]:
			geraete.append(Transform3D(dreh, Vector3(p.x, 0, p.y)))
			geraete_f.append(HAUS_FARBEN[int(WeltBauer._hash(m, 237.0) * HAUS_FARBEN.size()) % HAUS_FARBEN.size()])
		for p: Vector2 in plan["trampolin"]:
			trampolin.append(Transform3D(dreh, Vector3(p.x, 0, p.y)))
			trampolin_f.append(TRAMPOLIN_FARBEN[int(WeltBauer._hash(m, 238.0) * TRAMPOLIN_FARBEN.size()) % TRAMPOLIN_FARBEN.size()])
		for bm in plan["baeume"]:
			var p: Vector2 = bm[0]
			var h: float = bm[1]
			var art := 1 if WeltBauer._hash(p, 239.0) > 0.65 else 0
			baeume[art].append(Transform3D(Basis(Vector3.UP, WeltBauer._hash(p, 240.0) * TAU).scaled(Vector3(h * 0.95, h, h * 0.95)), Vector3(p.x, 0, p.y)))
			var hell := 0.82 + WeltBauer._hash(p, 241.0) * 0.18
			baum_f[art].append(Color(hell, hell, hell * 0.9))
			var f := CollisionShape3D.new()
			var c := CylinderShape3D.new()
			c.radius = 0.25
			c.height = 3.0
			f.shape = c
			f.position = Vector3(p.x, 1.5, p.y)
			w._kollision.add_child(f)
		gaerten += 1
	var mat := WeltRequisiten.material(0.9)
	var blaettrig := WeltRequisiten.material(0.95)
	blaettrig.set_shader_parameter("koernung", 1.0)
	var wuerfel := WeltRequisiten.einheitswuerfel()
	var k := 200.0  # groessere Kacheln als bei Haeusern: weniger Zeichenaufrufe
	w._kacheln("Grund_Hecke", wuerfel, hecke, hecke_f, blaettrig, 170.0, k)  # text-ok: Knotenname
	for i in hecke.size():
		w.nahlaub.hecke(hecke[i], hecke_f[i])
	for t in busch:
		w.nahlaub.busch(t, Color(0.27, 0.39, 0.20))
	w._kacheln("Grund_Zaun", WeltRequisiten.zaun_holz(), zaun, zaun_f, mat, 110.0, k)  # text-ok: Knotenname
	w._kacheln("Grund_Weg", wuerfel, weg, weg_f, mat, 110.0, k)  # text-ok: Knotenname
	w._kacheln("Grund_Busch", WeltRequisiten.busch_klein(), busch, _weiss(busch.size()), blaettrig, 90.0, k)  # text-ok: Knotenname
	w._kacheln("Grund_Geraetehaus", WeltRequisiten.geraetehaus(), geraete, geraete_f, mat, 220.0, k)  # text-ok: Knotenname
	w._kacheln("Grund_Trampolin", WeltRequisiten.trampolin(), trampolin, trampolin_f, mat, 130.0, k)  # text-ok: Knotenname
	var nah := float(cfg["grundriss"]["baum_nah_m"])
	var fern := float(cfg["grundriss"]["baum_fern_m"])
	for art in 2:
		var alt := WeltRequisiten.laubbaum(art)
		var form: Mesh = Laubwerk.passend(WeltBauer.MESHY_LAUBBAUM[art], alt)
		var name_ := "Grund_Baum%d" % art  # text-ok: Knotenname
		var blatt: Material = null  # Laubwerk bringt Rinde und Blaetter selbst mit
		if form == null:
			form = alt
			blatt = mat
		# wie die Baeume an den Wegen: Schatten nur ganz nah, dahinter dieselbe Form ohne, von weitem ein grober Ballen
		w._kacheln(name_ + "_nah", form, baeume[art], baum_f[art], blatt, WeltBauer.SCHATTEN_M, WeltBauer.NAH_KACHEL, 0.0, true, WeltBauer.NAH_RAND)  # text-ok: Knotenname
		w._kacheln(name_ + "_mitte", form, baeume[art], baum_f[art], blatt, nah, WeltBauer.NAH_KACHEL, WeltBauer.SCHATTEN_M, false, WeltBauer.NAH_RAND)  # text-ok: Knotenname
	# von weitem eine Form fuer beide Arten (ein Zeichenaufruf je Kachel)
	w._kacheln("Grund_Baum_fern", WeltRequisiten.baum_fern(WeltRequisiten.laubbaum(0).get_aabb()), baeume[0] + baeume[1],  # text-ok: Knotenname
		baum_f[0] + baum_f[1], mat, fern, WeltBauer.NAH_KACHEL, nah, false, WeltBauer.NAH_RAND)
	statistik["grundstuecke"] = {"haeuser": gaerten, "heckenstuecke": hecke.size(), "zaunfelder": zaun.size(), "wege": weg.size(),
		"baeume": baeume[0].size() + baeume[1].size(), "buesche": busch.size(), "geraetehaeuser": geraete.size(), "trampoline": trampolin.size()}


func _ins_raster(g: Array) -> void:
	var c: Vector3 = g[0]
	var k := Vector2i(floori(c.x / RASTER), floori(c.z / RASTER))
	if not _raster.has(k):
		_raster[k] = []
	_raster[k].append(g)


func _box_dazu(g: Array) -> void:
	w.gebaeude_boxen.append(g)
	_ins_raster(g)


func _nahe(p: Vector2, r: float) -> Array:
	var aus: Array = []
	var n := int(ceil((r + GROESSTE) / RASTER))
	var k := Vector2i(floori(p.x / RASTER), floori(p.y / RASTER))
	for dx in range(-n, n + 1):
		for dz in range(-n, n + 1):
			aus.append_array(_raster.get(k + Vector2i(dx, dz), []))
	return aus


## Frei von anderen Gebaeuden (gleiche Regel wie WeltOrtsbild._frei_ohne), das Haus bei `ohne` zaehlt nicht.
func _frei_ohne(p: Vector2, radius: float, ohne: Vector2) -> bool:
	for g in _nahe(p, radius):
		var c: Vector3 = g[0]
		if Vector2(c.x, c.z).distance_to(ohne) < 0.5:
			continue
		var gr: Vector2 = g[1]
		if p.distance_to(Vector2(c.x, c.z)) < radius + maxf(gr.x, gr.y) * 0.6:
			return false
	return true


## Liegt der Punkt in einem anderen Gebaeude (gedrehte Boxen aus gebaeude_boxen)?
func _in_anderem_gebaeude(p: Vector2, ohne: Vector2) -> bool:
	for g in _nahe(p, 0.0):
		var c: Vector3 = g[0]
		var c2 := Vector2(c.x, c.z)
		if c2.distance_to(ohne) < 0.5:
			continue
		var gr: Vector2 = g[1]
		var wk: float = g[2]
		var dd := p - c2
		var lx := dd.dot(Vector2(cos(wk), -sin(wk)))
		var lz := dd.dot(Vector2(sin(wk), cos(wk)))
		if absf(lx) < gr.x * 0.5 and absf(lz) < gr.y * 0.5:
			return true
	return false


static func _weiss(n: int) -> Array:
	var a: Array = []
	a.resize(n)
	a.fill(Color.WHITE)
	return a
