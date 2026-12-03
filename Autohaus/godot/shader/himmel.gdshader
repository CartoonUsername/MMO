// Himmel (Kap. 05b Nr. 99, AP76; Vorschlag Claude 2026-12-02, Recherche R13): Verlauf Horizont-Zenit, Sonnenscheibe mit
// Hof, Wolken aus Rauschen (zum Horizont flacher und duenner, unten schattiert, von der Sonne getoent). Ohne TIME: die
// Wolken zieht Licht.wolken_ziehen ueber wolken_versatz (AP100, viermal je Sekunde, Spiegelungen schrittweise).
// Farben setzt Licht.tageszeit.
shader_type sky;

uniform vec3 oben : source_color = vec3(0.20, 0.40, 0.74);
uniform vec3 horizont : source_color = vec3(0.82, 0.80, 0.74);
uniform vec3 boden_horizont : source_color = vec3(0.62, 0.56, 0.46);
uniform vec3 boden : source_color = vec3(0.30, 0.28, 0.24);
uniform vec3 wolken_farbe : source_color = vec3(0.97, 0.96, 0.94);
uniform float wolken_dichte : hint_range(0.0, 1.0) = 0.3;
uniform vec2 wolken_versatz = vec2(0.0, 0.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float s = 0.0; float a = 0.5;
	for (int i = 0; i < 5; i++) { s += a * rauschen(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
	return s;
}

void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	vec3 c = mix(horizont, oben, pow(clamp(h, 0.0, 1.0), 0.42));
	if (h < 0.0) {
		c = mix(boden_horizont, boden, clamp(-h * 4.0, 0.0, 1.0));
	}
	float sd = clamp(dot(d, LIGHT0_DIRECTION), 0.0, 1.0);
	vec3 sonne = LIGHT0_COLOR * LIGHT0_ENERGY;
	c += sonne * (pow(sd, 300.0) * 0.35 + pow(sd, 12.0) * 0.12) * step(0.0, h + 0.05);
	c += sonne * smoothstep(0.99955, 0.99975, sd) * 6.0;
	if (h > 0.0) {
		vec2 uv = d.xz / (h + 0.12) * 0.9 + wolken_versatz;
		float n = fbm(uv);
		float bedeckt = smoothstep(0.66 - wolken_dichte * 0.2, 0.80, n) * smoothstep(0.02, 0.2, h);  // klare Ballen, blauer Himmel dazwischen
		float schatten = fbm(uv * 1.6 + vec2(0.35, 0.2));
		vec3 w = mix(wolken_farbe * 0.72, wolken_farbe, smoothstep(0.35, 0.75, schatten));
		w = mix(w, w * normalize(sonne + vec3(0.001)) * 1.4, pow(sd, 6.0) * 0.5);  // zur Sonne hin getoent
		c = mix(c, w, bedeckt * 0.88);
	}
	COLOR = c;
}
