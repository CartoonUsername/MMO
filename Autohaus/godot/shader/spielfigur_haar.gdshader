shader_type spatial;
// AP175 (V93): Haarstraehnen und Wimpern der Spielfigur (durchsichtige Flaeche), faerbbar wie spielfigur.gdshader.
render_mode cull_disabled;

uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D maske : filter_linear, hint_default_white;  // schwarz = Wimpern, nicht faerben
uniform vec4 farbe = vec4(0.0);
uniform float mittel = 0.3;
uniform float nur_wimpern = 0.0;  // 1: nur die Wimpern zeigen (gefaerbtes Haar bei figuren.json "straehnen": false)

void fragment() {
	vec4 t = texture(bild, UV);
	if (!OUTPUT_IS_SRGB) {
		t.rgb = pow(t.rgb, vec3(1.0 / 2.2));  // wie in der Bilddatei, siehe spielfigur.gdshader
	}
	float hell = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	float verhaeltnis = hell / max(mittel, 0.06);
	vec3 neu = min(farbe.rgb * (1.4 * verhaeltnis / (verhaeltnis + 0.4)), vec3(1.0));  // wie spielfigur.gdshader
	vec3 c = mix(t.rgb, neu, farbe.a * texture(maske, UV).r);
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c, vec3(2.2));
	ALPHA = t.a * (1.0 - nur_wimpern * texture(maske, UV).r);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.8;
	SPECULAR = 0.2;
}
