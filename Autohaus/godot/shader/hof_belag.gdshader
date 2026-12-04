// Hofbelag (Vorschlag Claude 2026-12-01, AP62): Asphalt mit Flicken und Oelflecken oder Betonsteinpflaster im
// Laeuferverband fuer Stell- und Ausstellungsflaechen. Muster aus der Weltposition, keine Texturen. Fugen werden mit
// der Entfernung weich (fwidth), damit das Pflaster von oben nicht flimmert.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 farbe : source_color = vec3(0.24, 0.245, 0.255);
uniform float pflaster = 0.0;      // 0 Asphalt, 1 Pflaster
uniform vec2 stein = vec2(0.20, 0.10);  // Steinmass in Metern
uniform float kopfstein = 0.0;     // AP86: 1 = gewoelbte Natursteine mit breiten Fugen (Plaetze in Grauthal und Walbek)
// AP120: Fototextur (CC0, ambientCG) statt Rechenmuster, wenn gesetzt. Mass = Kachelgroesse in Metern; helligkeit = mittlere
// sRGB-Helligkeit der Textur, damit "farbe" weiter die Zielhelligkeit bestimmt; rau_bereich bildet die Rauheitskarte ab.
uniform float mit_textur = 0.0;
uniform sampler2D tex_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_rau : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float textur_mass = 2.0;
uniform vec3 toenung = vec3(1.0);  // linearer Faktor Zielfarbe / Texturmittel, in GDScript gerechnet
uniform vec2 rau_bereich = vec2(0.6, 0.95);
uniform float normal_staerke = 1.0;

global uniform float nass;    // Wetter (AP79): Regen macht Belaege dunkel und spiegelnd
global uniform float schnee;  // Winter: Schnee auf Wiesen und nach oben zeigenden Flaechen
global uniform float herbst;  // Herbst: Laub verfaerbt sich

varying vec3 welt;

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
}

void fragment() {
	vec2 p = welt.xz;
	float gross = rauschen(p * 0.08) * 0.6 + rauschen(p * 0.31) * 0.4;
	vec3 f = farbe * (0.86 + 0.22 * gross);
	float rau = 0.93;
	vec3 n_welt = vec3(0.0, 1.0, 0.0);
	bool textur = mit_textur > 0.5 && kopfstein < 0.5;
	if (textur) {
		// Kachel aus der Weltposition; eine zweite, gedrehte und groessere Lage gegen sichtbare Wiederholung
		vec2 uv = p / textur_mass;
		vec2 uv2 = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p / (textur_mass * 3.7) + 0.37;
		float misch = smoothstep(0.35, 0.65, rauschen(p * 0.05 + 2.0));
		vec3 c = texture(tex_farbe, uv).rgb;
		if (pflaster < 0.5) { c = mix(c, texture(tex_farbe, uv2).rgb, misch * 0.5); }
		f = c * toenung * (0.90 + 0.18 * gross);
		vec2 nt = texture(tex_normal, uv).xy * 2.0 - 1.0;
		nt *= normal_staerke;
		n_welt = normalize(vec3(nt.x, sqrt(max(1.0 - dot(nt, nt), 0.0)), -nt.y));
		rau = mix(rau_bereich.x, rau_bereich.y, texture(tex_rau, uv).r);
		if (pflaster < 0.5) {
			float oel = smoothstep(0.86, 0.92, rauschen(p * 1.1 + 3.1)) * smoothstep(0.62, 0.75, rauschen(p * 0.09));
			f = mix(f, f * 0.6, oel);
			rau = mix(rau, 0.45, oel);
		}
	} else if (pflaster > 0.5) {
		vec2 q = p / stein;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;  // Laeuferverband: jede zweite Reihe halb versetzt
		vec2 zelle = floor(q);
		vec2 g = fract(q);
		vec2 breite = fwidth(q) * 1.5 + 0.06;
		float fuge = 1.0 - min(smoothstep(0.0, breite.x, g.x) * smoothstep(0.0, breite.x, 1.0 - g.x),
			smoothstep(0.0, breite.y, g.y) * smoothstep(0.0, breite.y, 1.0 - g.y));
		float sichtbar = clamp(1.0 - max(fwidth(q).x, fwidth(q).y) * 2.0, 0.0, 1.0);  // weit weg: nur Ton
		if (kopfstein > 0.5) {
			// Kopfsteinpflaster: Steinmitte je Stein leicht versetzt, Ecken gerundet, Rand dunkler (Woelbung), breite
			// dunkle Fugen; Steine in Grau, Beige und Rostbraun gemischt
			vec2 versatz = (vec2(hash(zelle + 3.1), hash(zelle + 7.7)) - 0.5) * 0.14;
			vec2 d = abs(g - 0.5 - versatz) * 2.0;
			float rund = pow(pow(d.x, 4.0) + pow(d.y, 4.0), 0.25);
			float w = max(fwidth(q).x, fwidth(q).y) * 2.0;
			float naht = smoothstep(0.80 - w, 0.95 + w, rund);
			float ton = hash(zelle + 1.3);
			// weit weg (sichtbar -> 0): nur der Mittelton aus Stein und Fugen, sonst flimmert es wie Kies (AP93)
			f *= mix(0.86, 0.78 + 0.32 * hash(zelle), sichtbar);
			f = mix(f, f * vec3(1.10, 1.0, 0.86), step(0.72, ton) * sichtbar);
			f = mix(f, f * vec3(0.86, 0.92, 1.04), step(ton, 0.18) * sichtbar);
			f *= 1.0 - 0.14 * rund * rund * sichtbar;
			f = mix(f, vec3(0.15, 0.14, 0.13), naht * sichtbar * 0.85);
			rau = mix(0.75, 0.95, naht);
		} else {
			f *= 0.92 + 0.14 * hash(zelle);
			f = mix(f, f * 0.55, fuge * sichtbar);
			rau = 0.88;
		}
	} else {
		float flicken = smoothstep(0.70, 0.72, rauschen(p * 0.11 + 7.3));
		f = mix(f, f * 0.92, flicken);
		float oel = smoothstep(0.86, 0.92, rauschen(p * 1.1 + 3.1)) * smoothstep(0.62, 0.75, rauschen(p * 0.09));
		f = mix(f, f * 0.7, oel);
		rau = mix(0.93, 0.6, oel);
		f *= 0.97 + 0.06 * rauschen(p * 6.0);
	}
	float pfuetze = smoothstep(0.64, 0.70, rauschen(p * 0.4) * 0.7 + gross * 0.3);
	f *= mix(1.0, 0.65, nass);
	f = mix(f, f * 0.7, pfuetze * nass);
	rau = mix(rau, 0.22, nass);
	rau = mix(rau, 0.03, pfuetze * nass);
	vec3 tr = tropfen(p, TIME, clamp(1.0 - length(fwidth(p / 0.6)) * 1.2, 0.0, 1.0)) * step(0.5, nass) * mix(0.4, 1.0, pfuetze);
	f += vec3(0.03) * tr.z;
	if (textur) {
		// Flaechen liegen waagerecht: Normale aus der Karte in Weltlage, dann in die Kamerasicht (nass glaettet sie)
		n_welt = normalize(mix(n_welt, vec3(0.0, 1.0, 0.0), nass * 0.6));
		NORMAL = normalize((VIEW_MATRIX * vec4(n_welt, 0.0)).xyz);
	}
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(tr.x, 0.0, tr.y, 0.0)).xyz * 0.3);
	f *= 1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME);
	ALBEDO = f;
	ROUGHNESS = rau;
	SPECULAR = 0.3;
}
