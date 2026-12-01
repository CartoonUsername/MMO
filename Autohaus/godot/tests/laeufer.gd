extends SceneTree
## Testlaeufer fuer den Regelkern (M1, ap_testlaeufer).
##
## Aufruf (ohne Grafik):
##   godot --headless --path Autohaus/godot --script res://tests/laeufer.gd
##   godot --headless --path Autohaus/godot --script res://tests/laeufer.gd -- --nur kalender
##
## Findet alle Dateien res://tests/**/test_*.gd, deren Klasse von Testfall erbt, und ruft jede
## Methode test_* auf. Exit-Code 0 bei Erfolg, 1 bei mindestens einem Fehler, damit
## tools/test_godot_kern.py den Laeufer in die Python-Testsammlung einbinden kann.

## Zaehlt Skriptfehler (z. B. ungueltiger Aufruf), die eine Testmethode still abbrechen wuerden.
## Ohne ihn liefe ein abgestuerzter Test als "bestanden" durch.
class Fehlerzaehler extends Logger:
	var anzahl := 0
	var letzte := ""
	var _sperre := Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_SCRIPT and error_type != ERROR_TYPE_ERROR:
			return
		_sperre.lock()
		anzahl += 1
		letzte = "%s (%s:%d %s)" % [rationale if rationale != "" else code, file.get_file(), line, function]
		_sperre.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass


var zaehler := Fehlerzaehler.new()
var anzahl := 0
var bestanden := 0
var alle_fehler: Array[String] = []


func _initialize() -> void:
	OS.add_logger(zaehler)
	var filter := ""
	var args := OS.get_cmdline_user_args()
	var i := args.find("--nur")
	if i >= 0 and i + 1 < args.size():
		filter = args[i + 1]
	var dateien: Array[String] = []
	_sammle("res://tests", dateien)
	dateien.sort()
	for pfad in dateien:
		if filter != "" and not pfad.contains(filter):
			continue
		_fuehre_aus(pfad)
	for f in alle_fehler:
		printerr("FEHLER " + f)
	print("TESTS: %d gelaufen, %d bestanden, %d fehlgeschlagen" % [anzahl, bestanden, anzahl - bestanden])
	quit(0 if anzahl > 0 and bestanden == anzahl else 1)


func _sammle(ordner: String, dateien: Array[String]) -> void:
	var d := DirAccess.open(ordner)
	if d == null:
		return
	for name in d.get_files():
		if name.begins_with("test_") and name.ends_with(".gd"):
			dateien.append(ordner.path_join(name))
	for unter in d.get_directories():
		_sammle(ordner.path_join(unter), dateien)


func _fuehre_aus(pfad: String) -> void:
	var skript: GDScript = load(pfad)
	if skript == null or not skript.can_instantiate():
		alle_fehler.append("%s laesst sich nicht laden (Syntaxfehler?)" % pfad)
		anzahl += 1
		return
	var fall: Object = skript.new()
	if not fall is Testfall:
		return
	var methoden: Array = []
	for m in fall.get_method_list():
		var name: String = m["name"]
		if name.begins_with("test_") and not methoden.has(name):
			methoden.append(name)
	methoden.sort()
	for name in methoden:
		anzahl += 1
		fall.aktueller_test = "%s::%s" % [pfad.get_file().get_basename(), name]
		var vorher: int = fall.fehler.size()
		var abstuerze_vorher := zaehler.anzahl
		fall.call(name)
		if zaehler.anzahl != abstuerze_vorher:
			fall.fehler.append("%s: Skriptfehler waehrend des Tests: %s" % [fall.aktueller_test, zaehler.letzte])
		if fall.fehler.size() == vorher:
			bestanden += 1
		else:
			alle_fehler.append_array(fall.fehler.slice(vorher))
