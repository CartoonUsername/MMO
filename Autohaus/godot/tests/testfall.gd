class_name Testfall
extends RefCounted
## Basisklasse fuer Tests des Regelkerns (M1, ap_testlaeufer). Jede Methode, die mit "test_"
## beginnt, ist ein Test. Bewusst ohne Fremdbibliothek (GUT, gdUnit): der Kern ist reines
## GDScript ohne Szenen, ein eigener Laeufer genuegt (Kapitel 04, Abschnitt 13).

var fehler: Array[String] = []
var aktueller_test := ""


func pruefe_wahr(bedingung: bool, text: String = "") -> void:
	if not bedingung:
		fehler.append("%s: erwartet wahr. %s" % [aktueller_test, text])


func pruefe_gleich(ist: Variant, soll: Variant, text: String = "") -> void:
	if typeof(ist) != typeof(soll) and not (_ist_zahl(ist) and _ist_zahl(soll)):
		fehler.append("%s: Typ %s statt %s (%s gegen %s). %s" % [aktueller_test, type_string(typeof(ist)), type_string(typeof(soll)), str(ist), str(soll), text])
	elif ist != soll:
		fehler.append("%s: %s statt %s. %s" % [aktueller_test, str(ist), str(soll), text])


func pruefe_nahe(ist: float, soll: float, toleranz: float, text: String = "") -> void:
	if absf(ist - soll) > toleranz:
		fehler.append("%s: %s statt %s (Toleranz %s). %s" % [aktueller_test, str(ist), str(soll), str(toleranz), text])


func _ist_zahl(x: Variant) -> bool:
	return typeof(x) == TYPE_INT or typeof(x) == TYPE_FLOAT


## Liest eine JSON-Datei fuer Tests. Tests duerfen Dateien lesen, der Kern nicht.
func lade_json(pfad: String) -> Variant:
	if not FileAccess.file_exists(pfad):
		fehler.append("%s: Datei fehlt: %s" % [aktueller_test, pfad])
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(pfad))
