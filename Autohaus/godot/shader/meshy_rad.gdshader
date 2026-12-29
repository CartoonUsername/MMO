// AP147 (Vorschlag Claude, V64): Rad eines Meshy-Autos, aus dem Netz geschnitten und an ein VehicleWheel3D gehaengt.
// Abgefahrene Reifen (AP114) werden grau und stumpf: nur das dunkle Gummi aussen, die Felge bleibt.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D tex_farbe : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap;
uniform sampler2D tex_orm : hint_default_white, filter_linear_mipmap;  // glTF: G Rauheit, B Metall
uniform vec3 reifen_alt : source_color = vec3(0.17, 0.16, 0.15);
uniform float abgefahren = 0.0;
uniform float radius = 0.32;

varying vec3 op;

void vertex() {
	op = VERTEX;  // Netz liegt um die Radnabe, Achse entlang X
}

void fragment() {
	vec3 t = texture(tex_farbe, UV).rgb;
	vec3 orm = texture(tex_orm, UV).rgb;
	float gummi = step(radius * 0.68, length(op.yz)) * (1.0 - smoothstep(0.03, 0.10, dot(t, vec3(0.299, 0.587, 0.114))));
	float alt = gummi * abgefahren;
	ALBEDO = mix(t, reifen_alt, alt);
	ROUGHNESS = mix(orm.g, 1.0, alt);
	METALLIC = orm.b * (1.0 - gummi);
	NORMAL_MAP = texture(tex_normal, UV).rgb;
}
