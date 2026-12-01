class_name Fahrzeugschema
extends Control
## Pruefplan der Besichtigung (Vorschlag Claude 2026-12-01): Seitenansicht eines Autos, die neun Baugruppen als
## Marker an ihrem Ort. Jeder Zustand hat eine eigene Form, nicht nur eine Farbe (03 Abschnitt 10):
##   offen = Ring, ohne Befund = Haken im gruenen Kreis, Befund = rote Raute.
## Nur Zeichnung; welche Baugruppe geprueft ist und welche einen Befund hat, sagt der Kern.

## Baugruppe -> "offen" | "gut" | "befund"
var stand: Dictionary = {}

## Ort jeder Baugruppe in Anteilen der Flaeche (x, y); Reihenfolge wie KernBewertung.STANDARDZUSTAND.
const ORTE := {
	"motor": Vector2(0.15, 0.50), "getriebe": Vector2(0.36, 0.62), "karosserie": Vector2(0.90, 0.50),
	"fahrwerk": Vector2(0.50, 0.70), "bremsen": Vector2(0.22, 0.76), "reifen": Vector2(0.78, 0.76),
	"elektrik": Vector2(0.36, 0.36), "innenraum": Vector2(0.56, 0.34), "lack": Vector2(0.66, 0.16),
}
const UMRISS := [Vector2(0.03, 0.70), Vector2(0.04, 0.52), Vector2(0.20, 0.45), Vector2(0.33, 0.24),
	Vector2(0.45, 0.13), Vector2(0.71, 0.13), Vector2(0.83, 0.30), Vector2(0.96, 0.38), Vector2(0.98, 0.70)]
const FENSTER_VORN := [Vector2(0.37, 0.26), Vector2(0.47, 0.18), Vector2(0.56, 0.18), Vector2(0.56, 0.40),
	Vector2(0.34, 0.40)]
const FENSTER_HINTEN := [Vector2(0.59, 0.18), Vector2(0.69, 0.18), Vector2(0.79, 0.32), Vector2(0.79, 0.40),
	Vector2(0.59, 0.40)]


func _init() -> void:
	custom_minimum_size = Vector2(320, 170)


func setze(p_stand: Dictionary) -> void:
	stand = p_stand
	queue_redraw()


func _p(v: Vector2) -> Vector2:
	return Vector2(v.x * size.x, v.y * size.y)


func _poly(punkte: Array) -> PackedVector2Array:
	var aus := PackedVector2Array()
	for v in punkte:
		aus.append(_p(v))
	return aus


func _draw() -> void:
	var h := size.y
	# Boden, Karosserie, Fenster, Raeder
	draw_line(_p(Vector2(0.0, 0.86)), _p(Vector2(1.0, 0.86)), Farben.KNOPF, 2.0)
	var umriss := _poly(UMRISS)
	draw_colored_polygon(umriss, Farben.KNOPF)
	var zu := umriss.duplicate()
	zu.append(umriss[0])
	draw_polyline(zu, Farben.TEXT_LEISE, 1.5, true)
	draw_colored_polygon(_poly(FENSTER_VORN), Farben.GRUND_TIEF)
	draw_colored_polygon(_poly(FENSTER_HINTEN), Farben.GRUND_TIEF)
	for x in [0.22, 0.78]:
		var mitte := _p(Vector2(x, 0.74))
		draw_circle(mitte, h * 0.13, Farben.GRUND_TIEF)
		draw_arc(mitte, h * 0.13, 0.0, TAU, 32, Farben.TEXT_LEISE, 1.5, true)
		draw_circle(mitte, h * 0.05, Farben.KNOPF_HOVER)
	# Marker
	for bt in ORTE:
		_marker(_p(ORTE[bt]), str(stand.get(bt, "offen")))


func _marker(m: Vector2, zustand: String) -> void:
	var r := 10.0
	match zustand:
		"gut":
			draw_circle(m, r, Farben.GUT)
			draw_polyline(PackedVector2Array([m + Vector2(-5, 0), m + Vector2(-1.5, 4), m + Vector2(5.5, -4)]),
				Farben.GRUND_TIEF, 2.5, true)
		"befund":
			var raute := PackedVector2Array([m + Vector2(0, -r - 2), m + Vector2(r + 2, 0), m + Vector2(0, r + 2),
				m + Vector2(-r - 2, 0)])
			draw_colored_polygon(raute, Farben.SCHLECHT)
			draw_line(m + Vector2(0, -5), m + Vector2(0, 2), Farben.GRUND_TIEF, 2.5)
			draw_circle(m + Vector2(0, 5.5), 1.6, Farben.GRUND_TIEF)
		_:
			draw_circle(m, r, Farben.GRUND_TIEF)
			draw_arc(m, r, 0.0, TAU, 24, Farben.TEXT_LEISE, 2.0, true)
