// Menschen in der Welt (AP90; Vorschlag Claude 2026-12-02): ein Mesh fuer alle, Haltung und Kleidung im Shader.
// INSTANCE_CUSTOM: r = gegangener Weg in Metern (Beine und Arme schwingen dazu, eine Doppelschrittlaenge 1,4 m; bei
// Stehenden die Phase fuer Gesten), g = Farbton der Jacke, b = Variante (Hose, Haut, Haare, Helligkeit),
// a = Haltung (AP105): 0 steht, 1 geht, 2 sitzt, 3 redet (steht und gestikuliert). g ab 1: Arbeitskleidung (AP112).
// Mesh: UV.x = Glied (1/2 Oberschenkel, 3/4 Arm, 5/6 Unterschenkel), UV.y = Drehpunkthoehe (Huefte 0,9, Knie 0,5,
// Schulter 1,45), UV2.x = Bereich (0 Vertexfarbe, 1 Jacke, 2 Hose, 3 Haut, 4 Haare).
shader_type spatial;

global uniform float nass;
varying vec3 farbe;

vec3 hsv(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

// Drehung um die X-Achse durch die Hoehe `dreh` (positiv: Glied schwingt nach vorn, -Z).
vec3 dreh_x(vec3 v, float dreh, float w) {
	float y = v.y - dreh;
	return vec3(v.x, dreh + y * cos(w) - v.z * sin(w), y * sin(w) + v.z * cos(w));
}

void vertex() {
	float weg = INSTANCE_CUSTOM.r;
	float stil = INSTANCE_CUSTOM.b;
	float haltung = INSTANCE_CUSTOM.a;
	float geht = step(0.5, haltung) * step(haltung, 1.5);
	float sitzt = step(1.5, haltung) * step(haltung, 2.5);
	float redet = step(2.5, haltung);
	float glied = UV.x;
	float dreh = UV.y;
	float schritt = sin(weg * 6.2831853 / 1.4);
	// links: Oberschenkel 1, Arm 3, Unterschenkel 5
	float links = (glied < 1.5 || (glied > 2.5 && glied < 3.5) || (glied > 4.5 && glied < 5.5)) ? 1.0 : -1.0;
	float w_bein = mix(links * schritt * 0.42 * geht, 1.5, sitzt);
	float knie = mix(max(0.0, -links * schritt) * 0.55 * geht, 1.5, sitzt);
	// Reden: der rechte Arm hebt sich in Wellen (Phase je Person), der linke bleibt locker
	float geste = (0.35 + 0.35 * sin(TIME * 2.3 + weg * 7.0)) * step(0.0, sin(TIME * 0.7 + weg * 3.0)) * step(links, 0.0);
	float w_arm = links * -schritt * 0.32 * geht + 0.45 * sitzt + geste * redet;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	if (glied > 4.5) {
		v = dreh_x(v, dreh, -knie);
		n = dreh_x(n, 0.0, -knie);
		v = dreh_x(v, 0.9, w_bein);
		n = dreh_x(n, 0.0, w_bein);
	} else if (glied > 2.5) {
		v = dreh_x(v, dreh, w_arm);
		n = dreh_x(n, 0.0, w_arm);
	} else if (glied > 0.5) {
		v = dreh_x(v, dreh, w_bein);
		n = dreh_x(n, 0.0, w_bein);
	}
	v.y += abs(schritt) * 0.025 * geht - 0.44 * sitzt;
	v.x += sin(TIME * 1.1 + weg * 5.0) * 0.012 * redet * (v.y / 1.7);  // leichtes Wiegen beim Reden
	VERTEX = v;
	NORMAL = n;
	// Farben
	float bereich = UV2.x;
	vec3 jacke = hsv(vec3(INSTANCE_CUSTOM.g, 0.15 + 0.4 * fract(stil * 3.7), 0.28 + 0.45 * fract(stil * 5.3)));
	int h = int(floor(fract(stil * 2.9) * 4.0));
	vec3 hose = h == 0 ? vec3(0.17, 0.23, 0.36) : (h == 1 ? vec3(0.10, 0.10, 0.11) : (h == 2 ? vec3(0.50, 0.44, 0.33) : vec3(0.32, 0.32, 0.34)));
	vec3 haut = mix(vec3(0.92, 0.74, 0.62), vec3(0.42, 0.28, 0.20), fract(stil * 7.3));
	int k = int(floor(fract(stil * 13.1) * 5.0));
	vec3 haar = k == 0 ? vec3(0.06, 0.05, 0.05) : (k == 1 ? vec3(0.28, 0.18, 0.10) : (k == 2 ? vec3(0.70, 0.58, 0.36) : (k == 3 ? vec3(0.62, 0.62, 0.62) : vec3(0.42, 0.16, 0.08))));
	// Arbeitskleidung (AP112): g ab 1 = Warnweste in Leuchtorange, Arbeitshose, gelber Helm statt Haaren
	float warn = step(1.0, INSTANCE_CUSTOM.g);
	jacke = mix(jacke, vec3(0.98, 0.42, 0.04), warn);
	hose = mix(hose, vec3(0.20, 0.24, 0.30), warn);
	haar = mix(haar, vec3(0.97, 0.80, 0.08), warn);
	farbe = COLOR.rgb;
	if (bereich > 0.5 && bereich < 1.5) { farbe = jacke; }
	else if (bereich > 1.5 && bereich < 2.5) { farbe = hose; }
	else if (bereich > 2.5 && bereich < 3.5) { farbe = haut; }
	else if (bereich > 3.5) { farbe = haar; }
}

void fragment() {
	ALBEDO = farbe * mix(1.0, 0.85, nass);
	ROUGHNESS = 0.85;
}
