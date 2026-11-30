class_name Einstellungen
extends RefCounted
## Einstellungen des Spielers (user://einstellungen.cfg): Sprache, Lautstaerke, Vollbild, Einstieg uebersprungen.
## Keine Spielregel; der Spielstand bleibt davon unberuehrt.

const PFAD := "user://einstellungen.cfg"
const VORGABEN := {"sprache": "de", "lautstaerke": 0.8, "vollbild": false, "einstieg_uebersprungen": false,
	"schriftgroesse": 1.0}


static func lade(pfad: String = PFAD) -> Dictionary:
	var werte: Dictionary = VORGABEN.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(pfad) == OK:
		for k in VORGABEN:
			werte[k] = cfg.get_value("spieler", k, VORGABEN[k])
	return werte


static func speichere(werte: Dictionary, pfad: String = PFAD) -> bool:
	var cfg := ConfigFile.new()
	for k in VORGABEN:
		cfg.set_value("spieler", k, werte.get(k, VORGABEN[k]))
	return cfg.save(pfad) == OK


static func setze(schluessel: String, wert: Variant, pfad: String = PFAD) -> void:
	var w := lade(pfad)
	w[schluessel] = wert
	speichere(w, pfad)
