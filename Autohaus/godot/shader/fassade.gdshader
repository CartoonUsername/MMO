// Fassade (Vorschlag Claude 2026-12-01, Kap. 05 "Modellhof"): Fenster je Stockwerk aus der Weltposition,
// Erdgeschoss ohne Fensterband, dunkler Sockel, Dachflaeche ohne Fenster. Keine Texturen, keine fremden Assets.
shader_type spatial;

uniform vec3 farbe : source_color = vec3(0.7, 0.65, 0.58);
uniform float geschoss = 3.1;      // Meter je Stockwerk
uniform float achse = 3.4;         // Meter zwischen zwei Fenstern
uniform vec3 glas : source_color = vec3(0.16, 0.22, 0.28);

varying vec3 welt;
varying vec3 normale;

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normale = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 f = farbe;
	float wand = 1.0 - step(0.5, abs(normale.y));
	// Lauf entlang der Wand: x fuer Wände nach Norden/Sueden, z fuer Osten/Westen
	float lauf = abs(normale.z) > abs(normale.x) ? welt.x : welt.z;
	float hoehe = welt.y;
	vec2 zelle = vec2(fract(lauf / achse), fract(hoehe / geschoss));
	float im_fenster = step(0.28, zelle.x) * step(zelle.x, 0.72) * step(0.30, zelle.y) * step(zelle.y, 0.80);
	float rahmen = step(0.25, zelle.x) * step(zelle.x, 0.75) * step(0.26, zelle.y) * step(zelle.y, 0.84) - im_fenster;
	float ueber_eg = step(geschoss * 0.95, hoehe);
	float fenster = im_fenster * wand * ueber_eg;
	// manche Fenster leicht heller (Vorhaenge, Licht), fest je Fenster
	float zufall = fract(sin(dot(floor(vec2(lauf / achse, hoehe / geschoss)), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 g = glas + vec3(0.10, 0.09, 0.06) * step(0.82, zufall);
	f = mix(f, f * 1.12, rahmen * wand * ueber_eg);
	f = mix(f, g, fenster);
	// Sockel und Bodennaehe dunkler, Dach dunkler
	f *= mix(0.72, 1.0, smoothstep(0.0, 1.2, hoehe)) * mix(1.0, 0.78, 1.0 - wand);
	ALBEDO = f;
	ROUGHNESS = mix(0.88, 0.18, fenster);
	METALLIC = 0.0;
	SPECULAR = mix(0.35, 0.7, fenster);
}
