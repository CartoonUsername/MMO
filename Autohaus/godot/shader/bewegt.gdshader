// Bewegte Kleinteile ohne Skript (AP80; Vorschlag Claude 2026-12-02): Voegel kreisen mit Fluegelschlag, Radfahrer fahren
// eine Strecke ab. Je Instanz INSTANCE_CUSTOM: art (0 Vogel, 1 Radfahrer), r = Radius bzw. Streckenlaenge,
// g = Tempo, b = Phase. Farbe aus Vertex- mal Instanzfarbe. Die Instanzlage ist Kreismitte bzw. Streckenanfang.
shader_type spatial;

varying vec3 farbe;

void vertex() {
	float art = INSTANCE_CUSTOM.a;
	float r = INSTANCE_CUSTOM.r;
	float tempo = INSTANCE_CUSTOM.g;
	float phase = INSTANCE_CUSTOM.b;
	float t = TIME * tempo + phase;
	if (art < 0.5) {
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
	ALBEDO = farbe;
	ROUGHNESS = 0.8;
}
