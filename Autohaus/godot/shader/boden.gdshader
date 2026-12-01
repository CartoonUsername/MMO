// Boden (Vorschlag Claude 2026-12-01): Grundfarbe aus weltkarte.json, grossflaechig und fein variiert, damit Wiesen
// und Flaechen nicht wie eine einzige Farbe wirken. Rauschen aus der Weltposition, keine Texturen.
shader_type spatial;
render_mode cull_disabled;  // Baender und Flaechen sind teils von unten gewickelt, wie beim alten Material

uniform vec3 farbe : source_color = vec3(0.36, 0.44, 0.29);
uniform float trocken = 1.0;  // 0 fuer Asphalt: keine sandigen Stellen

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
	ALBEDO = f;
	ROUGHNESS = 0.96;
	SPECULAR = 0.2;
}
