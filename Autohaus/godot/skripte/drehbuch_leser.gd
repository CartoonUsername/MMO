class_name DrehbuchLeser
extends RefCounted
## Liest eine Szene aus daten/kern/drehbuch.json Schritt fuer Schritt (Kapitel K4a/K4b).
## Reine Logik ohne Darstellung, damit sie ohne Fenster testbar ist; das Fenster ist
## skripte/drehbuch_fenster.gd.
##
## naechstes() liefert der Reihe nach Anzeigeschritte:
##   {"art": "ort"|"regie"|"rede"|"schrift"|"tabelle"|"liste"|"hinweis", "text": ..., "sprecher": ...}
##   {"art": "wahl", "optionen": [Text, ...]}   -> danach waehle(index)
##   {}                                         -> Szene zu Ende
## Notizen fuer Entwickler werden nie gezeigt. Varianten werden mit den bekannten
## Entscheidungen ausgewertet ("akt_1.nordkranz_brief = hoeflich_ablehnen"); passt keine
## Bedingung, gilt der Fall "sonst", sonst entfaellt der Block.

var drehbuch: Dictionary
var sprache: String
var entscheidungen: Dictionary
var szene: Dictionary = {}
var _warteschlange: Array = []
var _offene_wahl: Array = []
## Werte fuer Platzhalter wie {kasse} oder {rohertrag_woche}; fehlende werden als "–" gezeigt.
var werte: Dictionary = {}


func _init(p_drehbuch: Dictionary, p_sprache: String = "de", p_entscheidungen: Dictionary = {}) -> void:
	drehbuch = p_drehbuch
	sprache = p_sprache
	entscheidungen = p_entscheidungen


## Alle Szenen eines Teils ("hauptgeschichte" oder "nebenquests") in Lesereihenfolge.
func szenen(teil: String = "hauptgeschichte", abschnitt: String = "") -> Array:
	var aus: Array = []
	for s in drehbuch.get(teil, []):
		if abschnitt == "" or s.get("abschnitt", "") == abschnitt:
			aus.append(s["id"])
	return aus


func finde(szenen_id: String) -> Dictionary:
	for teil in ["hauptgeschichte", "nebenquests"]:
		for s in drehbuch.get(teil, []):
			if s["id"] == szenen_id:
				return s
	return {}


func starte(szenen_id: String) -> bool:
	szene = finde(szenen_id)
	_warteschlange = szene.get("eintraege", []).duplicate()
	_offene_wahl = []
	return not szene.is_empty()


func titel() -> String:
	return str(szene.get("titel_" + sprache, ""))


func naechstes() -> Dictionary:
	if not _offene_wahl.is_empty():
		return _als_wahl(_offene_wahl)
	while not _warteschlange.is_empty():
		var e: Dictionary = _warteschlange.pop_front()
		match e["art"]:
			"notiz":
				continue
			"variante":
				var faelle := _passender_fall(e["faelle"])
				_warteschlange = faelle + _warteschlange
				continue
			"antwort":
				_offene_wahl = [e]
				while not _warteschlange.is_empty() and _warteschlange[0]["art"] == "antwort":
					_offene_wahl.append(_warteschlange.pop_front())
				return _als_wahl(_offene_wahl)
			_:
				return _anzeige(e)
	return {}


## Die gewaehlte Antwort: ihr Zweig wird als Naechstes gelesen. Rueckgabe: ist die Antwort eine
## Entscheidungsoption aus quests.json, dann {"auftrag", "entscheidung", "wahl"} fuer den Kern, sonst {}.
func waehle(index: int) -> Dictionary:
	if index < 0 or index >= _offene_wahl.size():
		return {}
	var gewaehlt: Dictionary = _offene_wahl[index]
	var zweig: Array = gewaehlt.get("zweig", [])
	_warteschlange = zweig.duplicate() + _warteschlange
	_offene_wahl = []
	if not gewaehlt.has("wahl"):
		return {}
	# Auftrag: in der Hauptgeschichte der Akt (Abschnitt), bei Nebenquests die Szene selbst
	var auftrag: String = szene.get("abschnitt", "") if str(szene.get("abschnitt", "")).begins_with("akt_") else szene.get("id", "")
	return {"auftrag": auftrag, "entscheidung": gewaehlt["entscheidung"], "wahl": gewaehlt["wahl"]}


func _als_wahl(gruppe: Array) -> Dictionary:
	var texte: Array = []
	for a in gruppe:
		texte.append(_text(a, "text"))
	return {"art": "wahl", "optionen": texte}


func _anzeige(e: Dictionary) -> Dictionary:
	var aus := {"art": e["art"]}
	match e["art"]:
		"rede":
			aus["sprecher"] = _text(e, "sprecher")
			aus["figur"] = e.get("figur", "")
			aus["text"] = _text(e, "text")
			if e.has("regie_" + sprache):
				aus["regie"] = _text(e, "regie")
		"ort":
			aus["ort"] = _text(e, "ort")
			aus["text"] = _text(e, "text")
		"tabelle":
			aus["zeilen"] = e.get("zeilen_" + sprache, [])
		"liste":
			aus["punkte"] = e.get("punkte_" + sprache, [])
		_:
			aus["text"] = _text(e, "text")
	return aus


func _text(e: Dictionary, feld: String) -> String:
	return ersetze(str(e.get(feld + "_" + sprache, e.get(feld + "_de", ""))))


func ersetze(text: String) -> String:
	if not text.contains("{"):
		return text
	var t := text
	for k in werte:
		t = t.replace("{" + str(k) + "}", str(werte[k]))
	return RegEx.create_from_string("\\{[a-z_]+\\}").sub(t, "–", true)


## Erster Fall, dessen Bedingung erfuellt ist; "sonst" greift, wenn keiner passt.
func _passender_fall(faelle: Array) -> Array:
	for f in faelle:
		var b: String = f.get("bedingung_de", "")
		if b != "sonst" and bedingung_erfuellt(b):
			return f["eintraege"].duplicate()
	for f in faelle:
		if f.get("bedingung_de", "") == "sonst":
			return f["eintraege"].duplicate()
	return []


## "schluessel = wert" oder "schluessel ≠ wert" gegen die bekannten Entscheidungen.
## Freitextbedingungen ("wenn der Spieler gewinnt …") sind ohne Spielstand nicht pruefbar: falsch.
func bedingung_erfuellt(bedingung: String) -> bool:
	var ungleich := bedingung.contains("≠")
	var teile := bedingung.split("≠" if ungleich else "=", false, 1)
	if teile.size() != 2:
		return false
	var schluessel := teile[0].strip_edges()
	var wert := teile[1].strip_edges().split(" ", false)[0]
	if not entscheidungen.has(schluessel):
		return false
	return (str(entscheidungen[schluessel]) != wert) if ungleich else (str(entscheidungen[schluessel]) == wert)


## Markdown-Auszeichnung aus den Kapiteln in BBCode fuer RichTextLabel.
static func als_bbcode(text: String) -> String:
	var t := text
	var fett := RegEx.create_from_string("\\*\\*(.+?)\\*\\*")
	t = fett.sub(t, "[b]$1[/b]", true)
	var kursiv := RegEx.create_from_string("\\*(.+?)\\*")
	t = kursiv.sub(t, "[i]$1[/i]", true)
	return t
