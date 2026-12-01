class_name ZweigFenster
extends FensterBasis
## Zweigbetriebe (AP29, K10 standorte): oben Hof und Hofleitung, darunter jeder Standort mit Lage, Belegung,
## Nachfrage, Standkosten und Schwerpunkt; bauen, wenn die Voraussetzung steht, und Autos hin- und zurueckstellen.
## Gerechnet wird im Kern (Befehle "zweigbetrieb" und "ueberstellen"); die Spielszene speichert danach.


func _init() -> void:
	breite = 1080.0
	hoehe = 640.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func titel_schluessel(sid: String) -> String:
	return "zweig.%s.titel" % sid


## Name eines Standorts: K10-Zweigbetrieb oder eigenes Autohaus auf einem Grundstueck (AP48).
static func standort_name(sid: String) -> String:
	if sid.begins_with("eigen_"):
		return T.t("bau.eigen.titel", {"ort": T.t(ImmobilienFenster.titel_schluessel(sid.substr(6)))})
	return T.t(titel_schluessel(sid))


static func _status_schluessel(status: String) -> String:
	return "zweig.status_%s.zeile" % status


func _segmentname(seg: String) -> String:
	var d: Dictionary = kanon["segmente"].get(seg, {})
	return str(d.get("name_" + T.sprache, d.get("name_de", seg)))


func _stufenname(id: String) -> String:
	if KernAusbauDaten.STANDORTE.has(id):
		return T.t(titel_schluessel(id))
	for s in Daten.k("betrieb").get("ausbaustufen", []):
		if s["id"] == id:
			return str(s.get("name_" + T.sprache, id))
	return id


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.zweig_ansicht()
	inhalt.add_child(label(T.t("zweig.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("zweig.lage.zeile", {"am_hof": int(a["am_hof"]), "hofleitung": T.eur(int(a["hofleitung_cent"]))}), 15))
	inhalt.add_child(label(T.t("zweig.hinweis.zeile"), 12, TEXT_LEISE))
	var ueberfuehrung := 0 if spiel.haendlerkennzeichen_gilt() else KernSpiel.UEBERFUEHRUNG_EUR * 100
	for sid in KernAusbauDaten.STANDORTE:
		var s: Dictionary = a["standorte"][sid]
		var status: String = s["status"]
		var kasten := VBoxContainer.new()
		inhalt.add_child(kasten)
		var kopf := zeile(kasten)
		kopf.add_child(label(T.t(titel_schluessel(sid)), 16, TEXT, false))
		if status == "im_bau":
			kopf.add_child(label(T.tn("zweig.im_bau.zeile", int(s["rest_tage"])), 14, WARNUNG, false))
		else:
			kopf.add_child(label(T.t(_status_schluessel(status)), 14, GUT if status == "offen" else TEXT_LEISE, false))
		var schwerpunkt: Array = []
		for seg in s["schwerpunkt"]:
			if kanon["segmente"].has(seg):  # K10 nennt auch "elektro", das ist kein Segment im Kanon
				schwerpunkt.append(_segmentname(seg))
		kasten.add_child(label(T.t("zweig.daten.zeile", {"belegt": int(s["belegt"]), "plaetze": int(s["stellplaetze"]),
			"nachfrage": int(s["nachfrage_promille"]) / 10,
			"standkosten": KernRechnen.teile_gerundet(int(s["stellplatzkosten_zehntel"]) * 100, KernAusbauDaten.HOF_STELLPLATZKOSTEN_ZEHNTEL),
			"segmente": ", ".join(schwerpunkt)}), 13, TEXT_LEISE))
		var k := zeile(kasten)
		match status:
			"moeglich", "liquiditaet", "baustelle_laeuft", "voraussetzung":
				befehl_knopf(k, T.tn("zweig.bauen.knopf", int(s["dauer_tage"]), {"kosten": T.eur(int(s["kosten_cent"]))}),
					{"art": "zweigbetrieb", "standort": sid}, status == "moeglich")
				if status == "voraussetzung":
					var was: Array = []
					for v in s["voraussetzung"]:
						was.append(_stufenname(v))
					k.add_child(label(T.t("zweig.voraussetzung.zeile", {"was": ", ".join(was)}), 13, TEXT_LEISE, false))
			"offen":
				for p in spiel.bestand:
					if p.get("standort", "") == sid:
						var z := zeile(kasten)
						z.add_child(label(fahrzeug_text(p["fahrzeug"]), 13, TEXT, false))
						befehl_knopf(z, T.t("zweig.zum_hof.knopf", {"kosten": T.eur(ueberfuehrung)}),
							{"art": "ueberstellen", "fahrzeug": p["id"], "standort": "hof"})
	var offen: Array = spiel.zweig["offen"]
	if not offen.is_empty():
		inhalt.add_child(label(T.t("zweig.am_hof.titel"), 16, AKZENT))
		inhalt.add_child(label(T.t("zweig.ueberfuehrung.zeile", {"betrag": T.eur(KernSpiel.UEBERFUEHRUNG_EUR * 100)}), 12, TEXT_LEISE))
		for p in spiel.bestand:
			if p.has("standort"):
				continue
			var z := zeile()
			z.add_child(label(fahrzeug_text(p["fahrzeug"]), 13, TEXT, false))
			for sid in offen:
				befehl_knopf(z, T.t("zweig.hinstellen.knopf", {"ort": standort_name(sid), "kosten": T.eur(ueberfuehrung)}),
					{"art": "ueberstellen", "fahrzeug": p["id"], "standort": sid})
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
