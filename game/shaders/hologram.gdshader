shader_type spatial;
render_mode blend_add, cull_disabled, unshaded, shadows_disabled;
// Építési előnézet és kijelölés.

uniform vec4 tint : source_color = vec4(0.4, 0.9, 1.0, 1.0);

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float lines = 0.65 + 0.35 * step(0.5, fract(world_position.y * 2.5 - TIME));
	ALBEDO = tint.rgb * lines;
	ALPHA = tint.a * 0.55;
}
