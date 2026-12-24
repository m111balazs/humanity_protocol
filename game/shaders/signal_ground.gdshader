shader_type spatial;
render_mode blend_add, unshaded, shadows_disabled;
// A talajba növesztett előhálózat: áramköri vonalak, amelyek egy táguló gyűrűben vagy egyszerre villannak fel.

uniform vec4 line_color : source_color = vec4(0.4, 0.92, 1.0, 1.0);
uniform vec2 pulse_center = vec2(0.0);
uniform float pulse_radius = -1000.0;
uniform float pulse_width = 9.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float cell_size = 5.0;

varying vec3 world_position;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Cellánként véletlen, hogy a jobb és az alsó élen fut-e vezeték.
float traces(vec2 p, float width) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	float line = 0.0;
	float edge = max(fwidth(p.x), fwidth(p.y));
	for (int i = 0; i < 2; i++) {
		vec2 vertical = cell + vec2(float(i), 0.0);
		vec2 horizontal = cell + vec2(0.0, float(i));
		float x = abs(local.x - float(i));
		float y = abs(local.y - float(i));
		line = max(line, step(0.45, hash(vertical)) * (1.0 - smoothstep(width, width + edge, x)));
		line = max(line, step(0.45, hash(horizontal + 31.0)) * (1.0 - smoothstep(width, width + edge, y)));
	}
	vec2 corner = min(local, 1.0 - local);
	float node = 1.0 - smoothstep(width * 3.0, width * 3.0 + edge, length(corner));
	return max(line, node * step(0.6, hash(floor(p + 0.5) + 77.0)));
}

void fragment() {
	vec2 p = world_position.xz / cell_size;
	float pattern = traces(p, 0.025) + 0.4 * traces(p * 3.0 + 5.5, 0.03);
	float distance_from_ring = pulse_radius - distance(world_position.xz, pulse_center);
	float ring = smoothstep(-1.5, 0.0, distance_from_ring) * exp(-max(distance_from_ring, 0.0) / pulse_width);
	float flicker = 0.75 + 0.25 * step(0.35, hash(floor(p) + floor(TIME * 9.0)));
	ALBEDO = line_color.rgb * pattern * max(ring, flash * flicker);
	ALPHA = 1.0;
}
