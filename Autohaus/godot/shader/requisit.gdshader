// Requisiten der Welt (AP71; Vorschlag Claude 2026-12-02): Farbe aus Vertex- mal Instanzfarbe. Teile mit Alpha < 1 in
// der Vertexfarbe sind Leuchten (Laternenkopf, Haltestellenlicht) und leuchten mit dem globalen Wert `abend`.
shader_type spatial;

global uniform float abend;
global uniform float nass;    // Wetter (AP79): Regen macht Belaege dunkel und spiegelnd
global uniform float schnee;  // Winter: Schnee auf Wiesen und nach oben zeigenden Flaechen
global uniform float herbst;  // Herbst: Laub verfaerbt sich
varying vec3 nrm;
varying vec3 wpos;
varying vec3 lpos;  // AP157: Koernung und Holz haengen am Teil (in Metern), nicht an der Welt, sonst wandern sie beim Fahren
varying vec3 lnrm;

global uniform float wolkenschatten;
// Wolkenschatten (AP100): grosse, weiche Flecken, die mit dem Wind ueber die Welt ziehen; 0 = kein Schatten.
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

varying flat float holz_wahl;  // jede zweite Instanz bekommt das Holz aus Satz b

void vertex() {
	nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lpos = VERTEX * vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	lnrm = NORMAL;
	holz_wahl = float(INSTANCE_ID & 1);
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
uniform float koernung = 0.0;  // AP155: Blattkoernung fuer Hecken und Buesche (0 = glatte Flaeche)
// AP157 (V76): braune Teile bekommen Holzmaserung aus der Fototextur, alles etwas Koernung und Schmutz am Fuss
uniform float metall = 0.0;
uniform float mit_holz = 0.0;
uniform sampler2D holz_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float holz_mass = 1.5;
uniform sampler2D holz_tex_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;  // AP158
uniform float holz_mass_b = 1.8;

float korn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec2 s = vec2(0.0, 1.0);
	float a = fract(sin(dot(i + s.xxx, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float b = fract(sin(dot(i + s.yxx, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float c = fract(sin(dot(i + s.xyx, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float d = fract(sin(dot(i + s.yyx, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float e = fract(sin(dot(i + s.xxy, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float g = fract(sin(dot(i + s.yxy, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float h = fract(sin(dot(i + s.xyy, vec3(12.9, 78.2, 37.7))) * 43758.5);
	float j = fract(sin(dot(i + s.yyy, vec3(12.9, 78.2, 37.7))) * 43758.5);
	return mix(mix(mix(a, b, f.x), mix(c, d, f.x), f.y), mix(mix(e, g, f.x), mix(h, j, f.x), f.y), f.z);
}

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
	c *= 1.0 - wolkenschatten * wolken_schatten(wpos.xz, TIME);
	if (koernung > 0.0) {
		c *= 1.0 + (korn(wpos * 7.0) * 0.6 + korn(wpos * 19.0) * 0.4 - 0.5) * 1.5 * koernung;
	}
	float leuchte = 1.0 - COLOR.a;
	float holz = mit_holz * step(COLOR.g * 1.15, COLOR.r) * step(COLOR.b * 1.12, COLOR.g) * step(COLOR.r, 0.75) * step(0.12, COLOR.r);
	if (holz > 0.5) {
		vec2 quer = abs(lnrm.x) > abs(lnrm.z) ? lpos.zy : lpos.xy;
		if (abs(lnrm.y) > 0.7) {
			quer = lpos.xz;
		}
		vec3 h;
		vec3 mittel;
		if (holz_wahl > 0.5) {
			h = texture(holz_tex_b, quer / holz_mass_b).rgb;
			mittel = max(textureLod(holz_tex_b, quer / holz_mass_b, 16.0).rgb, vec3(0.01));
		} else {
			h = texture(holz_tex, quer / holz_mass).rgb;
			mittel = max(textureLod(holz_tex, quer / holz_mass, 16.0).rgb, vec3(0.01));
		}
		c *= clamp(dot(h, vec3(0.33)) / dot(mittel, vec3(0.33)), 0.55, 1.6);
	}
	if (koernung == 0.0 && leuchte < 0.01) {
		float k = korn(lpos * 28.0);
		c *= 0.92 + 0.16 * k;
		c *= 1.0 - (1.0 - oben) * smoothstep(0.55, 0.02, wpos.y) * (0.12 + 0.22 * korn(lpos * 4.0));
	}
	if (distance(COLOR.rgb, vec3(0.74, 0.64, 0.40)) < 0.03) {  // AP158: Stroh der Heuballen, Halme laengs der Rolle
		c *= 0.55 + 0.6 * korn(vec3(lpos.x * 7.0, lpos.y * 60.0, lpos.z * 60.0)) + 0.3 * korn(lpos * 14.0);
	}
	ALBEDO = c;
	METALLIC = metall * step(leuchte, 0.01);
	ROUGHNESS = mix(mix(rauheit, 0.75, holz), 0.3, nass * (1.0 - laub));
	EMISSION = vec3(1.0, 0.82, 0.55) * leuchte * abend * 3.0;
}
