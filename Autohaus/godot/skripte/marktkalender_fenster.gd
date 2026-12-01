class_name MarktkalenderFenster
extends FensterBasis
## Marktkalender (AP37): je Segment die Saison der naechsten zwoelf Monate (ueber 100 heisst teurer und gefragter)
## und der heutige Marktindex, die laufenden Marktursachen und das Winterlager mit Ein- und Auslagern.
## Gerechnet wird im Kern (marktkalender, einlagern, auslagern).

const MONATE := ["januar", "februar", "maerz", "april", "mai", "juni", "juli", "august", "september", "oktober",
	"november", "dezember"]


func _init() -> void:
	breite = 1180.0
	hoehe = 660.0


func oeffne(p_spiel: KernSpiel, p_kanon: Dictionary) -> void:
	zeige(p_spiel, p_kanon)


static func monat_kurz(m: int) -> String:
	var s := "zeit.monat_%s.beschriftung" % MONATE[m - 1]
	return T.t(s).left(3)


static func ursache_name(id: String) -> String:
	var s := "welt.ursache_%s.beschriftung" % id
	return T.t(s)


func _segmentname(seg: String) -> String:
	var d: Dictionary = kanon["segmente"].get(seg, {})
	return str(d.get("name_" + T.sprache, d.get("name_de", seg)))


func zeichne() -> void:
	leeren(inhalt)
	var a := spiel.marktkalender()
	inhalt.add_child(label(T.t("kalender.uebersicht.titel"), 20, AKZENT))
	inhalt.add_child(label(T.t("kalender.hinweis.zeile"), 12, TEXT_LEISE))
	var tabelle := GridContainer.new()
	tabelle.columns = 14
	tabelle.add_theme_constant_override("h_separation", 10)
	inhalt.add_child(tabelle)
	tabelle.add_child(label(T.t("kalender.segment.beschriftung"), 13, TEXT_LEISE, false))
	tabelle.add_child(label(T.t("kalender.heute.beschriftung"), 13, TEXT_LEISE, false))
	for m in a["monate"]:
		tabelle.add_child(label(monat_kurz(int(m)), 13, TEXT_LEISE, false))
	for seg in a["segmente"]:
		var d: Dictionary = a["segmente"][seg]
		tabelle.add_child(label(_segmentname(seg), 13, TEXT, false))
		tabelle.add_child(label(str(int(d["index_promille"]) / 10), 13, _farbe(int(d["index_promille"])), false))
		for w in d["saison_promille"]:
			tabelle.add_child(label(str(int(w) / 10), 13, _farbe(int(w)), false))
	inhalt.add_child(label(T.t("kalender.ursachen.titel"), 16, AKZENT))
	if (a["ursachen"] as Array).is_empty():
		inhalt.add_child(label(T.t("kalender.keine_ursachen.zeile"), 13, TEXT_LEISE))
	for u in a["ursachen"]:
		inhalt.add_child(label(T.t("kalender.ursache.zeile", {"ursache": ursache_name(u["id"]), "tag": int(u["bis_tag"])}), 13))
	inhalt.add_child(label(T.t("kalender.lager.titel", {"belegt": (a["lager"] as Array).size(), "plaetze": int(a["lagerplaetze"])}), 16, AKZENT))
	inhalt.add_child(label(T.t("kalender.lager_hinweis.zeile", {"kosten": T.eur(KernKalkulation.cent(float(spiel.modell["winterlager"]["ein_und_auslagern_eur"]))),
		"tage": int(spiel.modell["winterlager"]["mindestdauer_spieltage"])}), 12, TEXT_LEISE))
	var lager_voll := spiel.bestand.filter(func(x): return x.has("lager")).size() >= spiel.lagerplaetze()
	var mindest := int(spiel.modell["winterlager"]["mindestdauer_spieltage"])
	for p in spiel.bestand:
		if p.has("standort"):
			continue
		var z := zeile()
		z.add_child(label(fahrzeug_text(p["fahrzeug"]), 13, TEXT, false))
		if p.has("lager"):
			befehl_knopf(z, T.t("kalender.auslagern.knopf", {"tag": int(p["lager"]["seit_spieltag"]) + int(spiel.modell["winterlager"]["mindestdauer_spieltage"])}),
				{"art": "auslagern", "fahrzeug": p["id"]}, spiel.spieltag() - int(p["lager"]["seit_spieltag"]) >= mindest)
		elif spiel._blockiert(p) == "":
			befehl_knopf(z, T.t("kalender.einlagern.knopf"), {"art": "einlagern", "fahrzeug": p["id"]}, not lager_voll)
	knopf(zeile(), T.t("allgemein.schliessen.knopf"), schliesse)


func _farbe(promille: int) -> Color:
	if promille >= 1030:
		return GUT
	if promille <= 970:
		return SCHLECHT
	return TEXT
