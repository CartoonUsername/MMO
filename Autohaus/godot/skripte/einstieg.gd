class_name Einstieg
extends RefCounted
## Gefuehrter Einstieg (ap_onboarding, 03 Abschnitt 12): acht Schritte, jeder bringt genau ein neues Element.
## Der Stand wird nur aus dem Ereignisprotokoll abgeleitet - kein eigener Spielstand, nach dem Laden sofort richtig.
## Reihenfolge und Texte sind Vorschlag (Claude), angepasst an den echten Spielbeginn (vier geerbte Wagen).

const SCHRITTE := [
	{"id": "greta", "text": "einstieg.greta_notiz.zeile", "fertig": ["szene_gespielt"]},
	{"id": "geerbte", "text": "einstieg.geerbte.hinweis", "fertig": ["sichtpruefung_durchgefuehrt:f"]},
	{"id": "auszeichnen", "text": "einstieg.zwei_ebenen.hinweis", "fertig": ["fahrzeug_inseriert"]},
	{"id": "angebot", "text": "einstieg.erstes_angebot.hinweis", "fertig": ["sichtpruefung_durchgefuehrt:a"]},
	{"id": "befund", "text": "einstieg.befund.hinweis", "fertig": ["probefahrt_durchgefuehrt", "fahrzeug_gekauft",
		"kauf_abgelehnt", "technikpruefung_durchgefuehrt"]},
	{"id": "tag", "text": "einstieg.tag_beenden.hinweis", "fertig": ["tag_abgeschlossen"]},
	{"id": "kunde", "text": "einstieg.erster_kunde.hinweis", "fertig": ["verhandlung_geschlossen", "kunde_gehen_gelassen",
		"kunde_abgesprungen"]},
	{"id": "welt", "text": "einstieg.welt.hinweis", "fertig": ["hu_vorgefuehrt", "aufbereitung_begonnen",
		"fremdwerkstatt_beauftragt", "marktbericht_gelesen", "kredit_angefragt", "teil_bestellt",
		"fahrzeug_an_grosshandel_abgegeben", "besichtigung_vereinbart"]},
]


static func _erfuellt(bedingung: String, ereignisse: Array) -> bool:
	var teile := bedingung.split(":")
	for e in ereignisse:
		if e["id"] != teile[0]:
			continue
		if teile.size() == 1:
			return true
		var fid := str(e["parameter"].get("fahrzeug", ""))
		if fid.begins_with(teile[1]):
			return true
	return false


## Wie viele Schritte erledigt sind (in jeder Reihenfolge) und welcher als naechster zu zeigen ist.
static func stand(ereignisse: Array) -> Dictionary:
	var erledigt := 0
	var naechster := {}
	for s in SCHRITTE:
		var fertig := false
		for b in s["fertig"]:
			if _erfuellt(b, ereignisse):
				fertig = true
				break
		if fertig:
			erledigt += 1
		elif naechster.is_empty():
			naechster = s
	return {"erledigt": erledigt, "gesamt": SCHRITTE.size(), "schritt": naechster}


## Nebenhinweis: Ein wartender Kunde hat einen Altwagen (neue Entscheidungsart Inzahlungnahme, 03: Minute 11).
static func inzahlung_hinweis(spiel: KernSpiel) -> bool:
	for g in spiel.gespraeche:
		if g["status"] == "offen" and g["lage"]["kunde"].get("hat_altfahrzeug", false) and not g.has("altwagen"):
			return true
	return false
