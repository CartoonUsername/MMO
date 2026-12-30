class_name Einstellungen
extends RefCounted
## Einstellungen des Spielers (user://einstellungen.cfg): Sprache, Lautstaerke, Vollbild, Einstieg uebersprungen.
## Keine Spielregel; der Spielstand bleibt davon unberuehrt.

const PFAD := "user://einstellungen.cfg"
const VORGABEN := {"sprache": "de", "lautstaerke": 0.8, "vollbild": false, "einstieg_uebersprungen": false,
	"schriftgroesse": 1.0, "dialoge": "kurz", "messung_lokal": false, "grafik": "ultra",
	"grafik_stand": 2}  # 2 seit AP159: davor stand "hoch" als Vorgabe ungefragt in jeder gespeicherten Datei

## Grafikstufen (AP66, Recherche R13; Vorschlag Claude 2026-12-01). Hoch entspricht den Projekteinstellungen; Vorgabe ist
## seit AP159 (V78) Ultra.
## msaa: 0 aus, 1 = 2x, 2 = 4x. skala < 1 nutzt FSR (nur Forward+), > 1 rechnet mit Ueberabtastung. sicht: Faktor auf
## die Sichtweite der Kleinteile in der Welt. Optik und Leistung, keine Spielregel.
const GRAFIKSTUFEN := ["niedrig", "mittel", "hoch", "ultra"]
const GRAFIK := {
	"niedrig": {"msaa": 0, "smaa": false, "skala": 0.77, "schatten": 2048, "filter": 1, "ssao": false, "ssao_q": 0,
		"glow": false, "ssil": false, "sicht": 0.6},
	"mittel": {"msaa": 1, "smaa": true, "skala": 1.0, "schatten": 4096, "filter": 2, "ssao": true, "ssao_q": 1,
		"glow": true, "ssil": false, "sicht": 0.8},
	"hoch": {"msaa": 2, "smaa": true, "skala": 1.0, "schatten": 8192, "filter": 3, "ssao": true, "ssao_q": 2,
		"glow": true, "ssil": true, "sicht": 1.0},  # AP119: SSIL (Streulicht im Bildraum, nur Forward+) schon ab hoch
	"ultra": {"msaa": 2, "smaa": true, "skala": 1.5, "schatten": 8192, "filter": 4, "ssao": true, "ssao_q": 3,
		"glow": true, "ssil": true, "sicht": 1.4},
}


static func grafik(werte: Dictionary = {}) -> Dictionary:
	var w := werte if not werte.is_empty() else lade()
	return GRAFIK.get(str(w.get("grafik", VORGABEN["grafik"])), GRAFIK[VORGABEN["grafik"]])


## Wendet die Grafikstufe auf das Hauptfenster und den RenderingServer an. Im Kompatibilitaetsmodus (OpenGL) nur MSAA
## und Schatten; SMAA, FSR und Ueberabtastung gibt es dort nicht.
static func grafik_anwenden(werte: Dictionary = {}) -> void:
	var g := grafik(werte)
	var baum := Engine.get_main_loop() as SceneTree
	if baum == null:
		return
	var vp := baum.root
	var forward := RenderingServer.get_current_rendering_method() != "gl_compatibility"  # text-ok: Name des Renderers
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][int(g["msaa"])]
	if forward:
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if g["smaa"] else Viewport.SCREEN_SPACE_AA_FXAA
		var skala := float(g["skala"])
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if skala < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = skala
	RenderingServer.directional_shadow_atlas_set_size(int(g["schatten"]), true)
	RenderingServer.directional_soft_shadow_filter_set_quality(int(g["filter"]))



static func lade(pfad: String = PFAD) -> Dictionary:
	var werte: Dictionary = VORGABEN.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(pfad) == OK:
		for k in VORGABEN:
			werte[k] = cfg.get_value("spieler", k, VORGABEN[k])
		if not cfg.has_section_key("spieler", "grafik_stand") and werte["grafik"] == "hoch":
			werte["grafik"] = VORGABEN["grafik"]  # AP159: alte Vorgabe, keine Wahl des Spielers
	return werte


static func speichere(werte: Dictionary, pfad: String = PFAD) -> bool:
	var cfg := ConfigFile.new()
	for k in VORGABEN:
		cfg.set_value("spieler", k, werte.get(k, VORGABEN[k]))
	return cfg.save(pfad) == OK


static func setze(schluessel: String, wert: Variant, pfad: String = PFAD) -> void:
	var w := lade(pfad)
	w[schluessel] = wert
	speichere(w, pfad)


## Wendet Sprache, Lautstaerke und Vollbild an (Hauptmenue, Pause, Spielstart).
static func anwenden(werte: Dictionary = {}) -> void:
	var w := werte if not werte.is_empty() else lade()
	T.setze_sprache(str(w["sprache"]))
	var bus := AudioServer.get_bus_index("Master")  # text-ok: Name des Audiobusses
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.0001, float(w["lautstaerke"]))))
	grafik_anwenden(w)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if w["vollbild"] else DisplayServer.WINDOW_MODE_WINDOWED)
