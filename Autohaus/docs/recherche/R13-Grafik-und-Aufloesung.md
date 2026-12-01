# R13 – Grafik und Auflösung in Godot 4.7 (Recherche 2026-12-01)

**Auftrag des Inhabers:** „Grafik und Auflösung viel besser machen, im Internet nach 100 Seiten suchen, wie man das mit Claude Code macht.“
**Vorgehen:** vier parallele Recherchen mit zusammen etwa 110 ausgewerteten Quellen (Godot-Doku als Quelltext auf GitHub, Godot-Klassenreferenz 4.7.2, Pull Requests, Foren, Shader-Sammlungen, Fachartikel). Einige Seiten (docs.godotengine.org, godotshaders.com, forum.godotengine.org) ließ das Netzwerk dieser Umgebung nicht zu; dort stammen die Angaben aus Suchauszügen und sind unten als **[Auszug]** markiert. Alle Werte sind Startwerte zum Abstimmen, nicht im Spiel gemessen, sofern nicht „umgesetzt“ dabei steht.

## 1. Kantenglättung und Auflösung

- **Umgesetzt (AP64):** MSAA 4x (`rendering/anti_aliasing/quality/msaa_3d=2`) plus **SMAA** (`screen_space_aa=2`, seit 4.5). Für kantige Kistenhäuser ist das schärfer als TAA, das leicht verwischt. Debanding an (`use_debanding`), wichtig bei untexturierten Flächen und Dunst.
- **Auflösung:** Mit `stretch/mode="canvas_items"` rendert die 3D-Welt schon in der echten Fensterauflösung; 1440p und 4K sind damit nativ. **Umgesetzt:** Fenster startet maximiert (`window/size/mode=2`).
- **Supersampling** für „Ultra“: `rendering/scaling_3d/scale=2.0` mit Bilinear entspricht 4x SSAA (sehr teuer). Für schwache Rechner: FSR1 bei 0,77 oder FSR2 bei 0,67 (`scaling_3d/mode`).
- **Anisotrope Filterung umgesetzt:** Stufe 4 statt 2 (`anisotropic_filtering_level`).

## 2. Licht, Tonemapping, Schatten

- **Umgesetzt:** Tonemapping **AgX** (seit 4.4, Kontrastregler seit 4.6) statt ACES, `tonemap_agx_contrast=1,4`. AgX hält Farbtöne in hellen Flächen; Kontrast über AgX statt `adjustment_contrast`, das Farbtöne verschiebt.
- **Umgesetzt:** Luftperspektive des Nebels 0,6 statt 0,35. Laut Recherche ist das der größte Tiefengewinn je Rechenzeit.
- **Umgesetzt:** Schattenkarte 8192, Filterstufe „Soft Medium“ (3), Übergänge zwischen den Schattenstufen gemischt (`directional_shadow_blend_splits`).
- **SDFGI** ist die einzige Global Illumination für zur Laufzeit gebaute Welten. Meshes brauchen `gi_mode = Static`, und nach dem Bau muss SDFGI einmal aus- und wieder eingeschaltet werden. Teuer, darum nur für „Ultra“. VoxelGI und LightmapGI passen nicht, weil die Welt erst beim Start entsteht.
- **SSAO** ist an und gibt die Kontaktschatten zwischen Häusern und Boden. SSIL und volumetrischer Nebel kommen nur in „Hoch“ und „Ultra“.

## 3. Autos

- **Form vor Material:** Was Autos als Autos erkennbar macht, ist die Silhouette:
  - getrennte Kabine mit Säulen
  - ausgeschnittene Radläufe mit dunklem Radhaus
  - Schulterkante
  - flache Seitenwand
  - **Umgesetzt (AP64):** neuer Karosseriebau aus Unterbau und Fensterhaus, einzelne Scheiben.
- **Lack:** Klarlack mit niedriger Rauheit (0,02–0,08), Grundschicht metallisch 0,4–0,7 bei Metalliclack. Ein eigener Lackshader (Farbwechsel nach Blickwinkel, Flakes im Objektraum) ist als nächster Schritt möglich **[Auszug]**.
- **Spiegelungen machen den Lack:**
  - **ReflectionProbe** im Schauraum: `box_projection`, Update „Once“.
  - Draußen: eine große Probe über dem Hof.
  - Dazu „Lichtkarten“ (leuchtende Streifen an der Decke) für die typischen Glanzlinien **[Auszug]**.
- **Schatten unter dem Auto:** ein dunkler, weicher Fleck (Decal oder Quad); SSAO an den Radhäusern.
- **Kamera:** Für Nahansichten wirken 50–85 mm Brennweite natürlicher (`CameraAttributesPhysical`). Weitwinkel nah am Auto bläht die Front auf.

## 4. Welt im Modellbau-Stil

Die folgenden Tricks kosten zur Laufzeit nichts:
- **Vertex-AO:** Wände unten und Kronen unten abdunkeln, schon beim Bau.
- **Kugelnormalen für Baumkronen:** Mehrere Ballen schattieren wie eine weiche Masse.
- **Fenster-Hash im Fassaden-Shader:** abends zufällig beleuchtete Fenster, je Haus verschieden.
- **Interior Mapping:** Räume hinter Fenstern, ein Strahl-Box-Test je Pixel.
- **Grundriss-AO-Textur unter Häusern und Bäumen:** eine Leseoperation im Bodenshader.

Weitere Ergebnisse:
- **Wasser:** Tiefe nach Beer-Lambert, Schaum an Kanten, Fresnel, zwei laufende Normalen. Achtung: Seit 4.3 ist der Tiefenpuffer umgekehrt (Reverse-Z); viele ältere Wassershader zeigen dadurch falschen Schaum.
- **Himmel:** eigener Sky-Shader mit Wolken im Halb- oder Viertelauflösungs-Durchgang. `TIME` im Sky-Shader erneuert die Spiegelungen jedes Bild.
- **Stil:** eine Palette mit 12–20 Farben, Stadt entsättigt, Autos und Hof gesättigt (wie in Mini Motorways).

## 5. Leistung

- MultiMesh wird nur als Ganzes ausgeblendet, darum in Kacheln teilen. **Umgesetzt in AP63:** 200‑m‑Kacheln, weil die Sichtweite sonst ganze Weltobjekte verschluckte.
- Occluder lassen sich zur Laufzeit bauen (`ArrayOccluder3D`, `BoxOccluder3D`), je Gebäude eine Box.
- Automatisches Instancing gibt es nur in Forward+ und nur bei gleichem Mesh und gleichem Material-Objekt.
- Shader-Ruckler: Seit 4.4 gibt es Ubershader. MSAA zur Laufzeit zu ändern kompiliert neu; Grafikoptionen darum nur im Menü ändern.

## 6. Mit Claude Code arbeiten

- Bildschleife mit festen Kamerapunkten, Bild speichern, ansehen, verbessern. Das macht dieses Projekt schon mit `--welt-bilder`, `--auto-bilder` und `--ausbau-bilder`.
- MCP-Server für Godot (godot-mcp-runtime, godot-ai, godot-forge) liefern Bilder und Szenenbaum aus dem laufenden Spiel. Sie brauchen ein Display oder einen Editor.
- **Umgesetzt:** Software-Vulkan (lavapipe, Paket `mesa-vulkan-drivers`) im Container. Damit zeigen die Prüfbilder erstmals den echten Forward+-Renderer mit SSAO, Glow und AgX statt nur den OpenGL-Ersatz. Das endgültige Urteil braucht trotzdem eine echte Grafikkarte.
- Häufige KI-Fehler bei Godot sind APIs aus Godot 3 (`yield`, `rand_range`). Die Projekt-Skills legen darum Godot 4.7 fest.

## 7. Quellen (Auswahl der rund 110 ausgewerteten Seiten)

### Godot-Dokumentation und Klassenreferenz
- godot-docs (GitHub, master): `3d_antialiasing.rst`, `resolution_scaling.rst`, `multiple_resolutions.rst`, `introduction_to_global_illumination.rst`, `using_sdfgi.rst`, `using_voxel_gi.rst`, `reflection_probes.rst`, `environment_and_post_processing.rst`, `lights_and_shadows.rst`, `volumetric_fog.rst`, `3d_rendering_limitations.rst`, `physical_light_and_camera_units.rst`, `occlusion_culling.rst`, `optimizing_3d_performance.rst`, `using_multimesh.rst`, `visibility_ranges.rst`, `mesh_lod.rst`, `pipeline_compilations.rst`, `command_line_tutorial.rst`, `upgrading_to_godot_4.6.rst`, `upgrading_to_godot_4.7.rst`. Alle unter https://github.com/godotengine/godot-docs
- Klassenreferenz 4.7.2 (ProjectSettings, Viewport, Environment, DirectionalLight3D, Light3D, CameraAttributes, CameraAttributesPractical): https://github.com/godotengine/godot/tree/4.7.2-stable/doc/classes
- Grafikoptionen-Demo: https://github.com/godotengine/godot-demo-projects/blob/master/3d/graphics_settings/settings.gd

### Godot-Engine: Pull Requests
- SMAA: https://github.com/godotengine/godot/pull/102330
- AgX-Regler: https://github.com/godotengine/godot/pull/106940
- FSR 2.2: https://github.com/godotengine/godot/pull/81197
- HDDAGI (Entwurf): https://github.com/godotengine/godot/pull/86267

### Godot-Werkzeuge und MCP-Server
- 3D-LUT-Demo: https://github.com/calinou/godot-3d-lut-demo
- MCP-Server:
  - https://github.com/Erodenn/godot-mcp-runtime
  - https://github.com/hi-godot/godot-ai
  - https://github.com/gregario/godot-forge
- Gras:
  - https://github.com/2Retr0/GodotGrass
  - https://hexaquo.at/pages/grass-rendering-series-part-3-animating-and-interacting-with-grass-in-godot/
  - https://hexaquo.at/pages/grass-rendering-series-part-4-level-of-detail-tricks-for-infinite-plains-of-grass-in-godot/

### Shader-Sammlungen [Auszug]
- Lack: https://godotshaders.com/shader/automotive-paint/
- Glas: https://godotshaders.com/shader/pbr-glass/
- Interior Mapping: https://godotshaders.com/shader/interior-mapping-shader/
- Wasser:
  - https://godotshaders.com/shader/stylized-water-for-godot-4-x
  - https://godotshaders.com/shader/water-shader-3d-godot-4-3/
- Pfützen: https://godotshaders.com/shader/rain-puddles-v1/
- Kacheln brechen:
  - https://godotshaders.com/shader/stochastic-hex-tiling-mikkelsens-adaptation/
  - https://godotshaders.com/shader/triplanar-stochastic-terrain-shader/
- Konturen: https://godotshaders.com/shader/post-process-outline-depth-normal/
- Bäume: https://godotshaders.com/shader/stylized-fluffy-tree-leaves/

### Fachartikel zu Gestaltung, Lack und Fahrzeugen
- Prozedurale Gestaltung:
  - https://www.gamedeveloper.com/game-platforms/how-townscaper-works-a-story-four-games-in-the-making
  - https://80.lv/articles/exclusive-tiny-glade-developers-discuss-bevy-proceduralism-publishers-cozy-games
  - https://80.lv/articles/procedural-windows-in-pounce-light-s-tiny-glade-get-an-upgrade/
- Interior Mapping: https://gamedeveloper.com/programming/interior-mapping-rendering-real-rooms-without-geometry
- Licht und Schatten mit wenig Rechenzeit:
  - https://iquilezles.org/articles/pervertexao
  - https://cescg.org/wp-content/uploads/2021/03/Nguyenova-Rendering-Wet-Roads-in-Driving-Simulations-1.pdf
- Fahrzeuglicht:
  - https://documentation.beamng.com/modding/vehicle/sections/glowmaps/
  - https://www.lightmap.co.uk/blog/lighting-for-automotive-rendering/
  - https://www.unrealengine.com/tech-blog/how-to-set-up-automotive-studio-lighting-in-unreal-engine
- Lack in anderen Engines:
  - https://dev.epicgames.com/documentation/unreal-engine/using-dual-normals-with-clear-coat-in-unreal-engine
  - https://dev.epicgames.com/documentation/en-us/unreal-engine/automotive-materials-pack-in-unreal-engine
- Materialwerte: https://www.adobe.com/learn/substance-3d-designer/web/the-pbr-guide-part-2
- Fotografie:
  - https://www.diyphotography.net/how-focal-length-and-subject-distance-affects-car-photography/
  - https://fstoppers.com/automotive/studio-lighting-cars-2649
- Stilfragen:
  - https://bugnet.io/blog/low-poly-3d-a-style-guide-for-small-teams
  - https://80.lv/articles/tips-on-setting-stylized-geometry-coloring
  - https://blog.playstation.com/2021/08/05/crafting-a-tiny-open-world-a-look-behind-the-scenes-at-the-creation-of-a-short-hike/
  - https://miketendo64.com/2022/08/14/interview-mini-motorways/

### Claude Code
- https://code.claude.com/docs/en/best-practices [Auszug]

### Foren [Auszug]
- https://forum.godotengine.org/t/tutorial-realistic-lighting-in-godot-4/87219
- https://forum.godotengine.org/t/best-approach-for-rendering-a-procedurally-generated-forest-with-thousands-of-trees-in-godot-4-7/141770
- https://forum.godotengine.org/t/how-can-i-create-realistic-rain-puddles/120193
