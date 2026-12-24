shader_type canvas_item;
// Visszafogott zajréteg. A noise_amount az 1.0 - SNR értéke.
// A kép közepe mindig tiszta marad, a zaj a széleken és pár apró blokkban látszik.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float noise_amount : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	float strength = noise_amount * noise_amount;
	float edge = smoothstep(0.35, 0.8, distance(SCREEN_UV, vec2(0.5)));

	// Kevés, kicsi blokk csúszik el rövid időre, csak a széleken.
	vec2 cell = floor(SCREEN_UV * vec2(40.0, 60.0));
	float blink = floor(TIME * 5.0);
	float block = step(1.0 - strength * 0.012 * edge, hash(cell + blink));
	vec2 uv = SCREEN_UV + vec2(block * 0.006, 0.0);

	float split = strength * edge * 0.0016;
	vec3 color = vec3(
		texture(screen_texture, uv + vec2(split, 0.0)).r,
		texture(screen_texture, uv).g,
		texture(screen_texture, uv - vec2(split, 0.0)).b);

	float grain = hash(floor(FRAGCOORD.xy / 2.0) + floor(TIME * 10.0)) - 0.5;
	color += grain * strength * mix(0.03, 0.1, edge);
	float gray = dot(color, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(color, vec3(gray), noise_amount * 0.35), 1.0);
}
