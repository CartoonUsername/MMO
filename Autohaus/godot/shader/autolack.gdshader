// Autolack (AP69, Recherche R13; Vorschlag Claude 2026-12-01): farbige Grundschicht, die zum Rand hin dunkler und
// satter wird (Face/Flop), Metallic-Flakes im Objektraum (verblassen mit der Entfernung, kein Flimmern), Klarlack
// darueber, Schmutz unten staerker als oben. Keine Texturen.
// AP114 (Kap. 05 Abschnitt 6, Vorschlag Claude 2026-12-03): Zustand je Auto als Instanz-Werte (Kopien eines
// Vorbilds koennen verschieden alt sein): Ausbleichen, Kratzer, Rost, Dellen, Schmutz- und Glanzversatz. Alle
// Schichten sind bei 0 aus; dann rechnet der Shader genau wie vorher. Lagen im Objektraum des Modells (Front -Z,
// Boden y = 0), wie FahrzeugModell baut; gebackene Modelle liegen ganz in diesem Raum.
shader_type spatial;

uniform vec3 farbe : source_color = vec3(0.6, 0.1, 0.1);
uniform float rauheit = 0.3;
uniform float metall = 0.15;
uniform float klarlack = 0.8;
uniform float klarlack_rauheit = 0.06;
uniform float flakes = 0.3;
uniform float schmutz = 0.0;
uniform vec3 schmutz_farbe : source_color = vec3(0.34, 0.33, 0.30);
// AP114: Masse des Modells (Laenge, Breite, Hoehe Unterbau, Bodenfreiheit) und Achsen (Radstand, Radmitte ueber
// dem Boden, Radius des Radlaufs); setzt FahrzeugModell.baue.
uniform vec4 masse = vec4(4.4, 1.8, 0.95, 0.14);
uniform vec4 achsen = vec4(2.6, 0.32, 0.38, 0.0);
uniform vec3 rost_dunkel : source_color = vec3(0.478, 0.231, 0.118);  // #7A3B1E (Kap. 05 Abschnitt 6.2)
uniform vec3 rost_hell : source_color = vec3(0.710, 0.384, 0.180);    // #B5622E
// x Kratzer, y Rost, z Ausbleichen (je 0..1), w Zahl der Dellen (0..4)
instance uniform vec4 abnutzung = vec4(0.0);
// x Schmutzversatz, y Glanzversatz (je -1..1), z Saat fuer Lagen
instance uniform vec4 pflege = vec4(0.0);

varying vec3 op;
varying vec3 on;

void vertex() {
	op = VERTEX;
	on = NORMAL;
}

float hash3(vec3 p) {
	p = fract(p * 0.3183 + 0.1) * 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

// Wertrauschen 0..1, weich zwischen den Gitterpunkten
float rauschen(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(hash13(i), hash13(i + vec3(1.0, 0.0, 0.0)), f.x);
	float b = mix(hash13(i + vec3(0.0, 1.0, 0.0)), hash13(i + vec3(1.0, 1.0, 0.0)), f.x);
	float c = mix(hash13(i + vec3(0.0, 0.0, 1.0)), hash13(i + vec3(1.0, 0.0, 1.0)), f.x);
	float d = mix(hash13(i + vec3(0.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), f.x);
	return mix(mix(a, b, f.y), mix(c, d, f.y), f.z);
}

void fragment() {
	float saat = pflege.z;
	vec3 sp = op + vec3(saat * 0.137, saat * 0.071, saat * 0.213);
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 flop = farbe * farbe * 0.85;
	vec3 c = mix(flop, farbe, pow(ndv, 0.55));
	float rau = rauheit;
	float met = metall;
	float kl = klarlack;
	float kl_rau = klarlack_rauheit;
	// Glanzversatz wie FahrzeugModell.lackmaterial: Rauheit 0.46 - 0.24 g, Metall 0.10 + 0.12 g, Klarlack g
	if (pflege.y != 0.0) {
		rau = clamp(rau - 0.24 * pflege.y, 0.16, 0.9);
		met = met + 0.12 * pflege.y;
		kl = clamp(kl + pflege.y, 0.0, 1.0);
		kl_rau = clamp(kl_rau - 0.27 * pflege.y, 0.03, 0.5);
	}
	// Ausbleichen: oben staerker, Farbe blasser und heller (Rot wird rosa, Schwarz grau)
	if (abnutzung.z > 0.0) {
		float b = abnutzung.z * (0.35 + 0.65 * smoothstep(0.2, 0.9, on.y));
		float l = dot(c, vec3(0.299, 0.587, 0.114));
		c = mix(c, mix(vec3(l), c, 0.45) * 0.85 + vec3(0.16), b);
		rau = mix(rau, 0.75, b * 0.5);
		kl *= 1.0 - b * 0.6;
	}
	float schm = clamp(schmutz + pflege.x, 0.0, 1.0);
	float unten = clamp(1.0 - op.y / 0.9, 0.0, 1.0);
	float fleck = 1.0;
	if (pflege.x > 0.0) {
		fleck = mix(1.0, 0.55 + 0.9 * rauschen(sp * 3.0), clamp(pflege.x * 3.0, 0.0, 1.0));
	}
	c = mix(c, schmutz_farbe, clamp(schm * (0.35 + unten) * fleck, 0.0, 0.85));
	// Kratzer: feine helle Linien an Tueren (Seiten zwischen Schweller und Schulter) und an den Stossfaengerecken
	if (abnutzung.x > 0.0) {
		float seite = smoothstep(0.45, 0.75, abs(on.x)) * step(masse.w + 0.12, op.y) * step(op.y, masse.z + 0.06);
		float ecke = smoothstep(masse.x * 0.5 - 0.35, masse.x * 0.5 - 0.1, abs(op.z)) * step(op.y, masse.w + 0.45);
		vec2 g = vec2(op.z * 3.0, op.y * 22.0) + vec2(saat * 0.31, saat * 0.17);
		vec2 f = fract(g);
		float h = hash13(vec3(floor(g), saat + 3.0));
		float mitte = 0.5 + 0.3 * sin(f.x * 2.5 + h * 40.0);
		float linie = 1.0 - smoothstep(0.0, 0.06, abs(f.y - mitte));
		float strecke = step(0.15 + fract(h * 7.3) * 0.4, f.x) * step(f.x, 0.45 + fract(h * 3.1) * 0.4);
		float fern = clamp(1.0 - length(fwidth(g)) * 1.5, 0.0, 1.0);
		float kr = max(seite, ecke) * step(h, abnutzung.x * 0.2) * linie * strecke * fern;
		c = mix(c, c * 0.5 + vec3(0.4), kr * 0.6);
		kl *= 1.0 - kr * 0.8;
	}
	// Rost an Radlaeufen, Schwellern und Heckkante: erst Punkte, dann Flecken mit hellem Blasenrand
	float ro = 0.0;
	if (abnutzung.y > 0.0) {
		float lauf = 0.0;
		for (int a = -1; a <= 1; a += 2) {
			float d = length(vec2(op.z - float(a) * achsen.x * 0.5, op.y - achsen.y));
			lauf = max(lauf, 1.0 - smoothstep(achsen.z + 0.02, achsen.z + 0.20, d));
		}
		float schweller = 1.0 - smoothstep(masse.w + 0.10, masse.w + 0.24, op.y);
		float kante = smoothstep(masse.x * 0.5 - 0.14, masse.x * 0.5 - 0.02, op.z) * (1.0 - smoothstep(0.05, 0.15, abs(op.y - (masse.z - 0.12))));
		float maske = max(max(lauf, schweller * 0.85), kante * 0.7) * (1.0 - smoothstep(0.55, 0.85, on.y));
		float n = 0.6 * rauschen(sp * 11.0) + 0.4 * rauschen(sp * 31.0);
		float wert = maske * n;
		float schwelle = 1.0 - abnutzung.y * 0.6;
		ro = smoothstep(schwelle, schwelle + 0.05, wert);
		float blase = clamp(smoothstep(schwelle - 0.07, schwelle, wert) - ro, 0.0, 1.0);
		c = mix(c, c * 1.15 + vec3(0.03), blase * 0.6);
		c = mix(c, mix(rost_dunkel * 0.7, rost_hell * 0.8, smoothstep(0.35, 0.9, rauschen(sp * 24.0))), ro);
		rau = mix(rau, 0.95, max(ro, blase * 0.5));
		kl *= 1.0 - max(ro, blase * 0.7);
	}
	// Dellen: bis vier Mulden an den Seiten; die Normale kippt zur Mitte, der Lichtreflex bricht dort
	if (abnutzung.w > 0.5) {
		vec3 kipp = vec3(0.0);
		for (int i = 0; i < 4; i++) {
			if (float(i) >= abnutzung.w) {
				break;
			}
			float fi = float(i);
			float s = hash13(vec3(saat, fi, 7.0)) < 0.5 ? -1.0 : 1.0;
			vec2 mitte = vec2(mix(masse.w + 0.3, masse.z - 0.1, hash13(vec3(saat, fi, 11.0))),
				(hash13(vec3(saat, fi, 13.0)) - 0.5) * masse.x * 0.7);
			float r = 0.15 + 0.08 * hash13(vec3(saat, fi, 17.0));
			vec2 d = vec2(op.y, op.z) - mitte;
			float q = length(d) / r;
			float hier = step(q, 1.0) * step(0.0, op.x * s) * smoothstep(0.3, 0.6, abs(on.x));
			kipp += hier * vec3(0.0, -d.x, -d.y) / r * sin(q * PI) * 0.9;
			c *= 1.0 - hier * 0.05 * sin(q * PI);
		}
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * (MODEL_NORMAL_MATRIX * kipp));
	}
	vec3 q = op * 650.0;
	float fade = clamp(1.0 - length(fwidth(q)) * 0.6, 0.0, 1.0);
	float s = step(0.84, hash3(floor(q))) * flakes * fade * (1.0 - ro);
	ALBEDO = c + vec3(s * 0.12);
	METALLIC = clamp(mix(met, 0.0, ro) + s * 0.55, 0.0, 1.0);
	ROUGHNESS = mix(rau, 0.12, s);
	CLEARCOAT = kl;
	CLEARCOAT_ROUGHNESS = kl_rau;
}
