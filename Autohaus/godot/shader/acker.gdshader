// Feld mit Furchen (Kap. 05b Nr. 59, AP77; Vorschlag Claude 2026-12-02): Streifen entlang der lokalen X-Achse, Anzahl je
// Feld aus INSTANCE_CUSTOM.x, Farbe aus der Instanzfarbe; Rauschen gegen Gleichfoermigkeit, Furchen blenden mit der
// Entfernung aus. Ein MultiMesh fuer alle Felder.
shader_type spatial;

varying vec3 lokal;
varying float furchen;
varying vec3 welt;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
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
	lokal = VERTEX;
	furchen = INSTANCE_CUSTOM.x;
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float s = (lokal.z + 0.5) * furchen;
	float sicht = clamp(1.0 - fwidth(s) * 1.2, 0.0, 1.0);
	float furche = 0.5 + 0.5 * sin(s * 6.2832);
	vec3 c = COLOR.rgb;
	c *= mix(1.0, 0.82 + 0.3 * furche, sicht);
	c *= 0.9 + 0.2 * rauschen(welt.xz * 0.05);
	float rand = smoothstep(0.0, 0.02, 0.5 - abs(lokal.x)) * smoothstep(0.0, 0.02, 0.5 - abs(lokal.z));
	c = mix(c * 0.8, c, rand);
	c *= 1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME);
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
