shader_type spatial;
render_mode cull_disabled;
// A hordozóporból álló test: solidity szerint tömör, alatta szemcsékre bomlik, a bomlás széle fényszálakként izzik.

uniform float solidity : hint_range(0.0, 1.0) = 1.0;
uniform vec4 signal_color : source_color = vec4(0.4, 0.92, 1.0, 1.0);
uniform float grain_size = 0.02;

varying vec3 local_position;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	float grain = hash(floor(local_position / grain_size) + 200.0);
	if (grain >= solidity) {
		discard;
	}
	float edge = (1.0 - smoothstep(0.0, 0.25, solidity - grain)) * (1.0 - step(0.999, solidity));
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.8;
	EMISSION = signal_color.rgb * edge * 1.6;
}
