// Wasser (Kap. 05b Nr. 82, AP73, Recherche R13; Vorschlag Claude 2026-12-02): Wellen aus drei laufenden
// Rauschschichten, Normale aus deren Steigung, Fresnel (flacher Blick spiegelt mehr), grossflaechiger Farbwechsel
// zwischen tief und flach. Undurchsichtig und ohne Tiefentextur, damit es auch im Kompatibilitaetsmodus laeuft.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 tief : source_color = vec3(0.09, 0.20, 0.27);
uniform vec3 flach : source_color = vec3(0.20, 0.36, 0.40);
uniform vec2 stroemung = vec2(0.035, 0.02);
uniform float wellenhoehe = 0.35;

varying vec3 welt;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

float wellen(vec2 p, float t, float fein) {
	return rauschen(p * 0.35 + stroemung * t * 3.0) * 0.6
		+ rauschen(p * 1.1 - stroemung.yx * t * 5.0) * 0.3 * fein
		+ rauschen(p * 3.3 + vec2(t * 0.21, -t * 0.17)) * 0.1 * fein * fein;
}

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = welt.xz;
	float t = TIME;
	// Mit der Entfernung (Pixel deckt viele Meter) feine Wellen ausblenden, sonst flimmert es weiss
	float pixel_m = length(fwidth(p));
	float fein = clamp(1.0 - pixel_m * 1.2, 0.0, 1.0);
	float staerke = wellenhoehe * mix(0.12, 1.0, clamp(1.0 - pixel_m * 0.35, 0.0, 1.0));
	float e = max(0.12, pixel_m);
	float h = wellen(p, t, fein);
	float hx = wellen(p + vec2(e, 0.0), t, fein);
	float hz = wellen(p + vec2(0.0, e), t, fein);
	vec3 nw = normalize(vec3(-(hx - h) / e * staerke, 1.0, -(hz - h) / e * staerke));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 c = mix(tief, flach, rauschen(p * 0.015) * 0.7);
	ALBEDO = c * (0.9 + 0.2 * h);
	ROUGHNESS = mix(0.05, 0.18, 1.0 - fein);  // in der Ferne weicher, statt Glitzerpunkte
	METALLIC = 0.0;
	SPECULAR = clamp(0.55 + fres * 0.45, 0.0, 1.0);
}
