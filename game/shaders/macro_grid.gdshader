shader_type spatial;
// Low poly talaj: csúcsszín, relélefedettség és építési rács.

const int MAX_NODES = 32;

uniform vec3 coverage_nodes[MAX_NODES]; // x, z, sugár
uniform int coverage_count = 0;
uniform vec4 coverage_color : source_color = vec4(0.45, 0.9, 1.0, 1.0);
uniform float grid_strength : hint_range(0.0, 1.0) = 0.0;
uniform float cell_size = 4.0;
uniform float city_radius = 23.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Negatív a lefedett területen belül, 0 a határán.
	float edge = 1000.0;
	for (int i = 0; i < coverage_count; i++) {
		edge = min(edge, distance(world_position.xz, coverage_nodes[i].xy) - coverage_nodes[i].z);
	}
	float covered = step(edge, 0.0);
	float line = 1.0 - smoothstep(0.1, 0.25, abs(edge));

	// A cellák középpontja a rács egész többszöröse, a vonal félúton van.
	vec2 cell_line = abs(fract(world_position.xz / cell_size) - 0.5) * cell_size;
	float grid = 1.0 - smoothstep(0.04, 0.12, min(cell_line.x, cell_line.y));
	float in_city = step(length(world_position.xz), city_radius + 2.0);

	ALBEDO = COLOR.rgb * mix(0.62, 1.0, covered);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	EMISSION = coverage_color.rgb * (line * (0.6 + 0.4 * grid_strength)
		+ grid * grid_strength * covered * mix(0.08, 0.35, in_city));
}
