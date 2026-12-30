// AP149 (Vorschlag Claude, V67): Blattbueschel der Baeume (ausgeschnittene Flaechen, beidseitig). Farbe mal Vertex- mal
// Instanzfarbe; Wind, Herbst, Winter, Naesse und Wolkenschatten wie bei den uebrigen Teilen (requisit.gdshader).
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D blaetter : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

global uniform float herbst;
global uniform float schnee;
global uniform float nass;
global uniform float wolkenschatten;
varying vec3 wpos;

float wolken_schatten(vec2 p, float zeit) {
	vec2 q = p * 0.0028 + vec2(zeit * 0.016, zeit * 0.006);
	vec2 i = floor(q); vec2 f = fract(q);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(i + vec2(1, 0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(i + vec2(0, 1), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(i + vec2(1, 1), vec2(127.1, 311.7))) * 43758.5453);
	float n = mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
	return smoothstep(0.50, 0.64, n);
}

void vertex() {
	// UV2.x ist je Bueschel eine feste Zufallszahl; die Auslenkung waechst mit der Hoehe
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = max(VERTEX.y, 0.0);
	float s = sin(TIME * 1.3 + wpos.x * 0.15 + wpos.z * 0.11) + 0.35 * sin(TIME * 3.1 + UV2.x * 25.0);
	VERTEX.x += s * 0.008 * h;
	VERTEX.z += s * 0.005 * h;
}

void fragment() {
	vec4 t = texture(blaetter, UV);
	// in der Ferne (kleine Mipstufen) duennt die Deckkraft aus; das hier gleicht es aus
	vec2 d = UV * vec2(textureSize(blaetter, 0));
	float stufe = max(0.0, 0.5 * log2(max(dot(dFdx(d), dFdx(d)), dot(dFdy(d), dFdy(d)))));
	ALPHA = t.a * (1.0 + stufe * 0.3);
	// von der Kante gesehene Flaechen waeren duenne Striche: ausblenden
	vec3 flach = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	ALPHA *= smoothstep(0.08, 0.3, abs(dot(flach, VIEW)));
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 c = t.rgb * COLOR.rgb;
	float laub = 1.0 - step(0.5, UV.x) * step(0.5, UV.y);  // Feld unten rechts sind Nadeln
	float hell = dot(t.rgb, vec3(0.3, 0.6, 0.1));
	vec3 bunt = mix(vec3(0.72, 0.30, 0.04), vec3(0.85, 0.62, 0.08), fract(UV2.x * 7.0));
	// Herbst: nicht jedes Bueschel gleich weit, manche bleiben gruenlich
	c = mix(c, bunt * hell * 2.3, herbst * laub * clamp(fract(UV2.x * 3.0) * 1.2, 0.0, 1.0));
	c = mix(c, vec3(0.20, 0.15, 0.11), schnee * laub);  // Winter: welkes Restlaub
	if (schnee * laub * 0.93 > UV2.x) {  // Winter: fast kahl, die Aeste werden sichtbar
		ALPHA = 0.0;
	}
	c = mix(c, vec3(0.90, 0.92, 0.95), schnee * (1.0 - laub) * 0.45);
	c *= mix(1.0, 0.85, nass);
	c *= 1.0 - wolkenschatten * wolken_schatten(wpos.xz, TIME);
	ALBEDO = c;
	BACKLIGHT = c * 0.6;  // duenne Blaetter lassen Licht durch
	ROUGHNESS = mix(0.85, 0.45, nass);
	SPECULAR = 0.2;
	// Normalen zeigen aus der Krone heraus, auch auf der Rueckseite einer Flaeche (weiches Licht)
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
