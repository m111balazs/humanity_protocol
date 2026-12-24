shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// Hordozópor, amely zuhanás közben elszáguld a kamera mellett. Függőleges hengerre kerül.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float speed = 3.0;
uniform vec4 dust_color : source_color = vec4(1.0, 0.72, 0.55, 1.0);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	float column = floor(UV.x * 620.0);
	float across = abs(fract(UV.x * 620.0) - 0.5) * 2.0;
	float pace = speed * (0.7 + 0.6 * hash(vec2(column, 3.0)));
	float along = UV.y * 5.0 + TIME * pace + hash(vec2(column, 9.0)) * 40.0;
	float present = step(0.94, hash(vec2(column, floor(along))));
	float tail = smoothstep(0.0, 0.5, fract(along)) * smoothstep(1.0, 0.9, fract(along));
	ALBEDO = dust_color.rgb;
	ALPHA = present * tail * (1.0 - across) * amount * 0.32 * smoothstep(0.0, 0.15, UV.y) * smoothstep(1.0, 0.85, UV.y);
}
