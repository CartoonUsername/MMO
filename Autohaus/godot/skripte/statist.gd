class_name Statist
extends RefCounted
## AP128/AP148 (Vorschlag Claude, V66): geriggte Figuren fuer Verkaeufer und Kunden am Hof, seit AP148 aus der Microsoft
## Rocketbox Avatar Library (MIT; godot/assets/rocketbox/, gebaut mit tools/baue_rocketbox.gd). Die Boxfigur
## (Spielfigur, WeltRequisiten.figur) bleibt die Ferne. Die aelteren CC0-Figuren liegen noch in assets/statisten/.
## Konventionen: Ursprung an den Fuessen, 1 Einheit = 1 m, Blick nach +Z wie bei Spielfigur.

const ORDNER := "res://assets/rocketbox/"
const ARTEN: Array[String] = ["business_male_01", "female_adult_01", "female_adult_09", "male_adult_03",
	"male_adult_04", "construction_male_05"]  # text-ok: Dateinamen
const ANZUG := 0  ## Verkaeufer im Anzug
const SICHT_M := 120.0  ## weiter weg ist eine Person nur noch wenige Bildpunkte hoch
const KLIPP_STEHEN := "parado"  # text-ok: Name des Clips in der Datei
const KLIPP_GEHEN := "andar"  # text-ok: Name des Clips in der Datei


## Figur Nummer art (modulo Anzahl); klipp: KLIPP_STEHEN oder KLIPP_GEHEN; versatz verschiebt den Start der Animation.
static func baue(art: int, klipp: String = KLIPP_STEHEN, versatz: float = 0.0) -> Node3D:
	var pfad := ORDNER + ARTEN[posmod(art, ARTEN.size())] + ".glb"
	var wurzel: Node3D = (load(pfad) as PackedScene).instantiate()
	wurzel.name = "Statist"  # text-ok: Knotenname
	for mi: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):  # text-ok: Klassenname
		mi.visibility_range_end = SICHT_M
	var spieler := wurzel.find_children("*", "AnimationPlayer", true, false)  # text-ok: Klassenname
	if not spieler.is_empty():
		var ap := spieler[0] as AnimationPlayer
		for n in [KLIPP_STEHEN, KLIPP_GEHEN]:
			if ap.has_animation(n):
				ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR  # glTF-Clips laufen sonst nur einmal
		if ap.has_animation(klipp):
			ap.play(klipp)
			ap.seek(fposmod(versatz, ap.get_animation(klipp).length), true)
	return wurzel
