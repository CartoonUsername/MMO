// Hochhaeuser (AP177, AP178; Vorschlag Claude): vier Fassadenarten je Turm (Alpha der Instanzfarbe: 0 Glasvorhang,
// 0,25 Glas mit senkrechten Lamellen, 0,5 Bandfenster, 0,75 Stein mit Lochfenstern), Technikgeschosse, Abschlussband
// unter jeder Dachkante, verglaste Eingangshalle, im Glas gespiegelter Himmel mit Wolken und Stadtrand. Lamellen- und
// Steintuerme nutzen CC0-Foto-Fassaden (texturen/turm_a und turm_b: 12 Stockwerke je 42-m-Kachel).
shader_type spatial;

uniform float geschoss = 3.5;  // Meter je Stockwerk
global uniform float abend;
global uniform float schnee;
global uniform float nass;
uniform float mit_turm_a = 0.0;
uniform sampler2D tex_turm_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_turm_a_rau : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mit_turm_b = 0.0;
uniform sampler2D tex_turm_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_turm_b_rau : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 welt;
varying vec3 normale;
varying flat vec3 mitte;
varying flat float stil;
varying float oben;  // Meter unter der Oberkante dieses Bauteils
varying vec3 ton;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normale = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	mitte = floor(MODEL_MATRIX[3].xyz);
	oben = (0.5 - VERTEX.y) * length(MODEL_MATRIX[1].xyz);
	stil = floor(COLOR.a * 4.0 + 0.5);
	vec3 c = COLOR.rgb;
	ton = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

// Was sich in einer Scheibe spiegelt: Himmel mit Wolken, darunter eine gezackte Stadtsilhouette und Boden.
vec3 spiegelbild(vec3 r) {
	vec3 himmel = mix(vec3(0.62, 0.66, 0.72), vec3(0.20, 0.36, 0.62), clamp(r.y * 1.8, 0.0, 1.0));
	float winkel = atan(r.x, r.z);
	float wolke = rauschen(vec2(winkel * 3.0, r.y * 9.0)) * 0.6 + rauschen(vec2(winkel * 9.0, r.y * 24.0)) * 0.4;
	himmel = mix(himmel, vec3(0.82, 0.80, 0.80), smoothstep(0.52, 0.75, wolke) * step(0.0, r.y) * 0.8);
	float kante = 0.02 + 0.16 * hash(vec2(floor(winkel * 14.0), 3.0));
	vec3 stadt = mix(vec3(0.10, 0.11, 0.13), vec3(0.24, 0.22, 0.20), hash(vec2(floor(winkel * 14.0), 9.0)));
	return r.y < kante ? stadt : himmel;
}

void fragment() {
	float wand = 1.0 - step(0.5, abs(normale.y));
	vec3 tangente = normalize(cross(vec3(0.0, 1.0, 0.0), normale + vec3(0.0001)));
	float lauf = dot(welt - mitte, tangente);
	float achse = stil < 0.5 ? 1.8 : (stil < 1.5 ? 1.5 : (stil < 2.5 ? 3.0 : 2.4));
	vec2 z = vec2(lauf / achse, welt.y / geschoss);
	vec2 zelle = fract(z);
	vec2 id = floor(z);
	// In der Ferne werden feine Linien zum Mittelwert, sonst flimmert es
	float nah = clamp(1.0 - max(fwidth(z).x, fwidth(z).y) * 3.0, 0.0, 1.0);
	float zufall = hash(id + mod(mitte.xz, 97.0));
	vec3 blick = normalize(welt - INV_VIEW_MATRIX[3].xyz);
	float flach = pow(1.0 - clamp(abs(dot(blick, normale)), 0.0, 1.0), 3.0);
	// Scheiben stehen nie ganz eben: je Feld leicht verdrehte Spiegelung
	vec3 r = reflect(blick, normalize(normale + (vec3(zufall, hash(id + 7.0), hash(id + 3.0)) - 0.5) * 0.05 * nah));
	vec3 glas = mix(ton * 0.55, spiegelbild(r), 0.42 + 0.5 * flach);
	glas *= mix(1.0, 0.88 + 0.24 * zufall, nah);
	glas = mix(glas, vec3(0.66, 0.63, 0.55), step(0.86, zufall) * step(0.62, zelle.y) * nah);  // Jalousie halb unten
	vec3 metall = mix(ton, vec3(0.72, 0.73, 0.75), 0.75);
	vec3 rest = vec3(0.0);  // Farbe der undurchsichtigen Teile
	float dicht = 0.0;      // Anteil undurchsichtig
	if (stil < 0.5) {  // Glasvorhang: dunkle Bruestungsbaender, duenne Pfosten
		float band = mix(0.16, step(zelle.y, 0.16), nah);
		float pfosten = mix(0.05, step(zelle.x, 0.05), nah);
		dicht = max(band, pfosten);
		rest = mix(mix(ton, vec3(0.16, 0.17, 0.19), 0.6), metall, step(band, pfosten));
	} else if (stil < 1.5) {  // senkrechte Lamellen mit Schatten daneben
		float lamelle = mix(0.16, step(zelle.x, 0.16), nah);
		float band = mix(0.08, step(zelle.y, 0.08), nah);
		dicht = max(lamelle, band);
		rest = metall * mix(1.0, 0.82 + 0.36 * step(zelle.x, 0.08), nah * step(band, lamelle));
		glas *= 1.0 - 0.45 * nah * step(0.16, zelle.x) * step(zelle.x, 0.32);
	} else if (stil < 2.5) {  // Bandfenster: helle Deckenstreifen, darunter Schatten
		float band = mix(0.38, step(zelle.y, 0.38), nah);
		float pfosten = mix(0.03, step(zelle.x, 0.03), nah);
		dicht = max(band, pfosten);
		rest = mix(ton, vec3(0.86, 0.85, 0.82), 0.6) * mix(1.0, 0.86 + 0.2 * step(0.30, zelle.y), nah);
		glas *= 1.0 - 0.4 * nah * step(0.86, zelle.y);
	} else {  // Stein: Lochfenster mit Laibungsschatten, jede dritte Achse ein Pfeiler
		float fenster = step(0.22, zelle.x) * step(zelle.x, 0.80) * step(0.24, zelle.y) * step(zelle.y, 0.86);
		dicht = mix(0.62, 1.0 - fenster, nah);
		float korn = rauschen(vec2(lauf, welt.y) * 2.3);
		rest = ton * (0.92 + 0.14 * korn);
		float pfeiler = step(mod(id.x, 3.0), 0.5) * step(zelle.x, 0.16) * nah;
		rest *= 1.0 + 0.22 * pfeiler;
		rest = mix(rest, rest * 1.25 + 0.03, step(0.19, zelle.y) * step(zelle.y, 0.24) * step(0.18, zelle.x) * step(zelle.x, 0.84) * nah);  // Sims
		glas *= 1.0 - 0.5 * nah * clamp(step(0.76, zelle.y) + step(zelle.x, 0.30), 0.0, 1.0);
		glas = mix(glas, vec3(0.80, 0.80, 0.78), step(abs(zelle.x - 0.51), 0.02) * nah);  // Fensterkreuz
	}
	vec3 f = mix(glas, rest, dicht);
	bool foto_a = mit_turm_a > 0.5 && stil > 0.5 && stil < 1.5;
	bool foto_b = mit_turm_b > 0.5 && stil > 2.5;
	if (foto_a || foto_b) {
		vec2 uv = vec2(lauf, -welt.y) / 42.0;
		vec3 t = foto_a ? texture(tex_turm_a, uv).rgb : texture(tex_turm_b, uv).rgb;
		float rau = foto_a ? texture(tex_turm_a_rau, uv).r : texture(tex_turm_b_rau, uv).r;
		float scheibe = 1.0 - smoothstep(0.2, 0.45, rau);
		// Mauerwerk und Rahmen zur Turmfarbe getoent, Glas spiegelt Himmel und Stadt
		vec3 getoent = t * mix(vec3(1.0), ton * 3.2, foto_a ? 0.25 : 0.6);
		f = mix(getoent * 1.35, mix(t * 0.8, spiegelbild(r), 0.35 + 0.45 * flach), scheibe);
		dicht = 1.0 - scheibe;
	}
	// Technikgeschoss: Lueftungsgitter
	float technik = step(12.5, mod(id.y, 14.0)) * step(20.0, welt.y);
	f = mix(f, metall * mix(0.5, 0.35 + 0.3 * step(0.5, fract(welt.y * 2.2)), nah), technik);
	// Abschluss unter jeder Dachkante (Attika mit Schattenfuge)
	float krone = step(oben, 1.4);
	f = mix(f, metall * 1.05, krone);
	f *= 1.0 - 0.4 * step(1.4, oben) * step(oben, 1.9);
	// Eingangshalle: hohe Scheiben zwischen dunklen Stuetzen, darueber ein Steinband
	float halle = step(welt.y, 7.2) * (1.0 - krone);
	vec2 h = vec2(fract(lauf / 3.2), welt.y);
	float stuetze = step(h.x, 0.07);
	vec3 foyer = mix(spiegelbild(r) * 0.6, vec3(0.20, 0.15, 0.10), 0.5);
	foyer = mix(foyer, vec3(0.62, 0.52, 0.34), step(3.6, h.y) * step(h.y, 3.75));  // Vordach-Leiste innen
	foyer = mix(foyer, vec3(0.09, 0.09, 0.10), max(stuetze, step(h.y, 0.35)));
	vec3 sockelband = vec3(0.34, 0.32, 0.30) * (0.9 + 0.2 * hash(vec2(floor(lauf / 1.6), floor(h.y / 0.6))));
	f = mix(f, mix(foyer, sockelband, step(5.8, h.y)), halle);
	f = mix(f, vec3(0.16, 0.16, 0.17) * (0.9 + 0.25 * rauschen(welt.xz * 0.8)), 1.0 - wand);  // Kiesdach
	f = mix(f, vec3(0.92, 0.93, 0.95), schnee * (1.0 - wand) * step(0.5, normale.y) * 0.9);
	f *= mix(0.75, 1.0, smoothstep(0.0, 14.0, welt.y));
	float glasanteil = max((1.0 - dicht) * (1.0 - technik) * (1.0 - krone) * (1.0 - halle), halle * (1.0 - stuetze) * step(h.y, 5.8)) * wand;
	ALBEDO = f * mix(1.0, 0.85, nass * wand);
	ROUGHNESS = mix(0.82, 0.10, glasanteil);
	METALLIC = 0.35 * glasanteil * (1.0 - halle);
	SPECULAR = mix(0.3, 0.8, glasanteil);
	float an = step(0.66, hash(floor(vec2(z.x / 2.0, z.y)) * 1.7 + mod(mitte.xz, 89.0)));
	vec3 licht = mix(vec3(1.0, 0.72, 0.42), vec3(0.80, 0.88, 1.0), step(0.6, zufall));
	EMISSION = (licht * mix(an, 0.8, halle) * glasanteil * 0.6 + vec3(1.0, 0.86, 0.6) * krone * wand * 0.35) * abend;
}
