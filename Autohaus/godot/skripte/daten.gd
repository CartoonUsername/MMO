extends Node
## Autoload "Daten": laedt die JSON-Dateien aus res://daten/ und stellt sie allen Szenen bereit.
## Grundsatz aus dem Konzept: die Daten sind die Wahrheit, die Szene baut sich daraus auf.
## Keine Zahl steht fest im Code; fehlt ein Wert, gibt es eine klare Fehlermeldung statt stiller Annahmen.

var hof: Dictionary = {}
var fahrzeuge: Dictionary = {}
var fehler: Array[String] = []

## Regelkern-Daten (M1): erzeugte Kopie von Autohaus/daten/, Dateiname -> Inhalt.
## Nur ueber das Manifest geladen und je Datei per SHA-256 geprueft (Kapitel 04, G8/G12).
var kern: Dictionary = {}
var kern_manifest: Dictionary = {}

const PFAD_HOF := "res://daten/hof.json"
const PFAD_FAHRZEUGE := "res://daten/fahrzeuge_graubox.json"
const ORDNER_KERN := "res://daten/kern/"


func _ready() -> void:
	hof = _lade(PFAD_HOF)
	fahrzeuge = _lade(PFAD_FAHRZEUGE)
	_pruefe()
	_lade_kern()
	T.lade(k("ui_texte"))  # Oberflaechentexte (ap_texte_tr)
	for f in fehler:
		push_error("Daten: " + f)
	Messung.sitzung_beginnen()  # Absturzmerker (ap_telemetrie_absturz)
	get_tree().root.theme = Farben.theme()  # Farbschema "Hof bei Abend" fuer alle Controls (ap_optik_slice)


func _exit_tree() -> void:
	Messung.sitzung_beenden()


## Laedt die Kern-Kopie. Jede Datei muss im Manifest stehen und dessen Pruefsumme haben;
## sonst wird sie nicht benutzt. Erzeugt wird die Kopie mit tools/baue_godot_daten.py.
func _lade_kern() -> void:
	kern_manifest = _lade(ORDNER_KERN + "manifest.json")
	if kern_manifest.is_empty():
		return
	var dateien: Dictionary = kern_manifest.get("dateien", {})
	for name in dateien:
		var pfad: String = ORDNER_KERN + name
		if not FileAccess.file_exists(pfad):
			fehler.append("Kern-Datei fehlt: " + pfad)  # text-ok: Entwicklermeldung
			continue
		var soll: String = dateien[name].get("sha256", "")
		var ist := FileAccess.get_sha256(pfad)
		if ist != soll:
			fehler.append("Kern-Datei %s hat die falsche Pruefsumme (veraltet oder von Hand geaendert). Neu erzeugen: python3 tools/baue_godot_daten.py" % name)  # text-ok: Entwicklermeldung
			continue
		var inhalt := _lade(pfad)
		if not inhalt.is_empty():
			kern[name.get_basename()] = inhalt


## Kurzform fuer die Kern-Daten, z. B. Daten.k("preismodell").
func k(name: String) -> Dictionary:
	return kern.get(name, {})


func _lade(pfad: String) -> Dictionary:
	if not FileAccess.file_exists(pfad):
		fehler.append("Datei fehlt: " + pfad)  # text-ok: Entwicklermeldung
		return {}
	var text := FileAccess.get_file_as_string(pfad)
	var ergebnis: Variant = JSON.parse_string(text)
	if typeof(ergebnis) != TYPE_DICTIONARY:
		fehler.append("Kein gueltiges JSON-Objekt: " + pfad)  # text-ok: Entwicklermeldung
		return {}
	return ergebnis


## Prueft die Verweise zwischen den Dateien, damit ein Tippfehler sofort auffaellt.
func _pruefe() -> void:
	if hof.is_empty() or fahrzeuge.is_empty():
		return
	var reihen_ids := {}
	for r in hof.get("reihen", []):
		reihen_ids[r["id"]] = int(r.get("anzahl", 0))
	var werkstatt_ids := {}
	for w in hof.get("werkstattplaetze", []):
		werkstatt_ids[w["id"]] = true
	var typen: Dictionary = fahrzeuge.get("typen", {})
	var farben: Dictionary = fahrzeuge.get("lackfarben", {})
	var belegt := {}
	for f in fahrzeuge.get("bestand", []):
		var id: String = f.get("id", "?")
		if not typen.has(f.get("typ", "")):
			fehler.append("Fahrzeug %s: unbekannter Typ '%s'" % [id, f.get("typ", "")])  # text-ok: Entwicklermeldung
		if not farben.has(f.get("farbe", "")):
			fehler.append("Fahrzeug %s: unbekannte Farbe '%s'" % [id, f.get("farbe", "")])  # text-ok: Entwicklermeldung
		var platz: String = f.get("platz", "")
		if platz in belegt:
			fehler.append("Platz doppelt belegt: %s (%s und %s)" % [platz, belegt[platz], id])  # text-ok: Entwicklermeldung
		belegt[platz] = id
		var teile := platz.split(":")
		if teile.size() != 2:
			fehler.append("Fahrzeug %s: Platz '%s' hat nicht die Form reihe:nummer" % [id, platz])  # text-ok: Entwicklermeldung
			continue
		if teile[0] == "werkstatt":
			if not werkstatt_ids.has(teile[1]):
				fehler.append("Fahrzeug %s: unbekannter Werkstattplatz '%s'" % [id, teile[1]])  # text-ok: Entwicklermeldung
		elif reihen_ids.has(teile[0]):
			var nr := int(teile[1])
			if nr < 0 or nr >= reihen_ids[teile[0]]:
				fehler.append("Fahrzeug %s: Platz %d gibt es in Reihe '%s' nicht (0 bis %d)" % [id, nr, teile[0], reihen_ids[teile[0]] - 1])  # text-ok: Entwicklermeldung
		else:
			fehler.append("Fahrzeug %s: unbekannte Reihe '%s'" % [id, teile[0]])  # text-ok: Entwicklermeldung
	# Passt jedes Fahrzeug auf seinen Stellplatz?
	var platz_typen: Dictionary = hof.get("stellplatz_typen", {})
	for r in hof.get("reihen", []):
		var pt: Dictionary = platz_typen.get(r.get("typ", ""), {})
		if pt.is_empty():
			fehler.append("Reihe %s: unbekannter Stellplatztyp '%s'" % [r.get("id", "?"), r.get("typ", "")])  # text-ok: Entwicklermeldung
			continue
		for f in fahrzeuge.get("bestand", []):
			if not String(f.get("platz", "")).begins_with(String(r["id"]) + ":"):
				continue
			var t: Dictionary = typen.get(f.get("typ", ""), {})
			if t.is_empty():
				continue
			if float(t["laenge"]) > float(pt["laenge"]) + 0.6:
				fehler.append("Fahrzeug %s (%.2f m) ist zu lang fuer Platztyp '%s' (%.2f m)" % [f.get("id", "?"), t["laenge"], r["typ"], pt["laenge"]])  # text-ok: Entwicklermeldung
			if float(t["breite"]) > float(pt["breite"]) - 0.10:
				fehler.append("Fahrzeug %s (%.2f m breit) passt nicht auf Platztyp '%s' (%.2f m), Tueren gehen nicht auf" % [f.get("id", "?"), t["breite"], r["typ"], pt["breite"]])  # text-ok: Entwicklermeldung


func farbe(name: String) -> Color:
	var hex: String = fahrzeuge.get("lackfarben", {}).get(name, "#888888")
	return Color.from_string(hex, Color(0.5, 0.5, 0.5))


func zustand_optik(stufe: int) -> Dictionary:
	return fahrzeuge.get("zustand_optik", {}).get(str(stufe), {"schmutz": 0.3, "glanz": 0.4})
