shader_type spatial;
// AP175 (V93): Koerper und Kopf der Spielfigur. Die Maske (tools/baue_rocketbox.gd) sagt je Bildpunkt, was Oberteil (R),
// Hose (G), Schuhe (B) oder Haut (A) ist; beim Kopf ist R das Haar. Gefaerbt wird mit dem Schatten der Vorlage, damit
// Falten und Naehte bleiben. Gerechnet wird in den Werten der Bilddatei (sRGB). Forward+ liefert das Bild linear und
// erwartet ALBEDO linear, Compatibility rechnet beides in sRGB (OUTPUT_IS_SRGB); umgerechnet wird nur bei Forward+.
render_mode cull_back;

uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normale : hint_normal, filter_linear_mipmap;
uniform sampler2D maske : filter_linear, hint_default_transparent;
uniform vec4 farbe_r = vec4(0.0);  // a = 1: faerben, 0: wie die Vorlage
uniform vec4 farbe_g = vec4(0.0);
uniform vec4 farbe_b = vec4(0.0);
uniform vec3 mittel = vec3(0.3);  // mittlere Helligkeit der Vorlage je Bereich
uniform vec4 haut = vec4(0.0);  // gewaehlte Hautfarbe, a = 1: faerben
uniform vec3 haut_vorlage = vec3(0.7, 0.5, 0.4);

// Helligkeit der Vorlage auf die neue Farbe uebertragen; Abweichungen im Farbton (Lippen, Wangen) bleiben zur Haelfte.
vec3 faerbe_haut(vec3 grund) {
	vec3 gewicht = vec3(0.2126, 0.7152, 0.0722);
	float hell = max(dot(grund, gewicht), 0.02);
	float vorlage = max(dot(haut_vorlage, gewicht), 0.05);
	vec3 neu = haut.rgb * pow(hell / vorlage, 0.6);
	neu += (grund / hell - haut_vorlage / vorlage) * dot(neu, gewicht) * 0.35;
	return clamp(neu, vec3(0.0), vec3(1.0));
}

vec3 faerbe(vec3 grund, vec4 farbe, float mittelwert, float anteil) {
	float hell = dot(grund, vec3(0.2126, 0.7152, 0.0722));
	float verhaeltnis = hell / max(mittelwert, 0.06);
	float schatten = 1.4 * verhaeltnis / (verhaeltnis + 0.4);  // weich gedeckelt: die Zeichnung bleibt sichtbar
	return mix(grund, min(farbe.rgb * schatten, vec3(1.0)), anteil * farbe.a);
}

void fragment() {
	vec3 c = texture(bild, UV).rgb;
	if (!OUTPUT_IS_SRGB) {
		c = pow(c, vec3(1.0 / 2.2));
	}
	vec4 m = texture(maske, UV);
	c = mix(c, faerbe_haut(c), m.a * haut.a);
	c = faerbe(c, farbe_r, mittel.r, m.r);
	c = faerbe(c, farbe_g, mittel.g, m.g);
	c = faerbe(c, farbe_b, mittel.b, m.b);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
	NORMAL_MAP = texture(normale, UV).rgb;
	ROUGHNESS = 0.82;
	SPECULAR = 0.25;
}
