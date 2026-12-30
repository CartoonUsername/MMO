// AP157 (V76): hohe Graeser mit Rispen (ambientCG Foliage003, freigestellt), locker zwischen den Halmen.
shader_type spatial;
render_mode cull_disabled;
#include "res://shader/gras_platz.gdshaderinc"

uniform sampler2D rispen : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

varying float spalte;
varying float hoch;
varying vec2 gpos;
varying float zufall;

void vertex() {
	vec3 ursprung = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 id = floor(ursprung.xz / zelle + 0.5);
	vec2 versatz = vec2(hash(id + 41.0), hash(id + 57.3)) - 0.5;
	vec2 p = ursprung.xz + versatz * zelle;
	float frei = textureLod(maske, (p - welt_min) / welt_groesse, 0.0).r;
	float d = distance(p, INV_VIEW_MATRIX[3].xz);
	float w = wuchs(p * 0.7 + 11.0);
	float s = smoothstep(radius, radius * 0.6, d) * smoothstep(0.5, 0.8, frei) * step(hash(id + 45.1), belegung * w * w * 1.8);
	s *= (0.6 + 0.7 * hash(id + 49.7)) * (1.0 - smoothstep(0.25, 0.6, schnee));
	float a = hash(id + 43.3) * 6.2831853;
	vec3 v = VERTEX;
	v.xz = vec2(v.x * cos(a) - v.z * sin(a), v.x * sin(a) + v.z * cos(a));
	v *= s;
	float wind = sin(TIME * 1.4 + p.x * 0.35 + p.y * 0.21) * 0.6 + sin(TIME * 2.6 + p.x * 0.9 - p.y * 0.4) * 0.3;
	v.x += wind * 0.08 * (1.0 - UV.y) * s;
	VERTEX = v + vec3(versatz.x * zelle, 0.0, versatz.y * zelle);
	NORMAL = vec3(0.0, 1.0, 0.0);
	spalte = floor(hash(id + 51.0) * 3.99);
	hoch = 1.0 - UV.y;
	gpos = p;
	zufall = hash(id + 53.0);
}

void fragment() {
	vec4 t = texture(rispen, vec2((spalte + UV.x) / 4.0, UV.y));
	ALPHA = t.a * 1.25;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	vec3 c = t.rgb * mix(vec3(1.0, 1.08, 0.85), vec3(1.55, 1.30, 0.80), max(herbst, step(0.55, zufall)) * hoch);
	c *= mix(0.6, 1.1, hoch) * (1.0 - wolkenschatten * wolken_schatten(gpos, TIME));
	ALBEDO = c;
	ROUGHNESS = mix(0.85, 0.45, nass);
	SPECULAR = 0.2;
	BACKLIGHT = c * 0.5;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
