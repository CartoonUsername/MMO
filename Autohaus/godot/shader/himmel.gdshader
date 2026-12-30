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

void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	// Breite des Bildes: Blickrichtung, gedreht gegen die Richtung zur Sonne; Hoehe: Zenit 0 bis Horizont 1
	float dreh = (atan(d.x, -d.z) - atan(LIGHT0_DIRECTION.x, -LIGHT0_DIRECTION.z)) / TAU + zug;
	float v = clamp(acos(clamp(h, 0.0, 1.0)) / (PI * 0.5), 0.0, 0.995);
	// textureLod: ohne feste Stufe entstaende an der Nahtstelle links/rechts ein Strich
	vec3 c = textureLod(tag_bild, vec2(dreh + sonne_u.x, v), 0.0).rgb;
	c = mix(c, textureLod(abend_bild, vec2(dreh + sonne_u.y, v), 0.0).rgb, anteil_abend);
	c = mix(c, textureLod(regen_bild, vec2(dreh + sonne_u.z, v), 0.0).rgb * 0.85, anteil_regen);
	c *= helligkeit;
	c *= mix(vec3(1.0), vec3(1.10, 0.90, 0.72), anteil_abend * (1.0 - anteil_regen) * (1.0 - nacht));  // Abendlicht: warm
	c = mix(c, c * vec3(0.17, 0.22, 0.36), nacht);
	// zum Horizont in die Dunstfarbe, darunter der Boden (fuer Spiegelungen und Umgebungslicht)
	c = mix(horizont, c, smoothstep(-0.01, 0.07, h));
	if (h < 0.0) {
		c = mix(c, mix(boden_horizont, boden, clamp(-h * 4.0, 0.0, 1.0)), clamp(-h * 30.0, 0.0, 1.0));
	}
	COLOR = c;
}
