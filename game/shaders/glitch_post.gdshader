shader_type canvas_item;
// Teljes képernyős zajréteg. A noise_amount az 1.0 - SNR értéke.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float noise_amount : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	float time_step = floor(TIME * 12.0);
	// A tiszta jel közelében alig látszik, teljes zajnál erős.
	float strength = noise_amount * noise_amount;

	// Ritka, vízszintesen elcsúszó sávok.
	float band = floor(SCREEN_UV.y * 48.0);
	float band_on = step(1.0 - strength * 0.12, hash(vec2(band, time_step)));
	float shift = (hash(vec2(band, time_step + 7.0)) - 0.5) * 0.03 * band_on;

	float split = strength * 0.0025 + band_on * strength * 0.004;
	vec2 uv = SCREEN_UV + vec2(shift, 0.0);
	vec3 color = vec3(
		texture(screen_texture, uv + vec2(split, 0.0)).r,
		texture(screen_texture, uv).g,
		texture(screen_texture, uv - vec2(split, 0.0)).b);

	float grain = hash(floor(FRAGCOORD.xy / 2.0) + time_step) - 0.5;
	color += grain * strength * 0.16;
	float gray = dot(color, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(color, vec3(gray), noise_amount * 0.45), 1.0);
}
