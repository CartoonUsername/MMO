class_name ProbefahrtAuftrag
extends RefCounted
## Uebergabe zwischen Einkaufsboerse und Welt fuer die selbst gefahrene Probefahrt (Inhaberwunsch 2026-11-30).
## Die Spielszene speichert, legt den Auftrag hier ab und wechselt in die Welt; die Welt faehrt genau dieses Auto
## und legt beim Beenden das Ergebnis ab; die Spielszene laedt den Stand und gibt dem Kern den Befehl
## {"art": "probefahrt", "angebot": ..., "selbst": [getestete Baugruppen]}. Kein Spielzustand liegt hier dauerhaft.

static var angebot := ""
static var fahrzeug: Dictionary = {}
static var titel := ""
static var ergebnis: Variant = null      ## Array der getesteten Baugruppen, wenn die Fahrt zaehlt
static var strecke_m := 0.0
static var beendet := false


static func starte(p_angebot: String, p_fahrzeug: Dictionary, p_titel: String) -> void:
	angebot = p_angebot
	fahrzeug = p_fahrzeug.duplicate(true)
	titel = p_titel
	ergebnis = null
	strecke_m = 0.0
	beendet = false


## Die Welt faehrt gerade eine Probefahrt.
static func laeuft() -> bool:
	return angebot != "" and not beendet


## Die Fahrt ist vorbei und wartet darauf, dass die Spielszene sie dem Kern meldet.
static func wartet_auf_kern() -> bool:
	return angebot != "" and beendet


static func beende(liste: ProbefahrtListe) -> void:
	strecke_m = liste.strecke_m
	ergebnis = liste.erledigt_fuer_kern() if liste.zaehlt() else null
	beendet = true


static func leeren() -> void:
	angebot = ""
	fahrzeug = {}
	titel = ""
	ergebnis = null
	strecke_m = 0.0
	beendet = false
