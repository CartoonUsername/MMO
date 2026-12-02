// Hofbelag (Vorschlag Claude 2026-12-01, AP62): Asphalt mit Flicken und Oelflecken oder Betonsteinpflaster im
// Laeuferverband fuer Stell- und Ausstellungsflaechen. Muster aus der Weltposition, keine Texturen. Fugen werden mit
// der Entfernung weich (fwidth), damit das Pflaster von oben nicht flimmert.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 farbe : source_color = vec3(0.24, 0.245, 0.255);
uniform float pflaster = 0.0;      // 0 Asphalt, 1 Pflaster
uniform vec2 stein = vec2(0.20, 0.10);  // Steinmass in Metern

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

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = welt.xz;
	float gross = rauschen(p * 0.08) * 0.6 + rauschen(p * 0.31) * 0.4;
	vec3 f = farbe * (0.86 + 0.22 * gross);
	float rau = 0.93;
	if (pflaster > 0.5) {
		vec2 q = p / stein;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;  // Laeuferverband: jede zweite Reihe halb versetzt
		vec2 zelle = floor(q);
		vec2 g = fract(q);
		vec2 breite = fwidth(q) * 1.5 + 0.06;
		float fuge = 1.0 - min(smoothstep(0.0, breite.x, g.x) * smoothstep(0.0, breite.x, 1.0 - g.x),
			smoothstep(0.0, breite.y, g.y) * smoothstep(0.0, breite.y, 1.0 - g.y));
		float sichtbar = clamp(1.0 - max(fwidth(q).x, fwidth(q).y) * 2.0, 0.0, 1.0);  // weit weg: nur Ton
		f *= 0.92 + 0.14 * hash(zelle);
		f = mix(f, f * 0.55, fuge * sichtbar);
		rau = 0.88;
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
	ALBEDO = f;
	ROUGHNESS = rau;
	SPECULAR = 0.3;
}
