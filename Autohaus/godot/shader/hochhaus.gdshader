// Glasfassade der Hochhaeuser (AP177, V95; Vorschlag Claude): Geschossbaender, senkrechte Pfosten, Glas mit
// Himmelsverlauf und Sonnenblenden je Fensterfeld, Kiesdach. Abends leuchten Bueros. Keine Texturen.
shader_type spatial;

uniform float geschoss = 3.5;  // Meter je Stockwerk
uniform float achse = 1.8;     // Meter zwischen zwei Pfosten
global uniform float abend;
global uniform float schnee;

varying vec3 welt;
varying vec3 normale;
varying flat vec3 mitte;
varying vec3 ton;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normale = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	mitte = floor(MODEL_MATRIX[3].xyz);
	vec3 c = COLOR.rgb;  // Glasfarbe je Turm (sRGB)
	ton = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void fragment() {
	float wand = 1.0 - step(0.5, abs(normale.y));
	vec3 tangente = normalize(cross(vec3(0.0, 1.0, 0.0), normale + vec3(0.0001)));
	vec2 z = vec2(dot(welt - mitte, tangente) / achse, welt.y / geschoss);
	vec2 zelle = fract(z);
	vec2 id = floor(z);
	// In der Ferne werden Pfosten und Baender zum Mittelwert, sonst flimmert es
	float nah = clamp(1.0 - max(fwidth(z).x, fwidth(z).y) * 3.0, 0.0, 1.0);
	float band = mix(0.2, step(zelle.y, 0.2), nah);
	float pfosten = mix(0.07, step(zelle.x, 0.07), nah);
	float zufall = hash(id + mod(mitte.xz, 97.0));
	vec3 blick = normalize(welt - INV_VIEW_MATRIX[3].xyz);
	float flach = pow(1.0 - clamp(abs(dot(blick, normale)), 0.0, 1.0), 2.0);
	vec3 himmel = mix(vec3(0.35, 0.42, 0.52), vec3(0.75, 0.82, 0.92), clamp(welt.y / 120.0, 0.0, 1.0));
	vec3 glas = mix(ton, himmel, 0.18 + 0.55 * flach);
	glas *= mix(1.0, 0.86 + 0.28 * zufall, nah);
	glas = mix(glas, vec3(0.72, 0.70, 0.64), step(0.88, zufall) * step(0.6, zelle.y) * nah);  // Blende halb unten
	vec3 beton = mix(ton, vec3(0.70, 0.70, 0.68), 0.65);
	vec3 f = mix(glas, beton, band);
	f = mix(f, beton * 0.75, pfosten);
	f = mix(f, vec3(0.23, 0.23, 0.24), 1.0 - wand);  // Dach
	f = mix(f, vec3(0.92, 0.93, 0.95), schnee * (1.0 - wand) * step(0.5, normale.y) * 0.9);
	f *= mix(0.75, 1.0, smoothstep(0.0, 12.0, welt.y));
	float glasanteil = (1.0 - band) * (1.0 - pfosten) * wand;
	ALBEDO = f;
	ROUGHNESS = mix(0.85, 0.12, glasanteil);
	METALLIC = 0.35 * glasanteil;
	float an = step(0.66, hash(floor(vec2(z.x / 2.0, z.y)) * 1.7 + mod(mitte.xz, 89.0)));
	vec3 licht = mix(vec3(1.0, 0.72, 0.42), vec3(0.80, 0.88, 1.0), step(0.6, zufall));
	EMISSION = licht * an * glasanteil * abend * 0.6;
}
