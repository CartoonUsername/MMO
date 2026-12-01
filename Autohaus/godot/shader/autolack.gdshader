// Autolack (AP69, Recherche R13; Vorschlag Claude 2026-12-01): farbige Grundschicht, die zum Rand hin dunkler und
// satter wird (Face/Flop), Metallic-Flakes im Objektraum (verblassen mit der Entfernung, kein Flimmern), Klarlack
// darueber, Schmutz unten staerker als oben. Keine Texturen.
shader_type spatial;

uniform vec3 farbe : source_color = vec3(0.6, 0.1, 0.1);
uniform float rauheit = 0.3;
uniform float metall = 0.15;
uniform float klarlack = 0.8;
uniform float klarlack_rauheit = 0.06;
uniform float flakes = 0.3;
uniform float schmutz = 0.0;
uniform vec3 schmutz_farbe : source_color = vec3(0.34, 0.33, 0.30);

varying vec3 op;

void vertex() {
	op = VERTEX;
}

float hash3(vec3 p) {
	p = fract(p * 0.3183 + 0.1) * 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void fragment() {
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 flop = farbe * farbe * 0.85;
	vec3 c = mix(flop, farbe, pow(ndv, 0.55));
	float unten = clamp(1.0 - op.y / 0.9, 0.0, 1.0);
	c = mix(c, schmutz_farbe, clamp(schmutz * (0.35 + unten), 0.0, 0.85));
	vec3 q = op * 650.0;
	float fade = clamp(1.0 - length(fwidth(q)) * 0.6, 0.0, 1.0);
	float s = step(0.84, hash3(floor(q))) * flakes * fade;
	ALBEDO = c + vec3(s * 0.12);
	METALLIC = clamp(metall + s * 0.55, 0.0, 1.0);
	ROUGHNESS = mix(rauheit, 0.12, s);
	CLEARCOAT = klarlack;
	CLEARCOAT_ROUGHNESS = klarlack_rauheit;
}
