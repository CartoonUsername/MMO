// Ziegeldaecher (AP103; Vorschlag Claude 2026-12-03): Farbe aus Vertex- mal Instanzfarbe wie bei den Requisiten, auf
// geneigten Flaechen dazu Ziegelreihen (0,30 x 0,20 m, jede zweite Reihe halb versetzt), Moos in der Naehe des Bodens
// der Dachflaeche, Schnee, Naesse und Wolkenschatten. Giebel und senkrechte Teile (Gauben, Schornsteine) bleiben glatt.
// Muster aus der Weltlage; weit weg wird das Muster zum Mittelton (fwidth), damit nichts flimmert.
// AP178: mit CC0-Fototextur (Dachziegel samt Relief) statt des Rechenmusters.
shader_type spatial;

global uniform float nass;
global uniform float schnee;
global uniform float wolkenschatten;
uniform float mit_foto = 0.0;
uniform sampler2D tex_dach : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_dach_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 nrm;
varying vec3 welt;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

// Wolkenschatten (AP100): gleiche Flecken wie auf Boden, Fassaden und Requisiten.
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
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = COLOR.rgb;
	float flaeche = smoothstep(0.15, 0.3, nrm.y);  // geneigte Dachflaeche; Giebel und Gaubenwaende glatt
	// Ziegelreihen quer zur Fallrichtung: "quer" liegt waagerecht in der Dachflaeche
	vec2 fall = normalize(nrm.xz + vec2(0.0001));
	vec2 quer = vec2(-fall.y, fall.x);
	vec2 q = vec2(dot(welt.xz, quer) / 0.30, welt.y / 0.20);
	q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
	vec2 zelle = floor(q);
	vec2 g = fract(q);
	float sicht = clamp(1.0 - max(fwidth(q).x, fwidth(q).y) * 1.6, 0.0, 1.0);
	float unterkante = smoothstep(0.0, 0.18, g.y) * (1.0 - smoothstep(0.82, 1.0, g.y) * 0.5);
	float naht = 1.0 - smoothstep(0.0, 0.06 + fwidth(q).x, min(g.x, 1.0 - g.x));
	float ziegel = (0.88 + 0.2 * hash(zelle)) * mix(0.72, 1.0, unterkante) * (1.0 - 0.25 * naht);
	vec3 laengs = normalize(cross(vec3(0.0, 1.0, 0.0), nrm) + vec3(0.00001));  // waagerecht in der Dachflaeche
	vec2 relief = vec2(0.0);
	if (mit_foto > 0.5) {
		vec2 uv = vec2(dot(welt, laengs), -welt.y / max(0.35, sqrt(max(0.0, 1.0 - nrm.y * nrm.y)))) / 1.8;
		vec3 t = texture(tex_dach, uv).rgb;
		const vec3 HELL = vec3(0.2126, 0.7152, 0.0722);
		float zeichnung = dot(t, HELL) / max(0.01, dot(textureLod(tex_dach, uv, 16.0).rgb, HELL));
		c *= mix(1.0, clamp(zeichnung, 0.35, 1.9), flaeche);
		relief = (texture(tex_dach_n, uv).rg * 2.0 - 1.0) * flaeche;
	} else {
		c *= mix(1.0, mix(0.9, ziegel, sicht), flaeche);
	}
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(laengs * relief.x + normalize(vec3(0.0, 1.0, 0.0) - nrm * nrm.y + vec3(0.00001)) * relief.y, 0.0)).xyz);
	// Moos und Alterung: fleckig, eher an der Traufe (unten) und auf der Nordseite
	float moos = smoothstep(0.62, 0.78, rauschen(welt.xz * 0.35 + welt.y * 0.2)) * flaeche * (0.6 + 0.4 * step(0.0, -nrm.z));
	c = mix(c, vec3(0.24, 0.27, 0.15), moos * 0.45);
	c *= 0.92 + 0.12 * rauschen(welt.xz * 0.9);
	// Schnee bleibt auf den Flaechen liegen, an den Fugen etwas dunkler
	c = mix(c, vec3(0.92, 0.93, 0.95) * (0.94 + 0.06 * unterkante), schnee * flaeche * 0.9);
	c *= mix(1.0, 0.72, nass);
	c *= 1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME);
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.85, 0.7, flaeche), 0.25, nass * (1.0 - schnee));
	SPECULAR = 0.35;
}
