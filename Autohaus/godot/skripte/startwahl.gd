class_name Startwahl
extends RefCounted
## Was das Hauptmenue der Spielszene mitgibt (ap_hauptmenue): weiterspielen, neues Spiel oder eine bestimmte
## Generation laden. Leer = bisheriges Verhalten (letzter Stand, Kommandozeile).

static var art := ""            ## "", "weiter", "neu" oder "generation"
static var generation := ""
static var charakter: Dictionary = {}  ## Auswahl aus dem Charakter-Editor (AP20), leer ohne Editor


## Wohin der Charakter-Editor weitergeht: ins Spiel (ab AP21 zuerst in die Welt zur Anreise).
static func ziel_nach_editor() -> String:
	return "res://szenen/spiel.tscn"


static func setze(p_art: String, p_generation: String = "") -> void:
	art = p_art
	generation = p_generation


static func leeren() -> void:
	art = ""
	generation = ""
	charakter = {}
