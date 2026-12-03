// Morgennebel (AP98; Vorschlag Claude 2026-12-02): weiche Nebelbaenke als aufrechte Flaechen, die sich um die
// Hochachse zur Kamera drehen. Staerke aus dem globalen Wert `morgen` (morgens bis 9:30); ohne Morgen fallen die Ecken
// zusammen (keine Fuellkosten). Unten und nah an der Kamera ausgeblendet, damit keine Kanten im Boden zu sehen sind.
shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, cull_disabled, shadows_disabled;

global uniform float morgen;
global uniform float abend;
varying float ab;
varying float saat;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

void vertex() {
	vec3 mitte = MODEL_MATRIX[3].xyz;
	vec3 kamera = INV_VIEW_MATRIX[3].xyz;
	vec3 rechts = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	vec3 welt = mitte + rechts * VERTEX.x * sx + vec3(0.0, VERTEX.y * sy, 0.0);
	if (morgen < 0.01) { welt = mitte; }
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(welt, 1.0);
	ab = distance(mitte, kamera);
	saat = hash(mitte.xz);
}

void fragment() {
	vec2 q = UV - 0.5;
	float rund = 1.0 - smoothstep(0.12, 0.5, length(q * vec2(1.0, 1.5)));
	float wolke = rauschen(UV * vec2(4.0, 2.0) + vec2(TIME * 0.015 + saat * 10.0, saat * 7.0)) * 0.6 + rauschen(UV * 9.0 + saat * 3.0) * 0.4;
	float a = rund * smoothstep(0.15, 0.6, wolke) * smoothstep(1.0, 0.7, UV.y) * smoothstep(8.0, 35.0, ab);
	ALBEDO = mix(vec3(0.86, 0.87, 0.88), vec3(0.95, 0.82, 0.70), 0.25);
	ALPHA = clamp(a * morgen * 0.85, 0.0, 0.8);
}
