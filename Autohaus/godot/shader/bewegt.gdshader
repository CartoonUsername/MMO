// Bewegte Kleinteile ohne Skript (AP80; Vorschlag Claude 2026-12-02): Voegel kreisen mit Fluegelschlag, Radfahrer fahren
// eine Strecke ab. Je Instanz INSTANCE_CUSTOM: art (0 Vogel, 1 Radfahrer/Traktor, 2 Boot, 3 Rotor, 4 Autobahnauto:
// faehrt die Strecke immer wieder in eine Richtung, AP89), r = Radius bzw. Streckenlaenge,
// g = Tempo, b = Phase. Farbe aus Vertex- mal Instanzfarbe. Die Instanzlage ist Kreismitte bzw. Streckenanfang.
shader_type spatial;

varying vec3 farbe;
varying float leuchte;
varying float vorn;
global uniform float abend;

void vertex() {
	float art = INSTANCE_CUSTOM.a;
	float r = INSTANCE_CUSTOM.r;
	float tempo = INSTANCE_CUSTOM.g;
	float phase = INSTANCE_CUSTOM.b;
	float t = TIME * tempo + phase;
	leuchte = 1.0 - COLOR.a;
	vorn = step(VERTEX.z, 0.0);
	if (art > 3.5) {
		// Autobahnauto: faehrt entlang -Z, am Ende springt es an den Anfang (dort ist es weit weg oder im Dunst)
		VERTEX += vec3(0.0, 0.0, -mod(t, r));
	} else if (art > 2.5) {
		// Rotor eines Windrads: dreht um die lokale Z-Achse (Nabe im Ursprung)
		float w = TIME * tempo + phase;
		vec3 v = VERTEX;
		VERTEX = vec3(v.x * cos(w) - v.y * sin(w), v.x * sin(w) + v.y * cos(w), v.z);
	} else if (art > 1.5) {
		// Boot: schaukelt auf dem Wasser
		float w = TIME * tempo + phase;
		vec3 v = VERTEX;
		float roll = sin(w) * 0.06;
		VERTEX = vec3(v.x * cos(roll) - v.y * sin(roll), v.x * sin(roll) + v.y * cos(roll), v.z);
		VERTEX.y += sin(w * 0.7 + 1.3) * 0.12;
	} else if (art < 0.5) {
		// Vogel: Fluegel schlagen (Hoehe je nach Abstand von der Mitte), Kreis mit leichtem Auf und Ab
		VERTEX.y += sin(TIME * 9.0 + phase * 13.0) * abs(VERTEX.x) * 0.6;
		float w = t / max(r, 1.0);
		vec3 auf_kreis = vec3(cos(w) * r, sin(w * 0.7 + phase) * 3.0, sin(w) * r);
		float kurs = -w;  // Blickrichtung tangential
		vec3 v = VERTEX;
		VERTEX = vec3(v.x * cos(kurs) - v.z * sin(kurs), v.y, v.x * sin(kurs) + v.z * cos(kurs)) + auf_kreis;
	} else {
		// Radfahrer: faehrt entlang -Z, dreht am Ende um (Hin und Rueck), Tritt als leichtes Wippen
		float s = mod(t, 2.0 * r);
		float zurueck = step(r, s);
		float pos = mix(s, 2.0 * r - s, zurueck);
		vec3 v = VERTEX;
		if (zurueck > 0.5) {
			v.x = -v.x;
			v.z = -v.z;
		}
		v.y += sin(t * 4.0) * 0.015;
		VERTEX = v + vec3(1.6 * zurueck, 0.0, -pos);  // Rueckweg auf der anderen Seite des Wegs
	}
	farbe = COLOR.rgb;
}

void fragment() {
	vec3 licht = mix(vec3(0.9, 0.05, 0.03), vec3(1.0, 0.92, 0.75), vorn);
	ALBEDO = mix(farbe, licht * 0.6, leuchte);
	ROUGHNESS = 0.8;
	EMISSION = licht * leuchte * (0.3 + abend * 3.0);
}
