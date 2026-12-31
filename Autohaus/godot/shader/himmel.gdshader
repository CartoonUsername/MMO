// AP150 (Vorschlag Claude, V68): Himmel aus echten Panoramen (godot/assets/himmel/, Poly Haven CC0): Wolkentag, Abend und
// Regendecke, je nach Sonnenstand und Wetter ueberblendet. Jedes Bild wird so gedreht, dass seine Sonne dort steht, wo
// das Sonnenlicht herkommt; so ziehen die Wolken im Lauf des Tages mit. Ersetzt den Rausch-Himmel (AP76).
shader_type sky;

uniform sampler2D tag_bild : source_color, filter_linear, repeat_enable;
uniform sampler2D abend_bild : source_color, filter_linear, repeat_enable;
uniform sampler2D regen_bild : source_color, filter_linear, repeat_enable;
uniform vec3 sonne_u = vec3(0.6, 0.56, 0.4);  // Spalte der Sonne in Tag-, Abend- und Regenbild
uniform float anteil_abend = 0.0;
uniform float anteil_regen = 0.0;
uniform float nacht = 0.0;
uniform float helligkeit = 1.25;
uniform float zug = 0.0;  // Wolkenzug als Anteil einer Umdrehung, Licht.wolken_ziehen (AP151)
uniform vec3 horizont : source_color = vec3(0.82, 0.80, 0.74);
uniform vec3 boden_horizont : source_color = vec3(0.62, 0.56, 0.46);
uniform vec3 boden : source_color = vec3(0.30, 0.28, 0.24);
// AP163: Morgen und Abend (Faktoren je Blickrichtung), Sterne und Mond; Zahlen aus daten/licht.json
uniform vec3 sonnen_ton = vec3(1.18, 0.82, 0.56);   // zur Sonne hin
uniform vec3 gegen_ton = vec3(0.86, 0.76, 0.96);    // von der Sonne weg
uniform vec3 zenit_ton = vec3(0.60, 0.74, 1.10);    // oben
uniform vec3 glut : source_color = vec3(1.0, 0.55, 0.22);
uniform vec3 horizont_gegen : source_color = vec3(0.70, 0.58, 0.66);
uniform float sterne_anteil = 0.008;
uniform vec3 mond_u = vec3(0.64, 0.42, 0.64);       // Richtung zum Mond
uniform float mond_radius_grad = 0.9;

float zufall(vec3 z) {
	vec3 p = fract(z * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float rauschen(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(zufall(i), zufall(i + vec3(1, 0, 0)), f.x), mix(zufall(i + vec3(0, 1, 0)), zufall(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(zufall(i + vec3(0, 0, 1)), zufall(i + vec3(1, 0, 1)), f.x), mix(zufall(i + vec3(0, 1, 1)), zufall(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	// Breite des Bildes: Blickrichtung, gedreht gegen die Richtung zur Sonne; Hoehe: Zenit 0 bis Horizont 1
	// bei tiefer Sonne zieht es weniger, sonst stuende die Sonne im Bild neben der gezeichneten Sonne
	float dreh = (atan(d.x, -d.z) - atan(LIGHT0_DIRECTION.x, -LIGHT0_DIRECTION.z)) / TAU + zug * (1.0 - 0.75 * anteil_abend);
	float v = clamp(acos(clamp(h, 0.0, 1.0)) / (PI * 0.5), 0.0, 0.995);
	// textureLod: ohne feste Stufe entstaende an der Nahtstelle links/rechts ein Strich
	vec3 tag = textureLod(tag_bild, vec2(dreh + sonne_u.x, v), 0.0).rgb;
	vec3 c = tag;
	c = mix(c, textureLod(abend_bild, vec2(dreh + sonne_u.y, v), 0.0).rgb, anteil_abend);
	c = mix(c, textureLod(regen_bild, vec2(dreh + sonne_u.z, v), 0.0).rgb * 0.85, anteil_regen);
	c *= helligkeit;
	// Morgen und Abend: zur Sonne hin Glut, gegenueber kuehler, oben blauer, dazu die Sonnenscheibe
	float rot = anteil_abend * (1.0 - anteil_regen) * (1.0 - nacht);
	float zur_sonne = dot(normalize(d.xz + vec2(1e-5)), normalize(LIGHT0_DIRECTION.xz + vec2(1e-5))) * 0.5 + 0.5;
	zur_sonne *= zur_sonne;
	c *= mix(vec3(1.0), mix(gegen_ton, sonnen_ton, zur_sonne), rot);
	c = mix(c, c * zenit_ton, rot * smoothstep(0.08, 0.6, h));
	c = mix(c, glut, rot * zur_sonne * (1.0 - smoothstep(0.02, 0.30, h)) * 0.7);
	c *= mix(1.0, 0.74, rot);  // gedeckter, sonst bleicht die Belichtung am Abend die Farben aus
	float w = max(dot(d, LIGHT0_DIRECTION), 0.0);
	c += glut * (pow(w, 40.0) * 0.5 + pow(w, 700.0) * 1.6) * rot;
	c = mix(c, vec3(7.0, 4.4, 2.2), smoothstep(0.999848, 0.999905, w) * rot);
	c = mix(c, c * vec3(0.17, 0.22, 0.36), nacht);
	// Sterne und Mond, hinter den Wolken des Tagbilds (blauer Himmel hat wenig Rot, Wolken sind grau)
	if (nacht > 0.01 && h > 0.0) {
		float wolke = smoothstep(0.55, 0.90, tag.r / max(tag.b, 0.01));
		float klar = nacht * (1.0 - anteil_regen);
		if (!AT_CUBEMAP_PASS) {  // einzelne Punkte wuerden in den Spiegelungen flimmern
			vec3 p = d * 230.0;
			float los = zufall(floor(p));
			if (los > 1.0 - sterne_anteil) {
				float stern = 1.0 - smoothstep(0.10, 0.42, length(fract(p) - 0.5));
				c += vec3(0.85, 0.90, 1.0) * stern * (0.25 + 1.3 * fract(los * 917.0)) * klar * (1.0 - wolke) * smoothstep(0.02, 0.2, h);
			}
		}
		float m = dot(d, mond_u);
		float abstand = degrees(acos(clamp(m, -1.0, 1.0)));
		float scheibe = 1.0 - smoothstep(mond_radius_grad * 0.92, mond_radius_grad, abstand);
		float meere = 0.72 + 0.34 * smoothstep(0.35, 0.65, rauschen(d * 190.0)) + 0.10 * (rauschen(d * 520.0) - 0.5);
		float frei = klar * (1.0 - 0.75 * wolke);
		c = mix(c, vec3(1.5, 1.52, 1.42) * meere, scheibe * frei);
		c += vec3(0.16, 0.19, 0.28) * pow(max(m, 0.0), 500.0) * klar;
	}
	// zum Horizont in die Dunstfarbe, darunter der Boden (fuer Spiegelungen und Umgebungslicht)
	vec3 dunst = mix(horizont, horizont_gegen, (1.0 - zur_sonne) * rot);
	c = mix(dunst, c, smoothstep(-0.01, 0.07, h));
	if (h < 0.0) {
		c = mix(c, mix(boden_horizont, boden, clamp(-h * 4.0, 0.0, 1.0)), clamp(-h * 30.0, 0.0, 1.0));
	}
	COLOR = c;
}
