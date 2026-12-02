// Requisiten der Welt (AP71; Vorschlag Claude 2026-12-02): Farbe aus Vertex- mal Instanzfarbe. Teile mit Alpha < 1 in
// der Vertexfarbe sind Leuchten (Laternenkopf, Haltestellenlicht) und leuchten mit dem globalen Wert `abend`.
shader_type spatial;

global uniform float abend;
uniform float rauheit = 0.8;

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = rauheit;
	float leuchte = 1.0 - COLOR.a;
	EMISSION = vec3(1.0, 0.82, 0.55) * leuchte * abend * 3.0;
}
