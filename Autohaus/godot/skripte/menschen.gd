class_name Menschen
extends Node
## Begegnungen mit den Leuten in der Welt (AP106; Vorschlag Claude 2026-12-03): Stehende und Redende in der Naehe
## drehen sich zum Spieler um, wer zu Fuss nah herankommt, wird gegruesst (Sprechblase ueber dem Kopf). Sitzende
## bleiben sitzen. Nur Darstellung, keine Spielregel. Die Leute stehen in einem MultiMesh (welt_ortsbild._menschen);
## hier nur Blickrichtung und Gruss. Suche ueber ein 16-m-Raster, Takt 0,1 s.
## AP109 (Vorschlag Claude 2026-12-03): Tagesablauf - jede Person ist nur in ihrem Zeitfenster draussen (Kinder,
## Sitzende, Stehende je eigenes Fenster aus weltkarte.json tagesablauf, je Person um bis zu streuung_min verschoben);
## wer nicht da ist, steht 100 m unter der Welt und gruesst nicht.
## AP110-AP112 (Runde 14): Leute mit eigenem Zeitfenster, Wochentagen (Bitmaske, Montag = 1) und Monat (0 jeder, positiv
## nur dieser, negativ alle ausser diesem): Marktleute, Festbesucher, Innung, Bauarbeiter; sie rufen eigene Saetze.
## AP160 (V79, Vorschlag Claude): die naechsten Stehenden zur Kamera sind geriggte Rocketbox-Figuren (Statist), ihre
## Boxfigur steht so lange unter der Welt. Sitzende und Kinder bleiben Boxfiguren.
const RUFE := {
	"markt": ["welt.ruf_markt_erdbeeren.zeile", "welt.ruf_markt_fisch.zeile", "welt.ruf_markt_aepfel.zeile", "welt.ruf_markt_blumen.zeile"],
	"fest": ["welt.ruf_fest_prost.zeile", "welt.ruf_fest_karussell.zeile", "welt.ruf_fest_bratwurst.zeile"],
	"innung": ["welt.ruf_innung_lehrlinge.zeile", "welt.ruf_innung_wagen.zeile"],
	"bau": ["welt.ruf_bau_vorsicht.zeile", "welt.ruf_bau_dach.zeile"]}

const NAH_M := 9.0        ## ab hier drehen sich die Leute zum Spieler
const GRUSS_M := 3.2      ## so nah zu Fuss: Gruss
const AUTO_M := 6.0       ## so nah mit dem Auto: Bemerkung zum Wagen
const GRUSS_RUHE := 7.0   ## Sekunden bis zum naechsten Gruss
const GRUSS_DAUER := 2.6  ## so lange steht die Sprechblase
const TAKT := 0.1
const ZELLE := 16.0
const DREHEN := 0.35      ## Anteil der Drehung je Takt

var nah: NahFiguren = NahFiguren.new(self)  ## AP160: Figuren in der Naehe (zahl 0 = keine)

var _mm: MultiMesh
var _ziel: Array = []         ## AP130: je Person [MultiMesh der Kachel, Index darin, Mitte der Kachel]; leer = ein MultiMesh fuer alle
var _lagen: Array = []        ## Grundlage je Person (ohne Groesse)
var _groesse: Array = []
var _haltung: Array = []
var _winkel: Array = []       ## aktueller Blickwinkel je Person
var _grund_winkel: Array = []
var _raster: Dictionary = {}  ## Vector2i -> Indizes
var _gedreht: Dictionary = {} ## Index -> true, solange vom Grundwinkel abgewichen
var _takt := 0.0
var _ruhe := 0.0
var _blase: Label3D
var _blase_zeit := 0.0
var gruesse := 0              ## Zahl der Gruesse (Anzeige und Tests)
var _fenster: Array = []      ## je Person Vector2(von, bis) in Minuten seit Mitternacht
var _da: Array = []           ## je Person: gerade draussen?
var _uhr_vorher := -INF
var _tag_vorher := -1
var _monat_vorher := -1
var _tage: Array = []         ## je Person Bitmaske der Wochentage (127 = jeden Tag)
var _monat: Array = []        ## je Person 0 = jeden Monat, m = nur im Monat m, -m = ausser im Monat m
var _rufe: Array = []         ## je Person "" oder Schluessel in RUFE
var _warn: Array = []         ## je Person: Arbeitskleidung (AP112)
const WEG_UNTEN := 100.0      ## so tief stehen Abwesende (das MultiMesh bleibt gleich gross)
var bildlauf_spieler := Vector3(INF, 0, 0)  ## Bildlauf: Spielerlage vorgeben


func einrichten(mi: MultiMeshInstance3D, daten: Array, ablauf: Dictionary = {}, ziele: Array = []) -> void:
	_mm = mi.multimesh if mi != null else null
	_ziel = ziele
	var streuung := float(ablauf.get("streuung_min", 0.0))
	for i in daten.size():
		var l: Transform3D = daten[i][0]
		_lagen.append(l)
		_groesse.append(float(daten[i][1]))
		_haltung.append(int(daten[i][2]))
		var art := "kinder" if float(daten[i][1]) < 0.8 else ("sitzen" if int(daten[i][2]) == 2 else "stehen")
		var sonder: Dictionary = daten[i][3] if daten[i].size() > 3 else {}
		var f: Array = sonder.get("zeit", ablauf.get(art, [0, 1440]))
		var streu := float(sonder.get("streuung", streuung))
		_fenster.append(Vector2(float(f[0]) + (WeltBauer._hash(Vector2(i, 11), 160.0) - 0.5) * 2.0 * streu,
			float(f[1]) + (WeltBauer._hash(Vector2(i, 12), 160.0) - 0.5) * 2.0 * streu))
		_tage.append(int(sonder.get("tage", 127)))
		_monat.append(int(sonder.get("monat", 0)))
		_rufe.append(str(sonder.get("rufe", "")))
		_warn.append(bool(sonder.get("warn", false)))
		_da.append(true)
		var z := -l.basis.z
		var w := atan2(-z.x, -z.z)
		_winkel.append(w)
		_grund_winkel.append(w)
		var k := Vector2i(floori(l.origin.x / ZELLE), floori(l.origin.z / ZELLE))
		if not _raster.has(k):
			_raster[k] = []
		_raster[k].append(i)
	_blase = Label3D.new()
	_blase.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_blase.font_size = 40
	_blase.outline_size = 9
	_blase.modulate = Color(1, 0.98, 0.9)
	_blase.no_depth_test = true
	_blase.visible = false
	add_child(_blase)


func anzahl() -> int:
	return _lagen.size()


## Wie viele Leute gerade draussen sind (Tagesablauf).
func anwesend() -> int:
	return _da.count(true)


func ist_da(i: int) -> bool:
	return bool(_da[i])


## Wochentage als Bitmaske (Montag = Bit 0) aus einer Liste [0 .. 6].
static func tage_maske(tage: Array) -> int:
	var m := 0
	for t in tage:
		m |= 1 << int(t)
	return m


## Tagesablauf: wer ausserhalb seines Zeitfensters (oder an einem anderen Wochentag, in einem anderen Monat) ist,
## verschwindet; wer hineinkommt, erscheint wieder. Wochentag und Monat aus Licht.
func uhr_setzen(minuten: float) -> void:
	_uhr_vorher = minuten
	_tag_vorher = Licht.wochentag
	_monat_vorher = Licht.monat
	for i in _lagen.size():
		var f: Vector2 = _fenster[i]
		var m := int(_monat[i])
		var da := minuten >= f.x and minuten < f.y and (int(_tage[i]) >> Licht.wochentag) & 1 == 1 \
			and (m == 0 or m == Licht.monat or (m < 0 and -m != Licht.monat))
		if da != bool(_da[i]):
			_da[i] = da
			_gedreht.erase(i)
			_winkel[i] = _grund_winkel[i]
			_setzen(i)


## Blickwinkel der Person i um Y (fuer Tests; das MultiMesh liest der Dummy-Renderer nicht zurueck).
func blick(i: int) -> float:
	return float(_winkel[i])


func gedreht_zahl() -> int:
	return _gedreht.size()


## Ein Erwachsener, der redet und nicht auf dem Gehweg steht (Bildlauf "Begegnung"); -1 wenn keiner.
func stehender() -> int:
	for i in _lagen.size():
		if int(_haltung[i]) == 3 and float(_groesse[i]) > 0.8 and (_lagen[i] as Transform3D).origin.y < 0.1 and bool(_da[i]):
			return i
	return -1


func lage(i: int) -> Vector3:
	return (_lagen[i] as Transform3D).origin


func aktualisieren(delta: float, spieler: Vector3, zu_fuss: bool) -> void:
	if bildlauf_spieler.x != INF:
		spieler = bildlauf_spieler
	if _blase_zeit > 0.0:
		_blase_zeit -= delta
		_blase.visible = _blase_zeit > 0.0
	_ruhe = maxf(0.0, _ruhe - delta)
	_takt -= delta
	if _takt > 0.0:
		return
	_takt = TAKT
	if absf(Licht.uhr_minuten - _uhr_vorher) >= 2.0 or Licht.wochentag != _tag_vorher or Licht.monat != _monat_vorher:
		uhr_setzen(Licht.uhr_minuten)
	var kamera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if kamera != null:
		var vorn := -kamera.global_transform.basis.z
		nah_figuren_setzen(kamera.global_position, Vector2(vorn.x, vorn.z).normalized())
	else:
		nah_figuren_setzen(spieler)
	var p := Vector2(spieler.x, spieler.z)
	var dreht: Dictionary = {}
	var zk := Vector2i(floori(p.x / ZELLE), floori(p.y / ZELLE))
	var naechster := -1
	var naechster_d := INF
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			for i in _raster.get(zk + Vector2i(dx, dz), []):
				if int(_haltung[i]) == 2 or not bool(_da[i]):
					continue  # Sitzende bleiben sitzen, Abwesende sind nicht da
				var o: Vector3 = (_lagen[i] as Transform3D).origin
				var d := Vector2(o.x, o.z).distance_to(p)
				if d < NAH_M:
					dreht[i] = d
					if d < naechster_d:
						naechster_d = d
						naechster = i
	# zum Spieler drehen, die anderen langsam zurueck in ihre Grundrichtung
	for i in dreht:
		var o: Vector3 = (_lagen[i] as Transform3D).origin
		var zum := Vector2(p.x - o.x, p.y - o.z)
		_drehen(i, atan2(-zum.x, -zum.y))
		_gedreht[i] = true
	for i in _gedreht.keys():
		if dreht.has(i):
			continue
		_drehen(i, float(_grund_winkel[i]))
		if absf(angle_difference(float(_winkel[i]), float(_grund_winkel[i]))) < 0.02:
			_winkel[i] = _grund_winkel[i]
			_setzen(i)
			_gedreht.erase(i)
	if naechster >= 0 and _ruhe <= 0.0 and naechster_d < (GRUSS_M if zu_fuss else AUTO_M):
		_gruessen(naechster, zu_fuss)


## AP160: Wie viele Personen gerade als Figur gezeigt werden (Anzeige und Tests).
func ersetzt_zahl() -> int:
	return nah.anzahl()


func ist_figur(i: int) -> bool:
	return nah.hat(i)


## AP160: die naechsten Stehenden um den Punkt o als Figur zeigen, die uebrigen wieder als Boxfigur.
func nah_figuren_setzen(o: Vector3, blick: Vector2 = Vector2.ZERO) -> void:
	if nah.zahl <= 0:
		return
	var p := Vector2(o.x, o.z)
	var zk := Vector2i(floori(p.x / ZELLE), floori(p.y / ZELLE))
	var weit := int(ceil((nah.radius + NahFiguren.BEHALTEN_M) / ZELLE))
	var kandidaten: Array = []
	for dx in range(-weit, weit + 1):
		for dz in range(-weit, weit + 1):
			for i in _raster.get(zk + Vector2i(dx, dz), []):
				if int(_haltung[i]) == 2 or float(_groesse[i]) < 0.8 or not bool(_da[i]):
					continue
				var w := nah.wert(i, (_lagen[i] as Transform3D).origin, p, blick)
				if w < INF:
					kandidaten.append([w, i, NahFiguren.art_fuer(i, bool(_warn[i]) or str(_rufe[i]) == "bau")])
	for i: int in nah.waehle(kandidaten):
		_setzen(i)


func _drehen(i: int, ziel: float) -> void:
	_winkel[i] = lerp_angle(float(_winkel[i]), ziel, DREHEN)
	_setzen(i)


func _setzen(i: int) -> void:
	var l: Transform3D = _lagen[i]
	var o := l.origin - Vector3(0, 0 if bool(_da[i]) and not nah.hat(i) else WEG_UNTEN, 0)
	var b := Basis(Vector3.UP, float(_winkel[i])).scaled(Vector3.ONE * float(_groesse[i]))
	if nah.hat(i):
		nah.stelle(i, l.origin, float(_winkel[i]), float(_groesse[i]))
	if not _ziel.is_empty():  # AP130: Kachel-MultiMeshes, Lage relativ zur Kachelmitte
		var z: Array = _ziel[i]
		(z[0] as MultiMesh).set_instance_transform(int(z[1]), Transform3D(b, o - (z[2] as Vector3)))
		return
	if _mm == null:
		return
	_mm.set_instance_transform(i, Transform3D(b, o))


func _gruessen(i: int, zu_fuss: bool) -> void:
	var o: Vector3 = (_lagen[i] as Transform3D).origin
	var text := ""
	if not zu_fuss:
		text = T.t("welt.gruss_auto.zeile")
	elif str(_rufe[i]) != "":  # AP110-AP112: Marktruf, Festspruch, Innung, Bauarbeiter
		var liste: Array = RUFE[_rufe[i]]
		text = T.t(liste[(i + gruesse) % liste.size()])
	else:
		match (i + gruesse) % 5:
			0:
				text = T.t("welt.gruss_moin.zeile")
			1:
				text = T.t("welt.gruss_tag.zeile")
			2:
				text = T.t("welt.gruss_wetter.zeile")
			3:
				text = T.t("welt.gruss_hof.zeile")
			_:
				text = T.t("welt.gruss_kaufen.zeile")
	sagen(o + Vector3(0, 1.75 * float(_groesse[i]) + 0.45, 0), text)
	gruesse += 1


## Sprechblase an der Stelle o (Kopfhoehe schon eingerechnet), wenn gerade niemand spricht; true, wenn gezeigt.
func sagen(o: Vector3, text: String, sofort: bool = false, dauer: float = GRUSS_DAUER) -> bool:
	if (_ruhe > 0.0 and not sofort) or _blase == null:
		return false
	_blase.text = text
	_blase.position = o
	_blase.visible = true
	_blase_zeit = dauer
	_ruhe = GRUSS_RUHE
	return true
