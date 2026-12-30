class_name NahFiguren
extends RefCounted
## AP160 (V79, Vorschlag Claude): die naechsten Personen zur Kamera als geriggte Rocketbox-Figuren (Statist). Wer Figur
## ist, entscheidet waehle() aus Kandidaten; die Figuren werden wiederverwendet. Die Boxfigur blendet der Aufrufer aus.
## Nur Darstellung.

const ART_BAU := 5        ## Statist.ARTEN: Mann in Arbeitskleidung
const ARTEN_ZIVIL := 4    ## Statist.ARTEN 1 bis 4
const BEHALTEN_M := 3.0   ## wer schon Figur ist, bleibt es bei knappem Abstand (kein Flackern an der Grenze)
const HINTEN_M := 15.0    ## Zuschlag hinter der Kamera: die Figuren stehen vor allem dort, wo man hinschaut

var zahl := 0             ## so viele Figuren hoechstens (0 = keine)
var radius := 0.0
var eltern: Node
var _da: Dictionary = {}    ## Schluessel -> Node3D
var _frei: Dictionary = {}  ## Art -> Array ausgeblendeter Figuren


func _init(p_eltern: Node, p_zahl: int = 0, p_radius: float = 0.0) -> void:
	eltern = p_eltern
	zahl = p_zahl
	radius = p_radius


## Bewerteter Abstand der Lage o fuer eine Kamera in p mit Blickrichtung blick (Vector2.ZERO = ohne); INF = zu weit.
func wert(schluessel: int, o: Vector3, p: Vector2, blick: Vector2 = Vector2.ZERO) -> float:
	var zu := Vector2(o.x, o.z) - p
	var d := zu.length() - (BEHALTEN_M if _da.has(schluessel) else 0.0)
	if d >= radius:
		return INF
	return d + (HINTEN_M if zu.dot(blick) < -1.0 else 0.0)


## kandidaten: [[Wert, Schluessel, Art]]; die zahl besten werden Figuren. Gibt die Schluessel zurueck, die neu oder
## nicht mehr Figur sind (der Aufrufer stellt deren Boxfigur um).
func waehle(kandidaten: Array) -> Array:
	kandidaten.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var soll: Dictionary = {}
	for k in mini(zahl, kandidaten.size()):
		soll[int(kandidaten[k][1])] = int(kandidaten[k][2])
	var geaendert: Array = []
	for s: int in _da.keys():
		if not soll.has(s):
			var f: Node3D = _da[s]
			_da.erase(s)
			f.visible = false
			var art: int = f.get_meta("art")
			if not _frei.has(art):
				_frei[art] = []
			_frei[art].append(f)
			geaendert.append(s)
	for s: int in soll:
		if not _da.has(s):
			_da[s] = _hole(soll[s], s)
			geaendert.append(s)
	return geaendert


func _hole(art: int, s: int) -> Node3D:
	var liste: Array = _frei.get(art, [])
	if not liste.is_empty():
		var alt: Node3D = liste.pop_back()
		alt.visible = true
		return alt
	var f := Statist.baue(art, Statist.KLIPP_STEHEN, fposmod(s * 2.7, 10.0))
	f.set_meta("art", art)
	eltern.add_child(f)
	return f


func anzahl() -> int:
	return _da.size()


func hat(s: int) -> bool:
	return _da.has(s)


## Figur an die Stelle o, Blickwinkel w der Boxfigur (die nach -Z blickt, Statist nach +Z), Groesse g.
func stelle(s: int, o: Vector3, w: float, g: float, klipp: String = Statist.KLIPP_STEHEN) -> void:
	var f: Node3D = _da[s]
	f.transform = Transform3D(Basis(Vector3.UP, w + PI).scaled(Vector3.ONE * g), o)
	if f.get_meta("klipp", Statist.KLIPP_STEHEN) != klipp:
		var spieler := f.find_children("*", "AnimationPlayer", true, false)  # text-ok: Klassenname
		if not spieler.is_empty() and (spieler[0] as AnimationPlayer).has_animation(klipp):
			(spieler[0] as AnimationPlayer).play(klipp, 0.25)
		f.set_meta("klipp", klipp)


## Art zur Person i: Arbeitskleidung auf der Baustelle, sonst reihum, damit Nachbarn verschieden aussehen.
static func art_fuer(i: int, arbeit: bool = false) -> int:
	return ART_BAU if arbeit else 1 + posmod(i, ARTEN_ZIVIL)
