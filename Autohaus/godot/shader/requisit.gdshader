// Requisiten der Welt (AP71; Vorschlag Claude 2026-12-02): Farbe aus Vertex- mal Instanzfarbe. Teile mit Alpha < 1 in
// der Vertexfarbe sind Leuchten (Laternenkopf, Haltestellenlicht) und leuchten mit dem globalen Wert `abend`.
shader_type spatial;

global uniform float abend;
global uniform float nass;    // Wetter (AP79): Regen macht Belaege dunkel und spiegelnd
global uniform float schnee;  // Winter: Schnee auf Wiesen und nach oben zeigenden Flaechen
global uniform float herbst;  // Herbst: Laub verfaerbt sich
varying vec3 nrm;

void vertex() {
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// Wind (AP94): Laub (Gruen deutlich ueber Rot und Blau) wiegt mit der Hoehe im Mesh; Phase aus der Weltlage,
	// damit nicht alle Baeume im Gleichtakt schwingen. Stamm und alles Nicht-Gruene bleibt stehen.
	vec3 c0 = COLOR.rgb;
	float laub_v = step(c0.r * 1.12, c0.g) * step(c0.b * 1.25, c0.g);
	if (laub_v > 0.5) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float h = max(VERTEX.y, 0.0);
		float s = sin(TIME * 1.3 + w.x * 0.15 + w.z * 0.11) + 0.35 * sin(TIME * 3.3 + w.x * 0.7 - w.z * 0.5);
		VERTEX.x += s * 0.012 * h;
		VERTEX.z += s * 0.007 * h;
	}
}
uniform float rauheit = 0.8;

void fragment() {
	vec3 c = COLOR.rgb;
	// Laub erkennen (Gruen deutlich ueber Rot und Blau) und im Herbst verfaerben
	float gruen = step(c.r * 1.12, c.g) * step(c.b * 1.25, c.g);
	float nadel = step(0.58, c.b / max(c.g, 0.001));  // Nadelbaeume sind blaeulicher gruen und bleiben gruen
	float laub = gruen * (1.0 - nadel);
	vec3 bunt = mix(vec3(0.78, 0.42, 0.14), vec3(0.85, 0.66, 0.20), fract(COLOR.r * 37.0));
	c = mix(c, bunt * (c.g / 0.5), herbst * laub * 0.75);
	c = mix(c, vec3(0.40, 0.35, 0.30) * (0.8 + c.g), schnee * laub * 0.85);  // kahle Kronen im Winter
	float oben = smoothstep(0.55, 0.9, nrm.y);
	float hell = step(0.24, max(c.r, max(c.g, c.b)));  // dunkle Teile auf der Fahrbahn (Kanaldeckel, Gully) bleiben frei
	c = mix(c, vec3(0.92, 0.93, 0.95), schnee * oben * 0.85 * hell);
	c *= mix(1.0, 0.8, nass * (1.0 - laub));
	ALBEDO = c;
	ROUGHNESS = mix(rauheit, 0.3, nass * (1.0 - laub));
	float leuchte = 1.0 - COLOR.a;
	EMISSION = vec3(1.0, 0.82, 0.55) * leuchte * abend * 3.0;
}
