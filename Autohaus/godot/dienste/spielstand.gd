class_name Spielstand
extends RefCounted
## Spielstaende auf der Platte (M2, ap_spielstand; Kapitel 04 Abschnitt 9). Kein Kern: hier darf
## FileAccess benutzt werden, der Kern liefert nur schnappschuss() und laedt aus_schnappschuss().
##
## Ablage je Platz:   <wurzel>/<platz>/gen-000041.json.zst   vollstaendiger Stand
##                                      AKTUELL               "gen-000041"
##                                      manifest.json         je Generation SHA-256, Groesse, Tag, Versionen
## Schreiben ohne Verlust: .tmp schreiben, zuruecklesen, SHA-256 vergleichen, mit dem echten Lader probeladen,
## erst dann umbenennen und AKTUELL ersetzen. Bricht der Rechner dazwischen ab, bleibt die alte Generation gueltig.
##
## Vorschlag (Claude): "spielstand_gespeichert" und "spiel_geladen" stehen im Manifest und im Laufprotokoll, NICHT
## im Spielprotokoll des Kerns - sonst aenderte schon das Speichern die Pruefsumme, und ein geladener Stand wiche vom
## durchgespielten ab ("Neuladen spielt nichts aus", 04 Abschnitt 7).

const FORMAT := "autohaus_spielstand"
const SCHEMA := 2
## Migrationen (AP42, Vorschlag Claude): je Schema-Schritt eine Funktion, die den Dateiinhalt eine Stufe hebt.
## 1 -> 2: Schalter, die das Spiel seit dem Speichern dazubekommen hat, werden eingeschaltet (ihr Zustand beginnt
## leer und wirkt erst ab jetzt). Was schon geschehen ist, bleibt unveraendert: das Protokoll und seine Pruefsumme.
## Der alte Stand liegt eingefroren unter tests/spielstaende/schema1.json und muss jede kuenftige Migration bestehen.
const WURZEL := "user://spielstaende"
const BEHALTEN_NEUESTE := 5
const BEHALTEN_MONATE := 3      ## je Spielmonat die letzte Generation, fuer so viele Monate
const SPIELTAGE_JE_MONAT := 28


static func _ordner(platz: String, wurzel: String) -> String:
	return wurzel.path_join(platz)


static func _name(generation: int) -> String:
	return "gen-%06d" % generation


static func _lies_json(pfad: String) -> Variant:
	if not FileAccess.file_exists(pfad):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(pfad))


static func manifest(platz: String, wurzel: String = WURZEL) -> Dictionary:
	var m: Variant = _lies_json(_ordner(platz, wurzel).path_join("manifest.json"))
	return m if m is Dictionary else {"generationen": {}}


static func aktuell(platz: String, wurzel: String = WURZEL) -> String:
	var pfad := _ordner(platz, wurzel).path_join("AKTUELL")
	return FileAccess.get_file_as_string(pfad).strip_edges() if FileAccess.file_exists(pfad) else ""


## Datei-Inhalt: Kopf, Schnappschuss ohne Protokoll, Protokoll getrennt (04 Abschnitt 9.2).
static func als_text(spiel: KernSpiel, platz: String, generation: int, daten_manifest: String = "") -> String:
	var schnapp := spiel.schnappschuss()
	var protokoll: Array = schnapp["ereignisse"]
	schnapp.erase("ereignisse")
	var kapitel := 0
	for k in spiel.kapitel:
		kapitel = maxi(kapitel, int(k))
	var datei := {"format": FORMAT, "schema": SCHEMA, "regelversion": str(spiel.modell.get("regelversion", "")),
		"migrationen": spiel.migrationen,
		"spielversion": str(ProjectSettings.get_setting("application/config/version", "0")),
		"daten_manifest": daten_manifest, "seed": spiel.seed, "erstellt_spieltag": spiel.spieltag(),
		"kopf": {"platz": platz, "generation": generation, "spieltag": spiel.spieltag(), "kasse_cent": spiel.kasse_cent,
			"kapitel": kapitel, "pruefsumme_protokoll": spiel.protokoll.pruefsumme()},
		"schnappschuss": schnapp, "protokoll": protokoll}
	return JSON.stringify(datei, "", true, true)


static func aus_text(text: String, modell: Dictionary, kanon_roh: Dictionary, quests: Dictionary,
		vd: Dictionary) -> Dictionary:
	var datei: Variant = JSON.parse_string(text)
	if not datei is Dictionary or datei.get("format", "") != FORMAT:
		return {"ok": false, "grund": "kein_spielstand"}
	if int(datei.get("schema", 0)) > SCHEMA:
		return {"ok": false, "grund": "neuere_version"}
	if str(datei.get("regelversion", "")) != str(modell.get("regelversion", "")):
		return {"ok": false, "grund": "andere_regelversion"}  # eine neue Regelversion braucht eine eigene Migration
	var schritte: Array = (datei.get("migrationen", []) as Array).duplicate(true)
	while int(datei.get("schema", 1)) < SCHEMA:
		var von := int(datei.get("schema", 1))
		var bericht := migriere(datei, von)
		bericht["von"] = von
		bericht["nach"] = von + 1
		schritte.append(bericht)
		datei["schema"] = von + 1
	var stand: Dictionary = datei["schnappschuss"]
	stand["ereignisse"] = datei["protokoll"]
	var spiel := KernSpiel.aus_schnappschuss(stand, modell, kanon_roh, quests, vd)
	spiel.migrationen = schritte
	if spiel.protokoll.pruefsumme() != str(datei["kopf"]["pruefsumme_protokoll"]):
		return {"ok": false, "grund": "protokoll_beschaedigt"}
	var verletzt := invarianten(spiel)
	if verletzt != "":
		return {"ok": false, "grund": "invariante_verletzt", "invariante": verletzt}
	return {"ok": true, "spiel": spiel, "kopf": datei["kopf"], "migriert": schritte.size() > (datei.get("migrationen", []) as Array).size()}


## Hebt den Dateiinhalt von Schema von auf von + 1 und berichtet, was geaendert wurde.
static func migriere(datei: Dictionary, von: int) -> Dictionary:
	if von == 1:
		var konfig: Dictionary = datei["schnappschuss"]["konfig"]
		var neu: Array = []
		for schalter in KernSpiel.SPIELMODUS:
			if KernSpiel.SPIELMODUS[schalter] is bool and KernSpiel.SPIELMODUS[schalter] and not konfig.has(schalter):
				konfig[schalter] = true
				neu.append(schalter)
		return {"eingeschaltet": neu}
	return {}


## Pruefungen nach dem Laden (04 Abschnitt 9): ein Stand, der eine davon verletzt, wird nicht gespielt.
## Rueckgabe: Name der verletzten Invariante oder "".
static func invarianten(spiel: KernSpiel) -> String:
	var ids := {}
	for liste in [spiel.bestand, spiel.verkauft]:
		for p in liste:
			if ids.has(p["id"]):
				return "fahrzeug_doppelt"
			ids[p["id"]] = true
	var hoechste := 0
	for fid in ids:
		if str(fid).begins_with("f"):
			hoechste = maxi(hoechste, str(fid).substr(1).to_int())
	if hoechste > int(spiel.zaehler.get("fahrzeug", 0)):
		return "zaehler_fahrzeug"
	var angebote := {}
	for a in spiel.angebote:
		if angebote.has(a["id"]):
			return "angebot_doppelt"
		angebote[a["id"]] = true
	for w in spiel.werkstatt:
		if spiel._suche(spiel.bestand, w["fahrzeug"]) == null and not str(w["fahrzeug"]).begins_with("c"):
			return "werkstatt_ohne_fahrzeug"
	if spiel.protokoll.ereignisse.size() > 0 and int(spiel.protokoll.ereignisse[-1]["markttag"]) > spiel.markttag:
		return "protokoll_aus_der_zukunft"
	return ""


static func _schreibe_komprimiert(pfad: String, text: String) -> bool:
	var f := FileAccess.open_compressed(pfad, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	return true


static func _lies_komprimiert(pfad: String) -> String:
	var f := FileAccess.open_compressed(pfad, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


static func _ersetze(von: String, nach: String) -> Error:
	if FileAccess.file_exists(nach):
		DirAccess.remove_absolute(nach)
	return DirAccess.rename_absolute(von, nach)


## Speichert eine neue Generation. Rueckgabe {ok, generation, pruefsumme} oder {ok: false, grund}.
static func speichern(spiel: KernSpiel, platz: String, modell: Dictionary, kanon_roh: Dictionary, quests: Dictionary,
		vd: Dictionary, wurzel: String = WURZEL, daten_manifest: String = "") -> Dictionary:
	var ordner := _ordner(platz, wurzel)
	DirAccess.make_dir_recursive_absolute(ordner)
	var m := manifest(platz, wurzel)
	var generation := int(m.get("letzte_generation", 0)) + 1
	var name := _name(generation)
	var text := als_text(spiel, platz, generation, daten_manifest)
	var soll := text.sha256_text()
	var tmp := ordner.path_join(name + ".json.zst.tmp")
	# 2. schreiben
	if not _schreibe_komprimiert(tmp, text):
		return {"ok": false, "grund": "schreiben_fehlgeschlagen"}
	# 3. zuruecklesen, Pruefsumme, probeladen mit dem echten Lader
	var zurueck := _lies_komprimiert(tmp)
	if zurueck.sha256_text() != soll:
		DirAccess.remove_absolute(tmp)
		return {"ok": false, "grund": "pruefsumme_nach_schreiben"}
	var probe := aus_text(zurueck, modell, kanon_roh, quests, vd)
	if not probe["ok"]:
		DirAccess.remove_absolute(tmp)
		return {"ok": false, "grund": "probeladen_" + str(probe["grund"])}
	# 4. umbenennen, dann AKTUELL ueber eine eigene .tmp-Datei ersetzen
	var ziel := ordner.path_join(name + ".json.zst")
	if _ersetze(tmp, ziel) != OK:
		return {"ok": false, "grund": "umbenennen_fehlgeschlagen"}
	# 5. Manifest fortschreiben (vor AKTUELL: AKTUELL zeigt nie auf eine Generation ohne Manifesteintrag)
	m["letzte_generation"] = generation
	m["generationen"][name] = {"sha256": soll, "groesse": text.length(), "tag": spiel.spieltag(),
		"regelversion": str(modell.get("regelversion", "")),
		"spielversion": str(ProjectSettings.get_setting("application/config/version", "0"))}
	var log: Array = m.get("laufprotokoll", [])
	log.append({"ereignis": "spielstand_gespeichert", "spielstand": platz, "tag": spiel.spieltag(), "pruefsumme": soll,
		"generation": generation})
	m["laufprotokoll"] = log.slice(maxi(0, log.size() - 50))
	_schreibe_atomar(ordner.path_join("manifest.json"), JSON.stringify(m, "  ", true))
	_schreibe_atomar(ordner.path_join("AKTUELL"), name)
	# 6. aufraeumen
	_raeume_auf(platz, wurzel)
	return {"ok": true, "generation": generation, "pruefsumme": soll}


static func _schreibe_atomar(pfad: String, text: String) -> void:
	var tmp := pfad + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	_ersetze(tmp, pfad)


## Behaelt die neuesten 5 Generationen und je Spielmonat die letzte fuer die juengsten 3 Monate (04 Abschnitt 9.3).
static func _raeume_auf(platz: String, wurzel: String) -> void:
	var ordner := _ordner(platz, wurzel)
	var m := manifest(platz, wurzel)
	var namen: Array = m["generationen"].keys()
	namen.sort()
	var behalten := {}
	for n in namen.slice(maxi(0, namen.size() - BEHALTEN_NEUESTE)):
		behalten[n] = true
	var letzte_je_monat := {}
	for n in namen:
		letzte_je_monat[(int(m["generationen"][n]["tag"]) - 1) / SPIELTAGE_JE_MONAT] = n
	var monate: Array = letzte_je_monat.keys()
	monate.sort()
	for mo in monate.slice(maxi(0, monate.size() - BEHALTEN_MONATE)):
		behalten[letzte_je_monat[mo]] = true
	var geaendert := false
	for n in namen:
		if not behalten.has(n):
			DirAccess.remove_absolute(ordner.path_join(n + ".json.zst"))
			m["generationen"].erase(n)
			geaendert = true
	if geaendert:
		_schreibe_atomar(ordner.path_join("manifest.json"), JSON.stringify(m, "  ", true))


## Laedt eine bestimmte Generation (oder die aktuelle). Passt die Pruefsumme nicht, wird NICHT still auf eine
## aeltere ausgewichen: Rueckgabe {ok: false, grund: "beschaedigt", ersatz: <aeltere Generation>} - die Oberflaeche
## fragt "Der letzte Stand ist beschaedigt. Stand von Tag 46 laden?" (04 Abschnitt 9.4).
static func laden(platz: String, modell: Dictionary, kanon_roh: Dictionary, quests: Dictionary, vd: Dictionary,
		wurzel: String = WURZEL, generation_name: String = "") -> Dictionary:
	var name := generation_name if generation_name != "" else aktuell(platz, wurzel)
	if name == "":
		return {"ok": false, "grund": "kein_spielstand"}
	var m := manifest(platz, wurzel)
	var eintrag: Dictionary = m["generationen"].get(name, {})
	var text := _lies_komprimiert(_ordner(platz, wurzel).path_join(name + ".json.zst"))
	if eintrag.is_empty() or text == "" or text.sha256_text() != str(eintrag["sha256"]):
		return {"ok": false, "grund": "beschaedigt", "generation": name, "ersatz": _aeltere(m, name)}
	var r := aus_text(text, modell, kanon_roh, quests, vd)
	if not r["ok"]:
		r["generation"] = name
		r["ersatz"] = _aeltere(m, name)
		return r
	r["generation"] = name
	var log: Array = m.get("laufprotokoll", [])
	log.append({"ereignis": "spiel_geladen", "spielstand": platz, "generation": name,
		"regelversion": str(modell.get("regelversion", "")), "migration_notwendig": bool(r.get("migriert", false))})
	m["laufprotokoll"] = log.slice(maxi(0, log.size() - 50))
	_schreibe_atomar(_ordner(platz, wurzel).path_join("manifest.json"), JSON.stringify(m, "  ", true))
	return r


static func _aeltere(m: Dictionary, name: String) -> String:
	var namen: Array = m["generationen"].keys()
	namen.sort()
	var vorher := ""
	for n in namen:
		if n < name:
			vorher = n
	return vorher


## Ueberblick fuer die Spielstandauswahl: Platz -> {generation, tag, kasse_cent, kapitel}.
static func plaetze(wurzel: String = WURZEL) -> Dictionary:
	var aus := {}
	var d := DirAccess.open(wurzel)
	if d == null:
		return aus
	for platz in d.get_directories():
		var name := aktuell(platz, wurzel)
		if name == "":
			continue
		var e: Dictionary = manifest(platz, wurzel)["generationen"].get(name, {})
		aus[platz] = {"generation": name, "tag": int(e.get("tag", 0))}
	return aus
