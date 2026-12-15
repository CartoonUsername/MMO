class_name Statist
extends RefCounted
## AP128 (Vorschlag Claude, autorisiert): geriggte CC0-Figuren (godot/assets/statisten/, Asset modell_statisten_crowd)
## als Nahmodell fuer Verkaeufer und Menschen am Hof. Die Boxfigur (Spielfigur, WeltRequisiten.figur) bleibt die Ferne.
## Konventionen: Ursprung an den Fuessen, 1 Einheit = 1 m, Blick nach +Z wie bei Spielfigur.

const ORDNER := "res://assets/statisten/"
const ARTEN: Array[String] = ["spectator_man_navy_suit_tie", "mechanic_man_navy_overalls", "mechanic_woman_orange_overalls",
	"spectator_man_white_polo", "spectator_man_gray_jacket", "spectator_woman_pink_tshirt", "spectator_woman_purple_jacket",
	"spectator_man_blue_tshirt", "spectator_old_man_blue_polo", "spectator_woman_green_polo"]  # text-ok: Dateinamen
const ANZUG := 0  ## Verkaeufer im Anzug
const KLIPP_STEHEN := "parado"  # text-ok: Name des Clips in der Datei
const KLIPP_GEHEN := "andar"  # text-ok: Name des Clips in der Datei


## Figur Nummer art (modulo Anzahl); klipp: KLIPP_STEHEN oder KLIPP_GEHEN; versatz verschiebt den Start der Animation.
static func baue(art: int, klipp: String = KLIPP_STEHEN, versatz: float = 0.0) -> Node3D:
	var pfad := ORDNER + ARTEN[posmod(art, ARTEN.size())] + ".glb"
	var wurzel: Node3D = (load(pfad) as PackedScene).instantiate()
	wurzel.name = "Statist"  # text-ok: Knotenname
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
