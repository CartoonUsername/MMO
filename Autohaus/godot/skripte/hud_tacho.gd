class_name HudTacho
extends Control
## AP172 (V90, Vorschlag Claude): runder Tacho unten rechts. Bogen = Drehzahl (roter Bereich aussen markiert und mit
## laengeren Strichen, also nicht nur ueber Farbe), grosse Zahl = Tempo, darunter der Gang. Rechnet nichts: alle Werte
## kommen vom Auto.

const MASS := 236.0
const VON := 0.75 * PI      ## Bogenanfang unten links, im Uhrzeigersinn
const BIS := 2.25 * PI      ## Bogenende unten rechts
const ROT_AB := 0.85        ## Anteil der Nenndrehzahl, ab dem der Bereich rot ist

var tempo := 0
var drehzahl := 0.0
var u_max := 6000.0
var gang := ""
var einheit := ""           ## "km/h"
var gang_wort := ""
var skala_wort := ""        ## Beschriftung der Drehzahlskala

var _schrift: FontVariation


func _init() -> void:
	custom_minimum_size = Vector2(MASS, MASS)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_schrift = schraege_schrift()


## Fette, schraege Fassung der Standardschrift fuer Zahlen und Ortsnamen.
static func schraege_schrift() -> FontVariation:
	var v := FontVariation.new()
	v.base_font = ThemeDB.fallback_font
	v.variation_embolden = 0.8
	v.variation_transform = Transform2D(Vector2(1.0, 0.2), Vector2(0.0, 1.0), Vector2.ZERO)
	return v


## Winkel auf dem Bogen zu einer Drehzahl; ausserhalb der Skala am Ende stehen bleiben.
static func winkel(u: float, hoechste: float) -> float:
	return lerpf(VON, BIS, clampf(u / maxf(hoechste, 1.0), 0.0, 1.0))


## Nur neu zeichnen, wenn sich etwas Sichtbares aendert.
func setze(kmh: int, u: float, hoechste: float, gang_jetzt: String) -> void:
	var grob := snappedf(u, 50.0)
	if kmh == tempo and grob == drehzahl and hoechste == u_max and gang_jetzt == gang:
		return
	tempo = kmh
	drehzahl = grob
	u_max = hoechste
	gang = gang_jetzt
	queue_redraw()


func _draw() -> void:
	var m := Vector2(MASS, MASS) * 0.5
	var r := MASS * 0.5 - 6.0
	var skala := ceilf(u_max * 1.06 / 1000.0) * 1000.0  # Skala endet auf der naechsten vollen Tausend
	draw_circle(m, r, Color(0.06, 0.08, 0.10, 0.72))
	draw_arc(m, r - 11.0, VON, BIS, 72, Color(1, 1, 1, 0.14), 12.0, true)
	var rot := winkel(u_max * ROT_AB, skala)
	draw_arc(m, r - 2.0, rot, BIS, 24, Farben.SCHLECHT, 4.0, true)
	var jetzt := winkel(drehzahl, skala)
	var farbe := Farben.SCHLECHT if jetzt > rot else Farben.AKZENT
	if jetzt > VON + 0.01:
		draw_arc(m, r - 11.0, VON, jetzt, 72, farbe, 12.0, true)
	var nadel := Vector2.from_angle(jetzt)
	draw_line(m + nadel * (r - 22.0), m + nadel * (r - 1.0), Color.WHITE, 3.0, true)
	var striche := PackedVector2Array()
	for i in int(skala / 1000.0) + 1:
		var w := winkel(i * 1000.0, skala)
		var d := Vector2.from_angle(w)
		var lang := 11.0 if w >= rot else 6.0
		striche.append_array([m + d * (r - 20.0 - lang), m + d * (r - 20.0)])
	draw_multiline(striche, Color(1, 1, 1, 0.75), 2.0)
	for i in int(skala / 1000.0) + 1:
		var d := Vector2.from_angle(winkel(i * 1000.0, skala))
		draw_string(ThemeDB.fallback_font, m + d * (r - 42.0) + Vector2(-10.0, 4.5), str(i),
			HORIZONTAL_ALIGNMENT_CENTER, 20.0, 12, Farben.TEXT_LEISE)
	draw_string(_schrift, Vector2(0.0, m.y + 14.0), str(tempo), HORIZONTAL_ALIGNMENT_CENTER, MASS, 58, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(0.0, m.y + 34.0), einheit, HORIZONTAL_ALIGNMENT_CENTER, MASS, 14,
		Farben.TEXT)
	var feld := Rect2(m.x - 21.0, MASS - 62.0, 42.0, 36.0)
	draw_rect(feld, Color(0.06, 0.08, 0.10, 0.95))
	draw_rect(feld, Farben.AKZENT, false, 2.0)
	draw_string(_schrift, Vector2(feld.position.x, feld.position.y + 27.0), gang, HORIZONTAL_ALIGNMENT_CENTER,
		feld.size.x, 26, Farben.AKZENT)
	draw_string(ThemeDB.fallback_font, Vector2(0.0, MASS - 13.0), gang_wort, HORIZONTAL_ALIGNMENT_CENTER, MASS, 11,
		Farben.TEXT_LEISE)
	draw_string(ThemeDB.fallback_font, Vector2(0.0, m.y - 36.0), skala_wort, HORIZONTAL_ALIGNMENT_CENTER, MASS, 10,
		Farben.TEXT_LEISE)
