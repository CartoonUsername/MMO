// AP152 (V70, Vorschlag Claude): Meshy-Haeuser mit eigener Putzfarbe je Haus. Die Instanzfarbe faerbt nur helle, wenig
// bunte Stellen der Fototextur (Putz); Dachziegel, Holz, Fensterglas und dunkle Teile bleiben wie sie sind.
// AP157 (V76, Vorschlag Claude): darueber echte Materialien aus CC0-Fotos. Nach Farbe und Neigung der Flaeche werden
// Dach (Dachziegel), rote Waende (Mauerziegel), dunkles Holz (Bretter), Putz (Koernung) und Fenster (Glas) erkannt;
// die Kacheln liegen in Metern am Haus an. Ohne Texturen (mit_satz = 0) bleibt alles wie vorher.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D tex_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_rm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;  // G rau, B Metall

uniform float mit_satz = 0.0;
uniform float wand_ist_ziegel = 0.0;  // Backsteinhaus: helle Wandflaechen der Vorlage sind Mauerwerk
uniform vec4 mass = vec4(1.0, 1.5, 2.0, 1.5);  // Kachel in Metern: Ziegel, Dach, Putz, Holz
uniform sampler2D ziegel_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ziegel_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ziegel_rau : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dach_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dach_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dach_rau : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D putz_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D putz_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D putz_rau : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D holz_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D holz_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D holz_rau : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

global uniform float wolkenschatten;

varying flat vec3 putz;
varying vec3 welt;
varying vec3 lokal;           // Meter ab Hausmitte, Weltachsen
varying flat vec3 achse_x;    // Hausachsen in der Welt
varying flat vec3 achse_z;
varying flat float hoehe;
varying flat float zufall_haus;

float zufall(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(zufall(i), zufall(i + vec2(1, 0)), u.x), mix(zufall(i + vec2(0, 1)), zufall(i + vec2(1, 1)), u.x), u.y);
}
// Wolkenschatten wie in boden.gdshader und fassade.gdshader (AP100)
float wolken_schatten(vec2 p, float zeit) {
	vec2 q = p * 0.0028 + vec2(zeit * 0.016, zeit * 0.006);
	return smoothstep(0.50, 0.64, rauschen(q));
}

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lokal = welt - MODEL_MATRIX[3].xyz;
	achse_x = normalize(MODEL_MATRIX[0].xyz);
	achse_z = normalize(MODEL_MATRIX[2].xyz);
	hoehe = length(MODEL_MATRIX[1].xyz);
	zufall_haus = zufall(floor(MODEL_MATRIX[3].xz));
	vec3 c = COLOR.rgb;  // sRGB wie in den Daten, hier linear gemacht
	putz = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

float helligkeit(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

void fragment() {
	vec3 t = texture(tex_farbe, UV).rgb;
	float hell = helligkeit(t);
	float groesst = max(t.r, max(t.g, t.b));
	float bunt = (groesst - min(t.r, min(t.g, t.b))) / max(groesst, 0.001);
	float wand = smoothstep(0.22, 0.38, hell) * (1.0 - smoothstep(0.28, 0.45, bunt));
	vec3 f = t * mix(vec3(1.0), putz * 1.12, wand * (1.0 - wand_ist_ziegel));  // Putz etwas heller als die Vorlage
	vec3 rm = texture(tex_rm, UV).rgb;
	float rau = rm.g;
	float metall = rm.b;
	float ersetzt = 0.0;  // Anteil, in dem die Normalenkarte der Vorlage wegfaellt

	if (mit_satz > 0.5) {
		// Flaechennormale der Welt: glatt fuer die Art der Flaeche, je Dreieck fuer die Lage der Kachel
		vec3 glatt = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		vec3 kante = normalize(cross(dFdx(welt), dFdy(welt)));
		kante *= sign(dot(kante, glatt) + 0.0001);
		// die Dreiecksnormale stimmt auch bei ungleich gestreckten Haeusern, die glatte nicht
		float steil = abs(kante.y);
		float senkrecht = 1.0 - smoothstep(0.35, 0.55, steil);
		float dach = smoothstep(0.30, 0.45, steil) * (1.0 - smoothstep(0.985, 0.998, steil))
				* smoothstep(-0.22, -0.08, lokal.y / hoehe);
		float rot = smoothstep(1.5, 1.9, t.r / max(t.g, 0.001)) * smoothstep(0.045, 0.08, hell)
				* (1.0 - smoothstep(0.35, 0.5, hell)) * smoothstep(0.40, 0.55, bunt);
		float mauer = max(rot, wand_ist_ziegel * smoothstep(0.08, 0.16, hell) * (1.0 - smoothstep(0.62, 0.75, hell)));
		float ziegel = mauer * senkrecht * (1.0 - dach);
		float holz = smoothstep(1.15, 1.40, t.r / max(t.g, 0.001)) * smoothstep(0.35, 0.50, bunt)
				* (1.0 - smoothstep(0.08, 0.14, hell)) * smoothstep(0.004, 0.012, hell) * (1.0 - ziegel) * (1.0 - dach);
		float glas = senkrecht * (1.0 - smoothstep(0.035, 0.075, hell)) * step(t.r * 0.95, t.b) * (1.0 - holz);
		float putzflaeche = wand * senkrecht * (1.0 - ziegel) * (1.0 - holz) * (1.0 - wand_ist_ziegel);

		vec3 u_achse = abs(dot(kante, achse_x)) > abs(dot(kante, achse_z)) ? achse_z : achse_x;
		float u = dot(lokal, u_achse) + zufall_haus * 7.0;
		vec2 uv_wand = vec2(u, -lokal.y);
		vec2 uv_dach = vec2(u, -lokal.y / max(length(kante.xz), 0.35));  // Laenge entlang der Dachschraege
		vec3 ton = clamp(t / max(hell, 0.02), vec3(0.6), vec3(1.6));     // Farbstich der Vorlage

		vec3 zf = texture(ziegel_farbe, uv_wand / mass.x).rgb * (0.85 + 0.35 * zufall_haus);
		vec3 df = texture(dach_farbe, uv_dach / mass.y).rgb * mix(vec3(1.0), ton, 0.35) * (0.9 + 0.6 * zufall_haus);
		vec3 pf = texture(putz_farbe, uv_wand / mass.z).rgb;
		vec3 hf = texture(holz_farbe, uv_wand.yx / mass.w).rgb * mix(vec3(1.0), ton, 0.5) * 1.5;
		float koernung = helligkeit(pf) / max(helligkeit(textureLod(putz_farbe, uv_wand, 16.0).rgb), 0.01);

		f *= mix(1.0, clamp(koernung, 0.82, 1.18), putzflaeche);
		f = mix(f, zf, ziegel);
		f = mix(f, df, dach);
		f = mix(f, hf, holz);
		f = mix(f, t * 0.45 + vec3(0.008, 0.014, 0.024), glas);

		// Spritzwasser am Sockel und Laeufer im Putz
		float ueber_boden = lokal.y + hoehe * 0.5;
		float fleck = rauschen(vec2(u * 2.3, ueber_boden * 5.0));
		f *= 1.0 - senkrecht * (1.0 - glas) * (1.0 - smoothstep(0.1, 0.9, ueber_boden)) * (0.10 + 0.14 * fleck);
		f *= 1.0 - putzflaeche * 0.07 * smoothstep(0.55, 0.85, rauschen(vec2(u * 3.0, ueber_boden * 0.35)));

		rau = mix(rau, texture(putz_rau, uv_wand / mass.z).r, putzflaeche);
		rau = mix(rau, texture(ziegel_rau, uv_wand / mass.x).r, ziegel);
		rau = mix(rau, texture(dach_rau, uv_dach / mass.y).r, dach);
		rau = mix(rau, texture(holz_rau, uv_wand.yx / mass.w).r, holz);
		rau = mix(rau, 0.06, glas);
		metall *= 1.0 - max(max(ziegel, dach), max(holz, glas));
		SPECULAR = mix(0.5, 0.8, glas);

		// Relief: Kachel-Normalen ueber die Flaechennormale legen (T = u-Richtung, B = hangaufwaerts)
		vec3 b = normalize(vec3(0.0, 1.0, 0.0) - kante * kante.y + vec3(0.0001));
		vec2 n_ziegel = texture(ziegel_normal, uv_wand / mass.x).rg * 2.0 - 1.0;
		vec2 n_dach = texture(dach_normal, uv_dach / mass.y).rg * 2.0 - 1.0;
		vec2 n_putz = texture(putz_normal, uv_wand / mass.z).rg * 2.0 - 1.0;
		vec2 n = n_ziegel * ziegel * 1.1 + n_dach * dach * 1.3 + n_putz * putzflaeche * 0.3;
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(u_achse * n.x + b * n.y, 0.0)).xyz);
		ersetzt = max(max(ziegel, dach), max(glas, putzflaeche * 0.6));
	}

	ALBEDO = f * (1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME));
	ROUGHNESS = rau;
	METALLIC = metall;
	NORMAL_MAP = texture(tex_normal, UV).rgb;
	NORMAL_MAP_DEPTH = 1.0 - ersetzt;
}
