class_name Farben
extends RefCounted
## Farbschema der Oberflaeche (ap_optik_slice, Vorschlag Claude 2026-12-01): "Hof bei Abend".
## Grund ist Asphalt statt Nachtblau, Text ist Kreide wie auf der Preistafel, die einzige Akzentfarbe ist das Gelb
## des Preisschilds hinter der Windschutzscheibe. Gut und schlecht folgen Pruefplakette und Stempel; jede Farbe hat
## gegen den Grund mindestens 4,5:1 Kontrast (03 Abschnitt 10), und keine Information steht nur in der Farbe.

const GRUND := Color(0.149, 0.169, 0.184, 0.98)        ## Asphalt, Fenstergrund (#262B2F)
const GRUND_TIEF := Color(0.118, 0.133, 0.145)          ## Menuehintergrund (#1E2225)
const GRUND_HELL := Color(0.200, 0.224, 0.243, 1.0)     ## Karten und Spalten (#33393E)
const KNOPF := Color(0.235, 0.263, 0.286)               ## Knopf in Ruhe (#3C4349)
const KNOPF_HOVER := Color(0.290, 0.322, 0.349)         ## Knopf unter dem Zeiger (#4A5259)
const TEXT := Color(0.925, 0.906, 0.863)                ## Kreide (#ECE7DC), Kontrast rund 12:1
const TEXT_LEISE := Color(0.659, 0.639, 0.596)          ## verblasste Kreide (#A8A398), rund 6:1
const AKZENT := Color(0.949, 0.761, 0.188)              ## Preisschild-Gelb (#F2C230), rund 9:1
const HINWEIS := Color(0.973, 0.800, 0.420)             ## helles Gelb fuer Einstieg und Wiedereinstieg
const GUT := Color(0.482, 0.769, 0.498)                 ## Pruefplakette (#7BC47F), rund 7:1
const SCHLECHT := Color(0.910, 0.439, 0.369)            ## Stempelrot (#E8705E), rund 5:1
const WARNUNG := Color(0.941, 0.627, 0.294)             ## Bernstein (#F0A04B), rund 6,5:1


static var _theme: Theme = null


## Ein Theme fuer alle Controls (Knoepfe wie Preisschilder: kantig, Fokus gelb umrandet, gesperrt sichtbar matt).
static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	var arten := {"normal": KNOPF, "hover": KNOPF_HOVER, "pressed": AKZENT.darkened(0.35), "disabled": GRUND_HELL,
		"focus": Color(0, 0, 0, 0)}
	for art in arten:
		var s := StyleBoxFlat.new()
		s.bg_color = arten[art]
		s.set_corner_radius_all(3)
		s.content_margin_left = 10
		s.content_margin_right = 10
		s.content_margin_top = 5
		s.content_margin_bottom = 5
		if art == "focus":
			s.draw_center = false
			s.border_color = AKZENT
			s.set_border_width_all(2)
		elif art == "hover":
			s.border_color = AKZENT
			s.border_width_bottom = 2
		t.set_stylebox(art, "Button", s)  # text-ok: Theme-Typname
	t.set_color("font_color", "Button", TEXT)  # text-ok: Theme-Typname
	t.set_color("font_hover_color", "Button", TEXT)  # text-ok: Theme-Typname
	t.set_color("font_pressed_color", "Button", GRUND_TIEF)  # text-ok: Theme-Typname
	t.set_color("font_focus_color", "Button", TEXT)  # text-ok: Theme-Typname
	t.set_color("font_disabled_color", "Button", TEXT_LEISE.darkened(0.25))  # text-ok: Theme-Typname
	t.set_color("font_color", "Label", TEXT)  # text-ok: Theme-Typname
	_theme = t
	return t
