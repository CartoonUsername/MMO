// Boden (Vorschlag Claude 2026-12-01): Grundfarbe aus weltkarte.json, grossflaechig und fein variiert, damit Wiesen
// und Flaechen nicht wie eine einzige Farbe wirken. Rauschen aus der Weltposition, keine Texturen.
shader_type spatial;
render_mode cull_disabled;  // Baender und Flaechen sind teils von unten gewickelt, wie beim alten Material

uniform vec3 farbe : source_color = vec3(0.36, 0.44, 0.29);
uniform float trocken = 1.0;  // 0 fuer Asphalt: keine sandigen Stellen
uniform float blumen = 0.0;   // Wiesenblumen (AP75): Farbtupfer, die mit der Entfernung verschwinden

// AP145: Fototextur (CC0) in Weltkoordinaten; die Farbe aus weltkarte.json bleibt, die Textur liefert nur die Zeichnung
uniform float mit_textur = 0.0;
uniform sampler2D tex_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float textur_mass = 3.0;      // Kantenlaenge einer Kachel in Metern
uniform float textur_staerke = 0.8;
// AP157 (V76): Belag in den echten Farben der Fototextur (Gehweg, Kopfstein, Asphalt), Kacheln laengs der Strasse
// ueber UV in Metern, dazu Moos- und Erdflecken auf den Wiesen.
uniform float textur_farbig = 0.0;  // 0 = nur Helligkeit (Farbe aus den Daten), 1 = Farbe der Textur
uniform float textur_hell = 1.0;
uniform float uv_meter = 0.0;       // 1 = UV sind Meter entlang und quer zur Strasse
uniform float mit_moos = 0.0;
uniform sampler2D tex_moos : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float moos_mass = 4.0;
uniform sampler2D tex_moos_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;  // AP158: zweiter Satz
uniform float moos_mass_b = 3.0;

// AP180 (V98, Vorschlag Claude): Gebrauchsspuren und Gliederung
uniform float spuren = 0.0;      // Fahrbahn: Reifenspuren, Flickstellen, Risse (UV = quer, laengs in Metern)
uniform float fugen = 0.0;       // Bordstein und Rinne: Fugenabstand in Metern laengs (UV.x)
uniform float flecken = 0.0;     // Gehweg: dunkle Flecken und ausgetretene Stellen
uniform float maehen = 0.0;      // Rasen: Maehstreifen
uniform float kies = 0.0;        // Kiesweg: helle und dunkle Koerner
uniform float stadtboden = 0.0;  // grauer Ortsboden: Felder aus Platten, Asphalt, Kies und Gruen

global uniform float nass;    // Wetter (AP79): Regen macht Belaege dunkel und spiegelnd
global uniform float schnee;  // Winter: Schnee auf Wiesen und nach oben zeigenden Flaechen
global uniform float herbst;  // Herbst: Laub verfaerbt sich

varying vec3 welt;
varying vec3 nrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

// Regentropfen (AP95): Ringe, die sich in Pfuetzen und auf nassem Belag ausbreiten; Zelle 0,6 m, je Zelle eigener Takt.
// Gibt Helligkeit und eine Neigung der Normale zurueck; weit weg (fwidth gross) nichts, sonst flimmert es.
vec3 tropfen(vec2 p, float zeit, float sicht) {
	vec2 q = p / 0.6;
	vec2 id = floor(q);
	vec2 g = fract(q) - 0.5 - (vec2(hash(id + 4.1), hash(id + 9.3)) - 0.5) * 0.5;
	float t = fract(zeit * 1.4 + hash(id));
	float r = length(g);
	float ring = (1.0 - smoothstep(0.0, 0.03, abs(r - t * 0.42))) * (1.0 - t) * step(0.6, hash(id + 1.7));
	vec2 neigung = r > 0.001 ? g / r * ring : vec2(0.0);
	return vec3(neigung * sicht, ring * sicht);
}

global uniform float wolkenschatten;
// Wolkenschatten (AP100): grosse, weiche Flecken, die mit dem Wind ueber die Welt ziehen; 0 = kein Schatten.
float wolken_schatten(vec2 p, float zeit) {
	vec2 q = p * 0.0028 + vec2(zeit * 0.016, zeit * 0.006);
	vec2 i = floor(q); vec2 f = fract(q);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1, 0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0, 1), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1, 1), vec2(127.1, 311.7))) * 43758.5453);
	float n = mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
	return smoothstep(0.50, 0.64, n);
}

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float gross = rauschen(welt.xz * 0.012) * 0.6 + rauschen(welt.xz * 0.04) * 0.4;
	float fein = rauschen(welt.xz * 0.9);
	vec3 f = farbe * (0.78 + 0.34 * gross) * (0.94 + 0.12 * fein);
	f = mix(f, f * vec3(1.06, 1.02, 0.86), smoothstep(0.55, 0.8, gross) * trocken);  // trockenere Stellen
	if (mit_textur > 0.5) {
		vec2 uv = (uv_meter > 0.5 ? UV : welt.xz) / textur_mass;
		vec3 t = texture(tex_farbe, uv).rgb;
		vec3 weit = texture(tex_farbe, uv * 0.13 + vec2(0.37, 0.11)).rgb;  // zweite, grosse Kachel gegen sichtbare Wiederholung
		// Mittelwert aus der kleinsten Mip-Stufe: so passt er zum Farbraum jedes Renderers
		vec3 mittel = max(textureLod(tex_farbe, uv, 16.0).rgb, vec3(0.01));
		// nur die Helligkeit uebernehmen: der Farbton kommt aus den Daten, sonst wird beiger Boden rosa
		const vec3 hell = vec3(0.2126, 0.7152, 0.0722);
		float zeichnung = dot(t, hell) / dot(mittel, hell) * mix(1.0, dot(weit, hell) / dot(mittel, hell), 0.5);
		f *= mix(1.0, clamp(zeichnung, 0.4, 1.9), textur_staerke);
		f = mix(f, t * textur_hell * (0.85 + 0.3 * gross), textur_farbig);
		vec3 n = texture(tex_normal, uv).rgb * 2.0 - 1.0;
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(n.x, 0.0, -n.y, 0.0)).xyz * 0.5);
	}
	float rau_dazu = 0.0;
	float nah = clamp(1.0 - length(fwidth(welt.xz)) * 2.5, 0.0, 1.0);  // Feines nur in der Naehe, sonst flimmert es
	if (stadtboden > 0.5) {
		// Felder von 11 x 14 m mit leicht verzogenen Raendern: Platten (Textur), Asphalt, Kies oder Gruen
		vec2 q = (welt.xz + vec2(rauschen(welt.xz * 0.15), rauschen(welt.xz * 0.15 + 9.0)) * 1.2) / vec2(11.0, 14.0);
		vec2 feld = floor(q);
		float art = hash(feld + 3.7);
		vec2 rand_m = min(fract(q), 1.0 - fract(q)) * vec2(11.0, 14.0);
		float kante = 1.0 - smoothstep(0.10, 0.18, min(rand_m.x, rand_m.y));
		float innen = smoothstep(0.7, 1.1, min(rand_m.x, rand_m.y));
		if (art < 0.30) {  // Asphalt
			f = vec3(0.075, 0.078, 0.085) * (0.8 + 0.5 * gross) * (0.85 + 0.3 * fein);
			rau_dazu = -0.1;
		} else if (art < 0.45) {  // Kies
			f = vec3(0.30, 0.25, 0.18) * (0.75 + 0.5 * mix(0.5, hash(floor(welt.xz * 14.0)), nah)) * (0.85 + 0.3 * gross);
		} else if (art < 0.68) {  // Gruenstreifen mit Steinfassung
			vec3 gras = mix(texture(tex_moos, welt.xz / moos_mass).rgb, vec3(0.055, 0.15, 0.02), 0.75) * (0.7 + 0.7 * rauschen(welt.xz * 0.5));
			gras *= 0.75 + 0.5 * mix(0.5, hash(floor(welt.xz * 9.0)), nah);  // Halmkoernung
			f = mix(f, gras, innen);
		}
		f = mix(f, vec3(0.34, 0.33, 0.30), kante * nah);
	}
	if (maehen > 0.5) {
		float bahn = step(0.5, fract((welt.x + welt.z) / 4.4));
		f *= mix(0.86, 1.14, bahn);
		// helle und dunkle Grasbueschel
		f *= 0.82 + 0.36 * rauschen(welt.xz * 1.7);
		f = mix(f, f * vec3(1.18, 1.08, 0.75), smoothstep(0.62, 0.8, rauschen(welt.xz * 0.23 + 4.0)) * 0.6);
	}
	if (kies > 0.5) {
		float korn = hash(floor(welt.xz * 16.0));
		f *= mix(1.0, 0.62 + 0.76 * korn, nah);
		f *= 0.9 + 0.2 * rauschen(welt.xz * 0.7);
	}
	if (spuren > 0.5) {
		// ausgefahrene Reifenspuren je Fahrstreifen, Oelstreifen in der Mitte, Flickstellen und Risse
		float q = abs(UV.x);
		float spur = max(1.0 - smoothstep(0.18, 0.55, abs(q - 0.95)), 1.0 - smoothstep(0.18, 0.55, abs(q - 2.55)));
		f *= 1.0 - spur * (0.10 + 0.10 * rauschen(welt.xz * 0.4));
		rau_dazu -= spur * 0.18;
		f *= 1.0 - (1.0 - smoothstep(0.1, 0.5, abs(q - 1.75))) * smoothstep(0.35, 0.75, rauschen(welt.xz * 1.1)) * 0.16;
		vec2 fz = welt.xz / vec2(2.6, 2.6);
		vec2 fi = floor(fz);
		if (hash(fi + 17.0) > 0.935) {
			vec2 g = abs(fract(fz) - 0.5) - vec2(0.18 + hash(fi) * 0.25, 0.18 + hash(fi + 2.0) * 0.25);
			float d = max(g.x, g.y);
			f *= mix(1.0, 0.72 + 0.5 * hash(fi + 5.0), 1.0 - smoothstep(-0.01, 0.01, d));
			f *= 1.0 - (1.0 - smoothstep(0.006, 0.02, abs(d))) * 0.5 * nah;
		}
		float riss = 1.0 - smoothstep(0.004, 0.018, abs(rauschen(welt.xz * 0.8 + rauschen(welt.xz * 2.3) * 0.6) - 0.5));
		f *= 1.0 - riss * smoothstep(0.55, 0.75, rauschen(welt.xz * 0.09 + 8.0)) * 0.55 * nah;
	}
	if (fugen > 0.0) {
		float s = fract(UV.x / fugen);
		f *= 1.0 - (1.0 - smoothstep(0.015, 0.03, min(s, 1.0 - s) * fugen)) * 0.5 * nah;
		f *= 0.85 + 0.3 * hash(vec2(floor(UV.x / fugen), floor(welt.x * 0.01)));
	}
	if (flecken > 0.5) {
		vec2 q = welt.xz * 1.6;
		vec2 id = floor(q);
		vec2 g = fract(q) - 0.5 - (vec2(hash(id + 1.3), hash(id + 2.9)) - 0.5) * 0.6;
		f *= 1.0 - (1.0 - smoothstep(0.05, 0.09, length(g))) * step(0.9, hash(id + 6.0)) * 0.45 * nah;
		f *= 1.0 - smoothstep(0.62, 0.85, rauschen(welt.xz * 0.5 + 2.0)) * 0.14;
	}
	if (blumen > 0.0) {
		vec2 q = welt.xz * 3.0;
		vec2 zelle = floor(q);
		float h = hash(zelle);
		float tupfer = step(1.0 - 0.035 * blumen * smoothstep(0.35, 0.7, gross), h);
		vec2 g = fract(q) - 0.5;
		float rund = 1.0 - smoothstep(0.12, 0.22, length(g));
		float sicht = clamp(1.0 - length(fwidth(q)) * 1.5, 0.0, 1.0);
		vec3 bluete = mix(vec3(0.95, 0.93, 0.85), mix(vec3(0.95, 0.80, 0.25), vec3(0.62, 0.45, 0.80), step(0.5, hash(zelle + 7.0))), step(0.4, hash(zelle + 3.0)));
		f = mix(f, bluete, tupfer * rund * sicht);
	}
	if (mit_moos > 0.5) {
		// Flecken aus Moos und Erde, wo grossflaechiges Rauschen tief ist; dazwischen sattes Gras
		float fleck = smoothstep(0.55, 0.78, rauschen(welt.xz * 0.07 + 31.0) * 0.7 + rauschen(welt.xz * 0.31) * 0.3);
		vec3 m = mix(texture(tex_moos, welt.xz / moos_mass).rgb, texture(tex_moos_b, welt.xz / moos_mass_b).rgb,
				smoothstep(0.42, 0.58, rauschen(welt.xz * 0.013 + 5.0)));
		f = mix(f * vec3(0.90, 0.99, 0.82), m * (0.9 + 0.3 * gross), fleck * 0.6);
	}
	float flach = smoothstep(0.6, 0.9, abs(nrm.y));
	float rau = 0.96;
	// Herbst: Wiesen gelblicher, Laubtupfer (nur Gruenflaechen, trocken > 0.5)
	float gruen = step(0.5, trocken);
	float wiese = step(0.5, blumen);
	f = mix(f, f * vec3(1.12, 0.98, 0.70), herbst * wiese * 0.6);
	vec2 lq = welt.xz * 2.5;
	vec2 lz = floor(lq);
	float blattform = 1.0 - smoothstep(0.10, 0.18, length(fract(lq) - 0.5 + (vec2(hash(lz), hash(lz + 2.0)) - 0.5) * 0.4));
	float laub = step(0.88, hash(lz + 11.0)) * blattform * wiese * herbst * clamp(1.0 - length(fwidth(lq)) * 1.5, 0.0, 1.0);
	f = mix(f, mix(vec3(0.71, 0.40, 0.18), vec3(0.79, 0.60, 0.23), hash(lz + 5.0)), laub * 0.9);
	// Regen: Belaege dunkler und glaenzend, Pfuetzen in Mulden (Recherche R13: Albedo *0.6, Rauheit stark runter)
	float pfuetze = smoothstep(0.62, 0.68, rauschen(welt.xz * 0.35) * 0.7 + gross * 0.3) * (1.0 - gruen);
	float wasser = nass * flach * mix(0.75, 1.0, 1.0 - gruen);
	f *= mix(1.0, mix(0.62, 0.78, gruen), wasser);
	f = mix(f, f * 0.7, pfuetze * nass);
	rau = mix(rau, mix(0.25, 0.6, gruen), wasser);
	rau = mix(rau, 0.03, pfuetze * nass);
	vec3 tr = tropfen(welt.xz, TIME, clamp(1.0 - length(fwidth(welt.xz / 0.6)) * 1.2, 0.0, 1.0)) * step(0.5, nass) * (1.0 - gruen) * mix(0.4, 1.0, pfuetze);
	f += vec3(0.03) * tr.z;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(tr.x, 0.0, tr.y, 0.0)).xyz * 0.3);
	// Schnee: Wiesen und Oberseiten weiss mit Luecken, Strassen geraeumt
	float decke = smoothstep(0.25, 0.55, rauschen(welt.xz * 0.08) * 0.6 + fein * 0.4 + schnee * 0.5 - 0.3) * schnee * flach * gruen;
	f = mix(f, vec3(0.92, 0.93, 0.95), decke);
	rau = mix(rau, 0.7, decke);
	f *= 1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME);
	ALBEDO = f;
	ROUGHNESS = clamp(rau + rau_dazu, 0.03, 1.0);
	SPECULAR = mix(0.2, 0.6, nass * (1.0 - gruen));
}
