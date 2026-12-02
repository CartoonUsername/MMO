// Boden (Vorschlag Claude 2026-12-01): Grundfarbe aus weltkarte.json, grossflaechig und fein variiert, damit Wiesen
// und Flaechen nicht wie eine einzige Farbe wirken. Rauschen aus der Weltposition, keine Texturen.
shader_type spatial;
render_mode cull_disabled;  // Baender und Flaechen sind teils von unten gewickelt, wie beim alten Material

uniform vec3 farbe : source_color = vec3(0.36, 0.44, 0.29);
uniform float trocken = 1.0;  // 0 fuer Asphalt: keine sandigen Stellen
uniform float blumen = 0.0;   // Wiesenblumen (AP75): Farbtupfer, die mit der Entfernung verschwinden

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
	float gross = rauschen(welt.xz * 0.012) * 0.6 + rauschen(welt.xz * 0.04) * 0.4;
	float fein = rauschen(welt.xz * 0.9);
	vec3 f = farbe * (0.78 + 0.34 * gross) * (0.94 + 0.12 * fein);
	f = mix(f, f * vec3(1.06, 1.02, 0.86), smoothstep(0.55, 0.8, gross) * trocken);  // trockenere Stellen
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
	ALBEDO = f;
	ROUGHNESS = 0.96;
	SPECULAR = 0.2;
}
