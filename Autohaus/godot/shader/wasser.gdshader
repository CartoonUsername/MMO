// Wasser (Kap. 05b Nr. 82, AP73, Recherche R13; Vorschlag Claude 2026-12-02): Wellen aus drei laufenden
// Rauschschichten, Normale aus deren Steigung, Fresnel (flacher Blick spiegelt mehr), grossflaechiger Farbwechsel
// zwischen tief und flach. Undurchsichtig und ohne Tiefentextur, damit es auch im Kompatibilitaetsmodus laeuft.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 tief : source_color = vec3(0.09, 0.20, 0.27);
uniform vec3 flach : source_color = vec3(0.20, 0.36, 0.40);
uniform vec2 stroemung = vec2(0.035, 0.02);
uniform float wellenhoehe = 0.35;
global uniform float schnee;  // AP97: bei strengem Winter friert das Wasser zu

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
	// Eis (AP97): ab Schneewert 0,6 matte, hellblaue Flaeche mit Rissen und Schneeflecken, ohne Wellen
	float eis = smoothstep(0.6, 0.85, schnee);
	if (eis > 0.0) {
		float riss = smoothstep(0.02, 0.0, abs(rauschen(p * 0.09) - 0.5)) * fein;
		float flecken = smoothstep(0.55, 0.75, rauschen(p * 0.05 + 3.3) * 0.7 + rauschen(p * 0.4) * 0.3);
		vec3 eisfarbe = mix(vec3(0.62, 0.72, 0.78), vec3(0.90, 0.92, 0.95), flecken);
		eisfarbe = mix(eisfarbe, vec3(0.40, 0.50, 0.56), riss * 0.6);
		ALBEDO = mix(ALBEDO, eisfarbe, eis);
		ROUGHNESS = mix(ROUGHNESS, mix(0.25, 0.8, flecken), eis);
		SPECULAR = mix(SPECULAR, 0.4, eis);
		NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, eis));
	}
}
