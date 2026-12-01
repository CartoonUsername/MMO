// Stabmattenzaun (Vorschlag Claude 2026-12-01, AP62): eine flache Box je Zaunseite, die Staebe zeichnet der Shader,
// dazwischen ist frei (discard). Lokale Koordinaten: x entlang des Zauns, y nach oben.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 farbe : source_color = vec3(0.20, 0.27, 0.22);
uniform float abstand_senkrecht = 0.2;
uniform float abstand_waagrecht = 0.5;

varying vec3 lokal;

void vertex() {
	lokal = VERTEX;
}

void fragment() {
	float s = fract(lokal.x / abstand_senkrecht);
	float w = fract((lokal.y + 10.0) / abstand_waagrecht);
	float senk = step(s, 0.06 + fwidth(lokal.x / abstand_senkrecht));
	float waag = step(w, 0.04 + fwidth(lokal.y / abstand_waagrecht));
	if (max(senk, waag) < 0.5) {
		discard;
	}
	ALBEDO = farbe;
	METALLIC = 0.4;
	ROUGHNESS = 0.5;
}
