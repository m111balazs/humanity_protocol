shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// Zajból rajzolt felhő- vagy ködréteg. A kamera közelében elhalványul, így nem vágja el a képet.

uniform sampler2D noise_texture : repeat_enable, filter_linear_mipmap;
uniform vec4 cloud_color : source_color = vec4(0.62, 0.25, 0.19, 1.0);
uniform vec4 shade_color : source_color = vec4(0.2, 0.07, 0.1, 1.0);
uniform float coverage : hint_range(0.0, 1.0) = 0.5;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform vec2 noise_scale = vec2(1.0);
uniform vec2 drift = vec2(0.0);
uniform vec2 offset = vec2(0.0);
uniform float near_fade = 20.0;
uniform float edge_fade = 0.25;

void fragment() {
	vec2 uv = UV * noise_scale + offset + drift * TIME;
	float density = texture(noise_texture, uv).r * 0.65 + texture(noise_texture, uv * 2.7 + 0.37).r * 0.35;
	float body = smoothstep(1.0 - coverage, 1.0 - coverage + 0.28, density);
	float light = texture(noise_texture, uv + vec2(0.025, 0.015)).r;
	ALBEDO = mix(shade_color.rgb, cloud_color.rgb, clamp(0.5 + (density - light) * 4.0 + body * 0.25, 0.0, 1.0));
	vec2 border = min(UV, 1.0 - UV);
	float edges = smoothstep(0.0, edge_fade, min(border.x, border.y));
	ALPHA = body * opacity * edges * smoothstep(0.0, near_fade, length(VERTEX));
}
