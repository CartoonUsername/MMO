// Autolack (AP69, Recherche R13; Vorschlag Claude 2026-12-01): farbige Grundschicht, die zum Rand hin dunkler und
// satter wird (Face/Flop), Metallic-Flakes im Objektraum (verblassen mit der Entfernung, kein Flimmern), Klarlack
// darueber, Schmutz unten staerker als oben. Keine Texturen.
// AP114 (Kap. 05 Abschnitt 6, Vorschlag Claude 2026-12-03): Zustand je Auto als Instanz-Werte (Kopien eines
// Vorbilds koennen verschieden alt sein): Ausbleichen, Kratzer, Rost, Dellen, Schmutz- und Glanzversatz. Alle
// Schichten sind bei 0 aus; dann rechnet der Shader genau wie vorher. Lagen im Objektraum des Modells (Front -Z,
// Boden y = 0), wie FahrzeugModell baut; gebackene Modelle liegen ganz in diesem Raum.
shader_type spatial;

uniform vec3 farbe : source_color = vec3(0.6, 0.1, 0.1);
uniform float rauheit = 0.3;
uniform float metall = 0.15;
uniform float klarlack = 0.8;
uniform float klarlack_rauheit = 0.06;
uniform float flakes = 0.3;
#include "res://shader/lackschichten.gdshaderinc"

varying vec3 op;
varying vec3 on;

void vertex() {
	op = VERTEX;
	on = NORMAL;
}

void fragment() {
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 flop = farbe * farbe * 0.85;
	vec3 c = mix(flop, farbe, pow(ndv, 0.55));
	float rau = rauheit;
	float met = metall;
	float kl = klarlack;
	float kl_rau = klarlack_rauheit;
	float ro;
	vec3 kipp;
	zustandsschichten(op, on, c, rau, met, kl, kl_rau, ro, kipp);
	if (abnutzung.w > 0.5) {
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * (MODEL_NORMAL_MATRIX * kipp));
	}
	vec3 q = op * 650.0;
	float fade = clamp(1.0 - length(fwidth(q)) * 0.6, 0.0, 1.0);
	float s = step(0.84, hash3(floor(q))) * flakes * fade * (1.0 - ro);
	ALBEDO = c + vec3(s * 0.12);
	METALLIC = clamp(mix(met, 0.0, ro) + s * 0.55, 0.0, 1.0);
	ROUGHNESS = mix(rau, 0.12, s);
	CLEARCOAT = kl;
	CLEARCOAT_ROUGHNESS = kl_rau;
}
