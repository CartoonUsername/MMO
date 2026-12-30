class_name Strassennetz
extends RefCounted
## Strassennetz der Region Grauthal als gerichteter Graph (Verkehr, Inhaberwunsch vom 2026-11-30).
## Knoten sind die Stuetzpunkte der Linienzuege aus weltkarte.json; wo eine Strasse auf einer anderen endet oder sie
## kreuzt, wird die andere dort geteilt, damit eine Kreuzung entsteht. Jede Strasse ergibt zwei Fahrspuren
## (Rechtsverkehr): die Spur liegt um `versatz` rechts der Mittellinie. Strassen schmaler als `mindestbreite`
## (Feldwege) bekommen keinen Verkehr. Reine Geometrie, ohne Szenenbaum: auch im Testlaeufer pruefbar.

const VEREINEN_M := 2.0       ## Punkte naeher als das sind derselbe Knoten
const BERUEHREN_M := 1.5      ## Ein Endpunkt so nah an einer anderen Strasse teilt sie
const RASTER := 64.0          ## Zellgroesse der Suchraster (AP154)
var _knoten_raster := {}

var knoten: Array = []        ## Vector2 je Knoten
var kanten: Array = []        ## gerichtete Kanten: {von, nach, laenge, richtung, rechts, tempo, versatz, strasse, gegen}
var ausgaenge: Array = []     ## je Knoten: Kanten-IDs, die dort beginnen


static func aus_karte(karte: Dictionary) -> Strassennetz:
	var netz := Strassennetz.new()
	netz._baue(karte)
	return netz


static func _v(p: Array) -> Vector2:
	return Vector2(float(p[0]), float(p[1]))


func _baue(karte: Dictionary) -> void:
	var cfg: Dictionary = karte.get("verkehr", {})
	var mindest := float(cfg.get("mindestbreite", 6))
	var tempo: Dictionary = cfg.get("tempo_kmh", {})
	var land: Array = cfg.get("landstrassen", [])
	var strassen: Array = karte["strassen"].filter(func(s): return float(s["breite"]) >= mindest)
	# Alle Punkte, an denen eine Strasse geteilt werden muss: eigene Stuetzpunkte und fremde Endpunkte darauf
	var alle_punkte: Array = []
	for s in strassen:
		for p in s["linie"]:
			alle_punkte.append(_v(p))
	# Echte Kreuzungen mitten auf zwei Abschnitten (ohne gemeinsamen Stuetzpunkt); AP154: nur Abschnitte derselben Rasterzelle
	var zellen := {}
	var gesehen := {}
	for i in strassen.size():
		var la: Array = strassen[i]["linie"]
		for m in la.size() - 1:
			var a := _v(la[m])
			var b := _v(la[m + 1])
			var nr := Vector2i(i, m)
			for z in _zellen(a, b, 0.0):
				for e in zellen.get(z, []):
					if e[0] == i or gesehen.has([nr, e[1]]):
						continue
					gesehen[[nr, e[1]]] = true
					var x: Variant = Geometry2D.segment_intersects_segment(e[2], e[3], a, b)
					if x != null:
						alle_punkte.append(x)
				if not zellen.has(z):
					zellen[z] = []
				zellen[z].append([i, nr, a, b])
	var punkt_raster := {}
	for p in alle_punkte:
		var z := Vector2i((p / RASTER).floor())
		if not punkt_raster.has(z):
			punkt_raster[z] = []
		punkt_raster[z].append(p)
	for s in strassen:
		var linie: Array = s["linie"]
		var folge: Array = []
		for i in linie.size() - 1:
			var a := _v(linie[i])
			var b := _v(linie[i + 1])
			var ab := b - a
			var l2 := ab.length_squared()
			if l2 < 0.01:
				continue
			var teil: Array = [[0.0, a]]
			for z in _zellen(a, b, BERUEHREN_M):
				for p in punkt_raster.get(z, []):
					var u := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
					if u > 0.001 and u < 0.999 and (a + ab * u).distance_to(p) <= BERUEHREN_M:
						teil.append([u, a + ab * u])
			teil.sort_custom(func(x, y): return x[0] < y[0])
			for t in teil:
				folge.append(t[1])
		folge.append(_v(linie[-1]))
		var kmh := float(tempo.get("standard", 50))
		if s.get("platz", false):
			kmh = float(tempo.get("platz", 20))
		elif s["id"] in land or s.get("belag", "") == "landstrasse":
			kmh = float(tempo.get("landstrasse", 70))
		elif float(s["breite"]) < 8.0:
			kmh = float(tempo.get("schmal", 30))
		var versatz := clampf(float(s["breite"]) * 0.25, 1.5, 3.2)
		var vorher := -1
		for p in folge:
			var k := _knoten_fuer(p)
			if vorher >= 0 and k != vorher:
				_kantenpaar(vorher, k, kmh / 3.6, versatz, str(s["id"]))
			vorher = k


## Rasterzellen, die das umschliessende Rechteck der Strecke (um rand erweitert) beruehrt.
static func _zellen(a: Vector2, b: Vector2, rand: float) -> Array:
	var von := Vector2i(((a.min(b) - Vector2(rand, rand)) / RASTER).floor())
	var bis := Vector2i(((a.max(b) + Vector2(rand, rand)) / RASTER).floor())
	var aus: Array = []
	for x in range(von.x, bis.x + 1):
		for y in range(von.y, bis.y + 1):
			aus.append(Vector2i(x, y))
	return aus


func _knoten_fuer(p: Vector2) -> int:
	var best := -1
	for z in _zellen(p, p, VEREINEN_M):
		for i in _knoten_raster.get(z, []):
			if (best < 0 or i < best) and (knoten[i] as Vector2).distance_to(p) < VEREINEN_M:
				best = i
	if best >= 0:
		return best
	var zelle := Vector2i((p / RASTER).floor())
	if not _knoten_raster.has(zelle):
		_knoten_raster[zelle] = []
	_knoten_raster[zelle].append(knoten.size())
	knoten.append(p)
	ausgaenge.append([])
	return knoten.size() - 1


func _kantenpaar(a: int, b: int, tempo: float, versatz: float, strasse: String) -> void:
	for e in ausgaenge[a]:
		if kanten[e]["nach"] == b:
			return  # doppelt (etwa Platz-Ring, der auf eine Strasse trifft)
	var hin := kanten.size()
	for paar in [[a, b, hin + 1], [b, a, hin]]:
		var p: Vector2 = knoten[paar[0]]
		var q: Vector2 = knoten[paar[1]]
		var r := (q - p).normalized()
		kanten.append({"von": paar[0], "nach": paar[1], "laenge": p.distance_to(q), "richtung": r,
			"rechts": Vector2(-r.y, r.x), "tempo": tempo, "versatz": versatz, "strasse": strasse, "gegen": paar[2]})
		ausgaenge[paar[0]].append(kanten.size() - 1)


## Anzahl der Strassen, die an einem Knoten zusammenkommen (ab 3: Kreuzung oder Einmuendung).
func grad(k: int) -> int:
	return ausgaenge[k].size()


## Punkt auf der rechten Fahrspur der Kante, s Meter nach ihrem Anfang.
func spurpunkt(e: int, s: float) -> Vector2:
	var k: Dictionary = kanten[e]
	return (knoten[k["von"]] as Vector2) + (k["richtung"] as Vector2) * s + (k["rechts"] as Vector2) * float(k["versatz"])


## Waehlt die Kante nach e. Wenden nur in der Sackgasse; geradeaus ist doppelt so wahrscheinlich wie abbiegen.
func naechste_kante(e: int, rng: RandomNumberGenerator) -> int:
	var k: Dictionary = kanten[e]
	var moeglich: Array = (ausgaenge[k["nach"]] as Array).filter(func(x): return x != k["gegen"])
	if moeglich.is_empty():
		return k["gegen"]
	var gewichte: Array = []
	var summe := 0.0
	for x in moeglich:
		var g := 2.0 if (kanten[x]["richtung"] as Vector2).dot(k["richtung"]) > 0.85 else 1.0
		gewichte.append(g)
		summe += g
	var z := rng.randf() * summe
	for i in moeglich.size():
		z -= float(gewichte[i])
		if z <= 0.0:
			return moeglich[i]
	return moeglich[-1]


func gesamtlaenge() -> float:
	var s := 0.0
	for k in kanten:
		s += float(k["laenge"])
	return s * 0.5


## Wie viele Knoten von Knoten 0 aus erreichbar sind (Zusammenhang des befahrbaren Netzes).
func erreichbar_von(start: int) -> int:
	var gesehen := {start: true}
	var offen: Array = [start]
	while not offen.is_empty():
		var k: int = offen.pop_back()
		for e in ausgaenge[k]:
			var n: int = kanten[e]["nach"]
			if not gesehen.has(n):
				gesehen[n] = true
				offen.append(n)
	return gesehen.size()
