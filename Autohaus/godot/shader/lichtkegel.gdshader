// Lichtfleck unter Laternen (AP92, Kap. 05b Nr. 94; Vorschlag Claude 2026-12-02): flache Scheibe knapp ueber dem
// Boden, additiv, warmes Licht mit weichem Rand; Staerke mit dem globalen Wert `abend` (am Tag unsichtbar).
// Billiger Ersatz fuer echte Lichtquellen an hunderten Laternen. Autos und Menschen verdecken ihn ueber die Tiefe.
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;  // ohne Nebel: sonst addiert sich der Dunst als helles Rechteck (AP101)

global uniform float abend;
global uniform float nass;

void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float a = pow(1.0 - smoothstep(0.0, 1.0, r), 2.0) * abend * mix(0.32, 0.45, nass);
	ALBEDO = vec3(1.0, 0.76, 0.46) * a;
}
