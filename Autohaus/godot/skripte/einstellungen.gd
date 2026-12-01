class_name Einstellungen
extends RefCounted
## Einstellungen des Spielers (user://einstellungen.cfg): Sprache, Lautstaerke, Vollbild, Einstieg uebersprungen.
## Keine Spielregel; der Spielstand bleibt davon unberuehrt.

const PFAD := "user://einstellungen.cfg"
const VORGABEN := {"sprache": "de", "lautstaerke": 0.8, "vollbild": false, "einstieg_uebersprungen": false,
	"schriftgroesse": 1.0, "dialoge": "kurz", "messung_lokal": false}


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


## Wendet Sprache, Lautstaerke und Vollbild an (Hauptmenue, Pause, Spielstart).
static func anwenden(werte: Dictionary = {}) -> void:
	var w := werte if not werte.is_empty() else lade()
	T.setze_sprache(str(w["sprache"]))
	var bus := AudioServer.get_bus_index("Master")  # text-ok: Name des Audiobusses
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.0001, float(w["lautstaerke"]))))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if w["vollbild"] else DisplayServer.WINDOW_MODE_WINDOWED)
