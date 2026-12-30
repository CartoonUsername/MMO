// Nahgras (AP91; AP157 neu, V76, Vorschlag Claude): einzelne gebogene Halme mit Fototextur (ambientCG Foliage001),
// dicht um die Kamera, weiter weg lockerer. Wind, Herbst, Schnee, Naesse, Wolkenschatten; ohne Schattenwurf.
shader_type spatial;
render_mode cull_disabled;
#include "res://shader/gras_platz.gdshaderinc"

uniform sampler2D halme : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

varying float hoch;
varying vec3 ton;
varying vec2 gpos;

void vertex() {
	vec3 ursprung = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 id = floor(ursprung.xz / zelle + 0.5);
	vec2 versatz = vec2(hash(id), hash(id + 17.3)) - 0.5;
	vec2 p = ursprung.xz + versatz * zelle;
	float frei = textureLod(maske, (p - welt_min) / welt_groesse, 0.0).r;
	vec3 kamera = INV_VIEW_MATRIX[3].xyz;
	float d = distance(p, kamera.xz);
	float s = smoothstep(radius, radius * 0.6, d) * smoothstep(0.5, 0.8, frei) * step(hash(id + 5.1), belegung);
	if (innen > 0.0) {
		s *= smoothstep(innen * 0.6, innen, d);
	}
	float w = wuchs(p);
	s *= (0.7 + 0.45 * hash(id + 9.7)) * (0.65 + 0.8 * w);
	s *= 1.0 - smoothstep(0.25, 0.6, schnee);
	float a = hash(id + 3.3) * 6.2831853;
	vec3 v = VERTEX;
	v.xz = vec2(v.x * cos(a) - v.z * sin(a), v.x * sin(a) + v.z * cos(a));
	vec3 n = NORMAL;
	n.xz = vec2(n.x * cos(a) - n.z * sin(a), n.x * sin(a) + n.z * cos(a));
	v *= s;
	float wind = sin(TIME * 1.6 + p.x * 0.35 + p.y * 0.21) * 0.6 + sin(TIME * 2.9 + p.x * 0.9 - p.y * 0.4 + UV2.x * 6.0) * 0.3;
	float biege = UV.y * UV.y * s;
	v.x += wind * 0.06 * biege;
	v.z += wind * 0.03 * biege;
	VERTEX = v + vec3(versatz.x * zelle, 0.0, versatz.y * zelle);
	// weiches Licht: Normale meist nach oben, etwas von der Halmflaeche
	NORMAL = normalize(vec3(n.x * 0.45, 1.0, n.z * 0.45));
	hoch = UV.y;
	gpos = p;
	// Farbton: meist sattes Gruen, fleckweise gelblicher, einzelne trockene Halme
	vec3 t = mix(vec3(0.92, 1.08, 0.80), vec3(1.25, 1.20, 0.75), smoothstep(0.45, 0.85, wuchs(p * 0.31 + 7.0)));
	float trocken = step(0.90, fract(UV2.x * 7.13 + hash(id + 2.2)));
	t = mix(t, vec3(2.1, 1.55, 0.80), trocken);
	ton = mix(t, t * vec3(1.45, 1.05, 0.65), herbst * (0.4 + 0.4 * hash(id + 8.8)));
}

void fragment() {
	// UV2.x waehlt einen der acht Halme im Streifen; v laeuft von der Spitze (0) zum Fuss (1)
	vec2 uv = vec2((floor(UV2.x * 7.99) + clamp(UV.x, 0.04, 0.96)) / 8.0, 1.0 - hoch * 0.98);
	vec3 c = texture(halme, uv).rgb * ton * 1.15;
	c *= mix(0.45, 1.15, smoothstep(0.0, 0.8, hoch));  // unten liegt Schatten im Gras
	c *= 1.0 - wolkenschatten * wolken_schatten(gpos, TIME);
	ALBEDO = c * mix(1.0, 0.8, nass);
	ROUGHNESS = mix(0.75, 0.4, nass);
	SPECULAR = 0.25;
	BACKLIGHT = c * 0.55;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
