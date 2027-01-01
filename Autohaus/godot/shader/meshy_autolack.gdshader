// AP146 (Vorschlag Claude, V63): Meshy-Auto mit umfaerbbarem Lack. Die Maske (tools/baue_meshy_autos.py) sagt je
// Texel: R = Lack, G = Helligkeit des Lacks / 2, B = Glas. Lack bekommt die Farbe des Fahrzeugs mit der gemalten
// Schattierung, Glas wird dunkel und spiegelnd, der Rest bleibt wie im Modell. Zustandsschichten wie autolack.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D tex_farbe : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_maske : hint_default_black, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_orm : hint_default_white, filter_linear_mipmap_anisotropic;  // glTF: G Rauheit, B Metall
uniform vec3 farbe : source_color = vec3(0.6, 0.1, 0.1);
uniform float rauheit = 0.3;
uniform float metall = 0.15;
uniform float klarlack = 0.8;
uniform float klarlack_rauheit = 0.06;
uniform float flakes = 0.3;
uniform float fugen = 0.8;  // AP166: wie stark Tuer- und Haubenfugen aus dem Lack herausgearbeitet werden
uniform float schaerfe = 0.5;  // AP166: Nachschaerfen von Grill, Leuchten und Anbauteilen
uniform float hoehe_halb = 0.7;  // Netz liegt mittig, die Zustandsschichten rechnen ab Boden
uniform float hoehe = 1.4;  // ganze Fahrzeughoehe fuer den Scheibenverlauf (hoehe_halb ist beim Fahren 0)
#include "res://shader/lackschichten.gdshaderinc"

varying vec3 op;
varying vec3 on;

void vertex() {
	op = VERTEX + vec3(0.0, hoehe_halb, 0.0);
	on = NORMAL;
}

void fragment() {
	vec3 t = texture(tex_farbe, UV).rgb;
	t = clamp(t + (t - texture(tex_farbe, UV, 2.0).rgb) * schaerfe, 0.0, 1.0);
	vec3 m = texture(tex_maske, UV).rgb;
	vec3 orm = texture(tex_orm, UV).rgb;
	float lack = m.r;
	float glas = m.b * (1.0 - lack);
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	// was dunkler ist als seine Umgebung, ist eine Fuge und wird betont
	float fuge = min(m.g - texture(tex_maske, UV, 3.0).g + 0.02, 0.0);  // Schwelle: Rauschen bleibt aussen vor
	float schatten = pow(clamp((m.g + fuge * fugen) * 2.0, 0.22, 1.4), 2.2);
	vec3 lackfarbe = mix(farbe * farbe * 0.85, farbe, pow(ndv, 0.55)) * schatten;
	// Scheiben: glatter Verlauf nach Hoehe statt der gemalten Spiegelungen (die wurden zu Strichellinien)
	float oben = smoothstep(0.62, 0.96, op.y / max(hoehe, 0.01));
	vec3 scheibe = t * 0.05 + mix(vec3(0.012, 0.016, 0.022), vec3(0.085, 0.115, 0.155), oben);
	vec3 rest = mix(t, scheibe, glas);
	vec3 grund = mix(rest, lackfarbe, lack);
	vec3 c = grund;
	float rau = mix(mix(orm.g, 0.34, glas), rauheit, lack);  // weicher: das kantige Netz spiegelt sonst zackig
	float met = mix(mix(orm.b, 0.0, glas), metall, lack);
	float kl = klarlack * lack;
	float kl_rau = klarlack_rauheit;
	float ro;
	vec3 kipp;
	zustandsschichten(op, on, c, rau, met, kl, kl_rau, ro, kipp);
	// Rost und Kratzer gehoeren auf den Lack, nicht auf Reifen und Scheiben
	c = mix(mix(grund, c, 0.12), c, lack);
	ro *= lack;
	if (abnutzung.w > 0.5) {
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * (MODEL_NORMAL_MATRIX * kipp));
	}
	NORMAL_MAP = mix(texture(tex_normal, UV).rgb, vec3(0.5, 0.5, 1.0), glas);
	vec3 q = op * 650.0;
	float fade = clamp(1.0 - length(fwidth(q)) * 0.6, 0.0, 1.0);
	float s = step(0.84, fract(sin(dot(floor(q), vec3(12.9898, 78.233, 37.719))) * 43758.5453)) * flakes * fade * lack * (1.0 - ro);
	ALBEDO = c + vec3(s * 0.12);
	METALLIC = clamp(mix(met, 0.0, ro) + s * 0.55, 0.0, 1.0);
	ROUGHNESS = mix(rau, 0.12, s);
	SPECULAR = mix(0.5, 0.24, glas);
	CLEARCOAT = kl;
	CLEARCOAT_ROUGHNESS = kl_rau;
	// Innenseiten (sichtbar durch offene Radlaeufe) sind dunkel, nicht lackiert
	if (!FRONT_FACING) {
		ALBEDO = vec3(0.004);
		METALLIC = 0.0;
		ROUGHNESS = 1.0;
		CLEARCOAT = 0.0;
	}
}
