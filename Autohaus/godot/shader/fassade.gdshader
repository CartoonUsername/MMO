// Fassade (Vorschlag Claude, Kap. 05 "Modellhof"; Ueberarbeitung AP70 2026-12-02): Fensterraster entlang der Wand und
// um die Hausmitte zentriert (vorher Weltachsen: gedrehte Haeuser hatten schiefe Rautenfenster), Fensterbank, Sturz
// und Laibung mit Schatten, Glas mit Himmelsverlauf und Vorhaengen, Gesims je Stockwerk, Putzrauschen und
// Schmutzfahnen, Backstein bei einem Teil der Haeuser (Weltbibel 01 §2.5), Erdgeschoss mit Schaufenstern oder Tuer.
// `abend` (0..1) schaltet zufaellige Fenster als beleuchtet ein (Tageszeit, Kap. 05 §4.2). Keine Texturen.
shader_type spatial;

uniform vec3 farbe : source_color = vec3(0.7, 0.65, 0.58);
uniform float geschoss = 3.1;      // Meter je Stockwerk
uniform float achse = 3.4;         // Meter zwischen zwei Fenstern
uniform vec3 glas : source_color = vec3(0.16, 0.22, 0.28);
global uniform float abend;
global uniform float nass;
global uniform float schnee;  // Tageszeit, gesetzt von Licht.tageszeit (AP71)
uniform float ziegel_anteil = 0.28;  // Anteil der rotbraunen Haeuser mit Backstein
uniform float laden_ab = 0.55;  // Haeuser mit Zufall >= laden_ab haben Laeden im Erdgeschoss; Wohnsiedlungen 2,0 (AP107)

varying vec3 welt;
varying vec3 normale;
varying flat vec3 mitte;
varying vec3 hausfarbe;  // Instanzfarbe (MultiMesh der Fuellbebauung, AP107), sonst weiss

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float rauschen(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

// Raum hinter dem Fenster (AP99, "Interior Mapping"; Vorschlag Claude 2026-12-02): Der Blickstrahl laeuft vom Glas in
// einen Kasten (Zellbreite x Geschoss x Tiefe) und trifft Boden, Decke, Seitenwand oder Rueckwand. Farben je Fenster
// aus dem Zufall, Laeden mit Regalen, Tiefe dunkler. Rueckgabe: Farbe; lampe_hell = Anteil der Deckenlampe.
vec3 raum(vec2 uv, vec3 d, float breite, float hoch, float tiefe, float zufall, float laden_eg, out float lampe_hell) {
	vec3 o = vec3(uv.x * breite, uv.y * hoch, 0.0);
	float tx = d.x > 0.0 ? (breite - o.x) / d.x : (d.x < 0.0 ? -o.x / d.x : 1e5);
	float ty = d.y > 0.0 ? (hoch - o.y) / d.y : (d.y < 0.0 ? -o.y / d.y : 1e5);
	float tz = tiefe / max(d.z, 0.001);
	float t = min(tx, min(ty, tz));
	vec3 h = o + d * t;
	vec3 wandf = mix(vec3(0.80, 0.76, 0.66), vec3(0.62, 0.70, 0.74), step(0.5, fract(zufall * 7.1)));
	wandf = mix(wandf, vec3(0.78, 0.62, 0.52), step(0.8, fract(zufall * 3.3)));
	vec3 c;
	lampe_hell = 0.0;
	if (t == tz) {
		c = wandf * 0.9;
		if (laden_eg > 0.5) {  // Regale mit bunten Waren
			float boden = fract(h.y / 0.55);
			float ware = step(0.18, boden) * step(boden, 0.85);
			vec3 waren = mix(vec3(0.75, 0.30, 0.20), vec3(0.25, 0.45, 0.65), step(0.5, fract(floor(h.x / 0.35) * 0.37 + floor(h.y / 0.55) * 0.61)));
			c = mix(vec3(0.45, 0.35, 0.25), waren, ware * step(h.y, 2.2));
		} else {  // Bild oder Schrank an der Rueckwand
			vec2 b = abs(vec2(h.x - breite * (0.3 + 0.4 * fract(zufall * 5.7)), h.y - 1.6)) - vec2(0.45, 0.32);
			c = mix(c, mix(vec3(0.30, 0.42, 0.55), vec3(0.62, 0.40, 0.25), fract(zufall * 9.1)), step(max(b.x, b.y), 0.0));
			vec2 s = abs(vec2(h.x - breite * 0.82, h.y - 0.9)) - vec2(0.35, 0.9);
			c = mix(c, vec3(0.40, 0.30, 0.22), step(max(s.x, s.y), 0.0) * step(0.5, fract(zufall * 2.3)));
		}
	} else if (t == ty && d.y < 0.0) {  // Boden: Dielen oder Fliesen
		float diele = fract(h.x / 0.18);
		c = laden_eg > 0.5 ? vec3(0.62, 0.60, 0.56) * (0.9 + 0.1 * step(0.5, fract(floor(h.x / 0.5) * 0.5 + floor(h.z / 0.5) * 0.5))) : vec3(0.48, 0.34, 0.22) * (0.85 + 0.15 * step(0.08, diele));
	} else if (t == ty) {  // Decke mit Lampe in der Mitte
		c = vec3(0.86, 0.85, 0.82);
		lampe_hell = 1.0 - smoothstep(0.15, 0.35, length(vec2(h.x - breite * 0.5, h.z - tiefe * 0.5)));
	} else {  // Seitenwand
		c = wandf * 0.78;
	}
	c *= mix(1.0, 0.55, clamp(h.z / tiefe, 0.0, 1.0));
	return c;
}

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

void vertex() {
	welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normale = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	mitte = floor(MODEL_MATRIX[3].xyz);  // Hausmitte (auch je MultiMesh-Instanz), flach: ein Wert je Haus
	// Hausfarbe je Instanz (sRGB wie `farbe`, darum hier linear gemacht): alle Haeuser in einem MultiMesh statt einer
	// Farbstufe je Material, spart Zeichenaufrufe samt Schattenstufen (AP107). Ohne Instanzfarbe ist COLOR weiss.
	vec3 c = COLOR.rgb;
	hausfarbe = mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void fragment() {
	float wand = 1.0 - step(0.5, abs(normale.y));
	vec3 tangente = normalize(cross(vec3(0.0, 1.0, 0.0), normale + vec3(0.0001)));
	float lauf = dot(welt - mitte, tangente);
	float hoehe = welt.y;
	float haus = hash(mod(mitte.xz, 997.0) * 0.37);  // fester Zufall je Haus
	// Backstein: nur waermere Farben, je Haus entschieden
	vec3 fb = farbe * hausfarbe;
	float ziegel = step(haus, ziegel_anteil) * step(fb.r, fb.g * 1.35 + 0.5) * step(fb.b * 1.1, fb.r);
	vec3 grund = mix(fb, vec3(0.50, 0.28, 0.21) * (0.85 + 0.3 * fb.r), ziegel);
	// Putz- und Ziegelstruktur
	vec2 sp = vec2(lauf, hoehe);
	float putz = rauschen(sp * 1.7) * 0.5 + rauschen(sp * 7.0) * 0.5;
	vec3 f = grund * (0.93 + 0.12 * putz);
	if (ziegel > 0.5) {
		vec2 st = vec2(lauf / 0.25, hoehe / 0.075);
		st.x += step(1.0, mod(floor(st.y), 2.0)) * 0.5;
		vec2 g = fract(st);
		float sicht = clamp(1.0 - max(fwidth(st).x, fwidth(st).y) * 4.0, 0.0, 1.0);  // ab etwa 25 m nur noch Farbe
		float fuge = 1.0 - step(0.06, g.x) * step(0.10, g.y);
		f *= mix(1.0, 0.92 + 0.16 * hash(floor(st)), sicht);
		f = mix(f, vec3(0.62, 0.60, 0.56), fuge * sicht * 0.8);
	}
	// Schmutzfahnen unter den Fenstern und an der Traufe
	float fahne = rauschen(vec2(lauf * 1.3, hoehe * 0.15)) * smoothstep(3.0, 0.0, fract(hoehe / geschoss) * geschoss);
	f *= 1.0 - 0.07 * fahne;
	// Fensterraster um die Hausmitte
	vec2 zelle = vec2(fract(lauf / achse + 0.5), fract(hoehe / geschoss));
	vec2 id = floor(vec2(lauf / achse + 0.5, hoehe / geschoss));
	float eg = 1.0 - step(geschoss * 0.95, hoehe);
	float laden = step(laden_ab, haus);  // Haeuser mit Laeden im Erdgeschoss
	float x0 = mix(0.27, 0.10, eg * laden);
	float y0 = mix(0.30, 0.08, eg);
	float y1 = mix(0.80, mix(0.70, 0.78, laden), eg);
	float im_fenster = step(x0, zelle.x) * step(zelle.x, 1.0 - x0) * step(y0, zelle.y) * step(zelle.y, y1);
	// Haustuer statt Fenster in der mittleren Achse eines Wohnhauses
	float tuer = eg * (1.0 - laden) * (1.0 - step(0.5, abs(id.x))) * step(0.36, zelle.x) * step(zelle.x, 0.64) * step(zelle.y, 0.72);
	float bank = step(x0 - 0.03, zelle.x) * step(zelle.x, 1.03 - x0) * step(y0 - 0.045, zelle.y) * step(zelle.y, y0) * (1.0 - eg);
	float sturz = step(x0 - 0.01, zelle.x) * step(zelle.x, 1.01 - x0) * step(y1, zelle.y) * step(zelle.y, y1 + 0.03);
	float gesims = step(0.965, zelle.y) * (1.0 - ziegel * 0.5);
	float fenster = im_fenster * wand;
	// Glas: Himmel oben heller, Laibungsschatten oben und links, Vorhaenge je Fenster
	float fy = (zelle.y - y0) / max(0.01, y1 - y0);
	float fx = (zelle.x - x0) / max(0.01, 1.0 - 2.0 * x0);
	float schatten = smoothstep(0.86, 1.0, fy) + smoothstep(0.12, 0.0, fx) * 0.6;
	float z = hash(id + mod(mitte.xz, 97.0));
	vec3 g = mix(glas * 0.8, glas * 1.6 + vec3(0.06, 0.08, 0.10), fy * 0.7);
	// Raum dahinter (AP99): Blick in Wandkoordinaten (entlang, hoch, in die Wand), in der Ferne nur Glas
	vec3 blick = normalize(welt - INV_VIEW_MATRIX[3].xyz);
	vec3 d = vec3(dot(blick, tangente), blick.y, dot(blick, -normale));
	float lampe_hell = 0.0;
	vec3 innen = raum(zelle, d, achse, geschoss, 3.0 + 2.5 * hash(id + 5.5), z, eg * laden, lampe_hell);  // Raum so breit wie die Achse
	float nah = clamp(1.0 - max(fwidth(zelle).x, fwidth(zelle).y) * 6.0, 0.0, 1.0) * step(0.001, d.z);
	float spiegel = 0.25 + 0.5 * pow(1.0 - clamp(d.z, 0.0, 1.0), 3.0);  // flacher Blick: mehr Himmel im Glas
	g = mix(g, mix(innen * 0.75, g, spiegel), nah);
	g = mix(g, vec3(0.72, 0.68, 0.60), step(0.78, z) * step(fy, 0.35 + z * 0.3) * (1.0 - eg * laden));  // Vorhang
	g *= 1.0 - 0.45 * clamp(schatten, 0.0, 1.0);
	vec3 rahmen_farbe = mix(vec3(0.92, 0.91, 0.88), vec3(0.22, 0.22, 0.24), step(0.6, haus));
	f = mix(f, f * 1.18 + 0.04, bank * wand);
	f = mix(f, f * 0.82, sturz * wand * (1.0 - ziegel));
	f = mix(f, f * 0.88, gesims * wand * (1.0 - eg));
	f = mix(f, rahmen_farbe * 0.9, (step(x0 - 0.02, zelle.x) * step(zelle.x, 1.02 - x0) * step(y0 - 0.02, zelle.y) * step(zelle.y, y1 + 0.02) - im_fenster) * wand);
	f = mix(f, g, fenster);
	f = mix(f, vec3(0.30, 0.22, 0.16), tuer * wand);
	// Sockel und Bodennaehe dunkler, Dach dunkler
	f *= mix(0.72, 1.0, smoothstep(0.0, 1.0, hoehe)) * mix(1.0, 0.78, 1.0 - wand);
	f *= mix(1.0, 0.82, nass * wand * (1.0 - fenster));  // nasse Fassade etwas dunkler
	f = mix(f, vec3(0.92, 0.93, 0.95), schnee * (1.0 - wand) * step(0.5, normale.y) * 0.9);  // Schnee auf dem Dach
	f *= 1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME);
	ALBEDO = f;
	ROUGHNESS = mix(0.9, 0.08, fenster);
	METALLIC = 0.0;
	SPECULAR = mix(0.3, 0.8, fenster);
	// Abend: etwa ein Drittel der Fenster warm erleuchtet, Laeden im Erdgeschoss heller
	float an = step(0.62, hash(id * 1.7 + mod(mitte.xz, 89.0))) + eg * laden;
	vec3 lampe = mix(vec3(1.0, 0.62, 0.30), vec3(0.95, 0.80, 0.55), hash(id + 3.1));  // warmes Licht, je Fenster etwas anders
	vec3 licht = mix(vec3(1.0), innen * 1.6 + lampe_hell * 1.2, nah);  // abends leuchtet der Raum, nah mit Tiefe und Lampe
	EMISSION = lampe * licht * fenster * clamp(an, 0.0, 1.0) * abend * 0.75;
}
