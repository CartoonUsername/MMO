class_name BauFenster
extends FensterBasis
## Bauen auf eigenem Grund (AP48): auf eigenen Grundstuecken einen Verkaufsplatz oder ein Autohaus bauen, jeden
## offenen Standort (auch die Zweigbetriebe) in Stufen ausbauen, Autos von dort zurueck zum Hof holen.
## Zahlen kommen aus spiel.standortbau_ansicht(); das Fenster rechnet nichts.

const BAUTYPEN := ["verkaufsplatz", "autohaus"]
const STUFEN := ["plaetze_1", "plaetze_2", "werbepylon", "schauraum"]


func _init() -> void:
	breite = 900.0
	hoehe = 620.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func typ_schluessel(typ: String) -> String:
	return "bau.typ_%s.option" % typ  # alle Bautypen: test_texte.gd


static func stufe_schluessel(stufe: String) -> String:
	return "bau.stufe_%s.option" % stufe  # alle Stufen: test_texte.gd


static func status_schluessel(status: String) -> String:
	return "bau.status_%s.zeile" % status  # alle Stati: test_texte.gd


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.standortbau_ansicht()
	inhalt.add_child(label(T.t("bau.fenster.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("bau.hinweis.zeile"), 12, TEXT_LEISE))
	for x in a["im_bau"]:
		var was := T.t(typ_schluessel(x["typ"])) if x["typ"] != "" else T.t(stufe_schluessel(x["stufe"]))
		inhalt.add_child(label(T.tn("bau.im_bau.zeile", int(x["rest_tage"]), {"was": was,
			"ort": ZweigFenster.standort_name(x["standort"])}), 14, WARNUNG))
	inhalt.add_child(label(T.t("bau.bauland.titel"), 16, AKZENT))
	if a["bauland"].is_empty():
		inhalt.add_child(label(T.t("bau.kein_bauland.zeile"), 13, TEXT_LEISE))
	for g in a["bauland"]:
		inhalt.add_child(label(T.t(ImmobilienFenster.titel_schluessel(g["grundstueck"])), 15))
		for typ in BAUTYPEN:
			var t: Dictionary = g["typen"][typ]
			var z := zeile()
			z.add_child(label(T.tn("bau.angebot.zeile", int(t["dauer_tage"]), {"typ": T.t(typ_schluessel(typ)),
				"plaetze": int(t["plaetze"]), "nachfrage": int(t["nachfrage_promille"]) / 10}), 13, TEXT, false))
			befehl_knopf(z, T.t("bau.bauen.knopf", {"kosten": T.eur(int(t["kosten_cent"]))}),
				{"art": "standort_bauen", "grundstueck": g["grundstueck"], "typ": typ},
				t["erlaubt"] and int(t["kosten_cent"]) <= spiel.kasse_cent)
			if not t["erlaubt"]:
				z.add_child(label(T.t("bau.nutzung_passt_nicht.zeile"), 12, TEXT_LEISE, false))
	if not a["standorte"].is_empty():
		inhalt.add_child(label(T.t("bau.standorte.titel"), 16, AKZENT))
	for o in a["standorte"]:
		var sid: String = o["standort"]
		inhalt.add_child(label(T.t("bau.standort.zeile", {"ort": ZweigFenster.standort_name(sid), "belegt": int(o["belegt"]),
			"plaetze": int(o["stellplaetze"]), "nachfrage": int(o["nachfrage_promille"]) / 10}), 15))
		for st in STUFEN:
			var daten: Dictionary = KernAusbauDaten.STANDORTBAU["stufen"][st]
			var status: String = o["stufen"][st]
			var z := zeile()
			if status == "fertig":
				z.add_child(label("✓  " + T.t(stufe_schluessel(st)), 13, GUT, false))
				continue
			befehl_knopf(z, T.tn("bau.stufe.knopf", int(daten["dauer_tage"]), {"stufe": T.t(stufe_schluessel(st)),
				"kosten": T.eur(int(daten["kosten_eur"]) * 100)}), {"art": "standort_ausbauen", "standort": sid, "stufe": st},
				status == "moeglich")
			if status != "moeglich":
				z.add_child(label(T.t(status_schluessel(status)), 12, TEXT_LEISE, false))
		if o["eigen"]:
			for p in spiel.bestand:
				if p.get("standort", "") == sid:
					var z := zeile()
					z.add_child(label(fahrzeug_text(p["fahrzeug"]), 13, TEXT, false))
					befehl_knopf(z, T.t("zweig.zum_hof.knopf", {"kosten": T.eur(0 if spiel.haendlerkennzeichen_gilt()
						else KernSpiel.UEBERFUEHRUNG_EUR * 100)}), {"art": "ueberstellen", "fahrzeug": p["id"], "standort": "hof"})
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)
