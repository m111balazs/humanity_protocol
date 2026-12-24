shader_type spatial;
render_mode unshaded, shadows_disabled;
// Szemcsék, amelyek a talajról felfelé peregnek, és egy testet raknak össze.
// INSTANCE_CUSTOM: x késleltetés, y véletlen, z vándor-e (a vándor szemcse továbbszáll).

uniform float assemble : hint_range(0.0, 1.0) = 0.0;
// A kész testben a szemcsék feloldódnak.
uniform float absorbed : hint_range(0.0, 1.0) = 0.0;
uniform float rise = 0.6;
uniform vec4 dust_color : source_color = vec4(0.95, 0.6, 0.42, 1.0);
uniform vec4 signal_color : source_color = vec4(0.5, 0.94, 1.0, 1.0);

varying flat float arrival;

void vertex() {
	float seed = INSTANCE_CUSTOM.y;
	float progress = clamp((assemble * 1.3 - INSTANCE_CUSTOM.x) / 0.3, 0.0, 1.0);
	arrival = smoothstep(0.75, 1.0, progress);
	float eased = progress * progress * (3.0 - 2.0 * progress);
	vec3 swirl = vec3(sin(seed * 91.0 + eased * 5.0), 0.0, cos(seed * 57.0 + eased * 4.0)) * (1.0 - eased);
	vec3 path = swirl * rise * 0.45 + vec3(0.0, -rise * (1.0 - eased), 0.0);
	if (INSTANCE_CUSTOM.z > 0.5) {
		path = swirl * rise * 0.6 + vec3(0.0, rise * (progress * 3.2 - 0.9), 0.0);
		arrival = 0.0;
	}
	float shown = smoothstep(0.0, 0.08, progress) * step(absorbed, 0.999 - seed * 0.9);
	if (INSTANCE_CUSTOM.z > 0.5) {
		shown *= 1.0 - smoothstep(0.7, 1.0, progress);
	}
	VERTEX = VERTEX * shown * (0.6 + seed * 0.8) + path;
}

void fragment() {
	ALBEDO = mix(dust_color.rgb, signal_color.rgb * 1.3, arrival);
}
