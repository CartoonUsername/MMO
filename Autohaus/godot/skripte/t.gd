class_name T
extends RefCounted
## Oberflaechentexte (M2, ap_texte_tr; Kapitel 03 Abschnitt 11, Kanon Abschnitt 13).
## Alle sichtbaren Texte kommen ueber Schluessel aus daten/ui_texte.json. Die Uebersetzungen werden beim Start
## in Godots TranslationServer geladen, damit tr() und Controls mit auto_translate sie finden.
##
##   T.t("hof.bestand.zeile", {"anzahl": 3})     -> "3 Fahrzeuge im Bestand"   (Platzhalter benannt)
##   T.tn("abschluss.verkaeufe_heute.zeile", 1)  -> "1 Fahrzeug verkauft"     (Mehrzahl ueber den Zaehlplatzhalter)
##   T.eur(123456)                               -> "1.235 €" / "€1,235"      (Formatblock der Sprache)
## Ein fehlender Schluessel wird sichtbar als [schluessel] gezeigt, nie still durch Deutsch ersetzt.

static var sprache := "de"
static var _daten: Dictionary = {}
static var _geladen := false


static func lade(ui: Dictionary) -> void:
	_daten = ui
	for sp in ui.get("sprachen", ["de", "en"]):
		var tr_obj := Translation.new()
		tr_obj.locale = sp
		for k in ui.get("schluessel", {}):
			var e: Dictionary = ui["schluessel"][k]
			var wert: Variant = e.get(sp, "")
			if wert is Dictionary:
				for form in wert:
					tr_obj.add_message(k + "#" + form, str(wert[form]))
			else:
				tr_obj.add_message(k, str(wert))
		TranslationServer.add_translation(tr_obj)
	_geladen = true
	setze_sprache(sprache)


static func setze_sprache(sp: String) -> void:
	sprache = sp
	TranslationServer.set_locale(sp)


static func _uebersetze(schluessel: String) -> String:
	var text := String(TranslationServer.translate(schluessel))
	return "[" + schluessel + "]" if text == schluessel else text


static func t(schluessel: String, werte: Dictionary = {}) -> String:
	var e: Dictionary = _daten.get("schluessel", {}).get(schluessel, {})
	if e.get("de") is Dictionary:  # Mehrzahl-Schluessel: Form ueber den Zaehlplatzhalter waehlen
		var zaehlt: String = e.get("zaehlt", "anzahl")
		return tn(schluessel, int(werte.get(zaehlt, 0)), werte)
	return _uebersetze(schluessel).format(werte)


## Mehrzahl: de und en kennen "one" und "other" (ui_texte formate.pluralformen).
## Warum etwas nicht geht, als ganzer Satz (grund.<code>.meldung); unbekannte Codes fallen auf "Geht nicht" zurueck.
static func grund(code: String) -> String:
	var schluessel := "grund.%s.meldung" % code
	if _daten.get("schluessel", {}).has(schluessel):
		return t(schluessel)
	return t("allgemein.geht_nicht.meldung", {"grund": code.replace("_", " ")})


static func tn(schluessel: String, anzahl: int, werte: Dictionary = {}) -> String:
	var form := "one" if anzahl == 1 else "other"
	var w := werte.duplicate()
	var zaehlt: String = _daten.get("schluessel", {}).get(schluessel, {}).get("zaehlt", "anzahl")
	w[zaehlt] = zahl(anzahl)
	return _uebersetze(schluessel + "#" + form).format(w)


static func _format() -> Dictionary:
	return _daten.get("formate", {}).get(sprache, {"tausendertrennzeichen": ".", "dezimaltrennzeichen": ",",
		"waehrungsformat": "{betrag} €", "prozentformat": "{wert} %", "kilometerformat": "{wert} km"})


static func zahl(n: int) -> String:
	var s := str(absi(n))
	var aus := ""
	var sep: String = _format()["tausendertrennzeichen"]
	while s.length() > 3:
		aus = sep + s.substr(s.length() - 3) + aus
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + aus


## Betrag aus Cent, auf ganze Euro gerundet (wie der Kern: KernRechnen.teile_gerundet).
static func eur(cent: int) -> String:
	var euro := KernRechnen.teile_gerundet(cent, 100)
	var text := str(_format()["waehrungsformat"]).format({"betrag": zahl(absi(euro))})
	return ("-" if euro < 0 else "") + text


static func km(n: int) -> String:
	return str(_format()["kilometerformat"]).format({"wert": zahl(n)})


static func prozent(wert: Variant) -> String:
	var text: String = zahl(wert) if wert is int else str(wert)
	return str(_format()["prozentformat"]).format({"wert": text})


## Kommazahl mit dem Dezimaltrennzeichen der Sprache, z. B. 4,4 / 4.4.
static func dezimal(wert: float, stellen: int = 1) -> String:
	var faktor := pow(10.0, stellen)
	var gerundet := roundf(absf(wert) * faktor)
	var ganz := int(gerundet / faktor)
	var rest := int(gerundet) - ganz * int(faktor)
	var text := zahl(ganz) + str(_format()["dezimaltrennzeichen"]) + str(rest).pad_zeros(stellen)
	return ("-" if wert < 0 else "") + text
