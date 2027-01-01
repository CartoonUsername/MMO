class_name FahrzeugFormen
extends RefCounted
## AP113 Bauplan je Modell (Inhaber 2026-12-03, V30: "bis zu 300 verschiedene autos"; Vorschlag Claude).
## Ein Bauplan ist ein Fahrzeugtyp wie in fahrzeuge_graubox.json, dazu "bauform", "form" und "modell": Masse des
## Grundtyps mal Faktoren, Gesicht aus Epoche < Marke < Marke je Epoche < Modell (daten/fahrzeug_formen.json).
## Gleiche Rechnung wie tools/validate_fahrzeug_formen.py. Nur Optik: der Regelkern sieht davon nichts.

const TEILE := ["licht", "grill", "rueck", "spoiler", "stoss", "felge"]
const FAKTOREN := ["scheibe", "heck", "dachbreite", "nase", "licht_groesse", "grill_breite"]


## Epoche zum Baujahr: die erste, deren "bis" das Baujahr erreicht.
static func epoche(formen: Dictionary, baujahr: int) -> Dictionary:
	var liste: Array = formen.get("epochen", [])
	for e in liste:
		if baujahr <= int(e["bis"]):
			return e
	return liste[-1] if not liste.is_empty() else {}


## Formwerte zusammenfuehren; Anbauten werden vereinigt ("ohne" nimmt einen wieder heraus).
static func zusammen(formen: Dictionary, marke: String, baujahr: int, eigen: Dictionary) -> Dictionary:
	var e := epoche(formen, baujahr)
	var m: Dictionary = formen.get("marken", {}).get(marke, {})
	var quellen: Array = [e, m, m.get("epochen", {}).get(str(e.get("id", "")), {}), eigen]
	var form := {}
	var extras: Array = []
	for q: Dictionary in quellen:
		for k in TEILE + FAKTOREN:
			if q.has(k):
				form[k] = q[k]
		for x in q.get("extras", []):
			if not x in extras:
				extras.append(x)
		for x in q.get("ohne", []):
			extras.erase(x)
	form["extras"] = extras
	form["epoche"] = str(e.get("id", ""))
	return form


## Grundtyp mal Massfaktoren: radstand folgt laenge, unterbau folgt hoehe zu 40 Prozent.
static func masse(typ: Dictionary, eigen: Dictionary) -> Dictionary:
	var f: Dictionary = eigen.get("masse", {})
	var fl := float(f.get("laenge", 1.0))
	var fh := float(f.get("hoehe", 1.0))
	var fb := float(f.get("breite", 1.0))
	var fr := float(f.get("rad", 1.0))
	var t := typ.duplicate(true)
	t["laenge"] = float(typ["laenge"]) * fl
	t["breite"] = float(typ["breite"]) * fb
	t["spurweite"] = float(typ["spurweite"]) * fb
	t["hoehe"] = float(typ["hoehe"]) * fh
	t["radstand"] = float(typ["radstand"]) * float(f.get("radstand", fl))
	t["raddurchmesser"] = float(typ["raddurchmesser"]) * fr
	t["radbreite"] = float(typ["radbreite"]) * fr
	t["hoehe_unterbau"] = float(typ["hoehe_unterbau"]) * float(f.get("unterbau", 1.0 + (fh - 1.0) * 0.4))
	return t


## Bauplan eines Katalogmodells (Eintrag aus daten/fahrzeuge.json modelle).
static func bauplan(formen: Dictionary, typen: Dictionary, modell: Dictionary) -> Dictionary:
	var eigen: Dictionary = formen.get("modelle", {}).get(str(modell["id"]), {})
	var basis := str(eigen.get("basis", modell["segment"]))
	var t := masse(typen.get(basis, typen.get("kompaktklasse", {})), eigen)
	var karosserie := str((modell["karosserieformen"] as Array)[0])
	# AP115: Ein Grundtyp mit eigener Darstellung seiner Kanon-Karosserie ("karosserie") gibt sie weiter (Pick-up:
	# Haube und Doppelkabine statt Frontlenker); sonst die Bauform zur Karosserieform.
	if str(t.get("karosserie", "")) != karosserie:
		t["bauform"] = str(formen.get("bauform_je_karosserie", {}).get(karosserie, t.get("bauform", "limousine")))
	t["form"] = zusammen(formen, str(modell["marke"]), int(modell["bauzeitraum"]["von"]), eigen)
	t["modell"] = str(modell["id"])
	t["marke"] = str(modell["marke"])
	t["baujahr"] = int(modell["bauzeitraum"]["von"])
	t["basis"] = basis
	return t


## Bauplan ohne Katalogmodell (Marke, Segment, Baujahr): Grundtyp, Epoche und Markengesicht. Fuer Autos, die nur
## Marke und Segment kennen (Beispielbestand des Hofs, spaeter der Regelkern).
static func bauplan_aus(formen: Dictionary, typen: Dictionary, marke: String, segment: String, baujahr: int) -> Dictionary:
	var t: Dictionary = typen.get(segment, typen.get("kompaktklasse", {})).duplicate(true)
	t["form"] = zusammen(formen, marke, baujahr, {})
	t["basis"] = segment
	t["marke"] = marke  # AP168: waehlt das Sondermodell der Marke
	return t


## Alle Katalogmodelle als Bauplaene, nach id sortiert (Verkehr, Parkplaetze, Autostudio).
static func alle(formen: Dictionary, katalog: Dictionary, typen: Dictionary) -> Array:
	var aus: Array = []
	var ids: Array = []
	var nach_id := {}
	for m in katalog.get("modelle", []):
		if formen.get("modelle", {}).has(m["id"]):
			ids.append(m["id"])
			nach_id[m["id"]] = m
	ids.sort()
	for i in ids:
		aus.append(bauplan(formen, typen, nach_id[i]))
	return aus


# ------------------------------------------------------------------ Laufzeit (Autoload Daten)
static var _alle: Array = []


## Bauplaene aus den geladenen Daten (einmal gerechnet); leer, wenn die Formdaten fehlen.
static func aus_daten() -> Array:
	if _alle.is_empty():
		_alle = alle(Daten.k("fahrzeug_formen"), Daten.k("fahrzeuge"), Daten.fahrzeuge.get("typen", {}))
	return _alle


## Bauplaene eines Grundtyps (Segment), etwa fuer Parkplaetze mit Typvorgabe.
static func mit_basis(basis: String) -> Array:
	return aus_daten().filter(func(t): return str(t.get("basis", "")) == basis)


## AP114: Bauplan fuer ein Fahrzeug des Regelkerns (Segment, Marke, Alter): Grundtyp mit Markengesicht und Epoche.
## Ohne Formdaten der Grundtyp; leer, wenn das Segment keinen Grundtyp hat.
static func fuer_fahrzeug(f: Dictionary, bezugsjahr: int) -> Dictionary:
	var typen: Dictionary = Daten.fahrzeuge.get("typen", {})
	var typ: Dictionary = typen.get(str(f.get("segment", "")), {})
	var formen: Dictionary = Daten.k("fahrzeug_formen")
	if typ.is_empty() or formen.is_empty():
		return typ
	var baujahr := bezugsjahr - int(round(float(f.get("alter_jahre", 5.0))))
	return bauplan_aus(formen, typen, str(f.get("marke", "")), str(f["segment"]), baujahr)
