class_name KernGespraech
extends RefCounted
## Ein Verkaufsgespraech nach daten/verhandlung.json gespraechskern (K2). Spiegel von
## tools/verhandlungssim.Gespraech. Kein Wuerfel: der Kunde unterschreibt genau dann, wenn
## Preis <= Zahlungsbereitschaft, kein harter Einwand offen und Vertrauen auf der Schwelle.
## Die Zuege (bedarf, praesentation, antworte, freie_zugabe, ...) sind einzeln aufrufbar -
## so spielt der Spieler. spielen(vorgehen) ist der Bot fuer Tests und Simulation.

const FREIE_ZUGABEN := [
	["garantie_anbieten", 220.0, 400.0], ["frische_hu_dazu", 163.0, 260.0],
	["winterradsatz_dazu", 320.0, 520.0], ["service_neu", 280.0, 420.0],
	["ueberfuehrung_und_zulassung", 180.0, 250.0], ["tankfuellung", 90.0, 90.0]]
const EHRLICHE_VORGEHEN := ["lehrbuch", "meisterschaft", "festpreis", "nur_belege", "nur_zugestaendnisse",
	"kurzgespraech", "delegiert"]
const VORGEHEN := ["blind_zustimmen", "schnellverkauf", "nur_nachlass", "nur_belege", "nur_zugestaendnisse",
	"festpreis", "kurzgespraech", "delegiert", "lehrbuch", "meisterschaft", "graubereich"]

var lage: Dictionary
var vorgehen: String
var vd: Dictionary
var modell: Dictionary
var kern: Dictionary
var katalog: Dictionary

var preis: float
var zb: float
var geduld: int
var vertrauen: int
var offen: Array
var restanteil := {}
var erledigt: Array = []
var vorweggenommen := 0
var eingaben := 0
var runden := 0
var nachlass := 0.0
var zugestaendnis_aufwand := 0.0
var zugestaendnis_wert := 0.0
var reklamationsrisiko := 1.0
var offenlegung := true
var taeuschung_vorteil := 0.0
var mit_beleg := 0
var mit_zugestaendnis := 0
var mit_preis := 0
var bedarf_ermittelt := false
var finanziert := false
var schaetzung := 0.0
var zusatz_db := 0.0
var forderungsfaktor := 1.0
var forderung_eur := 0.0
var benutzt := {}
var budget_zugestaendnis := 0.0


func _init(p_lage: Dictionary, p_vorgehen: String, p_vd: Dictionary, p_modell: Dictionary) -> void:
	lage = p_lage
	vorgehen = p_vorgehen
	vd = p_vd
	modell = p_modell
	kern = vd["gespraechskern"]
	katalog = KernVerhandlungLage.nach_id(vd["einwaende"])
	var k: Dictionary = lage["kunde"]
	preis = lage["schildpreis_eur"]
	zb = lage["zb_max_eur"]
	geduld = int(k["geduld"])
	vertrauen = int(k["vertrauen"])
	offen = lage["einwaende"].duplicate()
	var rohertrag_erwartet := maxf(0.0, float(lage["schildpreis_eur"]) - float(lage["einkaufspreis_eur"])
		- float(lage["reparatur_eur"]) - float(lage["aufbereitung_eur"]))
	budget_zugestaendnis = rohertrag_erwartet * float(kern["zugestaendnisbudget_anteil_vom_rohertrag"])


# ----------------------------------------------------------------- Hilfen
func _abzug(eid: String) -> float:
	return float(katalog[eid]["abzug_zahlungsbereitschaft_eur"]) * float(lage["betragsfaktor"])


func _offener_abzug(eid: String) -> float:
	return _abzug(eid) * float(restanteil.get(eid, 1.0))


func _mindere(eid: String, anteil: float) -> float:
	var vorher := float(restanteil.get(eid, 1.0))
	var nachher := maxf(0.0, vorher * (1.0 - anteil))
	restanteil[eid] = nachher
	return _abzug(eid) * (vorher - nachher)


func _schliesse(eid: String) -> void:
	if eid in offen:
		offen.erase(eid)
		erledigt.append(eid)
		zb -= _offener_abzug(eid)
		restanteil[eid] = 0.0


func harte_offen() -> bool:
	for e in offen:
		if katalog[e]["hart"]:
			return true
	return false


func _stimmungsaufschlag() -> float:
	for stufe in vd["stimmungsstufen"]:
		if int(stufe["vertrauen_bereich"][0]) <= vertrauen and vertrauen <= int(stufe["vertrauen_bereich"][1]):
			return float(kern["stimmungsaufschlag_prozent"][stufe["id"]]) * float(lage["zb_grund_eur"])
	return 0.0


func zb_aktuell() -> float:
	var offen_abzug := 0.0
	for e in offen:
		offen_abzug += _offener_abzug(e)
	return zb - offen_abzug + zugestaendnis_wert + _stimmungsaufschlag()


func abschliessbar() -> Array:
	if harte_offen():
		return [false, "harter_einwand_offen"]
	if preis > zb_aktuell() + 0.5:
		return [false, "preis_ueber_zahlungsbereitschaft"]
	if vertrauen < int(lage["kunde"]["vertrauen_schwelle"]):
		return [false, "vertrauen_fehlt"]
	return [true, "abschluss"]


func kundenforderung() -> float:
	var z := zb_aktuell()
	var wunsch := z * (1.0 - float(lage["kunde"]["verhandlungsmarge"])) + forderung_eur
	var treppe: Array = kern["kundenforderung_treppe"]
	var anteil := float(treppe[mini(maxi(0, runden - 1), treppe.size() - 1)]) * forderungsfaktor
	anteil = maxf(0.0, minf(1.0, anteil))
	var angebot := wunsch + (preis - wunsch) * (1.0 - anteil)
	return minf(z, maxf(wunsch, minf(preis, angebot)))


func _benutzt(eid: String) -> Dictionary:
	if not benutzt.has(eid):
		benutzt[eid] = {}
	return benutzt[eid]


# ----------------------------------------------------------------- Zuege
func wirkung_anwenden(eid: String, option: Dictionary) -> void:
	var w: Dictionary = option["wirkung"]
	var e: Dictionary = katalog[eid]
	eingaben += 1
	_benutzt(eid)[option["id"]] = true
	if w.has("geduld"):
		geduld += int(w["geduld"])
	else:
		geduld -= int(e["geduld_kosten"])
	if w.has("vertrauen"):
		vertrauen = maxi(0, mini(10, vertrauen + int(w["vertrauen"])))
	var rueck := _mindere(eid, float(w.get("abzug_entfaellt_anteil", 0.0)))
	var genannt := float(w.get("zahlungsbereitschaft_eur", 0.0))
	if option["art"] == "zugestaendnis" and genannt > rueck:
		zugestaendnis_wert += genannt - rueck
	if w.has("zahlungsbereitschaft_prozent"):
		zb += float(w["zahlungsbereitschaft_prozent"]) * float(lage["zb_grund_eur"])
	if w.has("budget_deckel_faktor") and not finanziert:
		finanziert = true
		zb += float(lage["finanzierungsluft_eur"])
	if w.has("preis_eur"):
		var betrag := float(w["preis_eur"])
		if -1.0 < betrag and betrag < 0.0:
			betrag = betrag * preis
		preis += betrag
		if betrag < 0:
			nachlass += -betrag
	if w.has("eigener_aufwand_eur"):
		zugestaendnis_aufwand += float(w["eigener_aufwand_eur"])
	if w.has("reklamationsrisiko_faktor"):
		reklamationsrisiko *= float(w["reklamationsrisiko_faktor"])
	if w.has("offenlegung") and w["offenlegung"] == false:
		offenlegung = false
		taeuschung_vorteil += rueck
	if w.has("kundenforderung_anteil"):
		forderungsfaktor = maxf(0.0, forderungsfaktor * (1.0 + float(w["kundenforderung_anteil"])))
	if w.has("kundenforderung_eur"):
		forderung_eur += float(w["kundenforderung_eur"])
	if w.get("einwand_erledigt", false):
		_schliesse(eid)
	match option["art"]:
		"beleg":
			mit_beleg += 1
		"zugestaendnis":
			mit_zugestaendnis += 1
		"preis":
			mit_preis += 1


func _unfall_oder_nachlackierung() -> bool:
	var f: Dictionary = lage["fahrzeug"]
	return f["unfall"] != "keine" or int(f["zustand"].get("lack", 2)) >= 3


func option_waehlbar(option: Dictionary, eid: String = "") -> bool:
	if eid != "" and benutzt.get(eid, {}).has(option["id"]):
		return false
	var w: Dictionary = option["wirkung"]
	var nur_wenn: Variant = w.get("nur_wenn")
	if nur_wenn == "unfallfrei" and _unfall_oder_nachlackierung():
		return false
	if nur_wenn == "unfall_oder_nachlackierung" and not _unfall_oder_nachlackierung():
		return false
	var beleg: Variant = w.get("braucht_beleg")
	if beleg and not lage["belege_vorhanden"].has(beleg):
		return false
	if option["art"] == "zugestaendnis":
		if zugestaendnis_aufwand + float(w.get("eigener_aufwand_eur", 0.0)) > budget_zugestaendnis:
			return false
	if float(w.get("preis_eur", 0.0)) < 0.0:
		var betrag := float(w.get("preis_eur", 0.0))
		if -1.0 < betrag and betrag < 0.0:
			betrag = betrag * preis
		if preis + betrag < float(lage["untergrenze_eur"]):
			return false
	return true


static func _erste(arten: Array, menge: Array) -> Variant:
	for art in arten:
		for o in menge:
			if o["art"] == art:
				return o
	return null


static func _oder(a: Variant, b: Variant) -> Variant:
	return a if a != null else b


func waehle_antwort(eid: String) -> Variant:
	var e: Dictionary = katalog[eid]
	var moeglich: Array = e["antwortoptionen"].filter(func(o): return option_waehlbar(o, eid))
	if moeglich.is_empty():
		return null
	var v := vorgehen
	var gut: Array = moeglich.filter(func(o): return str(o["guete"]).begins_with("gut"))
	var schlecht: Array = moeglich.filter(func(o): return o["guete"] == "schlecht")
	if v in EHRLICHE_VORGEHEN:
		moeglich = gut
		if moeglich.is_empty():
			return null
	match v:
		"blind_zustimmen":
			var erledigend: Array = moeglich.filter(func(o): return o["wirkung"].get("einwand_erledigt", false))
			return _oder(_oder(_erste(["preis"], erledigend), _erste(["ablehnung", "preis"], schlecht)),
				erledigend[0] if not erledigend.is_empty() else moeglich[0])
		"nur_belege":
			return _oder(_erste(["beleg", "frage", "bedingung"], gut), _erste(["beleg", "frage"], moeglich))
		"nur_nachlass":
			return _oder(_erste(["preis"], moeglich), _erste(["beleg", "zugestaendnis", "frage"], gut))
		"nur_zugestaendnisse":
			return _oder(_erste(["zugestaendnis", "beleg", "frage"], gut), moeglich[0])
		"graubereich":
			var schlecht_erledigend: Array = schlecht.filter(func(o): return o["wirkung"].get("einwand_erledigt", false))
			return _oder(_oder(_erste(["ablehnung", "preis", "zugestaendnis"], schlecht_erledigend),
				_erste(["beleg", "zugestaendnis", "preis", "frage"], gut)), moeglich[0])
		"festpreis":
			return _erste(["beleg", "frage", "bedingung", "zugestaendnis"], gut)
		"lehrbuch", "kurzgespraech", "delegiert":
			var reihe := ["zugestaendnis", "beleg", "frage", "bedingung", "preis"] if e["gruppe"] == "preis_und_geld" \
				else ["beleg", "zugestaendnis", "frage", "bedingung", "preis"]
			return _oder(_erste(reihe, gut), moeglich[0])
		"meisterschaft":
			var belege: Array = gut.filter(func(o): return o["art"] in ["beleg", "frage", "bedingung"])
			if not belege.is_empty():
				return belege[0]
			var zugaben: Array = gut.filter(func(o): return o["art"] == "zugestaendnis")
			if not zugaben.is_empty():
				var beste: Variant = null
				var bester_wert := -INF
				for o in zugaben:
					var w: Dictionary = o["wirkung"]
					var wert := (float(w.get("zahlungsbereitschaft_eur", 0.0))
						+ float(w.get("zahlungsbereitschaft_prozent", 0.0)) * float(lage["zb_grund_eur"])
						+ _abzug(eid) * float(w.get("abzug_entfaellt_anteil", 0.0))) \
						/ maxf(1.0, float(w.get("eigener_aufwand_eur", 0.0)))
					if wert > bester_wert:
						bester_wert = wert
						beste = o
				return beste
			var erledigend_gut: Array = gut.filter(func(o): return o["wirkung"].get("einwand_erledigt", false))
			return _oder(_erste(["preis"], moeglich), erledigend_gut[0] if not erledigend_gut.is_empty() else null)
	return moeglich[0]


# ----------------------------------------------------------------- Ablauf
func bedarf() -> void:
	bedarf_ermittelt = true
	geduld -= 1
	eingaben += 3
	vertrauen = mini(10, vertrauen + 1)


func praesentation() -> void:
	for eid in offen.duplicate():
		if vorweggenommen >= 2 or geduld <= 2:
			break
		var e: Dictionary = katalog[eid]
		var optionen: Array = []
		for o in e["antwortoptionen"]:
			if o["art"] == "beleg" and str(o["guete"]).begins_with("gut") and option_waehlbar(o) \
					and o["wirkung"].get("braucht_beleg"):
				optionen.append(o)
		if optionen.is_empty():
			continue
		var o: Dictionary = optionen[0]
		_mindere(eid, float(o["wirkung"].get("abzug_entfaellt_anteil", 0.0)))
		_schliesse(eid)
		vorweggenommen += 1
		mit_beleg += 1
		eingaben += 1
		vertrauen = mini(10, vertrauen + 1)


func einwaende_bearbeiten(nur_eine: bool = false) -> bool:
	for i in 9:
		if offen.is_empty() or geduld <= 0:
			return true
		var eid: String = offen[0]
		if benutzt.get(eid, {}).size() >= 3:
			if katalog[eid]["hart"]:
				return false
			_schliesse(eid)
			continue
		var option: Variant = waehle_antwort(eid)
		if option == null:
			if katalog[eid]["hart"]:
				return false
			_schliesse(eid)
			continue
		wirkung_anwenden(eid, option)
		if nur_eine:
			return true
	return true


## Welche Zugabe der naechste Zug anbieten wuerde, ohne etwas zu aendern: [id, aufwand, wirkung] oder [].
func naechste_zugabe() -> Array:
	var f: Dictionary = lage["fahrzeug"]
	for z in FREIE_ZUGABEN:
		var zid: String = z[0]
		var aufwand: float = z[1]
		if benutzt.get("_freie_zugaben", {}).has(zid):
			continue
		if zid == "frische_hu_dazu" and f["hu_gueltig"] and int(f["hu_markttage_seit"]) <= 60:
			continue
		if zid == "garantie_anbieten" and (float(f["alter_jahre"]) > 12 or KernBewertung.zustandsstufe_gesamt(f) >= 4):
			continue
		if zid == "winterradsatz_dazu" and "winter" in f["ausstattung"]:
			continue
		if zugestaendnis_aufwand + aufwand > budget_zugestaendnis:
			continue
		return z
	return []


func freie_zugabe() -> bool:
	var z := naechste_zugabe()
	if not z.is_empty():
		var zid: String = z[0]
		var aufwand: float = z[1]
		var wirkung: float = z[2]
		_benutzt("_freie_zugaben")[zid] = true
		zugestaendnis_aufwand += aufwand
		zugestaendnis_wert += wirkung
		mit_zugestaendnis += 1
		eingaben += 1
		geduld -= 1
		vertrauen = mini(10, vertrauen + 2)
		return true
	return false


func schaetzen() -> void:
	var u := KernMarkt.gleichverteilt([lage["seed"], lage["nummer"], "schaetzung", vorgehen])
	var fehler := 0.03 if bedarf_ermittelt else 0.12
	if vorgehen == "meisterschaft":
		fehler *= 0.5
	schaetzung = zb_aktuell() * (1.0 + fehler * (2.0 * u - 1.0))


func zusatzgeschaeft() -> void:
	if vorgehen in ["blind_zustimmen", "schnellverkauf", "nur_nachlass"]:
		return
	var k: Dictionary = lage["kunde"]
	if k["typ"] in KernVerhandlungLage.B2B_TYPEN:
		return
	var stimmung_punkte := 0
	if vertrauen >= 9:
		stimmung_punkte = 25
	elif vertrauen >= 7:
		stimmung_punkte = 10
	var deckel := 0.55 * maxf(0.0, rohertrag())
	var angeboten := 0
	var hoechstens := 3 if vorgehen == "meisterschaft" else 2
	for zg in vd["zusatzgeschaefte"]:
		if angeboten >= hoechstens:
			break
		var zid: String = zg["id"]
		if zid == "altwagen_inzahlungnahme" and not k["hat_altfahrzeug"]:
			continue
		if zid == "finanzierung" and float(lage["finanzierungsluft_eur"]) <= 0.0 and k["leitfeld"] != "rate":
			continue
		if zid == "leasing_gewerblich" and not (k["typ"] in ["firmenflotte", "handwerksbetrieb", "fahrschule", "pflegedienst"]):
			continue
		if zid in ["garantieverlaengerung_12m", "garantieverlaengerung_24m"] and float(lage["fahrzeug"]["alter_jahre"]) > 12:
			continue
		var quote := (float(zg["abschlussquote_prozent"]) + stimmung_punkte) / 100.0
		angeboten += 1
		if float(k["zusatz_schwellen"].get(zid, 1.0)) < quote:
			if zusatz_db + float(zg["deckungsbeitrag_eur"]) <= deckel:
				zusatz_db += float(zg["deckungsbeitrag_eur"])


func rohertrag() -> float:
	var marge := preis - float(lage["einkaufspreis_eur"])
	var steuer := maxf(0.0, marge) * float(modell["steuern"]["faktor_in_der_marge"])
	var gewaehr := float(lage["gewaehrleistung_eur"]) * reklamationsrisiko
	return marge - steuer - float(lage["reparatur_eur"]) - float(lage["aufbereitung_eur"]) \
		- float(lage["nebenkosten_eur"]) - gewaehr


func deckungsbeitrag() -> float:
	return rohertrag() - float(lage["standkosten_bisher_eur"]) - zugestaendnis_aufwand + zusatz_db


func taeuschung_entdeckt() -> bool:
	if offenlegung:
		return false
	var k: Dictionary = lage["kunde"]
	if int(k["wissen"]) >= 2:
		return true
	if k["typ"] in ["misstrauischer_pruefer", "enthusiast", "oldtimer_sammler", "rentnerpaar"]:
		return true
	var technik := 0
	for b in modell["zustand"]["technikbauteile"]:
		technik = maxi(technik, int(lage["fahrzeug"]["zustand"].get(b, 2)))
	return technik >= 3


func erwartete_reklamationskosten() -> float:
	if not offenlegung and taeuschung_entdeckt():
		return float(kern.get("rueckabwicklung_kostenanteil_vom_preis", 0.18)) * preis
	return 0.0


## Der Bot: ein Vorgehen von Anfang bis Ende (verhandlungssim.Gespraech.spielen).
func spielen() -> Dictionary:
	var v := vorgehen
	var schwelle := int(lage["kunde"]["vertrauen_schwelle"])
	var untergrenze := float(lage["untergrenze_eur"])
	if v == "schnellverkauf":
		var anteil := float(kern["gespraechsstufen"]["schnellverkauf"]["ergebnis_anteil_der_spanne"])
		eingaben = 1
		runden = 1
		var ziel := untergrenze + maxf(0.0, float(lage["spanne_eur"])) * anteil
		if float(lage["spanne_eur"]) <= 0:
			return ergebnis(false, "spanne_negativ")
		preis = minf(float(lage["schildpreis_eur"]), ziel)
		nachlass = maxf(0.0, float(lage["schildpreis_eur"]) - preis)
		offen = offen.filter(func(e): return not katalog[e]["hart"])
		vertrauen = maxi(vertrauen, schwelle)
		return ergebnis(true, "schnellverkauf")
	if v == "blind_zustimmen":
		runden = 1
		einwaende_bearbeiten()
		var forderung := kundenforderung()
		if forderung < preis:
			nachlass += preis - forderung
			preis = forderung
		eingaben += 1
		if harte_offen():
			return ergebnis(false, "harter_einwand_offen")
		if vertrauen < schwelle:
			return ergebnis(false, "vertrauen_fehlt")
		if preis < untergrenze:
			return ergebnis(true, "abschluss_unter_untergrenze")
		return ergebnis(true, "abschluss")
	if v in ["lehrbuch", "meisterschaft"] and not (lage["kunde"]["typ"] in KernVerhandlungLage.B2B_TYPEN):
		bedarf()
		praesentation()
	if v == "delegiert":
		vertrauen = maxi(0, vertrauen - 1)
	var hoechstens_runden := 3 if v == "kurzgespraech" else 5
	while runden < hoechstens_runden:
		runden += 1
		if not einwaende_bearbeiten(v == "kurzgespraech"):
			return ergebnis(false, "harter_einwand_unbeantwortbar")
		if geduld <= 0:
			return ergebnis(false, "geduld_erschoepft")
		var ab := abschliessbar()
		if ab[0]:
			eingaben += 1
			schaetzen()
			zusatzgeschaeft()
			return ergebnis(true, "abschluss")
		var grund: String = ab[1]
		if grund == "vertrauen_fehlt":
			geduld -= 1
			if v in ["lehrbuch", "meisterschaft", "kurzgespraech", "delegiert", "nur_zugestaendnisse"] and freie_zugabe():
				continue
			return ergebnis(false, "vertrauen_fehlt")
		if grund == "preis_ueber_zahlungsbereitschaft":
			var angebot := kundenforderung()
			var kostenliste: Array = kern["geduld_kosten_je_runde"]
			geduld -= int(kostenliste[mini(runden - 1, kostenliste.size() - 1)])
			if geduld <= 0:
				return ergebnis(false, "geduld_erschoepft")
			if angebot < untergrenze:
				var gebrueckt := false
				if v in ["lehrbuch", "meisterschaft", "kurzgespraech", "delegiert", "nur_zugestaendnisse", "nur_belege"]:
					while freie_zugabe():
						if kundenforderung() >= untergrenze:
							gebrueckt = true
							break
				if gebrueckt:
					continue
				if v in ["blind_zustimmen", "nur_nachlass", "graubereich"]:
					nachlass += maxf(0.0, preis - angebot)
					preis = angebot
					continue
				return ergebnis(false, "bewusst_gehen_gelassen")
			var annehmen := true
			if v == "festpreis":
				annehmen = false
			elif v == "meisterschaft":
				annehmen = runden >= 2
			if annehmen:
				nachlass += maxf(0.0, preis - angebot)
				preis = angebot
				vertrauen = mini(10, vertrauen + 1)
				eingaben += 1
				continue
			vertrauen = maxi(0, vertrauen - 1)
			geduld -= 1
			if geduld < 3:
				return ergebnis(false, "kunde_abgesprungen")
			if runden >= 3:
				return ergebnis(false, "schmerzgrenze_erreicht")
		if geduld <= 0:
			return ergebnis(false, "geduld_erschoepft")
	var schluss := abschliessbar()
	if schluss[0]:
		eingaben += 1
		schaetzen()
		zusatzgeschaeft()
		return ergebnis(true, "abschluss")
	return ergebnis(false, schluss[1] if schluss[1] != "" else "runden_erschoepft")


func ergebnis(abschluss: bool, grund: String) -> Dictionary:
	var spanne := float(lage["spanne_eur"])
	var ausschoepfung := ((preis - float(lage["untergrenze_eur"])) / spanne) if spanne >= 300.0 else 0.0
	var abweichung := 0.0
	if abschluss and schaetzung > 0:
		abweichung = absf(schaetzung - zb_aktuell()) / maxf(1.0, zb_aktuell()) * 100.0
	return {"nummer": lage["nummer"], "kundentyp": lage["kunde"]["typ"], "vorgehen": vorgehen,
		"abschluss": abschluss, "grund": grund, "preis_eur": preis if abschluss else 0.0,
		"ausschoepfung": ausschoepfung if abschluss else 0.0,
		"nachlass_eur": nachlass if abschluss else 0.0,
		"zugestaendnis_aufwand_eur": zugestaendnis_aufwand, "zugestaendnis_wert_eur": zugestaendnis_wert,
		"zusatz_db_eur": zusatz_db if abschluss else 0.0,
		"deckungsbeitrag_eur": deckungsbeitrag() if abschluss else 0.0,
		"rohertrag_eur": rohertrag() if abschluss else 0.0,
		"runden": runden, "eingaben": eingaben, "mit_beleg": mit_beleg, "mit_zugestaendnis": mit_zugestaendnis,
		"mit_preis": mit_preis, "vorweggenommen": vorweggenommen, "geduld_rest": maxi(0, geduld),
		"vertrauen_ende": vertrauen, "offenlegung": offenlegung, "reklamationsrisiko": reklamationsrisiko,
		"erwartete_reklamationskosten_eur": erwartete_reklamationskosten() if abschluss else 0.0,
		"taeuschung_vorteil_eur": taeuschung_vorteil if abschluss else 0.0,
		"taeuschung_entdeckt": taeuschung_entdeckt() if abschluss else false,
		"schaetzung_eur": schaetzung, "schaetzabweichung_prozent": abweichung,
		"liegengelassen_eur": maxf(0.0, zb_aktuell() - preis) if abschluss else 0.0}
