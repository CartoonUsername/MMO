class_name Startwahl
extends RefCounted
## Was das Hauptmenue der Spielszene mitgibt (ap_hauptmenue): weiterspielen, neues Spiel oder eine bestimmte
## Generation laden. Leer = bisheriges Verhalten (letzter Stand, Kommandozeile).

static var art := ""            ## "", "weiter", "neu" oder "generation"
static var generation := ""


static func setze(p_art: String, p_generation: String = "") -> void:
	art = p_art
	generation = p_generation


static func leeren() -> void:
	art = ""
	generation = ""
