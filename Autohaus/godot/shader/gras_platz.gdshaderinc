// AP157: Platz und Groesse eines Grasbueschels (gemeinsam fuer Halme und Rispen). Gitter folgt der Kamera in festen
// Zellschritten; je Weltzelle fester Zufall, darum wandert nichts mit. Maske schaltet Strassen, Gebaeude, Wasser aus.
uniform sampler2D maske : filter_linear, repeat_disable;
uniform vec2 welt_min = vec2(-4600.0, -2300.0);
uniform vec2 welt_groesse = vec2(5900.0, 4300.0);
uniform float radius = 30.0;
uniform float innen = 0.0;    // ferner Ring: erst ab hier (naeher steht das dichte Gras)
uniform float zelle = 0.8;
uniform float belegung = 0.95;
global uniform float herbst;
global uniform float schnee;
global uniform float nass;
global uniform float wolkenschatten;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float wolken_schatten(vec2 p, float zeit) {
	vec2 q = p * 0.0028 + vec2(zeit * 0.016, zeit * 0.006);
	vec2 i = floor(q); vec2 f = fract(q);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float n = mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
	return smoothstep(0.50, 0.64, n);
}

// Grossflaechig hoeher und niedriger, damit die Wiese nicht wie geschoren steht
float wuchs(vec2 p) {
	vec2 q = p * 0.23;
	vec2 i = floor(q); vec2 f = fract(q);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i + 3.0), hash(i + vec2(4, 3)), u.x), mix(hash(i + vec2(3, 4)), hash(i + 4.0), u.x), u.y);
}
