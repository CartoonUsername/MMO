class_name Licht
extends RefCounted
## Licht "Modellhof" fuer Welt und Autostudio (Kap. 05; Vorschlag Claude 2026-12-01): tief stehende, warme
## Nachmittagssonne, Himmel mit warmem Horizont, leichter Dunst fuer Tiefe. Gibt das Environment zurueck.


static func baue(eltern: Node) -> Environment:
	# Licht "Modellhof" (Kap. 05): tief stehende, warme Nachmittagssonne, Himmel mit warmem Horizont, leichter Dunst
	# fuer Tiefe. Vorschlag Claude 2026-12-01; vorher flaches Mittagslicht, das alles grau wirken liess.
	var umgebung := WorldEnvironment.new()
	var env := Environment.new()
	var himmel := Sky.new()
	var hm := ProceduralSkyMaterial.new()
	hm.sky_top_color = Color(0.26, 0.42, 0.66)
	hm.sky_horizon_color = Color(0.82, 0.80, 0.74)
	hm.sky_curve = 0.12
	hm.ground_horizon_color = Color(0.62, 0.56, 0.46)
	hm.ground_bottom_color = Color(0.30, 0.28, 0.24)
	hm.sun_angle_max = 20.0
	himmel.sky_material = hm
	env.background_mode = Environment.BG_SKY
	env.sky = himmel
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR  # neutral: der blaue Himmel faerbte alles mintgruen
	env.ambient_light_color = Color(0.62, 0.66, 0.74)  # Schatten etwas kuehl, die Sonne warm
	env.ambient_light_energy = 0.75
	# AgX (Godot 4.4+, Kontrast seit 4.6) haelt Farbtoene in hellen Flaechen besser als ACES; Recherche 2026-12-01
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.1
	env.tonemap_agx_contrast = 1.4
	env.fog_enabled = true
	env.fog_density = 0.00045
	env.fog_light_color = Color(0.80, 0.80, 0.78)
	env.fog_sun_scatter = 0.12
	env.fog_aerial_perspective = 0.6  # Ferne nimmt die Himmelsfarbe an: mehr Tiefe fuer wenig Kosten
	var g := Einstellungen.grafik()  # Grafikstufe (AP66)
	env.ssao_enabled = bool(g["ssao"])
	RenderingServer.environment_set_ssao_quality(int(g["ssao_q"]), int(g["ssao_q"]) < 2, 0.5, 2, 50.0, 300.0)
	env.ssil_enabled = bool(g["ssil"])  # Kontaktschatten an Hauskanten und unter Autos (Forward+; im Kompatibilitaetsmodus ohne Wirkung)
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.6
	env.glow_enabled = bool(g["glow"])
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.06
	env.adjustment_contrast = 1.0  # Kontrast kommt aus AgX, adjustment_contrast verschiebt Farbtoene
	umgebung.environment = env
	eltern.add_child(umgebung)
	var sonne := DirectionalLight3D.new()
	sonne.rotation_degrees = Vector3(-34, -38, 0)
	sonne.light_color = Color(1.0, 0.92, 0.80)
	sonne.light_energy = 1.35
	sonne.shadow_enabled = true
	sonne.shadow_blur = 1.5
	sonne.directional_shadow_max_distance = 160.0
	sonne.directional_shadow_blend_splits = true  # keine sichtbaren Kanten zwischen den Schattenstufen
	eltern.add_child(sonne)
	return env
