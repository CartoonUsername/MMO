// AP152 (V70, Vorschlag Claude): Meshy-Haeuser mit eigener Putzfarbe je Haus. Die Instanzfarbe faerbt nur helle, wenig
// bunte Stellen der Fototextur (Putz); Dachziegel, Holz, Fensterglas und dunkle Teile bleiben wie sie sind.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D tex_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_rm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;  // G rau, B Metall

global uniform float wolkenschatten;

varying flat vec3 putz;
varying vec3 welt;

float zufall(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
// Wolkenschatten wie in boden.gdshader und fassade.gdshader (AP100)
float wolken_schatten(vec2 p, float zeit) {
	vec2 q = p * 0.0028 + vec2(zeit * 0.016, zeit * 0.006);
	vec2 i = floor(q); vec2 f = fract(q);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float n = mix(mix(zufall(i), zufall(i + vec2(1, 0)), u.x), mix(zufall(i + vec2(0, 1)), zufall(i + vec2(1, 1)), u.x), u.y);
	return smoothstep(0.50, 0.64, n);
}

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 c = COLOR.rgb;  // sRGB wie in den Daten, hier linear gemacht
	putz = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void fragment() {
	vec3 t = texture(tex_farbe, UV).rgb;
	float hell = dot(t, vec3(0.2126, 0.7152, 0.0722));
	float groesst = max(t.r, max(t.g, t.b));
	float bunt = (groesst - min(t.r, min(t.g, t.b))) / max(groesst, 0.001);
	float wand = smoothstep(0.22, 0.38, hell) * (1.0 - smoothstep(0.28, 0.45, bunt));
	vec3 f = t * mix(vec3(1.0), putz * 1.12, wand);  // Putz etwas heller als die Vorlage
	ALBEDO = f * (1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME));
	vec3 rm = texture(tex_rm, UV).rgb;
	ROUGHNESS = rm.g;
	METALLIC = rm.b;
	NORMAL_MAP = texture(tex_normal, UV).rgb;
}
