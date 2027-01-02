// Fassade (Vorschlag Claude, Kap. 05 "Modellhof"; Ueberarbeitung AP70 2026-12-02): Fensterraster entlang der Wand und
// um die Hausmitte zentriert (vorher Weltachsen: gedrehte Haeuser hatten schiefe Rautenfenster), Fensterbank, Sturz
// und Laibung mit Schatten, Glas mit Himmelsverlauf und Vorhaengen, Gesims je Stockwerk, Putzrauschen und
// Schmutzfahnen, Backstein bei einem Teil der Haeuser (Weltbibel 01 §2.5), Erdgeschoss mit Schaufenstern oder Tuer.
// `abend` (0..1) schaltet zufaellige Fenster als beleuchtet ein (Tageszeit, Kap. 05 §4.2).
// AP178: Backstein und Putz als CC0-Fototexturen mit Relief (texturen/welt_a und welt_b), Fenster liegen in der Wand
// (Laibung, Sohlbank und Sturz sichtbar je nach Blickwinkel, ohne zusaetzliche Dreiecke).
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
uniform float stadt = 0.0;  // AP178: 1 = Stadtblock (Ladenzeile mit Schildern, Gesimse, Lisenen, drei Fensterarten)
uniform float mit_foto = 0.0;  // AP178: Fototexturen gesetzt (welt_bauer._shader_mat)
uniform sampler2D tex_ziegel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_ziegel_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_ziegel_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_ziegel_b_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_putz : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_putz_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 welt;
varying vec3 normale;
varying flat vec3 mitte;
varying vec3 hausfarbe;  // Instanzfarbe (MultiMesh der Fuellbebauung, AP107), sonst weiss
varying float oben;  // AP178: Meter unter der Dachkante (nur Einheitswuerfel, sonst weit weg)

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
	oben = abs(VERTEX.y) < 0.501 ? (0.5 - VERTEX.y) * length(MODEL_MATRIX[1].xyz) : 100.0;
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
	vec2 relief = vec2(0.0);  // Neigung aus der Normalen-Textur (entlang, hoch)
	const vec3 HELL = vec3(0.2126, 0.7152, 0.0722);
	if (mit_foto > 0.5 && ziegel > 0.5) {
		bool b = fract(haus * 37.0) < 0.4;
		vec2 uv = vec2(lauf, -hoehe) / (b ? 1.3 : 1.1);
		vec3 t = b ? texture(tex_ziegel_b, uv).rgb : texture(tex_ziegel, uv).rgb;
		vec3 mittel = max(b ? textureLod(tex_ziegel_b, uv, 16.0).rgb : textureLod(tex_ziegel, uv, 16.0).rgb, vec3(0.01));
		// Steinfarbe aus dem Foto, je Haus zur Hausfarbe getoent
		f = mix(t * 1.25, grund * dot(t, HELL) / dot(mittel, HELL), 0.35);
		relief = (b ? texture(tex_ziegel_b_n, uv).rg : texture(tex_ziegel_n, uv).rg) * 2.0 - 1.0;
	} else if (mit_foto > 0.5) {
		vec2 uv = vec2(lauf + haus * 13.0, -hoehe) / 3.0;
		vec3 t = texture(tex_putz, uv).rgb;
		vec3 mittel = max(textureLod(tex_putz, uv, 16.0).rgb, vec3(0.01));
		f = grund * clamp(1.0 + (dot(t, HELL) / dot(mittel, HELL) - 1.0) * 1.8, 0.65, 1.25);
		relief = texture(tex_putz_n, uv).rg * 2.0 - 1.0;
	} else if (ziegel > 0.5) {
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
	// AP178: Stadtbloecke je Haus mit hohen, breiten oder gewohnten Fenstern, Laeden immer
	float art = hash(mod(mitte.xz, 991.0) * 0.53);
	if (stadt > 0.5 && eg < 0.5) {
		x0 = art < 0.33 ? 0.31 : (art < 0.66 ? 0.13 : 0.24);
		y0 = art < 0.33 ? 0.10 : 0.27;
		y1 = art < 0.33 ? 0.86 : 0.82;
		im_fenster = step(x0, zelle.x) * step(zelle.x, 1.0 - x0) * step(y0, zelle.y) * step(zelle.y, y1);
	} else if (stadt > 0.5) {
		laden = 1.0;
		x0 = 0.05;
		y0 = 0.07;
		y1 = 0.70;
		im_fenster = step(x0, zelle.x) * step(zelle.x, 1.0 - x0) * step(y0, zelle.y) * step(zelle.y, y1);
	}
	float tuer = eg * (1.0 - laden) * (1.0 - step(0.5, abs(id.x))) * step(0.36, zelle.x) * step(zelle.x, 0.64) * step(zelle.y, 0.72);
	float bank = step(x0 - 0.03, zelle.x) * step(zelle.x, 1.03 - x0) * step(y0 - 0.045, zelle.y) * step(zelle.y, y0) * (1.0 - eg);
	float sturz = step(x0 - 0.01, zelle.x) * step(zelle.x, 1.01 - x0) * step(y1, zelle.y) * step(zelle.y, y1 + 0.03);
	float gesims = step(0.965, zelle.y) * (1.0 - ziegel * 0.5);
	float fenster = im_fenster * wand;
	// AP178: Das Glas liegt 24 cm tief in der Wand: Blickstrahl bis zur Glasebene verlaengern. Was dabei aus der
	// Oeffnung hinauslaeuft, ist Laibung, Sohlbank oder Sturz.
	vec3 blick = normalize(welt - INV_VIEW_MATRIX[3].xyz);
	vec3 d = vec3(dot(blick, tangente), blick.y, dot(blick, -normale));
	float tief = 0.24 * clamp(1.0 - max(fwidth(zelle).x, fwidth(zelle).y) * 5.0, 0.0, 1.0);
	vec2 q = zelle + d.xy / max(d.z, 0.25) * tief / vec2(achse, geschoss);
	float offen = step(x0, q.x) * step(q.x, 1.0 - x0) * step(y0, q.y) * step(q.y, y1);
	// Glas: Himmel oben heller, Schatten unter dem Sturz, Vorhaenge je Fenster
	float fy = (q.y - y0) / max(0.01, y1 - y0);
	float fx = (q.x - x0) / max(0.01, 1.0 - 2.0 * x0);
	float schatten = smoothstep(0.86, 1.0, fy) * 0.7 + smoothstep(0.12, 0.0, fx) * 0.35;
	float z = hash(id + mod(mitte.xz, 97.0));
	vec3 g = mix(glas * 0.8, glas * 1.6 + vec3(0.06, 0.08, 0.10), fy * 0.7);
	// Raum dahinter (AP99): Blick in Wandkoordinaten (entlang, hoch, in die Wand), in der Ferne nur Glas
	float lampe_hell = 0.0;
	vec3 innen = raum(clamp(q, vec2(0.0), vec2(1.0)), d, achse, geschoss, 3.0 + 2.5 * hash(id + 5.5), z, eg * laden, lampe_hell);  // Raum so breit wie die Achse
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
	// AP178: Fensterkreuz bei allen Haeusern, nur aus der Naehe
	float kreuz = clamp(step(abs(q.x - 0.5), 0.012) + step(abs(fy - 0.68), 0.018) * (1.0 - eg), 0.0, 1.0) * nah;
	// AP178: in Laeden schaut man auch am Tag in den beleuchteten Raum, nicht auf eine blasse Scheibe
	g = mix(g, innen * 0.85, 0.65 * eg * laden * nah * stadt);
	float rand = clamp(step(q.x, x0 + 0.05 / achse) + step(1.0 - x0 - 0.05 / achse, q.x) + step(q.y, y0 + 0.06 / geschoss)
		+ step(y1 - 0.06 / geschoss, q.y), 0.0, 1.0) * nah;  // Fensterrahmen am Glas
	g = mix(g, rahmen_farbe * 0.85, max(kreuz, rand));
	// Laibung: Sohlbank hell (Licht von oben), Sturz dunkel, Seiten dazwischen
	vec3 laibung = grund * (q.y < y0 ? 1.1 : (q.y > y1 ? 0.35 : (q.x < x0 ? 0.55 : 0.8)));
	laibung = mix(laibung, vec3(0.70, 0.68, 0.63), step(q.y, y0));
	f = mix(f, mix(laibung, g, offen), fenster);
	float scheibe = fenster * offen;
	f = mix(f, vec3(0.30, 0.22, 0.16), tuer * wand);
	if (stadt > 0.5) {
		float fern = clamp(1.0 - fwidth(hoehe / geschoss) * 5.0, 0.0, 1.0);
		vec3 stein = mix(grund, vec3(0.80, 0.77, 0.70), 0.6);
		// Steinsockel im ersten Obergeschoss bei jedem zweiten Haus, Gesims je Stockwerk, Lisenen jede dritte Achse
		float belle = step(1.0, id.y) * step(id.y, 1.0) * step(0.5, fract(art * 7.0));
		f = mix(f, stein * (0.92 + 0.08 * step(0.08, fract(hoehe / 0.5))), belle * wand * (1.0 - fenster));
		f = mix(f, stein, step(zelle.y, 0.055) * (1.0 - eg) * wand * fern);
		float lisene = step(mod(id.x, 3.0), 0.5) * step(zelle.x, 0.09) * step(0.45, fract(art * 3.0)) * (1.0 - eg);
		f = mix(f, stein * 0.96, lisene * wand);
		// Ladenzeile: Sockel, Schilderband je Laden (zwei Achsen) mit hellen Buchstabenfeldern
		float ladennr = floor((id.x + 1.0) / 2.0);
		float w = hash(vec2(ladennr, art * 53.0));
		vec3 schild = w < 0.2 ? vec3(0.42, 0.07, 0.06) : (w < 0.4 ? vec3(0.05, 0.16, 0.26) : (w < 0.6 ? vec3(0.07, 0.20, 0.12) : (w < 0.8 ? vec3(0.62, 0.50, 0.24) : vec3(0.08, 0.08, 0.09))));
		float band = eg * step(0.75, zelle.y) * step(zelle.y, 0.92) * wand;
		vec2 bu = vec2(lauf / 0.32, zelle.y);
		float buchstabe = step(0.22, fract(bu.x)) * step(0.80, zelle.y) * step(zelle.y, 0.87) * step(0.25, hash(vec2(floor(bu.x), ladennr))) * step(abs(fract((id.x + 1.0 + zelle.x) / 2.0) - 0.5), 0.30);
		f = mix(f, mix(schild, vec3(0.90, 0.88, 0.80), buchstabe * clamp(1.0 - fwidth(bu.x) * 2.5, 0.0, 1.0)), band);
		f = mix(f, vec3(0.20, 0.19, 0.18), eg * step(zelle.y, 0.07) * wand);
		f = mix(f, stein, eg * step(0.92, zelle.y) * wand);  // Kraggesims ueber den Laeden
		// oberstes Geschoss heller abgesetzt
		f = mix(f, f * 0.7 + stein * 0.35, step(oben, geschoss) * wand * (1.0 - fenster) * step(0.6, fract(art * 11.0)));
	}
	// AP178: Traufgesims mit Schlagschatten darunter
	f = mix(f, mix(grund, vec3(0.86, 0.84, 0.80), 0.7), step(oben, 0.28) * wand);
	f *= 1.0 - 0.35 * wand * step(0.28, oben) * smoothstep(0.95, 0.28, oben);
	// Sockel und Bodennaehe dunkler, Dach dunkler
	f *= mix(0.72, 1.0, smoothstep(0.0, 1.0, hoehe)) * mix(1.0, 0.78, 1.0 - wand);
	f *= mix(1.0, 0.82, nass * wand * (1.0 - fenster));  // nasse Fassade etwas dunkler
	f = mix(f, vec3(0.92, 0.93, 0.95), schnee * (1.0 - wand) * step(0.5, normale.y) * 0.9);  // Schnee auf dem Dach
	f *= 1.0 - wolkenschatten * wolken_schatten(welt.xz, TIME);
	ALBEDO = f;
	ROUGHNESS = mix(0.9, 0.08, scheibe);
	METALLIC = 0.0;
	SPECULAR = mix(0.3, 0.8, scheibe);
	float matt = wand * (1.0 - fenster);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(tangente * relief.x + vec3(0.0, relief.y, 0.0), 0.0)).xyz * 0.9 * matt);
	// Abend: etwa ein Drittel der Fenster warm erleuchtet, Laeden im Erdgeschoss heller
	float an = step(0.62, hash(id * 1.7 + mod(mitte.xz, 89.0))) + eg * laden;
	vec3 lampe = mix(vec3(1.0, 0.62, 0.30), vec3(0.95, 0.80, 0.55), hash(id + 3.1));  // warmes Licht, je Fenster etwas anders
	vec3 licht = mix(vec3(1.0), innen * 1.6 + lampe_hell * 1.2, nah);  // abends leuchtet der Raum, nah mit Tiefe und Lampe
	EMISSION = lampe * licht * scheibe * clamp(an, 0.0, 1.0) * abend * 0.75
		+ innen * lampe * scheibe * eg * laden * nah * stadt * (1.0 - abend) * 0.22;
}
