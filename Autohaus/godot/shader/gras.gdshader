// Nahgras (AP91; Vorschlag Claude 2026-12-02): Grasbueschel in einem Gitter, das der Kamera in festen Zellschritten
// folgt. Je Weltzelle fester Zufall (Versatz, Drehung, Groesse), darum wandert nichts mit. Eine Maske der Welt
// (Strassen, Gehwege, Gebaeude, Felder, Wasser schwarz) schaltet Bueschel aus; zum Rand hin schrumpfen sie weg.
// Wind wiegt die Spitzen, Herbst macht es strohig, Schnee deckt es zu. Ein Zeichenaufruf, ohne Schatten.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D maske : filter_linear, repeat_disable;
uniform vec2 welt_min = vec2(-4600.0, -2300.0);
uniform vec2 welt_groesse = vec2(5900.0, 4300.0);
uniform float radius = 45.0;
uniform float zelle = 0.75;
global uniform float herbst;
global uniform float schnee;
global uniform float nass;

varying float hoch;
varying vec3 farbe;
varying vec2 gpos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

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
	vec3 ursprung = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 id = floor(ursprung.xz / zelle + 0.5);
	vec2 versatz = vec2(hash(id), hash(id + 17.3)) - 0.5;
	vec2 p = ursprung.xz + versatz * zelle;
	float frei = texture(maske, (p - welt_min) / welt_groesse).r;
	vec3 kamera = INV_VIEW_MATRIX[3].xyz;
	float d = distance(vec3(p.x, 0.0, p.y), kamera);
	float s = smoothstep(radius, radius * 0.55, d) * smoothstep(0.5, 0.8, frei) * step(hash(id + 5.1), 0.92);
	s *= (0.7 + 0.9 * hash(id + 9.7));  // AP131: etwas groessere Bueschel, dafuer weniger davon
	s *= 1.0 * (1.0 - smoothstep(0.25, 0.6, schnee));
	float a = hash(id + 3.3) * 6.2831853;
	vec3 v = VERTEX;
	v.xz = vec2(v.x * cos(a) - v.z * sin(a), v.x * sin(a) + v.z * cos(a));
	v *= s;
	float wind = sin(TIME * 1.6 + p.x * 0.35 + p.y * 0.21) * 0.6 + sin(TIME * 2.9 + p.x * 0.9 - p.y * 0.4) * 0.3;
	v.x += wind * 0.07 * UV.y * s;
	v.z += wind * 0.03 * UV.y * s;
	VERTEX = v + vec3(versatz.x * zelle, 0.0, versatz.y * zelle);
	NORMAL = vec3(0.0, 1.0, 0.0);
	hoch = UV.y;
	gpos = p;
	vec3 gruen = mix(vec3(0.30, 0.40, 0.22), vec3(0.40, 0.48, 0.27), hash(id + 2.2));  // nahe am Wiesenton des Bodens
	gruen = mix(gruen, vec3(0.52, 0.50, 0.30), herbst * (0.3 + 0.3 * hash(id + 8.8)));
	farbe = gruen;
	// wenige Bueschel mit Bluetenspitzen (weiss, gelb, lila), nicht im Herbst
	float b = hash(id + 11.1);
	if (b > 0.94 && UV.y > 0.85) {
		farbe = b > 0.98 ? vec3(0.75, 0.62, 0.85) : (b > 0.96 ? vec3(0.95, 0.85, 0.25) : vec3(0.95, 0.95, 0.92));
		farbe = mix(farbe, gruen, herbst);
	}
}

void fragment() {
	vec3 c = farbe * mix(0.72, 1.08, hoch);
	c *= 1.0 - wolkenschatten * wolken_schatten(gpos, TIME);
	ALBEDO = c * mix(1.0, 0.8, nass);
	ROUGHNESS = mix(0.9, 0.5, nass);
	SPECULAR = 0.2;
	BACKLIGHT = vec3(0.18, 0.22, 0.08);
}
