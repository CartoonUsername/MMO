class_name Messung
extends RefCounted
## Lokale Messdatei und Absturzerkennung (ap_telemetrie_absturz, F17; Vorschlag Claude nach dem F17-Vorschlag).
## Grundsatz: nichts verlaesst den Rechner. Die Messdatei wird nur geschrieben, wenn der Spieler es in den
## Einstellungen ausdruecklich und getrennt erlaubt (Vorgabe: aus). Die Absturzerkennung ist ein technisch
## noetiger Merker ohne Inhalt: er sagt beim naechsten Start nur, dass das Spiel nicht normal beendet wurde.
## Kein Kern: hier sind FileAccess und Time erlaubt.

const MERKER := "user://laeuft.merker"
const ORDNER := "user://messung"
const DATEI := "user://messung/messung.jsonl"
const MAX_BYTES := 2_000_000  ## danach wird die Datei auf die zweite Haelfte gekuerzt

static var _absturz_erkannt := false
static var _gestartet := false


## Beim Programmstart einmal (Autoload Daten): lag der Merker noch, wurde das Spiel nicht normal beendet.
static func sitzung_beginnen(merker: String = MERKER) -> bool:
	if _gestartet:
		return _absturz_erkannt
	_gestartet = true
	_absturz_erkannt = FileAccess.file_exists(merker)
	var f := FileAccess.open(merker, FileAccess.WRITE)
	if f != null:
		f.store_string(Time.get_datetime_string_from_system())
		f.close()
	notiere("sitzung_begonnen", {"nach_absturz": _absturz_erkannt})
	return _absturz_erkannt


## Beim normalen Beenden (Autoload verlaesst den Baum): Merker weg.
static func sitzung_beenden(merker: String = MERKER) -> void:
	notiere("sitzung_beendet", {})
	if FileAccess.file_exists(merker):
		DirAccess.remove_absolute(merker)


static func absturz_erkannt() -> bool:
	return _absturz_erkannt


## Die Meldung wurde gezeigt: beim naechsten Oeffnen des Menues nicht noch einmal.
static func absturz_gesehen() -> void:
	_absturz_erkannt = false


static func erlaubt() -> bool:
	return bool(Einstellungen.lade().get("messung_lokal", false))


## Eine Zeile in die lokale Messdatei, nur mit Erlaubnis. Keine Namen, keine Kennungen, nur Spielgroessen.
static func notiere(ereignis: String, daten: Dictionary, datei: String = DATEI) -> bool:
	if not erlaubt():
		return false
	DirAccess.make_dir_recursive_absolute(datei.get_base_dir())
	var zeile := {"zeit": Time.get_datetime_string_from_system(), "ereignis": ereignis,
		"version": str(ProjectSettings.get_setting("application/config/version", "0"))}
	zeile.merge(daten)
	var f := FileAccess.open(datei, FileAccess.READ_WRITE if FileAccess.file_exists(datei) else FileAccess.WRITE)
	if f == null:
		return false
	f.seek_end()
	f.store_line(JSON.stringify(zeile))
	var groesse := f.get_length()
	f.close()
	if groesse > MAX_BYTES:
		var zeilen := FileAccess.get_file_as_string(datei).split("\n")
		var w := FileAccess.open(datei, FileAccess.WRITE)
		w.store_string("\n".join(zeilen.slice(zeilen.size() / 2)))
		w.close()
	return true


## Ordner mit den Protokollen des Spiels (Godot schreibt sie nach user://logs) fuer die Absturzmeldung.
static func protokollordner() -> String:
	return ProjectSettings.globalize_path("user://logs")
