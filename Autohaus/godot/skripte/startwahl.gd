class_name Startwahl
extends RefCounted
## Was das Hauptmenue der Spielszene mitgibt (ap_hauptmenue): weiterspielen, neues Spiel oder eine bestimmte
## Generation laden. Leer = bisheriges Verhalten (letzter Stand, Kommandozeile).

static var art := ""            ## "", "weiter", "neu" oder "generation"
static var generation := ""
static var charakter: Dictionary = {}  ## Auswahl aus dem Charakter-Editor (AP20), leer ohne Editor
static var anreise := false            ## AP21: die Welt startet mit der Fahrt zum Hof, danach das Spiel


## Wohin der Charakter-Editor weitergeht: in die Welt, wo die Spielfigur selbst zum Hof faehrt (AP21).
static func ziel_nach_editor() -> String:
	anreise = true
	return "res://szenen/welt.tscn"


static func setze(p_art: String, p_generation: String = "") -> void:
	art = p_art
	generation = p_generation


static func leeren() -> void:
	art = ""
	generation = ""
	charakter = {}
	anreise = false
