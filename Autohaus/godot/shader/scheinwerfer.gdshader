// Scheinwerferkegel auf der Fahrbahn (AP101; Vorschlag Claude 2026-12-03): langgezogene, additive Flaeche vor dem
// Auto, nah hell und breit werdend, zur Seite und nach vorn weich auslaufend. Staerke mit `abend`; die Verkehrsautos
// schalten sie erst ab der Daemmerung sichtbar (keine Kosten am Tag).
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;  // ohne Nebel: sonst addiert sich der Dunst als helles Rechteck (AP101)

global uniform float abend;
global uniform float nass;

void fragment() {
	// Fächer ab dem Auto: Lage in Metern (Flaeche 5 x 13 m, UV.y = 0 am Auto), Oeffnungswinkel etwa 2 x 20 Grad
	float x = (UV.x - 0.5) * 5.0;
	float y = UV.y * 13.0;
	float faecher = 1.0 - smoothstep(0.28, 0.42, abs(x) / max(y, 0.3));
	float weg = smoothstep(0.3, 2.0, y) * (1.0 - smoothstep(6.0, 13.0, y)) / (1.0 + y * 0.18);
	float a = faecher * weg * abend * mix(0.45, 0.6, nass);
	ALBEDO = vec3(1.0, 0.93, 0.80) * a;
}
