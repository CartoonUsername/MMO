class_name Ortsleben
extends Node
## Runde 14 (AP110-AP112; Vorschlag Claude 2026-12-03): zeigt Wochenmarkt, Hafenfest und Innungsstand auf dem
## Kippenfeld nach Wochentag, Monat und Uhrzeit (Licht.wochentag, Licht.monat, Licht.uhr_minuten) und dreht das
## Karussell und die Kranausleger. Die Leute dazu blendet Menschen nach ihrem eigenen Zeitfenster ein und aus.
## Nur Darstellung, keine Spielregel.

const PRUEF_TAKT := 0.5           ## Sekunden zwischen zwei Pruefungen der Uhr
const KARUSSELL_DREHUNG := 0.55   ## rad/s
const KRAN_DREHUNG := 0.035       ## rad/s, wechselt alle KRAN_WECHSEL Sekunden die Richtung
const KRAN_WECHSEL := 40.0

var platz_cfg: Dictionary = {}
var bau_cfg: Dictionary = {}     ## weltkarte.baustellen (Arbeitszeit und Arbeitstage der Kraene)
var markt: Node3D
var fest: Node3D
var innung: Node3D
var karussell: Node3D
var kraene: Array = []           ## MeshInstance3D der Ausleger
var _takt := 0.0
var _zeit := 0.0
var zustand := {"markt": false, "fest": false, "innung": false}


func _ready() -> void:
	aktualisieren()


## Sichtbarkeit nach der Uhr; gibt den Zustand zurueck (fuer Bildlauf und Tests).
func aktualisieren() -> Dictionary:
	if platz_cfg.is_empty():
		return zustand
	var tag := Licht.wochentag
	var monat := Licht.monat
	var minuten := Licht.uhr_minuten
	zustand = {
		"markt": WeltPlatzleben.markt_steht(platz_cfg, tag, monat, minuten),
		"fest": WeltPlatzleben.fest_steht(platz_cfg, monat),
		"innung": WeltPlatzleben.innung_steht(platz_cfg, monat, minuten),
	}
	if markt != null:
		markt.visible = zustand["markt"]
	if fest != null:
		fest.visible = zustand["fest"]
	if innung != null:
		innung.visible = zustand["innung"]
	return zustand


func _process(delta: float) -> void:
	_zeit += delta
	_takt -= delta
	if _takt <= 0.0:
		_takt = PRUEF_TAKT
		aktualisieren()
	if karussell != null and zustand["fest"] and _im_fenster(platz_cfg["fest"]["zeit"]):
		karussell.rotate_y(KARUSSELL_DREHUNG * delta)
	if kraene.is_empty() or bau_cfg.is_empty():
		return
	var richtung := 1.0 if fmod(_zeit, KRAN_WECHSEL * 2.0) < KRAN_WECHSEL else -1.0
	if _im_fenster(bau_cfg["zeit"]) and WeltPlatzleben._hat_tag(bau_cfg["arbeitstage"], Licht.wochentag):
		for i in kraene.size():
			(kraene[i] as Node3D).rotate_y(KRAN_DREHUNG * delta * richtung * (1.0 if i % 2 == 0 else -1.0))


func _im_fenster(zeit: Array) -> bool:
	return Licht.uhr_minuten >= float(zeit[0]) and Licht.uhr_minuten < float(zeit[1])
