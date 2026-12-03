class_name Menschen
extends Node
## Begegnungen mit den Leuten in der Welt (AP106; Vorschlag Claude 2026-12-03): Stehende und Redende in der Naehe
## drehen sich zum Spieler um, wer zu Fuss nah herankommt, wird gegruesst (Sprechblase ueber dem Kopf). Sitzende
## bleiben sitzen. Nur Darstellung, keine Spielregel. Die Leute stehen in einem MultiMesh (welt_ortsbild._menschen);
## hier nur Blickrichtung und Gruss. Suche ueber ein 16-m-Raster, Takt 0,1 s.

const NAH_M := 9.0        ## ab hier drehen sich die Leute zum Spieler
const GRUSS_M := 3.2      ## so nah zu Fuss: Gruss
const AUTO_M := 6.0       ## so nah mit dem Auto: Bemerkung zum Wagen
const GRUSS_RUHE := 7.0   ## Sekunden bis zum naechsten Gruss
const GRUSS_DAUER := 2.6  ## so lange steht die Sprechblase
const TAKT := 0.1
const ZELLE := 16.0
const DREHEN := 0.35      ## Anteil der Drehung je Takt

var _mm: MultiMesh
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
var bildlauf_spieler := Vector3(INF, 0, 0)  ## Bildlauf: Spielerlage vorgeben


func einrichten(mi: MultiMeshInstance3D, daten: Array) -> void:
	_mm = mi.multimesh if mi != null else null
	for i in daten.size():
		var l: Transform3D = daten[i][0]
		_lagen.append(l)
		_groesse.append(float(daten[i][1]))
		_haltung.append(int(daten[i][2]))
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


## Blickwinkel der Person i um Y (fuer Tests; das MultiMesh liest der Dummy-Renderer nicht zurueck).
func blick(i: int) -> float:
	return float(_winkel[i])


func gedreht_zahl() -> int:
	return _gedreht.size()


## Ein Erwachsener, der redet und nicht auf dem Gehweg steht (Bildlauf "Begegnung"); -1 wenn keiner.
func stehender() -> int:
	for i in _lagen.size():
		if int(_haltung[i]) == 3 and float(_groesse[i]) > 0.8 and (_lagen[i] as Transform3D).origin.y < 0.1:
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
	var p := Vector2(spieler.x, spieler.z)
	var nah: Dictionary = {}
	var zk := Vector2i(floori(p.x / ZELLE), floori(p.y / ZELLE))
	var naechster := -1
	var naechster_d := INF
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			for i in _raster.get(zk + Vector2i(dx, dz), []):
				if int(_haltung[i]) == 2:
					continue  # Sitzende bleiben sitzen
				var o: Vector3 = (_lagen[i] as Transform3D).origin
				var d := Vector2(o.x, o.z).distance_to(p)
				if d < NAH_M:
					nah[i] = d
					if d < naechster_d:
						naechster_d = d
						naechster = i
	# zum Spieler drehen, die anderen langsam zurueck in ihre Grundrichtung
	for i in nah:
		var o: Vector3 = (_lagen[i] as Transform3D).origin
		var zum := Vector2(p.x - o.x, p.y - o.z)
		_drehen(i, atan2(-zum.x, -zum.y))
		_gedreht[i] = true
	for i in _gedreht.keys():
		if nah.has(i):
			continue
		_drehen(i, float(_grund_winkel[i]))
		if absf(angle_difference(float(_winkel[i]), float(_grund_winkel[i]))) < 0.02:
			_winkel[i] = _grund_winkel[i]
			_setzen(i)
			_gedreht.erase(i)
	if naechster >= 0 and _ruhe <= 0.0 and naechster_d < (GRUSS_M if zu_fuss else AUTO_M):
		_gruessen(naechster, zu_fuss)


func _drehen(i: int, ziel: float) -> void:
	_winkel[i] = lerp_angle(float(_winkel[i]), ziel, DREHEN)
	_setzen(i)


func _setzen(i: int) -> void:
	if _mm == null:
		return
	var l: Transform3D = _lagen[i]
	_mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, float(_winkel[i])).scaled(Vector3.ONE * float(_groesse[i])), l.origin))


func _gruessen(i: int, zu_fuss: bool) -> void:
	var o: Vector3 = (_lagen[i] as Transform3D).origin
	var text := ""
	if not zu_fuss:
		text = T.t("welt.gruss_auto.zeile")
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
	_blase.text = text
	_blase.position = o + Vector3(0, 1.75 * float(_groesse[i]) + 0.45, 0)
	_blase.visible = true
	_blase_zeit = GRUSS_DAUER
	_ruhe = GRUSS_RUHE
	gruesse += 1
