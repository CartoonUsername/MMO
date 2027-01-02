extends Testfall
## Region Grauthal (F2/F3): Fahrzeugmodell, Fahrparameter aus dem Zustand, Geometrie der Weltkarte.

var typen: Dictionary
var karte: Dictionary


func _init() -> void:
	typen = lade_json("res://daten/fahrzeuge_graubox.json")["typen"]
	karte = lade_json("res://daten/kern/weltkarte.json")


func test_glaettung_bleibt_in_form() -> void:
	var roh := Karosserie.profil_aus_massen(typen["mittelklasse"], "limousine")
	var weich := FahrzeugModell.glaetten(roh)
	pruefe_gleich(weich.size(), FahrzeugModell.STUETZSTELLEN)
	pruefe_nahe(float(weich[0]["z"]), -0.5, 1e-6, "Front")
	pruefe_nahe(float(weich[-1]["z"]), 0.5, 1e-6, "Heck")
	for i in weich.size():
		pruefe_wahr(float(weich[i]["oben"]) > float(weich[i]["unten"]), "oben ueber unten bei %d" % i)
		if i > 0:
			pruefe_wahr(float(weich[i]["z"]) > float(weich[i - 1]["z"]), "z steigt bei %d" % i)


func test_jeder_typ_ergibt_ein_modell() -> void:
	for t in typen:
		var m := FahrzeugModell.baue(typen[t], Color.RED, {}, "", true)
		pruefe_wahr(m.get_node_or_null("Karosserie") != null, "Karosserie " + t)
		pruefe_wahr(m.get_node_or_null("Fenster") != null, "Fenster " + t)
		pruefe_gleich(m.get_children().filter(func(k): return k.name.begins_with("Rad_")).size(), 4, "vier Raeder " + t)
		m.free()


func test_maengel_wirken_auf_die_fahrt() -> void:
	var gut := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {"bremsen": 2, "motor": 2, "reifen": 2}, "gut")
	var schlecht := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {"bremsen": 4, "motor": 5, "reifen": 5, "fahrwerk": 4}, "schlecht")
	pruefe_nahe(schlecht.max_bremse / gut.max_bremse, 0.45, 1e-6, "Bremsen Stufe 4")
	pruefe_nahe(schlecht.max_kraft / gut.max_kraft, 0.4, 1e-6, "Motor Stufe 5")
	var rad_gut: VehicleWheel3D = gut.get_children().filter(func(k): return k is VehicleWheel3D)[0]
	var rad_schlecht: VehicleWheel3D = schlecht.get_children().filter(func(k): return k is VehicleWheel3D)[0]
	pruefe_nahe(rad_schlecht.wheel_friction_slip / rad_gut.wheel_friction_slip, 0.5, 1e-6, "Reifen Stufe 5")
	pruefe_wahr(rad_schlecht.suspension_stiffness < rad_gut.suspension_stiffness, "Fahrwerk weicher")
	pruefe_gleich(gut.get_children().filter(func(k): return k is VehicleWheel3D).size(), 4)
	pruefe_nahe(gut.mass, float(typen["kompaktklasse"]["leergewicht_kg"]), 1e-6, "Masse aus dem Katalog")
	gut.free()
	schlecht.free()


func test_punkt_auf_linie() -> void:
	var r := WeltBauer.punkt_auf_linie([[0, 0], [10, 0], [10, 10]], 0.75)
	pruefe_wahr((r[0] as Vector2).is_equal_approx(Vector2(10, 5)), "drei Viertel der Strecke")
	pruefe_wahr((r[1] as Vector2).is_equal_approx(Vector2(0, 1)), "Richtung nach Sueden")
	pruefe_nahe(WeltBauer.abstand_zur_linie(Vector2(5, 3), [[0, 0], [10, 0]]), 3.0, 1e-6)
	pruefe_wahr(WeltBauer.im_polygon(Vector2(1, 1), [[0, 0], [2, 0], [2, 2], [0, 2]]))


func test_karte_hat_alle_orte() -> void:
	var welt: Dictionary = lade_json("res://daten/kern/welt.json")
	pruefe_gleich(karte["orte"].size(), welt["orte"].size(), "32 Orte")


# ------------------------------------------------------------------ Verkehr (Inhaberwunsch 2026-11-30)
func test_strassennetz_zusammenhaengend_mit_kreuzungen() -> void:
	var netz := Strassennetz.aus_karte(karte)
	pruefe_wahr(netz.knoten.size() > 30, "Knoten: %d" % netz.knoten.size())
	pruefe_gleich(netz.erreichbar_von(0), netz.knoten.size(), "jeder Knoten erreichbar")
	var mitte := -1
	for i in netz.knoten.size():
		if (netz.knoten[i] as Vector2).distance_to(Vector2(0, 0)) < 1.0:
			mitte = i
	pruefe_wahr(mitte >= 0, "Kreuzung an der Dornebruecke (0, 0)")
	pruefe_gleich(netz.grad(mitte), 4, "Bruecke, Muehlentor nach Nord und Sued, Ratsbogen")
	pruefe_wahr(netz.kanten.all(func(k): return k["strasse"] != "hohlweg_schartenhof"), "Feldweg ohne Verkehr")
	# Rechtsverkehr: nach Norden fahrend (-z) liegt die Spur oestlich (+x) der Mittellinie
	var e := -1
	for i in netz.kanten.size():
		if netz.kanten[i]["strasse"] == "muehlentor" and (netz.kanten[i]["richtung"] as Vector2).y < -0.9:
			e = i
	pruefe_wahr(e >= 0 and netz.spurpunkt(e, 5.0).x > 0.0, "rechte Spur")


func test_verkehr_faehrt_spurtreu_und_ohne_zusammenstoss() -> void:
	var sim := VerkehrSim.new(Strassennetz.aus_karte(karte), 7)
	sim.verteile(34)
	pruefe_gleich(sim.autos.size(), 34)
	var dt := 1.0 / 30.0
	var spur_summe := 0.0
	var proben := 0
	var zu_nah := 0
	var weg := 0.0
	for schritt in 30 * 120:
		sim.schritt(dt)
		if schritt % 15 != 0:
			continue
		for i in sim.autos.size():
			spur_summe += sim.spurfehler(i)
			proben += 1
			weg += float(sim.autos[i]["v"]) * dt * 15.0
			for j in range(i + 1, sim.autos.size()):
				if (sim.autos[i]["pos"] as Vector2).distance_to(sim.autos[j]["pos"]) < 2.0:
					zu_nah += 1
	var mittel_spur := spur_summe / proben
	var mittel_tempo := weg / (sim.autos.size() * 120.0)
	print("    Verkehr: Spurfehler %.2f m, Tempo %.1f m/s, zu nah %d" % [mittel_spur, mittel_tempo, zu_nah])
	pruefe_wahr(mittel_spur < 0.05, "spurtreu: %.2f m" % mittel_spur)
	pruefe_wahr(mittel_tempo > 4.0, "Verkehr fliesst: %.1f m/s" % mittel_tempo)
	pruefe_gleich(zu_nah, 0, "keine zwei Autos ineinander")


func test_verkehr_haelt_vor_dem_spielerauto() -> void:
	var netz := Strassennetz.aus_karte(karte)
	var sim := VerkehrSim.new(netz, 3)
	var e := -1
	for i in netz.kanten.size():
		if netz.kanten[i]["strasse"] == "verbindung_landstrasse_lindhafen" and float(netz.kanten[i]["laenge"]) > 300.0:
			e = i
			break
	pruefe_wahr(e >= 0, "lange Landstrassenkante")
	sim.autos.append({"pos": netz.spurpunkt(e, 10.0), "richtung": netz.kanten[e]["richtung"], "v": 15.0, "route": [e],
		"s": 10.0, "halte": -1, "wartet": 0.0, "fragt": -1, "wende": -1.0})
	sim._route_auffuellen(sim.autos[0])
	var hindernis := netz.spurpunkt(e, 120.0)
	for i in 30 * 30:
		sim.schritt(1.0 / 30.0, [[hindernis, -(netz.kanten[e]["richtung"] as Vector2)]])
	var abstand := (sim.autos[0]["pos"] as Vector2).distance_to(hindernis)
	pruefe_wahr(float(sim.autos[0]["v"]) < 0.2, "steht")
	pruefe_wahr(abstand > 4.6 and abstand < 12.0, "haelt Abstand: %.1f m" % abstand)


func test_ampel_haelt_bei_rot() -> void:
	var netz := Strassennetz.aus_karte(karte)
	var sim := VerkehrSim.new(netz, 5)
	pruefe_wahr(sim.ampeln.size() >= 2, "Ampeln an breiten Kreuzungen: %d" % sim.ampeln.size())
	# eine Zufahrt mit Ampel suchen, die mindestens 60 m lang ist
	var e := -1
	for i in netz.kanten.size():
		if sim.ampeln.has(netz.kanten[i]["nach"]) and float(netz.kanten[i]["laenge"]) > 60.0:
			e = i
			break
	pruefe_wahr(e >= 0, "Zufahrt zu einer Ampel")
	var knoten: int = netz.kanten[e]["nach"]
	# Uhr so stellen, dass die Zufahrt gerade rot hat und lange rot bleibt
	var takt := VerkehrSim.AMPEL_GRUEN_S + VerkehrSim.AMPEL_ALLE_ROT_S
	sim.zeit = 0.0 if sim.ampel_rot(knoten, e) else takt
	pruefe_wahr(sim.ampel_rot(knoten, e), "rot")
	var start := float(netz.kanten[e]["laenge"]) - 45.0
	sim.autos.append({"pos": netz.spurpunkt(e, start), "richtung": netz.kanten[e]["richtung"], "v": 8.0, "route": [e],
		"s": start, "halte": -1, "wartet": 0.0, "fragt": -1, "wende": -1.0})
	sim._route_auffuellen(sim.autos[0])
	for i in 30 * 15:
		sim.schritt(1.0 / 30.0)
	var rest := float(netz.kanten[e]["laenge"]) - float(sim.autos[0]["s"])
	pruefe_gleich(int(sim.autos[0]["route"][0]), e, "noch vor der Kreuzung")
	pruefe_wahr(float(sim.autos[0]["v"]) < 0.2, "steht an der Ampel")
	pruefe_wahr(rest > 6.0 and rest < 12.0, "an der Haltelinie: %.1f m" % rest)
	pruefe_wahr(bool(sim.autos[0]["bremst"]), "Bremslicht an")
	# bei Gruen faehrt es los
	for i in 30 * 30:
		sim.schritt(1.0 / 30.0)
	pruefe_wahr(int(sim.autos[0]["route"][0]) != e, "faehrt bei Gruen weiter")


## AP86: Die Anzeige folgt der Regel (rot genau dann, wenn ampel_rot), mit Gelb am Ende von Gruen und Rot-Gelb davor.
func test_ampel_anzeige_mit_gelb() -> void:
	var netz := Strassennetz.aus_karte(karte)
	var sim := VerkehrSim.new(netz, 5)
	var e := -1
	for i in netz.kanten.size():
		if sim.ampeln.has(netz.kanten[i]["nach"]):
			e = i
			break
	pruefe_wahr(e >= 0, "Zufahrt zu einer Ampel")
	var knoten: int = netz.kanten[e]["nach"]
	var gesehen := {}
	var zyklus := VerkehrSim.AMPEL_GRUEN_S + VerkehrSim.AMPEL_ALLE_ROT_S
	var schritte := int(zyklus * 2.0 * 10.0)
	for i in schritte:
		sim.zeit = i * 0.1
		var z := sim.ampel_anzeige(knoten, e)
		gesehen[z] = true
		pruefe_gleich(z >= 2, sim.ampel_rot(knoten, e), "rot passt zur Regel bei %.1f s" % sim.zeit)
	for z in [0, 1, 2, 3]:
		pruefe_wahr(gesehen.has(z), "Anzeige %d kommt vor" % z)


func test_kein_ampel_am_kreisel() -> void:
	var sim := VerkehrSim.new(Strassennetz.aus_karte(karte), 5)
	var vorher := sim.ampeln.size()
	Verkehr.kreisel_ohne_ampel(sim, karte["verkehr"]["kreisel"])
	pruefe_gleich(sim.ampeln.size(), vorher - 1, "genau eine Ampel weniger")
	for k in sim.ampeln:
		pruefe_wahr((sim.netz.knoten[k] as Vector2).distance_to(Vector2(90, 0)) > 1.0, "keine Ampel am Minikreisel")


## AP96: Schlagloecher werden ueber ein 8-m-Raster gefunden, auch ueber Zellgrenzen, und nur innerhalb ihres Radius.
func test_schlagloecher_finden() -> void:
	var b := WeltBauer.new()
	b.schlagloch_eintragen(Vector2(7.9, 0.0), 0.6, 1.0)
	b.schlagloch_eintragen(Vector2(100.0, 50.0), 0.5, 0.6)
	pruefe_gleich(b.schlagloecher_bei(Vector2(8.3, 0.1)).size(), 1, "ueber die Zellgrenze gefunden")
	pruefe_gleich(b.schlagloecher_bei(Vector2(9.0, 0.0)).size(), 0, "ausserhalb des Radius")
	pruefe_gleich(b.schlagloecher_bei(Vector2(100.2, 50.1)), [1], "zweites Loch")
	b.free()


## AP102: Glocke, Moewe und Grillen werden selbst erzeugt; Grillen schleifen, Glocke und Moewe nicht.
func test_klaenge_werden_erzeugt() -> void:
	var glocke := Klangwelt.glocke_welle(330.0)
	pruefe_wahr(glocke.data.size() > Klangwelt.RATE * 2 * 4, "Glocke ueber 4 s")
	pruefe_gleich(glocke.loop_mode, AudioStreamWAV.LOOP_DISABLED, "Glocke ohne Schleife")
	pruefe_wahr(Klangwelt.moewe_welle(1).data.size() > 0, "Moewe")
	pruefe_gleich(Klangwelt.grillen_welle().loop_mode, AudioStreamWAV.LOOP_FORWARD, "Grillen schleifen")


func test_verkehr_mit_ampeln_ohne_stau() -> void:
	var sim := VerkehrSim.new(Strassennetz.aus_karte(karte), 9)
	sim.verteile(40)
	var dt := 1.0 / 30.0
	var zu_nah := 0
	var weg := 0.0
	var lange_steher := 0
	var stand: Array = []
	stand.resize(sim.autos.size())
	stand.fill(0.0)
	for schritt in 30 * 600:
		sim.schritt(dt)
		for i in sim.autos.size():
			weg += float(sim.autos[i]["v"]) * dt
			stand[i] = float(stand[i]) + dt if float(sim.autos[i]["v"]) < 0.1 else 0.0
			if float(stand[i]) > 120.0:
				lange_steher += 1
				stand[i] = 0.0
		if schritt % 15 == 0:
			for i in sim.autos.size():
				for j in range(i + 1, sim.autos.size()):
					if (sim.autos[i]["pos"] as Vector2).distance_to(sim.autos[j]["pos"]) < 2.0:
						zu_nah += 1
	var tempo := weg / (sim.autos.size() * 600.0)
	print("    Verkehr mit Ampeln (10 min): Tempo %.1f m/s, zu nah %d, ueber 2 min stehend %d" % [tempo, zu_nah, lange_steher])
	pruefe_gleich(zu_nah, 0, "keine zwei Autos ineinander")
	pruefe_gleich(lange_steher, 0, "kein Stau ueber 2 Minuten")
	pruefe_wahr(tempo > 3.5, "Verkehr fliesst: %.1f m/s" % tempo)


func test_rempler_haelt_den_wagen_an() -> void:
	var sim := VerkehrSim.new(Strassennetz.aus_karte(karte), 4)
	sim.verteile(5)
	sim.autos[0]["v"] = 10.0
	pruefe_wahr(sim.rempler(0, 6.0), "Rempler zaehlt")
	pruefe_wahr(not sim.rempler(0, 6.0), "nicht doppelt")
	sim.schritt(1.0)
	pruefe_gleich(float(sim.autos[0]["v"]), 0.0, "steht")
	pruefe_wahr(sim.warnblinker(0), "Warnblinker an")
	for i in 10:
		sim.schritt(1.0)
	pruefe_wahr(not sim.warnblinker(0), "faehrt wieder")


func test_verkehr_bleibt_um_das_spielerauto() -> void:
	var sim := VerkehrSim.new(Strassennetz.aus_karte(karte), 11)
	var hof := Vector2(-660, 0)
	sim.verteile(40, hof, 40.0, 450.0)
	pruefe_gleich(sim.autos.size(), 40, "40 Autos um den Hof")
	pruefe_wahr(sim.autos.all(func(a): return (a["pos"] as Vector2).distance_to(hof) <= 450.0), "alle im Umkreis")
	# Der Spieler ist in der Stadtmitte: alle Autos tauchen dort im Umkreis wieder auf
	var mitte := Vector2(0, -200)
	var versetzt := sim.halte_im_umkreis(mitte, 450.0)
	pruefe_wahr(versetzt >= 15, "versetzt: %d" % versetzt)  # die uebrigen liegen schon im neuen Umkreis
	var drin := sim.autos.filter(func(a): return (a["pos"] as Vector2).distance_to(mitte) <= 510.0).size()
	pruefe_gleich(drin, 40, "alle im neuen Umkreis")
	for i in 30 * 30:
		sim.schritt(1.0 / 30.0)
	for i in sim.autos.size():
		for j in range(i + 1, sim.autos.size()):
			pruefe_wahr((sim.autos[i]["pos"] as Vector2).distance_to(sim.autos[j]["pos"]) > 2.0, "kein Zusammenstoss %d/%d" % [i, j])


# ------------------------------------------------------------------ Probefahrt als Pruefstufe (2026-11-30)
func test_probefahrt_liste_prueft_was_gefahren_wird() -> void:
	var l := ProbefahrtListe.new()
	pruefe_gleich(l.erledigt_fuer_kern(), [], "nur der Kaltstart")
	pruefe_wahr(l.erledigt.has("elektrik"))
	var dt := 1.0 / 60.0
	# anfahren aus dem Stand bis 55 km/h mit Gas: Getriebe
	for i in 60 * 7:
		l.schritt(dt, minf(55.0, i * dt * 12.0), 1.0, 0.0, 0.0)
	pruefe_wahr(l.erledigt.has("getriebe"), "Getriebe")
	pruefe_wahr(l.erledigt.has("motor"), "Motor: Vollgas ueber 30 km/h laenger als 4 s")
	pruefe_wahr(not l.erledigt.has("fahrwerk"), "noch nicht ueber 60")
	# geradeaus mit 70, aber mit Lenken: zaehlt nicht
	for i in 60 * 8:
		l.schritt(dt, 70.0, 0.5, 0.0, 0.6)
	pruefe_wahr(not l.erledigt.has("fahrwerk"), "Kurvenfahrt ist kein Fahrwerkstest")
	for i in 60 * 7:
		l.schritt(dt, 70.0, 0.5, 0.0, 0.0)
	pruefe_wahr(l.erledigt.has("fahrwerk"), "Fahrwerk")
	# sanftes Bremsen zaehlt nicht, Vollbremsung aus 70 schon
	for i in 60 * 2:
		l.schritt(dt, 70.0, 0.0, 0.4, 0.0)
	pruefe_wahr(not l.erledigt.has("bremsen"), "sanft gebremst")
	for i in 60:
		l.schritt(dt, 70.0 - i, 0.0, 1.0, 0.0)
	pruefe_wahr(l.erledigt.has("bremsen"), "Vollbremsung")
	pruefe_gleich(l.erledigt_fuer_kern(), ["getriebe", "motor", "bremsen", "fahrwerk"])
	pruefe_wahr(l.zaehlt(), "Strecke: %d m" % int(l.strecke_m))
	var kurz := ProbefahrtListe.new()
	kurz.schritt(1.0, 36.0, 1.0, 0.0, 0.0)
	pruefe_wahr(not kurz.zaehlt(), "10 Meter zaehlen nicht")


func test_probefahrt_auftrag_uebergabe() -> void:
	ProbefahrtAuftrag.starte("a7", {"segment": "kompaktklasse"}, "Testwagen")
	pruefe_wahr(ProbefahrtAuftrag.laeuft())
	var l := ProbefahrtListe.new()
	l.strecke_m = 120.0
	ProbefahrtAuftrag.beende(l)
	pruefe_wahr(ProbefahrtAuftrag.wartet_auf_kern())
	pruefe_gleich(ProbefahrtAuftrag.ergebnis, null, "zu kurz: nichts geprueft")
	ProbefahrtAuftrag.starte("a7", {}, "")
	l.strecke_m = 800.0
	l.erledigt["bremsen"] = true
	ProbefahrtAuftrag.beende(l)
	pruefe_gleich(ProbefahrtAuftrag.ergebnis, ["bremsen"])
	ProbefahrtAuftrag.leeren()
	pruefe_wahr(not ProbefahrtAuftrag.wartet_auf_kern() and not ProbefahrtAuftrag.laeuft())


func test_szenenskripte_laden() -> void:
	# Die Szenen laufen im Testlaeufer nicht; so faellt wenigstens ein Syntaxfehler auf.
	for pfad in ["res://szenen/welt.gd", "res://szenen/spiel.gd", "res://skripte/boerse_fenster.gd",
			"res://szenen/hauptmenue.gd", "res://skripte/pause_fenster.gd", "res://skripte/einstellungen_fenster.gd",
			"res://skripte/abend_fenster.gd", "res://szenen/charakter.gd", "res://skripte/drehbuch_fenster.gd"]:
		var s: GDScript = load(pfad)
		pruefe_wahr(s != null and s.can_instantiate(), pfad)


# ------------------------------------------------------------------ Einstieg und Einstellungen (M2)
func test_einstieg_folgt_dem_protokoll() -> void:
	pruefe_gleich(Einstieg.stand([])["schritt"]["id"], "greta", "Anfang")
	var e: Array = [{"id": "szene_gespielt", "parameter": {}}]
	pruefe_gleich(Einstieg.stand(e)["schritt"]["id"], "geerbte")
	e.append({"id": "sichtpruefung_durchgefuehrt", "parameter": {"fahrzeug": "a3"}})
	pruefe_gleich(Einstieg.stand(e)["schritt"]["id"], "geerbte", "ein Angebot zaehlt nicht als geerbter Wagen")
	e.append({"id": "sichtpruefung_durchgefuehrt", "parameter": {"fahrzeug": "f1"}})
	pruefe_gleich(Einstieg.stand(e)["schritt"]["id"], "auszeichnen")
	pruefe_gleich(Einstieg.stand(e)["erledigt"], 3, "greta, geerbte und angebot (in beliebiger Reihenfolge)")
	for eid in ["fahrzeug_inseriert", "fahrzeug_gekauft", "tag_abgeschlossen", "verhandlung_geschlossen", "hu_vorgefuehrt"]:
		e.append({"id": eid, "parameter": {}})
	pruefe_wahr(Einstieg.stand(e)["schritt"].is_empty(), "alles erledigt")
	pruefe_gleich(Einstieg.stand(e)["erledigt"], Einstieg.SCHRITTE.size())


func test_einstellungen_speichern_und_laden() -> void:
	var pfad := "user://test_einstellungen.cfg"
	pruefe_gleich(Einstellungen.lade(pfad + ".fehlt")["sprache"], "de", "Vorgabe ohne Datei")
	Einstellungen.setze("lautstaerke", 0.3, pfad)
	Einstellungen.setze("einstieg_uebersprungen", true, pfad)
	var w := Einstellungen.lade(pfad)
	pruefe_nahe(float(w["lautstaerke"]), 0.3, 1e-6)
	pruefe_wahr(w["einstieg_uebersprungen"])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))


func test_grafik_vorgabe_ultra_und_alte_datei() -> void:
	# AP159 (V78): ohne Datei Ultra; eine alte Datei mit "hoch" (ungefragt gespeichert) wird Ultra, eine neue Wahl bleibt.
	var pfad := "user://test_grafikstufe.cfg"
	pruefe_gleich(Einstellungen.lade(pfad + ".fehlt")["grafik"], "ultra", "Vorgabe ohne Datei")
	for alt in [["hoch", "ultra"], ["niedrig", "niedrig"]]:
		var cfg := ConfigFile.new()
		cfg.set_value("spieler", "grafik", alt[0])
		cfg.save(pfad)
		pruefe_gleich(Einstellungen.lade(pfad)["grafik"], alt[1], "alte Datei mit " + alt[0])
	Einstellungen.setze("grafik", "hoch", pfad)
	pruefe_gleich(Einstellungen.lade(pfad)["grafik"], "hoch", "gewaehlt bleibt")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pfad))


func _katalogmodell(katalog: Dictionary, id: String) -> Dictionary:
	for m in katalog["modelle"]:
		if m["id"] == id:
			return m
	return {}


func test_bauplaene_aller_modelle() -> void:
	# AP113: jedes Katalogmodell ergibt ein vollstaendiges Modell in seinen eigenen Massen.
	var formen: Dictionary = lade_json("res://daten/kern/fahrzeug_formen.json")
	var katalog: Dictionary = lade_json("res://daten/kern/fahrzeuge.json")
	var plaene := FahrzeugFormen.alle(formen, katalog, typen)
	pruefe_gleich(plaene.size(), (katalog["modelle"] as Array).size(), "ein Bauplan je Modell")
	var bauformen := {}
	for t: Dictionary in plaene:
		var m := FahrzeugModell.baue(t, Color.RED, {}, "", true)
		pruefe_wahr(m.get_node_or_null("Karosserie") != null and m.get_node_or_null("Fenster") != null, "Karosserie und Fenster " + t["modell"])
		pruefe_gleich(m.get_children().filter(func(k): return k.name.begins_with("Rad_")).size(), 4, "vier Raeder " + t["modell"])
		var aabb := (m.get_node("Karosserie") as MeshInstance3D).get_aabb()
		pruefe_nahe(aabb.size.z, float(t["laenge"]), 0.01, "Laenge " + t["modell"])
		pruefe_wahr(aabb.size.y < float(t["hoehe_unterbau"]) + 0.05, "Unterbau unter der Schulter " + t["modell"])
		bauformen[t["bauform"]] = true
		m.free()
	for bf in ["schraegheck", "limousine", "kombi", "suv", "coupe", "cabrio", "kastenwagen", "pritsche", "hochdach", "gelaende", "pickup"]:
		pruefe_wahr(bauformen.has(bf), "Bauform im Katalog: " + bf)
	for bf in bauformen:
		pruefe_wahr(FahrzeugModell.FORMEN.has(bf), "Bauform hat Formwerte: " + str(bf))
	for tid in typen:
		pruefe_wahr(FahrzeugModell.FORMEN.has(str(typen[tid]["bauform"])), "Grundtyp mit Formwerten: " + str(tid))


func test_pickup_mit_haube() -> void:
	# AP115: Der Pick-up uebernimmt die Darstellung seines Grundtyps (Haube, Doppelkabine, Ladeflaeche), der
	# Pritschenwagen mit derselben Kanon-Karosserie bleibt Frontlenker.
	var formen: Dictionary = lade_json("res://daten/kern/fahrzeug_formen.json")
	var katalog: Dictionary = lade_json("res://daten/kern/fahrzeuge.json")
	var schurf := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "berghauer_schurf"))
	var urwang := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "berghauer_urwang"))
	var tessmar := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "vorlander_tessmar"))
	pruefe_gleich([schurf["bauform"], urwang["bauform"], tessmar["bauform"]], ["pickup", "pritsche", "hochdach"], "Bauform je Grundtyp")
	var m_schurf := FahrzeugModell.baue(schurf, Color.RED, {}, "", false)
	var m_urwang := FahrzeugModell.baue(urwang, Color.RED, {}, "", false)
	var k_schurf := (m_schurf.get_node("Kabine") as MeshInstance3D).get_aabb()
	var k_urwang := (m_urwang.get_node("Kabine") as MeshInstance3D).get_aabb()
	var vorn := -float(schurf["laenge"]) * 0.5
	pruefe_wahr(k_schurf.position.z > vorn + 1.0, "Haube vor der Kabine: Kabine beginnt bei %.2f" % k_schurf.position.z)
	pruefe_wahr(k_urwang.position.z < -float(urwang["laenge"]) * 0.5 + 0.8, "Pritschenwagen bleibt Frontlenker")
	pruefe_wahr(k_schurf.size.z > 1.8, "Doppelkabine %.2f m" % k_schurf.size.z)
	pruefe_wahr(k_schurf.end.z < float(schurf["laenge"]) * 0.5 - 1.2, "Ladeflaeche hinter der Kabine")
	m_schurf.free()
	m_urwang.free()


func test_bauplan_wie_der_pruefer() -> void:
	# AP113: dieselbe Rechnung wie tools/validate_fahrzeug_formen.py (Reihenfolge Epoche < Marke < Marke je Epoche < Modell)
	var formen: Dictionary = lade_json("res://daten/kern/fahrzeug_formen.json")
	var katalog: Dictionary = lade_json("res://daten/kern/fahrzeuge.json")
	var legat := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "valtor_legat"))
	pruefe_gleich(legat["form"]["epoche"], "klassisch")
	pruefe_gleich(legat["form"]["licht"], "doppelrund", "Modell vor Epoche")
	pruefe_gleich(legat["form"]["felge"], "speiche", "Marke je Epoche vor Marke")
	pruefe_gleich(legat["form"]["stoss"], "chrom", "Epoche")
	pruefe_gleich(legat["form"]["extras"], ["zierleiste"], "Anbauten ohne Doppel")
	var kurant := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "vorlander_kurant"))
	pruefe_nahe(float(kurant["laenge"]), float(typen["kleinwagen"]["laenge"]) * 0.94, 1e-9, "Laenge mal Faktor")
	pruefe_nahe(float(kurant["radstand"]), float(typen["kleinwagen"]["radstand"]) * 0.94, 1e-9, "Radstand folgt Laenge")
	pruefe_gleich(FahrzeugModell.felgenstil(kurant), "stahl", "Felge aus dem Bauplan")
	var brondt := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "vorlander_brondt"))
	pruefe_gleich([brondt["basis"], brondt["bauform"]], ["kompaktklasse", "hochdach"], "eigener Grundtyp")
	pruefe_nahe(float(brondt["hoehe_unterbau"]), float(typen["kompaktklasse"]["hoehe_unterbau"]) * 1.05, 1e-9, "Unterbau mit eigenem Faktor")
	var hof := FahrzeugFormen.bauplan_aus(formen, typen, "nuvolt", "kompaktklasse", 2021)
	pruefe_gleich([hof["form"]["grill"], hof["form"]["epoche"]], ["geschlossen", "heute"], "Markengesicht ohne Katalogmodell")


func test_bauplan_teile_am_modell() -> void:
	# AP113: Teile aus dem Bauplan stehen wirklich am Auto (Ladeflaeche, Reserverad, Spoiler, Lichtband).
	var formen: Dictionary = lade_json("res://daten/kern/fahrzeug_formen.json")
	var katalog: Dictionary = lade_json("res://daten/kern/fahrzeuge.json")
	var urwang := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "berghauer_urwang"))
	var trutz := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "berghauer_trutz"))
	var zendar := FahrzeugFormen.bauplan(formen, typen, _katalogmodell(katalog, "torrek_zendar"))
	var grund: Dictionary = typen["sportwagen_coupe"]
	var m_urwang := FahrzeugModell.baue(urwang, Color.RED, {}, "", false)
	var m_trutz := FahrzeugModell.baue(trutz, Color.RED, {}, "", false)
	var m_zendar := FahrzeugModell.baue(zendar, Color.RED, {}, "", false)
	var m_grund := FahrzeugModell.baue(grund, Color.RED, {}, "", false)
	# Pritsche: die Kabine endet weit vor dem Heck
	var kabine := (m_urwang.get_node("Kabine") as MeshInstance3D).get_aabb()
	pruefe_wahr(kabine.end.z < float(urwang["laenge"]) * 0.5 - 1.5, "Kabine der Pritsche endet bei %.2f" % kabine.end.z)
	# Gelaendewagen: Reserverad hinter dem Heck
	var hinten := m_trutz.get_children().filter(func(k): return k is Node3D and (k as Node3D).position.z > float(trutz["laenge"]) * 0.5 + 0.05)
	pruefe_wahr(hinten.size() >= 2, "Reserverad am Heck")
	# Heckfluegel: ein Teil ragt ueber den Kofferraum, beim Grundtyp nicht
	var hoch := func(m: Node3D, t: Dictionary) -> int:
		return m.get_children().filter(func(k): return k is MeshInstance3D and (k as Node3D).position.z > float(t["laenge"]) * 0.3 \
			and (k as Node3D).position.y > float(t["hoehe_unterbau"]) + 0.15 and k.name != "Kabine" and not k.name.begins_with("Fenster")).size()
	pruefe_wahr(hoch.call(m_zendar, zendar) >= 1, "Heckfluegel am Zendar")
	pruefe_gleich(hoch.call(m_grund, grund), 0, "kein Fluegel am Grundtyp")
	# Verschiedene Modelle derselben Gruppe haben verschiedene Teile
	pruefe_wahr(m_zendar.get_child_count() != m_grund.get_child_count(), "Zendar und Grundtyp verschieden")
	for m in [m_urwang, m_trutz, m_zendar, m_grund]:
		m.free()


func test_backen_spart_flaechen_und_teilt_materialien() -> void:
	var a := FahrzeugModell.baue(typen["kompaktklasse"], Color.RED, {}, "", true)
	var b := FahrzeugModell.baue(typen["mittelklasse"], Color.RED, {}, "", true)
	var vorher := FahrzeugModell.flaechen(a)
	FahrzeugModell.backe(a)
	FahrzeugModell.backe(b)
	var nachher := FahrzeugModell.flaechen(a)
	pruefe_wahr(nachher * 2 < vorher, "Flaechen: %d statt %d" % [nachher, vorher])
	pruefe_gleich(a.get_children().filter(func(k): return k.name.begins_with("Rad_")).size(), 4, "Raeder bleiben drehbar")
	var ma: Mesh = a.get_node("Gebacken").mesh
	var mb: Mesh = b.get_node("Gebacken").mesh
	var geteilt := 0
	for i in ma.get_surface_count():
		for j in mb.get_surface_count():
			if ma.surface_get_material(i) == mb.surface_get_material(j):
				geteilt += 1
	pruefe_wahr(geteilt >= 3, "gleiche Materialien geteilt: %d" % geteilt)
	var aabb_vorher := FahrzeugModell.baue(typen["kompaktklasse"], Color.RED, {}, "", false)
	pruefe_wahr(a.get_node("Gebacken").get_aabb().size.z > float(typen["kompaktklasse"]["laenge"]) * 0.9, "Form bleibt")
	aabb_vorher.free()
	a.free()
	b.free()


func _zustand_optik() -> Dictionary:
	return lade_json("res://daten/kern/zustand_optik.json")


## Alle Teile mit Autolack unter knoten (gebacken oder nicht).
func _lackteile(knoten: Node) -> Array:
	var aus: Array = []
	if knoten is MeshInstance3D and FahrzeugZustand._hat_lack(knoten as MeshInstance3D):
		aus.append(knoten)
	for k in knoten.get_children():
		aus.append_array(_lackteile(k))
	return aus


func _lackmaterial(mi: MeshInstance3D) -> ShaderMaterial:
	for s in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(s)
		if FahrzeugZustand._ist_lack(m):
			return m as ShaderMaterial
	return mi.material_override as ShaderMaterial


func test_zustand_optik_folgt_den_stufen() -> void:
	# AP114: hoehere Stufe heisst nie weniger Abnutzung; neuwertig ohne Kratzer, Rost und Dellen; platt nur in Stufe 5.
	var d := _zustand_optik()
	var vorher := {}
	for stufe in range(1, 6):
		var o := FahrzeugZustand.aus_stufe(d, stufe, 10.0, 5)
		if stufe == 1:
			pruefe_nahe(float(o["kratzer"]) + float(o["rost"]) + float(o["dellen"]), 0.0, 1e-9, "Stufe 1 makellos")
		if not vorher.is_empty():
			pruefe_wahr(float(o["glanz"]) <= float(vorher["glanz"]), "Glanz faellt bei Stufe %d" % stufe)
			for k in ["schmutz", "kratzer", "rost", "bleiche", "dellen", "reifen_abnutzung"]:
				pruefe_wahr(float(o[k]) >= float(vorher[k]), "%s steigt bei Stufe %d" % [k, stufe])
		pruefe_gleich(bool(o["platt"]), stufe == 5, "platt bei Stufe %d" % stufe)
		vorher = o
	# Alter: mehr Ausbleichen und mehr Rost bei gleicher Stufe
	var jung := FahrzeugZustand.aus_stufe(d, 3, 2.0)
	var alt := FahrzeugZustand.aus_stufe(d, 3, 20.0)
	pruefe_wahr(float(alt["bleiche"]) > float(jung["bleiche"]), "Alter bleicht aus")
	pruefe_wahr(float(alt["rost"]) > float(jung["rost"]), "Alter rostet")
	pruefe_nahe(float(FahrzeugZustand.aus_stufe(d, 2, 3.0)["bleiche"]), 0.0, 1e-9, "junger guter Lack bleicht nicht")


func test_zustand_aufbereitung_und_standzeit() -> void:
	# AP114: Aufbereitung macht sauberer und glaenzender, laesst Kratzer und Rost stehen; Standzeit staubt bis zur Grenze ein.
	var d := _zustand_optik()
	var z := {"lack": 4, "karosserie": 4, "reifen": 3}
	var roh := FahrzeugZustand.optik(d, z, 12.0, 60)
	var premium := FahrzeugZustand.optik(d, z, 12.0, 60, "premium")
	var basis := FahrzeugZustand.optik(d, z, 12.0, 60, "basis")
	pruefe_wahr(float(premium["glanz"]) > float(basis["glanz"]) and float(basis["glanz"]) > float(roh["glanz"]), "Glanz steigt mit dem Umfang")
	pruefe_wahr(float(premium["schmutz"]) < float(basis["schmutz"]) and float(basis["schmutz"]) < float(roh["schmutz"]), "Schmutz faellt mit dem Umfang")
	for k in ["kratzer", "rost", "bleiche", "dellen"]:
		pruefe_nahe(float(premium[k]), float(roh[k]), 1e-9, k + " bleibt nach der Aufbereitung")
	var frisch := float(FahrzeugZustand.optik(d, z, 12.0, 0)["schmutz"])
	var ewig := float(FahrzeugZustand.optik(d, z, 12.0, 9000)["schmutz"])
	pruefe_nahe(ewig - frisch, float(d["standzeit_schmutz"]["hoechstens"]), 1e-6, "Standzeit-Schmutz hat eine Grenze")
	pruefe_wahr(float(roh["schmutz"]) > frisch, "60 Markttage Standzeit staubt ein")
	pruefe_gleich(FahrzeugZustand.optik(d, z, 12.0, 0, "", -1234)["saat"], 1234 % 997, "Saat nicht negativ")


func test_zustand_parkend_und_verkehr() -> void:
	# AP114: fahrende Autos sind nie in Stufe 5 (nicht fahrbereit), parkende koennen es sein; Alter bleibt in der Spanne.
	var d := _zustand_optik()
	var hoechste_verkehr := 0.0
	var platt_parkend := 0
	for i in 101:
		var u := minf(i / 100.0, 0.9999)
		var v := FahrzeugZustand.zufaellig(d, "verkehr", u, u, i)
		pruefe_wahr(not bool(v["platt"]), "Verkehr ohne platten Reifen bei u=%.2f" % u)
		hoechste_verkehr = maxf(hoechste_verkehr, float(v["kratzer"]))
		if bool(FahrzeugZustand.zufaellig(d, "parkend", u, u, i)["platt"]):
			platt_parkend += 1
	pruefe_nahe(hoechste_verkehr, float(d["lack"]["4"]["kratzer"]), 1e-9, "Verkehr hoechstens Stufe 4")
	pruefe_wahr(platt_parkend > 0, "parkende Autos auch in Stufe 5")
	pruefe_nahe(float(FahrzeugZustand.zufaellig(d, "verkehr", 0.0, 0.0, 1)["kratzer"]), 0.0, 1e-9, "u=0 ergibt Stufe 1")


func test_zustand_am_modell() -> void:
	# AP114: die Lackschichten landen als Instanz-Werte an jedem Teil mit Autolack, gebacken und ungebacken, sonst nirgends.
	var d := _zustand_optik()
	var o := FahrzeugZustand.aus_stufe(d, 4, 15.0, 42)
	var soll := Vector4(float(o["kratzer"]), float(o["rost"]), float(o["bleiche"]), float(o["dellen"]))
	for backen in [false, true]:
		var m := FahrzeugModell.baue(typen["mittelklasse"], Color.RED, FahrzeugZustand.baudaten(o), "", true)
		if backen:
			FahrzeugModell.backe(m)
		var teile := _lackteile(m)
		pruefe_wahr(teile.size() >= 1, "Lackteile gefunden (gebacken %s)" % backen)
		pruefe_gleich(FahrzeugZustand.anwenden(m, o), teile.size(), "jedes Lackteil gesetzt (gebacken %s)" % backen)
		for mi: MeshInstance3D in teile:
			pruefe_gleich(mi.get_instance_shader_parameter("abnutzung"), soll, "Abnutzung an " + mi.name)
			var p: Vector4 = mi.get_instance_shader_parameter("pflege")
			pruefe_nahe(p.x + p.y, 0.0, 1e-9, "ohne Basis kein Versatz an " + mi.name)
			pruefe_nahe(p.z, 42.0, 1e-9, "Saat an " + mi.name)
			pruefe_nahe(float(_lackmaterial(mi).get_shader_parameter("schmutz")), float(o["schmutz"]), 1e-6, "Schmutz im Material")
		m.free()
	# Kopie eines Vorbilds: Schmutz und Glanz als Versatz zur Basis
	var vorbild := FahrzeugModell.baue(typen["kompaktklasse"], Color.BLUE, {"schmutz": 0.25, "glanz": 0.55}, "", false)
	FahrzeugZustand.anwenden(vorbild, o, 0.25, 0.55)
	var p2: Vector4 = (_lackteile(vorbild)[0] as MeshInstance3D).get_instance_shader_parameter("pflege")
	pruefe_nahe(p2.x, float(o["schmutz"]) - 0.25, 1e-6, "Schmutzversatz")
	pruefe_nahe(p2.y, float(o["glanz"]) - 0.55, 1e-6, "Glanzversatz")
	vorbild.free()


func test_zustand_am_fahrbaren_auto() -> void:
	# AP114: ohne Optik baut das fahrbare Auto wie vorher (Schmutz 0,15, keine Instanz-Werte); mit Optik nimmt es sie an.
	var leer := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {}, "leer")
	for mi: MeshInstance3D in _lackteile(leer):
		pruefe_nahe(float(_lackmaterial(mi).get_shader_parameter("schmutz")), 0.15, 1e-6, "Schmutz wie vorher an " + mi.name)
		var ab: Variant = mi.get_instance_shader_parameter("abnutzung")  # ungesetzt: null oder Shader-Vorgabe 0
		pruefe_wahr(ab == null or ab == Vector4.ZERO, "keine Abnutzung an %s (%s)" % [mi.name, ab])
	pruefe_wahr(_lackteile(leer).size() >= 1, "Lackteile am leeren Auto")
	var o := FahrzeugZustand.aus_stufe(_zustand_optik(), 5, 20.0, 3)
	var alt := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {}, "alt", "", o)
	var teile := _lackteile(alt)
	pruefe_wahr(teile.size() >= 1, "Lackteile am alten Auto")
	for mi: MeshInstance3D in teile:
		pruefe_nahe(float(_lackmaterial(mi).get_shader_parameter("schmutz")), float(o["schmutz"]), 1e-6, "Schmutz aus der Optik")
		pruefe_nahe((mi.get_instance_shader_parameter("abnutzung") as Vector4).y, float(o["rost"]), 1e-6, "Rost am " + mi.name)
	leer.free()
	alt.free()


func test_spielfigur_modell() -> void:
	# AP175 (V93): geriggte Figur in der gewaehlten Groesse; Farben je Bereich, "wie die Vorlage" bleibt unveraendert.
	pruefe_gleich(Spielfigur.figuren().size(), 16, "Figuren zur Wahl")
	pruefe_gleich(Spielfigur.figuren()[Spielfigur.standard_figur("frau")]["geschlecht"], "f", "Anrede Frau")
	pruefe_gleich(Spielfigur.figuren()[Spielfigur.standard_figur("herr")]["geschlecht"], "m", "Anrede Herr")
	var alt := Spielfigur.vollstaendig({"haut": 3, "haar": 7, "kleidung": 2}, "frau")
	pruefe_gleich([alt["haut"], alt["kleidung"], alt["hose"], alt["statur"]], [3, 2, Spielfigur.ORIGINAL, 1], "alter Stand")
	for i in Spielfigur.figuren().size():
		var f := Spielfigur.baue({"figur": i, "groesse": 184, "statur": 2, "haut": 5, "hose": 1})
		var modell := f.get_node("Modell") as Node3D
		pruefe_nahe(Spielfigur._hoehe(modell) * modell.scale.y, 1.84, 0.01, "Groesse Figur %d" % i)
		pruefe_nahe(modell.scale.x / modell.scale.y, Spielfigur.STATUR[2], 1e-4, "Statur")
		var gefaerbt := 0
		for mi: MeshInstance3D in modell.find_children("*", "MeshInstance3D", true, false):
			for s in mi.mesh.get_surface_count():
				var m := mi.get_surface_override_material(s) as ShaderMaterial
				pruefe_wahr(m != null and m.get_shader_parameter("bild") != null, "Material Figur %d" % i)
				if m != null and m.shader == Spielfigur.SHADER and m.get_shader_parameter("farbe_g") != null:
					pruefe_gleich((m.get_shader_parameter("farbe_g") as Vector4).w, 1.0, "Hose gefaerbt")
					pruefe_gleich((m.get_shader_parameter("farbe_b") as Vector4).w, 0.0, "Schuhe wie Vorlage")
					pruefe_wahr(m.get_shader_parameter("maske") != null and m.get_shader_parameter("normale") != null, "Maske")
					gefaerbt += 1
		pruefe_wahr(gefaerbt > 0, "Koerper gefunden, Figur %d" % i)
		var spieler := f.get_meta("spieler") as AnimationPlayer
		for tempo: Array in [[0.0, "parado"], [1.6, "andar"], [5.2, "correr"]]:
			Spielfigur.bewege(f, tempo[0])
			pruefe_gleich(str(spieler.assigned_animation), tempo[1], "Clip bei %.1f m/s" % tempo[0])
		f.free()
	pruefe_gleich(Spielfigur.farbe(Spielfigur.HAAR, 99), Spielfigur.HAAR[-1], "Index wird begrenzt")


func test_vor_ort_erst_nach_besuch() -> void:
	# AP22: ansehen und kaufen erst nach der Fahrt zum Verkaeufer; Fotos-Quellen und Inzahlungnahme ohne Fahrt.
	var a := {"fahrzeug": {"einkaufsquelle": "privatinserat"}}
	pruefe_wahr(not BoerseFenster.vor_ort(a), "Privatinserat: erst hinfahren")
	a["besucht"] = true
	pruefe_wahr(BoerseFenster.vor_ort(a), "nach dem Besuch")
	for q in ["onlineauktion", "import", "inzahlungnahme"]:
		pruefe_wahr(BoerseFenster.vor_ort({"fahrzeug": {"einkaufsquelle": q}}), q)


func test_antrieb_rechnet_wie_ein_auto() -> void:
	# AP24: Drehmomentkurve, Leistungsgrenze, Schalten und Hoechstgeschwindigkeit je Segment.
	var a := Antrieb.fuer("kompaktklasse", 0.62)
	pruefe_nahe(a.drehmoment(3000.0), 250.0, 1e-6, "volles Drehmoment in der Mitte")
	pruefe_wahr(a.drehmoment(1000.0) < 200.0, "unten weniger Drehmoment")
	var omega := 5800.0 * TAU / 60.0
	pruefe_wahr(a.drehmoment(5800.0) * omega <= 96000.0 + 1.0, "oben durch die Leistung begrenzt")
	pruefe_gleich(a.drehmoment(6400.0), 0.0, "Begrenzer")
	a.gang = 1
	var geschaltet := false
	for i in 600:
		geschaltet = a.schritt(1.0 / 60.0, 15.0, 1.0, false) or geschaltet
	pruefe_wahr(geschaltet and a.gang >= 2, "bei 54 km/h aus dem ersten Gang hochgeschaltet: %d" % a.gang)
	a.schritt(1.0, 0.0, 1.0, true)
	pruefe_gleich(a.gang, -1, "steht, S gedrueckt: Rueckwaertsgang")
	for seg in Antrieb.SEGMENTE:
		var x := Antrieb.fuer(seg, 0.62)
		var kmh := x.vmax(1300.0) * 3.6
		var oben := 450.0 if seg in ["supersportler", "hypercar", "luxuslimousine"] else 280.0  # AP115
		pruefe_wahr(kmh > 140.0 and kmh < oben, "%s: %d km/h" % [seg, int(kmh)])
	pruefe_gleich(Antrieb.segment_von(typen["transporter"]), "transporter")
	var gut := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {}, "gut")
	var zaeh := FahrbaresAuto.erzeuge(typen["kompaktklasse"], Color.WHITE, {"getriebe": 5}, "zaeh")
	pruefe_wahr(zaeh.antrieb.schaltzeit > gut.antrieb.schaltzeit * 5.0, "Getriebe Stufe 5 schaltet zaeh")
	gut.free()
	zaeh.free()


## AP106: Stehende drehen sich zum Spieler, Sitzende und Ferne nicht; zu Fuss nah heran gibt einen Gruss, dann Ruhe;
## geht der Spieler weg, drehen sie sich zurueck. Ohne MultiMesh (der Dummy-Renderer liest Lagen nicht zurueck).
func test_menschen_begegnung() -> void:
	var m := Menschen.new()
	m.einrichten(null, [[Transform3D(Basis(), Vector3(0, 0, 0)), 1.0, 3], [Transform3D(Basis(), Vector3(2, 0, 0)), 1.0, 2],
		[Transform3D(Basis(), Vector3(100, 0, 0)), 1.0, 0]])
	pruefe_gleich(m.stehender(), 0, "Redender Erwachsener fuer den Bildlauf")
	for k in 12:
		m.aktualisieren(0.11, Vector3(0, 0, 3), true)  # hinter der Person (+Z)
	pruefe_nahe(absf(angle_difference(m.blick(0), PI)), 0.0, 0.05, "dreht sich zum Spieler um")
	pruefe_nahe(m.blick(1), 0.0, 1e-6, "Sitzende bleibt sitzen")
	pruefe_nahe(m.blick(2), 0.0, 1e-6, "weit weg: keine Drehung")
	pruefe_gleich(m.gruesse, 1, "ein Gruss, dann Ruhe")
	for k in 40:
		m.aktualisieren(0.11, Vector3(50, 0, 50), true)
	pruefe_nahe(m.blick(0), 0.0, 0.05, "dreht sich zurueck")
	pruefe_gleich(m.gedreht_zahl(), 0, "niemand mehr gedreht")
	m.free()


## AP103/AP104: Dachform je Haus aus dem Hash der Lage; Siedlungshaeuser haben immer ein Steildach, Mitte nur niedrige
## Bloecke mit Mansarde, Lindhafen keins. Wohnweg-Plan haelt Abstand: ein Weg ins Wasser wird verworfen.
## AP103: Godot zeigt nur Dreiecke, die von vorn im Uhrzeigersinn liegen (wie bei BoxMesh: (v1 - v0) x (v2 - v0) zeigt
## gegen die Normale). Sonst sieht man von aussen ins Dach hinein oder die Gaubendaecher fehlen ganz.
func test_dach_wicklung() -> void:
	var meshes := {"Satteldach": WeltRequisiten.satteldach(), "Walmdach": WeltRequisiten.walmdach(),
		"Mansarddach": WeltRequisiten.mansarddach(), "Gaube": WeltRequisiten.gaube(), "Gaubendach": WeltRequisiten.gaube_dach(),
		"Sheddach": WeltRequisiten.sheddach(), "Wuerfel": WeltRequisiten.einheitswuerfel()}
	for name_ in meshes:
		var a: Array = (meshes[name_] as ArrayMesh).surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			idx = PackedInt32Array(range(v.size()))
		var falsch := 0
		for t in range(0, idx.size(), 3):
			var c := (v[idx[t + 1]] - v[idx[t]]).cross(v[idx[t + 2]] - v[idx[t]])
			if c.length() > 1e-6 and c.dot(n[idx[t]]) > 0.0:
				falsch += 1
		pruefe_gleich(falsch, 0, "%s: alle Dreiecke im Uhrzeigersinn von aussen" % name_)


func test_dachformen() -> void:
	var b := WeltBauer.new()
	var formen := {}
	for i in 200:
		var p := Vector2(i * 13.7, i * -7.3)
		pruefe_wahr(b._dachform(p, 7.0, "", true) in ["sattel", "walm", "mansard"], "Siedlung mit Steildach")
		pruefe_gleich(b._dachform(p, 12.0, "lindhafen", false), "", "Lindhafen flach")
		pruefe_gleich(b._dachform(p, 20.0, "grauthal_mitte", false), "", "hohe Bloecke flach")
		formen[b._dachform(p, 7.0, "seegrund", false)] = true
	pruefe_gleich(formen.size(), 3, "Seegrund mischt Sattel, Walm und Mansarde")
	b.free()


## Fassaden-Zelle wie in fassade.gdshader: Lauf entlang der Wand ab floor(Hausmitte), Zelle und Fensterachse.
func _shader_zelle(welt: Vector3, m: Vector2, normale: Vector3) -> Dictionary:
	var tangente := Vector3.UP.cross(normale).normalized()
	var lauf := (welt - Vector3(floorf(m.x), 0, floorf(m.y))).dot(tangente)
	var q := Vector2(lauf / WeltGaerten.ACHSE + 0.5, welt.y / WeltGaerten.GESCHOSS)
	return {"zelle": Vector2(q.x - floorf(q.x), q.y - floorf(q.y)), "id": Vector2(floorf(q.x), floorf(q.y))}


func _gaerten_haeuser() -> Array:
	var aus: Array = []
	for i in 12:
		var wk := i * 0.83 + 0.2
		aus.append({"m": Vector2(137.37 + i * 41.3, -45.81 - i * 17.9), "zur_strasse": Vector2(sin(wk), cos(wk)),
			"br": 8.0 + i % 3, "tf": 9.5 + (i % 4) * 1.7, "h": 6.8 + (i % 5) * 1.6})
	return aus


func test_gaerten_tuer_balkon_blumenkasten_im_fensterraster() -> void:
	for d in _gaerten_haeuser():
		var f := WeltGaerten.fassade(d)
		var aussen: Vector2 = f["aussen"]
		var n3 := Vector3(aussen.x, 0, aussen.y)
		var plan := WeltGaerten.vorgarten_plan(d, 1.1, {"hecke": 0.45, "holzzaun": 0.30, "metallzaun": 0.25})
		var tuer: Vector3 = (plan["eingang"] as Transform3D).origin + Vector3(0, 1.0, 0)
		var z := _shader_zelle(tuer, d["m"], n3)
		pruefe_gleich(int(z["id"].x), 0, "Eingang vor der Tuerzelle des Shaders")
		pruefe_nahe(float(z["zelle"].x), 0.5, 1e-3, "Eingang mittig vor der Tuer")
		pruefe_nahe((Vector2(tuer.x, tuer.z) - (d["m"] as Vector2)).dot(aussen), float(d["br"]) * 0.5, 1e-3, "Eingang an der Front")
		var minus_z: Vector3 = -(plan["eingang"] as Transform3D).basis.z
		pruefe_nahe(minus_z.dot(n3), 1.0, 1e-4, "Eingang zeigt mit -Z zum Weg")
		for b in WeltGaerten.balkon_lagen(d):
			var o: Vector3 = (b as Transform3D).origin
			var aussen_b := -(b as Transform3D).basis.z
			var zb := _shader_zelle(o + Vector3(0, 1.5, 0), d["m"], aussen_b)
			pruefe_nahe(float(zb["zelle"].x), 0.5, 1e-3, "Balkon mittig vor einer Fensterachse")
			pruefe_wahr(int(zb["id"].y) >= 1 and o.y + 0.8 * WeltGaerten.GESCHOSS <= float(d["h"]) + 1e-4, "Balkon im Obergeschoss unter der Traufe")
			var u := (Vector2(o.x, o.z) - (d["m"] as Vector2)).dot(Vector2(aussen_b.z, -aussen_b.x))
			pruefe_wahr(absf(u) + 1.3 <= float(d["tf"]) * 0.5 + 1e-4, "Balkonplatte ganz vor der Wand")
		for k in WeltGaerten.blumenkasten_lagen(d):
			var o: Vector3 = (k as Transform3D).origin
			var zk := _shader_zelle(o + Vector3(0, 0.01, 0), d["m"], n3)
			pruefe_nahe(float(zk["zelle"].x), 0.5, 1e-3, "Blumenkasten mittig unter dem Fenster")
			pruefe_nahe(float(zk["zelle"].y), WeltGaerten.FENSTER_UNTEN, 0.01, "Blumenkasten auf der Fensterbank")
			var u := (Vector2(o.x, o.z) - (f["mitte"] as Vector2)).dot(f["t"])
			pruefe_wahr(absf(u) + WeltGaerten.FENSTER_BREITE * 0.5 <= float(d["tf"]) * 0.5 + 1e-4, "ganzes Fenster auf der Wand")


func test_gaerten_tor_bleibt_frei() -> void:
	var arten := {}
	for d in _gaerten_haeuser():
		var plan := WeltGaerten.vorgarten_plan(d, 1.1, {"hecke": 0.45, "holzzaun": 0.30, "metallzaun": 0.25})
		arten[plan["art"]] = true
		var tor: Vector3 = (plan["eingang"] as Transform3D).origin
		var t: Vector2 = plan["t"]
		var summe := 0.0
		for s in plan["stuecke"]:
			var mitte: Vector2 = s[0]
			var l: float = s[1]
			var u := (mitte - Vector2(tor.x, tor.z)).dot(t)
			pruefe_wahr(absf(u) - l * 0.5 >= 0.85 - 1e-4, "Zaunstueck laesst das Tor frei")
			summe += l
		pruefe_wahr(summe <= float(d["tf"]) - 1.7 + 1e-4, "Einfriedung nicht breiter als die Front ohne Tor")
	pruefe_wahr(arten.size() >= 2, "mehrere Arten der Einfriedung")
	pruefe_gleich(WeltGaerten.geschosse(6.0), [1], "ein Obergeschoss bei 6 m")
	pruefe_gleich(WeltGaerten.geschosse(5.5), [], "kein ganzes Obergeschossfenster bei 5,5 m")


func test_tagesablauf_fussgaenger_und_hunde() -> void:
	var ablauf: Dictionary = karte["tagesablauf"]
	var gang: Array = ablauf["fussgaenger"]
	pruefe_nahe(Verkehr.tagesanteil(gang, 720.0), 1.0, 1e-6, "Mittag: alle unterwegs")
	pruefe_nahe(Verkehr.tagesanteil(gang, 180.0), 0.03, 1e-6, "3 Uhr nachts: kaum jemand")
	pruefe_nahe(Verkehr.tagesanteil(gang, 750.0), 0.95, 1e-6, "12:30 zwischen 12 und 13 Uhr")
	pruefe_nahe(Verkehr.tagesanteil(gang, 1439.0 + 60.0), Verkehr.tagesanteil(gang, 59.0), 1e-6, "nach Mitternacht von vorn")
	pruefe_nahe(Verkehr.tagesanteil([], 180.0), 1.0, 1e-6, "ohne Tagesgang alle")
	var v := Verkehr.new()
	v.sim = VerkehrSim.new(Strassennetz.aus_karte(karte), 5)
	v._tagesgang = gang
	var irgendwo := Vector2(INF, INF)
	Licht.uhr_minuten = 720.0
	v._baue_fussgaenger(110, irgendwo, float(ablauf["hunde_anteil"]))
	var hunde: int = v._hunde_bis[110]
	pruefe_wahr(hunde >= 12 and hunde <= 26, "rund ein Sechstel fuehrt einen Hund (%d)" % hunde)
	pruefe_gleich(v.aktive_fussgaenger, 110, "mittags alle 110 unterwegs")
	Licht.uhr_minuten = 180.0
	v._fuss_schritt(0.1, irgendwo)
	pruefe_gleich(v.aktive_fussgaenger, 4, "nachts 4 von 110")
	pruefe_gleich(v._fuss_mm.multimesh.visible_instance_count, 4, "nur die Unterwegs werden gezeichnet")
	pruefe_gleich(v._hund_mm.multimesh.visible_instance_count, v._hunde_bis[4], "nur deren Hunde")
	Licht.uhr_minuten = 720.0
	v._fuss_schritt(0.1, irgendwo)
	pruefe_gleich(v.aktive_fussgaenger, 110, "am Mittag wieder alle")
	v.nah.zahl = 1  # AP160: ein Gehender als Figur, sie steht dort, wo die Boxfigur stuende
	v.nah.waehle([[0.0, 3, NahFiguren.art_fuer(3)]])
	v._fuss_schritt(0.1, irgendwo)
	var figur := v.get_child(v.get_child_count() - 1) as Node3D
	pruefe_nahe(figur.position.distance_to(v.fussgaenger[3]["lage"]), 0.0, 1e-4, "Figur an der Stelle des Fussgaengers")
	v.nah.waehle([])
	pruefe_wahr(not figur.visible, "abgewaehlt: ausgeblendet")
	var gefunden := 0
	for f in v.fussgaenger:
		if int(f["hund"]) < 0:
			continue
		var hund: Vector3 = f["hund_lage"]
		var halter: Vector3 = f["lage"]
		pruefe_nahe(hund.distance_to(halter), WeltRequisiten.HUND_VERSATZ.length() * float(f["groesse"]), 1e-3, "Hund an der Leine neben dem Halter")
		if v.hund_nah(hund + Vector3(0.5, 0, 0), 2.2).x != INF:
			gefunden += 1
	pruefe_gleich(gefunden, hunde, "jeder Hund wird in der Naehe erkannt")
	pruefe_wahr(v.hund_nah(Vector3(99999, 0, 0), 2.2).x == INF, "weit weg kein Hund")
	v.free()


func test_nah_figuren() -> void:
	# AP160 (V79): nahe Stehende werden Figuren (hoechstens nah_zahl), Kinder und Sitzende nicht; weit weg wieder Box.
	var daten := [[Transform3D(Basis(), Vector3(0, 0, 0)), 1.0, 0, {}], [Transform3D(Basis(), Vector3(3, 0, 0)), 1.0, 3, {}],
		[Transform3D(Basis(), Vector3(6, 0, 0)), 1.0, 0, {"warn": true}], [Transform3D(Basis(), Vector3(1, 0, 1)), 0.6, 0, {}],
		[Transform3D(Basis(), Vector3(1, 0, -1)), 1.0, 2, {}]]
	var m := Menschen.new()
	m.einrichten(null, daten)
	m.nah.zahl = 2
	m.nah.radius = 30.0
	m.nah_figuren_setzen(Vector3.ZERO)
	pruefe_gleich(m.ersetzt_zahl(), 2, "hoechstens zwei Figuren")
	pruefe_wahr(m.ist_figur(0) and m.ist_figur(1), "die naechsten")
	m.nah.zahl = 10
	m.nah_figuren_setzen(Vector3.ZERO)
	pruefe_gleich(m.ersetzt_zahl(), 3, "Kind und Sitzender bleiben Boxfigur")
	m.nah_figuren_setzen(Vector3(500, 0, 0))
	pruefe_gleich(m.ersetzt_zahl(), 0, "weit weg wieder Boxfiguren")
	m.nah.zahl = 1
	m.nah_figuren_setzen(Vector3(3, 0, 4), Vector2(0, 1))  # alle liegen hinter der Kamera: trotzdem die naechste
	pruefe_wahr(m.ist_figur(1), "hinter der Kamera zaehlt erst, wenn vorn niemand steht")
	m.free()


func test_tagesablauf_menschen() -> void:
	var ablauf := {"sitzen": [420, 1320], "kinder": [450, 1200], "stehen": [390, 1290], "streuung_min": 30}
	var m := Menschen.new()
	m.einrichten(null, [[Transform3D(Basis(), Vector3(0, 0, 0)), 0.6, 3], [Transform3D(Basis(), Vector3(2, 0, 0)), 1.0, 2],
		[Transform3D(Basis(), Vector3(4, 0, 0)), 1.0, 3]], ablauf)
	m.uhr_setzen(300.0)
	pruefe_gleich(m.anwesend(), 0, "um 5 Uhr ist niemand draussen")
	pruefe_gleich(m.stehender(), -1, "Abwesende stehen nicht fuer den Bildlauf bereit")
	m.uhr_setzen(720.0)
	pruefe_gleich(m.anwesend(), 3, "mittags alle draussen")
	m.uhr_setzen(1250.0)
	pruefe_wahr(not m.ist_da(0), "Kind um 20:50 zu Hause")
	pruefe_wahr(m.ist_da(1) and m.ist_da(2), "Erwachsene noch draussen")
	m.uhr_setzen(1400.0)
	pruefe_gleich(m.anwesend(), 0, "kurz vor Mitternacht niemand")
	m.free()


## Runde 14 (AP110-AP112): alle neuen Meshes von aussen im Uhrzeigersinn (Planen und Tuecher beidseitig).
func test_runde14_wicklung() -> void:
	var meshes := {"Festzelt": WeltRequisiten.festzelt(), "Karussell": WeltRequisiten.karussell(),
		"Festmast": WeltRequisiten.festmast(), "Pavillon": WeltRequisiten.pavillon(), "Rohbau": WeltRequisiten.rohbau(),
		"Bauzaun": WeltRequisiten.bauzaun(), "Bauwagen": WeltRequisiten.bauwagen(), "Dixi": WeltRequisiten.dixi(),
		"Baustoffe": WeltRequisiten.baustoffe(), "Kranturm": WeltRequisiten.kran_turm(), "Kranausleger": WeltRequisiten.kran_ausleger(),
		"Leitungsbau": WeltRequisiten.leitungsbau(), "Schild": WeltRequisiten.baustellenschild(),
		"Lichterkette": WeltRequisiten.lichterkette([Vector3(0, 6, 0), Vector3(12, 6, 3), Vector3(20, 6, -4)], 0.9)}
	for v in 5:
		meshes["Marktstand_%d" % v] = WeltRequisiten.marktstand(v)
		meshes["Marktware_%d" % v] = WeltMarktware.ware(v)
		meshes["Marktware_fern_%d" % v] = WeltMarktware.ware_fern(v)
	for v in 4:
		meshes["Bude_%d" % v] = WeltRequisiten.bude(v)
	for name_ in meshes:
		var a: Array = (meshes[name_] as ArrayMesh).surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if idx.is_empty():
			idx = PackedInt32Array(range(v.size()))
		var falsch := 0
		for t in range(0, idx.size(), 3):
			var c := (v[idx[t + 1]] - v[idx[t]]).cross(v[idx[t + 2]] - v[idx[t]])
			if c.length() > 1e-6 and c.dot(n[idx[t]]) > 0.0:
				falsch += 1
		pruefe_gleich(falsch, 0, "%s: alle Dreiecke im Uhrzeigersinn von aussen" % name_)
		pruefe_wahr(idx.size() > 0, "%s hat Flaechen" % name_)


## AP110/AP111: Markt an den Markttagen mit Auf- und Abbau, nicht im Festmonat; Fest den ganzen Juni; Innung im Januar.
func test_platzleben_zeiten() -> void:
	var c: Dictionary = karte["platzleben"]
	pruefe_wahr(WeltPlatzleben.markt_steht(c, 2, 5, 600.0), "Mittwoch im Mai um 10 Uhr: Markt")
	pruefe_wahr(WeltPlatzleben.markt_steht(c, 5, 5, 830.0), "Samstag 13:50: noch Abbau")
	pruefe_wahr(not WeltPlatzleben.markt_steht(c, 5, 5, 845.0), "Samstag 14:05: abgebaut")
	pruefe_wahr(WeltPlatzleben.markt_steht(c, 2, 5, 365.0), "6:05 Aufbau")
	pruefe_wahr(not WeltPlatzleben.markt_steht(c, 2, 5, 350.0), "5:50 noch nichts")
	pruefe_wahr(not WeltPlatzleben.markt_steht(c, 1, 5, 600.0), "Dienstag kein Markt")
	pruefe_wahr(not WeltPlatzleben.markt_steht(c, 2, 6, 600.0), "im Juni steht das Fest auf dem Platz")
	pruefe_wahr(WeltPlatzleben.fest_steht(c, 6) and not WeltPlatzleben.fest_steht(c, 7), "Hafenfest nur im Juni")
	pruefe_wahr(WeltPlatzleben.innung_steht(c, 1, 600.0), "Innungsstand im Januar um 10 Uhr")
	pruefe_wahr(not WeltPlatzleben.innung_steht(c, 1, 480.0), "um 8 Uhr noch nicht")
	pruefe_wahr(not WeltPlatzleben.innung_steht(c, 2, 600.0), "im Februar nicht")
	var f := WeltPlatzleben.innenflaeche(karte, c["platz"])
	pruefe_nahe((f["mitte"] as Vector2).distance_to(Vector2(-1200, 170)), 0.0, 1e-3, "Mitte des Kippenfelds")
	pruefe_nahe((f["halb"] as Vector2).x, 45.0, 1e-3, "Innenflaeche bis zum Rand der Ringstrasse")
	pruefe_wahr(WeltPlatzleben.innenflaeche(karte, "gibt_es_nicht").is_empty(), "unbekannter Platz: leer")


## AP110-AP112: eigene Zeitfenster, Wochentage und Monat je Person; Rufe statt des allgemeinen Grusses.
func test_menschen_sonder_zeiten() -> void:
	pruefe_gleich(Menschen.tage_maske([2, 5]), 36, "Mittwoch und Samstag")
	pruefe_gleich(Menschen.tage_maske([0, 1, 2, 3, 4]), 31, "Montag bis Freitag")
	var tag_vorher := Licht.wochentag
	var monat_vorher := Licht.monat
	var m := Menschen.new()
	var basis := Transform3D(Basis(), Vector3.ZERO)
	m.einrichten(null, [
		[basis, 1.0, 0, {"zeit": [400, 800], "tage": 36, "monat": -6, "streuung": 0, "rufe": "markt"}],
		[basis.translated(Vector3(3, 0, 0)), 1.0, 0, {"zeit": [420, 960], "tage": 31, "streuung": 0, "rufe": "bau", "warn": true}],
		[basis.translated(Vector3(6, 0, 0)), 1.0, 2, {"zeit": [900, 1380], "monat": 6, "streuung": 0}],
		[basis.translated(Vector3(9, 0, 0)), 1.0, 3]], {"stehen": [0, 1440], "streuung_min": 0})
	Licht.wochentag = 2
	Licht.monat = 5
	m.uhr_setzen(600.0)
	pruefe_wahr(m.ist_da(0) and m.ist_da(1), "Mittwoch 10 Uhr: Markt und Baustelle")
	pruefe_wahr(not m.ist_da(2), "Festgast nicht im Mai")
	pruefe_wahr(m.ist_da(3), "ohne Sonder nach dem allgemeinen Fenster")
	Licht.wochentag = 6
	m.uhr_setzen(600.0)
	pruefe_wahr(not m.ist_da(0) and not m.ist_da(1), "Sonntag kein Markt, keine Bauarbeiter")
	Licht.monat = 6
	Licht.wochentag = 5
	m.uhr_setzen(1000.0)
	pruefe_wahr(not m.ist_da(0), "Samstag im Juni: kein Markt (Fest)")
	pruefe_wahr(m.ist_da(2), "Festgast im Juni am Nachmittag")
	Licht.wochentag = tag_vorher
	Licht.monat = monat_vorher
	m.free()


## Hilfswelt ohne Bau: Karte, keine Gebaeude, ein paar Wohnwege an freien Stellen (fuer Platz und Baustellen).
func _hilfswelt() -> WeltBauer:
	var b := WeltBauer.new()
	b.karte = karte
	var regionen := ["walbek", "seegrund", "oberdorne", "lindhafen", "grauthal_mitte"]
	var k := 0
	var x := -2400.0
	while x < 2400.0 and b.wohnwege.size() < 10:
		var anfang := Vector2(x, 900.0 - fposmod(x * 0.37, 600.0))
		x += 173.0
		var n := Vector2(0.6, 0.8)
		var ende := anfang + n * 40.0
		if b._neben_strasse(anfang, 30.0) or b._neben_strasse(ende + n * 16.0, 30.0) or b._im_wasser(ende + n * 16.0, 30.0) or b._im_wasser(anfang, 10.0):
			continue
		b.wohnwege.append([anfang, n, 40.0, regionen[k % regionen.size()], 5.0])
		b.gebaeude_boxen.append([Vector3(ende.x, 0, ende.y), Vector2(14.0, 14.0), atan2(n.x, n.y)])
		k += 1
	return b


func test_baustellen_lagen() -> void:
	var b := _hilfswelt()
	pruefe_wahr(b.wohnwege.size() >= 5, "genug freie Wohnwege fuer den Test (%d)" % b.wohnwege.size())
	var leben := Ortsleben.new()
	var cfg: Dictionary = karte["baustellen"]
	WeltBaustellen.new(b).baue(leben)
	var st: Dictionary = b.statistik["baustellen"]
	pruefe_gleich(int(st["rohbauten"]), int(cfg["rohbauten"]), "so viele Rohbauten wie vorgegeben")
	pruefe_gleich((st["regionen"] as Array).size(), int(cfg["rohbauten"]), "erst je Region einer")
	pruefe_gleich(leben.kraene.size(), int(st["rohbauten"]), "je Rohbau ein drehender Kranausleger")
	pruefe_wahr(int(st["leitungsbau"]) >= 1 and int(st["leitungsbau"]) <= int(cfg["leitungsbau"]), "Leitungsbau an Landstrassen (%d)" % int(st["leitungsbau"]))
	var lo := int(cfg["arbeiter_je_baustelle"][0])
	var hi := int(cfg["arbeiter_je_baustelle"][1])
	var arbeiter := int(st["rohbau_arbeiter"])
	pruefe_wahr(arbeiter >= lo * int(st["rohbauten"]) and arbeiter <= hi * int(st["rohbauten"]), "Arbeiter je Baustelle im Rahmen (%d)" % arbeiter)
	pruefe_gleich(b.platz_menschen.size(), arbeiter + int(st["leitungsbau_arbeiter"]), "alle Arbeiter gehen an die Menschen")
	for pm in b.platz_menschen:
		var so: Dictionary = pm[3]
		pruefe_wahr(so.get("warn", false) and so["rufe"] == "bau", "Warnkleidung und Bausprueche")
		pruefe_gleich(int(so["tage"]), 31, "Montag bis Freitag")
	# Leitungsbau: neben der Fahrbahn, nicht darauf, -Z zur Strasse
	var gruben := b.get_children().filter(func(k): return str(k.name).begins_with("Leitungsbau_"))
	pruefe_wahr(gruben.size() >= 1, "Leitungsbau-Kacheln vorhanden")
	var t: Transform3D = b.gaerten_beispiele["leitungsbau"]
	var p := Vector2(t.origin.x, t.origin.z)
	pruefe_wahr(not b._neben_strasse(p, 0.5), "Graben liegt nicht auf der Fahrbahn")
	pruefe_wahr(b._neben_strasse(p, 3.0), "Graben direkt am Fahrbahnrand")
	var vorn := t * Vector3(0, 0, -2.5)
	pruefe_wahr(b._neben_strasse(Vector2(vorn.x, vorn.z), 0.0), "-Z zeigt zur Fahrbahn")
	# Rohbau: Bauplatz frei von Strassen und Wasser, Box eingetragen
	var r: Transform3D = b.gaerten_beispiele["baustelle"]
	var q := Vector2(r.origin.x, r.origin.z)
	pruefe_wahr(not b._neben_strasse(q, 12.0) and not b._im_wasser(q, 12.0), "Bauplatz frei")
	var eingetragen := b.gebaeude_boxen.filter(func(g): return Vector2(g[0].x, g[0].z).distance_to(q) < 0.01)
	pruefe_gleich(eingetragen.size(), 1, "Bauplatz als Box eingetragen (Baeume weichen aus)")
	leben.free()
	b.free()


## AP180: Im Park stehen keine Haeuser, auf der anderen Strassenseite bleibt Platz fuer sie.
func test_parks_bleiben_frei() -> void:
	var rechtecke := WeltPark.rechtecke(karte)
	pruefe_gleich(rechtecke.size(), 2, "zwei Parks")
	for r: Rect2 in rechtecke:
		var b := WeltBauer.new()
		b.karte = karte
		WeltPark.vorab(b)
		var m := r.get_center()
		pruefe_wahr(not b._frei(m, 6.0), "Parkmitte ist belegt")
		pruefe_wahr(not b._frei(r.position + Vector2(8, 8), 6.0), "Parkecke ist belegt")
		pruefe_wahr(b._frei(m + Vector2(r.size.x * 0.5 + 24.0, 0.0), 8.0), "gegenueber ist frei")
		pruefe_wahr(not b._neben_strasse(m, minf(r.size.x, r.size.y) * 0.5), "keine Strasse durch den Park")
		b.free()


## AP110/AP111: Marktleute und Festgaeste stehen auf dem Kippenfeld, Kunden vor und Haendler hinter den Staenden.
func test_platzleben_menschen() -> void:
	var b := WeltBauer.new()
	b.karte = karte
	WeltPlatzleben.vorab(b)
	pruefe_gleich(b.gebaeude_boxen.size(), 1, "Inneres des Kippenfelds freigehalten")
	var pl := WeltPlatzleben.new(b)
	pl.leben = Ortsleben.new()
	var c := Vector3(-1200, 0, 170)
	pl._markt(c)
	pl._fest(c)
	var cfg: Dictionary = karte["platzleben"]
	pruefe_gleich(int(pl.statistik["fest_menschen"]), int(cfg["fest"]["besucher"]), "so viele Festgaeste wie vorgegeben")
	pruefe_wahr(int(pl.statistik["markt_menschen"]) >= int(cfg["markt"]["staende"]) + int(cfg["markt"]["kunden"]), "Haendler und Kunden")
	var markt := 0
	var fest := 0
	for pm in b.platz_menschen:
		var o: Vector3 = (pm[0] as Transform3D).origin
		pruefe_wahr(absf(o.x - c.x) < 44.0 and absf(o.z - c.z) < 44.0, "auf dem Platz (%s)" % str(o))
		var so: Dictionary = pm[3]
		if so.get("rufe", "") == "markt" or (so.get("tage", 127) == 36 and not so.has("rufe")):
			markt += 1
			pruefe_gleich(int(so["monat"]), -6, "Markt nicht im Festmonat")
		elif int(so.get("monat", 0)) == 6:
			fest += 1
	pruefe_gleich(fest, int(cfg["fest"]["besucher"]), "Festgaeste nur im Juni")
	pruefe_gleich(markt, int(pl.statistik["markt_menschen"]), "Marktleute nur an Markttagen")
	pruefe_wahr(pl.leben.markt != null and pl.leben.fest != null and pl.leben.karussell != null, "Knoten fuer Ortsleben")
	pl.leben.free()
	b.free()


func test_meshy_autos_stehen_laengs() -> void:
	# AP146: die Modelle liefern die Laenge entlang X; nach dem Einpassen muss sie entlang Z liegen, sonst sind die
	# Autos gestaucht (Fehler bis 2026-12-29). Geprueft an den Faktoren: nirgends mehr als 1,6-fach verzerrt.
	for id in MeshyAuto._daten()["modelle"]:
		var roh: Node3D = (load(MeshyForm.ORDNER + id + ".glb") as PackedScene).instantiate()
		var masse: Vector3 = (roh.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).get_aabb().size
		roh.free()
		var gedreht := Basis(Vector3.UP, deg_to_rad(MeshyAuto.DREHUNG)) * masse
		pruefe_wahr(absf(gedreht.z) > absf(gedreht.x) * 1.5, "Laenge entlang Z: " + id)
	pruefe_wahr((Basis(Vector3.UP, deg_to_rad(MeshyAuto.DREHUNG)) * Vector3.LEFT).is_equal_approx(Vector3.FORWARD), "Front nach -Z")


func test_meshy_auto_am_hof_zeigt_den_zustand() -> void:
	var typ: Dictionary = typen["mittelklasse"]
	var auto := MeshyAuto.hof_knoten("auto_limousine", typ, Color.RED, {"schmutz": 0.4, "glanz": 0.3})
	pruefe_wahr(auto != null, "Modell und Maske vorhanden")
	var teil := auto.get_node("Karosserie") as MeshInstance3D
	var groesse := teil.mesh.get_aabb().size
	pruefe_nahe(groesse.z, float(typ["laenge"]), 0.01, "Laenge")
	pruefe_nahe(groesse.x, float(typ["breite"]), 0.01, "Breite")
	var radstand := MeshyAuto.radstand(teil.mesh)
	pruefe_wahr(radstand > groesse.z * 0.5 and radstand < groesse.z * 0.75, "Radstand %.2f" % radstand)
	var optik := {"kratzer": 0.5, "rost": 0.6, "bleiche": 0.2, "dellen": 2, "schmutz": 0.4, "glanz": 0.3, "saat": 7}
	pruefe_gleich(FahrzeugZustand.anwenden(auto, optik), 1, "Zustandsschichten gesetzt")
	pruefe_nahe((teil.get_instance_shader_parameter("abnutzung") as Vector4).y, 0.6, 1e-5, "Rost")
	auto.free()


func test_fahrbares_meshy_auto_hat_drehende_raeder_im_radlauf() -> void:
	# AP147: je Segment die Karosserie ohne Raeder, vier runde Raeder nur entlang der Achse versetzt, Zettel und Laub
	# finden die Karosserie.
	for id in ["kompaktklasse", "mittelklasse", "oberklasse", "pickup", "suv_gelaendewagen", "sportwagen_coupe"]:
		var typ: Dictionary = typen[id]
		var auto := FahrbaresAuto.erzeuge(typ, Color.WHITE, {}, id)
		pruefe_wahr(auto.netz != null, "Meshy-Modell bei " + id)
		var r := float(typ["raddurchmesser"]) * 0.5
		var n := 0
		for w in auto.get_children().filter(func(k): return k is VehicleWheel3D):
			var reifen := w.get_node_or_null("Reifen") as MeshInstance3D
			if reifen == null:
				continue
			n += 1
			var box := reifen.get_aabb()
			pruefe_nahe(box.size.y, 2.0 * r, 0.03 * r, "Raddurchmesser hoch " + id)
			pruefe_nahe(box.size.z, 2.0 * r, 0.03 * r, "Raddurchmesser laengs " + id)
			pruefe_nahe(box.get_center().y, 0.0, 0.02, "Nabe auf der Achse " + id)
			pruefe_nahe(box.get_center().z, 0.0, 0.02, "Nabe auf der Achse " + id)
			pruefe_wahr(signf(w.position.x + reifen.position.x) == signf(w.position.x), "Rad auf seiner Seite " + id)
			var dreiecke: int = reifen.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size() / 3
			pruefe_wahr(dreiecke > 250 and dreiecke < 4000, "Radnetz vollstaendig %s (%d)" % [id, dreiecke])  # AP171: 24.000 je Auto
		pruefe_gleich(n, 4, "vier Raeder " + id)
		var y := MeshyAuto.oberkante(auto.netz, 0.0, 0.3)
		pruefe_wahr(y > float(typ["hoehe"]) * 0.6 and y <= float(typ["hoehe"]) + 0.02, "Dach bei %s: %f" % [id, y])
		pruefe_wahr(auto.schild_lage.origin.y > float(typ["hoehe"]) * 0.55, "Zettel auf der Scheibe " + id)
		auto.free()


func test_jede_marke_zeigt_ihr_sondermodell() -> void:
	# AP168 (V87): jede Zuordnung nennt eingebaute Modelle mit Maske und Radlage; ohne Zuordnung bleibt der Grundtyp.
	var daten := MeshyAuto._daten()
	for schluessel: String in daten["zuordnung"]:
		var teile := schluessel.split("/")
		pruefe_wahr(typen.has(teile[1]), "Segment bekannt " + schluessel)
		for id: String in daten["zuordnung"][schluessel]:
			pruefe_wahr(daten["modelle"].has(id), "Radlage fuer " + id)
			pruefe_wahr(ResourceLoader.exists(MeshyForm.ORDNER + id + ".glb"), "Modell " + id)
			pruefe_wahr(ResourceLoader.exists(MeshyForm.ORDNER + id + "_maske.png"), "Maske " + id)
		pruefe_wahr(MeshyAuto.id_fuer(teile[1], 0.0, teile[0]) == daten["zuordnung"][schluessel][0], "Sondermodell bei " + schluessel)
	pruefe_wahr(MeshyAuto.id_fuer("suv_gelaendewagen", 0.0, "nirako") == "auto_suv", "ohne Zuordnung der Grundtyp")
	# fahrbar: jedes Modell laesst sich in Karosserie und vier Raeder zerlegen
	for schluessel: String in daten["zuordnung"]:
		var teile := schluessel.split("/")
		for i in (daten["zuordnung"][schluessel] as Array).size():
			var w := (i + 0.5) / (daten["zuordnung"][schluessel] as Array).size()
			var id := MeshyAuto.id_fuer(teile[1], w, teile[0])
			var fahr := MeshyAuto.fahr_knoten(id, typen[teile[1]], Color.WHITE)
			pruefe_wahr(not fahr.is_empty() and fahr["raeder"].size() == 4, "vier Raeder " + id)
			if not fahr.is_empty():
				(fahr["modell"] as Node).free()
				for r: Node in (fahr["raeder"] as Dictionary).values():
					r.free()


func test_rocketbox_figuren_stehen_aufrecht_mit_beiden_clips() -> void:
	# AP148: jede Figur hat ein Skelett, die Clips zum Stehen und Gehen und steht in Menschengroesse auf den Fuessen.
	for i in Statist.ARTEN.size():
		var person := Statist.baue(i)
		var name: String = Statist.ARTEN[i]
		var skelett := person.find_children("*", "Skeleton3D", true, false)
		pruefe_gleich(skelett.size(), 1, "ein Skelett " + name)
		var ap := person.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for klipp in [Statist.KLIPP_STEHEN, Statist.KLIPP_GEHEN]:
			pruefe_wahr(ap.has_animation(klipp), "Clip %s bei %s" % [klipp, name])
		var sk := skelett[0] as Skeleton3D
		var lage := Transform3D.IDENTITY
		var k: Node = sk
		while k != person:
			lage = (k as Node3D).transform * lage
			k = k.get_parent()
		var kopf := (lage * sk.get_bone_global_rest(sk.find_bone("Bip01 Head")).origin).y
		pruefe_wahr(kopf > 1.3 and kopf < 1.9, "Kopfhoehe %s: %f" % [name, kopf])
		for klipp in [Statist.KLIPP_STEHEN, Statist.KLIPP_GEHEN]:
			var anim := ap.get_animation(klipp)
			var leer := 0
			for t in anim.get_track_count():
				if sk.find_bone(String(anim.track_get_path(t).get_concatenated_subnames())) < 0:
					leer += 1
			pruefe_gleich(leer, 0, "jede Spur trifft einen Knochen, %s %s" % [name, klipp])
		var netz := person.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
		for f in netz.mesh.get_surface_count():
			pruefe_wahr((netz.mesh.surface_get_material(f) as BaseMaterial3D).albedo_texture != null, "Textur %s Flaeche %d" % [name, f])
		person.free()


func test_baeume_aus_blattwerk_passen_in_die_alte_form() -> void:
	# AP149: jede ersetzte Baumart hat Stamm und Laub mit Textur, passt in Hoehe und Breite und bleibt guenstig.
	var alte := {"baum_probe": WeltRequisiten.laubbaum(0), "baum_breit": WeltRequisiten.laubbaum(1),
		"baum_birke": WeltRequisiten.laubbaum(2), "baum_linde": WeltRequisiten.linde(),
		"baum_fichte": WeltRequisiten.nadelbaum(), "baum_kiefer": WeltRequisiten.nadelbaum()}
	for id: String in alte:
		var alt: Mesh = alte[id]
		var neu := Laubwerk.passend(id, alt)
		pruefe_wahr(neu != null, "Laubwerk fuer " + id)
		if neu == null:
			continue
		pruefe_gleich(neu.get_surface_count(), 2, "Rinde und Laub " + id)
		var hoch := neu.get_aabb().end.y / alt.get_aabb().end.y
		var breit := neu.get_aabb().size.x / alt.get_aabb().size.x
		pruefe_wahr(hoch > 0.85 and hoch < 1.3, "Hoehe %s: %f" % [id, hoch])
		pruefe_wahr(breit > 0.6 and breit < 1.6, "Breite %s: %f" % [id, breit])
		var dreiecke := 0
		for f in neu.get_surface_count():
			var a := neu.surface_get_arrays(f)
			var idx: Variant = a[Mesh.ARRAY_INDEX]
			dreiecke += ((idx as PackedInt32Array).size() if idx != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
		pruefe_wahr(dreiecke > 100 and dreiecke < 1500, "Dreiecke %s: %d" % [id, dreiecke])
	pruefe_wahr(Laubwerk.passend("busch_rund", WeltRequisiten.busch()) == null, "andere Teile bleiben")


func test_himmel_folgt_tageszeit_und_wetter() -> void:
	# AP150: die drei Panoramen liegen am Himmel, Abend, Nacht und Regen blenden um; nachts sind auch die Berge dunkel.
	var eltern := Node3D.new()
	var env := Licht.baue(eltern)
	var hm := env.sky.sky_material as ShaderMaterial
	for name in ["tag_bild", "abend_bild", "regen_bild"]:
		pruefe_wahr(hm.get_shader_parameter(name) is Texture2D, "Himmelsbild " + name)
	WeltBerge.baue(eltern, karte)
	var berge := eltern.find_child("Bergkette", true, false) as MeshInstance3D
	var stoff := berge.material_override as StandardMaterial3D
	Licht.tageszeit(780.0)
	pruefe_wahr(float(hm.get_shader_parameter("anteil_abend")) < 0.05, "mittags Tageshimmel")
	pruefe_wahr(float(hm.get_shader_parameter("nacht")) < 0.01, "mittags nicht Nacht")
	var tag_hell := stoff.albedo_color.get_luminance()
	Licht.tageszeit(1110.0)
	pruefe_wahr(float(hm.get_shader_parameter("anteil_abend")) > 0.5, "abends Abendhimmel")
	Licht.tageszeit(1320.0)
	pruefe_wahr(float(hm.get_shader_parameter("nacht")) > 0.95, "nachts dunkel")
	pruefe_wahr(stoff.albedo_color.get_luminance() < tag_hell * 0.4, "Berge nachts dunkel")
	Licht.wetter(1.0, 0.0, 0.0)
	pruefe_gleich(float(hm.get_shader_parameter("anteil_regen")), 1.0, "Regendecke")
	Licht.tageszeit(780.0)
	pruefe_wahr(stoff.albedo_color.get_luminance() < tag_hell * 0.85, "Berge bei Regen grau (AP163)")
	Licht.wetter(0.0, 0.0, 0.0)
	Licht.tageszeit(720.0)
	pruefe_wahr(absf((hm.get_shader_parameter("mond_u") as Vector3).length() - 1.0) < 0.001, "Mond hat eine Richtung (AP163)")
	var spitze := 0.0  # AP163: keine flach gekappten Kuppen, die Kammhoehe erreicht den Anschlag nicht
	for i in 720:
		spitze = maxf(spitze, WeltBerge._kammwert(TAU * i / 720.0, [PI / 2.0, PI / 2.0, PI / 2.0, PI / 2.0, PI / 2.0]))
	pruefe_wahr(spitze <= 1.0 and WeltBerge._kammwert(0.0, [PI / 2.0, PI / 2.0, PI / 2.0, PI / 2.0, PI / 2.0]) > 0.99, "Kamm nutzt die volle Hoehe")
	# AP151: die Wolken ziehen, bleiben aber in der Naehe der Sonne (hoechstens 20 Grad)
	Licht.wolken_ziehen(60.0)
	var zug := float(hm.get_shader_parameter("zug"))
	Licht.wolken_ziehen(60.0)
	pruefe_wahr(absf(float(hm.get_shader_parameter("zug")) - zug) > 0.005, "Wolken ziehen")
	pruefe_wahr(absf(float(hm.get_shader_parameter("zug"))) <= 20.0 / 360.0 + 0.0001, "Zug begrenzt")
	eltern.free()



func test_meshy_haeuser_bekommen_putzfarben() -> void:
	# AP152: Putz je Haus in eigener Farbe, die Fototextur bleibt erhalten
	var form := MeshyForm.passend("haus_satteldach", BoxMesh.new(), "kiste", 180.0) as ArrayMesh
	var m := MeshyForm.verputzt(form).surface_get_material(0) as ShaderMaterial
	pruefe_wahr(m != null, "Putz-Material statt Einheitsweiss")
	for name in ["tex_farbe", "tex_normal", "tex_rm"]:
		pruefe_wahr(m.get_shader_parameter(name) is Texture2D, "Textur " + name)
	pruefe_wahr((karte["putzfarben"]["farben"] as Array).size() >= 4, "mehrere Putzfarben")


func test_hausmodelle_sind_vorhanden_und_werden_verputzt() -> void:
	# AP153: jedes Modell aus weltkarte.hausmodelle liegt vor und bekommt eine eigene Farbe
	var cfg: Dictionary = karte["hausmodelle"]
	var alle: Array = (cfg["siedlung"] as Array).duplicate()
	for art in ["flach", "dach"]:
		for region in cfg[art]:
			alle.append_array(cfg[art][region])
	for id in alle:
		pruefe_wahr(ResourceLoader.exists(MeshyForm.ORDNER + str(id) + ".glb"), "Modell " + str(id))
		pruefe_wahr(id in WeltBauer.PUTZ_HAEUSER or id == "haus_reihenhaus", "Farbe fuer " + str(id))


func test_haeuser_nach_grundriss() -> void:
	# AP154: ein freier Grundriss wird ein Haus, einer auf der Fahrbahn faellt weg, eine Halle bleibt eine Kiste
	var b := WeltBauer.new()
	b.karte = karte
	var s: Dictionary = karte["strassen"][0]
	var a := Vector2(s["linie"][0][0], s["linie"][0][1])
	var r := (Vector2(s["linie"][1][0], s["linie"][1][1]) - a).normalized()
	var mitte := a + r * 60.0
	var n := r.orthogonal()
	var frei := Vector2(-4000.0, 2500.0)
	b._echte_haeuser({}, [[mitte.x, mitte.y, 12, 10, n.x, n.y, 0, 0], [frei.x, frei.y, 12, 10, 0, 1, 0, 0],
		[frei.x + 100.0, frei.y, 40, 25, 0, 1, 20, 1]])
	pruefe_gleich(int(b.statistik["echte_haeuser"]), 2, "das Haus auf der Strasse fehlt")
	pruefe_gleich(b.gebaeude_boxen.size(), 2, "zwei Grundrisse belegt")
	pruefe_wahr(b._meshy_haus_id(frei, 7.0, "halle", false) == "", "Halle ohne Wohnhausmodell")
	b.free()
	# AP174: eine Garage (Art 2) wird kein Wohnhaus, steht aber da und haelt ihren Platz frei
	var g := WeltBauer.new()
	g.karte = karte
	g._kollision = StaticBody3D.new()
	g._echte_haeuser({}, [[frei.x, frei.y, 6, 5, 0, 1, 0, 2]])
	pruefe_gleich(int(g.statistik["echte_haeuser"]), 0, "Garage zaehlt nicht als Haus")
	pruefe_gleich(int(g.statistik["nebengebaeude"]), 1, "Garage steht")
	pruefe_gleich(g.gebaeude_boxen.size(), 1, "Garage haelt ihren Platz frei")
	g._kollision.free()
	g.free()
	var daten: Dictionary = lade_json("res://daten/kern/werlte_haeuser.json")
	pruefe_wahr((daten["haeuser"] as Array).size() > 4000, "Grundrisse in den Kerndaten")
	pruefe_wahr(str(daten["_quelle"]).contains("ODbL"), "Lizenz an den Daten")


func test_kein_gehweg_auf_der_eigenen_kurve() -> void:
	# AP154: in einer scharfen Kurve faellt das Gehwegstueck weg, das auf der eigenen Fahrbahn laege
	var b := WeltBauer.new()
	var s := {"id": "kurve", "breite": 6.0, "linie": [[0, 0], [50, 0], [50, 50]]}
	pruefe_wahr(b._in_eigener_kurve(Vector2(48.0, 4.2), s), "Stueck auf der Fahrbahn nach der Kurve")
	pruefe_wahr(not b._in_eigener_kurve(Vector2(20.0, 4.2), s), "gerade Strecke behaelt den Gehweg")
	b.free()


func test_garten_bleibt_neben_strasse_und_haus() -> void:
	# AP155: nichts vom Garten liegt auf Fahrbahn oder im Haus; vorn steht eine Grenze mit Oeffnung, hinten Gruen
	var b := WeltBauer.new()
	b.karte = karte.duplicate()
	b.karte["strassen"] = [{"id": "weg", "breite": 6.0, "linie": [[-5100, 2000], [-4900, 2000]], "netz": true}]
	var g := WeltGaerten.new(b)
	var haeuser := 0
	var vorn := 0
	var baeume := 0
	for i in 12:
		var m := Vector2(-5080.0 + i * 14.0, 2013.0)
		g._fein_dazu([Vector3(m.x, 0, m.y), Vector2(8, 10), PI * 0.5])
	for i in 12:
		var m := Vector2(-5080.0 + i * 14.0, 2013.0)
		var plan := g.grundstueck_plan({"m": m, "zur_strasse": Vector2(0, -1), "br": 8.0, "tf": 10.0, "region": "dorf", "echt": true})
		haeuser += 1
		vorn += 1 if not plan["vorn"].is_empty() else 0
		baeume += plan["baeume"].size()
		var punkte: Array = plan["buesche"] + plan["geraetehaus"] + plan["trampolin"]
		for s in plan["vorn"] + plan["grenzen"]:
			punkte.append(s[0])
		for bm in plan["baeume"]:
			punkte.append(bm[0])
		for p: Vector2 in punkte:
			pruefe_wahr(absf(p.y - 2000.0) >= 3.0, "nicht auf der Fahrbahn")
			pruefe_wahr(not g._am_haus(p, 0.0), "nicht im Haus")
		for s in plan["vorn"]:
			pruefe_wahr(absf((s[0] as Vector2).x - m.x) > 0.8, "Oeffnung vor der Tuer")
	pruefe_wahr(vorn >= haeuser / 2, "die meisten haben eine Grenze zur Strasse")
	pruefe_wahr(baeume >= haeuser, "im Schnitt mindestens ein Baum je Haus")
	b.free()


## AP161: unbewegte Teile mit gleichem Material werden ein Netz; alles Besondere bleibt, wie es ist.
func test_statisch_backen() -> void:
	var n := Node3D.new()
	var kiste := func(farbe: Color, ort: Vector3) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = BoxMesh.new()
		var m := StandardMaterial3D.new()
		m.albedo_color = farbe
		mi.material_override = m
		mi.position = ort
		n.add_child(mi)
		return mi
	kiste.call(Color.RED, Vector3.ZERO)
	kiste.call(Color.RED, Vector3(5, 0, 0))
	kiste.call(Color.BLUE, Vector3(9, 0, 0))
	(kiste.call(Color.RED, Vector3(0, 0, 7)) as MeshInstance3D).name = "Behalten"
	(kiste.call(Color.RED, Vector3(0, 0, 8)) as MeshInstance3D).visible = false
	pruefe_gleich(Statisch.backe(n), 1, "zwei rote werden eins")
	pruefe_gleich(n.get_child_count(), 4, "blau, benannt, unsichtbar und das Gebackene")
	var gebacken := n.get_child(3) as MeshInstance3D
	pruefe_nahe(gebacken.mesh.get_aabb().size.x, 6.0, 1e-4, "beide Lagen im Netz")
	n.free()


## AP161: die gemeinsame Fern-Kiste beginnt weit hinter der Meshy-Form und ueberlappt die Kiste je Modell, in jeder Stufe.
func test_haus_fern_ueberlappt() -> void:
	for f: float in [0.6, 0.8, 1.0, 1.4]:
		var g := WeltBauer.haus_fern_grenzen(f)
		var ende_meshy := WeltBauer.MESHY_HAUS_NAH * f + WeltBauer.NAH_KACHEL * WeltBauer.NAH_RAND
		var beginn_gemeinsam := float(g[1]) * f + WeltBauer.NAH_KACHEL * WeltBauer.NAH_RAND
		var ende_je_modell := float(g[0]) * f + WeltBauer.NAH_KACHEL * 0.7
		pruefe_wahr(beginn_gemeinsam - ende_meshy >= WeltBauer.HAUS_MITTEN_M + WeltBauer.HAUS_BLENDE_M - 0.01, "keine Kiste ueber dem Haus (%.1f)" % f)
		pruefe_wahr(ende_je_modell - beginn_gemeinsam >= WeltBauer.HAUS_MITTEN_M + WeltBauer.HAUS_BLENDE_M - 0.01, "keine Luecke (%.1f)" % f)

