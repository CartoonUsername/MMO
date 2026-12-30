class_name VerkehrSim
extends RefCounted
## Fahrlogik des Verkehrs (Inhaberwunsch vom 2026-11-30), ohne Szenenbaum und damit im Testlaeufer pruefbar.
## Jedes Auto faehrt genau auf seiner rechten Fahrspur (an Knoten ein Bezier-Bogen auf die naechste), haelt das Tempo der
## Strasse, bremst vor Kurven und Sackgassen, haelt Abstand zum Vordermann und zum Spielerauto und faehrt nur in
## eine Kreuzung, wenn sie und die Ausfahrt dahinter frei sind (je Kreuzung ein Auto; wer am laengsten wartet,
## faehrt zuerst). Alle Werte sind Vorschlag (Claude). Fester Startwert: derselbe Verkehr bei jedem Start.

const LAENGE_M := 4.6          ## angenommene Wagenlaenge fuer den Abstand
const BESCHLEUNIGEN := 2.2     ## m/s^2
const BREMSEN := 6.0           ## m/s^2, hoechstens
const PLAN_BREMSEN := 3.0      ## m/s^2, mit dem vor Kurven und Hindernissen geplant wird
const KREUZUNG_M := 14.0       ## ab hier (plus Bremsweg) wird die Kreuzung angefragt
const HALTELINIE_M := 9.0      ## hier wird gewartet, wenn sie belegt ist
const SICHT_M := 40.0
const SPUR_BREITE := 2.0       ## seitlich so nah gilt ein Hindernis als in der eigenen Spur
## Ampeln (AP16, Vorschlag Claude): an Kreuzungen breiter Strassen; zwei Phasen (eine Achse gruen, die andere rot),
## je 20 Sekunden gruen, danach 3 Sekunden alle rot.
const AMPEL_GRUEN_S := 20.0
const AMPEL_ALLE_ROT_S := 3.0
const AMPEL_MINDESTBREITE := 10.0
const BLINKER_M := 35.0         ## so weit vor einer Abbiegung wird geblinkt

var netz: Strassennetz
var rng := RandomNumberGenerator.new()
var autos: Array = []          ## je Auto: {pos, richtung, v, route, s, halte, wartet, fragt, wende}
var belegt: Dictionary = {}    ## Knoten -> Auto-Index
var ampeln: Dictionary = {}    ## Knoten -> Bezugsachse (Vector2) der Phase 0
var zeit := 0.0


func _init(p_netz: Strassennetz, startwert: int = 20261130) -> void:
	netz = p_netz
	rng.seed = startwert
	for k in netz.knoten.size():
		if netz.grad(k) < 3:
			continue
		var breit := false
		for e in netz.ausgaenge[k]:
			if float(netz.kanten[e]["versatz"]) * 4.0 >= AMPEL_MINDESTBREITE:
				breit = true
		for e in netz.ausgaenge[k]:  # AP154: Einmuendungen der erzeugten Wohnstrassen bekommen keine Ampel
			if str(netz.kanten[e]["strasse"]).begins_with("verbindung_netz_"):
				breit = false
		if breit:
			ampeln[k] = netz.kanten[netz.ausgaenge[k][0]]["richtung"]


## Ist die Ampel fuer ein Auto auf Kante e (Richtung zum Knoten) gerade rot? Ohne Ampel: nie.
func ampel_rot(knoten: int, e: int) -> bool:
	if not ampeln.has(knoten):
		return false
	var takt := fmod(zeit, AMPEL_GRUEN_S + AMPEL_ALLE_ROT_S)
	if takt >= AMPEL_GRUEN_S:
		return true
	var phase := int(zeit / (AMPEL_GRUEN_S + AMPEL_ALLE_ROT_S)) % 2
	var gruppe := 0 if absf((netz.kanten[e]["richtung"] as Vector2).dot(ampeln[knoten])) > 0.707 else 1
	return gruppe != phase


## Was die Ampel fuer ein Auto auf Kante e zeigt (nur Darstellung, AP86; Vorschlag Claude 2026-12-02): 0 gruen,
## 1 gelb (letzte Sekunden der Gruenphase), 2 rot, 3 rot-gelb (kurz bevor diese Richtung gruen bekommt). Die Regel zum
## Halten bleibt ampel_rot.
const AMPEL_GELB_S := 3.0
const AMPEL_ROTGELB_S := 1.5


func ampel_anzeige(knoten: int, e: int) -> int:
	if not ampeln.has(knoten):
		return 0
	var zyklus := AMPEL_GRUEN_S + AMPEL_ALLE_ROT_S
	var takt := fmod(zeit, zyklus)
	var phase := int(zeit / zyklus) % 2
	var gruppe := 0 if absf((netz.kanten[e]["richtung"] as Vector2).dot(ampeln[knoten])) > 0.707 else 1
	if takt < AMPEL_GRUEN_S:
		if gruppe != phase:
			return 2
		return 1 if takt > AMPEL_GRUEN_S - AMPEL_GELB_S else 0
	return 3 if gruppe == (phase + 1) % 2 and takt > zyklus - AMPEL_ROTGELB_S else 2


## Verteilt anzahl Autos ueber das Netz (gewichtet nach Laenge), mit mindestens 25 Metern Abstand zueinander,
## nicht naeher als frei_radius an zentrum (dort steht das Spielerauto) und nicht weiter als umkreis davon.
func verteile(anzahl: int, zentrum: Vector2 = Vector2(INF, INF), frei_radius: float = 40.0, umkreis: float = INF) -> void:
	var versuche := 0
	while autos.size() < anzahl and versuche < anzahl * 60:
		versuche += 1
		var platz := _freier_platz(zentrum, frei_radius, umkreis)
		if platz.is_empty():
			continue
		autos.append({"pos": netz.spurpunkt(platz[0], platz[1]), "richtung": netz.kanten[platz[0]]["richtung"], "v": 0.0,
			"route": [platz[0]], "s": platz[1], "halte": -1, "wartet": 0.0, "fragt": -1, "wende": -1.0, "vorher": -1})
		_route_auffuellen(autos[-1])


## Ein zufaelliger freier Platz auf einer Spur: nicht an Kreuzungen und Sackgassenenden, 25 Meter Abstand zu
## anderen Autos, Abstand zum zentrum zwischen r_min und r_max. Leer, wenn der Versuch nicht passt.
func _freier_platz(zentrum: Vector2, r_min: float, r_max: float) -> Array:
	# Nur Kanten, die den Ring zwischen r_min und r_max beruehren, gewichtet nach Laenge
	var kandidaten: Array = []
	var gesamt := 0.0
	for i in netz.kanten.size():
		var k: Dictionary = netz.kanten[i]
		if zentrum.x != INF:
			var p0: Vector2 = netz.knoten[k["von"]]
			var p1: Vector2 = netz.knoten[k["nach"]]
			var nah := Geometry2D.get_closest_point_to_segment(zentrum, p0, p1).distance_to(zentrum)
			if nah > r_max or maxf(p0.distance_to(zentrum), p1.distance_to(zentrum)) < r_min:
				continue
		kandidaten.append(i)
		gesamt += float(k["laenge"])
	if kandidaten.is_empty():
		return []
	var z := rng.randf() * gesamt
	var e: int = kandidaten[-1]
	for i in kandidaten:
		if z <= float(netz.kanten[i]["laenge"]):
			e = i
			break
		z -= float(netz.kanten[i]["laenge"])
	var kante: Dictionary = netz.kanten[e]
	var s := clampf(z, 2.0, maxf(2.0, float(kante["laenge"]) - 2.0))
	if (netz.grad(kante["von"]) >= 3 and s < 16.0) or (netz.grad(kante["nach"]) != 2 and float(kante["laenge"]) - s < 16.0):
		return []
	var p := netz.spurpunkt(e, s)
	if zentrum.x != INF:
		var d := p.distance_to(zentrum)
		if d < r_min or d > r_max:
			return []
	for a in autos:
		if (a["pos"] as Vector2).distance_to(p) < 25.0:
			return []
	return [e, s]


## Haelt den Verkehr dicht um das Spielerauto: Autos weiter als umkreis + 60 Meter tauchen an einem freien Platz
## 55 bis 100 Prozent des Umkreises entfernt wieder auf (dort meist hinter Haeusern oder im Dunst). Gibt die Zahl
## der versetzten Autos zurueck.
func halte_im_umkreis(zentrum: Vector2, umkreis: float) -> int:
	var versetzt := 0
	for i in autos.size():
		var a: Dictionary = autos[i]
		if (a["pos"] as Vector2).distance_to(zentrum) <= umkreis + 60.0 or float(a["wende"]) >= 0.0:
			continue
		for versuch in 30:
			var platz := _freier_platz(zentrum, umkreis * 0.55, umkreis)
			if platz.is_empty():
				continue
			if a["halte"] >= 0:
				_freigeben(i)
			a["route"] = [platz[0]]
			a["s"] = platz[1]
			a["vorher"] = -1
			a["pos"] = netz.spurpunkt(platz[0], platz[1])
			a["richtung"] = netz.kanten[platz[0]]["richtung"]
			a["v"] = minf(8.0, float(netz.kanten[platz[0]]["tempo"]))
			a["wartet"] = 0.0
			a["fragt"] = -1
			_route_auffuellen(a)
			versetzt += 1
			break
	return versetzt


func _route_auffuellen(a: Dictionary) -> void:
	var r: Array = a["route"]
	while r.size() < 4:
		r.append(netz.naechste_kante(r[-1], rng))


## Ein Zeitschritt. hindernisse: Array von [Vector2 pos, Vector2 richtung] (Spielerautos); sie zaehlen in jeder
## Fahrtrichtung, die Autos des Verkehrs untereinander nur in gleicher Richtung (Gegenverkehr hat seine Spur).
func schritt(dt: float, hindernisse: Array = []) -> void:
	zeit += dt
	for i in autos.size():
		_fahre(i, dt, hindernisse)


func _fahre(i: int, dt: float, hindernisse: Array) -> void:
	var a: Dictionary = autos[i]
	var v_alt := float(a["v"])
	if float(a.get("pause", 0.0)) > 0.0:
		# nach einem Rempler: stehen, Warnblinker an
		a["pause"] = float(a["pause"]) - dt
		a["v"] = 0.0
		a["bremst"] = true
		return
	if float(a.get("wende", -1.0)) >= 0.0:
		_wenden(a, dt)
		return
	var route: Array = a["route"]
	var k: Dictionary = netz.kanten[route[0]]
	var s := float(a["s"])
	# Gehaltene Kreuzung freigeben, sobald das Auto sie hinter sich hat
	if a["halte"] >= 0 and k["nach"] != a["halte"] and (a["pos"] as Vector2).distance_to(netz.knoten[a["halte"]]) > 9.0:
		_freigeben(i)
	# Erlaubtes Tempo: Strasse, Kurven und Wenden voraus, Kreuzung, Vordermann und Spielerauto
	var richtung: Vector2 = a["richtung"]
	var luecke := _luecke(i, a["pos"], richtung, Vector2(-richtung.y, richtung.x), hindernisse)
	var erlaubt := float(k["tempo"])
	var weg := float(k["laenge"]) - s
	for j in range(1, route.size()):
		if weg > 70.0:
			break
		var vorher: Dictionary = netz.kanten[route[j - 1]]
		var nach: Dictionary = netz.kanten[route[j]]
		var knick := absf((vorher["richtung"] as Vector2).angle_to(nach["richtung"]))
		var v_kurve := 0.8 if route[j] == vorher["gegen"] else lerpf(float(nach["tempo"]), 3.5, clampf(knick / (PI * 0.55), 0.0, 1.0))
		v_kurve = minf(v_kurve, float(nach["tempo"]))
		var bogen := _schnitt(route[j - 1], route[j])
		erlaubt = minf(erlaubt, sqrt(v_kurve * v_kurve + 2.0 * PLAN_BREMSEN * maxf(0.0, weg - bogen - 1.0)))
		# Kreuzung am Ende der aktuellen Kante
		# (nur wer als Erster davor steht, fragt an; sonst nimmt der Hintermann dem Vordermann die Kreuzung weg)
		var anfrage_m := KREUZUNG_M + float(a["v"]) * float(a["v"]) / (2.0 * PLAN_BREMSEN)
		if j == 1:
			a["blinker"] = 0
			if weg < BLINKER_M and route[j] != vorher["gegen"] and knick > 0.35:
				a["blinker"] = 1 if (nach["richtung"] as Vector2).dot(vorher["rechts"]) > 0.0 else -1
		var rot := j == 1 and ampel_rot(vorher["nach"], route[0])
		if rot and weg > HALTELINIE_M - 2.0 and weg < anfrage_m:
			# rote Ampel: an der Haltelinie warten (und eine schon gehaltene Kreuzung freigeben)
			if a["halte"] == vorher["nach"]:
				_freigeben(i)
			erlaubt = minf(erlaubt, sqrt(2.0 * PLAN_BREMSEN * maxf(0.0, weg - HALTELINIE_M)))
		elif j == 1 and netz.grad(vorher["nach"]) >= 3 and weg < anfrage_m:
			a["fragt"] = -1
			if luecke < weg:
				erlaubt = minf(erlaubt, sqrt(2.0 * PLAN_BREMSEN * maxf(0.0, weg - HALTELINIE_M)))
			elif not _anfragen(i, vorher["nach"], route[1]):
				a["fragt"] = vorher["nach"]
				a["wartet"] = float(a["wartet"]) + dt
				erlaubt = minf(erlaubt, sqrt(2.0 * PLAN_BREMSEN * maxf(0.0, weg - HALTELINIE_M)))
		weg += float(nach["laenge"])
	if luecke < INF:
		erlaubt = minf(erlaubt, sqrt(2.0 * PLAN_BREMSEN * maxf(0.0, luecke - 2.5)))
	var v := float(a["v"])
	v = minf(v + BESCHLEUNIGEN * dt, erlaubt) if erlaubt > v else maxf(erlaubt, v - BREMSEN * dt)
	v = maxf(v, 0.0)
	a["v"] = v
	a["bremst"] = v < v_alt - 0.5 * dt or (v < 0.3 and erlaubt < 0.5)
	# Sackgasse: am Ende der Spur wenden
	if route[1] == k["gegen"] and float(k["laenge"]) - s < 1.5:
		a["wende"] = 0.0
		a["wende_start"] = a["pos"]
		a["wende_dir"] = k["richtung"]
		a["wende_r"] = float(k["versatz"])
		if a["halte"] >= 0:
			_freigeben(i)
		return
	# Weiter auf der Spur; am Kantenende auf die naechste
	s += v * dt
	while s >= float(k["laenge"]) and route[1] != k["gegen"]:
		s -= float(k["laenge"])
		a["vorher"] = route.pop_front()
		_route_auffuellen(a)
		a["wartet"] = 0.0
		a["fragt"] = -1
		k = netz.kanten[route[0]]
	s = minf(s, float(k["laenge"]))
	a["s"] = s
	var lage := lage_auf_route(a)
	a["pos"] = lage[0]
	a["richtung"] = lage[1]


## Wie weit vor dem Knoten zwischen e und n der Kurvenbogen beginnt (und dahinter endet).
func _schnitt(e: int, n: int) -> float:
	if n == netz.kanten[e]["gegen"]:
		return 0.0
	var knick := absf((netz.kanten[e]["richtung"] as Vector2).angle_to(netz.kanten[n]["richtung"]))
	if knick < 0.02:
		return 0.0
	return minf(8.0, minf(float(netz.kanten[e]["laenge"]), float(netz.kanten[n]["laenge"])) * 0.45)


## Position und Fahrtrichtung auf der Spur: gerade Stuecke, an jedem Knoten ein quadratischer Bezier-Bogen
## von der einen Spur auf die andere (Kontrollpunkt: Schnitt der beiden Spurgeraden).
func lage_auf_route(a: Dictionary) -> Array:
	var route: Array = a["route"]
	var e: int = route[0]
	var s := float(a["s"])
	var l := float(netz.kanten[e]["laenge"])
	var vorher: int = a.get("vorher", -1)
	if vorher >= 0 and netz.kanten[vorher]["nach"] == netz.kanten[e]["von"]:
		var c_ein := _schnitt(vorher, e)
		if s < c_ein:
			return _bogen(vorher, e, (c_ein + s) / (2.0 * c_ein))
	var c_aus := _schnitt(e, route[1])
	if c_aus > 0.0 and s > l - c_aus:
		return _bogen(e, route[1], (s - (l - c_aus)) / (2.0 * c_aus))
	return [netz.spurpunkt(e, s), netz.kanten[e]["richtung"]]


func _bogen(e: int, n: int, u: float) -> Array:
	var c := _schnitt(e, n)
	var p0 := netz.spurpunkt(e, float(netz.kanten[e]["laenge"]) - c)
	var p2 := netz.spurpunkt(n, c)
	var r0: Vector2 = netz.kanten[e]["richtung"]
	var r2: Vector2 = netz.kanten[n]["richtung"]
	var p1 := (p0 + p2) * 0.5
	var kreuz := r0.cross(r2)
	if absf(kreuz) > 0.05:
		var t := (p2 - p0).cross(r2) / kreuz
		var x := p0 + r0 * t
		if t > 0.0 and x.distance_to(p0) < 3.0 * c:
			p1 = x
	u = clampf(u, 0.0, 1.0)
	var pos := p0.lerp(p1, u).lerp(p1.lerp(p2, u), u)
	var tangente := (p1 - p0) * (1.0 - u) + (p2 - p1) * u
	return [pos, tangente.normalized() if tangente.length() > 0.001 else r0]


## Wenden im Halbkreis auf die Gegenspur (Radius = Spurversatz), mit 2,5 m/s.
## Spielerauto hat Wagen i angefahren: er bleibt fuer `dauer` Sekunden mit Warnblinker stehen.
## Gibt false zurueck, wenn er schon steht (damit ein Rempler nur einmal zaehlt).
func rempler(i: int, dauer: float = 6.0) -> bool:
	if float(autos[i].get("pause", 0.0)) > 0.0:
		return false
	autos[i]["pause"] = dauer
	autos[i]["v"] = 0.0
	return true


func warnblinker(i: int) -> bool:
	return float(autos[i].get("pause", 0.0)) > 0.0


func _wenden(a: Dictionary, dt: float) -> void:
	var r := float(a["wende_r"])
	var d: Vector2 = a["wende_dir"]
	var rechts := Vector2(-d.y, d.x)
	var mitte: Vector2 = (a["wende_start"] as Vector2) - rechts * r
	var theta := minf(PI, float(a["wende"]) + 2.5 / r * dt)
	a["wende"] = theta
	a["pos"] = mitte + rechts.rotated(-theta) * r
	a["richtung"] = d.rotated(-theta)
	a["v"] = 2.5
	if theta >= PI:
		a["wende"] = -1.0
		a["v"] = 1.0
		var alt: int = (a["route"] as Array).pop_front()
		a["s"] = float(netz.kanten[alt]["laenge"]) - float(a["s"])
		a["vorher"] = -1
		_route_auffuellen(a)


func _luecke(i: int, pos: Vector2, richtung: Vector2, rechts: Vector2, hindernisse: Array) -> float:
	var beste := INF
	for j in autos.size():
		if j == i:
			continue
		var b: Dictionary = autos[j]
		if (b["richtung"] as Vector2).dot(richtung) < 0.6:
			continue  # Gegenverkehr und Querverkehr: dafuer gibt es Spuren und die Kreuzungsregel
		beste = minf(beste, _abstand_voraus(pos, richtung, rechts, b["pos"]))
	for h in hindernisse:
		beste = minf(beste, _abstand_voraus(pos, richtung, rechts, h[0]))
	return beste


static func _abstand_voraus(pos: Vector2, richtung: Vector2, rechts: Vector2, o: Vector2) -> float:
	var rel := o - pos
	var vor := rel.dot(richtung)
	if vor < -0.5 or vor > SICHT_M or absf(rel.dot(rechts)) > SPUR_BREITE:
		return INF
	return vor - LAENGE_M


## Ist die Ausfahrt hinter der Kreuzung frei? Sonst bliebe das Auto mitten auf der Kreuzung stehen.
func _ausfahrt_frei(i: int, e: int) -> bool:
	var kante: Dictionary = netz.kanten[e]
	var start := netz.spurpunkt(e, 0.0)
	var r: Vector2 = kante["richtung"]
	for j in autos.size():
		if j == i or (autos[j]["richtung"] as Vector2).dot(r) < 0.5:
			continue
		var rel: Vector2 = (autos[j]["pos"] as Vector2) - start
		var vor := rel.dot(r)
		if vor > -2.0 and vor < LAENGE_M + 5.0 and absf(rel.dot(kante["rechts"])) < SPUR_BREITE:
			return false
	return true


## Kreuzung anfragen: frei, Ausfahrt frei und niemand wartet laenger (wer zuerst kommt, faehrt zuerst).
func _anfragen(i: int, k: int, ausfahrt: int) -> bool:
	if belegt.get(k, i) != i:
		return false
	if belegt.get(k, -1) != i:
		if not _ausfahrt_frei(i, ausfahrt):
			return false
		for j in autos.size():
			if j != i and autos[j].get("fragt", -1) == k and float(autos[j]["wartet"]) > float(autos[i]["wartet"]) + 0.05:
				return false
	if autos[i]["halte"] >= 0 and autos[i]["halte"] != k:
		_freigeben(i)
	belegt[k] = i
	autos[i]["halte"] = k
	autos[i]["wartet"] = 0.0
	return true


func _freigeben(i: int) -> void:
	var k: int = autos[i]["halte"]
	if belegt.get(k, -1) == i:
		belegt.erase(k)
	autos[i]["halte"] = -1


## Abstand eines Autos zur Mitte seiner Fahrspur auf geradem Stueck (fuer Tests); in Boegen und beim Wenden 0.
func spurfehler(i: int) -> float:
	var a: Dictionary = autos[i]
	var e: int = a["route"][0]
	var s := float(a["s"])
	if float(a.get("wende", -1.0)) >= 0.0 or s < 8.0 or s > float(netz.kanten[e]["laenge"]) - 8.0:
		return 0.0
	return (a["pos"] as Vector2).distance_to(netz.spurpunkt(e, s))
